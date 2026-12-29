class_name Bauen
extends Node
## Bauplan auswaehlen, Vorschau platzieren, Material bezahlen.

var sp: Spieler
# Persönliche Einkaufsliste, unabhängig von der Bauvorschau.
var vorgemerkt: StringName = &""

func vormerken(a: StringName) -> void:
	vorgemerkt = a if Bauwerk.PLAENE.has(a) or Bauwerk.REZEPTE.has(a) else &""

func rezept() -> bool:
	return Bauwerk.REZEPTE.has(vorgemerkt)

func titel() -> String:
	if vorgemerkt == &"": return ""
	return Beute.daten(vorgemerkt).name if rezept() else Bauwerk.PLAENE[vorgemerkt].name

func bedarf() -> Dictionary:
	if vorgemerkt == &"": return {}
	if rezept(): return Bauwerk.REZEPTE[vorgemerkt][0]
	return preis(Bauwerk.PLAENE[vorgemerkt].kosten)

func fehlend() -> Dictionary:
	var fehlt := {}
	var kosten := bedarf()
	for a: StringName in kosten:
		var rest := int(kosten[a]) - vorhanden(a)
		if rest > 0: fehlt[a] = rest
	return fehlt

func sammelziel() -> String:
	if vorgemerkt == &"": return ""
	var teile := PackedStringArray()
	var fehlt := fehlend()
	for a: StringName in fehlt: teile.append("%d × %s" % [fehlt[a], Beute.daten(a).name])
	if teile: return "Noch " + "   ·   ".join(teile)
	if rezept() and Bauwerk.REZEPTE[vorgemerkt].size() > 3 and not werkbank():
		return "Material komplett · Zur Werkbank"
	return "Bereit zum Herstellen" if rezept() else "Bereit zum Bauen"

var plan: StringName = &""
var _geist: Node3D
var _drehung := 0.0
var einrasten := true           # Mittelklick schaltet um
var _gut := false
var _mat: StandardMaterial3D

func _ready() -> void:
	sp = get_parent()
	_mat = StandardMaterial3D.new(); _mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

## Alles, was zum Bauen da ist: Rucksack und Lagerkisten in der Naehe
func vorhanden(a: StringName) -> int:
	var n := sp.inventar.anzahl(a)
	for k: Kiste in sp.lagerkisten(): n += k.inhalt.count(a)
	return n
## Technik und Baumeister sparen je Material ein Stueck, mindestens eins bleibt
func preis(k: Dictionary) -> Dictionary:
	var w := int(sp.kr("bau")); if w == 0: return k
	var n := {}; for a: StringName in k: n[a] = maxi(k[a] - w, 1)
	return n
func reicht(k: Dictionary) -> bool:
	for a: StringName in k:
		if vorhanden(a) < k[a]: return false
	return true
func bezahlen(k: Dictionary) -> void:
	var fehlt := []
	for a: StringName in k:
		for i in k[a]: if not sp.inventar.weg(a): fehlt.append(a)
	for q: Kiste in sp.lagerkisten() if fehlt else []:
		var l := []; var da := q.inhalt.duplicate()
		for a: StringName in fehlt.duplicate(): if a in da: da.erase(a); fehlt.erase(a); l.append(a)
		if l: Netz.bitte(q, "verbrauche", [l])
func werkbank() -> bool: return get_tree().get_nodes_in_group("werkbank").any(func(w: Node3D) -> bool: return w.global_position.distance_to(sp.global_position) < 4.0)

func waehle(p: StringName) -> void:
	abbrechen()
	if not reicht(preis(Bauwerk.PLAENE[p].kosten)): return
	plan = p; _drehung = 0.0
	_geist = (load("res://modelle/%s.glb" % Bauwerk.PLAENE[p].get("modell", p)) as PackedScene).instantiate()
	_geist.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for m: MeshInstance3D in _geist.find_children("*", "MeshInstance3D", true, false): m.material_override = _mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sp.get_parent().add_child(_geist); pruefe()

## Etwas fuer den Rucksack herstellen
func herstellen(a: StringName) -> void:
	var r: Array = Bauwerk.REZEPTE[a]
	if not reicht(r[0]) or r.size() > 3 and not werkbank(): return
	if a == vorgemerkt: vormerken(&"")
	if a in [&"munition", &"bolzen"]:
		for b in get_tree().get_nodes_in_group("werkbank"):
			if b is Bauwerk and b.ausbau and b.global_position.distance_to(sp.global_position) < 4:
				sp.netz_bekommen([a])
				break
	bezahlen(r[0]); sp.zaehler.gebaut += 1; sp.ton("bauen", -8); sp.netz_bekommen(range(r[1]).map(func(_i: int) -> StringName: return a)); sp.meldung("%s hergestellt" % Beute.daten(a).name)

func abbrechen() -> void:
	plan = &""
	if is_instance_valid(_geist): _geist.queue_free()
	_geist = null

func _process(_dt: float) -> void:
	if plan != &"":
		if sp.bedienbar: pruefe()
		else: abbrechen()

func pruefe() -> void:
	var raum := sp.get_world_3d().direct_space_state
	var von := sp.kamera.global_position; var vor := -sp.kamera.global_basis.z
	# Punkt auf dem Boden vor der Figur, 1,1 bis 3 m entfernt. Der Boden kann auf jeder Hoehe liegen
	var fuss := sp.global_position.y; var hoch := von.y - fuss
	var weit := 3.0 if vor.y > -0.05 else clampf(hoch / -vor.y * Vector2(vor.x, vor.z).length(), 1.1, 3.0)
	var flach := Vector3(vor.x, 0, vor.z).normalized()
	var ziel := Vector3(von.x, 0, von.z) + flach * weit
	var masse: Vector3 = Bauwerk.PLAENE[plan].masse
	# an Waende heranruecken statt hineinzuragen
	var s := PhysicsRayQueryParameters3D.create(Vector3(von.x, fuss + 0.5, von.z), Vector3(ziel.x, fuss + 0.5, ziel.z), 33); var t := raum.intersect_ray(s)
	if t: ziel = Vector3(t.position.x, 0, t.position.z) - flach * (minf(masse.x, masse.z) / 2 + 0.06)
	# Einrasten: an der Wand ausrichten, an ein gleiches Stueck anschliessen, sonst auf ein Raster von 25 cm
	var dreh := sp._blick.x + _drehung; var fuge := false
	if einrasten:
		dreh = snappedf(dreh, PI / 4)
		# nur an geraden Waenden ausrichten, nicht an schief stehendem Kram
		var wand := atan2(t.normal.x, t.normal.z) if t and absf(t.normal.y) < 0.3 else 0.1
		if absf(wand - snappedf(wand, PI / 4)) < 0.02: dreh = wand + snappedf(_drehung, PI / 4)
		var naht := _anschluss(ziel, masse)
		if naht: ziel = naht[0]; dreh = naht[1]; fuge = true
		elif not t: ziel = Vector3(snappedf(ziel.x, 0.25), 0, snappedf(ziel.z, 0.25))
	ziel.y = _boden(ziel, fuss)
	# Steht etwas im Weg, rutscht die Vorschau in kleinen Schritten zur Figur zurueck
	_gut = _frei(ziel, dreh, masse, fuge)
	if not _gut and not fuge:
		for i in 10:
			var q := ziel - flach * 0.2 * (i + 1)
			if Vector2(q.x - von.x, q.z - von.z).length() > 0.9 and _frei(q, dreh, masse, false): ziel = q; _gut = true; break
	_winkel = dreh; _geist.global_position = ziel; _geist.rotation.y = dreh
	_mat.albedo_color = Color(0.35, 0.9, 0.5, 0.38) if _gut else Color(1.0, 0.25, 0.18, 0.38)

## Hoehe des Bodens unter dem Punkt; ohne Boden bleibt es bei der Hoehe der Figur
func _boden(p: Vector3, fuss: float) -> float:
	var t := sp.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, fuss + 0.45, p.z), Vector3(p.x, fuss - 0.6, p.z), 1))
	return snappedf(t.position.y, 0.01) if t and t.normal.y > 0.95 and t.collider is not Bauwerk else fuss
## Liegt in der Mitte und an allen vier Ecken Boden darunter? Sonst haengt es ueber einer Treppe
func _steht(p: Vector3, dreh: float, m: Vector3) -> bool:
	var raum := sp.get_world_3d().direct_space_state; var b := Basis(Vector3.UP, dreh)
	for q: Vector2 in [Vector2.ZERO, Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var e := p + b * Vector3(q.x * m.x * 0.42, 0, q.y * m.z * 0.42); var t := raum.intersect_ray(PhysicsRayQueryParameters3D.create(e + Vector3(0, 0.2, 0), e - Vector3(0, 0.25, 0), 1))
		if not t or t.normal.y < 0.95: return false
	return true
func _frei(ziel: Vector3, dreh: float, masse: Vector3, fuge: bool) -> bool:
	var raum := sp.get_world_3d().direct_space_state
	var f := PhysicsShapeQueryParameters3D.new(); var b := BoxShape3D.new(); b.size = Vector3(masse.x, masse.y - 0.06, masse.z) * (Vector3(0.94, 1, 0.9) if fuge else Vector3(0.97, 1, 0.97)); f.shape = b
	f.transform = Transform3D(Basis(Vector3.UP, dreh), ziel + Vector3(0, masse.y / 2 + 0.05, 0)); f.collision_mask = 1 | 2 | 8 | 32 | (0 if plan == &"schlafplatz" else 4)
	if not raum.intersect_shape(f, 1).is_empty() or not _steht(ziel, dreh, masse): return false
	if not sp.welt.drinnen(ziel) and not plan in [&"alarm", &"nagelbrett", &"laterne", &"barrikade"]: return false
	return raum.intersect_ray(PhysicsRayQueryParameters3D.create(sp.kamera.global_position, ziel + Vector3(0, 0.15, 0), 1 | 32)).is_empty()

## Freies Ende eines gleichen Bauteils: gerade weiter oder um die Ecke
var _winkel := 0.0
func _anschluss(ziel: Vector3, m: Vector3) -> Array:
	if not plan in [&"holzwand", &"barrikade", &"windschutz"]: return []
	var beste := []; var nah := 1.1
	for n: Node3D in get_tree().get_nodes_in_group(plan):
		if n.is_queued_for_deletion() or n.global_position.distance_to(ziel) > m.x * 1.7: continue
		var x := n.global_basis.x; var z := n.global_basis.z; var w := n.global_rotation.y
		for s: float in [-1.0, 1.0]:
			var orte := [[n.global_position + x * s * m.x, w]]
			for q: float in [-1.0, 1.0]: orte.append([n.global_position + x * s * (m.x - m.z) / 2 + z * q * (m.x + m.z) / 2, w + PI / 2])
			for o: Array in orte:
				var d: float = o[0].distance_to(ziel)
				if d < nah: nah = d; beste = [o[0], o[1]]
	return beste

func setzen() -> bool:
	if plan == &"" : return false
	if not _gut: sp.meldung("Hier ist kein Platz."); return false
	var p := plan; var k := preis(Bauwerk.PLAENE[p].kosten)
	if not reicht(k): abbrechen(); return false
	if p == vorgemerkt: vormerken(&"")
	bezahlen(k)
	Netz.bitte(Netz.runde, "bauen", [p, _geist.global_position, _winkel]); sp.ton("bauen", -4); sp.zaehler.gebaut += 1
	# Waende baut man selten einzeln: gleich weiter, solange Material da ist
	if not (p in [&"holzwand", &"barrikade"] and reicht(k)): abbrechen()
	return true

func _unhandled_input(e: InputEvent) -> void:
	if plan == &"" or not sp.bedienbar: return
	if e.is_action_pressed("alles"): _drehung += PI / 4 if einrasten else PI / 8
	elif e is InputEventMouseButton and e.pressed:
		match (e as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT: setzen()
			MOUSE_BUTTON_RIGHT: abbrechen()
			MOUSE_BUTTON_WHEEL_UP: _drehung += PI / 4 if einrasten else PI / 16
			MOUSE_BUTTON_WHEEL_DOWN: _drehung -= PI / 4 if einrasten else PI / 16
			MOUSE_BUTTON_MIDDLE: einrasten = not einrasten
	else: return
	get_viewport().set_input_as_handled()
