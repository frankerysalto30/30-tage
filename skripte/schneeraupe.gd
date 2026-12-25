class_name Schneeraupe
extends StaticBody3D
## Der zweite Weg hinaus: ueber das Eis der Bucht. Frueher moeglich als der Flug, aber laut. Beim Warmlaufen kommen alle.

const BRAUCHT := {&"metall": 6, &"klebeband": 2, &"batterien": 4}
const TEXT := {&"metall": "Kette flicken", &"klebeband": "Schläuche abdichten", &"batterien": "Anlasser versorgen"}
const WARM := 80.0              # Sekunden, bis der Motor warm ist
var drin := {}
var kanister := 0
var gelesen := false            # hat schon jemand hineingesehen?
var laeuft := false
var warm := 0.0
var weg := false
var _welle := 0
var _motor: AudioStreamPlayer3D
var _rauch: GPUParticles3D
var _lichter: Array[Light3D] = []
var _takt := 0.0

func _ready() -> void:
	add_to_group("merkbar"); add_to_group("raupe"); collision_mask = 0
	_motor = AudioStreamPlayer3D.new(); _motor.stream = load("res://sounds/motor.wav"); _motor.unit_size = 9; _motor.position.y = 1.4; _motor.pitch_scale = 0.55; add_child(_motor)
	for x: float in [-0.55, 0.55]: var l := SpotLight3D.new(); l.position = Vector3(x, 2.6, 1.25); l.rotation_degrees = Vector3(-10, 180, 0); l.spot_range = 26; l.spot_angle = 34; l.light_energy = 9; l.light_color = Color(1, 0.93, 0.8); l.shadow_enabled = x > 0; l.light_volumetric_fog_energy = 1.6; l.visible = false; add_child(l); _lichter.append(l)
static func braucht_kanister() -> int: return maxi(2, ceili(Flugzeug.bedarf() * 0.5))
## Ab diesem Tag traegt das Eis
static func ab_tag() -> int: return maxi(2, ceili(Netz.tage * 0.6))
func _fehlt() -> Array: return BRAUCHT.keys().filter(func(a: StringName) -> bool: return drin.get(a, 0) < BRAUCHT[a])
func fertig() -> bool: return _fehlt().is_empty() and kanister >= braucht_kanister()
func anteil() -> float:
	var s := 0.0; var n := 0.0
	for a: StringName in BRAUCHT: s += drin.get(a, 0); n += BRAUCHT[a]
	return (s + mini(kanister, braucht_kanister()) * 3.0) / (n + braucht_kanister() * 3.0)
func _was(sp: Node) -> StringName:
	for a: StringName in _fehlt(): if sp.inventar.hat(a): return a
	return &"kanister" if kanister < braucht_kanister() and sp.inventar.hat(&"kanister") else &""
func hinweis(sp: Node) -> String:
	if not gelesen or sp.zaehler.get("raupe", 0) == 0: return "Durch die vereiste Scheibe sehen"
	if laeuft: return "!Der Motor wird warm: %d %%   Bleibt in der Nähe!" % roundi(warm / WARM * 100) if warm < WARM else "Abfahren, über das Eis"
	var a := _was(sp)
	if a == &"kanister": return "Tanken   (%d von %d Kanistern)" % [kanister, braucht_kanister()]
	if a != &"": return "%s   (%s %d von %d)" % [TEXT[a], Beute.daten(a).name, drin.get(a, 0), BRAUCHT[a]]
	if not fertig():
		var l := _fehlt().map(func(x: StringName) -> String: return "%s %d/%d" % [Beute.daten(x).name, drin.get(x, 0), BRAUCHT[x]]); if kanister < braucht_kanister(): l.append("Kerosin %d/%d" % [kanister, braucht_kanister()])
		return "!Es fehlt: " + ", ".join(l)
	if sp.welt.tag() < ab_tag(): return "!Fahrbereit. Aber das Eis trägt erst ab Tag %d" % ab_tag()
	return "Motor starten   (laut! Alle werden kommen)"
func zweit(_sp: Node) -> String: return ""
func dauer() -> float: return 0.0 if not gelesen else 1.6
func beginnt() -> void: Ton.ort(self, "zerlegen", -8.0)
func benutzen(sp: Node) -> void:
	if not gelesen or sp.zaehler.get("raupe", 0) == 0:
		sp.zaehler["raupe"] = 1; sp.hud.nachher(func() -> void: sp.hud.zeige_text("Ove", "Er sitzt am Steuer, die Mütze im Gesicht, die Hände im Schoß. Auf dem Beifahrersitz liegt eine Hundedecke, ordentlich zusammengelegt.\n\nAm Armaturenbrett klebt ein Zettel: „Kette gerissen, Batterie tot. Sonst wäre ich längst über die Bucht. Das Eis trägt, sobald es ein paar Tage so kalt bleibt. Wer sie flickt: Lasst sie warmlaufen. Und seid nicht allein dabei, man hört sie bis zur Fracht.“", "Zweiter Weg hinaus: Schneeraupe flicken, %d Kanister, Abfahrt ab Tag %d. Früher als der Flug, dafür mit weniger Erfahrung." % [braucht_kanister(), ab_tag()]))
		sp.hud._zeige_ziele(sp.hud._zielstufe); Netz.bitte(self, "lies"); return
	if laeuft and warm >= WARM: Netz.bitte(self, "abfahrt"); return
	var a := _was(sp)
	if a != &"" and sp.inventar.weg(a): sp.ton("bauen", -6); sp.zaehler.gebaut += 1; Netz.bitte(self, "einbau", [a]); return
	if fertig() and not laeuft: Netz.bitte(self, "start")
func host_lies(_id: int) -> void: gelesen = true; Netz.stand(self)
func host_einbau(id: int, a: StringName) -> void:
	if a == &"kanister":
		if kanister >= braucht_kanister(): Netz.an(id, "bekommen", [[a]]); return
		kanister += 1
	elif drin.get(a, 0) >= BRAUCHT.get(a, 0): Netz.an(id, "bekommen", [[a]]); return
	else: drin[a] = drin.get(a, 0) + 1
	if fertig(): Netz.melde("Die Schneeraupe ist fahrbereit.")
	Netz.stand(self)
func host_start(_id: int) -> void:
	if laeuft or not fertig() or Netz.runde.get_node("Welt").tag() < ab_tag(): return
	laeuft = true; warm = 0; _welle = 0; Netz.stand(self); _zeige(); Netz.melde("Der Motor läuft. Haltet durch, bis er warm ist!"); Netz.runde.laerm(global_position, 60.0)
func _process(dt: float) -> void:
	if not laeuft or weg: return
	_motor.pitch_scale = 0.5 + 0.18 * warm / WARM + 0.02 * sin(Time.get_ticks_msec() / 90.0)
	if not Netz.host() or Netz.runde.vorbei: return
	var da := Netz.alle_figuren().any(func(f: Node3D) -> bool: return f.lebt and not f.liegt and f.global_position.distance_to(global_position) < 18)
	if da: warm = minf(warm + dt, WARM)
	_takt -= dt; if _takt <= 0: _takt = 1.0; Netz.stand(self)
	if _welle < 3 and warm > [2.0, 28.0, 54.0][_welle]:
		_welle += 1; var r: Node = Netz.runde; var l: Array = [&"arbeiter", &"gestrandete", &"security"].filter(func(g: StringName) -> bool: return not r.friede(g))
		r.ueberfall(l[_welle % l.size()], clampi(1 + _welle + r.get_node("Welt").tag() / 6, 2, 6)); Netz.melde(["Da kommen die Ersten.", "Noch mehr. Haltet die Raupe!", "Gleich ist er warm. Eine Welle noch!"][_welle - 1])
	if warm >= WARM and _welle < 4: _welle = 4; Netz.stand(self); Netz.melde("Der Motor ist warm. Alle an die Schneeraupe, und dann los!")
func host_abfahrt(id: int) -> void:
	if weg or warm < WARM: return
	for f in Netz.alle_figuren(): if f.lebt and (f.global_position.distance_to(global_position) > 10 or f.liegt): Netz.an(id, "meldung", ["Es sind noch nicht alle da."]); return
	weg = true; Netz.runde.vorbei = true; Netz.loeschen(); Netz.zeige("raupe", [])
func _zeige() -> void:
	for l in _lichter: l.visible = laeuft
	if laeuft and not _motor.playing: _motor.play()
	elif not laeuft: _motor.stop()
	if laeuft and _rauch == null:
		var f: Node3D = load("res://skripte/feuertonne.gd").new(); _rauch = f._teilchen(16, 2.4, Vector3(0.03, 0.01, 0.03), 0.9, 1.3, [Color(0.2, 0.2, 0.2, 0.0), Color(0.16, 0.16, 0.17, 0.22), Color(0.3, 0.3, 0.32, 0.1), Color(0.3, 0.3, 0.3, 0.0)], 0.8); f.remove_child(_rauch); add_child(_rauch); f.free(); _rauch.position = Vector3(0.68, 2.75, -0.5)
	if _rauch: _rauch.emitting = laeuft
func merken() -> Dictionary: return {"d": drin, "k": kanister, "g": gelesen, "l": laeuft, "w": warm, "n": _welle}
func erinnern(d: Dictionary) -> void: drin = d.d; kanister = d.k; gelesen = d.g; var neu_: bool = laeuft != d.l; laeuft = d.l; warm = d.w; _welle = d.n; if neu_: _zeige()

## Die Abfahrt: durch das Tor, eine Kurve, hinaus in den Schnee. Kamera wartet draussen
func abfahrt(hud: Node) -> void:
	weg = true; laeuft = true; _zeige(); collision_layer = 0; var kam := Camera3D.new(); Netz.runde.add_child(kam); kam.fov = 52; kam.make_current()
	for t: Node3D in get_tree().get_nodes_in_group("tuer"): if t.name == "TorWinter": t.visible = false; t.collision_layer = 0
	var p := global_position; var ku := Curve3D.new(); ku.add_point(p, Vector3.ZERO, Vector3(0, 0, 4)); ku.add_point(p + Vector3(0.5, 0, 12), Vector3(0, 0, -4), Vector3(1.5, 0, 4)); ku.add_point(p + Vector3(12, 0, 17), Vector3(-6, 0, 0), Vector3(9, 0, 0)); ku.add_point(p + Vector3(60, 0, 15))
	kam.global_position = p + Vector3(6.5, 1.7, 13.5); var s := 0.0; var t0 := Time.get_ticks_msec(); var blende := false
	while is_inside_tree():
		var t := (Time.get_ticks_msec() - t0) / 1000.0; var dt := get_process_delta_time(); s += clampf(t - 0.8, 0, 5) * 1.35 * dt; _motor.pitch_scale = 0.6 + clampf(t * 0.06, 0, 0.35)
		var a := ku.sample_baked(s); var b := ku.sample_baked(s + 1.2); global_position = a + Vector3(0, 0.012 * sin(t * 31), 0); rotation.y = atan2(b.x - a.x, b.z - a.z)
		kam.global_position += Vector3(0.25, 0.10, 0) * dt; kam.look_at(kam.global_position.lerp(global_position + Vector3(0, 1.5, 0), 1.0))
		if t > 9.0 and not blende: blende = true; hud.blende(1.0, 1.6)
		if t > 11.0: break
		await get_tree().process_frame
	hud.ende("eis")
