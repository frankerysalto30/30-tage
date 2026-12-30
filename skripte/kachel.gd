class_name Kachel
extends Panel
## Eine Kachel im Rucksack, in einer Kiste, auf einem Kleiderfeld oder auf einem Schnellplatz.
## Zeichnet sich selbst und meldet Klicks, Ziehen und Fallenlassen an das Rucksackfenster.

const LEER := Color("132433cc")
const VOLL := Color("253948f5")
var fenster: Rucksackfenster
var bereich: StringName          # rucksack, kiste, tracht, leiste
var index := 0
var art: StringName = &""
var zahl := 0
var zusatz := ""                 # kleine Schrift oben links, z. B. die Taste
var pfeil := 0                   # 1 = besser als das Getragene, -1 = schlechter
var gesucht := false
var gemerkt := false
var matt := false                # gerade nicht da (Schnellplatz) oder leeres Kleiderfeld
var _ueber := false
var _ziel := false
var _gedrueckt := false
var _still: StyleBoxFlat

func _init(f: Rucksackfenster, wo: StringName, i: int, gr := 88.0) -> void:
	fenster = f; bereich = wo; index = i; custom_minimum_size = Vector2(gr, gr); mouse_filter = Control.MOUSE_FILTER_STOP; texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_still = StyleBoxFlat.new(); _still.set_corner_radius_all(4); add_theme_stylebox_override("panel", _still)
	mouse_entered.connect(func() -> void: _ueber = true; fenster.ueber(self); _malen()); mouse_exited.connect(func() -> void: _ueber = false; _gedrueckt = false; fenster.ueber(null); _malen())
	_malen()

func setze(a: StringName, n: int) -> void: art = a; zahl = n; _malen()
func _malen() -> void:
	_still.bg_color = Color(1, 1, 1, 0.17) if _ueber and art != &"" else (VOLL if art != &"" else LEER)
	_still.set_border_width_all(2 if _ziel else 1); _still.border_width_bottom = 3 if art != &"" and not matt else (2 if _ziel else 1)
	_still.border_color = Bedien.GELB if _ziel or (_ueber and art != &"") else (Bedien.EIS if gesucht else Color("415765") if art != &"" and not matt else Color(1, 1, 1, 0.09))
	queue_redraw()

func _draw() -> void:
	var s := get_theme_default_font(); var g := minf(size.x, size.y)
	if art != &"":
		var rand := g * 0.09; draw_texture_rect(Beute.symbol(art), Rect2((size.x - g) / 2 + rand, rand + (4.0 if bereich == &"tracht" else 0.0), g - 2 * rand, g - 2 * rand), false, Color(0.45, 0.5, 0.55, 0.35) if matt else Color.WHITE)
	if zusatz: draw_string_outline(s, Vector2(6, 17), zusatz, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color(0, 0, 0, 0.7)); draw_string(s, Vector2(6, 17), zusatz, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Bedien.MATT if bereich != &"rucksack" else Bedien.GELB)
	if art == &"" or matt: return
	if zahl > 1: draw_string_outline(s, Vector2(0, g - 8), str(zahl), HORIZONTAL_ALIGNMENT_RIGHT, g - 7, 18, 6, Color(0, 0, 0, 0.8)); draw_string(s, Vector2(0, g - 8), str(zahl), HORIZONTAL_ALIGNMENT_RIGHT, g - 7, 18, Bedien.HELL)
	if pfeil != 0:
		var m := Vector2(g - 13, 13); var h := 6.0 * pfeil; draw_colored_polygon([m + Vector2(0, -h), m + Vector2(6.5, h * 0.7), m + Vector2(-6.5, h * 0.7)], Rucksackfenster.GRUEN if pfeil > 0 else Rucksackfenster.ROT)
	if gesucht:
		var punkt := Vector2(g - 12, 12)
		draw_circle(punkt, 10, Bedien.GRUND, true, -1, true)
		draw_arc(punkt - Vector2(1, 1), 4, 0, TAU, 18, Bedien.EIS, 2, true)
		draw_line(punkt + Vector2(2, 2), punkt + Vector2(6, 6), Bedien.EIS, 2, true)
	if gemerkt: draw_circle(Vector2(12, g - 14), 4.5, Bedien.GELB, true, -1, true)

func _gui_input(e: InputEvent) -> void:
	if not e is InputEventMouseButton: return
	var b := e as InputEventMouseButton
	if b.button_index == MOUSE_BUTTON_LEFT:
		if b.pressed:
			_gedrueckt = true
			if b.double_click: _gedrueckt = false; fenster.doppelt(self)
		elif _gedrueckt: _gedrueckt = false; fenster.klick(self, b.shift_pressed or b.ctrl_pressed)
		accept_event()
	elif b.pressed and b.button_index == MOUSE_BUTTON_RIGHT: fenster.auswahl(self); accept_event()
	elif b.pressed and b.button_index == MOUSE_BUTTON_MIDDLE: fenster.merke(self); accept_event()

# ---------- Ziehen ----------
func _get_drag_data(_p: Vector2) -> Variant:
	if art == &"" or bereich == &"tracht" and matt: return null
	_gedrueckt = false; var n := 1 if Input.is_key_pressed(KEY_CTRL) else maxi(zahl, 1)
	var v := Control.new(); var i := Rucksackfenster.bild(art, 78); i.position = Vector2(-39, -39); i.modulate.a = 0.9; v.add_child(i); v.z_index = 100
	if n > 1: var l := Bedien.text(str(n), 20); l.position = Vector2(18, 12); l.add_theme_constant_override("outline_size", 6); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8)); v.add_child(l)
	set_drag_preview(v); return {"von": bereich, "i": index, "art": art, "n": n}
func _can_drop_data(_p: Vector2, d: Variant) -> bool:
	var ja: bool = d is Dictionary and d.has("von") and fenster.darf(d, self); if ja != _ziel: _ziel = ja; _malen()
	return ja
func _drop_data(_p: Vector2, d: Variant) -> void: _ziel = false; _malen(); fenster.lege(d, self)
func _notification(was: int) -> void:
	if (was == NOTIFICATION_DRAG_END or was == NOTIFICATION_MOUSE_EXIT) and _ziel: _ziel = false; _malen()
