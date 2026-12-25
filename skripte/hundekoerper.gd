class_name Hundekoerper
extends Node3D
## Der animierte Hund: laufen, sitzen, liegen, bellen, wedeln, schnueffeln. Alles berechnet, das Modell blickt nach -Z.

enum H { STEHT, SITZT, LIEGT }
var haltung := H.STEHT
var tempo := 0.0                # Meter pro Sekunde
var freude := 0.3               # 0 = Schwanz haengt, 1 = wedelt wild
var schnueffelt := false
var blick := Vector2.ZERO       # Kopf: seitlich, hoch
var angst := 0.0
var _sk: Skeleton3D
var _k := {}
var _w := [1.0, 0.0, 0.0]       # wie sehr steht, sitzt, liegt er
var _phase := 0.0
var _t := 0.0
var _maul := 0.0
var _kopf := Vector2.ZERO
var _lauf := 0.0
var _nase := 0.0
## Drehung je Knochen (nach vorn oben positiv) fuers Sitzen und Liegen; "hoch" senkt den Rumpf
const SITZT := {"hoch": -0.285, "rumpf": 0.72, "hals": -0.40, "kopf": -0.22, "vorn1": -0.36, "vorn2": -0.49, "vorn3": -0.45, "hint1": 0.33, "hint2": -0.67, "hint3": 0.65, "schwanz1": -0.55, "schwanz2": 0.75, "schwanz3": 0.45}
const LIEGT := {"hoch": -0.385, "rumpf": 0.02, "hals": -0.10, "kopf": 0.0, "vorn1": -0.70, "vorn2": 2.07, "vorn3": -0.53, "hint1": 1.04, "hint2": -1.47, "hint3": 1.46, "schwanz1": -0.30, "schwanz2": 0.85, "schwanz3": 0.55}

func _ready() -> void:
	var m: Node3D = (load("res://modelle/hund.glb") as PackedScene).instantiate(); add_child(m)
	_sk = m.find_children("*", "Skeleton3D", true, false)[0]
	for i in _sk.get_bone_count(): _k[_sk.get_bone_name(i)] = i
	for mi: MeshInstance3D in _sk.find_children("*", "MeshInstance3D", true, false): mi.extra_cull_margin = 0.4
	_t = randf() * 10
func maul(d := 0.25) -> void: _maul = d
func _dreh(b: String, x: float, y := 0.0, z := 0.0) -> void:
	var i: int = _k[b]; var g := _sk.get_bone_global_rest(i).basis.orthonormalized(); var r := Basis.from_euler(Vector3(x, y, z)); var e := _sk.get_bone_parent(i)
	var eg := _sk.get_bone_global_rest(e).basis.orthonormalized() if e >= 0 else Basis()
	_sk.set_bone_pose_rotation(i, (eg.inverse() * r * g).get_rotation_quaternion())
func _process(dt: float) -> void:
	if _sk == null or not is_visible_in_tree(): return
	_t += dt; _maul = maxf(_maul - dt, 0)
	for i in 3: _w[i] = move_toward(_w[i], 1.0 if i == haltung else 0.0, dt * 2.6)
	var s := _w[1] * _w[1] * (3 - 2 * _w[1]) as float; var l := _w[2] * _w[2] * (3 - 2 * _w[2]) as float
	_lauf = lerpf(_lauf, clampf(tempo / 1.6, 0, 1), 1 - exp(-8 * dt)); var rennt := clampf((tempo - 2.4) / 2.4, 0, 1); _phase += dt * (2.0 + tempo * 2.6) * (1.0 if tempo > 0.05 else 0.0)
	_nase = move_toward(_nase, 1.0 if schnueffelt else 0.0, dt * 2.5); _kopf = _kopf.lerp(blick, 1 - exp(-5 * dt))
	var a := func(b: String) -> float: return SITZT[b] * s + LIEGT[b] * l
	var atem := sin(_t * (2.2 + 5.0 * _lauf)); var zittern := sin(_t * 47.0) * 0.012 * angst
	var i_: int = _k.rumpf; var hoch: float = a.call("hoch") + sin(_phase * 2.0) * 0.014 * _lauf * (1 + rennt) - angst * 0.05 * (1 - l)
	_sk.set_bone_pose_position(i_, _sk.get_bone_rest(i_).origin + Vector3(zittern * 0.3, hoch, 0))
	_dreh("rumpf", a.call("rumpf") + sin(_phase) * 0.09 * rennt * _lauf, sin(_phase) * 0.03 * _lauf, zittern)
	_dreh("brust", atem * 0.010 - sin(_phase) * 0.10 * rennt * _lauf, -sin(_phase) * 0.04 * _lauf)
	_dreh("hals", a.call("hals") - 0.95 * _nase * (1 - s) - 0.12 * _lauf - angst * 0.45 + _kopf.y * 0.5 + sin(_t * 0.7) * 0.02, _kopf.x * 0.5)
	_dreh("kopf", a.call("kopf") + 0.20 * _nase + sin(_t * 9.0) * 0.05 * _nase + angst * 0.25 + _kopf.y * 0.5 + 0.10 * _lauf + (0.22 if _maul > 0 else 0.0), _kopf.x * 0.5, _kopf.x * 0.12)
	var hechel := (0.10 + 0.05 * sin(_t * 21.0)) * clampf(freude * 1.3 - 0.35 + rennt, 0, 1) * (1 - _nase); _dreh("kiefer", -hechel - (0.42 if _maul > 0 else 0.0))
	var ohr := -0.55 * angst - 0.25 * rennt + 0.08 * maxf(sin(_t * 0.9) - 0.9, 0) * 10
	for q: String in ["L", "R"]:
		var v := 1.0 if q == "R" else -1.0; _dreh("ohr." + q, ohr, 0, v * (0.10 * angst))
		# Trab: Diagonale zusammen
		var p := _phase + (0.0 if q == "L" else PI); var ph := _phase + (PI if q == "L" else 0.0); if rennt > 0.5: ph = _phase + PI * 0.8 + (0.0 if q == "L" else 0.5); p = _phase + (0.0 if q == "L" else 0.5)
		var w := (0.34 + 0.30 * rennt) * _lauf; var hebt := maxf(cos(p), 0); var hebth := maxf(cos(ph), 0)
		_dreh("vorn1." + q, a.call("vorn1") + sin(p) * w); _dreh("vorn2." + q, a.call("vorn2") - hebt * (0.75 + 0.5 * rennt) * _lauf - angst * 0.1); _dreh("vorn3." + q, a.call("vorn3") - hebt * 0.6 * _lauf)
		_dreh("hint1." + q, a.call("hint1") + sin(ph) * w * 0.95 + hebth * 0.25 * _lauf, 0, v * 0.12 * (s + l)); _dreh("hint2." + q, a.call("hint2") - hebth * 0.70 * _lauf); _dreh("hint3." + q, a.call("hint3") + hebth * 0.45 * _lauf - sin(ph) * w * 0.2)
	var wedel := sin(_t * (6.0 + 9.0 * freude)) * (0.10 + 0.55 * freude) * (1 - angst); var hoch2 := (freude - 0.45) * 0.9 * (1 - s) * (1 - l) - angst * 0.75
	_dreh("schwanz1", a.call("schwanz1") - hoch2 * 0.8, wedel); _dreh("schwanz2", a.call("schwanz2") - hoch2 * 0.7, wedel * 0.6); _dreh("schwanz3", a.call("schwanz3") - hoch2 * 0.5, wedel * 0.5)
