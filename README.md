# 30 Tage

Koop-Survival am eingeschneiten Flughafen. In Arbeit. Allein oder mit bis zu vier Spielern: Koffer plündern, Basis bauen, drei rivalisierende Gruppen beklauen oder überrennen, ein kleines Flugzeug flottmachen und im Auge des Sturms abheben. Runden mit 3, 5, 10 oder 30 Tagen.

**Spielen (Windows):** [Starter herunterladen](https://github.com/frankerysalto30/30-tage/releases/latest/download/30Tage_Starter.zip), entpacken, `30Tage.exe` starten. Der Starter holt sich bei jedem Start die neueste Version.

## Mit einer KI weiterarbeiten

Jede KI beginnt mit [AGENTS.md](AGENTS.md). Zum Start genügt dieser Satz:

> Arbeite an https://github.com/frankerysalto30/30-tage weiter. Lies zuerst AGENTS.md und docs/STAND.md, sag mir kurz, wo wir stehen, und trage am Ende deinen Fortschritt ein.

[Aktueller Stand](docs/STAND.md) · [Entscheidungen](docs/ENTSCHEIDUNGEN.md) · [Konzept](docs/KONZEPT.md) · [Ideen](docs/IDEEN.md) · [Fortschrittsbuch](docs/FORTSCHRITT.md) · [Technik](docs/TECHNIK.md)

## Entwickeln


Godot 4.7.2 (Standard, nicht .NET). Projekt oeffnen: Godot starten, "Importieren", `project.godot` in diesem Ordner waehlen, dann F5.

- `szenen/raum.tscn` – der ganze Flughafen (gebaut von `werkzeuge/2_raum.gd`). Koffer lassen sich anklicken, verschieben und rechts im Inspektor umstellen (Art, Farbe, Steht).
- `skripte/beute.gd` – alle Gegenstaende und was in welchem Koffer liegen kann.
- `skripte/waffen.gd` – alle Waffen mit Schaden, Tempo, Laerm, Magazin.
- `skripte/bauwerk.gd` – Bauplaene und Rezepte zum Herstellen; `falle.gd`, `lagerkiste.gd`.
- `skripte/rucksack.gd` – Rucksack und Kisten, `kachel.gd` eine einzelne Kachel; `karte.gd` Karte, Minimap und Marken; `uhrfeld.gd` Tageszeit; `baufenster.gd` Bauen und Herstellen.
- `skripte/bauen.gd` – Vorschau, Einrasten, Material aus Kisten.
- `skripte/auftraege.gd` – alle Auftraege von Karin und Marit mit Belohnung.
- `skripte/tausch.gd` – Karins Angebote und die Waffenruhe; `abwurf.gd` das Versorgungspaket.
- `skripte/gegner.gd` – die drei Gruppen und die besonderen Gegner (RAENGE) und ihr Verhalten.
- `skripte/figuren.gd` – die acht Figuren und alle Staerken; `regeln.gd` – Schwierigkeit und besondere Umstaende einer Runde.
- `skripte/ereignisse.gd` – was an einzelnen Tagen passiert; `besucher.gd` Haendler, Verirrte und der Winker.
- `skripte/profil.gd` – Erfahrung und Erfolge, die ueber alle Runden bleiben.
- `skripte/hund.gd` – Bamse, der Hund; `hundekoerper.gd` bewegt ihn, das Fell ist `materialien/fell.gdshader`.
- `skripte/kochstelle.gd` – alle Gerichte; `lagerding.gd` Radio, Lichterkette, Darts und was ein Lager gemuetlich macht.
- `skripte/schneeraupe.gd` – der zweite Fluchtweg.
- `skripte/geschichte.gd` – alle Notizen und Funksprueche.
- `skripte/flugzeug.gd` – Teile, Kerosin, Reichweite, Abflug. `raum.gd` (LAGER, _verstecken) – wo Gruppen und Teile sind.
- `skripte/netz.gd` – zusammen spielen, Beitrittscode, Speichern. Oben steht, wie Dinge gemeinsam geaendert werden.
- `skripte/treffpunkt.gd` – bringt Host und Gast per Code übers Internet zusammen.
- `skripte/spieler.gd` – Tempo, Sprung, Reichweite stehen ganz oben.
- `skripte/welt.gd` – Uhr, Temperatur, Tageslicht. Tageslaenge: `SEKUNDEN_PRO_STUNDE`. Dort stehen auch die Bereiche (ORTE), ihre Vor- und Nachteile (LAGE) und wann sie zufrieren (FROST).
- `skripte/zustand.gd` – Hunger, Waerme, Gesundheit (alle Raten oben).
- `skripte/bauwerk.gd` – Bauplaene und Kosten. `feuertonne.gd` – Brennstoff und Brenndauer.
- `skripte/zerlegbar.gd` – was Moebel beim Zerlegen ergeben.
- `werkzeuge/` – erzeugt Texturen, Modelle und den Raum neu. Achtung: `2_raum.gd` ueberschreibt Aenderungen an `raum.tscn`.
- Test: `godot --headless --path . -s werkzeuge/test_etappe1.gd` `test_etappe2.gd` (rechnet auch die Schwierigkeit durch) `test_etappe3.gd` (Flughafen, Gruppen, Flucht) `test_etappe4.gd` (neue Waffen, Fallen, Tauschhandel, Versorgungspaket) `test_etappe5.gd` (Aufsaetze, Rucksack, Einrasten, Gegnertypen, Auftraege) `test_etappe6.gd` (Tower, Keller, Kabine, Lounge, Treppen, Frost) `test_etappe7.gd` (Figuren, Staerken, Regeln, Ereignisse, Erfolge, Einstellungen) `test_etappe8.gd` (Hund, Kochen, Lager, Darts, Schneeraupe) und `test_koop.gd` (startet zwei Spiele, die zusammen spielen), dazu `sh werkzeuge/test_treffpunkt.sh` (Beitritt per Code durch zwei nachgebaute Router)

Viele Oberflaechen und Gegenstaende sind Scans von Poly Haven (CC0, Liste in `werkzeuge/scans_liste.py`), der Rest und alle Geraeusche sind selbst erzeugt; die Menschen beruhen auf dem CC0-Grundkoerper von MakeHuman (`werkzeuge/figuren_erzeugen.py`). Schrift: Inter (siehe `schriften/LIZENZ-Inter.txt`).
Beim Zusammenspielen entscheidet der Host. Gemeinsame Dinge haben `host_…`-Funktionen und `merken()`/`erinnern()`; damit funktionieren Dazukommen und Speichern von selbst.

## Neue Version
Jede Änderung auf `main` wird von GitHub getestet, gebaut und als Release veröffentlicht (`.github/workflows/version.yml`). Schlägt ein Test fehl, erscheint keine neue Version. Der Starter liegt in `starter/`, die Download-Adresse steht dort oben in `starter.gd` (`QUELLE`).
Lizenzen von Engine und Schrift: `LIZENZEN.txt`.
