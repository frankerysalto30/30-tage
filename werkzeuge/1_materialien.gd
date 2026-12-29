extends SceneTree
# Legt alle Materialien als Dateien an. Aufruf: godot --headless --path . -s werkzeuge/1_materialien.gd
func t(n: String) -> Texture2D: return load("res://texturen/%s.%s" % [n, "jpg" if ResourceLoader.exists("res://texturen/%s.jpg" % n) else "png"])
func m(n: String, tex: String, f := Color.WHITE, meter := 1.0, rauh := 1.0, metall := 0.0, tri := 0, nt := 1.0) -> StandardMaterial3D:
	var s := StandardMaterial3D.new()
	s.albedo_color = f; s.roughness = rauh; s.metallic = metall
	if tex != "":
		s.albedo_texture = t(tex + "_farbe"); s.normal_enabled = true; s.normal_texture = t(tex + "_normal"); s.normal_scale = nt
		s.roughness_texture = t(tex + "_orm"); s.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		if metall > 0: s.metallic_texture = t(tex + "_orm"); s.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		s.uv1_scale = Vector3.ONE / meter
		if tri > 0: s.uv1_triplanar = true; s.uv1_world_triplanar = tri == 2
	ResourceSaver.save(s, "res://materialien/%s.tres" % n); return s
func sh(n: String, d: Dictionary) -> void:
	var s := ShaderMaterial.new(); s.shader = load("res://materialien/%s.gdshader" % n)
	for k: String in d: s.set_shader_parameter(k, d[k])
	ResourceSaver.save(s, "res://materialien/%s.tres" % n)
func _init() -> void:
	sh("boden", {"farbe": t("boden_farbe"), "normale": t("boden_normal"), "orm": t("boden_orm"), "rauschen": t("rauschen"), "schnee": t("schnee_farbe")})
	sh("decke", {"farbe": t("decke_farbe"), "normale": t("decke_normal"), "rauschen": t("rauschen")})
	sh("bullauge", {}); sh("eisglas", {"rauschen": t("rauschen")})
	m("wand", "wand", Color(0.86, 0.85, 0.82), 3.0); m("wand_welt", "wand", Color(0.86, 0.85, 0.82), 3.0, 1, 0, 2, 0.55)
	m("metall", "metall", Color(0.78, 0.79, 0.80), 0.8, 1.0, 1.0); m("metall_welt", "metall", Color(0.55, 0.56, 0.57), 0.9, 1.1, 1.0, 2)
	m("lack_hell", "lack", Color(0.62, 0.63, 0.62), 1.6); m("lack_dunkel", "lack", Color(0.10, 0.11, 0.125), 1.6); m("rahmen", "lack", Color(0.12, 0.13, 0.145), 1.6, 1, 0, 2)
	m("gelb", "lack", Color(0.83, 0.57, 0.08), 0.9); m("rot", "lack", Color(0.50, 0.045, 0.035), 0.9, 0.8)
	m("flugzeug", "lack", Color(0.80, 0.82, 0.84), 5.0); m("leitwerk", "lack", Color(0.10, 0.22, 0.36), 5.0)
	m("gummi", "gummi", Color(1.1, 1.1, 1.1), 0.6); m("schwarz", "kunststoff", Color(0.035, 0.035, 0.038), 0.4, 1.0)
	m("bretter", "bretter", Color(0.9, 0.88, 0.85), 1.1); m("tonne", "tonne", Color.WHITE, 0.9); m("kohle", "bretter", Color(0.10, 0.085, 0.075), 0.8); m("plane", "kunststoff", Color(0.075, 0.13, 0.115), 0.7, 1.1, 0, 0, 0.6)
	# Menschen und Waffen
	m("jacke", "jacke", Color(0.10, 0.12, 0.15), 0.62, 1.05, 0, 0, 0.6); m("hose", "jacke", Color(0.09, 0.09, 0.10), 0.5, 1.15, 0, 0, 0.6); m("stiefel", "leder", Color(0.045, 0.038, 0.032), 0.35); m("sohle", "gummi", Color.WHITE, 0.3); m("handschuh", "leder", Color(0.05, 0.05, 0.055), 0.16); m("tuch", "strick", Color(0.14, 0.13, 0.12), 0.20); m("muetze", "strick", Color(0.07, 0.07, 0.08), 0.18); m("weste", "jacke", Color(0.05, 0.055, 0.06), 0.5); m("rucksack", "stoff", Color(0.13, 0.12, 0.09), 0.2); m("guertel", "leder", Color(0.03, 0.028, 0.026), 0.2)
	m("haut", "leder", Color(0.62, 0.42, 0.33), 0.10, 0.95, 0, 0, 0.25); m("augapfel", "", Color(0.62, 0.58, 0.55), 1, 0.15); m("iris", "", Color(0.05, 0.035, 0.025), 1, 0.08)
	m("waffenstahl", "metall", Color(0.10, 0.105, 0.115), 0.35, 1.15, 0.85, 0, 0.3); m("messing", "metall", Color(0.62, 0.42, 0.16), 0.2, 0.9, 1.0, 0, 0.2); m("karton", "wand", Color(0.42, 0.31, 0.20), 0.6); m("glas_optik", "", Color(0.03, 0.05, 0.09), 1, 0.05, 0.4)
	var lp := m("leuchtpunkt", "", Color(1, 0.05, 0.03)); lp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lp.albedo_color = Color(5, 0.25, 0.1); ResourceSaver.save(lp, "res://materialien/leuchtpunkt.tres")
	var bg := m("bildschirm_gruen", "", Color(0.02, 0.05, 0.03), 1, 0.2); bg.emission_enabled = true; bg.emission = Color(0.25, 1.0, 0.45); bg.emission_energy_multiplier = 1.6; ResourceSaver.save(bg, "res://materialien/bildschirm_gruen.tres")
	m("wand_rot", "wand", Color(0.85, 0.24, 0.17), 3.0, 0.8, 0, 2, 0.4); m("wand_nacht", "wand", Color(0.24, 0.32, 0.50), 3.0, 0.8, 0, 2, 0.4); m("wand_gruen", "wand", Color(0.28, 0.52, 0.42), 3.0, 0.8, 0, 2, 0.4)
	m("beton", "wand", Color(0.40, 0.41, 0.42), 4.0, 0.95, 0, 2, 0.5)
	m("container", "lack", Color(0.10, 0.13, 0.09), 1.2, 1.0, 0.0, 0, 0.6); m("wellblech", "lack", Color(0.17, 0.19, 0.20), 3.5, 1.0, 0.0, 2, 0.3)
	# Kleinteile (Beute): feinere Oberflaeche ohne Abplatzer
	m("rot_klein", "kunststoff", Color(0.44, 0.035, 0.03), 0.25, 0.9, 0, 0, 0.12); m("schwarz_klein", "kunststoff", Color(0.03, 0.03, 0.033), 0.25, 1.0, 0, 0, 0.12); m("gelb_klein", "kunststoff", Color(0.80, 0.52, 0.05), 0.25, 0.8, 0, 0, 0.12); m("metall_klein", "metall", Color(0.75, 0.76, 0.78), 0.5, 1.0, 1.0, 0, 0.25)
	m("huelle", "kunststoff", Color(0.1, 0.16, 0.24), 0.5, 0.85); m("huelle_stoff", "stoff", Color(0.1, 0.1, 0.1), 0.22, 1.0, 0, 0, 1.3)
	m("futter", "stoff", Color(0.20, 0.20, 0.22), 0.25)
	m("kleid_a", "stoff", Color(0.2, 0.25, 0.3), 0.16); m("kleid_b", "strick", Color(0.4, 0.35, 0.3), 0.22); m("kleid_c", "stoff", Color(0.3, 0.1, 0.1), 0.16); m("kleid_loot", "strick", Color.GRAY, 0.25)
	m("leder", "leder", Color(0.055, 0.056, 0.06), 0.5); m("holz", "holz", Color(0.85, 0.80, 0.75), 1.4); m("stoff_blau", "stoff", Color(0.06, 0.13, 0.26), 0.2); m("schnee", "schnee", Color(0.93, 0.96, 1.0), 1.5, 1, 0, 2)
	var so := ShaderMaterial.new(); so.shader = load("res://materialien/schnee.gdshader"); so.set_shader_parameter("farbe", load("res://texturen/schnee_farbe.png")); so.set_shader_parameter("normale", load("res://texturen/schnee_normal.png")); ResourceSaver.save(so, "res://materialien/schnee_draussen.tres")
	var dp := m("deckenplatte", "decke", Color(0.8, 0.8, 0.8), 0.6, 1, 0, 1); dp.uv1_offset = Vector3.ONE * 0.5; ResourceSaver.save(dp, "res://materialien/deckenplatte.tres")
	m("papier", "", Color(0.68, 0.66, 0.60), 1, 0.8); m("verpackung", "kunststoff", Color(0.55, 0.22, 0.04), 0.25, 0.7, 0, 0, 0.4); m("klebeband", "metall", Color(0.36, 0.37, 0.39), 0.4, 1.2, 0, 0, 0.3); m("bildschirm", "", Color(0.008, 0.009, 0.011), 1, 0.12)
	var re := m("reif", "", Color(1.0, 1.0, 1.0), 1, 0.45); re.albedo_texture = t("reif"); re.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ResourceSaver.save(re, "res://materialien/reif.tres")
	var r := m("roehre", "", Color(0.7, 0.72, 0.72), 1, 0.4); r.resource_name = "roehre"
	var a := m("anhaenger", "", Color.WHITE, 1, 0.7); a.albedo_texture = t("anhaenger"); a.cull_mode = BaseMaterial3D.CULL_DISABLED; ResourceSaver.save(a, "res://materialien/anhaenger.tres")
	var p := m("plastikflasche", "", Color(0.62, 0.75, 0.82, 0.42), 1, 0.08); p.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ResourceSaver.save(p, "res://materialien/plastikflasche.tres")
	# Gescannte Modelle (scans_holen.py)
	var liste: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://werkzeuge/scans.json"))
	for n: String in liste:
		var d: Dictionary = liste[n]; var s := StandardMaterial3D.new(); var f: Array = d.farbe; s.albedo_color = Color(f[0], f[1], f[2], f[3]); s.roughness = d.rauh; s.metallic = d.metall
		if d.has("bild"): s.albedo_texture = load("res://texturen/ph/" + d.bild)
		if d.has("normale"): s.normal_enabled = true; s.normal_texture = load("res://texturen/ph/" + d.normale)
		if d.has("arm"):
			var o: Texture2D = load("res://texturen/ph/" + d.arm); s.roughness_texture = o; s.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; s.metallic_texture = o; s.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE; s.ao_enabled = true; s.ao_texture = o; s.ao_light_affect = 0.3
		if d.alpha: s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		s.cull_mode = BaseMaterial3D.CULL_DISABLED if d.alpha else BaseMaterial3D.CULL_BACK; ResourceSaver.save(s, "res://materialien/ph/%s.tres" % n)
	# Hund: Haut und zwoelf Schalen Fell
	var schalen: ShaderMaterial = null
	for i in range(12, -1, -1):
		var fe := ShaderMaterial.new(); fe.shader = load("res://materialien/fell.gdshader"); fe.set_shader_parameter("schale", i / 12.0); fe.next_pass = schalen; schalen = fe
	ResourceSaver.save(schalen, "res://materialien/fell.tres")
	m("auge", "", Color(0.035, 0.018, 0.008), 1, 0.05); m("nase", "leder", Color(0.03, 0.03, 0.032), 0.05, 0.45); m("zunge", "", Color(0.45, 0.12, 0.12), 1, 0.4); m("halsband", "leder", Color(0.42, 0.05, 0.03), 0.12)
	m("scheibe", "", Color(0.055, 0.08, 0.10), 1, 0.16, 0.2); m("teppich", "strick", Color(0.36, 0.07, 0.05), 0.5); m("suppe", "", Color(0.30, 0.11, 0.03), 1, 0.12)
	m("braunglas", "", Color(0.12, 0.045, 0.012), 1, 0.06)
	quit()
