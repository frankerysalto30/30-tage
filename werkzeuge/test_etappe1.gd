extends SceneTree
# Spielt Etappe 1 mit echten Tasteneingaben durch. Aufruf: godot --headless --path . -s werkzeuge/test_etappe1.gd
var fehler := 0
func ok(b: bool, t: String) -> void:
	print(("OK      " if b else "FEHLER  ") + t)
	if not b: fehler += 1
func taste(k: Key, an: bool) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = an; Input.parse_input_event(e)
func tippe(k: Key) -> void:
	taste(k, true); await physics_frame; await process_frame; taste(k, false); await physics_frame; await process_frame
func warte(s: float) -> void: await create_timer(s).timeout
func bild(n: String) -> void:
	if OS.has_environment("BILDER"): await process_frame; await process_frame; root.get_texture().get_image().save_jpg("%s/%s.jpg" % [OS.get_environment("BILDER"), n], 0.9)
func schau(sp: Node, von: Vector3, auf: Vector3) -> void:
	sp.global_position = von; sp.velocity = Vector3.ZERO; sp.reset_physics_interpolation()
	var d: Vector3 = auf - (von + Vector3(0, sp._hoehe, 0)); sp._blick = Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))
	for i in 3: await physics_frame; await process_frame
## Die Koffer in der Gepaeckausgabe, wo alle anfangen
func koffer() -> Array: return current_scene.get_node("Koffer").get_children().filter(func(k: Node) -> bool: return not k.is_queued_for_deletion())
# Eine automatisch angezogene Jacke belegt keinen Platz im Rucksack.
# Vergleiche jede Sorte einschließlich der tatsächlich enthaltenen Schüsse.
func gesamt(sp: Node, k: Node) -> Dictionary:
	var menge: Dictionary = sp.patronen.duplicate()
	for art: StringName in sp.inventar.inhalt + sp.zustand.an:
		menge[art] = menge.get(art, 0) + 1
	var gezaehlt := {}
	for art: StringName in k.inhalt:
		if sp.patronen.has(art):
			if not gezaehlt.has(art): menge[art] += k.schusszahl(art)
			gezaehlt[art] = true
		else: menge[art] = menge.get(art, 0) + 1
	return menge

func _initialize() -> void:
	await process_frame
	change_scene_to_file("res://szenen/raum.tscn"); await process_frame; await process_frame
	var db := root.get_node("Beute"); var sp := current_scene.get_node("Spieler"); var inv = sp.inventar; var hud = sp.hud
	root.get_node("Einstellungen").vollbild = false
	await warte(0.6)
	ok(sp.is_on_floor(), "Figur steht auf dem Boden")
	var p0: Vector3 = sp.global_position; taste(KEY_W, true); await warte(1.0); var weit := p0.distance_to(sp.global_position); taste(KEY_W, false); ok(weit > 1.0, "W laeuft vorwaerts (%.1f m)" % weit)
	sp._blick.x = 0; taste(KEY_W, true); taste(KEY_SHIFT, true); sp.global_position = Vector3(11.3, 0.05, 2.5); await warte(3.5); taste(KEY_W, false); taste(KEY_SHIFT, false); ok(sp.global_position.z > -8.9 and sp.global_position.z < -5, "Fensterfront haelt die Figur auf (z=%.2f)" % sp.global_position.z)
	sp.global_position = Vector3(3.9, 0.05, -4.8); taste(KEY_W, true); await warte(3.0); taste(KEY_W, false); ok(sp.global_position.z > -9.0, "Auch durch die kaputte Scheibe kommt man nicht raus (z=%.2f)" % sp.global_position.z)
	var alle := koffer(); ok(alle.size() == 18, "18 Koffer im Raum"); ok(alle.all(func(k: Node) -> bool: return k.inhalt.size() > 0), "Jeder Koffer enthaelt etwas")
	# Koffer mit gehaltenem E oeffnen, liegend und stehend
	for nr in [false, true]:
		var k: Node3D = alle.filter(func(x: Node) -> bool: return x.steht == nr and x.position.y < 0.1 and x.position.distance_to(Vector3(-4.6 if not nr else 6.3, 0, 4.1 if not nr else 6.9)) < 0.1)[0]
		await schau(sp, k.global_position + (Vector3(0.9, 0.02, 0.7) if not nr else Vector3(-0.3, 0.02, -1.2)), k.global_position + Vector3(0, 0.2, 0))
		ok(sp._ziel == k, "Blick trifft den Koffer"); await bild("hinweis_%s" % nr)
		await tippe(KEY_E); await warte(1.6)
		ok(k.offen and hud._rucksack.visible, "Antippen oeffnet, Fenster zeigt den Inhalt"); await bild("koffer_%s" % nr)
		var vorher := gesamt(sp, k)
		var zahl: int = k.inhalt.size()
		await tippe(KEY_R)
		var nachher := gesamt(sp, k)
		ok(k.inhalt.size() < zahl and nachher == vorher, "Alles nehmen (R): Bestand je Sorte erhalten (%s)" % [nachher])
		if hud._rucksack.visible: await tippe(KEY_ESCAPE)
		ok(not hud._rucksack.visible and sp.bedienbar, "Fenster ist zu, Figur wieder steuerbar"); await bild("offen_%s" % nr)
	# Reproduzierbarer Grenzfall: nur tragbare Kleidung, danach nur Munition.
	inv.inhalt.clear()
	sp.zustand.an.clear()
	sp._traglast()
	var probe: Node = alle[0]
	probe.inhalt.assign([&"jacke"])
	sp.zeige_koffer(probe)
	var kleidung := gesamt(sp, probe)
	await tippe(KEY_R)
	ok(probe.inhalt.is_empty() and inv.inhalt.is_empty() and &"jacke" in sp.zustand.an and kleidung == gesamt(sp, probe), "Koffer nur mit Jacke: direkt angezogen")
	probe.inhalt.assign([&"patronen_jagd"])
	sp.zeige_koffer(probe)
	var schuss := gesamt(sp, probe)
	await tippe(KEY_R)
	ok(probe.inhalt.is_empty() and inv.inhalt.is_empty() and schuss == gesamt(sp, probe), "Koffer nur mit Munition: alle Patronen im Vorrat")
	# Einzelstueck und Lampe
	inv.inhalt.clear(); await tippe(KEY_F); ok(not sp.lampe.visible, "Ohne Taschenlampe kein Licht")
	var la: Node3D = current_scene.find_child("Lampe", true, false) if current_scene.get_node_or_null("Einzelstuecke/Lampe") == null else current_scene.get_node("Einzelstuecke/Lampe")
	await schau(sp, Vector3(9.2, 0.02, -0.15), la.global_position + Vector3(0, 0.02, 0)); await bild("lampe"); await tippe(KEY_E); ok(inv.hat(&"lampe"), "Taschenlampe vom Tresen genommen"); await tippe(KEY_F); ok(sp.lampe.visible, "Taschenlampe leuchtet")
	# erreichbar?
	for k in alle:
		var gut := false
		for w in 16:
			if gut: break
			for r: float in [0.8, 1.2, 1.6]:
				var p: Vector3 = k.global_position + Vector3(cos(w * TAU / 16) * r, 0, sin(w * TAU / 16) * r); p.y = 0.05
				var f := PhysicsShapeQueryParameters3D.new(); var c := CapsuleShape3D.new(); c.radius = 0.29; c.height = 1.7; f.shape = c; f.transform.origin = p + Vector3(0, 0.92, 0); f.collision_mask = 1
				var raum: PhysicsDirectSpaceState3D = sp.get_world_3d().direct_space_state
				if absf(p.x) > 12.6 or absf(p.z) > 8.6 or not raum.intersect_shape(f, 1).is_empty(): continue
				var s := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.68, 0), k._form.global_position, 3); var t := raum.intersect_ray(s)
				if t and t.collider == k and (t.position as Vector3).distance_to(s.from) < 2.25: gut = true; break
		if not gut: ok(false, "Koffer bei %s nicht erreichbar" % k.global_position)
	ok(true, "Erreichbarkeit aller Koffer geprueft")
	# Gewichtsgrenze, Ablegen, Pause
	inv.inhalt.clear(); for i in 30: inv.hinzu(&"jacke")
	ok(inv.gewicht() <= 18.001 and inv.inhalt.size() == 11, "Rucksack stoppt bei 18 kg (%.1f)" % inv.gewicht())
	await schau(sp, Vector3(2.0, 0.02, 7.0), Vector3(2.0, 0.6, 5.5)); await tippe(KEY_TAB); ok(hud._rucksack.visible, "Tab oeffnet den Rucksack"); hud._raus(&"jacke"); ok(inv.inhalt.size() == 10, "Ablegen nimmt eins heraus"); await tippe(KEY_TAB); await warte(1.2)
	var neu := current_scene.get_node("Dynamik").get_children().filter(func(x: Node) -> bool: return x is RigidBody3D); ok(neu.size() == 1 and neu[0].global_position.y > -0.05 and neu[0].global_position.y < 1.0, "Abgelegtes liegt am Boden (Hoehe %.2f)" % (neu[0].global_position.y if neu.size() else -9.0))
	await tippe(KEY_ESCAPE); ok(paused and hud._pause.visible, "Esc pausiert"); await bild("pause"); await tippe(KEY_ESCAPE); ok(not paused, "Esc setzt fort")
	taste(KEY_CTRL, true); await warte(0.5); ok(sp.form.shape.height < 1.2, "Strg duckt"); taste(KEY_CTRL, false); await warte(0.5); ok(sp.form.shape.height > 1.7, "Loslassen steht wieder auf")
	await bild("ende"); print("Ergebnis: %d Fehler" % fehler); quit(1 if fehler else 0)
