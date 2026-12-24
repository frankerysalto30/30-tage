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
var _zeile2: Control
var _hinweis2: Label
var _werte := {}
var _uhr: Label
var _grad: Label
var _ziele: Array = []
var _frost: ShaderMaterial
var _bau: Control
var _bauliste: VBoxContainer
var _schwarz: ColorRect
var _schwarz_uhr: Label
var _ende: Control
var _ende_v: VBoxContainer

func einrichten(s: Spieler) -> void:
	sp = s
	process_mode = Node.PROCESS_MODE_ALWAYS
	_wurzel = Control.new(); _wurzel.set_anchors_preset(Control.PRESET_FULL_RECT); _wurzel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wurzel.theme = _thema(); add_child(_wurzel)
	_punkt = Control.new(); _punkt.set_anchors_preset(Control.PRESET_CENTER); _punkt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_punkt.draw.connect(_zeichne_punkt); _wurzel.add_child(_punkt)
	var fr := ColorRect.new(); fr.set_anchors_preset(Control.PRESET_FULL_RECT); fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frost = ShaderMaterial.new(); _frost.shader = load("res://materialien/frost.gdshader"); _frost.set_shader_parameter("rauschen", load("res://texturen/rauschen.png")); fr.material = _frost; _wurzel.add_child(fr); _wurzel.move_child(fr, 0)
	var hv := VBoxContainer.new(); hv.set_anchors_and_offsets_preset(Control.PRESET_CENTER); hv.position.y += 54; hv.grow_horizontal = Control.GROW_DIRECTION_BOTH; hv.mouse_filter = Control.MOUSE_FILTER_IGNORE; hv.add_theme_constant_override("separation", 10); _wurzel.add_child(hv)
	var e := _hinweiszeile("E"); hv.add_child(e[0]); _hzeile = e[0]; _taste = e[1]; _hinweis = e[2]
	var x := _hinweiszeile("X"); hv.add_child(x[0]); _zeile2 = x[0]; _hinweis2 = x[2]; _zeile2.visible = false
	_meldung = _text("", 24); _schatten(_meldung); _meldung.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_meldung.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _meldung.offset_top = -190; _meldung.offset_bottom = -140; _meldung.modulate.a = 0; _wurzel.add_child(_meldung)
	_hilfe = _text("WASD  Laufen     Umschalt  Rennen     Strg  Ducken     E  Benutzen     X  Zerlegen     B  Bauen     Tab  Rucksack     Esc  Pause", 20, HELL); _schatten(_hilfe)
	_hilfe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _hilfe.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _hilfe.offset_left = 470; _hilfe.offset_right = -48; _hilfe.offset_top = -80; _hilfe.offset_bottom = -44; _wurzel.add_child(_hilfe)
	create_tween().tween_property(_hilfe, "modulate:a", 0.0, 2.0).set_delay(14.0)
	_baue_werte(); _baue_ziele(); _baue_rucksack(); _baue_baumenue(); _baue_schwarz(); _baue_ende(); _baue_pause()
	sp.inventar.geaendert.connect(_fuelle)
	sp.welt.morgen.connect(func() -> void: if sp.lebt: ende.call_deferred(true))
	sp.welt.strom_weg.connect(func() -> void: meldung("Die Notbeleuchtung ist ausgefallen."))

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

func _hinweiszeile(t: String) -> Array:
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 12); h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var k := _text(t, 22, Color(0.05, 0.05, 0.05)); var tb := StyleBoxFlat.new(); tb.bg_color = HELL; tb.set_corner_radius_all(3); tb.content_margin_left = 10; tb.content_margin_right = 10
	k.add_theme_stylebox_override("normal", tb); h.add_child(k)
	var l := _text("", 24); _schatten(l); h.add_child(l)
	return [h, k, l]

## Ein "!" am Anfang heisst: geht gerade nicht (Taste ausgeblendet, Text matt)
func zeige_hinweis(eins: String, zwei: String, anteil: float, halten: bool) -> void:
	_hzeile.visible = eins != ""; _zeile2.visible = zwei != ""
	var geht := not eins.begins_with("!"); _taste.visible = geht
	_hinweis.text = eins.trim_prefix("!") + ("  (halten)" if halten and geht else ""); _hinweis.modulate = Color.WHITE if geht else Color(0.75, 0.75, 0.75)
	var geht2 := not zwei.begins_with("!"); _zeile2.get_child(0).visible = geht2
	_hinweis2.text = zwei.trim_prefix("!") + ("  (halten)" if geht2 else ""); _hinweis2.modulate = Color.WHITE if geht2 else Color(0.75, 0.75, 0.75)
	if _ring != anteil: _ring = anteil; _punkt.queue_redraw()

func zeige_bau() -> void:
	_hzeile.visible = true; _zeile2.visible = false; _taste.visible = false; _hinweis.modulate = Color.WHITE
	_hinweis.text = "Linksklick  Bauen     R oder Mausrad  Drehen     Rechtsklick  Abbrechen"

func meldung(t: String) -> void:
	_meldung.text = t
	if _mtween: _mtween.kill()
	_mtween = create_tween(); _mtween.tween_property(_meldung, "modulate:a", 1.0, 0.12); _mtween.tween_interval(2.4); _mtween.tween_property(_meldung, "modulate:a", 0.0, 0.6)

# ---------- Werte und Ziele ----------
func _baue_werte() -> void:
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); v.grow_vertical = Control.GROW_DIRECTION_BEGIN; v.offset_left = 48; v.offset_bottom = -44; v.offset_top = -44; v.add_theme_constant_override("separation", 7); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; _wurzel.add_child(v)
	_grad = _text("", 20); _schatten(_grad); v.add_child(_grad)
	for w: Array in [["waerme", "Wärme", Color(0.93, 0.55, 0.20)], ["satt", "Sättigung", Color(0.80, 0.74, 0.46)], ["gesundheit", "Gesundheit", Color(0.80, 0.27, 0.23)]]:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(h)
		var l := _text(w[1], 18); l.custom_minimum_size.x = 104; _schatten(l); h.add_child(l)
		var b := _leiste(w[2], 100); b.custom_minimum_size = Vector2(230, 8); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(b); _werte[w[0]] = [b, l]
	_uhr = _text("", 26); _schatten(_uhr); _uhr.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); _uhr.grow_horizontal = Control.GROW_DIRECTION_BEGIN; _uhr.offset_right = -48; _uhr.offset_top = 36; _wurzel.add_child(_uhr)

func _leiste(f: Color, voll: float) -> ProgressBar:
	var p := ProgressBar.new(); p.max_value = voll; p.step = 0.01; p.show_percentage = false; p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g := StyleBoxFlat.new(); g.bg_color = Color(0, 0, 0, 0.55); var b := StyleBoxFlat.new(); b.bg_color = f; p.add_theme_stylebox_override("background", g); p.add_theme_stylebox_override("fill", b); return p

func _baue_ziele() -> void:
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT); v.offset_left = 48; v.offset_top = 36; v.add_theme_constant_override("separation", 5); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; _wurzel.add_child(v)
	var t := _text("Überlebe bis 7 Uhr morgens", 22, GELB); _schatten(t); v.add_child(t)
	var baum := get_tree()
	for z: Array in [
		["Warme Kleidung finden und anziehen", func() -> bool: return not sp.zustand.an.is_empty()],
		["Koffer und Paletten zerlegen (X)", func() -> bool: return sp.zaehler.zerlegt > 0],
		["Feuertonne bauen (B)", func() -> bool: return baum.get_node_count_in_group("feuer") > 0],
		["Feuer anzünden", func() -> bool: return baum.get_nodes_in_group("feuer").any(func(f: Node) -> bool: return f.an)],
		["Schlafplatz bauen, geschützt und nah am Feuer", func() -> bool: return baum.get_node_count_in_group("schlafplatz") > 0]]:
		var l := _text(z[0], 18); _schatten(l); v.add_child(l); _ziele.append([l, z[1], false])

func _process(_dt: float) -> void:
	if sp == null: return
	var z := sp.zustand
	for k: String in _werte:
		var w: float = z.get(k); _werte[k][0].value = w
		_werte[k][1].modulate = Color(1, 0.45, 0.38) if w < 25 and fmod(Time.get_ticks_msec() / 600.0, 2.0) < 1.0 else Color.WHITE
	var pfeil := "steigt" if z.trend > 1 and z.waerme < 100 else ("fällt schnell" if z.trend < -9 else ("fällt" if z.trend < -1 else "hält sich"))
	_grad.text = "Gefühlt %d °C, Wärme %s" % [roundi(z.gefuehlt), pfeil]
	_uhr.text = "Tag %d   %s" % [sp.welt.tag(), sp.welt.uhrzeit()]
	_frost.set_shader_parameter("staerke", clampf((45.0 - z.waerme) / 45.0, 0, 1)); _frost.set_shader_parameter("schaden", clampf((40.0 - z.gesundheit) / 40.0, 0, 1))
	for q: Array in _ziele:
		if not q[2] and q[1].call(): q[2] = true; q[0].text = "✓ " + q[0].text; create_tween().tween_property(q[0], "modulate:a", 0.45, 1.0)

# ---------- Baumenue ----------
func _baue_baumenue() -> void:
	_bau = ColorRect.new(); _bau.color = Color(0, 0, 0, 0.35); _bau.set_anchors_preset(Control.PRESET_FULL_RECT); _bau.visible = false; _wurzel.add_child(_bau)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _bau.add_child(m)
	var a := _kasten(760); a[0].custom_minimum_size.y = 0; m.add_child(a[0]); _bauliste = a[1]

func oeffne_bau() -> void:
	if offen() or not sp.bedienbar: return
	sp.bauen.abbrechen()
	for k in _bauliste.get_children(): _bauliste.remove_child(k); k.queue_free()
	_bauliste.add_child(_text("Bauen", 32))
	for p: StringName in Bauwerk.PLAENE:
		var d: Dictionary = Bauwerk.PLAENE[p]
		var b := Button.new(); b.custom_minimum_size.y = 104; b.focus_mode = Control.FOCUS_NONE; b.disabled = not sp.bauen.reicht(d.kosten)
		b.pressed.connect(func() -> void: schliesse(); sp.bauen.waehle(p)); _bauliste.add_child(b)
		var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_left = 18; v.offset_right = -18; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_theme_constant_override("separation", 2); b.add_child(v)
		var z := HBoxContainer.new(); z.mouse_filter = Control.MOUSE_FILTER_IGNORE; z.add_theme_constant_override("separation", 20); v.add_child(z)
		var t := _text(d.name, 24, MATT if b.disabled else HELL); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; z.add_child(t)
		for s: StringName in d.kosten:
			var da := sp.inventar.anzahl(s); z.add_child(_text("%s %d/%d" % [Beute.daten(s).name, da, d.kosten[s]], 20, Color(0.55, 0.82, 0.55) if da >= d.kosten[s] else Color(0.90, 0.45, 0.36)))
		var i := _text(d.info, 18, MATT); v.add_child(i)
	_bauliste.add_child(_text("Material: X halten bei leeren Koffern, Paletten und (mit Multitool) Sitzbänken.", 18, MATT))
	_bau.visible = true; _maus_frei()

func _maus_frei() -> void:
	sp.bedienbar = false; _hilfe.visible = false; _hzeile.visible = false; _zeile2.visible = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# ---------- Schlafen und Ende ----------
func _baue_schwarz() -> void:
	_schwarz = ColorRect.new(); _schwarz.color = Color(0.004, 0.006, 0.01); _schwarz.set_anchors_preset(Control.PRESET_FULL_RECT); _schwarz.mouse_filter = Control.MOUSE_FILTER_IGNORE; _schwarz.modulate.a = 0; _wurzel.add_child(_schwarz)
	_schwarz_uhr = _text("", 64); _schwarz_uhr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _schwarz_uhr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _schwarz_uhr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _schwarz.add_child(_schwarz_uhr)
func blende(ziel: float, dauer: float) -> void:
	_schwarz_uhr.text = ""
	var t := create_tween(); t.tween_property(_schwarz, "modulate:a", ziel, dauer); await t.finished
func schlaf_uhr(t: String) -> void: _schwarz_uhr.text = t

func _baue_ende() -> void:
	_ende = ColorRect.new(); _ende.color = Color(0.01, 0.015, 0.02, 0.80); _ende.set_anchors_preset(Control.PRESET_FULL_RECT); _ende.visible = false; _wurzel.add_child(_ende)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _ende.add_child(m)
	var a := _kasten(680); a[0].custom_minimum_size.y = 0; m.add_child(a[0]); _ende_v = a[1]
func ende(geschafft: bool) -> void:
	if _ende.visible or not is_inside_tree(): return
	if _rucksack.visible or _bau.visible: schliesse()
	sp.bauen.abbrechen(); _schwarz.modulate.a = 0; _schwarz_uhr.text = ""
	for k in _ende_v.get_children(): _ende_v.remove_child(k); k.queue_free()
	var tag := sp.welt.tag()
	_ende_v.add_child(_text("Tag %d überstanden" % (tag - 1) if geschafft else "Du bist %s" % sp.zustand.grund, 40, GELB if geschafft else HELL))
	var z := sp.zustand
	var t := "%d Koffer durchsucht, %d Dinge zerlegt, %d gebaut, %d Mal gegessen oder getrunken." % [sp.zaehler.koffer, sp.zaehler.zerlegt, sp.zaehler.gebaut, sp.zaehler.gegessen]
	if geschafft: t += "\nWärme %d, Sättigung %d, Gesundheit %d von 100." % [z.waerme, z.satt, z.gesundheit]
	else: t = "Tag %d, %s Uhr.\n" % [tag, sp.welt.uhrzeit()] + t + "\n\n" + _rat()
	var l := _text(t, 21, MATT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _ende_v.add_child(l)
	if geschafft: _knopf(_ende_v, "Weiterspielen", func() -> void: _ende.visible = false; get_tree().paused = false; sp.bedienbar = true; _hilfe.visible = true; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED)
	_knopf(_ende_v, "Neue Runde (andere Beute)", func() -> void: get_tree().paused = false; get_tree().reload_current_scene())
	_ende.visible = true; _maus_frei(); get_tree().paused = true

## Was beim naechsten Versuch helfen wuerde
func _rat() -> String:
	var z := sp.zustand
	if z.grund == "verhungert": return "Tipp: Heb dir Suppe, Kekse und Riegel für den Abend auf."
	if get_tree().get_node_count_in_group("feuer") == 0: return "Tipp: Eine Feuertonne braucht nur 2 Metall, und das steckt in Koffern."
	if not get_tree().get_nodes_in_group("feuer").any(func(f: Node) -> bool: return f.an): return "Tipp: Leg vor der Nacht genug Holz nach. Ein Stück brennt gut anderthalb Stunden."
	if z.an.size() < 2: return "Tipp: Jacke und Pullover lassen sich zusammen tragen."
	return "Tipp: In einer Ecke mit Windschutz kommt viel mehr Wärme an."

func offen() -> bool: return _rucksack.visible or _bau.visible or _ende.visible or _pause.visible

# ---------- Rucksack ----------
func _kasten(breite: float) -> Array:
	var p := PanelContainer.new(); var b := StyleBoxFlat.new(); b.bg_color = GRUND; b.set_corner_radius_all(4); b.set_content_margin_all(26); p.add_theme_stylebox_override("panel", b); p.custom_minimum_size = Vector2(breite, 720)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	return [p, v]

func _baue_rucksack() -> void:
	_rucksack = ColorRect.new(); _rucksack.color = Color(0, 0, 0, 0.35); _rucksack.set_anchors_preset(Control.PRESET_FULL_RECT); _rucksack.visible = false; _wurzel.add_child(_rucksack)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _rucksack.add_child(m)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); m.add_child(h)
	var a := _kasten(700); h.add_child(a[0]); var v: VBoxContainer = a[1]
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

func _zeile(art: StringName, anzahl: int, klick: Callable, knopf := "", tat := Callable()) -> Button:
	var d := Beute.daten(art)
	var b := Button.new(); b.custom_minimum_size.y = 78; b.focus_mode = Control.FOCUS_NONE; b.pressed.connect(klick)
	var h := HBoxContainer.new(); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 8; h.offset_right = -16; h.add_theme_constant_override("separation", 14); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h)
	var i := TextureRect.new(); i.texture = Beute.symbol(art); i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = Vector2(72, 72); i.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(i)
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 0); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(v)
	v.add_child(_text(d.name + ("  × %d" % anzahl if anzahl > 1 else ""), 22)); v.add_child(_text(d.info, 17, MATT))
	if anzahl > 0: h.add_child(_text(Beute.kg(d.kg * anzahl), 19, MATT))
	if knopf != "":
		var n := Button.new(); n.text = knopf; n.focus_mode = Control.FOCUS_NONE; n.size_flags_vertical = Control.SIZE_SHRINK_CENTER; n.add_theme_font_size_override("font_size", 18); n.add_theme_color_override("font_color", GELB); n.pressed.connect(tat); h.add_child(n)
	return b

func _fuelle() -> void:
	if not _rucksack.visible: return
	for l in [_links, _rechts]:
		for k in l.get_children(): l.remove_child(k); k.queue_free()
	var zahl := {}
	for a in sp.inventar.inhalt: zahl[a] = zahl.get(a, 0) + 1
	for a: StringName in zahl: _links.add_child(_zeile(a, zahl[a], _raus.bind(a), Beute.daten(a).get("nutzen", ""), _nutze.bind(a)))
	for a in sp.zustand.an: _links.add_child(_zeile(a, 0, func() -> void: pass, "Ausziehen", _aus.bind(a)))
	if zahl.is_empty() and sp.zustand.an.is_empty(): _links.add_child(_text("Noch leer.", 20, MATT))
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
func _nutze(a: StringName) -> void: sp.nutze(a); _fuelle()
func _aus(a: StringName) -> void: sp.ausziehen(a); _fuelle()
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
	if offen() or sp.schlaeft or not sp.lebt: return
	sp.bauen.abbrechen(); koffer = k; _rucksack.visible = true; _maus_frei(); _fuelle()
func schliesse() -> void:
	_rucksack.visible = false; _bau.visible = false; _hilfe.visible = true; koffer = null; sp.bedienbar = true; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# ---------- Pause ----------
func _baue_pause() -> void:
	_pause = ColorRect.new(); _pause.color = Color(0.01, 0.015, 0.02, 0.72); _pause.set_anchors_preset(Control.PRESET_FULL_RECT); _pause.visible = false; _wurzel.add_child(_pause)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _pause.add_child(m)
	var a := _kasten(640); a[0].custom_minimum_size.y = 0; m.add_child(a[0]); var v: VBoxContainer = a[1]
	v.add_child(_text("Pause", 36)); v.add_child(_text("Version %s" % ProjectSettings.get_setting("application/config/version", "lokal"), 17, MATT))
	_knopf(v, "Weiter", func() -> void: _pausiere(false))
	_regler(v, "Mausempfindlichkeit", 0.2, 3.0, Einstellungen.maus, func(w: float) -> void: Einstellungen.maus = w)
	_regler(v, "Lautstärke", 0.0, 1.0, Einstellungen.laut, func(w: float) -> void: Einstellungen.laut = w; Einstellungen.anwenden())
	var h := HBoxContainer.new(); h.custom_minimum_size.y = 48; v.add_child(h); var l := _text("Grafik"); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l)
	var gr := ButtonGroup.new()
	for i in 3:
		var b := Button.new(); b.text = Einstellungen.STUFEN[i]; b.toggle_mode = true; b.button_group = gr; b.button_pressed = i == Einstellungen.stufe; b.add_theme_color_override("font_pressed_color", GELB)
		b.pressed.connect(func() -> void: Einstellungen.stufe = i; Einstellungen.anwenden()); h.add_child(b)
	var f := CheckButton.new(); f.text = "Vollbild"; f.button_pressed = Einstellungen.vollbild; f.toggled.connect(func(w: bool) -> void: Einstellungen.vollbild = w; Einstellungen.anwenden()); v.add_child(f)
	var t := _text("WASD Laufen · Umschalt Rennen · Strg Ducken · Leertaste Springen\nE Benutzen · Tab Rucksack · F Taschenlampe\nX Zerlegen · B Bauen", 18, MATT); v.add_child(t)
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
	if _ende.visible or not is_inside_tree(): return
	if e.is_action_pressed("pause"):
		if _rucksack.visible or _bau.visible: schliesse()
		elif sp.bauen.plan != &"": sp.bauen.abbrechen()
		else: _pausiere(not _pause.visible)
	elif _pause.visible: return
	elif sp.schlaeft: return
	elif e.is_action_pressed("bauen"):
		if _bau.visible: schliesse()
		else: oeffne_bau()
	elif e.is_action_pressed("rucksack"):
		if _rucksack.visible or _bau.visible: schliesse()
		else: oeffne_rucksack()
	elif _rucksack.visible and e.is_action_pressed("alles"): _nimm_alles()
	elif _rucksack.visible and e.is_action_pressed("benutzen"): schliesse()
	else: return
	get_viewport().set_input_as_handled()

func _notification(was: int) -> void:
	if was == NOTIFICATION_APPLICATION_FOCUS_OUT and sp and _pause and not offen() and DisplayServer.get_name() != "headless" and not OS.has_environment("SPIEL_TEST"): _pausiere(true)
