extends "res://werkzeuge/test_etappe4.gd"
# Version 10: Kacheln, Schnellplaetze, Kleidung, Aufgaben, Feuer und Waerme, fallende Gegenstaende, Rolltor
func rad(k: MouseButton) -> void: maus(k, true); await physics_frame; await process_frame; maus(k, false); await physics_frame; await process_frame
func _initialize() -> void:
	await process_frame
	OS.set_environment("SPIEL_TEST", "1"); n = root.get_node("Netz"); root.get_node("Einstellungen").vollbild = false; var db := root.get_node("Beute"); var S: GDScript = load("res://skripte/spieler.gd"); var B: GDScript = load("res://skripte/bauwerk.gd")
	var sp = await neu(5); var r := current_scene; var w = sp.welt; ruhe(); await warte(0.3)
	ok(r.has_node("Terminalspuren") and r.get_node("Terminalspuren").atem.one_shot, "Atem und Terminaldetails bereit")
	var opt = root.get_node("Einstellungen")
	var innen48 = r.get_node("Ankunft/Innenraum")
	var bank48 = r.get_node("Gates/Sitzreihe")
	var schatten48 := false
	var polster48 := false
	for teil48 in bank48.get_children():
		if not teil48 is MeshInstance3D: continue
		var material48 = teil48.get_active_material(0)
		if teil48.mesh is PlaneMesh:
			schatten48 = material48 is ShaderMaterial and material48.shader == preload("res://materialien/standschatten.gdshader")
		if teil48.mesh is ArrayMesh:
			polster48 = material48 is ShaderMaterial and material48.shader == preload("res://materialien/sitzstoff.gdshader")
	ok(polster48 and schatten48, "Sitzbezug und Bodenschatten bleiben getrennt")
	var strom48 = w.strom
	for an48 in [false,true]:
		w.strom = an48
		w.licht()
		ok(innen48.tafeln.size() == 16 and innen48.tafeln.all(func(l): return l.visible == an48), "Schalter und Gates folgen Stromversorgung %s" % an48)
		ok(innen48.pendel.size() == 10 and innen48.pendel.all(func(m): return m.visible == an48), "Leuchten in Bistro und Lounge folgen Stromversorgung %s" % an48)
	w.strom = strom48
	w.licht()
	var h46 = load("res://skripte/haende.gd").new()
	sp.kamera.add_child(h46)
	var knochen46 = func(b): return h46._sk.get_bone_global_pose(h46._k[b]).origin
	for a46 in [&"suppe", &"verband", &"wasser"]:
		h46.ding(a46)
		h46._hoch = 1.0
		h46._zeichne()
		var m46 = h46._ding.position + h46._ding.basis.orthonormalized() * h46._ding_mitte
		var v46 = h46._ding.basis.orthonormalized() * h46._ausrichtung.inverse().z
		var daumen46 = (knochen46.call("finger13.R") - m46).dot(v46)
		var finger46 = (knochen46.call("finger33.R") - m46).dot(v46)
		ok(daumen46 < -0.015 and finger46 > 0.015, "%s zwischen Daumen und Mittelfinger" % a46)
	h46.ding(&"lampe")
	h46._hoch = 1.0
	h46._zeichne()
	ok(-h46._ding.basis.z.normalized().z > 0.95, "Linse zeigt nach vorn")
	h46.ding(&"batterie")
	h46._hoch = 1.0
	h46._zeichne()
	var last46 = h46._ding.position + h46._ding.basis.orthonormalized() * h46._ding_mitte
	ok(knochen46.call("hand.R").x < last46.x - 0.10 and knochen46.call("hand.L").x > last46.x + 0.10, "Beide Hände an der Flugzeugbatterie")
	h46.anteil = 0.45
	h46._zeichne()
	ok(h46._frei() == 0.0 and h46._ding.position.y < last46.y - 0.32, "Batterie vor dem Loslassen absenken")
	h46.anteil = 0.0
	for flasche47 in [&"wasser", &"whisky"]:
		h46.ding(flasche47)
		h46._hoch = 1.0
		h46.aktion = 0.72
		h46._zeichne()
		ok(h46._deckel.visible and h46._deckel.position.y > 0.01 and h46._verschluss.get_surface_override_material(1) == h46._unsichtbar, "%s aufschrauben" % flasche47)
		h46.aktion = 0.26
		h46._zeichne()
		ok(not h46._deckel.visible and h46._ding.basis.y.z < -0.7, "%s zum Mund kippen" % flasche47)
		h46.aktion = 0.0
		h46._zeichne()
		ok(h46._verschluss.get_surface_override_material(1) == null, "Nächste Flasche wieder verschlossen")
	w._himmel(true,1.0,false,1.35)
	ok(w._umgebung.sky.sky_material.get_shader_parameter("sturm") == 1.0, "Sturm dämpft den Horizont")
	w.licht()
	h46.ding(&"")
	for art46 in [&"jagdgewehr",&"schrotflinte",&"pistole",&"sturmgewehr",&"mp",&"armbrust"]:
		h46.waffe(art46)
		h46._hoch = 1.0
		for bewegung46 in [0,1,2,3]:
			h46._renn = 1.0 if bewegung46 == 1 else 0.0
			h46._ziel = 0.85 if bewegung46 == 2 else 0.0
			h46.laden = 0.4 if bewegung46 == 3 else -1.0
			h46._zeichne()
			var rechts46 = h46._wt.affine_inverse() * knochen46.call("hand.R")
			ok(rechts46.distance_to(h46.GRIFFE[art46] - Vector3(0.028,0,0.085)) < 0.003, "%s Griff bleibt am Gelenk, Lage %d" % [art46,bewegung46])
			if bewegung46 == 0 and art46 != &"pistole":
				var links46 = h46._wt.affine_inverse() * knochen46.call("finger31.L")
				ok(absf(links46.x) < 0.045 and links46.z > 0.11, "%s liegt in der Stützhand" % art46)
	h46.waffe(&"jagdgewehr")
	h46.laden = -1.0
	h46._hoch = 1.0
	h46._zeichne()
	var hand47 = h46._g["hand.L"]
	h46.anteil = 0.01
	h46._zeichne()
	ok(hand47.basis.x.distance_to(h46._g["hand.L"].basis.x) < 0.01 and hand47.origin.distance_to(h46._g["hand.L"].origin) < 0.002, "Stützhand verlässt den Schaft ohne Sprung")
	h46.queue_free()
	ok(r.has_node("Ankunft/Fjord") and r.get_node("Ankunft").panorama.shader != null, "Wandbild an der Gepäckausgabe")
	var stimme45 = r.get_node("Verbindung")
	ok(stimme45.SPRUECHE.size() == 11 and stimme45.SPRUECHE.all(func(clip): return clip.get_length() > 2.5), "Alle elf deutschen Funksprüche geladen")
	stimme45.test = false
	stimme45.funk(2)
	ok(stimme45.untertitel.text.contains("Blizzard") and stimme45.stimme.stream == stimme45.SPRUECHE[2], "Text und Aufnahme stimmen überein")
	stimme45.stimme.stop()
	stimme45.test = true
	stimme45.rest = 0
	var v45 = r.get_node("Verbindung")
	var alt45 = v45.merken()
	v45.erinnern({"team":{"Mia":[3,2,1,0],"Finn":[1,1,1,1]}})
	ok(v45.summe() == [4,3,2,1] and v45.signalton.stream.get_length() > 19, "Teamrückblick und Musik")
	v45.erinnern(alt45)
	for t44 in range(1, 31):
		ok(w.abschnitt(t44, 30) == (6 if t44 == 30 else floori((t44-1)/5.0)), "Sturmphase an Tag %d" % t44)
	ok(w.wechsel() > w.stunde and w.wechsel() <= w.stunde + 6, "Wettervorlauf")
	var pakt43 = r.get_node("Abkommen")
	pakt43.helfen(&"arbeiter", true)
	var vertrag43 = pakt43.merken()
	pakt43.bruch(&"arbeiter")
	ok(not r.friede(&"arbeiter"), "Angriff beendet den Pakt")
	pakt43.erinnern(vertrag43)
	ok(r.friede(&"arbeiter") and pakt43.ruf[&"arbeiter"] > 0, "Ruf und Schutz bleiben")
	pakt43.erinnern({})
	sp.liegt = true
	sp.netz_ziehen(sp.global_position, true)
	ok(sp.lage()[3] & 4096 != 0, "Bergung wird übertragen")
	sp.liegt = false
	sp.gezogen = 0
	var vorher42 = sp.inventar.inhalt.size()
	r.host_wurf(n.id(), -1, &"suppe")
	ok(sp.inventar.inhalt.size() == vorher42 + 1, "Wurf bei Abbruch zurück")
	sp.inventar.weg(&"suppe")
	var wetter41 = r.get_node("Sturmspuren")
	ok(wetter41.fenster != null and not wetter41.lampen.is_empty(), "Gatefenster und Stromkreise")
	wetter41.erinnern({"stufe":2,"spuren":[[Vector3.ZERO,Vector3.UP]]})
	ok(wetter41.kaelte(wetter41.ort-Vector3.UP*3)>0 and r._spuren.size()==1, "Geladener Schaden und kalte Zugluft")
	wetter41.erinnern({})
	ok(r.has_node("Evakuierung/Linie7") and r.has_node("Evakuierung/Vorratfracht"), "Linie 7 und durchsuchbares Wrack")
	var sturz39 = load("res://skripte/gestalt.gd").new()
	r.add_child(sturz39)
	sturz39.impuls(Vector3.RIGHT, true)
	ok(sturz39._seite_hieb > 0, "Richtung des Treffers")
	sturz39.tot = true
	sturz39.sturztempo = 1.0
	for schritt39 in 70: sturz39._process(0.016)
	ok(sturz39._fall == 1 and sturz39.sturztempo == 0 and sturz39._wunde.visible, "Sturz endet am Boden")
	sturz39.queue_free()
	var figur38 = load("res://skripte/gestalt.gd").new()
	figur38.modell = "mensch_spieler"
	r.add_child(figur38)
	ok(figur38.augen.size() == 2 and not figur38.gepaeckstellen.is_empty() and not figur38.haelt_gepaeck, "Gesicht und integrierter Rucksack")
	figur38.gepaeck(true)
	figur38.schlaeft = true
	figur38._blinzeln(1)
	ok(figur38.lid == 1 and figur38.haelt_gepaeck, "Augen im Schlaf geschlossen")
	figur38.queue_free()
	var zug37 = r.get_node("Zugluft")
	ok(zug37.scheiben.size() >= 8 and zug37.defekt != null, "Scheiben und defekte Leuchte an den Gates")
	w.dicht = true
	zug37._klima()
	ok(zug37.wind == 0, "Kein Papierflug bei vernagelter Scheibe")
	w.dicht = false
	var decke36 = load("res://materialien/decke.gdshader")
	ok(decke36.code.contains("textureGrad") and load("res://materialien/boden.gdshader").code.contains("kontakt"), "Texturfilter und Kontaktschatten")
	var pack34 = sp.hud._rucksack
	pack34._hinweise()
	ok(pack34._blatt.get_child(0).text == "VORRÄTE" and pack34._blatt.get_child(1).text.contains("frei"), "Vorräte und verfügbare Traglast")
	ok(opt.taste("pruefen") != "", "Waffenprüfung frei belegbar")
	var e33 = r.get_node("Elin")
	var stand33 = e33.merken()
	e33.morgens(e33.termin(3))
	ok(e33.visible and e33.person.liegt, "Elin liegt am Gate")
	var alt33 = sp.global_position
	var dinge33 = sp.inventar.inhalt.duplicate()
	sp.global_position = e33.global_position
	sp.inventar.hinzu(&"verband")
	e33.benutzen(sp)
	ok(e33.stand == e33.VERSORGT and not e33.visible, "Elin mit Verband versorgt")
	e33.aendern(sp)
	ok(e33.stand == e33.VERSORGT, "Kein zweiter Zugriff auf Tasche")
	e33.erinnern({"stand":e33.VERLETZT})
	e33.aendern(sp)
	ok(e33.stand == e33.BESTOHLEN and sp.inventar.hat(&"riegel"), "Alternative gibt Tasche einmalig")
	e33.erinnern({"stand":e33.WARTET, "dank":true})
	sp.inventar.hinzu(&"suppe")
	e33.benutzen(sp)
	ok(e33.stand == e33.BEREIT, "Nachtschicht erhält Suppe")
	sp.global_position = alt33
	sp.inventar.inhalt.assign(dinge33)
	sp.inventar.geaendert.emit()
	e33.morgens(e33.termin(18))
	var schutz33 = e33.merken()
	e33.erinnern(schutz33)
	ok(e33.abfangen(4) == 2 and e33.abfangen(4) == 4, "Wache hilft genau einmal nach Laden")
	e33.morgens(e33.termin(25))
	ok(e33.nachwort().contains("Gepäckbus"), "Nachwort zur Rettung")
	e33.erinnern(stand33)
	var g33 = load("res://skripte/geschichte.gd")
	for ort33 in g33.BEILAGEN: ok(g33.lesetext(ort33).contains(g33.BEILAGEN[ort33][0]), "Beilage " + ort33)
	var ki32 = load("res://skripte/gegner.gd")
	ok(ki32.in_linie(Vector3.ZERO, Vector3(8,0,0), Vector3(4,0,0.2)) and not ki32.in_linie(Vector3.ZERO, Vector3(8,0,0), Vector3(9,0,0)), "Kamerad zwischen Lauf und Ziel")
	ok(r.einlass(sp.global_position, [sp]) < 0, "Kein Überfall direkt am Spieler")
	ok(r.get_node("Terminalspuren").felder.size() == 26, "13 Bereichsschilder in beide Richtungen lesbar")
	var w30 = load("res://skripte/waffen.gd")
	ok(w30.ladefaktor(&"mp", 2) < w30.ladefaktor(&"mp", 0) and w30.ladefaktor(&"schrotflinte", 1) == 1, "Taktisches Nachladen nur bei Wechselmagazinen")
	ok(w30.impuls(&"mp", 0) != w30.impuls(&"mp", 3) and InputMap.has_action("pruefen"), "Feuerstoß und Waffenprüfung")
	sp.haende.anfassen(true)
	sp.haende._process(0.16)
	ok(sp.haende.anteil > 0.5 and sp.haende.visible, "Linke Hand drückt Klinke")
	sp.haende._process(0.65)
	ok(sp.haende.anteil == 0, "Hand wieder frei")
	sp.zustand.an.append(&"rucksack")
	ok((sp.lage()[3] & 2048) != 0, "Rucksack sichtbar für Mitspieler")
	sp.zustand.an.erase(&"rucksack")
	w._boe = 0
	w._luft(0.1, w.LOCH)
	ok(w._zug != null and w._zug.stream.get_length() > 4, "Wind an kaputter Scheibe")
	w.dicht = true
	w._luft(1, w.LOCH)
	ok(not w._zug.playing, "Bretter stoppen Zugluft")
	w.dicht = false
	ok(r.get_node("Ankunft").status.size() == 2 and not r.get_node("Schilder/SchildKasten").visible, "Gepäckanzeige ersetzt altes Schild")
	var anzeige26 = r.get_node("Bildzeit")
	ok(not anzeige26.is_processing(), "Messung ohne F8 inaktiv")
	anzeige26._process(0.016)
	ok(anzeige26.anzeige.text.contains("FPS"), "Bildzeiten messbar")
	var dach26 = r.get_node("Gates/Dach")
	ok(dach26.mesh.size.y > 0.20, "Dachkanten getrennt")
	sp.zustand.lampe = 22
	sp.zustand.nutze(&"powerbank", false)
	ok(is_equal_approx(sp.zustand.lampe, 77.0), "Powerbank liefert Restladung")
	sp.zustand.lampe = 100
	var tageplan = []
	for tag_nr in [1, 6, 11, 16, 21, 26, 29, 30]: tageplan.append(w.abschnitt(tag_nr, 30))
	ok(tageplan == [0, 1, 2, 3, 4, 5, 5, 6] and w.abschnitt(5, 5) == 6, "Sieben Phasen und kurze Runden")
	ok(r.zeitplan().has("besuch") and r.zeitplan().has("abwurf"), "Überfall und Abwurf im Zeitplan")
	ok(w.ort(Vector3(4, -3.35, -31))[0] == "Tiefgarage P2" and w.ort(Vector3(4, -3.35, -17))[0] == "Wartungstunnel", "Neue Kellerbereiche")
	ok(r.get_node("Nebenbereiche/apotheke").inhalt.has(&"antibiotika") and r.get_node("Nebenbereiche/tresor").schloss == &"karte", "Spezialbeute und Zugangskarte")
	sp.leiden = {"Blutung": 0.5, "Verstauchung": 1.0}
	sp.verlauf(0.6)
	ok(sp.leiden.has("Infektion") and not sp.leiden.has("Blutung"), "Unbehandelte Blutung infiziert sich")
	sp.behandeln(&"antibiotika")
	sp.behandeln(&"verband")
	ok(sp.leiden.is_empty(), "Gezielte Behandlung")
	sp.zustand.gesundheit = 100
	var basis = B.neu(&"werkbank")
	r.add_child(basis)
	basis.erinnern({"stufe": true})
	ok(basis.ausbau and basis.merken().stufe and basis.polster != null, "Ausbau ist sichtbar und gespeichert")
	basis.free()
	var kasten = B.neu(&"lagerkiste")
	r.add_child(kasten)
	var stand_k = kasten.merken()
	stand_k["fach"] = 3
	kasten.erinnern(stand_k)
	ok(kasten.titel == "Munition" and kasten.merken().fach == 3, "Beschriftung bleibt erhalten")
	kasten.free()
	var wetterstand = w.merken()
	var wetterfolge = []
	for slot in 30: wetterfolge.append(w.lage_bei(31 + slot * 6))
	w.front += 1
	w.erinnern(wetterstand)
	ok(w.front == wetterstand.front and w.bericht().contains("Uhr") and w.lage_bei(31) == wetterfolge[0], "Wettervorhersage bleibt beim Laden erhalten")
	var gast = load("res://skripte/gegner.gd").new()
	gast.name = "Nachtwache"
	gast.einrichten(&"arbeiter", {"posten": [Vector3.ZERO]})
	r.add_child(gast)
	gast.set_physics_process(false)
	gast.dienst(posmod(hash(str(gast.name)), 3) * 2.0 + 0.1)
	ok(gast.ruht and not gast.frei_fuer_zug(), "Nachtwache ruht nur in ihrer Schicht")
	gast.verrat = true
	gast.aufgegeben = true
	var erinnerung = gast.merken()
	gast.verrat = false
	gast.erinnern(erinnerung)
	ok(gast.verrat and gast.aufgegeben and not gast.frei_fuer_zug(), "Erinnerung und Aufgabe bleiben erhalten")
	gast.free()
	ok(sp.beine.modell == "mensch_spieler" and not sp.beine.visible, "Eigene Beine nur beim Hinuntersehen")
	sp.haende.ding(&"wasser")
	sp.haende.aktion = 1.0
	sp.haende._process(0.4)
	ok(sp.haende.aktion > 0 and sp.haende._ding != null, "Trinkbewegung hält die Flasche")
	sp.haende.ding(&"")
	var alt_bild: bool = opt.ruhiges_bild
	opt.ruhiges_bild = true
	opt.anwenden()
	ok(not root.use_occlusion_culling and not w._umgebung.ssr_enabled and not w._umgebung.ssil_enabled, "Ruhiges Bild aktiv")
	var boden = r.get_node("Gebaeude/Boden")
	var grenze: float = boden.mesh.center_offset.z + boden.mesh.size.y / 2
	ok(is_equal_approx(grenze, 9.15), "Boden endet an der Abflughalle ohne Überlappung")
	opt.ruhiges_bild = false
	opt.anwenden()
	ok(root.use_occlusion_culling, "Grafikmodus umschaltbar")
	opt.ruhiges_bild = alt_bild
	opt.anwenden()
	# Landung, Spuren, Beutezug. Alle Orte liegen auf der echten Flughafenkarte.
	var ton: GDScript = load("res://skripte/ton.gd")
	var feld := Vector3(0, 0, -52)
	ok(ton.schritt(feld).begins_with("schnee") and ton.schritt(Vector3.ZERO).begins_with("schritt"), "Schritte wechseln draussen")
	var spuren = get_first_node_in_group("fussspuren")
	var vorher: int = spuren._naechste
	sp.global_position = feld
	spuren._pruefe(sp, w)
	sp.global_position.x += 0.8
	spuren._pruefe(sp, w)
	ok(spuren._naechste == (vorher + 1) % spuren.ZAHL, "Abdruck auf dem Vorfeld")
	sp.global_position = Vector3(0, 0.03, 2)
	await warte(0.3)
	sp._sprungwunsch = 0.12
	await physics_frame
	await physics_frame
	ok(sp.velocity.y > 0 and sp._bodenkontakt == 0, "Gepufferter Sprung, kein zweiter Absprung in der Luft")
	await warte(1.1)
	ok(sp.is_on_floor(), "Wieder gelandet")
	ruhe()
	for k in get_nodes_in_group("lager"): k.inhalt.assign([&"batterie", &"suppe"])
	w.stunde = 34.0
	r._beutezug()
	var dieb = r._traeger
	ok(is_instance_valid(dieb), "Vorhandene Wache zieht los")
	if is_instance_valid(dieb):
		var quelle = r._quelle
		var heim = r._heimat
		ok(quelle != heim and dieb.gruppe == heim.lager and dieb.gruppe != &"security", "An Tag zwei bleibt die Security am Posten")
		ok(weg(heim.global_position, quelle.global_position) < 2.2, "Weg zur Beute vorhanden")
		for wach in get_nodes_in_group("gegner"):
			if wach.gruppe == quelle.lager: wach.global_position = Vector3.ZERO
		dieb.global_position = quelle.global_position
		r._beutezug()
		ok(quelle.inhalt == [&"batterie"] and dieb.mehr.has(&"suppe"), "Nur Vorrat gestohlen, Flugzeugteil bleibt")
		var stand: Dictionary = dieb.merken()
		dieb.mehr.clear()
		dieb.erinnern(stand)
		ok(dieb.mehr.has(&"suppe"), "Getragene Beute bleibt beim Laden")
		dieb.global_position = heim.global_position
		r._beutezug()
		r._beutezug()
		ok(heim.inhalt.count(&"suppe") == 2 and not dieb.mehr.has(&"suppe") and r._traeger == null, "Genau einmal abgelegt, kein zweiter Zug am selben Tag")
	# Einen Überfall auf freier Fläche mit echter Nahkampf- und Schussanimation nachstellen.
	var innen: StringName = ton.raumklang(Vector3.ZERO)
	var wand: StringName = ton.raumklang(feld, true)
	ok(innen == &"Halle" and ton.raumklang(feld) == &"Master" and wand == &"Hinter Wand", "Hall in der Halle, freies Vorfeld und Wandfilter")
	ok(AudioServer.get_bus_effect(AudioServer.get_bus_index(innen), 0) is AudioEffectReverb and AudioServer.get_bus_effect(AudioServer.get_bus_index(wand), 0) is AudioEffectLowPassFilter, "Audioeffekte aktiv")
	var ort1 := feld + Vector3(0, 0.02, 0)
	var ort2 := ort1 + Vector3(0, 0, -1.2)
	var angreifer = gegner(&"arbeiter", ort1, {"waffe": &"messer", "posten": [ort1, ort2]})
	var schutz = gegner(&"security", ort2, {"waffe": &"pistole", "posten": [ort2, ort1]})
	var zaehler: int = sp.zaehler.besiegt
	var kiste = get_nodes_in_group("lager").filter(func(x): return x.lager == &"security")[0]
	var alt: Vector3 = kiste.global_position
	kiste.global_position = ort2 + Vector3.RIGHT * 3
	r._quelle = kiste
	r._heimat = get_nodes_in_group("lager").filter(func(x): return x.lager == &"arbeiter")[0]
	r._traeger = angreifer
	r._duell_vorbei = false
	angreifer.zum_lager(kiste.global_position, w.stunde + 4)
	r._beutezug()
	ok(r._wache == schutz and angreifer.rivale == schutz and schutz.rivale == angreifer, "Wache stellt den Dieb")
	schutz.rotation.y = PI
	schutz._pause = 0
	var leben: float = angreifer.leben
	schutz._duell(0.1)
	ok(angreifer.leben < leben, "Schuss auf den Rivalen")
	angreifer._pause = 0
	angreifer._duell(0.1)
	var vor: float = schutz.leben
	schutz.global_position.z -= 3
	angreifer._duell(0.5)
	ok(schutz.leben == vor, "Ausgewichener Schlag trifft nicht")
	schutz.global_position = ort2
	schutz.leben = 1
	schutz._zeigen(0.2)
	ok(schutz.zeichen() & 256 != 0, "Verletzung im Netzsignal")
	angreifer._pause = 0
	angreifer._duell(0.1)
	angreifer._duell(0.5)
	r._beutezug()
	ok(schutz.is_queued_for_deletion() and angreifer.rivale == null and sp.zaehler.besiegt == zaehler, "Wache besiegt, keine Gutschrift für Spieler")
	r._zug_ende()
	kiste.global_position = alt
	w.stunde = 8.0
	sp.global_position = Vector3(0, 0.03, 2)
	for g in get_nodes_in_group("gegner"): n.entferne(g)
	var hud = sp.hud; var f = hud._rucksack; sp.zustand.an.clear(); sp.inventar.leeren(); for a in sp.patronen: sp.patronen[a] = 0
	sp._raster_pruefen(); for i in 10: sp.leiste[i] = &""
	# Kacheln
	gib(sp, [&"holz", &"holz", &"suppe", &"messer", &"pistole", &"munition"]); await tippe(KEY_TAB); ok(f.visible and f._links.get_child_count() == 36, "Rucksack: 36 Kacheln"); ok(sp.raster.count(&"holz") == 1 and sp.bestand()[&"holz"] == 2, "Gleiches liegt auf einer Kachel")
	sp.raster_lege(&"holz", 24); f.fuelle(); ok(sp.raster[24] == &"holz" and f._links.get_child(24).art == &"holz", "Frei verschiebbar"); sp.raster_lege(&"messer", 24); ok(sp.raster[24] == &"messer" and &"holz" in sp.raster, "Belegte Kacheln tauschen"); f.sortiere_rucksack(); ok(sp.raster[0] != &"" and sp.raster[4] != &"" and sp.raster[6] == &"", "Sortieren rueckt zusammen")
	# Schnellplaetze: frei belegen, nur in die Hand nehmen, dann entscheiden
	sp.leiste_lege(6, &"suppe"); sp.leiste_lege(0, &"pistole"); ok(sp.leiste[6] == &"suppe" and sp.leiste.count(&"suppe") == 1, "Suppe auf Platz 7 gelegt"); f._hier = f._links.get_child(sp.raster.find(&"messer")); await tippe(KEY_9); ok(sp.leiste[8] == &"messer", "Zahlentaste ueber einer Kachel belegt den Platz"); await tippe(KEY_TAB); ok(not f.visible, "Rucksack zu")
	sp.zustand.satt = 40; await tippe(KEY_7); ok(sp.in_hand == &"suppe" and sp.zustand.satt < 41 and sp.inventar.hat(&"suppe") and sp.waffe == &"", "Taste 7: Suppe in der Hand, nicht gegessen"); await warte(0.5); await bild("h_suppe"); await linksklick(); ok(sp.zustand.satt > 60 and not sp.inventar.hat(&"suppe"), "Linksklick isst")
	await rad(MOUSE_BUTTON_WHEEL_DOWN); var p1: int = sp.platz; await rad(MOUSE_BUTTON_WHEEL_DOWN); ok(p1 == 8 and sp.waffe == &"pistole" and sp.platz == 0, "Mausrad blaettert durch belegte Plaetze (%d, %d)" % [p1, sp.platz]); await rad(MOUSE_BUTTON_WHEEL_UP); ok(sp.waffe == &"messer", "Und zurueck")
	await tippe(KEY_G); await warte(0.8); ok(not sp.inventar.hat(&"messer") and r.get_node("Dynamik").get_children().any(func(x: Node) -> bool: return x.get("art") == &"messer"), "G legt es fuer den Mitspieler auf den Boden"); await tippe(KEY_1); ok(sp.waffe == &"pistole", "Taste 1"); await tippe(KEY_1); ok(sp.waffe == &"", "Noch einmal: Haende frei")
	sp.nimm_waffe(&"pistole")
	sp.magazin[&"pistole"] = 0
	sp.patronen[&"munition"] = 7
	await warte(0.15)
	ok(hud._munitionstext.text.contains("Nachladen"), "Leeres Magazin erklärt Nachladen")
	sp.nachladen()
	await warte(0.3)
	ok(hud._ladebalken.visible and hud._ladebalken.value > 0, "Ladebalken folgt dem Nachladen")
	await warte(2.2)
	ok(not hud._ladebalken.visible and sp.magazin[&"pistole"] == 7, "Nachladen endet mit der richtigen Schusszahl")
	sp.nimm_waffe(&"")
	# Kleidung
	gib(sp, [&"jacke"]); ok(&"jacke" in sp.zustand.an and not sp.inventar.hat(&"jacke"), "Kleidung zieht sich an, wenn die Stelle frei ist"); gib(sp, [&"parka"]); ok(sp.inventar.hat(&"parka") and not &"parka" in sp.zustand.an, "Sonst kommt sie in den Rucksack"); hud.oeffne_rucksack(); f._zeige(&"parka"); ok(f.urteil(&"parka") == 1, "Vergleich: Parka ist waermer"); await bild("vergleich"); sp.nutze(&"parka"); ok(&"parka" in sp.zustand.an and sp.inventar.hat(&"jacke") and not &"jacke" in sp.zustand.an, "Anziehen tauscht"); f.fuelle(); ok(f.urteil(&"jacke") == -1, "Vergleich: Jacke ist jetzt schlechter"); hud.schliesse()
	# Kiste
	await schau(sp, Vector3(-6, 0.02, 19), Vector3(-6, 0, 22)); var k: Node = n.erzeuge("bau", &"lagerkiste", Vector3(-6, 0, 21.4), 0.0); k.inhalt.assign([&"holz", &"suppe", &"holz", &"metall"]); hud.oeffne_rucksack(k); await warte(0.1); ok(f._rechts.get_child_count() >= 25, "Kiste: Kacheln"); f.sortiere_kiste(); await warte(0.1); ok(k.raster.slice(0, 3).all(func(a: StringName) -> bool: return a != &"") and k.raster.count(&"holz") == 1, "Kiste sortiert sich")
	var von: Dictionary = {"von": &"kiste", "art": &"metall", "n": 1, "i": 0}; f.lege(von, f._links.get_child(17)); await warte(0.1); ok(sp.raster[17] == &"metall" and not &"metall" in k.inhalt, "Aus der Kiste auf eine bestimmte Kachel gezogen (%d)" % sp.raster.find(&"metall")); f.lege({"von": &"rucksack", "art": &"metall", "n": 1, "i": 17}, f._rechts.get_child(12)); await warte(0.1); ok(k.raster[12] == &"metall" and &"metall" in k.inhalt, "Und zurueck in die Kiste"); f.zu_boden(&"holz", 1); ok(sp.inventar.anzahl(&"holz") == 1, "Ein Stueck auf den Boden"); await bild("kiste"); hud.schliesse()
	hud.oeffne_rucksack(k)
	for art: StringName in sp.patronen:
		var pack: int = db.daten(art).patronen
		sp.patronen[art] = pack + 1
		var zug := {"von": &"rucksack", "art": art, "n": pack + 1, "i": 0}
		ok(f.darf(zug, f._rechts.get_child(3)), "Ziehen in Kiste: %s" % art)
		f.lege(zug, f._rechts.get_child(3))
		var speicher: Dictionary = k.merken().duplicate(true)
		k.angebrochen.clear()
		k.erinnern(speicher)
		ok(k.schusszahl(art) == pack + 1 and sp.patronen[art] == 0, "Restmenge gespeichert: %s" % art)
		f.rein(art, 1)
		ok(k.schusszahl(art) == pack and sp.patronen[art] == 1, "Einzeln entnommen: %s" % art)
		sp.einlagern_in(k)
		ok(k.schusszahl(art) == pack + 1 and sp.patronen[art] == 0, "Gleiches ablegen: %s" % art)
	f.nimm_alles()
	for art: StringName in sp.patronen:
		ok(k.schusszahl(art) == 0 and sp.patronen[art] == db.daten(art).patronen + 1, "Alle zurück: %s" % art)
	k.erinnern({"i":[&"patronen_jagd"],"o":true})
	ok(k.schusszahl(&"patronen_jagd") == 5, "Alte Kiste mit voller Packung")
	gib(sp, [&"lampe", &"batterien"])
	sp.zustand.lampe = 16
	await warte(0.2)
	ok(hud._akku.visible and hud._akku.text.contains("16 %"), "Ladung sichtbar")
	sp.nutze(&"batterien")
	await warte(0.2)
	ok(hud._akku.text.contains("100 %"), "Batteriewechsel sichtbar")
	# Die eigene Position bleibt im Kartenfeld zentriert, der Fußstreifen bleibt frei.
	var mini = hud._mini
	ok(mini.auf(sp.global_position.x, sp.global_position.z).is_equal_approx(mini._mitte()), "Minikarte zentriert")
	for richtung in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var rand: Array = mini._rand(mini._mitte() + richtung * 1000)
		ok(rand[1] and Rect2(0, 0, mini.size.x, mini.size.y - 36).has_point(rand[0]), "Fernziel bleibt im Kartenfeld")
	hud._pruefe_ziele()
	ok(hud._ziele.filter(func(q: Array) -> bool: return q[0].visible).size() <= 1, "Ein aktives Ziel, Rest im Tagebuch")
	hud._lies_auftraege()
	ok(hud._blatt.visible, "Vollständige Liste erreichbar")
	hud.schliesse()
	for art in [&"suppe", &"lampe", &"verband", &"wasser"]:
		sp.haende.ding(art)
		await warte(0.1)
		var griff = sp.haende
		var mitte: Vector3 = griff._ding.position + griff._ding.basis.orthonormalized() * griff._ding_mitte
		var knoechel: Vector3 = griff._sk.get_bone_global_pose(griff._k["finger31.R"]).origin
		ok(mitte.distance_to(knoechel) < 0.105, "%s liegt am Griff" % art)
	sp.haende.ding(&"")
	hud.oeffne_bau()
	hud._baufenster._merke(&"schlafplatz")
	hud.schliesse()
	sp.inventar.inhalt.erase(&"stoff")
	k.inhalt.assign([&"stoff"])
	hud._pruefe_ziele()
	ok(hud._material.visible and hud._material.text.contains("Schlafplatz"), "Materialliste im HUD")
	ok(sp.bauen.vorhanden(&"stoff") == sp.inventar.anzahl(&"stoff") + 1, "Lagerkiste zählt mit")
	sp.bauen.vormerken(&"verband")
	k.inhalt.clear()
	var stand15: Dictionary = sp.merken().duplicate(true)
	sp.bauen.vormerken(&"")
	sp.erinnern(stand15)
	ok(sp.bauen.vorgemerkt == &"verband", "Vormerkung bleibt beim Laden erhalten")
	var koffer15: Node = get_nodes_in_group("behaelter").filter(func(x: Node) -> bool: return x.get_script() == load("res://skripte/koffer.gd"))[0]
	koffer15.inhalt.assign([&"suppe", &"stoff", &"stoff", &"stoff", &"whisky"])
	hud.oeffne_rucksack(koffer15)
	ok(f._rechts.get_children().any(func(x: Node) -> bool: return x.art == &"stoff" and x.gesucht), "Lupe auf fehlendem Stoff")
	sp.inventar.max_kg = sp.inventar.gewicht() + 0.75 + db.daten(&"whisky").kg
	f.nimm_alles()
	ok(koffer15.inhalt == [&"suppe"] and sp.bauen.fehlend().is_empty(), "R nimmt zuerst die fehlende Menge und lässt Übergewicht liegen")
	hud.schliesse()
	sp._traglast()
	sp.bauen.herstellen(&"verband")
	ok(sp.bauen.vorgemerkt == &"" and sp.inventar.hat(&"verband"), "Herstellen schließt die Materialsuche ab")
	stand15.erase("bauziel")
	sp.erinnern(stand15)
	ok(sp.bauen.vorgemerkt == &"", "Alter Spielstand ohne Materialliste")
	# Speichern
	var d: Dictionary = sp.merken(); var l: Array = sp.leiste.duplicate(); for i in 10: sp.leiste[i] = &""
	sp.erinnern(d); ok(sp.leiste == l, "Schnellplaetze ueberstehen das Laden")
	# Bauen und Herstellen getrennt
	hud.oeffne_bau(); ok(hud._baufenster._felder.has(&"feuertonne") and not hud._baufenster._felder.has(&"molotow"), "Bauen zeigt nur Bauteile"); ok(hud._baufenster._felder.size() == B.PLAENE.size(), "Alle Bauteile dabei"); await bild("bauen"); await tippe(KEY_N); ok(hud._bau.visible and hud._baufenster._felder.size() == B.REZEPTE.size(), "N wechselt zu Herstellen, alle Rezepte da"); await bild("herstellen"); await tippe(KEY_N); ok(not hud._bau.visible, "N schliesst")
	for x: StringName in B.PLAENE: if not ResourceLoader.exists("res://texturen/symbole/bau_%s.png" % x): ok(false, "Bild fehlt: bau_%s" % x)
	# Feuer: brennt lange, waermt nah dran richtig, Aufgabe bleibt erledigt
	w.stunde = 26.0; await schau(sp, Vector3(3, 0.02, 1), Vector3(3, 0.5, -0.4)); var kalt: float = w.temperatur(sp.global_position); var t: Node = n.erzeuge("bau", &"feuertonne", Vector3(3, 0, -0.4), 0.0); t.vorrat = 8.0; t.an = true; n.stand(t); await warte(0.6); var nah: float = w.temperatur(sp.global_position); ok(nah >= 19.9 and nah > kalt + 10, "Nachts am Feuer %.0f Grad, ohne %.0f" % [nah, kalt])
	sp.zustand.waerme = 50; await warte(2.0); ok(sp.zustand.waerme > 50, "Am Feuer steigt die Waerme (%.1f)" % sp.zustand.waerme)
	hud._zielstufe = 0; hud._pruefe_ziele(); var zi: Array = hud._ziele.filter(func(q: Array) -> bool: return (q[3] as String).contains("euertonne")); ok(zi.size() == 1 and zi[0][2], "Aufgabe Feuertonne erledigt"); t.an = false; t.vorrat = 0.0; n.stand(t); hud._zeige_ziele(0); hud._pruefe_ziele(); zi = hud._ziele.filter(func(q: Array) -> bool: return (q[3] as String).contains("euertonne")); ok(zi[0][2], "Bleibt erledigt, wenn das Feuer ausgeht")
	# Bank zerlegt: was darauf lag, faellt
	w.stunde = 12.0; var bank: Node = r.find_children("Sitzreihe*", "", true, false)[0]; sp._fallen(&"buch", bank.global_transform * Vector3(0.2, 0.75, -0.2), Vector3.ZERO)
	await warte(1.5); var buch: Array = r.get_node("Dynamik").get_children().filter(func(x: Node) -> bool: return x.get("art") == &"buch"); ok(bank != null and buch.size() > 0 and buch[-1].global_position.y > 0.25, "Buch liegt auf der Bank (%.2f)" % (buch[-1].global_position.y if buch.size() else -1.0))
	if bank: var ab: Node = bank if bank.has_method("zerlegen") else bank.find_children("*", "", true, false).filter(func(x: Node) -> bool: return x.has_method("zerlegen"))[0]; n.entferne(ab); await warte(1.5); ok(buch[-1].global_position.y < 0.2, "Bank weg, Buch am Boden (%.2f)" % buch[-1].global_position.y)
	# Karte und Marken
	await tippe(KEY_M); ok(hud._plan.visible, "Karte offen"); n.bitte(w, "marke", [&"treff", Vector3(10, 0, 20)]) if w.marken.has(&"treff") else n.bitte(w, "marke", [hud._planbild.marke, Vector3(10, 0, 20)]); await warte(0.1); ok(w.marken.size() == 1, "Marke gesetzt"); await bild("karte"); await tippe(KEY_M); await bild("anzeige"); var m: StringName = w.marken.keys()[0]; ok(w.merken().has("marken") or str(w.merken()).contains("(10"), "Marke wird gespeichert"); n.bitte(w, "marke", [m, Vector3.INF]); ok(w.marken.is_empty(), "Marke geloescht")
	# Rolltor: Posten erreichbar, erst Warnung, dann Schuesse
	for q: Vector3 in r.HINTEN: ok(weg(Vector3(0, 0, 12), q) < 1.0, "Posten %s erreichbar" % q)
	sp.zustand.gesundheit = 100; await schau(sp, Vector3(-4, 0.02, 14), Vector3(-4, 1.2, 20)); var g: Node = n.erzeuge("gegner", &"security", Vector3(-4, 0.05, 21), 0.0, {"waffe": &"pistole", "revier": true, "posten": r.HINTEN}); g.revier = true; g._warte = 30.0
	ok(await bis(func() -> bool: return g._warnung > 0, 25), "Security warnt zuerst (Zustand %d, Argwohn %.1f, sieht %.1f, laeuft %s)" % [g.zustand, g.argwohn, g._sieht(sp), n.runde.laeuft]); await warte(2.5); ok(sp.zustand.gesundheit > 95, "Waehrend der Warnung faellt kein Schuss (%d)" % sp.zustand.gesundheit); sp.global_position = Vector3(0, 0.05, 2); await warte(2.0); ok(g._warnung <= 0 and g.zustand != 3 and sp.zustand.gesundheit > 95, "Wer umkehrt, wird in Ruhe gelassen (Zustand %d)" % g.zustand)
	await langlauf()
	print("Ergebnis: %d Fehler" % fehler); n.verlassen(); quit(1 if fehler else 0)

# Eine komplette Spieluhr mit echter Weltsimulation, ohne Kampf oder manuelle Eingaben.
func langlauf() -> void:
	var sp = await neu(30)
	var r := current_scene
	var w = sp.welt
	ruhe()
	var regel = load("res://skripte/ansturm.gd")
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 35
	var phasen := {}
	var elin = r.get_node("Elin")
	var versorgt = load("res://skripte/zustand.gd").new()
	var schutzlos = load("res://skripte/zustand.gd").new()
	versorgt.an.assign([&"jacke", &"pullover", &"muetze", &"stiefel", &"handschuhe"])
	versorgt.hunger = sp.zustand.hunger
	schutzlos.hunger = versorgt.hunger
	var rationen := 0
	var tage := 0
	var sicher := true
	var fensterstunden := 0
	var handel = get_first_node_in_group("tausch")
	handel.host_tausche(1, 0, [], 1)
	ok(handel.frei(0), "Kostenloser Tausch abgelehnt")
	var bestand: int = sp.inventar.anzahl(&"suppe")
	handel.host_tausche(1, 0, [&"suppe"], 0)
	ok(handel.frei(0) and sp.inventar.anzahl(&"suppe") == bestand + 1, "Tageswechsel erstattet Ware")
	for tag in range(1, 31):
		w.stunde = 7.0 + 24 * (tag - 1)
		if tag > 1: r._neuer_tag()
		phasen[w.phase()] = true
		if w.tag() == tag: tage += 1
		for stunde in 24:
			w.stunde = 7.0 + 24 * (tag - 1) + stunde
			if w.auge(): fensterstunden += 1
			# Vier Stunden im Freien, acht Stunden Schlaf, sonst 15 Grad am Feuer.
			var unterwegs := stunde >= 5 and stunde < 9
			if versorgt.satt < 45 and not unterwegs and stunde < 16:
				versorgt.nutze(&"suppe", true)
				rationen += 1
			versorgt.vergehen(1, w.draussen() if unterwegs else 15, stunde >= 16, stunde == 5)
			schutzlos.vergehen(1, w.draussen())
			sicher = sicher and is_finite(w.draussen()) and w.sturm() >= 0 and regel.naechster(w.stunde, 1, zufall) >= w.stunde + 12
		if tag == 14:
			n.sichern()
			var s: Dictionary = n.spielstand()
			ok(s.get("tage") == 30 and s.stand.Elin.stand == elin.VERLETZT, "Tag 14 und Begegnung gesichert")
			if not s.is_empty():
				s.stand.erase("Elin")
				s.erase("zeitplan")
				sp = await neu(30, s)
				r = current_scene
				w = sp.welt
				elin = r.get_node("Elin")
				ruhe()
				ok(w.tag() == 14 and elin.visible, "Älterer Spielstand ohne Elin und Zeitplan")
	ok(versorgt.gesundheit > 0 and schutzlos.gesundheit == 0 and rationen > 0 and rationen <= 50, "30 Tage mit Kleidung und Feuer, %d vorgegebene Rationen. Ohne Schutz erfroren." % rationen)
	ok(tage == 30 and phasen.size() == 7 and sicher and fensterstunden == 8, "720 Stunden, sieben Phasen und acht Stunden Flugfenster")
	ok(regel.staerke(6,1,3,4,1) == 2 and regel.staerke(6,2,3,4,1) == 4 and regel.staerke(4,0,0,2,1) == 0, "Angriffe zählen aktive Figuren und vorhandene Gegner")
	w.stunde = 29 * 24 + 12
	var fl = get_first_node_in_group("flugzeug")
	sp.inventar.leeren()
	for teil in fl.TEILE: fl.host_einbau(1, teil)
	for kanister in fl.bedarf(): fl.host_einbau(1, &"kanister")
	ok(w.auge() and fl.reichweite() >= fl.ZIEL and fl.zweit(sp).begins_with("Starten"), "Flugbereit an Tag 30")
	n.sichern()
	var defekt := FileAccess.open(n.DATEI, FileAccess.WRITE)
	defekt.store_8(0)
	defekt.close()
	ok(n.spielstand().get("tage") == 30 and n.aus_kopie, "Sicherungskopie nach Schreibabbruch")
	n.loeschen()
	ok(n.spielstand().is_empty(), "Gelöschter Lauf bleibt gelöscht")
