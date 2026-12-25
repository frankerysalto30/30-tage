class_name Ton
extends RefCounted
## Kurze Geraeusche an einem Ort in der Welt.

static func ort(k: Node3D, n: String, db := 0.0, streu := 0.06, weite := 6.0) -> void:
	if not k.is_inside_tree(): return
	var t := AudioStreamPlayer3D.new(); t.stream = load("res://sounds/%s.wav" % n); t.volume_db = db; t.unit_size = weite; t.max_distance = weite * 12; t.pitch_scale = randf_range(1 - streu, 1 + streu)
	k.add_child(t); t.finished.connect(t.queue_free); t.play()
## Welcher Schritt klingt hier? Draussen knirscht der Schnee, auf Treppen und im Flugzeug hallt Blech
static func schritt(p: Vector3) -> String:
	var w := Netz.runde.get_node_or_null("Welt") as Welt if Netz.runde else null; if w == null: return "schritt%d" % randi_range(1, 4)
	var o: String = w.ort(p)[0]
	if o == "Vorfeld" and absf(p.y) < 0.3: return "schnee%d" % randi_range(1, 4)
	return ("blech%d" if o in ["Tower", "Flugzeugkabine"] and p.y > 0.4 or o == "Vorfeld" else "schritt%d") % randi_range(1, 4)
