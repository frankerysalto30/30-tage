class_name Rucksackfenster
extends ColorRect
## Rucksack, Kleidung, geoeffnete Kiste und Schnellplaetze als Kacheln (kachel.gd).
## Ziehen verschiebt, Klick legt eins hinueber, Umschalt+Klick alle, Rechtsklick oeffnet die Auswahl.
## Zahlentaste ueber einer Kachel legt sie auf den Schnellplatz, G wirft eins auf den Boden.

const GRUEN := Color(0.50, 0.80, 0.50)
const ROT := Color(0.92, 0.46, 0.36)
const KANTE := 82.0

var sp: Spieler
var hud: CanvasLayer
var kiste: Behaelter
var _links: GridContainer
var _rechts: GridContainer
var _rechts_kasten: Control
var _rtitel: Label
var _kopf: Label
var _balken: ProgressBar
var _balken_farbe: StyleBoxFlat
var _tracht: VBoxContainer
var _reihe: HBoxContainer
var _knopf_lager: Button
var _knopf_material: Button
var _knopf_alles: Button
var _knopf_ordnen: Button
var _blatt: VBoxContainer
var _waerme: Label
var _menue: PopupMenu
var _hier: Kachel                # Kachel unter der Maus
var _hilfe: Label

func einrichten(s: Spieler, h: CanvasLayer) -> void:
	sp = s; hud = h; color = Color(0, 0, 0, 0.5); set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); visible = false
	var m := CenterContainer.new(); m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); m.offset_bottom = -150; m.offset_top = 14; add_child(m)
	var reihe := HBoxContainer.new(); reihe.add_theme_constant_override("separation", 14); m.add_child(reihe)
	# Kleidung und Rucksack
	var a := Bedien.kasten(0); reihe.add_child(a[0]); var v: VBoxContainer = a[1]; a[0].custom_minimum_size.y = 790
	var z := HBoxContainer.new(); v.add_child(z); var t := Bedien.text("Rucksack", 30); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; z.add_child(t); _kopf = Bedien.text("", 21, Bedien.MATT); z.add_child(_kopf)
	_balken = ProgressBar.new(); _balken.show_percentage = false; _balken.custom_minimum_size.y = 6; _balken.step = 0.01
	var b1 := StyleBoxFlat.new(); b1.bg_color = Color(1, 1, 1, 0.1); _balken_farbe = StyleBoxFlat.new(); _balken.add_theme_stylebox_override("background", b1); _balken.add_theme_stylebox_override("fill", _balken_farbe); v.add_child(_balken)
	var h2 := HBoxContainer.new(); h2.add_theme_constant_override("separation", 26); h2.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h2)
	var tv := VBoxContainer.new(); tv.add_theme_constant_override("separation", 6); h2.add_child(tv); tv.add_child(Bedien.rubrik("Kleidung"))
	_tracht = VBoxContainer.new(); _tracht.add_theme_constant_override("separation", 6); tv.add_child(_tracht)
	var gv := VBoxContainer.new(); gv.add_theme_constant_override("separation", 6); h2.add_child(gv); _waerme = Bedien.text("", 17, Bedien.MATT); gv.add_child(_waerme); _links = _gitter(gv)
	var k := HBoxContainer.new(); k.add_theme_constant_override("separation", 8); v.add_child(k)
	_klein(k, "Sortieren", sortiere_rucksack); _klein(k, "Gleiches einlagern  (%s)" % Einstellungen.taste("einlagern"), func() -> void: sp.einlagern())
	# Kiste
	var c := Bedien.kasten(0); reihe.add_child(c[0]); _rechts_kasten = c[0]; var w: VBoxContainer = c[1]; c[0].custom_minimum_size.y = 790
	_rtitel = Bedien.text("", 30); w.add_child(_rtitel); w.add_child(Bedien.text("Klick   Eins nehmen    ·    Umschalt   Stapel", 17, Bedien.MATT)); _rechts = _gitter(w)
	var r := GridContainer.new(); r.columns = 2; r.add_theme_constant_override("h_separation", 8); r.add_theme_constant_override("v_separation", 8); w.add_child(r)
	_knopf_alles = _klein(r, "Alles nehmen  (%s)" % Einstellungen.taste("alles"), nimm_alles); _knopf_ordnen = _klein(r, "Kiste sortieren", sortiere_kiste)
	_knopf_lager = _klein(r, "Gleiches ablegen  (%s)" % Einstellungen.taste("einlagern"), func() -> void: sp.einlagern_in(kiste)); _knopf_material = _klein(r, "Baumaterial ablegen", func() -> void: sp.einlagern_in(kiste, 4))
	# Was gerade unter der Maus liegt
	var d := Bedien.kasten(380); d[0].custom_minimum_size.y = 790; reihe.add_child(d[0]); _blatt = d[1]
	# Schnellplaetze
	var u := VBoxContainer.new(); u.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); u.grow_horizontal = Control.GROW_DIRECTION_BOTH; u.grow_vertical = Control.GROW_DIRECTION_BEGIN; u.offset_bottom = -14; u.add_theme_constant_override("separation", 5); u.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(u)
	_reihe = HBoxContainer.new(); _reihe.alignment = BoxContainer.ALIGNMENT_CENTER; _reihe.add_theme_constant_override("separation", 6); u.add_child(_reihe)
	_hilfe = Bedien.text("1–0   Schnellplatz zuweisen        Ziehen   Verschieben        Rechtsklick   Aktionen", 17, Bedien.MATT); _hilfe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; u.add_child(_hilfe)
	_menue = PopupMenu.new(); _menue.add_theme_font_size_override("font_size", 20); add_child(_menue); _menue.id_pressed.connect(_gewaehlt)

func _klein(v: Control, t: String, k: Callable) -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_size_override("font_size", 18); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.pressed.connect(k); v.add_child(b); return b
func _gitter(v: Container) -> GridContainer:
	var s := ScrollContainer.new(); s.size_flags_vertical = Control.SIZE_EXPAND_FILL; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.custom_minimum_size = Vector2((KANTE + 6) * Spieler.SPALTEN + 12, KANTE * 6 + 30); v.add_child(s)
	var l := GridContainer.new(); l.columns = Spieler.SPALTEN; l.add_theme_constant_override("h_separation", 6); l.add_theme_constant_override("v_separation", 6); s.add_child(l); return l
static func bild(art: StringName, gr: float) -> TextureRect:
	var i := TextureRect.new(); i.texture = Beute.symbol(art); i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.custom_minimum_size = Vector2(gr, gr); i.size = Vector2(gr, gr); i.mouse_filter = Control.MOUSE_FILTER_IGNORE; return i
static func zaehle(l: Array) -> Dictionary:
	var z := {}
	for a: StringName in l: z[a] = z.get(a, 0) + 1
	return z

# ---------- Fuellen ----------
## Vorhandene Kacheln werden weiterbenutzt, damit beim Fuellen nichts zuckt und die Maus auf ihrer Kachel bleibt
func _kacheln(v: Container, wo: StringName, zahl: int, gr := KANTE) -> void:
	while v.get_child_count() > zahl: var k := v.get_child(-1); v.remove_child(k); k.queue_free()
	while v.get_child_count() < zahl: v.add_child(Kachel.new(self, wo, v.get_child_count(), gr))
## Besser oder schlechter als das, was man gerade traegt oder fuehrt? 1, 0, -1
func urteil(a: StringName) -> int:
	if Zustand.ORT.has(a):
		var alt := sp.zustand.auf(Zustand.ORT[a]); if alt == a: return 0
		if alt == &"": return 1
		return signi(roundi((Zustand.WARM[a] - Zustand.WARM[alt]) * 10))
	return 0
func fuelle() -> void:
	if not visible: return
	if not is_instance_valid(kiste): kiste = null
	var gesucht := sp.bauen.fehlend()
	sp._raster_pruefen(); var da := sp.bestand(); _kacheln(_links, &"rucksack", sp.raster.size())
	for i in sp.raster.size():
		var k: Kachel = _links.get_child(i); var a: StringName = sp.raster[i]; var q := sp.leiste.find(a) if a != &"" else -1
		k.zusatz = str((q + 1) % 10) if q >= 0 else ""; k.pfeil = urteil(a) if a != &"" else 0; k.gemerkt = a in sp.gesperrt; k.gesucht = gesucht.has(a); k.setze(a, da.get(a, 0))
	var stellen := Zustand.STELLEN.keys(); _kacheln(_tracht, &"tracht", stellen.size(), 76)
	for i in stellen.size():
		var k: Kachel = _tracht.get_child(i); var a := sp.zustand.auf(stellen[i]); k.zusatz = Zustand.STELLEN[stellen[i]]; k.matt = a == &""; k.setze(a if a != &"" else BEISPIEL[i], 1)
	_kacheln(_reihe, &"leiste", 10, 78)
	for i in 10:
		var k: Kachel = _reihe.get_child(i); var a: StringName = sp.leiste[i]; k.zusatz = str((i + 1) % 10); k.matt = a != &"" and not sp.inventar.hat(a); k.setze(a, da.get(a, 0))
	_waerme.text = "Kleidung wärmt um %s Grad%s" % [_zahl(sp.zustand.kleidung()), ", Weste schluckt 35 % Schaden" if &"weste" in sp.zustand.an else ""]
	var g := sp.inventar.gewicht(); var voll := sp.inventar.max_kg; _balken.max_value = voll; _balken.value = g; _balken_farbe.bg_color = ROT if g > voll * 0.9 else Bedien.GELB
	_kopf.text = "%s / %s" % [Beute.kg(g), Beute.kg(voll).replace(",0", "")]
	_rechts_kasten.visible = kiste != null
	if kiste:
		_rtitel.text = kiste.titel; var drin := zaehle(kiste.inhalt); var r := Spieler.ordne(kiste.raster, drin.keys()); _kacheln(_rechts, &"kiste", r.size())
		for i in r.size(): var k: Kachel = _rechts.get_child(i); k.gesucht = gesucht.has(r[i]); k.pfeil = urteil(r[i]) if r[i] != &"" else 0; k.setze(r[i], kiste.schusszahl(r[i]) if r[i] != &"" and Beute.daten(r[i]).has("patronen") else drin.get(r[i], 0))
		_knopf_alles.disabled = drin.is_empty(); var lager := kiste.is_in_group("lagerkiste"); _knopf_lager.visible = lager; _knopf_material.visible = lager
	if _hier and is_instance_valid(_hier) and _hier.art != &"" and not _hier.matt: _zeige(_hier.art)
	else: _hinweise()
const BEISPIEL := [&"muetze", &"jacke", &"pullover", &"weste", &"handschuhe", &"stiefel", &"rucksack"]
func _zahl(x: float) -> String: return ("%.1f" % x).trim_suffix(".0").replace(".", ",")

# ---------- Von den Kacheln gerufen ----------
func ueber(k: Kachel) -> void:
	_hier = k
	if k and k.art != &"" and not (k.bereich == &"tracht" and k.matt): _zeige(k.art)
	elif k: _hinweise()
func klick(k: Kachel, alle: bool) -> void:
	if k.art == &"" or k.matt: return
	match k.bereich:
		&"kiste": rein(k.art, k.zahl if alle else 1)
		&"rucksack": if is_instance_valid(kiste): raus(k.art, k.zahl if alle else 1)
		&"tracht": sp.ausziehen(k.art); fuelle()
func doppelt(k: Kachel) -> void:
	if k.art == &"" or k.matt: return
	if k.bereich == &"rucksack" and not is_instance_valid(kiste): _benutze(k.art)
	else: klick(k, false)
func merke(k: Kachel) -> void:
	if k.bereich != &"rucksack" or k.art == &"": return
	if k.art in sp.gesperrt: sp.gesperrt.erase(k.art)
	else: sp.gesperrt.append(k.art)
	fuelle()
func _benutze(a: StringName) -> void:
	if a == &"lampe" or a == &"fernglas": hud.schliesse(); sp.leiste_lege(sp.leiste.find(a) if a in sp.leiste else maxi(sp.leiste.find(&""), 0), a); sp.waehle(sp.leiste.find(a)); return
	if Beute.daten(a).has("nutzen"): sp.nutze(a)
	fuelle()
## Zahlentaste ueber einer Kachel
func belege(i: int) -> void:
	if not is_instance_valid(_hier) or _hier.art == &"" or _hier.matt and _hier.bereich != &"leiste": return
	if _hier.bereich == &"kiste": rein(_hier.art, 1)
	elif _hier.bereich == &"tracht": return
	if Beute.daten(_hier.art).has("patronen"): hud.meldung("Munition steckst du nicht in die Hand. Sie wird von selbst nachgeladen."); return
	sp.leiste_lege(i, _hier.art); sp.ton("nehmen", -20); fuelle()
## G ueber einer Kachel: auf den Boden damit
func fallen_lassen(alle: bool) -> void:
	if not is_instance_valid(_hier) or _hier.art == &"" or _hier.matt: return
	if _hier.bereich in [&"rucksack", &"leiste"]: zu_boden(_hier.art, _hier.zahl if alle else 1)
	elif _hier.bereich == &"tracht": var a := _hier.art; sp.ausziehen(a); if not a in sp.zustand.an: zu_boden(a, 1)
func zu_boden(a: StringName, n: int) -> void:
	var p: int = Beute.daten(a).get("patronen", 1)
	for i in mini(maxi(n / p, 1), 12): sp.ablegen(a)
	fuelle()

# ---------- Rechtsklick ----------
var _auswahl: Kachel
func auswahl(k: Kachel) -> void:
	if k.art == &"" or k.matt and k.bereich != &"leiste": return
	_auswahl = k; _menue.clear(); var a := k.art; var d := Beute.daten(a)
	match k.bereich:
		&"rucksack":
			if d.has("nutzen") or a in [&"lampe", &"fernglas"]: _menue.add_item(d.get("nutzen", "In die Hand nehmen"), 1)
			if is_instance_valid(kiste): _menue.add_item("Eins in die Kiste", 2); if k.zahl > 1: _menue.add_item("Alle in die Kiste", 3)
			_menue.add_item("Auf den Boden legen" if k.zahl == 1 or d.has("patronen") else "Eins auf den Boden legen", 4); if k.zahl > 1 and not d.has("patronen"): _menue.add_item("Alle auf den Boden legen", 5)
			_menue.add_item("Nicht mehr merken" if a in sp.gesperrt else "Merken: bleibt beim Einlagern bei dir", 6)
			if not d.has("patronen"):
				_menue.add_separator("Auf Schnellplatz")
				for i in 10: _menue.add_item("%d   %s" % [(i + 1) % 10, "frei" if sp.leiste[i] == &"" else Beute.daten(sp.leiste[i]).name], 20 + i); if sp.leiste[i] == a: _menue.set_item_disabled(-1, true)
		&"kiste": _menue.add_item("Eins nehmen", 7); if k.zahl > 1: _menue.add_item("Alle nehmen", 8)
		&"tracht": _menue.add_item("Ausziehen", 9)
		&"leiste": _menue.add_item("Vom Schnellplatz nehmen", 10)
	_menue.position = Vector2i(get_viewport().get_mouse_position()) if get_window().gui_embed_subwindows else DisplayServer.mouse_get_position(); _menue.reset_size(); _menue.popup()
func _gewaehlt(n: int) -> void:
	if not is_instance_valid(_auswahl) or _auswahl.art == &"": return
	var a := _auswahl.art; var z := _auswahl.zahl
	match n:
		1: _benutze(a)
		2: raus(a, 1)
		3: raus(a, z)
		4: zu_boden(a, 1)
		5: zu_boden(a, z)
		6: merke(_auswahl)
		7: rein(a, 1)
		8: rein(a, z)
		9: sp.ausziehen(a)
		10: sp.leiste_leere(_auswahl.index)
		_: if n >= 20: sp.leiste_lege(n - 20, a)
	fuelle()

# ---------- Ziehen und fallen lassen ----------
func darf(d: Dictionary, z: Kachel) -> bool:
	var a: StringName = d.art; var schuss: bool = Beute.daten(a).has("patronen")
	match z.bereich:
		&"rucksack": return true
		&"kiste": return d.von in [&"kiste", &"rucksack", &"tracht"]
		&"tracht": return Zustand.ORT.get(a, &"") == Zustand.STELLEN.keys()[z.index] and d.von in [&"rucksack", &"kiste", &"leiste"]
		&"leiste": return not schuss and d.von != &"tracht"
	return false
func lege(d: Dictionary, z: Kachel) -> void:
	var a: StringName = d.art; var n: int = d.n
	match [d.von, z.bereich]:
		[&"rucksack", &"rucksack"]: sp.raster_lege(a, z.index)
		[&"leiste", &"rucksack"]: sp.leiste_leere(d.i)
		[&"tracht", &"rucksack"]: sp.ausziehen(a); sp.raster_lege(a, z.index)
		[&"kiste", &"rucksack"]: sp.wunsch = {a: z.index}; rein(a, n)
		[&"kiste", &"kiste"]: var r := Spieler.ordne(kiste.raster, zaehle(kiste.inhalt).keys()); var alt := r.find(a); if alt >= 0: r[alt] = r[z.index]; r[z.index] = a; Netz.bitte(kiste, "ordne", [r])
		[&"rucksack", &"kiste"], [&"tracht", &"kiste"]:
			if d.von == &"tracht": sp.ausziehen(a); if a in sp.zustand.an: return
			var r := Spieler.ordne(kiste.raster, zaehle(kiste.inhalt).keys()); _wunsch(r, a, z.index); raus(a, n); Netz.bitte(kiste, "ordne", [r])
		[&"rucksack", &"tracht"], [&"leiste", &"tracht"]: sp.nutze(a)
		[&"kiste", &"tracht"]: sp.trage_gleich = a; rein(a, 1)
		[&"rucksack", &"leiste"], [&"leiste", &"leiste"]: sp.leiste_lege(z.index, a)
		[&"kiste", &"leiste"]: rein(a, n); sp.leiste_lege(z.index, a)
	sp.ton("nehmen", -20); fuelle()
## Merkt den Platz vor, auf dem ein Gegenstand gleich landen soll
func _wunsch(r: Array, a: StringName, i: int) -> void: if not a in r and i < r.size() and r[i] == &"": r[i] = a
## Neben dem Fenster losgelassen: auf den Boden
func _can_drop_data(_p: Vector2, d: Variant) -> bool: return d is Dictionary and d.has("von") and d.von != &"kiste"
func _drop_data(_p: Vector2, d: Variant) -> void:
	if d.von == &"leiste": sp.leiste_leere(d.i); fuelle(); return
	if d.von == &"tracht": sp.ausziehen(d.art); if d.art in sp.zustand.an: return
	zu_boden(d.art, d.n)

# ---------- Sortieren ----------
func sortiere_rucksack() -> void: sp.raster = Spieler.sortiere(sp.bestand().keys()); sp.ton("nehmen", -16); fuelle()
func sortiere_kiste() -> void: if is_instance_valid(kiste): sp.ton("nehmen", -16); Netz.bitte(kiste, "ordne", [Spieler.sortiere(zaehle(kiste.inhalt).keys())])

# ---------- Karteikarte mit Vergleich ----------
func _leere_blatt() -> void:
	for k in _blatt.get_children(): _blatt.remove_child(k); k.queue_free()
func _hinweise() -> void:
	_leere_blatt()
	if sp.bauen.vorgemerkt != &"":
		_blatt.add_child(Bedien.text(sp.bauen.titel(), 24, Bedien.EIS))
		var t := Bedien.text(sp.bauen.sammelziel(), 18)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_blatt.add_child(t)
		_blatt.add_child(Bedien.text("Die Lupe markiert gesuchtes Material.", 16, Bedien.MATT))
	else:
		_blatt.add_child(Bedien.rubrik("Vorräte"))
		var platz := maxf(0, sp.inventar.max_kg - sp.inventar.gewicht())
		_blatt.add_child(Bedien.text("%s frei" % Beute.kg(platz), 29, ROT if platz < 1 else Bedien.HELL))
		var essen := 0
		for a in sp.inventar.inhalt:
			if Beute.daten(a).get("wirkung", {}).get("satt", 0) > 0: essen += 1
		for zeile in [["Proviant", essen], ["Verbände", sp.inventar.anzahl(&"verband")], ["Batterien", sp.inventar.anzahl(&"batterien")]]:
			var reihe := HBoxContainer.new()
			var name_ := Bedien.text(zeile[0], 19, Bedien.MATT)
			name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			reihe.add_child(name_)
			reihe.add_child(Bedien.text(str(zeile[1]), 20, Bedien.HELL if zeile[1] else Bedien.GELB))
			_blatt.add_child(reihe)
		if sp.inventar.hat(&"lampe"):
			_blatt.add_child(Bedien.text("Taschenlampe   %d %%" % ceili(sp.zustand.lampe), 19))
		_blatt.add_child(HSeparator.new())
		_blatt.add_child(Bedien.text("Für Details auf ein Objekt zeigen.", 17, Bedien.MATT))
func _zeige(art: StringName) -> void:
	_leere_blatt(); var d := Beute.daten(art); var st := Beute.stufe(art)
	_blatt.add_child(bild(art, 170)); _blatt.add_child(Bedien.text(d.name, 27)); _blatt.add_child(Bedien.text(["Gewöhnlich", "Brauchbar", "Selten", "Sehr selten"][st], 17, Beute.STUFENFARBE[st].lightened(0.15)))
	if sp.bauen.fehlend().has(art):
		_blatt.add_child(Bedien.text("Für " + sp.bauen.titel(), 18, Bedien.EIS))
	if art in [&"lampe", &"batterien"] and sp.inventar.hat(&"lampe"):
		_blatt.add_child(Bedien.text("Taschenlampe   %d %%" % ceili(sp.zustand.lampe), 21, ROT if sp.zustand.lampe <= 20 else Bedien.GELB))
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
		var stelle: StringName = Zustand.ORT[art]; var alt := sp.zustand.auf(stelle)
		_blatt.add_child(Bedien.text("Platz: " + Zustand.STELLEN[stelle], 17, Bedien.MATT))
		if alt == art: _blatt.add_child(Bedien.text("Das trägst du gerade.", 18, Bedien.GELB))
		elif alt == &"": _blatt.add_child(Bedien.text("Der Platz ist noch frei.", 18, GRUEN))
		else:
			var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); _blatt.add_child(h); h.add_child(bild(alt, 54)); var t := Bedien.text("Angezogen: %s" % Beute.daten(alt).name, 17, Bedien.MATT); t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(t)
		if Zustand.WARM[art] > 0 or alt != &"": _wert("Wärmt um", Zustand.WARM[art], Zustand.WARM[alt] if alt != &"" and alt != art else NAN, 1, "%.1f °")
		_wert("Gewicht", d.kg, Beute.daten(alt).kg if alt != &"" and alt != art else NAN, -1, "%.1f kg")
		if alt != &"" and alt != art: var u := urteil(art); _blatt.add_child(Bedien.text(["Schlechter als das, was du trägst", "Gleich warm", "Besser als das, was du trägst"][u + 1], 19, [ROT, Bedien.HELL, GRUEN][u + 1]))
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
	if Beute.daten(a).has("patronen"):
		Netz.bitte(kiste, "schuss_nehmen", [a, n])
		sp.ton("nehmen")
		return
	var frei := sp.inventar.max_kg - sp.inventar.gewicht(); var kg: float = Beute.daten(a).kg; var geht := n if kg <= 0 else mini(n, int((frei + 0.001) / kg))
	if sp._kleid_frei(a): geht = maxi(geht, 1)
	if geht <= 0: hud.meldung("Zu schwer. Leg erst etwas ab."); return
	var l := []; for i in geht: l.append(a)
	Netz.bitte(kiste, "nimm", [l]); sp.ton("nehmen")
func raus(a: StringName, n := 1) -> void:
	if is_instance_valid(kiste) and Beute.daten(a).has("patronen"):
		if sp.schuss_ablegen(kiste, a, n) > 0: sp.ton("nehmen")
	elif is_instance_valid(kiste):
		var l := []; for i in n: if sp.inventar.weg(a): l.append(a)
		if l: Netz.bitte(kiste, "einlagern", [l]); sp.ton("nehmen")
	else: zu_boden(a, n)
	fuelle()
func nimm_alles() -> void:
	if not is_instance_valid(kiste) or kiste.inhalt.is_empty(): return
	var frei := sp.inventar.max_kg - sp.inventar.gewicht(); var nimm := []; var l: Array = kiste.inhalt.duplicate()
	# Erst anziehbare Kleidung, dann genau die fehlende Menge und zuletzt nach Seltenheit.
	var fehlt := sp.bauen.fehlend()
	var belegt := {}
	var gesucht := []
	var restlich := []
	l.sort_custom(func(a: StringName, b: StringName) -> bool: return Beute.stufe(a) > Beute.stufe(b))
	for a: StringName in l:
		if sp._kleid_frei(a) and not belegt.has(Zustand.ORT[a]):
			belegt[Zustand.ORT[a]] = true
			nimm.append(a)
			if a == &"rucksack": frei += 6.0
		elif fehlt.get(a, 0) > 0:
			gesucht.append(a)
			fehlt[a] -= 1
		else: restlich.append(a)
	for a: StringName in gesucht + restlich:
		var kg: float = 0.0 if Beute.daten(a).has("patronen") else Beute.daten(a).kg
		if kg <= frei + 0.001:
			frei -= kg
			nimm.append(a)
	var rest := nimm.size() < l.size(); sp.ton("nehmen")
	if nimm: Netz.bitte(kiste, "nimm", [nimm])
	if rest: fuelle(); hud.meldung("Nicht alles passt. Der Rucksack ist zu schwer.")
	else: hud.schliesse()
func auf(k: Behaelter) -> void:
	kiste = k; if k and not k.geaendert.is_connected(fuelle): k.geaendert.connect(fuelle)
	_hier = null; _hinweise(); visible = true; fuelle()
