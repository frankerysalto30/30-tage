class_name Flugzeug
extends StaticBody3D
## Die Zweimotorige im Hangar: Teile einbauen, tanken, am Tag des Auges starten.

const ZIEL := 420                # Kilometer bis Hoevik
const TEILE := {&"batterie": "Batterie", &"zuendkerzen": "Zündkerzen", &"hydraulik": "Hydrauliköl", &"enteiser": "Enteiser"}
var drin: Array = []             # eingebaute Teile
var kanister := 0
var gestartet := false

func _ready() -> void: add_to_group("merkbar"); add_to_group("flugzeug"); collision_mask = 0
## So viele Kanister braucht es ohne Gepaeck gerade so
static func bedarf() -> int: return {3: 3, 5: 4, 10: 6, 30: 10}.get(Netz.tage, 6)
func reichweite() -> int:
	var kg := 0.0; var n := 0
	for f in Netz.alle_figuren(): if f.lebt: n += 1; kg += f.inventar.gewicht() if f is Spieler else float(f.last)
	return int((ZIEL * 1.06 / bedarf()) * kanister * (1.0 - 0.14 * kg / maxf(12.0 * n, 1)))
func _fehlt() -> Array: return TEILE.keys().filter(func(t: StringName) -> bool: return t not in drin)

func _was(sp: Node) -> StringName:
	for t: StringName in _fehlt(): if sp.inventar.hat(t): return t
	return &"kanister" if sp.inventar.hat(&"kanister") and kanister < bedarf() + 4 else &""
func hinweis(sp: Node) -> String:
	var t := _was(sp)
	if t == &"kanister": return "Kerosin einfüllen   (Reichweite %d von %d km)" % [reichweite(), ZIEL]
	if t != &"": return "%s einbauen" % TEILE[t]
	var f := _fehlt()
	if f: return "!Es fehlt: %s.   Reichweite %d von %d km" % [", ".join(f.map(func(x: StringName) -> String: return TEILE[x])), reichweite(), ZIEL]
	return "!Startklar.   Reichweite %d von %d km" % [reichweite(), ZIEL]
func dauer() -> float: return 4.0
func beginnt() -> void: Ton.ort(self, "zerlegen", -8.0)
func benutzen(sp: Node) -> void:
	var t := _was(sp)
	if t != &"" and sp.inventar.weg(t): Netz.bitte(self, "einbau", [t]); sp.ton("bauen", -6); sp.zaehler.gebaut += 1
func host_einbau(id: int, t: StringName) -> void:
	if t == &"kanister": kanister += 1
	elif t in drin: Netz.an(id, "bekommen", [[t]]); return
	else: drin.append(t); Netz.melde("%s eingebaut. %s" % [TEILE[t], "Alle Teile sind drin." if _fehlt().is_empty() else "Noch %d Teile." % _fehlt().size()])
	Netz.stand(self)
func zweit(sp: Node) -> String:
	if _fehlt() or kanister == 0: return ""
	if not sp.welt.auge(): return "!Starten: Bei diesem Sturm hebt sie nicht ab. Das Auge kommt an Tag %d" % sp.welt.fenster_tag()
	return "Starten%s" % ("" if reichweite() >= ZIEL else "  (reicht nur für %d km!)" % reichweite())
func zerlegen(_sp: Node) -> void: Netz.bitte(self, "start")
func host_start(id: int) -> void:
	if gestartet or _fehlt() or kanister == 0 or not Netz.runde.get_node("Welt").auge(): return
	for f in Netz.alle_figuren():
		if f.lebt and (f.global_position.distance_to(global_position) > 11 or f.liegt): Netz.an(id, "meldung", ["Es sind noch nicht alle an der Maschine."]); return
	gestartet = true; var km := reichweite(); Netz.runde.vorbei = true; Netz.loeschen(); Netz.zeige("flug", [km])
func merken() -> Dictionary: return {"d": drin, "k": kanister}
func erinnern(d: Dictionary) -> void: drin = d.d; kanister = d.k

## Der Abflug, bei allen zu sehen. Kamera folgt der Maschine aus dem Hangar in die Wolken.
func abflug(km: int, hud: Node) -> void:
	var kam := Camera3D.new(); Netz.runde.add_child(kam); kam.fov = 60; kam.make_current(); collision_layer = 0
	var tore := get_tree().get_nodes_in_group("hangartor"); var tw := create_tween().set_parallel(); var start := global_position; var r := global_basis.z.normalized(); var seite := global_basis.x
	for t: Node3D in tore: tw.tween_property(t, "position:z", t.position.z + 9.6 * signf(t.position.z - start.z), 3.0)
	var motor := AudioStreamPlayer.new(); motor.stream = load("res://sounds/motor.wav"); motor.volume_db = -8; add_child(motor); motor.play()
	var t0 := Time.get_ticks_msec(); var weg := 0.0; var hoch := 0.0; var blende := false
	while is_inside_tree():
		var t := (Time.get_ticks_msec() - t0) / 1000.0; var dt := get_process_delta_time(); var v := 0.0 if t < 3 else minf((t - 3) * (t - 3) * 0.9, 48); weg += v * dt
		if weg > 70: hoch += minf((weg - 70) * 0.05, 7) * dt
		global_position = start + r * weg + Vector3(0, hoch, 0); rotation.x = -minf(hoch * 0.03, 0.14); motor.pitch_scale = clampf(0.6 + t * 0.1, 0.6, 1.5)
		for p in [1, 2]: var q := find_child("Propeller%d" % p, true, false) as Node3D; if q: q.rotation.z += dt * minf(t * 14, 60)
		var hinten := start + r * minf(weg * 0.86 + 11, 95) + seite * lerpf(6.0, 12.0, clampf((weg - 16) / 40, 0, 1)) + Vector3(0, 2.2, 0); kam.global_position = kam.global_position.lerp(hinten, 1 - exp(-3 * dt)) if t > 0.1 else hinten; kam.look_at(global_position + Vector3(0, 1.8, 0))
		if t > 11.5 and not blende: blende = true; hud.blende(1.0, 1.4)
		if t > 13.4: break
		await get_tree().process_frame
	motor.queue_free(); hud.flug(km)
