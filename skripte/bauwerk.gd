class_name Bauwerk
extends StaticBody3D
## Etwas, das die Spielfigur gebaut hat: Schlafplatz oder Windschutz. Die Feuertonne erweitert das Skript.

const PLAENE := {
	&"feuertonne": {"name": "Feuertonne", "kosten": {&"metall": 2}, "masse": Vector3(0.6, 0.7, 0.6), "info": "Wärmt im Umkreis von ein paar Metern. Brennt mit Holz, Büchern oder Stoff."},
	&"schlafplatz": {"name": "Schlafplatz", "kosten": {&"stoff": 3}, "masse": Vector3(0.95, 0.2, 1.95), "info": "Ab 18 Uhr schläfst du hier bis zum Morgen."},
	&"windschutz": {"name": "Windschutz", "kosten": {&"holz": 2, &"stoff": 1}, "masse": Vector3(2.0, 1.9, 0.35), "info": "Hält Zugluft ab. Am besten eine Ecke damit schließen."},
	&"lagerkiste": {"name": "Lagerkiste", "kosten": {&"holz": 4, &"metall": 1}, "masse": Vector3(1.14, 0.66, 0.8), "modell": "kiste_holz", "info": "Vorräte für alle, ohne Gewichtsgrenze."},
	&"alarm": {"name": "Dosenalarm", "kosten": {&"metall": 1, &"stoff": 1}, "masse": Vector3(2.0, 0.7, 0.3), "info": "Scheppert, wenn jemand hindurchläuft, und sagt dir, wo."},
	&"nagelbrett": {"name": "Nagelbrett", "kosten": {&"holz": 2, &"metall": 1}, "masse": Vector3(1.3, 0.12, 0.5), "info": "Der Erste, der hineintritt, liegt drei Sekunden am Boden."},
}

var art: StringName

## Dinge, die im Rucksack landen: Ergebnis -> [Kosten, Stueck, Beschreibung]
const REZEPTE := {
	&"molotow": [{&"whisky": 1, &"stoff": 1}, 1, "Werfen mit Taste 4. Feuer für neun Sekunden."],
	&"skistock": [{&"holz": 2, &"klebeband": 1}, 1, "Ein Speer mit großer Reichweite."],
	&"bolzen": [{&"holz": 1, &"metall": 1}, 1, "Vier Bolzen für die Armbrust."],
	&"verband": [{&"stoff": 3, &"whisky": 1}, 1, "Sauberer Stoff und Alkohol. Heilt deutlich."],
}
static func neu(a: StringName) -> StaticBody3D:
	if a == &"lagerkiste": return load("res://skripte/lagerkiste.gd").new()
	var b: Bauwerk = load("res://skripte/%s.gd" % {&"feuertonne": "feuertonne", &"alarm": "falle", &"nagelbrett": "falle"}.get(a, "bauwerk")).new()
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

func hinweis(sp: Node) -> String:
	if art != &"schlafplatz": return ""
	return "Schlafen bis 7 Uhr" if sp.welt.ist_nacht() else "!Schlafen geht erst ab 18 Uhr"
func dauer() -> float: return 0.0
func beginnt() -> void: pass
func benutzen(sp: Node) -> void:
	if art == &"schlafplatz" and sp.welt.ist_nacht(): sp.schlafen(self)

func zweit(_sp: Node) -> String: return "%s abbauen" % PLAENE[art].name
func zerlegen(_sp: Node) -> void: Netz.bitte(self, "zerlege")
func host_zerlege(id: int) -> void:
	if is_queued_for_deletion(): return
	var l: Array[StringName] = []
	var k: Dictionary = PLAENE[art].kosten
	for a: StringName in k: for i in k[a]: l.append(a)
	Netz.an(id, "bekommen", [l, global_position]); Netz.entferne(self)
