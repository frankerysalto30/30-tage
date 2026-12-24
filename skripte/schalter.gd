class_name Schalter
extends StaticBody3D
## Zugkette neben einem Rolltor. Gibt alles an das Tor weiter.
@export var ziel: NodePath
var _t: Tuer
func _ready() -> void: _t = get_node(ziel); collision_layer = 8; collision_mask = 0
func hinweis(sp: Node) -> String: return _t.hinweis(sp)
func zweit(sp: Node) -> String: return _t.zweit(sp)
func dauer() -> float: return _t.dauer()
func beginnt() -> void: pass
func benutzen(sp: Node) -> void: _t.benutzen(sp)
func zerlegen(sp: Node) -> void: _t.zerlegen(sp)
