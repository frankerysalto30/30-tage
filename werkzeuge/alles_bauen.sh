#!/bin/sh
# Erzeugt Texturen, Modelle, Materialien und den Raum neu (Linux; braucht python3 mit numpy/pillow, blender, godot)
cd "$(dirname "$0")/.." || exit 1
python3 werkzeuge/texturen_erzeugen.py
python3 werkzeuge/toene_erzeugen.py
blender -b -P werkzeuge/modelle_erzeugen.py | grep -E "^OK|Error"
blender -b -P werkzeuge/modelle_flughafen.py | grep -E "FERTIG|Error"
blender -b -P werkzeuge/modelle_neu.py | grep -E "FERTIG|Error"
blender -b -P werkzeuge/modelle_orte.py | grep -E "FERTIG|Error"
blender -b -P werkzeuge/modelle_raupe.py | grep -E "FERTIG|Error"
blender -b -P werkzeuge/hund_erzeugen.py | grep -E "FERTIG|Error"
python3 werkzeuge/scans_holen.py   # laedt die CC0-Scans von Poly Haven
blender -b -P werkzeuge/scans_umwandeln.py | grep -E "FERTIG|Error"
python3 werkzeuge/flecken.py
python3 werkzeuge/schilder_erzeugen.py
godot --headless --path . --import
godot --headless --path . -s werkzeuge/1_materialien.gd
python3 werkzeuge/importe_einstellen.py
godot --headless --path . --import
godot --headless --path . -s werkzeuge/2_raum.gd
# Bilder der Gegenstaende (braucht einen Bildschirm, sonst xvfb-run davor)
godot --path . -s werkzeuge/3_symbole.gd --windowed
godot --headless --path . --import
