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
	_fuell = OmniLight3D.new(); _fuell.light_cull_mask = 2; _fuell.omni_range = 2.0; _fuell.light_color = Color(0.75, 0.85, 1.0); _fuell.position = Vector3(-0.35, 0.45, 0.25); add_child(_fuell); _eigene(self)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func waffe(art: StringName) -> void:
	if art == _waffe_art: return
	greifen(_sk, _k, _ruhe, "R", 0.92 if Waffen.ist_schuss(art) else 1.0, Waffen.ist_schuss(art))
	greifen(_sk, _k, _ruhe, "L", 0.71 if Waffen.ist_schuss(art) else 1.0)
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
func hell(h: float) -> void: _fuell.light_energy = 0.10 + 0.75 * h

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

func _process(dt: float) -> void:
	pruefen = maxf(0, pruefen - dt / 1.65)
	griffzeit = maxf(0, griffzeit - dt / (0.54 if klinke else 0.41))
	var alt := anteil
	var ziel := 1.0 if verband > 0 else sin(PI * griffzeit)
	if laden >= 0 or _schlag >= 0 or zielen: ziel = 0
	anteil = move_toward(anteil, ziel, 10 * dt)
	if alt != anteil:
		var faust := 0.71 if Waffen.ist_schuss(_waffe_art) else 1.0
		greifen(_sk, _k, _ruhe, "L", lerpf(faust, 0.27 if klinke else 0.42, anteil))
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
func ding(art: StringName) -> void:
	aktion = 0.0
	if _ding: _ding.queue_free(); _ding = null
	if art == &"":
		greifen(_sk, _k, _ruhe, "R", 1.0)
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
	if not _lampe:
		if b.size.max_axis_index() == Vector3.AXIS_X: _ausrichtung = Basis(Vector3.BACK, PI / 2)
		elif b.size.max_axis_index() == Vector3.AXIS_Z: _ausrichtung = Basis(Vector3.RIGHT, -PI / 2)
	var mass := (_ausrichtung * b.size).abs()
	if not _lampe and mass.z > mass.x * 1.25:
		_ausrichtung = Basis(Vector3.UP, PI / 2) * _ausrichtung
		mass = (_ausrichtung * b.size).abs()
	var faktor := minf(1.0, minf(0.235 / maxf(mass.y, 0.01), 0.082 / maxf(mass.x, 0.01)))
	mass *= faktor
	_ding.scale = Vector3.ONE * faktor
	_ding_mitte = b.get_center() * faktor
	_auflage = Vector3(0.5 * mass.x - 0.017, mass.y * 0.18, 0.007 if mass.z > 0.05 else 0.022)
	if _lampe:
		_ausrichtung = Basis(Vector3.UP, PI)
		_auflage = Vector3(0, mass.y * 0.35, mass.z * 0.22)
	greifen(_sk, _k, _ruhe, "R", clampf(1.0 - mass.z * 6.7, 0.5, 0.93))

func _halten(o: Vector3) -> void:
	var p := o + Vector3(-0.19, -0.174 - 0.065 * _renn, 0.395)
	var winkel := Basis(Vector3.UP, 0.10) * Basis(Vector3.BACK, -0.12)
	if aktion > 0:
		var k := sin(PI * aktion)
		if pflege:
			p = p.lerp(o + Vector3(-0.035, -0.20 + 0.035 * sin(aktion * 16), 0.34), k)
		else:
			p = p.lerp(o + Vector3(-0.065, -0.075, 0.19), k)
			winkel = winkel.rotated(Vector3.RIGHT, -0.92 * k)
	var hd := winkel.z
	var achse := winkel.y
	if _lampe:
		winkel = Basis(Vector3.UP, 0.09)
		hd = winkel.x
		achse = winkel.z
		p.y -= 0.018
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
		lage = Transform3D(Basis(Vector3.UP, 0.095), Vector3(-0.135, -0.16, 0.28)).interpolate_with(Transform3D(Basis(), Vector3(0, -hoch, 0.15)), z)
	elif halt == "pistole":
		lage = Transform3D(Basis(Vector3.UP, 0.12), Vector3(-0.125, -0.16, 0.415)).interpolate_with(Transform3D(Basis(), Vector3(0, -visier(), 0.44)), z)
	else:
		var lang: bool = d.has("links")
		lage = Transform3D(Basis(Vector3.BACK, 0.30 if lang else -0.05) * Basis(Vector3.RIGHT, 0.25 if lang else 0.75), Vector3(-0.21, -0.28 if lang else -0.20, 0.40))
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
	lage.origin += o; _wt = lage; _waffe.transform = _wt * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	var wb := _wt.basis.orthonormalized()
	_hand("R", _wt.origin, wb * Vector3(0, 0, 1), wb.y, Vector3(-0.7, -1, -0.3))
	var frei := o + Vector3(0.24, -0.62, 0.10)
	if d.has("links"):
		var l: Vector3 = d.links; var lp := (_wt * Vector3(-l.x, l.y, -l.z)).lerp(o + Vector3(0.12, -0.42, 0.16), links_weg)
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
			lp = lp.lerp(punkt + wb.x * 0.055, griff)
		if halt == "schlag": _hand("L", lp, wb * Vector3(0, 0, 1), wb.y, Vector3(0.7, -1, -0.3))
		elif halt == "pistole": _hand("L", lp, (wb * Vector3(-0.25, 0.1, 1)).normalized(), wb.y, Vector3(0.7, -1, -0.3))
		else: _hand("L", lp, (wb * Vector3(-0.75, 0.15, 0.7)).normalized(), (wb * Vector3(0.6, 0.0, 0.8)).normalized(), Vector3(0.6, -1, 0.0))
	else: _hand("L", frei, Vector3(0, 0.1, 1), Vector3(-0.8, 0.5, 0).normalized(), Vector3(0.5, -1, -0.3))
	_kontakt()

func _kontakt() -> void:
	if anteil > 0:
		var p := Vector3(0.095, -0.21, 0.36 + 0.16 * anteil)
		if klinke: p.y = -0.12 - 0.05 * smoothstep(0.4, 0.7, 1 - griffzeit)
		if verband > 0: p = Vector3(0.08, -0.24 + 0.035 * sin(verband * TAU * 3), 0.40)
		_reichen(AUGE + p, anteil)
	_anwenden()

func fernrohr() -> bool: return _ziel > 0.9 and Waffen.ARTEN.get(_waffe_art, {}).get("zoom", 0.0) >= 40.0

## Schlag von rechts oben nach links unten, quer durchs Bild
func _schlaglage(ruhe_: Transform3D) -> Transform3D:
	var stich := _waffe_art in [&"messer", &"skistock"]
	var aus := Transform3D(Basis(Vector3.BACK, 0.8) * Basis(Vector3.RIGHT, -0.5), Vector3(-0.30, -0.06, 0.26)); var ein := Transform3D(Basis(Vector3.BACK, -1.0) * Basis(Vector3.RIGHT, 1.25), Vector3(0.10, -0.24, 0.46))
	if stich: aus = Transform3D(Basis(Vector3.RIGHT, 1.35), Vector3(-0.20, -0.17, 0.18)); ein = Transform3D(Basis(Vector3.RIGHT, 1.5), Vector3(-0.05, -0.10, 0.62))
	if _schlag < 0.35: return ruhe_.interpolate_with(aus, smoothstep(0, 0.35, _schlag))
	if _schlag < 0.55: return aus.interpolate_with(ein, smoothstep(0.35, 0.55, _schlag))
	return ein.interpolate_with(ruhe_, smoothstep(0.6, 1, _schlag))
