class_name Fussspuren
extends MultiMeshInstance3D
## Wer draussen geht, hinterlaesst Abdruecke: Figuren, Gegner und der Hund. Der Sturm weht sie zu.
## Jeder PC rechnet seine eigenen, sie muessen nicht uebertragen werden.

const ZAHL := 900
var _naechste := 0
var _letzte := {}               # Figur -> [Ort des letzten Abdrucks, links oder rechts]
var _putzen := 0.0
var _takt := 0.0

func _ready() -> void:
	var q := PlaneMesh.new(); q.size = Vector2.ONE; var m := ShaderMaterial.new(); m.shader = load("res://materialien/fussspur.gdshader"); m.render_priority = 1; q.material = m
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_custom_data = true; multimesh.mesh = q; multimesh.instance_count = ZAHL; multimesh.visible_instance_count = 0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-90, -1, -90), Vector3(180, 4, 190)); add_to_group("fussspuren")
static func jetzt() -> float: return Time.get_ticks_msec() / 1000.0
func _process(dt: float) -> void:
	_takt -= dt; if _takt > 0 or Netz.runde == null: return
	_takt = 0.05; var w: Welt = Netz.runde.get_node("Welt"); var m := multimesh.mesh.surface_get_material(0) as ShaderMaterial
	m.set_shader_parameter("jetzt", jetzt()); m.set_shader_parameter("haelt", lerpf(900.0, 90.0, clampf(w.sturm() / 1.4, 0, 1))); m.set_shader_parameter("hell", lerpf(0.05, 1.0, w.helligkeit()))
	_putzen -= 0.05
	if _putzen <= 0:
		_putzen = 10.0
		for figur in _letzte.keys():
			if not is_instance_id_valid(figur): _letzte.erase(figur)
	for f: Node3D in Netz.alle_figuren() + get_tree().get_nodes_in_group("gegner") + get_tree().get_nodes_in_group("hund"): _pruefe(f, w)
func _pruefe(f: Node3D, w: Welt) -> void:
	var id := f.get_instance_id(); var p := f.global_position; var hund := f is Hund; var a: Array = _letzte.get(id, []); if absf(p.y) > 0.25: _letzte.erase(id); return
	if a.is_empty() or p.distance_to(a[0]) > 3.0: _letzte[id] = [p, false]; return
	var weit := 0.34 if hund else 0.68; if p.distance_to(a[0]) < weit: return
	var r: Vector3 = p - a[0]; r.y = 0; r = r.normalized(); _letzte[id] = [p, not a[1]]; if w.ort(p)[0] != "Vorfeld": return
	drucke(p + r.cross(Vector3.UP) * (0.075 if hund else 0.11) * (1 if a[1] else -1), atan2(-r.x, -r.z) + randf_range(-0.09, 0.09), hund, a[1])
func drucke(p: Vector3, dreh: float, pfote: bool, rechts: bool) -> void:
	var g := Vector3(0.085, 1, 0.095) if pfote else Vector3(0.17, 1, 0.36)
	multimesh.set_instance_transform(_naechste, Transform3D(Basis(Vector3.UP, dreh) * Basis.from_scale(g), Vector3(p.x, 0.004 + 0.0000025 * _naechste, p.z)))
	multimesh.set_instance_custom_data(_naechste, Color(jetzt(), 1.0 if pfote else 0.0, 1.0 if rechts else 0.0))
	multimesh.visible_instance_count = maxi(multimesh.visible_instance_count, _naechste + 1)
	_naechste = (_naechste + 1) % ZAHL
