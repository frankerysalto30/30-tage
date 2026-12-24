extends Control
## Hauptmenue: weiterspielen, neue Runde, zusammen spielen, Einstellungen.

var _seite: VBoxContainer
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
	var t := Bedien.text("30 TAGE", 104); t.position = Vector2(118, 96); add_child(t)
	var u := Bedien.text("Der Sturm hört nicht auf. Der Flughafen auch nicht.", 24, Bedien.MATT); u.position = Vector2(124, 226); add_child(u)
	_seite = VBoxContainer.new(); _seite.position = Vector2(122, 306); _seite.custom_minimum_size.x = 560; _seite.add_theme_constant_override("separation", 10); add_child(_seite)
	_meldung = Bedien.text("", 22, Bedien.GELB); _meldung.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT); _meldung.offset_left = 124; _meldung.offset_top = -92; _meldung.custom_minimum_size.x = 900; add_child(_meldung)
	var ver := Bedien.text("Version " + Netz.version(), 17, Bedien.MATT); ver.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT); ver.grow_horizontal = GROW_DIRECTION_BEGIN; ver.offset_right = -40; ver.offset_top = -56; add_child(ver)
	var w := AudioStreamPlayer.new(); w.stream = load("res://sounds/wind.wav"); w.volume_db = -14; w.autoplay = true; add_child(w)
	var mu := AudioStreamPlayer.new(); mu.stream = load("res://sounds/musik.wav"); mu.volume_db = -13; mu.autoplay = true; add_child(mu)
	Netz.hinweis.connect(func(x: String) -> void: _meldung.text = x); Netz.geaendert.connect(func() -> void: if _wo == "beitreten": _beitreten())
	start()

func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0; _bild.pivot_offset = _bild.size / 2; _bild.scale = Vector2.ONE * (1.045 + 0.02 * sin(t * 0.07)); _bild.position = Vector2(sin(t * 0.05), cos(t * 0.04)) * 12

func _neu(wo: String, titel := "") -> void:
	_wo = wo; _meldung.text = "" if wo != "beitreten" else _meldung.text
	for k in _seite.get_children(): _seite.remove_child(k); k.queue_free()
	if titel: _seite.add_child(Bedien.text(titel, 34))
func _text(t: String) -> void: var l := Bedien.text(t, 19, Bedien.MATT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _seite.add_child(l)
func _k(t: String, f: Callable) -> Button: var b := Bedien.knopf(_seite, t, f); b.add_theme_font_size_override("font_size", 26); return b

func start() -> void:
	Netz.suchen(false); _neu("start"); var s := Netz.spielstand()
	if s: _k("Weiterspielen   (Tag %d von %d)" % [int((s.stand["Welt"].stunde - 7.0) / 24.0) + 1, s.tage], func() -> void: _weiter(s))
	_k("Neue Runde", _runde.bind(false)); _k("Zusammen spielen", _zusammen); _k("Logbuch", _logbuch); _k("Einstellungen", _einstellungen); _k("Beenden", func() -> void: Einstellungen.speichern(); get_tree().quit())
func _weiter(s: Dictionary) -> void:
	_neu("weiter", "Weiterspielen"); _k("Allein", func() -> void: Netz.neu(s.tage, s)); _k("Mit Mitspielern", func() -> void: Netz.neu(s.tage, s, true)); _k("Zurück", start)
func _runde(koop: bool) -> void:
	_neu("runde", "Neue Runde"); _text("Am letzten Tag steht das Auge des Sturms über euch. Nur dann könnt ihr fliegen. Ein Tag dauert 12 Minuten, Nächte lassen sich verschlafen.")
	for t: Array in [[3, "3 Tage", "zum Ausprobieren, gut 30 Minuten"], [5, "5 Tage", "etwa 1 Stunde"], [10, "10 Tage", "etwa 2 Stunden"], [30, "30 Tage", "etwa 6 Stunden, mit Speichern"]]: _k("%s   (%s)" % [t[1], t[2]], func() -> void: _los(t[0], koop))
	if Netz.spielstand(): _text("Eine neue Runde ersetzt den gespeicherten Stand.")
	_k("Zurück", _zusammen if koop else start)
func _los(t: int, koop: bool) -> void: Netz.neu(t, {}, koop)
func _name() -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); _seite.add_child(h); h.add_child(Bedien.text("Dein Name")); var e := LineEdit.new(); e.text = Einstellungen.name_; e.max_length = 16; e.custom_minimum_size = Vector2(300, 46); h.add_child(e)
	e.text_changed.connect(func(x: String) -> void: Einstellungen.name_ = x.strip_edges() if x.strip_edges() else "Spieler"; Einstellungen.speichern())
func _zusammen() -> void:
	Netz.suchen(false); _neu("zusammen", "Zusammen spielen"); _text("Bis zu vier Spieler. Einer eröffnet und gibt den anderen den Code aus dem Pausenmenü (Esc)."); _name()
	_k("Spiel eröffnen", _runde.bind(true)); _k("Beitreten", func() -> void: Netz.suchen(true); _beitreten()); _k("Zurück", start)
func _beitreten() -> void:
	var alt := _code.text if _wo == "beitreten" and is_instance_valid(_code) else ""
	_neu("beitreten", "Beitreten"); _name()
	for a: String in Netz.gefunden: _k("%s   (im selben WLAN)" % Netz.gefunden[a], func() -> void: Netz.beitreten(a))
	if Netz.gefunden.is_empty(): _text("Spiele im selben WLAN erscheinen hier von selbst. Sonst den Code eintippen:")
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); _seite.add_child(h); _code = LineEdit.new(); _code.placeholder_text = "Code, z. B. K7QF2MB"; _code.text = alt; _code.custom_minimum_size = Vector2(340, 54); _code.add_theme_font_size_override("font_size", 26); h.add_child(_code)
	var b := Bedien.knopf(h, "Verbinden", func() -> void: Netz.beitreten(_code.text)); _code.text_submitted.connect(func(_x: String) -> void: b.pressed.emit()); _k("Zurück", _zusammen)
func _logbuch() -> void:
	_neu("logbuch", "Logbuch"); _text("%d Runden, davon %d entkommen.   Notizen: %d von %d" % [Logbuch.runden.size(), Logbuch.fluege, Logbuch.notizen.size(), Geschichte.NOTIZEN.size()])
	var s := ScrollContainer.new(); s.custom_minimum_size = Vector2(760, 440); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _seite.add_child(s); var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 6); s.add_child(v)
	for r: Dictionary in Logbuch.runden.slice(0, 6): v.add_child(Bedien.text("%d-Tage-Runde:  Tag %d,  %s,  %d besiegt" % [r.tage, r.tag, r.ende, r.besiegt], 20))
	for k: String in Geschichte.NOTIZEN:
		if k in Logbuch.notizen: var l := Bedien.text(Geschichte.NOTIZEN[k][1], 19, Bedien.MATT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.visible = false; Bedien.knopf(v, Geschichte.NOTIZEN[k][0], func() -> void: l.visible = not l.visible); v.add_child(l)
		else: v.add_child(Bedien.text("   Noch nicht gefunden", 19, Color(Bedien.MATT, 0.5)))
	_k("Zurück", start)
func _einstellungen() -> void:
	_neu("einst", "Einstellungen"); Bedien.einstellungen(_seite); _k("Zurück", func() -> void: Einstellungen.speichern(); start())
func _notification(was: int) -> void: if was == NOTIFICATION_WM_CLOSE_REQUEST: Einstellungen.speichern()
