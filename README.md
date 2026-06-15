# Sine-wave mounting panel for corrugated iron

A parametric, flat-topped mounting pad whose underside is sinusoidally
corrugated so it nests onto standard corrugated-iron ("sinus" profile)
roofing or cladding. Four countersunk screws fasten it down through the sheet
crests; the flat top is a clean surface to bolt a bracket, antenna foot,
conduit saddle, sign, etc. onto a corrugated roof or wall.

![Isometric view](preview-iso.png)

The underside crests (where the wall is thinnest) sit on the sheet ridges, and
the screw holes snap onto those crests so each screw bites the ridge over a
purlin. The troughs nest down into the sheet valleys.

| ![Front profile](preview-front.png) | ![Underside](preview-bottom.png) |
|:---:|:---:|
| Sine profile (front elevation) | Corrugated underside |

## Dimensions

Defaults give a 152 × 100 × 21 mm pad spanning two corrugation pitches, with
the four #10 Tek holes landing on the two ridges:

| Property | Default | Notes |
|---|---|---|
| Footprint | 152 × 100 mm | `panel_width` × `panel_length` |
| Pitch | 76 mm | standard corrugated iron, crest-to-crest |
| Depth | 16 mm | standard corrugated iron, crest-to-trough |
| Top plate | 5 mm | solid wall above the crests |
| Screw holes | 4 × #10 Tek | 5.5 mm shank, 11 × 2.5 mm rebate, snapped to crests |

## Parameters

All parameters are exposed to the OpenSCAD Customizer (grouped into *Panel*,
*Corrugation*, *Screw holes*, *Quality*). The important ones:

- **`panel_width` / `panel_length`** — footprint. `panel_width` runs *across*
  the corrugations (the sine profile), `panel_length` runs *along* the ridges.
- **`pitch` / `depth`** — the sheet's sinus profile to match. Measure your roof
  crest-to-crest and crest-to-trough, or use the 76 / 16 mm standard.
- **`phase`** — slides the wave along X to line crests/troughs up with the edges.
- **`clearance`** — seating gap added all over the underside (0.3 mm prints snug).
- **`top_thickness`**, **`corner_radius`**, **`top_chamfer`** — top-plate look.
- **`bottom_chamfer`** — chamfer right around the bottom edge where the side
  walls meet the underside, following the rounded footprint so the faces, the
  sinus curve and the corner arcs are all bevelled, matching `top_chamfer`
  (0 = sharp).
- **`hole_diameter`** — shank / through-hole (5.5 mm clears a #10 Tek).
- **`head_recess`** — `rebate` (flat counterbore for a Tek hex/washer head,
  the default), `chamfer` (conical countersink), or `none`.
  `rebate_diameter` / `rebate_depth` size the counterbore; `head_diameter` /
  `countersink_angle` size the chamfer.
- **`hole_inset_x` / `hole_inset_y`** — hole positions; X snaps to the nearest
  crest when **`snap_holes_to_crests`** is on (recommended for roof mounting,
  turn off for purely symmetric placement).

## Building

Requires [OpenSCAD](https://openscad.org) (a development snapshot renders much
faster than the 2021 release). No external libraries.

| Command | Purpose |
|---|---|
| `make` | Render the STL and preview images |
| `make stl` | Render `sinus-panel.stl` |
| `make previews` | Render the iso / front / underside PNGs |
| `make clean` | Remove rendered output |

If OpenSCAD isn't at the default path, override it:
`make OPENSCAD=/path/to/openscad`

## Printing

Print **flat top down on the bed** — the corrugated underside then faces up and
prints without support (the sine slope stays within a printable overhang at the
default 76 / 16 profile). PETG or ASA is a good choice for outdoor/roof use.
