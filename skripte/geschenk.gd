extends Kiste
## Ein eingepacktes Geschenk mit Schleife. Wer es hingelegt hat, weiss niemand.
var saat := 0
const PAPIER := [Color(0.42, 0.03, 0.035), Color(0.03, 0.20, 0.10), Color(0.05, 0.10, 0.28), Color(0.35, 0.33, 0.30)]
var _deckel2: Node3D
func _ready() -> void:
	titel = "Geschenk"; suchzeit = 1.4; geraeusch = "zerlegen"; masse = Vector3(0.5, 0.36, 0.4); add_to_group("behaelter"); add_to_group("merkbar"); add_to_group("besucher"); set_meta("art", &"geschenk")
	var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = masse; f.shape = b; f.position.y = masse.y / 2; add_child(f)
	var papier := StandardMaterial3D.new(); papier.albedo_color = PAPIER[saat % 4]; papier.roughness = 0.42; papier.metallic_specular = 0.6
	var band := StandardMaterial3D.new(); band.albedo_color = Color(0.72, 0.52, 0.16) if saat % 4 != 3 else Color(0.5, 0.03, 0.04); band.roughness = 0.3; band.metallic = 0.35
	_kasten(self, Vector3(0.5, 0.28, 0.4), Vector3(0, 0.14, 0), papier); _kasten(self, Vector3(0.505, 0.282, 0.05), Vector3(0, 0.14, 0), band); _kasten(self, Vector3(0.05, 0.282, 0.405), Vector3(0, 0.14, 0), band)
	_deckel2 = Node3D.new(); add_child(_deckel2); _deckel2.position = Vector3(0, 0.28, -0.2)
	_kasten(_deckel2, Vector3(0.52, 0.07, 0.42), Vector3(0, 0.035, 0.2), papier); _kasten(_deckel2, Vector3(0.525, 0.073, 0.05), Vector3(0, 0.035, 0.2), band); _kasten(_deckel2, Vector3(0.05, 0.073, 0.425), Vector3(0, 0.035, 0.2), band)
	for s: float in [-1.0, 1.0]:
		var r := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = 0.045; t.outer_radius = 0.066; r.mesh = t; r.material_override = band; r.scale = Vector3(1.0, 1.5, 0.7); r.rotation = Vector3(PI / 2, 0, 0.5 * s); r.position = Vector3(0.055 * s, 0.10, 0.2); _deckel2.add_child(r)
func _kasten(n: Node3D, g: Vector3, p: Vector3, m: Material) -> void:
	var i := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = g; i.mesh = b; i.material_override = m; i.position = p; n.add_child(i)
func _aufgehen(frisch: bool) -> void:
	if frisch: create_tween().tween_property(_deckel2, "rotation:x", -1.9, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else: _deckel2.rotation.x = -1.9
