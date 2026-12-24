# 30 Tage – Etappe 1

Godot 4.7.2 (Standard, nicht .NET). Projekt oeffnen: Godot starten, "Importieren", `project.godot` in diesem Ordner waehlen, dann F5.

- `szenen/raum.tscn` – der Raum. Koffer lassen sich anklicken, verschieben und rechts im Inspektor umstellen (Art, Farbe, Steht).
- `skripte/beute.gd` – alle Gegenstaende und was in welchem Koffer liegen kann.
- `skripte/spieler.gd` – Tempo, Sprung, Reichweite stehen ganz oben.
- `werkzeuge/` – erzeugt Texturen, Modelle und den Raum neu. Achtung: `2_raum.gd` ueberschreibt Aenderungen an `raum.tscn`.
- Test: `godot --headless --path . -s werkzeuge/test_etappe1.gd`

Alle Modelle, Texturen und Geraeusche sind selbst erzeugt. Schrift: Inter (siehe `schriften/LIZENZ-Inter.txt`).
Fuer den Koop vorbereitet: Koffer geben Beute nur ueber `entnehmen()`/`hineinlegen()` ab, jede Figur hat ein eigenes `Inventar`.
