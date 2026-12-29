@tool
class_name Gegenstand
extends RigidBody3D
## Ein einzelnes Ding, das herumliegt und aufgehoben werden kann.

@export var art: StringName = &"wasser":
	set(w):
		art = w
		if is_node_ready(): _bauen()

func _ready() -> void:
	if not Engine.is_editor_hint(): add_to_group("ding")
	collision_layer = 2; collision_mask = 3
	_bauen()

func _bauen() -> void:
	for k in get_children(true):
		if k.has_meta("gebaut"): remove_child(k); k.queue_free()
	var pfad := "res://skripte/beute.gd"
	var db: Node = load(pfad).new() if Engine.is_editor_hint() else Beute
	if not db.ARTEN.has(art): return
	var n: Node3D = db.modell(art)
	mass = maxf(db.ARTEN[art].kg, 0.1)
	if Engine.is_editor_hint(): db.free()
	n.set_meta("gebaut", true); add_child(n, false, INTERNAL_MODE_BACK)
	var mi: MeshInstance3D = n.find_children("*", "MeshInstance3D", true, false)[0]
	var bb := mi.get_aabb()
	var f := CollisionShape3D.new(); var b := BoxShape3D.new()
	b.size = bb.size.max(Vector3.ONE * 0.02); f.shape = b; f.position = bb.get_center(); f.set_meta("gebaut", true)
	add_child(f, false, INTERNAL_MODE_BACK)

func hinweis(sp: Node) -> String:
	var d := Beute.daten(art)
	if sp._kleid_frei(art): return "%s anziehen" % d.name
	if not sp.inventar.passt(art): return "!%s – Rucksack zu schwer" % d.name
	if sp.bauen.vorgemerkt != &"" and sp.bauen.fehlend().has(art):
		return "%s nehmen   ·   Für %s" % [d.name, sp.bauen.titel()]
	return "%s nehmen  (%s)" % [d.name, Beute.kg(d.kg)]

func dauer() -> float:
	return 0.0

func benutzen(sp: Node) -> void:
	if is_queued_for_deletion(): return
	if sp._kleid_frei(art) or sp.inventar.passt(art): Netz.bitte(self, "nimm")
	else: sp.meldung("Der Rucksack ist zu schwer. Mit Tab öffnen und etwas ablegen.")
func host_nimm(id: int) -> void:
	if is_queued_for_deletion(): return
	Netz.entferne(self); Netz.an(id, "aufgehoben", [art])

func zweit(_sp: Node) -> String: return ""
func beginnt() -> void: pass
