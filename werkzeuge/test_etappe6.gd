extends "res://werkzeuge/test_etappe4.gd"
# Version 6: Tower, Gepaeckkeller, Kabine und Lounge, Bauen auf jeder Hoehe, zufrierende Bereiche, Bodenradar
func _initialize() -> void:
	await process_frame
	OS.set_environment("SPIEL_TEST", "1"); n = root.get_node("Netz"); root.get_node("Einstellungen").vollbild = false
	var sp = await neu(5); var r := current_scene; var w = sp.welt; ruhe(); await warte(0.6); sp.inventar.max_kg = 300.0
	var start := Vector3(0, 0, 6)
	for z: Array in [["Gepäckkeller", Vector3(3, -3.4, 4)], ["Gepäckkeller", Vector3(-1.4, -3.4, 25)], ["Tower", Vector3(17.1, 1.85, -27.4)], ["Tower", Vector3(20, 9.25, -26)], ["Flugzeugkabine", Vector3(3, 2.8, -32.6)], ["Lounge", Vector3(13, 3.6, 29)]]:
		ok(weg(start, z[1]) < 1.0 and w.ort(z[1])[0] == z[0], "%s erreichbar (%.1f m Rest, %s)" % [z[0], weg(start, z[1]), w.ort(z[1])[0]])
		ok(w.LAGE.has(z[0]), "  Vor- und Nachteile stehen da")
	# Alles Durchsuchbare in den neuen Bereichen ist zu Fuss erreichbar
	var zahl := 0
	for b: Node3D in get_nodes_in_group("behaelter"):
		if not w.ort(b.global_position)[0] in ["Gepäckkeller", "Tower", "Flugzeugkabine", "Lounge"]: continue
		zahl += 1; var d := 9.0
		for i in 8: var q := b.global_position + Vector3(1.3, 0, 0).rotated(Vector3.UP, i * PI / 4); var h: float = [-3.4, 0.0, 2.8, 3.6, 9.25].reduce(func(m: float, v: float) -> float: return v if absf(v - q.y) < absf(m - q.y) and v <= q.y + 0.3 else m, -99.0); q.y = h; d = minf(d, weg(start, q))
		if d > 0.8: ok(false, "%s in %s unerreichbar (%.1f m)" % [b.titel, w.ort(b.global_position)[0], d])
	ok(zahl >= 12, "%d Behaelter in den neuen Bereichen" % zahl)
	# Treppen laufen: Spieler hinunter in den Keller, Gegner hinauf in den Tower
	var g = gegner(&"arbeiter", Vector3(19, 0.05, -20)); g.set_physics_process(true); g.suche(Vector3(20, 9.25, -26), true)
	ok(await bis(func() -> bool: return g.global_position.y > 8.8, 40), "Gegner steigt in die Kanzel (%.1f m)" % g.global_position.y); n.entferne(g)
	var pfad := NavigationServer3D.map_get_path(r.get_world_3d().navigation_map, Vector3(-17, 0, -6), Vector3(-9, -3.4, 0), true)
	sp.global_position = Vector3(-17, 0.02, -6); sp.set_physics_process(true); await warte(0.2)
	for p: Vector3 in pfad:
		var t0 := Time.get_ticks_msec(); taste(KEY_W, true)
		while Vector2(p.x - sp.global_position.x, p.z - sp.global_position.z).length() > 0.35 and Time.get_ticks_msec() - t0 < 6000:
			sp._blick = Vector2(atan2(sp.global_position.x - p.x, sp.global_position.z - p.z), 0); await physics_frame
	taste(KEY_W, false); ok(sp.global_position.y < -3.2, "Spieler geht die Kellertreppe hinunter (%.1f m)" % sp.global_position.y)
	# Bauen auf jeder Hoehe
	for i in 8: gib(sp, [&"holz", &"holz", &"metall", &"stoff"])
	for z: Array in [["Keller", Vector3(4, -3.38, 3), Vector3(6, -3.4, 3)], ["Kanzel", Vector3(20.6, 9.27, -25), Vector3(20.6, 9.25, -28)], ["Lounge", Vector3(13, 3.62, 29), Vector3(15, 3.6, 29)]]:
		await schau(sp, z[1], z[2]); sp.bauen.waehle(&"windschutz"); await warte(0.2)
		ok(sp.bauen._gut and absf(sp.bauen._geist.global_position.y - z[2].y) < 0.05, "%s: Bauplatz auf Bodenhoehe (%.2f)" % [z[0], sp.bauen._geist.global_position.y]); ok(sp.bauen.setzen(), "  gebaut"); sp.bauen.abbrechen(); await warte(0.2)
		ok(get_nodes_in_group("windschutz").any(func(k: Node3D) -> bool: return absf(k.global_position.y - z[2].y) < 0.05), "  steht auf der richtigen Ebene")
	var haengt := false
	for t: Vector3 in [Vector3(-19.1, 0, -2.5), Vector3(-23, 0, 10.4), Vector3(19, 0, 6.8), Vector3(-5, 0, 32)]: if sp.bauen._steht(t, 0.0, Vector3(1, 0.3, 2)): haengt = true; print("  haengt bei ", t)
	sp.bauen.plan = &""; ok(not haengt, "Ueber Treppen laesst sich nichts bauen")
	# Bodenradar
	sp.global_position = Vector3(20, 9.27, -26); w.stunde = 11.0; w.strom = true; ok(w.radar(), "Radar im Tower laeuft"); await tippe(KEY_M); await bild("plan6"); sp.hud.schliesse(); w.strom = false; ok(not w.radar(), "Ohne Strom kein Radar"); w.strom = true
	sp.global_position = Vector3(0, 0.02, 6); ok(not w.radar(), "Unten auch nicht")
	# Frost
	ok(range(4).map(func(i: int) -> int: return w.frosttag(i)) == [3, 3, 4, 5], "Frosttage bei fuenf Tagen"); ok(not w.frost("Gates"), "Am ersten Tag ist nichts vereist")
	var kiste: Node3D = get_nodes_in_group("behaelter").filter(func(b: Node3D) -> bool: return w.ort(b.global_position)[0] == "Gates" and not b.offen and b.schloss == &"")[0]; var vorher: float = kiste.dauer()
	w.stunde = 24 * 2 + 11.0; await warte(0.4); ok(w.frost("Gates") and not w.frost("Frachthalle"), "Am dritten Tag frieren die Gates zu"); ok(r.find_children("FrostGates", "", true, false)[0].visible, "  und es ist zu sehen")
	ok(kiste.dauer() > vorher * 3, "Vereiste Kiste dauert laenger (%.1f statt %.1f s)" % [kiste.dauer(), vorher]); var f: Node = n.erzeuge("bau", &"feuertonne", kiste.global_position + Vector3(1.2, 0, 0), 0.0); f.vorrat = 5.0; f.an = true; await warte(0.2); ok(is_equal_approx(kiste.dauer(), vorher), "Feuer daneben taut sie auf"); n.entferne(f)
	# Keller: nachts waermer als oben
	w.stunde = 24 * 3 + 3.0; await warte(0.1); ok(w.temperatur(Vector3(3, -3.4, 4)) > w.temperatur(Vector3(0, 0, 20)) + 3, "Im Keller ist es nachts waermer (%.0f gegen %.0f Grad)" % [w.temperatur(Vector3(3, -3.4, 4)), w.temperatur(Vector3(0, 0, 20))])
	# Neue Auftraege
	var au: Node = r.auftraege; for a: StringName in [&"antenne", &"suppe"]: if not a in au.fertig: au.fertig.append(a)
	ok(&"radar" in au.offene("Marit") and &"packer" in au.offene("Karin"), "Neue Auftraege offen"); au.host_annehmen(1, &"radar"); au.host_finde(1, &"turm1"); au.host_annehmen(1, &"packer"); au.host_finde(1, &"keller2"); ok(&"radar" in au.fertig and &"packer" in au.fertig and &"apotheke" in au.offene("Karin"), "Wachbuch und Kreideschrift gefunden")
	# Speichern: Gebautes bleibt auf seiner Ebene
	n.sichern(); var s: Dictionary = n.spielstand(); sp = await neu(5, s); w = sp.welt; ok(get_nodes_in_group("windschutz").any(func(k: Node3D) -> bool: return k.global_position.y > 9.0) and w.frost("Gates"), "Nach dem Laden steht der Windschutz noch im Tower"); n.loeschen()
	print("Ergebnis: %d Fehler" % fehler if fehler == 0 else "FEHLER GESAMT: %d" % fehler); quit(1 if fehler else 0)
