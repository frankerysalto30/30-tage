extends Bauwerk
## Brennt, solange Brennstoff da ist. Einheiten: Spielstunden.

const BRENNSTOFF := {&"holz": 1.6, &"buch": 0.8, &"stoff": 0.4, &"gas": 4.0}
const VOLL := 9.0

var vorrat := 0.0
var an := false
var _licht: OmniLight3D
var _flammen: GPUParticles3D
var _funken: GPUParticles3D
var _ton: AudioStreamPlayer3D

func _ready() -> void:
	super()
	add_to_group("feuer"); add_to_group("merkbar")
	_licht = OmniLight3D.new(); _licht.position.y = 1.0; _licht.light_color = Color(1.0, 0.50, 0.18); _licht.omni_range = 9.5; _licht.omni_attenuation = 1.2; _licht.shadow_enabled = true; _licht.light_volumetric_fog_energy = 0.5; add_child(_licht)
	_flammen = _teilchen(38, 0.8, Vector3(0.16, 0.03, 0.16), 0.95, 0.29, [Color(1.0, 0.45, 0.12, 0.0), Color(1.0, 0.28, 0.04, 0.50), Color(0.80, 0.09, 0.01, 0.32), Color(0.2, 0.03, 0.01, 0.0)], 1.7); _flammen.position.y = 0.52
	_funken = _teilchen(14, 1.6, Vector3(0.14, 0.02, 0.14), 1.5, 0.014, [Color(1, 0.8, 0.4, 1), Color(1, 0.4, 0.1, 1), Color(0.6, 0.1, 0.0, 0)], 6.0); _funken.position.y = 0.7
	_ton = AudioStreamPlayer3D.new(); _ton.stream = load("res://sounds/feuer.wav"); _ton.unit_size = 3; _ton.volume_db = -4; add_child(_ton)
	_zeige()

func _teilchen(n: int, leben: float, kasten: Vector3, v: float, gr: float, farben: Array, kraft: float) -> GPUParticles3D:
	var g := GPUParticles3D.new(); g.amount = n; g.lifetime = leben; g.randomness = 0.4; g.visibility_aabb = AABB(Vector3(-1, -0.5, -1), Vector3(2, 4, 2)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = kasten; m.direction = Vector3.UP; m.spread = 12; m.initial_velocity_min = v * 0.6; m.initial_velocity_max = v * 1.3; m.gravity = Vector3(0, 0.5, 0)
	m.turbulence_enabled = true; m.turbulence_noise_strength = 1.2; m.turbulence_noise_scale = 2.0; m.turbulence_influence_min = 0.05; m.turbulence_influence_max = 0.15; m.angle_min = -180; m.angle_max = 180
	var gd := Gradient.new(); gd.offsets = range(farben.size()).map(func(i: int) -> float: return float(i) / (farben.size() - 1)); gd.colors = PackedColorArray(farben); var gt := GradientTexture1D.new(); gt.gradient = gd; m.color_ramp = gt
	var ku := Curve.new(); ku.add_point(Vector2(0, 0.5)); ku.add_point(Vector2(0.3, 1.0)); ku.add_point(Vector2(1, 0.15)); var kt := CurveTexture.new(); kt.curve = ku; m.scale_curve = kt
	g.process_material = m
	var q := QuadMesh.new(); q.size = Vector2(gr, gr); var s := StandardMaterial3D.new(); s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.billboard_keep_scale = true; s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.vertex_color_use_as_albedo = true; s.albedo_color = Color(kraft, kraft, kraft)
	if gr > 0.1:
		var rauch := gr > 1.2; s.albedo_texture = load("res://texturen/%s.png" % ("rauch" if rauch else "flamme"))
		if rauch: s.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
		else: q.size = Vector2(gr * 1.15, gr * 1.9); m.angle_min = -14; m.angle_max = 14
	else:
		var t := GradientTexture2D.new(); t.width = 64; t.height = 64; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1, 0.5); var v2 := Gradient.new(); v2.set_color(0, Color.WHITE); v2.set_color(1, Color(1, 1, 1, 0)); t.gradient = v2; s.albedo_texture = t
	q.material = s; g.draw_pass_1 = q; add_child(g); return g

func _zeige() -> void:
	_licht.visible = an; _flammen.emitting = an; _funken.emitting = an
	if an and not _ton.playing: _ton.play()
	elif not an: _ton.stop()

func _process(_dt: float) -> void:
	if not an: return
	var t := Time.get_ticks_msec() / 1000.0
	_licht.light_energy = (2.7 + 0.5 * sin(t * 9.1) + 0.35 * sin(t * 23.7) + 0.25 * sin(t * 5.3)) * clampf(0.45 + vorrat * 0.5, 0.45, 1.0)

func brennen(h: float) -> void:
	if not an: return
	vorrat -= h
	if vorrat <= 0: vorrat = 0; an = false; _zeige(); Netz.stand(self)

func _brennstoff(sp: Node) -> StringName:
	for a: StringName in BRENNSTOFF:
		if sp.inventar.hat(a): return a
	return &""

func _rest() -> String: return "%.1f Std." % vorrat if vorrat >= 1 else "%d Min." % int(vorrat * 60)

func hinweis(sp: Node) -> String:
	if not an and vorrat > 0:
		return "Feuer anzünden" if sp.inventar.hat(&"feuerzeug") else "!Zum Anzünden fehlt ein Feuerzeug"
	var b := _brennstoff(sp)
	var stand := ("  (brennt noch %s)" % _rest().replace(".", ",").replace("Std,", "Std.").replace("Min,", "Min.")) if an else ""
	if vorrat + 0.5 > VOLL: return "!Die Tonne ist voll" + stand
	if b == &"": return "!Kein Brennstoff im Rucksack" + stand
	return "%s nachlegen%s" % [Beute.daten(b).name, stand]

func dauer() -> float: return 1.2 if not an and vorrat > 0 else 0.0

func benutzen(sp: Node) -> void:
	if not an and vorrat > 0:
		if sp.inventar.hat(&"feuerzeug"): sp.ton("anzuenden", -6); Netz.bitte(self, "anzuenden")
		return
	var b := _brennstoff(sp)
	if b == &"" or vorrat + 0.5 > VOLL: return
	sp.inventar.weg(b); sp.ton("bauen", -14); Netz.bitte(self, "nachlegen", [b])
func host_anzuenden(_id: int) -> void:
	if vorrat > 0: an = true; _zeige(); Netz.stand(self)
func host_nachlegen(_id: int, b: StringName) -> void:
	vorrat = minf(vorrat + BRENNSTOFF[b], VOLL); Netz.stand(self)
func merken() -> Dictionary: return {"v": vorrat, "a": an}
func erinnern(d: Dictionary) -> void: vorrat = d.v; an = d.a; _zeige()

func zweit(sp: Node) -> String: return "" if an else super(sp)
