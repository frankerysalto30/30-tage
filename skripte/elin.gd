extends StaticBody3D
## Gemeinsame Entscheidung am Gate. Nur der Host ändert die Geschichte.
enum { AUS, VERLETZT, VERSORGT, BESTOHLEN, WARTET, BEREIT, GERETTET }
var stand := AUS
var dank := false
var schutz := false
var gedeckt := false
var person: Gestalt
var koerper: CollisionShape3D

func _ready() -> void:
	add_to_group("merkbar")
	collision_mask = 0
	koerper = CollisionShape3D.new()
	koerper.shape = BoxShape3D.new()
	add_child(koerper)
	_zeigen()

func _zeigen() -> void:
	visible = stand in [VERLETZT, WARTET, BEREIT]
	collision_layer = 8 if visible else 0
	if not visible:
		if person: person.set_process(false)
		return
	if not person:
		person = Gestalt.new()
		person.modell = "mensch_security"
		add_child(person)
	person.set_process(true)
	person.liegt = stand == VERLETZT
	person._fall = 1.0 if person.liegt else 0.0
	koerper.shape.size = Vector3(0.65, 0.52, 1.85) if person.liegt else Vector3(0.65,1.8,0.65)
	koerper.position = Vector3(0,0.26,0.38) if person.liegt else Vector3.UP * 0.9

func termin(tag: int) -> int:
	return maxi(2, roundi(1 + (tag - 1) * (Netz.tage - 1) / 29.0))

func morgens(tag: int) -> void:
	if not Netz.host(): return
	if stand == AUS and tag >= termin(3):
		stand = VERLETZT
		Netz.melde("Kanal 7 · „Hier Elin, Sicherheit. Hinter den Bänken am Gate A. Mein Bein … Hat jemand einen Verband?“")
	elif stand == VERSORGT and not dank and tag >= termin(7):
		dank = true
		Netz.erzeuge("ding", &"verband", global_position + Vector3(0.7, 0.35, 0), 0.0)
		Netz.erzeuge("ding", &"batterien", global_position + Vector3(-0.7, 0.35, 0), 0.0)
		Netz.melde("Elin · „Ich kann wieder laufen. Ein Verband und Batterien liegen am Gate für euch.“")
	if dank and stand == VERSORGT and tag >= termin(12):
		stand = WARTET
		Netz.melde("Elin · „Die Nachtschicht hat nichts mehr zu essen. Bringt mir eine Suppe ans Gate. Wir halten euch den Rücken frei.“")
	if stand == BEREIT and tag >= termin(18) and not gedeckt and not schutz:
		schutz = true
		Netz.melde("Elin · „Wir besetzen den Seiteneingang. Beim nächsten Angriff kümmern wir uns um den ersten Trupp.“")
	if stand == BEREIT and tag >= termin(25):
		stand = GERETTET
		Netz.melde("Elin · „Wir haben den letzten Gepäckbus flott. Die Verletzten fahren mit uns. Wir sehen uns in Hövik.“")
	_zeigen()
	Netz.stand(self)

func abfangen(zahl: int) -> int:
	if not schutz or zahl <= 0: return zahl
	schutz = false
	gedeckt = true
	Netz.melde("Elin · „Der erste Trupp dreht ab. Haltet die Halle!“")
	Netz.stand(self)
	return maxi(0, zahl - 2)

func bedarf() -> StringName:
	return &"verband" if stand == VERLETZT else &"suppe"

func hinweis(sp: Node) -> String:
	if stand == BEREIT: return "!Elin · Die Nachtschicht steht zu euch."
	if not sp.inventar.hat(bedarf()): return "!Elin braucht " + ("einen Verband" if stand == VERLETZT else "eine Suppe")
	return "Elin verbinden" if stand == VERLETZT else "Suppe für die Nachtschicht abgeben"

func zweit(_sp: Node) -> String: return ""
func zusatz(_sp: Node) -> String: return "Tasche stehlen und Elin zurücklassen" if stand == VERLETZT else ""
func dauer() -> float: return 1.25
func beginnt() -> void: pass
func aendern(_sp: Node) -> void:
	if stand == VERLETZT: Netz.bitte(self, "wahl", [&""])
func benutzen(sp: Node) -> void:
	if stand in [VERLETZT, WARTET] and sp.inventar.weg(bedarf()):
		Netz.bitte(self, "wahl", [bedarf()])

func host_wahl(id: int, gabe: StringName) -> void:
	var f: Node3D = Netz.ich if id == Netz.id() else Netz.figuren.get(id)
	var raub := gabe == &"" and stand == VERLETZT
	if not is_instance_valid(f) or not f.lebt or f.liegt or f.global_position.distance_to(global_position) > 4 or (not raub and (stand not in [VERLETZT, WARTET] or gabe != bedarf())):
		if gabe in [&"verband", &"suppe"]: Netz.an(id, "bekommen", [[gabe]])
		return
	if raub:
		stand = BESTOHLEN
		Netz.an(id, "bekommen", [[&"batterien", &"suppe", &"riegel"]])
		Netz.melde("Elin · „Die Tasche … Wie soll ich jetzt zurück?“")
	elif stand == VERLETZT:
		stand = VERSORGT
		Netz.melde("Elin · „Danke. Meine Leute holen mich ab. Hört auf Kanal 7.“")
	else:
		stand = BEREIT
		Netz.melde("Elin · „Das reicht für drei, wenn wir sie strecken. Ich löse die Wache ab.“")
	_zeigen()
	Netz.stand(self)

func nachwort() -> String:
	if stand == GERETTET: return "In Hövik wartet Elin mit dem Gepäckbus. Auf dem Beifahrersitz steht ein Topf Suppe."
	if stand == BESTOHLEN: return "Beim Auspacken fällt ein Dienstausweis aus der Tasche. Elin Lund, Nachtschicht."
	if stand in [VERSORGT, WARTET, BEREIT]: return "Auf Kanal 7 meldet sich Elin ein letztes Mal. „Gut, dass ihr damals angehalten habt.“"
	return ""

func merken() -> Dictionary:
	return {"stand":stand, "dank":dank, "schutz":schutz, "gedeckt":gedeckt}
func erinnern(d: Dictionary) -> void:
	stand = d.get("stand", AUS)
	dank = d.get("dank", false)
	schutz = d.get("schutz", false)
	gedeckt = d.get("gedeckt", false)
	_zeigen()
