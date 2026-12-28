extends "res://werkzeuge/test_etappe4.gd"
# Version 5: Aufsaetze, Kleidung, Rucksack, Bauen mit Einrasten und Kisten, besondere Gegner, Auftraege, Winterdienst
func _initialize() -> void:
	await process_frame
	OS.set_environment("SPIEL_TEST", "1"); n = root.get_node("Netz"); root.get_node("Einstellungen").vollbild = false
	var W: GDScript = load("res://skripte/waffen.gd"); var B: GDScript = load("res://skripte/bauwerk.gd"); var G: GDScript = load("res://skripte/gegner.gd"); var A: GDScript = load("res://skripte/auftraege.gd"); var db := root.get_node("Beute")
	var sp = await neu(5); var r := current_scene; var w = sp.welt; ruhe(); await warte(0.3); sp.inventar.max_kg = 300.0
	for g in get_nodes_in_group("gegner"): ok(g.rang == &"" or g._r.leben > 0, "Rang bekannt")
	var falk: Array = get_nodes_in_group("gegner").filter(func(g: Node) -> bool: return g.rang == &"anfuehrer"); ok(falk.size() == 1 and &"karte" in falk[0].mehr, "Kommandant Falk traegt die Karte")
	# Daten vollstaendig?
	for t: String in db.TABELLEN: for a in db.TABELLEN[t]: if a is StringName and not db.ARTEN.has(a): ok(false, "Tabelle %s kennt %s nicht" % [t, a])
	for a: StringName in db.ARTEN: if not ResourceLoader.exists("res://texturen/symbole/%s.png" % a): ok(false, "Bild fehlt: %s" % a)
	for a: StringName in B.PLAENE: if not ResourceLoader.exists("res://modelle/%s.glb" % B.PLAENE[a].get("modell", a)): ok(false, "Modell fehlt: %s" % a)
	for a: StringName in A.LISTE: for x: StringName in A.LISTE[a].lohn: if not x.begins_with("#") and not db.ARTEN.has(x): ok(false, "Lohn unbekannt: %s" % x)
	# Aufsaetze
	gib(sp, [&"pistole", &"schalldaempfer", &"grossmagazin", &"leuchtpunkt", &"munition", &"munition"]); sp.nimm_waffe(&"pistole")
	for a: StringName in [&"schalldaempfer", &"grossmagazin", &"leuchtpunkt"]: sp.nutze(a)
	var d: Dictionary = sp.werte(&"pistole"); ok(d.laerm < 10 and d.magazin == 19 and d.has("leise") and not sp.inventar.hat(&"leuchtpunkt"), "Drei Aufsaetze an der Pistole (Laerm %d, Magazin %d)" % [d.laerm, d.magazin])
	sp.nachladen(); await warte(d.laden + 0.3); ok(sp.magazin[&"pistole"] == 19, "Grosses Magazin geladen"); await schau(sp, Vector3(0, 0.02, 7), Vector3(0, 1.3, -8))
	var ohr = gegner(&"arbeiter", Vector3(-9, 0.05, -5)); sp.schiesse(&"pistole", d); ok(ohr.zustand != 2 and ohr.zustand != 3, "Schalldaempfer: 15 m weiter hoert es niemand"); n.entferne(ohr)
	sp.ablegen(&"pistole"); await warte(0.2); ok(sp.inventar.hat(&"schalldaempfer") and sp.inventar.hat(&"grossmagazin") and sp.aufsaetze.is_empty(), "Waffe weg, Aufsaetze bleiben")
	# Kleidung und Schnellzugriff
	var kalt: float = sp.zustand.kleidung(); gib(sp, [&"handschuhe", &"stiefel", &"muetze"]); for a: StringName in [&"handschuhe", &"stiefel", &"muetze"]: sp.nutze(a)
	ok(is_equal_approx(sp.zustand.kleidung(), kalt + 5.5), "Kleidung waermt"); sp.zustand.gesundheit = 50; gib(sp, [&"verband", &"tabletten"]); var platz: int = sp.leiste.find(&"verband"); await tippe(KEY_1 + platz); ok(sp.in_hand == &"verband" and sp.inventar.hat(&"verband"), "Zahlentaste nimmt nur in die Hand"); await warte(0.4); await linksklick(); ok(sp.zustand.gesundheit > 90 and not sp.inventar.hat(&"verband"), "Linksklick verbindet")
	sp.zustand.satt = 30; gib(sp, [&"suppe"]); await tippe(KEY_1 + sp.leiste.find(&"suppe")); ok(sp.zustand.satt < 31, "Zahlentaste isst nicht"); await warte(0.6); await linksklick(); ok(sp.zustand.satt > 60, "Linksklick isst")
	gib(sp, [&"fernglas"]); Input.action_press("fernglas"); await warte(0.8); ok(sp.spaeht() and sp.kamera.fov < 25 and sp.hud._glas.visible, "Fernglas"); Input.action_release("fernglas"); await warte(0.3); ok(not sp.hud._glas.visible, "Fernglas weg")
	# Lagerkiste: einlagern, Material daraus verbauen
	for a: StringName in sp.inventar.inhalt.duplicate(): sp.inventar.weg(a)
	await schau(sp, Vector3(-6, 0.02, 19), Vector3(-6, 0, 22)); var k: Node = n.erzeuge("bau", &"lagerkiste", Vector3(-6, 0, 21.4), 0.0); k.inhalt.assign([&"holz", &"stoff"])
	gib(sp, [&"holz", &"holz", &"holz", &"metall", &"suppe"]); await tippe(KEY_Q); ok(k.inhalt.count(&"holz") == 4 and sp.inventar.anzahl(&"holz") == 0 and sp.inventar.hat(&"metall"), "Q lagert Gleiches ein")
	sp.gesperrt = [&"metall"]; ok(sp.einlagern_in(k, 4) == 0, "Gemerktes bleibt im Rucksack"); sp.gesperrt = []
	k.inhalt.append_array([&"holz", &"holz", &"holz", &"holz", &"metall", &"metall"]); ok(sp.bauen.reicht({&"holz": 8, &"metall": 3}), "Kisten zaehlen beim Bauen")
	var hud = sp.hud; hud.oeffne_rucksack(k); await warte(0.1); var da: int = k.inhalt.size(); hud._rucksack.rein(&"holz", 3); await warte(0.1); ok(sp.inventar.anzahl(&"holz") == 3 and k.inhalt.size() == da - 3, "Drei auf einmal nehmen"); hud._rucksack.raus(&"holz", 3); ok(k.inhalt.size() == da, "Drei auf einmal ablegen")
	hud._rucksack._zeige(&"katana"); hud._rucksack._zeige(&"schalldaempfer"); hud._rucksack._zeige(&"stiefel"); hud._rucksack._zeige(&"suppe"); hud._rucksack.fuelle()
	await bild("rucksack5"); hud.schliesse()
	# Waende rasten aneinander ein
	await schau(sp, Vector3(-3, 0.02, 18.4), Vector3(-3, 0, 21)); sp.bauen.waehle(&"holzwand"); await warte(0.1); ok(sp.bauen._gut and sp.bauen.setzen(), "Erste Wand"); await warte(0.2)
	ok(sp.bauen.plan == &"holzwand", "Gleich die naechste Wand"); var erste: Node3D = get_first_node_in_group("holzwand"); await schau(sp, Vector3(erste.global_position.x + 1.9, 0.02, 18.4), Vector3(erste.global_position.x + 2.1, 0, erste.global_position.z)); await warte(0.1)
	ok(absf(sp.bauen._geist.global_position.distance_to(erste.global_position) - 2.0) < 0.02 and sp.bauen._gut, "Zweite Wand rastet an (%.2f)" % sp.bauen._geist.global_position.distance_to(erste.global_position)); ok(sp.bauen.setzen(), "Zweite Wand"); sp.bauen.abbrechen()
	# Gegner reisst sie ein, Ausbessern
	erste.schlag(100, falk[0]); ok(erste.leben < 150, "Wand nimmt Schaden"); gib(sp, [&"holz"]); erste.benutzen(sp); ok(erste.leben > 200, "Ausgebessert"); erste.schlag(999, falk[0]); await warte(0.2); ok(not is_instance_valid(erste), "Wand bricht")
	# Werkbank
	gib(sp, [&"metall", &"metall", &"metall", &"klebeband"]); sp.bauen.herstellen(&"schalldaempfer"); ok(not sp.inventar.hat(&"schalldaempfer"), "Ohne Werkbank geht es nicht"); n.erzeuge("bau", &"werkbank", Vector3(-3, 0, 16), 0.0); sp.bauen.herstellen(&"schalldaempfer"); ok(sp.inventar.hat(&"schalldaempfer"), "An der Werkbank hergestellt"); hud.oeffne_bau(); await bild("bau5"); hud.schliesse()
	# Raenge
	for x: StringName in G.RAENGE: var g = gegner(&"arbeiter", Vector3(8, 0.05, 20), {"rang": x}); ok(g.leben > 0 and g.waffe in g._r.waffen and g.bezeichnung() == g._r.name, "%s mit %s" % [g._r.name, g.waffe]); n.entferne(g)
	var feuerteufel = gegner(&"arbeiter", Vector3(2, 0.05, 24), {"rang": &"brandstifter"}); feuerteufel._wirf(Vector3(2, 0, 18)); ok(await bis(func() -> bool: return get_node_count_in_group("brand") > 0, 4), "Brandstifter wirft"); var br: Node3D = get_first_node_in_group("brand"); if br: ok(br.global_position.distance_to(Vector3(2, 0, 18)) < 1.6, "  und trifft (%.1f m daneben)" % br.global_position.distance_to(Vector3(2, 0, 18))); n.entferne(br)
	n.entferne(feuerteufel)
	# Auftraege
	var au: Node = r.auftraege; ok(au.offene("Karin") == [&"suppe"] and au.offene("Marit") == [&"warm"], "Je ein erster Auftrag"); au.host_annehmen(1, &"suppe"); gib(sp, [&"suppe", &"suppe", &"suppe", &"kekse"]); var l: Array = au.dabei(&"suppe", sp); ok(l.size() == 4, "Vier Portionen dabei")
	for a: StringName in l: sp.inventar.weg(a)
	var h: int = sp.inventar.anzahl(&"handschuhe"); au.host_abgeben(1, &"suppe", l); ok(&"suppe" in au.fertig and sp.inventar.anzahl(&"handschuhe") == h + 1 and au.offene("Karin").size() == 3, "Suppe abgegeben, Lohn erhalten")
	au.host_annehmen(1, &"lina"); ok(get_nodes_in_group("behaelter").any(func(q: Node) -> bool: return &"kinderbuch" in q.inhalt), "Linas Buch liegt in einem Koffer")
	au.host_annehmen(1, &"warm"); n.runde.host_bauen(1, &"feuertonne", Vector3(4, 0, 18), 0.0); ok(&"warm" in au.fertig and get_node_count_in_group("abwurf") == 1, "Feuer gebaut, Paket kommt")
	au.host_annehmen(1, &"antenne"); ok(au.dabei(&"antenne", sp).size() <= 5, "Antenne"); au.host_abgeben(1, &"antenne", [&"metall", &"metall", &"metall", &"batterien", &"batterien"]); ok(au.spuren, "Frachtpapiere zeigen die Teile"); await tippe(KEY_M); await bild("plan5"); hud.schliesse(); await tippe(KEY_J); ok(hud._blatt.visible, "J zeigt die Auftraege"); hud.schliesse()
	au.host_annehmen(1, &"jonas"); ok(weg(Vector3(-15, 0, -11.5), Vector3(44, 0, -39.0)) < 1.0, "Weg zum Winterdienst"); ok(w.ort(Vector3(40, 0, -40))[0] == "Winterdienst" and w.drinnen(Vector3(40, 0, -40)), "Winterdienst ist drinnen")
	au.host_finde(1, &"jonas"); ok(&"jonas" in au.fertig, "Jonas gefunden"); au.host_annehmen(1, &"decken"); au.host_abgeben(1, &"decken", [&"stoff", &"stoff", &"stoff", &"stoff", &"stoff", &"stoff"]); au.host_annehmen(1, &"fracht")
	for i in 4: var g = gegner(&"arbeiter", Vector3(8, 0.05, 20 + i)); g.host_treffer(1, 999, Vector3.FORWARD, false, 0, true)
	ok(&"fracht" in au.fertig and sp.inventar.hat(&"armbrust"), "Vier Frachtarbeiter besiegt"); au.host_annehmen(1, &"falk"); falk[0].host_treffer(1, 9999, Vector3.FORWARD, true, 0, false); ok(&"falk" in au.fertig, "Falk besiegt")
	# Speichern und laden
	sp.aufsaetze = {&"armbrust": [&"leuchtpunkt"]}; sp.gesperrt = [&"suppe"]; n.sichern(); var s: Dictionary = n.spielstand(); ok(s.stand["Auftraege"].f.size() == au.fertig.size() and s.figuren.values()[0].aufsaetze.size() == 1, "Auftraege und Aufsaetze gespeichert"); n.loeschen()
	print("Ergebnis: %d Fehler" % fehler if fehler == 0 else "FEHLER GESAMT: %d" % fehler); quit(1 if fehler else 0)
