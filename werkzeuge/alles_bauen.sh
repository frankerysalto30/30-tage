#!/bin/sh
# Erzeugt Texturen, Modelle, Materialien und den Raum neu (Linux; braucht python3 mit numpy/pillow, blender, godot)
cd "$(dirname "$0")/.." || exit 1
python3 werkzeuge/texturen_erzeugen.py
python3 werkzeuge/toene_erzeugen.py
blender -b -P werkzeuge/modelle_erzeugen.py | grep -E "^OK|Error"
blender -b -P werkzeuge/modelle_flughafen.py | grep -E "FERTIG|Error"
python3 werkzeuge/schilder_erzeugen.py
godot --headless --path . --import
godot --headless --path . -s werkzeuge/1_materialien.gd
python3 werkzeuge/importe_einstellen.py
godot --headless --path . --import
godot --headless --path . -s werkzeuge/2_raum.gd
