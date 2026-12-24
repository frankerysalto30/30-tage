extends "res://skripte/feuertonne.gd"
## Das Feuer im Lager einer Gruppe. Brennt immer, waermt jeden und laesst sich nicht abbauen.
func _ready() -> void:
	art = &"feuertonne"; super(); for g in ["feuer", "merkbar", "bauwerk", "feuertonne"]: remove_from_group(g)
	add_to_group("glut"); an = true; vorrat = 5.0; _zeige(); _licht.distance_fade_enabled = true; _licht.distance_fade_begin = 32; _licht.light_color = Color(1.0, 0.60, 0.28)
func hinweis(_sp: Node) -> String: return ""
func zweit(_sp: Node) -> String: return ""
