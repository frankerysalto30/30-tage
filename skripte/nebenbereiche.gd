extends Node3D
## Feste Namen halten die Speicherpfade auf Gast und Host identisch.
const BETON := Color("555c61")
const ROT := Color("8c3232")
const GELB := Color("d7a747")
func block(p: Vector3, mass: Vector3, farbe: Color, fest := true) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = mass
	var mat := StandardMaterial3D.new()
	mat.albedo_color = farbe
	if farbe == BETON: b.material = preload("res://materialien/beton.tres")
	elif farbe == ROT: b.material = preload("res://materialien/wand_rot.tres")
	else: b.material = mat
	m.mesh = b
	m.position = p
	add_child(m)
	if fest:
		var k := StaticBody3D.new()
		var form := CollisionShape3D.new()
		var q := BoxShape3D.new()
		q.size = mass
		form.shape = q
		k.add_child(form)
		m.add_child(k)
	else: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func schrift(t: String, p: Vector3) -> void:
	var l := Label3D.new()
	l.text = t
	l.font = Bedien.FETT
	l.font_size = 40
	l.pixel_size = 0.006 if t.begins_with("F L U") or t.begins_with("P2 ") else 0.003
	l.position = p
	l.modulate = Color("e9eddf")
	l.visibility_range_end = 13
	add_child(l)

func licht(p: Vector3, f: Color) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = f
	l.light_energy = 1.85
	l.omni_range = 7.5
	l.distance_fade_enabled = true
	l.distance_fade_begin = 20
	add_child(l)
	block(p + Vector3.UP * 0.2, Vector3(1.4, 0.07, 0.15), f, false)

func depot(t: String, key: String, p: Vector3, sperre: StringName = &"") -> void:
	var k := Kiste.new()
	k.name = key
	k.titel = t
	k.schloss = sperre
	k.tabelle = key
	k.position = p
	add_child(k)
	var etikett := Label3D.new()
	etikett.font = Bedien.FETT
	etikett.font_size = 34
	etikett.position = p + Vector3(0, 1.13, 0)
	etikett.pixel_size = 0.0025
	etikett.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etikett.text = t
	etikett.visibility_range_end = 5.5
	add_child(etikett)

func _ready() -> void:
	# Südseite des Wartungsbereichs. Zugang aus dem Gepäckkeller.
	var keller := get_parent().get_node("Gepaeckkeller")
	keller.get_node("Wand13").free()
	keller.get_node("Farbband13").free()
	keller.get_node("Regal3").position.x = 6.95
	block(Vector3(-4.825, -1.705, -8.1), Vector3(14.55, 3.39, 0.2), BETON)
	block(Vector3(8.825, -1.705, -8.1), Vector3(6.55, 3.39, 0.2), BETON)
	block(Vector3(4, -0.65, -8.12), Vector3(3.1, 0.6, 0.2), BETON)
	schrift("Wartung   /   P2", Vector3(4, -0.65, -7.99))
	block(Vector3(4, -3.55, -8.65), Vector3(3.2, 0.2, 1.24), BETON)
	for seite in [2.4, 5.6]: block(Vector3(seite, -2, -8.72), Vector3(0.18, 3, 1.08), BETON)
	for y in [-3.55, -0.5]:
		block(Vector3(4, y, -16), Vector3(3.2, 0.2, 13.5), BETON)
		block(Vector3(4, y, -31), Vector3(21, 0.2, 16.9), BETON)
	for x in [2.4, 5.6]:
		block(Vector3(x, -2, -16), Vector3(0.18, 3, 13.5), BETON)
		block(Vector3(x + (0.25 if x < 4 else -0.25), -1.03, -16), Vector3(0.16, 0.14, 13.5), ROT, false)
	for x in [-6.5, 14.5]: block(Vector3(x, -2, -31), Vector3(0.2, 3, 16.9), BETON)
	for x in [-2.05, 10.05]: block(Vector3(x, -2, -22.6), Vector3(9, 3, 0.2), BETON)
	block(Vector3(4, -2, -39.4), Vector3(21, 3, 0.2), BETON)
	for z in [-12, -20, -27, -35]: licht(Vector3(4, -1.12, z), Color("abd8ed"))
	for x in [-3.6, 11.6]:
		licht(Vector3(x, -1.14, -32), Color("ffc589") if x < 0 else Color("acd8ff"))
	for y in [-2.46, -2.05]:
		block(Vector3(4, y, -39.27), Vector3(20.8, 0.18, 0.025), GELB, false)
	block(Vector3(5, -1.92, -39.21), Vector3(4.5, 1.3, 0.055), Color("1f415b"), false)
	schrift("P2     /     TERMINAL    ↑", Vector3(5, -1.88, -39.16))
	for x in [-1, 9]:
		block(Vector3(x, -0.91, -31), Vector3(0.63, 0.61, 16.65), BETON, false)
	for x in [2.4, 2.67, 6.2]:
		block(Vector3(x, -0.94, -31), Vector3(0.13, 0.16, 16.6), ROT, false)
	for x in range(-5, 14, 2):
		block(Vector3(x, -3.437, -29), Vector3(1.05, 0.009, 0.105), Color("dedfbf"), false)
	for x in [-4, -1, 2, 8, 11]:
		block(Vector3(x - 1.4, -3.44, -35), Vector3(0.08, 0.012, 7), GELB, false)
		var auto := preload("res://modelle/d_auto.glb").instantiate()
		auto.position = Vector3(x, -3.45, -35)
		auto.rotation.y = 0.08 if x == 2 else PI if x == 8 else 0.0
		add_child(auto)
		var box := StaticBody3D.new()
		box.position = auto.position + Vector3.UP * 0.68
		var form := CollisionShape3D.new()
		var q := BoxShape3D.new()
		q.size = Vector3(1.8, 1.36, 4)
		form.shape = q
		box.add_child(form)
		add_child(box)
	for x in [-1, 9]:
		block(Vector3(x, -2, -28), Vector3(0.56, 3, 0.56), BETON)
		block(Vector3(x, -1.95, -28), Vector3(0.58, 0.4, 0.58), GELB, false)
		schrift("P2", Vector3(x, -1.9, -27.69))
	deko("d_fass_blau", Vector3(-5.65, -3.45, -31.4))
	deko("d_reifen", Vector3(12.4, -3.45, -31.2))
	deko("d_reifen", Vector3(12.47, -3.24, -31.14))
	deko("d_werkzeugschrank", Vector3(12.6, -3.45, -32))
	depot("Pannendienst", "p2", Vector3(11, -3.44, -32))
	depot("Wartung", "technikfach", Vector3(3.15, -3.44, -18))
	depot("Wertsachentresor", "tresor", Vector3(-4, -3.44, -32), &"karte")
	# Feuerwache am östlichen Vorfeld
	get_parent().get_node("Vorfeld/FrachtcontainerB").position = Vector3(45.2, -0.1, -24)
	get_parent().get_node("Vorfeld/FrachtcontainerB").rotation.y = 0.1
	block(Vector3(36, 4.2, -22), Vector3(11, 0.25, 9), ROT)
	block(Vector3(36, 2, -26.4), Vector3(11, 4.2, 0.22), BETON)
	for x in [30.6, 41.4]: block(Vector3(x, 2, -22), Vector3(0.22, 4.2, 9), BETON)
	for x in [31.3, 36, 40.7]:
		block(Vector3(x, 2, -17.65), Vector3(1.31, 4, 0.3), ROT)
		block(Vector3(x, 1, -17.45), Vector3(1.31, 0.18, 0.14), Color.WHITE, false)
	block(Vector3(36, 3.78, -17.58), Vector3(10, 0.65, 0.28), ROT)
	schrift("F L U G H A F E N F E U E R W E H R   02", Vector3(36, 3.8, -17.4))
	licht(Vector3(36, 3.6, -22), Color("ffba7d"))
	for x in [32, 34, 36]:
		var loescher := preload("res://modelle/feuerloescher.glb").instantiate()
		loescher.position = Vector3(x, 0, -25.6)
		add_child(loescher)
	for x in [32, 34, 36]:
		deko("d_werkzeugschrank", Vector3(x, 0, -24.9))
		block(Vector3(x, 1.65, -26.23), Vector3(1.6, 1.1, 0.1), ROT, false)
	for z in [-24.8, -23.8, -22.8]:
		deko("d_fass_blau", Vector3(31.25, 0, z))
	for x in [32.15, 35, 37, 39.9]:
		block(Vector3(x, 0.013, -21.2), Vector3(0.09, 0.012, 7.2), GELB, false)
	licht(Vector3(32, 2.8, -23), Color("f49e62"))
	deko("d_wagen", Vector3(38.1, 0, -24.5))
	depot("Rüstzeug", "wehr", Vector3(39, 0, -24))
	depot("Bordapotheke", "apotheke", Vector3(29, 0, 16))
	block(Vector3(29, 2.25, 16), Vector3(0.85, 0.23, 0.15), Color("298668"), false)
	block(Vector3(29, 2.25, 16), Vector3(0.23, 0.85, 0.16), Color("298668"), false)
	depot("Polizei · Waffenkammer", "polizei", Vector3(17, 0, 30), &"bolzenschneider")
	depot("VIP · Handgepäck", "vip", Vector3(15, 3.65, 30))
	depot("Wrack · Flugschreiber", "wrack", Vector3(-9, 0, -36), &"brechstange")
	rumpf()
	for i in 4:
		var teil := preload("res://modelle/gepaeckwagen.glb").instantiate()
		teil.position = Vector3(-8 - i * 1.6, 0.18, -38 - i * 0.85)
		teil.rotation = Vector3(0, i * 0.87, 1.32 if i % 2 else 0.15)
		add_child(teil)

func deko(art: String, ort: Vector3) -> void:
	var ding: Node3D = load("res://modelle/" + art + ".glb").instantiate()
	add_child(ding)
	var unten := INF
	for m: MeshInstance3D in ding.find_children("*", "MeshInstance3D", true, false):
		unten = minf(unten, (m.global_transform * m.get_aabb()).position.y)
		m.visibility_range_end = 26
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if is_finite(unten): ding.position = ort - Vector3.UP * unten

# Aufgerissene Sektion eines kleinen Zubringerflugzeugs mit abgebrochener Außenhaut.
func rumpf() -> void:
	var teil := MeshInstance3D.new()
	var flaeche := SurfaceTool.new()
	flaeche.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 19:
		var ecken := []
		for j in [i, i + 1]:
			var winkel: float = -0.58 + j * 0.254
			var radius := Vector3(0, sin(winkel), cos(winkel)) * 1.34
			ecken.append(radius + Vector3.LEFT * (3.4 + 0.35 * sin(j * 15)))
			ecken.append(radius + Vector3.RIGHT * (3.25 + 0.22 * cos(j * 9)))
		for n in [0, 1, 2, 2, 1, 3]:
			flaeche.set_color(Color("914231") if i in [3, 4] else Color("afb9c2"))
			flaeche.add_vertex(ecken[n])
	flaeche.generate_normals()
	teil.mesh = flaeche.commit()
	var lack := StandardMaterial3D.new()
	lack.cull_mode = BaseMaterial3D.CULL_DISABLED
	lack.vertex_color_use_as_albedo = true
	lack.metallic = 0.42
	lack.roughness = 0.68
	teil.material_override = lack
	teil.position = Vector3(-10, 0.9, -40.5)
	teil.rotation.z = -0.12
	add_child(teil)
	for i in 5:
		var m := MeshInstance3D.new()
		var fenster := SphereMesh.new()
		fenster.radius = 0.19
		fenster.height = 0.50
		fenster.radial_segments = 12
		fenster.rings = 6
		fenster.material = preload("res://materialien/metall.tres")
		m.mesh = fenster
		m.position = Vector3(i - 2, 0.28, 1.28)
		m.scale.z = 0.52
		teil.add_child(m)
	block(Vector3(-10, 0.72, -40.5), Vector3(6, 1.12, 1.55), BETON)
	deko("flugsitz", Vector3(-14.65, 0, -39.35))
	deko("d_reifen", Vector3(-6, 0, -37.5))
