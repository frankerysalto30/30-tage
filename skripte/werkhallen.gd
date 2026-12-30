extends Node3D
## Orientierung im Frachtbereich und Wartungsstand der Fluchtmaschine.
const GELB := Color("ffc06a")
const HELL := Color("dfebea")
const GRUEN := Color("77d9b8")
const DUNKEL := Color("12212a")
const FLECK := preload("res://texturen/rauschen.png")
var innen
var bau
var maschine: Flugzeug
var welt: Welt
var tafel: Node3D
var felder: Dictionary = {}
var reichweite: Label3D
var fenster: Label3D
var reihen: Array[Label3D] = []
var schatten: Node3D
var takt := 0.0

func _ready() -> void:
	innen = get_parent()
	bau = innen.get_parent()
	var raum: Node = bau.get_parent()
	welt = raum.get_node("Welt")
	var hangar := raum.get_node("Hangar")
	var fracht := raum.get_node("Frachthalle")
	maschine = hangar.get_node("Fluchtflugzeug")
	_boden(hangar,true)
	_boden(fracht,false)
	_hangar(hangar)
	_lackierung()
	_regale(fracht)
	_wartung()

func _boden(raum: Node, ist_hangar: bool) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://materialien/hallenboden.gdshader")
	mat.set_shader_parameter("beton",preload("res://texturen/beton_farbe.jpg"))
	mat.set_shader_parameter("relief",preload("res://texturen/beton_normal.jpg"))
	mat.set_shader_parameter("flecken",FLECK)
	mat.set_shader_parameter("hangar",ist_hangar)
	for m in raum.get_children():
		if m is MeshInstance3D and str(m.name).begins_with("Boden"):
			m.material_override = mat

func _blech(tor: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://materialien/werft.gdshader")
	mat.set_shader_parameter("lack",preload("res://texturen/lack_farbe.jpg"))
	mat.set_shader_parameter("schmutz",FLECK)
	mat.set_shader_parameter("tor",tor)
	return mat

func _hangar(hangar: Node) -> void:
	var wand := _blech(false)
	var tor := _blech(true)
	for m in hangar.get_children():
		if not m is MeshInstance3D: continue
		if str(m.name).begins_with("Wand"): m.material_override = wand
		if str(m.name).begins_with("Schiebetor"): m.material_override = tor
	# Statische Torzarge oberhalb der beweglichen Torflügel.
	innen._profil(self,Vector3(-51.62,6.42,-31),Vector3(0.39,0.41,20.62),DUNKEL)
	var nummer: Label3D = bau.schrift(self,"H 2",Vector3(-51.7,7.53,-31),1.46,HELL)
	nummer.rotation.y = PI/2
	for z in [-38.4,-33.5,-28.5,-23.6]:
		innen._profil(self,Vector3(-51.4,6.37,z),Vector3(0.07,0.12,3.8),GELB,2.1)
		innen._licht(Vector3(-50.48,5.5,z),Color("ffc182"),2.6,5.6)
	for z in [-40.95,-21.05]:
		innen._profil(self,Vector3(-51.52,3.12,z),Vector3(0.42,6.23,0.23),DUNKEL)
		for y in [0.55,1.22,1.89]:
			innen._profil(self,Vector3(-51.28,y,z),Vector3(0.07,0.29,0.24),GELB)
	for z in [-34.3,-27.6]:
		for x in [-44.5,-34.0]:
			innen._profil(self,Vector3(x,8.28,z),Vector3(5.3,0.15,0.32),DUNKEL)
			innen._profil(self,Vector3(x,8.18,z),Vector3(5.08,0.058,0.25),HELL,2.85)
			innen._licht(Vector3(x,6.8,z),Color("d4eaff"),3.65,8.6)
	schatten = Node3D.new()
	schatten.name = "Standflaeche"
	maschine.add_child(schatten)
	_schatten(Vector2(4.25,13.7),0,-0.43)
	_schatten(Vector2(18.9,4.6),0,0.27)
	for x in [-1.47,1.47]: _schatten(Vector2(1.48,1.82),x,0.24)
	_schatten(Vector2(1.08,1.32),0,4.12)

func _lackierung() -> void:
	# Propeller sind eigene, bewegliche Meshes mit drei Teilflächen.
	for m: MeshInstance3D in maschine.get_node("Modell").find_children("*","MeshInstance3D",true,false):
		if m.mesh.get_surface_count() != 7: continue
		for i in [0,1]:
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://materialien/rettungslack.gdshader")
			mat.set_shader_parameter("patina",FLECK)
			mat.set_shader_parameter("leitwerk",i == 1)
			m.set_surface_override_material(i,mat)

func _schatten(mass: Vector2, x: float, z: float) -> void:
	var m: MeshInstance3D = bau.stand(schatten,mass)
	m.position = Vector3(x,0.011,z)
	m.visibility_range_end = 48

func _regale(fracht: Node) -> void:
	for m in fracht.get_children():
		var art := str(m.name).rstrip("0123456789")
		if art == "Palette": bau.stand(m,Vector2(1.96,1.62))
		if art == "Gabelstapler": bau.stand(m,Vector2(2.4,4.1))
		if art != "Schwerlastregal": continue
		var index := maxi(1,str(m.name).to_int())-1
		var nr := index / 4
		var code := ["A","B","C"][nr] as String
		var farbe: Color = [Color("237475"),Color("be6129"),Color("36568c")][nr]
		if index % 4 == 0:
			var p: Vector3 = m.position+Vector3(0,3.76,-1.47)
			innen._profil(self,p,Vector3(1.07,0.92,0.08),farbe)
			var schild: Label3D = bau.schrift(self,code,p+Vector3(0,0,-0.05),0.78,HELL)
			schild.rotation.y = PI
			reihen.append(schild)
			innen._profil(self,p+Vector3(0,0.49,-0.07),Vector3(1.06,0.05,0.23),HELL,1.85)
			innen._licht(p+Vector3(0,-0.37,-0.9),Color("ffdbac"),2.15,4.4)
		for seite in [-1,1]:
			var ort := Vector3(0,1.8,seite*0.551)
			innen._profil(m,ort,Vector3(0.68,0.21,0.034),farbe)
			var fach: Label3D = bau.schrift(m,"%s  0%d" % [code,1+index%4],ort+Vector3(0,0,seite*0.026),0.15,HELL)
			fach.rotation.y = PI if seite < 0 else 0.0
			fach.visibility_range_end = 14
	for x in [-39.8,-34.4]:
		for z in [20.55,26.24]:
			innen._profil(self,Vector3(x,5.01,z),Vector3(0.22,0.11,4.74),DUNKEL)
			innen._profil(self,Vector3(x,4.94,z),Vector3(0.17,0.04,4.59),Color("bcf3ff"),2.1)
			for dz in [-1.92,1.92]:
				innen._profil(self,Vector3(x,6.75,z+dz),Vector3(0.024,3.42,0.024),DUNKEL)
			innen._licht(Vector3(x,4.43,z),Color("cbe8ff"),2.02,5.89)

func _zeile(text: String, x: float, y: float, groesse: float, farbe: Color) -> Label3D:
	var l: Label3D = bau.schrift(tafel,text,Vector3(x,y,0.078),groesse,farbe)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.visibility_range_end = 20
	return l

func _wartung() -> void:
	tafel = Node3D.new()
	tafel.name = "Wartung"
	tafel.position = Vector3(-26.24,2.31,-36.6)
	tafel.rotation.y = -PI/2
	add_child(tafel)
	innen._profil(tafel,Vector3.ZERO,Vector3(3.43,1.99,0.14),DUNKEL)
	innen._profil(tafel,Vector3(-1.64,0,0.076),Vector3(0.046,1.91,0.008),GELB)
	_zeile("H2    /    FLUGVORBEREITUNG",-1.48,0.768,0.158,HELL)
	for y in [0.595,-0.39]:
		innen._profil(tafel,Vector3(0.032,y,0.075),Vector3(3.05,0.012,0.006),Color("678084"))
	var h := 0.43
	for teil in Flugzeug.TEILE:
		_zeile(Flugzeug.TEILE[teil],-1.47,h,0.138,HELL)
		felder[teil] = _zeile("…",0.31,h,0.128,GELB)
		h -= 0.218
	reichweite = _zeile("",-1.47,-0.565,0.133,HELL)
	fenster = _zeile("",-1.47,-0.798,0.112,GELB)
	innen._profil(tafel,Vector3(0,1.06,0.14),Vector3(3.54,0.12,0.4),DUNKEL)
	innen._profil(tafel,Vector3(0,0.99,0.22),Vector3(3.33,0.028,0.14),GELB,2.5)
	innen._licht(Vector3(-27.46,2.81,-36.6),Color("ffca88"),1.9,4.6)

func _process(dt: float) -> void:
	if not is_instance_valid(maschine) or not is_instance_valid(welt): return
	# Auch beim Gast folgt der Schatten der tatsächlichen Abfluganimation.
	schatten.visible = maschine.position.y < 0.02 and absf(maschine.rotation.x) < 0.001
	if not schatten.visible: return
	takt -= dt
	if takt > 0: return
	takt = 0.45
	var kamera := get_viewport().get_camera_3d()
	if kamera and kamera.global_position.distance_squared_to(tafel.global_position) > 24.0*24.0: return
	_aktualisieren()

func _aktualisieren() -> void:
	for teil in felder:
		var drin: bool = teil in maschine.drin
		felder[teil].text = "EINGEBAUT" if drin else "FEHLT"
		felder[teil].modulate = GRUEN if drin else GELB
	var km := maschine.reichweite()
	reichweite.text = "KANISTER  %d     /     %d VON %d KM" % [maschine.kanister,km,Flugzeug.ZIEL]
	reichweite.modulate = GRUEN if km >= Flugzeug.ZIEL else GELB
	fenster.text = "STURMAUGE    TAG %d    /    %02d–%02d UHR" % [welt.fenster_tag(),Welt.AUGE[0],Welt.AUGE[1]]
	fenster.modulate = GRUEN if welt.auge() else HELL
