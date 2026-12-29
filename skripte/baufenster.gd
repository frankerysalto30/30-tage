class_name Baufenster
extends HBoxContainer
## Inhalt des Fensters fuer Bauen und Herstellen: links Kacheln mit Bildern, rechts was es kostet und kann.

const BAUEN := {
	"Zum Überleben": [&"feuertonne", &"schlafplatz", &"kochstelle", &"lagerkiste", &"werkbank", &"generator"],
	"Schutz und Fallen": [&"windschutz", &"holzwand", &"barrikade", &"alarm", &"nagelbrett"],
	"Licht und Gemütlichkeit": [&"laterne", &"lichterkette", &"radio_lager", &"teppich", &"sessel", &"dartscheibe"],
}
var sp: Spieler
var hud: CanvasLayer
var herstellen := false
var bank := false
var _karte: VBoxContainer
var gewaehlt: StringName = &""
var _felder := {}

func _init(s: Spieler, h: CanvasLayer, herstellen_: bool) -> void:
	sp = s; hud = h; herstellen = herstellen_; bank = sp.bauen.werkbank(); add_theme_constant_override("separation", 30)
	var sc := ScrollContainer.new(); sc.custom_minimum_size = Vector2(5 * 150 + 4 * 10 + 16, 690); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; add_child(sc)
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 10); sc.add_child(v)
	var gruppen := BAUEN
	if herstellen:
		var hand := Bauwerk.REZEPTE.keys().filter(func(p: StringName) -> bool: return Bauwerk.REZEPTE[p].size() < 4); var rest := Bauwerk.REZEPTE.keys().filter(func(p: StringName) -> bool: return not p in hand)
		gruppen = {"Von Hand": hand, "An der Werkbank" + ("" if bank else "   (keine in der Nähe, erst unter Bauen aufstellen)"): rest}
	for g: String in gruppen:
		v.add_child(Bedien.text(g, 18, Bedien.MATT)); var r := GridContainer.new(); r.columns = 5; r.add_theme_constant_override("h_separation", 10); r.add_theme_constant_override("v_separation", 10); v.add_child(r)
		for p: StringName in gruppen[g]: r.add_child(_feld(p))
	_karte = VBoxContainer.new(); _karte.custom_minimum_size.x = 430; _karte.add_theme_constant_override("separation", 12); add_child(_karte)
	zeige(sp.bauen.vorgemerkt if _felder.has(sp.bauen.vorgemerkt) else _felder.keys()[0])

func kosten(p: StringName) -> Dictionary: return Bauwerk.REZEPTE[p][0] if herstellen else sp.bauen.preis(Bauwerk.PLAENE[p].kosten)
func erlaubt(p: StringName) -> bool: return not herstellen or bank or Bauwerk.REZEPTE[p].size() < 4
func geht(p: StringName) -> bool: return erlaubt(p) and sp.bauen.reicht(kosten(p))
func name_(p: StringName) -> String: return Beute.daten(p).name if herstellen else Bauwerk.PLAENE[p].name
func bild(p: StringName) -> Texture2D: return load("res://texturen/symbole/%s%s.png" % ["" if herstellen else "bau_", p])

func _feld(p: StringName) -> Button:
	var b := Button.new(); b.custom_minimum_size = Vector2(150, 136); b.focus_mode = Control.FOCUS_NONE; var ja := geht(p); _felder[p] = b
	var i := TextureRect.new(); i.texture = bild(p); i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.position = Vector2(31, 6); i.size = Vector2(88, 88); i.mouse_filter = Control.MOUSE_FILTER_IGNORE; i.modulate = Color.WHITE if ja else Color(0.55, 0.58, 0.62, 0.5); b.add_child(i)
	var t := Bedien.text(name_(p), 16, Bedien.HELL if ja else Bedien.MATT); t.position = Vector2(4, 95); t.size = Vector2(142, 40); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.add_theme_constant_override("line_spacing", -3); b.add_child(t)
	if ja: var u := ColorRect.new(); u.color = Rucksackfenster.GRUEN; u.position = Vector2(0, 133); u.size = Vector2(150, 3); u.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(u)
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseMotion and e.relative != Vector2.ZERO and p != gewaehlt: zeige(p)
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			_merke(p)
			b.accept_event())
	b.pressed.connect(func() -> void: zeige(p); los(p)); return b

func los(p: StringName) -> void:
	if not geht(p): hud.meldung("Dafür brauchst du eine Werkbank in der Nähe." if not erlaubt(p) else "Dir fehlt noch Material."); return
	hud.schliesse()
	if herstellen: sp.bauen.herstellen(p); hud.oeffne_bau(true, p)
	else: sp.bauen.waehle(p)

func _merke(p: StringName) -> void:
	sp.bauen.vormerken(&"" if p == sp.bauen.vorgemerkt else p)
	sp.ton("klick", -12)
	zeige(p)

func zeige(p: StringName) -> void:
	gewaehlt = p
	for a: StringName in _felder:
		var feld: Button = _felder[a]
		if a == sp.bauen.vorgemerkt or a == p:
			var stil := Bedien.tafel(0)
			stil.bg_color = Color(Bedien.EIS, 0.12)
			stil.border_color = Bedien.GELB if a == sp.bauen.vorgemerkt else Bedien.EIS
			stil.set_border_width_all(2)
			feld.add_theme_stylebox_override("normal", stil)
		else: feld.remove_theme_stylebox_override("normal")
	for k in _karte.get_children(): _karte.remove_child(k); k.queue_free()
	var i := TextureRect.new(); i.texture = bild(p); i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = Vector2(158, 158); _karte.add_child(i)
	_karte.add_child(Bedien.text(name_(p), 30))
	var t := Bedien.text(Bauwerk.REZEPTE[p][2] if herstellen else Bauwerk.PLAENE[p].info, 19, Bedien.MATT); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _karte.add_child(t)
	_karte.add_child(Bedien.text("Du brauchst", 18, Bedien.GELB)); var k := kosten(p)
	for a: StringName in k:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); _karte.add_child(h); h.add_child(Rucksackfenster.bild(a, 52)); var n := Bedien.text(Beute.daten(a).name, 21); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL; n.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(n)
		var da: int = sp.bauen.vorhanden(a); var z := Bedien.text("%d von %d" % [mini(da, 99), k[a]], 21, Rucksackfenster.GRUEN if da >= k[a] else Rucksackfenster.ROT); z.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(z)
	if not erlaubt(p): _karte.add_child(Bedien.text("Geht nur an einer Werkbank.", 19, Rucksackfenster.ROT))
	var b := Bedien.knopf(_karte, "Herstellen" if herstellen else "Bauen", los.bind(p)); b.disabled = not geht(p); b.alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_theme_font_size_override("font_size", 25); b.focus_mode = Control.FOCUS_NONE

	var aktiv := p == sp.bauen.vorgemerkt
	var merk := Bedien.knopf(_karte, "Von der Liste nehmen" if aktiv else "Materialsuche starten", _merke.bind(p))
	merk.focus_mode = Control.FOCUS_NONE
	merk.alignment = HORIZONTAL_ALIGNMENT_CENTER
	merk.add_theme_color_override("font_color", Bedien.GELB if aktiv else Bedien.EIS)
	_karte.add_child(Bedien.text("Auch per Rechtsklick auf das Bild", 16, Bedien.MATT))
