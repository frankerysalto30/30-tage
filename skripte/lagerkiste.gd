extends Kiste
## Selbst gebaute Kiste fuer die Basis. Steht allen offen und wird mitgespeichert.
func _ready() -> void:
	titel = "Lagerkiste"; modell = "kiste_holz"; super(); add_to_group("bauwerk"); add_to_group("lagerkiste"); offen = true; durchsucht = true
func hinweis(_sp: Node) -> String: return "Lagerkiste öffnen   (%d Dinge)" % inhalt.size()
func zweit(_sp: Node) -> String: return "Lagerkiste abbauen" if inhalt.is_empty() else ""
func zerlegen(_sp: Node) -> void: Netz.bitte(self, "zerlege")
func host_zerlege(id: int) -> void:
	if not inhalt.is_empty() or is_queued_for_deletion(): return
	Netz.an(id, "bekommen", [[&"holz", &"holz", &"holz"], global_position]); Netz.entferne(self)
