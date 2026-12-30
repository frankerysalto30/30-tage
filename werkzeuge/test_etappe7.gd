extends "res://werkzeuge/test_etappe4.gd"
# Version 7: Figuren, Staerken, Regeln und Umstaende, Tagesereignisse, Erfahrung und Erfolge, Tastenbelegung
func runde(tage: int, regeln: Dictionary, figur: StringName) -> Node:
	root.get_node("Profil").herkunft = figur; paused = false; n.neu(tage, {}, false, regeln); await process_frame; await process_frame; for i in 12: await physics_frame
	await bis(func() -> bool: return current_scene.netz_fertig, 40); ruhe(); return current_scene.get_node("Spieler")
func alles() -> Array:
	var l := []; for b in get_nodes_in_group("behaelter"): l.append_array(b.inhalt)
	return l
func _initialize() -> void:
	await process_frame
	OS.set_environment("SPIEL_TEST", "1"); n = root.get_node("Netz"); var ei := root.get_node("Einstellungen"); ei.vollbild = false; var pr := root.get_node("Profil"); var db := root.get_node("Beute")
	var F: GDScript = load("res://skripte/figuren.gd"); var R: GDScript = load("res://skripte/regeln.gd"); var E: GDScript = load("res://skripte/ereignisse.gd")
	# Daten vollstaendig?
	for h: StringName in F.HERKUNFT: var d: Dictionary = F.HERKUNFT[h]; if not (d.gepaeck + [d.andenken]).all(func(a: StringName) -> bool: return db.ARTEN.has(a)): ok(false, "Figur %s: unbekannter Gegenstand" % h)
	for s: StringName in F.STAERKEN: for w: String in F.STAERKEN[s][2]: if (F.STAERKEN[s][2][w] is float) == false: ok(false, "Staerke %s" % s)
	pr.punkte = 0; pr.erfolge = []; pr.andenken = []; pr.summe = {}
	for h: StringName in F.HERKUNFT:
		var sp = await runde(3, {}, h); await warte(0.2); var d: Dictionary = F.HERKUNFT[h]; var da: int = d.gepaeck.filter(func(a: StringName) -> bool: return sp.inventar.hat(a) or a in sp.zustand.an or sp.patronen.get(a, 0) > 0).size()
		ok(sp.herkunft == h and da == d.gepaeck.size() and d.andenken in alles(), "%s: Gepaeck da, Andenken versteckt" % d.name)
		ok(sp.hud._blatt.visible, "  Vorgeschichte wird gezeigt"); if h == &"durchreise": await bild("anfang7")
		sp.hud.schliesse()
	# Staerken
	var sp = await runde(5, {}, &"durchreise"); sp.hud.schliesse(); var w = sp.welt; var r := current_scene; var kg: float = sp.inventar.max_kg; ok(is_equal_approx(kg, 20.0), "Auf der Durchreise traegt 20 kg"); sp.offene_wahl = 9
	sp.lerne(&"ruecken"); ok(is_equal_approx(sp.inventar.max_kg, kg + 3), "Starker Ruecken"); sp.lerne(&"ruecken"); sp.lerne(&"ruecken"); ok(sp.staerken.count(&"ruecken") == 2, "Hoechstens zweimal"); var kalt: float = sp.zustand.kleidung(); sp.lerne(&"fell"); ok(is_equal_approx(sp.zustand.kleidung(), kalt + 2.5), "Dickes Fell waermt")
	sp.lerne(&"baumeister"); ok(sp.bauen.preis({&"holz": 4, &"metall": 1}) == {&"holz": 3, &"metall": 1}, "Baumeister spart Material"); sp.lerne(&"narben"); sp.netz_schaden(50, Vector3.ZERO); ok(is_equal_approx(sp.zustand.gesundheit, 56.0), "Narbenhaut (%.0f)" % sp.zustand.gesundheit)
	sp.lerne(&"heute"); sp.netz_schaden(200, Vector3.ZERO); ok(sp.lebt and sp.zustand.gesundheit > 20 and &"heute" in pr.erfolge, "Nicht heute: ueberlebt"); sp.offene_wahl = 1; await warte(0.1)
	await tippe(KEY_T); ok(sp.hud._wahl.visible, "T oeffnet die Auswahl"); await bild("wahl7"); var wahl: Array = F.auswahl(sp.staerken, 5); ok(wahl.size() == 3 and wahl == F.auswahl(sp.staerken, 5) and not &"baumeister" in wahl, "Drei Vorschlaege, immer dieselben"); sp.hud.schliesse()
	# Andenken
	var kiste: Node = get_nodes_in_group("behaelter").filter(func(b: Node) -> bool: return &"a_postkarte" in b.inhalt)[0]; ok(w.ort(kiste.global_position)[0] in ["Gepäckausgabe", "Abflughalle"], "Andenken liegt in der richtigen Gegend"); kiste.host_nimm(1, [&"a_postkarte"]); await warte(0.2); ok(&"andenken" in pr.erfolge and sp.offene_wahl == 2 and sp.hud._blatt.visible, "Andenken gefunden: Text und Staerke"); sp.hud.schliesse()
	# Speichern
	n.sichern(); var stand: Dictionary = n.spielstand(); sp = await neu(5, stand); w = sp.welt; r = current_scene; ruhe(); ok(sp.herkunft == &"durchreise" and sp.staerken.size() == 6 and sp.offene_wahl == 2 and is_equal_approx(sp.inventar.max_kg, 26.0), "Figur und Staerken nach dem Laden")
	# Ereignisse: jedes startet, zeigt sich und endet sauber
	var e: Node = r.ereignisse; sp.inventar.max_kg = 300
	for k: StringName in E.LISTE: e.start(k); await warte(0.5); ok(E.LISTE[k][4] == 0 or e.laeuft(k), "Ereignis " + k); if E.LISTE[k][4] > 0 and not k in [&"haendler", &"verirrt", &"winker", &"telefon"]: e.beende(k)
	ok(get_nodes_in_group("besucher").size() == 4, "Haendler, Verirrter, Winker und Geschenk sind da (%d)" % get_nodes_in_group("besucher").size())
	for b: Node3D in get_nodes_in_group("besucher"): if weg(Vector3(0, 0, 6), b.global_position) > 1.3: ok(false, "%s bei %s nicht erreichbar" % [b.get_meta("art"), b.global_position])
	for p: Vector3 in E.PLAETZE + [Vector3(33, 0, -5.5), Vector3(-38, 0, 12), Vector3(-24, 0, -40), Vector3(44, 0, -38.6), Vector3(3, -3.4, 5.5), Vector3(-15, 0, 26), Vector3(14, 0, -42), Vector3(-6, 0, -46), Vector3(26, 0, -30)]: if weg(Vector3(0, 0, 6), p) > 0.8: ok(false, "Platz %s nicht erreichbar (%.1f)" % [p, weg(Vector3(0, 0, 6), p)])
	var von := func(a: StringName) -> Node: var l := get_nodes_in_group("besucher").filter(func(b: Node) -> bool: return b.get_meta("art") == a and not b.is_queued_for_deletion()); return l[0] if l else null
	var hd: Node = von.call(&"haendler"); 
	for a: StringName in hd.heute()[0][0]: for i in hd.heute()[0][0][a]: gib(sp, [a])
	hd.benutzen(sp); ok(sp.hud._bau.visible, "Haendler oeffnet sein Angebot"); await bild("haendler7"); sp.hud.schliesse(); hd.host_tausche(1, 0, [])
	ok(0 not in hd.genutzt, "Ohne Bezahlung bleibt das Angebot offen")
	var kosten35: Array = []
	for ding35 in hd.heute()[0][0]:
		for stueck35 in hd.heute()[0][0][ding35]: kosten35.append(ding35)
	hd.host_tausche(1, 0, kosten35); ok(0 in hd.genutzt and &"haendler" in pr.erfolge, "Getauscht")
	var vi: Node = von.call(&"verirrt"); gib(sp, [&"verband"]); vi.benutzen(sp); await warte(0.2); ok(r.auftraege.spuren and &"retter" in pr.erfolge and von.call(&"verirrt") == null, "Verirrte versorgt, Teile auf dem Plan"); sp.hud.schliesse()
	var wi: Node3D = von.call(&"winker"); sp.global_position = wi.global_position + Vector3(6, 0.1, 0); await warte(0.6); ok(e.winker == 1 and von.call(&"winker") == null and r.find_children("*", "StaticBody3D", true, false).any(func(x: Node) -> bool: return x.get("kennung") == "winker1"), "Der Winker verschwindet und laesst etwas da")
	var tk: Node = r.get_node(NodePath(e.daten[&"telefon"][0])); ok(e._klingel != null and &"telefon" in tk.inhalt, "Telefon klingelt im Koffer"); tk.host_oeffne(1); await warte(0.7); ok(not e.laeuft(&"telefon") and e._klingel == null, "  und hoert auf"); tk.host_nimm(1, [&"telefon"]); ok(&"telefon" in pr.erfolge, "  Telefon gefunden")
	var ge: Node = von.call(&"geschenk"); ok(ge.inhalt.size() == 3, "Drei Dinge im Geschenk"); ge.host_oeffne(1); await warte(0.2)
	w.stunde = 24 + 21.0; e.start(&"polarlicht"); await warte(0.4); ok(w.sturm() < 0.3 and w._umgebung.background_mode == Environment.BG_SKY, "Polarlicht am Himmel"); e.beende(&"polarlicht"); await warte(0.4); ok(w._umgebung.background_mode != Environment.BG_SKY, "  und wieder weg")
	w.stunde = 24 + 11.0; var t0: float = w.draussen(); e.start(&"boee"); ok(w.draussen() < t0 - 8 and w.sturm() > 1, "Boee: %.0f statt %.0f Grad" % [w.draussen(), t0]); e.beende(&"boee")
	e.start(&"kurzschluss"); w.vergehen(0.01); ok(not w.strom, "Kurzschluss: dunkel"); e.beende(&"kurzschluss"); w.vergehen(0.01); ok(w.strom, "  Strom wieder da"); w.stunde = 24 + 19.5; e.start(&"generator"); w.stunde = 24 + 22.0; w.vergehen(0.01); ok(w.strom, "Generator: um 22 Uhr noch Licht"); e.beende(&"generator")
	# Alle Umstaende
	for u: StringName in R.UMSTAND:
		sp = await runde(5, {"schwer": 1, "beute": 1, "tag": 1, "umstand": u}, &""); w = sp.welt; var l := alles()
		match u:
			&"polarnacht": ok(is_equal_approx(w.regel("kalt", 0.0), -5.0) and w.helligkeit() < 0.5, "Polarnacht")
			&"stromlos": w.vergehen(0.01); ok(not w.strom and not w.radar(), "Generator defekt")
			&"hungerwinter": ok(l.count(&"suppe") + l.count(&"kekse") + l.count(&"riegel") < 45, "Leere Regale: %d Mahlzeiten" % (l.count(&"suppe") + l.count(&"kekse") + l.count(&"riegel")))
			&"aufruhr": ok(get_node_count_in_group("gegner") == 18, "Aufruhr: %d Gegner" % get_node_count_in_group("gegner"))
			&"fracht": ok(get_node_count_in_group("gegner") == 15, "Letzte Lieferung: %d Dinge" % l.size())
			&"grippe": sp.zustand.gesundheit = 50; sp.zustand.satt = 90; sp.zustand.waerme = 90; sp.zustand.vergehen(2, 20.0); ok(is_equal_approx(sp.zustand.gesundheit, 50.0), "Grippewelle: heilt nicht von allein")
			&"faustrecht": ok(not l.any(func(a: StringName) -> bool: return db.daten(a).has("patronen") or a in [&"pistole", &"mp", &"sturmgewehr"]) and not get_nodes_in_group("gegner").any(func(g: Node) -> bool: return g.ist_schuetze()), "Faustrecht: keine Munition, keine Schuetzen")
			&"frueh": ok(w.fenster_tag() == 4, "Auge an Tag 4"); n.sichern(); sp = await neu(5, n.spielstand()); ok(sp.welt.fenster_tag() == 4 and n.regeln.umstand == u, "  auch nach dem Laden")
			&"bescherung": current_scene.ereignisse.von_selbst = true; await warte(0.6); ok(get_nodes_in_group("besucher").size() == 3, "Bescherung: drei Geschenke")
	sp = await runde(5, {"schwer": 2, "beute": 0, "tag": 0, "umstand": &""}, &""); sp.netz_schaden(20, Vector3.ZERO); ok(is_equal_approx(sp.zustand.gesundheit, 73.0) and is_equal_approx(sp.welt.regel("sekunden", 30.0), 20.0) and get_node_count_in_group("gegner") == 15, "Hart: mehr Schaden, kurze Tage, mehr Gegner")
	# Erfahrung
	var p0: int = pr.punkte; sp.zaehler.koffer = 10; sp.hud.ende("entkommen", 500); ok(pr.punkte > p0 + 300 and &"flucht" in pr.erfolge and &"hart" in pr.erfolge and &"friedlich" in pr.erfolge, "Flucht gibt Erfahrung (%d, Stufe %d)" % [pr.punkte - p0, pr.stufe()]); await bild("ende7"); paused = false
	ok(pr.ab(2) == 150 and pr.ab(3) == 450, "Stufen"); var datei: String = FileAccess.get_file_as_string("user://profil.json"); ok("flucht" in datei, "Profil gespeichert")
	# Tasten
	ei.umlegen("lampe", KEY_L); ok(ei.taste("lampe") == "L" and ei.code_von("lampe") == KEY_L, "Lampe liegt auf L"); ei.umlegen("lampe", KEY_E); ok(ei.code_von("benutzen") == KEY_L, "Doppelte Taste tauscht"); ei.tasten_zurueck(); ok(ei.code_von("lampe") == KEY_F and ei.code_von("benutzen") == KEY_E, "Zurueckgesetzt")
	n.loeschen(); print("Ergebnis: %d Fehler" % fehler if fehler == 0 else "FEHLER GESAMT: %d" % fehler); quit(1 if fehler else 0)
