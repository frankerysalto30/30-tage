class_name Zerlegbar
extends StaticBody3D
## Moebel oder Palette, aus der sich mit gehaltenem X Baumaterial gewinnen laesst.

@export var bezeichnung := "Palette"
@export var ergibt: Array[StringName] = [&"holz", &"holz", &"holz"]
@export var braucht_multitool := false

func hinweis(_sp: Node) -> String: return ""
func dauer() -> float: return 0.0
func benutzen(_sp: Node) -> void: pass

func zweit(sp: Node) -> String:
	if braucht_multitool and not sp.inventar.hat(&"multitool"): return "!%s: zum Zerlegen fehlt ein Multitool" % bezeichnung
	return "%s zerlegen  (%s)" % [bezeichnung, Beute.liste(ergibt)]

func zerlegen(sp: Node) -> void:
	for a in ergibt: sp.bekommen(a, get_parent().global_position)
	get_parent().queue_free()
