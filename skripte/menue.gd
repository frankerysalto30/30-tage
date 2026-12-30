extends Control
## Hauptmenue: weiterspielen, neue Runde, zusammen spielen, Einstellungen.

var _seite: VBoxContainer
var _grund: Panel
var _meldung: Label
var _bild: TextureRect
var _wo := ""
var _code: LineEdit

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; theme = Bedien.thema(); set_anchors_preset(PRESET_FULL_RECT)
	_bild = TextureRect.new(); _bild.texture = load("res://texturen/menue.jpg"); _bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _bild.set_anchors_preset(PRESET_FULL_RECT); add_child(_bild)
	var v := GradientTexture2D.new(); v.fill_to = Vector2(1, 0); var g := Gradient.new(); g.offsets = [0.0, 0.42, 1.0]; g.colors = [Color(0.01, 0.015, 0.02, 0.94), Color(0.01, 0.015, 0.02, 0.55), Color(0.01, 0.015, 0.02, 0.1)]; v.gradient = g
	var s := TextureRect.new(); s.texture = v; s.set_anchors_preset(PRESET_FULL_RECT); s.stretch_mode = TextureRect.STRETCH_SCALE; s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; add_child(s)
	var schnee := CPUParticles2D.new(); schnee.amount = 130; schnee.lifetime = 9; schnee.preprocess = 9; schnee.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE; schnee.emission_rect_extents = Vector2(1300, 10); schnee.position = Vector2(700, -20); schnee.direction = Vector2(0.5, 1); schnee.spread = 12; schnee.gravity = Vector2.ZERO; schnee.initial_velocity_min = 90; schnee.initial_velocity_max = 210; schnee.scale_amount_min = 1.0; schnee.scale_amount_max = 3.6; schnee.color = Color(0.9, 0.94, 1, 0.4); add_child(schnee)
	var abschnitt := Bedien.rubrik("Terminal  01     /     Nordküste")
	abschnitt.position = Vector2(124, 80)
	add_child(abschnitt)
	var t := Bedien.text("30 TAGE", 104); t.position = Vector2(118, 96); add_child(t)
	var u := Bedien.text("Das nächste Flugfenster liegt im Auge des Sturms.", 24, Bedien.MATT); u.position = Vector2(124, 226); add_child(u)
	_grund = Panel.new(); var gs := StyleBoxFlat.new(); gs.bg_color = Color(0.012, 0.018, 0.025, 0.72); gs.set_corner_radius_all(4); _grund.add_theme_stylebox_override("panel", gs); _grund.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_grund)
	_seite = VBoxContainer.new(); _seite.position = Vector2(122, 306); _seite.custom_minimum_size.x = 560; _seite.add_theme_constant_override("separation", 10); add_child(_seite)
	_meldung = Bedien.text("", 22, Bedien.GELB); _meldung.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT); _meldung.offset_left = 124; _meldung.offset_top = -92; _meldung.custom_minimum_size.x = 900; add_child(_meldung)
	var ver := Bedien.text("Version " + Netz.version(), 17, Bedien.MATT); ver.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT); ver.grow_horizontal = GROW_DIRECTION_BEGIN; ver.offset_right = -40; ver.offset_top = -56; add_child(ver)
	var w := AudioStreamPlayer.new(); w.stream = load("res://sounds/wind.wav"); w.volume_db = -14; w.autoplay = true; add_child(w)
	var mu := AudioStreamPlayer.new(); mu.stream = load("res://sounds/musik.wav"); mu.volume_db = -13; mu.bus = &"Musik"; mu.autoplay = true; add_child(mu)
	Netz.hinweis.connect(func(x: String) -> void: _meldung.text = x); Netz.geaendert.connect(func() -> void:
		if Netz.lobby: _lobby()
		elif _wo == "lobby": start()
		elif _wo == "beitreten": _beitreten())
	if Netz.lobby: _lobby()
	else: start()

func _process(_dt: float) -> void:
	_grund.visible = _wo != "start"; _grund.position = _seite.position - Vector2(24, 18); _grund.size = _seite.size + Vector2(48, 36)
	var t := Time.get_ticks_msec() / 1000.0; _bild.pivot_offset = _bild.size / 2; _bild.scale = Vector2.ONE * (1.045 + 0.02 * sin(t * 0.07)); _bild.position = Vector2(sin(t * 0.05), cos(t * 0.04)) * 12

func _neu(wo: String, titel := "") -> void:
	_wo = wo; _meldung.text = "" if wo != "beitreten" else _meldung.text
	for k in _seite.get_children(): _seite.remove_child(k); k.queue_free()
	_seite.reset_size()
	if titel: _seite.add_child(Bedien.text(titel, 34))
func _text(t: String) -> void: var l := Bedien.text(t, 19, Bedien.MATT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _seite.add_child(l)
func _k(t: String, f: Callable) -> Button: var b := Bedien.knopf(_seite, t, f); b.add_theme_font_size_override("font_size", 26); return b

func start() -> void:
	Netz.suchen(false); _neu("start"); var s := Netz.spielstand()
	if Netz.aus_kopie: _meldung.text = "Letzte Sicherung wird verwendet. Der aktuelle Spielstand ist nicht lesbar."
	if s: _k("Weiterspielen   (Tag %d von %d)" % [int((s.stand["Welt"].stunde - 7.0) / 24.0) + 1, s.tage], func() -> void: _weiter(s))
	_k("Neue Runde", _runde.bind(false)); _k("Zusammen spielen", _zusammen); _k("Deine Figur:  %s" % Figuren.HERKUNFT[_figur()].name, _figuren); _k("Logbuch und Erfolge", _logbuch); _k("Einstellungen", _einstellungen); _k("Beenden", func() -> void: Einstellungen.speichern(); get_tree().quit())
	Bedien.primaer(_seite.get_child(0) as Button)
func _weiter(s: Dictionary) -> void:
	_neu("weiter", "Weiterspielen"); _k("Allein", func() -> void: Netz.neu(s.tage, s)); _k("Mit Mitspielern", func() -> void: Treffpunkt.vorbereiten(); _lobby_auf({"regeln": s.get("regeln", {}), "tage": s.tage, "stand": int((s.stand["Welt"].stunde - 7.0) / 24.0) + 1})); _k("Zurück", start)
func _figur() -> StringName: return Profil.herkunft if Figuren.HERKUNFT.has(Profil.herkunft) else &"durchreise"
## Welche Regeln zuletzt galten, gelten wieder
var _r := {"schwer": 1, "beute": 1, "tag": 1, "umstand": &"", "zufall": true}
func _regeln_laden() -> void:
	for k: String in ["schwer", "beute", "tag"]: _r[k] = clampi(int(Profil.letzte_regeln.get(k, 1)), 0, 2)
	_r["zufall"] = Profil.letzte_regeln.get("zufall", true); _r["umstand"] = StringName(Profil.letzte_regeln.get("umstand", ""))
	if not Regeln.UMSTAND.has(_r.umstand): _r["umstand"] = &""

# ---------- Lobby: zusammen warten, einstellen, starten ----------
const LAENGEN := [3, 5, 10, 30]
func _lobby_auf(plan: Dictionary) -> void: if Netz.lobby_auf(plan): _lobby()
func _lobby() -> void:
	var host := Netz.host(); var p: Dictionary = Netz.plan; var alt := _meldung.text; _neu("lobby", "Lobby"); _meldung.text = alt if alt.begins_with("Code") else ""
	if host and Netz.code_raum != "":
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); _seite.add_child(h); var c := Bedien.text(Netz.code_lesbar(), 46, Bedien.GELB); h.add_child(c)
		var b := Bedien.knopf(h, "Code kopieren", _kopiere); b.add_theme_font_size_override("font_size", 24); b.size_flags_vertical = SIZE_SHRINK_CENTER
		_text("Schick den Code deinem Mitspieler, zum Beispiel per WhatsApp oder Discord. Eingeben unter „Zusammen spielen“ > „Beitreten“.")
	if host: var tt := Netz.treff_text(); _text(("" if tt.begins_with("Dein Mitspieler gibt") else tt + "     ") + ("Im selben WLAN geht auch: " + Netz.code_netz if Netz.code_netz else ""))
	var s := HBoxContainer.new(); s.add_theme_constant_override("separation", 50); _seite.add_child(s)
	var l := VBoxContainer.new(); l.custom_minimum_size.x = 300; l.add_theme_constant_override("separation", 8); s.add_child(l); l.add_child(Bedien.text("Spieler, %d von %d" % [Netz.namen.size(), Netz.MAX], 22, Bedien.GELB))
	for z: int in Netz.namen: l.add_child(Bedien.text("●  %s%s" % [Netz.namen[z], "  (eröffnet)" if z == 1 else ("  (du)" if z == Netz.id() else "")], 22))
	if Netz.namen.size() < 2: l.add_child(Bedien.text("Warte auf Mitspieler …", 19, Bedien.MATT))
	var r := VBoxContainer.new(); r.custom_minimum_size.x = 620; r.add_theme_constant_override("separation", 6); s.add_child(r); r.add_child(Bedien.text("Einstellungen" + ("" if host else ", legt %s fest" % Netz.namen.get(1, "der andere")), 22, Bedien.GELB))
	for k: String in p.get("regeln", {}): _r[k] = p.regeln[k]
	var fest: bool = not host or p.has("stand"); var tage: int = p.get("tage", 5)
	if p.has("stand"): r.add_child(Bedien.text("Weiterspielen ab Tag %d von %d" % [p.stand, tage], 22))
	for q: Array in [["Länge", "tage", LAENGEN.map(func(x: int) -> String: return "%d Tage" % x)], ["Schwierigkeit", "schwer", Regeln.SCHWER.map(func(x: Array) -> String: return x[0])], ["Beute", "beute", Regeln.BEUTE.map(func(x: Array) -> String: return x[0])], ["Ein Tag dauert", "tag", Regeln.TAG.map(func(x: Array) -> String: return x[0])]]:
		if q[1] == "tage" and p.has("stand"): continue
		var wert: int = maxi(LAENGEN.find(tage), 0) if q[1] == "tage" else int(_r[q[1]])
		if fest: var h := HBoxContainer.new(); h.custom_minimum_size.y = 34; r.add_child(h); var t := Bedien.text(q[0]); t.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(t); h.add_child(Bedien.text(q[2][wert], 22, Bedien.GELB))
		else: Bedien.auswahl(r, q[0], q[2], wert, func(i: int) -> void: if q[1] == "tage": _plane(LAENGEN[i]) else: _r[q[1]] = i; _plane(tage))
	var um: String = "Zufall" if _r.zufall else (Regeln.UMSTAND[_r.umstand][0] if _r.umstand != &"" else "Keiner"); var h2 := HBoxContainer.new(); h2.custom_minimum_size.y = 44; r.add_child(h2); var t2 := Bedien.text("Besonderer Umstand"); t2.size_flags_horizontal = SIZE_EXPAND_FILL; h2.add_child(t2)
	if fest: h2.add_child(Bedien.text(um, 22, Bedien.GELB))
	else: var w := _umstandwahl(func() -> void: _plane(tage)); h2.add_child(w)
	_info = Bedien.text("", 18, Bedien.MATT); _info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; r.add_child(_info); _regelinfo()
	if host: _k("Spiel starten" + ("" if Netz.namen.size() > 1 else "   (allein, andere können später dazukommen)"), _lobby_start).add_theme_color_override("font_color", Bedien.GELB)
	else: _text("Gleich geht es los. Den Start gibt %s." % Netz.namen.get(1, "der andere"))
	_k("Lobby schließen" if host else "Lobby verlassen", func() -> void: Netz.verlassen(); _zusammen())
func _kopiere() -> void: DisplayServer.clipboard_set(Netz.code_lesbar()); _meldung.text = "Code %s kopiert. Einfach einfügen und abschicken." % Netz.code_lesbar()
func _plane(tage: int) -> void: Netz.plane({"regeln": _r.duplicate(), "tage": tage})
func _lobby_start() -> void:
	if Netz.plan.has("stand"): var s := Netz.spielstand(); if s: Netz.neu(s.tage, s, true); return
	_los(Netz.plan.get("tage", 5), true)
func _input(e: InputEvent) -> void:
	if _wo == "lobby" and Netz.host() and e is InputEventKey and e.pressed and e.ctrl_pressed and e.keycode == KEY_C: _kopiere()
func _umstandwahl(danach: Callable) -> OptionButton:
	var wahl := OptionButton.new(); wahl.add_item("Zufall"); wahl.add_item("Keiner"); for u: StringName in Regeln.UMSTAND: wahl.add_item(Regeln.UMSTAND[u][0])
	wahl.selected = 0 if _r.zufall else (Regeln.UMSTAND.keys().find(_r.umstand) + 2 if _r.umstand != &"" else 1); wahl.item_selected.connect(func(i: int) -> void: _r["zufall"] = i == 0; _r["umstand"] = Regeln.UMSTAND.keys()[i - 2] if i > 1 else &""; danach.call())
	wahl.custom_minimum_size.x = 300; return wahl
func _runde(koop: bool) -> void:
	_regeln_laden()
	_neu("runde", "Neue Runde"); _text("Am letzten Tag steht das Auge des Sturms über euch. Nur dann könnt ihr fliegen. Nächte lassen sich verschlafen.")
	var s := _kasten(500)
	var erweitert := CheckButton.new()
	erweitert.text = "Regeln anpassen"
	erweitert.button_pressed = _r.beute != 1 or _r.tag != 1 or not _r.zufall
	s.add_child(erweitert)
	for q: Array in [["Schwierigkeit", "schwer", Regeln.SCHWER], ["Beute", "beute", Regeln.BEUTE], ["Ein Tag dauert", "tag", Regeln.TAG]]: Bedien.auswahl(s, q[0], q[2].map(func(x: Array) -> String: return x[0]), _r[q[1]], func(i: int) -> void: _r[q[1]] = i; _regelinfo())
	var wahl := _umstandwahl(_regelinfo)
	var h := HBoxContainer.new(); h.custom_minimum_size.y = 48; s.add_child(h); var l := Bedien.text("Besonderer Umstand"); l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(l); h.add_child(wahl)
	_info = Bedien.text("", 18, Bedien.GELB); _info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _info.custom_minimum_size.y = 52; s.add_child(_info); _regelinfo()
	var optionen := s.get_children().slice(2, s.get_child_count() - 1)
	for feld in optionen: feld.visible = erweitert.button_pressed
	erweitert.toggled.connect(func(an: bool) -> void:
		for feld in optionen: feld.visible = an)
	for t: Array in [[3, "3 Tage", "zum Ausprobieren"], [5, "5 Tage", ""], [10, "10 Tage", ""], [30, "30 Tage", "mit Speichern"]]:
		var std: float = t[0] * [8, 12, 18][_r.tag] / 60.0 * 0.95; var b := Bedien.knopf(s, "%s   (bis zu %s%s)" % [t[1], "%d Minuten" % (int(std * 12) * 5) if std < 1.5 else "%d Stunden" % ceili(std), ", " + t[2] if t[2] else ""], func() -> void: _los(t[0], koop)); b.add_theme_font_size_override("font_size", 24)
	if Netz.spielstand(): _text("Eine neue Runde ersetzt den gespeicherten Stand.")
	_k("Zurück", _zusammen if koop else start)
var _info: Label
func _regelinfo() -> void:
	var w := Regeln.rechne(_r if not _r.zufall else {"schwer": _r.schwer, "beute": _r.beute, "tag": _r.tag}); var t: String = "Der Zufall entscheidet, was diese Runde besonders macht." if _r.zufall else (Regeln.UMSTAND[_r.umstand][1] if _r.umstand != &"" else "Ein gewöhnlicher Jahrhundertsturm.")
	var s: String = Regeln.SCHWER[_r.schwer][1]; _info.text = "%s\n%s.   Erfahrung × %s" % [t, s, str(snappedf(w.get("punkte", 1.0), 0.01)).trim_suffix(".0").replace(".", ",")]
func _los(t: int, koop: bool) -> void:
	Profil.letzte_regeln = _r.duplicate(); Profil.letzte_regeln["tage"] = t; Profil.sichern(); var r := _r.duplicate(); if r.zufall: r["umstand"] = Regeln.wuerfle()
	Netz.neu(t, {}, koop, r)
func _kasten(hoehe: float) -> VBoxContainer:
	var s := ScrollContainer.new(); s.custom_minimum_size = Vector2(860, hoehe); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _seite.add_child(s); var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 6); s.add_child(v); return v
func _figuren() -> void:
	_neu("figuren", "Deine Figur"); _text("Stufe %d, %s.   Noch %d Punkte bis Stufe %d." % [Profil.stufe(), Profil.titel(), Profil.ab(Profil.stufe() + 1) - Profil.punkte, Profil.stufe() + 1]); var v := _kasten(510)
	for h: StringName in Figuren.HERKUNFT:
		var d: Dictionary = Figuren.HERKUNFT[h]; var frei: bool = Profil.stufe() >= d.stufe; var b := Button.new(); b.custom_minimum_size.y = 140; b.disabled = not frei; b.pressed.connect(func() -> void: Profil.herkunft = h; Profil.sichern(); _figuren()); v.add_child(b)
		var i := VBoxContainer.new(); i.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 14); i.mouse_filter = MOUSE_FILTER_IGNORE; i.add_theme_constant_override("separation", 3); b.add_child(i)
		i.add_child(Bedien.text(d.name + ("   ✓ gewählt" if h == _figur() else "") + ("   Andenken gefunden" if h in Profil.andenken else "") + ("" if frei else "   ab Stufe %d" % d.stufe), 23, Bedien.GELB if h == _figur() else (Bedien.HELL if frei else Bedien.MATT))); i.add_child(Bedien.text(d.text, 18, Bedien.MATT))
		i.add_child(Bedien.text("+ %s%s\nDabei: %s" % [d.gut, "     − " + d.schlecht if d.schlecht else "", ", ".join(d.gepaeck.map(func(a: StringName) -> String: return Beute.daten(a).name))], 16, Color(0.62, 0.80, 0.62) if frei else Color(Bedien.MATT, 0.6)))
	_k("Zurück", start)
func _name() -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); _seite.add_child(h); h.add_child(Bedien.text("Dein Name")); var e := LineEdit.new(); e.text = Einstellungen.name_; e.max_length = 16; e.custom_minimum_size = Vector2(300, 46); h.add_child(e)
	e.text_changed.connect(func(x: String) -> void: Einstellungen.name_ = x.strip_edges() if x.strip_edges() else "Spieler"; Einstellungen.speichern())
func _zusammen() -> void:
	Netz.suchen(false); Netz.abbrechen(); Treffpunkt.vorbereiten(); _neu("zusammen", "Zusammen spielen"); _text("Bis zu vier Spieler. Einer eröffnet die Lobby und schickt den Code. Die anderen geben ihn unter „Beitreten“ ein. Dann startet ihr gemeinsam."); _name()
	_k("Lobby eröffnen", func() -> void: _regeln_laden(); _lobby_auf({"regeln": _r.duplicate(), "tage": clampi(int(Profil.letzte_regeln.get("tage", 5)), 3, 30)})); _k("Beitreten", func() -> void: Netz.suchen(true); _beitreten()); _k("Zurück", start)
func _beitreten() -> void:
	var alt := _code.text if _wo == "beitreten" and is_instance_valid(_code) else ""
	_neu("beitreten", "Beitreten"); _name()
	for a: String in Netz.gefunden: _k("%s   (im selben WLAN)" % Netz.gefunden[a], func() -> void: Netz.beitreten(a))
	if Netz.gefunden.is_empty(): _text("Spiele im selben WLAN erscheinen hier von selbst. Sonst den Code eintippen:")
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); _seite.add_child(h); _code = LineEdit.new(); _code.placeholder_text = "Code, z. B. K7QF 2MBX"; _code.text = alt; _code.custom_minimum_size = Vector2(340, 54); _code.add_theme_font_size_override("font_size", 26); h.add_child(_code)
	var b := Bedien.knopf(h, "Verbinden", func() -> void: Netz.beitreten(_code.text)); _code.text_submitted.connect(func(_x: String) -> void: b.pressed.emit()); _k("Zurück", _zusammen)
func _logbuch() -> void:
	_neu("logbuch", "Logbuch und Erfolge"); _text("%d Runden, davon %d entkommen.   Notizen: %d von %d" % [Logbuch.runden.size(), Logbuch.fluege, Logbuch.notizen.size(), Geschichte.NOTIZEN.size()])
	var s := ScrollContainer.new(); s.custom_minimum_size = Vector2(760, 440); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _seite.add_child(s); var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 6); s.add_child(v)
	v.add_child(Bedien.text("Erfolge, %d von %d" % [Profil.erfolge.size(), Profil.ERFOLGE.size()], 22, Bedien.GELB))
	for e: StringName in Profil.ERFOLGE: var q: Array = Profil.ERFOLGE[e]; var hat := e in Profil.erfolge; v.add_child(Bedien.text("%s %s:  %s   (%d)" % ["✓" if hat else "   ", q[0], q[1], q[2]], 18, Bedien.HELL if hat else Color(Bedien.MATT, 0.75)))
	v.add_child(Bedien.text("Runden", 22, Bedien.GELB))
	for r: Dictionary in Logbuch.runden.slice(0, 6): v.add_child(Bedien.text("%d-Tage-Runde:  Tag %d,  %s,  %d besiegt" % [r.tage, r.tag, r.ende, r.besiegt], 20))
	v.add_child(Bedien.text("Notizen", 22, Bedien.GELB))
	for k: String in Geschichte.NOTIZEN:
		if k in Logbuch.notizen: var l := Bedien.text(Geschichte.lesetext(k), 19, Bedien.MATT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.visible = false; Bedien.knopf(v, Geschichte.NOTIZEN[k][0], func() -> void: l.visible = not l.visible); v.add_child(l)
		else: v.add_child(Bedien.text("   Noch nicht gefunden", 19, Color(Bedien.MATT, 0.5)))
	_k("Zurück", start)
func _einstellungen() -> void:
	_neu("einst", "Einstellungen"); Bedien.einstellungen(_seite); _k("Zurück", func() -> void: Einstellungen.speichern(); start())
func _notification(was: int) -> void: if was == NOTIFICATION_WM_CLOSE_REQUEST: Einstellungen.speichern()
