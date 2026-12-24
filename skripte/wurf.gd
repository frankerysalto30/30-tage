class_name Wurf
extends RigidBody3D
## Etwas Geworfenes. Was beim Aufprall passiert, entscheidet der Host.
var art: StringName
var _aus := false
func einrichten(a: StringName, v: Vector3) -> void:
	art = a; linear_velocity = v; angular_velocity = Vector3(randf_range(-9, 9), randf_range(-3, 3), randf_range(-9, 9)); mass = 0.7
	collision_layer = 0; collision_mask = 1 | 16 | 32; contact_monitor = true; max_contacts_reported = 2; continuous_cd = true
	add_child((load("res://modelle/%s.glb" % Waffen.ARTEN[a].modell) as PackedScene).instantiate())
	var f := CollisionShape3D.new(); var k := SphereShape3D.new(); k.radius = 0.07; f.shape = k; add_child(f)
	if a == &"molotow": var l := OmniLight3D.new(); l.light_color = Color(1, 0.55, 0.2); l.light_energy = 1.4; l.omni_range = 4; l.position.y = 0.2; add_child(l)
func _ready() -> void:
	remove_meta("dyn")   # fliegt nicht noch einmal, wenn der Spielstand geladen wird
	if Netz.host(): body_entered.connect(_trifft); get_tree().create_timer(6.0).timeout.connect(func() -> void: _trifft(null))
func _trifft(k: Node) -> void:
	if _aus or is_queued_for_deletion(): return
	_aus = true; Netz.zeige("scherben", [global_position]); Netz.runde.laerm(global_position, Waffen.ARTEN[art].laerm)
	if k is Gegner and art == &"leerflasche": k.host_treffer(1, 14.0, linear_velocity.normalized(), false, 1.2, false)
	if art == &"molotow": Netz.erzeuge.call_deferred("brand", &"", _boden())
	Netz.entferne(self)

func _boden() -> Vector3:
	var t := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 0.3, 0), global_position - Vector3(0, 12, 0), 1))
	return t.position if t else Vector3(global_position.x, 0, global_position.z)
