extends SceneTree
# Rendert die kleinen Bilder fuer den Rucksack. Braucht ein Fenster (nicht --headless).
func _initialize() -> void:
	await process_frame
	var db: Node = load("res://skripte/beute.gd").new()
	var vp := SubViewport.new(); vp.size = Vector2i(192, 192); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.7, 0.78, 0.9); e.ambient_light_energy = 0.7; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.tonemap_exposure = 0.85; we.environment = e; vp.add_child(we)
	for d: Array in [[Vector3(-50, 40, 0), 2.4], [Vector3(-20, -130, 0), 1.6]]: var l := DirectionalLight3D.new(); l.rotation_degrees = d[0]; l.light_energy = d[1]; vp.add_child(l)
	var k := Camera3D.new(); k.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(k)
	for art: StringName in db.ARTEN:
		var n: Node3D = db.modell(art); vp.add_child(n)
		var mi: MeshInstance3D = n.find_children("*", "MeshInstance3D", true, false)[0]; var bb := mi.get_aabb()
		if bb.size.y > 2.2 * maxf(bb.size.x, bb.size.z): n.rotation = Vector3(0, 0.6, -PI / 4); bb = n.transform * bb   # Schwerter und Schlaeger schraeg zeigen, sonst sind sie nur ein Strich
		elif bb.size.z > 2.2 * bb.size.x: n.rotation.y = -0.9; bb = n.transform * bb
		var c := bb.get_center()
		k.position = c + Vector3(0.7, 0.75, 1).normalized() * 3; k.look_at(c)
		var gr := 0.0
		for i in 8: var p := k.global_basis.inverse() * (bb.get_endpoint(i) - c); gr = maxf(gr, maxf(absf(p.x), absf(p.y)))
		if n.rotation.z != 0: gr *= 0.80   # der umschliessende Kasten ist gedreht zu gross
		k.size = gr * 2.12
		for i in 4: await process_frame
		vp.get_texture().get_image().save_png("res://texturen/symbole/%s.png" % art); n.free()
	db.free(); quit()
