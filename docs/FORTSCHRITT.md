# Fortschrittsbuch

Neueste Einträge oben. Jede KI trägt am Ende ihrer Sitzung etwas ein. Frühere Einträge bleiben unverändert.

## Vorlage
```
## JJJJ-MM-TT · Name des KI-Modells · kurzer Titel
- Auftrag: was der Projektinhaber wollte
- Gemacht: was jetzt anders ist, mit den wichtigsten Dateien
- Geprüft: welche Tests, welche Bilder, was nicht geprüft wurde
- Veröffentlicht: Versionsnummer und Commit, oder Zweig mit Zwischenstand
- Offen: womit die nächste KI weitermachen soll
```

---

## 2026-12-30 · Codex · 49 – Hangar und Frachthalle

- Neue Böden, Lichtleisten, Torlackierung und Markierungen in [Hangar H2](bilder/v49_hangar.jpg). Die Zweimotorige hat eine eigene Lackierung und Schatten, die beim Abheben verschwinden. Die [Frachthalle](bilder/v49_frachthalle.jpg) hat gekennzeichnete Regale und beleuchtete Gänge.
- Die [Wartungstafel](bilder/v49_wartung.jpg) am Schreibtisch zeigt, welche Teile fehlen, wie weit der Sprit mit dem aktuellen Gepäck reicht und wann das Sturmauge kommt. Die Startbedingungen bleiben unverändert.
- Alle zwölf Prüfprogramme mit Godot 4.7.2 bestanden. Etappe 3 prüft zusätzlich Regalreihen, Schatten, Tankfüllung, Einbau und Reichweite unter Last. Bilder unter Linux ohne dynamische Schatten im Kompatibilitätsmodus geprüft. Kein manueller Windows-Test.

## 2026-12-30 · Codex · 48 – Innenräume des Terminals

- Die Grafiküberarbeitung umfasst [Check-in](bilder/v48_checkin.jpg), [Gates](bilder/v48_gates.jpg), [Lounge](bilder/v48_lounge.jpg) und [Bistro](bilder/v48_bistro.jpg). Schalter, Sitzmöbel, Säulen und Bodenbeläge unterscheiden die Bereiche. Neue Leuchten und Anzeigetafeln reagieren auf die Stromversorgung.
- Im ersten Bildvergleich hatte der Sitzstoff die Schatten unter den Bänken überdeckt. Die Materialauswahl beschränkt sich nun auf importierte Modelle. Etappe 9 prüft diese Trennung und die Stromzustände von 16 Anzeigen und zehn Pendelleuchten.
- Ein direkter Vorabtest ohne den Projektstarter schlug bei Sprung und Inventar fehl. Der separate Wiederholungslauf und alle zwölf Prüfprogramme mit dem Projektskript bestanden unter Godot 4.7.2. Bildkontrolle unter Linux im Kompatibilitätsmodus ohne dynamische Schatten. Kein manueller Windows-Test.

## 2026-12-30 · Codex · 47 – Vorfeld und Handbewegungen

- Fortsetzung der Grafik- und Handüberarbeitung. Auf dem [Vorfeld](bilder/v47_vorfeld.jpg) erscheinen Wolken und verschneite Berge, deren Sichtbarkeit sich mit dem Sturm ändert. Neue Lackierung und weiche Schatten für die Passagiermaschine.
- Die [linke Hand](bilder/v47_haende.jpg) wechselt weich vom Schaft zum Greifen. Batterie, Kanister und Enteiser sinken vorher ab. Bei Wasser und Whisky nimmt die Figur den Deckel ab und kippt die Flasche zum Mund.
- Alle zwölf Prüfprogramme mit Godot 4.7.2 bestanden. Ergänzte Tests für Deckel, Neigung, Last, Handgelenk und Himmel. Einzelbilder unter Linux im Kompatibilitätsmodus geprüft. Die Außenaufnahmen verwenden keine dynamischen Schatten. Volumetrischer Nebel ist in diesem Renderer nicht verfügbar. Kein manueller Windows-Test.

## 2026-12-30 · Codex · 46 – Griffe und Licht im Terminal

- Der Auftrag war eine sichtbar bessere Grafik und eine glaubwürdige Haltung der Hände.
- Daumen, Finger und Handgelenke richten sich nach dem Gegenstand. Eigene Haltungen für Lampe und schwere Lasten, korrigierte Waffenauflagen und neue Ärmelabschlüsse.
- Die Gepäckhalle hat ein beleuchtetes Fjordpanorama, überarbeitete Wand- und Deckenflächen, Fensterreflexe auf feuchtem Boden und weiche Schatten unter Gepäck und Möbeln.
- Alle zwölf Prüfprogramme mit Godot 4.7.2 bestanden, darunter neue Prüfungen zu Fingern, Waffengriffen und Wandbild. Zwölf Gegenstände und vier weitere Haltungen für drei Waffen unter Linux gerendert. [Griffvergleich](bilder/v46_griffe.jpg) und [Halle](bilder/v46_halle.jpg) aus dem Kompatibilitätsrenderer. Die Halle wurde ohne dynamische Schatten aufgenommen. Kein Spieltest auf einem Windows-PC.

## 2026-12-30 · Codex · 45 – Die letzte Verbindung
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Elf deutsche Funkzeilen für Marit und die neue Originalmusik sind lokal im Spiel enthalten. Die Vorschau der Linie 7 führte zu zusätzlichen Details an Front, Spiegeln und Rädern. Für die Bergung wurde die Toleranz bei ausbleibenden Paketen erhöht. Zwei zusätzliche Koop-Durchläufe und die abschließende Gesamtprüfung haben Wurf, Tragen, Absetzen und Wiederbelebung bestanden.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-30 · Codex · 44 – Der Sturm zieht auf
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Sieben Abschnitte verändern Wetter, Versorgung und Bedrohung. Die Vorhersage kündigt die nächste Gefahr an.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-30 · Codex · 43 – Absprachen und Rivalität der Gruppen
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Gruppen erinnern sich an eure Hilfe, teilen Vorräte und reagieren auf Angriffe und Waffenruhe.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-30 · Codex · 42 – Koop beim Bergen, Helfen und Reparieren
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Neue gemeinsame Handgriffe, gezielte Übergaben und sichtbare Verletzungen erleichtern die Zusammenarbeit.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-30 · Codex · 41 – Sturmfolgen im Terminal
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Fensterschäden, Stromausfälle, übernommene Lager und Kampfspuren verändern den Flughafen und bleiben im gemeinsamen Spielstand.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-30 · Codex · 40 – Spuren der Evakuierung
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Notlager, gesicherte Wache, Flugzeugwrack und Fahrzeugkolonne mit einem zurückgelassenen Bus erzählen von der Evakuierung.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-30 · Codex · 39 – Treffer und Fallbewegungen
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Treffer wirken aus der Einschlagrichtung. Schwerkraft und Bodenkontakt bestimmen den Sturz, Wunden bleiben erkennbar.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-30 · Codex · 38 – Blick, Haltung und Bekleidung
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Die Figuren blinzeln und verlagern ihr Gewicht. Augen und Stoffe reagieren unterschiedlich auf Licht. Der Rucksack wird nur einmal dargestellt.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-30 · Codex · 37 – Wind, Raureif und die defekte Gateleuchte
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Zugluft bewegt Papier und treibt Schnee ins Terminal. Bei Kälte frieren die Fenster zu. Die defekte Leuchte schwankt nur bei abgeschaltetem ruhigem Bild.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-30 · Codex · 36 – Stabilere Deckenfilter und Kontaktschatten
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Die Rasterdecke filtert jede Platte getrennt. Säulen und Band erhalten Kontaktschatten. Glanz und Schatten entfernter Leuchten werden begrenzt.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 35 – Ansturm, Handel und sichere Spielstände
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Die Gruppengröße folgt den noch aktiven Spielern. Die letzte gültige Sicherung bleibt als Reserve erhalten. Getestet sind unter anderem die 30-Tage-Uhr, Laden alter Stände ohne Elin, Handel beim Tageswechsel und ein abgebrochener Schreibvorgang.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 34 – Ruhigeres Sichtfeld und kompakter Vorratsüberblick
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Beim Zielen weichen Ziele und Schnellleiste. Das Startmenü hebt die nächste Aktion hervor. Freie Traglast, Essen, Verbände und Batterien stehen neben dem Inventar. Elins Anliegen bleibt über J abrufbar.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 33 – Elins Nachtschicht und 19 Fundgeschichten
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Am Gate entscheidet ihr gemeinsam über Elins Schicksal. Hilfe oder Diebstahl verändert Vorräte, den späteren Angriff und den Schluss. 19 Fundstücke haben zusätzliche persönliche Beilagen im Logbuch.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 32 – Sichtkontakt, Schusslinien und Anmarsch der Gruppen
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Überfälle berücksichtigen beide Spieler. Gruppen betreten den Flughafen über freie Zugänge und suchen nach Sichtverlust an der letzten Spur. Schützen weichen Kameraden aus und teilen sich beim Vorrücken auf.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 31 – Wegweiser und Licht für das Terminal
- Auftrag war die schrittweise Weiterentwicklung auf main.
- 13 beidseitige Schilder gliedern die Bereiche nach Farbe und Kürzel. Gates, Fracht und Lounge haben eigenes Arbeitslicht und zusätzliche Spuren der letzten Schicht.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 30 – Feuerstöße, Hülsen und Magazinwechsel
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Jede Waffenklasse reagiert anders. K dreht die Waffe zum Prüfen. Teilvolle Wechselmagazine laden schneller nach, Kälte bewegt die Hände. Lokale Hülsen verschwinden nach kurzer Zeit.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 29 – Greifen, Helfen und sichtbares Gepäck
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Die linke Hand greift beim Benutzen vor und drückt Türklinken herunter. Beim Helfen geht der Partner in die Hocke. Der aufgesetzte Rucksack folgt dem Brustkorb.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 28 – Zugluft, Trägerknarzen und Ausrüstungsgeräusche
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Vier neue Aufnahmen für die kaputte Scheibe, tragendes Metall, Kleidung beim Ducken und Sprinten sowie den Verschluss beim leeren Magazin. Wer die Scheibe vernagelt, hört den Wind dort abklingen.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 27 – Gepäckausgabe mit beleuchtetem Bandschild und Bodenmarkierung
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Band 01 hat ein beidseitiges Leuchtschild, Licht an den Stützen und abgenutzte Sicherheitslinien. Vergleichsbilder stehen unter docs/bilder/v27_vorher.jpg und v27_nachher.jpg.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 26 – Dachflächen trennen und Bildzeiten messen
- Auftrag war die schrittweise Weiterentwicklung auf main.
- F8 zeigt Bildzeiten, Physik und Zeichenaufrufe. Vier Dachkanten sind entkoppelt, der Materialbedarf wird zwischengespeichert. Späte Berechnungen des Wegenetzes prüfen die aktive Szene.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 25 – Ruhigeres HUD, gemeinsames Tragen und Feinschliff
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Ein offenes Ziel im Bild, Details und Gruppenbedarf über J. Schnellleiste und Erfolge verblassen, die Rundeneinstellungen lassen sich aufklappen. Die Powerbank lädt die Lampe. Mit freien Händen über Rennen und Benutzen beim Tragen von Batterie oder Kanister helfen. Die Beine folgen der Blickrichtung, Spuren nutzen wieder nur das gemeinsame System.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 24 – Sieben Phasen vom ersten Schutz bis zum Abflug
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Überfälle, Nachschub und Sturmschäden folgen sieben auf die Rundendauer abgestimmten Phasen. Der Funk gibt Orientierung. Der Speicherstand enthält den Zeitplan für Überfälle, Beutezüge und Abwürfe.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 23 – Wartungstunnel, Tiefgarage und neue Fundorte
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Nebenbereiche verbinden den Gepäckkeller mit P2. Feuerwache, Rumpfteil, Apotheke, VIP-Gepäck, Tresor und Polizeivorrat enthalten eigene Beute. Das erste Wegenetz entsteht beim Laden, spätere Umbauten bleiben asynchron.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 22 – Verletzungen behandeln und im Team helfen
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Blutung, Verstauchung, Bruch, Erfrierung und Infektion haben eigene Folgen. Rennen und Benutzen zieht Verletzte oder reicht dem Partner den gehaltenen Gegenstand, ein Verband heilt ihn. Mittelklick markiert Ziele. Gemeinsames Tragen wirkt als Nähebonus für Kanister und Batterie. Kleidung verändert die Farben der Mitspieler.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 21 – Basis ausbauen und Vorräte kennzeichnen
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Mit Rennen und Benutzen lassen sich Betten und Werkbänke ausbauen, Türen verriegeln, Lagerkisten beschriften und Lampen umstellen. Sichtbare Waren und ein mit Gas betriebenes Notstromaggregat ergänzen das Lager.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 20 – Wetterfronten und Vorhersage
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Die Welt speichert Wetterwechsel mit Sonne, Schnee, Blizzard, Eisregen und Polarkälte. Der Funk meldet die nächste Front. Bei Glätte helfen Stiefel und geducktes Gehen. Vereiste Rolltore brauchen länger.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 19 – Wachwechsel und Deckung
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Gegner suchen Deckung und flankieren. Reviergruppen ruhen schichtweise, nehmen Essen aus ihrem Vorrat und helfen Verletzten. Einzelne Gestrandete geben auf. Aufgabe und erlittene Angriffe werden gespeichert.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 18 – Bewegung und Handgriffe
- Auftrag war die schrittweise Weiterentwicklung auf main.
- Spieler und Hände zeigen Beine, Belastung, Verletzungen, Essen, Trinken und Verbinden. Pistole, MP und Sturmgewehr zeigen beim Laden ein bewegliches Ersatzmagazin. Einschläge unterscheiden Metall, Glas, Holz und Stein über Objektnamen.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · 17 – Spuren im Terminal
- Auftrag war die schrittweise Weiterentwicklung auf main.
- terminal.gd ergänzt Wegweiser, Gepäck, Schlafplätze, Schäden, Arbeitslichter und Atem bei Kälte. Eisglas und Lichtstimmung angepasst.
- Geprüft mit Godot 4.7.2 unter Linux, alle zwölf Prüfprogramme einschließlich Koop. Praxisprüfung auf zwei Windows-PCs bleibt offen.

## 2026-12-29 · Codex · Bestandsprüfung beim Einpacken
- Anlass: Der erste zufällige Koffer in GitHub-Lauf 15 scheiterte am bisherigen Test. Der Inhalt wurde dort nicht protokolliert.
- Gemacht: test_etappe1.gd vergleicht den Gesamtbestand je Sorte exakt vor und nach R und prüft die Entnahme. Koffer nur mit Jacke und nur mit Jagdmunition als feste Fälle ergänzt.
- Geprüft: Beide festen Fälle und beide zufälligen Koffer unter Godot 4.7.2. Der Spielcode von 1bfc5ae bleibt unverändert.
- Veröffentlichung: Lauf 15 hat kein Update ausgeliefert. Der nächste Lauf baut die Spieländerungen zusammen mit der korrigierten Prüfung.

## 2026-12-29 · Codex · Materialsuche, Rettung und Nachladen
- Auftrag: Alltägliche Abläufe beim Spielen und im Koop verbessern.
- Gemacht: Persönliche Materialliste für Baupläne und Rezepte mit Lupe, Hinweisen in der Welt und Vorrang beim Einpacken. Frei tragbare Kleidung passt auch bei vollem Rucksack. Rettungsrichtung, Restzeit und Helferfortschritt im Koop. Beim Aufhelfen senkt sich die Waffe. Nachladeanzeige und Abbruch beim Umfallen.
- Geprüft: Alle zwölf Testprogramme mit Godot 4.7.2 unter Linux bestanden. Koop mit zwei Spielinstanzen, Rettung nach kurzer Blickpause, Sturz beim Nachladen, ältere Spielstände und Materialsuche bei wenig Platz. Bauansicht, Koffer und HUD mit Software-OpenGL geprüft.
- Veröffentlichung: Für v15 auf main nach 7ad45ee. GitHub baut und veröffentlicht nach erneuter Prüfung.
- Offen: Rettung mit drei oder vier Spielern auf Windows prüfen, insbesondere die Lesbarkeit mehrerer Hilferufe.

## 2026-12-29 · Codex · Anzeige, Orientierung und Hände
- Auftrag: Survival-Spiele anhand von Bildern und Videos vergleichen, HUD und Gestaltung verbessern, Minikarte lesbarer machen und Handhaltung korrigieren.
- Gemacht: Bildmaterial und Ausschnitte aus Trailern von Sons of the Forest, Green Hell und The Long Dark zur Orientierung ausgewertet. Eigene Symbole, Anzeigen, Kurzliste und Menüstil in hud.gd, uhrfeld.gd und bedien.gd. Karte mit Raster, Nordmarke, Richtung, Maßstab und gestaffelten Texten. Griff in haende.gd und gestalt.gd abhängig von Abmessungen, Handgelenk und Waffenart.
- Geprüft: Alle zwölf Testprogramme unter Linux mit Godot 4.7.2. Zusatzprüfungen für Ziele, Kartenränder und vier Griffpositionen. Ansichten mit Software-OpenGL für Inventar, große Anzeige, Ziele, Lampe, Dose, Verband, Wasser, Messer, Pistole und Gewehr. Bild docs/bilder/v14_spiel.jpg ohne Schatten und volumetrischen Nebel.
- Veröffentlichung: Für v14 auf main nach f3c555a. GitHub baut und veröffentlicht nach erneuter Prüfung.
- Offen: Auf Windows im Koop die Lesbarkeit bei mehreren Spielern am Kartenrand und die Hand bei sehr breiten Gegenständen beurteilen. Einzelne Finger können je nach Modell noch ins Material ragen.

## 2026-12-29 · Codex · Koop, Inventar und Flackern
- Auftrag: Gäste können dem Host nicht aufhelfen, Rucksack zu klein, Akku unsichtbar, Munition nicht einlagerbar und weiterhin Flackern.
- Gemacht: Aufhelfen über Raum und Spieler-ID, 18 kg und 36 Felder, Akku in Anzeige und Rucksack, genaue Schusszahlen auch bei angebrochenen Packungen in Behaelter. Überlappungen an Boden und Wandabschlüssen entfernt und „Ruhiges Bild“ eingebaut.
- Geprüft: Alle zwölf Testprogramme mit Godot 4.7.2 unter Linux ohne Bildausgabe bestanden. Gast hilft Host mit E und lagert drei Jagdpatronen ein und aus. Alle fünf Sorten, alte Kiste, Akkuwechsel, Bodenkante und Grafikschalter geprüft. Keine neuen Bilder.
- Veröffentlichung: Für v13 auf main nach 3b999a1 vorgesehen. GitHub baut und veröffentlicht nach erneuter Prüfung.
- Offen: Flackern und Bildrate auf Windows mit beiden Grafikeinstellungen vergleichen.

## 2026-12-29 · Codex · Kämpfe am Lager, Bewegung und Raumklang
- Auftrag: Die nächsten Verbesserungen nach v11.
- Umsetzung: Wache gegen Dieb mit Sichtprüfung, Nahkampf und Schusswaffen. Marit meldet den Kampf. Körperbewegungen beim Beschleunigen, Ausweichen, bei Rückstoß und Verletzungen. Hall in vier großen Räumen, gedämpfte Geräusche hinter Hindernissen.
- Prüfungen: Etappe 9 kontrolliert unter anderem Treffer, Ausweichen, Beutefortsetzung und Audioeffekte. Koop prüft das Verletzungssignal nach dem Aufhelfen. Die Darstellung zweier Rivalen wurde im Spiel unter Linux mit Software-Rendering geprüft.
- Veröffentlichung: main nach v11. Offen bleiben Klangbeurteilung über echte Lautsprecher oder Kopfhörer, Windows-Leistung und die Häufigkeit der Begegnungen im gemeinsamen Spiel.

## 2026-12-29 · Codex · Beutezüge, Winter und Bewegung
- Auftrag: Spielgefühl, Atmosphäre und dynamische Fraktionen anfangen.
- Umsetzung: Sprungpuffer, Landungsreaktion, Wintereffekte und Geräusche aus `version-9`, Beutezüge mit echten Vorräten und Funkberichten. Stühle im Bistro blockieren die Wegplanung jetzt korrekt. Etappe 9 prüft neu Bewegung, Spuren und Vorratstransfer. Etappe 2 wartet bei den schnellen Rundenwechseln auf die Wegberechnung. Der Lobbytest löst das gemeinsame Rundenende über die Spiellogik aus. Die Koop-Tests entladen am Schluss die Szene vor dem Trennen. Der lokale Testlauf wertet Skriptfehler als Fehler.
- Geprüft: Godot 4.7.2 unter Linux, alle zwölf Programme einschließlich Lobby und Koop. Zusätzlich eine Wache von der Ladenzeile zur Frachthalle und zurück laufen lassen, mit Vorratsübergabe. Vorfeld mit gesetzten Testspuren bei Tages- und Nachtlicht mit Software-Rendering geprüft. Beim Beenden einzelner Tests meldet Godot noch nicht freigegebene Ressourcen.
- Veröffentlichung: main nach v10, Versionsnummer vergibt GitHub. Kein Test auf einem Windows-PC mit Grafikkarte. Weitere Laufwege und Mehrspielerpartien über getrennte Haushalte bleiben offen.

## 2026-12-28 · Claude · Liste aus dem ersten gemeinsamen Testspiel (v10)
- Auftrag: Flackern, Rucksack als 5x5, Kleidung automatisch und mit Vergleich, zehn Schnellplätze, Lobby, Öffnen durch Antippen, längeres Feuer, erledigte Aufgaben, Bauen und Herstellen trennen, Minimap mit Wegpunkten, Tageszeit, Kisten als Kacheln, schwebende Gegenstände, schneller rennen, Wärme am Feuer, Rolltor.
- Gemacht: `rucksack.gd` neu, `kachel.gd`, `karte.gd`, `uhrfeld.gd`, `baufenster.gd` (alle neu), Schnellplätze in `spieler.gd`, Lobby in `netz.gd` und `menue.gd`, Warnung der Security in `gegner.gd`, Posten in `raum.gd`, sechs neue Kleidungsstücke, Bilder für alle Bauteile, zwei Schilder in der Gepäckausgabe.
- Ursache Wärme: Das Feuer wurde nur auf die eiskalte Raumluft aufgeschlagen, und unter 10 Grad gefühlt fällt die Wärme. Jetzt gibt es nah am Feuer eine feste Untergrenze.
- Ursache Aufgabe: Sie prüfte, ob gerade ein Feuer brennt. Jetzt bleibt sie abgehakt.
- Ursache Rolltor: Die Halle ist Revier der Security, der gedachte Weg führt durch den Dienstgang. Nichts sagte das, und der Lärm des Tors lockte alle an. Gemessen, wenn man im Tor stehen bleibt: vorher erster Treffer nach 1,9 Sekunden, jetzt in einem Lauf nach 24 Sekunden, im anderen gar nicht (40 Sekunden).
- Geprüft: zwölf Testprogramme, darunter neu `etappe9` und `lobby` (zwei Spiele, drei Runden, gleicher Code). Bilder aller neuen Fenster. Nicht auf Windows, nicht mit echter Grafikkarte.
- Veröffentlicht: v10.
- Offen: Rückmeldung zum Flackern an Wänden. Danach Zweig `version-9`.

## 2026-12-28 · Claude · Beitritt per Code (v9)
- Auftrag: Beim Zusammenspielen erschien kein Code. Es soll ohne Zusatzprogramm gehen.
- Ursache: Den Internet-Code gab es nur, wenn der Router den Port per UPnP freigab.
- Gemacht: `skripte/treffpunkt.gd` (neu), `skripte/netz.gd`, `hud.gd`, `menue.gd`. Es gibt immer sofort einen Code. Beide Spiele finden sich über einen öffentlichen Vermittlungsdienst und verbinden sich dann direkt.
- Geprüft: neuer Test `treffpunkt` mit zwei nachgebauten Routern, einmal mit den echten Diensten auf GitHub, alle alten Tests, zwei Bilder. Der Koop-Test fiel gelegentlich durch, auch schon vorher: Er springt auf 22 Uhr, und kam das beim Gast erst nach dem Nachlegen an, war dessen Feuer aus und er wachte frierend auf. Der Test wartet jetzt auf die Uhrzeit, danach 18 von 18 Läufen bestanden. Nicht zwischen zwei echten Haushalten geprüft.
- Veröffentlicht: v9.
- Offen: Rückmeldung, ob es zwischen den beiden Windows-PCs klappt.

## 2026-12-25 · Claude · Übergabe an andere KI-Modelle
- Auftrag: Repository so einrichten, dass jede KI weiterarbeiten kann und Fortschritt dokumentiert wird.
- Gemacht: `AGENTS.md` mit Verweisen für Claude, Gemini und Copilot, Ordner `docs/`, Hilfsskripte `werkzeuge/pruefen.sh`, `werkzeuge/neu_einlesen.sh`, `werkzeuge/fotos.sh`. Reine Textänderungen lösen keine neue Spielversion mehr aus.
- Geprüft: die drei Hilfsskripte an einer frischen Kopie. Am Spiel selbst wurde nichts geändert.
- Veröffentlicht: keine neue Spielversion.
- Offen: siehe STAND.md.

## 2026-12-25 · Claude · Version 9 angefangen
- Gemacht: neuer Schnee, Fußspuren, Schrittgeräusche je nach Boden.
- Geprüft: drei Bilder vom Vorfeld. Tests nicht gelaufen, Fußspuren nicht im Bild geprüft.
- Veröffentlicht: nein, Zweig `version-9`.
- Offen: Rest von Version 9 in IDEEN.md. Der Projektinhaber hat danach eine Pause verlangt.

## 2026-12-25 · Claude · Version 8 (`4ba6fc7`)
- Gemacht: Hund Bamse, Kochstelle mit sieben Gerichten, gemütliches Lager mit Radio und Darts, Schneeraupe als zweiter Fluchtweg.
- Geprüft: alle neun Testprogramme, Bilder. Nicht auf Windows.

## 2026-12-25 · Claude · Version 7 (`c432461`)
- Gemacht: acht Figuren, 20 Stärken, Rundenregeln und Umstände, Tagesereignisse, Erfahrung und Erfolge, frei belegbare Tasten und mehr Einstellungen.

## 2026-12-25 · Claude · Version 6 (`042c4db`)
- Gemacht: Tower, Gepäckkeller, Flugzeugkabine und Lounge als Basen, zufrierende Bereiche, Bodenradar.

## 2026-12-24 · Claude · Version 5 (`8d282ba`)
- Gemacht: gescannte Modelle und Oberflächen von Poly Haven, Aufsätze für Waffen, fünf besondere Gegner, Aufträge, neuer Rucksack, Bauen mit Einrasten, Winterdienst.

## 2026-12-24 · Claude · Version 4 (`f08a180`)
- Gemacht: mehr Waffen, Werfen, Fallen, Herstellen, Karins Tauschtisch, Versorgungspakete.

## 2026-12-24 · Claude · Version 3 (`a1867f9`)
- Gemacht: der ganze Flughafen mit neun Bereichen, drei Gruppen, Geschichte, Flucht mit dem Flugzeug, Runden mit 3, 5, 10 und 30 Tagen.

## 2026-12-24 · Claude · Version 2 (`c2a05a2`)
- Gemacht: Koop, Waffen, erste Plünderer, Hauptmenü, Speichern.

## 2026-12-24 · Claude · Starter und Version 1 (`cdc3a4f`, `d7ee855`, `3e30ccf`)
- Gemacht: Gepäckausgabe mit durchsuchbaren Koffern, ein ganzer Tag mit Hunger und Kälte, Basisbau, Starter mit automatischem Update, Bau auf GitHub.
