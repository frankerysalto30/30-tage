extends "res://werkzeuge/test_etappe3.gd"
# Neue Waffen, Werfen, Fallen, Lagerkiste, Bauen ueberall, Tauschhandel mit Waffenruhe, Versorgungspaket
func gegner(gr: StringName, ort: Vector3, extra := {}) -> Node: var g = n.erzeuge("gegner", gr, ort, 0.0, {"waffe": &"faust"}.merged(extra, true)); g.set_physics_process(false); return g
func maus(k: MouseButton, an: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = k; e.pressed = an; Input.parse_input_event(e)
func linksklick() -> void: maus(MOUSE_BUTTON_LEFT, true); await warte(0.1); maus(MOUSE_BUTTON_LEFT, false); await warte(0.2)
func gib(sp: Node, l: Array) -> void: sp.netz_bekommen(l)
func _initialize() -> void:
	await process_frame
	OS.set_environment("SPIEL_TEST", "1"); n = root.get_node("Netz"); root.get_node("Einstellungen").vollbild = false
	var W: GDScript = load("res://skripte/waffen.gd"); var B: GDScript = load("res://skripte/bauwerk.gd"); var db := root.get_node("Beute")
	var sp = await neu(5); var r := current_scene; var w = sp.welt; ruhe(); await warte(0.3); sp.inventar.max_kg = 200.0
	for g in get_nodes_in_group("gegner"): if g.gruppe != &"gestrandete": n.entferne(g)
	for a: StringName in W.ARTEN: if a != &"faust" and (not db.ARTEN.has(a) or not ResourceLoader.exists("res://texturen/symbole/%s.png" % a) or W.ARTEN[a].has("ton") and not ResourceLoader.exists("res://sounds/%s.wav" % W.ARTEN[a].ton)): ok(false, "Waffe %s unvollstaendig" % a)
	# Schiessen: Armbrust leise, Jagdgewehr mit Zielfernrohr
	gib(sp, [&"armbrust", &"bolzen", &"jagdgewehr", &"patronen_jagd", &"mp", &"munition", &"munition", &"munition"])
	for a: StringName in [&"armbrust", &"jagdgewehr", &"mp"]:
		await schau(sp, Vector3(0, 0.02, 7), Vector3(0, 1.2, -3)); var g = gegner(&"arbeiter", Vector3(0, 0.05, -3)); g.leben = 100.0; await warte(0.2)
		sp.nutze(a); await warte(0.5); await tippe(KEY_R); await warte(W.ARTEN[a].laden + 0.3); ok(sp.magazin.get(a, 0) == W.ARTEN[a].magazin, "%s geladen (%d)" % [a, sp.magazin.get(a, 0)])
		await bild("w_" + a); maus(MOUSE_BUTTON_RIGHT, true); await warte(0.7); await bild("z_" + a)
		if a == &"jagdgewehr": ok(sp.hud._fern.visible and sp.kamera.fov < 30, "Zielfernrohr (Blickfeld %.0f)" % sp.kamera.fov)
		else: ok(not sp.hud._fern.visible, "%s ohne Zielfernrohr" % a)
		await schau(sp, Vector3(0, 0.02, 7), Vector3(0, 1.2, -3)); maus(MOUSE_BUTTON_LEFT, true); await warte(0.5); maus(MOUSE_BUTTON_LEFT, false); maus(MOUSE_BUTTON_RIGHT, false); await warte(0.1)
		ok(not is_instance_valid(g) or g.leben < 60, "%s trifft" % a); if is_instance_valid(g): n.entferne(g)
		await warte(0.3)
	for a: StringName in [&"hockeyschlaeger", &"bratpfanne"]:
		gib(sp, [a]); var g = gegner(&"arbeiter", Vector3(0, 0.05, 5.6)); await schau(sp, Vector3(0, 0.02, 7), Vector3(0, 1.3, 5.6)); sp.nutze(a); await warte(0.5); await bild("w_" + a)
		maus(MOUSE_BUTTON_LEFT, true); await warte(0.2); maus(MOUSE_BUTTON_LEFT, false); await warte(0.7); ok(g.leben < 90, "%s trifft (%.0f)" % [a, g.leben]); n.entferne(g); await warte(0.2)
	# Werfen
	gib(sp, [&"whisky"]); sp.nutze(&"whisky"); ok(sp.inventar.hat(&"leerflasche"), "Whisky hinterlaesst eine leere Flasche")
	var horcher = gegner(&"arbeiter", Vector3(6, 0.05, -4)); await schau(sp, Vector3(0, 0.02, 7), Vector3(3, 1.2, -2)); await tippe(KEY_1 + sp.leiste.find(&"leerflasche")); ok(sp.waffe == &"leerflasche", "Zahlentaste nimmt die Flasche"); await warte(0.5); await bild("w_flasche")
	maus(MOUSE_BUTTON_LEFT, true); await warte(0.1); maus(MOUSE_BUTTON_LEFT, false); await bis(func() -> bool: return horcher.zustand == 2, 4); ok(horcher.zustand == 2 and not sp.inventar.hat(&"leerflasche"), "Flasche lenkt den Gegner ab"); n.entferne(horcher)
	gib(sp, [&"molotow"]); var opfer = gegner(&"security", Vector3(0, 0.05, 0)); opfer.set_physics_process(false); await schau(sp, Vector3(0, 0.02, 7), Vector3(0, 0.4, 0)); sp.nutze(&"molotow"); await warte(0.5); await bild("w_molotow")
	maus(MOUSE_BUTTON_LEFT, true); await warte(0.1); maus(MOUSE_BUTTON_LEFT, false); await bis(func() -> bool: return get_node_count_in_group("brand") > 0, 4); ok(get_node_count_in_group("brand") == 1, "Brandflasche zuendet"); await warte(1.6); await bild("brand")
	ok(not is_instance_valid(opfer) or opfer.leben < 90, "Feuer verletzt den Gegner"); if is_instance_valid(opfer): n.entferne(opfer)
	await bis(func() -> bool: return get_node_count_in_group("brand") == 0, 12); ok(get_node_count_in_group("brand") == 0, "Feuer geht aus"); sp.nimm_waffe(&"")
	# Herstellen und Bauen, auch ausserhalb der Gepaeckausgabe
	gib(sp, [&"whisky", &"stoff"]); sp.bauen.herstellen(&"molotow"); ok(sp.inventar.hat(&"molotow") and not sp.inventar.hat(&"whisky"), "Brandflasche hergestellt")
	for i in 8: gib(sp, [&"holz", &"metall", &"stoff"])
	sp.hud.oeffne_bau(); await warte(0.2); await bild("bau"); sp.hud.schliesse()
	for q: Array in [[&"lagerkiste", Vector3(-8, 0.02, 20)], [&"alarm", Vector3(-4, 0.02, 19)], [&"nagelbrett", Vector3(-20, 0.02, -14)]]:
		for dx in [0, 1.5, 3, -1.5, 5, 7]:
			var p: Vector3 = q[1] + Vector3(dx, 0, 0); await schau(sp, p, p + Vector3(0, 0, 2.2)); sp.bauen.waehle(q[0]); await warte(0.1)
			if sp.bauen._gut: break
		ok(sp.bauen._gut, "%s hat Platz (%s)" % [q[0], w.ort(q[1])[0]]); ok(sp.bauen.setzen(), "%s gebaut" % q[0]); await warte(0.2)
	await schau(sp, Vector3(0, 0.02, -14), Vector3(0, 0, -17)); sp.bauen.waehle(&"windschutz"); await warte(0.1); ok(sp.bauen.plan == &"" or not sp.bauen._gut, "Windschutz geht draussen nicht"); sp.bauen.abbrechen()
	var ki: Node = get_nodes_in_group("bauwerk").filter(func(k: Node) -> bool: return k.get("titel") == "Lagerkiste")[0]; await schau(sp, ki.global_position + Vector3(0, 0.02, -1.3), ki.global_position + Vector3(0, 0.4, 0)); ok(sp._ziel == ki, "Lagerkiste im Blick"); n.bitte(ki, "lege", [&"stoff"]); ok(ki.inhalt.size() == 1 and ki.zweit(sp) == "", "Etwas hineingelegt")
	var fallen := {}; for k: Node in get_nodes_in_group("bauwerk"): if k.get("art"): fallen[k.art] = k
	var tg = gegner(&"arbeiter", fallen[&"nagelbrett"].global_position); await warte(0.4); ok(tg.zustand == 5 and tg.leben < 80 and not is_instance_valid(fallen[&"nagelbrett"]), "Nagelbrett haelt den Gegner auf"); n.entferne(tg)
	tg = gegner(&"arbeiter", fallen[&"alarm"].global_position); await warte(0.4); ok(fallen[&"alarm"]._pause > 5, "Dosenalarm schlaegt an"); n.entferne(tg)
	# Karin
	var t: Node = get_first_node_in_group("tausch"); ok(weg(Vector3(0, 0, 6), Vector3(20.4, 0, 20.4)) < 0.8, "Weg zu Karin"); await schau(sp, Vector3(20.3, 0.02, 20.4), t.global_position + Vector3(0, 0.6, 0)); ok(sp._ziel == t and t.offen(), "Karin im Blick"); await bild("karin")
	for i in 3: gib(sp, [&"suppe"])
	var suppen: int = sp.inventar.anzahl(&"suppe"); await tippe(KEY_E); await warte(0.2); ok(sp.hud._bau.visible, "Tauschfenster offen"); await bild("tausch")
	var knoepfe: Array = sp.hud._bauliste.get_children().filter(func(k: Node) -> bool: return k is Button); ok(knoepfe.size() == 6, "Waffenruhe, ein Auftrag und vier Angebote"); knoepfe[0].pressed.emit(); await warte(0.2)
	ok(r.friede(&"gestrandete") and sp.inventar.inhalt.filter(func(a: StringName) -> bool: return a == &"suppe").size() < suppen, "Waffenruhe erkauft")
	var ang: Array = t.heute()[0]; for a: StringName in ang[0]: for i in ang[0][a]: ok(sp.inventar.hinzu(a), "Tauschware im Rucksack")
	var vorher: int = sp.inventar.anzahl(ang[1][0]) + sp.zustand.an.count(ang[1][0]) + sp.patronen.get(ang[1][0], 0); sp.hud.oeffne_tausch(t); knoepfe = sp.hud._bauliste.get_children().filter(func(k: Node) -> bool: return k is Button); knoepfe[knoepfe.size() - 4].pressed.emit(); await warte(0.2)
	ok(sp.inventar.anzahl(ang[1][0]) + sp.zustand.an.count(ang[1][0]) + sp.patronen.get(ang[1][0], 0) > vorher and not t.frei(0), "Getauscht: %s gegen %s" % [ang[0], ang[1]])
	var wache = get_nodes_in_group("gegner").filter(func(x: Node) -> bool: return x.gruppe == &"gestrandete" and x.heimisch())[0]; wache.set_physics_process(true); await schau(sp, wache.global_position + Vector3(1.6, 0, 0), wache.global_position + Vector3(0, 1.4, 0)); await warte(2.0); ok(wache.ahnungslos() and wache.argwohn == 0, "Wache laesst mich in Ruhe")
	wache.set_physics_process(false); n.bitte(wache, "treffer", [5.0, Vector3.RIGHT, false, 0.1, false]); ok(not r.friede(&"gestrandete") and not t.offen(), "Angriff bricht die Waffenruhe")
	# Paket
	for g in get_nodes_in_group("gegner"): n.entferne(g)
	r.wirf_ab(); await warte(0.5); var pa: Node = get_first_node_in_group("abwurf"); ok(pa != null and pa.inhalt.size() >= 6, "Paket mit %d Dingen" % pa.inhalt.size())
	for p: Vector3 in r.ABWURF: if weg(Vector3(0, 0, 6), p + Vector3(1.2, 0, 0)) > 1.0: ok(false, "Abwurfort %s nicht erreichbar" % p)
	for g in get_nodes_in_group("gegner"): n.entferne(g)
	await schau(sp, pa.global_position + Vector3(4, 0.02, 5), pa.global_position + Vector3(0, 1.4, 0)); await warte(3.0); await bild("abwurf"); await schau(sp, pa.global_position + Vector3(0, 0.02, 1.4), pa.global_position + Vector3(0, 0.4, 0)); ok(sp._ziel == pa, "Paket im Blick")
	# Speichern und Laden
	var stand: Dictionary = bytes_to_var(var_to_bytes(n.schnappschuss())); n.einlesen(stand); await warte(0.3)
	var ki2: Array = get_nodes_in_group("bauwerk").filter(func(k: Node) -> bool: return k.get("titel") == "Lagerkiste"); ok(ki2.size() == 1 and ki2[0].inhalt.size() == 1, "Lagerkiste uebersteht das Laden"); ok(get_node_count_in_group("abwurf") == 1 and not t.offen(), "Paket und Karins Groll auch")
	print("FEHLER GESAMT: ", fehler); quit(1 if fehler else 0)
