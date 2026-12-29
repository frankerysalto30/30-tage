class_name Waffen
extends RefCounted
## Alle Waffen. Neue Waffe: Zeile ergaenzen und in beute.gd als Gegenstand eintragen.
## schaden auf 100 Lebenspunkte, dauer in Sekunden, laerm = Hoerweite in Metern, links = Griff der linken Hand

const ARTEN := {
	&"faust": {"halt": "leer", "modell": "", "schaden": 12.0, "dauer": 0.50, "weite": 1.5, "ausdauer": 8.0, "laerm": 3.0},
	&"messer": {"halt": "schlag", "modell": "waffe_messer", "schaden": 34.0, "dauer": 0.42, "weite": 1.5, "ausdauer": 7.0, "laerm": 2.0, "hinten": 4.0},
	&"golfschlaeger": {"halt": "schlag", "modell": "waffe_golfschlaeger", "schaden": 34.0, "dauer": 0.72, "weite": 2.1, "ausdauer": 14.0, "laerm": 7.0, "links": Vector3(0, -0.12, 0)},
	&"skistock": {"halt": "schlag", "modell": "waffe_skistock", "schaden": 28.0, "dauer": 0.58, "weite": 2.6, "ausdauer": 10.0, "laerm": 4.0, "links": Vector3(0, -0.24, 0)},
	&"brechstange": {"halt": "schlag", "modell": "waffe_brechstange", "schaden": 42.0, "dauer": 0.74, "weite": 1.9, "ausdauer": 15.0, "laerm": 7.0, "links": Vector3(0, -0.13, 0)},
	&"feueraxt": {"halt": "schlag", "modell": "waffe_feueraxt", "schaden": 68.0, "dauer": 1.0, "weite": 2.0, "ausdauer": 24.0, "laerm": 8.0, "links": Vector3(0, -0.19, 0)},
	&"hockeyschlaeger": {"halt": "schlag", "modell": "waffe_hockeyschlaeger", "schaden": 38.0, "dauer": 0.78, "weite": 2.3, "ausdauer": 15.0, "laerm": 7.0, "links": Vector3(0, 0.24, 0)},
	&"bratpfanne": {"halt": "schlag", "modell": "waffe_bratpfanne", "schaden": 30.0, "dauer": 0.60, "weite": 1.6, "ausdauer": 10.0, "laerm": 11.0, "betaeubt": 0.9},
	&"machete": {"halt": "schlag", "modell": "waffe_machete", "schaden": 46.0, "dauer": 0.60, "weite": 1.8, "ausdauer": 12.0, "laerm": 4.0, "hinten": 2.5},
	&"beil": {"halt": "schlag", "modell": "waffe_beil", "schaden": 50.0, "dauer": 0.66, "weite": 1.6, "ausdauer": 13.0, "laerm": 5.0},
	&"baseballschlaeger": {"halt": "schlag", "modell": "waffe_baseballschlaeger", "schaden": 40.0, "dauer": 0.68, "weite": 2.0, "ausdauer": 13.0, "laerm": 7.0, "betaeubt": 0.8, "links": Vector3(0, -0.10, 0)},
	&"rohrzange": {"halt": "schlag", "modell": "waffe_rohrzange", "schaden": 36.0, "dauer": 0.58, "weite": 1.6, "ausdauer": 11.0, "laerm": 6.0, "betaeubt": 0.6},
	&"vorschlaghammer": {"halt": "schlag", "modell": "waffe_vorschlaghammer", "schaden": 95.0, "dauer": 1.25, "weite": 2.1, "ausdauer": 30.0, "laerm": 11.0, "betaeubt": 1.6, "links": Vector3(0, -0.22, 0)},
	&"katana": {"halt": "schlag", "modell": "waffe_katana", "schaden": 72.0, "dauer": 0.62, "weite": 2.2, "ausdauer": 13.0, "laerm": 3.0, "hinten": 3.0, "links": Vector3(0, -0.12, 0)},
	&"armbrust": {"visier": 0.096, "halt": "gewehr", "modell": "waffe_armbrust", "schaden": 85.0, "dauer": 0.5, "weite": 45.0, "magazin": 1, "ton": "armbrust", "munition": &"bolzen", "laden": 2.6, "laerm": 3.5, "streuung": 0.5, "stoss": 0.8, "leise": true, "links": Vector3(0, 0.012, -0.24), "muendung": Vector3(0, 0.058, -0.38)},
	&"mp": {"visier": 0.107, "halt": "gewehr", "modell": "waffe_mp", "schaden": 24.0, "dauer": 0.078, "auto": true, "weite": 45.0, "magazin": 25, "ton": "schuss_pistole", "munition": &"munition", "laden": 1.9, "laerm": 45.0, "streuung": 1.5, "stoss": 0.6, "links": Vector3(0, -0.005, -0.15), "muendung": Vector3(0, 0.05, -0.27)},
	&"jagdgewehr": {"visier": 0.105, "halt": "gewehr", "modell": "waffe_jagdgewehr", "schaden": 120.0, "dauer": 1.5, "weite": 160.0, "magazin": 4, "ton": "schuss_jagd", "munition": &"patronen_jagd", "laden": 3.0, "laerm": 75.0, "streuung": 0.9, "stoss": 3.0, "zoom": 50.0, "links": Vector3(0, -0.005, -0.32), "muendung": Vector3(0, 0.030, -0.93)},
	&"molotow": {"halt": "schlag", "wurf": true, "modell": "waffe_molotow", "schaden": 0.0, "dauer": 0.8, "weite": 1.0, "ausdauer": 6.0, "laerm": 16.0},
	&"leerflasche": {"halt": "schlag", "wurf": true, "modell": "waffe_leerflasche", "schaden": 14.0, "dauer": 0.7, "weite": 1.0, "ausdauer": 5.0, "laerm": 15.0},
	&"taser": {"visier": 0.066, "halt": "pistole", "modell": "waffe_taser", "schaden": 6.0, "betaeubt": 6.0, "dauer": 0.9, "weite": 7.0, "magazin": 1, "ton": "taser", "munition": &"kartusche", "laden": 1.6, "laerm": 5.0, "streuung": 0.4, "stoss": 0.3, "links": Vector3(-0.012, -0.045, 0.0), "muendung": Vector3(0, 0.036, -0.15)},
	&"pistole": {"visier": 0.070, "halt": "pistole", "modell": "waffe_pistole", "schaden": 40.0, "dauer": 0.19, "weite": 60.0, "magazin": 12, "ton": "schuss_pistole", "munition": &"munition", "laden": 1.7, "laerm": 45.0, "streuung": 0.9, "stoss": 1.0, "links": Vector3(-0.012, -0.05, 0.0), "muendung": Vector3(0, 0.040, -0.165)},
	&"schrotflinte": {"visier": 0.082, "halt": "gewehr", "modell": "waffe_schrotflinte", "schaden": 15.0, "kugeln": 8, "dauer": 0.95, "weite": 22.0, "magazin": 5, "ton": "schuss_schrot", "munition": &"schrot", "laden": 2.6, "laerm": 60.0, "streuung": 3.2, "stoss": 3.2, "links": Vector3(0, 0.012, -0.38), "muendung": Vector3(0, 0.062, -0.67)},
	&"sturmgewehr": {"visier": 0.124, "halt": "gewehr", "modell": "waffe_sturmgewehr", "schaden": 34.0, "dauer": 0.105, "auto": true, "zoom": 22.0, "weite": 90.0, "magazin": 30, "ton": "schuss_gewehr", "munition": &"munition", "laden": 2.2, "laerm": 60.0, "streuung": 0.8, "stoss": 0.75, "links": Vector3(0, 0.042, -0.26), "muendung": Vector3(0, 0.066, -0.62)},
}
static func ist_waffe(a: StringName) -> bool: return ARTEN.has(a) and a != &"faust"
static func ist_wurf(a: StringName) -> bool: return ARTEN.has(a) and ARTEN[a].has("wurf")
## Platz am Guertel: 0 Nahkampf, 1 Schusswaffe, 2 zum Werfen
static func platz(a: StringName) -> int: return 1 if ist_schuss(a) else (2 if ist_wurf(a) else 0)
static func ist_schuss(a: StringName) -> bool: return ARTEN.has(a) and ARTEN[a].has("magazin")

## Aufsaetze: passen auf bestimmte Waffen und bleiben dran, bis die Waffe weggegeben wird
const AUFSAETZE := {
	&"schalldaempfer": {"passt": [&"pistole", &"mp", &"sturmgewehr", &"jagdgewehr"], "laerm": 0.2, "schaden": 0.92, "leise": true, "text": "Lärm nur noch ein Fünftel"},
	&"grossmagazin": {"passt": [&"pistole", &"mp", &"sturmgewehr"], "magazin": 1.6, "laden": 1.1, "text": "60 % mehr Schuss"},
	&"leuchtpunkt": {"passt": [&"pistole", &"mp", &"sturmgewehr", &"schrotflinte", &"armbrust"], "streuung": 0.55, "zoom": 8.0, "text": "Streut fast halb so stark"},
}
## Werte einer Waffe mit allem, was daran geschraubt ist
static func werte(a: StringName, dran: Array = []) -> Dictionary:
	var d: Dictionary = ARTEN[a]
	if dran.is_empty(): return d
	d = d.duplicate()
	for x: StringName in dran:
		var u: Dictionary = AUFSAETZE[x]
		for k: String in ["laerm", "schaden", "laden", "streuung"]: if u.has(k): d[k] *= u[k]
		if u.has("magazin"): d.magazin = roundi(d.magazin * u.magazin)
		if u.has("zoom"): d["zoom"] = d.get("zoom", 12.0) + u.zoom
		if u.has("leise"): d["leise"] = true
	return d

static func ladefaktor(art: StringName, rest: int) -> float:
	return 0.81 if rest > 0 and art in [&"mp", &"pistole", &"sturmgewehr"] else 1.0

static func impuls(art: StringName, nr: int) -> Vector2:
	match art:
		&"mp": return Vector2(sin(nr * 1.3) * 0.46, minf(0.52 + nr * 0.03, 0.8))
		&"sturmgewehr": return Vector2(0.28 * cos(nr * 0.72) - 0.12, 0.78)
		&"schrotflinte": return Vector2(0.16, 0.95)
		&"jagdgewehr": return Vector2(-0.09, 0.89)
	return Vector2(randf_range(-0.18, 0.18), 0.65)
