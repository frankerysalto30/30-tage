# Spielkonzept

Das Konzept vom 24. Dezember 2026, abgeglichen mit dem, was gebaut wurde. Bestätigte Vorgaben stehen in [ENTSCHEIDUNGEN.md](ENTSCHEIDUNGEN.md). Alles hier sind Vorschläge von Claude, die darauf aufbauen.

## In Kürze
Ein Schneesturm schneidet einen Flughafen ab. Ihr durchsucht Koffer und Hallen, baut eine Basis, behauptet euch gegen andere Gruppen und müsst am Ende mit einem Flugzeug wegkommen, das genug Reichweite hat.

## Kernentscheidung: Was machen wir heute?
Ein Tag reicht nur für ein oder zwei größere Vorhaben: Essen und Material suchen, die Basis sichern, das Flugzeug reparieren, Kerosin holen, eine Gruppe ausspähen, beklauen oder angreifen. Wer nur auf Sicherheit spielt, überlebt, kommt am Ende aber nicht weit genug.

## Ablauf einer 30-Tage-Runde
| Phase | Tage | Was ihr tut | Was gefährlicher wird |
|---|---|---|---|
| Ankommen | 1–5 | Koffer durchsuchen, Basis wählen, Gruppen beobachten | Hunger, erste Kälte |
| Festsetzen | 6–14 | Basis ausbauen, erste Diebstähle | Gruppen stecken Gebiete ab |
| Zuspitzung | 15–24 | Ersatzteile, Kerosin, Waffencontainer | Bereiche frieren zu, Gruppen greifen an |
| Aufbruch | 25–30 | Flugzeug fertig machen, verteidigen | Alle wollen weg |

## Gruppen
| Gruppe | Gebiet | Stärke | Schwäche | Beute |
|---|---|---|---|---|
| Security | Abflughalle, Sicherheitszentrale | gut bewaffnet | wenige | Pistolen, Taser, Munition, Zugangskarte |
| Frachtarbeiter | Frachthalle | Werkzeug, Kerosin | große Halle, viele Eingänge | Kerosin, Ersatzteile |
| Gestrandete | Ladenzeile | viele | schlecht bewaffnet | Essen, Tauschhandel mit Karin |

Lärm lockt Gegner an, darum bleibt Schleichen auch mit guten Waffen sinnvoll.

## Basen
| Ort | Vorteil | Nachteil |
|---|---|---|
| Tower | weite Sicht, ein Zugang | kalt, eng, kein Fluchtweg |
| Flugzeugkabine | gut zu verteidigen, Schlafplätze | wenig Lagerplatz |
| Gepäckkeller | versteckt, führt in viele Bereiche | dunkel, mehrere Eingänge |
| Lounge | warm, viel Platz | mitten zwischen den Gruppen |
| Hangar | direkt am Fluchtflugzeug | riesig, eiskalt |

Die Werte im Spiel stehen in `skripte/welt.gd` (`ORTE`, `LAGE`, `FROST`).

## Flucht und Reichweite
Die Reichweite hängt am Kerosin, an den Teilen und am Gewicht an Bord. Vor dem Start sieht man eine Schätzung. Fehlt nur wenig, landet ihr auf dem Eis und geht den Rest zu Fuß. Fehlt mehr, stürzt die Maschine ab, und das Spiel sagt, wie weit ihr gekommen seid.

## Lernen von Runde zu Runde
Der Grundriss bleibt gleich, Beute, Ereignisse und Gegner wechseln. Das Logbuch behält Notizen und Erfolge.

## Geschichte in Kürze
Die Busse holten Familien ab und kamen nicht zurück. Der Pilot Ove baute Teile aus dem kleinen Flugzeug in Hangar 2 aus und verteilte sie, damit niemand ohne ihn abfliegt. Marit in Hövik an der Küste ist die einzige Stimme, die am Funk noch antwortet. Der Funker Jonas Brandt suchte Ove und fand ihn. Karin führt die Gestrandeten in der Ladenzeile, Kommandant Falk die Security, Rolf gehört zu den Frachtarbeitern. Nils ging nachts hinaus, und jemand schwenkt seitdem auf dem Vorfeld eine Lampe. Alle Texte stehen in `skripte/geschichte.gd` und `skripte/auftraege.gd`. Neue Texte sollen dazu passen: kurz, trocken, menschlich, mit etwas Galgenhumor. Vor dem Schreiben die vorhandenen Notizen lesen.

## Aus dem Konzept noch nicht gebaut
- Mehrere Flugzeuge zur Wahl
- Gruppen, die sich gegenseitig bekämpfen und selbst fliehen wollen
- Schnee, der Dächer eindrückt, und eine Startbahn, die geräumt werden muss
- Waffencontainer, der jede Runde woanders steht
- Wölfe (bewusst zurückgestellt)
