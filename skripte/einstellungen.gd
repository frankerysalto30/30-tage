extends Node
## Maus, Lautstaerke, Grafikstufe. Wird auf dem PC gespeichert. Legt auch die Tasten fest.

const DATEI := "user://einstellungen.cfg"
const STUFEN := ["Niedrig", "Mittel", "Hoch"]
var maus := 1.0
var laut := 0.8
var stufe := 1
var vollbild := true
var name_ := "Spieler"        # so sehen dich die Mitspieler

func _enter_tree() -> void:
	for t: Array in [["vor", KEY_W, KEY_UP], ["zurueck", KEY_S, KEY_DOWN], ["links", KEY_A, KEY_LEFT], ["rechts", KEY_D, KEY_RIGHT], ["springen", KEY_SPACE], ["rennen", KEY_SHIFT], ["ducken", KEY_CTRL, KEY_C], ["benutzen", KEY_E], ["lampe", KEY_F], ["rucksack", KEY_TAB, KEY_I], ["pause", KEY_ESCAPE], ["alles", KEY_R], ["zerlegen", KEY_X], ["bauen", KEY_B], ["plan", KEY_M], ["waffe1", KEY_1], ["waffe2", KEY_2], ["waffe3", KEY_4, KEY_G], ["waffe_weg", KEY_3, KEY_H], ["heilen", KEY_5], ["essen", KEY_6], ["fernglas", KEY_V], ["einlagern", KEY_Q], ["auftraege", KEY_J]]:
		InputMap.add_action(t[0])
		for i in range(1, t.size()):
			var e := InputEventKey.new(); e.physical_keycode = t[i]; InputMap.action_add_event(t[0], e)
	for t: Array in [["angriff", MOUSE_BUTTON_LEFT], ["zielen", MOUSE_BUTTON_RIGHT]]:
		InputMap.add_action(t[0]); var e := InputEventMouseButton.new(); e.button_index = t[1]; InputMap.action_add_event(t[0], e)
	var c := ConfigFile.new()
	if c.load(DATEI) == OK:
		maus = clampf(c.get_value("s", "maus", maus), 0.2, 3.0); laut = clampf(c.get_value("s", "laut", laut), 0, 1)
		stufe = clampi(c.get_value("s", "stufe", stufe), 0, 2); vollbild = c.get_value("s", "vollbild", vollbild); name_ = str(c.get_value("s", "name_", name_)).left(16)

func _ready() -> void:
	get_tree().scene_changed.connect(anwenden)
	anwenden.call_deferred()

func speichern() -> void:
	var c := ConfigFile.new()
	for k: String in ["maus", "laut", "stufe", "vollbild", "name_"]: c.set_value("s", k, get(k))
	c.save(DATEI)

func anwenden() -> void:
	AudioServer.set_bus_volume_linear(0, laut)
	if not OS.has_feature("editor") and DisplayServer.get_name() != "headless":
		var modus := DisplayServer.WINDOW_MODE_FULLSCREEN if vollbild else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != modus:
			DisplayServer.window_set_mode(modus)
			if not vollbild: DisplayServer.window_set_size(Vector2i(1600, 900))
	var vp := get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if stufe == 0 else Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = 0.7 if stufe == 0 else 1.0
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][stufe]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if stufe == 0 else Viewport.SCREEN_SPACE_AA_SMAA
	var we := get_tree().get_first_node_in_group("umgebung") as WorldEnvironment
	if we:
		var e := we.environment
		e.ssao_enabled = stufe >= 1; e.ssil_enabled = stufe >= 2; e.ssr_enabled = stufe >= 1; e.volumetric_fog_enabled = stufe >= 1
	for l: Light3D in get_tree().get_nodes_in_group("fensterlicht"): l.shadow_enabled = stufe >= 1
