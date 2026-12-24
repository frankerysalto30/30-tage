extends Bauwerk
## Dosenalarm und Nagelbrett: liegen da und warten auf ungebetenen Besuch. Gegner sehen sie nicht.
var _pause := 0.0
func _ready() -> void: super(); collision_layer = 8
func _physics_process(dt: float) -> void:
	if not Netz.host(): return
	_pause -= dt
	if _pause > 0: return
	_pause = 0.1; var m: Vector3 = PLAENE[art].masse / 2
	for g: Gegner in get_tree().get_nodes_in_group("gegner"):
		var p := to_local(g.global_position)
		if absf(p.x) > m.x + 0.15 or absf(p.z) > m.z + 0.25 or absf(p.y) > 1: continue
		if art == &"alarm":
			_pause = 12.0; Netz.zeige("klang", [global_position, "dosen", 8.0, 22.0]); var o: Array = Netz.runde.get_node("Welt").ort(global_position); Netz.melde("Der Dosenalarm scheppert! (%s)" % o[0])
		else:
			g.host_treffer(0, 45.0, Vector3.UP * 0.1, false, 3.0, false); Netz.zeige("treffer", [global_position + Vector3(0, 0.1, 0), "hart"]); Netz.entferne(self)
		return
