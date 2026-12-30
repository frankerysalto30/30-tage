extends Node3D
## Gemeinsame Beschilderung des Flughafens. Maße in Metern.
const NACHT := Color("10222c")
const BERNSTEIN := Color("ffb64d")
const WEISS := Color("e6f4f3")
var status: Array[Label3D] = []
var strom := true
var takt := 0.0

func platte(eltern: Node3D, p: Vector3, mass: Vector3, farbe: Color, leucht := 0.0) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = mass
	var mat := StandardMaterial3D.new()
	mat.albedo_color = farbe
	mat.metallic = 0.22
	mat.roughness = 0.6
	if leucht > 0:
		mat.emission_enabled = true
		mat.emission = farbe
		mat.emission_energy_multiplier = leucht
	b.material = mat
	m.mesh = b
	m.position = p
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eltern.add_child(m)

func schrift(eltern: Node3D, t: String, p: Vector3, groesse: float, farbe: Color) -> Label3D:
	var l := Label3D.new()
	l.font = Bedien.FETT
	l.font_size = 72
	l.pixel_size = groesse / 72
	l.outline_size = 0
	l.modulate = farbe
	l.text = t
	l.position = p
	l.visibility_range_end = 36
	eltern.add_child(l)
	return l

func _ready() -> void:
	var raum := get_parent()
	for teil in ["SchildKasten", "Gepaeckausgabe", "GepaeckausgabeHinten"]:
		raum.get_node("Schilder/" + teil).hide()
	var mitte := Vector3(-0.6, 3.64, 0.6)
	platte(self, mitte, Vector3(5.15, 1.24, 0.23), NACHT)
	for seite in [0, 1]:
		var tafel := Node3D.new()
		tafel.position = mitte
		tafel.rotation.y = PI * seite
		add_child(tafel)
		platte(tafel, Vector3(-1.95, 0, 0.125), Vector3(1.13, 1.14, 0.016), BERNSTEIN, 0.72)
		schrift(tafel, "01", Vector3(-1.95, 0, 0.145), 0.73, NACHT)
		schrift(tafel, "GEPÄCKAUSGABE", Vector3(0.55, 0.29, 0.13), 0.322, WEISS)
		platte(tafel, Vector3(0.54, 0, 0.125), Vector3(3.55, 0.025, 0.012), WEISS, 0.4)
		status.append(schrift(tafel, "HV 217    OSLO     /     GESTRANDET", Vector3(0.55,-0.27,0.135), 0.173, BERNSTEIN))
	platte(self, mitte + Vector3.DOWN * 0.632, Vector3(4.86, 0.035, 0.18), BERNSTEIN, 2.4)
	for x in [-3.1, 1.9]:
		var licht := SpotLight3D.new()
		licht.position = Vector3(x, 2.96, 0.6)
		licht.rotation.x = -PI / 2
		licht.spot_range = 5.4
		licht.spot_angle = 52
		licht.light_energy = 2.9
		licht.light_color = Color("ffc384")
		licht.distance_fade_enabled = true
		licht.distance_fade_begin = 20
		licht.distance_fade_length = 5
		add_child(licht)
	for x in [-8.5, 8.5]:
		for z in [-5.2, 4.6]:
			var p := Vector3(x, 3.25, z)
			platte(self, p, Vector3(0.87, 0.83, 0.87), NACHT)
			platte(self, p - Vector3.UP * 0.43, Vector3(0.88, 0.048, 0.88), BERNSTEIN, 0.62)
			for richtung in [0, 1]:
				var ring := Node3D.new()
				ring.position = p
				ring.rotation.y = richtung * PI
				add_child(ring)
				schrift(ring, "B1", Vector3(0,0,0.445), 0.42, WEISS)
	raum.get_node("Terminalspuren")._fund("d_schild_nass", Vector3(4.85, 0, -6.1), -0.5)
	raum.get_node("Terminalspuren")._fund("d_weste", Vector3(5.51, 0, -6.72), 0.63)
	raum.get_node("Terminalspuren")._fund("d_klemmbrett", Vector3(-5.3, 0, 3.8), 0.36)

func _process(dt: float) -> void:
	takt -= dt
	if takt > 0: return
	takt = 0.5
	var w: Welt = get_parent().get_node("Welt")
	if w.strom == strom: return
	strom = w.strom
	for namefeld: Label3D in get_parent().get_node("Terminalspuren").felder:
		namefeld.modulate = WEISS if strom else Color("91a0a5")
	for l in status: l.text = "HV 217    OSLO     /     GESTRANDET" if strom else "NOTSTROM    /    BAND GESPERRT"
	for kind in get_children():
		if kind is SpotLight3D: kind.light_energy = 2.9 if strom else 0.4
