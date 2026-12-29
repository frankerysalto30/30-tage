class_name Funk
extends StaticBody3D
## Das Funkgeraet. Jeden Tag meldet sich Marit aus Hoevik.
var _gehoert := 0
func _ready() -> void:
	collision_layer = 9; collision_mask = 0; add_to_group("funk"); add_child((load("res://modelle/funkgeraet.glb") as PackedScene).instantiate())
	var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(0.6, 0.35, 0.4); f.shape = b; f.position.y = 0.17; add_child(f)
func neues() -> bool: return _gehoert < Netz.runde.get_node("Welt").tag()
func hinweis(_sp: Node) -> String:
	if not neues() and Netz.runde.auftraege.laufende("Marit").any(func(a: StringName) -> bool: return Netz.runde.auftraege.dabei(a, _sp).size() > 0): return "Antenne flicken"
	return "Funkspruch anhören" if neues() else "Letzten Funkspruch wiederholen"
func zweit(_sp: Node) -> String: return ""
func dauer() -> float: return 0.0
func beginnt() -> void: pass
func benutzen(sp: Node) -> void:
	var w: Welt = sp.welt; _gehoert = w.tag(); sp.zaehler["funk"] = 1; Ton.ort(self, "funk", 0.0, 0.03)
	var au: Auftraege = Netz.runde.auftraege; var t := w.bericht() + "\n\n" + Geschichte.funk(w.tag(), w.fenster_tag())
	for a: StringName in au.laufende("Marit"):
		var l := au.dabei(a, sp); if l: for x: StringName in l: sp.inventar.weg(x)
		if l: sp.ton("bauen", -8); Netz.bitte(au, "abgeben", [a, l])
	if w.frost_morgen() != "": t += "\n\n" + Geschichte.FUNK_FROST.format({"ort": w.frost_morgen()})
	for a: StringName in au.offene("Marit"): t += "\n\n" + Auftraege.LISTE[a].text; Netz.bitte(au, "annehmen", [a])
	sp.hud.zeige_text("Kanal 7, Tag %d" % w.tag(), t, "Marit, Hövik")
