extends Node3D
## Statische Ausstattung. Alle Positionen beziehen sich auf die bestehenden Möbel.
const KUPFER := Color("ce894b")
const EIS := Color("7eddd8")
const DUNKEL := Color("12242d")
const FASER := preload("res://texturen/rauschen.png")
var haus: Node3D
var bau
var tafeln: Array[Label3D] = []
var pendel: Array[MeshInstance3D] = []

func _ready() -> void:
	bau = get_parent()
	haus = bau.get_parent()
	_moebel()
	_abflug()
	_gates()
	_salon()
	_bistro()
	var hallen := preload("res://skripte/werkhallen.gd").new()
	hallen.name = "Werkhallen"
	add_child(hallen)

func _holz(farbe: Color, h := 1.0, b := 0.079, mitte := false) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://materialien/lamellen.gdshader")
	mat.set_shader_parameter("holz",preload("res://texturen/holz_farbe.jpg"))
	mat.set_shader_parameter("fleck",FASER)
	mat.set_shader_parameter("ton",farbe)
	mat.set_shader_parameter("hoehe",h)
	mat.set_shader_parameter("ursprung",0.5 if mitte else 0.0)
	mat.set_shader_parameter("breite",b)
	return mat

func _stoff(farbe: Color) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://materialien/sitzstoff.gdshader")
	mat.set_shader_parameter("stoff",preload("res://texturen/leder_farbe.jpg"))
	mat.set_shader_parameter("muster",FASER)
	mat.set_shader_parameter("farbe",farbe)
	return mat

func _bezug(objekt: Node3D, index: int, mat: Material) -> void:
	for m in objekt.get_children():
		# Nur die importierten Modellflächen. stand() ergänzt eine PlaneMesh.
		if not m is MeshInstance3D or not m.mesh is ArrayMesh: continue
		if m.mesh.get_surface_count() > index:
			m.set_surface_override_material(index,mat)

func _moebel() -> void:
	var blau := _stoff(Color("1c3e51"))
	var gruen := _stoff(Color("1a4549"))
	var holz := _holz(Color("ac734c"))
	var theke := _holz(Color("376376"))
	var saeule := _holz(Color("496777"),5.2,0.11)
	var bar := _holz(Color("954832"))
	var masse := {"Checkin":Vector2(2.84,1.94),"Sitzreihe":Vector2(3.05,1.45),
		"Gateschalter":Vector2(4.32,1.63),"Bar":Vector2(4.32,1.68),"Kasse":Vector2(2.72,1.46),
		"DSofa":Vector2(2.56,1.51),"DHocker":Vector2(0.83,0.82),"Stuhl":Vector2(0.75,0.78),
		"Bistrotisch":Vector2(1.18,1.18),"Saeule":Vector2(1.53,1.53)}
	for raum in ["Moebel","Gates","Abflughalle","Ladenzeile","Lounge"]:
		for m in haus.get_node(raum).get_children():
			var art := str(m.name).rstrip("0123456789")
			if not masse.has(art): continue
			if raum != "Moebel":
				var schatten: MeshInstance3D = bau.stand(m,masse[art])
				if art == "Sitzreihe": schatten.position.z = -0.26
				if art == "Checkin": schatten.position.x = 0.28
			match art:
				"Sitzreihe": _bezug(m,0,gruen if raum == "Gates" else blau)
				"Bar": _bezug(m,1,bar)
				"Gateschalter": _bezug(m,1,theke)
				"Checkin","Kasse": _bezug(m,0,holz)
				"Saeule": _bezug(m,0,saeule)

func _profil(ort: Node3D, p: Vector3, mass: Vector3, farbe: Color, leucht := 0.0) -> MeshInstance3D:
	var teil: MeshInstance3D = bau.platte(ort,p,mass,farbe,leucht)
	teil.visibility_range_end = 34.0
	if leucht > 0: teil.add_to_group("strom_sichtbar")
	return teil

func _licht(p: Vector3, farbe: Color, kraft: float, reichweite: float) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = farbe
	l.light_energy = kraft
	l.set_meta("kraft",kraft)
	l.omni_range = reichweite
	l.light_specular = 0.27
	l.distance_fade_enabled = true
	l.distance_fade_begin = 18
	l.distance_fade_length = 7
	add_child(l)
	l.add_to_group("strom")

func _anzeige(m: Node3D, text: String, p: Vector3, groesse: float, farbe: Color) -> void:
	var l: Label3D = bau.schrift(m,text,p,groesse,farbe)
	l.add_to_group("strom_sichtbar")
	tafeln.append(l)

func _abflug() -> void:
	var orte := ["OSLO","OSLO","BERGEN","TROMSØ","BODØ","TRONDHEIM","ALTA"]
	var decke := _profil(self,Vector3(-4.5,3.54,29.4),Vector3(19.2,0.42,1.78),DUNKEL)
	decke.material_override = _holz(Color("9e6945"),0.42,0.116,true)
	_profil(self,Vector3(-4.5,3.31,28.59),Vector3(19.1,0.041,0.09),Color("ffb962"),2.4)
	for i in 7:
		var schalter := haus.get_node("Abflughalle/Checkin"+("" if i == 0 else str(i+1))) as Node3D
		_profil(schalter,Vector3(-0.88,2.35,-0.052),Vector3(0.45,0.442,0.018),KUPFER)
		bau.schrift(schalter,"%02d" % (i+1),Vector3(-0.88,2.35,-0.036),0.244,Color.WHITE)
		_anzeige(schalter,orte[i],Vector3(0.212,2.425,-0.054),0.16,Color("d8efef"))
		_anzeige(schalter,"ANNULLIERT",Vector3(0.212,2.253,-0.054),0.094,Color("ff9c5e"))
		if i % 2 == 0:
			_licht(schalter.position+Vector3(0,2.05,-1.03),Color("ffd19a"),1.85,3.76)
	for x in [-12.6,-4.5,3.6]:
		_profil(self,Vector3(x,5.38,29.4),Vector3(0.062,3.25,0.062),DUNKEL)

func _gates() -> void:
	var gates := haus.get_node("Gates")
	for i in 2:
		var schild := gates.get_node("Schild" if i == 0 else "Schild3") as MeshInstance3D
		schild.hide()
		var p := schild.position
		_profil(self,p+Vector3(-0.95,0,0.012),Vector3(0.92,0.54,0.015),Color("22626b"))
		bau.schrift(self,["A1–2","A3–4"][i],p+Vector3(-0.95,0,0.03),0.26,Color.WHITE)
		_anzeige(self,"GESPERRT",p+Vector3(0.46,0,0.024),0.211,Color("ffc574"))
		_profil(self,p+Vector3(0,-0.31,-0.06),Vector3(2.84,0.04,0.11),EIS,2.1)
		_licht(p+Vector3(0,-1.5,0.88),EIS,1.45,3.6)

func _teppich(p: Vector3, mass: Vector2) -> void:
	var m := MeshInstance3D.new()
	var flaeche := PlaneMesh.new()
	flaeche.size = mass
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://materialien/laeufer.gdshader")
	mat.set_shader_parameter("fasern",FASER)
	mat.set_shader_parameter("mass",mass)
	flaeche.material = mat
	m.mesh = flaeche
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = p
	add_child(m)

func _lampe(p: Vector3, dach: float, licht := true) -> void:
	var h := dach-p.y
	_profil(self,p+Vector3.UP*h*0.5,Vector3(0.014,h,0.014),DUNKEL)
	var m := MeshInstance3D.new()
	var schirm := CylinderMesh.new()
	schirm.top_radius = 0.093
	schirm.bottom_radius = 0.31
	schirm.height = 0.24
	schirm.radial_segments = 24
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("ac5f34")
	mat.metallic = 0.65
	mat.roughness = 0.36
	schirm.material = mat
	m.mesh = schirm
	m.position = p
	m.visibility_range_end = 26
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	var glas := CylinderMesh.new()
	glas.height = 0.028
	glas.top_radius = 0.292
	glas.bottom_radius = 0.281
	glas.radial_segments = 24
	var diffusor := _profil(self,p-Vector3.UP*0.132,Vector3.ONE,Color("ffbf76"),3.2)
	glas.material = diffusor.mesh.material
	diffusor.mesh = glas
	pendel.append(diffusor)
	if licht: _licht(p-Vector3.UP*0.44,Color("ffbf81"),1.96,3.65)

func _salon() -> void:
	var lounge := haus.get_node("Lounge")
	var parkett := preload("res://materialien/holz.tres").duplicate() as StandardMaterial3D
	parkett.albedo_color = Color("98795e")
	lounge.get_node("Boden").material_override = parkett
	lounge.get_node("Barlicht").position.y = 5.52
	for id in ["Lampenschirm","Lampenschirm2","Kabel","Kabel2"]:
		lounge.get_node(id).remove_from_group("strom_sichtbar")
		lounge.get_node(id).hide()
	_teppich(Vector3(10.6,3.604,27.2),Vector2(3.19,3.72))
	_teppich(Vector3(17.66,3.604,26.67),Vector2(3.14,2.84))
	var wand := _profil(self,Vector3(17.25,5.27,33.23),Vector3(5.3,3.31,0.082),DUNKEL)
	wand.material_override = _holz(Color("874a2e"),3.31,0.106,true)
	_geschirr()
	_profil(self,Vector3(10.98,5.48,33.23),Vector3(4.71,1.42,0.09),DUNKEL)
	var bild := MeshInstance3D.new()
	var druck := QuadMesh.new()
	druck.size = Vector2(4.57,1.28)
	var farbe := ShaderMaterial.new()
	farbe.shader = preload("res://materialien/fjord.gdshader")
	farbe.set_shader_parameter("papier",FASER)
	farbe.set_shader_parameter("strom",0.0)
	druck.material = farbe
	bild.mesh = druck
	bild.position = Vector3(10.98,5.48,33.17)
	bild.rotation.y = PI
	bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bild)
	_licht(Vector3(10.98,6.12,32.15),Color("ffc487"),1.45,3.8)
	for y in [4.93,5.44]:
		_profil(self,Vector3(17.25,y,33.04),Vector3(4.96,0.058,0.335),DUNKEL)
		_profil(self,Vector3(17.25,y-0.04,32.95),Vector3(4.77,0.021,0.034),KUPFER,2.5)
	var marke: Label3D = bau.schrift(self,"N O R D L Y S",Vector3(17.25,6.47,33.16),0.326,Color("ffcc82"))
	marke.rotation.y = PI
	_profil(self,Vector3(17.2,4.49,30.23),Vector3(3.13,0.023,0.028),KUPFER,1.6)
	_licht(Vector3(17.22,5.63,32.44),Color("ffb66b"),2.0,3.18)
	for x in [16.12,17.2,18.28]: _lampe(Vector3(x,5.88,30.63),6.99,false)
	_lampe(Vector3(10.6,5.65,27.2),6.99,false)
	_lampe(Vector3(17.2,5.68,26.6),6.99)

func _bistro() -> void:
	_speisekarte(21.2,"BURGER","NORD    109 kr\n\nFISCH    119 kr\n\nVEGGIE    99 kr")
	_speisekarte(28.96,"KAFFEE","FILTER    29 kr\n\nLATTE    45 kr\n\nKAKAO    39 kr")
	for p in [Vector3(22.4,2.61,23),Vector3(26,2.61,23.4),Vector3(29.2,2.61,22.8),Vector3(28,2.61,18),Vector3(24.4,2.61,16.8)]:
		_lampe(p,4.5)
	for x in [21.2,28.96]:
		var wand := _profil(self,Vector3(x,1.48,25.805),Vector3(1.44,2.94,0.067),DUNKEL)
		wand.material_override = _holz(Color("a15c39"),2.94,0.084,true)
	_profil(self,Vector3(25,3.06,25.79),Vector3(6.26,0.064,0.13),Color("ff9249"),1.85)
	_licht(Vector3(25,3.58,24.64),Color("ffb576"),2.48,4.8)

# Becher und Vorratsdosen auf den Barregalen in einem einzigen Zeichenvorgang.
func _geschirr() -> void:
	var becher := CylinderMesh.new()
	becher.top_radius = 0.058
	becher.bottom_radius = 0.049
	becher.height = 0.123
	becher.radial_segments = 12
	var glasur := StandardMaterial3D.new()
	glasur.vertex_color_use_as_albedo = true
	glasur.roughness = 0.29
	becher.material = glasur
	var sammlung := MultiMesh.new()
	sammlung.transform_format = MultiMesh.TRANSFORM_3D
	sammlung.use_colors = true
	sammlung.mesh = becher
	var farben := [Color("c4d2cc"),Color("184044"),Color("b16839")]
	var stapel := [1,2,2,3,0,0,1,1,0,2,0,0,0,0,0,0,0,1,1,2,2,0,3,2,1]
	var anzahl := 0
	for n in stapel: anzahl += n
	sammlung.instance_count = anzahl*2
	var i := 0
	for ebene in 2:
		for j in stapel.size():
			var spalte: int = j if ebene == 0 else stapel.size()-j-1
			for k in stapel[spalte]:
				var p := Vector3(15.09+j*0.18,5.021+0.51*ebene+k*0.109,32.96)
				sammlung.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
				sammlung.set_instance_color(i,farben[(spalte/3+ebene)%3])
				i += 1
	var regal := MultiMeshInstance3D.new()
	regal.multimesh = sammlung
	regal.visibility_range_end = 17
	regal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(regal)

func _speisekarte(x: float, titel: String, zeilen: String) -> void:
	var tafel := Node3D.new()
	tafel.position = Vector3(x,1.79,25.72)
	tafel.rotation.y = PI
	add_child(tafel)
	_profil(tafel,Vector3.ZERO,Vector3(1.19,1.57,0.10),KUPFER)
	_profil(tafel,Vector3(0,0,0.055),Vector3(1.13,1.51,0.021),DUNKEL)
	bau.schrift(tafel,titel,Vector3(0,0.49,0.075),0.139,Color("ffc980"))
	bau.schrift(tafel,zeilen,Vector3(0,-0.13,0.075),0.088,Color("efe2c7"))
	_profil(tafel,Vector3(0,0.31,0.08),Vector3(0.94,0.013,0.01),KUPFER)
