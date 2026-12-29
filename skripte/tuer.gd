class_name Tuer
extends StaticBody3D
## Tuer oder Rolltor. Laesst sich schliessen und verrammeln; Gegner oeffnen oder zerschlagen sie.
## Liegt auf Ebene 6, damit die Gegner ihren Weg hindurch planen.

@export var tor := false
@export var offen := false
@export var schloss: StringName = &""
const KOSTEN := {&"holz": 2}
const HALT := 120.0
var sperre := false
var riegel := 0.0              # > 0: verrammelt, so viel haelt es noch aus
var _teil: Node3D
var _form: CollisionShape3D
var _breite := 0.98
var _t := 0.0
var _bretter: Node3D

func _ready() -> void:
	add_to_group("merkbar"); add_to_group("tuer"); collision_layer = 32; collision_mask = 0
	var m: Node3D = (load("res://modelle/%s.glb" % ("tor" if tor else "tuer")) as PackedScene).instantiate(); add_child(m); _teil = m.get_node("Deckel")
	_form = CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(4.4, 3.2, 0.12) if tor else Vector3(0.98, 2.1, 0.08); _form.shape = b; add_child(_form)
	_t = 1.0 if offen else 0.0; _stelle()

func _stelle() -> void:
	if tor: _teil.position.y = 2.75 * _t; _form.position = Vector3(0, 1.6 + 2.75 * _t, 0)
	else:
		collision_layer = 8 if _t > 0.02 else 32   # ein offenes Blatt steht niemandem im Weg
		_teil.rotation.y = deg_to_rad(98) * _t; var a := Transform3D(Basis(Vector3.UP, _teil.rotation.y), _teil.position); _form.transform = a * Transform3D(Basis(), Vector3(0.49, 1.05, 0))
func _bewege(auf: bool) -> void:
	offen = auf; Ton.ort(self, "tor" if tor else "deckel", 0.0 if tor else -4.0)
	var tw := create_tween(); tw.tween_method(func(x: float) -> void: _t = x; _stelle(), _t, 1.0 if auf else 0.0, 1.7 if tor else 0.45).set_trans(Tween.TRANS_SINE)
func _process(_dt: float) -> void: pass

func hinweis(sp: Node) -> String:
	var n := "Tor" if tor else "Tür"
	if riegel > 0: return "!Verrammelt. Hält noch %d %%" % roundi(riegel / HALT * 100)
	if schloss != &"" and not sp.inventar.hat(schloss): return "!%s ist verschlossen. Du brauchst: %s" % [n, Beute.daten(schloss).name]
	if sperre: return "!Verriegelt"
	if vereist(): return "Vereistes Tor losbrechen"
	return "%s %s" % [n, "schließen" if offen else ("hochschieben" if tor else "öffnen")]
func vereist() -> bool:
	return tor and not offen and Netz.runde != null and Netz.runde.get_node("Welt").eis()
func dauer() -> float: return (1.3 if Netz.ich and Netz.ich.zusammen() else 2.2) if vereist() else 0.0
func beginnt() -> void: pass
func benutzen(_sp: Node) -> void: if riegel <= 0: Netz.bitte(self, "stelle", [not offen])
func zweit(sp: Node) -> String:
	if offen or sperre: return ""
	if riegel > 0: return "Bretter abnehmen"
	return ("%s verrammeln  (2 Holz)" if sp.bauen.reicht(KOSTEN) else "!%s verrammeln – dir fehlt etwas  (2 Holz)") % ("Tor" if tor else "Tür")
func zerlegen(sp: Node) -> void:
	if riegel > 0: Netz.bitte(self, "riegel", [false])
	elif sp.bauen.reicht(KOSTEN): sp.bauen.bezahlen(KOSTEN); sp.zaehler.gebaut += 1; Netz.bitte(self, "riegel", [true])

func host_stelle(_id: int, auf: bool, von: Gegner = null) -> void:
	if sperre and von:
		schlag(14, von)
		return
	if sperre or riegel > 0 or auf == offen: return
	schloss = &""; _bewege(auf); Netz.stand(self)
	if tor: Netz.runde.laerm(global_position, 13.0 if von else 5.5, von)   # wer vorsichtig schiebt, weckt nicht die ganze Halle
func host_riegel(id: int, an: bool) -> void:
	if offen: return
	if not an and riegel > 0: Netz.an(id, "bekommen", [[&"holz", &"holz"], global_position])
	riegel = HALT if an else 0.0; _zeige_riegel(); Netz.stand(self)
## Ein Gegner schlaegt dagegen
func schlag(kraft: float, von: Gegner) -> void:
	if sperre:
		sperre = false
		Netz.stand(self)
		Netz.runde.laerm(global_position, 10.0, von)
		return
	riegel -= kraft; Netz.zeige("treffer", [global_position + Vector3(0, 1.2, 0), "hart"]); Netz.runde.laerm(global_position, 10.0, von)
	if riegel <= 0: riegel = 0; _zeige_riegel(); _bewege(true)
	Netz.stand(self)
func _zeige_riegel() -> void:
	if riegel > 0 and _bretter == null:
		_bretter = Node3D.new(); add_child(_bretter)
		for s in [-1, 1]:
			var b: Node3D = (load("res://modelle/fensterbretter.glb") as PackedScene).instantiate(); _bretter.add_child(b); b.scale = Vector3(1.75 if tor else 0.46, 0.4 if tor else 0.33, 1); b.position = Vector3(0, 0.75, 0.07 * s); b.rotation.y = PI if s > 0 else 0.0
	elif riegel <= 0 and _bretter: _bretter.queue_free(); _bretter = null
func merken() -> Dictionary: return {"sperre": sperre, "o": offen, "r": riegel, "s": schloss}
func erinnern(d: Dictionary) -> void:
	sperre = d.get("sperre", false)
	schloss = d.s; riegel = d.r; _zeige_riegel()
	if d.o != offen:
		if Netz.runde.laeuft: _bewege(d.o)
		else: offen = d.o; _t = 1.0 if offen else 0.0; _stelle()

func zusatz(_sp: Node) -> String:
	if tor or offen or schloss != &"" or riegel > 0: return ""
	return "Entriegeln" if sperre else "Verriegeln"
func aendern(_sp: Node) -> void: Netz.bitte(self, "sperre", [not sperre])
func host_sperre(_id: int, wert: bool) -> void:
	if tor or offen or schloss != &"" or riegel > 0: return
	sperre = wert
	Netz.stand(self)
