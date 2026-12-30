class_name Leiche
extends Behaelter
## Ein besiegter Gegner. Laesst sich durchsuchen.

var _g: Gestalt

func einrichten(gruppe: StringName, extra: Dictionary) -> void:
	titel = "Taschen"; suchzeit = 0.8; geraeusch = "reissverschluss"; inhalt.assign(extra.get("inhalt", []))
	_g = Gestalt.new(); _g.modell = Gegner.GRUPPEN[gruppe].modell; _g.variante = extra.get("variante", 0); _g.tot = true; _g.sturztempo = extra.get("stoss", 0.8); var r: Dictionary = Gegner.RAENGE.get(extra.get("rang", &""), {})
	if r: _g.eigen = r.farben; _g.scale = Vector3.ONE * r.groesse; titel = r.name
	add_child(_g)
	collision_layer = 8; collision_mask = 0
	var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(0.8, 0.45, 1.9); f.shape = b; f.position = Vector3(0, 0.22, 0.45); add_child(f)
func _ready() -> void:
	super(); add_to_group("leiche")
	if not Netz.runde.laeuft: _g._fall = 1.0
func hinweis(sp: Node) -> String: return "" if offen and inhalt.is_empty() else super(sp).replace(" öffnen", " durchsuchen")
