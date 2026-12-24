class_name Kiste
extends Behaelter
## Kiste, Spind, Truhe, Regal, Container: ein Modell mit Klappe (Knoten "Deckel").

@export var modell := "kiste_holz"
@export var masse := Vector3(1.14, 0.66, 0.8)
## Drehung der Klappe beim Oeffnen, in Grad
@export var klappe := Vector3(-105, 0, 0)
## Vorratslager einer Gruppe: wird jeden Morgen etwas aufgefuellt
@export var lager: StringName = &""

func _ready() -> void:
	super()
	add_child((load("res://modelle/%s.glb" % modell) as PackedScene).instantiate())
	var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = masse; f.shape = b; f.position.y = masse.y / 2; add_child(f)
	if lager != &"": add_to_group("lager")
func host_nimm(id: int, was: Array) -> void:
	if lager == Tausch.FREMD: Netz.runde.bruch()
	super(id, was)
func host_oeffne(id: int, leise := false) -> void:
	if not offen and is_in_group("abwurf"): Netz.runde.auftraege.ereignis("oeffne", &"abwurf", id)
	super(id, leise)
func _aufgehen(frisch: bool) -> void:
	var d := find_child("Deckel", true, false) as Node3D
	if d == null: return
	if frisch: create_tween().tween_property(d, "rotation_degrees", klappe, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else: d.rotation_degrees = klappe
func hinweis(sp: Node) -> String:
	if offen and inhalt.is_empty(): return "!%s ist leer" % titel if lager == &"" else "!Heute leer. Morgen legen sie wieder etwas hinein"
	return super(sp)
