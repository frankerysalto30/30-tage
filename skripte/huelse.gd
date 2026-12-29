extends RigidBody3D
## Nur lokal darstellen. Hülsen verdrängen weder Spieler noch Beute.
static func auswurf(raum: Node3D, von: Vector3, vor: Vector3, art: StringName) -> void:
	if raum.get_tree().get_node_count_in_group("huelsen") >= 20: return
	var rechts := vor.cross(Vector3.UP).normalized()
	var h := RigidBody3D.new()
	h.collision_layer = 0
	h.collision_mask = 1
	h.mass = 0.01
	var form := CollisionShape3D.new()
	var kugel := SphereShape3D.new()
	kugel.radius = 0.012
	form.shape = kugel
	h.add_child(form)
	var sicht := MeshInstance3D.new()
	var zylinder := CylinderMesh.new()
	zylinder.radial_segments = 8
	zylinder.rings = 0
	zylinder.top_radius = 0.009 if art == &"schrotflinte" else 0.006
	zylinder.bottom_radius = zylinder.top_radius
	zylinder.height = 0.024 if art in [&"mp", &"pistole"] else 0.048
	var messing := StandardMaterial3D.new()
	messing.albedo_color = Color("99332a" if art == &"schrotflinte" else "dfae57")
	messing.metallic = 0.55
	zylinder.material = messing
	sicht.mesh = zylinder
	sicht.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h.add_child(sicht)
	h.add_to_group("huelsen")
	raum.add_child(h)
	h.global_position = von - vor * (0.13 if art == &"pistole" else 0.30) + rechts * 0.045
	h.linear_velocity = rechts * randf_range(1.2, 1.8) + Vector3.UP * 1.35
	h.angular_velocity = Vector3(12, 2, 17)
	h.reset_physics_interpolation()
	raum.get_tree().create_timer(2.2).timeout.connect(h.queue_free)
