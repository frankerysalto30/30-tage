extends SceneTree
# Baut szenen/raum.tscn einmal komplett neu auf. ACHTUNG: ueberschreibt Aenderungen aus dem Editor.
# Aufruf: godot --headless --path . -s werkzeuge/2_raum.gd
const B := 26.0  # Breite (x)
const T := 18.0  # Tiefe (z), Fensterfront bei z = -9
const H := 5.0
const LOCH := 6  # Feld mit der kaputten Scheibe
var w: Node3D
var gruppe: Node3D
var z := RandomNumberGenerator.new()

func g(n: String) -> Node3D:
	gruppe = Node3D.new(); gruppe.name = n; w.add_child(gruppe); return gruppe
func dazu(k: Node, n: String, p := Vector3.ZERO, r := Vector3.ZERO, eltern: Node = null) -> Node:
	k.name = n; (eltern if eltern else gruppe).add_child(k, true)
	if k is Node3D: k.position = p; k.rotation_degrees = r
	return k
func mat(n: String) -> Material: return load("res://materialien/%s.tres" % n)
func block(n: String, p: Vector3, s: Vector3, m: String, fest := true, r := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = s; mi.mesh = b; mi.material_override = mat(m); dazu(mi, n, p, r)
	if fest: huelle(mi, Vector3.ZERO, s)
	return mi
func huelle(k: Node3D, p: Vector3, s: Vector3, r := Vector3.ZERO) -> void:
	var st: StaticBody3D = k.get_node_or_null("Festkoerper")
	if st == null: st = StaticBody3D.new(); dazu(st, "Festkoerper", Vector3.ZERO, Vector3.ZERO, k)
	var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = s; c.shape = b; dazu(c, "Form", p, r, st)
func modell(n: String, p: Vector3, r := 0.0, name_ := "") -> Node3D:
	var k: Node3D = (load("res://modelle/%s.glb" % n) as PackedScene).instantiate(); dazu(k, name_ if name_ else n.capitalize().replace(" ", ""), p, Vector3(0, r, 0)); return k
func schild(n: String, tex: String, p: Vector3, s: Vector2, ry: float, leucht := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = s; mi.mesh = q
	var m := StandardMaterial3D.new(); m.albedo_texture = load("res://texturen/%s.png" % tex); m.roughness = 0.45
	if leucht > 0: m.emission_enabled = true; m.emission_texture = m.albedo_texture; m.emission_energy_multiplier = leucht; m.albedo_color = Color(0.2, 0.2, 0.2)
	mi.material_override = m; dazu(mi, n, p, Vector3(0, ry, 0)); return mi
func zerlegbar(k: Node3D, name_: String, ergibt: Array[StringName], werkzeug: bool) -> void:
	var st := k.get_node("Festkoerper"); st.set_script(load("res://skripte/zerlegbar.gd")); st.bezeichnung = name_; st.ergibt = ergibt; st.braucht_multitool = werkzeug
func licht(l: Light3D, n: String, p: Vector3, f: Color, e: float, r := Vector3.ZERO, schatten := false) -> Light3D:
	l.light_color = f; l.light_energy = e; l.shadow_enabled = schatten; dazu(l, n, p, r); return l
func koffer(p: Vector3, ry: float, art: int, farbe: Color, steht := false) -> void:
	var k: Node3D = load("res://szenen/koffer.tscn").instantiate(); k.art = art; k.farbe = farbe; k.steht = steht
	dazu(k, "Koffer", p, Vector3(0, ry, 0))
func ding(art: StringName, p: Vector3, r := Vector3.ZERO) -> void:
	var k: Node3D = load("res://szenen/gegenstand.tscn").instantiate(); k.art = art; dazu(k, String(art).capitalize(), p, r)
func besitzer(k: Node) -> void:
	for c in k.get_children():
		c.owner = w
		if c.name.begins_with("Wehe"): w.set_editable_instance(c, true)
		if c.scene_file_path == "": besitzer(c)
		else:
			for d in c.get_children():
				if d.name == "Festkoerper": d.owner = w; besitzer(d)

func _initialize() -> void:
	await process_frame
	z.seed = 11
	w = Node3D.new(); w.name = "Raum"; root.add_child(w)
	_huelle(); _fenster(); _moebel(); _koffer(); _licht(); _draussen()
	gruppe = w
	var we := Node.new(); we.set_script(load("res://skripte/welt.gd")); dazu(we, "Welt")
	var lo := StaticBody3D.new(); lo.set_script(load("res://skripte/loch.gd")); lo.collision_layer = 8; lo.collision_mask = 0; dazu(lo, "KaputteScheibe", Vector3(-B / 2 + (LOCH + 0.5) * 2.6, 1.45, -8.1)); var lf := CollisionShape3D.new(); var lb := BoxShape3D.new(); lb.size = Vector3(2.3, 2.3, 0.3); lf.shape = lb; dazu(lf, "Form", Vector3.ZERO, Vector3.ZERO, lo)
	var s: Node3D = load("res://szenen/spieler.tscn").instantiate(); dazu(s, "Spieler", Vector3(-8.6, 0.02, 6.6), Vector3(0, -47, 0))
	var ein := Marker3D.new(); ein.add_to_group("eingang", true); dazu(ein, "Eingang", Vector3(-B / 2 + 1.0, 0, -5), Vector3(0, -90, 0))
	besitzer(w)
	w.set_script(load("res://skripte/raum.gd"))
	var ps := PackedScene.new(); var e := ps.pack(w); assert(e == OK)
	print("gespeichert: ", ResourceSaver.save(ps, "res://szenen/raum.tscn")); quit()

func _huelle() -> void:
	g("Gebaeude")
	var bo := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(B + 0.6, T + 1.2); bo.mesh = pm; bo.material_override = mat("boden"); dazu(bo, "Boden"); huelle(bo, Vector3(0, -0.25, 0), Vector3(B + 2, 0.5, T + 2))
	var de := MeshInstance3D.new(); var dm := PlaneMesh.new(); dm.size = Vector2(B, T); dm.flip_faces = true; de.mesh = dm; de.material_override = mat("decke"); dazu(de, "Decke", Vector3(0, H, 0)); huelle(de, Vector3(0, 0.3, 0), Vector3(B, 0.6, T))
	block("Rohdecke", Vector3(0, H + 1.3, 0), Vector3(B + 1, 0.2, T + 1), "wand_welt", false)
	block("WandWest", Vector3(-B / 2 - 0.15, 3.2, 0), Vector3(0.3, 6.4, T + 0.6), "wand_welt")
	block("WandOst", Vector3(B / 2 + 0.15, 3.2, 0), Vector3(0.3, 6.4, T + 0.6), "wand_welt")
	block("WandSued", Vector3(0, 3.2, T / 2 + 0.15), Vector3(B, 6.4, 0.3), "wand_welt")
	for d: Array in [[Vector3(-B / 2 + 0.015, 0.55, 0), Vector3(0.03, 1.1, T)], [Vector3(B / 2 - 0.015, 0.55, 0), Vector3(0.03, 1.1, T)], [Vector3(-7.7, 0.55, T / 2 - 0.015), Vector3(10.4, 1.1, 0.03)], [Vector3(7.7, 0.55, T / 2 - 0.015), Vector3(10.4, 1.1, 0.03)]]:
		block("Blech", d[0], d[1], "metall_welt", false); block("Leiste", d[0] + Vector3(0, 0.57, 0), Vector3(maxf(d[1].x, 0.05), 0.05, maxf(d[1].z, 0.05)), "rahmen", false); block("Sockel", d[0] + Vector3(0, -0.48, 0), Vector3(maxf(d[1].x, 0.06), 0.14, maxf(d[1].z, 0.06)), "schwarz", false)
	for i in 3: modell("rohr", Vector3(-7 + i * 7.0, H + 0.55, [0.5, -3.0, 1.0][i]), 90.0 if i == 1 else 8.0, "Rohr")
	var t := modell("rolltor", Vector3(0, 0, T / 2 - 0.10), 180, "Rolltor"); huelle(t, Vector3(0, 1.8, 0), Vector3(4.8, 3.6, 0.3))
	for p: Array in [[-8.5, -5.2], [8.5, -5.2], [-8.5, 4.6], [8.5, 4.6]]:
		var s := modell("saeule", Vector3(p[0], 0, p[1]), 0, "Saeule"); huelle(s, Vector3(0, 2.5, 0), Vector3(0.68, 5, 0.68))
	# Personaltuer in der Westwand
	block("Tuerrahmen", Vector3(-B / 2 + 0.03, 1.1, -5), Vector3(0.10, 2.3, 1.2), "rahmen"); block("Tuer", Vector3(-B / 2 + 0.07, 1.06, -5), Vector3(0.06, 2.1, 0.98), "lack_hell", false); block("Riegel", Vector3(-B / 2 + 0.14, 1.05, -5), Vector3(0.06, 0.06, 0.86), "metall_welt", false)

func _fenster() -> void:
	g("Fensterfront")
	var n := 10; var br := B / n; var zf := -T / 2
	block("Sturz", Vector3(0, H + 0.35, zf), Vector3(B + 0.6, 0.9, 0.35), "wand_welt")
	block("Schwelle", Vector3(0, 0.06, zf), Vector3(B, 0.12, 0.22), "rahmen")
	block("Querriegel", Vector3(0, 3.1, zf), Vector3(B, 0.10, 0.16), "rahmen", false)
	for i in n + 1: block("Pfosten", Vector3(-B / 2 + i * br, H / 2, zf), Vector3(0.12, H, 0.20), "rahmen")
	for i in n:
		var x := -B / 2 + (i + 0.5) * br
		for oben in 2:
			if i == LOCH and oben == 0: continue
			var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(br - 0.12, 2.93 if oben == 0 else 1.75); mi.mesh = q
			var m: ShaderMaterial = mat("eisglas").duplicate(); m.set_shader_parameter("mass", q.size); m.set_shader_parameter("eis", 0.12 + z.randf() * 0.28 + (0.1 if oben == 1 else 0.0)); mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dazu(mi, "Scheibe", Vector3(x, 1.585 if oben == 0 else 4.03, zf))
	var gr := Node3D.new(); dazu(gr, "Absperrung_unsichtbar"); huelle(gr, Vector3(0, 3, zf - 0.02), Vector3(B, 6, 0.12))
	# Kaputte Scheibe: Scherben im Rahmen und Schneewehe nach innen
	var lx := -B / 2 + (LOCH + 0.5) * br
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ecken := [[-1.18, 0.12], [1.18, 0.12], [1.18, 3.05], [-1.18, 3.05]]
	for s in 4:
		var a := Vector2(ecken[s][0], ecken[s][1]); var b := Vector2(ecken[(s + 1) % 4][0], ecken[(s + 1) % 4][1]); var innen := Vector2(0, 1.6)
		for k in 9:
			var p0 := a.lerp(b, k / 9.0); var p1 := a.lerp(b, (k + 1) / 9.0); var sp := a.lerp(b, (k + z.randf()) / 9.0); sp = sp.move_toward(innen, z.randf_range(0.08, 0.62))
			for q: Vector2 in [p0, p1, sp]: st.set_normal(Vector3.BACK); st.set_uv(Vector2(0.5, 0.2)); st.add_vertex(Vector3(q.x, q.y, 0))
	var sch := MeshInstance3D.new(); sch.mesh = st.commit(); var sm: ShaderMaterial = mat("eisglas").duplicate(); sm.set_shader_parameter("eis", 0.85); sch.material_override = sm; dazu(sch, "Scherben", Vector3(lx, 0, zf))
	for i in 26:
		var s := MeshInstance3D.new(); var p := PrismMesh.new(); p.size = Vector3(z.randf_range(0.04, 0.2), z.randf_range(0.04, 0.22), 0.006); p.left_to_right = z.randf(); s.mesh = p; s.material_override = sm
		dazu(s, "Splitter", Vector3(lx + z.randfn(0, 1.0), 0.012, zf + 1.6 + z.randf() * 2.4), Vector3(-90 + z.randf_range(-4, 4), z.randf() * 360, 0))
	for d: Array in [[lx, zf + 1.35, 4.2, 3.2, 0.95, 180.0], [lx - 3.4, zf + 0.8, 3.4, 1.6, 0.34, 180.0], [lx + 3.6, zf + 0.7, 3.6, 1.5, 0.28, 180.0]]:
		var h := modell("schneewehe", Vector3(d[0], 0, d[1]), 0, "Schneewehe"); h.scale = Vector3(d[2], d[4], d[3]); 
	var wehe := Node3D.new(); dazu(wehe, "Wehe_Form", Vector3(lx, 0, zf)); huelle(wehe, Vector3(0, 0.1, 0.75), Vector3(3.0, 0.75, 1.5), Vector3(24, 0, 0))

func _moebel() -> void:
	g("Moebel")
	var ba := modell("gepaeckband", Vector3(-0.6, 0, 0.6), 0, "Gepaeckband")
	# Form des Bands: gerader Teil plus runde Enden
	huelle(ba, Vector3(0, 0.205, 0), Vector3(7, 0.41, 4.28)); huelle(ba, Vector3(0, 0.41, 0), Vector3(7, 0.82, 1.9))
	for s: float in [-1, 1]:
		for r: Array in [[2.14, 0.41], [0.98, 0.82]]:
			var c := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = r[0]; cy.height = r[1]; c.shape = cy; dazu(c, "Rund", Vector3(s * 3.5, r[1] / 2, 0), Vector3.ZERO, ba.get_node("Festkoerper"))
	for p: Array in [[-10.6, 2.6, 90], [-10.6, 0.0, 90], [-9.55, 1.3, -90], [5.2, 7.9, 180], [8.0, 7.95, 180], [-5.0, -6.6, 172]]:
		var s := modell("sitzreihe", Vector3(p[0], 0, p[1]), p[2], "Sitzreihe"); huelle(s, Vector3(0, 0.23, -0.25), Vector3(2.4, 0.46, 0.5)); huelle(s, Vector3(0, 0.66, -0.52), Vector3(2.4, 0.5, 0.10)); zerlegbar(s, "Sitzbank", [&"metall", &"metall", &"stoff", &"stoff"], true)
	for p: Array in [[-6.6, 4.9, 20], [6.4, -3.4, -65], [10.9, 5.0, 178], [10.9, 5.75, 183], [10.9, 6.5, 180]]:
		var s := modell("gepaeckwagen", Vector3(p[0], 0, p[1]), p[2], "Gepaeckwagen"); huelle(s, Vector3(0, 0.12, 0), Vector3(0.6, 0.12, 0.95)); huelle(s, Vector3(0, 0.55, -0.45), Vector3(0.62, 1.05, 0.12))
	var t := modell("tresen", Vector3(10.2, 0, -0.9), -90, "Infotresen"); huelle(t, Vector3(0, 0.54, 0), Vector3(3.36, 1.09, 0.78))
	for p: Array in [[-12.3, 5.0], [3.2, 8.4], [9.6, -7.9]]: var s := modell("papierkorb", Vector3(p[0], 0, p[1]), z.randf() * 90, "Papierkorb"); huelle(s, Vector3(0, 0.38, 0), Vector3(0.34, 0.76, 0.34))
	for p: Array in [[-4.0, 6.3, 8], [-1.9, 6.0, -14]]: var s := modell("absperrung", Vector3(p[0], 0, p[1]), p[2], "Absperrung"); huelle(s, Vector3(0, 0.5, 0), Vector3(0.1, 1, 0.1)); huelle(s, Vector3(1.8, 0.5, 0), Vector3(0.1, 1, 0.1)); huelle(s, Vector3(0.9, 0.95, 0), Vector3(1.8, 0.08, 0.06))
	for p: Array in [[-10.9, 7.6, 12, 0], [-9.2, 8.55, 0, 78], [11.6, 7.9, -8, 0], [12.55, -4.6, 90, 78], [-2.6, 8.55, 3, 78], [4.6, -1.9, 35, 0]]:
		var s := modell("palette", Vector3(p[0], 0, p[1]), p[2], "Palette")
		if p[3] > 0: s.rotation_degrees = Vector3(-p[3] if p[2] != 90 else -p[3], p[2], 0); s.position.y = 0.42
		huelle(s, Vector3(0, 0.072, 0), Vector3(1.2, 0.144, 0.8)); zerlegbar(s, "Palette", [&"holz", &"holz", &"holz"], false)
	modell("feuerloescher", Vector3(-12.85, 0.75, 3.7), 0, "Feuerloescher")
	for i in 11:
		var p := Vector3(4.2 + z.randfn(0, 2.4), 0.012 + i * 0.001, -5.4 + z.randfn(0, 1.3))
		if absf(p.x - 8.5) < 0.9 and absf(p.z + 5.2) < 0.9: continue
		block("Deckenplatte", p, Vector3(0.59, 0.018, 0.59) if i % 3 else Vector3(0.36, 0.018, 0.5), "deckenplatte", false, Vector3(z.randf_range(-2, 2), z.randf() * 90, z.randf_range(-2, 2)))
	block("Deckenplatte", Vector3(-3.3, 0.86, 0.7), Vector3(0.59, 0.018, 0.59), "deckenplatte", false, Vector3(5, 31, 8))
	g("Schilder")
	var sx := -0.6
	block("SchildKasten", Vector3(sx, 3.75, 0.6), Vector3(3.3, 0.66, 0.16), "schwarz", false)
	schild("Gepaeckausgabe", "schild_gepaeck", Vector3(sx, 3.75, 0.685), Vector2(3.2, 0.60), 0, 0.12); schild("GepaeckausgabeHinten", "schild_gepaeck", Vector3(sx, 3.75, 0.515), Vector2(3.2, 0.60), 180, 0.12)
	for s in [-1.3, 1.3]: block("Stange", Vector3(sx + s, 4.55, 0.6), Vector3(0.03, 1.0, 0.03), "metall_welt", false)
	block("WegeKasten", Vector3(0, 3.98, 8.62), Vector3(3.6, 0.86, 0.12), "schwarz", false); schild("Wege", "schild_wege", Vector3(0, 3.98, 8.555), Vector2(3.4, 0.85), 180)
	block("TafelKasten", Vector3(-12.88, 2.75, 1.3), Vector3(0.18, 1.84, 2.70), "schwarz", false); schild("Ankunftstafel", "tafel", Vector3(-12.785, 2.75, 1.3), Vector2(2.58, 1.72), 90, 1.1)
	block("AusgangKasten", Vector3(-12.9, 2.62, -5), Vector3(0.14, 0.34, 0.66), "schwarz", false); schild("Notausgang", "notausgang", Vector3(-12.825, 2.62, -5), Vector2(0.62, 0.31), 90, 1.8)
	schild("Aushang", "aushang", Vector3(3.6, 1.75, 8.985), Vector2(0.46, 0.65), 180); schild("Aushang", "aushang", Vector3(12.985, 1.8, 3.2), Vector2(0.46, 0.65), -90); schild("Aushang", "aushang", Vector3(-8.5, 1.72, 4.95), Vector2(0.42, 0.59), 0)

func _koffer() -> void:
	g("Koffer")
	var bx := -0.6; var bz := 0.6; var hb := 0.415
	var navy := Color(0.045, 0.085, 0.15); var rot := Color(0.33, 0.035, 0.035); var schw := Color(0.035, 0.036, 0.04); var silber := Color(0.42, 0.43, 0.45); var gruen := Color(0.07, 0.12, 0.09); var ocker := Color(0.46, 0.27, 0.06); var braun := Color(0.16, 0.10, 0.065); var grau := Color(0.13, 0.14, 0.155); var petrol := Color(0.03, 0.15, 0.17)
	# auf dem Band
	koffer(Vector3(bx - 2.9, hb, bz + 1.55), -78, 0, navy); koffer(Vector3(bx - 0.7, hb, bz + 1.52), -96, 1, ocker); koffer(Vector3(bx + 1.5, hb, bz + 1.56), -83, 2, schw); koffer(Vector3(bx + 5.02, hb, bz + 0.2), -8, 0, silber); koffer(Vector3(bx + 0.4, hb, bz - 1.55), 95, 1, petrol); koffer(Vector3(bx - 3.2, hb, bz - 1.53), 82, 2, grau)
	# auf dem Boden
	koffer(Vector3(-4.6, 0, 4.1), 28, 0, rot); koffer(Vector3(-7.9, 0, 0.2), 205, 1, grau, true); koffer(Vector3(-7.95, 0, 1.0), 188, 0, schw, true); koffer(Vector3(2.4, 0, 5.0), -40, 2, gruen); koffer(Vector3(5.7, 0, 3.2), 15, 1, rot)
	koffer(Vector3(6.3, 0, 6.9), 172, 0, petrol, true); koffer(Vector3(7.3, 0, -1.6), -20, 0, braun); koffer(Vector3(1.6, 0, -4.4), 118, 2, navy); koffer(Vector3(-3.4, 0, -5.0), 60, 1, silber); koffer(Vector3(-11.2, 0, -7.2), 48, 0, ocker)
	koffer(Vector3(-6.6, 0.185, 4.85), 20, 2, braun) # auf dem Wagen
	koffer(Vector3(12.1, 0, -0.4), 160, 1, schw) # hinter dem Tresen
	g("Einzelstuecke")
	ding(&"feuerzeug", Vector3(-10.75, 0.50, -0.75), Vector3(0, 40, 0)); ding(&"lampe", Vector3(10.05, 1.12, -0.15), Vector3(0, 65, 0)); ding(&"suppe", Vector3(10.35, 1.11, -2.2)); ding(&"golfschlaeger", Vector3(3.6, 0.02, 1.9 + 2.0), Vector3(0, 62, 0)); ding(&"wasser", Vector3(-10.75, 0.50, 0.85), Vector3(90, 20, 0)); ding(&"buch", Vector3(-9.45, 0.50, 2.2), Vector3(0, 30, 0)); ding(&"decke", Vector3(8.4, 0.5, 7.7), Vector3(0, 12, 0)); ding(&"riegel", Vector3(-4.7, 0.5, -6.4), Vector3(0, 70, 0))

func _licht() -> void:
	g("Licht")
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.50, 0.60, 0.72); e.background_energy_multiplier = 0.9
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.42, 0.52, 0.66); e.ambient_light_energy = 0.34
	e.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.5
	e.glow_enabled = true; e.glow_intensity = 0.5; e.glow_bloom = 0.04; e.glow_hdr_threshold = 1.0
	e.ssao_enabled = true; e.ssao_radius = 0.9; e.ssao_intensity = 2.4; e.ssil_enabled = true; e.ssil_intensity = 0.9
	e.ssr_enabled = true; e.ssr_max_steps = 48; e.ssr_fade_in = 0.1
	e.volumetric_fog_enabled = true; e.volumetric_fog_density = 0.012; e.volumetric_fog_albedo = Color(0.85, 0.9, 1.0); e.volumetric_fog_length = 48; e.volumetric_fog_ambient_inject = 0.05; e.volumetric_fog_anisotropy = 0.35
	e.adjustment_enabled = true; e.adjustment_contrast = 1.06; e.adjustment_saturation = 0.92
	var we := WorldEnvironment.new(); we.environment = e; dazu(we, "Umgebung"); we.add_to_group("umgebung", true)
	# Tageslicht durch die Fenster: drei Flaechenlichter
	for i in 3:
		var a := AreaLight3D.new(); a.area_size = Vector2(8.4, 4.4); a.area_range = 24; a.area_attenuation = 1.0
		licht(a, "Fensterlicht", Vector3(-8.7 + i * 8.7, 2.6, -T / 2 + 0.25), Color(0.64, 0.78, 1.0), 4.2, Vector3(-6, 180, 0), true); a.add_to_group("fensterlicht", true); a.light_volumetric_fog_energy = 1.4; a.shadow_blur = 1.5
	for p: Array in [[-8.7, 2.2, 1, 0.0], [-3.0, 5.4, 0, 0.0], [3.0, 5.4, 0, 0.0], [3.4, -1.6, 0, 0.0], [8.8, 2.0, 1, 0.0], [-4.2, -2.6, 0, 0.0]]:
		var l := modell("leuchte", Vector3(p[0], H - 0.03, p[1]), 90, "Leuchte")
		if p[2] == 0: continue
		var s := SpotLight3D.new(); s.spot_range = 9; s.spot_angle = 66; s.spot_angle_attenuation = 0.7; s.spot_attenuation = 1.0
		licht(s, "NotlichtDecke", Vector3(p[0], H - 0.12, p[1]), Color(0.86, 1.0, 0.92), 5.5, Vector3(-90, 0, 0), true); s.set_meta("kraft", 5.5); s.add_to_group("flackern", true)
		var r := MeshInstance3D.new(); var q := BoxMesh.new(); q.size = Vector3(1.08, 0.30, 0.012); r.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(2.6, 3.0, 2.8); r.material_override = m; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dazu(r, "Roehre", Vector3(0, 0, -0.01), Vector3.ZERO, s)
	# warme Arbeitsleuchte am Rolltor, Notausgang, Tafel
	block("Arbeitsleuchte", Vector3(2.75, 2.35, 8.86), Vector3(0.34, 0.22, 0.14), "gelb", false)
	var gl := block("Leuchtglas", Vector3(2.75, 2.35, 8.785), Vector3(0.28, 0.16, 0.01), "gelb", false); var gm := StandardMaterial3D.new(); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gm.albedo_color = Color(5.0, 2.9, 1.1); gl.material_override = gm; gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var o := SpotLight3D.new(); o.spot_range = 13; o.spot_angle = 72; o.spot_angle_attenuation = 0.8; licht(o, "WarmesLicht", Vector3(2.75, 2.35, 8.75), Color(1.0, 0.62, 0.28), 10.0, Vector3(-24, 0, 0), true).add_to_group("strom", true); gl.add_to_group("strom_sichtbar", true)
	for d: Array in [["NotausgangLicht", Vector3(-12.4, 2.5, -5), Color(0.15, 1.0, 0.45), 0.9, 5.0], ["TafelLicht", Vector3(-12.2, 2.6, 1.3), Color(0.35, 0.55, 1.0), 0.7, 5.0], ["WarmerSchein", Vector3(2.75, 2.2, 8.2), Color(1.0, 0.6, 0.28), 1.0, 5.0]]:
		var l := OmniLight3D.new(); l.omni_range = d[4]; l.light_specular = 0.0; licht(l, d[0], d[1], d[2], d[3])
		if d[0] != "NotausgangLicht": l.add_to_group("strom", true)
	var rp := ReflectionProbe.new(); rp.size = Vector3(B + 1, 7, T + 1); rp.box_projection = true; rp.interior = true; rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR; rp.ambient_color = Color(0.42, 0.52, 0.66); rp.ambient_color_energy = 0.34; rp.update_mode = ReflectionProbe.UPDATE_ONCE; dazu(rp, "Spiegelung", Vector3(0, 3, 0)); rp.origin_offset = Vector3(0, -0.6, 3.5)
	var au := AudioStreamPlayer3D.new(); au.stream = load("res://sounds/wind.wav"); au.autoplay = true; au.unit_size = 9; au.volume_db = -4; dazu(au, "WindAmLoch", Vector3(-B / 2 + (LOCH + 0.5) * 2.6, 1.6, -9))
	var a2 := AudioStreamPlayer.new(); a2.stream = au.stream; a2.autoplay = true; a2.volume_db = -20; a2.pitch_scale = 0.8; dazu(a2, "WindDraussen")

func _flocken(n: String, p: Vector3, kasten: Vector3, zahl: int, v: Vector3, leben: float, gr: float, farbe: Color) -> void:
	var gp := GPUParticles3D.new(); gp.amount = zahl; gp.lifetime = leben; gp.preprocess = leben; gp.visibility_aabb = AABB(-kasten - Vector3.ONE * 6, kasten * 2 + Vector3.ONE * 12)
	var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = kasten; m.direction = v.normalized(); m.spread = 14; m.initial_velocity_min = v.length() * 0.7; m.initial_velocity_max = v.length() * 1.3; m.gravity = Vector3(0, -0.25, 0); m.turbulence_enabled = true; m.turbulence_noise_strength = 0.8; m.turbulence_noise_scale = 3.0; m.turbulence_influence_min = 0.04; m.turbulence_influence_max = 0.12; m.scale_min = 0.5; m.scale_max = 1.5
	gp.process_material = m
	var q := QuadMesh.new(); q.size = Vector2(gr, gr); var s := StandardMaterial3D.new(); s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_color = farbe
	var gt := GradientTexture2D.new(); gt.width = 32; gt.height = 32; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1, 0.5); var gd := Gradient.new(); gd.set_color(0, Color.WHITE); gd.set_color(1, Color(1, 1, 1, 0)); gt.gradient = gd; s.albedo_texture = gt
	q.material = s; gp.draw_pass_1 = q; gp.add_to_group("flocken", true); gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dazu(gp, n, p)

func _draussen() -> void:
	g("Draussen")
	var b := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(160, 90); b.mesh = pm; b.material_override = mat("schnee_draussen"); dazu(b, "Schneefeld", Vector3(0, -0.02, -54.5))
	for i in 9:
		var h := modell("schneewehe", Vector3(-12 + i * 3.1, -0.05, -9.95), 0, "Wehe"); h.scale = Vector3(5.0, 0.55 + 0.75 * z.randf(), 1.9); (h.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).material_override = mat("schnee_draussen")
	modell("flugzeug", Vector3(-3, 0, -31), 14, "Flugzeug")
	var so := DirectionalLight3D.new(); licht(so, "Himmelslicht", Vector3(0, 20, -30), Color(0.72, 0.83, 1.0), 0.55, Vector3(-58, 30, 0), true); so.add_to_group("himmel", true); so.directional_shadow_max_distance = 60; so.light_volumetric_fog_energy = 0.4
	# Nebelwand nur draussen
	var f := FogVolume.new(); f.size = Vector3(120, 26, 60); var fm := FogMaterial.new(); fm.density = 0.05; fm.albedo = Color(0.8, 0.88, 1.0); fm.emission = Color(0.50, 0.545, 0.62); fm.edge_fade = 0.02; f.material = fm; dazu(f, "Schneesturm", Vector3(0, 11, -39.6))
	_flocken("SchneeNah", Vector3(0, 3.2, -11.5), Vector3(15, 3.4, 2.0), 900, Vector3(5.0, -1.6, 0.0), 2.4, 0.035, Color(0.93, 0.96, 1, 0.85))
	_flocken("SchneeFern", Vector3(-4, 5, -20), Vector3(26, 6, 6), 1600, Vector3(8.0, -1.8, 0.3), 3.0, 0.07, Color(0.93, 0.96, 1, 0.6))
	_flocken("SchneeInnen", Vector3(-B / 2 + (LOCH + 0.5) * 2.6, 1.9, -8.8), Vector3(1.0, 1.0, 0.1), 260, Vector3(0.3, -0.35, 1.6), 3.4, 0.016, Color(0.93, 0.96, 1, 0.9))
	_flocken("Staub", Vector3(0, 2.4, 0), Vector3(12, 2.2, 8), 240, Vector3(0.03, -0.02, 0.03), 9.0, 0.007, Color(0.9, 0.93, 1, 0.45))
