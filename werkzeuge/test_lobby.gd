extends "res://werkzeuge/test_koop.gd"
# Lobby: zusammen warten, Einstellungen sehen, starten, nach dem Tod ohne neuen Code weiterspielen. Startet das zweite Spiel selbst.
func knoepfe(t: String) -> Array: return current_scene.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with(t) and b.is_visible_in_tree())
func texte() -> String: return " ".join(current_scene.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))
func in_runde() -> bool: return n.runde != null and is_instance_valid(n.runde) and n.runde.laeuft and n.figuren.size() == 1 and current_scene.has_node("Spieler")
func _host() -> void:
	for t in DirAccess.get_files_at("user://"): if t.begins_with("koop_"): DirAccess.remove_absolute("user://" + t)
	root.get_node("Einstellungen").name_ = "Eins"; change_scene_to_file("res://szenen/menue.tscn"); await process_frame; await process_frame
	var m := current_scene; m._zusammen(); knoepfe("Lobby eröffnen")[0].pressed.emit(); await process_frame; n.code_raum = "ABCD2345"; m._lobby()   # im Test ist der Treffpunkt aus
	ok(n.lobby and n.runde == null and m._wo == "lobby", "Lobby ist offen, noch keine Runde"); ok(n.code_raum.length() == 8 and texte().contains(n.code_lesbar()), "Code steht gross in der Lobby (%s)" % n.code_lesbar())
	knoepfe("Code kopieren")[0].pressed.emit(); ok(texte().contains("kopiert"), "Code laesst sich kopieren"); ok(texte().contains("Warte auf Mitspieler"), "Wartet auf Mitspieler")
	OS.set_environment("ROLLE", "gast"); var pid := OS.create_process(OS.get_executable_path(), ["--headless", "--path", ".", "-s", "werkzeuge/test_lobby.gd"])
	ok(await bis(func() -> bool: return n.namen.size() == 2, 25), "Mitspieler ist in der Lobby"); await process_frame; ok(texte().contains("Zwei") and n.runde == null, "Sein Name steht da, die Runde wartet")
	m._r["schwer"] = 0; m._plane(3); zeichen("plan"); ok(await auf("plan_ok"), "Mitspieler sieht die Einstellungen")
	knoepfe("Spiel starten")[0].pressed.emit(); ok(await bis(in_runde, 60), "Runde laeuft, beide sind drin (%s)" % str(n.namen.values())); ok(n.tage == 3 and not n.lobby, "Mit der gewaehlten Laenge"); var code: String = n.code_raum
	ok(await auf("runde1", 40), "Mitspieler ist in der Runde")
	# Alle tot: neue Runde, der Mitspieler bleibt dabei
	for figur in n.alle_figuren(): figur.liegt = true
	n.runde._pruefe_ende()
	await warte(0.4)
	ok(n.runde.vorbei and n.runde.get_node("Spieler").hud._ende.visible, "Gemeinsames Rundenende")
	n.runde.get_node("Spieler").hud._neue_runde(); await warte(0.3); zeichen("neu1")
	ok(await bis(in_runde, 60), "Neue Runde: Mitspieler ohne neuen Code wieder dabei"); ok(n.code_raum == code, "Code ist derselbe"); ok(await auf("runde2", 40), "Auch beim Mitspieler laeuft die neue Runde")
	# Zurueck in die Lobby und noch einmal los
	n.zur_lobby(); ok(await bis(func() -> bool: return current_scene != null and current_scene.has_method("_lobby") and current_scene._wo == "lobby"), "Host ist zurueck in der Lobby"); ok(n.namen.size() == 2 and n.code_raum == code and texte().contains("Zwei"), "Mitspieler und Code sind noch da")
	ok(await auf("lobby2", 30), "Mitspieler ist auch in der Lobby"); knoepfe("Spiel starten")[0].pressed.emit(); ok(await bis(in_runde, 60), "Dritte Runde laeuft zu zweit"); ok(await auf("fertig", 40), "Gast ist durch"); ok(FileAccess.get_file_as_string("user://koop_fertig") == "0", "Gast meldet %s Fehler" % FileAccess.get_file_as_string("user://koop_fertig"))
	print("Ergebnis: %d Fehler" % fehler); if OS.is_process_running(pid): OS.kill(pid)
func _gast() -> void:
	root.get_node("Einstellungen").name_ = "Zwei"; change_scene_to_file("res://szenen/menue.tscn"); await process_frame; await process_frame; current_scene._zusammen(); n.beitreten("127.0.0.1")
	ok(await bis(func() -> bool: return n.lobby and current_scene._wo == "lobby", 25), "  Gast: in der Lobby"); ok(knoepfe("Spiel starten").is_empty() and texte().contains("Eins"), "  Gast: sieht den Host, kann nicht starten")
	await auf("plan"); ok(await bis(func() -> bool: return n.plan.get("tage", 0) == 3 and texte().contains("3 Tage")), "  Gast: Einstellungen kommen an"); zeichen("plan_ok")
	ok(await bis(in_runde, 60), "  Gast: Runde 1"); var r1: int = n.runde.get_instance_id(); await warte(0.5); zeichen("runde1"); await auf("neu1", 40)
	ok(await bis(func() -> bool: return in_runde() and n.runde.get_instance_id() != r1, 60), "  Gast: Runde 2 ohne neuen Code"); ok(current_scene.get_node("Spieler").lebt and not current_scene.get_node("Spieler").hud._ende.visible, "  Gast: lebt wieder"); await warte(0.5); zeichen("runde2")
	ok(await bis(func() -> bool: return n.lobby and current_scene != null and current_scene.has_method("_lobby") and current_scene._wo == "lobby", 40), "  Gast: zurueck in der Lobby"); zeichen("lobby2")
	ok(await bis(in_runde, 60), "  Gast: Runde 3"); await warte(0.5); var x := FileAccess.open("user://koop_fertig", FileAccess.WRITE); x.store_string(str(fehler)); x.close(); await warte(0.5)
