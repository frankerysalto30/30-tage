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
	else: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	w = Node3D.new(); w.name = "Raum"   # nicht in den Baum haengen: sonst laufen die Skripte schon beim Bauen
	_huelle(); _fenster(); _moebel(); _koffer(); _licht(); _draussen()
	_waende(); _dienstgang(); _halle(); _laeden(); _fracht(); _gates(); _hangar(); _vorfeld(); _garage(); _deko(); _keller(); _turm(); _kabine(); _lounge(); _frost(); _ebenen()
	gruppe = w
	var we := Node.new(); we.set_script(load("res://skripte/welt.gd")); dazu(we, "Welt")
	var lo := StaticBody3D.new(); lo.set_script(load("res://skripte/loch.gd")); lo.collision_layer = 8; lo.collision_mask = 0; dazu(lo, "KaputteScheibe", Vector3(-B / 2 + (LOCH + 0.5) * 2.6, 1.45, -8.1)); var lf := CollisionShape3D.new(); var lb := BoxShape3D.new(); lb.size = Vector3(2.3, 2.3, 0.3); lf.shape = lb; dazu(lf, "Form", Vector3.ZERO, Vector3.ZERO, lo)
	var s: Node3D = load("res://szenen/spieler.tscn").instantiate(); dazu(s, "Spieler", Vector3(-8.6, 0.02, 6.6), Vector3(0, -47, 0))
	for p: Vector3 in [Vector3(-15, 0, -11.5), Vector3(40, 0, -11.5), Vector3(-34, 0, 6.5)]: var ein := Marker3D.new(); ein.add_to_group("eingang", true); dazu(ein, "Eingang", p)
	besitzer(w)
	w.set_script(load("res://skripte/raum.gd"))
	var ps := PackedScene.new(); var e := ps.pack(w); assert(e == OK)
	print("gespeichert: ", ResourceSaver.save(ps, "res://szenen/raum.tscn")); quit()

func _huelle() -> void:
	g("Gebaeude")
	var bo := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(B + 0.6, T + 1.2); bo.mesh = pm; bo.material_override = mat("boden"); dazu(bo, "Boden"); huelle(bo, Vector3(0, -0.25, 0), Vector3(B + 2, 0.5, T + 2))
	var de := MeshInstance3D.new(); var dm := PlaneMesh.new(); dm.size = Vector2(B, T); dm.flip_faces = true; de.mesh = dm; de.material_override = mat("decke"); dazu(de, "Decke", Vector3(0, H, 0)); huelle(de, Vector3(0, 0.3, 0), Vector3(B, 0.6, T))
	block("Rohdecke", Vector3(0, H + 1.3, 0), Vector3(B + 1, 0.2, T + 1), "wand_welt", false).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for d: Array in [[Vector3(-B / 2 + 0.015, 0.55, 2.3), Vector3(0.03, 1.1, 13.4)], [Vector3(-B / 2 + 0.015, 0.55, -7.3), Vector3(0.03, 1.1, 3.4)], [Vector3(B / 2 - 0.015, 0.55, 0), Vector3(0.03, 1.1, T)], [Vector3(-7.7, 0.55, T / 2 - 0.015), Vector3(10.4, 1.1, 0.03)], [Vector3(7.7, 0.55, T / 2 - 0.015), Vector3(10.4, 1.1, 0.03)]]:
		block("Blech", d[0], d[1], "metall_welt", false); block("Leiste", d[0] + Vector3(0, 0.57, 0), Vector3(maxf(d[1].x, 0.05), 0.05, maxf(d[1].z, 0.05)), "rahmen", false); block("Sockel", d[0] + Vector3(0, -0.48, 0), Vector3(maxf(d[1].x, 0.06), 0.14, maxf(d[1].z, 0.06)), "schwarz", false)
	for i in 3: modell("rohr", Vector3(-7 + i * 7.0, H + 0.55, [0.5, -3.0, 1.0][i]), 90.0 if i == 1 else 8.0, "Rohr")
	for p: Array in [[-8.5, -5.2], [8.5, -5.2], [-8.5, 4.6], [8.5, 4.6]]:
		var s := modell("saeule", Vector3(p[0], 0, p[1]), 0, "Saeule"); huelle(s, Vector3(0, 2.5, 0), Vector3(0.68, 5, 0.68))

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
	notiz("busse", Vector3(10.1, 1.095, -1.3), 75); ding(&"feuerzeug", Vector3(-10.75, 0.50, -0.75), Vector3(0, 40, 0)); ding(&"lampe", Vector3(10.05, 1.12, -0.15), Vector3(0, 65, 0)); ding(&"suppe", Vector3(10.35, 1.11, -2.2)); ding(&"golfschlaeger", Vector3(3.6, 0.02, 1.9 + 2.0), Vector3(0, 62, 0)); ding(&"wasser", Vector3(-10.75, 0.50, 0.85), Vector3(90, 20, 0)); ding(&"buch", Vector3(-9.45, 0.50, 2.2), Vector3(0, 30, 0)); ding(&"decke", Vector3(8.4, 0.5, 7.7), Vector3(0, 12, 0)); ding(&"riegel", Vector3(-4.7, 0.5, -6.4), Vector3(0, 70, 0))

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
	var rp := ReflectionProbe.new(); rp.size = Vector3(B + 1, 7, T + 1); rp.box_projection = true; rp.interior = true; rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR; rp.ambient_color = Color(0.42, 0.52, 0.66); rp.ambient_color_energy = 0.34; rp.update_mode = ReflectionProbe.UPDATE_ONCE; rp.add_to_group("sonde", true); dazu(rp, "Spiegelung", Vector3(0, 3, 0)); rp.origin_offset = Vector3(0, -0.6, 3.5)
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
	var b := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(420, 150); b.mesh = pm; b.material_override = mat("schnee_draussen"); dazu(b, "Schneefeld", Vector3(0, -0.02, -84.5)); huelle(b, Vector3(-5, -0.23, 49.5), Vector3(112, 0.5, 52))
	for i in 9:
		var h := modell("schneewehe", Vector3(-12 + i * 3.1, -0.05, -9.95), 0, "Wehe"); h.scale = Vector3(5.0, 0.55 + 0.75 * z.randf(), 1.9); (h.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).material_override = mat("schnee_draussen")
	modell("flugzeug", Vector3(-3, 0, -31), 14, "Flugzeug")
	var so := DirectionalLight3D.new(); licht(so, "Himmelslicht", Vector3(0, 20, -30), Color(0.72, 0.83, 1.0), 0.55, Vector3(-58, 30, 0), true); so.add_to_group("himmel", true); so.directional_shadow_max_distance = 60; so.light_volumetric_fog_energy = 0.4
	# Nebelwand nur draussen
	var fm := FogMaterial.new(); fm.density = 0.05; fm.albedo = Color(0.8, 0.88, 1.0); fm.emission = Color(0.50, 0.545, 0.62); fm.edge_fade = 0.01
	for q: Array in [["Schneesturm", -25.6, -36, 95, -9.7], ["SchneesturmHinten", -25.6, -99, 95, -46], ["SchneesturmMitte", -25.6, -46, 34, -36], ["SchneesturmOst", 48, -46, 95, -36], ["SchneesturmWest", -95, -99, -52.4, -9.7], ["SchneesturmNord", -52.4, -99, -25.6, -44.4], ["SchneesturmHof", -52.4, -17.6, -25.6, -9.7], ["SchneesturmGasse", -95, -9.7, -20.5, 8.9]]: var f := FogVolume.new(); f.size = Vector3(q[3] - q[1], 26, q[4] - q[2]); f.material = fm; dazu(f, q[0], Vector3((q[1] + q[3]) / 2.0, 11, (q[2] + q[4]) / 2.0))
	_flocken("SchneeNah", Vector3(0, 3.2, -11.5), Vector3(15, 3.4, 2.0), 900, Vector3(5.0, -1.6, 0.0), 2.4, 0.035, Color(0.93, 0.96, 1, 0.85))
	_flocken("SchneeFern", Vector3(-4, 5, -20), Vector3(26, 6, 6), 1600, Vector3(8.0, -1.8, 0.3), 3.0, 0.07, Color(0.93, 0.96, 1, 0.6))
	_flocken("SchneeInnen", Vector3(-B / 2 + (LOCH + 0.5) * 2.6, 1.9, -8.8), Vector3(1.0, 1.0, 0.1), 260, Vector3(0.3, -0.35, 1.6), 3.4, 0.016, Color(0.93, 0.96, 1, 0.9))
	_flocken("Staub", Vector3(0, 2.4, 0), Vector3(12, 2.2, 8), 240, Vector3(0.03, -0.02, 0.03), 9.0, 0.007, Color(0.9, 0.93, 1, 0.45))

# ====================================================================
# Der grosse Flughafen. Alle Boeden auf Hoehe 0, Waende 0,3 m dick.
# ====================================================================
func _verdecker(k: Node3D, s_: Vector3) -> void:
	# Etwas kleiner als die Wand: genau gleich gross verdeckt sie sich an den Kanten selbst und blinkt
	var o := OccluderInstance3D.new(); var b := BoxOccluder3D.new(); b.size = (s_ - Vector3.ONE * 0.12).max(Vector3.ONE * 0.05); o.occluder = b; dazu(o, "Verdecker", Vector3.ZERO, Vector3.ZERO, k)
## Wand entlang x oder z. loecher: [[Mitte, Breite, Hoehe], ..]
func wand(n: String, laengs: String, fest: float, von: float, bis: float, hoehe: float, loecher := [], m := "wand_welt", blech := false) -> void:
	var a := von; var teile := []
	for l: Array in loecher: teile.append([a, l[0] - l[1] / 2.0, 0.0]); teile.append([l[0] - l[1] / 2.0, l[0] + l[1] / 2.0, l[2]]); a = l[0] + l[1] / 2.0
	teile.append([a, bis, 0.0])
	for t: Array in teile:
		var l: float = t[1] - t[0]; if l < 0.02 or hoehe - t[2] < 0.02: continue
		var mitte: float = (t[0] + t[1]) / 2.0; var h: float = hoehe - t[2]
		var p := Vector3(mitte, t[2] + h / 2, fest) if laengs == "x" else Vector3(fest, t[2] + h / 2, mitte); var g_ := Vector3(l, h, 0.3) if laengs == "x" else Vector3(0.3, h, l)
		_verdecker(block(n, p, g_, m), g_)
		if t[2] > 0: continue
		var dick := func(d: float, hh: float) -> Vector3: return Vector3(l, hh, d) if laengs == "x" else Vector3(d, hh, l)
		block("Sockel", Vector3(p.x, 0.07, p.z), dick.call(0.35, 0.14), "schwarz", false)
		if blech: block("Blech", Vector3(p.x, 0.55, p.z), dick.call(0.335, 1.1), "metall_welt", false); block("Leiste", Vector3(p.x, 1.12, p.z), dick.call(0.36, 0.05), "rahmen", false)
func boden(n: String, x0: float, z0: float, x1: float, z1: float, m := "boden") -> void:
	for q: Array in _streifen([[x0, z0, x1, z1]], SCHAECHTE.filter(func(l: Array) -> bool: return l[0] > x0 and l[2] < x1 and l[1] > z0 and l[3] < z1)):
		var bo := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(q[2] - q[0], q[3] - q[1]); bo.mesh = pm; bo.material_override = mat(m); dazu(bo, n, Vector3((q[0] + q[2]) / 2, 0, (q[1] + q[3]) / 2)); huelle(bo, Vector3(0, -0.25, 0), Vector3(pm.size.x, 0.5, pm.size.y))
		_verdecker(bo, Vector3(pm.size.x, 0.5, pm.size.y)); (bo.get_node("Verdecker") as Node3D).position.y = -0.27
func decke(x0: float, z0: float, x1: float, z1: float, h: float, dach: float, platten := true) -> void:
	var p := Vector3((x0 + x1) / 2, h, (z0 + z1) / 2)
	if platten: var de := MeshInstance3D.new(); var dm := PlaneMesh.new(); dm.size = Vector2(x1 - x0, z1 - z0); dm.flip_faces = true; de.mesh = dm; de.material_override = mat("decke"); dazu(de, "Decke", p); huelle(de, Vector3(0, 0.3, 0), Vector3(x1 - x0, 0.6, z1 - z0))
	var g_ := Vector3(x1 - x0 + 0.6, 0.2, z1 - z0 + 0.6); _verdecker(block("Dach", Vector3(p.x, dach, p.z), g_, "beton", not platten), g_); gruppe.get_child(gruppe.get_child_count() - 1).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
func spiegel(x0: float, z0: float, x1: float, z1: float, h: float) -> void:
	var rp := ReflectionProbe.new(); rp.size = Vector3(x1 - x0 + 0.4, h + 1, z1 - z0 + 0.4); rp.box_projection = true; rp.interior = true; rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR; rp.ambient_color = Color(0.42, 0.52, 0.66); rp.ambient_color_energy = 0.34; rp.update_mode = ReflectionProbe.UPDATE_ONCE; rp.add_to_group("sonde", true); rp.blend_distance = 0.5; dazu(rp, "Spiegelung", Vector3((x0 + x1) / 2, h / 2, (z0 + z1) / 2))
func _fern(l: Light3D, ab := 30.0) -> void: l.distance_fade_enabled = true; l.distance_fade_begin = ab; l.distance_fade_length = 8; l.distance_fade_shadow = 22
## Deckenleuchte; an = mit Licht (Notstrom)
func leuchte(x: float, h: float, z_: float, an := true, weit := 11.0, kraft := 6.0, schatten := false, ry := 90.0) -> void:
	modell("leuchte", Vector3(x, h - 0.03, z_), ry, "Leuchte")
	if not an: return
	var s := SpotLight3D.new(); s.spot_range = weit; s.spot_angle = 68; s.spot_angle_attenuation = 0.7
	licht(s, "NotlichtDecke", Vector3(x, h - 0.12, z_), Color(0.86, 1.0, 0.92), kraft, Vector3(-90, 0, 0), schatten); s.set_meta("kraft", kraft); s.add_to_group("flackern", true); _fern(s)
	var r := MeshInstance3D.new(); var q := BoxMesh.new(); q.size = Vector3(1.08, 0.30, 0.012) if ry == 90.0 else Vector3(0.30, 1.08, 0.012); r.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(2.6, 3.0, 2.8); r.material_override = m; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dazu(r, "Roehre", Vector3(0, 0, -0.01), Vector3.ZERO, s)
## Warmes Licht mit Glutkorb: hier haust jemand
func lagerfeuer(p: Vector3) -> void: var k := StaticBody3D.new(); k.set_script(load("res://skripte/glutkorb.gd")); dazu(k, "Glutkorb", p, Vector3(0, z.randf() * 90, 0))
func tuer(n: String, p: Vector3, ry := 0.0, tor := false, offen := false, schloss: StringName = &"") -> void:
	var t := StaticBody3D.new(); t.set_script(load("res://skripte/tuer.gd")); t.tor = tor; t.offen = offen; t.schloss = schloss; dazu(t, n, p, Vector3(0, ry, 0))
	if not tor: return
	for s: Array in [[2.62, 0.24, 0], [-2.62, -0.24, 180]]:
		var k := StaticBody3D.new(); k.set_script(load("res://skripte/schalter.gd")); k.ziel = NodePath("../" + String(t.name)); dazu(k, "Schalter", p + Basis(Vector3.UP, deg_to_rad(ry)) * Vector3(s[0], 1.25, s[1]), Vector3(0, ry + s[2], 0))
		var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(0.34, 0.5, 0.2); f.shape = b; dazu(f, "Form", Vector3.ZERO, Vector3.ZERO, k)
		for q: Array in [[Vector3(0.2, 0.34, 0.12), "gelb", Vector3.ZERO], [Vector3(0.07, 0.07, 0.05), "rot", Vector3(0, 0.07, 0.07)], [Vector3(0.07, 0.07, 0.05), "schwarz", Vector3(0, -0.06, 0.07)]]:
			var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = q[0]; mi.mesh = bm; mi.material_override = mat(q[1]); dazu(mi, "Kasten", q[2], Vector3.ZERO, k)
const KISTEN := {"kiste_holz": [Vector3(1.36, 0.51, 0.58), Vector3(-105, 0, 0)], "spind": [Vector3(0.6, 1.84, 0.5), Vector3(0, -100, 0)], "kiste_metall": [Vector3(1.02, 0.62, 0.54), Vector3(-100, 0, 0)], "truhe": [Vector3(1.3, 0.9, 0.68), Vector3(-75, 0, 0)], "trolley": [Vector3(0.32, 1.04, 0.82), Vector3(0, -110, 0)], "container": [Vector3(2.5, 2.6, 6.1), Vector3(0, -100, 0)], "regal_laden": [Vector3(1.24, 1.66, 0.82), Vector3.ZERO], "regal_buch": [Vector3(1.24, 1.66, 0.82), Vector3.ZERO], "regal_duty": [Vector3(1.24, 1.66, 0.82), Vector3.ZERO]}
func kiste(m: String, titel: String, tabelle: String, p: Vector3, ry := 0.0, schloss: StringName = &"", lager: StringName = &"") -> void:
	var k := StaticBody3D.new(); k.set_script(load("res://skripte/kiste.gd")); k.modell = m; k.masse = KISTEN[m][0]; k.klappe = KISTEN[m][1]; k.titel = titel; k.tabelle = tabelle; k.schloss = schloss; k.lager = lager
	if m in ["container"]: k.suchzeit = 3.0
	dazu(k, "Kiste", p, Vector3(0, ry, 0))
func fest(m: String, p: Vector3, ry: float, s_: Vector3, mitte := Vector3.INF) -> Node3D:
	var k := modell(m, p, ry); huelle(k, Vector3(0, s_.y / 2, 0) if mitte == Vector3.INF else mitte, s_); return k
func notiz(kennung: String, p: Vector3, ry := 0.0) -> void: var k := StaticBody3D.new(); k.set_script(load("res://skripte/notiz.gd")); k.kennung = kennung; dazu(k, "Notiz", p, Vector3(0, ry, 0))
func bank(x: float, z_: float, ry: float) -> void:
	var s := modell("sitzreihe", Vector3(x, 0, z_), ry, "Sitzreihe"); huelle(s, Vector3(0, 0.23, -0.25), Vector3(2.4, 0.46, 0.5)); huelle(s, Vector3(0, 0.66, -0.52), Vector3(2.4, 0.5, 0.10)); zerlegbar(s, "Sitzbank", [&"metall", &"metall", &"stoff", &"stoff"], true)
func palette(x: float, z_: float, ry: float) -> void: var s := modell("palette", Vector3(x, 0, z_), ry, "Palette"); huelle(s, Vector3(0, 0.072, 0), Vector3(1.2, 0.144, 0.8)); zerlegbar(s, "Palette", [&"holz", &"holz", &"holz"], false)
func saeule(x: float, z_: float, h: float) -> void: var s := modell("saeule", Vector3(x, 0, z_), 0, "Saeule"); s.scale.y = h / 5.0; huelle(s, Vector3(0, 2.5, 0), Vector3(0.68, 5, 0.68))
## Haengendes Schild, von beiden Seiten lesbar. ry = Richtung, in die die Vorderseite zeigt
func haenger(tex: String, p: Vector3, ry: float, decke_: float, b := 3.2) -> void:
	var r := Basis(Vector3.UP, deg_to_rad(ry)); var h := b * 0.1875; block("SchildKasten", p, Vector3(b + 0.1, h + 0.06, 0.12), "schwarz", false, Vector3(0, ry, 0))
	schild("Schild", tex, p + r * Vector3(0, 0, 0.065), Vector2(b, h), ry, 0.12); schild("Schild", tex, p - r * Vector3(0, 0, 0.065), Vector2(b, h), ry + 180, 0.12)
	for s: float in [-0.4, 0.4]: block("Stange", (p + r * Vector3(s * b, 0, 0) + Vector3(0, h / 2 + (decke_ - p.y - h / 2) / 2, 0)), Vector3(0.03, decke_ - p.y - h / 2, 0.03), "metall_welt", false)
## Glasfront entlang x
func glas(x0: float, x1: float, zf: float, h: float, n: int, licht_nach: float) -> void:
	var br := (x1 - x0) / n; var l := x1 - x0; var mx := (x0 + x1) / 2
	block("Sturz", Vector3(mx, h + 0.7, zf), Vector3(l, 1.6, 0.35), "wand_welt"); block("Schwelle", Vector3(mx, 0.06, zf), Vector3(l, 0.12, 0.22), "rahmen"); block("Querriegel", Vector3(mx, 3.1, zf), Vector3(l, 0.10, 0.16), "rahmen", false)
	for i in n + 1: block("Pfosten", Vector3(x0 + i * br, h / 2, zf), Vector3(0.12, h, 0.20), "rahmen")
	for i in n:
		for oben in 2:
			var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(br - 0.12, 2.93 if oben == 0 else h - 3.2); mi.mesh = q
			var m: ShaderMaterial = mat("eisglas").duplicate(); m.set_shader_parameter("mass", q.size); m.set_shader_parameter("eis", 0.22 + z.randf() * 0.3); mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dazu(mi, "Scheibe", Vector3(x0 + (i + 0.5) * br, 1.585 if oben == 0 else 3.15 + (h - 3.2) / 2, zf), Vector3(0, 0 if licht_nach > 0 else 180, 0))
	var gr := Node3D.new(); dazu(gr, "Absperrung_unsichtbar"); huelle(gr, Vector3(mx, h / 2, zf), Vector3(l, h, 0.12))
	var zahl := maxi(1, roundi(l / 10.0))
	for i in zahl:
		var a := AreaLight3D.new(); a.area_size = Vector2(l / zahl - 0.4, h - 0.6); a.area_range = 22; licht(a, "Fensterlicht", Vector3(x0 + (i + 0.5) * l / zahl, h / 2 + 0.1, zf + 0.25 * licht_nach), Color(0.64, 0.78, 1.0), 3.6, Vector3(-6, 180 if licht_nach > 0 else 0, 0), true); a.add_to_group("fensterlicht", true); a.shadow_blur = 1.5; _fern(a, 38)

func _waende() -> void:
	g("Waende")
	wand("Wand", "x", 9.15, -48.45, -20.3, 9.4, [[-34.0, 4.4, 3.2]], "beton")
	wand("Wand", "x", 9.15, -20.3, 20.3, 8.4, [[-15.2, 1.12, 2.17], [0.0, 4.4, 3.2]], "wand_welt", true); wand("Wand", "x", 9.15, 20.3, 44.6, 6.4, [[30.0, 5.0, 3.2]], "wand_welt", true)
	wand("Wand", "z", -13.15, -9.15, 9.0, 6.4, [[-5.0, 1.12, 2.17]]); wand("Wand", "z", 13.15, -9.15, 9.0, 6.4, [], "wand_welt", true)
	wand("Wand", "z", -20.15, -9.3, 9.0, 4.4); wand("Wand", "x", -9.15, -20.0, -13.3, 4.4, [[-15.0, 1.12, 2.17]])
	wand("Wand", "z", -20.15, 9.3, 37.6, 9.4, [[21.0, 4.4, 3.2]], "wand_welt", true); wand("Wand", "z", 20.15, 9.3, 33.3, 8.4, [[21.0, 6.0, 3.3]], "wand_welt", true)
	wand("Wand", "z", 44.45, -9.15, 33.6, 6.4, [], "wand_welt", true); wand("Wand", "x", 33.45, 20.3, 44.3, 6.4)
	wand("Wand", "z", -48.45, 9.3, 37.6, 9.4, [], "beton"); wand("Wand", "x", 37.45, -48.3, -20.3, 9.4, [], "beton")
	wand("Wand", "x", 33.45, -20.0, -14.0, 8.4, [], "wand_welt", true); wand("Wand", "x", 33.45, 8.0, 20.0, 8.4, [], "wand_welt", true)
	wand("Wand", "x", -9.0, 38.0, 44.3, 6.4, [[40.0, 1.12, 2.17]])
	# Laengs der Aussenkante gegen Weglaufen
	var zaun := Node3D.new(); dazu(zaun, "Grenze_unsichtbar")
	for q: Array in [[Vector3(-60, 3, -35), Vector3(0.4, 6, 90)], [Vector3(50, 3, -35), Vector3(0.4, 6, 90)], [Vector3(-5, 3, -60), Vector3(112, 6, 0.4)], [Vector3(-54, 3, 9.3), Vector3(12, 6, 0.4)], [Vector3(47, 3, 9.3), Vector3(6, 6, 0.4)]]: huelle(zaun, q[0], q[1])
	tuer("TorHalle", Vector3(0, 0, 9.15), 0, true); tuer("TuerDienst", Vector3(-13.15, 0, -5), 90); tuer("TuerDienstHalle", Vector3(-15.2, 0, 9.15), 0); tuer("TuerVorfeld", Vector3(-15, 0, -9.15), 0)
	tuer("TorFracht", Vector3(-20.15, 0, 21), 90, true); tuer("TorFrachtVorfeld", Vector3(-34, 0, 9.15), 0, true); tuer("TuerGates", Vector3(40, 0, -9.0), 0)
	block("AusgangKasten", Vector3(-12.93, 2.55, -5), Vector3(0.10, 0.34, 0.66), "schwarz", false); schild("Notausgang", "notausgang", Vector3(-12.87, 2.55, -5), Vector2(0.62, 0.31), 90, 1.8); schild("DienstgangSchild", "schild_dienstgang", Vector3(-12.99, 1.75, -6.75), Vector2(1.9, 0.36), 90); schild("Warnung", "schild_warnung", Vector3(-3.5, 1.85, 8.985), Vector2(2.4, 0.45), 180); schild("NurPersonal", "schild_dienst", Vector3(-12.99, 1.75, -3.6), Vector2(1.28, 0.24), 90)

func _dienstgang() -> void:
	g("Dienstgang"); boden("Boden", -20.3, -9.15, -13.3, 9.15); decke(-20.0, -9.0, -13.3, 9.0, 3.0, 4.3); spiegel(-20, -9, -13.3, 9, 3)
	wand("Wand", "z", -17.0, 2.0, 9.0, 3.0, [[4.0, 1.12, 2.17]]); wand("Wand", "x", 2.0, -20.0, -17.15, 3.0)
	tuer("TuerFunk", Vector3(-17.0, 0, 4.0), 90); schild("FunkSchild", "schild_funk", Vector3(-16.84, 1.8, 5.6), Vector2(1.3, 0.24), 90)
	for q: Array in [[-15.2, -6.5, true], [-15.2, 0.0, false], [-15.2, 6.0, true]]: leuchte(q[0], 3.0, q[1], q[2], 7, 3.2, q[1] < 0, 0.0)
	leuchte(-18.5, 3.0, 6.0, true, 6, 2.6)
	for i in 5: kiste("spind", "Spind", "spind_personal", Vector3(-19.72, 0, -7.6 + i * 0.64), 90, &"brechstange" if i == 3 else &"")
	fest("generator", Vector3(-18.6, 0, 1.3), 0, Vector3(1.6, 1.0, 0.9)); fest("schreibtisch", Vector3(-19.4, 0, 6.6), 90, Vector3(1.6, 0.76, 0.76))
	var f := StaticBody3D.new(); f.set_script(load("res://skripte/funk.gd")); dazu(f, "Funkgeraet", Vector3(-19.45, 0.757, 7.15), Vector3(0, 100, 0))
	fest("bistrostuhl", Vector3(-18.6, 0, 6.8), 60, Vector3(0.4, 0.8, 0.4)); kiste("kiste_metall", "Werkzeugkiste", "werkzeug", Vector3(-19.4, 0, 2.6), 0); kiste("spind", "Spind", "spind_personal", Vector3(-17.7, 0, 8.68), 180)
	notiz("marit1", Vector3(-19.2, 0.76, 6.1), 70); notiz("brandt2", Vector3(-17.8, 0.006, 5.6), 20); notiz("wetter", Vector3(-15.0, 0.006, 2.6), 100); notiz("abwurf", Vector3(-19.2, 0.76, 7.5), 40); schild("Lageplan", "plakat_evak", Vector3(-13.32, 1.7, 1.2), Vector2(0.6, 0.85), -90)
	palette(-14.0, 7.4, 85); modell("feuerloescher", Vector3(-13.45, 0.75, -2.0), 180, "Feuerloescher")

func _halle() -> void:
	g("Abflughalle"); boden("Boden", -20.15, 9.15, 20.15, 33.9); decke(-20.0, 9.3, 20.0, 33.3, 7.0, 8.3); spiegel(-20, 9.3, 20, 33.3, 7); glas(-14, 8, 33.45, 7.0, 8, -1)
	for q: Array in [[-10, 14.5], [0, 14.5], [-10, 25], [0, 25]]: saeule(q[0], q[1], 7.0)
	for q: Array in [[-15, 13, true], [-5, 13, false], [4, 13, true], [14, 13, true], [-15, 21, false], [-5, 20, true], [4, 20, false], [14, 20, true], [-14, 28, true], [-5, 28, false], [3, 28, true]]: leuchte(q[0], 7.0, q[1], q[2], 14, 11.0, q[0] == -5 or q[0] == 14)
	# Check-in vor der Glasfront
	for i in 7: fest("checkin", Vector3(-12.6 + i * 2.7, 0, 29.4), 180, Vector3(2.6, 1.05, 0.9), Vector3(0.15, 0.52, 0))
	block("Vordach", Vector3(-4.5, 3.48, 29.4), Vector3(19.5, 0.16, 1.4), "lack_dunkel", false); for x: float in [-14.0, 5.1]: block("VordachStuetze", Vector3(x, 1.7, 29.4), Vector3(0.2, 3.4, 0.2), "rahmen")
	for i in 4: var s := modell("absperrung", Vector3(-11.0 + i * 4.2, 0, 26.6), z.randf_range(-20, 20), "Absperrung"); huelle(s, Vector3(0.9, 0.5, 0), Vector3(1.9, 1.0, 0.1))
	for q: Array in [[-14.5, 17, 0], [-14.5, 18.6, 180], [-6, 17, 0], [-6, 18.7, 180], [-14.5, 22.5, 90], [-3.4, 21.7, -80]]: bank(q[0], q[1], q[2])
	block("Farbband", Vector3(-19.98, 2.7, 13.9), Vector3(0.03, 0.5, 9.4), "gelb", false); block("Farbband", Vector3(-19.98, 2.7, 28.3), Vector3(0.03, 0.5, 10.0), "gelb", false); block("Farbband", Vector3(19.98, 3.6, 13.6), Vector3(0.03, 0.5, 8.6), "gelb", false)
	# Sicherheitskontrolle
	for z_: float in [14.6, 18.8]: fest("roentgen", Vector3(9.6, 0, z_), 0, Vector3(3.7, 0.7, 0.75)); var ts := modell("torsonde", Vector3(9.6, 0, z_ + 1.6), 90, "Torsonde"); huelle(ts, Vector3(-0.47, 1.1, 0), Vector3(0.1, 2.2, 0.5)); huelle(ts, Vector3(0.47, 1.1, 0), Vector3(0.1, 2.2, 0.5))
	for q: Array in [[4.6, 12.6, 90], [4.4, 17.6, 82], [5.0, 22.2, 96], [12.8, 22.8, 5]]: fest("barrikade", Vector3(q[0], 0, q[1]), q[2], Vector3(2.4, 0.92, 0.46))
	for q: Array in [[9.6, 12.2], [9.6, 23.0]]: fest("trennwand", Vector3(q[0], 0, q[1]), 90, Vector3(2.4, 1.9, 0.1))
	haenger("schild_sicherheit", Vector3(7.0, 4.4, 17.2), -90, 7.0, 4.2); haenger("schild_halle", Vector3(0, 4.7, 12.0), 0, 7.0, 4.2); haenger("schild_fracht", Vector3(-17.6, 4.3, 21), 90, 7.0, 3.2); haenger("schild_laeden", Vector3(17.6, 4.6, 21), -90, 7.0, 3.6)
	schild("Plakat", "plakat_waffen", Vector3(12.5, 1.7, 9.32), Vector2(0.9, 1.27), 0); schild("Plakat", "plakat_reise", Vector3(-6.5, 1.7, 9.32), Vector2(0.9, 1.27), 0); schild("Plakat", "plakat_evak", Vector3(4.5, 1.7, 9.32), Vector2(0.9, 1.27), 0)
	# Sicherheitszentrale
	wand("Wand", "z", 8.0, 24.0, 33.3, 3.4, [[31.5, 1.12, 2.17]]); wand("Wand", "x", 24.0, 8.15, 20.0, 3.4, [[14.0, 1.12, 2.17]]); block("Raumdecke", Vector3(14.0, 3.45, 28.6), Vector3(12.0, 0.12, 9.6), "lack_dunkel")
	tuer("TuerZentrale", Vector3(14.0, 0, 24.0), 0); tuer("TuerZentraleHinten", Vector3(8.0, 0, 31.5), 90)
	leuchte(12, 3.38, 28, true, 7, 3.4, true); leuchte(17, 3.38, 29, true, 7, 3.0)
	for i in 5: kiste("spind", "Waffenspind" if i < 2 else "Spind der Security", "spind_security", Vector3(19.7, 0, 25.6 + i * 0.64), -90, &"brechstange" if i < 2 else &"")
	fest("schreibtisch", Vector3(12.0, 0, 32.6), 180, Vector3(1.6, 0.76, 0.76)); fest("schreibtisch", Vector3(14.2, 0, 32.6), 180, Vector3(1.6, 0.76, 0.76)); kiste("kiste_metall", "Vorräte der Security", "lager_security", Vector3(17.6, 0, 32.8), 180, &"", &"security")
	var bett := modell("schlafplatz", Vector3(9.4, 0, 26.6), 0, "Schlafplatz"); bett.name = "Feldbett"; modell("schlafplatz", Vector3(10.8, 0, 26.4), 4, "Feldbett")
	notiz("falk", Vector3(11.4, 0.765, 32.45), 170); notiz("security1", Vector3(14.4, 0.76, 32.5), 170); notiz("security2", Vector3(5.6, 0.006, 25.2), 40)
	lagerfeuer(Vector3(13.6, 0, 20.4))
	g("KofferHalle"); for q: Array in [[-7.6, 23.4, 30, 0, Color(0.33, 0.035, 0.035)], [-13.0, 25.2, 110, 1, Color(0.13, 0.14, 0.155)], [2.4, 23.0, 200, 2, Color(0.045, 0.085, 0.15)], [7.2, 11.2, -30, 0, Color(0.42, 0.43, 0.45)], [-17.6, 30.6, 60, 2, Color(0.16, 0.10, 0.065)]]: koffer(Vector3(q[0], 0, q[1]), q[2], q[3], q[4])

func _laeden() -> void:
	g("Ladenzeile"); boden("Boden", 20.15, 9.15, 44.45, 33.45); decke(20.3, 9.3, 44.3, 33.3, 4.5, 6.3); spiegel(20.3, 9.3, 44.3, 33.3, 4.5)
	for q: Array in [[24, 13, true], [31, 14, false], [24, 21, true], [31, 21, true], [40, 20.3, false], [38, 28, true], [25, 30, true], [40, 13.5, true]]: leuchte(q[0], 4.5, q[1], q[2], 9, 5.0, q[0] == 31 or q[0] == 38)
	wand("Wand", "z", 33.0, 22.5, 33.3, 4.5, [[28.0, 5.0, 3.0]], "wand_nacht"); wand("Wand", "x", 22.5, 33.15, 44.3, 4.5, [], "wand_nacht"); wand("Wand", "x", 26.0, 20.3, 30.15, 4.5, [[25.0, 6.0, 3.0]], "wand_rot"); wand("Wand", "z", 30.0, 26.15, 33.3, 4.5, [], "wand_rot"); wand("Wand", "z", 35.0, 9.3, 18.15, 4.5, [[13.6, 4.5, 3.0]], "wand_gruen"); wand("Wand", "x", 18.0, 35.15, 44.3, 4.5, [], "wand_gruen")
	schild("Duty", "laden_duty", Vector3(32.82, 3.72, 28.0), Vector2(5.0, 0.94), -90, 0.35); schild("Burger", "laden_burger", Vector3(25.0, 3.72, 25.82), Vector2(5.4, 1.01), 180, 0.35); schild("Buch", "laden_buch", Vector3(34.82, 3.72, 13.6), Vector2(4.4, 0.83), -90, 0.35)
	# Duty-free: hier schlafen die Gestrandeten
	for q: Array in [[36, 31.8], [38.6, 31.8], [41.2, 31.8], [36, 24.4], [41.6, 24.4]]: kiste("regal_duty", "Regal", "duty", Vector3(q[0], 0, q[1]))
	fest("kasse", Vector3(34.6, 0, 24.6), 90, Vector3(2.0, 1.05, 0.65)); kiste("kiste_holz", "Vorräte der Gestrandeten", "lager_gestrandete", Vector3(43.2, 0, 28.2), -90, &"", &"gestrandete"); lagerfeuer(Vector3(38.8, 0, 28.2))
	for q: Array in [[37.0, 28.0, 80], [38.8, 30.2, 5], [40.6, 27.0, -60], [39.0, 26.4, 170]]: modell("schlafplatz", Vector3(q[0], 0, q[1]), q[2], "Lager")
	var ws := modell("windschutz", Vector3(42.0, 0, 26.2), 70, "Plane"); huelle(ws, Vector3(0, 0.95, 0), Vector3(2.0, 1.9, 0.3))
	# Burgerladen
	fest("grill", Vector3(23.6, 0, 32.8), 180, Vector3(2.5, 0.95, 0.8)); fest("kasse", Vector3(25.2, 0, 29.0), 180, Vector3(2.0, 1.05, 0.65)); fest("kasse", Vector3(23.1, 0, 29.0), 180, Vector3(2.0, 1.05, 0.65))
	kiste("truhe", "Kühltruhe", "burger", Vector3(27.0, 0, 32.8), 180); kiste("truhe", "Kühltruhe", "burger", Vector3(28.6, 0, 32.8), 180); kiste("kiste_metall", "Lagerkiste", "burger", Vector3(20.9, 0, 31.4), 90)
	for q: Array in [[22.4, 23.0], [26.0, 23.4], [29.2, 22.8], [28.0, 18.0], [24.4, 16.8]]:
		fest("bistrotisch", Vector3(q[0], 0, q[1]), 0, Vector3(0.6, 0.76, 0.6))
		for r: float in [z.randf_range(0, 360), z.randf_range(0, 360)]: var st := modell("bistrostuhl", Vector3(q[0], 0, q[1]) + Basis(Vector3.UP, deg_to_rad(r)) * Vector3(0, 0, 0.7), r, "Stuhl"); huelle(st, Vector3(0, 0.3, 0), Vector3(0.36, 0.6, 0.36))
	# Buchladen
	for q: Array in [[38.0, 11.2], [40.6, 11.2], [38.0, 14.2], [40.6, 14.2]]: kiste("regal_buch", "Bücherregal", "buch", Vector3(q[0], 0, q[1]))
	fest("kasse", Vector3(43.4, 0, 15.6), -90, Vector3(2.0, 1.05, 0.65)); kiste("trolley", "Trolley", "trolley", Vector3(36.0, 0, 17.4), 160)
	for q: Array in [[31.4, 16.0, 20], [21.6, 17.4, 90]]: fest("barrikade", Vector3(q[0], 0, q[1]), q[2], Vector3(2.4, 0.92, 0.46))
	var ta := StaticBody3D.new(); ta.set_script(load("res://skripte/tausch.gd")); dazu(ta, "Tausch", Vector3(21.6, 0, 20.4), Vector3(0, -90, 0)); schild("Tauschschild", "schild_tausch", Vector3(21.17, 0.42, 20.4), Vector2(1.4, 0.26), -90); notiz("karin", Vector3(21.42, 0.765, 20.9), -80)
	haenger("schild_gates", Vector3(30, 3.75, 11.0), 180, 4.5, 3.0); notiz("laden1", Vector3(43.4, 1.045, 15.2), 90); notiz("laden2", Vector3(34.6, 1.045, 24.2), -80); notiz("ove2", Vector3(28.0, 0.755, 18.0), 25); schild("Plakat", "plakat_reise", Vector3(20.32, 1.7, 13.6), Vector2(0.9, 1.27), 90); palette(33.6, 11.0, 80)

func _fracht() -> void:
	g("Frachthalle"); boden("Boden", -48.45, 9.15, -20.15, 37.45, "beton"); decke(-48.3, 9.3, -20.3, 37.3, 8.2, 9.3, false); spiegel(-48.3, 9.3, -20.3, 37.3, 8.5)
	for i in 5: block("Traeger", Vector3(-34.3, 8.5, 12.0 + i * 5.7), Vector3(28.0, 0.5, 0.25), "rahmen", false)
	for q: Array in [[-42, 15, true], [-34, 14, true], [-26, 15, false], [-42, 25, false], [-33, 26, true], [-25, 28, true], [-43, 33, true]]: leuchte(q[0], 8.2, q[1], q[2], 15, 12.0, q[0] == -33 or q[0] == -42)
	for i in 3: for j in 4: var rg := modell("regal_lager%d" % (1 + (i + j) % 2), Vector3(-42.5 + i * 5.4, 0, 20.4 + j * 2.85), 90, "Schwerlastregal"); huelle(rg, Vector3(0, 2.1, 0), Vector3(2.75, 4.2, 1.1))
	kiste("container", "Container 7", "waffen", Vector3(-44.8, 0, 35.4), 90, &"karte"); schild("Sieben", "schild_fracht", Vector3(-41.6, 3.0, 36.9), Vector2(1.3, 0.24), 90)
	for q: Array in [["a", -45.0, 0, 11.6, 90], ["b", -45.2, 2.62, 11.5, 90], ["b", -24.0, 0, 35.6, 90], ["a", -24.4, 2.62, 35.5, 88]]: fest("frachtcontainer_" + q[0], Vector3(q[1], q[2], q[3]), q[4], Vector3(2.5, 2.6, 6.1))
	fest("gabelstapler", Vector3(-30.2, 0, 14.6), 35, Vector3(1.2, 2.2, 1.9), Vector3(0, 1.1, -0.2))
	for q: Array in [[-39.6, 13.4, 5], [-38.2, 13.6, 94], [-36.6, 34.6, 0], [-29.4, 33.6, 20], [-22.0, 13.0, -90], [-40.0, 34.8, 184], [-22.0, 15.2, -88]]: kiste("kiste_holz", "Frachtkiste", "fracht", Vector3(q[0], 0, q[1]), q[2], &"brechstange" if int(q[2]) % 5 == 4 or q[2] == 184 else &"")
	for q: Array in [[-27.4, 11.4, 5], [-25.8, 13.2, 0], [-36.4, 17.0, 12], [-33.0, 35.8, 90], [-47.0, 17.5, 88]]: palette(q[0], q[1], q[2])
	for q: Array in [[Vector3(-34, 0.004, 15.4), Vector3(0.12, 0.004, 12.2)], [Vector3(-30.6, 0.004, 15.4), Vector3(0.12, 0.004, 12.2)], [Vector3(-27.0, 0.004, 23.0), Vector3(13.5, 0.004, 0.12)], [Vector3(-25.4, 0.004, 19.2), Vector3(10.4, 0.004, 0.12)], [Vector3(-40.8, 0.004, 32.6), Vector3(0.12, 0.004, 9.0)]]: block("Markierung", q[0], q[1], "gelb", false)
	block("Farbband", Vector3(-34.3, 1.9, 37.28), Vector3(28.0, 0.35, 0.03), "gelb", false); block("Farbband", Vector3(-48.28, 1.9, 23.3), Vector3(0.03, 0.35, 28.0), "gelb", false)
	# Lager der Frachtarbeiter
	kiste("kiste_metall", "Vorräte der Frachtarbeiter", "lager_arbeiter", Vector3(-21.2, 0, 29.4), -90, &"", &"arbeiter"); kiste("kiste_metall", "Werkzeugkiste", "werkzeug", Vector3(-21.2, 0, 26.6), -90); lagerfeuer(Vector3(-25.0, 0, 28.6))
	for q: Array in [[-23.2, 30.8, 80], [-26.8, 30.4, 10], [-26.6, 26.6, 100]]: modell("schlafplatz", Vector3(q[0], 0, q[1]), q[2], "Lager")
	for q: Array in [[-28.4, 27.0, 100], [-26.0, 24.2, 8]]: fest("barrikade", Vector3(q[0], 0, q[1]), q[2], Vector3(2.4, 0.92, 0.46))
	fest("schreibtisch", Vector3(-21.0, 0, 32.4), -90, Vector3(1.6, 0.76, 0.76)); notiz("fracht1", Vector3(-21.0, 0.76, 32.6), 80); notiz("zoll", Vector3(-28.4, 0.006, 34.6), -20); notiz("fracht2", Vector3(-31.0, 0.006, 16.4), 30); notiz("rolf", Vector3(-28.6, 0.006, 13.2), 70)

func _gates() -> void:
	g("Gates"); boden("Boden", 13.3, -9.6, 44.45, 9.15); decke(13.3, -9.0, 44.3, 9.0, 5.0, 6.3); spiegel(13.3, -9, 44.3, 9, 5); glas(13.3, 38.0, -9.0, 5.0, 9, 1)
	for q: Array in [[18, -3, true], [18, 4, false], [26, 3, true], [26, -4, false], [34, -3, true], [34, 4, false], [41, 0, true]]: leuchte(q[0], 5.0, q[1], q[2], 9, 5.5, q[0] == 26)
	for q: Array in [[20.5, -5.4], [31.5, -5.4], [20.5, 5.0], [36.5, 5.0]]: saeule(q[0], q[1], 5.0)
	for q: Array in [[16.5, -4.5, 0], [16.5, -2.9, 180], [16.5, 1.2, 0], [16.5, 2.8, 180], [25.5, -4.5, 0], [25.5, -2.9, 180], [25.0, 1.0, 0], [35.4, -3.9, 90], [36.9, -3.9, -90]]: bank(q[0], q[1], q[2])
	for x: float in [21.5, 32.5]: var t := modell("tresen", Vector3(x, 0, -7.4), 0, "Gateschalter"); huelle(t, Vector3(0, 0.54, 0), Vector3(3.36, 1.09, 0.78)); haenger("schild_gates", Vector3(x, 3.6, -7.2), 0, 5.0, 2.8)
	kiste("trolley", "Bordtrolley", "trolley", Vector3(14.0, 0, 7.6), 90); kiste("trolley", "Bordtrolley", "trolley", Vector3(14.0, 0, 7.0), 82); kiste("trolley", "Bordtrolley", "trolley", Vector3(42.6, 0, -6.6), -30); kiste("kiste_metall", "Wartungskiste", "werkzeug", Vector3(43.8, 0, 2.4), -90); kiste("kiste_metall", "Wartungskiste", "werkzeug", Vector3(42.0, 0, 8.6), 180); kiste("spind", "Spind", "spind_personal", Vector3(44.0, 0, 5.0), -90); kiste("spind", "Spind", "spind_personal", Vector3(44.0, 0, 5.64), -90)
	notiz("gate", Vector3(21.2, 1.095, -7.4), 15); palette(39.0, 7.0, 15); palette(23.0, 7.6, 80); modell("feuerloescher", Vector3(13.45, 0.75, 1.0), 0, "Feuerloescher")
	schild("AusgangGates", "notausgang", Vector3(40, 2.55, -8.83), Vector2(0.62, 0.31), 0, 1.8)
	g("KofferGates"); for q: Array in [[18.8, -1.4, 30, 1, Color(0.46, 0.27, 0.06)], [28.2, -5.8, 110, 0, Color(0.07, 0.12, 0.09)], [23.0, 3.6, 200, 2, Color(0.045, 0.085, 0.15)], [33.4, 1.4, -30, 0, Color(0.33, 0.035, 0.035)], [29.0, 7.0, 60, 1, Color(0.03, 0.15, 0.17)], [38.6, -1.0, 12, 2, Color(0.13, 0.14, 0.155)]]: koffer(Vector3(q[0], 0, q[1]), q[2], q[3], q[4])

func _hangar() -> void:
	g("Hangar"); boden("Boden", -52.15, -44.15, -25.85, -17.85, "beton"); decke(-52, -44, -26, -18, 9.0, 9.2, false); spiegel(-52, -44, -26, -18, 9)
	wand("Wand", "x", -44.0, -52.15, -25.85, 9.2, [], "wellblech"); wand("Wand", "x", -18.0, -52.15, -25.85, 9.2, [], "wellblech"); wand("Wand", "z", -26.0, -43.85, -18.15, 9.2, [[-22.0, 1.12, 2.17]], "wellblech"); wand("Wand", "z", -52.0, -43.85, -18.15, 9.2, [[-31.0, 20.0, 6.2]], "wellblech")
	for z_: float in [-36.0, -26.0]: var t := block("Schiebetor", Vector3(-51.75, 3.1, z_), Vector3(0.14, 6.2, 10.05), "lack_hell"); t.add_to_group("hangartor", true); for i in 4: block("Rippe", Vector3(-51.66, 3.1, z_ - 3.75 + i * 2.5), Vector3(0.08, 6.1, 0.12), "rahmen", false)
	for i in 9: block("Rippe", Vector3(-25.8, 4.6, -43.6 + i * 3.1), Vector3(0.12, 9.2, 0.14), "rahmen", false); block("Rippe", Vector3(-51 + i * 3.0, 4.6, -17.8), Vector3(0.14, 9.2, 0.12), "rahmen", false)
	tuer("TuerHangar", Vector3(-26.0, 0, -22.0), 90); schild("HangarSchild", "schild_hangar", Vector3(-25.83, 3.1, -22.0), Vector2(4.2, 0.79), 90, 0.5)
	for i in 4: block("Traeger", Vector3(-39, 8.6, -41 + i * 6.7), Vector3(25.7, 0.5, 0.25), "rahmen", false)
	for q: Array in [[-33, -24, true], [-45, -31, true], [-33, -38, false]]: leuchte(q[0], 8.4, q[1], q[2], 16, 13.0, true)
	var f := StaticBody3D.new(); f.set_script(load("res://skripte/flugzeug.gd")); dazu(f, "Fluchtflugzeug", Vector3(-39, 0, -31), Vector3(0, -90, 0)); var m: Node3D = load("res://modelle/fluchtflugzeug.glb").instantiate(); dazu(m, "Modell", Vector3.ZERO, Vector3.ZERO, f)
	for q: Array in [[Vector3(0, 1.9, 0.6), Vector3(1.8, 2.2, 8.0)], [Vector3(0, 2.3, -4.4), Vector3(0.8, 0.9, 3.2)], [Vector3(1.58, 0.45, 0.25), Vector3(0.35, 0.9, 0.9)], [Vector3(-1.58, 0.45, 0.25), Vector3(0.35, 0.9, 0.9)], [Vector3(2.55, 2.5, 1.4), Vector3(0.8, 0.8, 3.0)], [Vector3(-2.55, 2.5, 1.4), Vector3(0.8, 0.8, 3.0)]]: var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = q[1]; c.shape = b; dazu(c, "Form", q[0], Vector3.ZERO, f)
	kiste("kiste_holz", "Ersatzteilkiste", "hangar", Vector3(-31.0, 0, -42.8), 0); kiste("kiste_metall", "Werkzeugkiste", "werkzeug", Vector3(-28.0, 0, -43.2), 0); kiste("spind", "Spind des Piloten", "spind_personal", Vector3(-26.5, 0, -40.0), -90); kiste("kiste_holz", "Ersatzteilkiste", "hangar", Vector3(-44.0, 0, -19.0), 180)
	fest("schreibtisch", Vector3(-26.9, 0, -36.6), -90, Vector3(1.6, 0.76, 0.76)); notiz("ove1", Vector3(-26.9, 0.76, -36.4), 100); notiz("bamse", Vector3(-26.95, 0.76, -36.95), 80); notiz("nils", Vector3(-30.0, 0.006, -41.9), 20); notiz("hangar", Vector3(-28.4, 0.006, -24.4), 60); palette(-28.4, -28.0, 10); palette(-34.0, -19.2, 0)

func _vorfeld() -> void:
	g("Vorfeld"); var t := StaticBody3D.new(); t.set_script(load("res://skripte/tank.gd")); dazu(t, "Tankwagen", Vector3(24, 0, -34), Vector3(0, 200, 0)); var m: Node3D = load("res://modelle/tankwagen.glb").instantiate(); dazu(m, "Modell", Vector3.ZERO, Vector3.ZERO, t)
	var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(2.3, 2.9, 7.4); c.shape = b; dazu(c, "Form", Vector3(0, 1.45, 0), Vector3.ZERO, t)
	for q: Array in [["a", -23.6, -14.6, 20], ["b", 33, -22, 70]]: fest("frachtcontainer_" + q[0], Vector3(q[1], -0.1, q[2]), q[3], Vector3(2.5, 2.6, 6.1))
	kiste("kiste_holz", "Zugeschneite Kiste", "hangar", Vector3(36.5, 0, -24.5), 40); kiste("kiste_holz", "Zugeschneite Kiste", "fracht", Vector3(8, 0, -47), -20)
	# Schneehuegel als Deckung und Windlichter, die den Weg zeigen
	for i in 16:
		var p := Vector3(z.randf_range(-22, 46), -0.05, z.randf_range(-56, -15)); if p.distance_to(Vector3(-3, 0, -31)) < 21 or p.distance_to(Vector3(24, 0, -34)) < 6 or p.distance_to(TURM) < 9 or p.x > 28 and p.z < -30: continue
		var h := modell("schneewehe", p, z.randf() * 360, "Wehe"); h.scale = Vector3(z.randf_range(4, 9), z.randf_range(0.5, 1.5), z.randf_range(3, 6)); (h.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).material_override = mat("schnee_draussen")
	for p: Vector3 in [Vector3(-15, 0, -13), Vector3(-19, 0, -17), Vector3(-22.5, 0, -20), Vector3(40, 0, -13), Vector3(36, 0, -19), Vector3(31, 0, -26), Vector3(27.5, 0, -30.5)]:
		block("Pfahl", p + Vector3(0, 0.6, 0), Vector3(0.06, 1.2, 0.06), "metall_welt", false); var k := block("Blinklicht", p + Vector3(0, 1.26, 0), Vector3(0.14, 0.14, 0.14), "gelb", false); var gm := StandardMaterial3D.new(); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gm.albedo_color = Color(5, 2.2, 0.4); k.material_override = gm
		var l := OmniLight3D.new(); l.omni_range = 6; l.light_volumetric_fog_energy = 4.0; licht(l, "Windlicht", p + Vector3(0, 1.4, 0), Color(1.0, 0.55, 0.15), 1.6); _fern(l, 34)
	for q: Array in [[-90.0, -20.3], [44.6, 90.0]]: var so := MeshInstance3D.new(); var sp_ := PlaneMesh.new(); sp_.size = Vector2(q[1] - q[0], 18.7); so.mesh = sp_; so.material_override = mat("schnee_draussen"); dazu(so, "SchneefeldHof", Vector3((q[0] + q[1]) / 2, -0.02, -0.2)); huelle(so, Vector3(0, -0.23, 0), Vector3(q[1] - q[0], 0.5, 18.7))
	var su := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(120, 60); su.mesh = pm; su.material_override = mat("schnee_draussen"); dazu(su, "SchneefeldSued", Vector3(0, -0.02, 63.4))
	var f2 := FogVolume.new(); f2.size = Vector3(70, 20, 30); f2.material = (w.get_node("Draussen/Schneesturm") as FogVolume).material; dazu(f2, "SchneesturmSued", Vector3(0, 9, 48.8))
	_flocken("SchneeSpieler", Vector3(0, 4, -20), Vector3(13, 5, 13), 2600, Vector3(8.0, -1.8, 0.6), 2.4, 0.05, Color(0.93, 0.96, 1, 0.8))

## Garage des Winterdienstes, hinten auf dem Vorfeld
func _garage() -> void:
	g("Winterdienst"); boden("Boden", 33.85, -46.15, 48.15, -35.85, "beton"); decke(34, -46, 48, -36, 4.6, 4.8, false); spiegel(34, -46, 48, -36, 4.6)
	wand("Wand", "x", -46.0, 33.85, 48.15, 4.8, [], "wellblech"); wand("Wand", "x", -36.0, 33.85, 48.15, 4.8, [[38.0, 4.4, 3.2], [45.6, 1.12, 2.17]], "wellblech")
	wand("Wand", "z", 34.0, -45.85, -36.15, 4.8, [], "wellblech"); wand("Wand", "z", 48.0, -45.85, -36.15, 4.8, [], "wellblech")
	tuer("TorWinter", Vector3(38.0, 0, -36.0), 0, true); tuer("TuerWinter", Vector3(45.6, 0, -36.0), 0); schild("WinterSchild", "schild_winter", Vector3(41.9, 3.6, -35.83), Vector2(3.4, 0.64), 0, 0.5)
	for i in 3: block("Traeger", Vector3(41, 4.35, -44 + i * 3.0), Vector3(13.7, 0.3, 0.2), "rahmen", false)
	leuchte(38, 4.2, -41, true, 9, 6.0, true); leuchte(45, 4.2, -40.5, true, 8, 4.0)
	kiste("kiste_metall", "Werkzeugkiste", "werkzeug", Vector3(47.4, 0, -43.0), -90); kiste("kiste_holz", "Ersatzteilkiste", "hangar", Vector3(42.4, 0, -45.3), 0); kiste("spind", "Spind", "spind_winter", Vector3(47.6, 0, -39.4), -90); kiste("spind", "Spind", "spind_winter", Vector3(47.6, 0, -40.04), -90); kiste("spind", "Spind", "spind_winter", Vector3(47.6, 0, -40.68), -90, &"brechstange")
	fest("schreibtisch", Vector3(45.2, 0, -45.4), 0, Vector3(1.6, 0.76, 0.76)); notiz("winter1", Vector3(44.8, 0.76, -45.3), 15); notiz("raupe", Vector3(45.4, 0.76, -45.35), -12); modell("schlafplatz", Vector3(35.0, 0, -44.6), 0, "Lager"); notiz("jonas", Vector3(35.6, 0.006, -43.8), -30); ding(&"kanister", Vector3(35.9, 0, -45.3)); ding(&"tee", Vector3(35.7, 0, -44.5))

	var ra := StaticBody3D.new(); ra.set_script(load("res://skripte/schneeraupe.gd")); dazu(ra, "Schneeraupe", Vector3(38.0, 0, -41.0), Vector3.ZERO); var rm: Node3D = load("res://modelle/schneeraupe.glb").instantiate(); dazu(rm, "Modell", Vector3.ZERO, Vector3.ZERO, ra)
	for q: Array in [[Vector3(0, 0.7, -0.1), Vector3(2.9, 1.4, 3.9)], [Vector3(0, 2.0, 0.4), Vector3(1.9, 1.2, 1.7)], [Vector3(0, 0.6, 2.3), Vector3(3.2, 1.2, 0.4)]]: var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = q[1]; c.shape = b; dazu(c, "Form", q[0], Vector3.ZERO, ra)

## Was herumsteht und liegt: gibt den Hallen Alter und Geschichte. [Modell, x, y, z, Drehung, fest?]
const DEKO := [
	# Gepaeckausgabe
	["kamera", -12.98, 3.5, 6.2, 90], ["kamera", 12.98, 3.5, -7.6, -90], ["uhr", -4.6, 3.1, 8.98, 180], ["schild_nass", 1.4, 0, -5.9, 25], ["schild_nass", 6.4, 0, -6.6, -60], ["muellsack", -12.5, 0, 5.75, 20], ["muellsack", -12.1, 0, 6.35, 140], ["muellsack", -12.6, 0, 6.6, 250], ["karton", 12.4, 0, -7.9, 4, 1], ["karton", 12.35, 0.39, -7.95, 22], ["karton", 11.75, 0, -8.3, 75, 1], ["feuermelder", -12.98, 1.4, -6.2, 90], ["klemmbrett", 10.2, 1.092, -0.75, 70], ["muellsack", 9.2, 0, -8.35, 80], ["kissen", -10.6, 0.46, 2.0, 95], ["kissen", 5.8, 0.46, 7.75, 170], ["weste", 0.9, 0.42, -0.95, 95],
	# Dienstgang und Funkraum
	["schaltkasten", -13.6, 0, -7.8, -90, 1], ["karton", -14.0, 0, 1.0, 85, 1], ["karton", -14.05, 0, 1.75, 100, 1], ["karton", -14.0, 0.39, 1.3, 70], ["eimer", -13.7, 0, 3.0, 10], ["sackkarre", -13.8, 0, 4.4, -90, 1], ["rack", -17.35, 0, 7.6, -90, 1], ["kissen", -18.7, 0.0, 3.0, 10], ["radio", -19.6, 0, 5.1, 80], ["uhr", -18.6, 2.3, 2.17, 0], ["klemmbrett", -19.3, 0.765, 6.75, 100],
	# Abflughalle
	["kamera", -19.96, 4.6, 17.5, 90], ["kamera", 19.96, 4.8, 13.0, -90], ["kamera", 8.17, 3.1, 25.5, -90], ["uhr", -8.6, 3.4, 9.32, 0], ["feuermelder", 2.9, 1.4, 9.32, 0], ["wagen", -18.4, 0, 25.6, 90, 1], ["wagen", 4.4, 0, 27.0, 14, 1], ["betonsperre", 2.7, 0, 15.3, 90, 1], ["betonsperre", 2.8, 0, 20.1, 84, 1], ["betonsperre", 3.0, 0, 24.3, 100, 1], ["suchgeraet", 7.6, 0, 15.9, 30], ["muellsack", -19.3, 0, 11.0, 0], ["muellsack", -18.8, 0, 11.5, 90], ["muellsack", -19.4, 0, 11.8, 200], ["karton", 18.9, 0, 10.2, 12, 1], ["karton", 19.3, 0, 10.9, 90, 1], ["karton", 19.0, 0.39, 10.4, 48], ["schild_nass", -11.2, 0, 20.4, 40], ["kissen", -14.2, 0.46, 17.0, 5], ["weste", -5.6, 0.46, 18.8, 88], ["weste", -1.0, 0, 31.6, 15], ["muellsack", 4.7, 0, 31.8, 60], ["tafel", 17.2, 0, 17.6, -110, 1],
	# Sicherheitszentrale
	["rack", 8.6, 0, 28.0, 90, 1], ["rack", 8.6, 0, 28.95, 90, 1], ["stapelkiste", 19.4, 0, 30.6, 5], ["stapelkiste", 19.4, 0.25, 30.6, 9], ["stapelkiste", 19.35, 0, 31.1, 90], ["fernseher", 16.0, 0, 32.8, 172, 1], ["uhr", 14.0, 2.7, 33.13, 180], ["schrank", 19.55, 0, 29.6, -90, 1], ["suchgeraet", 18.4, 0, 25.0, 100], ["klemmbrett", 11.6, 0.765, 32.5, 10],
	# Ladenzeile
	["sofa", 35.4, 0, 30.4, 90, 1], ["radio", 40.0, 0, 29.6, -150], ["kissen", 36.6, 0, 27.3, 60], ["kissen", 39.6, 0, 26.0, 160], ["kissen", 41.2, 0, 27.4, -40], ["weste", 38.0, 0, 29.2, 70], ["muellsack", 43.8, 0, 32.6, 10], ["muellsack", 43.3, 0, 32.8, 100], ["konserven", 42.6, 0.0, 29.3, 95], ["konserven", 36.2, 0, 26.2, 10], ["hocker", 22.6, 0, 28.1, 0, 1], ["hocker", 23.6, 0, 28.05, 30, 1], ["hocker", 25.4, 0, 28.15, 60, 1], ["dart", 20.31, 1.75, 28.0, 90], ["fernseher", 29.6, 1.9, 27.4, -90], ["tafel", 21.6, 0, 25.0, 170, 1], ["behaelter", 21.0, 0, 32.4, 90, 1], ["schrank", 43.9, 0, 11.0, -90, 1], ["uhr", 44.27, 3.2, 13.6, -90], ["karton", 35.6, 0, 15.2, 0], ["karton", 36.3, 0, 9.8, 80, 1], ["registrierkasse", 43.35, 1.05, 16.1, -90], ["muellsack", 20.8, 0, 22.8, 30], ["muellsack", 20.9, 0, 23.5, 190], ["stapelkiste", 22.4, 0, 21.4, 15], ["stapelkiste", 22.4, 0.25, 21.4, 22], ["stapelkiste", 20.7, 0, 19.0, 88], ["kamera", 20.33, 3.7, 15.0, 90], ["klima", 32.6, 3.4, 9.55, 0], ["wagen", 30.6, 0, 10.4, 5, 1],
	# Frachthalle
	["fass_blau", -47.8, 0, 20.4, 0, 1], ["fass_blau", -47.8, 0, 21.1, 40, 1], ["fass_blau", -47.15, 0, 20.75, 80, 1], ["tonne_blau", -47.8, 0, 22.0, 10, 1], ["tonne_blau", -47.3, 0, 21.6, 70, 1], ["sackkarre", -37.0, 0, 12.0, 160, 1], ["reifen", -31.9, 0, 11.6, 0, 1], ["reifen", -31.9, 0.17, 11.6, 40, 1], ["reifen", -31.85, 0.34, 11.65, 80, 1], ["reifen", -31.2, 0, 11.4, 20, 1], ["werkzeugschrank", -20.7, 0, 25.4, -90, 1], ["schaltkasten", -20.6, 0, 16.0, -90, 1], ["schaltkasten", -20.6, 0, 15.4, -90, 1], ["gasflasche", -31.6, 0, 36.7, 0, 1], ["gasflasche", -31.1, 0, 36.8, 50, 1], ["gasflasche", -31.35, 0, 36.3, 100, 1], ["klima", -48.1, 4.4, 24.0, 90], ["karton", -38.9, 0, 19.2, 0, 1], ["karton", -38.9, 0, 19.9, 12, 1], ["karton", -38.95, 0.39, 19.5, 40], ["stapelkiste", -44.6, 0, 19.0, 0], ["stapelkiste", -44.6, 0.25, 19.0, 8], ["stapelkiste", -44.0, 0, 18.9, 80], ["behaelter", -33.5, 0, 34.6, 5, 1], ["behaelter", -33.5, 0.43, 34.6, 12, 1], ["muellsack", -20.9, 0, 33.9, 0], ["muellsack", -21.4, 0, 34.3, 120], ["kissen", -23.3, 0.1, 30.1, 80], ["radio", -20.95, 0.765, 31.9, -90], ["fernseher", -24.6, 0, 31.8, 170, 1], ["weste", -22.4, 0, 28.0, 30], ["klemmbrett", -29.7, 0.0, 16.6, 30], ["kamera", -20.35, 5.2, 12.0, -90], ["werkzeugschrank", -47.8, 0, 28.6, 90, 1],
	# Gates
	["sofa", 43.7, 0, -1.4, -90, 1], ["sofa", 41.4, 0, -4.2, 0, 1], ["kissen", 43.6, 0.42, -0.9, -80], ["uhr", 13.31, 3.5, -4.0, 90], ["kamera", 13.32, 3.7, 6.4, 90], ["kamera", 44.28, 3.7, 1.2, -90], ["schild_nass", 38.2, 0, -7.4, 20], ["muellsack", 30.0, 0, 8.4, 0], ["muellsack", 29.4, 0, 8.5, 100], ["karton", 34.2, 0, 8.3, 10, 1], ["wagen", 27.4, 0, 8.1, 3, 1], ["tafel", 24.0, 0, -7.6, 15, 1], ["weste", 16.1, 0.46, 1.4, 95], ["kissen", 25.3, 0.46, -3.1, 200], ["klima", 20.0, 3.6, 8.8, 180], ["feuermelder", 13.31, 1.4, 1.6, 90], ["fernseher", 34.1, 1.095, -7.4, 10],
	# Hangar
	["reifen", -50.6, 0, -42.6, 0, 1], ["reifen", -50.6, 0.17, -42.6, 30, 1], ["reifen", -50.55, 0.34, -42.6, 60, 1], ["reifen", -50.6, 0.51, -42.55, 80, 1], ["reifen", -49.9, 0, -42.9, 15, 1], ["fass_blau", -26.8, 0, -28.6, 0, 1], ["fass_blau", -26.8, 0, -29.3, 50, 1], ["fass_blau", -27.4, 0, -29.0, 95, 1], ["gasflasche", -26.7, 0, -30.2, 0, 1], ["werkzeugschrank", -29.6, 0, -43.4, 0, 1], ["sackkarre", -33.2, 0, -42.9, 10, 1], ["schrank", -26.55, 0, -42.2, -90, 1], ["sofa", -26.75, 0, -33.4, -90, 1], ["kissen", -26.8, 0.42, -33.9, -70], ["stapelkiste", -36.2, 0, -43.0, 4], ["stapelkiste", -36.2, 0.25, -43.0, -5], ["behaelter", -47.6, 0, -19.0, 0, 1], ["zement", -49.4, 0, -19.0, 90], ["zement", -49.4, 0.17, -19.0, 80], ["zement", -49.9, 0, -18.9, 97], ["schaltkasten", -26.5, 0, -24.0, -90, 1], ["klima", -26.2, 5.0, -38.0, -90], ["weste", -26.9, 0.77, -37.05, 0], ["eimer", -35.6, 0, -28.2, 0], ["radio", -27.0, 0.765, -35.95, -80],
	# Vorfeld
	["auto", 10.2, -0.02, -15.4, 98, 1], ["auto", 15.6, -0.02, -14.2, 74, 1], ["auto", 29.0, -0.02, -44.5, 12, 1], ["betonsperre", -18.6, 0, -11.6, 20, 1], ["betonsperre", -20.4, 0, -12.5, 34, 1], ["betonsperre", 34.6, 0, -13.4, -15, 1], ["betonsperre", 36.6, 0, -13.0, -4, 1], ["betonsperre", 30.0, 0, -36.0, 80, 1], ["betonsperre", 33.0, 0, -34.2, 10, 1], ["tonne_blau", -23.0, 0, -11.2, 0, 1], ["fass_blau", 25.9, 0, -38.9, 0, 1], ["fass_blau", 26.6, 0, -38.7, 40, 1], ["wagen", -8.0, 0, -12.6, 30, 1], ["wagen", 20.4, 0, -11.6, -40, 1], ["reifen", 43.0, 0, -34.9, 10, 1],
	# Winterdienst
	["auto", 37.6, 0, -42.0, 4, 1], ["reifen", 34.6, 0, -37.2, 0, 1], ["reifen", 34.6, 0.17, -37.2, 30, 1], ["reifen", 34.65, 0.34, -37.2, 60, 1], ["reifen", 34.6, 0, -37.9, 40, 1], ["werkzeugschrank", 47.6, 0, -44.4, -90, 1], ["fass_blau", 40.4, 0, -45.4, 0, 1], ["fass_blau", 41.0, 0, -45.5, 50, 1], ["gasflasche", 47.6, 0, -41.7, 0, 1], ["gasflasche", 47.6, 0, -42.15, 60, 1], ["eimer", 43.6, 0, -45.4, 0], ["zement", 40.8, 0, -36.6, 90], ["zement", 40.8, 0.18, -36.6, 84], ["zement", 41.6, 0, -36.6, 95], ["klemmbrett", 45.7, 0.765, -45.4, 200], ["schaltkasten", 47.65, 0, -37.0, -90, 1], ["kissen", 35.0, 0.12, -45.3, 5], ["stapelkiste", 43.2, 0, -36.6, 3], ["stapelkiste", 43.2, 0.25, -36.6, 12],
]
func _deko() -> void:
	g("Deko")
	for q: Array in DEKO:
		var k := modell("d_" + q[0], Vector3(q[1], q[2], q[3]), q[4], q[0].capitalize().replace(" ", "")); k.add_to_group("deko", true)
		if q.size() < 6: continue
		var b := AABB(); for m: MeshInstance3D in k.find_children("*", "MeshInstance3D", true, false): b = m.get_aabb() if b.size == Vector3.ZERO else b.merge(m.get_aabb())
		huelle(k, b.get_center(), b.size)
	g("Spuren")   # Schmutz, Papier und Risse; eigener Zufall, damit sich sonst nichts verschiebt
	var r := RandomNumberGenerator.new(); r.seed = 5
	for f: Array in [[-13, -9, 13, 9, 18], [-20, -9, -13.3, 9, 8], [-20, 9.3, 20, 33.3, 30], [20.3, 9.3, 44.3, 33.3, 20], [-48.3, 9.3, -20.3, 37.3, 22], [13.3, -9, 44.3, 9, 18], [-52, -44, -26, -18, 14], [34, -46, 48, -36, 8]]:
		for i in f[4]:
			var bild: String = ["fleck1", "fleck2", "papiere", "fleck1", "riss", "papiere", "fleck2"][i % 7]
			if bild == "papiere" and f[0] in [-48.3, -52, 34] and i % 2: bild = "fleck2"
			var gr := r.randf_range(1.6, 3.6) if bild.begins_with("fleck") else r.randf_range(1.5, 2.1)
			_spur(bild, Vector3(r.randf_range(f[0] + 0.8, f[2] - 0.8), 0, r.randf_range(f[1] + 0.8, f[3] - 0.8)), Vector3(gr, 0.12, gr), Vector3(0, r.randf() * 360, 0), r.randf_range(0.5, 0.95))
	# Laufspuren unter Dach und Fenstern: Decals wirken nach unten, darum an die Wand gekippt
	for q: Array in [[-12.99, 6.4, 90], [12.99, 3.0, -90], [12.99, -4.0, -90], [-19.98, 12.0, 90], [-19.98, 30.5, 90], [19.98, 12.0, -90], [20.31, 31.0, 90], [44.29, 20.4, -90], [44.29, 6.6, -90], [-48.29, 18.0, 90], [-48.29, 32.0, 90], [-20.31, 35.0, -90], [-20.31, 13.0, -90], [-13.31, -2.6, -90], [-19.99, -8.4, 90]]:
		_spur("laufspur", Vector3(q[0], 2.0 if q[0] > -21 and q[0] < -13.2 and q[1] < 9 else 3.0, q[1]), Vector3(2.2, 0.1, 2.0 if q[1] < 9 else 3.0), Vector3(90, q[2], 0), 0.9)
func _spur(bild: String, p: Vector3, s_: Vector3, r: Vector3, a: float) -> void:
	var d := Decal.new(); d.size = s_; d.texture_albedo = load("res://texturen/%s.png" % bild); d.modulate = Color(1, 1, 1, a); d.normal_fade = 0.5; d.cull_mask = 1; d.distance_fade_enabled = true; d.distance_fade_begin = 20; d.distance_fade_length = 6; dazu(d, "Spur", p, r)

# ====================================================================
# Orte fuer die Basis auf mehreren Ebenen: Keller, Turm, Kabine, Lounge
# ====================================================================
const TIEF := -3.4        # Boden des Gepaeckkellers
const TURM := Vector3(19, 0, -25.5)
const TURM_H := 9.25      # Boden der Kanzel
const LOUNGE_H := 3.6
## Loecher im Boden der oberen Raeume: [x0, z0, x1, z1]
const SCHAECHTE := [[-19.9, -3.9, -18.4, 0.2], [-25.2, 9.7, -21.1, 11.2], [16.9, 6.0, 21.0, 7.5], [-6.9, 31.3, -2.8, 32.8]]
const KELLER := [[-12, -8, 12, 8], [-19.9, -3.9, -18.4, 2.6], [-19.9, 1.0, -12, 2.6], [-25.2, 9.7, -18.4, 11.2], [-19.9, 2.6, -18.4, 11.2], [12, 6, 21, 7.5], [-6.9, 31.3, -0.2, 32.8], [-2.4, 8, -0.2, 32.8]]
func _drin(l: Array, x: float, z_: float) -> bool: return l.any(func(q: Array) -> bool: return x > q[0] and x < q[2] and z_ > q[1] and z_ < q[3])
## Zerlegt eine Flaeche mit Loechern in moeglichst wenige Rechtecke
func _streifen(drauf: Array, loecher: Array) -> Array:
	var xs := []; var zs := []; var aus := []
	for q: Array in drauf + loecher: for i in 2: if not q[i * 2] in xs: xs.append(q[i * 2]); 
	for q: Array in drauf + loecher: for i in 2: if not q[i * 2 + 1] in zs: zs.append(q[i * 2 + 1])
	xs = xs.map(func(v: Variant) -> float: return float(v)); zs = zs.map(func(v: Variant) -> float: return float(v)); xs.sort(); zs.sort()
	for j in zs.size() - 1:
		var von := INF
		for i in xs.size():
			var ja: bool = i < xs.size() - 1 and xs[i + 1] - xs[i] > 0.001 and zs[j + 1] - zs[j] > 0.001 and _drin(drauf, (xs[i] + xs[i + 1]) / 2, (zs[j] + zs[j + 1]) / 2) and not _drin(loecher, (xs[i] + xs[i + 1]) / 2, (zs[j] + zs[j + 1]) / 2)
			if ja and von == INF: von = xs[i]
			elif not ja and von < INF: aus.append([von, zs[j], xs[i], zs[j + 1]]); von = INF
	return aus
## Platte aus Rechtecken: oben = Hoehe der Oberseite
func platte(n: String, l: Array, oben: float, dick: float, m: String, fest_ := true) -> void:
	for q: Array in l: block(n, Vector3((q[0] + q[2]) / 2, oben - dick / 2, (q[1] + q[3]) / 2), Vector3(q[2] - q[0], dick, q[3] - q[1]), m, fest_)
## Gerade Treppe von unten nach oben (Mitte der Kanten). Stufen sind ein Modell, begangen wird eine Rampe
func treppe(unten: Vector3, oben: Vector3, breite: float, m := "beton", voll := true) -> void:
	var weg := oben - unten; var flach := Vector3(weg.x, 0, weg.z); var lang := flach.length(); var n := roundi(weg.y / 0.185); var st := SurfaceTool.new(); var kante := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); kante.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		var b := BoxMesh.new(); var h := 0.30 if voll else 0.045; b.size = Vector3(breite, h, lang / n + (0.0 if voll else 0.03)); var y := weg.y * (i + 1) / n
		st.append_from(b, 0, Transform3D(Basis(), Vector3(0, y - h / 2, lang * (i + 0.5) / n)))
		var k := BoxMesh.new(); k.size = Vector3(breite, 0.012, 0.05); kante.append_from(k, 0, Transform3D(Basis(), Vector3(0, y + 0.002, lang * i / n + 0.025)))
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = mat(m); var dreh := rad_to_deg(atan2(flach.x, flach.z)); dazu(mi, "Treppe", unten, Vector3(0, dreh, 0))
	var ka := MeshInstance3D.new(); ka.mesh = kante.commit(); ka.material_override = mat("gelb"); ka.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dazu(ka, "Kanten", Vector3.ZERO, Vector3.ZERO, mi)
	var hang := atan2(weg.y, lang); var l := weg.length(); huelle(mi, Vector3(0, weg.y / 2, lang / 2) + Vector3(0, -cos(hang), sin(hang)) * 0.1, Vector3(breite, 0.2, l + 0.04), Vector3(-rad_to_deg(hang), 0, 0))
## Gelaender zwischen zwei Punkten auf gleicher Hoehe oder an einer Treppe entlang
func gelaender(a: Vector3, b: Vector3, m := "gelb") -> void:
	var d := b - a; var l := Vector2(d.x, d.z).length(); var n := maxi(1, roundi(l / 1.1)); var ry := rad_to_deg(atan2(-d.z, d.x)); var rz := rad_to_deg(atan2(d.y, l)); var k := Node3D.new(); dazu(k, "Gelaender", a)
	for i in n + 1: var p := MeshInstance3D.new(); var c := BoxMesh.new(); c.size = Vector3(0.04, 1.0, 0.04); p.mesh = c; p.material_override = mat("metall_welt"); p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dazu(p, "Pfosten", d * i / n + Vector3(0, 0.5, 0), Vector3.ZERO, k)
	for y: float in [0.52, 1.0]: var p := MeshInstance3D.new(); var c := BoxMesh.new(); c.size = Vector3(d.length() + 0.04, 0.045, 0.045); p.mesh = c; p.material_override = mat(m); dazu(p, "Holm", d / 2 + Vector3(0, y, 0), Vector3(0, ry, rz), k)
	huelle(k, d / 2 + Vector3(0, 0.52, 0), Vector3(d.length(), 1.04, 0.06), Vector3(0, ry, rz))

func _keller() -> void:
	g("Gepaeckkeller"); platte("Boden", _streifen(KELLER, []), TIEF, 0.3, "beton"); platte("Rohdecke", _streifen(KELLER, SCHAECHTE), -0.50, 0.03, "beton", false)
	# Waende rundherum: ueberall, wo innen an aussen stoesst
	var xs := []; var zs := []
	for q: Array in KELLER: for v: float in [float(q[0]), float(q[2])]: if not v in xs: xs.append(v)
	for q: Array in KELLER: for v: float in [float(q[1]), float(q[3])]: if not v in zs: zs.append(v)
	xs.sort(); zs.sort()
	for quer in 2:
		var a: Array = xs if quer == 0 else zs; var b: Array = zs if quer == 0 else xs
		for i in a.size():
			var von := INF; var seite := 0.0
			for j in b.size():
				var s := 0.0
				if j < b.size() - 1:
					var m: float = (b[j] + b[j + 1]) / 2; var links: bool = _drin(KELLER, a[i] - 0.05, m) if quer == 0 else _drin(KELLER, m, a[i] - 0.05); var rechts: bool = _drin(KELLER, a[i] + 0.05, m) if quer == 0 else _drin(KELLER, m, a[i] + 0.05)
					if links != rechts: s = 1.0 if links else -1.0
				if s != seite and von < INF:
					var l: float = b[j] - von; var p := Vector3(a[i] + seite * 0.1, (TIEF - 0.01) / 2, von + l / 2); var g_ := Vector3(0.2, -TIEF - 0.01, l + 0.2)
					if quer == 1: p = Vector3(p.z, p.y, p.x); g_ = Vector3(g_.z, g_.y, g_.x)
					block("Wand", p, g_, "beton"); block("Farbband", Vector3(p.x, TIEF + 0.45, p.z), g_ * Vector3(1, 0, 1) + Vector3(0.012 if quer == 0 else -0.2, 0.9, 0.012 if quer == 1 else -0.2), "lack_dunkel", false); von = INF
				if s != 0.0 and von == INF: von = b[j]
				seite = s
	# Vier Zugaenge
	treppe(Vector3(-19.15, TIEF, 1.0), Vector3(-19.15, 0, -3.9), 1.5); gelaender(Vector3(-18.32, 0, -3.8), Vector3(-18.32, 0, 0.25)); gelaender(Vector3(-18.35, 0, 0.28), Vector3(-19.9, 0, 0.28))
	treppe(Vector3(-20.3, TIEF, 10.45), Vector3(-25.2, 0, 10.45), 1.5); gelaender(Vector3(-25.1, 0, 11.28), Vector3(-21.0, 0, 11.28)); gelaender(Vector3(-21.02, 0, 11.25), Vector3(-21.02, 0, 9.5))
	treppe(Vector3(16.1, TIEF, 6.75), Vector3(21.0, 0, 6.75), 1.5); gelaender(Vector3(20.9, 0, 5.92), Vector3(16.8, 0, 5.92)); gelaender(Vector3(20.9, 0, 7.58), Vector3(16.8, 0, 7.58)); gelaender(Vector3(16.82, 0, 5.95), Vector3(16.82, 0, 7.55))
	treppe(Vector3(-2.0, TIEF, 32.05), Vector3(-6.9, 0, 32.05), 1.5); gelaender(Vector3(-6.8, 0, 31.22), Vector3(-2.7, 0, 31.22)); gelaender(Vector3(-6.8, 0, 32.88), Vector3(-2.7, 0, 32.88)); gelaender(Vector3(-2.72, 0, 31.25), Vector3(-2.72, 0, 32.85))
	for q: Array in [[Vector3(-18.27, 0.75, -2.1), 90, 1.5], [Vector3(-23.4, 0.75, 11.34), 0, 1.5], [Vector3(19.2, 0.75, 5.86), 180, 1.5], [Vector3(-5.0, 0.75, 31.16), 180, 1.5]]: schild("KellerSchild", "schild_keller", q[0], Vector2(q[2], q[2] * 0.1875), q[1], 0.35)
	# Pfeiler, Rohre und die alte Foerderanlage
	for q: Array in [[-7, -4], [0, -4], [7, -4], [-7, 4], [7, 4]]: block("Pfeiler", Vector3(q[0], (TIEF - 0.5) / 2, q[1]), Vector3(0.6, 2.9, 0.6), "beton"); block("PfeilerBand", Vector3(q[0], TIEF + 1.2, q[1]), Vector3(0.62, 0.25, 0.62), "gelb", false)
	for i in 3: block("Unterzug", Vector3(0, -0.70, [-4, 4, 0][i]), Vector3(24, 0.4, 0.3), "beton", false)
	for z_: float in [-7.4, 7.3, 1.6]: var r := modell("rohr", Vector3(-4 if z_ != 1.6 else 6, -0.95, z_), 90, "Rohr"); r.scale = Vector3(0.7, 0.7, 1.9)
	block("Kabeltrasse", Vector3(-1.75, -0.8, 20), Vector3(0.3, 0.08, 24), "metall_welt", false)
	var bd := block("Foerderband", Vector3(-0.55, TIEF + 0.35, 19.5), Vector3(0.62, 0.14, 21.0), "gummi"); huelle(bd, Vector3(0, -0.2, 0), Vector3(0.6, 0.3, 21)); for x: float in [-0.88, -0.22]: block("Bandkante", Vector3(x, TIEF + 0.36, 19.5), Vector3(0.05, 0.22, 21.0), "lack_hell", false)
	for i in 8: block("Bandfuss", Vector3(-0.55, TIEF + 0.14, 9.8 + i * 2.8), Vector3(0.6, 0.28, 0.08), "metall_welt", false)
	block("Verteiler", Vector3(2.0, TIEF + 0.5, 0.4), Vector3(9.0, 0.16, 1.1), "gummi"); for z_: float in [-0.19, 0.99]: block("Bandkante", Vector3(2.0, TIEF + 0.53, z_), Vector3(9.0, 0.24, 0.06), "lack_hell", false)
	for i in 5: block("Bandfuss", Vector3(-2.2 + i * 2.1, TIEF + 0.21, 0.4), Vector3(0.10, 0.42, 1.0), "metall_welt")
	block("Schaltschrank", Vector3(7.4, TIEF + 0.95, 0.4), Vector3(0.6, 1.9, 0.9), "lack_hell"); block("Warnband", Vector3(7.09, TIEF + 1.5, 0.4), Vector3(0.02, 0.12, 0.8), "gelb", false)
	for q: Array in [[-4.0, -7.3, 0, 1], [-1.0, -7.3, 0, 2], [4.0, -7.3, 0, 1], [10.0, -7.3, 0, 2]]: var rg := modell("regal_lager%d" % q[3], Vector3(q[0], TIEF, q[1]), q[2], "Regal"); rg.scale = Vector3(1, 0.62, 1); huelle(rg, Vector3(0, 2.1, 0), Vector3(2.75, 4.2, 1.1))
	kiste("kiste_metall", "Kasse des Fundbüros", "keller", Vector3(11.4, TIEF, 2.6), -90, &"brechstange"); kiste("kiste_holz", "Kiste mit Fundsachen", "keller", Vector3(11.3, TIEF, 0.4), -90); kiste("spind", "Spind der Packer", "spind_personal", Vector3(-11.6, TIEF, -5.0), 90); kiste("spind", "Spind der Packer", "spind_personal", Vector3(-11.6, TIEF, -4.36), 90); kiste("kiste_metall", "Werkzeugkiste", "werkzeug", Vector3(-11.4, TIEF, 6.6), 90)
	var farben := [Color(0.045, 0.085, 0.15), Color(0.33, 0.035, 0.035), Color(0.035, 0.036, 0.04), Color(0.42, 0.43, 0.45), Color(0.46, 0.27, 0.06), Color(0.03, 0.15, 0.17), Color(0.16, 0.10, 0.065)]
	var kg := gruppe; for i in 7: var q: Array = [[-1.4, 0.58, 0.4, 85], [1.2, 0.58, 0.45, 100], [3.9, 0.58, 0.35, 80], [-9.2, 0, 5.8, 20], [4.6, 0, 5.6, 200], [8.8, 0, -3.2, 60], [-0.6, 0.43, 14.5, 4]][i]; koffer(Vector3(q[0], TIEF + q[1], q[2]), q[3], i % 3, farben[i])
	gruppe = kg; palette(-9.6, -1.4, 30); palette(9.4, 5.2, 80); palette(-8.6, 7.1, 0); for k: Node3D in gruppe.get_children().slice(-3): k.position.y = TIEF
	notiz("keller1", Vector3(7.0, TIEF + 0.006, 2.0), 30); notiz("keller2", Vector3(-9.0, TIEF + 0.006, -5.6), 110); ding(&"batterien", Vector3(-11.4, TIEF + 0.65, 6.4)); ding(&"lampe", Vector3(-18.8, TIEF + 0.02, 1.7), Vector3(0, 40, 0))
	# Eine einzige Leuchte haengt noch am Notstrom
	leuchte(0, -0.52, 5.6, true, 6, 2.2, true); var rp := ReflectionProbe.new(); rp.size = Vector3(48, 3.35, 43); rp.interior = true; rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR; rp.ambient_color = Color(0.4, 0.5, 0.65); rp.ambient_color_energy = 0.075; rp.intensity = 0.05; rp.blend_distance = 0.1; rp.update_mode = ReflectionProbe.UPDATE_ONCE; dazu(rp, "Dunkelheit", Vector3(-1.5, -1.72, 12))

func _turm() -> void:
	g("Tower"); var c := TURM; var b := 2.95; var h := TURM_H - 0.25
	for q: Array in [["x", -b, []], ["x", b, [[c.x + 0.8, 1.12, 2.17]]], ["z", -b, []], ["z", b, []]]: wand("Wand", q[0], (c.z if q[0] == "x" else c.x) + q[1], (c.x if q[0] == "x" else c.z) - b - (0.15 if q[0] == "x" else -0.15), (c.x if q[0] == "x" else c.z) + b + (0.15 if q[0] == "x" else -0.15), h, q[2], "beton")
	platte("Boden", [[c.x - 3.1, c.z - 3.1, c.x + 3.1, c.z + 3.1]], 0.0, 0.3, "beton"); tuer("TuerTurm", Vector3(c.x + 0.8, 0, c.z + b), 0); schild("TurmSchild", "schild_turm", Vector3(c.x + 0.8, 2.75, c.z + b + 0.17), Vector2(2.4, 0.45), 0, 0.5)
	# Fuenf Laeufe an der Wand entlang, dazwischen Podeste
	var e := 1.3; var s := TURM_H / 5; var m := 2.05
	var L := [[Vector3(-m, 0, e), Vector3(-m, s, -e)], [Vector3(-e, s, -m), Vector3(e, s * 2, -m)], [Vector3(m, s * 2, -e), Vector3(m, s * 3, e)], [Vector3(e, s * 3, m), Vector3(-e, s * 4, m)], [Vector3(-m, s * 4, e), Vector3(-m, s * 5, -e)]]
	for q: Array in L: treppe(c + q[0], c + q[1], 1.5, "metall_welt", false)
	for q: Array in [[-m, -m, s], [m, -m, s * 2], [m, m, s * 3], [-m, m, s * 4]]: block("Podest", c + Vector3(q[0], q[2] - 0.06, q[1]), Vector3(1.5, 0.12, 1.5), "metall_welt")
	var i_ := 1.27; gelaender(c + Vector3(-i_, 0, e), c + Vector3(-i_, s, -e)); gelaender(c + Vector3(-e, s, -i_), c + Vector3(e, s * 2, -i_)); gelaender(c + Vector3(i_, s * 2, -e), c + Vector3(i_, s * 3, e)); gelaender(c + Vector3(e, s * 3, i_), c + Vector3(-e, s * 4, i_)); gelaender(c + Vector3(-i_, s * 4, e), c + Vector3(-i_, s * 5, -e))
	# Kanzel
	var r := 4.2; platte("Kanzelboden", _streifen([[c.x - r, c.z - r, c.x + r, c.z + r]], [[c.x - 2.8, c.z - 1.3, c.x - 1.3, c.z + 2.8], [c.x - 1.3, c.z + 1.3, c.x - 0.2, c.z + 2.8]]), TURM_H, 0.25, "beton")
	gelaender(c + Vector3(-1.25, TURM_H, -1.3), c + Vector3(-1.25, TURM_H, 1.25)); gelaender(c + Vector3(-1.25, TURM_H, 1.25), c + Vector3(-0.15, TURM_H, 1.25)); gelaender(c + Vector3(-0.15, TURM_H, 1.25), c + Vector3(-0.15, TURM_H, 2.85)); gelaender(c + Vector3(-0.15, TURM_H, 2.85), c + Vector3(-2.85, TURM_H, 2.85)); gelaender(c + Vector3(-2.85, TURM_H, 2.85), c + Vector3(-2.85, TURM_H, -1.3))
	block("Kanzeldach", c + Vector3(0, TURM_H + 3.05, 0), Vector3(r * 2 + 1.0, 0.25, r * 2 + 1.0), "beton"); block("Dachschnee", c + Vector3(0, TURM_H + 3.27, 0), Vector3(r * 2 + 0.7, 0.2, r * 2 + 0.7), "schnee", false)
	for k in 4:
		var d := Basis(Vector3.UP, k * PI / 2); var mi := d * Vector3(0, 0, r); var quer := k % 2 == 0
		block("Bruestung", c + mi + Vector3(0, TURM_H + 0.42, 0), Vector3(r * 2 + 0.2, 0.84, 0.2) if quer else Vector3(0.2, 0.84, r * 2 - 0.2), "wand_welt"); block("Sturz", c + mi + Vector3(0, TURM_H + 2.75, 0), Vector3(r * 2 + 0.2, 0.36, 0.2) if quer else Vector3(0.2, 0.36, r * 2 - 0.2), "rahmen")
		for i in 4:
			var o := d * Vector3(-r + 0.05 + i * (r * 2 - 0.1) / 3, 0, r); if i < 3: block("Pfosten", c + o + Vector3(0, TURM_H + 1.7, 0), Vector3(0.14, 1.75, 0.14), "rahmen")
			if i == 3 or k == 0 and i == 1 or k == 2 and i == 0: continue   # zwei Scheiben fehlen: hier zieht es, aber man kann hinausschiessen
			var sch := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(2.63, 1.74); sch.mesh = q; var gm: ShaderMaterial = mat("eisglas").duplicate(); gm.set_shader_parameter("mass", q.size); gm.set_shader_parameter("eis", 0.05 + 0.12 * (i % 2)); sch.material_override = gm; sch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			dazu(sch, "Scheibe", c + d * Vector3(-r + 0.05 + (i + 0.5) * (r * 2 - 0.1) / 3, TURM_H + 1.7, r), Vector3(0, k * 90, 0)); huelle(sch, Vector3.ZERO, Vector3(2.63, 1.74, 0.05))
	block("Antenne", c + Vector3(2.6, TURM_H + 5.2, -2.6), Vector3(0.09, 4.2, 0.09), "rot", false); block("Antenne", c + Vector3(-2.4, TURM_H + 4.4, 2.0), Vector3(0.06, 2.6, 0.06), "metall_welt", false)
	fest("lotsenpult", c + Vector3(0.6, TURM_H, -3.55), 0, Vector3(2.06, 0.82, 0.8)); fest("lotsenpult", c + Vector3(3.55, TURM_H, 0.2), -90, Vector3(2.06, 0.82, 0.8)); fest("bistrostuhl", c + Vector3(0.7, TURM_H, -2.5), 170, Vector3(0.36, 0.7, 0.36)); fest("bistrostuhl", c + Vector3(2.5, TURM_H, 0.5), 80, Vector3(0.36, 0.7, 0.36))
	kiste("spind", "Spind der Lotsen", "tower", c + Vector3(3.8, TURM_H, 3.7), 180); kiste("kiste_metall", "Notfallkiste", "tower", c + Vector3(2.5, TURM_H, 3.7), 180); notiz("turm1", c + Vector3(0.1, TURM_H + 0.812, -3.4), 10); notiz("turm2", c + Vector3(1.6, 0.006, 0.4), 60); ding(&"fernglas", c + Vector3(3.5, TURM_H + 0.86, 0.9), Vector3(0, 50, 0))
	leuchte(c.x + 1.2, TURM_H + 2.92, c.z - 0.4, true, 5, 1.8); leuchte(c.x + 0.6, s * 2 + 2.2, c.z - 2.3, false); var w1 := OmniLight3D.new(); w1.omni_range = 7; licht(w1, "Treppenlicht", c + Vector3(0, 3.0, 0), Color(1.0, 0.72, 0.42), 0.9); w1.add_to_group("strom", true); _fern(w1); var w2 := w1.duplicate(); dazu(w2, "Treppenlicht", c + Vector3(0, 7.4, 0)); w2.add_to_group("strom", true)
	var bl := block("Flugwarnlicht", c + Vector3(2.6, TURM_H + 7.35, -2.6), Vector3(0.2, 0.2, 0.2), "rot", false); var gm2 := StandardMaterial3D.new(); gm2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gm2.albedo_color = Color(6, 0.3, 0.2); bl.material_override = gm2; bl.add_to_group("strom_sichtbar", true)

	_klarluft(c + Vector3(0, TURM_H / 2, 0), Vector3(5.8, TURM_H, 5.8)); _klarluft(c + Vector3(0, TURM_H + 1.5, 0), Vector3(8.4, 3.0, 8.4))

## In der Verkehrsmaschine auf dem Vorfeld. Alles in den Achsen des Flugzeugs: Nase nach -x, Boden auf 2,8 m
func _kabine() -> void:
	g("Kabine"); gruppe.position = Vector3(-3, 0, -31); gruppe.rotation_degrees.y = 14; modell("kabine", Vector3.ZERO, 0, "Innenraum"); var y := 2.8; var k := Node3D.new(); dazu(k, "Rumpf")
	for q: Array in [[Vector3(-3.2, y - 0.1, 0), Vector3(21.4, 0.2, 3.4)], [Vector3(-3.2, y + 2.7, 0), Vector3(21.4, 0.2, 3.6)], [Vector3(-3.2, y + 1.3, -1.86), Vector3(21.4, 2.8, 0.2)], [Vector3(-2.625, y + 1.3, 1.86), Vector3(20.25, 2.8, 0.2)], [Vector3(-13.78, y + 1.3, 1.86), Vector3(0.26, 2.8, 0.2)], [Vector3(-13.2, y + 2.45, 1.86), Vector3(0.9, 0.5, 0.2)], [Vector3(-15.9, 3.9, 0), Vector3(4.0, 3.2, 3.2)], [Vector3(10.8, 4.2, 0), Vector3(6.6, 3.6, 3.6)], [Vector3(-3, 2.35, 0), Vector3(20, 0.6, 2.4)]]: huelle(k, q[0], q[1])
	for s: float in [-1, 1]: huelle(k, Vector3(1.6, 1.0, s * 2.6), Vector3(1.1, 2.0, 0.7)); huelle(k, Vector3(-2.9, 1.95, s * 5), Vector3(3.6, 2.0, 2.0)); huelle(k, Vector3(-11.9, y + 1.0, s * 1.2), Vector3(0.06, 2.0, 1.1))
	huelle(k, Vector3(-14, 0.5, 0), Vector3(0.8, 1.0, 0.6)); huelle(k, Vector3(-13.2, y + 0.58, -1.32), Vector3(1.14, 1.16, 0.7))
	var tr := modell("fluggasttreppe", Vector3(-13.2, 0, 1.98), 0, "Fluggasttreppe"); huelle(tr, Vector3(0, 2.7, 0.45), Vector3(1.3, 0.2, 1.1)); var hang := atan2(2.8, 4.0); huelle(tr, Vector3(0, 1.4, 3.0) - Vector3(0, cos(hang), sin(hang)) * 0.1, Vector3(1.3, 0.2, sqrt(4.0 * 4.0 + 2.8 * 2.8) + 0.05), Vector3(rad_to_deg(hang), 0, 0))
	for s: float in [-0.68, 0.68]: huelle(tr, Vector3(s, 3.35, 0.5), Vector3(0.05, 1.1, 1.0)); huelle(tr, Vector3(s, 2.0, 3.0), Vector3(0.05, 1.1, 4.9), Vector3(rad_to_deg(hang), 0, 0))
	for i in 8:
		for s: float in [-1.0, 1.0]:
			if i in [3, 6] and s > 0: continue
			var si := modell("flugsitz", Vector3(-10.6 + i * 1.02, y, s * 1.0), 90, "Flugsitz"); huelle(si, Vector3(0, 0.24, 0), Vector3(1.04, 0.48, 0.5)); huelle(si, Vector3(0, 0.75, 0.27), Vector3(1.02, 0.95, 0.12)); zerlegbar(si, "Sitze", [&"stoff", &"stoff", &"metall"], true)
	kiste("trolley", "Bordtrolley", "trolley", Vector3(7.0, y, 1.1), 180); kiste("trolley", "Bordtrolley", "trolley", Vector3(7.0, y, 0.72), 176); kiste("kiste_metall", "Bordapotheke", "bord", Vector3(7.1, y, -1.0), -90); kiste("trolley", "Bordtrolley", "bord", Vector3(-13.5, y, -0.72), 0)
	for q: Array in [[4.6, -0.9, 92], [2.4, -0.95, 88]]: modell("schlafplatz", Vector3(q[0], y, q[1]), q[2], "Lager")
	for q: Array in [["d_kissen", 3.5, 0.9, 20], ["d_kissen", 5.6, -0.6, 70], ["d_konserven", 1.0, 1.2, 40], ["d_radio", 5.9, 1.2, -100]]: modell(q[0], Vector3(q[1], y, q[2]), q[3], q[0]).add_to_group("deko", true)
	notiz("bord", Vector3(1.4, y + 0.006, -0.3), 80); ding(&"decke", Vector3(-7.0, y + 0.5, -1.0)); ding(&"wasser", Vector3(0.2, y + 0.02, 1.2)); var l := OmniLight3D.new(); l.omni_range = 5; licht(l, "Notlicht", Vector3(6.6, y + 2.2, 0), Color(0.5, 1.0, 0.7), 0.5); _fern(l)
	for x: float in [-9.0, -2.0, 5.0]: var t := OmniLight3D.new(); t.omni_range = 5.5; t.light_specular = 0.1; licht(t, "Bullaugen", Vector3(x, y + 1.3, 0), Color(0.64, 0.78, 1.0), 0.7); t.add_to_group("fensterlicht", true); _fern(t)
	var rp := ReflectionProbe.new(); rp.size = Vector3(21.6, 3.2, 3.9); rp.interior = true; rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR; rp.ambient_color = Color(0.42, 0.52, 0.66); rp.ambient_color_energy = 0.14; rp.update_mode = ReflectionProbe.UPDATE_ONCE; rp.add_to_group("sonde", true); dazu(rp, "Spiegelung", Vector3(-3.2, y + 1.3, 0))

	_klarluft(Vector3(-3.2, y + 1.3, 0), Vector3(21.4, 3.0, 3.8))

## Lounge auf dem Dach der Sicherheitszentrale, offen zur Halle
func _lounge() -> void:
	g("Lounge"); var y := LOUNGE_H; block("Boden", Vector3(14.0, y - 0.045, 28.72), Vector3(12.0, 0.09, 9.44), "holz"); block("Stirn", Vector3(14.0, y - 0.1, 23.98), Vector3(12.1, 0.36, 0.08), "rahmen", false); block("Stirn", Vector3(7.98, y - 0.1, 28.7), Vector3(0.08, 0.36, 9.5), "rahmen", false)
	treppe(Vector3(7.1, 0, 23.2), Vector3(7.1, y, 28.4), 1.4, "metall_welt", false); block("Podest", Vector3(7.2, y - 0.07, 29.2), Vector3(1.64, 0.14, 1.6), "metall_welt"); block("Stuetze", Vector3(6.45, y / 2 - 0.07, 29.9), Vector3(0.12, y - 0.14, 0.12), "rahmen"); block("Stuetze", Vector3(6.45, y / 2 - 0.07, 28.5), Vector3(0.12, y - 0.14, 0.12), "rahmen")
	gelaender(Vector3(6.4, 0, 23.2), Vector3(6.4, y, 28.4)); gelaender(Vector3(6.4, y, 28.4), Vector3(6.4, y, 29.98)); gelaender(Vector3(6.4, y, 29.98), Vector3(8.0, y, 29.98))
	# Bruestung mit Glas, zur Halle hin fehlen einige Scheiben
	for q: Array in [[Vector3(8.06, y, 24.06), Vector3(19.95, y, 24.06), 6, [2, 3]], [Vector3(8.06, y, 24.1), Vector3(8.06, y, 28.35), 2, []], [Vector3(8.06, y, 30.0), Vector3(8.06, y, 33.3), 2, []]]:
		gelaender(q[0], q[1], "metall_welt"); var d: Vector3 = q[1] - q[0]; var quer := absf(d.x) > 1
		for i in q[2] + 1: block("Pfosten", q[0] + d * i / q[2] + Vector3(0, 1.65, 0), Vector3(0.08, 3.3, 0.08), "rahmen", false)
		for i in q[2]:
			if i in q[3]: continue
			var sch := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(d.length() / q[2] - 0.08, 2.2); sch.mesh = qm; var gm: ShaderMaterial = mat("eisglas").duplicate(); gm.set_shader_parameter("mass", qm.size); gm.set_shader_parameter("eis", 0.02); sch.material_override = gm; sch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			dazu(sch, "Scheibe", q[0] + d * (i + 0.5) / q[2] + Vector3(0, 2.15, 0), Vector3(0, 0 if quer else 90, 0)); huelle(sch, Vector3.ZERO, Vector3(qm.size.x, 2.2, 0.05))
	schild("LoungeSchild", "schild_lounge", Vector3(14, y - 0.02 + 3.0, 23.98), Vector2(3.4, 0.64), 180, 0.35); schild("LoungeSchild", "schild_lounge", Vector3(6.34, 1.5, 25.0), Vector2(1.6, 0.3), -90, 0.3)
	# Bar und Kueche an der Rueckwand
	var ba := modell("tresen", Vector3(17.2, y, 30.6), 180, "Bar"); huelle(ba, Vector3(0, 0.54, 0), Vector3(3.36, 1.09, 0.78)); fest("grill", Vector3(17.0, y, 32.75), 180, Vector3(2.5, 0.95, 0.8)); kiste("truhe", "Kühlschrank der Lounge", "lounge", Vector3(14.8, y, 32.85), 180); kiste("regal_duty", "Bar", "lounge_bar", Vector3(19.2, y, 32.8), 180); kiste("kiste_metall", "Küchenkiste", "burger", Vector3(19.6, y, 30.4), -90)
	for x: float in [16.2, 17.2, 18.2]: fest("d_hocker", Vector3(x, y, 29.7), x * 40, Vector3(0.34, 0.86, 0.34)).add_to_group("deko", true)
	for q: Array in [[10.6, 26.0, 0], [10.6, 28.4, 180], [18.8, 26.6, -90], [9.2, 32.2, 90]]: fest("d_sofa", Vector3(q[0], y, q[1]), q[2], Vector3(1.8, 0.42, 0.8)).add_to_group("deko", true)
	for q: Array in [[10.6, 27.2], [17.2, 26.6], [13.8, 25.6]]: fest("bistrotisch", Vector3(q[0], y, q[1]), 0, Vector3(0.6, 0.76, 0.6))
	for q: Array in [["d_kissen", 10.2, 0.44, 26.0, 40], ["d_kissen", 9.2, 0.44, 32.5, 10], ["d_konserven", 13.8, 0.76, 25.6, 30], ["d_uhr", 14.0, 2.5, 33.27, 180], ["d_muellsack", 13.0, 0, 32.8, 40]]: modell(q[0], Vector3(q[1], y + q[2], q[3]), q[4], q[0]).add_to_group("deko", true)
	notiz("lounge", Vector3(17.6, y + 1.096, 30.5), 170); ding(&"tee", Vector3(16.4, y + 1.10, 30.6)); ding(&"buch", Vector3(10.6, y + 0.77, 27.2), Vector3(0, 30, 0)); schild("Plakat", "plakat_reise", Vector3(19.98, y + 1.7, 28.4), Vector2(0.9, 1.27), -90)
	var w1 := OmniLight3D.new(); w1.omni_range = 7.5; licht(w1, "Barlicht", Vector3(17.2, y + 2.5, 30.6), Color(1.0, 0.68, 0.36), 1.6); w1.add_to_group("strom", true); _fern(w1); var w2 := OmniLight3D.new(); w2.omni_range = 6.5; licht(w2, "Stehlampe", Vector3(10.6, y + 1.9, 27.2), Color(1.0, 0.70, 0.40), 1.1); w2.add_to_group("strom", true); _fern(w2)
	for p: Vector3 in [Vector3(17.2, y + 2.62, 30.6), Vector3(10.6, y + 2.02, 27.2)]: var sm := block("Lampenschirm", p, Vector3(0.3, 0.2, 0.3), "papier", false); sm.add_to_group("strom_sichtbar", true); block("Kabel", p + Vector3(0, (7.0 - p.y) / 2, 0), Vector3(0.015, 7.0 - p.y - 0.1, 0.015), "schwarz", false)

## Was sichtbar wird, wenn ein Bereich zufriert (welt.gd, FROST)
func _frost() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 21
	for q: Array in [["Gates", 13.6, -8.7, 44.0, 8.8, 16], ["Frachthalle", -48.0, 9.6, -20.6, 37.0, 20], ["Hangar", -51.6, -43.6, -26.4, -18.4, 16], ["Abflughalle", -19.6, 9.6, 6.0, 33.0, 18]]:
		g("Frost" + q[0]); gruppe.visible = false; gruppe.set_meta("ort", q[0]); gruppe.add_to_group("frost", true)
		for i in q[5]:
			var gr := r.randf_range(4.0, 7.0); var p := Vector3(r.randf_range(q[1] + 2, q[3] - 2), 0.007 + i * 0.0006, r.randf_range(q[2] + 2, q[4] - 2))
			if SCHAECHTE.any(func(l: Array) -> bool: return p.x + gr / 2 > l[0] and p.x - gr / 2 < l[2] and p.z + gr / 2 > l[1] and p.z - gr / 2 < l[3]): continue
			var mi := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(gr, gr); mi.mesh = pm; mi.material_override = mat("reif"); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dazu(mi, "Reif", p, Vector3(0, [0, 90, 180, 270][i % 4], 0))
		for i in 12:
			var quer := i % 2 == 0; var p := Vector3(r.randf_range(q[1] + 2, q[3] - 2), -0.02, q[2] + 0.45 if i % 4 == 0 else q[4] - 0.45) if quer else Vector3(q[1] + 0.45 if i % 4 == 1 else q[3] - 0.45, -0.02, r.randf_range(q[2] + 2, q[4] - 2))
			if SCHAECHTE.any(func(l: Array) -> bool: return p.x > l[0] - 3 and p.x < l[2] + 3 and p.z > l[1] - 1.5 and p.z < l[3] + 1.5): continue
			var h := modell("schneewehe", p, (0.0 if i % 4 == 0 else 180.0) if quer else (90.0 if i % 4 == 1 else -90.0), "Eiswehe"); h.scale = Vector3(r.randf_range(2.5, 5.0), r.randf_range(0.45, 1.0), r.randf_range(1.0, 1.9))

## Drinnen kein Schneetreiben: nimmt den Nebel weg, der sonst durch die Waende zieht
func _klarluft(p: Vector3, s_: Vector3) -> void:
	var f := FogVolume.new(); f.size = s_; var m := FogMaterial.new(); m.density = -0.08; m.edge_fade = 0.02; f.material = m; dazu(f, "Klarluft", p)

## Lampen von oben sollen nicht durch die Kellerdecke scheinen
func _ebenen() -> void:
	var k: Node3D = w.get_node("Gepaeckkeller")
	for m: Node in k.find_children("*", "GeometryInstance3D", true, false): (m as GeometryInstance3D).layers = 1 << 4
	for l: Node in w.find_children("*", "Light3D", true, false): if not k.is_ancestor_of(l): (l as Light3D).light_cull_mask &= ~(1 << 4)
