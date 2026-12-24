class_name Rucksackfenster
extends ColorRect
## Rucksack, Ausruestung und die gerade geoeffnete Kiste.
## Klick = hinueber, Umschalt+Klick = alle davon, Rechtsklick = benutzen, Mittelklick = merken (bleibt immer bei dir).

const SORTEN := ["nach Art", "nach Gewicht", "nach Seltenheit"]
const PLAETZE := [&"muetze", &"jacke", &"pullover", &"weste", &"handschuhe", &"stiefel", &"rucksack"]
const GRUEN := Color(0.50, 0.80, 0.50)
const ROT := Color(0.92, 0.46, 0.36)
static var sorte := 0

var sp: Spieler
var hud: CanvasLayer
var kiste: Behaelter
var _links: VBoxContainer
var _rechts: VBoxContainer
var _rechts_kasten: Control
var _rtitel: Label
var _kopf: Label
var _balken: ProgressBar
var _balken_farbe: StyleBoxFlat
var _tracht: HBoxContainer
var _knopf_sorte: Button
var _knopf_lager: Button
var _knopf_material: Button
var _knopf_alles: Button
var _blatt: VBoxContainer
var _waerme: Label

func einrichten(s: Spieler, h: CanvasLayer) -> void:
	sp = s; hud = h; color = Color(0, 0, 0, 0.45); set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); visible = false
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(m)
	var reihe := HBoxContainer.new(); reihe.add_theme_constant_override("separation", 16); m.add_child(reihe)
	var a := Bedien.kasten(700); reihe.add_child(a[0]); var v: VBoxContainer = a[1]; a[0].custom_minimum_size.y = 860
	var z := HBoxContainer.new(); v.add_child(z); var t := Bedien.text("Rucksack", 32); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; z.add_child(t); _kopf = Bedien.text("", 22, Bedien.MATT); z.add_child(_kopf)
	_balken = ProgressBar.new(); _balken.show_percentage = false; _balken.custom_minimum_size.y = 6; _balken.step = 0.01
	var b1 := StyleBoxFlat.new(); b1.bg_color = Color(1, 1, 1, 0.1); _balken_farbe = StyleBoxFlat.new(); _balken.add_theme_stylebox_override("background", b1); _balken.add_theme_stylebox_override("fill", _balken_farbe); v.add_child(_balken)
	_tracht = HBoxContainer.new(); _tracht.add_theme_constant_override("separation", 6); v.add_child(_tracht)
	_waerme = Bedien.text("", 17, Bedien.MATT); v.add_child(_waerme)
	_links = _liste(v)
	var k := HBoxContainer.new(); k.add_theme_constant_override("separation", 8); v.add_child(k)
	_knopf_sorte = _klein(k, "", func() -> void: sorte = (sorte + 1) % 3; fuelle())
	_klein(k, "Gleiches in Kisten legen  (Q)", func() -> void: sp.einlagern())
	var c := Bedien.kasten(600); reihe.add_child(c[0]); _rechts_kasten = c[0]; var w: VBoxContainer = c[1]; c[0].custom_minimum_size.y = 860
	_rtitel = Bedien.text("", 32); w.add_child(_rtitel); _rechts = _liste(w)
	var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 8); w.add_child(r)
	_knopf_alles = _klein(r, "Alles nehmen  (R)", nimm_alles)
	_knopf_lager = _klein(r, "Gleiches ablegen  (Q)", func() -> void: sp.einlagern_in(kiste))
	_knopf_material = _klein(r, "Baumaterial ablegen", func() -> void: sp.einlagern_in(kiste, 4))
	# Was gerade unter der Maus liegt
	var d := Bedien.kasten(400); d[0].custom_minimum_size.y = 860; reihe.add_child(d[0]); _blatt = d[1]
	var hilfe := Bedien.text("Klick  Hinüberlegen     Umschalt + Klick  Alle davon     Rechtsklick  Benutzen     Mittelklick  Merken: bleibt immer im Rucksack", 18, Bedien.MATT)
	hilfe.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); hilfe.offset_top = -56; hilfe.offset_bottom = -26; hilfe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; add_child(hilfe)

func _klein(v: Control, t: String, k: Callable) -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_size_override("font_size", 18); b.pressed.connect(k); v.add_child(b); return b
func _liste(v: VBoxContainer) -> VBoxContainer:
	var s := ScrollContainer.new(); s.size_flags_vertical = Control.SIZE_EXPAND_FILL; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(s)
	var l := VBoxContainer.new(); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_constant_override("separation", 4); s.add_child(l); return l
static func bild(art: StringName, gr: float) -> TextureRect:
	var i := TextureRect.new(); i.texture = Beute.symbol(art); i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = Vector2(gr, gr); i.mouse_filter = Control.MOUSE_FILTER_IGNORE; return i

# ---------- Zeilen ----------
func _zeile(art: StringName, zahl: int, tu: Callable, hier: bool, schuss := 0) -> Button:
	var d := Beute.daten(art); var b := Button.new(); b.custom_minimum_size.y = 58; b.focus_mode = Control.FOCUS_NONE; b.button_mask = MOUSE_BUTTON_MASK_LEFT
	b.pressed.connect(func() -> void: tu.call(art, zahl if Input.is_key_pressed(KEY_SHIFT) or Input.is_key_pressed(KEY_CTRL) else 1))
	b.mouse_entered.connect(_zeige.bind(art))
	if hier: b.gui_input.connect(func(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and e.pressed): return
		if e.button_index == MOUSE_BUTTON_RIGHT and d.has("nutzen"): sp.nutze(art); fuelle()
		elif e.button_index == MOUSE_BUTTON_MIDDLE: (sp.gesperrt.erase(art) if art in sp.gesperrt else sp.gesperrt.append(art)); fuelle())
	var streif := ColorRect.new(); streif.color = Beute.STUFENFARBE[Beute.stufe(art)]; streif.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE); streif.offset_right = 4; streif.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(streif)
	var h := HBoxContainer.new(); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 12; h.offset_right = -12; h.add_theme_constant_override("separation", 12); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h)
	h.add_child(bild(art, 52))
	var n := Bedien.text(d.name + ("  × %d" % zahl if zahl > 1 else ("  × %d" % schuss if schuss else "")), 21); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL; n.clip_text = true; h.add_child(n)
	var zu: PackedStringArray = []
	if hier and art in sp.guertel: zu.append("Taste %d" % [1, 2, 4][sp.guertel.find(art)])
	if hier and sp.aufsaetze.get(art, []): zu.append("+ %d Aufsätze" % sp.aufsaetze[art].size() if sp.aufsaetze[art].size() > 1 else "+ " + Beute.daten(sp.aufsaetze[art][0]).name)
	if hier and art in sp.gesperrt: zu.append("gemerkt")
	if zu: h.add_child(Bedien.text(", ".join(zu), 16, Bedien.GELB))
	if zahl > 0: h.add_child(Bedien.text(Beute.kg(d.kg * zahl), 17, Bedien.MATT))
	if hier and d.has("nutzen"):
		var k := Button.new(); k.text = d.nutzen; k.focus_mode = Control.FOCUS_NONE; k.size_flags_vertical = Control.SIZE_SHRINK_CENTER; k.add_theme_font_size_override("font_size", 17); k.add_theme_color_override("font_color", Bedien.GELB); k.pressed.connect(func() -> void: sp.nutze(art); fuelle()); k.mouse_entered.connect(_zeige.bind(art)); h.add_child(k)
	return b
func _sortiert(l: Array) -> Array:
	var aus := l.duplicate()
	aus.sort_custom(func(a: StringName, b: StringName) -> bool:
		var x := [Beute.gruppe(a), -Beute.stufe(a)]; var y := [Beute.gruppe(b), -Beute.stufe(b)]
		if sorte == 1: x = [-Beute.daten(a).kg]; y = [-Beute.daten(b).kg]
		elif sorte == 2: x = [-Beute.stufe(a), Beute.gruppe(a)]; y = [-Beute.stufe(b), Beute.gruppe(b)]
		x.append(Beute.daten(a).name); y.append(Beute.daten(b).name); return x < y)
	return aus
static func zaehle(l: Array) -> Dictionary:
	var z := {}
	for a: StringName in l: z[a] = z.get(a, 0) + 1
	return z

func fuelle() -> void:
	if not visible: return
	if not is_instance_valid(kiste): kiste = null
	var roll := [(_links.get_parent() as ScrollContainer).scroll_vertical, (_rechts.get_parent() as ScrollContainer).scroll_vertical]
	for l: Node in [_links, _rechts, _tracht]:
		for k in l.get_children(): l.remove_child(k); k.queue_free()
	var zahl := zaehle(sp.inventar.inhalt); var alt := -1
	var alles := zahl.keys(); for a: StringName in sp.patronen: if sp.patronen[a] > 0: alles.append(a)
	for a: StringName in _sortiert(alles):
		if sorte == 0 and Beute.gruppe(a) != alt: alt = Beute.gruppe(a); _links.add_child(Bedien.text(Beute.GRUPPEN[alt], 17, Bedien.MATT))
		_links.add_child(_zeile(a, zahl.get(a, 0), raus, true, 0 if zahl.has(a) else sp.patronen[a]))
	if alles.is_empty(): _links.add_child(Bedien.text("Noch leer.", 20, Bedien.MATT))
	for a: StringName in PLAETZE: _tracht.add_child(_platz(a))
	_waerme.text = "Kleidung wärmt um %s Grad.  Anklicken zieht aus.%s" % [("%.1f" % sp.zustand.kleidung()).trim_suffix(".0").replace(".", ","), "  Weste schluckt 35 % Schaden." if &"weste" in sp.zustand.an else ""]
	var g := sp.inventar.gewicht(); var voll := sp.inventar.max_kg; _balken.max_value = voll; _balken.value = g; _balken_farbe.bg_color = ROT if g > voll * 0.9 else Bedien.GELB
	_kopf.text = "%s / %s" % [Beute.kg(g), Beute.kg(voll).replace(",0", "")]; _knopf_sorte.text = "Sortiert " + SORTEN[sorte]
	_rechts_kasten.visible = kiste != null
	if kiste:
		_rtitel.text = kiste.titel; var da := zaehle(kiste.inhalt)
		for a: StringName in _sortiert(da.keys()): _rechts.add_child(_zeile(a, da[a], rein, false))
		if da.is_empty(): _rechts.add_child(Bedien.text("Leer.", 20, Bedien.MATT))
		_knopf_alles.disabled = da.is_empty(); var lager := kiste.is_in_group("lagerkiste"); _knopf_lager.visible = lager; _knopf_material.visible = lager
	if _blatt.get_child_count() == 0: _hinweise()
	_zurueck.call_deferred(roll)
func _zurueck(r: Array) -> void: (_links.get_parent() as ScrollContainer).scroll_vertical = r[0]; (_rechts.get_parent() as ScrollContainer).scroll_vertical = r[1]
func _platz(a: StringName) -> Button:
	var b := Button.new(); b.custom_minimum_size = Vector2(86, 78); b.focus_mode = Control.FOCUS_NONE; var an := a in sp.zustand.an; b.disabled = not an
	var i := bild(a, 60); i.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); i.offset_top = 6; i.offset_bottom = -22; i.modulate = Color.WHITE if an else Color(0.25, 0.28, 0.3, 0.55); b.add_child(i)
	var t := Bedien.text({&"muetze": "Kopf", &"jacke": "Jacke", &"pullover": "Pullover", &"weste": "Weste", &"handschuhe": "Hände", &"stiefel": "Füße", &"rucksack": "Rücken"}[a], 14, Bedien.HELL if an else Bedien.MATT); t.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); t.offset_top = -22; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_child(t)
	b.pressed.connect(func() -> void: sp.ausziehen(a); fuelle()); b.mouse_entered.connect(_zeige.bind(a)); return b

# ---------- Karteikarte mit Vergleich ----------
func _leere_blatt() -> void:
	for k in _blatt.get_children(): _blatt.remove_child(k); k.queue_free()
func _hinweise() -> void: _blatt.add_child(Bedien.text("Halte die Maus über\netwas, dann steht hier,\nwas es taugt.", 19, Bedien.MATT))
func _zeige(art: StringName) -> void:
	_leere_blatt(); var d := Beute.daten(art); var st := Beute.stufe(art)
	_blatt.add_child(bild(art, 170)); _blatt.add_child(Bedien.text(d.name, 27)); _blatt.add_child(Bedien.text(["Gewöhnlich", "Brauchbar", "Selten", "Sehr selten"][st], 17, Beute.STUFENFARBE[st].lightened(0.15)))
	var i := Bedien.text(d.info, 18, Bedien.MATT); i.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _blatt.add_child(i)
	if Waffen.ist_waffe(art) and not Waffen.ist_wurf(art):
		var w := sp.werte(art) if sp.inventar.hat(art) else Waffen.werte(art); var alt: StringName = sp.guertel[Waffen.platz(art)]; var gleich := alt == art or alt == &"" or not sp.inventar.hat(alt); var v := {} if gleich else sp.werte(alt)
		_blatt.add_child(Bedien.text("Werte" if gleich else "Verglichen mit: " + Beute.daten(alt).name, 17, Bedien.MATT))
		var je := func(x: Dictionary) -> float: return x.schaden * x.get("kugeln", 1)
		_wert("Schaden", je.call(w), je.call(v) if v else NAN, 1, "%d"); _wert("Pro Sekunde", 1 / w.dauer, 1 / v.dauer if v else NAN, 1, "%.1f"); _wert("Reichweite", w.weite, v.weite if v else NAN, 1, "%.1f m" if w.weite < 5 else "%d m"); _wert("Zu hören bis", w.laerm, v.laerm if v else NAN, -1, "%d m")
		if w.has("magazin"): _wert("Magazin", w.magazin, v.magazin if v.has("magazin") else NAN, 1, "%d"); _blatt.add_child(Bedien.text("Braucht: %s" % Beute.daten(w.munition).name, 17, Bedien.MATT))
		if w.has("hinten"): _blatt.add_child(Bedien.text("Von hinten %s × Schaden" % str(w.hinten).trim_suffix(".0").replace(".", ","), 17, GRUEN))
		if w.get("betaeubt", 0) >= 0.6: _blatt.add_child(Bedien.text("Bringt Gegner aus dem Tritt", 17, GRUEN))
		for x: StringName in sp.aufsaetze.get(art, []) if sp.inventar.hat(art) else []: _blatt.add_child(Bedien.text("%s: %s" % [Beute.daten(x).name, Waffen.AUFSAETZE[x].text], 16, Bedien.GELB))
		if sp.inventar.hat(art) and sp.aufsaetze.get(art, []): var b := _klein(_blatt, "Aufsätze abbauen", func() -> void: sp.abbauen(art)); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	elif Waffen.AUFSAETZE.has(art):
		_blatt.add_child(Bedien.text(Waffen.AUFSAETZE[art].text, 18, GRUEN)); for a: StringName in Waffen.AUFSAETZE[art].passt: _blatt.add_child(Bedien.text(("✓ " if sp.inventar.hat(a) else "– ") + Beute.daten(a).name, 17, Bedien.HELL if sp.inventar.hat(a) else Bedien.MATT))
	elif art in Zustand.WARM:
		if Zustand.WARM[art] > 0: _blatt.add_child(Bedien.text("Wärmt um %s Grad" % str(Zustand.WARM[art]).trim_suffix(".0").replace(".", ","), 18, GRUEN))
		if art in sp.zustand.an: _blatt.add_child(Bedien.text("Trägst du gerade.", 17, Bedien.MATT))
	for k: String in d.get("wirkung", {}):
		var n: String = {"satt": "Sättigung", "waerme": "Wärme", "heiss": "Wärme am Feuer", "gesundheit": "Gesundheit"}.get(k, "")
		if n != "": _blatt.add_child(Bedien.text("%s  +%d" % [n, d.wirkung[k]], 18, GRUEN))
	if load("res://skripte/feuertonne.gd").BRENNSTOFF.has(art): _blatt.add_child(Bedien.text("Brennt %s Stunden in der Feuertonne" % str(load("res://skripte/feuertonne.gd").BRENNSTOFF[art]).trim_suffix(".0").replace(".", ","), 17, Bedien.MATT))
	for x: Dictionary in Netz.runde.auftraege.brauchen(art): _blatt.add_child(Bedien.text("Gesucht: " + x.titel, 17, Bedien.GELB))
func _wert(n: String, w: float, v: float, gut: int, form: String) -> void:
	var h := HBoxContainer.new(); _blatt.add_child(h); var l := Bedien.text(n, 18); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l)
	var unter := v if not is_nan(v) else w; var besser := (w - unter) * gut
	if absf(w - unter) > 0.04: h.add_child(Bedien.text(("▲ " if w > unter else "▼ ") + (form % absf(w - unter)).replace(".", ",") + "   ", 17, GRUEN if besser > 0 else ROT))
	h.add_child(Bedien.text((form % w).replace(".", ","), 18))

# ---------- Hin und her ----------
func rein(a: StringName, n := 1) -> void:
	if not is_instance_valid(kiste): return
	var frei := sp.inventar.max_kg - sp.inventar.gewicht(); var kg: float = Beute.daten(a).kg; var geht := n if kg <= 0 else mini(n, int((frei + 0.001) / kg))
	if geht <= 0: hud.meldung("Zu schwer. Leg erst etwas ab."); return
	var l := []; for i in geht: l.append(a)
	Netz.bitte(kiste, "nimm", [l]); sp.ton("nehmen")
func raus(a: StringName, n := 1) -> void:
	if is_instance_valid(kiste) and not Beute.daten(a).has("patronen"):
		var l := []; for i in n: if sp.inventar.weg(a): l.append(a)
		if l: Netz.bitte(kiste, "einlagern", [l]); sp.ton("nehmen")
	else: for i in maxi(n, 1): sp.ablegen(a)
	fuelle()
func nimm_alles() -> void:
	if not is_instance_valid(kiste) or kiste.inhalt.is_empty(): return
	var frei := sp.inventar.max_kg - sp.inventar.gewicht(); var nimm := []; var l: Array = kiste.inhalt.duplicate()
	l.sort_custom(func(a: StringName, b: StringName) -> bool: return Beute.stufe(a) > Beute.stufe(b))   # das Beste zuerst, falls nicht alles passt
	for a: StringName in l: if Beute.daten(a).kg <= frei + 0.001: frei -= Beute.daten(a).kg; nimm.append(a)
	var rest := nimm.size() < l.size(); sp.ton("nehmen")
	if nimm: Netz.bitte(kiste, "nimm", [nimm])
	if rest: fuelle(); hud.meldung("Nicht alles passt. Der Rucksack ist zu schwer.")
	else: hud.schliesse()
func auf(k: Behaelter) -> void:
	kiste = k; if k and not k.geaendert.is_connected(fuelle): k.geaendert.connect(fuelle)
	_leere_blatt(); visible = true; fuelle()
