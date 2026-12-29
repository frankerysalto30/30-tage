#!/bin/sh
# Laesst die Testprogramme laufen, bis zu vier gleichzeitig (GLEICHZEITIG=2 fuer weniger).
#   sh werkzeuge/pruefen.sh                alle
#   sh werkzeuge/pruefen.sh etappe5 koop   nur diese
# Protokolle liegen in bau/pruefung. Rueckgabe 0 = alles bestanden.
cd "$(dirname "$0")/.." || exit 1
mkdir -p bau/pruefung; touch bau/.gdignore
[ $# -eq 0 ] && set -- etappe1 etappe2 etappe3 etappe4 etappe5 etappe6 etappe7 etappe8 etappe9 treffpunkt lobby koop
export SPIEL_TEST=1
printf '%s\n' "$@" | xargs -P "${GLEICHZEITIG:-4}" -I{} sh -c '
  W=""; case {} in koop|lobby|treffpunkt) command -v flock >/dev/null && W="flock bau/pruefung/anschluss.lock";; esac   # alle drei brauchen denselben Port
  XDG_DATA_HOME="$PWD/bau/pruefung/daten_{}" $W timeout 300 godot --headless --path . -s werkzeuge/test_{}.gd > bau/pruefung/{}.txt 2>&1; e=$?
  grep -qE "SCRIPT ERROR|Parse Error|Compile Error" bau/pruefung/{}.txt && e=9   # sonst gilt ein Skript, das gar nicht laedt, als bestanden
  if [ $e -eq 0 ]; then echo "{}: bestanden"; else echo "{}: FEHLER ($e), siehe bau/pruefung/{}.txt"; grep -E "FEHLER|SCRIPT ERROR" bau/pruefung/{}.txt | head -8; exit 1; fi'
