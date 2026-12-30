extends Node3D
## Gemeinsame Beschilderung des Flughafens. Maße in Metern.
const NACHT := Color("10222c")
const BERNSTEIN := Color("ffb64d")
const WEISS := Color("e6f4f3")
var status: Array[Label3D] = []
var strom := true
var takt := 0.0

func platte(eltern: Node3D, p: Vector3, mass: Vector3, farbe: Color, leucht := 0.0) -> MeshInstance3D:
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
	return m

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
	var innen := preload("res://skripte/innenraum.gd").new()
	innen.name = "Innenraum"
	add_child(innen)
	_vorfeld()
	_wandbelag()
	_ostwand()
	_boden()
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
	panorama.set_shader_parameter("strom",1.0 if strom else 0.0)
	for namefeld: Label3D in get_parent().get_node("Terminalspuren").felder:
		namefeld.modulate = WEISS if strom else Color("91a0a5")
	for l in status: l.text = "HV 217    OSLO     /     GESTRANDET" if strom else "NOTSTROM    /    BAND GESPERRT"
	for kind in get_children():
		if kind is SpotLight3D: kind.light_energy = 2.9 if strom else 0.4

var panorama := ShaderMaterial.new()

func _ostwand() -> void:
	var wand := Node3D.new()
	wand.name = "Fjord"
	wand.position = Vector3(12.93, 3.13, -0.5)
	wand.rotation.y = -PI/2
	add_child(wand)
	platte(wand,Vector3.ZERO,Vector3(10.98,3.10,0.095),NACHT)
	var leinwand := MeshInstance3D.new()
	var bild := QuadMesh.new()
	bild.size = Vector2(10.8,2.97)
	panorama.shader = preload("res://materialien/fjord.gdshader")
	panorama.set_shader_parameter("papier",preload("res://texturen/rauschen.png"))
	bild.material = panorama
	leinwand.mesh = bild
	leinwand.position.z = 0.055
	leinwand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wand.add_child(leinwand)
	var namefeld := schrift(wand,"H Ø V I K",Vector3(-3.12,0.58,0.075),0.69,WEISS)
	namefeld.shaded = false
	schrift(wand,"N O R D N O R G E",Vector3(-3.12,-0.01,0.075),0.19,WEISS)
	for s in [-1,1]:
		platte(wand, Vector3(0,1.52*s,0.067), Vector3(10.98,0.045,0.045),Color("8a999d"))
	# Im Dunkeln bleibt nur die matte Oberfläche der Reklame.
	for x in [-3.6, 3.6]:
		var l := OmniLight3D.new()
		l.position = Vector3(x,-0.5,0.68)
		l.light_color = Color("ffc496") if x>0 else Color("8ed6dd")
		l.omni_range = 4.5
		l.light_energy = 1.25
		l.set_meta("kraft",1.25)
		l.light_specular = 0.24
		wand.add_child(l)
		l.add_to_group("strom")

static var _schatten: ShaderMaterial
static func stand(eltern: Node3D, mass: Vector2) -> MeshInstance3D:
	if _schatten == null:
		_schatten = ShaderMaterial.new()
		_schatten.shader = preload("res://materialien/standschatten.gdshader")
	var flaeche := PlaneMesh.new()
	flaeche.size = mass
	flaeche.material = _schatten
	var m := MeshInstance3D.new()
	m.mesh = flaeche
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position.y = 0.009
	m.visibility_range_end = 24
	m.visibility_range_end_margin = 6
	m.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	eltern.add_child(m)
	return m

func _boden() -> void:
	var groessen := {"Sitzreihe":Vector2(3.5,1.45), "Gepaeckwagen":Vector2(1.05,1.62), "Infotresen":Vector2(4.4,1.72), "Papierkorb":Vector2(0.88,0.88), "Palette":Vector2(1.7,1.5)}
	for m in get_parent().get_node("Moebel").get_children():
		for typ: String in groessen:
			if str(m.name).begins_with(typ) and absf(m.position.y)<0.05:
				stand(m,groessen[typ])
				break

func _wandbelag() -> void:
	var wand := ShaderMaterial.new()
	wand.shader = preload("res://materialien/terminalwand.gdshader")
	wand.set_shader_parameter("farbe",preload("res://texturen/wand_farbe.jpg"))
	wand.set_shader_parameter("normale",preload("res://texturen/wand_normal.jpg"))
	wand.set_shader_parameter("orm",preload("res://texturen/wand_orm.jpg"))
	wand.set_shader_parameter("rauschen",preload("res://texturen/rauschen.png"))
	for teil in get_parent().get_node("Waende").get_children():
		if teil is MeshInstance3D and teil.material_override == preload("res://materialien/wand_welt.tres"):
			teil.material_override = wand

func _vorfeld() -> void:
	var jet := get_parent().get_node("Draussen/Flugzeug")
	for m: MeshInstance3D in jet.find_children("*","MeshInstance3D",true,false):
		if m.mesh.get_surface_count() != 6: continue
		# Nur Außenhaut und Leitwerk, Schnee und Kabinenfenster bleiben erhalten.
		for i in [0,5]:
			var lack := ShaderMaterial.new()
			lack.shader = preload("res://materialien/fluglack.gdshader")
			lack.set_shader_parameter("heck",i == 5)
			lack.set_shader_parameter("flecken",preload("res://texturen/rauschen.png"))
			m.set_surface_override_material(i,lack)
		for ort in [Vector3(-14.0,0,0),Vector3(1.5,0,2.65),Vector3(1.5,0,-2.65)]:
			var schatten := stand(m,Vector2(2.7,1.8))
			schatten.position = ort
			schatten.visibility_range_end = 56
