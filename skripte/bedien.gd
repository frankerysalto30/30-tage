class_name Bedien
extends RefCounted
## Bausteine fuer Menue und Anzeige: Schrift, Knoepfe, Regler.

const HELL := Color("f1f7fa")
const MATT := Color("acbfcc")
const GELB := Color("ffc44c")
const GRUND := Color("0c1925f5")
const EIS := Color("72dedf")
const FETT := preload("res://schriften/Inter-Bold.otf")

static func tafel(rand := 14) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = Color("091722df")
	b.set_content_margin_all(rand)
	b.set_corner_radius_all(8)
	b.set_border_width_all(1)
	b.border_color = Color("badff434")
	b.shadow_color = Color(0, 0, 0, 0.3)
	b.shadow_size = 5
	return b

static func thema() -> Theme:
	var t := Theme.new()
	t.default_font = load("res://schriften/Inter-Medium.otf"); t.default_font_size = 22
	for z: Array in [["normal", Color(1, 1, 1, 0.045)], ["hover", Color(1, 1, 1, 0.13)], ["pressed", Color(1, 1, 1, 0.2)], ["disabled", Color(1, 1, 1, 0.02)], ["focus", Color(1, 1, 1, 0)]]:
		var b := StyleBoxFlat.new(); b.bg_color = z[1]; b.set_corner_radius_all(6); b.content_margin_left = 16; b.content_margin_right = 16; b.content_margin_top = 10; b.content_margin_bottom = 10
		if z[0] in ["hover", "pressed"]:
			b.bg_color = Color(EIS, 0.16 if z[0] == "hover" else 0.23)
			b.border_color = EIS
			b.border_width_left = 3
		if z[0] == "focus": b.set_border_width_all(1); b.border_color = GELB; b.draw_center = false
		t.set_stylebox(z[0], "Button", b)
	t.set_color("font_color", "Button", HELL); t.set_color("font_hover_color", "Button", Color.WHITE); t.set_color("font_disabled_color", "Button", Color(MATT, 0.5))
	return t

static func text(s: String, g := 22, f := HELL) -> Label:
	var l := Label.new(); l.text = s;
	if g >= 28: l.add_theme_font_override("font", FETT)
	l.add_theme_font_size_override("font_size", g); l.add_theme_color_override("font_color", f); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
static func kasten(breite: float) -> Array:
	var p := PanelContainer.new(); var b := tafel(26); b.bg_color = GRUND; b.border_width_top = 3; b.border_color = Color("395361"); p.add_theme_stylebox_override("panel", b); p.custom_minimum_size = Vector2(breite, 720)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	return [p, v]
static func knopf(v: Control, t: String, k: Callable) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.pressed.connect(k); v.add_child(b); return b
static func regler(v: Control, t: String, a: float, b: float, w: float, k: Callable) -> void:
	var h := HBoxContainer.new(); h.custom_minimum_size.y = 44; v.add_child(h); var l := text(t); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l)
	var s := HSlider.new(); s.min_value = a; s.max_value = b; s.step = 0.01; s.value = w; s.custom_minimum_size.x = 260; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.value_changed.connect(k); h.add_child(s)
static func schalter(v: Control, t: String, w: bool, k: Callable) -> void:
	var f := CheckButton.new(); f.text = t; f.button_pressed = w; f.toggled.connect(k); v.add_child(f)
static func auswahl(v: Control, t: String, namen: Array, wert: int, k: Callable) -> void:
	var h := HBoxContainer.new(); h.custom_minimum_size.y = 48; v.add_child(h); var l := text(t); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l); var gr := ButtonGroup.new()
	for i in namen.size():
		var b := Button.new(); b.text = namen[i]; b.toggle_mode = true; b.button_group = gr; b.button_pressed = i == wert; b.add_theme_color_override("font_pressed_color", GELB); b.pressed.connect(k.bind(i)); h.add_child(b)
## Die Einstellungen auf drei Seiten: Spiel, Bild, Tasten
static func einstellungen(v: Control, hoehe := 470.0) -> void:
	var kopf := HBoxContainer.new(); kopf.add_theme_constant_override("separation", 8); v.add_child(kopf); var s := ScrollContainer.new(); s.custom_minimum_size = Vector2(588, hoehe); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(s)
	var gr := ButtonGroup.new(); var seiten := [["Spiel und Ton", _spiel], ["Bild", _bild], ["Tasten", _tasten]]
	for i in 3:
		var b := Button.new(); b.text = seiten[i][0]; b.toggle_mode = true; b.button_group = gr; b.button_pressed = i == 0; b.add_theme_color_override("font_pressed_color", GELB); b.pressed.connect(func() -> void: _seite(s, seiten[i][1])); kopf.add_child(b)
	_seite(s, _spiel)
static func _seite(s: ScrollContainer, k: Callable) -> void:
	for x in s.get_children(): s.remove_child(x); x.queue_free()
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 4); s.add_child(v); k.call(v)
static func _spiel(v: Control) -> void:
	var e := Einstellungen
	regler(v, "Mausempfindlichkeit", 0.2, 3.0, e.maus, func(w: float) -> void: e.maus = w)
	regler(v, "Lautstärke", 0.0, 1.0, e.laut, func(w: float) -> void: e.laut = w; e.anwenden())
	regler(v, "Musik", 0.0, 1.0, e.musik, func(w: float) -> void: e.musik = w; e.anwenden())
	schalter(v, "Marits Funkstimme", e.funkstimme, func(w: bool) -> void: e.funkstimme = w)
	regler(v, "Kopfbewegung beim Gehen", 0.0, 1.0, e.wackeln, func(w: float) -> void: e.wackeln = w)
	schalter(v, "Ducken umschalten statt halten", e.ducken_schalten, func(w: bool) -> void: e.ducken_schalten = w)
	schalter(v, "Maus oben und unten vertauschen", e.umgekehrt, func(w: bool) -> void: e.umgekehrt = w)
	schalter(v, "Tastenhilfe anzeigen", e.hilfe, func(w: bool) -> void: e.hilfe = w)
	schalter(v, "Minimap anzeigen", e.minimap, func(w: bool) -> void: e.minimap = w)
static func _bild(v: Control) -> void:
	var e := Einstellungen
	auswahl(v, "Grafik", e.STUFEN, e.stufe, func(i: int) -> void: e.stufe = i; e.anwenden())
	schalter(v, "Ruhiges Bild (gegen Flackern)", e.ruhiges_bild, func(w: bool) -> void: e.ruhiges_bild = w; e.anwenden())
	schalter(v, "Vollbild", e.vollbild, func(w: bool) -> void: e.vollbild = w; e.anwenden())
	regler(v, "Helligkeit", 0.6, 1.8, e.hell, func(w: float) -> void: e.hell = w; e.anwenden())
	regler(v, "Sichtfeld", 55, 100, e.sichtfeld, func(w: float) -> void: e.sichtfeld = w)
	regler(v, "Schärfe (weniger = flüssiger)", 0.5, 1.0, e.schaerfe, func(w: float) -> void: e.schaerfe = w; e.anwenden())
	regler(v, "Größe der Anzeige", 0.8, 1.3, e.anzeige, func(w: float) -> void: e.anzeige = w)
	auswahl(v, "Bilder pro Sekunde", ["Bildschirm", "60", "90", "144", "Frei"], maxi(e.BILDER.find(e.bilder), 0), func(i: int) -> void: e.bilder = e.BILDER[i]; e.anwenden())
static func _tasten(v: Control) -> void:
	v.add_child(text("Anklicken, dann die neue Taste drücken. Esc bricht ab.", 17, MATT))
	for t: Array in Einstellungen.AKTIONEN:
		var h := HBoxContainer.new(); v.add_child(h); var l := text(t[1], 20); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l)
		var b: Button = load("res://skripte/tastenknopf.gd").new(); b.aktion = t[0]; b.custom_minimum_size = Vector2(190, 40); h.add_child(b)
	knopf(v, "Alle Tasten zurücksetzen", func() -> void: Einstellungen.tasten_zurueck(); v.get_tree().call_group("tastenknopf", "zeige"))

static func rubrik(titel: String) -> Label:
	var l := text(titel.to_upper(), 16, EIS)
	l.add_theme_font_override("font", FETT)
	return l

static func primaer(knopf_: Button) -> void:
	for zustand: String in ["normal", "hover", "pressed"]:
		var haut := knopf_.get_theme_stylebox(zustand).duplicate() as StyleBoxFlat
		if not haut: continue
		haut.bg_color = GELB if zustand == "normal" else Color("ffda85")
		haut.border_color = GELB
		knopf_.add_theme_stylebox_override(zustand, haut)
	for farbe: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		knopf_.add_theme_color_override(farbe, GRUND)
	knopf_.add_theme_font_override("font", FETT)
