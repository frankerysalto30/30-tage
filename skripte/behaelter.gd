@tool
class_name Behaelter
extends StaticBody3D
## Alles, was sich durchsuchen laesst: Koffer, Kisten, Regale, Rucksaecke, besiegte Gegner.

signal geaendert

@export var titel := "Kiste"
## Suchzeit in Sekunden
@export var suchzeit := 1.3
## Woraus gewuerfelt wird (Tabellen in beute.gd). Leer = bekommt seinen Inhalt anders.
@export var tabelle := ""
## Verschlossen: braucht dieses Werkzeug oder diesen Schluessel
@export var schloss: StringName = &""
@export var geraeusch := "deckel"

var inhalt: Array[StringName] = []
var offen := false
var durchsucht := false

func _ready() -> void:
	if Engine.is_editor_hint(): return
	add_to_group("behaelter"); add_to_group("merkbar")

func fuellen(zufall: RandomNumberGenerator, reichlich := 1.0) -> void:
	inhalt = Beute.wuerfle(tabelle, zufall, reichlich); _auslegen()

func _auslegen() -> void: pass
func _aufgehen(_frisch: bool) -> void: pass

# ---- Benutzen (von der Figur aufgerufen) ----
func hinweis(sp: Node) -> String:
	if not offen and schloss != &"" and not sp.inventar.hat(schloss): return "!%s ist verschlossen. Du brauchst: %s" % [titel, Beute.daten(schloss).name]
	if not offen: return "%s %s" % [titel, "aufbrechen" if schloss == &"brechstange" else "öffnen"]
	return "%s durchsuchen" % titel
func dauer() -> float: return 0.0 if offen else (suchzeit if schloss == &"" else suchzeit + 2.0)
func beginnt() -> void: _ton(geraeusch)
func benutzen(sp: Node) -> void:
	if offen: sp.zeige_koffer(self); return
	sp.zaehler.koffer += 1; Netz.bitte(self, "oeffne"); sp.zeige_koffer.call_deferred(self)
func zweit(_sp: Node) -> String: return ""

# ---- Entscheidet der Host ----
func host_oeffne(_id: int) -> void:
	if offen: return
	offen = true; durchsucht = true; _aufgehen(true); Netz.stand(self)
	if schloss == &"brechstange": Netz.runde.laerm(global_position, 14.0)
func host_nimm(id: int, was: Array) -> void:
	var da: Array[StringName] = []
	for a: StringName in was: if a in inhalt: inhalt.erase(a); da.append(a)
	if da.is_empty(): return
	_auslegen(); geaendert.emit(); Netz.stand(self); Netz.an(id, "bekommen", [da])
func host_lege(_id: int, a: StringName) -> void:
	inhalt.append(a); _auslegen(); geaendert.emit(); Netz.stand(self)

func merken() -> Dictionary: return {"i": inhalt, "o": offen}
func erinnern(d: Dictionary) -> void:
	inhalt.assign(d.i); durchsucht = d.o
	if d.o and not offen: offen = true; _aufgehen(is_inside_tree() and Netz.runde != null and Netz.runde.laeuft)
	_auslegen(); geaendert.emit()

func _ton(n: String) -> void: Ton.ort(self, n, -6.0, 0.08, 4.0)
