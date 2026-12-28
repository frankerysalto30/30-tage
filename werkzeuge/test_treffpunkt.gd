extends SceneTree
# Beitreten mit dem achtstelligen Code. Ohne ROLLE startet alles selbst auf diesem PC; test_treffpunkt.sh stellt zwei Router dazwischen.
var n: Node
var fehler := 0
func ok(b: bool, t: String) -> void: print(("OK      " if b else "FEHLER  ") + t); if not b: fehler += 1
func bis(k: Callable, s := 20.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < s * 1000:
		if k.call(): return true
		await process_frame
	return false
func _initialize() -> void:
	await process_frame
	n = root.get_node("Netz"); root.get_node("Einstellungen").vollbild = false; n.hinweis.connect(func(t: String) -> void: if t: print("        Meldung: ", t))
	var rolle := OS.get_environment("ROLLE"); var pids := []
	if rolle == "":
		pids.append(OS.create_process("python3", ["werkzeuge/treffpunkt_nachbau.py", "127.0.0.1", "8099", "3479"])); OS.set_environment("SPIEL_TREFF", "http://127.0.0.1:8099"); OS.set_environment("SPIEL_STUN", "127.0.0.1:3479"); OS.delay_msec(1200)
		OS.set_environment("CODE_DATEI", OS.get_user_data_dir() + "/code.txt"); DirAccess.remove_absolute(OS.get_environment("CODE_DATEI"))
	if rolle == "gast": await _gast()
	else:
		var t0 := Time.get_ticks_msec(); ok(n.neu(3, {}, true), "Spiel eroeffnet (%d ms)" % (Time.get_ticks_msec() - t0)); ok(n.code_raum.length() == 8, "Code ist sofort da: " + n.code_raum); print("        von aussen: ", n._aussen)
		ok(await bis(func() -> bool: return n.runde != null and n._treff.bereit()), "Treffpunkt erreicht"); var sp: Node = current_scene.get_node("Spieler")
		await bis(func() -> bool: return sp.hud._codezeile.text.contains(n.code_raum.left(4)), 3); ok(sp.hud._codezeile.text.contains(n.code_raum.left(4)), "Code steht im Bild")
		sp.hud._pausiere(true); var da := false
		for l: Label in sp.hud._koop.find_children("*", "Label", true, false): da = da or l.text.contains(n.code_raum.left(4))
		ok(da, "Code steht im Pausenmenue"); sp.hud._pausiere(false)
		await create_timer(float(OS.get_environment("PAUSE")) if OS.has_environment("PAUSE") else 0.0).timeout
		var f := FileAccess.open(OS.get_environment("CODE_DATEI"), FileAccess.WRITE); f.store_string(n.code_raum); f.close()
		if rolle == "": OS.set_environment("ROLLE", "gast"); pids.append(OS.create_process(OS.get_executable_path(), ["--headless", "--path", ".", "-s", "werkzeuge/test_treffpunkt.gd"]))
		ok(await bis(func() -> bool: return n.dabei.size() == 1, 75), "Mitspieler ist dabei: %s" % str(n.namen.values())); await create_timer(2.0).timeout; ok(n.dabei.size() == 1, "und bleibt dabei"); print("Ergebnis: %d Fehler" % fehler)
	n.verlassen()
	for p: int in pids: if OS.is_process_running(p): OS.kill(p)
	quit(1 if fehler else 0)
func _gast() -> void:
	ok(await bis(func() -> bool: return FileAccess.file_exists(OS.get_environment("CODE_DATEI")), 90), "  Gast: Code bekommen"); await create_timer(0.3).timeout; var c := FileAccess.get_file_as_string(OS.get_environment("CODE_DATEI"))
	if OS.has_environment("FALSCH"): n.beitreten("ABCDEFGH"); await bis(func() -> bool: return n._treff == null, 40)
	n.beitreten(c.left(4).to_lower() + " " + c.substr(4)); ok(await bis(func() -> bool: return n.runde != null and n.namen.size() == 2, 70), "  Gast: verbunden"); await create_timer(5.0).timeout
