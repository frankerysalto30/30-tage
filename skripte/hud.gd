extends CanvasLayer
## Bildschirmanzeige: Fadenkreuz, Hinweise, Rucksack und Pausenmenue.

const HELL := Color(0.91, 0.91, 0.88)
const MATT := Color(0.60, 0.63, 0.65)
const GELB := Color(0.93, 0.72, 0.16)
const GRUND := Color(0.035, 0.042, 0.05, 0.93)

var sp: Spieler
var _punkt: Control
var _hinweis: Label
var _taste: Label
var _hzeile: Control
var _ring := 0.0
var _meldung: Label
var _mtween: Tween
var _hilfe: Label
var _rucksack: Rucksackfenster
var _pause: Control
var _wurzel: Control
var _zeile2: Control
var _hinweis2: Label
var _werte := {}
var _uhr: Label
var _grad: Label
var _ziele: Array = []        # [Zeile, fertig?, war fertig, Text, Zusatz]
var _frost: ShaderMaterial
var _bau: Control
var _bauliste: VBoxContainer
var _schwarz: ColorRect
var _schwarz_uhr: Label
var _ende: Control
var _ende_v: VBoxContainer
var _koop: VBoxContainer
var _fern: Control
var _muni: Label
var _kreuz := 0.0
var _kreuz_kopf := false
var _schaeden: Array = []      # [Richtung, Rest]
var _tagl: Label
var _tagu: Label
var _auge: Control
var _sicht := 0.0
var _boden: Label
var _zielkasten: VBoxContainer
var _zielstufe := 0
var _ort := ""
var _ort_takt := 1.0
var _ort_tween: Tween
var _ortv: VBoxContainer
var _ortl: Label
var _ortu: Label
var _blatt: Control
var _blatt_v: VBoxContainer
var _plan: Control
var _planbild: Control

func einrichten(s: Spieler) -> void:
	sp = s
	process_mode = Node.PROCESS_MODE_ALWAYS
	_wurzel = Control.new(); _wurzel.set_anchors_preset(Control.PRESET_FULL_RECT); _wurzel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wurzel.theme = Bedien.thema(); add_child(_wurzel)
	_punkt = Control.new(); _punkt.set_anchors_preset(Control.PRESET_CENTER); _punkt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_punkt.draw.connect(_zeichne_punkt); _wurzel.add_child(_punkt)
	var fr := ColorRect.new(); fr.set_anchors_preset(Control.PRESET_FULL_RECT); fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frost = ShaderMaterial.new(); _frost.shader = load("res://materialien/frost.gdshader"); _frost.set_shader_parameter("rauschen", load("res://texturen/rauschen.png")); fr.material = _frost; _wurzel.add_child(fr); _wurzel.move_child(fr, 0)
	var hv := VBoxContainer.new(); hv.set_anchors_and_offsets_preset(Control.PRESET_CENTER); hv.position.y += 54; hv.grow_horizontal = Control.GROW_DIRECTION_BOTH; hv.mouse_filter = Control.MOUSE_FILTER_IGNORE; hv.add_theme_constant_override("separation", 10); _wurzel.add_child(hv)
	var e := _hinweiszeile("E"); hv.add_child(e[0]); _hzeile = e[0]; _taste = e[1]; _hinweis = e[2]
	var x := _hinweiszeile("X"); hv.add_child(x[0]); _zeile2 = x[0]; _hinweis2 = x[2]; _zeile2.visible = false
	_meldung = _text("", 24); _schatten(_meldung); _meldung.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_meldung.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _meldung.offset_top = -230; _meldung.offset_bottom = -180; _meldung.modulate.a = 0; _wurzel.add_child(_meldung)
	_hilfe = _text("", 19, HELL); _hilfetext(); _schatten(_hilfe)
	_hilfe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _hilfe.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _hilfe.offset_left = 440; _hilfe.offset_right = -120; _hilfe.offset_top = -156; _hilfe.offset_bottom = -124; _wurzel.add_child(_hilfe)
	create_tween().tween_property(_hilfe, "modulate:a", 0.0, 2.0).set_delay(14.0)
	_baue_wahl(); _baue_werte(); _baue_kampf(); _baue_leiste(); _baue_ziele(); _baue_text(); _baue_rucksack(); _baue_baumenue(); _baue_schwarz(); _baue_ende(); _baue_pause()
	sp.inventar.geaendert.connect(_rucksack.fuelle)
	Profil.neuer_erfolg.connect(_erfolg)
	sp.welt.strom_weg.connect(func() -> void: meldung("Die Notbeleuchtung ist ausgefallen."))

func _text(s: String, g := 22, f := HELL) -> Label: return Bedien.text(s, g, f)
func _schatten(l: Label) -> void:
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.65)); l.add_theme_constant_override("outline_size", 7)

func _zeichne_punkt() -> void:
	if sp and Waffen.ist_schuss(sp.waffe) and sp.bedienbar and not sp.liegt:
		if not sp.zielt():
			var w := 9.0 + sp._streu * 7 + sp.velocity.length() * 2.5
			for r: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: _punkt.draw_line(r * w, r * (w + 9), Color(0, 0, 0, 0.5), 4.0); _punkt.draw_line(r * (w + 1), r * (w + 8), HELL, 2.0)
	if _kreuz > 0:
		var f := Color(1.0, 0.35, 0.25, minf(_kreuz * 4, 1)) if _kreuz_kopf else Color(1, 1, 1, minf(_kreuz * 4, 1))
		for r: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: _punkt.draw_line(r * 7, r * 14, f, 2.5, true)
	for q: Array in _schaeden:
		var d: Vector3 = q[0] - sp.global_position; var w: float = atan2(-d.x, -d.z) - sp._blick.x; _punkt.draw_arc(Vector2.ZERO, 150, -w - PI / 2 - 0.32, -w - PI / 2 + 0.32, 16, Color(0.85, 0.10, 0.06, minf(q[1], 0.85)), 11, true)
	if not (sp and sp.zielt()): _punkt.draw_circle(Vector2.ZERO, 3.4, Color(0, 0, 0, 0.45), true, -1, true); _punkt.draw_circle(Vector2.ZERO, 2.2, HELL, true, -1, true)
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
	var geht := not eins.begins_with("!"); _taste.visible = geht; _taste.text = Einstellungen.taste("benutzen")
	_hinweis.text = eins.trim_prefix("!") + ("  (halten)" if halten and geht else ""); _hinweis.modulate = Color.WHITE if geht else Color(0.75, 0.75, 0.75)
	var geht2 := not zwei.begins_with("!"); _zeile2.get_child(0).visible = geht2; (_zeile2.get_child(0) as Label).text = Einstellungen.taste("zerlegen")
	_hinweis2.text = zwei.trim_prefix("!") + ("  (halten)" if geht2 else ""); _hinweis2.modulate = Color.WHITE if geht2 else Color(0.75, 0.75, 0.75)
	if _ring != anteil: _ring = anteil; _punkt.queue_redraw()

func zeige_bau() -> void:
	_hzeile.visible = true; _zeile2.visible = false; _taste.visible = false; _hinweis.modulate = Color.WHITE
	_hinweis.text = "Linksklick  Bauen     R oder Mausrad  Drehen     Mittelklick  Einrasten %s     Rechtsklick  Abbrechen" % ("aus" if sp.bauen.einrasten else "an")

func meldung(t: String) -> void:
	_meldung.text = t
	if _mtween: _mtween.kill()
	_mtween = create_tween(); _mtween.tween_property(_meldung, "modulate:a", 1.0, 0.12); _mtween.tween_interval(2.4); _mtween.tween_property(_meldung, "modulate:a", 0.0, 0.6)

# ---------- Schnellleiste und Fernglas ----------
var _leiste6: Array = []
var _glas: Control
var _glas_text: Label
var _glas_takt := 0.0
func _baue_leiste() -> void:
	var h := HBoxContainer.new(); h.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); h.grow_horizontal = Control.GROW_DIRECTION_BOTH; h.grow_vertical = Control.GROW_DIRECTION_BEGIN; h.offset_bottom = -34; h.add_theme_constant_override("separation", 8); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; _wurzel.add_child(h)
	for t: String in ["1", "2", "4", "5", "6"]:
		var p := Panel.new(); p.custom_minimum_size = Vector2(74, 74); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; var st := StyleBoxFlat.new(); st.bg_color = Color(0.03, 0.036, 0.043, 0.62); st.set_corner_radius_all(4); st.border_color = GELB; p.add_theme_stylebox_override("panel", st); h.add_child(p)
		var i := TextureRect.new(); i.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(i)
		var k := _text(t, 15, MATT); k.position = Vector2(6, 2); p.add_child(k)
		var z := _text("", 16); _schatten(z); z.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); z.grow_horizontal = Control.GROW_DIRECTION_BEGIN; z.grow_vertical = Control.GROW_DIRECTION_BEGIN; z.offset_right = -6; z.offset_bottom = -3; p.add_child(z); _leiste6.append([p, i, z, st])
	_glas = ColorRect.new(); var gm := ShaderMaterial.new(); gm.shader = load("res://materialien/fernglas.gdshader"); _glas.material = gm; _glas.set_anchors_preset(Control.PRESET_FULL_RECT); _glas.mouse_filter = Control.MOUSE_FILTER_IGNORE; _glas.visible = false; _wurzel.add_child(_glas); _wurzel.move_child(_glas, 0)
	_glas_text = _text("", 24); _schatten(_glas_text); _glas_text.set_anchors_and_offsets_preset(Control.PRESET_CENTER); _glas_text.grow_horizontal = Control.GROW_DIRECTION_BOTH; _glas_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _glas_text.offset_top = 90; _glas.add_child(_glas_text)
func _fuelle_leiste() -> void:
	if not is_inside_tree() or _leiste6.is_empty(): return
	var wurf: StringName = sp.guertel[2]; if not sp.inventar.hat(wurf): wurf = &"molotow" if sp.inventar.hat(&"molotow") else (&"leerflasche" if sp.inventar.hat(&"leerflasche") else &"")
	var l := [sp.guertel[0], sp.guertel[1], wurf, sp.bestes("gesundheit"), sp.bestes("satt")]
	for n in 5:
		var a: StringName = l[n]; if a != &"" and not sp.inventar.hat(a): a = &""
		var q: Array = _leiste6[n]; q[1].texture = Beute.symbol(a) if a != &"" else null; q[0].modulate.a = 1.0 if a != &"" else 0.45
		var zahl := sp.inventar.anzahl(a) if a != &"" else 0; q[2].text = str(zahl) if n >= 2 and zahl > 0 else ""; (q[3] as StyleBoxFlat).set_border_width_all(2 if a != &"" and a == sp.waffe else 0)
func _spaehen(dt: float) -> void:
	var an: bool = sp.spaeht()
	if an != _glas.visible: _glas.visible = an; _punkt.visible = not an; sp.haende.visible = not an
	if not an: return
	(_glas.material as ShaderMaterial).set_shader_parameter("seite", _glas.size.x / maxf(_glas.size.y, 1))
	_glas_takt -= dt; if _glas_takt > 0: return
	_glas_takt = 0.15; var k := sp.kamera.global_position; var beste: Gegner = null; var eng := 0.06
	for g: Gegner in get_tree().get_nodes_in_group("gegner"):
		var zu := g.global_position + Vector3(0, 1.2, 0) - k; var w := (-sp.kamera.global_basis.z).angle_to(zu)
		if w < eng and zu.length() < 90 and not sp.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(k, g.global_position + Vector3(0, 1.4, 0), 33)): eng = w; beste = g
	_glas_text.text = "%s, %s, %d m\n%s" % [beste.bezeichnung(), "unbewaffnet" if beste.waffe == &"faust" else Beute.daten(beste.waffe).name, k.distance_to(beste.global_position), "Hat dich noch nicht bemerkt" if beste.ahnungslos() else "Sucht euch"] if beste else ""

# ---------- Auftraege ----------
var _auftragsbox: VBoxContainer
func _zeige_auftraege() -> void:
	if _auftragsbox == null or Netz.runde == null or Netz.runde.auftraege == null: return
	for k in _auftragsbox.get_children(): _auftragsbox.remove_child(k); k.queue_free()
	var l := Netz.runde.auftraege.laufende() as Array; if l.is_empty(): return
	var t := _text("Aufträge  (%s)" % Einstellungen.taste("auftraege"), 18, GELB); _schatten(t); _auftragsbox.add_child(t)
	for a: StringName in l.slice(0, 5): var z := _text(Netz.runde.auftraege.zeile(a), 17); _schatten(z); _auftragsbox.add_child(z)
func _lies_auftraege() -> void:
	var au: Auftraege = Netz.runde.auftraege; var t := ""
	for a: StringName in au.laufende(): var d: Dictionary = Auftraege.LISTE[a]; t += "%s (%d von %d), für %s\n%s\n\n" % [d.titel, au.zahl(a), d.zahl, d.von, d.text]
	if t == "": t = "Gerade nichts. Marit fragt über Funk nach Hilfe, Karin an ihrem Tisch in der Ladenzeile."
	zeige_text("Aufträge", t.strip_edges(), "%d von %d erledigt" % [au.fertig.size(), Auftraege.LISTE.size()])
func erledigt(titel: String, lohn: String) -> void:
	_ortl.text = titel; _ortu.text = "Erledigt.  " + lohn; sp.ton("funk", -16)
	if _ort_tween: _ort_tween.kill()
	_ort_tween = create_tween(); _ort_tween.tween_property(_ortv, "modulate:a", 1.0, 0.4); _ort_tween.tween_interval(4.0); _ort_tween.tween_property(_ortv, "modulate:a", 0.0, 1.0)

# ---------- Staerken, Figur, Erfolge ----------
var _wahl: Control
var _wahl_v: VBoxContainer
var _wahlhinweis: Label
var _toast: VBoxContainer
var _danach: Array[Callable] = []
func _hilfetext() -> void:
	var l := [["benutzen", "Benutzen"], ["zerlegen", "Zerlegen"], ["bauen", "Bauen"], ["rucksack", "Rucksack"], ["plan", "Karte"], ["fernglas", "Fernglas"], ["auftraege", "Aufträge"], ["wahl", "Figur"]]
	_hilfe.text = "     ".join(l.map(func(q: Array) -> String: return Einstellungen.taste(q[0]) + "  " + q[1])) + "     1 bis 6  Schnellzugriff     Esc  Alle Tasten"
## Fuehrt etwas aus, sobald kein Fenster mehr offen ist
func nachher(k: Callable) -> void: _danach.append(k)
func _baue_wahl() -> void:
	_wahl = ColorRect.new(); _wahl.color = Color(0.01, 0.015, 0.02, 0.62); _wahl.set_anchors_preset(Control.PRESET_FULL_RECT); _wahl.visible = false; _wurzel.add_child(_wahl)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _wahl.add_child(m); var a := _kasten(1180); a[0].custom_minimum_size.y = 0; m.add_child(a[0]); _wahl_v = a[1]
	_wahlhinweis = _text("", 20, GELB); _schatten(_wahlhinweis); _wahlhinweis.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); _wahlhinweis.grow_horizontal = Control.GROW_DIRECTION_BEGIN; _wahlhinweis.offset_right = -48; _wahlhinweis.offset_top = 76; _wurzel.add_child(_wahlhinweis)
	_toast = VBoxContainer.new(); _toast.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); _toast.grow_horizontal = Control.GROW_DIRECTION_BEGIN; _toast.offset_right = -48; _toast.offset_top = 116; _toast.add_theme_constant_override("separation", 10); _toast.mouse_filter = Control.MOUSE_FILTER_IGNORE; _wurzel.add_child(_toast)
func _erfolg(a: StringName) -> void:
	if not is_inside_tree(): return
	var p := PanelContainer.new(); var b := StyleBoxFlat.new(); b.bg_color = GRUND; b.border_color = GELB; b.border_width_left = 4; b.set_content_margin_all(14); b.content_margin_left = 18; p.add_theme_stylebox_override("panel", b); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.custom_minimum_size.x = 380; _toast.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); p.add_child(v); var e: Array = Profil.ERFOLGE[a]; v.add_child(_text("Erfolg   + %d" % e[2], 16, GELB)); v.add_child(_text(e[0], 23)); v.add_child(_text(e[1], 16, MATT)); sp.ton("funk", -20)
	p.modulate.a = 0; var t := create_tween(); t.tween_property(p, "modulate:a", 1.0, 0.4); t.tween_interval(5.0); t.tween_property(p, "modulate:a", 0.0, 1.0); t.tween_callback(p.queue_free)
## Erste Minute: wer bin ich, was ist diesmal anders
func anfang() -> void:
	var d: Dictionary = Figuren.HERKUNFT[sp.herkunft]; var u: Dictionary = Netz.regeln; var t: String = d.text + "\n\n" + d.suche
	if Regeln.UMSTAND.has(u.get("umstand", &"")): t += "\n\nDiesmal: %s. %s" % [Regeln.UMSTAND[u.umstand][0], Regeln.UMSTAND[u.umstand][1]]
	nachher(func() -> void: zeige_text(d.name, t, "%s%s.   %s zeigt deine Figur." % [d.gut, ". " + d.schlecht if d.schlecht else "", Einstellungen.taste("wahl")]))
func oeffne_wahl() -> void:
	if offen() or not sp.bedienbar: return
	for x in _wahl_v.get_children(): _wahl_v.remove_child(x); x.queue_free()
	var d: Dictionary = Figuren.HERKUNFT.get(sp.herkunft, {}); var l := Figuren.auswahl(sp.staerken, hash([sp.herkunft, sp.staerken, Netz.tage, sp.zaehler.get("saat", 0)])) if sp.offene_wahl > 0 else []
	_wahl_v.add_child(_text("Was hast du gelernt?" if l else (d.name if d else "Deine Figur"), 34, GELB))
	if l:
		_wahl_v.add_child(_text("Such dir eine Stärke aus. Sie bleibt bis zum Ende dieser Runde." + ("   Noch %d offen." % sp.offene_wahl if sp.offene_wahl > 1 else ""), 19, MATT)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); _wahl_v.add_child(h)
		for s: StringName in l:
			var q: Array = Figuren.STAERKEN[s]; var b := Button.new(); b.custom_minimum_size = Vector2(364, 190); b.focus_mode = Control.FOCUS_NONE; b.pressed.connect(func() -> void: sp.lerne(s); schliesse(); if sp.offene_wahl > 0: oeffne_wahl()); h.add_child(b)
			var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_theme_constant_override("separation", 10); b.add_child(v); v.add_child(_text(q[0], 26)); var t := _text(q[1], 19, MATT); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(t); var n := sp.staerken.count(s); if q[3] > 1: v.add_child(_text("Stufe %d von %d" % [n + 1, q[3]], 16, GELB))
	if d: var t := _text("%s:  %s%s" % [d.name, d.gut, ".  " + d.schlecht if d.schlecht else ""], 19); _wahl_v.add_child(t)
	var namen := {}; for s: StringName in sp.staerken: namen[s] = namen.get(s, 0) + 1
	for s: StringName in namen: _wahl_v.add_child(_text("%s%s:  %s" % [Figuren.STAERKEN[s][0], "  × %d" % namen[s] if namen[s] > 1 else "", Figuren.STAERKEN[s][1]], 18, MATT))
	if sp.staerken.is_empty() and l.is_empty(): _wahl_v.add_child(_text("Jeden Morgen darfst du dir eine von drei Stärken aussuchen.", 18, MATT))
	if d and sp.zaehler.get("andenken", 0) == 0: var t := _text(d.suche, 18, MATT); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _wahl_v.add_child(t)
	var rt := Regeln.text(Netz.regeln); if rt: _wahl_v.add_child(_text("Diese Runde: " + rt, 18, MATT))
	_wahl_v.add_child(_text("%s oder Esc  Schließen" % Einstellungen.taste("wahl"), 18, MATT)); _wahl.visible = true; _maus_frei()
func oeffne_haendler(t: Besucher) -> void:
	if offen() or not sp.bedienbar: return
	for x in _bauliste.get_children(): _bauliste.remove_child(x); x.queue_free()
	_bauliste.add_child(_text("Der Mann mit dem Schlitten", 32)); _bauliste.add_child(_text("„Ich komme aus Hövik. Zu Fuß. Fragen Sie nicht. Marit weiß es, sie ist sehr böse mit mir.“", 20, MATT)); var l := t.heute()
	for i in l.size():
		var n := {}; for a: StringName in l[i][1]: n[a] = n.get(a, 0) + 1
		var name_ := " und ".join(n.keys().map(func(a: StringName) -> String: return ("%d × " % n[a] if n[a] > 1 else "") + Beute.daten(a).name))
		var q := _bauknopf(name_, l[i][0], "Schon getauscht." if i in t.genutzt else Beute.daten(l[i][1][0]).info, func() -> void:
			var weg := []; for a: StringName in l[i][0]: for j in l[i][0][a]: weg.append(a); sp.inventar.weg(a)
			schliesse(); sp.ton("nehmen"); Netz.bitte(t, "tausche", [i, weg]), l[i][1][0]); q.disabled = q.disabled or i in t.genutzt; _bauliste.add_child(q)
	_bauliste.add_child(_text("Er bleibt nur ein paar Stunden.     E oder Esc  Schließen", 18, MATT)); _bau.visible = true; _maus_frei()

func oeffne_kochen(k: Kochstelle) -> void:
	if offen() or not sp.bedienbar: return
	for x in _bauliste.get_children(): _bauliste.remove_child(x); x.queue_free()
	_bauliste.add_child(_text("Kochen", 32)); _bauliste.add_child(_text("Ein Kessel reicht für alle. Zutaten aus Kisten in der Nähe zählen mit.", 20, MATT))
	for g: StringName in Kochstelle.GERICHTE:
		if not Kochstelle.kennt(sp, g): continue
		var d: Array = Kochstelle.GERICHTE[g]; _bauliste.add_child(_bauknopf("%s   %d ×" % [d[0], d[2]], d[1], "%s, %d Stunden" % [d[6], int(d[5])], func() -> void: schliesse(); k.koche(sp, g), d[1].keys()[0]))
	_bauliste.add_child(_text("E oder Esc  Schließen", 18, MATT)); _bau.visible = true; _maus_frei()

# ---------- Werte und Ziele ----------
func _baue_werte() -> void:
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); v.grow_vertical = Control.GROW_DIRECTION_BEGIN; v.offset_left = 48; v.offset_bottom = -44; v.offset_top = -44; v.add_theme_constant_override("separation", 7); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; _wurzel.add_child(v)
	_grad = _text("", 20); _schatten(_grad); v.add_child(_grad)
	for w: Array in [["waerme", "Wärme", Color(0.93, 0.55, 0.20)], ["satt", "Sättigung", Color(0.80, 0.74, 0.46)], ["gesundheit", "Gesundheit", Color(0.80, 0.27, 0.23)], ["ausdauer", "Ausdauer", Color(0.62, 0.70, 0.74)]]:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(h)
		var l := _text(w[1], 18); l.custom_minimum_size.x = 104; _schatten(l); h.add_child(l)
		var b := _leiste(w[2], 100); b.custom_minimum_size = Vector2(230, 8); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(b); _werte[w[0]] = [b, l]
	_uhr = _text("", 26); _schatten(_uhr); _uhr.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); _uhr.grow_horizontal = Control.GROW_DIRECTION_BEGIN; _uhr.offset_right = -48; _uhr.offset_top = 36; _uhr.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; _wurzel.add_child(_uhr)

## Blick durchs Zielfernrohr
func _zeichne_fern() -> void:
	var g := _fern.size; var m := g / 2; var r := g.y * 0.44; var w := g.length()
	_fern.draw_arc(m, r + w / 2, 0, TAU, 128, Color.BLACK, w)
	for i in 10: _fern.draw_arc(m, r - i * 3.0, 0, TAU, 96, Color(0, 0, 0, 0.5 - i * 0.05), 3.5)
	for v: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN]: _fern.draw_line(m + v * r * 0.36, m + v * r, Color.BLACK, 7.0)
	for v: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN, Vector2.UP]: _fern.draw_line(m + v * 5, m + v * r * (0.36 if v != Vector2.UP else 1.0), Color(0, 0, 0, 0.9), 1.6, true)
	for i in range(1, 4): _fern.draw_line(m + Vector2(-7, i * r * 0.09), m + Vector2(7, i * r * 0.09), Color(0, 0, 0, 0.9), 1.6)
func _baue_kampf() -> void:
	_fern = Control.new(); _fern.set_anchors_preset(Control.PRESET_FULL_RECT); _fern.mouse_filter = Control.MOUSE_FILTER_IGNORE; _fern.visible = false; _fern.draw.connect(_zeichne_fern); _wurzel.add_child(_fern); _wurzel.move_child(_fern, 0)
	_muni = _text("", 34); _schatten(_muni); _muni.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); _muni.grow_horizontal = Control.GROW_DIRECTION_BEGIN; _muni.grow_vertical = Control.GROW_DIRECTION_BEGIN; _muni.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; _muni.offset_right = -48; _muni.offset_bottom = -92; _wurzel.add_child(_muni)
	_auge = Control.new(); _auge.set_anchors_preset(Control.PRESET_CENTER_TOP); _auge.offset_top = 46; _auge.mouse_filter = Control.MOUSE_FILTER_IGNORE; _auge.draw.connect(_zeichne_auge); _wurzel.add_child(_auge)
	_tagl = _text("", 72); _tagu = _text("", 26, MATT)
	for l: Label in [_tagl, _tagu]: _schatten(l); l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); l.grow_horizontal = Control.GROW_DIRECTION_BOTH; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.modulate.a = 0; _wurzel.add_child(l)
	_tagl.offset_top = 190; _tagu.offset_top = 288
	_boden = _text("", 30); _schatten(_boden); _boden.set_anchors_and_offsets_preset(Control.PRESET_CENTER); _boden.grow_horizontal = Control.GROW_DIRECTION_BOTH; _boden.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _boden.offset_top = -120; _boden.visible = false; _wurzel.add_child(_boden)
var _leiste_takt := 0.0
func _kampfanzeige(dt: float) -> void:
	_leiste_takt -= dt; if _leiste_takt <= 0: _leiste_takt = 0.2; _fuelle_leiste()
	var neu := _kreuz > 0 or not _schaeden.is_empty() or Waffen.ist_schuss(sp.waffe) or sp.betaeubt > 0
	_kreuz = maxf(_kreuz - dt, 0)
	for q: Array in _schaeden: q[1] -= dt * 0.8
	_schaeden = _schaeden.filter(func(q: Array) -> bool: return q[1] > 0)
	if neu: _punkt.queue_redraw()
	if Waffen.ist_schuss(sp.waffe): _muni.text = "%d / %d" % [sp.magazin.get(sp.waffe, 0), sp.vorrat()]
	elif Waffen.ist_wurf(sp.waffe): _muni.text = "%d ×" % sp.inventar.anzahl(sp.waffe)
	else: _muni.text = ""
	if _fern.visible != sp.haende.fernrohr(): _fern.visible = not _fern.visible; _punkt.visible = not _fern.visible
	_werte["ausdauer"][0].value = sp.ausdauer; _werte["ausdauer"][0].get_parent().modulate.a = move_toward(_werte["ausdauer"][0].get_parent().modulate.a, 0.0 if sp.ausdauer >= 99.5 else 1.0, dt * 2)
	var s := 0.0
	for g: Gegner in get_tree().get_nodes_in_group("gegner"): if g.global_position.distance_to(sp.global_position) < 32: s = maxf(s, 1.0 if not g.ahnungslos() and g.argwohn >= 1 else g.argwohn * 0.95)
	if absf(s - _sicht) > 0.01 or s > 0: _sicht = s; _auge.queue_redraw()
	if sp.liegt: _boden.text = "Du liegst am Boden.\nEin Mitspieler kann dir aufhelfen.  %d s" % ceili(sp.rest)
## Auge oben in der Mitte: fuellt sich, je mehr dich jemand bemerkt
func _zeichne_auge() -> void:
	if _sicht <= 0.02: return
	var f := Color(0.95, 0.25, 0.18) if _sicht >= 1 else HELL.lerp(GELB, _sicht); f.a = 0.35 + 0.65 * _sicht
	var oben: PackedVector2Array = []; var unten: PackedVector2Array = []
	for i in 21: var x := -26.0 + i * 2.6; oben.append(Vector2(x, -12 * (1 - pow(x / 26, 2)))); unten.append(Vector2(x, 12 * (1 - pow(x / 26, 2))))
	_auge.draw_polyline(oben, f, 2.5, true); _auge.draw_polyline(unten, f, 2.5, true); _auge.draw_circle(Vector2.ZERO, 3 + 5 * _sicht, f, true, -1, true)
func treffer(kopf := false) -> void: _kreuz = 0.35; _kreuz_kopf = kopf; _punkt.queue_redraw()
func getroffen(von: Vector3, _menge: float) -> void: _schaeden.append([von, 1.0]); _punkt.queue_redraw()
func am_boden(an: bool) -> void:
	_boden.visible = an
	if an and _pause.visible: _pausiere(false)
func tot(an: bool) -> void:
	_boden.visible = an; _boden.text = "Du bist tot.\nHalten die anderen bis zum Morgen durch, bist du wieder dabei."
	if an: _punkt.visible = false
	else: _punkt.visible = true; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func neuer_tag(tag: int) -> void:
	_tagl.text = "Tag %d" % tag; _tagu.text = "Der Sturm ist still. Bis 16 Uhr könnt ihr fliegen." if tag == sp.welt.fenster_tag() else ("Noch %d bis zum Auge des Sturms" % (sp.welt.fenster_tag() - tag))
	for l: Label in [_tagl, _tagu]: var t := create_tween(); t.tween_property(l, "modulate:a", 1.0, 0.8).set_delay(0.6); t.tween_interval(3.0); t.tween_property(l, "modulate:a", 0.0, 1.4)

func _leiste(f: Color, voll: float) -> ProgressBar:
	var p := ProgressBar.new(); p.max_value = voll; p.step = 0.01; p.show_percentage = false; p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g := StyleBoxFlat.new(); g.bg_color = Color(0, 0, 0, 0.55); var b := StyleBoxFlat.new(); b.bg_color = f; p.add_theme_stylebox_override("background", g); p.add_theme_stylebox_override("fill", b); return p

func _baue_ziele() -> void:
	_zielkasten = VBoxContainer.new(); var v := _zielkasten; v.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT); v.offset_left = 48; v.offset_top = 36; v.add_theme_constant_override("separation", 5); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; _wurzel.add_child(v)
	_zeige_ziele(0)
## Erst ueberleben lernen, dann die Flucht
func _zeige_ziele(stufe: int) -> void:
	_zielstufe = stufe; _ziele = []; var baum := get_tree(); var liste := []
	for k in _zielkasten.get_children(): _zielkasten.remove_child(k); k.queue_free()
	if stufe == 0: liste = [
		["Warme Kleidung finden und anziehen", func() -> bool: return not sp.zustand.an.is_empty()],
		["Koffer und Paletten zerlegen (%s)" % Einstellungen.taste("zerlegen"), func() -> bool: return sp.zaehler.zerlegt > 0],
		["Feuertonne bauen (%s) und anzünden" % Einstellungen.taste("bauen"), func() -> bool: return baum.get_nodes_in_group("feuer").any(func(f: Node) -> bool: return f.an)],
		["Schlafplatz bauen, geschützt und nah am Feuer", func() -> bool: return baum.get_node_count_in_group("schlafplatz") > 0],
		["Den Funkraum im Dienstgang finden", func() -> bool: return sp.zaehler.get("funk", 0) > 0]]
	else:
		var f: Flugzeug = baum.get_first_node_in_group("flugzeug")
		liste = [["Das Flugzeug in Hangar 2 finden", func() -> bool: return sp.zaehler.get("hangar", 0) > 0]]
		for t: StringName in Flugzeug.TEILE: liste.append([Flugzeug.TEILE[t] + " einbauen", func() -> bool: return t in f.drin])
		liste.append(["Kerosin für %d km" % Flugzeug.ZIEL, func() -> bool: return f.reichweite() >= Flugzeug.ZIEL, func() -> String: return "   (%d km)" % f.reichweite()])
		var ra: Schneeraupe = baum.get_first_node_in_group("raupe")
		if ra and sp.zaehler.get("raupe", 0) > 0: liste.append(["Oder über das Eis: Schneeraupe", func() -> bool: return ra.fertig(), func() -> String: return "   (%d %%, ab Tag %d)" % [roundi(ra.anteil() * 100), Schneeraupe.ab_tag()]])
		liste.append(["Im Auge des Sturms starten", func() -> bool: return false, func() -> String: return "   (Tag %d, 8 bis 16 Uhr)" % sp.welt.fenster_tag()])
	var t := _text("Überlebe den Sturm" if stufe == 0 else "Entkomme mit dem Flugzeug", 22, GELB); _schatten(t); _zielkasten.add_child(t)
	for z: Array in liste: var l := _text(z[0], 18); _schatten(l); _zielkasten.add_child(l); _ziele.append([l, z[1], false, z[0], z[2] if z.size() > 2 else Callable()])
	var luft := Control.new(); luft.custom_minimum_size.y = 8; _zielkasten.add_child(luft); _auftragsbox = VBoxContainer.new(); _auftragsbox.add_theme_constant_override("separation", 5); _auftragsbox.mouse_filter = Control.MOUSE_FILTER_IGNORE; _zielkasten.add_child(_auftragsbox); _zeige_auftraege()
func _pruefe_ziele() -> void:
	for q: Array in _ziele:
		var ja: bool = q[1].call()
		if ja != q[2]: q[2] = ja; create_tween().tween_property(q[0], "modulate:a", 0.45 if ja else 1.0, 1.0)
		q[0].text = ("✓ " if ja else "") + q[3] + (q[4].call() if q[4].is_valid() else "")
	if _zielstufe == 0 and (_ziele.all(func(q: Array) -> bool: return q[2]) or sp.zaehler.get("hangar", 0) > 0 or sp.welt.tag() > 1 and _ziele[4][2]): _zeige_ziele(1)

# ---------- Wo bin ich ----------
var _besucht := {}
func _ortsanzeige(dt: float) -> void:
	_ort_takt -= dt
	if _ort_takt > 0: return
	_ort_takt = 0.4; _pruefe_ziele(); var o: Array = sp.welt.ort(sp.global_position)
	if o[0] == "Hangar": sp.zaehler["hangar"] = 1
	if o[0] == _ort or not Netz.runde.laeuft: return
	var erstes := _ort == ""; _ort = o[0]
	if erstes: return
	_ortl.text = _ort; _ortu.text = "Revier: " + Gegner.GRUPPEN[o[3]].name + (" (Waffenruhe)" if Netz.runde.friede(o[3]) else "") if o[3] != &"" and Netz.runde.revier_lebt(o[3]) else ""
	if _ortu.text == "":
		if sp.welt.frost(_ort): _ortu.text = "Zugefroren. Kisten gehen nur langsam auf"
		elif Welt.LAGE.has(_ort) and not _besucht.has(_ort): _ortu.text = Welt.LAGE[_ort]
	var lang := 6.0 if Welt.LAGE.has(_ort) and not _besucht.has(_ort) else 2.2; _besucht[_ort] = true
	if _ort_tween: _ort_tween.kill()
	_ort_tween = create_tween()
	_ort_tween.tween_property(_ortv, "modulate:a", 1.0, 0.4); _ort_tween.tween_interval(lang); _ort_tween.tween_property(_ortv, "modulate:a", 0.0, 1.0)

# ---------- Texte: Notizen und Funk ----------
func _baue_text() -> void:
	_ortv = VBoxContainer.new(); _ortv.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); _ortv.grow_horizontal = Control.GROW_DIRECTION_BOTH; _ortv.offset_top = 96; _ortv.modulate.a = 0; _ortv.mouse_filter = Control.MOUSE_FILTER_IGNORE; _wurzel.add_child(_ortv)
	_ortl = _text("", 34); _ortu = _text("", 20, Color(0.93, 0.45, 0.30))
	for l: Label in [_ortl, _ortu]: _schatten(l); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _ortv.add_child(l)
	_blatt = ColorRect.new(); _blatt.color = Color(0, 0, 0, 0.45); _blatt.set_anchors_preset(Control.PRESET_FULL_RECT); _blatt.visible = false; _wurzel.add_child(_blatt)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _blatt.add_child(m); var a := _kasten(760); a[0].custom_minimum_size.y = 0; m.add_child(a[0]); _blatt_v = a[1]
	_plan = ColorRect.new(); _plan.color = Color(0.02, 0.026, 0.034, 0.98); _plan.set_anchors_preset(Control.PRESET_FULL_RECT); _plan.visible = false; _wurzel.add_child(_plan)
	_planbild = Control.new(); _planbild.set_anchors_preset(Control.PRESET_FULL_RECT); _planbild.mouse_filter = Control.MOUSE_FILTER_IGNORE; _planbild.draw.connect(_zeichne_plan); _plan.add_child(_planbild)
func zeige_text(titel: String, text: String, unten := "") -> void:
	if offen(): return
	for k in _blatt_v.get_children(): _blatt_v.remove_child(k); k.queue_free()
	_blatt_v.add_child(_text(titel, 30, GELB)); var l := _text(text, 24); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_constant_override("line_spacing", 7); _blatt_v.add_child(l)
	if unten: _blatt_v.add_child(_text(unten, 18, MATT))
	_blatt_v.add_child(_text("E oder Esc  Schließen", 18, MATT)); _blatt.visible = true; _maus_frei()

# ---------- Lageplan ----------
func _zeichne_plan() -> void:
	var m := minf(_planbild.size.x / 116.0, (_planbild.size.y - 150) / 104.0); var mitte := Vector2(_planbild.size.x / 2 + 2 * m, 100 + 65 * m)
	var auf := func(x: float, z: float) -> Vector2: return mitte + Vector2(x, z) * m
	var s := _wurzel.theme.default_font; _planbild.draw_string(s, Vector2(60, 66), "Lageplan", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, HELL)
	_planbild.draw_rect(Rect2(auf.call(-60, -60), Vector2(110, 51) * m), Color(0.55, 0.68, 0.8, 0.08)); _planbild.draw_string(s, auf.call(-14, -52), "Vorfeld", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, MATT)
	var eben := Welt.ORTE.filter(func(o: Array) -> bool: return not o[0] in ["Gepäckkeller", "Lounge"])
	for i in range(eben.size() - 1, -1, -1):
		var o: Array = eben[i]; var b: AABB = o[1]; var q := Rect2(auf.call(b.position.x, b.position.z), Vector2(b.size.x, b.size.z) * m).grow(-2); var fremd: bool = o[3] != &"" and Netz.runde.revier_lebt(o[3])
		_planbild.draw_rect(q, Color(0.05, 0.065, 0.08)); _planbild.draw_rect(q, Color(0.75, 0.25, 0.15, 0.22) if fremd else Color(0.8, 0.85, 0.9, 0.10)); _planbild.draw_rect(q, Color(0.85, 0.88, 0.9, 0.55), false, 2.0)
		if sp.welt.frost(o[0]): _planbild.draw_rect(q, Color(0.55, 0.78, 1.0, 0.22)); _planbild.draw_string(s, q.position + Vector2(6, q.size.y - 8), "zugefroren", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.65, 0.85, 1.0))
	# Keller, Lounge und Kabine liegen darunter oder darueber
	var hier: String = sp.welt.ort(sp.global_position)[0]; var tief := Color(0.45, 0.75, 1.0)
	for r: Array in Welt.KELLERPLAN: _planbild.draw_rect(Rect2(auf.call(r[0], r[1]), Vector2(r[2] - r[0], r[3] - r[1]) * m), Color(tief, 0.30 if hier == "Gepäckkeller" else 0.07))
	for r: Array in Welt.TREPPEN: var p: Vector2 = auf.call(r[0], r[1]); _planbild.draw_rect(Rect2(p - Vector2(9, 9), Vector2(18, 18)), Color(0.08, 0.16, 0.24)); _planbild.draw_string(s, p + Vector2(-9, 6), r[2], HORIZONTAL_ALIGNMENT_CENTER, 18, 15, tief)
	_planbild.draw_string(s, Vector2(60, 94), "K  Treppe in den Gepäckkeller     L  Treppe zur Lounge     F  Flugzeugkabine", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, tief)
	for o: Array in eben:
		var b: AABB = o[1]; var q := Rect2(auf.call(b.position.x, b.position.z), Vector2(b.size.x, b.size.z) * m); var klein := q.size.x < 90
		if klein: _planbild.draw_string(s, Vector2(q.position.x - 150, q.position.y + (q.size.y / 2 if o[0] == "Funkraum" else 40.0)), o[0], HORIZONTAL_ALIGNMENT_RIGHT, 140, 16, HELL)
		else:
			var oben: float = 22.0 if o[0] == "Abflughalle" else q.size.y / 2; _planbild.draw_string(s, q.position + Vector2(0, oben), o[0], HORIZONTAL_ALIGNMENT_CENTER, q.size.x, 17 if s.get_string_size(o[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x < q.size.x else 11, HELL)
			if o[3] != &"" and Netz.runde.revier_lebt(o[3]): _planbild.draw_string(s, q.position + Vector2(0, oben + 20), Gegner.GRUPPEN[o[3]].name, HORIZONTAL_ALIGNMENT_CENTER, q.size.x, 14, Color(0.95, 0.5, 0.38))
	if Netz.runde.auftraege.spuren or sp.herkunft == &"cockpit":
		var such := {}
		for k: Behaelter in get_tree().get_nodes_in_group("behaelter"): for a: StringName in Flugzeug.TEILE: if a in k.inhalt and not k.is_in_group("lagerkiste"): such[a] = k.global_position
		for a: StringName in such: var p: Vector2 = auf.call(such[a].x, such[a].z); _planbild.draw_circle(p, 26, Color(GELB, 0.22), true, -1, true); _planbild.draw_arc(p, 26, 0, TAU, 40, GELB, 2, true); _planbild.draw_string(s, p + Vector2(-60, 44), Flugzeug.TEILE[a], HORIZONTAL_ALIGNMENT_CENTER, 120, 15, GELB)
	for t: Tuer in get_tree().get_nodes_in_group("tuer"):
		var r := t.global_basis.x * (2.2 if t.tor else 0.6); var p: Vector3 = t.global_position; _planbild.draw_line(auf.call(p.x - r.x, p.z - r.z), auf.call(p.x + r.x, p.z + r.z), Color(0.95, 0.35, 0.25) if t.riegel > 0 else GELB, 5.0)
	# Sitzt jemand am Bodenradar im Tower, sehen alle, wo sich etwas bewegt
	if sp.welt.radar():
		_planbild.draw_string(s, Vector2(60, 120), "Bodenradar aus dem Tower", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.95, 0.5, 0.38))
		for g: Gegner in get_tree().get_nodes_in_group("gegner"): _planbild.draw_circle(auf.call(g.global_position.x, g.global_position.z), 5, Color(0.95, 0.32, 0.22) if not Netz.runde.friede(g.gruppe) else Color(0.6, 0.8, 0.6), true, -1, true)
	for f in Netz.alle_figuren():
		if not f.lebt: continue
		var p: Vector2 = auf.call(f.global_position.x, f.global_position.z); var w: float = -f.rotation.y; var farbe := GELB if f == sp else Color(0.5, 0.85, 1.0)
		_planbild.draw_colored_polygon([p + Vector2(0, -13).rotated(w), p + Vector2(8, 9).rotated(w), p + Vector2(-8, 9).rotated(w)], farbe)
		if f != sp: _planbild.draw_string(s, p + Vector2(14, 6), f.bezeichnung, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, farbe)

func _process(dt: float) -> void:
	if sp == null: return
	if _plan.visible and Engine.get_process_frames() % 10 == 0: _planbild.queue_redraw()
	if _danach and not offen() and sp.bedienbar and Netz.runde.laeuft: (_danach.pop_front() as Callable).call()
	_hilfe.visible = Einstellungen.hilfe and not offen() and not Netz.runde.vorbei; _wahlhinweis.text = "%s  Neue Stärke aussuchen" % Einstellungen.taste("wahl") if sp.offene_wahl > 0 and not offen() and sp.lebt else ""
	if sp.wohl and not offen() and sp.lebt: _wahlhinweis.text = "\n".join(sp.wohl.keys().map(func(g: StringName) -> String: return "%s  noch %d Std." % [Kochstelle.GERICHTE[g][0], ceili(sp.wohl[g] - sp.welt.stunde)]) + ([_wahlhinweis.text] if _wahlhinweis.text else []))
	var an_: float = Einstellungen.anzeige; if not is_equal_approx(_wurzel.scale.x, an_) or an_ != 1.0 and _wurzel.size != _wurzel.get_viewport_rect().size / an_: _wurzel.set_anchors_preset(Control.PRESET_TOP_LEFT); _wurzel.scale = Vector2.ONE * an_; _wurzel.position = Vector2.ZERO; _wurzel.size = _wurzel.get_viewport_rect().size / an_
	var z := sp.zustand
	for k: String in _werte:
		if k == "ausdauer": continue
		var w: float = z.get(k); _werte[k][0].value = w
		_werte[k][1].modulate = Color(1, 0.45, 0.38) if w < 25 and fmod(Time.get_ticks_msec() / 600.0, 2.0) < 1.0 else Color.WHITE
	var pfeil := "steigt" if z.trend > 1 and z.waerme < 100 else ("fällt schnell" if z.trend < -9 else ("fällt" if z.trend < -1 else "hält sich"))
	_grad.text = "Gefühlt %d °C, Wärme %s" % [roundi(z.gefuehlt), pfeil]
	_uhr.text = "Tag %d von %d   %s" % [sp.welt.tag(), sp.welt.fenster_tag(), sp.welt.uhrzeit()]; _ortsanzeige(dt)
	# Solange noch niemand dazugekommen ist, steht der Code immer im Bild
	var allein := Netz.code_raum != "" and Netz.namen.size() < 2; _wahlhinweis.offset_top = 112 if allein else 76
	if allein: _uhr.text += "\nCode für Mitspieler:  " + _code_lesbar()
	_kampfanzeige(dt); _spaehen(dt)
	_frost.set_shader_parameter("staerke", clampf((45.0 - z.waerme) / 45.0, 0, 1)); _frost.set_shader_parameter("schaden", clampf((40.0 - z.gesundheit) / 40.0, 0, 1))

# ---------- Baumenue ----------
func _baue_baumenue() -> void:
	_bau = ColorRect.new(); _bau.color = Color(0, 0, 0, 0.35); _bau.set_anchors_preset(Control.PRESET_FULL_RECT); _bau.visible = false; _wurzel.add_child(_bau)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _bau.add_child(m)
	var a := _kasten(1360); a[0].custom_minimum_size.y = 0; m.add_child(a[0]); _bauliste = a[1]

func _bauspalte(titel: String, eltern: Control) -> VBoxContainer:
	var v := VBoxContainer.new(); v.custom_minimum_size.x = 640; v.add_theme_constant_override("separation", 8); eltern.add_child(v); v.add_child(_text(titel, 30))
	var s := ScrollContainer.new(); s.custom_minimum_size.y = 700; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(s)
	var l := VBoxContainer.new(); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.add_theme_constant_override("separation", 6); s.add_child(l); return l
func oeffne_bau() -> void:
	if offen() or not sp.bedienbar: return
	sp.bauen.abbrechen()
	for k in _bauliste.get_children(): _bauliste.remove_child(k); k.queue_free()
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 28); _bauliste.add_child(h)
	var links := _bauspalte("Bauen", h); var bank: bool = sp.bauen.werkbank(); var rechts := _bauspalte("Herstellen" + ("  an der Werkbank" if bank else ""), h)
	# Was gerade geht, steht oben
	var plaene := Bauwerk.PLAENE.keys(); var geht := plaene.filter(func(p: StringName) -> bool: return sp.bauen.reicht(sp.bauen.preis(Bauwerk.PLAENE[p].kosten)))
	for p: StringName in geht + plaene.filter(func(p: StringName) -> bool: return not p in geht):
		var d: Dictionary = Bauwerk.PLAENE[p]; links.add_child(_bauknopf(d.name, sp.bauen.preis(d.kosten), d.info, func() -> void: schliesse(); sp.bauen.waehle(p)))
	var rez := Bauwerk.REZEPTE.keys(); var frei := func(p: StringName) -> bool: return Bauwerk.REZEPTE[p].size() < 4 or bank
	var kann := rez.filter(func(p: StringName) -> bool: return frei.call(p) and sp.bauen.reicht(Bauwerk.REZEPTE[p][0])); var rest := rez.filter(func(p: StringName) -> bool: return not p in kann)
	for p: StringName in kann + rest.filter(frei) + rest.filter(func(p: StringName) -> bool: return not frei.call(p)):
		var d: Array = Bauwerk.REZEPTE[p]; var q := _bauknopf(Beute.daten(p).name, d[0], d[2] if frei.call(p) else "Dafür brauchst du eine Werkbank in der Nähe.", func() -> void: schliesse(); sp.bauen.herstellen(p); oeffne_bau(), p); q.disabled = q.disabled or not frei.call(p); rechts.add_child(q)
	_bauliste.add_child(_text("Material aus Lagerkisten in der Nähe zählt mit.  X halten zerlegt leere Koffer, Paletten und mit Multitool Sitzbänke.", 18, MATT))
	_bau.visible = true; _maus_frei()

## Karins Tisch
func oeffne_tausch(t: Tausch) -> void:
	if offen() or not sp.bedienbar: return
	for k in _bauliste.get_children(): _bauliste.remove_child(k); k.queue_free()
	_bauliste.add_child(_text("Karin, Ladenzeile", 32))
	_bauliste.add_child(_text("„Es bleibt ruhig zwischen uns, noch %d Stunden. Dabei soll es bleiben.“" % t.rest_stunden() if t.ruhe() else "„Vierzehn Leute wollen heute essen. Bringt ihr etwas, sieht euch hier keiner.“", 20, MATT))
	var e: Array = Tausch.essen(sp); var b := _bauknopf("Waffenruhe für zwei Tage", {}, "Kostet %d Lebensmittel, du hast %d. Endet sofort, wenn ihr jemanden angreift oder die Vorräte plündert." % [Tausch.ESSEN, e.size()], func() -> void:
		var weg := Tausch.essen(sp).slice(0, Tausch.ESSEN); for a: StringName in weg: sp.inventar.weg(a)
		schliesse(); Netz.bitte(t, "friede", [weg])); b.disabled = e.size() < Tausch.ESSEN; _bauliste.add_child(b)
	var au: Auftraege = Netz.runde.auftraege
	for x: StringName in au.laufende("Karin") + au.offene("Karin"):
		var d: Dictionary = Auftraege.LISTE[x]; var laeuft: bool = au.stand.has(x); var habe := au.dabei(x, sp)
		if not t.offen(): break
		var kn := _bauknopf(("Auftrag: " if not laeuft else "") + (au.zeile(x) if laeuft else d.titel), {}, d.text, func() -> void:
			for a: StringName in habe: sp.inventar.weg(a)
			schliesse(); if laeuft: Netz.bitte(au, "abgeben", [x, habe])
			else: Netz.bitte(au, "annehmen", [x]); meldung("Auftrag angenommen: " + d.titel))
		var m := _text("%d abgeben" % habe.size() if habe else ("läuft" if laeuft else "Annehmen"), 18, GELB if habe or not laeuft else MATT); kn.get_child(0).get_child(0).add_child(m); kn.disabled = laeuft and habe.is_empty(); _bauliste.add_child(kn)
	_bauliste.add_child(_text("Heute im Tausch", 24)); var l := t.heute()
	for i in l.size():
		var n := {}; for a: StringName in l[i][1]: n[a] = n.get(a, 0) + 1
		var name_ := " und ".join(n.keys().map(func(a: StringName) -> String: return ("%d × " % n[a] if n[a] > 1 else "") + Beute.daten(a).name))
		var q := _bauknopf(name_, l[i][0], "Heute schon getauscht." if not t.frei(i) else Beute.daten(l[i][1][0]).info, func() -> void:
			var weg := []; for a: StringName in l[i][0]: for j in l[i][0][a]: weg.append(a); sp.inventar.weg(a)
			schliesse(); sp.ton("nehmen"); Netz.bitte(t, "tausche", [i, weg])); q.disabled = q.disabled or not t.frei(i); _bauliste.add_child(q)
	_bauliste.add_child(_text("E oder Esc  Schließen", 18, MATT)); _bau.visible = true; _maus_frei()
func _bauknopf(name_: String, kosten: Dictionary, info: String, tu: Callable, bild: StringName = &"") -> Button:
	var b := Button.new(); b.custom_minimum_size.y = 80; b.focus_mode = Control.FOCUS_NONE; b.disabled = not sp.bauen.reicht(kosten); b.pressed.connect(tu)
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_left = 16 if bild == &"" else 88; v.offset_right = -16; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_theme_constant_override("separation", 1); b.add_child(v)
	if bild != &"": var i := Rucksackfenster.bild(bild, 68); i.position = Vector2(8, 6); i.size = Vector2(68, 68); b.add_child(i)
	var z := HBoxContainer.new(); z.mouse_filter = Control.MOUSE_FILTER_IGNORE; z.add_theme_constant_override("separation", 14); v.add_child(z)
	var t := _text(name_, 21, MATT if b.disabled else HELL); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; z.add_child(t)
	for s: StringName in kosten:
		var da: int = sp.bauen.vorhanden(s); z.add_child(_text("%s %d/%d" % [Beute.daten(s).name, da, kosten[s]], 17, Color(0.55, 0.82, 0.55) if da >= kosten[s] else Color(0.90, 0.45, 0.36)))
	var l := _text(info, 16, MATT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(l); return b
func _maus_frei() -> void:
	sp.bedienbar = false; _hzeile.visible = false; _zeile2.visible = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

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
func ende(wie: String, km := 0) -> void:
	if _ende.visible or not is_inside_tree(): return
	schliesse_alles(); _schwarz.modulate.a = 0; _schwarz_uhr.text = ""; Netz.runde.vorbei = true
	for k in _ende_v.get_children(): _ende_v.remove_child(k); k.queue_free()
	var tag := sp.welt.tag(); var z := sp.zaehler; var kopf := ""; var text := ""; var kurz := ""
	match wie:
		"entkommen": kopf = "Entkommen"; kurz = "Entkommen"; text = "Nach zwei Stunden reißen die Wolken auf. Unten brennt eine Reihe kleiner Feuer im Schnee, schnurgerade: Marits Landebahn. Zwölf Leute mit Schaufeln treten zur Seite.\n\n„Hövik hier“, sagt es im Kopfhörer. „Ich sehe euch.“"
		"eis": kopf = "Über das Eis"; kurz = "Über das Eis entkommen"; text = "Zwanzig Stunden Weiß. Die Raupe singt, das Eis antwortet, und einmal knackt es so laut, dass keiner mehr atmet.\n\nIhr habt Ove zugedeckt und ihm den Platz am Fenster gelassen. Gegen Morgen steht jemand am Ufer und schwenkt eine Lampe. „Ich hatte mit einem Flugzeug gerechnet“, sagt Marit."
		"knapp": kopf = "Entkommen, zu Fuß"; kurz = "Entkommen, zu Fuß"; text = "Nach %d Kilometern hustet erst der linke Motor, dann der rechte. Ihr setzt auf dem Eis auf, hart, aber in einem Stück. Am Horizont brennt Licht. Den Rest geht ihr zu Fuß.\n\nMarit hat Suppe gemacht." % km
		"abgestuerzt": kopf = "%d von %d Kilometern" % [km, Flugzeug.ZIEL]; kurz = "Abgestürzt nach %d km" % km; text = "Unter euch ist nur Eis, und der Tank ist leer. Marit ruft noch lange auf Kanal 7.\n\nTipp: Mehr Kanister. Und lasst schwere Rucksäcke zurück, jedes Kilo kostet Strecke."
		_: kopf = "Tag %d. %s." % [tag, "Du bist " + sp.zustand.grund if Netz.allein() else "Keiner von euch ist mehr auf den Beinen"]; kurz = sp.zustand.grund.capitalize() if Netz.allein() and sp.zustand.grund else "Gestorben"; text = _rat()
	Logbuch.runde(Netz.tage, tag, kurz, z.besiegt); var stufe_vor := Profil.stufe(); var abrechnung := Profil.runde_ende(tag, wie, z, Netz.runde.auftraege.fertig.size(), Netz.regeln, Netz.namen.size() - 1)
	if wie in ["entkommen", "knapp", "eis"] and z.get("andenken", 0) and Figuren.HERKUNFT.has(sp.herkunft): text += "\n\n" + Figuren.HERKUNFT[sp.herkunft].ende
	var hu: Hund = Netz.runde.hund()
	if wie in ["entkommen", "knapp", "eis"] and hu and hu.zahm(): Profil.erfolg(&"hund_flucht"); text += "\n\nBamse schläft auf dem Sitz des Kopiloten. Er kennt die Strecke." if wie != "eis" else "\n\nBamse liegt auf seiner Decke zwischen euch und schaut nach vorn, als hätte er den Weg ausgesucht."
	_ende_v.add_child(_text(kopf, 44 if kopf.length() < 30 else 34, GELB if wie in ["entkommen", "knapp", "eis"] else HELL))
	for t: Array in [[text, 22, HELL], ["%d Behälter durchsucht, %d Dinge zerlegt, %d gebaut, %d Gegner besiegt. Notizen im Logbuch: %d von %d." % [z.koffer, z.zerlegt, z.gebaut, z.besiegt, Logbuch.notizen.size(), Geschichte.NOTIZEN.size()], 19, MATT]]: var l := _text(t[0], t[1], t[2]); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _ende_v.add_child(l)
	var gi := GridContainer.new(); gi.columns = 2; gi.add_theme_constant_override("h_separation", 40); gi.add_theme_constant_override("v_separation", 2); _ende_v.add_child(gi); var ges := 0
	for q: Array in abrechnung: ges += q[1]; gi.add_child(_text(q[0], 18, MATT)); gi.add_child(_text("%+d" % q[1], 18))
	gi.add_child(_text("Erfahrung", 20, GELB)); gi.add_child(_text("+%d" % ges, 20, GELB))
	var st := Profil.stufe(); var ba := _leiste(GELB, Profil.ab(st + 1) - Profil.ab(st)); ba.custom_minimum_size.y = 8; ba.value = Profil.punkte - Profil.ab(st); _ende_v.add_child(ba)
	_ende_v.add_child(_text("Stufe %d, %s.   Noch %d Punkte bis Stufe %d." % [st, Profil.titel(), Profil.ab(st + 1) - Profil.punkte, st + 1], 18, MATT))
	if st > stufe_vor: for h: StringName in Figuren.HERKUNFT: if Figuren.HERKUNFT[h].stufe > stufe_vor and Figuren.HERKUNFT[h].stufe <= st: _ende_v.add_child(_text("Neue Figur frei:  %s" % Figuren.HERKUNFT[h].name, 22, GELB))
	if Netz.host(): _knopf(_ende_v, "Neue Runde (andere Beute)", func() -> void: _neue_runde())
	_knopf(_ende_v, "Zum Hauptmenü", func() -> void: Netz.zum_menue())
	_ende.visible = true; _maus_frei(); get_tree().paused = Netz.allein()
## Der Abflug laeuft: alles ausblenden bis auf die Abblende
func film() -> void: schliesse_alles(); for k: Control in _wurzel.get_children(): if k not in [_schwarz, _ende]: k.visible = false
func flug(km: int) -> void: ende("entkommen" if km >= Flugzeug.ZIEL else ("knapp" if km >= Flugzeug.ZIEL * 0.88 else "abgestuerzt"), km)
func _neue_runde() -> void:
	var o := Netz.offen; var t := Netz.tage; get_tree().paused = false
	if o: Netz.verlassen()
	var re := Netz.regeln.duplicate(); if re.get("zufall", false): re["umstand"] = Regeln.wuerfle()
	Netz.neu(t, {}, o, re)

## Was beim naechsten Versuch helfen wuerde
func _rat() -> String:
	var z := sp.zustand
	if z.grund.contains("Kampf"): return "Tipp: Geduckt hören und sehen sie dich viel später. Von hinten reicht oft ein Schlag."
	if z.grund == "verhungert": return "Tipp: Heb dir Suppe, Kekse und Riegel für den Abend auf."
	if get_tree().get_node_count_in_group("feuer") == 0: return "Tipp: Eine Feuertonne braucht nur 2 Metall, und das steckt in Koffern."
	if not get_tree().get_nodes_in_group("feuer").any(func(f: Node) -> bool: return f.an): return "Tipp: Leg vor der Nacht genug Holz nach. Ein Stück brennt gut anderthalb Stunden."
	if z.an.size() < 2: return "Tipp: Jacke und Pullover lassen sich zusammen tragen."
	return "Tipp: In einer Ecke mit Windschutz kommt viel mehr Wärme an."

func offen() -> bool: return _rucksack.visible or _bau.visible or _ende.visible or _pause.visible or _blatt.visible or _plan.visible or _wahl.visible

# ---------- Rucksack ----------
func _kasten(breite: float) -> Array: return Bedien.kasten(breite)

func _baue_rucksack() -> void:
	_rucksack = Rucksackfenster.new(); _wurzel.add_child(_rucksack); _rucksack.einrichten(sp, self)
func _rein(a: StringName) -> void: _rucksack.rein(a)
func _raus(a: StringName) -> void: _rucksack.raus(a)

func oeffne_rucksack(k: Behaelter = null) -> void:
	if offen() or sp.schlaeft or not sp.lebt or sp.liegt: return
	sp.bauen.abbrechen(); _rucksack.auf(k); _maus_frei()
func schliesse() -> void:
	_rucksack.visible = false; _bau.visible = false; _blatt.visible = false; _plan.visible = false; _wahl.visible = false; _hilfetext(); _rucksack.kiste = null; sp.bedienbar = sp.lebt; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func schliesse_alles() -> void:
	if _rucksack.visible or _bau.visible or _blatt.visible or _plan.visible or _wahl.visible: schliesse()
	sp.bauen.abbrechen()

# ---------- Pause ----------
func _baue_pause() -> void:
	_pause = ColorRect.new(); _pause.color = Color(0.01, 0.015, 0.02, 0.72); _pause.set_anchors_preset(Control.PRESET_FULL_RECT); _pause.visible = false; _wurzel.add_child(_pause)
	var m := CenterContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); _pause.add_child(m)
	var a := _kasten(640); a[0].custom_minimum_size.y = 0; m.add_child(a[0]); var v: VBoxContainer = a[1]
	v.add_child(_text("Pause", 36)); v.add_child(_text("Version %s" % Netz.version(), 17, MATT))
	_knopf(v, "Weiter", func() -> void: _pausiere(false))
	_koop = VBoxContainer.new(); _koop.add_theme_constant_override("separation", 8); v.add_child(_koop); Netz.geaendert.connect(_zeige_koop); _zeige_koop()
	Bedien.einstellungen(v, 330)
	v.add_child(_text("1 Nahkampf · 2 Schusswaffe · 3 Hände frei · 4 Werfen · 5 Verbinden · 6 Essen\nLinke Maustaste Angriff · Rechte Zielen oder Stoßen", 17, MATT))
	_knopf(v, "Speichern und zum Hauptmenü" if Netz.host() else "Zum Hauptmenü", func() -> void: _pausiere(false); Netz.zum_menue())
	_knopf(v, "Speichern und beenden" if Netz.host() else "Spiel beenden", func() -> void: Einstellungen.speichern(); if sp.lebt: Netz.sichern(); get_tree().quit())
func _zeige_koop() -> void:
	if not is_instance_valid(_koop): return
	for k in _koop.get_children(): _koop.remove_child(k); k.queue_free()
	if not Netz.offen:
		if Netz.host(): _knopf(_koop, "Mitspieler einladen", func() -> void: Netz.oeffnen(); get_tree().paused = false)
		return
	_koop.add_child(_text("Dabei: " + ", ".join(Netz.namen.values()), 20))
	if Netz.host():
		if Netz.code_raum != "":
			var z := HBoxContainer.new(); z.add_theme_constant_override("separation", 14); _koop.add_child(z); z.add_child(_text("Code für Mitspieler:", 20)); z.add_child(_text(_code_lesbar(), 30, GELB))
			var b := Bedien.knopf(z, "Kopieren", func() -> void: DisplayServer.clipboard_set(_code_lesbar())); b.pressed.connect(func() -> void: b.text = "Kopiert")
		var l := _text(Netz.treff_text(), 17, MATT); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _koop.add_child(l)
		if Netz.code_netz != "": _koop.add_child(_text("Ohne Internet, nur im selben WLAN:   " + Netz.code_netz, 17, MATT))
func _code_lesbar() -> String: return Netz.code_raum.left(4) + " " + Netz.code_raum.substr(4)
func _knopf(v: Control, t: String, k: Callable) -> void: Bedien.knopf(v, t, k)
func _pausiere(an: bool) -> void:
	if an: _zeige_koop()
	_pause.visible = an; get_tree().paused = an and Netz.allein(); sp.bedienbar = not an and sp.lebt
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if an else Input.MOUSE_MODE_CAPTURED
	if not an: Einstellungen.speichern()

func _input(e: InputEvent) -> void:
	if _ende == null or _ende.visible or not is_inside_tree(): return
	if e.is_action_pressed("pause"):
		if _rucksack.visible or _bau.visible or _blatt.visible or _plan.visible or _wahl.visible: schliesse()
		elif sp.bauen.plan != &"": sp.bauen.abbrechen()
		else: _pausiere(not _pause.visible)
	elif _pause.visible: return
	elif _blatt.visible:
		if e.is_action_pressed("benutzen"): schliesse()
		else: return
	elif e.is_action_pressed("plan") and (_plan.visible or not offen() and sp.lebt and not sp.schlaeft):
		if _plan.visible: schliesse()
		else: _plan.visible = true; _maus_frei(); _planbild.queue_redraw()
	elif _plan.visible: return
	elif _wahl.visible:
		if e.is_action_pressed("wahl"): schliesse()
		else: return
	elif e.is_action_pressed("wahl") and not offen() and sp.lebt: oeffne_wahl()
	elif e.is_action_pressed("auftraege") and not offen() and sp.lebt: _lies_auftraege()
	elif sp.schlaeft or sp.liegt or not sp.lebt: return
	elif e.is_action_pressed("bauen"):
		if _bau.visible: schliesse()
		else: oeffne_bau()
	elif e.is_action_pressed("rucksack"):
		if _rucksack.visible or _bau.visible: schliesse()
		else: oeffne_rucksack()
	elif _rucksack.visible and e.is_action_pressed("alles"): _rucksack.nimm_alles()
	elif _rucksack.visible and e.is_action_pressed("einlagern"): (sp.einlagern_in(_rucksack.kiste) if _rucksack.kiste and _rucksack.kiste.is_in_group("lagerkiste") else sp.einlagern())
	elif _rucksack.visible and e.is_action_pressed("benutzen"): schliesse()
	else: return
	get_viewport().set_input_as_handled()

func _notification(was: int) -> void:
	if was == NOTIFICATION_APPLICATION_FOCUS_OUT and sp and Netz.allein() and _pause and not offen() and DisplayServer.get_name() != "headless" and not OS.has_environment("SPIEL_TEST"): _pausiere(true)
