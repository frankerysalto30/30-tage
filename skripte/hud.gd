extends CanvasLayer
## Bildschirmanzeige: Fadenkreuz, Hinweise, Rucksack und Pausenmenue.

const HELL := Color(0.91, 0.91, 0.88)
const MATT := Color(0.60, 0.63, 0.65)
const GELB := Color(0.93, 0.72, 0.16)
const GRUND := Color(0.035, 0.042, 0.05, 0.93)

var sp: Spieler
var koffer: Koffer
var _punkt: Control
var _hinweis: Label
var _taste: Label
var _hzeile: Control
var _ring := 0.0
var _meldung: Label
var _mtween: Tween
var _hilfe: Label
var _rucksack: Control
var _links: VBoxContainer
var _rechts: VBoxContainer
var _rechts_kasten: Control
var _kopf_l: Label
var _balken: ProgressBar
var _stand: Label
var _info: Label
var _alles: Button
var _pause: Control
var _wurzel: Control

func einrichten(s: Spieler) -> void:
	sp = s
	process_mode = Node.PROCESS_MODE_ALWAYS
	_wurzel = Control.new(); _wurzel.set_anchors_preset(Control.PRESET_FULL_RECT); _wurzel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wurzel.theme = _thema(); add_child(_wurzel)
	_punkt = Control.new(); _punkt.set_anchors_preset(Control.PRESET_CENTER); _punkt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_punkt.draw.connect(_zeichne_punkt); _wurzel.add_child(_punkt)
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 12)
	h.set_anchors_and_offsets_preset(Control.PRESET_CENTER); h.position.y += 54; h.grow_horizontal = Control.GROW_DIRECTION_BOTH; h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wurzel.add_child(h); _hzeile = h
	_taste = _text("E", 22, Color(0.05, 0.05, 0.05)); var tb := StyleBoxFlat.new(); tb.bg_color = HELL; tb.set_corner_radius_all(3); tb.content_margin_left = 10; tb.content_margin_right = 10
	_taste.add_theme_stylebox_override("normal", tb); h.add_child(_taste)
	_hinweis = _text("", 24); _schatten(_hinweis); h.add_child(_hinweis)
	_meldung = _text("", 24); _schatten(_meldung); _meldung.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_meldung.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _meldung.offset_top = -190; _meldung.offset_bottom = -140; _meldung.modulate.a = 0; _wurzel.add_child(_meldung)
	_hilfe = _text("WASD  Laufen     Maus  Umsehen     Umschalt  Rennen     Strg  Ducken     E  Benutzen     Tab  Rucksack     Esc  Pause", 20, HELL); _schatten(_hilfe)
	_hilfe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _hilfe.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _hilfe.offset_top = -80; _hilfe.offset_bottom = -44; _wurzel.add_child(_hilfe)
	create_tween().tween_property(_hilfe, "modulate:a", 0.0, 2.0).set_delay(14.0)
	_baue_rucksack(); _baue_pause()
	sp.inventar.geaendert.connect(_fuelle)

func _thema() -> Theme:
	var t := Theme.new()
	t.default_font = load("res://schriften/Inter-Medium.otf"); t.default_font_size = 22
	for z: Array in [["normal", Color(1, 1, 1, 0.045)], ["hover", Color(1, 1, 1, 0.13)], ["pressed", Color(1, 1, 1, 0.2)], ["disabled", Color(1, 1, 1, 0.02)], ["focus", Color(1, 1, 1, 0)]]:
		var b := StyleBoxFlat.new(); b.bg_color = z[1]; b.set_corner_radius_all(3); b.content_margin_left = 16; b.content_margin_right = 16; b.content_margin_top = 10; b.content_margin_bottom = 10
		if z[0] == "focus": b.set_border_width_all(1); b.border_color = GELB; b.draw_center = false
		t.set_stylebox(z[0], "Button", b)
	t.set_color("font_color", "Button", HELL); t.set_color("font_hover_color", "Button", Color.WHITE); t.set_color("font_disabled_color", "Button", Color(MATT, 0.5))
	return t

func _text(s: String, g := 22, f := HELL) -> Label:
	var l := Label.new(); l.text = s; l.add_theme_font_size_override("font_size", g); l.add_theme_color_override("font_color", f); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
func _schatten(l: Label) -> void:
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.65)); l.add_theme_constant_override("outline_size", 7)

func _zeichne_punkt() -> void:
	_punkt.draw_circle(Vector2.ZERO, 3.4, Color(0, 0, 0, 0.45), true, -1, true); _punkt.draw_circle(Vector2.ZERO, 2.2, HELL, true, -1, true)
	if _ring > 0:
		_punkt.draw_arc(Vector2.ZERO, 22, 0, TAU, 48, Color(0, 0, 0, 0.5), 5, true)
		_punkt.draw_arc(Vector2.ZERO, 22, -PI / 2, -PI / 2 + TAU * minf(_ring, 1), 48, GELB, 4, true)

func zeige_hinweis(t: String, anteil: float, halten: bool) -> void:
	_hzeile.visible = t != ""; _taste.visible = t != "Leer"
	_hinweis.text = t + ("  (halten)" if halten else "")
	if _ring != anteil: _ring = anteil; _punkt.queue_redraw()

func meldung(t: String) -> void:
	_meldung.text = t
	if _mtween: _mtween.kill()
	_mtween = create_tween(); _mtween.tween_property(_meldung, "modulate:a", 1.0, 0.12); _mtween.tween_interval(2.4); _mtween.tween_property(_meldung, "modulate:a", 0.0, 0.6)

# ---------- Rucksack ----------
func _kasten(breite: float) -> Array:
	var p := PanelContainer.new(); var b := StyleBoxFlat.new(); b.bg_color = GRUND; b.set_corner_radius_all(4); b.set_content_margin_all(26); p.add_theme_stylebox_override("panel", b); p.custom_minimum_size = Vector2(breite, 720)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	return [p, v]

func _baue_rucksack() -> void:
	_rucksack = ColorRect.new(); _rucksack.color = Color(0, 0, 0, 0.35); _rucksack.set_anchors_preset(Control.PRESET_FULL_RECT); _rucksack.visible = false; _wurzel.add_child(_rucksack)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _rucksack.add_child(m)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); m.add_child(h)
	var a := _kasten(620); h.add_child(a[0]); var v: VBoxContainer = a[1]
	var z := HBoxContainer.new(); v.add_child(z); var t := _text("Rucksack", 32); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; z.add_child(t); _kopf_l = _text("", 22, MATT); z.add_child(_kopf_l)
	_balken = ProgressBar.new(); _balken.max_value = Inventar.MAX_KG; _balken.show_percentage = false; _balken.custom_minimum_size.y = 6
	var b1 := StyleBoxFlat.new(); b1.bg_color = Color(1, 1, 1, 0.1); var b2 := StyleBoxFlat.new(); b2.bg_color = GELB; _balken.add_theme_stylebox_override("background", b1); _balken.add_theme_stylebox_override("fill", b2); v.add_child(_balken)
	_links = _liste(v)
	_info = _text("", 19, MATT); v.add_child(_info)
	var c := _kasten(620); h.add_child(c[0]); _rechts_kasten = c[0]; var w: VBoxContainer = c[1]
	w.add_child(_text("Koffer", 32)); var luft := Control.new(); luft.custom_minimum_size.y = 6; w.add_child(luft)
	_rechts = _liste(w)
	_alles = Button.new(); _alles.text = "Alles nehmen  (R)"; _alles.focus_mode = Control.FOCUS_NONE; _alles.pressed.connect(_nimm_alles); w.add_child(_alles)
	_stand = _text("", 19, MATT)
	_stand.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); _stand.grow_horizontal = Control.GROW_DIRECTION_BOTH; _stand.position.y -= 60; _rucksack.add_child(_stand)

func _liste(v: VBoxContainer) -> VBoxContainer:
	var s := ScrollContainer.new(); s.size_flags_vertical = Control.SIZE_EXPAND_FILL; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(s)
	var l := VBoxContainer.new(); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_constant_override("separation", 6); s.add_child(l); return l

func _zeile(art: StringName, anzahl: int, klick: Callable) -> Button:
	var d := Beute.daten(art)
	var b := Button.new(); b.custom_minimum_size.y = 78; b.focus_mode = Control.FOCUS_NONE; b.pressed.connect(klick)
	var h := HBoxContainer.new(); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 8; h.offset_right = -16; h.add_theme_constant_override("separation", 14); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h)
	var i := TextureRect.new(); i.texture = Beute.symbol(art); i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = Vector2(72, 72); i.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(i)
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 0); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(v)
	v.add_child(_text(d.name + ("  × %d" % anzahl if anzahl > 1 else ""), 22)); v.add_child(_text(d.info, 17, MATT))
	h.add_child(_text(Beute.kg(d.kg * anzahl), 19, MATT))
	return b

func _fuelle() -> void:
	if not _rucksack.visible: return
	for l in [_links, _rechts]:
		for k in l.get_children(): l.remove_child(k); k.queue_free()
	var zahl := {}
	for a in sp.inventar.inhalt: zahl[a] = zahl.get(a, 0) + 1
	for a: StringName in zahl: _links.add_child(_zeile(a, zahl[a], _raus.bind(a)))
	if zahl.is_empty(): _links.add_child(_text("Noch leer.", 20, MATT))
	var g := sp.inventar.gewicht(); _balken.value = g; _kopf_l.text = "%s / %s" % [Beute.kg(g), Beute.kg(Inventar.MAX_KG).replace(",0", "")]
	_info.text = "Anklicken: in den Koffer legen" if koffer else "Anklicken: auf den Boden legen"
	_rechts_kasten.visible = koffer != null
	if koffer:
		for a in koffer.inhalt: _rechts.add_child(_zeile(a, 1, _rein.bind(a)))
		if koffer.inhalt.is_empty(): _rechts.add_child(_text("Leer.", 20, MATT))
		_alles.disabled = koffer.inhalt.is_empty()
	var alle := get_tree().get_nodes_in_group("koffer")
	_stand.text = "%d von %d Koffern durchsucht" % [alle.filter(func(k: Koffer) -> bool: return k.durchsucht).size(), alle.size()]

func _rein(a: StringName) -> void:
	if koffer.entnehmen(a, sp.inventar): sp.ton("nehmen"); _fuelle()
	else: meldung("Zu schwer. Leg erst etwas ab.")
func _raus(a: StringName) -> void:
	if koffer: koffer.hineinlegen(a, sp.inventar); sp.ton("nehmen")
	else: sp.ablegen(a)
	_fuelle()
func _nimm_alles() -> void:
	if koffer == null: return
	var rest := false
	for a: StringName in koffer.inhalt.duplicate():
		if not koffer.entnehmen(a, sp.inventar): rest = true
	sp.ton("nehmen")
	if rest: _fuelle(); meldung("Nicht alles passt. Der Rucksack ist zu schwer.")
	else: schliesse()

func oeffne_rucksack(k: Koffer = null) -> void:
	if _pause.visible: return
	koffer = k; _rucksack.visible = true; _hilfe.visible = false; _hzeile.visible = false; sp.bedienbar = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; _fuelle()
func schliesse() -> void:
	_rucksack.visible = false; _hilfe.visible = true; koffer = null; sp.bedienbar = true; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# ---------- Pause ----------
func _baue_pause() -> void:
	_pause = ColorRect.new(); _pause.color = Color(0.01, 0.015, 0.02, 0.72); _pause.set_anchors_preset(Control.PRESET_FULL_RECT); _pause.visible = false; _wurzel.add_child(_pause)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _pause.add_child(m)
	var a := _kasten(640); a[0].custom_minimum_size.y = 0; m.add_child(a[0]); var v: VBoxContainer = a[1]
	v.add_child(_text("Pause", 36))
	_knopf(v, "Weiter", func() -> void: _pausiere(false))
	_regler(v, "Mausempfindlichkeit", 0.2, 3.0, Einstellungen.maus, func(w: float) -> void: Einstellungen.maus = w)
	_regler(v, "Lautstärke", 0.0, 1.0, Einstellungen.laut, func(w: float) -> void: Einstellungen.laut = w; Einstellungen.anwenden())
	var h := HBoxContainer.new(); h.custom_minimum_size.y = 48; v.add_child(h); var l := _text("Grafik"); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l)
	var gr := ButtonGroup.new()
	for i in 3:
		var b := Button.new(); b.text = Einstellungen.STUFEN[i]; b.toggle_mode = true; b.button_group = gr; b.button_pressed = i == Einstellungen.stufe; b.add_theme_color_override("font_pressed_color", GELB)
		b.pressed.connect(func() -> void: Einstellungen.stufe = i; Einstellungen.anwenden()); h.add_child(b)
	var f := CheckButton.new(); f.text = "Vollbild"; f.button_pressed = Einstellungen.vollbild; f.toggled.connect(func(w: bool) -> void: Einstellungen.vollbild = w; Einstellungen.anwenden()); v.add_child(f)
	var t := _text("WASD Laufen · Umschalt Rennen · Strg Ducken · Leertaste Springen\nE Benutzen · Tab Rucksack · F Taschenlampe", 18, MATT); v.add_child(t)
	_knopf(v, "Neue Runde (andere Beute)", func() -> void: _pausiere(false); get_tree().reload_current_scene())
	_knopf(v, "Spiel beenden", func() -> void: Einstellungen.speichern(); get_tree().quit())
func _knopf(v: Control, t: String, k: Callable) -> void:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.pressed.connect(k); v.add_child(b)
func _regler(v: Control, t: String, a: float, b: float, w: float, k: Callable) -> void:
	var h := HBoxContainer.new(); h.custom_minimum_size.y = 44; v.add_child(h); var l := _text(t); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l)
	var s := HSlider.new(); s.min_value = a; s.max_value = b; s.step = 0.01; s.value = w; s.custom_minimum_size.x = 260; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.value_changed.connect(k); h.add_child(s)
func _pausiere(an: bool) -> void:
	_pause.visible = an; _hilfe.visible = not an; get_tree().paused = an
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if an else Input.MOUSE_MODE_CAPTURED
	if not an: Einstellungen.speichern()

func _input(e: InputEvent) -> void:
	if e.is_action_pressed("pause"):
		if _rucksack.visible: schliesse()
		else: _pausiere(not _pause.visible)
	elif _pause.visible: return
	elif e.is_action_pressed("rucksack"):
		if _rucksack.visible: schliesse()
		else: oeffne_rucksack()
	elif _rucksack.visible and e.is_action_pressed("alles"): _nimm_alles()
	elif _rucksack.visible and e.is_action_pressed("benutzen"): schliesse()
	else: return
	get_viewport().set_input_as_handled()

func _notification(was: int) -> void:
	if was == NOTIFICATION_APPLICATION_FOCUS_OUT and sp and not _rucksack.visible and DisplayServer.get_name() != "headless" and not OS.has_environment("SPIEL_TEST"): _pausiere(true)
