class_name Figuren
extends RefCounted
## Wer du bist (HERKUNFT, vor der Runde gewaehlt) und was du dazulernst (STAERKEN, jeden Morgen eine von dreien).
## "werte" wirken in spieler.gd: PLUS-Werte werden addiert, alle anderen multipliziert.

const PLUS := ["warm", "kg", "beute", "bau", "regen", "zaeh"]
## Kennung -> Name, Beschreibung, Vor- und Nachteil, Startgepaeck, ab welcher Stufe, persoenliche Geschichte
const HERKUNFT := {
	&"durchreise": {"name": "Auf der Durchreise", "text": "Drei Umstiege, ein Rucksack, kein Plan B.", "gut": "Trägt 2 kg mehr", "schlecht": "", "stufe": 1, "werte": {"kg": 2.0}, "gepaeck": [&"riegel", &"wasser", &"lampe"],
		"andenken": &"a_postkarte", "wo": ["Gepäckausgabe", "Abflughalle"], "suche": "In deinem Koffer lag ein Stapel Postkarten, eine aus jeder Stadt, alle an dieselbe Adresse. Du hast nie eine abgeschickt. Der Koffer muss noch in der Gepäckausgabe oder der Abflughalle stehen.", "fund": "Alle Postkarten sind noch da. Die oberste ist leer. Du schreibst nur einen Satz: „Diesmal komme ich wirklich.“", "ende": "Den Stapel Postkarten gibst du in Hövik auf, alle auf einmal. Die Antwort kommt drei Wochen später: „Wurde auch Zeit.“"},
	&"kueche": {"name": "Bordküche", "text": "Elf Jahre Essen auf Rädern, in elftausend Metern Höhe.", "gut": "Essen sättigt 30 % mehr", "schlecht": "Schlägt etwas schwächer zu", "stufe": 1, "werte": {"essen": 1.3, "nahkampf": 0.9}, "gepaeck": [&"bratpfanne", &"suppe", &"kekse"],
		"andenken": &"a_rezepte", "wo": ["Lounge", "Ladenzeile"], "suche": "Großvaters Rezeptheft liegt noch in einer der Küchen, in der Lounge oder in der Ladenzeile. Darin steht das einzige Gericht, das hier jemanden retten könnte: Fischsuppe für vierzig.", "fund": "Das Heft riecht nach Dill und Zigarren. Auf der letzten Seite steht: „Zu wenig ist kein Rezept. Mach mehr Wasser dran und deck den Tisch.“", "ende": "In Hövik kochst du am zweiten Tag Fischsuppe für vierzig. Es kommen einundsechzig. Du machst mehr Wasser dran."},
	&"technik": {"name": "Flugzeugtechnik", "text": "Wenn etwas brummt, das nicht brummen soll, wachst du auf.", "gut": "Bauen kostet je ein Stück Material weniger", "schlecht": "Etwas langsamer zu Fuß", "stufe": 1, "werte": {"bau": 1.0, "tempo": 0.95}, "gepaeck": [&"multitool", &"klebeband", &"metall", &"metall"],
		"andenken": &"a_schluessel", "wo": ["Hangar", "Frachthalle"], "suche": "Dein Zehnerschlüssel mit dem blauen Griff fehlt. Ove hat ihn geliehen, für „fünf Minuten“. Das war im Oktober. Sieh im Hangar und in der Fracht nach.", "fund": "Am Schlüssel klebt ein Zettel: „Sorry. War länger als fünf Minuten. Die Maschine ist dafür jetzt so gut wie neu. Ove“", "ende": "Den blauen Schlüssel hängst du in Hövik über die Werkstatttür. Wer ihn leiht, muss vorher Oves Geschichte anhören."},
	&"rettung": {"name": "Rettungsdienst", "text": "Du warst nur hier, um jemanden abzuholen.", "gut": "Verbände und Tabletten heilen 50 % mehr", "schlecht": "Schießt unruhiger", "stufe": 2, "werte": {"heil": 1.5, "streu": 1.3}, "gepaeck": [&"verband", &"tabletten", &"tabletten"],
		"andenken": &"a_abzeichen", "wo": ["Gates", "Flugzeugkabine"], "suche": "Dein Kollege ist am dritten Tag zum Flugzeug gegangen, weil dort jemand gerufen hat. Sein Abzeichen muss an den Gates oder in der Kabine liegen.", "fund": "Das Abzeichen hängt ordentlich an einem Griff, daneben eine Strichliste: neun Leute versorgt, neun Leute am Leben. Er ist mit dem letzten Bus gefahren.", "ende": "Dein Kollege steht in Hövik an der Bahn. Er hat neun Leute dabei, die unbedingt mitkommen wollten."},
	&"wache": {"name": "Nachtwache", "text": "Du kennst jede Tür hier. Und jeden, der sie jetzt bewacht.", "gut": "Zielt ruhiger, lädt schneller nach", "schlecht": "Schwere Schritte, 25 % lauter", "stufe": 3, "werte": {"streu": 0.75, "laden": 0.8, "laut": 1.25}, "gepaeck": [&"taser", &"kartusche", &"batterien", &"lampe"],
		"andenken": &"a_schluesselbund", "wo": ["Sicherheitszentrale", "Tower"], "suche": "Falk hat dir gekündigt, als du die Türen offen lassen wolltest. Dein Schlüsselbund mit dem kleinen Bären liegt noch in der Zentrale oder oben im Tower.", "fund": "Der Bär ist noch dran. Zwischen den Schlüsseln steckt eine Notiz in Falks Schrift: „Du hattest recht. Ich weiß nur nicht mehr, wie man zurückrudert.“", "ende": "Den kleinen Bären schenkst du einem Kind in Hövik. Die Schlüssel wirfst du ins Meer. Türen gibt es dort kaum, und abgeschlossen ist keine."},
	&"berge": {"name": "Bergwacht", "text": "Kälte ist nur Wetter ohne Vorbereitung.", "gut": "Friert viel weniger, hat mehr Ausdauer", "schlecht": "Braucht 20 % mehr Essen", "stufe": 4, "werte": {"warm": 5.0, "ausdauer": 0.75, "hunger": 1.2}, "gepaeck": [&"skistock", &"muetze", &"tee"],
		"andenken": &"a_foto", "wo": ["Winterdienst", "Hangar"], "suche": "Dein Seilpartner hat sich beim Winterdienst gemeldet, als alle anderen gingen. Er hatte immer ein Foto von eurem ersten Gipfel dabei. Sieh beim Winterdienst und im Hangar nach.", "fund": "Auf dem Foto seid ihr beide neunzehn und habt Sonnenbrand. Hinten steht: „Der Abstieg zählt auch.“", "ende": "Im Sommer steigst du mit dem Foto in der Tasche auf den Berg hinter Hövik. Oben bleibst du eine Weile. Der Abstieg zählt auch."},
	&"finger": {"name": "Leichte Finger", "text": "Fundbüros sind eine Frage der Betrachtung.", "gut": "Bricht Schlösser schneller auf, schleicht leiser, findet manchmal mehr", "schlecht": "Steckt 20 % mehr Schaden ein", "stufe": 5, "werte": {"such": 0.6, "laut": 0.65, "beute": 0.12, "panzer": 1.2}, "gepaeck": [&"bolzenschneider", &"handschuhe"],
		"andenken": &"a_uhr", "wo": ["Ladenzeile", "Gepäckkeller"], "suche": "Vor Jahren hast du hier eine Taschenuhr mitgehen lassen und sie dann versteckt, weil dir die Gravur nicht aus dem Kopf ging. Sie liegt in der Ladenzeile oder im Gepäckkeller.", "fund": "„Für Aune, die immer wartet.“ Die Uhr geht noch. Im Gästebuch der Lounge steht derselbe Name.", "ende": "Familie Aune wohnt in Hövik im gelben Haus. Du klingelst, gibst die Uhr ab und willst gehen. Sie lassen dich nicht. Es gibt Kuchen."},
	&"cockpit": {"name": "Rechter Sitz", "text": "Zweihundert Stunden Flugzeit. Die meisten davon mit Ove.", "gut": "Weiß, wo Ove die Flugzeugteile versteckt hat (Lageplan)", "schlecht": "Friert schneller", "stufe": 6, "werte": {"warm": -2.5}, "gepaeck": [&"fernglas", &"jacke"],
		"andenken": &"a_flugbuch", "wo": ["Tower", "Hangar"], "suche": "Ove hat dein Flugbuch behalten, bis du „endlich eine saubere Landung“ hinlegst. Es liegt im Tower oder im Hangar.", "fund": "Er hat den letzten Eintrag schon vorgeschrieben, nur Datum und Unterschrift fehlen: „NV-Kleine, Nordfeld nach Hövik. Landung: sauber.“", "ende": "Am Abend trägst du im Flugbuch das Datum ein und unterschreibst. Unter „Landung“ steht schon „sauber“. Das war knapp gelogen."},
}
## Kennung -> Name, Text, Werte, wie oft man sie nehmen kann
const STAERKEN := {
	&"leichtfuss": ["Leichtfüßig", "7 % schneller zu Fuß", {"tempo": 1.07}, 2],
	&"atem": ["Langer Atem", "Rennen und Zuschlagen kosten 20 % weniger Ausdauer", {"ausdauer": 0.8}, 2],
	&"fell": ["Dickes Fell", "Dir ist überall 2,5 Grad wärmer", {"warm": 2.5}, 3],
	&"magen": ["Genügsam", "15 % weniger Hunger", {"hunger": 0.85}, 2],
	&"ruecken": ["Starker Rücken", "Du trägst 3 kg mehr", {"kg": 3.0}, 2],
	&"schlag": ["Harter Schlag", "Nahkampf macht 18 % mehr Schaden", {"nahkampf": 1.18}, 2],
	&"schatten": ["Aus dem Schatten", "Schläge gegen Ahnungslose machen 60 % mehr Schaden", {"meuchel": 1.6}, 1],
	&"hand": ["Ruhige Hand", "Schüsse streuen 25 % weniger", {"streu": 0.75}, 2],
	&"griff": ["Blinder Griff", "Nachladen geht 25 % schneller", {"laden": 0.75}, 2],
	&"auge": ["Genaues Auge", "Kopftreffer machen 30 % mehr Schaden", {"kopf": 1.3}, 1],
	&"socken": ["Auf Socken", "Deine Schritte sind 30 % leiser", {"laut": 0.7}, 2],
	&"flink": ["Geübte Finger", "Aufbrechen und Zerlegen geht 25 % schneller", {"such": 0.75}, 2],
	&"arzt": ["Feldapotheke", "Verbände und Tabletten heilen 30 % mehr", {"heil": 1.3}, 2],
	&"narben": ["Narbenhaut", "Du steckst 12 % weniger Schaden ein", {"panzer": 0.88}, 3],
	&"eule": ["Nachteule", "Die Taschenlampe hält fast doppelt so lange", {"lampe": 0.55}, 1],
	&"nase": ["Spürnase", "Jeder achte Behälter enthält ein Stück mehr", {"beute": 0.125}, 2],
	&"baumeister": ["Baumeister", "Bauen kostet je ein Stück Material weniger", {"bau": 1.0}, 1],
	&"heilt": ["Heilt gut", "Wunden heilen spürbar schneller von allein", {"regen": 1.5}, 2],
	&"luft": ["Zweite Luft", "Ausdauer kommt 40 % schneller zurück", {"erholung": 1.4}, 1],
	&"heute": ["Nicht heute", "Einmal am Tag überlebst du, was dich umgeworfen hätte", {"zaeh": 1.0}, 1],
}
static func rechne(herkunft: StringName, staerken: Array) -> Dictionary:
	var w := {}
	for d: Dictionary in [HERKUNFT.get(herkunft, {}).get("werte", {})] + staerken.map(func(s: StringName) -> Dictionary: return STAERKEN[s][2] if STAERKEN.has(s) else {}):
		for k: String in d: w[k] = w.get(k, 0.0) + d[k] if k in PLUS else w.get(k, 1.0) * d[k]
	return w
## Drei Vorschlaege, bei gleichem Tag und gleicher Figur immer dieselben: Neu laden hilft nicht
static func auswahl(habe: Array, saat: int) -> Array:
	var z := RandomNumberGenerator.new(); z.seed = saat; var l := STAERKEN.keys().filter(func(s: StringName) -> bool: return habe.count(s) < STAERKEN[s][3]); var aus := []
	while aus.size() < 3 and l.size() > 0: aus.append(l.pop_at(z.randi() % l.size()))
	return aus
