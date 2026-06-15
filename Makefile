OPENSCAD ?= "/Applications/OpenSCAD (2026.04.26 Snapshot).app/Contents/MacOS/OpenSCAD"
SRC       = sinus-panel.scad
STL       = sinus-panel.stl
PREVIEWS  = preview-iso.png preview-front.png preview-bottom.png

.PHONY: all stl previews clean

all: stl previews

## stl: render the printable STL
stl: $(STL)

$(STL): $(SRC)
	$(OPENSCAD) -o $@ $<

## previews: render isometric, front-elevation and underside images
previews: $(PREVIEWS)

# Isometric three-quarter view (matches the product photo).
preview-iso.png: $(SRC)
	$(OPENSCAD) -o $@ --render --imgsize 1200,900 \
		--camera 0,0,0,62,0,25,430 --colorscheme Tomorrow $<

# Front elevation, orthographic — shows the pure sine profile.
preview-front.png: $(SRC)
	$(OPENSCAD) -o $@ --render --imgsize 1200,500 \
		--camera 0,0,0,90,0,0,250 --projection o --colorscheme Tomorrow $<

# Underside, showing the corrugation that nests onto the sheet.
preview-bottom.png: $(SRC)
	$(OPENSCAD) -o $@ --render --imgsize 1200,900 \
		--camera 0,0,0,235,0,25,430 --colorscheme Tomorrow $<

## clean: remove rendered output
clean:
	rm -f $(STL) $(PREVIEWS)
