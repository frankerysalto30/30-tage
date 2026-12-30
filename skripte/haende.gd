class_name Haende
extends Gestalt
## Die eigenen Arme mit der Waffe, wie man sie aus den Augen der Figur sieht. Haengt an der Kamera.

const AUGE := Vector3(0, 1.665, 0.09)   # Augen im Skelettraum
var laden := -1.0           # 0..1 waehrend des Nachladens
var gehen := 0.0            # 0 steht, 1 rennt
var rennt := false
var eng := 0.0              # Wand direkt vor der Nase: Waffe zurueckziehen
var hilft := false
var _senken := 0.0
var _hoch := 0.0
var _renn := 0.0
var _traeg := Vector2.ZERO
var _alt := Vector2.ZERO

func _ready() -> void:
	modell = "arme"; super()
	(_sk.get_parent() as Node3D).position = -(Basis(Vector3.UP, PI) * AUGE)
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 2.0
	for b: String in ["becken", "bauch", "brust", "schulter.L", "schulter.R"]: _g[b] = _ruhe[_k[b]]
	# Schultern etwas tiefer als in echt, sonst verdecken die Aermel beim Zielen das Bild
	for b: String in _g: _g[b].origin += Vector3(0, -0.13, -0.05)
	_stoff()
	_buendchen()
	_fuell = OmniLight3D.new(); _fuell.light_cull_mask = 2; _fuell.omni_range = 2.0; _fuell.light_color = Color(0.75, 0.85, 1.0); _fuell.position = Vector3(-0.35, 0.45, 0.25); add_child(_fuell); _eigene(self)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func waffe(art: StringName) -> void:
	if art == _waffe_art: return
	if art == &"":
		greifen(_sk, _k, _ruhe, "R", 1.0)
	else:
		_umfassen(0.017 if Waffen.ist_schuss(art) else 0.012, false, "R", Waffen.ist_schuss(art))
	_stuetzgriff(art)
	super(art); _hoch = 0.0; laden = -1.0
	if _waffe: _eigene(_waffe); _anbauen(get_parent().owner.aufsaetze.get(art, []) if get_parent().owner is Spieler else [])

## Schalldaempfer, Magazin und Visier sichtbar an der Waffe
var _dran: Array = []
func aufsaetze(art: StringName, l: Array) -> void: if art == _waffe_art and _waffe: _anbauen(l)
func _anbauen(l: Array) -> void:
	for k in _waffe.get_children(): if k.has_meta("dran"): _waffe.remove_child(k); k.queue_free()
	_dran = l; var d: Dictionary = Waffen.ARTEN[_waffe_art]
	for x: StringName in l:
		var k: Node3D = (load("res://modelle/beute_%s.glb" % x) as PackedScene).instantiate(); k.set_meta("dran", true); _waffe.add_child(k)
		match x:
			&"schalldaempfer": k.position = d.muendung
			&"leuchtpunkt": k.position = Vector3(0, d.visier - 0.012, d.get("schiene", -0.04))
			&"grossmagazin": k.position = d.get("schacht", Vector3(0, -0.13, 0.0))
	_eigene(_waffe)
func visier() -> float: return Waffen.ARTEN[_waffe_art].get("visier", 0.09) + (0.020 if &"leuchtpunkt" in _dran else 0.0)
## Arme und Waffe liegen zusaetzlich auf Ebene 2 und bekommen dort ein wenig Aufhelllicht
var _fuell: OmniLight3D
func _eigene(k: Node) -> void:
	for m: MeshInstance3D in k.find_children("*", "MeshInstance3D", true, false): m.layers = 3; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func hell(h: float) -> void: _fuell.light_energy = 0.07 + 0.58 * h

func umsehen(blick: Vector2, dt: float) -> void:
	var d := blick - _alt; _alt = blick; _traeg = _traeg.lerp((d / maxf(dt, 0.001) * 0.012).limit_length(0.06), 1 - exp(-12 * dt))

var last := 0.0
var hinkt := false
var pflege := false
var aktion := 0.0
var wechsel: MeshInstance3D

var pruefen := 0.0
var kaelte := 0.0
var griffzeit := 0.0
var klinke := false
var anteil := 0.0

func anfassen(tuer: bool) -> void:
	if laden >= 0 or _schlag >= 0 or zielen: return
	klinke = tuer
	griffzeit = 1.0

func _stuetzgriff(art: StringName) -> void:
	var halt: String = Waffen.ARTEN.get(art, {}).get("halt", "")
	if halt == "gewehr": _umfassen(0.025, false, "L", false, true)
	elif halt == "pistole": _umfassen(0.029, false, "L", true, true)
	else: greifen(_sk, _k, _ruhe, "L", 1.0)

func _process(dt: float) -> void:
	pruefen = maxf(0, pruefen - dt / 1.65)
	griffzeit = maxf(0, griffzeit - dt / (0.54 if klinke else 0.41))
	var ziel := 1.0 if verband > 0 else sin(PI * griffzeit)
	if laden >= 0 or _schlag >= 0 or zielen: ziel = 0
	anteil = move_toward(anteil, ziel, 10 * dt)
	aktion = maxf(0, aktion - dt)
	if wechsel: wechsel.visible = false
	_senken = move_toward(_senken, 1.0 if hilft else 0.0, dt * 5.0)
	_ziel = move_toward(_ziel, 1.0 if zielen else 0.0, dt * 6.5); _hoch = move_toward(_hoch, 1.0, dt * 3.2); _renn = move_toward(_renn, 1.0 if rennt and _schlag < 0 and laden < 0 else 0.0, dt * 5)
	if _schlag >= 0: _schlag += dt / _schlagdauer; if _schlag >= 1: _schlag = -1
	_rueck = move_toward(_rueck, 0, dt * 9); _phase += dt * lerpf(0, 9.5, gehen); _zeichne()

## Etwas anderes als eine Waffe in der rechten Hand: Dose, Verband, Lampe
var _ding: Node3D
var _ding_mitte := Vector3.ZERO
var _ausrichtung := Basis.IDENTITY
var _auflage := Vector3.ZERO
var _lampe := false
var _flach := false
# Abstände vom Modellursprung bis zur Mitte des tatsächlichen Griffs.
const GRIFFE := {
	&"pistole": Vector3(-0.002,-0.019,-0.021),
	&"taser": Vector3(-0.002,-0.019,0),
	&"jagdgewehr": Vector3(-0.002,-0.009,-0.036),
	&"schrotflinte": Vector3(-0.002,-0.032,-0.045),
	&"sturmgewehr": Vector3(-0.002,-0.028,-0.028),
	&"armbrust": Vector3(-0.002,-0.024,-0.039),
	&"mp": Vector3(-0.002,-0.021,-0.016)
}
var _schwer := false
var _lastmass := Vector3.ZERO

func _stoff() -> void:
	for m: MeshInstance3D in _sk.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var alt := m.mesh.surface_get_material(i) as StandardMaterial3D
			if not alt: continue
			var leder := alt.resource_path.ends_with("handschuh.tres")
			var stoff := alt.duplicate() as StandardMaterial3D
			stoff.albedo_color = Color("503e32") if leder else Color("344444")
			stoff.normal_scale = 0.72 if leder else 0.42
			stoff.roughness_texture = null
			stoff.roughness = 0.61 if leder else 0.78
			stoff.metallic_specular = 0.4
			m.set_surface_override_material(i, stoff)

# Glieder im lokalen Handrahmen ausrichten. Die Längen kommen aus dem Skelett.
# X zeigt zur Handfläche, Y zum Zeigefinger und Z vom Gelenk zu den Knöcheln.
func _umfassen(radius: float, flach: bool, seite := "R", abzug := false, stuetze := false) -> void:
	var hand := _ruhe[_k["hand." + seite]]
	var z := (_ruhe[_k["finger31." + seite]].origin - hand.origin).normalized()
	var y := (_ruhe[_k["finger21." + seite]].origin - _ruhe[_k["finger51." + seite]].origin).slide(z).normalized()
	var rahmen := Basis(y.cross(z) * (1 if seite == "R" else -1), y, z)
	var gross := smoothstep(0.012, 0.041, radius)
	for n in range(1,6):
		var eltern := hand.basis.orthonormalized()
		for j in 3:
			var id: int = _k["finger%d%d.%s" % [n,j+1,seite]]
			var r := _ruhe[id].basis.orthonormalized()
			var lang := (_ruhe[_k["finger%d%d.%s" % [n,j+2,seite]]].origin - _ruhe[id].origin).normalized() if j < 2 else r.y
			var richtung: Vector3
			if n == 1:
				var weit := [Vector3(0.84,0.33,-0.25), Vector3(1,0.05,-0.085), Vector3(1,0.04,0.34)]
				var eng_ := [Vector3(0.68,0.36,0.62),Vector3(0.76,-0.2,0.57),Vector3(0.25,-0.72,0.52)]
				richtung = eng_[j].lerp(weit[j], gross)
				if abzug: richtung = [Vector3(0.78,-0.03,0.65),Vector3(0.46,-0.10,0.86),Vector3(0,-0.14,1)][j]
				if stuetze:
					if abzug: richtung = [Vector3(0.36,0.23,0.94),Vector3(-0.2,0.0,1),Vector3(-0.23,-0.05,1)][j]
					else: richtung = [Vector3(0.72,0.0,0.68),Vector3(0.79,0.1,0.48),Vector3(0,0.8,0.58)][j]
				if flach: richtung = [Vector3(0.92,0.32,-0.10),Vector3(1,0.16,0),Vector3(1,0.08,0.18)][j]
			else:
				var grad := lerpf([66,111,170][j], [48,83,115][j], gross)
				if n == 5: grad -= [14,4,0][j]
				if flach: grad = [111,103,91][j] if n < 5 else [95,92,89][j]
				if abzug and not stuetze:
					grad = [0, 0, 8][j] if n == 2 else [93, 136, 186][j]
					if n == 5: grad -= [22,6,0][j]
				elif stuetze and abzug: grad += 14
				if n == 5 and not flach: grad -= 8
				var a := deg_to_rad(grad)
				richtung = Vector3(sin(a), (3.3-n)*0.065, cos(a))
			var ziel := Basis(_bogen(lang,(rahmen * richtung).normalized())) * r
			_sk.set_bone_pose_rotation(id,(eltern.inverse() * ziel).get_rotation_quaternion())
			eltern = ziel

# Erst die Last absetzen, dann die linke Hand ausstrecken.
func _frei() -> float:
	return smoothstep(0.47 if _schwer else 0.0, 1.0, anteil)

var _flasche := false
var _hals := 0.0
var _verschluss: MeshInstance3D
var _deckel: MeshInstance3D
var _unsichtbar: StandardMaterial3D

func _flasche_vorbereiten(whisky: bool) -> void:
	# Wasser und Whisky haben den Schraubverschluss als zweite Teilfläche.
	for m: MeshInstance3D in _ding.find_children("*","MeshInstance3D",true,false):
		if m.mesh.get_surface_count() != 3: continue
		for i in [0,2]:
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://materialien/trinkflasche.gdshader")
			mat.set_shader_parameter("whisky",whisky)
			mat.set_shader_parameter("papier",i == 2)
			m.set_surface_override_material(i,mat)
		_verschluss = m
		_deckel = MeshInstance3D.new()
		var teil := ArrayMesh.new()
		teil.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,m.mesh.surface_get_arrays(1))
		_deckel.mesh = teil
		_deckel.material_override = m.get_active_material(1)
		_deckel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_deckel.layers = m.layers
		_deckel.visible = false
		m.add_child(_deckel)
		_hals = teil.get_aabb().get_center().y * _ding.scale.y - _ding_mitte.y
		if not _unsichtbar:
			_unsichtbar = StandardMaterial3D.new()
			_unsichtbar.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			_unsichtbar.albedo_color = Color.TRANSPARENT
		return

func _oeffnen(fort: float) -> void:
	if not _deckel: return
	var hub := smoothstep(0.18,0.27,fort)
	var weg := smoothstep(0.25,0.47,fort)
	var offen := fort > 0.15 and aktion > 0
	if offen != (_verschluss.get_surface_override_material(1) == _unsichtbar):
		_verschluss.set_surface_override_material(1,_unsichtbar if offen else null)
	_deckel.visible = offen and weg < 1.0
	if not _deckel.visible: return
	_deckel.rotation.y = -2.7 * hub
	_deckel.position = Vector3(0.28 * weg, 0.04 * hub - 0.42 * weg, 0.0) / _ding.scale.y

func ding(art: StringName) -> void:
	aktion = 0.0
	_flasche = art in [&"wasser",&"whisky"]
	_verschluss = null
	_deckel = null
	if _ding: _ding.queue_free(); _ding = null
	if _schwer: _stuetzgriff(_waffe_art)
	_schwer = art in [&"batterie", &"kanister", &"enteiser"]
	if art == &"":
		if _waffe_art == &"": greifen(_sk, _k, _ruhe, "R", 1.0)
		return
	_ding = Beute.modell(art); _sk.add_child(_ding); _eigene(_ding); _hoch = 0.0
	var b := AABB(); var erst := true
	for m: MeshInstance3D in _ding.find_children("*", "MeshInstance3D", true, false):
		var q := (_ding.global_transform.affine_inverse() * m.global_transform) * m.get_aabb()
		b = q if erst else b.merge(q)
		erst = false
	# Lange Seite aufrecht, bei flachen Etuis die breite Fläche zum Spieler.
	_lampe = art == &"lampe"
	_ausrichtung = Basis.IDENTITY
	if _schwer:
		if b.size.z > b.size.x: _ausrichtung = Basis(Vector3.UP, PI/2)
	elif not _lampe:
		if b.size.max_axis_index() == Vector3.AXIS_X: _ausrichtung = Basis(Vector3.BACK, PI / 2)
		elif b.size.max_axis_index() == Vector3.AXIS_Z: _ausrichtung = Basis(Vector3.RIGHT, -PI / 2)
	var mass := (_ausrichtung * b.size).abs()
	if not _lampe and mass.z > mass.x * 1.25:
		_ausrichtung = Basis(Vector3.UP, PI / 2) * _ausrichtung
		mass = (_ausrichtung * b.size).abs()
	_flach = not _lampe and mass.z < mass.x * 0.59
	var breite := 0.106 if _flach else 0.078
	var faktor := minf(1.0, minf(0.235 / maxf(mass.y, 0.01), breite / maxf(mass.x, 0.01)))
	if _lampe: faktor = 0.79
	if _schwer: faktor = minf(1, minf(0.26 / mass.x, 0.223 / mass.y))
	mass *= faktor
	_ding.scale = Vector3.ONE * faktor
	_ding_mitte = b.get_center() * faktor
	if _flasche: _flasche_vorbereiten(art == &"whisky")
	if _schwer:
		_lastmass = mass
		for seite in ["L","R"]: _umfassen(0.04, true, seite)
		return
	var radius := mass.x * 0.5
	_auflage = Vector3(radius - 0.013, mass.y * 0.10, 0.0)
	if _flach:
		_auflage = Vector3(0.026, mass.y * 0.12, -0.012)
	if _lampe:
		_ausrichtung = Basis(Vector3.UP, PI)
		radius = 0.032
		_auflage = Vector3(0.0,0.026,0.02)
	_umfassen(radius, _flach)

func _tragen(o: Vector3) -> void:
	var mitte := o + Vector3(0, -0.42 * smoothstep(0,0.48,anteil) -0.187 - 0.039 * _renn, 0.396)
	var basis := Basis(Vector3.RIGHT, -0.09)
	_ding.transform = Transform3D((basis * _ausrichtung).scaled(_ding.scale), mitte - basis * _ausrichtung * _ding_mitte)
	for s in ["R", "L"]:
		var seite := -1.0 if s == "R" else 1.0
		var rand := Vector3(seite * (_lastmass.x * 0.5 - 0.019), -_lastmass.y * 0.5 + 0.014, -0.043)
		_hand(s, mitte + basis * rand, basis * Vector3(-seite,0,0), basis.z, Vector3(seite,-1,-0.4))

func _halten(o: Vector3) -> void:
	var p := o + Vector3(-0.177, -0.157 - 0.065 * _renn, 0.325)
	var winkel := Basis(Vector3.UP, 0.32 if _flach else 0.43) * Basis(Vector3.BACK, -0.14)
	if _flasche:
		var fort := 1.0 - aktion
		_oeffnen(fort)
		var bereit := smoothstep(0,0.14,fort) * (1.0 - smoothstep(0.47,0.72,fort))
		p += Vector3(0.09,-0.066,0.05) * bereit
		var k := smoothstep(0.45,0.71,fort) * (1.0 - smoothstep(0.82,1.0,fort))
		var trink := Basis(Vector3.RIGHT,-1.76) * Basis(Vector3.UP,0.18)
		# Der Hals trifft den Mund, ohne die Kamera zu durchqueren.
		winkel = winkel.slerp(trink,k)
		p = p.lerp(o + Vector3(-0.01,-0.116,0.055) - trink * (_auflage + Vector3.UP * _hals),k)
	elif aktion > 0:
		var k := sin(PI * aktion)
		if pflege:
			p = p.lerp(o + Vector3(-0.035, -0.20 + 0.035 * sin(aktion * 16), 0.34), k)
		else:
			p = p.lerp(o + Vector3(-0.065, -0.075, 0.19), k)
			winkel = winkel.rotated(Vector3.RIGHT, -0.92 * k)
	var hd := winkel.z
	var achse := winkel.y
	if _lampe:
		winkel = Basis(Vector3.UP, 0.16) * Basis(Vector3.BACK, -0.7)
		hd = winkel.x
		achse = winkel.z
		p += Vector3(0.012,-0.012,0.04)
	_hand("R", p, hd, achse, Vector3(-0.65, -1, -0.25))
	# Bei gestrecktem Arm folgt der Gegenstand dem tatsächlich erreichbaren Handgelenk.
	var mitte: Vector3 = _g["hand.R"].origin + hd * 0.085 - hd.cross(achse) * 0.028
	var basis := winkel * _ausrichtung
	_ding.transform = Transform3D(basis.scaled(_ding.scale), mitte + winkel * _auflage - basis * _ding_mitte)

func _zeichne() -> void:
	var d: Dictionary = Waffen.ARTEN.get(_waffe_art, {}); var halt: String = d.get("halt", "leer"); var t := Time.get_ticks_msec() / 1000.0
	visible = anteil > 0 or halt != "leer" or _schlag >= 0 or _renn > 0.01 or _ding != null
	if not visible: return
	# Durchs Zielfernrohr sieht man die Waffe nicht, das Bild dazu zeichnet hud.gd
	if fernrohr(): visible = false; return
	var z := smoothstep(0, 1, _ziel); var ruhig := 1.0 - z * 0.85
	var schwing := Vector3(sin(_phase) * 0.012, -absf(sin(_phase)) * 0.010, 0) * gehen * ruhig + Vector3(sin(t * 0.9) * 0.0025, sin(t * 1.7) * 0.003, 0) * ruhig
	schwing += Vector3(sin(41*t), sin(33*t), 0) * kaelte * 0.003 * ruhig
	schwing.y -= gehen * ruhig * (last * 0.009 * absf(sin(_phase)) + (maxf(sin(_phase), 0) * 0.025 if hinkt else 0.0))
	var o := AUGE + schwing + Vector3(_traeg.x, _traeg.y, 0) * ruhig + Vector3(0, -0.30 * (1 - smoothstep(0, 1, _hoch)), 0)
	o.y -= 0.42 * smoothstep(0, 1, _senken)
	if halt == "leer":
		if _ding and _schwer:
			_tragen(o)
			_kontakt()
			return
		for s: String in ["L", "R"]:
			var vz := 1.0 if s == "L" else -1.0; var ph := _phase + (0.0 if s == "L" else PI)
			var p := o + Vector3(vz * 0.20, -0.52 + 0.20 * _renn + sin(ph) * 0.05 * _renn, 0.22 + 0.08 * sin(ph) * _renn); var hd := Vector3(-vz * 0.2, 0.2, 1)
			if _schlag >= 0: var k := sin(_schlag * PI) if s == "R" else 0.0; p = p.lerp(o + Vector3(vz * 0.10, -0.12 - (0.06 if s == "L" else 0.0), 0.30 + 0.30 * k), sin(minf(_schlag * 3, 1) * PI / 2) * (1 - smoothstep(0.75, 1, _schlag)))
			if s == "L" and pflege and aktion > 0:
				p = p.lerp(o + Vector3(0.06, -0.22, 0.32), sin(PI * aktion))
			if s == "R" and _ding:
				_halten(o)
				continue
			_hand(s, p, hd.normalized(), Vector3(-vz * 0.8, 0.6, 0).normalized(), Vector3(vz * 0.5, -1, -0.3))
		_kontakt(); return
	var lage: Transform3D
	if halt == "gewehr":
		var hoch := visier()
		lage = Transform3D(Basis(Vector3.UP, 0.095), Vector3(-0.115, -0.149, 0.228)).interpolate_with(Transform3D(Basis(), Vector3(0, -hoch, 0.15)), z)
	elif halt == "pistole":
		lage = Transform3D(Basis(Vector3.UP, 0.12), Vector3(-0.109, -0.144, 0.362)).interpolate_with(Transform3D(Basis(), Vector3(0, -visier(), 0.44)), z)
	else:
		var lang: bool = d.has("links")
		lage = Transform3D(Basis(Vector3.BACK, 0.30 if lang else -0.05) * Basis(Vector3.RIGHT, 0.25 if lang else 0.75), Vector3(-0.153, -0.202 if lang else -0.154, 0.336))
		if _schlag >= 0: lage = _schlaglage(lage)
	if halt != "schlag":
		lage = lage * Transform3D(Basis(Vector3.RIGHT, -_rueck * 0.09 * d.get("stoss", 1.0)), Vector3(0, 0, -_rueck * 0.045))
		lage = lage.interpolate_with(Transform3D(Basis(Vector3.UP, 0.75) * Basis(Vector3.RIGHT, 0.45), Vector3(-0.10, -0.24, 0.26 if halt == "gewehr" else 0.32)), smoothstep(0, 1, _renn))
		if eng > 0: lage = lage.interpolate_with(Transform3D(Basis(Vector3.RIGHT, -0.9), Vector3(-0.10, -0.24, 0.12)), eng)
	if pruefen > 0 and laden < 0:
		var bogen := smoothstep(0, 0.24, pruefen) * (1 - smoothstep(0.75, 1, pruefen))
		var dreh := Basis(Vector3.UP, 0.56) * Basis(Vector3.BACK, 0.48 + 0.19 * cos(pruefen * TAU))
		lage = lage.interpolate_with(Transform3D(dreh, Vector3(-0.14, -0.12, 0.30)), bogen * (1 - eng))
	var links_weg := 0.0
	if laden >= 0:
		var k := smoothstep(0, 0.15, laden) * (1 - smoothstep(0.85, 1, laden)); links_weg = smoothstep(0.12, 0.3, laden) * (1 - smoothstep(0.5, 0.68, laden))
		lage = lage * Transform3D(Basis(Vector3.BACK, -0.45 * k) * Basis(Vector3.RIGHT, -0.28 * k), Vector3(0.02, -0.03, 0) * k)
	lage.origin += o; _wt = lage
	var wb := _wt.basis.orthonormalized()
	var rechts := _wt.origin
	if halt != "schlag":
		rechts += wb * (GRIFFE.get(_waffe_art, Vector3.ZERO) as Vector3)
	_hand("R", rechts, wb * Vector3(0, 0, 1), wb.y, Vector3(-0.7, -1, -0.3))
	# Auch beim Ausholen und Senken bleibt die Waffe am erreichbaren Gelenk.
	var wirklich: Vector3 = _g["hand.R"].origin + wb.z * 0.085 + wb.x * 0.028
	_wt.origin += wirklich - rechts
	_waffe.transform = _wt * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	var frei := o + Vector3(0.24, -0.62, 0.10)
	if d.has("links"):
		var l: Vector3 = d.links
		if halt == "gewehr":
			# Die Stützhand rutscht am Vorderschaft nach hinten, bis der Arm den Griff erreicht.
			l.z = maxf(l.z, -0.175)
			l.y -= 0.006
		elif halt == "pistole": l = Vector3(-0.018,-0.032,0.006)
		var magazingriff := 0.0
		var lp := (_wt * Vector3(-l.x, l.y, -l.z)).lerp(o + Vector3(0.12, -0.42, 0.16), links_weg)
		if laden >= 0 and _waffe_art in [&"mp", &"pistole", &"sturmgewehr"]:
			if not wechsel:
				wechsel = MeshInstance3D.new()
				var block := BoxMesh.new()
				block.size = Vector3(0.026, 0.135, 0.047)
				var stahl := StandardMaterial3D.new()
				stahl.albedo_color = Color(0.13, 0.14, 0.15)
				stahl.metallic = 0.65
				block.material = stahl
				wechsel.mesh = block
				_sk.add_child(wechsel)
				_eigene(wechsel)
			var griff := smoothstep(0, 0.16, laden) * (1 - smoothstep(0.72, 0.91, laden))
			var hub := smoothstep(0.16, 0.40, laden) * (1 - smoothstep(0.45, 0.72, laden))
			var punkt := _wt * Vector3(0, -0.075 - hub * 0.22, 0 if halt == "pistole" else 0.115)
			wechsel.visible = hub > 0.04
			wechsel.transform = Transform3D(wb, punkt)
			magazingriff = griff
			lp = lp.lerp(punkt, griff)
		if halt == "schlag": _hand("L", lp, wb * Vector3(0, 0, 1), wb.y, Vector3(0.7, -1, -0.3))
		elif halt == "pistole": _hand("L", lp, (wb * Vector3(-0.25, 0.1, 1)).normalized(), wb.y, Vector3(0.7, -1, -0.3))
		else:
			var vor := Vector3(-0.8, 0.06, 0.6).normalized().slerp(Vector3.BACK, magazingriff)
			var oben := Vector3(0.6, 0.0, 0.8).slerp(Vector3.UP, magazingriff)
			_hand("L", lp, wb * vor, wb * oben, Vector3(0.6, -1, 0.0))
	else: _hand("L", frei, Vector3(0, 0.1, 1), Vector3(-0.8, 0.5, 0).normalized(), Vector3(0.5, -1, -0.3))
	_kontakt()

var _greift := false
func _kontakt() -> void:
	var gewicht := _frei()
	var schrauben := _flasche and _deckel != null and aktion > 0 and anteil <= 0
	var fort := 1.0 - aktion
	if schrauben:
		gewicht = smoothstep(0,0.15,fort) * (1.0 - smoothstep(0.45,0.53,fort))
	if gewicht > 0 or _greift:
		# Von der konkreten Stützpose ausgehen, auch beim Zurückgreifen.
		if _schwer: _umfassen(0.04,true,"L")
		else: _stuetzgriff(_waffe_art)
	_greift = gewicht > 0
	if _greift:
		var start: Transform3D = _g["hand.L"]
		var ellbogen: Vector3 = _g["unterarm.L"].origin
		var finger := {}
		for n in range(1,6):
			for j in range(1,4):
				var id: int = _k["finger%d%d.L" % [n,j]]
				finger[id] = _sk.get_bone_pose_rotation(id)
		greifen(_sk,_k,_ruhe,"L",0.72 if schrauben else (0.27 if klinke else 0.42))
		for id in finger:
			_sk.set_bone_pose_rotation(id,finger[id].slerp(_sk.get_bone_pose_rotation(id),gewicht))
		var p := Vector3(0.095, -0.21, 0.36 + 0.16 * anteil)
		if klinke: p.y = -0.12 - 0.05 * smoothstep(0.4, 0.7, 1 - griffzeit)
		if verband > 0: p = Vector3(0.08, -0.24 + 0.035 * sin(verband * TAU * 3), 0.40)
		if schrauben:
			var ziel := _ding.transform * (_deckel.position + Vector3.UP * _deckel.mesh.get_aabb().get_center().y)
			_hand("L",ziel + Vector3(0.012,0.045,0.012),Vector3(-0.90,-0.10,0.35).normalized(),Vector3(0,0,-1),Vector3(1,-1,0))
		else:
			_reichen(AUGE + p,1.0)
		var ende: Transform3D = _g["hand.L"]
		var pol: Vector3 = ellbogen.lerp(_g["unterarm.L"].origin,gewicht) - _g["oberarm.L"].origin
		_glied("oberarm.L","unterarm.L","hand.L","schulter.L",start.origin.lerp(ende.origin,gewicht),pol)
		_g["hand.L"] = Transform3D(start.basis.slerp(ende.basis,gewicht),_punkt("hand.L","unterarm.L"))
	_anwenden()
	for s in manschetten:
		var hand: Vector3 = _g["hand." + s].origin
		var achse: Vector3 = (hand - _g["unterarm." + s].origin).normalized()
		manschetten[s].transform = Transform3D(Basis(_bogen(Vector3.UP,achse)), hand - achse*0.017)

func fernrohr() -> bool: return _ziel > 0.9 and Waffen.ARTEN.get(_waffe_art, {}).get("zoom", 0.0) >= 40.0

## Schlag von rechts oben nach links unten, quer durchs Bild
func _schlaglage(ruhe_: Transform3D) -> Transform3D:
	var stich := _waffe_art in [&"messer", &"skistock"]
	var aus := Transform3D(Basis(Vector3.BACK, 0.8) * Basis(Vector3.RIGHT, -0.5), Vector3(-0.30, -0.06, 0.26)); var ein := Transform3D(Basis(Vector3.BACK, -1.0) * Basis(Vector3.RIGHT, 1.25), Vector3(0.10, -0.24, 0.46))
	if stich: aus = Transform3D(Basis(Vector3.RIGHT, 1.35), Vector3(-0.20, -0.17, 0.18)); ein = Transform3D(Basis(Vector3.RIGHT, 1.5), Vector3(-0.05, -0.10, 0.62))
	if _schlag < 0.35: return ruhe_.interpolate_with(aus, smoothstep(0, 0.35, _schlag))
	if _schlag < 0.55: return aus.interpolate_with(ein, smoothstep(0.35, 0.55, _schlag))
	return ein.interpolate_with(ruhe_, smoothstep(0.6, 1, _schlag))

# Das Bündchen richtet sich am Unterarm aus, unabhängig davon, wie die Hand abknickt.
var manschetten := {}
func _buendchen() -> void:
	for s in ["R","L"]:
		var bund := Node3D.new()
		manschetten[s] = bund
		_sk.add_child(bund)
		for teil in [[0.0,0.049,0.047,0.056,"222e31"],[0.004,0.014,0.051,0.054,"121a1d"],[0.013,0.003,0.051,0.051,"b99155"]]:
			var m := MeshInstance3D.new()
			var ring := CylinderMesh.new()
			ring.radial_segments = 24
			ring.top_radius = teil[2]
			ring.bottom_radius = teil[3]
			ring.height = teil[1]
			var stoff := StandardMaterial3D.new()
			stoff.albedo_color = Color(teil[4])
			stoff.albedo_texture = preload("res://texturen/stoff_farbe.jpg")
			stoff.uv1_scale = Vector3(3,0.5,1)
			stoff.roughness = 0.84
			ring.material = stoff
			m.mesh = ring
			m.position.y = teil[0]
			bund.add_child(m)
