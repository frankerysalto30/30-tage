extends StaticBody3D
## Die kaputte Scheibe. Laesst sich mit Brettern abdichten.

const KOSTEN := {&"holz": 3, &"klebeband": 1}

func hinweis(sp: Node) -> String:
	return ("Scheibe abdichten  (%s)" if sp.bauen.reicht(KOSTEN) else "!Scheibe abdichten – dir fehlt etwas  (%s)") % Beute.kosten(KOSTEN)
func zweit(_sp: Node) -> String: return ""
func dauer() -> float: return 2.0
func beginnt() -> void: pass
func benutzen(sp: Node) -> void:
	if not sp.bauen.reicht(KOSTEN): return
	sp.bauen.bezahlen(KOSTEN); sp.ton("bauen", -4); sp.zaehler.gebaut += 1; Netz.bitte(self, "dicht")
	sp.meldung("Dicht. In der Halle wird es spürbar wärmer.")
func host_dicht(_id: int) -> void:
	if not dicht: _vernageln(); Netz.stand(self)

var dicht := false
func _ready() -> void: add_to_group("merkbar")
func _vernageln() -> void:
	dicht = true; collision_layer = 0
	var b: Node3D = (load("res://modelle/fensterbretter.glb") as PackedScene).instantiate()
	add_child(b); b.global_position = Vector3(Welt.LOCH.x, 0, Welt.LOCH.z + 0.20); b.rotation.y = PI
	Netz.runde.get_node("Welt").abdichten()
func merken() -> Dictionary: return {"d": dicht}
func erinnern(d: Dictionary) -> void: if d.d and not dicht: _vernageln()
