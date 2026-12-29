class_name Ton
extends RefCounted
## Kurze Geraeusche an einem Ort in der Welt.

static func ort(k: Node3D, n: String, db := 0.0, streu := 0.06, weite := 6.0) -> void:
	if not k.is_inside_tree(): return
	var t := AudioStreamPlayer3D.new(); t.stream = load("res://sounds/%s.wav" % n); t.volume_db = db; t.unit_size = weite; t.max_distance = weite * 12; t.pitch_scale = randf_range(1 - streu, 1 + streu)
	var quelle := k.global_position
	if n.begins_with("ruf") or n.begins_with("schmerz"): quelle.y += 1.45
	elif n.begins_with("schritt") or n.begins_with("blech") or n.begins_with("schnee"): quelle.y += 0.15
	t.bus = raumklang(quelle, verdeckt(k, quelle))
	k.add_child(t); t.global_position = quelle; t.finished.connect(t.queue_free); t.play()
## Welcher Schritt klingt hier? Draussen knirscht der Schnee, auf Treppen und im Flugzeug hallt Blech
static func schritt(p: Vector3) -> String:
	var w := Netz.runde.get_node_or_null("Welt") as Welt if Netz.runde else null; if w == null: return "schritt%d" % randi_range(1, 4)
	var o: String = w.ort(p)[0]
	if o == "Vorfeld" and absf(p.y) < 0.3: return "schnee%d" % randi_range(1, 4)
	return ("blech%d" if o in ["Tower", "Flugzeugkabine"] and p.y > 0.4 or o == "Vorfeld" else "schritt%d") % randi_range(1, 4)

# Ein gemeinsamer Effekt pro Raumtyp. Hintergrundmusik und Menüs bleiben trocken.
static func raumklang(p: Vector3, verdeckt := false) -> StringName:
	if not is_instance_valid(Netz.runde): return &"Master"
	var welt := Netz.runde.get_node_or_null("Welt") as Welt
	if welt == null: return &"Master"
	var ortsname: String = welt.ort(p)[0]
	var halle := ortsname in ["Hangar", "Abflughalle", "Frachthalle", "Gepäckausgabe"]
	if not halle and not verdeckt: return &"Master"
	var kanal: StringName = &"Halle" if halle else &"Hinter Wand"
	if halle and verdeckt: kanal = &"Halle hinter Wand"
	if AudioServer.get_bus_index(kanal) >= 0: return kanal
	var i := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(i, kanal)
	if verdeckt:
		var filter := AudioEffectLowPassFilter.new()
		filter.cutoff_hz = 1550.0
		AudioServer.add_bus_effect(i, filter)
		AudioServer.set_bus_volume_db(i, -7.0)
	if halle:
		var hall := AudioEffectReverb.new()
		hall.room_size = 0.69
		hall.damping = 0.57
		hall.wet = 0.19
		hall.dry = 1.0
		hall.predelay_msec = 36.0
		AudioServer.add_bus_effect(i, hall)
	return kanal

static func verdeckt(k: Node3D, quelle: Vector3) -> bool:
	var kamera := k.get_viewport().get_camera_3d()
	if kamera == null: return false
	var delta := kamera.global_position - quelle
	if delta.length_squared() < 4.0: return false
	var strahl := PhysicsRayQueryParameters3D.create(quelle + delta.normalized() * 0.12, kamera.global_position, 33)
	return not k.get_world_3d().direct_space_state.intersect_ray(strahl).is_empty()
