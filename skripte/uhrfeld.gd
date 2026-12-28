class_name Uhrfeld
extends Control
## Oben rechts: Tag, Uhrzeit, Tageszeit und ein Balken bis zum naechsten Tag.

## Ab Stunde, Name, Farbe. Ein Tag geht von 7 Uhr bis 7 Uhr (welt.gd: tag())
const ZEITEN := [[7.0, "Morgen", Color(0.95, 0.72, 0.42)], [11.0, "Mittag", Color(0.98, 0.90, 0.62)], [14.0, "Nachmittag", Color(0.90, 0.78, 0.50)], [18.0, "Abend", Color(0.70, 0.45, 0.50)], [22.0, "Nacht", Color(0.28, 0.36, 0.62)]]
const BREITE := 300.0
var sp: Spieler
var _alt := ""
func _init(s: Spieler) -> void: sp = s; custom_minimum_size = Vector2(BREITE, 118); mouse_filter = Control.MOUSE_FILTER_IGNORE
static func zeit(uhr: float) -> int:
	var h := uhr if uhr >= 7.0 else uhr + 24.0; var n := 0
	for i in ZEITEN.size(): if h >= ZEITEN[i][0]: n = i
	return n
## Was als Naechstes kommt, in einem Satz
func hinweis() -> String:
	var u := sp.welt.uhr(); var rest := fposmod(7.0 - u, 24.0); var std := "%d Std." % ceili(rest) if rest > 1 else "%d Min." % ceili(rest * 60)
	if sp.welt.ist_nacht(): return "Schlafen möglich.  Tag %d ab 7 Uhr, in %s" % [sp.welt.tag() + 1, std]
	return "Schlafen ab 18 Uhr.  Tag %d ab 7 Uhr" % (sp.welt.tag() + 1)
func _process(_dt: float) -> void:
	if not is_visible_in_tree(): return
	if Engine.get_process_frames() % 6 == 0: queue_redraw()
	if not Netz.runde or not Netz.runde.laeuft: return
	var n: String = ZEITEN[zeit(sp.welt.uhr())][1]
	if n != _alt:
		if _alt != "" and not sp.schlaeft and sp.lebt:
			match n:
				"Mittag": sp.meldung("Es ist Mittag. Noch sieben Stunden Tageslicht.")
				"Abend": sp.meldung("Es wird Abend. Ab jetzt könnt ihr schlafen. Um 20 Uhr geht das Notlicht aus.")
				"Nacht": sp.meldung("Es ist Nacht. Der nächste Tag beginnt um 7 Uhr.")
		_alt = n
func _t(p: Vector2, t: String, g: int, f: Color, wie := HORIZONTAL_ALIGNMENT_RIGHT, b := BREITE) -> void:
	var s := get_theme_default_font(); draw_string_outline(s, p, t, wie, b, g, 7, Color(0, 0, 0, 0.65)); draw_string(s, p, t, wie, b, g, f)
func _draw() -> void:
	var u := sp.welt.uhr(); var n := zeit(u)
	_t(Vector2(0, 28), "Tag %d von %d" % [sp.welt.tag(), sp.welt.fenster_tag()], 24, Bedien.HELL, HORIZONTAL_ALIGNMENT_LEFT); _t(Vector2(0, 28), sp.welt.uhrzeit(), 30, Bedien.HELL)
	# Der Tag als Balken, von 7 bis 7 Uhr
	var y := 46.0; var h := fposmod(u - 7.0, 24.0)
	for i in ZEITEN.size():
		var a: float = ZEITEN[i][0] - 7.0; var b: float = (ZEITEN[i + 1][0] if i + 1 < ZEITEN.size() else 31.0) - 7.0; var x0 := a / 24.0 * BREITE; var x1 := b / 24.0 * BREITE - 2
		draw_rect(Rect2(x0 - 1, y - 1, x1 - x0 + 2, 11), Color(0, 0, 0, 0.55)); draw_rect(Rect2(x0, y, x1 - x0, 9), Color(ZEITEN[i][2], 0.95 if i == n else 0.38))
	var x := h / 24.0 * BREITE; draw_rect(Rect2(x - 2.5, y - 5, 5, 19), Color(0, 0, 0, 0.7)); draw_rect(Rect2(x - 1.5, y - 4, 3, 17), Color.WHITE)
	_t(Vector2(0, 80), ZEITEN[n][1], 20, (ZEITEN[n][2] as Color).lightened(0.25), HORIZONTAL_ALIGNMENT_LEFT)
	_t(Vector2(0, 80), "%d bis %d Uhr" % [ZEITEN[n][0], ZEITEN[(n + 1) % ZEITEN.size()][0]], 16, Bedien.MATT); _t(Vector2(-200, 104), hinweis(), 16, Bedien.HELL, HORIZONTAL_ALIGNMENT_RIGHT, BREITE + 200)
