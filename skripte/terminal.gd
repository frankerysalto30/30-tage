extends Node3D
## Zurückgelassene Spuren und Orientierung im Terminal. Keine zusätzlichen Schattenlichter.
var atem: GPUParticles3D
var _takt := 0.0
var _kabel := StandardMaterial3D.new()

func _ready() -> void:
	_kabel.albedo_color = Color("252a2d")
	var eis := Color("78d0da")
	var gold := Color("ffc169")
	var rot := Color("fa8e67")
	var gruen := Color("9cd6b7")
	for ort in [
		["01", "GEPÄCK", Vector3(-5, 3.75, -8.67), gold, 5.0],
		["02", "ABFLUG", Vector3(-8, 4.65, 33.05), eis, 7.0],
		["A", "GATES", Vector3(25, 3.8, -8.65), eis, 5.0],
		["03", "FRACHT", Vector3(-34, 4, 37.14), rot, 9.0],
		["H2", "HANGAR", Vector3(-39, 5.6, -43.68), rot, 9.0],
		["W", "WINTERDIENST", Vector3(39, 3.1, -45.65), rot, 4.6],
		["S", "SERVICE", Vector3(-15, 2.45, -8.65), gruen, 3.0],
		["R", "FUNK", Vector3(-18.65, 2.3, 2.32), gruen, 3.0],
		["04", "LADENZEILE", Vector3(27, 3.75, 33.12), gruen, 5.0],
		["L", "LOUNGE", Vector3(14, 6.25, 33.1), gruen, 7.0],
		["S1", "SECURITY", Vector3(11, 2.45, 24.34), eis, 3.4],
		["B1", "GEPÄCK", Vector3(-6, -1.05, -7.95), gold, -0.3],
		["T", "TOWER", Vector3(19, 3.15, -29.45), eis, 4.0]]:
		_schild(ort[0], ort[1], ort[2], ort[3], ort[4])
	for punkt in [Vector3(10,4.97,-4),Vector3(-10,6.97,16),Vector3(-27,8.94,-39),Vector3(43,4.56,-39),Vector3(-32,8.9,27)]:
		_seil(punkt, 1.0, 0.7)
		_seil(punkt + Vector3(0,0,0.07), 0.68, 0.96)
	# Die letzten Reisenden haben an der Glasfront geschlafen.
	_fund("d_kissen", Vector3(-10.8,0,-8.22), 0.55)
	_fund("d_karton", Vector3(-11.56,0,-8.34), -0.23)
	_fund("d_konserven", Vector3(-10.2,0,-8.18), 0.9)
	_fund("gepaeckwagen", Vector3(6.6,0,-7.96), 1.48, PI/2)
	_fund("koffer_stoff", Vector3(5.5,0,-7.84), 0.32, PI/2)
	_fund("d_muellsack", Vector3(6.95,0,-8.31), -0.3)
	for x in [-49.8,-48.9,-47.9]: _fund("d_fass_blau",Vector3(x,0,-42.9),x)
	for i in 3: _fund("d_reifen",Vector3(35.3 + i * 0.92,0,-45.15),0.2*i)
	_fund("d_sackkarre",Vector3(-47.5,0,14.2),1.2)
	_fund("d_eimer",Vector3(29.4,0,8.4),-0.7,1.56)
	_fund("d_weste",Vector3(12.8,0,25.3),0.6)
	_fund("d_klemmbrett",Vector3(17.2,9.25,-26.4),0.37)
	_fund("d_kissen",Vector3(18,4,26),-0.52)
	_fund("d_karton",Vector3(-7,-3.4,0),0.21)
	_spur(Vector3(3.9,0,-7.5),Vector3(1,0,-3.8))
	_spur(Vector3(14,0,23),Vector3(12.5,0,26))
	_arbeit(Vector3(-39,5,-30),gold)
	_arbeit(Vector3(42,3.8,-41),eis)
	# Zurückgelassener Check-in, Schlafplatz und Werkstatt.
	_fund("d_klemmbrett", Vector3(23.7,0,-8.12), -0.52)
	_fund("d_karton", Vector3(24.23,0,-8.08), 0.14)
	_fund("d_weste", Vector3(24.84,0,-8.19), 1.02)
	_fund("d_kissen", Vector3(17.37,4,26.24), 0.25)
	_fund("d_konserven", Vector3(17.05,4,25.86), -0.31)
	_fund("d_eimer", Vector3(-47,0,-42.9), 0.23)
	_fund("d_klemmbrett", Vector3(-46.4,0,-42.57), -1.28)
	_arbeit(Vector3(24,4.2,-6.5),eis)
	_arbeit(Vector3(16,6.7,26.3),Color("ffc895"))
	_arbeit(Vector3(-44,5.3,15),rot)
	_wolke()

func _fund(art: String, ort: Vector3, dreh: float, kipp := 0.0) -> void:
	var ding: Node3D = load("res://modelle/" + art + ".glb").instantiate()
	add_child(ding)
	ding.rotation = Vector3(0,dreh,kipp)
	var unten := INF
	for m: MeshInstance3D in ding.find_children("*","MeshInstance3D",true,false):
		unten = minf(unten,(m.global_transform * m.get_aabb()).position.y)
		m.visibility_range_end = 24
		m.visibility_range_end_margin = 3
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if is_finite(unten): ding.position = ort - Vector3.UP * unten

var felder: Array[Label3D] = []
func _schild(code: String, t: String, p: Vector3, farbe: Color, h: float) -> void:
	var mass := 1.0 if h - p.y > 1.05 else 0.58
	var b := 3.35 * mass
	_steg(p - Vector3.RIGHT*b/2, p + Vector3.RIGHT*b/2, 0.66 * mass, Color("10222c"), 0.09)
	for seite: int in [-1,1]:
		var a := p + Vector3.RIGHT * (seite * b * 0.42)
		_steg(a, a + Vector3.UP * (h-p.y), 0.017)
		var flaeche := p + Vector3(-seite * 1.33 * mass,0,seite * 0.056)
		_steg(flaeche - Vector3.RIGHT * 0.29 * mass, flaeche + Vector3.RIGHT * 0.29 * mass, 0.58 * mass, farbe, 0.015)
		for index in 2:
			var l := Label3D.new()
			l.text = code if index == 0 else t
			l.font = Bedien.FETT
			l.font_size = 72
			l.pixel_size = mass * (0.0045 if index == 0 else minf(0.004, 0.043 / t.length()))
			l.outline_size = 0
			l.modulate = Color("10222c") if index == 0 else Color("e6f4f3")
			l.position = p + Vector3(seite * (-1.33 if index == 0 else 0.32) * mass, 0, seite * 0.07)
			l.rotation.y = PI if seite < 0 else 0
			l.visibility_range_end = 36
			add_child(l)
			if index == 1: felder.append(l)

func _steg(a: Vector3,b: Vector3,d: float,f := Color.TRANSPARENT,t := 0.05) -> void:
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(a.distance_to(b),d,t)
	m.mesh = box
	m.position = (a+b)/2
	m.rotation.z = atan2(b.y-a.y,b.x-a.x)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visibility_range_end = 34
	if f == Color.TRANSPARENT: m.material_override = _kabel
	else:
		var stoff := StandardMaterial3D.new()
		stoff.albedo_color = f
		m.material_override = stoff
	add_child(m)

func _seil(p: Vector3,tiefe: float,breite: float) -> void:
	var vorher := p
	for i in range(1,13):
		var u := i / 12.0
		var jetzt := p + Vector3(2*breite*u,-tiefe*4*u*(1-u),0)
		_steg(vorher,jetzt,0.026,Color.TRANSPARENT,0.026)
		vorher = jetzt

func _spur(a: Vector3,b: Vector3) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 75
	var stoff := StandardMaterial3D.new()
	stoff.albedo_color = Color("531d19")
	stoff.roughness = 0.63
	for i in 17:
		var m := MeshInstance3D.new()
		var tropfen := CylinderMesh.new()
		tropfen.height = 0.002
		tropfen.radial_segments = 9
		tropfen.top_radius = rng.randf_range(0.012,0.052)
		tropfen.bottom_radius = tropfen.top_radius
		m.mesh = tropfen
		m.position = a.lerp(b, i/17.0) + Vector3(rng.randf_range(-0.15,0.15),0.004,rng.randf_range(-0.09,0.09))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = 10
		m.material_override = stoff
		add_child(m)

func _arbeit(p: Vector3,f: Color) -> void:
	var licht := OmniLight3D.new()
	licht.position = p
	licht.light_color = f
	licht.omni_range = 9
	licht.set_meta("kraft",2.4)
	licht.distance_fade_enabled = true
	licht.distance_fade_begin = 20
	licht.distance_fade_length = 9
	add_child(licht)
	licht.add_to_group("strom")

func _wolke() -> void:
	atem = GPUParticles3D.new()
	atem.emitting = false
	atem.one_shot = true
	atem.amount = 10
	atem.lifetime = 1.1
	atem.explosiveness = 0.78
	atem.local_coords = false
	atem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p := ParticleProcessMaterial.new()
	p.gravity = Vector3(0,0.28,0)
	p.direction = Vector3.FORWARD
	p.spread = 14
	p.initial_velocity_min = 0.45
	p.initial_velocity_max = 0.75
	var kurve := CurveTexture.new()
	kurve.curve = Curve.new()
	kurve.curve.add_point(Vector2(0,0.05))
	kurve.curve.add_point(Vector2(1,1))
	p.scale_curve = kurve
	var rampe := GradientTexture1D.new()
	rampe.gradient = Gradient.new()
	rampe.gradient.colors = PackedColorArray([Color(0.84,0.93,1,0.11), Color(0.9,0.95,1,0)])
	p.color_ramp = rampe
	atem.process_material = p
	var q := QuadMesh.new()
	q.size = Vector2(0.42,0.38)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	var weich := GradientTexture2D.new()
	weich.fill = GradientTexture2D.FILL_RADIAL
	weich.fill_from = Vector2(0.5,0.5)
	weich.fill_to = Vector2(1,0.5)
	weich.gradient = Gradient.new()
	weich.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0)])
	m.albedo_texture = weich
	q.material = m
	atem.draw_pass_1 = q
	add_child(atem)

func _process(dt: float) -> void:
	_takt -= dt
	if _takt > 0: return
	_takt = 0.45
	var s: Spieler = get_parent().get_node("Spieler")
	if not s.lebt or s.schlaeft or s.zielt() or s.spaeht() or s.welt.temperatur(s.global_position) > 3: return
	_takt = 1.6 if s.ausdauer < 55 else 3.6
	atem.global_transform = s.kamera.global_transform.translated_local(Vector3(0,-0.14,-0.23))
	atem.restart()
