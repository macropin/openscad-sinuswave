// Sine-wave mounting panel for corrugated iron ("sinus" profile).
//
// A flat-topped panel whose underside is sinusoidally corrugated so it nests
// onto standard corrugated-iron roofing/cladding. Four screws fasten it down
// through the sheet crests; the flat top is a mounting surface for whatever
// you bolt on. Holes default to a #10 Tek (self-drilling) screw with a rebated
// (counterbored) head, but can be switched to a chamfer (countersink) or a
// plain through-hole.
//
//   +Z  flat top (mounting face) ........ z_top
//        \    rebated screw holes
//   ------  --------------------------    crest (thin wall, screw bites here)
//    \  /  \  /  \  /  underside follows
//     \/    \/    \/   the sheet's sine wave (troughs nest into the valleys)
//
// X runs ACROSS the corrugations (the sine profile varies along X).
// Y runs ALONG the ridges (the corrugation is constant along Y).
// All dimensions in millimetres. Every parameter below is exposed to the
// OpenSCAD Customizer.

/* [Panel] */
// Width across the corrugations (X). The sine profile runs along this axis.
panel_width = 152;   // 2 x default pitch
// Length along the corrugations (Y). The ridges run parallel to this axis.
panel_length = 100;
// Solid wall above the sheet crests (the minimum top-plate thickness). Must be
// deeper than the head recess so material is left under a rebate at the crest.
top_thickness = 5;
// Radius of the four vertical corners.
corner_radius = 8;
// Chamfer on the top perimeter edge (0 = sharp).
top_chamfer = 1.2;
// Chamfer all the way around the bottom edge, where the side walls meet the
// underside (front/back follow the sinus curve, left/right are straight).
bottom_chamfer = 1.2;

/* [Corrugation / sinus profile] */
// Pitch: crest-to-crest distance. Standard corrugated iron is 76 mm.
pitch = 76;
// Depth: crest-to-trough height. Standard corrugated iron is ~16 mm.
depth = 16;
// Horizontal shift of the wave along X (mm). 0 puts troughs at the centre/edges
// and crests (screw lines) symmetric about the centre.
phase = 0;
// Seating gap added all over the underside so it drops on without binding.
clearance = 0.3;

/* [Screw holes] */
// Shank / through-hole diameter. #10 Tek clearance ~= 5.5; M4 = 4.5, M5 = 5.5.
hole_diameter = 5.5;
// Head recess style: rebate (flat counterbore, suits a Tek hex/washer head),
// chamfer (conical countersink, suits a countersunk screw), or none.
head_recess = "rebate"; // [rebate, chamfer, none]
// Rebate (counterbore) diameter — clears the screw head/washer.
// A #10 Tek hex-washer head is ~9.5 mm across, so 11 mm gives a little slack.
rebate_diameter = 11;
// Rebate depth into the top face (must be < top_thickness).
rebate_depth = 2.5;
// Chamfer head diameter at the top surface (used when head_recess = "chamfer").
head_diameter = 11;
// Chamfer (countersink) included angle (90 = standard countersunk screw).
countersink_angle = 90;
// Hole-centre inset from the X (left/right) edges.
hole_inset_x = 38;
// Hole-centre inset from the Y (front/back) edges.
hole_inset_y = 22;
// Nudge each hole sideways onto the nearest crest so the screw bites the
// sheet ridge over a purlin (recommended for real roof mounting).
snap_holes_to_crests = true;

/* [Quality] */
$fa = 2;    // max fragment angle (curves)
$fs = 0.4;  // max fragment size (curves)
// Sampling step of the sine underside (mm). Smaller = smoother wave.
profile_step = 0.75;

// ============================ IMPLEMENTATION ============================ //

amp       = depth / 2;                          // amplitude about the midline
z_top     = amp + clearance + top_thickness;    // flat top surface height
z_bot_min = -amp + clearance;                   // lowest underside point
cx        = panel_width / 2;                     // X centre (wave reference)

// Sanity checks.
assert(panel_width  > 2 * corner_radius, "panel_width too small for corner_radius");
assert(panel_length > 2 * corner_radius, "panel_length too small for corner_radius");
assert(top_chamfer >= 0 && top_chamfer < top_thickness, "top_chamfer must be < top_thickness");
assert(rebate_diameter >= hole_diameter, "rebate_diameter must be >= hole_diameter");
assert(head_diameter >= hole_diameter, "head_diameter must be >= hole_diameter");
assert(head_recess != "rebate" || rebate_depth < top_thickness,
       "rebate_depth must be < top_thickness (no material left under the head)");
assert(depth > 0 && pitch > 0 && top_thickness > 0, "depth/pitch/top_thickness must be > 0");

// Corrugated-sheet top surface (midline at z = 0). A trough sits at the panel
// centre, so crests fall symmetrically on either side -- that is where the
// screws go and where the wall above is thinnest.
function iron_z(x)  = -amp * cos(360 * (x - cx - phase) / pitch);
// Panel underside = sheet surface + seating clearance.
function under_z(x) = iron_z(x) + clearance;

// Crest (screw-line) X positions, expressed via integer index k.
function crest_x(k) = cx + phase + pitch * (0.5 + k);
function crest_k(x) = round((x - cx - phase) / pitch - 0.5);
// Nearest crest to `target`, kept within [lo, hi] (steps inward if it falls
// off the panel edge).
function snap_crest(target, lo, hi) =
    let (k = crest_k(target), c = crest_x(k))
        c < lo ? crest_x(k + 1) : (c > hi ? crest_x(k - 1) : c);

echo(str("Overall size (mm): ", panel_width, " x ", panel_length, " x ",
         z_top - z_bot_min));
echo(str("Crests (screw lines) within panel, X = ",
         [ for (k = [crest_k(0) : crest_k(panel_width)])
             if (crest_x(k) >= 0 && crest_x(k) <= panel_width) crest_x(k) ]));

// --- Footprint (rounded rectangle, X:[0,W] Y:[-L,0]) --------------------- //
module footprint2d(inset = 0) {
    r = corner_radius - inset;
    translate([corner_radius, -(panel_length - corner_radius)])
        offset(r) offset(-inset)
            square([panel_width - 2 * corner_radius,
                    panel_length - 2 * corner_radius]);
}

// --- Wavy body: flat top, sinusoidal underside ------------------------- //
module panel_body() {
    n = max(2, ceil(panel_width / profile_step));
    bottom = [ for (i = [0 : n]) let (x = panel_width * i / n) [x, under_z(x)] ];
    rotate([90, 0, 0])
        linear_extrude(panel_length)
            polygon(concat(bottom, [[panel_width, z_top], [0, z_top]]));
}

// --- Mask that rounds the vertical edges and chamfers the top ----------- //
module footprint_mask() {
    zb = z_bot_min - 1;
    if (top_chamfer > 0) {
        union() {
            translate([0, 0, zb])
                linear_extrude(z_top - top_chamfer - zb) footprint2d();
            translate([0, 0, z_top - top_chamfer])
                hull() {
                    linear_extrude(0.01) footprint2d();
                    translate([0, 0, top_chamfer])
                        linear_extrude(0.01) footprint2d(top_chamfer);
                }
        }
    } else {
        translate([0, 0, zb]) linear_extrude(z_top - zb) footprint2d();
    }
}

// --- Bulk solid below the sinusoidal underside (a cutting blank) -------- //
module under_solid() {
    n = max(2, ceil(panel_width / profile_step));
    zlow = z_bot_min - 50;
    curve = [ for (i = [0 : n]) let (x = panel_width * i / n) [x, under_z(x)] ];
    rotate([90, 0, 0])
        linear_extrude(panel_length)
            polygon(concat([[0, zlow]], curve, [[panel_width, zlow]]));
}

// --- 45 deg chamfer right around the bottom edge, following the rounded
// footprint so the faces, the sinus curve AND the corner arcs are all bevelled.
// Built as a stack of thin slices: at height q above the underside, everything
// within (chamfer - q) of the footprint edge is removed. The union of slices
// approximates the 45 deg ramp; the under-blank makes each slice hug the wave.
module bottom_edge_chamfer() {
    c = bottom_chamfer;
    n = max(8, ceil(c / 0.1));   // slice count (~0.1 mm steps)
    zb = z_bot_min - 1;
    for (i = [0 : n - 1]) {
        q = c * (i + 0.5) / n;   // slice height above the underside
        w = c - q;               // edge band width at this height
        intersection() {
            translate([0, 0, q]) under_solid();             // blank below under_z + q
            translate([0, 0, zb])                           // perimeter band, width w
                linear_extrude(z_top - zb + 1)
                    difference() {
                        footprint2d();
                        footprint2d(w);
                    }
        }
    }
}

// --- One screw hole (shank + optional head recess), from the top down --- //
module screw_hole() {
    // Through shank.
    translate([0, 0, z_bot_min - 1])
        cylinder(h = z_top - z_bot_min + 2, d = hole_diameter);
    // Head recess.
    if (head_recess == "rebate") {
        translate([0, 0, z_top - rebate_depth])
            cylinder(h = rebate_depth + 0.01, d = rebate_diameter);
    } else if (head_recess == "chamfer") {
        cs_depth = (head_diameter - hole_diameter) / 2 / tan(countersink_angle / 2);
        translate([0, 0, z_top - cs_depth])
            cylinder(h = cs_depth + 0.01, d1 = hole_diameter, d2 = head_diameter);
    }
}

module screw_holes() {
    margin = head_diameter / 2 + 1;
    x1 = snap_holes_to_crests
        ? snap_crest(hole_inset_x, margin, panel_width - margin) : hole_inset_x;
    x2 = snap_holes_to_crests
        ? snap_crest(panel_width - hole_inset_x, margin, panel_width - margin)
        : panel_width - hole_inset_x;
    for (x = [x1, x2], y = [-hole_inset_y, -(panel_length - hole_inset_y)])
        translate([x, y, 0]) screw_hole();
}

// --- Assembly ----------------------------------------------------------- //
module sinus_panel() {
    difference() {
        intersection() {
            panel_body();
            footprint_mask();
        }
        screw_holes();
        if (bottom_chamfer > 0) bottom_edge_chamfer();
    }
}

// Centre the part on the origin for tidy previews and printing.
translate([-cx, panel_length / 2, 0]) sinus_panel();
