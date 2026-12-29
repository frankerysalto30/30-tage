extends Kiste
## Selbst gebaute Kiste fuer die Basis. Steht allen offen und wird mitgespeichert.
func _ready() -> void:
	titel = "Lagerkiste"; modell = "kiste_holz"; super(); add_to_group("bauwerk"); add_to_group("lagerkiste"); offen = true; durchsucht = true
func hinweis(_sp: Node) -> String: return "%s öffnen   (%d Dinge)" % [titel, inhalt.size()]
func zweit(_sp: Node) -> String: return "Lagerkiste abbauen" if inhalt.is_empty() else ""
func zerlegen(_sp: Node) -> void: Netz.bitte(self, "zerlege")
func host_zerlege(id: int) -> void:
	if not inhalt.is_empty() or is_queued_for_deletion(): return
	Netz.an(id, "bekommen", [[&"holz", &"holz", &"holz"], global_position]); Netz.entferne(self)

const NAMEN := ["Lagerkiste", "Proviant", "Apotheke", "Munition", "Baumaterial", "Flugzeugteile", "Kleidung"]
var fach := 0
var schild: Label3D
var waren: Node3D
func zusatz(_sp: Node) -> String: return "Beschriften"
func aendern(_sp: Node) -> void: Netz.bitte(self, "name")
func host_name(_id: int) -> void:
	fach = (fach + 1) % NAMEN.size()
	_auslegen()
	Netz.stand(self)
func merken() -> Dictionary:
	var d := super()
	d["fach"] = fach
	return d
func erinnern(d: Dictionary) -> void:
	fach = clampi(d.get("fach", 0), 0, NAMEN.size() - 1)
	super(d)
	_auslegen()
func _auslegen() -> void:
	titel = NAMEN[fach]
	if not schild:
		schild = Label3D.new()
		schild.position = Vector3(0, 0.76, 0)
		schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		schild.visibility_range_end = 6
		schild.pixel_size = 0.0025
		add_child(schild)
	schild.text = titel if fach else ""
	if waren: waren.queue_free()
	waren = Node3D.new()
	add_child(waren)
	for i in mini(3, inhalt.size()):
		var ware := Beute.modell(inhalt[i])
		ware.scale *= 0.44
		ware.position = Vector3(-0.3 + i * 0.3, 0.51, 0)
		waren.add_child(ware)
