class_name Welt
extends Node
## Uhr, Temperatur und Tageslicht. Der Host gibt die Zeit vor, die anderen ziehen nach.

signal morgen
signal strom_weg

const SEKUNDEN_PRO_STUNDE := 30.0   # ein ganzer Tag dauert 12 Minuten
const START := 8.0
const LOCH := Vector3(3.9, 0, -9)   # kaputte Scheibe
const STROM_BIS := 20.0

var stunde := START                 # laeuft durch: 31.0 = 7 Uhr am zweiten Tag
var dicht := false                  # Scheibe mit Brettern vernagelt?
var strom := true
var _umgebung: Environment
var _sonden: Array[ReflectionProbe] = []
var _wind: AudioStreamPlayer3D
var _licht_takt := 0.0

func _ready() -> void:
	add_to_group("welt"); add_to_group("merkbar")
	_einrichten.call_deferred()

func _einrichten() -> void:
	var we := get_tree().get_first_node_in_group("umgebung") as WorldEnvironment
	if we: _umgebung = we.environment
	for l: Light3D in get_tree().get_nodes_in_group("fensterlicht") + get_tree().get_nodes_in_group("himmel"): l.set_meta("kraft", l.light_energy)
	for l: Light3D in get_tree().get_nodes_in_group("strom"):
		if not l.has_meta("kraft"): l.set_meta("kraft", l.light_energy)
	_wind = get_parent().get_node_or_null("Licht/WindAmLoch")
	licht()

var schnell := false                # alle schlafen: die Nacht vergeht in Sekunden
var _voraus := 0.0
var _takt := 0.0

func _process(dt: float) -> void:
	var raum := get_parent()
	if raum.laeuft and not raum.vorbei:
		if Netz.host():
			schnell = _alle_schlafen()
			vergehen(minf(dt * 2.4, 0.1) if schnell else dt / SEKUNDEN_PRO_STUNDE)
			_takt -= dt
			if _takt <= 0 and Netz.offen: _takt = 0.1 if schnell else 1.0; for z in Netz.dabei: _zeit.rpc_id(z, stunde, schnell)
		elif not schnell:
			var h := dt / SEKUNDEN_PRO_STUNDE
			if _voraus < 0.05: vergehen(h); _voraus += h
	_licht_takt -= dt
	if _licht_takt <= 0: _licht_takt = 0.2; licht()
@rpc("authority", "unreliable_ordered") func _zeit(s: float, schnell_: bool) -> void:
	schnell = schnell_; var h := s - stunde; _voraus = -minf(h, 0)
	if h > 0: vergehen(h)
func _alle_schlafen() -> bool:
	var einer := false
	for f in Netz.alle_figuren():
		if not f.lebt or f.liegt: continue
		if not f.schlaeft: return false
		einer = true
	return einer
func merken() -> Dictionary: return {"stunde": stunde}
func erinnern(d: Dictionary) -> void: stunde = d.stunde; strom = uhr() >= 7.0 and uhr() < STROM_BIS; licht()

func uhr() -> float: return fmod(stunde, 24.0)
func tag() -> int: return int((stunde - 7.0) / 24.0) + 1
func uhrzeit() -> String: return "%02d:%02d" % [int(uhr()), int(fmod(uhr(), 1.0) * 60)]
func ist_nacht() -> bool: return uhr() >= 18.0 or uhr() < 6.0

## Laesst Zeit vergehen, in Stunden. Schlafen ruft dasselbe in groesseren Schritten auf.
func vergehen(h: float) -> void:
	var vorher := stunde
	stunde += h
	for f in get_tree().get_nodes_in_group("feuer"): f.brennen(h)
	for s in get_tree().get_nodes_in_group("spieler"): s.vergehen(h, temperatur(s.global_position)) # nur die eigene Figur; Mitspieler rechnen selbst
	var an := uhr() >= 7.0 and uhr() < STROM_BIS
	if an != strom:
		strom = an
		if not strom: strom_weg.emit()
	if int((vorher - 7.0) / 24.0) != int((stunde - 7.0) / 24.0) and Netz.host(): _morgen()

## Ein neuer Tag beginnt: Tote kommen zurueck, der Spielstand wird gesichert
func _morgen() -> void:
	morgen.emit(); var ort := Vector3.ZERO
	if tag() > Netz.tage: Netz.loeschen(); Netz.an_alle("ende", ["geschafft"]); return
	for f in Netz.alle_figuren(): if f.lebt: ort = f.global_position
	Netz.an_alle("morgen", [tag(), ort])
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree(): Netz.sichern()

# ---- Temperatur ----
func draussen() -> float:
	return -16.0 + 9.0 * cos((uhr() - 14.0) / 24.0 * TAU)   # 14 Uhr: -7, 2 Uhr: -25

## 0 = steht frei in der Halle, 1 = rundum vor Zugluft geschuetzt
func windschutz(pos: Vector3) -> float:
	var raum := (get_parent() as Node3D).get_world_3d().direct_space_state
	var treffer := 0
	for i in 16:
		var r := Vector3(cos(i * TAU / 16), 0, sin(i * TAU / 16))
		var f := PhysicsRayQueryParameters3D.create(pos + Vector3(0, 0.95, 0), pos + Vector3(0, 0.95, 0) + r * 2.8, 1)
		if raum.intersect_ray(f): treffer += 1
	return smoothstep(0.2, 0.9, treffer / 16.0)

func temperatur(pos: Vector3) -> float:
	var s := windschutz(pos)
	var t := draussen() + (10.0 if dicht else 7.5) + 5.0 * s
	if not dicht: t -= 7.0 * clampf(1.0 - pos.distance_to(LOCH) / 9.0, 0, 1) * (1.0 - 0.7 * s)
	var w := 0.0
	for f in get_tree().get_nodes_in_group("feuer"):
		if f.an: w += 32.0 * clampf(1.0 - f.global_position.distance_to(pos) / 5.0, 0, 1) * (0.65 + 0.35 * s)
	return t + minf(w, 34.0)

func feuer_nah(pos: Vector3) -> bool:
	return get_tree().get_nodes_in_group("feuer").any(func(f: Node3D) -> bool: return f.an and f.global_position.distance_to(pos) < 3.0)

func abdichten() -> void:
	dicht = true
	var p := get_parent().get_node_or_null("Draussen/SchneeInnen") as GPUParticles3D
	if p: p.emitting = false
	if _wind: _wind.volume_db = -18

# ---- Tageslicht ----
func helligkeit() -> float:
	var u := uhr()
	return smoothstep(6.3, 8.3, u) * (1.0 - smoothstep(15.3, 18.2, u))

func licht() -> void:
	var t := helligkeit()
	var k := lerpf(0.03, 1.0, t)
	# Daemmerung: tieferes Blau
	var ton := Color(0.36, 0.52, 1.0).lerp(Color.WHITE, smoothstep(0.0, 0.7, t))
	RenderingServer.global_shader_parameter_set("tageslicht", k)
	for l: Light3D in get_tree().get_nodes_in_group("fensterlicht"):
		l.light_energy = l.get_meta("kraft", 4.2) * k; l.light_color = Color(0.64, 0.78, 1.0) * ton
	for l: Light3D in get_tree().get_nodes_in_group("himmel"): l.light_energy = l.get_meta("kraft", 0.55) * k; l.light_color = Color(0.72, 0.83, 1.0) * ton
	for l: Light3D in get_tree().get_nodes_in_group("strom"): l.light_energy = l.get_meta("kraft", 1.0) if strom else 0.0
	for m: Node3D in get_tree().get_nodes_in_group("strom_sichtbar"): m.visible = strom
	var tafel := get_parent().get_node_or_null("Schilder/Ankunftstafel") as MeshInstance3D
	if tafel: (tafel.material_override as StandardMaterial3D).emission_energy_multiplier = 1.1 if strom else 0.0
	if _umgebung:
		_umgebung.background_energy_multiplier = 0.9 * k
		_umgebung.ambient_light_energy = lerpf(0.035, 0.34, t)
		_umgebung.ambient_light_color = Color(0.42, 0.52, 0.66) * ton
	var sonde := get_parent().get_node_or_null("Licht/Spiegelung") as ReflectionProbe
	if sonde: sonde.intensity = lerpf(0.04, 1.0, t)
	var nebel := get_parent().get_node_or_null("Draussen/Schneesturm") as FogVolume
	if nebel: (nebel.material as FogMaterial).emission = Color(0.50, 0.545, 0.62) * ton * k
	for g: GPUParticles3D in get_tree().get_nodes_in_group("flocken"):
		var m := (g.draw_pass_1 as QuadMesh).material as StandardMaterial3D
		if not m.has_meta("farbe"): m.set_meta("farbe", m.albedo_color) # am Material merken: es bleibt bei "Neue Runde" im Speicher
		var f: Color = m.get_meta("farbe"); var a := lerpf(0.10, 1.0, t); m.albedo_color = Color(f.r * a, f.g * a, f.b * a, f.a)
	var wehe := load("res://materialien/schnee_draussen.tres") as StandardMaterial3D
	wehe.emission_energy_multiplier = 0.42 * k
