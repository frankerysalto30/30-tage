#!/bin/sh
# Fotografiert Orte im Spiel nach bau/fotos.
#   sh werkzeuge/fotos.sh halle vorfeld    ohne Namen: alle Orte, sie stehen in fotos.gd
# STUNDE=21 Nacht, HUD=1 mit Anzeige, STUFE=0 bis 2 Grafik. Ohne Bildschirm wird xvfb-run benutzt.
cd "$(dirname "$0")/.." || exit 1
mkdir -p bau/fotos; touch bau/.gdignore
NUR=$(echo "$*" | tr ' ' ','); if [ -n "$NUR" ]; then export NUR; else unset NUR; fi
set -- godot --path . -s werkzeuge/fotos.gd --windowed --resolution 960x540
[ -z "$DISPLAY" ] && command -v xvfb-run >/dev/null && set -- xvfb-run -a -s "-screen 0 1280x720x24" "$@"
"$@" 2>&1 | grep -E "Zeichen|SCRIPT|Wege nach"
