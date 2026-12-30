extends Node
## Maus, Lautstaerke, Grafikstufe. Wird auf dem PC gespeichert. Legt auch die Tasten fest.

const DATEI := "user://einstellungen.cfg"
const STUFEN := ["Niedrig", "Mittel", "Hoch"]
var maus := 1.0
var laut := 0.8
var stufe := 1
var ruhiges_bild := true
var vollbild := true
var sichtfeld := 72.0
var hell := 1.0               # Helligkeit
var wackeln := 1.0            # Kopfbewegung beim Gehen
var funkstimme := true
var musik := 0.8
var umgekehrt := false        # Maus oben und unten vertauscht
var ducken_schalten := false  # einmal druecken statt halten
var bilder := 0               # Bilder pro Sekunde: 0 = wie der Bildschirm
var schaerfe := 1.0           # Aufloesung der 3D-Ansicht
var hilfe := true             # Tastenhilfe unten
var minimap := true
var anzeige := 1.0            # Groesse der Bildschirmanzeige
var tasten := {}              # Aktion -> eigene Taste
const WERTE := ["funkstimme", "ruhiges_bild", "maus", "laut", "stufe", "vollbild", "name_", "sichtfeld", "hell", "wackeln", "musik", "umgekehrt", "ducken_schalten", "bilder", "schaerfe", "hilfe", "minimap", "anzeige", "tasten"]
const BILDER := [0, 60, 90, 144, -1]
## Was sich umlegen laesst, in dieser Reihenfolge
const AKTIONEN := [["vor", "Vorwärts"], ["zurueck", "Rückwärts"], ["links", "Links"], ["rechts", "Rechts"], ["springen", "Springen"], ["rennen", "Rennen"], ["ducken", "Ducken"], ["benutzen", "Benutzen"], ["zerlegen", "Zerlegen"], ["bauen", "Bauen"], ["rucksack", "Rucksack"], ["lampe", "Taschenlampe"], ["alles", "Nachladen, alles nehmen"], ["plan", "Lageplan"], ["auftraege", "Aufträge"], ["wahl", "Stärke wählen"], ["fernglas", "Fernglas"], ["einlagern", "In Kisten einlagern"], ["herstellen", "Herstellen"], ["weglegen", "Auf den Boden legen"], ["haende_frei", "Hände frei"], ["pruefen", "Waffe prüfen"], ["platz1", "Schnellplatz 1"], ["platz2", "Schnellplatz 2"], ["platz3", "Schnellplatz 3"], ["platz4", "Schnellplatz 4"], ["platz5", "Schnellplatz 5"], ["platz6", "Schnellplatz 6"], ["platz7", "Schnellplatz 7"], ["platz8", "Schnellplatz 8"], ["platz9", "Schnellplatz 9"], ["platz10", "Schnellplatz 10"]]
var _werk := {}               # Tasten ab Werk
var name_ := "Spieler"        # so sehen dich die Mitspieler

func _enter_tree() -> void:
	for t: Array in [["vor", KEY_W, KEY_UP], ["zurueck", KEY_S, KEY_DOWN], ["links", KEY_A, KEY_LEFT], ["rechts", KEY_D, KEY_RIGHT], ["springen", KEY_SPACE], ["rennen", KEY_SHIFT], ["ducken", KEY_CTRL, KEY_C], ["benutzen", KEY_E], ["lampe", KEY_F], ["rucksack", KEY_TAB, KEY_I], ["pause", KEY_ESCAPE], ["alles", KEY_R], ["zerlegen", KEY_X], ["bauen", KEY_B], ["plan", KEY_M], ["platz1", KEY_1], ["platz2", KEY_2], ["platz3", KEY_3], ["platz4", KEY_4], ["platz5", KEY_5], ["platz6", KEY_6], ["platz7", KEY_7], ["platz8", KEY_8], ["platz9", KEY_9], ["platz10", KEY_0], ["weglegen", KEY_G], ["haende_frei", KEY_H], ["herstellen", KEY_N], ["fernglas", KEY_V], ["einlagern", KEY_Q], ["auftraege", KEY_J], ["wahl", KEY_T], ["pruefen", KEY_K]]:
		InputMap.add_action(t[0])
		for i in range(1, t.size()):
			var e := InputEventKey.new(); e.physical_keycode = t[i]; InputMap.action_add_event(t[0], e)
	for t: Array in [["angriff", MOUSE_BUTTON_LEFT], ["zielen", MOUSE_BUTTON_RIGHT]]:
		InputMap.add_action(t[0]); var e := InputEventMouseButton.new(); e.button_index = t[1]; InputMap.action_add_event(t[0], e)
	for t: Array in AKTIONEN: _werk[t[0]] = InputMap.action_get_events(t[0])
	var c := ConfigFile.new()
	if c.load(DATEI) == OK:
		for k: String in WERTE:
			var w: Variant = c.get_value("s", k, get(k)); if typeof(w) == typeof(get(k)): set(k, w)
		maus = clampf(maus, 0.2, 3.0); laut = clampf(laut, 0, 1); musik = clampf(musik, 0, 1); stufe = clampi(stufe, 0, 2); name_ = name_.left(16); sichtfeld = clampf(sichtfeld, 55, 100); hell = clampf(hell, 0.6, 1.8); schaerfe = clampf(schaerfe, 0.5, 1.0); anzeige = clampf(anzeige, 0.8, 1.3); wackeln = clampf(wackeln, 0, 1)
	for a: String in tasten: _lege(a, tasten[a])
## Taste umlegen. Liegt sie schon woanders, tauschen die beiden
func umlegen(a: String, code: int) -> void:
	var alt := code_von(a)
	for t: Array in AKTIONEN: if t[0] != a and code_von(t[0]) == code: tasten[t[0]] = alt; _lege(t[0], alt)
	tasten[a] = code; _lege(a, code); speichern()
func tasten_zurueck() -> void:
	tasten = {}
	for a: String in _werk: InputMap.action_erase_events(a); for e: InputEvent in _werk[a]: InputMap.action_add_event(a, e)
	speichern()
func _lege(a: String, code: int) -> void:
	if not InputMap.has_action(a): return
	InputMap.action_erase_events(a)
	if code < 0: var m := InputEventMouseButton.new(); m.button_index = -code as MouseButton; InputMap.action_add_event(a, m)
	else: var e := InputEventKey.new(); e.physical_keycode = code as Key; InputMap.action_add_event(a, e)
func code_von(a: String) -> int:
	for e: InputEvent in InputMap.action_get_events(a):
		if e is InputEventKey: return (e as InputEventKey).physical_keycode
		if e is InputEventMouseButton: return -(e as InputEventMouseButton).button_index
	return 0
## So heisst die Taste auf dieser Tastatur
func taste(a: String) -> String:
	var c := code_von(a); if c < 0: return {-3: "Mitte", -8: "Maus 4", -9: "Maus 5"}.get(c, "Maus %d" % -c)
	var k: int = DisplayServer.keyboard_get_keycode_from_physical(c as Key) if DisplayServer.get_name() != "headless" else c; if k == 0: k = c
	return {KEY_SPACE: "Leertaste", KEY_SHIFT: "Umschalt", KEY_CTRL: "Strg", KEY_TAB: "Tab", KEY_ALT: "Alt", KEY_UP: "Hoch", KEY_DOWN: "Runter", KEY_LEFT: "Links", KEY_RIGHT: "Rechts", KEY_ENTER: "Eingabe"}.get(k, OS.get_keycode_string(k as Key))

func _ready() -> void:
	get_tree().scene_changed.connect(anwenden)
	anwenden.call_deferred()

func speichern() -> void:
	var c := ConfigFile.new()
	for k: String in WERTE: c.set_value("s", k, get(k))
	c.save(DATEI)

func anwenden() -> void:
	AudioServer.set_bus_volume_linear(0, laut)
	if AudioServer.get_bus_index("Musik") < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, "Musik")
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Musik"), musik)
	if DisplayServer.get_name() != "headless": DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bilder == 0 else DisplayServer.VSYNC_DISABLED); Engine.max_fps = maxi(bilder, 0)
	if not OS.has_feature("editor") and DisplayServer.get_name() != "headless":
		var modus := DisplayServer.WINDOW_MODE_FULLSCREEN if vollbild else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != modus:
			DisplayServer.window_set_mode(modus)
			if not vollbild: DisplayServer.window_set_size(Vector2i(1600, 900))
	var vp := get_viewport()
	# Verdeckte Objekte nicht abrupt ausblenden. Bei reduzierter Auflösung nicht nachschärfen.
	vp.use_occlusion_culling = not ruhiges_bild
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if not ruhiges_bild and (stufe == 0 or schaerfe < 0.99) else Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = (0.7 if stufe == 0 else 1.0) * schaerfe
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][stufe]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if ruhiges_bild or stufe == 0 else Viewport.SCREEN_SPACE_AA_SMAA
	var we := get_tree().get_first_node_in_group("umgebung") as WorldEnvironment
	if we:
		var e := we.environment; e.adjustment_brightness = hell
		e.ssao_radius = 0.68
		e.ssao_intensity = 1.6
		e.ssao_detail = 0.7
		e.ssao_enabled = stufe >= 1 and not ruhiges_bild
		e.ssil_enabled = stufe >= 2 and not ruhiges_bild
		e.ssr_enabled = stufe >= 2 and not ruhiges_bild
		e.volumetric_fog_enabled = stufe >= 1
	for l: Light3D in get_tree().get_nodes_in_group("fensterlicht"): l.shadow_enabled = stufe >= 1
	for l: Light3D in get_tree().get_nodes_in_group("flackern"):
		if not l.has_meta("ursprung_schatten"): l.set_meta("ursprung_schatten", l.shadow_enabled)
		l.shadow_enabled = stufe > 0 and not ruhiges_bild and l.get_meta("ursprung_schatten")
		if l is OmniLight3D or l is SpotLight3D:
			l.distance_fade_enabled = true
			l.distance_fade_begin = 32.0 if stufe >= 2 else 23.0
			l.distance_fade_shadow = 19.0 if stufe >= 2 else 13.0
			l.distance_fade_length = 9.0
