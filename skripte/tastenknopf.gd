extends Button
## Ein Knopf in den Einstellungen, der auf die naechste Taste wartet.
var aktion := ""
var _wartet := false
func _ready() -> void: add_to_group("tastenknopf"); toggle_mode = false; focus_mode = Control.FOCUS_NONE; pressed.connect(func() -> void: _wartet = true; text = "Taste drücken …"); zeige()
func zeige() -> void: _wartet = false; text = Einstellungen.taste(aktion)
func _input(e: InputEvent) -> void:
	if not _wartet: return
	if e is InputEventKey and e.pressed and not e.echo:
		get_viewport().set_input_as_handled(); if e.physical_keycode == KEY_ESCAPE: zeige(); return
		Einstellungen.umlegen(aktion, e.physical_keycode); get_tree().call_group("tastenknopf", "zeige")
	elif e is InputEventMouseButton and e.pressed:
		get_viewport().set_input_as_handled(); if e.button_index in [MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2]: Einstellungen.umlegen(aktion, -e.button_index)
		get_tree().call_group("tastenknopf", "zeige")
