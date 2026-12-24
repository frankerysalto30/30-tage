class_name Ton
extends RefCounted
## Kurze Geraeusche an einem Ort in der Welt.

static func ort(k: Node3D, n: String, db := 0.0, streu := 0.06, weite := 6.0) -> void:
	if not k.is_inside_tree(): return
	var t := AudioStreamPlayer3D.new(); t.stream = load("res://sounds/%s.wav" % n); t.volume_db = db; t.unit_size = weite; t.max_distance = weite * 12; t.pitch_scale = randf_range(1 - streu, 1 + streu)
	k.add_child(t); t.finished.connect(t.queue_free); t.play()
