class_name Kochstelle
extends Bauwerk
## Kessel am Dreibein. Ein Gericht reicht fuer alle, waermt und hilft stundenlang (spieler.gd: wohl).

## Kennung -> Name, Zutaten, Portionen, sofort, Wirkung (wie bei Staerken), Stunden, Text
const GERICHTE := {
	&"eintopf": ["Eintopf Hangar 2", {&"suppe": 2, &"kekse": 1, &"holz": 1}, 4, {"satt": 48, "waerme": 25}, {"hunger": 0.5}, 14.0, "Hält lange vor: halber Hunger"],
	&"brei": ["Müslibrei", {&"riegel": 2, &"wasser": 1, &"holz": 1}, 3, {"satt": 34, "waerme": 15}, {"ausdauer": 0.65, "erholung": 1.3}, 10.0, "Mehr Ausdauer beim Rennen und Zuschlagen"],
	&"kakao": ["Heißer Kakao", {&"schokolade": 1, &"wasser": 1, &"holz": 1}, 3, {"satt": 15, "waerme": 45}, {"warm": 5.0}, 10.0, "Fünf Grad wärmer, überall"],
	&"grog": ["Grog", {&"tee": 1, &"whisky": 1, &"holz": 1}, 3, {"satt": 5, "waerme": 60}, {"nahkampf": 1.3, "panzer": 0.85, "streu": 1.35}, 8.0, "Flüssiger Mut: härterer Schlag, zittrige Hand"],
	&"bruehe": ["Kräftige Brühe", {&"suppe": 1, &"tabletten": 1, &"wasser": 1, &"holz": 1}, 3, {"satt": 26, "waerme": 25, "gesundheit": 35}, {"regen": 3.0}, 12.0, "Heilt sofort und dann langsam weiter"],
	&"karte": ["Nudeln à la Ladenzeile", {&"suppe": 1, &"schokolade": 1, &"whisky": 1, &"holz": 1}, 4, {"satt": 40, "waerme": 30}, {"tempo": 1.08, "such": 0.75}, 10.0, "Klingt schlimm. Macht schnell, an Füßen und Fingern"],
	&"grossvater": ["Großvaters Hühnersuppe", {&"suppe": 1, &"tee": 1, &"holz": 1}, 4, {"satt": 60, "waerme": 50, "gesundheit": 20}, {"hunger": 0.5, "warm": 4.0, "regen": 2.0, "tempo": 1.05}, 16.0, "Nur mit dem Rezeptheft. Alles wird ein bisschen besser"],
}
var gericht: StringName = &""
var portionen := 0
var glut_bis := 0.0             # Stunde, bis zu der das Feuerchen brennt
var an := false                 # fuer Welt.temperatur und feuer_nah
var _licht: OmniLight3D
var _flammen: GPUParticles3D
var _dampf: GPUParticles3D

func _ready() -> void:
	super(); add_to_group("merkbar"); add_to_group("glut"); add_to_group("gemuetlich")
	_licht = OmniLight3D.new(); _licht.position.y = 0.45; _licht.light_color = Color(1, 0.5, 0.18); _licht.omni_range = 5.0; _licht.light_volumetric_fog_energy = 0.4; add_child(_licht)
	var f: Node3D = load("res://skripte/feuertonne.gd").new()
	_flammen = f._teilchen(22, 0.6, Vector3(0.12, 0.02, 0.12), 0.6, 0.2, [Color(1.0, 0.45, 0.12, 0.0), Color(1.0, 0.28, 0.04, 0.5), Color(0.8, 0.09, 0.01, 0.3), Color(0.2, 0.03, 0.01, 0.0)], 1.2); f.remove_child(_flammen); add_child(_flammen); _flammen.position.y = 0.08
	_dampf = f._teilchen(12, 2.2, Vector3(0.08, 0.01, 0.08), 0.35, 1.25, [Color(0.8, 0.8, 0.8, 0.0), Color(0.75, 0.77, 0.8, 0.07), Color(0.7, 0.72, 0.76, 0.03), Color(0.7, 0.7, 0.7, 0.0)], 0.3); f.remove_child(_dampf); add_child(_dampf); _dampf.position.y = 1.0; f.free()
	for i in 4: var h := MeshInstance3D.new(); var z := CylinderMesh.new(); z.top_radius = 0.028; z.bottom_radius = 0.034; z.height = 0.42; z.radial_segments = 9; h.mesh = z; h.material_override = load("res://materialien/kohle.tres"); h.rotation = Vector3(PI / 2 - 0.25, i * 0.9, 0); h.position.y = 0.07; add_child(h)
	_zeige()
func _zeige() -> void: _licht.visible = an; _flammen.emitting = an; _dampf.emitting = an and portionen > 0
func _process(_dt: float) -> void:
	if not an: return
	var t := Time.get_ticks_msec() / 1000.0; _licht.light_energy = 1.3 + 0.25 * sin(t * 9.0) + 0.2 * sin(t * 23.0)
	if Netz.runde.get_node("Welt").stunde > glut_bis: an = false; _zeige()
static func kennt(sp: Node, g: StringName) -> bool: return g != &"grossvater" or sp.herkunft == &"kueche" and sp.zaehler.get("andenken", 0) > 0
func hinweis(_sp: Node) -> String: return "Essen   (%s, noch %d)" % [GERICHTE[gericht][0], portionen] if portionen > 0 else "Kochen"
func zweit(sp: Node) -> String: return "" if portionen > 0 or an else super(sp)
func benutzen(sp: Node) -> void:
	if portionen > 0: Netz.bitte(self, "iss"); return
	sp.hud.oeffne_kochen(self)
func koche(sp: Node, g: StringName) -> void:
	if portionen > 0 or not sp.bauen.reicht(GERICHTE[g][1]) or not kennt(sp, g): return
	sp.bauen.bezahlen(GERICHTE[g][1]); sp.ton("anzuenden", -8); sp.zaehler["gekocht"] = sp.zaehler.get("gekocht", 0) + 1; Netz.bitte(self, "koche", [g]); Profil.gekocht(g)
func host_koche(_id: int, g: StringName) -> void:
	gericht = g; portionen = GERICHTE[g][2]; an = true; glut_bis = Netz.runde.get_node("Welt").stunde + 4.0; _zeige(); Netz.stand(self); Netz.melde("%s ist fertig. Reicht für %d." % [GERICHTE[g][0], portionen])
func host_iss(id: int) -> void:
	if portionen <= 0: return
	portionen -= 1; Netz.an(id, "gegessen", [gericht]); _zeige(); Netz.stand(self)
func merken() -> Dictionary: return {"g": gericht, "p": portionen, "b": glut_bis, "a": an}
func erinnern(d: Dictionary) -> void: gericht = d.g; portionen = d.p; glut_bis = d.b; an = d.a; _zeige()
