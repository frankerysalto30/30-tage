class_name Tank
extends StaticBody3D
## Tankwagen: gibt einen vollen Kanister her, dann friert das Ventil zu.
var letzter := 0
func _ready() -> void: add_to_group("merkbar"); collision_mask = 0
## In langen Runden taut das Ventil seltener auf
func _pause() -> int: return ceili(Netz.tage / 5.0)
func _bereit() -> bool: return letzter == 0 or _tag() >= letzter + _pause()
func _tag() -> int: return Netz.runde.get_node("Welt").tag()
func hinweis(_sp: Node) -> String: return "Kerosin abfüllen" if _bereit() else "!Das Ventil ist zugefroren. Versuch es an Tag %d" % (letzter + _pause())
func zweit(_sp: Node) -> String: return ""
func dauer() -> float: return 5.0
func beginnt() -> void: Ton.ort(self, "zerlegen", -6.0)
func benutzen(_sp: Node) -> void: Netz.bitte(self, "fuelle")
func host_fuelle(id: int) -> void:
	if not _bereit(): return
	letzter = _tag(); Netz.stand(self); Netz.an(id, "bekommen", [[&"kanister"], global_position + global_basis.x * 2.2])
func merken() -> Dictionary: return {"l": letzter}
func erinnern(d: Dictionary) -> void: letzter = d.l
