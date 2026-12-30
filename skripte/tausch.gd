class_name Tausch
extends StaticBody3D
## Karins Tisch vor der Ladenzeile. Wer Essen bringt, bekommt Waffenruhe, und jeden Tag gibt es andere Angebote.

const FREMD: StringName = &"gestrandete"
const ESSEN := 3               # so viel Essen kostet die Waffenruhe
const RUHE := 48.0             # Stunden
const GROLL := 48.0            # so lange redet Karin nach einem Angriff nicht mehr mit euch
## Was sie nimmt, was sie gibt
const ANGEBOTE := [
	[{&"whisky": 1}, [&"munition"]], [{&"whisky": 2}, [&"kanister"]], [{&"metall": 3}, [&"suppe", &"suppe", &"kekse"]], [{&"holz": 3}, [&"suppe", &"schokolade"]],
	[{&"batterien": 2}, [&"verband"]], [{&"buch": 2}, [&"schokolade", &"schokolade"]], [{&"decke": 1}, [&"suppe", &"suppe"]], [{&"powerbank": 1}, [&"molotow", &"molotow"]],
	[{&"klebeband": 2}, [&"hockeyschlaeger"]], [{&"multitool": 1, &"metall": 2}, [&"armbrust", &"bolzen"]], [{&"jacke": 1}, [&"pullover", &"verband"]], [{&"tabletten": 2}, [&"bolzen", &"bolzen"]],
	[{&"feuerzeug": 1}, [&"holz", &"holz", &"holz"]],
]
const ZAHL := 4
var ruhe_bis := 0.0
var groll_bis := 0.0
var genutzt: Array = []        # heute schon gemachte Angebote
var _tag := 1
var _zug := 0                  # mischt die Angebote jede Runde anders
var _karin: Gestalt

func _ready() -> void:
	collision_layer = 1; collision_mask = 0; add_to_group("merkbar"); add_to_group("tausch"); if Netz.host(): _zug = randi() % 1000
	add_child((load("res://modelle/schreibtisch.glb") as PackedScene).instantiate())
	var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(1.6, 0.74, 0.76); f.shape = b; f.position.y = 0.37; add_child(f)
	# Karin selbst laesst sich nicht treffen, sie duckt sich weg, sobald es Aerger gibt
	_karin = Gestalt.new(); _karin.modell = "mensch_pluenderer"; _karin.variante = 2; _karin.position = Vector3(0, 0, -0.85); _karin.rotation.y = PI; add_child(_karin)
	for d: Array in [["suppe", Vector3(-0.55, 0.77, 0.1), 20], ["whisky", Vector3(-0.35, 0.77, -0.05), 0], ["decke", Vector3(0.45, 0.77, 0.0), 12], ["schokolade", Vector3(0.05, 0.77, 0.16), 40]]:
		var m: Node3D = Beute.modell(StringName(d[0])); add_child(m); m.position = d[1]; m.rotation_degrees.y = d[2]
func _process(_dt: float) -> void: _karin.visible = offen()
func _welt() -> Welt: return Netz.runde.get_node("Welt")
func offen() -> bool: return Netz.runde and _welt().stunde >= groll_bis and Netz.runde.revier_lebt(FREMD)
func ruhe() -> bool: return Netz.runde and _welt().stunde < ruhe_bis
func rest_stunden() -> int: return ceili(ruhe_bis - _welt().stunde)
## Die Angebote von heute, bei allen Spielern gleich
func heute() -> Array:
	var z := RandomNumberGenerator.new(); z.seed = hash([_zug, _welt().tag()]); var l := range(ANGEBOTE.size()); var aus := []
	for i in ZAHL: aus.append(ANGEBOTE[l.pop_at(z.randi() % l.size())])
	return aus
func frei(i: int) -> bool: return _tag != _welt().tag() or not i in genutzt

func hinweis(_sp: Node) -> String: return "Mit Karin reden und tauschen" if offen() else "!Hier ist gerade niemand, der reden will"
func zweit(_sp: Node) -> String: return ""
func dauer() -> float: return 0.0
func beginnt() -> void: pass
func benutzen(sp: Node) -> void: sp.hud.oeffne_tausch(self)
static func essen(sp: Node) -> Array:
	var l: Array = sp.inventar.inhalt.filter(func(a: StringName) -> bool: return Beute.daten(a).get("wirkung", {}).get("satt", 0) >= 8)
	l.sort_custom(func(a: StringName, b: StringName) -> bool: return Beute.daten(a).wirkung.satt < Beute.daten(b).wirkung.satt); return l

# ---- Entscheidet der Host ----
func host_friede(id: int, gegeben: Array) -> void:
	if gegeben.size() != ESSEN or not gegeben.all(func(a: Variant) -> bool: return a is StringName and Beute.ARTEN.has(a) and Beute.daten(a).get("wirkung", {}).get("satt", 0) >= 8): return
	if not offen(): Netz.an(id, "bekommen", [gegeben]); return
	ruhe_bis = maxf(_welt().stunde, ruhe_bis) + RUHE; Netz.stand(self); Netz.melde("Waffenruhe mit den Gestrandeten, zwei Tage lang.")
	for g: Gegner in get_tree().get_nodes_in_group("gegner"): if g.gruppe == FREMD: g.beruhigen()
func host_tausche(id: int, i: int, gegeben: Array, tag := -1) -> void:
	if i < 0 or i >= ZAHL: return
	if not gegeben.all(func(a: Variant) -> bool: return a is StringName and Beute.ARTEN.has(a)): return
	if tag != -1 and tag != _welt().tag():
		Netz.an(id, "bekommen", [gegeben])
		Netz.an(id, "meldung", ["Karins Angebot hat gewechselt. Du hast deine Ware zurück."])
		return
	var angebot: Array = heute()[i]
	if Rucksackfenster.zaehle(gegeben) != angebot[0]:
		Netz.an(id, "bekommen", [gegeben])
		return
	if _tag != _welt().tag(): _tag = _welt().tag(); genutzt = []
	if not offen() or i in genutzt: Netz.an(id, "bekommen", [gegeben]); return
	genutzt.append(i); Netz.stand(self); Netz.an(id, "bekommen", [angebot[1]])
## Jemand hat die Gestrandeten angegriffen oder bestohlen
func bruch() -> void:
	if not Netz.host(): return
	var war := ruhe(); ruhe_bis = 0.0; groll_bis = _welt().stunde + GROLL; Netz.stand(self)
	if war: Netz.melde("Ihr habt die Waffenruhe gebrochen. Karin wird das nicht vergessen.")
func merken() -> Dictionary: return {"r": ruhe_bis, "g": groll_bis, "n": genutzt, "t": _tag, "z": _zug}
func erinnern(d: Dictionary) -> void: ruhe_bis = d.r; groll_bis = d.g; genutzt = d.n; _tag = d.t; _zug = d.z
