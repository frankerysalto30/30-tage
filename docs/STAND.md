# Aktueller Stand

Zuletzt geändert: 28. Dezember 2026, von Claude. **Diese Datei am Ende jeder Sitzung aktualisieren.**

## Kurz
- **Online:** v9. Inhalt wie Version 8, dazu klappt das Zusammenspielen per Code ohne Router-Einstellung und ohne Zusatzprogramm.
- **Angefangen:** die nächste große Version im Zweig `version-9`. Unfertig, Tests nicht gelaufen. Die Nummern vergibt GitHub fortlaufend, sie erscheint also als v10 oder höher.
- **Status:** Der Projektinhaber hat am 25. Dezember 2026 beim Weiterbau eine Pause verlangt. Am 28. Dezember wollte er nur den Beitritt per Code repariert haben. Erst weiterbauen, wenn er es sagt.

## Was im Spiel ist (Version 8)
- **Welt:** Gepäckausgabe, Abflughalle, Sicherheitszentrale, Ladenzeile, Frachthalle, Gates, Hangar, Vorfeld, Dienstgang und Funkraum, Winterdienst, Tower, Gepäckkeller, Flugzeugkabine, Lounge. Bereiche frieren nach und nach zu.
- **Überleben:** Hunger, Wärme, Gesundheit, Ausdauer. Tag und Nacht, Stromausfall um 20 Uhr, Schlafen, Sturm.
- **Runden:** 3, 5, 10 oder 30 Tage. Schwierigkeit, Beute, Tageslänge und neun besondere Umstände. Jede Runde liegt die Beute anders.
- **Gegner:** Security, Frachtarbeiter und Gestrandete mit eigenem Lager, dazu fünf besondere Gegner. Sie sehen, hören, suchen, brechen Türen auf und kommen als Überfall. Schleichen, Beklauen, Tauschhandel und Waffenruhe mit Karins Leuten.
- **Waffen:** improvisierte Nahkampfwaffen, Schusswaffen, Aufsätze, Brandflaschen, Fallen. Der verschlossene Waffencontainer ist der „heilige Gral“.
- **Lager:** 16 Bauteile, Werkbank, Lagerkisten, Kochstelle mit sieben Gerichten, Gemütlichkeit (Radio, Lichterkette, Teppich, Sessel, Darts).
- **Hund Bamse:** lässt sich anfreunden, warnt, beißt, sucht Flugzeugteile, kann mitfliehen.
- **Flucht:** Flugzeug (vier Teile und genug Kerosin, nur im Auge des Sturms) oder Schneeraupe (früher möglich, weniger Punkte).
- **Geschichte:** Notizen, Funksprüche von Marit, 14 Aufträge, Tagesereignisse (Händler, Verirrte, Winker, Polarlicht und mehr).
- **Langzeit:** acht Figuren mit Vor- und Nachteilen, 20 Stärken, Erfahrung, Erfolge, Logbuch.
- **Koop:** bis vier Spieler über einen achtstelligen Code (oben rechts im Spiel und im Pausenmenü) oder WLAN. Speichern jeden Morgen.
- **Starter:** lädt bei jedem Spielstart die neueste Version.

Bilder: [Karte](bilder/v3_karte.jpg) (Stand Version 3), [Gegner](bilder/v5_leute.jpg), [Tower](bilder/v6_tow2.jpg), [Neue Runde](bilder/v7_runde.jpg), [Hund](bilder/v8_hund.jpg), [Lager](bilder/v8_lager.jpg), [Schneeraupe](bilder/v8_raupe.jpg)

## Angefangen: Zweig `version-9`
Fertig geschrieben, **nicht getestet**:
- `materialien/schnee.gdshader`: Schnee mit Windrippeln, Glitzern und ziehenden Schneefahnen. Auf drei Bildern vom Vorfeld angesehen.
- `skripte/fussspuren.gd` mit `materialien/fussspur.gdshader`: Abdrücke von Figuren, Gegnern und Hund, die der Sturm zuweht. **Noch auf keinem Bild geprüft.**
- Schritte klingen im Schnee und auf Blech anders (`skripte/ton.gd`, Funktion `schritt`).

Noch zu bauen: siehe „Version 9“ in [IDEEN.md](IDEEN.md). Vor dem Zusammenführen mit `main`: alle Tests, Bilder vom Vorfeld bei Tag und Nacht, ein Testprogramm für die neuen Teile.

## Nächste Schritte, sobald es weitergeht
1. Rückmeldung einholen: Läuft es auf Windows flüssig, klappt der Koop übers Internet, stimmen Schwierigkeit und Tageslänge?
2. Version 9 fertig bauen, prüfen, veröffentlichen.

## Nicht geprüft oder bekannt offen
- **Noch nie von einer KI auf echtem Windows oder mit echter Grafikkarte getestet**, weder Spiel noch Starter. Bilder und Tests entstanden unter Linux ohne Grafikkarte.
- **Leistung unbekannt.** In der Gepäckausgabe rund 5800 Zeichenaufrufe je Bild, im ganzen Flughafen 33 Lichter mit Schatten. Ruckelt es, dort ansetzen.
- Koop übers Internet wurde mit zwei nachgebauten Routern und mit den echten Vermittlungsdiensten geprüft, aber nicht zwischen zwei echten Haushalten.
- Bei manchen Anschlüssen (jedes Ziel bekommt einen eigenen Port, etwa Mobilfunk) kann der Beitritt scheitern. Das Spiel sagt es dann. Abhilfe: der andere eröffnet das Spiel.
- Die Geräusche sind berechnet, noch niemand hat zurückgemeldet, wie sie klingen.
- Das Spiel ist nicht signiert, deshalb kann Windows beim ersten Start warnen.
