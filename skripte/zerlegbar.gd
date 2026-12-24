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

func zerlegen(_sp: Node) -> void: Netz.bitte(self, "zerlege")
func host_zerlege(id: int) -> void:
	if get_parent().is_queued_for_deletion(): return
	Netz.an(id, "bekommen", [ergibt, get_parent().global_position]); Netz.entferne(get_parent()); Netz.runde.laerm(global_position, 9.0)
