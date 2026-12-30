extends Node3D
## Reine Darstellung. Uhr und Wetter kommen vom Host.
var scheiben: Array[ShaderMaterial] = []
var boden: ShaderMaterial
var defekt: Light3D
var takter := 0.0
var wind := 0.0
var blaetter: Array[Node3D] = []
var welt: Welt

func _ready() -> void:
	welt = get_parent().get_node("Welt")
	var flur := get_parent().get_node("Gebaeude/Boden") as MeshInstance3D
	boden = flur.material_override.duplicate()
	flur.material_override = boden
	for m: MeshInstance3D in get_parent().find_children("Scheibe*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and m.material_override.shader == preload("res://materialien/eisglas.gdshader"):
			m.material_override = m.material_override.duplicate()
			scheiben.append(m.material_override)
	for l: Light3D in get_tree().get_nodes_in_group("flackern"):
		if l.global_position.x > 20 and l.global_position.z < 0:
			defekt = l
			break
	for i in 6:
		var zettel: Node3D = preload("res://modelle/notiz.glb").instantiate()
		add_child(zettel)
		blaetter.append(zettel)
		zettel.scale *= 0.74
	_klima()

func _klima() -> void:
	var kalt := clampf((-welt.draussen() - 9) / 25, 0, 1)
	wind = 0 if welt.dicht or welt.auge() else clampf(welt.sturm(), 0, 1.4)
	boden.set_shader_parameter("verwehung", wind * 0.32 + kalt * 0.15)
	for m in scheiben: m.set_shader_parameter("reif", (kalt - 0.3) * 0.31)

func _process(dt: float) -> void:
	takter -= dt
	if takter <= 0:
		takter = 1.0
		_klima()
	var zeit := welt.stunde * 18
	if defekt:
		var dip := smoothstep(0.80, 0.99, sin(zeit * 0.63)) * smoothstep(0.1,0.9,sin(zeit * 1.4))
		defekt.light_energy = float(defekt.get_meta("kraft")) * (1.0 if Einstellungen.ruhiges_bild else 1.0 - 0.58 * dip)
	for i in blaetter.size():
		var p := zeit * (0.54 + 0.06*i) + i * 5.3
		var hub := maxf(0, sin(p)) * wind
		blaetter[i].position = Vector3(2.4 + i * 0.45 + hub * 0.23, 0.023 + hub * 0.12, -8.1 + (i%3)*0.43 + hub * 0.6)
		blaetter[i].rotation = Vector3(hub * 0.65, i * 2.5 + hub, hub * 0.37)
