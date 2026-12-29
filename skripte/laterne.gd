extends Bauwerk
## Arbeitslampe auf einem Stativ. E schaltet sie an und aus.
var farbe := 0
var an := true
var _licht: Array[Light3D] = []

func _ready() -> void:
	super(); add_to_group("merkbar")
	for q: Array in [[SpotLight3D.new(), 5.5], [OmniLight3D.new(), 0.9]]:
		var l: Light3D = q[0]; l.light_color = Color(1.0, 0.90, 0.74); l.light_energy = q[1]; l.position = Vector3(0, 1.76, 0.1); l.distance_fade_enabled = true; l.distance_fade_begin = 30; l.light_volumetric_fog_energy = 0.6
		if l is SpotLight3D: l.spot_range = 15; l.spot_angle = 58; l.spot_angle_attenuation = 0.8; l.rotation_degrees = Vector3(-12, 180, 0); l.shadow_enabled = true
		else: l.omni_range = 7
		add_child(l); _licht.append(l)
func hinweis(_sp: Node) -> String: return "Lampe ausschalten" if an else "Lampe einschalten"
func benutzen(sp: Node) -> void: sp.ton("klick"); Netz.bitte(self, "schalte", [not an])
func host_schalte(_id: int, w: bool) -> void: an = w; _zeige(); Netz.stand(self)
func _zeige() -> void: for l in _licht: l.visible = an
func merken() -> Dictionary: return {"an": an, "farbe": farbe}
func erinnern(d: Dictionary) -> void: an = d.an; farbe = d.get("farbe", 0); _farbe(); _zeige()

func zusatz(_sp: Node) -> String: return "Lichtfarbe"
func aendern(_sp: Node) -> void: Netz.bitte(self, "farbe")
func host_farbe(_id: int) -> void:
	farbe = (farbe + 1) % 3
	_farbe()
	Netz.stand(self)
func _farbe() -> void:
	for l in _licht: l.light_color = [Color(1, 0.9, 0.74), Color(0.68, 0.84, 1), Color(1, 0.23, 0.09)][farbe]
