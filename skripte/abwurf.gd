extends Kiste
## Versorgungspaket aus Hoevik. Liegt auf dem Vorfeld, roter Rauch zeigt allen, wo.
var _licht: OmniLight3D
func _ready() -> void:
	titel = "Versorgungspaket"; modell = "kiste_metall"; suchzeit = 2.5; masse = Vector3(1.0, 0.6, 0.6); super(); add_to_group("abwurf")
	_licht = OmniLight3D.new(); _licht.light_color = Color(1.0, 0.16, 0.08); _licht.omni_range = 22; _licht.position = Vector3(0.7, 0.5, 0.4); add_child(_licht)
	var bauer: Bauwerk = load("res://skripte/feuertonne.gd").new()
	var r: GPUParticles3D = bauer._teilchen(90, 6.0, Vector3(0.1, 0.05, 0.1), 2.0, 2.2, [Color(0.9, 0.10, 0.05, 0.0), Color(0.75, 0.09, 0.05, 0.34), Color(0.5, 0.07, 0.05, 0.2), Color(0.2, 0.05, 0.05, 0.0)], 0.7)
	bauer.remove_child(r); add_child(r); r.position = Vector3(0.7, 0.2, 0.4); r.visibility_aabb = AABB(Vector3(-6, -1, -6), Vector3(12, 16, 12)); bauer.free()
func _process(_dt: float) -> void: var t := Time.get_ticks_msec() / 1000.0; _licht.light_energy = 0.0 if offen and inhalt.is_empty() else 9.0 + 3.0 * sin(t * 17) * sin(t * 5.3)
