class_name Bauwerk
extends StaticBody3D
## Etwas, das die Spielfigur gebaut hat: Schlafplatz oder Windschutz. Die Feuertonne erweitert das Skript.

const PLAENE := {
	&"feuertonne": {"name": "Feuertonne", "kosten": {&"metall": 2}, "masse": Vector3(0.6, 0.7, 0.6), "info": "Wärmt im Umkreis von ein paar Metern. Brennt mit Holz, Büchern oder Stoff."},
	&"schlafplatz": {"name": "Schlafplatz", "kosten": {&"stoff": 3}, "masse": Vector3(0.95, 0.2, 1.95), "info": "Ab 18 Uhr schläfst du hier bis zum Morgen."},
	&"windschutz": {"name": "Windschutz", "kosten": {&"holz": 2, &"stoff": 1}, "masse": Vector3(2.0, 1.9, 0.35), "info": "Hält Zugluft ab. Am besten eine Ecke damit schließen."},
	&"lagerkiste": {"name": "Lagerkiste", "kosten": {&"holz": 4, &"metall": 1}, "masse": Vector3(1.36, 0.51, 0.58), "modell": "kiste_holz", "info": "Ohne Gewichtsgrenze. Was darin liegt, zählt beim Bauen mit."},
	&"generator": {"name": "Notstromaggregat", "kosten": {&"metall": 5, &"multitool": 1}, "masse": Vector3(1.55, 1.3, 0.9), "info": "Eine Gaskartusche versorgt das Netz vier Stunden. Bei Kurzschluss bleibt es aus."},
	&"werkbank": {"name": "Werkbank", "kosten": {&"holz": 4, &"metall": 2}, "masse": Vector3(1.7, 1.4, 0.75), "info": "Daneben kannst du Schalldämpfer, Magazine und Waffen herstellen."},
	&"laterne": {"name": "Arbeitslampe", "kosten": {&"metall": 1, &"batterien": 1}, "masse": Vector3(0.6, 1.8, 0.6), "info": "Helles Licht auf Batterie, auch nach 20 Uhr."},
	&"holzwand": {"name": "Holzwand", "kosten": {&"holz": 3}, "masse": Vector3(2.0, 2.2, 0.14), "info": "Rastet an andere Wände an. Hält Wind und Leute ab, bis sie bricht."},
	&"barrikade": {"name": "Barrikade", "kosten": {&"holz": 2, &"stoff": 1}, "masse": Vector3(2.5, 0.92, 0.5), "info": "Brusthohe Deckung. Dahinter ducken, darüber schießen."},
	&"alarm": {"name": "Dosenalarm", "kosten": {&"metall": 1, &"stoff": 1}, "masse": Vector3(2.0, 0.7, 0.3), "info": "Scheppert, wenn jemand hindurchläuft, und sagt dir, wo."},
	&"kochstelle": {"name": "Kochstelle", "kosten": {&"metall": 3}, "masse": Vector3(0.9, 1.6, 0.9), "info": "Gerichte für alle. Wärmen und helfen stundenlang."},
	&"radio_lager": {"name": "Radio", "kosten": {&"metall": 1, &"batterien": 2}, "masse": Vector3(0.36, 0.28, 0.2), "info": "Zwei Sender. Gemütlich, aber nicht lautlos."},
	&"lichterkette": {"name": "Lichterkette", "kosten": {&"holz": 2, &"batterien": 1}, "masse": Vector3(2.6, 2.1, 0.3), "info": "Warmes Licht, die ganze Nacht."},
	&"teppich": {"name": "Teppich", "kosten": {&"stoff": 4}, "masse": Vector3(2.1, 0.04, 1.35), "info": "Der Boden ist nur noch halb so kalt."},
	&"sessel": {"name": "Sessel", "kosten": {&"holz": 2, &"stoff": 3}, "masse": Vector3(0.95, 1.1, 0.85), "info": "Kurz hinsetzen bringt Ausdauer und Wärme."},
	&"dartscheibe": {"name": "Dartscheibe", "kosten": {&"holz": 3}, "masse": Vector3(0.8, 1.9, 0.9), "info": "Drei Pfeile. Wer verliert, macht Feuer."},
	&"nagelbrett": {"name": "Nagelbrett", "kosten": {&"holz": 2, &"metall": 1}, "masse": Vector3(1.3, 0.12, 0.5), "info": "Der Erste, der hineintritt, liegt drei Sekunden am Boden."},
}

var art: StringName

## Dinge, die im Rucksack landen: Ergebnis -> [Kosten, Stueck, Beschreibung]
const REZEPTE := {
	&"molotow": [{&"whisky": 1, &"stoff": 1}, 1, "Linksklick wirft sie. Feuer für neun Sekunden."],
	&"handschuhe": [{&"stoff": 3}, 1, "Aus Koffern genäht. Wärmt, und du arbeitest schneller."],
	&"skistock": [{&"holz": 2, &"klebeband": 1}, 1, "Ein Speer mit großer Reichweite."],
	&"bolzen": [{&"holz": 1, &"metall": 1}, 1, "Vier Bolzen für die Armbrust."],
	&"verband": [{&"stoff": 3, &"whisky": 1}, 1, "Sauberer Stoff und Alkohol. Heilt deutlich."],
	&"baseballschlaeger": [{&"holz": 2, &"metall": 1}, 1, "Aus einem Palettenholz gedrechselt.", true],
	&"schalldaempfer": [{&"metall": 3, &"klebeband": 1}, 1, "Aus Rohr und Blech. Ein Fünftel des Lärms.", true],
	&"grossmagazin": [{&"metall": 3, &"multitool": 1}, 1, "60 Prozent mehr Schuss.", true],
	&"munition": [{&"metall": 2, &"feuerzeug": 1}, 1, "Zwölf Schuss, von Hand geladen.", true],
	&"weste": [{&"metall": 3, &"stoff": 4}, 1, "Blech, in Stoff vernäht. Schluckt ein Drittel des Schadens.", true],
	&"kanister": [{&"gas": 3, &"metall": 2}, 1, "Drei Kartuschen, umgefüllt. Fliegt auch.", true],
}
## So viel haelt aus, was Gegner einreissen koennen
const LEBEN := {&"holzwand": 240.0, &"barrikade": 180.0, &"windschutz": 70.0}
var ausbau := false
var strom_bis := 0.0
var polster: Node3D
var leben := 0.0
static func neu(a: StringName) -> StaticBody3D:
	if a == &"lagerkiste": return load("res://skripte/lagerkiste.gd").new()
	var b: Bauwerk = load("res://skripte/%s.gd" % {&"feuertonne": "feuertonne", &"alarm": "falle", &"nagelbrett": "falle", &"laterne": "laterne", &"kochstelle": "kochstelle", &"radio_lager": "lagerding", &"lichterkette": "lagerding", &"teppich": "lagerding", &"sessel": "lagerding", &"dartscheibe": "lagerding"}.get(a, "bauwerk")).new()
	b.art = a
	return b

func _ready() -> void:
	add_child((load("res://modelle/%s.glb" % art) as PackedScene).instantiate())
	var m: Vector3 = PLAENE[art].masse
	var f := CollisionShape3D.new(); var q := BoxShape3D.new(); q.size = m; f.shape = q; f.position.y = m.y / 2; add_child(f)
	# Auf den Schlafplatz kann man treten, deshalb blockiert er nicht (Ebene 4)
	collision_layer = 8 if art == &"schlafplatz" else 1
	collision_mask = 0
	add_to_group("bauwerk"); add_to_group(art)
	if art in [&"werkbank", &"schlafplatz", &"generator"]: add_to_group("merkbar")
	if LEBEN.has(art): leben = LEBEN[art]; add_to_group("merkbar")

func hinweis(sp: Node) -> String:
	if art == &"generator":
		if strom_bis > sp.welt.stunde: return "!Notstrom · noch %.1f h" % (strom_bis - sp.welt.stunde)
		return "Notstrom starten (1 Gas)" if sp.inventar.hat(&"gas") else "!Notstrom · 1 Gas nötig"
	if art == &"werkbank": return "Werkbank II · Extra-Munition" if ausbau else "An der Werkbank arbeiten"
	if LEBEN.has(art) and leben < LEBEN[art] * 0.98: return ("%s ausbessern  (1 Holz)" if sp.bauen.reicht({&"holz": 1}) else "!%s ausbessern – dir fehlt 1 Holz") % PLAENE[art].name + "   %d %%" % roundi(leben / LEBEN[art] * 100)
	if art != &"schlafplatz": return ""
	return "Schlafen bis 7 Uhr" if sp.welt.ist_nacht() else "!Schlafen geht erst ab 18 Uhr"
func dauer() -> float: return 1.0 if LEBEN.has(art) else 0.0
func beginnt() -> void: pass
func benutzen(sp: Node) -> void:
	if art == &"generator" and sp.inventar.hat(&"gas") and strom_bis <= sp.welt.stunde:
		sp.inventar.weg(&"gas")
		Netz.bitte(self, "strom")
	if art == &"werkbank": sp.hud.oeffne_bau(true)
	elif LEBEN.has(art): sp.bauen.bezahlen({&"holz": 1}); sp.ton("bauen", -8); Netz.bitte(self, "flicke")
	if art == &"schlafplatz" and sp.welt.ist_nacht(): sp.schlafen(self)

func zweit(_sp: Node) -> String: return "%s abbauen" % PLAENE[art].name
func zerlegen(_sp: Node) -> void: Netz.bitte(self, "zerlege")
func host_flicke(id: int) -> void:
	if leben >= LEBEN[art]:
		Netz.an(id, "bekommen", [[&"holz"]])
		return
	leben = minf(leben + LEBEN[art] * 0.5, LEBEN[art]); Netz.stand(self)
## Ein Gegner schlaegt dagegen
func schlag(kraft: float, von: Gegner) -> void:
	leben -= kraft; Netz.zeige("treffer", [global_position + Vector3(0, 0.8, 0), "hart"]); Netz.runde.laerm(global_position, 10.0, von)
	if leben > 0: Netz.stand(self); return
	Netz.zeige("klang", [global_position, "zerlegen", 4.0, 14.0]); Netz.runde.geaendert(); Netz.entferne(self)
func merken() -> Dictionary: return {"l": leben, "stufe": ausbau, "bis": strom_bis}
func erinnern(d: Dictionary) -> void:
	leben = d.get("l", leben)
	strom_bis = d.get("bis", 0.0)
	ausbau = d.get("stufe", false)
	_deko()
func host_zerlege(id: int) -> void:
	if is_queued_for_deletion(): return
	var l: Array[StringName] = []
	var k: Dictionary = PLAENE[art].kosten
	for a: StringName in k: for i in k[a]: l.append(a)
	Netz.an(id, "bekommen", [l, global_position]); Netz.entferne(self)

func zusatz(sp: Node) -> String:
	if ausbau or art not in [&"werkbank", &"schlafplatz"]: return ""
	var a := &"stoff" if art == &"schlafplatz" else &"metall"
	return ("" if sp.bauen.reicht({a: 2}) else "!") + "Ausbauen (2 " + Beute.daten(a).name + ")"

func aendern(sp: Node) -> void:
	var a := &"stoff" if art == &"schlafplatz" else &"metall"
	if not ausbau and sp.bauen.reicht({a: 2}):
		sp.bauen.bezahlen({a: 2})
		Netz.bitte(self, "ausbau")

func host_ausbau(id: int) -> void:
	if art not in [&"werkbank", &"schlafplatz"]: return
	if ausbau:
		var a := &"stoff" if art == &"schlafplatz" else &"metall"
		Netz.an(id, "bekommen", [[a, a]])
		return
	ausbau = true
	_deko()
	Netz.stand(self)

func _deko() -> void:
	if not ausbau or polster: return
	if art == &"schlafplatz":
		polster = preload("res://modelle/d_kissen.glb").instantiate()
		polster.position = Vector3(0, 0.16, 0.28)
	elif art == &"werkbank":
		polster = Beute.modell(&"multitool")
		polster.position = Vector3(0.32, 0.93, 0.1)
	if polster: add_child(polster)

func host_strom(id: int) -> void:
	if art != &"generator": return
	var w: Welt = Netz.runde.get_node("Welt")
	if strom_bis > w.stunde:
		Netz.an(id, "bekommen", [[&"gas"]])
		return
	strom_bis = w.stunde + 4
	Netz.stand(self)
	Netz.runde.laerm(global_position, 14)
