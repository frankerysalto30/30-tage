extends "res://werkzeuge/test_etappe1.gd"
# Der grosse Flughafen: Wege, Tueren, Gruppen, Funk, Notizen, Waffencontainer, mehrere Tage, Flucht
var n: Node
func bis(k: Callable, s := 12.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < s * 1000:
		if k.call(): return true
		await process_frame
	return false
func neu(tage: int, stand := {}) -> Node:
	paused = false; n.neu(tage, stand); await process_frame; await process_frame; for i in 12: await physics_frame
	await bis(func() -> bool: return current_scene.netz_fertig, 40); return current_scene.get_node("Spieler")
func weg(a: Vector3, b: Vector3) -> float:
	var p := NavigationServer3D.map_get_path(current_scene.get_world_3d().navigation_map, a, b, true)
	return p[-1].distance_to(b) if p.size() else 999.0
func ruhe() -> void: for g in get_nodes_in_group("gegner"): g.set_physics_process(false)
func _initialize() -> void:
	await process_frame
	n = root.get_node("Netz"); root.get_node("Einstellungen").vollbild = false; var log_ := root.get_node("Logbuch"); log_.notizen = []
	var sp = await neu(5); var r := current_scene; var w = sp.welt; ruhe(); await warte(0.3)
	ok(r.netz_fertig, "Wegenetz ist fertig")
	var start := Vector3(0, 0, 6)
	for z: Array in [["Dienstgang", Vector3(-15, 0, 0)], ["Funkraum", Vector3(-18.2, 0, 4)], ["Abflughalle", Vector3(0, 0, 20)], ["Sicherheitszentrale", Vector3(14, 0, 28)], ["Ladenzeile", Vector3(28, 0, 20)], ["Frachthalle", Vector3(-34, 0, 14)], ["Gates", Vector3(28, 0, -1)], ["Vorfeld", Vector3(-15, 0, -14)], ["Hangar", Vector3(-30, 0, -26)]]:
		ok(w.ort(z[1])[0] == z[0] and weg(start, z[1]) < 0.8, "Weg von der Gepaeckausgabe: %s (Rest %.1f m)" % [z[0], weg(start, z[1])])
	for g: StringName in r.LAGER: for p: Vector3 in r.LAGER[g].posten: if weg(start, p) > 0.9: ok(false, "Posten %s von %s nicht erreichbar (%.1f)" % [p, g, weg(start, p)])
	for e: Node3D in get_nodes_in_group("eingang"): if weg(start, e.global_position) > 0.9: ok(false, "Eingang %s nicht erreichbar" % e.global_position)
	# Jeder Behaelter und jede Notiz muss von irgendwo greifbar sein
	var raum: PhysicsDirectSpaceState3D = sp.get_world_3d().direct_space_state
	for k: Node3D in get_nodes_in_group("behaelter") + r.find_children("Notiz*", "StaticBody3D", true, false) + get_nodes_in_group("funk"):
		var gut := false; var m: Vector3 = k.global_position + Vector3(0, 0.02 if not k.get("masse") else k.masse.y * 0.6, 0)
		for a in 24:
			if gut: break
			for d: float in [0.8, 1.2, 1.7, 2.2] + ([3.6, 4.6] if k.get("modell") == "container" else []):
				var p := k.global_position + Vector3(cos(a * TAU / 24) * d, 0, sin(a * TAU / 24) * d); p.y = 0.1
				for h: float in [-3.4, 2.8, 3.6, 9.25]: if k.global_position.y > h - 0.1 and (h > 0 or k.global_position.y < -0.5): p.y = h + 0.1   # Keller, Kabine, Lounge, Kanzel
				if weg(start, p) > (0.35 if p.y < 1 and p.y > 0 else 0.5): continue
				var f := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.6, 0), m, 1 | 2 | 8 | 32); var t := raum.intersect_ray(f)
				if t and t.collider == k and t.position.distance_to(f.from) < 2.3: gut = true; break
		if not gut: ok(false, "%s bei %s nicht erreichbar" % [k.name, k.global_position])
	ok(true, "Erreichbarkeit von %d Behaeltern geprueft" % get_nodes_in_group("behaelter").size())
	# Tueren
	var t: Node = r.get_node("Waende/TuerDienst"); await schau(sp, Vector3(-11.8, 0.02, -5), Vector3(-13.15, 1.2, -5)); ok(sp._ziel == t, "Tuer im Blick"); await bild("tuer"); await tippe(KEY_E); await warte(0.6); ok(t.offen, "E oeffnet die Tuer")
	sp._blick.x = PI / 2; sp._blick.y = 0; taste(KEY_W, true); await warte(1.6); taste(KEY_W, false); ok(sp.global_position.x < -14, "Durch die offene Tuer gegangen (x=%.1f)" % sp.global_position.x); t.host_stelle(1, false); await warte(0.6)
	sp.inventar.hinzu(&"holz"); sp.inventar.hinzu(&"holz"); t.zerlegen(sp); ok(t.riegel > 100 and not sp.inventar.hat(&"holz"), "Tuer verrammelt"); t.host_stelle(1, true); ok(not t.offen, "Verrammelte Tuer geht nicht auf")
	var tor: Node = r.get_node("Waende/TorHalle"); var ke: Node = r.get_node("Waende").get_children().filter(func(x: Node) -> bool: return x.name.begins_with("Schalter") and x._t == tor)[0]; await schau(sp, ke.global_position + Vector3(0.2, -1.23, 1.3 if ke.global_position.z > 9.15 else -1.3), ke.global_position); ok(sp._ziel == ke, "Schalter am Rolltor im Blick")
	taste(KEY_E, true); await warte(1.0); taste(KEY_E, false); await warte(1.9); ok(tor.offen, "Rolltor faehrt hoch"); await bild("tor")
	# Ein Gegner schlaegt die verrammelte Tuer ein
	for g in get_nodes_in_group("gegner"): n.entferne(g)
	await process_frame; t.riegel = 14.0; sp.global_position = Vector3(-6, 0.05, -5); var g1: Node = n.erzeuge("gegner", &"arbeiter", Vector3(-16, 0.05, -5), 0.0, {"waffe": &"brechstange"}); await physics_frame; tor.host_stelle(1, false); g1.suche(Vector3(-8, 0, -5), true); ok(await bis(func() -> bool: return is_instance_valid(g1) and t.offen and g1.global_position.x > -12.5, 15), "Gegner bricht die Tuer auf und kommt herein"); if is_instance_valid(g1): n.entferne(g1)
	# Funk und Notizen
	var fu: Node = get_nodes_in_group("funk")[0]; ok(fu.neues(), "Neuer Funkspruch"); fu.benutzen(sp); ok(sp.hud._blatt.visible and not sp.bedienbar, "Funkspruch wird angezeigt"); await bild("funk"); await tippe(KEY_ESCAPE); ok(not sp.hud._blatt.visible and sp.bedienbar and not fu.neues(), "Text geschlossen")
	var G = load("res://skripte/geschichte.gd"); var zettel := r.find_children("Notiz*", "StaticBody3D", true, false); var liegend: Array = G.NOTIZEN.keys().filter(func(k: String) -> bool: return not k.begins_with("winker")); ok(zettel.size() == liegend.size() and liegend.size() == G.NOTIZEN.size() - 3 and liegend.all(func(k: String) -> bool: return zettel.any(func(x: Node) -> bool: return x.kennung == k)), "Alle %d Notizen liegen im Flughafen" % zettel.size())
	zettel[0].benutzen(sp); ok(log_.notizen.size() == 1, "Notiz steht im Logbuch"); await tippe(KEY_E); ok(not sp.hud._blatt.visible, "E schliesst die Notiz")
	for tg in range(1, 6): ok(not G.funk(tg, 5).contains("{"), "Funk Tag %d: %s" % [tg, G.funk(tg, 5).left(48)])
	await tippe(KEY_M); ok(sp.hud._plan.visible, "M zeigt den Lageplan"); await bild("plan"); await tippe(KEY_M); ok(not sp.hud._plan.visible and sp.bedienbar, "M schliesst ihn")
	# Waffencontainer
	var c: Node = get_nodes_in_group("behaelter").filter(func(k: Node) -> bool: return k.tabelle == "waffen")[0]; ok(c.hinweis(sp).begins_with("!") and c.inhalt.has(&"sturmgewehr"), "Container 7 ist zu und gut gefuellt"); sp.inventar.hinzu(&"karte"); ok(not c.hinweis(sp).begins_with("!"), "Mit der Zugangskarte geht er auf")
	# Rucksack
	sp.inventar.leeren(); sp.inventar.hinzu(&"rucksack"); sp.nutze(&"rucksack"); ok(sp.inventar.max_kg == 24.0, "Trekkingrucksack traegt 6 kg mehr"); for i in 4: sp.inventar.hinzu(&"kanister")
	sp.ausziehen(&"rucksack"); ok(&"rucksack" in sp.zustand.an, "Voll beladen laesst er sich nicht ablegen"); sp.inventar.leeren(); sp.ausziehen(&"rucksack"); ok(sp.inventar.max_kg == 18.0, "Leer schon"); sp.inventar.leeren()
	# Teile und Kerosin
	for seed_ in 8:
		sp = await neu([3, 5, 10, 30][seed_ % 4]); var z := {}; for k in get_nodes_in_group("behaelter"): for a in k.inhalt: z[a] = z.get(a, 0) + 1
		var fl: Node = get_nodes_in_group("flugzeug")[0]; var tage: int = n.tage; var tank := 1 + int((tage - 1) / ceili(tage / 5.0)); if not (z.get(&"batterie", 0) == 1 and z.get(&"zuendkerzen", 0) == 1 and z.get(&"hydraulik", 0) == 1 and z.get(&"enteiser", 0) == 1 and z.get(&"kanister", 0) + tank >= fl.bedarf() + 1): ok(false, "Zu wenig fuer die Flucht: %s" % z)
		if seed_ < 4: print("        %d Tage: braucht %d Kanister, %d versteckt, Tankwagen gibt %d" % [tage, fl.bedarf(), z.kanister, tank])
	ok(true, "Alle Flugzeugteile liegen in jeder Runde bereit")
	sp = await neu(3); r = current_scene; w = sp.welt; ruhe(); w.set_process(false); var f: Node = get_nodes_in_group("flugzeug")[0]
	var hallen49 = r.get_node("Ankunft/Innenraum/Werkhallen")
	hallen49._aktualisieren()
	ok(hallen49.reihen.map(func(l): return l.text) == ["A","B","C"], "Drei Regalreihen gekennzeichnet")
	ok(hallen49.felder.size() == 4 and hallen49.felder.values().all(func(l): return l.text == "FEHLT"), "Wartungstafel vor dem Einbau")
	f.position.y = 0.3
	hallen49._process(0.01)
	ok(not hallen49.schatten.visible, "Kein mitfliegender Bodenschatten")
	f.position.y = 0.0
	hallen49._process(0.01)
	ok(hallen49.schatten.visible, "Schatten am Boden sichtbar")
	var ta: Node = r.get_node("Vorfeld/Tankwagen"); ta.benutzen(sp); ok(sp.inventar.hat(&"kanister") and ta.hinweis(sp).begins_with("!"), "Tankwagen gibt einen Kanister, dann friert er zu"); w.stunde += 24; ok(not ta.hinweis(sp).begins_with("!"), "Am naechsten Tag wieder"); w.stunde -= 24
	await schau(sp, Vector3(-39.5, 0.05, -28.6), Vector3(-39.5, 1.6, -31)); ok(sp._ziel == f, "Flugzeug im Blick"); await bild("flugzeug"); f.benutzen(sp); ok(f.kanister == 1 and not sp.inventar.hat(&"kanister"), "Getankt: Reichweite %d km" % f.reichweite())
	hallen49._aktualisieren()
	ok(hallen49.reichweite.text.contains("1     /     %d VON" % f.reichweite()), "Tafel zeigt Tankfüllung und Reichweite")
	for a: StringName in f.TEILE: sp.inventar.hinzu(a); f.benutzen(sp)
	ok(f._fehlt().is_empty(), "Alle Teile eingebaut"); f.kanister = 3; ok(f.reichweite() >= 420, "Mit leerem Rucksack reicht es (%d km)" % f.reichweite()); for i in 7: sp.inventar.hinzu(&"jacke")
	hallen49._aktualisieren()
	ok(hallen49.felder.values().all(func(l): return l.text == "EINGEBAUT"), "Wartungstafel nach Einbau")
	ok(hallen49.reichweite.text.contains("%d VON" % f.reichweite()) and hallen49.reichweite.modulate.is_equal_approx(hallen49.GELB), "Tafel meldet knappe Reichweite unter Last")
	ok(f.reichweite() < 420, "Mit vollem Rucksack nicht (%d km)" % f.reichweite()); sp.inventar.leeren(); ok(f.zweit(sp).begins_with("!"), "Im Sturm kein Start"); n.bitte(f, "start"); ok(not r.vorbei, "Auch der Host laesst es nicht zu")
	# Auge des Sturms verpassen, dann erwischen
	w.stunde = 24.0 * 2 + 12; w.licht(); ok(w.auge() and w.sturm() < 0.05 and w.tag() == 3, "Tag 3, 12 Uhr: Auge des Sturms"); await bild("auge"); var warm_: float = w.draussen()
	for i in 60: w.vergehen(0.1); sp.zustand.waerme = 90; sp.zustand.satt = 90
	ok(w.verpasst == 1 and w.fenster_tag() == 5 and not w.auge(), "Verpasst: naechstes Auge an Tag %d" % w.fenster_tag()); ok(w.draussen() < warm_ - 12, "Danach wird es viel kaelter (%.0f statt %.0f Grad)" % [w.draussen(), warm_])
	w.stunde = 24.0 * 4 + 9; ok(not f.zweit(sp).begins_with("!"), "Beim zweiten Auge laesst sich starten"); f.zerlegen(sp); ok(r.vorbei, "Start"); await warte(6.0); await bild("abflug1"); await warte(4.5); await bild("abflug2")
	ok(await bis(func() -> bool: return sp.hud._ende.visible, 20), "Abflug laeuft durch bis zum Ende"); ok(log_.fluege >= 1 and log_.runden[0].ende == "Entkommen", "Logbuch: %s" % str(log_.runden[0])); await bild("entkommen")
	# Speichern mit dem grossen Flughafen
	sp = await neu(10); r = current_scene; ruhe(); r.get_node("Waende/TorFracht").host_stelle(1, true); sp.welt.stunde = 40.0; r._neuer_tag(); n.sichern(); var zahl := get_nodes_in_group("gegner").size(); sp = await neu(10, n.spielstand()); ok(sp.welt.tag() == 2 and current_scene.get_node("Waende/TorFracht").offen and get_nodes_in_group("gegner").size() == zahl, "Weiterspielen: Tag, Tore und %d Gegner stimmen" % zahl); n.loeschen()
	print("Ergebnis: %d Fehler" % fehler); quit(1 if fehler else 0)
