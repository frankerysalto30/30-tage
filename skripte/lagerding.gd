class_name Lagerding
extends Bauwerk
## Was ein Lager gemuetlich macht: Radio, Lichterkette, Teppich, Sessel, Dartscheibe. Siehe welt.gd: behaglich()

const SENDER := ["", "radio1", "radio2"]
const SENDERNAME := ["Radio aus", "Nordfeld Tanzkapelle, Band von 1961", "Kanal 7, wenn Marit schläft"]
var sender := 1                 # Radio: 0 = aus
var _ton: AudioStreamPlayer3D
var _laut := 5.0
var _pfeile: Array[Node3D] = []
var _wurf := 0
var _summe := 0

func _ready() -> void:
	super(); add_to_group("gemuetlich"); add_to_group("merkbar")
	match art:
		&"teppich": collision_layer = 8
		&"radio_lager":
			_ton = AudioStreamPlayer3D.new(); _ton.unit_size = 3.0; _ton.volume_db = -3; _ton.max_distance = 26; _ton.bus = &"Musik"; _ton.position.y = 0.2; add_child(_ton); _stelle()
		&"lichterkette":
			for k in range(1, 24, 2):
				var x := -1.25 + 2.5 * k / 24.0; var y := 2.05 - 0.34 * (1 - pow(2.0 * k / 24.0 - 1, 2)) - 0.055
				var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.024; s.height = 0.055; s.radial_segments = 10; s.rings = 6; m.mesh = s; var st := StandardMaterial3D.new(); st.emission_enabled = true; st.emission = [Color(1, 0.62, 0.24), Color(1, 0.70, 0.35), Color(1, 0.5, 0.2)][k / 2 % 3]; st.emission_energy_multiplier = 4.0; st.albedo_color = Color(0.4, 0.25, 0.1); m.material_override = st; m.position = Vector3(x, y, 0); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
			for x: float in [-0.75, 0.75]: var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.66, 0.34); l.light_energy = 0.75; l.omni_range = 4.5; l.position = Vector3(x, 1.75, 0.05); l.light_volumetric_fog_energy = 0.3; l.distance_fade_enabled = true; l.distance_fade_begin = 25; add_child(l)
func _process(dt: float) -> void:
	if art != &"radio_lager" or sender == 0 or not Netz.host(): return
	_laut -= dt; if _laut <= 0: _laut = 9.0; Netz.runde.laerm(global_position, 9.0)
func _stelle() -> void:
	if _ton == null: return
	if sender == 0: _ton.stop(); return
	_ton.stream = load("res://sounds/%s.wav" % SENDER[sender]); _ton.play(fmod(Time.get_ticks_msec() / 1000.0, 20.0))
func hinweis(sp: Node) -> String:
	match art:
		&"radio_lager": return ["Radio einschalten", "Anderer Sender", "Radio ausschalten"][sender]
		&"sessel": return "Kurz ausruhen" if sp.ausdauer < 95 or sp.zustand.waerme < 60 else "!%s" % _behagen(sp)
		&"dartscheibe": return "Pfeil werfen   (%d von 3)" % (_wurf % 3 + 1) if _abstand(sp) > 1.45 else "!Etwas weiter zurück, das ist zu leicht"
	return "!%s" % _behagen(sp)
func _behagen(_sp: Node) -> String: var l: Array = Netz.runde.get_node("Welt").behaglich(global_position); return "Gemütlichkeit %d von %d: %s" % [l.size(), Welt.BEHAGLICH.size(), ", ".join(l)]
func dauer() -> float: return 3.0 if art == &"sessel" else 0.0
func benutzen(sp: Node) -> void:
	match art:
		&"radio_lager": sp.ton("klick"); Netz.bitte(self, "sender", [(sender + 1) % 3])
		&"sessel": sp.ausdauer = 100; sp.zustand.waerme = maxf(sp.zustand.waerme, 60); sp.meldung("Kurz sitzen. Kurz nichts hören. Gut.")
		&"dartscheibe": _wirf(sp)
func host_sender(_id: int, s: int) -> void: sender = s; _stelle(); Netz.stand(self); Netz.melde(SENDERNAME[s])
func merken() -> Dictionary: return {"s": sender}
func erinnern(d: Dictionary) -> void: if d.get("s", sender) != sender: sender = d.s; _stelle()

# ---- Darts: ruhig stehen, zielen, werfen. Wer kurz wartet, wirft genauer ----
const RINGE := [[0.03, 50], [0.08, 25], [0.13, 15], [0.18, 10], [0.225, 5], [0.27, 1]]
func _abstand(sp: Node) -> float: return Vector2(sp.global_position.x - global_position.x, sp.global_position.z - global_position.z).length()
static func punkte(r: float) -> int:
	for q: Array in RINGE: if r <= q[0]: return q[1]
	return 0
func _wirf(sp: Spieler) -> void:
	var k: Camera3D = sp.kamera; var mitte := global_transform * Vector3(0, 1.55, 0.012); var n := global_basis.z; var r := -k.global_basis.z
	if absf(r.dot(n)) < 0.2: return
	var t := (mitte - k.global_position).dot(n) / r.dot(n); var p := k.global_position + r * t
	var ruhig := 0.016 * sp.kr("streu") * (1.0 + sp.velocity.length() * 1.5) * (0.6 if sp.geduckt() else 1.0) * (1.0 + (100.0 - sp.ausdauer) / 60.0); var w := randf() * TAU; var q := absf(randfn(0, 1.35)) * ruhig * clampf(_abstand(sp) / 1.6, 0.8, 2)
	p += global_basis.x * cos(w) * q + Vector3.UP * (sin(w) * q - 0.01)
	Netz.zeige("dart", [Netz.pfad(self), to_local(p), _wurf % 3 == 0]); if _wurf % 3 == 0: _summe = 0
	var pt := punkte(Vector2(to_local(p).x, to_local(p).y - 1.55).length()); _summe += pt; _wurf += 1; sp.ton("hieb", -22, 0.2)
	sp.meldung("%s   Zusammen %d" % ["Volltreffer!" if pt == 50 else ("Daneben." if pt == 0 else "%d Punkte." % pt), _summe])
	if _wurf % 3 == 0 and _summe >= 100: Profil.erfolg(&"darts")
func stecke(p: Vector3, neu_: bool) -> void:
	if neu_: for x in _pfeile: x.queue_free()
	if neu_: _pfeile.clear()
	var d := Node3D.new(); add_child(d); _pfeile.append(d); d.position = p; d.rotation = Vector3(randf_range(-0.12, 0.02), randf_range(-0.1, 0.1), 0)
	for q: Array in [[0.004, 0.09, 0.045, Color(0.6, 0.6, 0.62)], [0.014, 0.04, 0.11, [Color(0.6, 0.05, 0.05), Color(0.05, 0.25, 0.5), Color(0.75, 0.55, 0.08)][_pfeile.size() % 3]]]:
		var m := MeshInstance3D.new(); var z := CylinderMesh.new(); z.top_radius = q[0]; z.bottom_radius = q[0] * 0.5; z.height = q[1]; z.radial_segments = 8; m.mesh = z; m.rotation.x = PI / 2; m.position.z = q[2]; var s := StandardMaterial3D.new(); s.albedo_color = q[3]; m.material_override = s; d.add_child(m)
	Ton.ort(self, "treffer_hart", -14.0, 0.2, 4.0)
