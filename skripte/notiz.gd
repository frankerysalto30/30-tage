class_name Notiz
extends StaticBody3D
## Ein Zettel mit einem Stueck Geschichte.
@export var kennung := "busse"
func _ready() -> void:
	collision_layer = 8; collision_mask = 0; add_child((load("res://modelle/notiz.glb") as PackedScene).instantiate())
	var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(0.22, 0.06, 0.28); f.shape = b; add_child(f)
func hinweis(_sp: Node) -> String: return "%s lesen" % Geschichte.NOTIZEN[kennung][0]
func zweit(_sp: Node) -> String: return ""
func dauer() -> float: return 0.0
func beginnt() -> void: pass
func benutzen(sp: Node) -> void:
	var n: Array = Geschichte.NOTIZEN[kennung]; sp.ton("nehmen"); var neu := Logbuch.fund(kennung); Netz.bitte(Netz.runde.auftraege, "finde", [StringName(kennung)])
	sp.hud.zeige_text(n[0], Geschichte.lesetext(kennung), "%sNotiz %d von %d im Logbuch" % ["Neu.  " if neu else "", Logbuch.notizen.size(), Geschichte.NOTIZEN.size()])
