# 30 Tage

Koop-Survival am eingeschneiten Flughafen. Prototyp, Stand: Etappe 2 (ein Tag überleben, noch allein).

**Spielen (Windows):** [Starter herunterladen](https://github.com/frankerysalto30/30-tage/releases/latest/download/30Tage_Starter.zip), entpacken, `30Tage.exe` starten. Der Starter holt sich bei jedem Start die neueste Version.

## Entwickeln


Godot 4.7.2 (Standard, nicht .NET). Projekt oeffnen: Godot starten, "Importieren", `project.godot` in diesem Ordner waehlen, dann F5.

- `szenen/raum.tscn` – der Raum. Koffer lassen sich anklicken, verschieben und rechts im Inspektor umstellen (Art, Farbe, Steht).
- `skripte/beute.gd` – alle Gegenstaende und was in welchem Koffer liegen kann.
- `skripte/spieler.gd` – Tempo, Sprung, Reichweite stehen ganz oben.
- `skripte/welt.gd` – Uhr, Temperatur, Tageslicht. Tageslaenge: `SEKUNDEN_PRO_STUNDE`.
- `skripte/zustand.gd` – Hunger, Waerme, Gesundheit (alle Raten oben).
- `skripte/bauwerk.gd` – Bauplaene und Kosten. `feuertonne.gd` – Brennstoff und Brenndauer.
- `skripte/zerlegbar.gd` – was Moebel beim Zerlegen ergeben.
- `werkzeuge/` – erzeugt Texturen, Modelle und den Raum neu. Achtung: `2_raum.gd` ueberschreibt Aenderungen an `raum.tscn`.
- Test: `godot --headless --path . -s werkzeuge/test_etappe1.gd` und `test_etappe2.gd` (rechnet auch die Schwierigkeit durch)

Alle Modelle, Texturen und Geraeusche sind selbst erzeugt. Schrift: Inter (siehe `schriften/LIZENZ-Inter.txt`).
Fuer den Koop vorbereitet: Koffer geben Beute nur ueber `entnehmen()`/`hineinlegen()` ab, jede Figur hat ein eigenes `Inventar`.

## Neue Version
Jede Änderung auf `main` wird von GitHub getestet, gebaut und als Release veröffentlicht (`.github/workflows/version.yml`). Schlägt ein Test fehl, erscheint keine neue Version. Der Starter liegt in `starter/`, die Download-Adresse steht dort oben in `starter.gd` (`QUELLE`).
Lizenzen von Engine und Schrift: `LIZENZEN.txt`.
