@tool
class_name Koffer
extends StaticBody3D
## Ein Koffer zum Durchsuchen. Art und Farbe lassen sich rechts im Inspektor einstellen.

signal geaendert

enum Art { GROSS, KABINE, STOFF }
const MODELLE := ["koffer_gross", "koffer_kabine", "koffer_stoff"]
const MASSE := [Vector3(0.50, 0.32, 0.74), Vector3(0.38, 0.24, 0.55), Vector3(0.45, 0.31, 0.66)]
const KLEIDER := [Color(0.13, 0.17, 0.25), Color(0.36, 0.35, 0.33), Color(0.30, 0.11, 0.10), Color(0.17, 0.21, 0.15), Color(0.42, 0.34, 0.24), Color(0.08, 0.08, 0.09), Color(0.26, 0.31, 0.37)]

@export var art := Art.GROSS:
	set(w): art = w; _neu()
@export var farbe := Color(0.1, 0.16, 0.24):
	set(w): farbe = w; _neu()
## Koffer steht aufrecht auf den Rollen und kippt beim Oeffnen um.
@export var steht := false:
	set(w): steht = w; _neu()

var inhalt: Array[StringName] = []
var offen := false
var durchsucht := false
var _deckel: Node3D
var _kipp: Node3D
var _form: CollisionShape3D
var _auslage: Node3D

func _ready() -> void:
	_bauen()
	if not Engine.is_editor_hint(): add_to_group("koffer")

func _neu() -> void:
	if is_node_ready(): _bauen()

func _bauen() -> void:
	for k in get_children(true):
		if k.has_meta("gebaut"): remove_child(k); k.queue_free()
	var m: Vector3 = MASSE[art]
	_kipp = Node3D.new(); _kipp.set_meta("gebaut", true); add_child(_kipp, false, INTERNAL_MODE_BACK)
	var modell: Node3D = (load("res://modelle/%s.glb" % MODELLE[art]) as PackedScene).instantiate()
	_kipp.add_child(modell)
	_deckel = modell.get_node("Deckel")
	var z := RandomNumberGenerator.new(); z.seed = hash(farbe) + hash(position)
	for mi: MeshInstance3D in modell.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if mat == null: continue
			var n := mat.resource_path.get_file().get_basename()
			var f := Color.TRANSPARENT
			if n == "huelle":
				if art == Art.STOFF: mat = load("res://materialien/huelle_stoff.tres")
				f = farbe
			elif n.begins_with("kleid_"): f = KLEIDER[z.randi() % KLEIDER.size()]
			if f != Color.TRANSPARENT:
				mat = mat.duplicate(); mat.albedo_color = f
				mi.set_surface_override_material(i, mat)
	_auslage = Node3D.new(); _kipp.add_child(_auslage)
	_form = CollisionShape3D.new(); _form.set_meta("gebaut", true)
	var b := BoxShape3D.new(); b.size = m; _form.shape = b
	add_child(_form, false, INTERNAL_MODE_BACK)
	_stellung(1.0 if steht else 0.0)

## 1 = steht auf den Rollen, 0 = liegt flach
func _stellung(t: float) -> void:
	var m: Vector3 = MASSE[art]
	var w := t * PI / 2
	# Rollen sitzen bei +Z (in Blender -y); Drehung um diese Kante
	var kante := Vector3(0, 0, m.z / 2 + 0.058)
	_kipp.transform = Transform3D(Basis(Vector3.RIGHT, w), Vector3.ZERO)
	_kipp.position = kante - _kipp.basis * kante
	_form.transform = _kipp.transform * Transform3D(Basis(), Vector3(0, m.y / 2, 0))

func fuellen(zufall: RandomNumberGenerator) -> void:
	inhalt = Beute.wuerfle(art, zufall)
	_auslegen()

func _auslegen() -> void:
	for k in _auslage.get_children(): k.queue_free()
	var m: Vector3 = MASSE[art]
	var plaetze := [Vector3(0.11, 0, -0.18), Vector3(-0.12, 0, 0.17), Vector3(0.12, 0, 0.17), Vector3(-0.12, 0, -0.18), Vector3(0, 0, 0)]
	for i in mini(inhalt.size(), plaetze.size()):
		var n: Node3D = Beute.modell(inhalt[i])
		var liegt: bool = Beute.daten(inhalt[i]).modell in ["flasche", "schnaps", "dose"]
		n.position = plaetze[i] * Vector3(m.x / 0.5, 1, m.z / 0.74) + Vector3(0, m.y * 0.5 + (0.05 if liegt else 0.02), 0)
		if liegt: n.rotation = Vector3(PI / 2, 0.5 + i, 0)
		else: n.rotation.y = 0.4 + i * 1.3
		_auslage.add_child(n)

# ---- Zerlegen (X halten): leere Koffer geben Baumaterial ----
func _ergibt() -> Array:
	return [[&"stoff", &"stoff", &"metall"], [&"stoff", &"metall"], [&"stoff", &"stoff", &"stoff"]][art]
func zweit(_sp: Node) -> String:
	if not offen or inhalt.size() > 0: return ""
	return "Koffer zerlegen  (%s)" % Beute.liste(_ergibt())
func zerlegen(sp: Node) -> void:
	for a: StringName in _ergibt(): sp.bekommen(a, global_position)
	queue_free()

# ---- Benutzen (wird von der Spielfigur aufgerufen) ----
func hinweis(_sp: Node) -> String:
	if not offen: return "Koffer öffnen"
	return "Koffer durchsuchen" if inhalt.size() > 0 else ""

func dauer() -> float:
	return 0.0 if offen else 1.1

func beginnt() -> void:
	_ton("reissverschluss" if art == Art.STOFF else "deckel")

func benutzen(sp: Node) -> void:
	if offen:
		sp.zeige_koffer(self)
		return
	offen = true; durchsucht = true; sp.zaehler.koffer += 1
	var tw := create_tween()
	if steht:
		tw.tween_method(_stellung, 1.0, 0.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(_ton.bind("deckel"))
	tw.tween_property(_deckel, "rotation:z", deg_to_rad(112), 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: sp.zeige_koffer(self))

## Einzige Stelle, an der etwas den Koffer verlaesst. Im Koop entscheidet hier spaeter der Host.
func entnehmen(ding: StringName, ziel: Inventar) -> bool:
	if ding not in inhalt or not ziel.hinzu(ding): return false
	inhalt.erase(ding); _auslegen(); geaendert.emit()
	return true

func hineinlegen(ding: StringName, quelle: Inventar) -> bool:
	if not quelle.weg(ding): return false
	inhalt.append(ding); _auslegen(); geaendert.emit()
	return true

func _ton(n: String) -> void:
	var t := AudioStreamPlayer3D.new(); t.stream = load("res://sounds/%s.wav" % n); t.pitch_scale = randf_range(0.92, 1.08)
	add_child(t); t.finished.connect(t.queue_free); t.play()
