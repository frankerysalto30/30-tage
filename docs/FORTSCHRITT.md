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
