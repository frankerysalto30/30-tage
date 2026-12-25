class_name Auftraege
extends Node
## Bitten von Karin und Marit. Der Host zaehlt mit, alle sehen denselben Stand.
## Neuer Auftrag: Zeile in LISTE ergaenzen. art: bringe, besiege, baue, finde, oeffne. was: Gegenstand, Gruppe, Rang, Bauwerk oder Notiz.

const LISTE := {
	&"suppe": {"von": "Karin", "titel": "Suppe für vierzehn", "text": "„Die Kinder zuerst. Vier Portionen, egal was, Hauptsache es macht satt.“", "art": "bringe", "was": &"#essen", "zahl": 4, "lohn": [&"handschuhe", &"muetze", &"verband"]},
	&"decken": {"von": "Karin", "titel": "Etwas zum Zudecken", "text": "„Wir schlafen zu dritt unter einer Jacke. Bringt Stoff, sechs Stück, den Rest nähen wir.“", "art": "bringe", "was": &"stoff", "zahl": 6, "lohn": [&"tee", &"tee", &"baseballschlaeger"], "nach": &"suppe"},
	&"lina": {"von": "Karin", "titel": "Linas Buch", "text": "„Meine Tochter hat ihr Bilderbuch im Koffer. Irgendwo in der Gepäckausgabe oder der Halle. Vorne steht eine Widmung drin. Es ist nur ein Buch. Aber sie fragt jeden Abend.“", "art": "bringe", "was": &"kinderbuch", "zahl": 1, "lohn": [&"fernglas", &"stiefel", &"schokolade"], "nach": &"suppe"},
	&"fracht": {"von": "Karin", "titel": "Ruhe vor der Fracht", "text": "„Die aus der Fracht holen sich nachts, was wir haben. Wenn vier von denen nicht mehr kommen können, schlafen wir durch.“", "art": "besiege", "was": &"arbeiter", "zahl": 4, "lohn": [&"armbrust", &"bolzen", &"bolzen", &"verband"], "nach": &"decken"},
	&"gas": {"von": "Karin", "titel": "Ein Feuer, das bleibt", "text": "„Holz brennt eine Stunde. Mit zwei Gaskartuschen kommen wir durch die Nacht.“", "art": "bringe", "was": &"gas", "zahl": 2, "lohn": [&"kanister", &"tabletten", &"verband"], "nach": &"lina"},
	&"falk": {"von": "Karin", "titel": "Kommandant Falk", "text": "„Falk hat die Türen zugemacht, als wir noch einundsechzig waren. Er sitzt in der Zentrale. Er wird nicht mit euch reden.“", "art": "besiege", "was": &"anfuehrer", "zahl": 1, "lohn": [&"kanister", &"kanister", &"katana"], "nach": &"fracht"},
	&"warm": {"von": "Marit", "titel": "Ein warmer Ort", "text": "„Baut euch als Erstes eine Feuertonne. Wenn ihr morgen noch da seid, schicke ich euch ein Paket.“", "art": "baue", "was": &"feuertonne", "zahl": 1, "lohn": [&"#paket"]},
	&"jonas": {"von": "Marit", "titel": "Wo ist Jonas?", "text": "„Jonas Brandt saß am Funk, bevor ihr kamt. Er wollte zum Hangar und dann weiter zum Winterdienst, ganz hinten auf dem Vorfeld. Findet heraus, was aus ihm geworden ist. Bitte.“", "art": "finde", "was": &"jonas", "zahl": 1, "lohn": [&"grossmagazin", &"tee", &"#paket"], "nach": &"warm"},
	&"antenne": {"von": "Marit", "titel": "Die Antenne", "text": "„Ich höre euch kaum. Drei Metall und zwei Mal Batterien für die Antenne, dann kann ich mit den Frachtpapieren helfen. Darin steht, wohin Ove seine Teile gebracht hat.“", "art": "bringe", "was": &"#antenne", "zahl": 5, "lohn": [&"#spuren"], "nach": &"warm"},
	&"rauch": {"von": "Marit", "titel": "Roter Rauch", "text": "„Das nächste Paket gehört euch, nicht denen mit den Uniformen. Holt es euch.“", "art": "oeffne", "was": &"abwurf", "zahl": 1, "lohn": [&"leuchtpunkt", &"munition", &"munition"], "nach": &"jonas"},
	&"licht": {"von": "Marit", "titel": "Licht im Hangar", "text": "„Ihr werdet im Dunkeln arbeiten müssen. Stellt im Hangar zwei Arbeitslampen auf, dann findet ihr die Tankstutzen auch mit klammen Fingern.“", "art": "baue", "was": &"laterne", "zahl": 2, "wo": "Hangar", "lohn": [&"kanister", &"tee"], "nach": &"antenne"},
	&"radar": {"von": "Marit", "titel": "Augen auf dem Turm", "text": "„Im Tower läuft noch das Bodenradar, solange Strom da ist. Geht hinauf und lest das Wachbuch. Wenn einer von euch oben bleibt, seht ihr alle auf dem Lageplan, wer sich wo bewegt.“", "art": "finde", "was": &"turm1", "zahl": 1, "lohn": [&"schalldaempfer", &"batterien", &"batterien"], "nach": &"antenne"},
	&"packer": {"von": "Karin", "titel": "Unter unseren Füßen", "text": "„Nachts klopft es unter dem Boden. Lina sagt, da wohnt jemand. Geht in den Gepäckkeller und seht nach. Nehmt eine Lampe mit, bitte.“", "art": "finde", "was": &"keller2", "zahl": 1, "lohn": [&"lampe", &"batterien", &"gas", &"schokolade"], "nach": &"suppe"},
	&"apotheke": {"von": "Karin", "titel": "Die Bordapotheke", "text": "„Einer von uns hat Fieber, und in der Maschine draußen liegt eine volle Apotheke. Zwei Mal Tabletten, mehr brauche ich nicht.“", "art": "bringe", "was": &"tabletten", "zahl": 2, "lohn": [&"weste", &"suppe", &"suppe"], "nach": &"packer"},
}
var stand := {}                 # Kennung -> Fortschritt, solange er laeuft
var fertig: Array = []
var spuren := false             # Frachtpapiere: Flugzeugteile stehen auf dem Lageplan
signal geaendert

func _ready() -> void: add_to_group("merkbar")
func offene(von: String) -> Array: return LISTE.keys().filter(func(a: StringName) -> bool: return LISTE[a].von == von and not stand.has(a) and not a in fertig and (not LISTE[a].has("nach") or LISTE[a].nach in fertig))
func laufende(von := "") -> Array: return LISTE.keys().filter(func(a: StringName) -> bool: return stand.has(a) and (von == "" or LISTE[a].von == von))
static func passt(d: Dictionary, a: StringName) -> bool:
	if d.was == &"#essen": return Beute.daten(a).get("wirkung", {}).get("satt", 0) >= 8
	return a == d.was
## Was die Figur fuer diesen Auftrag gerade abgeben kann
func dabei(a: StringName, sp: Node) -> Array:
	var d: Dictionary = LISTE[a]; if d.art != "bringe" or not stand.has(a): return []
	if d.was == &"#antenne":
		var l := []; var da: Dictionary = stand[a] if stand[a] is Dictionary else {}
		for x: Array in [[&"metall", 3], [&"batterien", 2]]: for i in mini(sp.inventar.anzahl(x[0]), x[1] - da.get(x[0], 0)): l.append(x[0])
		return l
	return sp.inventar.inhalt.filter(func(x: StringName) -> bool: return passt(d, x) and not x in sp.gesperrt).slice(0, d.zahl - stand[a])
func brauchen(x: StringName) -> Array: return laufende().map(func(a: StringName) -> Dictionary: return LISTE[a]).filter(func(d: Dictionary) -> bool: return d.art == "bringe" and (passt(d, x) or d.was == &"#antenne" and x in [&"metall", &"batterien"]))
func zahl(a: StringName) -> int:
	if not stand[a] is Dictionary: return stand[a]
	var s := 0
	for n: int in stand[a].values(): s += n
	return s
func zeile(a: StringName) -> String: var d: Dictionary = LISTE[a]; return "%s   %d/%d" % [d.titel, zahl(a), d.zahl]

# ---- Entscheidet der Host ----
func host_annehmen(_id: int, a: StringName) -> void:
	if stand.has(a) or a in fertig: return
	stand[a] = {} if LISTE[a].was == &"#antenne" else 0
	if a == &"lina": _buch_verstecken()
	# Was schon getan ist, zaehlt
	if a == &"warm" and get_tree().get_node_count_in_group("feuertonne") > 0: _weiter(a, 1, 1)
	if a == &"licht": for l: Node3D in get_tree().get_nodes_in_group("laterne"): if stand.has(a) and _hier(LISTE[a], l.global_position): _weiter(a, 1, 1)
	_melden()
func _buch_verstecken() -> void:
	var l := get_tree().get_nodes_in_group("behaelter").filter(func(k: Behaelter) -> bool: return not k.offen and k is Koffer and Netz.runde.get_node("Welt").ort(k.global_position)[0] in ["Gepäckausgabe", "Abflughalle"])
	if l.is_empty(): l = get_tree().get_nodes_in_group("behaelter").filter(func(k: Behaelter) -> bool: return k.tabelle == "buch")
	if l: var k: Behaelter = l[Netz.runde.zufall.randi() % l.size()]; k.inhalt.append(&"kinderbuch"); k._auslegen(); k.geaendert.emit(); Netz.stand(k)
func host_abgeben(id: int, a: StringName, was: Array) -> void:
	if not stand.has(a): Netz.an(id, "bekommen", [was]); return
	if stand[a] is Dictionary: for x: StringName in was: stand[a][x] = stand[a].get(x, 0) + 1
	else: stand[a] += was.size()
	_weiter(a, 0, id)
func host_finde(id: int, was: StringName) -> void: ereignis("finde", was, id)
func _hier(d: Dictionary, ort: Vector3) -> bool: return not d.has("wo") or Netz.runde.get_node("Welt").ort(ort)[0] == d.wo
## Ruft auf, wer etwas Zaehlbares tut: Gegner besiegt, gebaut, gefunden, geoeffnet
func ereignis(art: String, was: StringName, id: int, ort := Vector3.ZERO) -> void:
	if not Netz.host(): return
	for a: StringName in laufende(): if LISTE[a].art == art and LISTE[a].was == was and _hier(LISTE[a], ort): _weiter(a, 1, id)
func _weiter(a: StringName, n: int, id: int) -> void:
	if n: stand[a] += n
	if zahl(a) >= LISTE[a].zahl:
		stand.erase(a); fertig.append(a); var lohn: Array = LISTE[a].lohn; var dinge := lohn.filter(func(x: StringName) -> bool: return not x.begins_with("#"))
		if dinge: Netz.an(id if id in Netz.namen else 1, "bekommen", [dinge])
		if &"#paket" in lohn: Netz.runde.wirf_ab(false)
		if &"#spuren" in lohn: spuren = true; Netz.melde("Oves Teile stehen jetzt auf dem Lageplan.")
		if a == &"falk": Netz.an_alle("erfolg", [&"falk"])
		if fertig.size() >= 5: Netz.an_alle("erfolg", [&"auftraege5"])
		Netz.zeige("erledigt", [LISTE[a].titel, Beute.liste(dinge) if dinge else "Marit schickt etwas"])
	_melden()
func _melden() -> void: geaendert.emit(); Netz.stand(self)
func merken() -> Dictionary: return {"s": stand, "f": fertig, "o": spuren}
func erinnern(d: Dictionary) -> void: stand = d.s; fertig = d.f; spuren = d.o; geaendert.emit()
