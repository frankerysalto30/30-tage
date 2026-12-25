class_name Regeln
extends RefCounted
## Was eine Runde besonders macht: Schwierigkeit, Beute, Tageslaenge und ein Umstand. Liegt in Netz.regeln und wird mitgespeichert.

const SCHWER := [["Milde", "Weniger Schaden, etwas wärmer", {"schaden": 0.65, "kalt": 3.0, "hunger": 0.85, "punkte": 0.8}], ["Normal", "So ist es gedacht", {}], ["Hart", "Mehr Schaden, kälter, mehr Gegner", {"schaden": 1.35, "kalt": -3.0, "hunger": 1.12, "gegner": 1.0, "punkte": 1.5}]]
const BEUTE := [["Karg", "", {"beute": 0.7, "punkte": 1.2}], ["Normal", "", {}], ["Reichlich", "", {"beute": 1.35, "punkte": 0.85}]]
const TAG := [["8 Minuten", "", {"sekunden": 20.0}], ["12 Minuten", "", {}], ["18 Minuten", "", {"sekunden": 45.0}]]
## Kennung -> Name, Beschreibung, Werte
const UMSTAND := {
	&"polarnacht": ["Polarnacht", "Es ist 5 Grad kälter, und der Tag ist nur ein Dämmern.", {"kalt": -5.0, "licht": 0.45, "punkte": 1.35}],
	&"stromlos": ["Generator defekt", "Es gibt kein Notlicht und kein Bodenradar. Dafür sehen euch die anderen schlechter.", {"stromlos": true, "punkte": 1.25}],
	&"hungerwinter": ["Leere Regale", "Viel weniger Essen, dafür liegt mehr Werkzeug herum.", {"essen": 0.45, "beute": 1.15, "punkte": 1.35}],
	&"aufruhr": ["Aufruhr", "Alle Gruppen sind größer und kommen doppelt so oft vorbei.", {"gegner": 2.0, "besuch": 0.5, "punkte": 1.4}],
	&"fracht": ["Letzte Lieferung", "Kurz vor dem Sturm kam noch eine Maschine an. Überall liegt mehr, und alle wissen es.", {"beute": 1.4, "gegner": 1.0, "punkte": 1.0}],
	&"grippe": ["Grippewelle", "Wunden heilen nicht von allein. Medizin ist Gold wert.", {"heilung": 0.0, "punkte": 1.25}],
	&"faustrecht": ["Faustrecht", "Niemand hat noch Munition. Auch ihr nicht.", {"faust": true, "punkte": 1.2}],
	&"frueh": ["Das Auge kommt früher", "Ein Tag weniger Zeit bis zum Abflug.", {"auge": -1, "punkte": 1.3}],
	&"bescherung": ["Bescherung", "Jeden Morgen liegen irgendwo drei Geschenke. Niemand weiß, von wem.", {"geschenke": 3, "punkte": 1.0}],
}
const MAL := ["schaden", "hunger", "punkte", "beute", "licht", "essen", "besuch", "heilung"]
static func rechne(r: Dictionary) -> Dictionary:
	var w := {}
	for d: Dictionary in [SCHWER[r.get("schwer", 1)][2], BEUTE[r.get("beute", 1)][2], TAG[r.get("tag", 1)][2], UMSTAND[r.umstand][2] if UMSTAND.has(r.get("umstand", &"")) else {}]:
		for k: String in d: w[k] = w.get(k, 1.0) * d[k] if k in MAL else (w.get(k, 0.0) + d[k] if d[k] is float and k != "sekunden" else d[k])
	return w
## Ein zufaelliger Umstand. An Weihnachten meistens der passende
static func wuerfle() -> StringName:
	var d := Time.get_date_dict_from_system(); if d.month == 12 and d.day >= 23 and d.day <= 27 and randf() < 0.6: return &"bescherung"
	return &"" if randf() < 0.2 else UMSTAND.keys().pick_random()
static func text(r: Dictionary) -> String:
	var t := [] as Array; if UMSTAND.has(r.get("umstand", &"")): t.append(UMSTAND[r.umstand][0])
	if r.get("schwer", 1) != 1: t.append(SCHWER[r.schwer][0])
	if r.get("beute", 1) != 1: t.append("Beute: " + (BEUTE[r.beute][0] as String).to_lower())
	return ", ".join(t)
