class_name Bauwerk
extends StaticBody3D
## Etwas, das die Spielfigur gebaut hat: Schlafplatz oder Windschutz. Die Feuertonne erweitert das Skript.

const PLAENE := {
	&"feuertonne": {"name": "Feuertonne", "kosten": {&"metall": 2}, "masse": Vector3(0.6, 0.7, 0.6), "info": "Wärmt im Umkreis von ein paar Metern. Brennt mit Holz, Büchern oder Stoff."},
	&"schlafplatz": {"name": "Schlafplatz", "kosten": {&"stoff": 3}, "masse": Vector3(0.95, 0.2, 1.95), "info": "Ab 18 Uhr schläfst du hier bis zum Morgen."},
	&"windschutz": {"name": "Windschutz", "kosten": {&"holz": 2, &"stoff": 1}, "masse": Vector3(2.0, 1.9, 0.35), "info": "Hält Zugluft ab. Am besten eine Ecke damit schließen."},
}

var art: StringName

static func neu(a: StringName) -> Bauwerk:
	var b: Bauwerk = (load("res://skripte/feuertonne.gd") if a == &"feuertonne" else load("res://skripte/bauwerk.gd")).new()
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
