# Anleitung für jede KI, die hier mitarbeitet

„30 Tage“ ist ein Koop-Survival-Spiel in Godot 4.7.2 (GDScript). Der Projektinhaber wechselt zwischen verschiedenen KI-Modellen. **Dieses Repository ist das gemeinsame Gedächtnis:** Was hier nicht steht, weiß die nächste KI nicht.

## Zu Beginn lesen, in dieser Reihenfolge
1. Diese Datei
2. [docs/STAND.md](docs/STAND.md): was online ist, was angefangen ist, was als Nächstes kommt
3. [docs/ENTSCHEIDUNGEN.md](docs/ENTSCHEIDUNGEN.md): was der Projektinhaber will, was er abgelehnt hat und was nur eine Annahme ist
4. [docs/TECHNIK.md](docs/TECHNIK.md): Aufbau, Befehle, Prüfen, bekannte Fallen
5. Bei Bedarf [docs/KONZEPT.md](docs/KONZEPT.md), [docs/IDEEN.md](docs/IDEEN.md) und [docs/FORTSCHRITT.md](docs/FORTSCHRITT.md)

Dann `git fetch` und `git log --oneline -10 --all`: Gibt es neuere Commits, als STAND.md beschreibt, gelten die Commits. Bitte STAND.md dann berichtigen.

## Am Ende jeder Arbeitssitzung (Pflicht, auch wenn etwas unfertig ist)
1. **docs/STAND.md** auf den neuesten Stand bringen. Alte Angaben ersetzen, nicht anhängen.
2. **docs/FORTSCHRITT.md**: oben einen Eintrag nach der Vorlage dort hinzufügen. Frühere Einträge nicht ändern.
3. Hat der Projektinhaber etwas entschieden, gewünscht oder abgelehnt: in **docs/ENTSCHEIDUNGEN.md** eintragen, mit Datum. Eigene Annahmen gehören in den Abschnitt „Annahmen“, nie zu den Entscheidungen.
4. Neue Fallen und Abläufe in **docs/TECHNIK.md**, neue oder erledigte Ideen in **docs/IDEEN.md**.
5. Committen und pushen. Nicht gepushte Arbeit ist für die nächste KI verloren. Unfertiges in einen eigenen Zweig, nie auf `main`, und den Zweig in STAND.md auf `main` nennen.

Wer nicht selbst pushen kann, gibt dem Projektinhaber alle geänderten Dateien vollständig aus, auch die in `docs/`, und sagt das dazu.

## Feste Regeln
- **`main` ist scharf.** Jede Änderung am Spiel auf `main` wird getestet, gebaut und beim nächsten Spielstart automatisch an die Spieler verteilt. Nur Spielbares, nur mit bestandenen Tests. Reine Änderungen an Markdown-Dateien und `docs/` lösen keine Version aus.
- **Das Repository ist öffentlich.** Keine Namen, E-Mail-Adressen, Zugangsdaten oder Schlüssel in Dateien, Commits oder im Spiel.
- **Nur Inhalte, die weitergegeben werden dürfen:** selbst erzeugt oder CC0. Bisher Poly Haven und der Grundkörper von MakeHuman. Quellen in `LIZENZEN.txt` nachtragen. Nichts aus anderen Spielen übernehmen, auch keine Karten, Namen oder Logos.
- **Mit dem Projektinhaber auf Deutsch sprechen**, einfach und ohne Fachbegriffe. Es ist sein erstes Projekt mit einer Engine. Alles im Spiel ist Deutsch, ebenso Namen und Kommentare im Code.
- **Ehrlich berichten:** Was nicht geprüft ist, auch so sagen. Auf einem echten Windows-PC hat bisher keine KI das Spiel getestet.
- Kein Git-Verlauf umschreiben, kein Force-Push, keine Veröffentlichungen löschen.
- Einen fehlschlagenden Test nicht abschalten, sondern die Ursache beheben.
