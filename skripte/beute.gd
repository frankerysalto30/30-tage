extends Node
## Alle Gegenstaende im Spiel und was in welchem Koffer liegen kann.
## Neuen Gegenstand anlegen: unten eine Zeile ergaenzen und in KOFFER_INHALT eintragen.

const ARTEN := {
	&"wasser": {"name": "Wasserflasche", "kg": 0.5, "modell": "flasche", "info": "Am Feuer wärmt es auch.", "nutzen": "Trinken", "wirkung": {"satt": 8, "heiss": 12}},
	&"whisky": {"name": "Whisky", "kg": 0.9, "modell": "schnaps", "info": "Duty-free. Wärmt, brennt, desinfiziert.", "nutzen": "Trinken", "wirkung": {"satt": 4, "waerme": 18}},
	&"suppe": {"name": "Dosensuppe", "kg": 0.4, "modell": "dose", "info": "Macht satt. Am Feuer gegessen wärmt sie.", "nutzen": "Essen", "wirkung": {"satt": 38, "heiss": 20}},
	&"riegel": {"name": "Müsliriegel", "kg": 0.1, "modell": "riegel", "info": "Klein, leicht, füllt kaum den Magen.", "nutzen": "Essen", "wirkung": {"satt": 16}},
	&"kekse": {"name": "Kekse", "kg": 0.3, "modell": "schachtel", "info": "Als Mitbringsel gedacht.", "nutzen": "Essen", "wirkung": {"satt": 26}},
	&"verband": {"name": "Verbandszeug", "kg": 0.4, "modell": "verband", "info": "Heilt deutlich.", "nutzen": "Verbinden", "wirkung": {"gesundheit": 45}},
	&"tabletten": {"name": "Schmerztabletten", "kg": 0.1, "modell": "schachtel", "info": "Lindern ein wenig.", "nutzen": "Nehmen", "wirkung": {"gesundheit": 18}},
	&"jacke": {"name": "Winterjacke", "kg": 1.6, "modell": "kleidung", "farbe": Color(0.10, 0.16, 0.22), "info": "Angezogen wiegt sie nichts im Rucksack.", "nutzen": "Anziehen"},
	&"pullover": {"name": "Wollpullover", "kg": 0.7, "modell": "kleidung", "farbe": Color(0.34, 0.20, 0.13), "info": "Kratzt, hält warm. Passt unter die Jacke.", "nutzen": "Anziehen"},
	&"decke": {"name": "Reisedecke", "kg": 0.9, "modell": "kleidung", "farbe": Color(0.35, 0.33, 0.30), "info": "Lässt sich zu 2 Stoff zerreißen.", "nutzen": "Zerreißen"},
	&"lampe": {"name": "Taschenlampe", "kg": 0.3, "modell": "lampe", "info": "Mit F ein- und ausschalten."},
	&"batterien": {"name": "Batterien", "kg": 0.1, "modell": "batterien", "info": "Für die Taschenlampe.", "nutzen": "Einlegen", "wirkung": {"lampe": 1}},
	&"feuerzeug": {"name": "Feuerzeug", "kg": 0.05, "modell": "feuerzeug", "info": "Halb voll. Damit zündest du das Feuer an."},
	&"klebeband": {"name": "Panzertape", "kg": 0.3, "modell": "klebeband", "info": "Zum Abdichten der kaputten Scheibe."},
	&"multitool": {"name": "Multitool", "kg": 0.25, "modell": "multitool", "info": "Damit lassen sich Sitzbänke zerlegen."},
	&"powerbank": {"name": "Powerbank", "kg": 0.35, "modell": "powerbank", "info": "Noch zwei Striche."},
	&"buch": {"name": "Taschenbuch", "kg": 0.4, "modell": "buch", "info": "Lesestoff oder Brennstoff. Brennt kurz."},
	&"golfschlaeger": {"name": "Golfschläger", "kg": 0.6, "modell": "golfschlaeger", "info": "Eisen 7. Liegt gut in der Hand.", "nutzen": "Ziehen"},
	&"messer": {"name": "Jagdmesser", "kg": 0.3, "modell": "=waffe_messer", "info": "Schnell und leise. Von hinten tödlich.", "nutzen": "Ziehen"},
	&"skistock": {"name": "Skistock-Speer", "kg": 0.6, "modell": "=waffe_skistock", "info": "Angespitzt und getapt. Große Reichweite.", "nutzen": "Ziehen"},
	&"brechstange": {"name": "Brechstange", "kg": 1.6, "modell": "=waffe_brechstange", "info": "Waffe und Dosenöffner für verschlossene Kisten.", "nutzen": "Ziehen"},
	&"feueraxt": {"name": "Feueraxt", "kg": 2.4, "modell": "=waffe_feueraxt", "info": "Langsam, aber ein Treffer reicht meistens.", "nutzen": "Ziehen"},
	&"taser": {"name": "Taser", "kg": 0.4, "modell": "=waffe_taser", "info": "Legt einen Gegner für Sekunden lahm. Fast lautlos.", "nutzen": "Ziehen"},
	&"pistole": {"name": "Dienstpistole", "kg": 1.0, "modell": "=waffe_pistole", "info": "9 mm, 12 Schuss. Jeder im Umkreis hört das.", "nutzen": "Ziehen"},
	&"schrotflinte": {"name": "Schrotflinte", "kg": 3.2, "modell": "=waffe_schrotflinte", "info": "Fünf Schuss. Auf kurze Entfernung verheerend.", "nutzen": "Ziehen"},
	&"sturmgewehr": {"name": "Sturmgewehr", "kg": 3.6, "modell": "=waffe_sturmgewehr", "info": "Aus dem Waffencontainer. 30 Schuss, 9 mm.", "nutzen": "Ziehen"},
	&"munition": {"name": "9-mm-Munition", "kg": 0.0, "modell": "munition", "patronen": 12, "info": "Für Dienstpistole und Sturmgewehr."},
	&"schrot": {"name": "Schrotpatronen", "kg": 0.0, "modell": "schrot", "patronen": 6, "info": "Für die Schrotflinte."},
	&"kartusche": {"name": "Taser-Kartuschen", "kg": 0.0, "modell": "kartusche", "patronen": 2, "info": "Für den Taser."},
	&"weste": {"name": "Schutzweste", "kg": 2.5, "modell": "kleidung", "farbe": Color(0.03, 0.032, 0.036), "info": "Schluckt ein Drittel des Schadens.", "nutzen": "Anziehen"},
	&"holz": {"name": "Holz", "kg": 0.8, "modell": "holz", "info": "Zum Bauen oder Heizen."},
	&"metall": {"name": "Metall", "kg": 0.8, "modell": "metall", "info": "Bleche und Rohre."},
	&"stoff": {"name": "Stoff", "kg": 0.25, "modell": "stoff", "farbe": Color(0.24, 0.25, 0.24), "info": "Zum Bauen, brennt zur Not."},
}

## Tabelle -> Gegenstand -> Gewichtung (hoeher = haeufiger). "_zahl" = von bis wie viele Stuecke
const TABELLEN := {
	"koffer_gross": {"_zahl": [1, 4], &"jacke": 5, &"pullover": 6, &"whisky": 3, &"decke": 3, &"suppe": 4, &"buch": 4, &"klebeband": 3, &"verband": 3, &"kekse": 4, &"wasser": 3, &"messer": 1, &"skistock": 1},
	"koffer_kabine": {"_zahl": [1, 4], &"powerbank": 5, &"riegel": 6, &"tabletten": 5, &"buch": 4, &"wasser": 5, &"batterien": 4, &"pullover": 3, &"feuerzeug": 2},
	"koffer_stoff": {"_zahl": [1, 4], &"multitool": 3, &"klebeband": 4, &"batterien": 4, &"feuerzeug": 4, &"suppe": 4, &"riegel": 5, &"decke": 4, &"verband": 3, &"jacke": 2, &"wasser": 4, &"messer": 2, &"golfschlaeger": 1, &"skistock": 2},
	"gestrandete": {"_zahl": [1, 3], &"riegel": 5, &"kekse": 4, &"suppe": 4, &"wasser": 4, &"tabletten": 3, &"feuerzeug": 2, &"batterien": 2, &"verband": 1},
	"security": {"_zahl": [1, 3], &"munition": 6, &"kartusche": 4, &"verband": 4, &"batterien": 3, &"suppe": 3, &"schrot": 2},
	"arbeiter": {"_zahl": [1, 3], &"suppe": 5, &"klebeband": 3, &"multitool": 2, &"schrot": 2, &"feuerzeug": 2, &"verband": 2, &"whisky": 3},
}

func daten(art: StringName) -> Dictionary:
	return ARTEN[art]

func modell(art: StringName) -> Node3D:
	var d: Dictionary = ARTEN[art]
	var szene: PackedScene = load("res://modelle/%s.glb" % (d.modell.substr(1) if d.modell.begins_with("=") else "beute_" + d.modell))
	var n: Node3D = szene.instantiate()
	if d.has("farbe"):
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			var stoff: StandardMaterial3D = m.mesh.surface_get_material(0).duplicate()
			stoff.albedo_color = d.farbe
			m.material_override = stoff
	return n

func symbol(art: StringName) -> Texture2D:
	return load("res://texturen/symbole/%s.png" % art)

## reichlich > 1 legt mehr hinein, < 1 weniger
func wuerfle(name_: String, zufall: RandomNumberGenerator, reichlich := 1.0) -> Array[StringName]:
	var erg: Array[StringName] = []
	if not TABELLEN.has(name_): return erg
	var tabelle: Dictionary = TABELLEN[name_].duplicate(); var zahl: Array = tabelle["_zahl"]; tabelle.erase("_zahl")
	for i in maxi(1, roundi(zufall.randi_range(zahl[0], zahl[1]) * reichlich)):
		var summe := 0
		for g: int in tabelle.values(): summe += g
		if summe == 0: break
		var wurf := zufall.randi_range(1, summe)
		for art: StringName in tabelle:
			wurf -= tabelle[art]
			if wurf <= 0:
				erg.append(art)
				tabelle.erase(art) # nichts doppelt im selben Behaelter
				break
	return erg

func kg(wert: float) -> String:
	return ("%.2f" % wert).trim_suffix("0").replace(".", ",") + " kg"

## Startwerte absichern: ohne Werkzeug, Tape, Jacke und Essen waere der Tag nicht zu schaffen
func absichern(koffer: Array, zufall: RandomNumberGenerator) -> void:
	if koffer.is_empty(): return
	var soll := {&"multitool": 1, &"klebeband": 1, &"jacke": 1, &"pullover": 1, &"verband": 1, &"suppe": 2, &"riegel": 2, &"kekse": 1}
	for art: StringName in soll:
		var da := 0
		for k: Koffer in koffer: da += k.inhalt.count(art)
		while da < soll[art]:
			var k: Koffer = koffer[zufall.randi() % koffer.size()]
			if k.inhalt.size() < 5 and art not in k.inhalt: k.inhalt.append(art); da += 1
	for k: Koffer in koffer: k._auslegen()

func kosten(k: Dictionary) -> String:
	var t: PackedStringArray = []
	for a: StringName in k: t.append("%d %s" % [k[a], ARTEN[a].name])
	return ", ".join(t)

func liste(a: Array) -> String:
	var z := {}
	for x: StringName in a: z[x] = z.get(x, 0) + 1
	return kosten(z)
