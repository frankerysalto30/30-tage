class_name Bauen
extends Node
## Bauplan auswaehlen, Vorschau platzieren, Material bezahlen.

var sp: Spieler
var plan: StringName = &""
var _geist: Node3D
var _drehung := 0.0
var _gut := false
var _mat: StandardMaterial3D

func _ready() -> void:
	sp = get_parent()
	_mat = StandardMaterial3D.new(); _mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func reicht(k: Dictionary) -> bool:
	for a: StringName in k:
		if sp.inventar.anzahl(a) < k[a]: return false
	return true
func bezahlen(k: Dictionary) -> void:
	for a: StringName in k:
		for i in k[a]: sp.inventar.weg(a)

func waehle(p: StringName) -> void:
	abbrechen()
	if not reicht(Bauwerk.PLAENE[p].kosten): return
	plan = p; _drehung = sp._blick.x
	_geist = (load("res://modelle/%s.glb" % p) as PackedScene).instantiate()
	_geist.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for m: MeshInstance3D in _geist.find_children("*", "MeshInstance3D", true, false): m.material_override = _mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sp.get_parent().add_child(_geist); pruefe()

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
	# Punkt auf dem Boden vor der Figur, 1,1 bis 3 m entfernt
	var weit := 3.0 if vor.y > -0.05 else clampf(von.y / -vor.y * Vector2(vor.x, vor.z).length(), 1.1, 3.0)
	var flach := Vector3(vor.x, 0, vor.z).normalized()
	var ziel := Vector3(von.x, 0, von.z) + flach * weit
	var masse: Vector3 = Bauwerk.PLAENE[plan].masse
	# an Waende heranruecken statt hineinzuragen
	var s := PhysicsRayQueryParameters3D.create(Vector3(von.x, 0.5, von.z), Vector3(ziel.x, 0.5, ziel.z), 1); var t := raum.intersect_ray(s)
	if t: ziel = Vector3(t.position.x, 0, t.position.z) - flach * (minf(masse.x, masse.z) / 2 + 0.06)
	_geist.global_position = ziel; _geist.rotation.y = _drehung
	var f := PhysicsShapeQueryParameters3D.new(); var b := BoxShape3D.new(); b.size = Vector3(masse.x, masse.y - 0.06, masse.z) * Vector3(0.97, 1, 0.97); f.shape = b
	f.transform = Transform3D(Basis(Vector3.UP, _drehung), ziel + Vector3(0, masse.y / 2 + 0.05, 0)); f.collision_mask = 1 | 2 | 8 | (0 if plan == &"schlafplatz" else 4)
	_gut = raum.intersect_shape(f, 1).is_empty() and absf(ziel.x) < 12.9 and absf(ziel.z) < 8.9
	_mat.albedo_color = Color(0.35, 0.9, 0.5, 0.38) if _gut else Color(1.0, 0.25, 0.18, 0.38)

func setzen() -> bool:
	if plan == &"" : return false
	if not _gut: sp.meldung("Hier ist kein Platz."); return false
	var p := plan; var k: Dictionary = Bauwerk.PLAENE[p].kosten
	if not reicht(k): abbrechen(); return false
	bezahlen(k)
	var b := Bauwerk.neu(p); b.position = _geist.global_position; b.rotation.y = _drehung
	sp.get_parent().add_child(b, true); sp.ton("bauen", -4); sp.zaehler.gebaut += 1
	abbrechen(); return true

func _unhandled_input(e: InputEvent) -> void:
	if plan == &"" or not sp.bedienbar: return
	if e.is_action_pressed("alles"): _drehung += PI / 8
	elif e is InputEventMouseButton and e.pressed:
		match (e as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT: setzen()
			MOUSE_BUTTON_RIGHT: abbrechen()
			MOUSE_BUTTON_WHEEL_UP: _drehung += PI / 16
			MOUSE_BUTTON_WHEEL_DOWN: _drehung -= PI / 16
	else: return
	get_viewport().set_input_as_handled()
