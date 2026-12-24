class_name Funk
extends StaticBody3D
## Das Funkgeraet. Jeden Tag meldet sich Marit aus Hoevik.
var _gehoert := 0
func _ready() -> void:
	collision_layer = 9; collision_mask = 0; add_to_group("funk"); add_child((load("res://modelle/funkgeraet.glb") as PackedScene).instantiate())
	var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(0.6, 0.35, 0.4); f.shape = b; f.position.y = 0.17; add_child(f)
func neues() -> bool: return _gehoert < Netz.runde.get_node("Welt").tag()
func hinweis(_sp: Node) -> String: return "Funkspruch anhören" if neues() else "Letzten Funkspruch wiederholen"
func zweit(_sp: Node) -> String: return ""
func dauer() -> float: return 0.0
func beginnt() -> void: pass
func benutzen(sp: Node) -> void:
	var w: Welt = sp.welt; _gehoert = w.tag(); sp.zaehler["funk"] = 1; Ton.ort(self, "funk", 0.0, 0.03)
	sp.hud.zeige_text("Kanal 7, Tag %d" % w.tag(), Geschichte.funk(w.tag(), w.fenster_tag()), "Marit, Hövik")
