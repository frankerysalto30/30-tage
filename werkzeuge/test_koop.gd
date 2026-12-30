extends "res://werkzeuge/test_etappe1.gd"
# Zwei Spiele auf einem Rechner spielen zusammen. Aufruf wie die anderen Tests; das zweite Spiel startet von selbst.
var n: Node
func bis(k: Callable, s := 12.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < s * 1000:
		if k.call(): return true
		await process_frame
	return false
func _initialize() -> void:
	await process_frame
	n = root.get_node("Netz"); root.get_node("Einstellungen").vollbild = false
	if OS.get_environment("ROLLE") == "gast": await _gast()
	else: await _host()
	# Zuerst die Szene entladen, damit kein letztes Bild mehr auf die beendete Runde zugreift.
	unload_current_scene()
	n.verlassen(); quit(1 if fehler else 0)
func zeichen(t: String) -> void: var f := FileAccess.open("user://koop_" + t, FileAccess.WRITE); f.store_string("1")
func auf(t: String, s := 20.0) -> bool: return await bis(func() -> bool: return FileAccess.file_exists("user://koop_" + t), s)
func _host() -> void:
	for t in DirAccess.get_files_at("user://"): if t.begins_with("koop_"): DirAccess.remove_absolute("user://" + t)
	root.get_node("Einstellungen").name_ = "Eins"
	for a: String in ["192.168.178.23", "10.0.0.1", "255.255.255.255", "8.8.4.4"]: ok(n.adresse_von(n.code(a)) == a and n.code(a).length() == 7, "Code %s steht fuer %s" % [n.code(a), a])
	ok(n.neu(5, {}, true), "Spiel eroeffnet"); await process_frame; for i in 30: await physics_frame
	var r := current_scene; var sp := r.get_node("Spieler"); r.get_node("Welt").stunde = 12.0; r._besuch_um = 9999.0; for g_ in get_nodes_in_group("gegner"): n.entferne(g_)
	n.erzeuge("bau", &"feuertonne", Vector3(2, 0, 5.8)); var k: Node = koffer()[0]; k.host_oeffne(1); k.inhalt.assign([&"suppe", &"messer"])
	n.entferne(koffer()[3])
	OS.set_environment("ROLLE", "gast"); var pid := OS.create_process(OS.get_executable_path(), ["--headless", "--path", ".", "-s", "werkzeuge/test_koop.gd"])
	ok(await bis(func() -> bool: return n.figuren.size() == 1 and n.dabei.size() == 1, 25), "Mitspieler ist dabei: %s" % str(n.namen.values()))
	ok(await auf("genommen"), "Gast hat etwas aus dem Koffer genommen"); ok(k.inhalt == [&"messer"], "Beim Host fehlt es im Koffer (%s)" % str(k.inhalt))
	ok(await auf("gebaut") and get_nodes_in_group("schlafplatz").size() == 1, "Bauwerk des Gastes steht auch beim Host")
	var m: Node = n.figuren.values()[0]; ok(await bis(func() -> bool: return m.global_position.distance_to(Vector3(2, 0, 7.6)) < 0.4), "Figur des Gastes steht am richtigen Ort (%s)" % m.global_position)
	var f: Node = get_nodes_in_group("feuer")[0]; ok(await bis(func() -> bool: return f.vorrat > 1), "Gast hat Holz nachgelegt")
	# Gegner: Gast trifft ihn
	var g: Node = n.erzeuge("gegner", &"gestrandete", Vector3(2, 0, 3.0), 0.0, {"waffe": &"faust"}); g.set_physics_process(false); zeichen("gegner"); ok(await bis(func() -> bool: return not is_instance_valid(g) or g.is_queued_for_deletion()), "Gast hat den Gegner besiegt"); ok(get_nodes_in_group("leiche").size() == 1, "Besiegter laesst sich durchsuchen")
	sp.global_position = Vector3(1, 0.05, 7.6)
	await warte(0.3)
	# Umfallen und Aufhelfen
	await warte(0.6); n.an(m.id, "schaden", [500.0, Vector3.ZERO]); var gl: bool = await bis(func() -> bool: return m.liegt); ok(gl, "Gast liegt am Boden"); ok(not r.vorbei, "Runde laeuft weiter"); m.benutzen(sp); ok(await bis(func() -> bool: return not m.liegt), "Host hat aufgeholfen")
	ok(await bis(func() -> bool: return m._g.verletzt and not m.liegt), "Host sieht den verletzten Mitspieler nach dem Aufhelfen")
	sp.inventar.hinzu(&"batterie")
	zeichen("schwer")
	ok(await bis(func() -> bool: return sp.tragpartner == m.id), "Host trägt die Batterie mit dem Gast")
	sp.inventar.weg(&"batterie")
	sp.bauen.vormerken(&"werkbank")
	sp.inventar.hinzu(&"verband")
	sp.in_hand = &"verband"
	m.aendern(sp)
	ok(await auf("versorgung"), "Gast sieht Materialbedarf und erhält Verband")
	sp.bauen.vormerken(&"")
	sp.inventar.hinzu(&"suppe")
	sp.in_hand = &"suppe"
	await schau(sp, Vector3(1, 0.05, 7.6), m.global_position + Vector3.UP)
	sp._weglegen()
	ok(await auf("gefangen"), "Gast fängt die geworfene Suppe")
	sp.netz_bekommen([&"pistole", &"munition"])
	sp.nimm_waffe(&"pistole")
	sp.magazin[&"pistole"] = 0
	sp.nachladen()
	ok(sp._laden >= 0, "Host lädt gerade nach")
	sp.umfallen()
	ok(sp._laden < 0 and sp.waffe == &"", "Umfallen unterbricht das Nachladen")
	ok(sp.liegt, "Host liegt am Boden")
	ok(await bis(func() -> bool: return m.hilft == 1 and m.fortschritt > 0 and sp.hud._boden.text.contains("hilft dir"), 8), "Host sieht den Rettungsfortschritt des Gastes")
	ok(await bis(func() -> bool: return not sp.liegt and sp.lebt and sp.zustand.gesundheit > 0, 15), "Gast hat Host aufgeholfen")
	ok(await bis(func() -> bool: return k.schusszahl(&"patronen_jagd") == 3), "Host sieht exakt drei eingelagerte Jagdpatronen")
	zeichen("munition_ok")
	ok(await auf("zurueck") and k.schusszahl(&"patronen_jagd") == 0, "Gast hat die drei Patronen wieder entnommen")
	# Gemeinsam schlafen. Erst wenn der Zeitsprung beim Gast angekommen ist, brennt das Feuer: Sonst holt er zehn Stunden nach und es ist aus.
	r.get_node("Welt").stunde = 22.0; ok(await bis(func() -> bool: r.get_node("Welt")._takt = 0.0; return FileAccess.file_exists("user://koop_abend")), "Gast hat die neue Uhrzeit")
	sp.zustand.waerme = 100; sp.zustand.an.assign([&"jacke", &"pullover"]); f.vorrat = 9; f.an = true; n.stand(f); sp.global_position = Vector3(2, 0.05, 7.0); sp.schlafen(null); await warte(0.6); ok(not r.get_node("Welt").schnell, "Nacht wartet auf den Zweiten"); zeichen("schlafen"); ok(await bis(func() -> bool: return r.get_node("Welt").schnell), "Beide schlafen, die Zeit laeuft schnell"); ok(await bis(func() -> bool: return r.get_node("Welt").tag() == 2, 25), "Tag 2 erreicht (%s, Host %d Gast %s)" % [r.get_node("Welt").uhrzeit(), sp.zustand.waerme, str([sp.schlaeft, m.schlaeft, m.liegt])])
	await warte(1.3); var s: Dictionary = n.spielstand(); ok(s.figuren.has("Eins") and s.figuren.has("Zwei"), "Beide Rucksaecke sind im Spielstand")
	# Der Gast wirft eine Brandflasche und handelt mit Karin
	r._besetzen(&"gestrandete", 1); for g_ in get_nodes_in_group("gegner"): g_.set_physics_process(false)
	ok(await auf("brand") and get_node_count_in_group("brand") == 1, "Brandflasche des Gastes brennt auch hier"); ok(await auf("ruhe") and r.friede(&"gestrandete"), "Waffenruhe, die der Gast ausgehandelt hat")
	var elin35 = r.get_node("Elin")
	ok(await bis(func() -> bool: return elin35.stand == elin35.VERSORGT, 20), "Host sieht Elins Versorgung durch den Gast")
	# Tuer des Gastes, dann gemeinsamer Abflug
	ok(await auf("tuer") and r.get_node("Waende/TuerDienst").offen, "Tuer, die der Gast geoeffnet hat, ist auch hier offen")
	var fl: Node = get_nodes_in_group("flugzeug")[0]; var w: Node = r.get_node("Welt"); w.fenster = 2; w.stunde = 24.0 + 9.0; n.stand(w); sp.global_position = Vector3(-39.5, 0.05, -28.4)
	ok(await bis(func() -> bool: return fl.drin.size() == 4 and fl.kanister == 5), "Teile und Kerosin vom Gast sind eingebaut (%d km)" % fl.reichweite()); await bis(func() -> bool: return m.global_position.distance_to(fl.global_position) < 9); fl.zerlegen(sp); ok(await bis(func() -> bool: return sp.hud._ende.visible, 25), "Abflug beim Host zu Ende")
	ok(await auf("fertig", 30), "Gast ist durch"); ok(FileAccess.get_file_as_string("user://koop_fertig") == "0", "Gast meldet %s Fehler" % FileAccess.get_file_as_string("user://koop_fertig"))
	ok(await bis(func() -> bool: return n.figuren.is_empty()), "Abmelden raeumt die Figur weg"); print("Ergebnis: %d Fehler" % fehler)
	if OS.is_process_running(pid): OS.kill(pid)
func _gast() -> void:
	root.get_node("Einstellungen").name_ = "Zwei"; n.beitreten("127.0.0.1"); ok(await bis(func() -> bool: return n.runde != null and n.namen.size() == 2, 20), "  Gast: verbunden")
	for i in 30: await physics_frame
	var r := current_scene; var sp := r.get_node("Spieler"); ok(absf(r.get_node("Welt").stunde - 12.0) < 0.5, "  Gast: gleiche Uhrzeit %s" % r.get_node("Welt").uhrzeit()); ok(koffer().size() == 17 and get_nodes_in_group("feuer").size() == 1, "  Gast: gleicher Stand wie beim Host")
	var k: Node = koffer()[0]; ok(k.offen and k.inhalt == [&"suppe", &"messer"], "  Gast: gleicher Kofferinhalt"); sp.zeige_koffer(k); sp.hud._rein(&"suppe"); ok(await bis(func() -> bool: return sp.inventar.hat(&"suppe") and k.inhalt == [&"messer"]), "  Gast: Suppe im Rucksack"); sp.hud.schliesse(); zeichen("genommen")
	sp.global_position = Vector3(2, 0.05, 7.6); for i in 3: sp.inventar.hinzu(&"stoff")
	await schau(sp, Vector3(2, 0.05, 7.6), Vector3(4.0, 0, 7.4)); sp.bauen.waehle(&"schlafplatz"); await process_frame; await process_frame; ok(sp.bauen.setzen(), "  Gast: gebaut"); ok(await bis(func() -> bool: return get_nodes_in_group("schlafplatz").size() == 1), "  Gast: sieht sein Bauwerk"); zeichen("gebaut")
	sp.inventar.hinzu(&"holz"); get_nodes_in_group("feuer")[0].benutzen(sp)
	sp.zustand.waerme = 100; sp.zustand.an.assign([&"jacke", &"pullover"]); await auf("gegner"); ok(await bis(func() -> bool: return get_nodes_in_group("gegner").size() == 1), "  Gast: sieht den Gegner"); await warte(0.4); sp.netz_bekommen([&"pistole", &"munition"]); sp.nimm_waffe(&"pistole"); sp.magazin[&"pistole"] = 12; await schau(sp, Vector3(2, 0.05, 7.6), Vector3(2, 1.2, 3.0)); var d: Dictionary = load("res://skripte/waffen.gd").ARTEN[&"pistole"]
	for i in 8: if get_nodes_in_group("gegner").size(): sp.schiesse(&"pistole", d); sp._blick.y = -0.1; await warte(0.05)
	ok(await bis(func() -> bool: return sp.liegt), "  Gast: am Boden"); ok(await bis(func() -> bool: return not sp.liegt and sp.lebt), "  Gast: wieder auf den Beinen (%s)" % sp.zustand.gesundheit)
	var gastziel: Node = n.figuren[1]
	ok(await auf("schwer") and await bis(func() -> bool: return gastziel.schwer), "  Gast: erkennt schwere Last")
	sp.waehle(-1)
	gastziel.aendern(sp)
	ok(await bis(func() -> bool: return sp.zustand.gesundheit > 60 and gastziel.auftrag.contains("Werkbank")), "  Gast: Behandlung und Materialliste")
	var dosen45: int = sp.inventar.anzahl(&"suppe")
	zeichen("versorgung")
	ok(await bis(func() -> bool: return sp.inventar.anzahl(&"suppe") == dosen45 + 1), "  Gast: genau eine Dose gefangen")
	zeichen("gefangen")
	ok(await bis(func() -> bool: return gastziel.liegt), "  Gast: sieht Host am Boden")
	ok(await bis(func() -> bool: return gastziel.rest > 0 and sp.hud._rettung.visible and sp.hud._rettung.text.contains(" m")), "  Gast: Entfernung und Restzeit sichtbar")
	await schau(sp, Vector3(2.6, 0.05, 7.6), Vector3(1, 0.3, 7.6))
	await warte(0.35)
	n.bitte(r, "ziehen", [1])
	ok(await bis(func() -> bool: return gastziel.global_position.x > 1.12, 3), "  Gast: zieht den Host")
	# Wie beim Halten im Spiel weiter greifen, bis der Host das Tragen bestätigt.
	var griff_bis := Time.get_ticks_msec() + 3000
	while not gastziel.oben and Time.get_ticks_msec() < griff_bis:
		n.bitte(r, "ziehen", [1])
		await warte(0.10)
	ok(gastziel.oben, "  Gast: hebt den Host hoch")
	ok(await bis(func() -> bool: return not gastziel.oben, 2), "  Gast: setzt den Host ab")
	await warte(0.45)
	await schau(sp, Vector3(2.5, 0.05, 7.6), gastziel.global_position + Vector3.UP * 0.3)
	ok(await bis(func() -> bool: return sp._ziel == gastziel, 2), "  Gast: Host im Blick")
	taste(KEY_E, true)
	ok(await bis(func() -> bool: return sp._halten > 0.3 and sp.haende.hilft), "  Gast: Waffe beim Helfen gesenkt")
	var anfang15: float = sp._halten
	sp.strahl.enabled = false
	sp._benutzen(0.08)
	ok(sp._halten == anfang15, "  Gast: kurze Unterbrechung pausiert den Fortschritt")
	sp.strahl.enabled = true
	sp.strahl.force_raycast_update()
	ok(await bis(func() -> bool: return not gastziel.liegt, 8), "  Gast: E halten hilft dem Host auf")
	taste(KEY_E, false)
	ok(await bis(func() -> bool: return not sp.hud._rettung.visible), "  Gast: Hilferuf endet nach Rettung")
	sp.patronen[&"patronen_jagd"] = 3
	sp.zeige_koffer(k)
	sp.hud._rucksack.raus(&"patronen_jagd", 3)
	ok(await auf("munition_ok") and sp.patronen[&"patronen_jagd"] == 0, "  Gast: Jagdpatronen abgelegt")
	sp.hud._rucksack.rein(&"patronen_jagd", 3)
	ok(await bis(func() -> bool: return sp.patronen[&"patronen_jagd"] == 3), "  Gast: exakte Restmenge zurück")
	sp.hud.schliesse()
	zeichen("zurueck")
	ok(await bis(func() -> bool: return r.get_node("Welt").stunde > 21.9), "  Gast: Es ist Abend"); zeichen("abend")
	await auf("schlafen"); await warte(1.2); sp.zustand.waerme = 100; sp.zustand.gesundheit = 60; sp.schlafen(null); ok(await bis(func() -> bool: return r.get_node("Welt").tag() == 2, 30), "  Gast: Tag 2"); await warte(0.5); ok(not sp.schlaeft and sp.lebt, "  Gast: aufgewacht, Waerme %d" % sp.zustand.waerme)
	sp.inventar.leeren(); sp.inventar.hinzu(&"molotow"); sp.nimm_waffe(&"molotow"); sp._blick = Vector2(0, -0.3); await process_frame; sp._wirf(&"molotow"); ok(await bis(func() -> bool: return get_node_count_in_group("brand") == 1), "  Gast: Brandflasche brennt"); zeichen("brand")
	var ta: Node = get_first_node_in_group("tausch"); ok(await bis(func() -> bool: return ta.offen()), "  Gast: Karin ist da"); n.bitte(ta, "friede", [[&"suppe", &"suppe", &"suppe"]]); ok(await bis(func() -> bool: return r.friede(&"gestrandete")), "  Gast: Waffenruhe"); zeichen("ruhe")
	var preis35: Array = []
	var handel35: Array = ta.heute()[1]
	for a35 in handel35[0]:
		for stueck35 in handel35[0][a35]: preis35.append(a35)
	var ware35: StringName = handel35[1][0]
	var davor35: int = sp.inventar.anzahl(ware35) + sp.patronen.get(ware35, 0) + sp.zustand.an.count(ware35)
	n.bitte(ta, "tausche", [1, preis35, sp.welt.tag()]); ok(await bis(func() -> bool: return not ta.frei(1) and sp.inventar.anzahl(ware35) + sp.patronen.get(ware35, 0) + sp.zustand.an.count(ware35) > davor35), "  Gast: getauscht (%s)" % str(ta.heute()[1][1]))
	var elin35 = r.get_node("Elin")
	ok(await bis(func() -> bool: return elin35.visible), "  Gast: Elin liegt am Gate")
	sp.global_position = elin35.global_position + Vector3.RIGHT
	sp.velocity = Vector3.ZERO
	sp.inventar.hinzu(&"verband")
	await warte(0.65)
	elin35.benutzen(sp)
	ok(await bis(func() -> bool: return elin35.stand == elin35.VERSORGT), "  Gast: Elin versorgt")
	r.get_node("Waende/TuerDienst").benutzen(sp); ok(await bis(func() -> bool: return r.get_node("Waende/TuerDienst").offen), "  Gast: Tuer offen"); zeichen("tuer")
	var fl: Node = get_nodes_in_group("flugzeug")[0]; sp.inventar.leeren(); sp.global_position = Vector3(-38.0, 0.05, -28.4)
	for a: StringName in fl.TEILE.keys() + [&"kanister", &"kanister", &"kanister", &"kanister", &"kanister"]: sp.inventar.hinzu(a); fl.benutzen(sp)
	n.figurstand(); ok(await bis(func() -> bool: return sp.hud._ende.visible, 30), "  Gast: Abflug laeuft auch hier"); ok(sp.hud._ende_v.get_child(0).text.begins_with("Entkommen"), "  Gast: %s" % sp.hud._ende_v.get_child(0).text)
	var x := FileAccess.open("user://koop_fertig", FileAccess.WRITE); x.store_string(str(fehler)); x.close(); await warte(0.5)
