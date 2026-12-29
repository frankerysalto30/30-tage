extends CanvasLayer
## F8 misst nur auf Wunsch. Die letzten 240 Bilder enthalten auch kurze Hänger.
var anzeige := Label.new()
var werte := PackedFloat32Array()
var takt := 0.0
func _ready() -> void:
	layer = 90
	anzeige.position = Vector2(18, 188)
	anzeige.add_theme_font_override("font", Bedien.FETT)
	anzeige.add_theme_font_size_override("font_size", 16)
	anzeige.add_theme_stylebox_override("normal", Bedien.tafel(8))
	add_child(anzeige)
	hide()
	set_process(false)
func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F8:
		visible = not visible
		werte.clear()
		takt = 0
		set_process(visible)
		get_viewport().set_input_as_handled()
func _process(dt: float) -> void:
	if dt <= 0: return
	if werte.size() >= 240: werte.remove_at(0)
	werte.append(dt * 1000)
	takt -= dt
	if takt > 0: return
	takt = 0.5
	var sortiert := werte.duplicate()
	sortiert.sort()
	var text := "%d FPS   ·   95 %% unter %.1f ms" % [Engine.get_frames_per_second(), sortiert[ceili(werte.size() * 0.95) - 1]]
	anzeige.text = text + "\n%d Zeichenaufrufe   ·   %.1f ms Physik" % [Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000]
