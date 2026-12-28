class_name Karte
extends Control
## Der Lageplan. Gross (Taste M) mit Marken zum Setzen, klein als Minimap oben rechts.
## Norden (Vorfeld) ist immer oben. Marken teilen sich alle Mitspieler (welt.gd: marken).

const MARKEN := {
	&"treff": ["Treffpunkt", Color(0.45, 0.88, 0.50)],
	&"beute": ["Beute", Color(0.95, 0.74, 0.20)],
	&"gefahr": ["Gefahr", Color(0.96, 0.36, 0.26)],
	&"lager": ["Unser Lager", Color(0.45, 0.72, 1.0)],
}
const FREUND := Color(0.45, 0.85, 1.0)
const WEITE := 24.0              # Minimap: so viele Meter nach jeder Seite

var sp: Spieler
var klein := false
var marke: StringName = &"treff" # was ein Klick auf die grosse Karte setzt
var _takt := 0

func _init(s: Spieler, klein_: bool) -> void:
	sp = s; klein = klein_; mouse_filter = Control.MOUSE_FILTER_IGNORE if klein else Control.MOUSE_FILTER_STOP; clip_contents = klein
func _process(_dt: float) -> void:
	if not is_visible_in_tree(): return
	_takt += 1; if _takt % (2 if klein else 5) == 0: queue_redraw()

func _mass() -> float: return size.x / (2.0 * WEITE) if klein else minf(size.x / 116.0, (size.y - 190) / 104.0)
func auf(x: float, z: float) -> Vector2:
	if klein: return size / 2 + Vector2(x - sp.global_position.x, z - sp.global_position.z) * _mass()
	return Vector2(size.x / 2 + 2 * _mass(), 100 + 65 * _mass()) + Vector2(x, z) * _mass()
func _ort(p: Vector2) -> Vector3: var q := (p - auf(0, 0)) / _mass(); return Vector3(q.x, 0, q.y)

func _gui_input(e: InputEvent) -> void:
	if klein or not (e is InputEventMouseButton and e.pressed): return
	var o := _ort(e.position)
	if e.button_index == MOUSE_BUTTON_LEFT and absf(o.x + 5) < 60 and o.z > -62 and o.z < 42: Netz.bitte(sp.welt, "marke", [marke, o]); sp.ton("klick", -14)
	elif e.button_index == MOUSE_BUTTON_RIGHT:
		var nah: StringName = &""; var d := 30.0
		for m: StringName in sp.welt.marken: var w := auf(sp.welt.marken[m][0].x, sp.welt.marken[m][0].z).distance_to(e.position); if w < d: d = w; nah = m
		if nah != &"": Netz.bitte(sp.welt, "marke", [nah, Vector3.INF]); sp.ton("klick", -18)
	else: return
	accept_event(); queue_redraw()

func _schrift(p: Vector2, t: String, g: int, f: Color, breite := -1.0, wie := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var s := get_theme_default_font(); draw_string_outline(s, p, t, wie, breite, g, 5, Color(0, 0, 0, 0.75)); draw_string(s, p, t, wie, breite, g, f)

func _draw() -> void:
	var m := _mass(); var s := get_theme_default_font(); var hell := Bedien.HELL; var matt := Bedien.MATT; var gelb := Bedien.GELB
	if klein: draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.028, 0.036, 0.80))
	else: _schrift(Vector2(60, 66), "Lageplan", 34, hell)
	draw_rect(Rect2(auf(-60, -60), Vector2(110, 51) * m), Color(0.55, 0.68, 0.8, 0.08))
	if not klein: draw_string(s, auf(-14, -52), "Vorfeld", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, matt)
	var eben := Welt.ORTE.filter(func(o: Array) -> bool: return not o[0] in ["Gepäckkeller", "Lounge"])
	for i in range(eben.size() - 1, -1, -1):
		var o: Array = eben[i]; var b: AABB = o[1]; var q := Rect2(auf(b.position.x, b.position.z), Vector2(b.size.x, b.size.z) * m).grow(-2); var fremd: bool = o[3] != &"" and Netz.runde.revier_lebt(o[3])
		draw_rect(q, Color(0.05, 0.065, 0.08)); draw_rect(q, Color(0.75, 0.25, 0.15, 0.22) if fremd else Color(0.8, 0.85, 0.9, 0.10)); draw_rect(q, Color(0.85, 0.88, 0.9, 0.55), false, 2.0)
		if sp.welt.frost(o[0]): draw_rect(q, Color(0.55, 0.78, 1.0, 0.22)); if not klein: draw_string(s, q.position + Vector2(6, q.size.y - 8), "zugefroren", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.65, 0.85, 1.0))
	# Keller, Lounge und Kabine liegen darunter oder darueber
	var hier: String = sp.welt.ort(sp.global_position)[0]; var tief := Color(0.45, 0.75, 1.0)
	for r: Array in Welt.KELLERPLAN: draw_rect(Rect2(auf(r[0], r[1]), Vector2(r[2] - r[0], r[3] - r[1]) * m), Color(tief, 0.30 if hier == "Gepäckkeller" else (0.0 if klein else 0.07)))
	for r: Array in Welt.TREPPEN: var p := auf(r[0], r[1]); draw_rect(Rect2(p - Vector2(9, 9), Vector2(18, 18)), Color(0.08, 0.16, 0.24)); draw_string(s, p + Vector2(-9, 6), r[2], HORIZONTAL_ALIGNMENT_CENTER, 18, 15, tief)
	if not klein: draw_string(s, Vector2(60, 94), "K  Treppe in den Gepäckkeller     L  Treppe zur Lounge     F  Flugzeugkabine", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, tief)
	for t: Tuer in get_tree().get_nodes_in_group("tuer"):
		var r := t.global_basis.x * (2.2 if t.tor else 0.6); var p: Vector3 = t.global_position; draw_line(auf(p.x - r.x, p.z - r.z), auf(p.x + r.x, p.z + r.z), Color(0.95, 0.35, 0.25) if t.riegel > 0 else gelb, 5.0 if not klein else 4.0)
	_namen(eben, m)
	if not klein: _spuren()
	_eigenes()
	# Sitzt jemand am Bodenradar im Tower, sehen alle, wo sich etwas bewegt
	if sp.welt.radar():
		if not klein: draw_string(s, Vector2(60, 120), "Bodenradar aus dem Tower", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.95, 0.5, 0.38))
		for g: Gegner in get_tree().get_nodes_in_group("gegner"): draw_circle(auf(g.global_position.x, g.global_position.z), 5, Color(0.95, 0.32, 0.22) if not Netz.runde.friede(g.gruppe) else Color(0.6, 0.8, 0.6), true, -1, true)
	for k: StringName in sp.welt.marken: _zeichne_marke(k)
	for f in Netz.alle_figuren(): if f != sp and f.lebt: _zeichne_freund(f)
	if sp.lebt: _pfeil(auf(sp.global_position.x, sp.global_position.z), -sp._blick.x, gelb, 1.0)
	if klein: draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.22), false, 2.0); draw_rect(Rect2(1, size.y - 25, size.x - 2, 24), Color(0.02, 0.025, 0.03, 0.88)); _schrift(Vector2(0, size.y - 8), hier, 15, hell, size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _namen(eben: Array, m: float) -> void:
	var s := get_theme_default_font(); var rot := Color(0.95, 0.5, 0.38)
	for o: Array in eben:
		var b: AABB = o[1]; var q := Rect2(auf(b.position.x, b.position.z), Vector2(b.size.x, b.size.z) * m); var fremd: bool = o[3] != &"" and Netz.runde.revier_lebt(o[3])
		if klein:
			# Name in die Mitte des sichtbaren Teils
			var teil := q.intersection(Rect2(Vector2(4, 4), size - Vector2(8, 30))); if teil.size.x < 50 or teil.size.y < 26: continue
			var gr := 13; while gr > 9 and s.get_string_size(o[0], HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > teil.size.x: gr -= 1
			if s.get_string_size(o[0], HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x <= teil.size.x: draw_string(s, teil.position + Vector2(0, 16), o[0], HORIZONTAL_ALIGNMENT_CENTER, teil.size.x, gr, rot if fremd else Color(Bedien.HELL, 0.75))
		elif q.size.x < 90: draw_string(s, Vector2(q.position.x - 150, q.position.y + (q.size.y / 2 if o[0] == "Funkraum" else 40.0)), o[0], HORIZONTAL_ALIGNMENT_RIGHT, 140, 16, Bedien.HELL)
		else:
			var oben: float = 22.0 if o[0] == "Abflughalle" else q.size.y / 2; draw_string(s, q.position + Vector2(0, oben), o[0], HORIZONTAL_ALIGNMENT_CENTER, q.size.x, 17 if s.get_string_size(o[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x < q.size.x else 11, Bedien.HELL)
			if fremd: draw_string(s, q.position + Vector2(0, oben + 20), Gegner.GRUPPEN[o[3]].name, HORIZONTAL_ALIGNMENT_CENTER, q.size.x, 14, rot)
func _spuren() -> void:
	if not (Netz.runde.auftraege.spuren or sp.herkunft == &"cockpit"): return
	var such := {}
	for k: Behaelter in get_tree().get_nodes_in_group("behaelter"): for a: StringName in Flugzeug.TEILE: if a in k.inhalt and not k.is_in_group("lagerkiste"): such[a] = k.global_position
	for a: StringName in such: var p := auf(such[a].x, such[a].z); draw_circle(p, 26, Color(Bedien.GELB, 0.22), true, -1, true); draw_arc(p, 26, 0, TAU, 40, Bedien.GELB, 2, true); draw_string(get_theme_default_font(), p + Vector2(-60, 44), Flugzeug.TEILE[a], HORIZONTAL_ALIGNMENT_CENTER, 120, 15, Bedien.GELB)
## Was man selbst gebaut hat: Feuer, Schlafplatz, Kisten
func _eigenes() -> void:
	for q: Array in [["feuertonne", &"feuertonne"], ["schlafplatz", &"schlafplatz"], ["lagerkiste", &"lagerkiste"], ["werkbank", &"werkbank"]]:
		for n: Node3D in get_tree().get_nodes_in_group(q[0]):
			var p := auf(n.global_position.x, n.global_position.z); if klein and not Rect2(Vector2.ZERO, size).has_point(p): continue
			var g := 22.0 if klein else 20.0; if q[0] == "feuertonne" and n.an: draw_circle(p, g * 0.75, Color(1.0, 0.5, 0.15, 0.35), true, -1, true)
			draw_texture_rect(Beute.symbol("bau_" + q[1]), Rect2(p - Vector2(g, g) / 2, Vector2(g, g)), false)
## Ausserhalb der Minimap: an den Rand ruecken. Gibt [Punkt, war draussen] zurueck
func _rand(p: Vector2) -> Array:
	if not klein: return [p, false]
	var r := Rect2(Vector2(15, 15), size - Vector2(30, 46)); if r.has_point(p): return [p, false]
	var m := r.get_center(); var d := p - m; var f := minf(absf(r.size.x / 2 / d.x) if d.x != 0 else 1e9, absf(r.size.y / 2 / d.y) if d.y != 0 else 1e9); return [m + d * f, true]
func _pfeil(p: Vector2, w: float, f: Color, g: float) -> void:
	var l := PackedVector2Array([p + Vector2(0, -13).rotated(w) * g, p + Vector2(8, 9).rotated(w) * g, p + Vector2(0, 5).rotated(w) * g, p + Vector2(-8, 9).rotated(w) * g]); draw_colored_polygon(l, f); l.append(l[0]); draw_polyline(l, Color(0, 0, 0, 0.7), 1.5, true)
func _zeichne_freund(f: Node3D) -> void:
	var p := auf(f.global_position.x, f.global_position.z); var q := _rand(p); var h := f.global_position.y - sp.global_position.y; var t: String = f.bezeichnung + (" ▲" if h > 2.2 else (" ▼" if h < -2.2 else ""))
	if f.liegt: t += " braucht Hilfe!"; draw_circle(q[0], 15 + 4 * sin(Time.get_ticks_msec() / 150.0), Color(1, 0.3, 0.2, 0.45), true, -1, true)
	_pfeil(q[0], (p - size / 2).angle() + PI / 2 if q[1] else -f.rotation.y, FREUND, 0.95)
	if klein:
		if q[1]: t += "  %d m" % sp.global_position.distance_to(f.global_position)
		var b := get_theme_default_font().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x; _schrift(Vector2(clampf(q[0].x - b / 2, 4, size.x - b - 4), q[0].y + (27 if q[0].y < size.y - 60 else -16)), t, 14, FREUND)
	else: _schrift(q[0] + Vector2(15, 6), t, 17, FREUND)
func _zeichne_marke(k: StringName) -> void:
	var d: Array = sp.welt.marken[k]; var f: Color = MARKEN[k][1]; var q := _rand(auf(d[0].x, d[0].z)); var p: Vector2 = q[0]; var g := 0.8 if klein else 1.15
	draw_colored_polygon([p, p + Vector2(-9, -16) * g, p + Vector2(0, -26) * g, p + Vector2(9, -16) * g], f); draw_circle(p + Vector2(0, -16) * g, 3.4 * g, Color(0.04, 0.05, 0.06), true, -1, true)
	if klein and q[1]: _schrift(p + Vector2(-22, 14), "%d m" % Vector2(d[0].x - sp.global_position.x, d[0].z - sp.global_position.z).length(), 12, f, 44, HORIZONTAL_ALIGNMENT_CENTER)
	elif not klein: _schrift(p + Vector2(14, -12), "%s%s" % [MARKEN[k][0], "  (%s)" % d[1] if Netz.namen.size() > 1 else ""], 16, f)
