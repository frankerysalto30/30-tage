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
var raster: Array = []           # Kacheln: Platz -> Gegenstand (siehe Spieler.ordne)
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
	if not offen and schloss != &"" and not _werkzeug(sp): return "!%s ist verschlossen. Du brauchst: %s" % [titel, Beute.daten(schloss).name]
	if not offen and Netz.runde.get_node("Welt").vereist(global_position): return "%s vom Eis befreien   (ein Feuer daneben hilft)" % titel
	if not offen: return "%s %s" % [titel, "aufbrechen" if schloss == &"brechstange" else "öffnen"]
	return "%s durchsuchen   (%d)" % [titel, inhalt.size()]
## Ein Bolzenschneider ersetzt die Brechstange, schneller und leise
func _werkzeug(sp: Node) -> bool: return sp.inventar.hat(schloss) or _leise(sp)
func _leise(sp: Node) -> bool: return schloss == &"brechstange" and sp.inventar.hat(&"bolzenschneider")
## Antippen genuegt. Halten muss man nur, was verschlossen oder zugefroren ist
func dauer() -> float:
	if offen: return 0.0
	if Netz.runde and Netz.runde.get_node("Welt").vereist(global_position): return _suchzeit() * 3.5
	return _suchzeit() if schloss != &"" else 0.0
func _suchzeit() -> float: return (suchzeit if schloss == &"" or Netz.ich and _leise(Netz.ich) else suchzeit + 2.0)
func beginnt() -> void: _ton(geraeusch)
func benutzen(sp: Node) -> void:
	if offen: sp.zeige_koffer(self); return
	if dauer() <= 0: beginnt()
	sp.zaehler.koffer += 1; _mehr(sp); Netz.bitte(self, "oeffne", [_leise(sp)]); sp.zeige_koffer.call_deferred(self)
## Spuernase: manchmal steckt noch etwas im Futter
func _mehr(sp: Node) -> void:
	if tabelle == "" or randf() > sp.kr("beute"): return
	var z := RandomNumberGenerator.new(); z.randomize(); var a: StringName = Beute.wuerfle(tabelle, z)[0]; sp.netz_bekommen([a]); sp.meldung("Ganz unten steckt noch etwas: " + Beute.daten(a).name)
func zweit(_sp: Node) -> String: return ""

# ---- Entscheidet der Host ----
func host_oeffne(_id: int, leise := false) -> void:
	if offen: return
	offen = true; durchsucht = true; _aufgehen(true); Netz.stand(self)
	if schloss == &"brechstange" and not leise: Netz.runde.laerm(global_position, 14.0)
# Der Inhalt zählt Packungen wie in alten Spielständen. Höchstens eine je Sorte ist angebrochen.
var angebrochen := {}

func schusszahl(a: StringName) -> int:
	var packungen := inhalt.count(a)
	if packungen == 0: return 0
	var groesse: int = Beute.daten(a).patronen
	return (packungen - 1) * groesse + int(angebrochen.get(a, groesse))

func _setze_schuss(a: StringName, n: int) -> void:
	var groesse: int = Beute.daten(a).patronen
	var neu := ceili(float(n) / groesse)
	var diff := neu - inhalt.count(a)
	for i in maxi(diff, 0): inhalt.append(a)
	for i in maxi(-diff, 0): inhalt.erase(a)
	if n % groesse: angebrochen[a] = n % groesse
	else: angebrochen.erase(a)
	_auslegen()
	geaendert.emit()
	Netz.stand(self)

func host_schuss_legen(_id: int, a: StringName, n: int) -> void:
	if n <= 0 or not Beute.ARTEN.has(a) or not Beute.daten(a).has("patronen"): return
	_setze_schuss(a, schusszahl(a) + n)

func host_schuss_nehmen(id: int, a: StringName, n: int) -> void:
	if n <= 0 or a not in inhalt or not Beute.daten(a).has("patronen"): return
	var da := schusszahl(a)
	var menge := mini(da, n)
	if self is Kiste and self.lager == Tausch.FREMD: Netz.runde.bruch()
	_setze_schuss(a, da - menge)
	Netz.an(id, "schuss_zurueck", [a, menge])

func host_nimm(id: int, was: Array) -> void:
	var da: Array[StringName] = []
	for a: StringName in was:
		if a not in inhalt: continue
		inhalt.erase(a)
		if a in angebrochen and a not in inhalt:
			Netz.an(id, "schuss_zurueck", [a, angebrochen[a]])
			angebrochen.erase(a)
		else: da.append(a)
	if was.is_empty(): return
	_auslegen(); geaendert.emit(); Netz.stand(self); Netz.an(id, "bekommen", [da])
func host_lege(_id: int, a: StringName) -> void:
	inhalt.append(a); _auslegen(); geaendert.emit(); Netz.stand(self)

func host_einlagern(_id: int, l: Array) -> void:
	inhalt.append_array(l); _auslegen(); geaendert.emit(); Netz.stand(self)
## Neue Anordnung der Kacheln. Mengen aendern sich dabei nie
func host_ordne(_id: int, r: Array) -> void:
	raster = Spieler.ordne(r, Rucksackfenster.zaehle(inhalt).keys()); geaendert.emit(); Netz.stand(self)
## Bauen mit Material aus der Kiste. Was inzwischen fehlt, bleibt geschenkt
func host_verbrauche(_id: int, l: Array) -> void:
	for a: StringName in l:
		inhalt.erase(a)
		if a not in inhalt: angebrochen.erase(a)
	_auslegen(); geaendert.emit(); Netz.stand(self)

func merken() -> Dictionary: return {"i": inhalt, "o": offen, "r": raster, "rest": angebrochen}
func erinnern(d: Dictionary) -> void:
	angebrochen = d.get("rest", {}).duplicate()
	inhalt.assign(d.i); raster = d.get("r", []); durchsucht = d.o
	if d.o and not offen: offen = true; _aufgehen(is_inside_tree() and Netz.runde != null and Netz.runde.laeuft)
	_auslegen(); geaendert.emit()

func _ton(n: String) -> void: Ton.ort(self, n, -6.0, 0.08, 4.0)
