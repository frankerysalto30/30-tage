class_name Uhrfeld
extends Control
## Oben rechts: Tag, Uhrzeit, Tageszeit und ein Balken bis zum naechsten Tag.

## Ab Stunde, Name, Farbe. Ein Tag geht von 7 Uhr bis 7 Uhr (welt.gd: tag())
const ZEITEN := [[7.0, "Morgen", Color(0.95, 0.72, 0.42)], [11.0, "Mittag", Color(0.98, 0.90, 0.62)], [14.0, "Nachmittag", Color(0.90, 0.78, 0.50)], [18.0, "Abend", Color(0.70, 0.45, 0.50)], [22.0, "Nacht", Color(0.28, 0.36, 0.62)]]
const BREITE := 324.0
var sp: Spieler
var _alt := ""
func _init(s: Spieler) -> void: sp = s; custom_minimum_size = Vector2(BREITE, 88); mouse_filter = Control.MOUSE_FILTER_IGNORE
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
var _tafel := Bedien.tafel(0)
func _draw() -> void:
	var u := sp.welt.uhr()
	var n := zeit(u)
	var h := fposmod(u - 7.0, 24.0)
	var breite := BREITE - 32
	draw_style_box(_tafel, Rect2(Vector2.ZERO, size))
	draw_string(Bedien.FETT, Vector2(16, 29), "TAG %02d / %02d" % [sp.welt.tag(), sp.welt.fenster_tag()], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Bedien.GELB)
	draw_string(Bedien.FETT, Vector2(16, 31), sp.welt.uhrzeit(), HORIZONTAL_ALIGNMENT_RIGHT, breite, 25, Bedien.HELL)
	for i in ZEITEN.size():
		var a: float = ZEITEN[i][0] - 7.0
		var b: float = (ZEITEN[i + 1][0] if i + 1 < ZEITEN.size() else 31.0) - 7.0
		draw_rect(Rect2(16 + a / 24 * breite, 43, (b - a) / 24 * breite - 2, 5), Color(ZEITEN[i][2], 1.0 if i == n else 0.52))
	draw_rect(Rect2(15 + h / 24 * breite, 39, 3, 13), Color.WHITE)
	draw_string(get_theme_default_font(), Vector2(16, 73), ZEITEN[n][1], HORIZONTAL_ALIGNMENT_LEFT, breite, 16, Bedien.HELL)
	var nacht := sp.welt.ist_nacht()
	var info := "Schlafen · Tag %d um 7" % (sp.welt.tag() + 1) if nacht else "Schlafen ab 18 · Tag %d um 7" % (sp.welt.tag() + 1)
	draw_string(get_theme_default_font(), Vector2(16, 73), info, HORIZONTAL_ALIGNMENT_RIGHT, breite, 14, Bedien.MATT)
