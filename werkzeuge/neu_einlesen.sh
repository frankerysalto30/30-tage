#!/bin/sh
# Nach neuen oder geaenderten Texturen, Modellen, Toenen oder Materialien: alles neu einlesen
cd "$(dirname "$0")/.." || exit 1
godot --headless --path . --import 2>&1 | grep -E "SCRIPT|Parse"
godot --headless --path . -s werkzeuge/1_materialien.gd 2>&1 | grep -E "SCRIPT"
python3 werkzeuge/importe_einstellen.py
godot --headless --path . --import 2>&1 | grep -E "SCRIPT|Parse" -A3
true
