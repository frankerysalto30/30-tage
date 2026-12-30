extends CanvasLayer
## Geteilte Rundenerinnerungen. Einspieler und Sprache laufen je Spieler lokal.
var team := {}
var rettungen := 0
var angriffe := 0
var start := -1.0
var einstieg := 0.6
var druck := 0.0
var takt := 0.0
var zuletzt: Array = []
var signalton := AudioStreamPlayer.new()
var titel: Label
var untertitel: Label
var rest := 0.0
var stimme := AudioStreamPlayer.new()
const ZEILEN := ["Hier ist Marit. Hört ihr mich? Sucht den Funkraum hinter der Personaltür.","Mehrere Leute am Zaun. Ihr habt noch etwa eine Stunde.","Ein Blizzard zieht auf. Sucht Schutz im Terminal.","Vorsicht, Eisregen. Die Tore frieren zu.","Die Temperatur fällt. Legt Brennstoff bereit.","Das Startfenster schließt um sechzehn Uhr.","Gate A, bitte kommen. Ich bleibe auf dieser Frequenz.","Wir sehen eure Scheinwerfer. Bleibt auf der Spur.","Die Bahn ist frei. Willkommen in Hövik.","Kommt rein. Lasst die nassen Stiefel an der Tür.","Euer Signal ist weg. Könnt ihr mich hören?"]
const SPRUECHE := [
	preload("res://sounds/marit00.ogg"),
	preload("res://sounds/marit01.ogg"),
	preload("res://sounds/marit02.ogg"),
	preload("res://sounds/marit03.ogg"),
	preload("res://sounds/marit04.ogg"),
	preload("res://sounds/marit05.ogg"),
	preload("res://sounds/marit06.ogg"),
	preload("res://sounds/marit07.ogg"),
	preload("res://sounds/marit08.ogg"),
	preload("res://sounds/marit09.ogg"),
	preload("res://sounds/marit10.ogg")
]
var abspann := false
var abschied := ""
var test := OS.has_environment("SPIEL_TEST") or DisplayServer.get_name() == "headless"

func _ready() -> void:
	add_to_group("merkbar")
	layer = 8
	signalton.bus = &"Musik"
	signalton.volume_db = -60
	signalton.stream = preload("res://sounds/sturm.ogg")
	add_child(signalton)
	stimme.volume_db = -3
	add_child(stimme)
	titel = _schrift(0.21, 32)
	titel.hide()
	untertitel = _schrift(0.70, 23)
	untertitel.hide()
	var hintergrund := StyleBoxFlat.new()
	hintergrund.bg_color = Color("091419e0")
	hintergrund.set_corner_radius_all(7)
	hintergrund.content_margin_top = 10
	hintergrund.content_margin_bottom = 10
	hintergrund.content_margin_left = 20
	hintergrund.content_margin_right = 20
	hintergrund.border_width_left = 3
	hintergrund.border_color = Color("edc983")
	untertitel.add_theme_stylebox_override("normal", hintergrund)

func _schrift(y: float, groesse: int) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", preload("res://schriften/Inter-Medium.otf"))
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color("0d171cdc"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(l)
	l.anchor_left = 0.14
	l.anchor_right = 0.86
	l.anchor_top = y
	l.anchor_bottom = y
	return l

func merken() -> Dictionary:
	return {"team": team.duplicate(true), "hilfe": rettungen, "angriff": angriffe}

func erinnern(d: Dictionary) -> void:
	team = d.get("team", {}).duplicate(true)
	rettungen = d.get("hilfe", 0)
	angriffe = d.get("angriff", 0)

func host_bilanz(id: int, zahlen: Array) -> void:
	if zahlen.size() != 4 or not Netz.namen.has(id): return
	for wert in zahlen:
		if not wert is int or wert < 0 or wert > 1000000: return
	team[Netz.namen[id]] = zahlen.duplicate()
	Netz.stand(self)

func summe() -> Array:
	var gesamt := [0, 0, 0, 0]
	for wer in team:
		for i in 4: gesamt[i] += team[wer][i]
	return gesamt

func anfang() -> void:
	if not test and get_parent().get_node("Welt").tag() == 1: start = 0

func funk(index: int, zusatz := "") -> void:
	var satz: String = ZEILEN[index]
	if abspann: abschied = satz
	if test: return
	untertitel.text = "MARIT   /   " + satz + zusatz
	stimme.stop()
	stimme.stream = SPRUECHE[index]
	rest = maxf(4.0, stimme.stream.get_length() + 0.6)
	if Einstellungen.funkstimme and Einstellungen.laut > 0: stimme.play()

func _anfahrt(sp: Spieler, dt: float) -> void:
	if start < 0: return
	if start == 0:
		if sp.hud.offen() or not sp.bedienbar: return
		einstieg -= dt
		if einstieg > 0: return
		titel.show()
		titel.text = str(sp.welt.ort(sp.global_position)[0]).to_upper() + "    /    " + sp.welt.uhrzeit()
		funk(0)
	start += dt
	if start > 5.5 or sp.velocity.length_squared() > 0.25 or sp.hud.offen() or sp.liegt or Input.is_action_pressed("zielen") or Input.is_action_pressed("benutzen") or Input.is_action_pressed("angriff"):
		start = -1
		titel.text = ""
		sp.kamera.v_offset = 0
		return
	titel.modulate.a = smoothstep(0, 0.75, start) * (1.0 - smoothstep(3, 5, start))
	sp.kamera.v_offset = -0.46 * (1.0 - smoothstep(0, 4.5, start)) * Einstellungen.wackeln

func _process(dt: float) -> void:
	var r := get_parent()
	if not r.laeuft and not abspann: return
	var sp: Spieler = r.get_node("Spieler")
	if not abspann and not r.vorbei:
		takt -= dt
		if takt <= 0:
			takt = 1.0
			var z := sp.zaehler
			var neu := [z.koffer, z.zerlegt, z.gebaut, z.besiegt]
			if neu != zuletzt:
				zuletzt = neu
				Netz.bitte(self, "bilanz", [neu])
		_anfahrt(sp, dt)
	if stimme.playing and not Einstellungen.funkstimme: stimme.stop()
	rest -= dt
	untertitel.visible = rest > 0 and not sp.hud.offen()
	untertitel.modulate.a = clampf(rest * 2.0, 0, 1)
	druck -= dt
	var ziel := -60.0
	if druck > 0: ziel = -17.0 if rest <= 0 else -25.0
	elif start > 0: ziel = -25.0
	if sp.welt.auge(): ziel = -60
	if ziel > -60 and not signalton.playing: signalton.play()
	signalton.volume_db = move_toward(signalton.volume_db, ziel, dt * (18 if ziel > -60 else 9))
	if signalton.volume_db <= -59.9: signalton.stop()

func ende(wie: String, sp: Spieler) -> String:
	abspann = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	start = -1
	sp.kamera.v_offset = 0
	titel.text = ""
	druck = 12.0
	var z := sp.zaehler
	team[Netz.namen.get(Netz.id(), Einstellungen.name_)] = [z.koffer, z.zerlegt, z.gebaut, z.besiegt]
	var s := summe()
	var zeile := "Gemeinsam" if team.size() > 1 else "Deine Runde"
	if wie == "tot": funk(6)
	elif wie == "eis": funk(7)
	elif wie == "entkommen": funk(8)
	elif wie == "knapp": funk(9)
	else: funk(10)
	return "Marit · „" + abschied + "“\n" + "%s   /   %d durchsucht · %d zerlegt · %d gebaut · %d besiegt\n%d Rettungen · %d Überfälle" % [zeile, s[0], s[1], s[2], s[3], rettungen, angriffe]
