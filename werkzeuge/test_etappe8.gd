extends "res://werkzeuge/test_etappe4.gd"
# Version 8: der Hund, kochen, gemuetliches Lager, Darts, die Schneeraupe
func _initialize() -> void:
	await process_frame
	OS.set_environment("SPIEL_TEST", "1"); n = root.get_node("Netz"); root.get_node("Einstellungen").vollbild = false; var pr := root.get_node("Profil"); pr.erfolge = []; pr.summe = {}
	var H: GDScript = load("res://skripte/hund.gd"); var K: GDScript = load("res://skripte/kochstelle.gd"); var S: GDScript = load("res://skripte/schneeraupe.gd"); var B: GDScript = load("res://skripte/bauwerk.gd"); var db := root.get_node("Beute")
	for g: StringName in K.GERICHTE: for a: StringName in K.GERICHTE[g][1]: if not db.ARTEN.has(a): ok(false, "Gericht %s: %s gibt es nicht" % [g, a])
	var sp = await neu(5, {}); var r := current_scene; var w = sp.welt; ruhe(); ok(await bis(func() -> bool: return r.hund() != null, 30), "Der Hund ist da"); var h = r.hund(); sp.inventar.max_kg = 300
	for p: Vector3 in H.ORTE: if weg(Vector3(0, 0, 6), p) > 1.2: ok(false, "Hundeplatz %s nicht erreichbar (%.1f)" % [p, weg(Vector3(0, 0, 6), p)])
	# Anfreunden
	for a: StringName in sp.inventar.inhalt.duplicate(): sp.inventar.weg(a)
	ok(h.hinweis(sp).begins_with("!") and not h.zahm(), "Ohne Futter bleibt er scheu"); gib(sp, [&"schokolade"]); ok(h.hinweis(sp).begins_with("!"), "Schokolade darf er nicht"); gib(sp, [&"suppe"])
	h.global_position = Vector3(2, 0.05, 6.2); sp.global_position = Vector3(0, 0.05, 6); h.benutzen(sp); ok(h.zahm() and h.herr == 1 and not sp.inventar.hat(&"suppe") and &"hund" in pr.erfolge, "Gefuettert: er folgt"); await bis(func() -> bool: return sp.hud._blatt.visible, 3); sp.hud.schliesse()
	sp.global_position = Vector3(-9, 0.05, 6); ok(await bis(func() -> bool: return h.global_position.distance_to(sp.global_position) < 3.2, 12), "Er kommt nach (%.1f m)" % h.global_position.distance_to(sp.global_position))
	h.zerlegen(sp); sp.global_position = Vector3(3, 0.05, 6); await warte(2.0); ok(h.zustand == H.Z.BLEIBT and h.global_position.distance_to(sp.global_position) > 7, "Bleib hier"); h.zerlegen(sp); ok(await bis(func() -> bool: return h.global_position.distance_to(sp.global_position) < 3.2, 12), "Komm mit")
	h.benutzen(sp); ok(h._streichel > 0, "Streicheln")
	sp.global_position = Vector3(-10, -3.38, 4); ok(await bis(func() -> bool: return h.global_position.distance_to(sp.global_position) < 4, 20), "Auch in den Keller (%.1f m)" % h.global_position.distance_to(sp.global_position)); sp.global_position = Vector3(0, 0.05, 6); await bis(func() -> bool: return h.global_position.distance_to(sp.global_position) < 3.2, 20)
	# Spueren
	var ko: Node = null
	for b in get_nodes_in_group("behaelter"): if w.ort(b.global_position)[0] == "Gepäckausgabe" and (ko == null or b.global_position.distance_to(sp.global_position) < ko.global_position.distance_to(sp.global_position)): ko = b
	ko.inhalt.append(&"hydraulik"); h.gemeldet.clear(); h._spur_ab = 0; ok(await bis(func() -> bool: return h.zustand == H.Z.SPUER, 12), "Er riecht das Hydraulikoel (Zustand %d, satt %.1f, Knurr %.1f, Abstand %.1f)" % [h.zustand, h.satt, h._knurr, ko.global_position.distance_to(sp.global_position)]); var sr: Node3D = h._spur if h._spur else ko; ok(await bis(func() -> bool: return sr.global_position.distance_to(h.global_position) < 2.4, 10), "  und laeuft hin"); h.zustand = H.Z.FOLGT; h._spur_ab = 100
	# Warnen und beissen
	h._knurr = 0; var g: Node = n.erzeuge("gegner", &"gestrandete", h.global_position + Vector3(4, 0.05, 1), 0.0, {"waffe": &"faust"}); await process_frame; g.set_physics_process(false); ok(await bis(func() -> bool: return h._knurr > 0, 3), "Er knurrt"); var lb: float = g.leben; g.zustand = g.Z.KAEMPFT
	ok(await bis(func() -> bool: return not is_instance_valid(g) or g.leben < lb, 10), "Er beisst zu"); ok(h.satt > 0 and h.kraft >= 2, "  und bleibt auf den Beinen")
	if is_instance_valid(g): n.entferne(g)
	await process_frame; h.kraft = 0; h.zustand = H.Z.WUND; h._ruhe = 9; gib(sp, [&"verband"]); h.benutzen(sp); ok(h.zustand == H.Z.FOLGT and h.kraft == 3, "Verband hilft ihm"); h.satt = 0; ok("Hunger" in h.hinweis(sp) or "Füttern" in h.hinweis(sp), "Hungrig")
	# Bauen: alles laesst sich setzen
	sp.global_position = Vector3(-4, 0.05, 6.4); var lager := {}
	for a: Array in [[&"teppich", Vector3(-3, 0, 5)], [&"sessel", Vector3(-1.6, 0, 6.6)], [&"lichterkette", Vector3(-3, 0, 7.8)], [&"radio_lager", Vector3(-5.6, 0, 5.0)], [&"kochstelle", Vector3(-1.4, 0, 4.4)], [&"dartscheibe", Vector3(-6.6, 0, 6.6)], [&"feuertonne", Vector3(-4.6, 0, 7.6)], [&"schlafplatz", Vector3(-3.2, 0, 6.4)]]: lager[a[0]] = n.erzeuge("bau", a[0], a[1], PI / 2 if a[0] == &"dartscheibe" else 0.0)
	await process_frame; h.global_position = Vector3(-3, 0.1, 4); h.satt = 20; lager[&"feuertonne"].host_nachlegen(1, &"holz"); lager[&"feuertonne"].host_anzuenden(1); await process_frame
	var beh: Array = w.behaglich(Vector3(-3.2, 0, 6.4)); ok(beh.size() == 8, "Gemuetlichkeit 8 (%s)" % ", ".join(beh)); lager[&"radio_lager"].benutzen(sp); lager[&"radio_lager"].benutzen(sp); ok(lager[&"radio_lager"].sender == 0 and w.behaglich(Vector3(-3.2, 0, 6.4)).size() == 7, "Radio aus"); lager[&"radio_lager"].benutzen(sp)
	# Kochen
	var t = lager[&"kochstelle"]; gib(sp, [&"suppe", &"suppe", &"kekse", &"holz"]); ok(not K.kennt(sp, &"grossvater"), "Grossvaters Rezept ist noch unbekannt"); t.benutzen(sp); ok(sp.hud._bau.visible, "Kochfenster"); await bild("kochen"); sp.hud.schliesse(); t.koche(sp, &"eintopf"); ok(t.portionen == 4 and t.an and not sp.inventar.hat(&"suppe") and &"koch" in pr.erfolge, "Eintopf ist fertig"); ok(w.feuer_nah(t.global_position + Vector3(1, 0, 0)), "  das Feuerchen waermt")
	sp.zustand.satt = 20; var hu: float = sp.zustand.hunger; t.benutzen(sp); ok(t.portionen == 3 and sp.zustand.satt > 60 and is_equal_approx(sp.zustand.hunger, hu * 0.5), "Gegessen: halber Hunger"); await warte(0.2); ok("Eintopf" in sp.hud._wahlhinweis.text, "  steht oben rechts")
	var me: Dictionary = sp.merken(); ok(me.wohl.has(&"eintopf"), "  wird gespeichert"); w.stunde += 15; sp._wohl_pruefen(); ok(sp.wohl.is_empty() and is_equal_approx(sp.zustand.hunger, hu), "  laesst nach"); sp.zustand.satt = 90; sp.zustand.waerme = 90
	# Schlafen im Lager
	sp.zaehler.erase("ausgeschlafen"); var wahl: int = sp.offene_wahl; sp.zustand.gesundheit = 40; sp._ausgeschlafen(["a", "b", "c", "d", "e"]); ok(sp.offene_wahl == wahl + 1 and sp.zustand.gesundheit == 100 and &"heim" in pr.erfolge, "Gemuetlich geschlafen: Staerke und Gesundheit"); sp._ausgeschlafen(["a", "b", "c", "d", "e"]); ok(sp.offene_wahl == wahl + 1, "  die Staerke gibt es nur einmal")
	# Darts
	var da = lager[&"dartscheibe"]; var L: GDScript = load("res://skripte/lagerding.gd"); ok(L.punkte(0.01) == 50 and L.punkte(0.1) == 15 and L.punkte(0.4) == 0, "Ringe"); sp.global_position = da.global_position + Vector3(2.1, 0.05, 0); sp.reset_physics_interpolation(); schau(sp, da.global_position + Vector3(2.1, 0.05, 0), da.global_position + Vector3(0, 1.55, 0)); await warte(0.3); sp.ausdauer = 100
	for i in 3: da._wirf(sp)
	ok(da._pfeile.size() == 3 and da._summe > 0, "Drei Pfeile, %d Punkte" % da._summe); await bild("darts"); da._wirf(sp); ok(da._pfeile.size() == 1, "  neue Runde")
	# Speichern
	n.sichern(); var stand: Dictionary = n.spielstand(); sp = await neu(5, stand); r = current_scene; w = sp.welt; ruhe(); sp.inventar.max_kg = 300; h = r.hund(); await warte(1.0); ok(get_nodes_in_group("hund").size() == 1 and h.zahm(), "Der Hund ist nach dem Laden noch da"); ok(get_nodes_in_group("kochstelle")[0].portionen == 3, "Kessel gespeichert")
	# Schneeraupe
	var ra = get_first_node_in_group("raupe"); ok(ra != null and weg(Vector3(0, 0, 6), ra.global_position + Vector3(2.4, 0, 0)) < 1.0, "Schneeraupe erreichbar"); var tor: Node3D = r.find_child("TorWinter", true, false); ok(tor != null, "Tor gefunden")
	ra.benutzen(sp); await warte(0.3); ok(sp.hud._blatt.visible and ra.gelesen, "Blick durch die Scheibe"); sp.hud.schliesse(); ok(ra.hinweis(sp).begins_with("!Es fehlt"), "Zeigt, was fehlt")
	for a: StringName in S.BRAUCHT: for i in S.BRAUCHT[a]: gib(sp, [a]); ra.benutzen(sp)
	for i in S.braucht_kanister(): gib(sp, [&"kanister"]); ra.benutzen(sp)
	ok(ra.fertig() and is_equal_approx(ra.anteil(), 1.0), "Repariert und vollgetankt"); w.stunde = 24 + 10.0; ra.benutzen(sp); ok(not ra.laeuft and "Tag 3" in ra.hinweis(sp), "Vor Tag 3 traegt das Eis nicht"); w.stunde = 48 + 10.0; sp.global_position = ra.global_position + Vector3(2.4, 0.05, 0); var vorher := get_nodes_in_group("gegner").size()
	ra.benutzen(sp); ok(ra.laeuft, "Der Motor laeuft"); ok(await bis(func() -> bool: return get_nodes_in_group("gegner").size() > vorher, 8), "Es kommt Besuch"); ruhe(); ra.warm = 27.5; await warte(1.2); ruhe(); ra.warm = 53.5; await warte(1.2); ruhe(); ok(ra._welle == 3, "Drei Wellen"); ra.warm = S.WARM - 0.3; await warte(0.8); ok("Abfahren" in ra.hinweis(sp), "Warm")
	for x in get_nodes_in_group("gegner"): x.set_physics_process(false)
	ra.benutzen(sp); ok(r.vorbei and ra.weg, "Abfahrt"); await warte(6.0); await bild("abfahrt"); ok(await bis(func() -> bool: return sp.hud._ende.visible, 15), "Ende wird gezeigt"); ok(&"eis" in pr.erfolge and &"hund_flucht" in pr.erfolge and not &"flucht" in pr.erfolge, "Erfolge fuer den zweiten Weg"); await bild("ende_eis")
	print("Ergebnis: %d Fehler" % fehler); quit(1 if fehler else 0)
