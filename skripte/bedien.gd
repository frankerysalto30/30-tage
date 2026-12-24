class_name Bedien
extends RefCounted
## Bausteine fuer Menue und Anzeige: Schrift, Knoepfe, Regler.

const HELL := Color(0.91, 0.91, 0.88)
const MATT := Color(0.60, 0.63, 0.65)
const GELB := Color(0.93, 0.72, 0.16)
const GRUND := Color(0.035, 0.042, 0.05, 0.93)

static func thema() -> Theme:
	var t := Theme.new()
	t.default_font = load("res://schriften/Inter-Medium.otf"); t.default_font_size = 22
	for z: Array in [["normal", Color(1, 1, 1, 0.045)], ["hover", Color(1, 1, 1, 0.13)], ["pressed", Color(1, 1, 1, 0.2)], ["disabled", Color(1, 1, 1, 0.02)], ["focus", Color(1, 1, 1, 0)]]:
		var b := StyleBoxFlat.new(); b.bg_color = z[1]; b.set_corner_radius_all(3); b.content_margin_left = 16; b.content_margin_right = 16; b.content_margin_top = 10; b.content_margin_bottom = 10
		if z[0] == "focus": b.set_border_width_all(1); b.border_color = GELB; b.draw_center = false
		t.set_stylebox(z[0], "Button", b)
	t.set_color("font_color", "Button", HELL); t.set_color("font_hover_color", "Button", Color.WHITE); t.set_color("font_disabled_color", "Button", Color(MATT, 0.5))
	return t

static func text(s: String, g := 22, f := HELL) -> Label:
	var l := Label.new(); l.text = s; l.add_theme_font_size_override("font_size", g); l.add_theme_color_override("font_color", f); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
static func kasten(breite: float) -> Array:
	var p := PanelContainer.new(); var b := StyleBoxFlat.new(); b.bg_color = GRUND; b.set_corner_radius_all(4); b.set_content_margin_all(26); p.add_theme_stylebox_override("panel", b); p.custom_minimum_size = Vector2(breite, 720)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	return [p, v]
static func knopf(v: Control, t: String, k: Callable) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.pressed.connect(k); v.add_child(b); return b
static func regler(v: Control, t: String, a: float, b: float, w: float, k: Callable) -> void:
	var h := HBoxContainer.new(); h.custom_minimum_size.y = 44; v.add_child(h); var l := text(t); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l)
	var s := HSlider.new(); s.min_value = a; s.max_value = b; s.step = 0.01; s.value = w; s.custom_minimum_size.x = 260; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.value_changed.connect(k); h.add_child(s)
static func einstellungen(v: Control) -> void:
	regler(v, "Mausempfindlichkeit", 0.2, 3.0, Einstellungen.maus, func(w: float) -> void: Einstellungen.maus = w)
	regler(v, "Lautstärke", 0.0, 1.0, Einstellungen.laut, func(w: float) -> void: Einstellungen.laut = w; Einstellungen.anwenden())
	var h := HBoxContainer.new(); h.custom_minimum_size.y = 48; v.add_child(h); var l := text("Grafik"); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l)
	var gr := ButtonGroup.new()
	for i in 3:
		var b := Button.new(); b.text = Einstellungen.STUFEN[i]; b.toggle_mode = true; b.button_group = gr; b.button_pressed = i == Einstellungen.stufe; b.add_theme_color_override("font_pressed_color", GELB)
		b.pressed.connect(func() -> void: Einstellungen.stufe = i; Einstellungen.anwenden()); h.add_child(b)
	var f := CheckButton.new(); f.text = "Vollbild"; f.button_pressed = Einstellungen.vollbild; f.toggled.connect(func(w: bool) -> void: Einstellungen.vollbild = w; Einstellungen.anwenden()); v.add_child(f)
