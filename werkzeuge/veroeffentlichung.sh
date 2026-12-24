#!/bin/sh
# Exportiert Spiel und Starter nach bau/hochladen. Aufruf: sh werkzeuge/veroeffentlichung.sh <Versionsnummer>
set -e
cd "$(dirname "$0")/.."
rm -rf bau && mkdir -p bau/hochladen bau/30Tage && touch bau/.gdignore
godot --headless --path . --export-release Windows "$PWD/bau/hochladen/30TageSpiel.exe"
godot --headless --path starter --export-release Windows "$PWD/bau/30Tage/30Tage.exe"
cp werkzeuge/zuerst_lesen.txt "bau/30Tage/ZUERST LESEN.txt"
cp LIZENZEN.txt bau/30Tage/
python3 - "$1" <<'P'
import hashlib, json, os, shutil, sys
d = "bau/hochladen/"
def info(n):
    b = open(d + n, "rb").read(); assert len(b) > 1_000_000, n
    return {"groesse": len(b), "sha256": hashlib.sha256(b).hexdigest()}
json.dump({"version": sys.argv[1], "dateien": {n: info(n) for n in ("30TageSpiel.exe", "30TageSpiel.pck")}}, open(d + "version.json", "w"), indent=1)
assert os.path.getsize("bau/30Tage/30Tage.pck") > 10_000
shutil.make_archive(d + "30Tage_Starter", "zip", "bau", "30Tage")
P
ls -la bau/hochladen
