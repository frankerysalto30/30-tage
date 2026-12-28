class_name Brand
extends Node3D
## Brennende Pfuetze nach einer Brandflasche: tut allen weh, die darin stehen, auch dir.
const RADIUS := 2.1
const DAUER := 9.0
var _rest := DAUER
var _takt := 0.0
var _licht: OmniLight3D
var _flammen: Array = []
func _ready() -> void:
	remove_meta("dyn")
	add_to_group("brand"); _licht = OmniLight3D.new(); _licht.light_color = Color(1.0, 0.50, 0.18); _licht.omni_range = 11; _licht.position.y = 0.8; add_child(_licht)
	var bauer: Bauwerk = load("res://skripte/feuertonne.gd").new()
	for g: Array in [[80, 0.8, Vector3(1.5, 0.05, 1.5), 1.1, 0.62, [Color(1.0, 0.45, 0.10, 0.0), Color(1.0, 0.24, 0.03, 0.34), Color(0.75, 0.07, 0.01, 0.26), Color(0.1, 0.02, 0.01, 0.0)], 1.8], [26, 1.5, Vector3(1.4, 0.1, 1.4), 2.2, 0.02, [Color(1, 0.8, 0.4, 1), Color(1, 0.4, 0.1, 1), Color(0.6, 0.1, 0.0, 0)], 6.0]]:
		var p: GPUParticles3D = bauer._teilchen(g[0], g[1], g[2], g[3], g[4], g[5], g[6]); bauer.remove_child(p); add_child(p); p.position.y = 0.35 if g[4] > 0.1 else 0.12; p.visibility_aabb = AABB(Vector3(-3, -0.5, -3), Vector3(6, 6, 6)); _flammen.append(p)
	bauer.free(); Ton.ort(self, "auflodern", 2.0)
	var t := AudioStreamPlayer3D.new(); t.stream = load("res://sounds/feuer.wav"); t.unit_size = 6; t.volume_db = 3; add_child(t); t.play()
func _process(dt: float) -> void:
	_rest -= dt; var s := Time.get_ticks_msec() / 1000.0; _licht.light_energy = (4.5 + 0.25 * sin(s * 6) + 0.15 * sin(s * 9.5)) * clampf(_rest / 2.0, 0, 1)
	if _rest < 1.2: for p: GPUParticles3D in _flammen: p.emitting = false
	if not Netz.host(): return
	if _rest <= 0: Netz.entferne(self); return
	_takt -= dt
	if _takt > 0 or _rest < 1: return
	_takt = 0.4
	for g: Gegner in get_tree().get_nodes_in_group("gegner"):
		if g.global_position.distance_to(global_position) < RADIUS: g.host_treffer(0, 15.0, (g.global_position - global_position).normalized() * 0.1, false, 0.0, false); if not g.is_queued_for_deletion(): g.brennt(global_position)
	for f in Netz.alle_figuren(): if f.lebt and not f.liegt and f.global_position.distance_to(global_position) < RADIUS: Netz.an(f.id if f is Mitspieler else 1, "schaden", [6.0, global_position, 0.0])
