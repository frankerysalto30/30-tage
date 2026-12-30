# Technik

Welche Datei wofür da ist, steht im [README](../README.md). Hier steht, wie man arbeitet und worüber man stolpert.

## Einrichten
- **Godot 4.7.2** (Standard, nicht .NET) als Befehl `godot`. Genau diese Version, sonst ändert Godot viele Dateien. Download und Prüfsumme stehen in `.github/workflows/version.yml`.
- Nach dem Klonen einmal `godot --headless --path . --import`. Der Ordner `.godot` ist nicht im Repository.
- Nur zum Neuerzeugen von Inhalten: Python 3 mit numpy und Pillow, Blender 4.0. Alle fertigen Texturen, Modelle und Töne liegen im Repository.

## Befehle
| Zweck | Befehl |
|---|---|
| Alle Tests | `sh werkzeuge/pruefen.sh` |
| Einzelne Tests | `sh werkzeuge/pruefen.sh etappe5 koop` |
| Bilder aus dem Spiel | `sh werkzeuge/fotos.sh halle vorfeld`, Ergebnis in `bau/fotos` |
| Karte neu bauen | `godot --headless --path . -s werkzeuge/2_raum.gd` („gespeichert: 0“ heißt gelungen) |
| Nach neuen Texturen, Modellen, Tönen | `sh werkzeuge/neu_einlesen.sh`, bei Modellen in der Karte danach `2_raum.gd` |
| Alles neu erzeugen | `sh werkzeuge/alles_bauen.sh` (dauert lange, selten nötig) |

Die Befehle sind für Linux. Unter Windows laufen sie in Git Bash, falls `godot` im Suchpfad liegt (nicht ausprobiert).

## Veröffentlichen
Push auf `main` → GitHub testet, baut für Windows, veröffentlicht als `v<Nummer>` → der Starter lädt es. Der Commit-Titel wird zum Text der Version, zum Beispiel `Version 9: …`. Schlägt ein Test fehl, erscheint nichts. Ein neues Testprogramm muss in `version.yml` **und** `werkzeuge/pruefen.sh` stehen.
Änderungen nur an Markdown-Dateien und `docs/` lösen keinen Bau aus. Wer nur Werkzeuge ändert, schreibt `[skip ci]` in den Commit.

## Aufbau
- **Die Karte entsteht aus Code:** `werkzeuge/2_raum.gd` schreibt `szenen/raum.tscn`. Änderungen an der Szene von Hand gehen beim nächsten Lauf verloren, also im Skript ändern.
- **Materialien** ebenso: `werkzeuge/1_materialien.gd` schreibt `materialien/*.tres`. Die `.gdshader` sind von Hand geschrieben.
- **Feste Orte** (Posten, Verstecke, Ereignisse) stehen als Koordinaten in `raum.gd`, `ereignisse.gd`, `hund.gd` und in den Tests. Wer etwas Großes aufstellt, sucht dort nach Punkten an derselben Stelle.
- **Physik-Ebenen:** 1 Welt, 2 Gegenstände, 4 Spieler, 8 nur benutzbar, 16 Gegner, 32 Türen.
- **Benutzbare Dinge** haben `hinweis(sp)`, `dauer()`, `beginnt()`, `benutzen(sp)`, `zweit(sp)`, `zerlegen(sp)`. Beginnt der Hinweis mit `!`, geht es gerade nicht.

### Zusammen spielen und Speichern
Der Host entscheidet. Allein läuft derselbe Weg. Jede neue Funktion muss so gebaut werden:
- `Netz.bitte(objekt, "nimm", [..])` ruft beim Host `objekt.host_nimm(id, ..)` auf.
- `Netz.stand(objekt)` schickt `merken()` an alle, dort läuft `erinnern()`. Dinge in der Gruppe `merkbar` werden so auch gespeichert.
- `Netz.erzeuge(typ, art, ort, dreh, extra)` und `Netz.entferne(ding)` für Dinge, die erst im Spiel entstehen. Neue Typen in `raum.gd`, Funktion `dyn`.
- `Netz.zeige("name", [..])` ruft bei allen `raum.zeige_name(..)` auf, für Töne und Effekte.
- `Netz.an(id, "name", [..])` ruft bei einer Figur `netz_name(..)` auf, `Netz.melde(text)` schreibt allen eine Meldung.
- Bei Änderungen, die alte Spielstände unbrauchbar machen: `FORMAT` in `netz.gd` erhöhen.

### Beitritt per Code
Ablauf in `treffpunkt.gd` und `netz.gd`:
1. Der Host würfelt acht Zeichen. Daraus entstehen Kanalname und Schlüssel.
2. Beide erfragen per STUN, unter welcher Adresse ihr Router sie nach außen zeigt (UDP 24630).
3. Sie tauschen die Adressen verschlüsselt über ntfy-Dienste aus (`DIENSTE`, einer genügt). Es ist kein Konto und kein Zugangsschlüssel nötig.
4. Beide schicken einander kleine Pakete, bis die Router die Verbindung durchlassen. Danach läuft alles direkt zwischen den Rechnern. UPnP bleibt als zweiter Weg.

`SPIEL_TREFF` und `SPIEL_STUN` ersetzen die Dienste im Test. `werkzeuge/test_treffpunkt.sh` baut zwei Router nach (braucht root, `ip`, `iptables`), `RANDOM_B=1` stellt den schwierigsten Routertyp ein, an dem der Beitritt erwartungsgemäß scheitert.

## Prüfen
- `koop` und `treffpunkt` brauchen denselben Port. `pruefen.sh` lässt sie nacheinander laufen; daneben kein Spiel offen haben.
- `SPIEL_TEST=1` schaltet Zufallsereignisse und die gespeicherte Figur aus. `pruefen.sh` setzt es und gibt jedem Test einen eigenen Datenordner.
- Neue Funktionen brauchen eigene Prüfungen, am besten ein neues `test_etappe9.gd` nach dem Muster von `test_etappe8.gd`.
- Was man sieht, auch ansehen: Bilder machen und wirklich betrachten.
- Harmlos: Meldungen über nicht freigegebene Objekte beim Beenden und `Parameter "material" is null` in Läufen ohne Bildschirm.
- Ohne Grafikkarte ist das Fotografieren langsam. Höchstens zwei Läufe mit Bild gleichzeitig, sonst reicht der Speicher womöglich nicht.

## Fallen
- Skripte, die mit `-s` starten, dürfen Klassen, die `Netz`, `Profil` oder `Einstellungen` benutzen, nicht direkt nennen. Mit `load("res://…")` holen.
- `:=` scheitert, wenn der Wert keinen bekannten Typ hat. Dann Typ hinschreiben oder `=` benutzen.
- In einer Zeile wie `if a: b; c` gehört alles nach dem Doppelpunkt zur Bedingung.
- Eine Zeile `if a: if b: c` oder `elif a: for …: if b: c` nie direkt vor `else` stellen: Das `else` gehört dann zum **inneren** `if`. So verschluckte die Anzeige einmal alle Tasten.
- Bilder, die man in `_draw` zeichnet, müssen irgendwo gespeichert bleiben (`Beute.symbol` merkt sie sich), sonst erscheint eine weiße Fläche.
- Lichter nicht im Takt der Bilder zufällig heller und dunkler machen. Das war das Flackern bis v9.
- Verdecker (`_verdecker` in `2_raum.gd`) etwas kleiner als die Wand lassen. Spiegelungen (SSR) nur auf der hohen Grafikstufe.
- Neue Bauteile und Gegenstände brauchen ein Bild: `NUR=parka,bau_sessel xvfb-run -a godot --path . -s werkzeuge/3_symbole.gd --windowed`.
- `feuertonne.gd` hat keinen `class_name`, als Typ also `Node3D` benutzen.
- Die Uhrzeit geht als „unreliable“ an die Gäste und kann verspätet ankommen. Wer in einem Test `stunde` verstellt, wartet, bis der Gast sie hat (siehe `test_koop.gd`).
- Lädt ein Skript gar nicht, endet Godot trotzdem mit 0. `pruefen.sh` sucht deshalb nach „Parse Error“, GitHub tut das noch nicht.
- `toene_erzeugen.py` und `3_symbole.gd` erzeugen auch bestehende Dateien leicht anders. Unbeteiligte danach mit `git checkout -- <datei>` zurückholen.
- Der Keller liegt etwa auf Höhe -3,4, das Erdgeschoss auf 0, die Lounge auf 4, die Towerkanzel auf 9,25. Vieles prüft die Höhe, um Stockwerke zu trennen.
- Der Hund kommt nicht über das Gepäckband und springt deshalb, wenn er feststeckt.
- Poly Haven: `werkzeuge/scans_liste.py` nennt die Scans, `scans_holen.py` lädt sie. Für die Anfragen einen allgemeinen Programmnamen benutzen, keine persönlichen Angaben.

## Schreibstil im Code
Deutsch, kurze Namen, dichte Zeilen, ein Kommentar dort, wo das Warum nicht klar ist. Bezeichner ohne Umlaute, Texte für Spieler mit Umlauten.

## Beutezüge und Wegberechnung
- `raum.gd` prüft auf dem Host zweimal pro Sekunde, ob eine Wache aufbrechen oder Vorräte übernehmen kann. Die Lager sind normale synchronisierte Kisten. `Gegner.mehr` enthält auch unterwegs die gestohlene Ware und wird mitgesichert. Ein laufender Auftrag wird beim Neuladen nicht fortgesetzt.
- Die Bistrostühle in der Ladenzeile sind bei der Wegberechnung eigene Hindernisse. Eine kleinere maximale Stufenhöhe unterbricht die Verbindung zum Gepäckkeller.
- Bei raschen Szenenwechseln die asynchrone Wegberechnung abwarten, siehe `test_etappe2.gd`. Sonst kann Godot nach Abschluss der Prüfungen beim Aufräumen abstürzen.

## Kämpfe bei Beutezügen
- `raum.gd` wählt die Wache und beendet das Duell. `gegner.gd` führt beim Host den Zustand DUELL mit eigenem Rivalen. Die Angriffe nutzen die bestehenden Netzmeldungen für Schüsse, Hiebe und Treffer. Bei Tod durch einen Rivalen unterdrückt die Kennung -1 die Gutschrift für Aufträge und Erfolge.
- Die Verletzung wird im vorhandenen Zahlenfeld übertragen, Bit 256 bei Gegnern und Bit 64 bei Spielern. Beim Lesen des Argwohns nur die vier Bits ab Bit 16 berücksichtigen.
- `Ton.raumklang` legt Effektkanäle einmalig nach Bedarf an. Der Strahl zur Kamera verwendet Ebenen 1 und 32. Die KI hört weiterhin gemäß ihren eigenen Regeln.

## Aufhelfen, Kisten und Grafik
- Für den Host selbst existiert auf seiner Seite kein Mitspieler-Knoten. Die Bitte zum Aufhelfen geht an den Raum. Dort werden beide IDs aufgelöst und Zustand und Entfernung geprüft.
- Behaelter.inhalt zählt bei Munition Packungen. Das optionale Feld rest speichert die Schusszahl der letzten angebrochenen Packung jeder Sorte. Ohne dieses Feld sind alle Packungen voll. Für Anzeige und Einzelübertragung schusszahl verwenden. Bei Alles nehmen den Rest separat gutschreiben.
- Raum trennt beim Start die sichtbaren Bodenplatten und Wandabschlüsse. Bei neuer Hallengeometrie die Kante z = 9,15 nachmessen. Ruhiges Bild schaltet unter anderem Verdeckung, Nachschärfung, Bildschirmraum-Effekte und Schatten der Notlampen aus. Das kann die Bildrate verändern.

## Anzeige und Handhaltung
- Die Minikarte nutzt die oberen 228 von 264 Einheiten für den Lageplan. Für die Spielerposition und die Richtung zum Kartenrand immer Karte._mitte() verwenden. Auf der großen Karte bleiben Projektion und Klickposition unverändert.
- HUD._pruefe_ziele prüft alle Ziele, zeigt aber nur die ersten beiden offenen. Die komplette Liste entsteht in _lies_auftraege. Rucksack und Bauansicht begrenzen die Vergrößerung für die breiten Fenster auf 100 Prozent.
- Haende.ding misst die Teilmodelle relativ zum Objekt. _halten leitet den Mittelpunkt nach der Armberechnung aus dem Handgelenk ab. Die Lampe liegt längs zur Blickrichtung. Dünne Etuis und runde Dosen brauchen verschiedene Abstände zu den Fingern. Beim Wechsel die Fingerpose zurücksetzen.

## Materialsuche und Rettungsanzeige
- Bauen.vorgemerkt ist ein persönliches Ziel im optionalen Feld bauziel. Es bleibt beim Abbruch der Platzierung erhalten. Baupläne und Rezepte haben derzeit unterschiedliche Schlüssel. Preisnachlass und Lagerreichweite kommen aus derselben Rechnung wie beim Bezahlen.
- Der Helfer meldet in Spieler.lage optional Ziel-ID und Prozentwert. Wer liegt, sendet stattdessen die Restsekunden. Die ersten fünf Felder bleiben gleich. Mitspieler.lage setzt ausbleibende Zusatzwerte zurück. Die Anzeige allein bewirkt keine Wiederbelebung. Der Host prüft die Aktion weiter in Raum.host_aufhelfen.
- Beim Umfallen laufende Angriffe und das Nachladen abbrechen, bevor die Waffe verschwindet. Sonst greift der nächste Frame auf die Nachladezeit der Faust zu.

## Koffertest
Bei „Alles nehmen“ können sämtliche Funde ans Kleidungsmodell oder in den Munitionsvorrat wandern. Ein weiterhin leerer Rucksack ist dann korrekt. Vor und nach R je Sorte zählen, einschließlich Kofferresten, angezogener Kleidung und Patronen. Zusätzlich prüfen, dass wirklich Beute entnommen wurde.

## Hinweise vom 29. Dezember 2026

- Die Szenenänderungen in terminal.gd und nebenbereiche.gd werden vor der Beuteverteilung aufgebaut. Behälternamen sind Teil des Speicherpfads. Die Kellerwand wird für die Verbindung nach P2 in zwei Teile geteilt. Für alle Kisten prüft etappe3 die Erreichbarkeit über das Wegenetz.
- Beim schnellen Rundenwechsel gab es unter Linux nach dem Lobby-Test vereinzelt einen Prozessabbruch trotz null Spielfehlern. Seit Stand 23 wird das erste Netz beim Laden synchron berechnet. Umbauten bleiben asynchron. Drei lokale Wiederholungen mit der Änderung waren erfolgreich. Die genaue Ursache ist unbestätigt.
- In der Positionsmeldung sind 128, 256 und 512 Kleidungsmerkmale und 1024 eine schwere Last. Der optionale Eintrag 8 enthält das Materialziel. Beide Rechner sollten denselben Build haben. Der Koop-Test ab Stand 25 prüft zusätzlich Behandlung, Materialbedarf, gemeinsames Tragen und Ziehen.
- Der GitHub-Lauf 19 stoppte im Speichertest. Der gleiche Test lief mit dem Folgestand erfolgreich durch. Lauf 20 enthält die Änderungen aus 19. Ab 24 merkt sich der Host zusätzlich anstehende Ereignisse. Alte Speicherstände verwenden Vorgaben.

## Stände 26 bis 35

- Spielstände bleiben bei Format 2. Beim Speichern wird die neue Datei vor dem Ersetzen eingelesen. Die vorige gültige Datei bleibt als spielstand.dat.vorher erhalten. Beim regulären Löschen werden auch Reserve und temporäre Datei entfernt. Das Startmenü meldet den Rückgriff auf die Kopie.
- Elin ist ein fester, merkbarer Knoten. Auf älteren Spielständen ohne den Knoten wird der Begegnungstag beim Laden geprüft. Der Host entscheidet über Hilfe und Verbrauch des Schutzes. Reisezeit und Dialoge werden auf kurze Runden umgerechnet.
- Beim Handel im Test die Bezahlung ins Inventar legen. Kleidung über netz_bekommen kann direkt angezogen werden. Bei der Prüfung der Belohnung auch angezogene Kleidung mitzählen.
- Beim Verlassen die alte Runde vor dem Trennen der Verweise deaktivieren. Eine bereits vorgemerkte Kartenzeichnung kann später eintreffen. Prüfprotokolle auch nach der Ergebniszeile auf Skriptfehler kontrollieren.
- test_etappe9.gd prüft Uhr, Tagesereignisse, Rettungsfenster, Spielstände und Wiederherstellung. Kampf, Hunger und Laufwege werden dabei nicht 30 Tage lang in Echtzeit gespielt. test_koop.gd prüft unter anderem die Versorgung am Gate durch den Gast.

## Stände 36 bis 45

- Die zusätzlichen Felder der Spielerlage sind optional. Bit 4096 zeigt angehobene Verletzte, 8192 das Anlegen eines Verbands und 16384 den Träger. Feld 9 ist der relative Pfad bei gemeinsamer Arbeit. Der Host prüft Distanz und Sichtlinie vor Bergung und Wurf.
- Die Sturmabschnitte wechseln in der langen Runde an Tag 6, 11, 16, 21, 26 und 30. Kurze Runden skalieren die Tage. Schäden, Lagerwechsel, Ruf und Teamstatistik liegen in merkbaren Knoten.
- Marits elf Funksprüche sind lokal als Ogg-Dateien enthalten. Ohne Stimme bleiben die Texte erhalten. Bei der Kopfhörerprobe im Windows-Build auf das Verhältnis zwischen Sprache, Musik und Wind achten.
- Für den Praxistest die Rollen tauschen. G gezielt auf einen stehenden Partner richten, Umschalt und E beim Bergen halten. An einem vereisten Tor gemeinsam E halten. Ein zweites Mal mit anderem Gastgeber prüfen.
- Der Test mit dem Raumcode kann unter gleichzeitiger Last die Verbindung verlieren. Bei einem Abbruch das Protokoll behalten und das Programm über sh werkzeuge/pruefen.sh treffpunkt einzeln wiederholen. Die automatische Veröffentlichung führt die Programme hintereinander aus.

## Griffe und Terminallicht ab V46

In `haende.gd` bestimmt `ding()` die Abmessungen im lokalen Raum des Modells und richtet die breite Seite zum Spieler aus. `_umfassen()` setzt beim Wechsel die Fingergelenke. Beim Prüfen flacher Gegenstände die Modellrotation mit `_ausrichtung.inverse()` herausrechnen. Im Skelett zeigt +Z nach vorn. Die Taschenlampe hat eine eigene Ausrichtung. Batterie, Kanister und Enteiser verwenden `_tragen()`. Die Waffen sitzen am erreichbaren rechten Handgelenk. Bei Modellwechseln die Griffpunkte in `GRIFFE` und die linke Auflage in `_zeichne()` prüfen.

Die Fensterreflexe in `boden.gdshader` berechnen sich aus Blickrichtung, Feuchte, Tageslicht und Fenstermaßen der Gepäckhalle. Bei Umbauten die Glasfront bei z = −9 und das Raster von 2,6 m abgleichen. `ankunft.gd` erzeugt das Wandbild und die weichen Bodenschatten. Die Vergleichsbilder zeigen Godot 4.7.2 unter Linux im Kompatibilitätsmodus, die Halle ohne dynamische Schatten und die Handmodelle vor neutralem Hintergrund.

## Wetter und Handbewegungen ab V47

- Der Tageshimmel in `kueste.gdshader` nutzt die Blickrichtung und eine kachelbare Rauschtextur. Die Berge sind Teil des Himmels und haben keine Kollision. Der Sturmwert geht begrenzt auf 0 bis 1 in die Darstellung ein. Die Nacht mit Polarlicht verwendet weiter ihren eigenen Himmel.
- Die sechs Teilflächen von `modelle/flugzeug.glb` werden in `ankunft.gd` für die Lackierung ausgewertet. Für die Schattierung im Schnee bei einem Umbau auch Position (−3, 0, −31) und Drehung (14 Grad) in `schnee.gdshader` anpassen.
- `haende.gd` berechnet zuerst die Stützpose, dann die freie Hand und löst den Ellenbogen für den interpolierten Zielpunkt. Bei schweren Gegenständen beginnt das Lösen nach dem Absenken. Die Flaschenmodelle verwenden Teilflächen 0 für den Körper, 1 für den Deckel und 2 für das Etikett. Der separate Deckel bleibt auf die Egoansicht beschränkt. Keine neuen Netzwerkdaten oder Änderungen an der Inventarlogik.

## Terminalausstattung ab V48

- `ankunft.gd` erzeugt `Innenraum` unterhalb von `Ankunft`. Die statischen Ergänzungen in `skripte/innenraum.gd` haben keine Kollisionskörper. Die Anzeigen dienen der Atmosphäre. Sie verwenden keine Live-Flugdaten. Schalternummern bleiben bei Stromausfall stehen, die Ziele, Statusfelder und Leuchtflächen gehören zu `strom_sichtbar`. Die zusätzlichen Lichtquellen verwenden `strom`, Entfernungsausblendung und keine Schattenkarten.
- Bei Modellwechseln in `_moebel()` die Teilflächen prüfen. `_bezug()` beschränkt sich auf importierte ArrayMeshes, damit Schattenflächen ihre Transparenz behalten. Die Schalterfronten nutzen `lamellen.gdshader`. Für mittig angelegte Wandplatten den Ursprung um eine halbe Höhe verschieben. Steinflächen und Linien vor den Schaltern liegen in `boden.gdshader` in Weltkoordinaten.
- Die Bilder unter `docs/bilder/v48_*` vergleichen dieselbe jeweilige Kameraposition um 10 Uhr bei freiem Himmel im Linux-Kompatibilitätsrenderer ohne dynamische Schatten. Der letzte Check-in-Ausschnitt zeigt den ausgeschalteten Strom bei identischem Tageslicht.

## Werkhallen ab V49

- `skripte/werkhallen.gd` hängt unter `Ankunft/Innenraum`. Die Tafel liest in Kameranähe alle 0,45 Sekunden die bestehenden Felder der Maschine, `reichweite()`, `Welt.AUGE` und `fenster_tag()`. Die Reichweite kann sich durch Gepäck der Mitspieler ändern. Der Wartungsstand braucht keine eigenen Netzwerk- oder Speicherdaten.
- Die Regalnamen Schwerlastregal bis Schwerlastregal12 bestimmen Reihe und Fach. Bei einem Umbau auch die Bodenmarkierungen im Shader `hallenboden.gdshader` prüfen. Der Schiebetorlack folgt den Torflügeln. Die Zarge ist fest. Der Lack der Maschine betrifft nur die ersten zwei Oberflächen des siebenteiligen Flugzeugmeshs. Die Propeller bleiben separat.
- Die Bodenschatten folgen der Maschine und verschwinden beim Abheben anhand der lokalen Höhe und Neigung. Die Kontrollbilder zeigen Linux im Kompatibilitätsmodus ohne dynamische Schatten. Für die Aufnahmen wurde das Sturmauge auf Tag 1 gesetzt. Die zweite Aufnahme der Tafel demonstriert einen teilweise reparierten und betankten Zustand.
