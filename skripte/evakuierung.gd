extends Node3D
## Die Route von der Behandlungsstelle über den Bus bis zur Bruchstelle.
const BLECH := Color("bdc5bb")
const GUMMI := Color("22292f")
const GLAS := Color("1b3440")
const FARBE := Color("cb742e")
var bau
var spuren

func _ready() -> void:
	bau = get_parent().get_node("Nebenbereiche")
	spuren = get_parent().get_node("Terminalspuren")
	_lazarett()
	_wache()
	_kolonne()
	_bruch()

func _kiste(titel: String, ort: Vector3, art: String) -> void:
	var k := Kiste.new()
	k.name = "Vorrat" + art
	k.titel = titel
	k.tabelle = art
	k.position = ort
	add_child(k)

func _lazarett() -> void:
	var p := Vector3(-16.8,0,31.7)
	bau.block(p + Vector3(0,1.35,-1.85), Vector3(4.7,2.7,0.07),Color("567367"))
	bau.block(p + Vector3(0,2.1,-1.79),Vector3(0.82,0.22,0.04),BLECH,false)
	bau.block(p + Vector3(0,2.1,-1.76),Vector3(0.22,0.82,0.04),BLECH,false)
	for i in [-1,1]:
		spuren._fund("schlafplatz",p + Vector3(i*1.12,0,0), 0.1*i)
		spuren._fund("d_kissen",p + Vector3(i*1.12,0.07,-0.65),0.07*i)
		bau.block(p + Vector3(i*1.66,0.86,-0.78),Vector3(0.035,1.72,0.035),BLECH,false)
		bau.block(p + Vector3(i*1.66,1.51,-0.72),Vector3(0.13,0.24,0.06),Color("c4d2cc"),false)
	_kiste("Notversorgung · Schicht B",p+Vector3(0,0,-0.65),"apotheke")
	spuren._fund("d_eimer",p+Vector3(0.15,0,0.86),0.4)
	bau.licht(p + Vector3(0,2.55,0),Color("bdd9c6"))
	_brief("bett",p + Vector3(0,0.018,0.36))

func _wache() -> void:
	bau.schrift("WACHE  02    /    ZUTRITT GESPERRT",Vector3(13.6,2.55,24.53))
	for i in 3:
		bau.block(Vector3(15.6,0.3+0.38*i,24.77),Vector3(2.4,0.22,0.12),Color("705540"))
	spuren._fund("d_stapelkiste",Vector3(16.55,0,25.3),-0.18)
	_brief("wache",Vector3(15.3,0.018,25.5))

func _kolonne() -> void:
	var p := Vector3(38,0,-51)
	var bus := Node3D.new()
	bus.name = "Linie7"
	bus.position = p
	_busdetails(bus)
	add_child(bus)
	bau.block(p + Vector3(0,1.48,0),Vector3(9.4,2.36,2.55),BLECH)
	bau.block(p + Vector3(0,1.97,0),Vector3(9.43,1.02,2.59),GLAS,false)
	bau.block(p + Vector3(0,1.16,0),Vector3(9.46,0.32,2.62),FARBE,false)
	bau.block(p + Vector3(0,2.68,0),Vector3(9.51,0.17,2.68),Color("d9e3eb"),false)
	bau.block(p + Vector3(0,0.4,0),Vector3(9.54,0.22,2.68),GUMMI,false)
	for seite in [-1,1]:
		for i in 8:
			bau.block(p+Vector3(-4.42+i*1.25,1.98,seite*1.31),Vector3(0.084,1.06,0.045),GUMMI,false)
		for x in [-3.1,2.8]:
			var rad := MeshInstance3D.new()
			var reifen := CylinderMesh.new()
			reifen.top_radius = 0.51
			reifen.bottom_radius = 0.51
			reifen.height = 0.36
			var mat := StandardMaterial3D.new()
			mat.albedo_color = GUMMI
			reifen.material = mat
			rad.mesh = reifen
			rad.rotation.x = PI/2
			rad.position = Vector3(x,0.43,seite*1.21)
			bus.add_child(rad)
			var nabe := MeshInstance3D.new()
			var chrom := reifen.duplicate() as CylinderMesh
			chrom.material = preload("res://materialien/metall_welt.tres")
			chrom.top_radius = 0.25
			chrom.bottom_radius = 0.25
			chrom.height = 0.37
			nabe.mesh = chrom
			rad.add_child(nabe)
		for x in [-4.75,4.75]:
			bau.block(p+Vector3(x,0.83,0.97*seite),Vector3(0.09,0.17,0.35),BLECH if x<0 else Color("8c2224"),false)
	bau.block(p+Vector3(-3.92,1.51,1.34),Vector3(1.02,2.25,0.05),GUMMI,false)
	bau.block(p+Vector3(-3.92,1.51,1.38),Vector3(0.04,2.25,0.04),BLECH,false)
	bau.schrift("07    HÖVIK    /    SONDERFAHRT",p+Vector3(0,0.89,1.29))
	_kiste("Gepäckfach · Linie 7",p+Vector3(0,0,1.91),"trolley")
	_brief("bus",p+Vector3(-3.8,0.018,1.94))
	for i in 3:
		var ort := p + Vector3(-7.3-i*3.1,0,0.6*i)
		spuren._fund("d_auto",ort,0.05*i)
		bau.block(ort+Vector3(0,1.27,0),Vector3(1.53,0.16,1.8),Color("d9e3eb"),false)
		var k := StaticBody3D.new()
		var form := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.78,1.32,3.8)
		form.shape = box
		k.position = ort + Vector3.UP*0.66
		k.add_child(form)
		add_child(k)
		for z in [-2,2]:
			var heap := MeshInstance3D.new()
			var eis := SphereMesh.new()
			eis.material = preload("res://materialien/schnee_draussen.tres")
			heap.mesh = eis
			heap.position = ort+Vector3(0,-0.16,z)
			heap.scale = Vector3(2.6,1.05,2.3)
			add_child(heap)

func _bruch() -> void:
	spuren._fund("flugsitz",Vector3(-12.2,0,-36.3),0.58,1.34)
	spuren._fund("koffer_stoff",Vector3(-13.6,0,-36.1),0.8,1.23)
	spuren._fund("d_weste",Vector3(-13.2,0,-37.4),-0.2)
	_kiste("Bordkiste · Reihe 6",Vector3(-11,0,-35.8),"fracht")
	_brief("reihe",Vector3(-12,0.018,-35.35))

func _brief(kennung: String, p: Vector3) -> void:
	var z := Notiz.new()
	z.name = "Notiz_" + kennung
	z.kennung = kennung
	z.position = p
	add_child(z)

func _beschlag(bus: Node3D, p: Vector3, mass: Vector3, farbe: Color, winkel := 0.0) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = mass
	var mat := StandardMaterial3D.new()
	mat.albedo_color = farbe
	mat.roughness = 0.67
	b.material = mat
	m.mesh = b
	m.position = p
	m.rotation.x = winkel
	m.visibility_range_end = 31
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bus.add_child(m)

func _busdetails(bus: Node3D) -> void:
	var grau := Color("63717a")
	var weiss := Color("dce6ee")
	_beschlag(bus, Vector3(-4.75,2.4,0), Vector3(0.09,0.31,2.54), GUMMI)
	_beschlag(bus, Vector3(-4.75,1.8,0), Vector3(0.07,0.92,0.055), grau)
	_beschlag(bus, Vector3(-4.79,0.81,0), Vector3(0.12,0.38,1.36), GUMMI)
	for i in 3:
		_beschlag(bus, Vector3(-4.86,0.7+i*0.105,0), Vector3(0.03,0.03,1.28), grau)
	var ziel := Label3D.new()
	ziel.font = Bedien.FETT
	ziel.text = "07    HÖVIK"
	ziel.modulate = Color("ffc264")
	ziel.font_size = 52
	ziel.pixel_size = 0.004
	ziel.position = Vector3(-4.81,2.4,0)
	ziel.rotation.y = -PI/2
	ziel.visibility_range_end = 27
	bus.add_child(ziel)
	for s in [-1,1]:
		_beschlag(bus, Vector3(-4.8,0.84,s*0.99), Vector3(0.13,0.26,0.51), grau)
		_beschlag(bus, Vector3(-4.88,0.86,s*0.95), Vector3(0.04,0.14,0.3), weiss)
		_beschlag(bus, Vector3(-4.88,0.86,s*1.17), Vector3(0.04,0.14,0.09), FARBE)
		_beschlag(bus, Vector3(-4.79,1.62,s*0.61), Vector3(0.038,0.039,1.03), GUMMI, 0.29)
		_beschlag(bus, Vector3(-4.6,2.25,s*1.45), Vector3(0.07,0.07,0.46), GUMMI)
		_beschlag(bus, Vector3(-4.6,2.04,s*1.65), Vector3(0.16,0.45,0.15), GUMMI)
		_beschlag(bus, Vector3(-4.6,2.29,s*1.65), Vector3(0.18,0.07,0.19), weiss)
		_beschlag(bus, Vector3(-3.92+s*0.25,1.79,1.375), Vector3(0.4,0.94,0.035), Color("314350"))
		for x in [-3.1,2.8]:
			var huegel := MeshInstance3D.new()
			var schnee := SphereMesh.new()
			schnee.radial_segments = 12
			schnee.rings = 5
			schnee.material = preload("res://materialien/schnee_draussen.tres")
			huegel.mesh = schnee
			huegel.position = Vector3(x+0.32,0,s*1.24)
			huegel.scale = Vector3(2.1,0.54,0.82)
			bus.add_child(huegel)
