extends "res://werkzeuge/test_etappe1.gd"
# Etappe 2: Zerlegen, Bauen, Feuer, Schlafen, Tod, Schwierigkeit
func neu() -> Array:
	paused = false; change_scene_to_file("res://szenen/raum.tscn"); await process_frame; await process_frame
	for i in 12: await physics_frame
	var sp := current_scene.get_node("Spieler"); return [sp, sp.welt]
func halte(k: Key, s: float) -> void: taste(k, true); await warte(s); taste(k, false); await process_frame
## Rechnet einen Tag ohne Grafik durch. plan: Stunde -> Aktion
func rechne(name_: String, ort: Vector3, an: Array, essen: Dictionary, feuer: Array, wind := 0, bett := false, ab := 20.0, dicht := false) -> Dictionary:
	var a := await neu(); var sp = a[0]; var w = a[1]; w.set_process(false)
	# Beim schnellen Szenenwechsel darf die Wegberechnung der alten Runde nicht mehr laufen.
	while not current_scene.netz_fertig: await process_frame
	sp.zustand.an.assign([])
	for i in wind: var b = load("res://skripte/bauwerk.gd").neu(&"windschutz"); b.position = ort + [Vector3(1.0, 0, 0), Vector3(0, 0, -1.2)][i]; b.rotation.y = [PI / 2, 0.0][i]; current_scene.add_child(b)
	var f = null
	if feuer.size(): f = load("res://skripte/bauwerk.gd").neu(&"feuertonne"); f.position = ort + Vector3(-0.2, 0, -0.95) if wind == 0 else ort + Vector3(0.35, 0, -0.7); current_scene.add_child(f)
	await physics_frame; await physics_frame
	var tief := 100.0
	while w.stunde < 31.0 and sp.lebt:
		var h: float = w.stunde
		sp.global_position = ort if h >= 17.0 else Vector3(0, 0, 4.2)
		if h >= 10.5: sp.zustand.an.assign(an)
		for e: float in essen: if h >= e: sp.zustand.nutze(essen[e], f != null and f.an); essen.erase(e); break
		if f and feuer.size() == 2 and h >= feuer[0]: f.vorrat = feuer[1] * 1.6; f.an = true; feuer = [0]
		sp.schlaeft = bett and h >= ab
		w.vergehen(0.05); tief = minf(tief, sp.zustand.waerme)
	print("        %-46s %s  Tag %s  Waerme %3d (min %3d)  Satt %3d  Gesund %3d" % [name_, "LEBT" if sp.lebt else "TOT ", w.uhrzeit(), sp.zustand.waerme, tief, sp.zustand.satt, sp.zustand.gesundheit])
	return {"lebt": sp.lebt, "stunde": w.stunde}
func _initialize() -> void:
	await process_frame
	root.get_node("Einstellungen").vollbild = false
	var a := await neu(); var sp = a[0]; var w = a[1]; var inv = sp.inventar; var hud = sp.hud
	ok(w.uhrzeit().begins_with("08:0") and w.tag() == 1, "Start am Tag 1 um 8 Uhr")
	# Palette mit X zerlegen
	var pal: Node3D = get_nodes_in_group("x").front() if false else current_scene.get_node("Moebel").get_children().filter(func(x: Node) -> bool: return x.name.begins_with("Palette") and absf(x.rotation.x) < 0.1)[0]
	await schau(sp, Vector3(-9.6, 0.02, 6.4), pal.global_position + Vector3(0, 0.1, 0)); ok(sp._ziel != null and sp._ziel.zweit(sp).begins_with("Palette"), "Palette im Blick"); await halte(KEY_X, 2.0)
	ok(inv.anzahl(&"holz") == 3 and not is_instance_valid(pal), "X halten zerlegt die Palette zu 3 Holz")
	# Koffer erst leeren, dann zerlegen
	var k: Node3D = koffer().filter(func(x: Node) -> bool: return x.position.distance_to(Vector3(-4.6, 0, 4.1)) < 0.1)[0]
	await schau(sp, k.global_position + Vector3(0.9, 0.02, 0.7), k.global_position + Vector3(0, 0.2, 0)); ok(sp._ziel.zweit(sp) == "", "Voller Koffer laesst sich nicht zerlegen")
	k.offen = true; k.inhalt.clear(); await halte(KEY_X, 2.0); ok(inv.anzahl(&"stoff") == 2 and inv.anzahl(&"metall") == 1, "Leerer Koffer gibt 2 Stoff und 1 Metall")
	var bank: Node = current_scene.get_node("Moebel/Sitzreihe/Festkoerper"); ok(bank.zweit(sp).begins_with("!"), "Sitzbank braucht das Multitool"); inv.hinzu(&"multitool"); ok(not bank.zweit(sp).begins_with("!"), "Mit Multitool geht es")
	# Bauen
	inv.hinzu(&"metall"); inv.hinzu(&"stoff"); inv.hinzu(&"feuerzeug"); await schau(sp, Vector3(2.0, 0.02, 7.6), Vector3(2.0, 0.0, 5.8)); await tippe(KEY_B); ok(hud._bau.visible, "B oeffnet das Baumenue"); hud.schliesse(); sp.bauen.waehle(&"feuertonne"); await process_frame; await process_frame
	ok(sp.bauen._gut and sp.bauen.setzen(), "Feuertonne gebaut"); ok(inv.anzahl(&"metall") == 0, "Material bezahlt"); await physics_frame; await physics_frame
	sp.bauen.waehle(&"feuertonne"); ok(sp.bauen.plan == &"", "Ohne Material kein Bauplan")
	var f: Node3D = get_nodes_in_group("feuer")[0]; await schau(sp, Vector3(2.0, 0.02, 7.0), f.global_position + Vector3(0, 0.5, 0)); await tippe(KEY_E); ok(f.vorrat > 1.5 and not f.an, "Holz nachgelegt"); await halte(KEY_E, 1.6); ok(f.an, "Feuer brennt")
	var warm: float = w.temperatur(sp.global_position); var kalt: float = w.temperatur(Vector3(-8, 0, -2)); ok(warm > kalt + 12, "Am Feuer waermer (%.0f gegen %.0f Grad)" % [warm, kalt])
	ok(w.temperatur(Vector3(3.9, 0, -6)) < kalt, "Am Loch ist es am kaeltesten"); ok(w.windschutz(Vector3(12.3, 0, 8.3)) > w.windschutz(Vector3(0, 0, 4.5)) + 0.3, "Ecke schuetzt mehr als die offene Halle (%.2f gegen %.2f)" % [w.windschutz(Vector3(12.3, 0, 8.3)), w.windschutz(Vector3(0, 0, 4.5))])
	# Essen und Anziehen
	inv.inhalt.clear(); inv.hinzu(&"suppe"); inv.hinzu(&"jacke"); var satt: float = sp.zustand.satt; sp.nutze(&"suppe"); ok(sp.zustand.satt > satt + 30 and not inv.hat(&"suppe"), "Suppe macht satt und ist weg"); sp.nutze(&"jacke"); ok(sp.zustand.kleidung() == 7.0 and inv.inhalt.is_empty(), "Jacke angezogen"); sp.ausziehen(&"jacke"); ok(inv.hat(&"jacke") and sp.zustand.an.is_empty(), "Jacke wieder im Rucksack"); sp.nutze(&"jacke")
	# Scheibe
	inv.inhalt.clear(); for i in 3: inv.hinzu(&"holz")
	inv.hinzu(&"klebeband"); var vor: float = w.temperatur(Vector3(3.9, 0, -5)); await schau(sp, Vector3(3.9, 0.3, -6.3), Vector3(3.9, 1.6, -8.1)); await halte(KEY_E, 2.4); ok(w.dicht and inv.inhalt.is_empty() and w.temperatur(Vector3(3.9, 0, -5)) > vor + 2, "Scheibe abgedichtet, es wird waermer")
	# Schlafen
	for i in 3: inv.hinzu(&"stoff")
	await schau(sp, Vector3(3.6, 0.02, 7.4), Vector3(3.8, 0.0, 5.6)); sp.bauen.waehle(&"schlafplatz"); await process_frame; ok(sp.bauen.setzen(), "Schlafplatz gebaut"); await physics_frame
	var bett: Node3D = get_nodes_in_group("schlafplatz")[0]; ok(bett.hinweis(sp).begins_with("!"), "Tagsueber kein Schlafen"); w.stunde = 21.0; f.vorrat = 9.0; f.an = true; sp.zustand.satt = 80; sp.zustand.waerme = 90
	sp.schlafen(bett); await warte(1.2); ok(sp.schlaeft, "Schlaeft"); var t0 := Time.get_ticks_msec()
	while sp.schlaeft and Time.get_ticks_msec() - t0 < 25000: await process_frame
	ok(w.tag() == 2 and sp.lebt and not hud._ende.visible, "Morgen erreicht: Tag %d, %s Uhr, Waerme %d" % [w.tag(), w.uhrzeit(), sp.zustand.waerme])
	await warte(1.4); ok(sp.bedienbar and not sp.schlaeft, "Danach geht es von selbst weiter")
	var netz := root.get_node("Netz"); var st: Dictionary = netz.spielstand(); ok(st.size() > 0 and st.stand["Welt"].stunde > 31.0, "Am Morgen wurde gespeichert")
	netz.neu(5, st); await process_frame; for i in 20: await physics_frame
	while not current_scene.netz_fertig: await process_frame
	sp = current_scene.get_node("Spieler"); w = sp.welt; hud = sp.hud; ok(w.tag() == 2 and get_nodes_in_group("feuer").size() == 1 and get_nodes_in_group("schlafplatz").size() == 1 and current_scene.get_node("KaputteScheibe").dicht, "Weiterspielen: Tag, Feuer, Bett und Scheibe sind wieder da"); ok(sp.zustand.kleidung() == 7.0 and koffer().size() == 17, "Jacke noch an, zerlegter Koffer bleibt weg")
	sp.zustand.waerme = 0; sp.zustand.gesundheit = 0.01; await warte(0.3); ok(not sp.lebt and hud._ende.visible, "Tod zeigt das Ende (%s)" % sp.zustand.grund); ok(netz.spielstand().is_empty(), "Nach dem Tod ist der Spielstand weg")
	print("Schwierigkeit (ab 17 Uhr am genannten Ort):")
	var ecke := Vector3(12.0, 0.02, 2.0); var win := Vector3(-12.3, 0.02, 8.3); var satt_ := {12.0: &"suppe", 18.0: &"kekse", 23.0: &"suppe"}
	var r1 := await rechne("nichts getan", Vector3(0, 0, 4.2), [], {}, [])
	ok(not r1.lebt and r1.stunde > 18 and r1.stunde < 29, "Wer nichts tut, stirbt in der Nacht")
	var r2 := await rechne("nur Jacke", Vector3(0, 0, 4.2), [&"jacke"], satt_.duplicate(), []); ok(not r2.lebt, "Nur eine Jacke reicht nicht")
	var r3 := await rechne("Jacke+Pullover, Ecke, Bett, kein Feuer", win, [&"jacke", &"pullover"], satt_.duplicate(), [], 0, true)
	var r4 := await rechne("Jacke, Feuer mit 4 Holz ab 20 Uhr, offen", Vector3(0, 0, 4.4), [&"jacke"], satt_.duplicate(), [20.0, 4], 0, true)
	var r5 := await rechne("Jacke, Feuer mit 4 Holz, Ecke, Windschutz, Bett", win, [&"jacke"], satt_.duplicate(), [20.0, 4], 2, true); ok(r5.lebt, "Eine richtige Basis bringt einen durch")
	await rechne("Alles, Scheibe egal, 5 Holz", win, [&"jacke", &"pullover"], satt_.duplicate(), [20.0, 5], 2, true)
	var r7 := await rechne("Basis, aber nie gegessen", win, [&"jacke", &"pullover"], {}, [20.0, 5], 2, true)
	print("Ergebnis: %d Fehler" % fehler); quit(1 if fehler else 0)
