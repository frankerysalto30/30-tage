extends Node3D
## Eine laufende Runde: verteilt die Beute, baut neue Dinge in die Welt, zeigt Schuesse und fuehrt die Gegner.

## 0 = jede Runde anders. Eine feste Zahl ergibt immer dieselbe Beute.
@export var startwert := 0
var laeuft := false
var vorbei := false
var netz_fertig := false
var _neu_backen := -1.0
var _backt := false
var _pruef := 0.0
var _gegner_takt := 0.0
var _spuren: Array[Node3D] = []
var zufall := RandomNumberGenerator.new()
var auftraege: Auftraege
var ereignisse: Ereignisse

# Nur sichtbare Flächen trennen. Kollision, Wegnetz und alte Speicherorte bleiben gleich.
func _flaechen_trennen() -> void:
	var boden: MeshInstance3D = $Gebaeude/Boden
	var platte := boden.mesh.duplicate() as PlaneMesh
	# Der Nachbarboden beginnt bei z=9,15. Die Außenkante bei -9,60 bleibt stehen.
	platte.size.y = 18.75
	platte.center_offset.z = -0.225
	boden.mesh = platte
	# Sich überdeckende Dachkanten sichtbar trennen, ohne Kollisionskörper zu verschieben.
	var abstand := 0.0
	for pfad in ["Gates/Dach", "Ladenzeile/Dach", "Frachthalle/Dach", "Dienstgang/Dach"]:
		var dach := get_node(pfad) as MeshInstance3D
		if not dach or not dach.mesh is BoxMesh: continue
		abstand += 0.012
		var schale := dach.mesh.duplicate() as BoxMesh
		schale.size += Vector3(abstand, abstand, abstand)
		dach.mesh = schale
	for m in $Waende.get_children():
		if not m is MeshInstance3D or not m.mesh is BoxMesh: continue
		var zugabe := 0.0
		if m.name.begins_with("Blech"): zugabe = 0.012
		elif m.name.begins_with("Sockel"): zugabe = 0.024
		elif m.name.begins_with("Leiste"): zugabe = 0.036
		else: continue
		# Die Stirnflächen an Türöffnungen lagen exakt in der Wandfläche.
		var teil := m.mesh.duplicate() as BoxMesh
		if teil.size.x > teil.size.z: teil.size.x += zugabe
		else: teil.size.z += zugabe
		m.mesh = teil

func _ready() -> void:
	_flaechen_trennen()
	var messung := preload("res://skripte/bildzeit.gd").new()
	messung.name = "Bildzeit"
	add_child(messung)
	var terminal := preload("res://skripte/terminal.gd").new()
	terminal.name = "Terminalspuren"
	add_child(terminal)
	var ankunft := preload("res://skripte/ankunft.gd").new()
	ankunft.name = "Ankunft"
	add_child(ankunft)
	var zug := preload("res://skripte/zugluft.gd").new()
	zug.name = "Zugluft"
	add_child(zug)
	var elin := preload("res://skripte/elin.gd").new()
	elin.name = "Elin"
	elin.position = Vector3(28.7, 0, -6.4)
	add_child(elin)
	var anbau := preload("res://skripte/nebenbereiche.gd").new()
	anbau.name = "Nebenbereiche"
	add_child(anbau)
	var flucht := preload("res://skripte/evakuierung.gd").new()
	flucht.name = "Evakuierung"
	add_child(flucht)
	var spuren := preload("res://skripte/sturmspuren.gd").new()
	spuren.name = "Sturmspuren"
	add_child(spuren)
	var vertrag := preload("res://skripte/abkommen.gd").new()
	vertrag.name = "Abkommen"
	add_child(vertrag)
	var verbindung := preload("res://skripte/verbindung.gd").new()
	verbindung.name = "Verbindung"
	add_child(verbindung)
	if startwert == 0: zufall.randomize()
	else: zufall.seed = startwert
	var d := Node3D.new(); d.name = "Dynamik"; add_child(d)
	var nav := NavigationRegion3D.new(); nav.name = "Wege"; add_child(nav)
	add_child(Fussspuren.new()); auftraege = Auftraege.new(); auftraege.name = "Auftraege"; add_child(auftraege); ereignisse = Ereignisse.new(); ereignisse.name = "Ereignisse"; add_child(ereignisse); auftraege.geaendert.connect($Spieler.hud._zeige_auftraege); _deko_ferne()
	Netz.bereit(self, $Spieler); $Welt.morgen.connect(_neuer_tag)
	if Netz.host():
		if Netz.laden: _fortsetzen.call_deferred()
		else: _verteilen(); $Spieler.beginne.call_deferred()
		_neu_backen = 0.1
	set_deferred("laeuft", true)

## Kleinkram wird in der Ferne nicht gezeichnet: je groesser, desto weiter sichtbar
func _deko_ferne() -> void:
	for k: Node in get_tree().get_nodes_in_group("deko"):
		for m: MeshInstance3D in k.find_children("*", "MeshInstance3D", true, false):
			var gr := m.get_aabb().size.length(); m.visibility_range_end = clampf(gr * 38, 16, 75); m.visibility_range_end_margin = 1.5
			if gr < 0.7: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _verteilen() -> void:
	var alle := get_tree().get_nodes_in_group("behaelter")
	for k: Behaelter in alle: k.fuellen(zufall, $Welt.regel("beute", 1.0)); _nach_regeln(k)
	Beute.absichern(get_tree().get_nodes_in_group("koffer"), zufall); _verstecken(alle)
	for g: StringName in LAGER: _besetzen(g, LAGER[g].zahl + int($Welt.regel("gegner", 0)))
## Umstaende: weniger Essen, keine Schusswaffen
func _nach_regeln(k: Behaelter) -> void:
	var essen: float = $Welt.regel("essen", 1.0); var faust: bool = $Welt.regel("faust", false); if essen >= 1.0 and not faust: return
	for i in range(k.inhalt.size() - 1, -1, -1):
		var a := k.inhalt[i]
		if essen < 1.0 and Beute.daten(a).get("wirkung", {}).get("satt", 0) >= 8 and zufall.randf() > essen: k.inhalt[i] = [&"metall", &"holz", &"batterien", &"stoff", &"klebeband", &"buch"][zufall.randi() % 6]
		elif faust and (Waffen.ist_schuss(a) or Waffen.AUFSAETZE.has(a) or Beute.daten(a).has("patronen")): k.inhalt[i] = [&"machete", &"beil", &"verband", &"metall", &"molotow", &"baseballschlaeger"][zufall.randi() % 6]
	k._auslegen()

## Die drei Gruppen und wo sie herumlaufen
const LAGER := {
	&"security": {"zahl": 4, "waffen": [&"pistole", &"taser", &"pistole", &"pistole", &"sturmgewehr"], "posten": [Vector3(6.4, 0, 13), Vector3(12.8, 0, 21), Vector3(14, 0, 28), Vector3(-1.5, 0, 22.5), Vector3(4.6, 0, 24.6), Vector3(16, 0, 14)]},
	&"gestrandete": {"zahl": 4, "waffen": [&"skistock", &"messer", &"golfschlaeger", &"faust", &"brechstange"], "posten": [Vector3(28, 0, 20), Vector3(26, 0, 25), Vector3(37.5, 0, 26.2), Vector3(39.6, 0, 20.2), Vector3(24, 0, 12.6), Vector3(35, 0, 28.8)]},
	&"arbeiter": {"zahl": 4, "waffen": [&"brechstange", &"feueraxt", &"brechstange", &"schrotflinte", &"feueraxt"], "posten": [Vector3(-34, 0, 17.6), Vector3(-25, 0, 26), Vector3(-45.6, 0, 27), Vector3(-39.5, 0, 26), Vector3(-34, 0, 33.6), Vector3(-24, 0, 18)]},
}
const HINTEN := [Vector3(12.8, 0, 21), Vector3(14, 0, 28), Vector3(16, 0, 19), Vector3(17, 0, 27), Vector3(10.5, 0, 22), Vector3(12, 0, 30.5)]
func _besetzen(g: StringName, zahl: int) -> void:
	var l: Dictionary = LAGER[g]; var da := get_tree().get_nodes_in_group("gegner").filter(func(x: Gegner) -> bool: return x.gruppe == g and x.revier).size()
	# An den ersten beiden Tagen bleibt die Security hinten vor ihrer Zentrale, der Bereich am Rolltor ist frei
	var orte: Array = HINTEN if g == &"security" and $Welt.tag() < 3 else l.posten
	for i in range(da, zahl):
		var p: Vector3 = orte[(i + 1) % orte.size()]; var x := {"variante": zufall.randi() % 20, "waffe": l.waffen[i % l.waffen.size()], "posten": orte}
		x["rang"] = _rang(g, i)
		if g == &"security" and i == 0 and $Welt.tag() == 1: x["mehr"] = [&"karte"]; x["rang"] = &"anfuehrer"; x["waffe"] = &"mp"; x["posten"] = [Vector3(14, 0, 28), Vector3(12, 0, 30.5), Vector3(17, 0, 27)]; p = Vector3(14, 0, 28)
		Netz.erzeuge("gegner", g, p + Vector3(zufall.randf_range(-0.5, 0.5), 0.05, zufall.randf_range(-0.5, 0.5)), zufall.randf() * TAU, x)
## Besondere Leute: am Anfang wenige, von Tag zu Tag mehr
func _rang(g: StringName, i: int) -> StringName:
	var tag: int = $Welt.tag(); if zufall.randf() > 0.16 + 0.05 * tag + (0.12 if i == 3 else 0.0): return &""
	var l: Array = {&"gestrandete": [&"laeufer", &"laeufer", &"brandstifter"], &"arbeiter": [&"brecher", &"brecher", &"brandstifter"], &"security": [&"laeufer", &"schild", &"schild"]}[g]
	return l[zufall.randi() % l.size()]
func _tisch() -> Tausch: return get_tree().get_first_node_in_group("tausch")
func friede(g: StringName) -> bool: return (has_node("Abkommen") and $Abkommen.ruhe(g)) or (g == Tausch.FREMD and _tisch() != null and _tisch().ruhe())
func bruch() -> void: if _tisch(): _tisch().bruch()
func revier_lebt(g: StringName) -> bool: return get_tree().get_nodes_in_group("gegner").any(func(x: Gegner) -> bool: return x.gruppe == g and x.heimisch())
## Flugzeugteile und Kerosin liegen jede Runde woanders
func _verstecken(alle: Array) -> void:
	var w: Welt = $Welt; var in_ := func(orte: Array) -> Behaelter:
		var l := alle.filter(func(k: Behaelter) -> bool: return w.ort(k.global_position)[0] in orte and not k is Koffer and k.tabelle != "waffen"); return l[zufall.randi() % l.size()]
	for t: Array in [[&"batterie", ["Frachthalle"]], [&"zuendkerzen", ["Ladenzeile"]], [&"hydraulik", ["Sicherheitszentrale"]], [&"enteiser", ["Gates", "Hangar"]]]: in_.call(t[1]).inhalt.append(t[0])
	for i in Flugzeug.bedarf() - 1: in_.call(["Frachthalle"] if i % 2 == 0 else ["Hangar", "Vorfeld", "Gates"]).inhalt.append(&"kanister")
## Jeden Morgen legen die Gruppen Vorraete nach, und alle paar Tage kommt Verstaerkung
func _neuer_tag() -> void:
	$Sturmspuren.morgens()
	$Abkommen.morgens()
	sturmschaden()
	$Elin.morgens($Welt.tag())
	var w: Welt = $Welt
	if w.phase() != Welt.abschnitt(w.tag() - 1, Netz.tage):
		Netz.melde(Welt.ABSCHNITTE[w.phase()] + " · " + Welt.RAT[w.phase()])
	for h: Hund in get_tree().get_nodes_in_group("hund"): h.morgens()
	for k: Kiste in get_tree().get_nodes_in_group("lager"):
		if revier_lebt(k.lager) and k.inhalt.size() < (2 if w.phase() >= 3 else 3): k.inhalt.append_array(Beute.wuerfle(k.tabelle, zufall)); _nach_regeln(k); k.geaendert.emit(); Netz.stand(k)
	var tag: int = $Welt.tag()
	if tag >= 3: for g: Gegner in get_tree().get_nodes_in_group("gegner"): if g.posten == HINTEN: g.posten = LAGER[&"security"].posten   # jetzt laufen sie Streife durch die ganze Halle
	if tag % 3 == 0:
		for g: StringName in LAGER: if revier_lebt(g): _besetzen(g, mini(LAGER[g].zahl + tag / 6, 7))
func _fortsetzen() -> void:
	laeuft = false; var s := Netz.laden; Netz.laden = {}
	Netz.einlesen(s); $Welt.regeln_lesen()
	if not s.stand.has(Netz.pfad($Elin)): $Elin.morgens($Welt.tag())
	var plan: Dictionary = s.get("zeitplan", {})
	_besuch_um = plan.get("besuch", -1.0)
	_abwurf_tag = plan.get("abwurf", 0)
	_zug_tag = plan.get("zug", 0)
	_angekuendigt = plan.get("warnung", false)
	# Beim Laden keine verpasste Welle direkt am Spawn nachholen.
	if _besuch_um >= 0 and _besuch_um <= $Welt.stunde: _besuch_um = $Welt.stunde + 2.0
	# Orte, die es beim Speichern noch nicht gab
	for k: Behaelter in get_tree().get_nodes_in_group("behaelter"): if k.tabelle != "" and not s.stand.has(Netz.pfad(k)): k.fuellen(zufall)
	var f: Dictionary = Netz.gesichert.get(Einstellungen.name_, Netz.gesichert.get(s.host, {}))
	if f: $Spieler.erinnern(f)
	else: $Spieler.beginne()
	laeuft = true; $Spieler.hud.neuer_tag($Welt.tag())

var _lampen_an: Variant = null
func _process(dt: float) -> void:
	# Die Deckenleuchten brennen ruhig. Frueher blinkten sie, das war beim Spielen nur anstrengend.
	if _lampen_an != $Welt.strom:
		_lampen_an = $Welt.strom
		for l: Light3D in get_tree().get_nodes_in_group("flackern"):
			l.visible = _lampen_an; l.light_energy = l.get_meta("kraft")
	if not Netz.host(): return
	if _neu_backen > 0:
		_neu_backen -= dt
		if _neu_backen <= 0: _backen()
	_pruef -= dt
	if _pruef <= 0: _pruef = 0.5; _pruefe_ende(); _beutezug(); if laeuft and netz_fertig and not vorbei and get_tree().get_nodes_in_group("hund").is_empty(): _hund()
	_besuch(); _abwurf()
	_gegner_takt -= dt
	if _gegner_takt <= 0 and Netz.dabei.size() > 0:
		_gegner_takt = 0.1; var l := []
		for g: Node in get_tree().get_nodes_in_group("gegner") + get_tree().get_nodes_in_group("hund"): l.append([str(g.name), g.global_position, g.rotation.y, g.zeichen(), g.velocity])
		for z in Netz.dabei: _gegner.rpc_id(z, l)
@rpc("authority", "unreliable_ordered") func _gegner(l: Array) -> void:
	for e: Array in l: var g := get_node_or_null("Dynamik/" + e[0]); if g and g.has_method("lage"): g.lage(e)

## Ab dem zweiten Tag wirft jemand aus Hoevik an manchen Tagen ein Paket ab. Alle sehen den Rauch
const ABWURF := [Vector3(-20, 0, -45), Vector3(9, 0, -20), Vector3(16, 0, -42), Vector3(27, 0, -48), Vector3(0, 0, -52), Vector3(29, 0, -53)]
# Nur der Host schickt vorhandene Wachen los. Die Beute bleibt unterwegs beim Traeger.
var _zug_tag := 0
var _traeger: Gegner
var _quelle: Kiste
var _heimat: Kiste
var _gut: StringName = &""
const VORRAT := [&"holz", &"stoff", &"metall", &"suppe", &"tee", &"verband", &"munition", &"batterien", &"brot", &"wasser"]

func _vorrat(k: Kiste) -> StringName:
	for a in k.inhalt:
		if a in VORRAT and (a not in k.angebrochen or k.inhalt.count(a) > 1): return a
	return &""

var _wache: Gegner
var _rest_kampf := 0.0
var _duell_vorbei := false

func _wache_sucht() -> void:
	if _duell_vorbei or _traeger.global_position.distance_to(_quelle.global_position) > 9.0: return
	var abstand := 8.0
	for g: Gegner in get_tree().get_nodes_in_group("gegner"):
		if g.gruppe != _quelle.lager or not g.frei_fuer_zug(): continue
		var d := g.global_position.distance_to(_traeger.global_position)
		if d < abstand and g.global_position.distance_to(_quelle.global_position) < 9 and g.freie_sicht(_traeger):
			_wache = g
			abstand = d
	if _wache == null: return
	_rest_kampf = 18.0
	_traeger.herausfordern(_wache)
	_wache.herausfordern(_traeger)
	Netz.zeige("ruf", [str(_wache.name), 2])
	Netz.melde("Marit: Kampf im Bereich %s! %s gegen %s." % [$Welt.ort(_quelle.global_position)[0], Gegner.GRUPPEN[_heimat.lager].name, Gegner.GRUPPEN[_quelle.lager].name])

func _kampf_aufloesen() -> void:
	if is_instance_valid(_wache): _wache.ablassen()
	if is_instance_valid(_traeger): _traeger.ablassen()
	_wache = null
	_rest_kampf = 0
	_duell_vorbei = true

func _kampfstand(w: Welt) -> void:
	_rest_kampf -= 0.5
	if not is_instance_valid(_wache) or _wache.is_queued_for_deletion():
		_kampf_aufloesen()
		if _traeger.zustand == Gegner.Z.STREIFT: _traeger.zum_lager(_quelle.global_position, w.stunde + 3)
		return
	if _rest_kampf <= 0 or _wache.zustand != Gegner.Z.DUELL or _traeger.zustand != Gegner.Z.DUELL:
		_zug_ende()

func _beutezug() -> void:
	var w: Welt = $Welt
	if not laeuft or not netz_fertig or vorbei: return
	if is_instance_valid(_traeger) and not _traeger.is_queued_for_deletion():
		_zug_weiter(w)
		return
	if _rest_kampf > 0:
		_kampf_aufloesen()
		Netz.melde("Marit: Die Wache hat den Beutezug gestoppt.")
	if w.schnell or w.tag() < 2 or w.tag() == _zug_tag or w.uhr() < 10 or w.uhr() >= 15: return
	if ereignisse.laeuft(&"auszug") or w.tag() == w.fenster_tag(): return
	_zug_tag = w.tag()
	var lager: Array[Kiste] = []
	for k: Kiste in get_tree().get_nodes_in_group("lager"):
		if revier_lebt(k.lager) and not friede(k.lager): lager.append(k)
	var paare := []
	for heim in lager:
		if heim.lager == &"security" and w.tag() < 3: continue
		var leute := []
		for g: Gegner in get_tree().get_nodes_in_group("gegner"):
			if g.gruppe == heim.lager and g.frei_fuer_zug(): leute.append(g)
		if leute.size() < 2: continue
		for ziel in lager:
			if heim != ziel and _vorrat(ziel) != &"": paare.append([heim, ziel, leute[0]])
	if paare.is_empty(): return
	var paar: Array = paare[zufall.randi() % paare.size()]
	_heimat = paar[0]
	_quelle = paar[1]
	_traeger = paar[2]
	_duell_vorbei = false
	_gut = &""
	_traeger.zum_lager(_quelle.global_position, w.stunde + 5)
	Netz.melde("Marit: %s auf Beutezug. Ziel ist das Lager der Gruppe „%s“." % [Gegner.GRUPPEN[_heimat.lager].name, Gegner.GRUPPEN[_quelle.lager].name])

func _zug_weiter(w: Welt) -> void:
	var hin := _gut == &""
	var ziel := _quelle if hin else _heimat
	if w.schnell or w.stunde >= _traeger._heim_ab or friede(_quelle.lager) or friede(_heimat.lager):
		_zug_ende()
		return
	if _rest_kampf > 0:
		_kampfstand(w)
		return
	if _traeger.zustand != Gegner.Z.STREIFT: return
	if hin:
		_wache_sucht()
		if _rest_kampf > 0: return
	if _traeger.global_position.distance_to(ziel.global_position) > 2.2: return
	if hin:
		var ware := _vorrat(ziel)
		if ware == &"":
			_zug_ende()
			return
		_gut = ware
		ziel.host_verbrauche(1, [ware])
		_traeger.mehr.append(ware)
		_traeger.zum_lager(_heimat.global_position, w.stunde + 5)
		Netz.melde("Marit: Der Dieb ist mit Beute auf dem Rückweg zur Gruppe „%s“." % Gegner.GRUPPEN[_heimat.lager].name)
	else:
		if _gut in _traeger.mehr:
			_traeger.mehr.erase(_gut)
			ziel.host_lege(1, _gut)
		_zug_ende()

func _zug_ende() -> void:
	# Auch nach einem abgebrochenen Rueckweg bleibt die Ware im Beutel des Gegners.
	_kampf_aufloesen()
	_traeger.zurueck()
	_traeger = null
	_gut = &""

var _abwurf_tag := 0
func _abwurf() -> void:
	var w: Welt = $Welt
	if not laeuft or vorbei or not netz_fertig or w.schnell or w.tag() == _abwurf_tag or w.tag() < 2 or w.uhr() < 11.0 or w.uhr() > 15.0: return
	_abwurf_tag = w.tag()
	if w.tag() == 2 or zufall.randf() < [0.42, 0.82, 0.55, 0.25, 0.34, 0.3, 0.58][w.phase()]: wirf_ab()
func wirf_ab(mit_besuch := true) -> void:
	var p: Vector3 = ABWURF[zufall.randi() % ABWURF.size()]
	for k: Node3D in get_tree().get_nodes_in_group("abwurf"): if k.offen: Netz.entferne(k)
	Netz.erzeuge("abwurf", &"", p, zufall.randf() * TAU, {"inhalt": Beute.wuerfle("abwurf", zufall)}); Netz.zeige("klang", [p, "fern", 10.0, 60.0]); Netz.melde("Marit über Funk: Auf dem Vorfeld liegt ein Paket für euch. Folgt dem roten Rauch!")
	var l := LAGER.keys().filter(func(g: StringName) -> bool: return revier_lebt(g) and not friede(g))
	if l.is_empty() or not mit_besuch: return
	var g: StringName = l[zufall.randi() % l.size()]; var tore := get_tree().get_nodes_in_group("eingang"); tore.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_to(p) < b.global_position.distance_to(p))
	for i in mini(1 + $Welt.tag() / 4, 4):
		var n: Gegner = Netz.erzeuge("gegner", g, tore[0].global_position + Vector3(zufall.randf_range(-0.8, 0.8), 0.05, zufall.randf_range(-0.8, 0.8)), 0.0, {"variante": zufall.randi() % 20, "waffe": Gegner.wuerfle_waffe(g, zufall, $Welt.tag())}); n.suche(p)

## Jeden Tag kommt irgendwann jemand vorbei, von Tag zu Tag mehr
var _besuch_um := -1.0
var _angekuendigt := false
func zeitplan() -> Dictionary:
	return {"besuch": _besuch_um, "abwurf": _abwurf_tag, "zug": _zug_tag, "warnung": _angekuendigt}

func sturmschaden() -> void:
	var w: Welt = $Welt
	if w.phase() != 5 or w.regel("besuch", 1.0) == 0: return
	var teile := get_tree().get_nodes_in_group("bauwerk").filter(func(b: Node) -> bool: return b is Bauwerk and b.leben > 30 and not b.is_queued_for_deletion())
	if teile.is_empty(): return
	var teil: Bauwerk = teile[zufall.randi() % teile.size()]
	teil.leben = maxf(25, teil.leben - zufall.randf_range(12, 24))
	Netz.stand(teil)
	Netz.melde("Sturmschaden · %s in %s reparieren" % [Bauwerk.PLAENE[teil.art].name, w.ort(teil.global_position)[0]])
func _besuch() -> void:
	if not laeuft or vorbei: return
	var w: Welt = $Welt; var tag := w.tag()
	if _besuch_um < 0: _besuch_um = (tag - 1) * 24.0 + (zufall.randf_range(13.0, 16.0) if tag == 1 else zufall.randf_range(9.0, 21.0)); if _besuch_um < w.stunde: _besuch_um += 24.0
	if w.schnell or w.auge() or w.tag() == w.fenster_tag() or w.regel("besuch", 1.0) <= 0: return
	if w.phase() in [2, 4, 5] and not _angekuendigt and _besuch_um - w.stunde < 1:
		_angekuendigt = true
		Netz.zeige("spannung", [20.0])
		Netz.zeige("durchsage")
		_besuch_um = maxf(_besuch_um, w.stunde + 0.75)
	if w.stunde < _besuch_um: return
	_angekuendigt = false
	_besuch_um = preload("res://skripte/ansturm.gd").naechster(w.stunde, w.regel("besuch", 1.0), zufall)
	var wer: StringName = [&"gestrandete", &"gestrandete", &"arbeiter", &"security"][zufall.randi() % clampi(tag, 1, 4)]
	if friede(wer):
		var gruppen := LAGER.keys().filter(func(g): return not friede(g))
		if gruppen.is_empty(): return
		wer = gruppen[zufall.randi() % gruppen.size()]
	# Das letzte Flugfenster bleibt frei. Ein kleiner Trupp kommt vor dem letzten Tag.
	if w.phase() == 6:
		if tag != w.fenster_tag(): ueberfall(wer, 2, [], [&"laeufer"])
		return
	if w.phase() == 0:
		if tag == 1 or zufall.randf() < 0.55: ueberfall(wer, 1, [&"faust"])
		return
	if w.phase() == 4:
		ueberfall(wer, zufall.randi_range(4, 6), [], [&"brecher", &"laeufer"])
		return
	if w.phase() == 2:
		ueberfall(wer, zufall.randi_range(2, 4), [], [&"laeufer"])
		return
	# Vereinzelt schwere Trupps statt eines starren Fünf-Tage-Takts
	if w.phase() >= 3 and zufall.randf() < 0.24:
		ueberfall(&"arbeiter", mini(3 + tag / 5, 7), [], [&"brecher", &"brandstifter", &"laeufer"]); Netz.melde("Sie kommen, und sie sind viele. Verrammelt die Türen!"); return
	ueberfall(wer, mini(1 + (tag - 1) / 2, 5), [&"faust"] if tag == 1 else []); Netz.melde("Vom Vorfeld kommt jemand herein." if tag == 1 else "Da kommt jemand vom Vorfeld. Leise.")

## Oves Hund liegt jede Runde woanders
func _hund() -> void:
	var p := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, Hund.ORTE[zufall.randi() % Hund.ORTE.size()]); Netz.erzeuge("hund", &"", p + Vector3(0, 0.05, 0), zufall.randf() * TAU)
func hund() -> Hund: return get_tree().get_first_node_in_group("hund")
## Alle liegen oder sind tot: Runde verloren
func _pruefe_ende() -> void:
	if vorbei or not laeuft or Netz.allein(): return
	for f in Netz.alle_figuren(): if f.lebt and not f.liegt: return
	vorbei = true; Netz.loeschen(); Netz.an_alle("ende", ["tot"])

# ---------- Neue Dinge ----------
func dyn(typ: String, art: StringName, extra: Dictionary) -> Node3D:
	match typ:
		"ding":
			var g: Gegenstand = load("res://szenen/gegenstand.tscn").instantiate(); g.art = art; g.linear_velocity = extra.get("v", Vector3.ZERO); return g
		"bau": geaendert(); return Bauwerk.neu(art)
		"wurf": var u := Wurf.new(); u.einrichten(art, extra.v); return u
		"abwurf": var k: Kiste = load("res://skripte/abwurf.gd").new(); k.inhalt.assign(extra.inhalt); return k
		"brand": return Brand.new()
		"beutel":
			var k: Koffer = load("res://szenen/koffer.tscn").instantiate(); k.art = Koffer.Art.STOFF; k.farbe = Color(0.13, 0.12, 0.09); k.inhalt.assign(extra.inhalt); return k
		"besucher":
			if art == &"geschenk": var ge = load("res://skripte/geschenk.gd").new(); ge.saat = extra.get("saat", 0); ge.inhalt.assign(extra.inhalt); return ge
			var be := Besucher.new(); be.einrichten(art, extra); return be
		"hund": return Hund.new()
		"notiz": var no := Notiz.new(); no.kennung = art; return no
		"leiche": var l := Leiche.new(); l.einrichten(art, extra); return l
		"gegner": var g := Gegner.new(); g.einrichten(art, extra); return g
	return Node3D.new()
# Der Host hat für sich selbst keinen Mitspieler-Knoten. Beide Seiten nutzen die Spieler-ID.
func host_aufhelfen(von: int, ziel_id: int) -> void:
	if von == ziel_id or vorbei: return
	var helfer: Node3D = Netz.ich if von == Netz.id() else Netz.figuren.get(von)
	var ziel: Node3D = Netz.ich if ziel_id == Netz.id() else Netz.figuren.get(ziel_id)
	if not is_instance_valid(helfer) or not is_instance_valid(ziel): return
	if not helfer.lebt or helfer.liegt or not ziel.lebt or not ziel.liegt: return
	if helfer.global_position.distance_to(ziel.global_position) > 2.8: return
	$Verbindung.rettungen += 1
	Netz.stand($Verbindung)
	Netz.an(ziel_id, "aufhelfen", [Netz.namen.get(von, "")])

func host_fallen(_id: int, art: StringName, ort: Vector3, v: Vector3) -> void: Netz.erzeuge("ding", art, ort, randf() * TAU, {"v": v})
func host_bauen(_id: int, art: StringName, ort: Vector3, dreh: float) -> void: Netz.erzeuge("bau", art, ort, dreh); auftraege.ereignis("baue", art, _id, ort)
func host_wirf(_id: int, art: StringName, ort: Vector3, v: Vector3) -> void: Netz.erzeuge("wurf", art, ort, 0.0, {"v": v})
func host_beutel(_id: int, inhalt: Array, ort: Vector3) -> void: Netz.erzeuge("beutel", &"", ort, 0.0, {"inhalt": inhalt})

## Hier ist gerade etwas verschwunden (Bank zerlegt, Kiste abgebaut): Was darauf lag, faellt herunter.
## Laeuft bei jedem Spieler fuer sich, denn alle entfernen dieselben Dinge.
func nachrutschen(ort: Vector3, weite := 2.6) -> void:
	await get_tree().physics_frame; await get_tree().physics_frame
	if not is_inside_tree(): return
	for d: Gegenstand in get_tree().get_nodes_in_group("ding"): if d.global_position.distance_to(ort) < weite + 1.0: d.sleeping = false
	# Koffer und lose Deko (Kissen, Weste) sind keine Koerper, die von selbst fallen
	for k: Node3D in get_tree().get_nodes_in_group("koffer") + $Deko.get_children().filter(func(x: Node) -> bool: return x.name.begins_with("Kissen") or x.name.begins_with("Weste")):
		if k.is_queued_for_deletion() or k.global_position.distance_to(ort) > weite or k.has_meta("faellt"): continue
		var von := k.global_position + Vector3(0, 0.12, 0); var f := PhysicsRayQueryParameters3D.create(von, von - Vector3(0, 6, 0), 1 | 32); if k is CollisionObject3D: f.exclude = [k.get_rid()]
		var t := get_world_3d().direct_space_state.intersect_ray(f)
		if not t or k.global_position.y - t.position.y < 0.05: continue
		k.set_meta("faellt", true); var tw := k.create_tween(); tw.tween_property(k, "global_position:y", t.position.y, sqrt((k.global_position.y - t.position.y) / 4.9)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(func() -> void: k.remove_meta("faellt"); Ton.ort(k, "deckel", -8.0); nachrutschen(k.global_position, 1.2))

# ---------- Wege der Gegner ----------
## Etwas Festes wurde gebaut oder entfernt: Wegenetz bald neu berechnen
func geaendert() -> void: _neu_backen = 1.0
func _backen() -> void:
	if _backt: _neu_backen = 0.5; return
	_backt = true
	var n := NavigationMesh.new(); n.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS; n.geometry_collision_mask = 1; n.cell_size = 0.15; n.cell_height = 0.2; n.agent_radius = 0.3; n.agent_height = 1.8; n.agent_max_climb = 0.4; n.sample_partition_type = NavigationMesh.SAMPLE_PARTITION_MONOTONE;   # die Vorgabe verwechselt Treppenlaeufe uebereinander
	n.agent_max_slope = 40.0; n.filter_ledge_spans = true; n.filter_baking_aabb = AABB(Vector3(-61, -4.2, -61), Vector3(112, 15.6, 101)); n.filter_low_hanging_obstacles = true
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map, 0.15); NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map, 0.2)
	var q := NavigationMeshSourceGeometryData3D.new(); NavigationServer3D.parse_source_geometry_data(n, q, self)
	# Die niedrigen Stuehle sind keine Treppenstufen. Nur im Wegnetz hoeher ansetzen.
	for stuhl: Node3D in $Ladenzeile.find_children("Stuhl*", "Node3D", false, false):
		var ecken := PackedVector3Array()
		for punkt in [Vector3(-0.25, 0, -0.25), Vector3(0.25, 0, -0.25), Vector3(0.25, 0, 0.25), Vector3(-0.25, 0, 0.25)]:
			ecken.append(stuhl.to_global(punkt))
		q.add_projected_obstruction(ecken, 0.0, 1.4, false)
	# Das erste Netz gehört zum Laden. Beim schnellen Rundenwechsel darf kein
	# Hintergrundauftrag aus der alten Szene noch auf diese zugreifen.
	if not netz_fertig:
		NavigationServer3D.bake_from_source_geometry_data(n, q)
		$Wege.navigation_mesh = n
		_backt = false
		netz_fertig = true
		return
	NavigationServer3D.bake_from_source_geometry_data_async(n, q, _wege_fertig.bind(n))

func _wege_fertig(n: NavigationMesh) -> void:
	_backt = false
	if not is_inside_tree() or is_queued_for_deletion() or Netz.runde != self: return
	$Wege.navigation_mesh = n

# ---------- Geraeusche, die Gegner hoeren ----------
func host_laerm(_id: int, ort: Vector3, weite: float) -> void: laerm(ort, weite)
## von: Gegner, der den Laerm macht. Seine eigenen Leute stoert das nicht
func laerm(ort: Vector3, weite: float, von: Gegner = null) -> void:
	if not Netz.host(): return
	for g: Gegner in get_tree().get_nodes_in_group("gegner"): if von == null or g.gruppe != von.gruppe: g.hoert(ort, weite if absf(g.global_position.y - ort.y) < 2.4 else weite * 0.45)   # Decken daempfen
func ueberfall(gruppe: StringName, zahl: int, waffen: Array = [], raenge: Array = []) -> void:
	var tore := get_tree().get_nodes_in_group("eingang")
	if tore.is_empty() or not Netz.host(): return
	var figuren := Netz.alle_figuren()
	var t: Node3D
	var beste := -INF
	# Weder am Host noch am Gast sichtbar aus dem Nichts erscheinen.
	for tor: Node3D in tore:
		var wert := einlass(tor.global_position, figuren)
		if wert > beste:
			beste = wert
			t = tor
	if t == null or beste < 0: return
	var aktive := 0
	for figur in figuren:
		if figur.lebt and not figur.liegt: aktive += 1
	var draussen := 0
	for g_: Gegner in get_tree().get_nodes_in_group("gegner"):
		if not g_.revier and not g_.aufgegeben and not g_.is_queued_for_deletion(): draussen += 1
	zahl = preload("res://skripte/ansturm.gd").staerke(zahl, aktive, draussen, $Welt.phase(), Netz.regeln.get("schwer", 1))
	zahl = $Elin.abfangen(zahl)
	if zahl > 0:
		$Verbindung.angriffe += 1
		Netz.stand($Verbindung)
		Netz.zeige("spannung", [18.0])
	var ziel := Vector3(-5, 0, 15) if gruppe == &"security" else Vector3(-8, 0, 3)
	if gruppe == &"gestrandete": ziel = Vector3(8, 0, 1)
	for i in zahl:
		var g: Gegner = Netz.erzeuge("gegner", gruppe, t.global_position + Vector3(zufall.randf_range(-0.8, 0.8), 0.05, zufall.randf_range(-0.8, 0.8)), t.rotation.y, {"variante": zufall.randi() % 20, "rang": raenge[i] if i < raenge.size() else (&"" if waffen else _rang(gruppe, i)), "waffe": waffen[i % waffen.size()] if waffen else Gegner.wuerfle_waffe(gruppe, zufall, $Welt.tag())})
		g.suche(ziel, true)

# ---------- Zeigen, was andere tun ----------
func zeige_flug(km: int) -> void: vorbei = true; $Spieler.bedienbar = false; $Spieler.visible = false; $Spieler.hud.film(); get_tree().get_first_node_in_group("flugzeug").abflug(km, $Spieler.hud)
func _figur(id: int) -> Node: return Netz.figuren.get(id)
func zeige_hieb(id: int, dauer: float) -> void: var f := _figur(id); if f: f.schlag(dauer); Ton.ort(f, "hieb", -8.0, 0.1)
func zeige_impuls(kennung: String, richtung: Vector3, kopf: bool) -> void:
	var ziel := get_node_or_null("Dynamik/" + kennung) as Gegner
	if ziel: ziel._g.impuls(richtung, kopf)

func zeige_treffer(ort: Vector3, was: String) -> void:
	_klang(ort, "treffer" if was == "koerper" else "treffer_hart", -4.0)
	if was == "koerper": _wolke(ort, Vector3.UP, Color(0.20, 0.012, 0.01), 9, 0.9)
	else: _wolke(ort, Vector3.UP, Color(0.5, 0.5, 0.5), 5, 0.8)
## Schuss von einer Figur (id) oder einem Gegner (Name). enden: [[ort, normale, koerper], ..]
func zeige_schuss(wer: Variant, waffe: StringName, enden: Array, leise := false) -> void:
	var von := Vector3.INF; var d: Dictionary = Waffen.ARTEN[waffe]
	var ton: String = "schuss_leise" if leise and not d.has("leise") else d.ton; leise = leise or d.has("leise")
	if wer is int and wer == Netz.id(): von = $Spieler.haende.muendung(); $Spieler.ton(ton, -7 if waffe != &"taser" else -12, 0.04)
	else:
		var f: Node = _figur(wer) if wer is int else get_node_or_null("Dynamik/" + str(wer))
		if f == null: return
		f.rueckstoss(); von = f.muendung(); _klang(von, ton, -6.0 if waffe == &"taser" or leise else 4.0, 14.0)
	if waffe not in [&"armbrust", &"taser"] and not enden.is_empty():
		var richtung: Vector3 = (enden[0][0] - von).normalized()
		preload("res://skripte/huelse.gd").auswurf(self, von, richtung, waffe)
	if leise:
		_strich(von, enden[0][0], Color(0.6, 0.55, 0.5), 0.06)
		if enden[0][2]: _wolke(enden[0][0], Vector3.UP, Color(0.20, 0.012, 0.01), 10, 1.2)
		return
	if waffe != &"taser": _blitz(von)
	for e: Array in enden:
		_strich(von, e[0], Color(0.5, 0.75, 1.0) if waffe == &"taser" else Color(1.0, 0.82, 0.5), 0.12 if waffe == &"taser" else 0.05)
		if e[2]: _wolke(e[0], (von - e[0]).normalized(), Color(0.20, 0.012, 0.01), 10, 1.2)
		elif e[1] != Vector3.ZERO:
			var stoff := clampi(int(e[3]), 0, 3) if e.size() > 3 else 0
			var farben := [Color(0.45, 0.44, 0.42), Color(2.6, 1.1, 0.26), Color(0.58, 0.34, 0.16), Color(0.72, 0.9, 1)]
			_wolke(e[0], e[1], farben[stoff], 9, 3.8 if stoff == 1 else 1.6)
			_loch(e[0], e[1])
	if enden and enden[0][1] != Vector3.ZERO and not enden[0][2]: _klang(enden[0][0], "einschlag", -6.0)

func zeige_erledigt(titel: String, lohn: String) -> void: $Spieler.hud.erledigt(titel, lohn)
func zeige_klang(ort: Vector3, n: String, db: float, weite: float) -> void: _klang(ort, n, db, weite)
func zeige_scherben(ort: Vector3) -> void: _klang(ort, "glas", 2.0, 9.0); _wolke(ort, Vector3.UP, Color(0.30, 0.16, 0.06), 16, 2.2)
func _klang(ort: Vector3, n: String, db: float, weite := 6.0) -> void:
	var k := Node3D.new(); add_child(k); k.global_position = ort; Ton.ort(k, n, db, 0.07, weite); get_tree().create_timer(4.0).timeout.connect(k.queue_free)
func _blitz(ort: Vector3) -> void:
	var l := OmniLight3D.new(); l.light_color = Color(1, 0.72, 0.38); l.light_energy = 5.0; l.omni_range = 9.0; l.light_volumetric_fog_energy = 2.0; add_child(l); l.global_position = ort
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * randf_range(0.13, 0.22); m.mesh = q; m.material_override = _leucht(Color(6, 3.6, 1.6)); m.rotation.z = randf() * TAU; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; l.add_child(m)
	get_tree().create_timer(0.045).timeout.connect(l.queue_free)
static var _leuchtmat := {}
func _leucht(f: Color) -> StandardMaterial3D:
	if _leuchtmat.has(f): return _leuchtmat[f]
	var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = f; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; s.billboard_keep_scale = true
	var gt := GradientTexture2D.new(); gt.width = 64; gt.height = 64; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1, 0.5); var g := Gradient.new(); g.set_color(0, Color.WHITE); g.set_color(1, Color(1, 1, 1, 0)); gt.gradient = g; s.albedo_texture = gt
	_leuchtmat[f] = s; return s
func _strich(a: Vector3, b: Vector3, f: Color, dauer: float) -> void:
	if a.distance_to(b) < 0.5: return
	var m := MeshInstance3D.new(); var z := BoxMesh.new(); z.size = Vector3(0.006, 0.006, a.distance_to(b)); m.mesh = z; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = Color(f, 0.5); s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.material_override = s; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m); m.global_position = (a + b) / 2; m.look_at(b, Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT); get_tree().create_timer(dauer).timeout.connect(m.queue_free)
func _wolke(ort: Vector3, richtung: Vector3, f: Color, n: int, v: float) -> void:
	var p := CPUParticles3D.new(); p.one_shot = true; p.explosiveness = 1.0; p.amount = n; p.lifetime = 0.5; p.direction = richtung; p.spread = 38; p.initial_velocity_min = v * 0.4; p.initial_velocity_max = v * 1.6; p.gravity = Vector3(0, -5, 0); p.scale_amount_min = 0.5; p.scale_amount_max = 1.5
	var q := QuadMesh.new(); q.size = Vector2(0.035, 0.035); var s := StandardMaterial3D.new(); s.albedo_color = f; s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.billboard_keep_scale = true; q.material = s; p.mesh = q; add_child(p); p.global_position = ort; p.emitting = true; get_tree().create_timer(1.0).timeout.connect(p.queue_free)
func _loch(ort: Vector3, n: Vector3, merken := true) -> void:
	if merken: $Sturmspuren.spur(ort,n)
	var d := Decal.new(); d.size = Vector3(0.07, 0.12, 0.07); d.texture_albedo = _lochbild(); add_child(d); d.global_position = ort
	d.basis = Basis(Quaternion(Vector3.UP, n)) if n.dot(Vector3.UP) > -0.99 else Basis(Vector3.RIGHT, PI); _spuren.append(d)
	if _spuren.size() > 60: _spuren.pop_front().queue_free()
static var _lb: GradientTexture2D
func _lochbild() -> Texture2D:
	if _lb == null: _lb = GradientTexture2D.new(); _lb.width = 32; _lb.height = 32; _lb.fill = GradientTexture2D.FILL_RADIAL; _lb.fill_from = Vector2(0.5, 0.5); _lb.fill_to = Vector2(1, 0.5); var g := Gradient.new(); g.offsets = [0.0, 0.35, 0.6, 1.0]; g.colors = [Color(0.01, 0.01, 0.01, 1), Color(0.02, 0.02, 0.02, 1), Color(0.3, 0.29, 0.28, 0.6), Color(0.4, 0.4, 0.4, 0)]; _lb.gradient = g
	return _lb
func zeige_dart(p: String, ort: Vector3, neu_: bool) -> void: var d := get_node_or_null(NodePath(p)); if d: d.stecke(ort, neu_)
func zeige_raupe() -> void: vorbei = true; $Spieler.bedienbar = false; $Spieler.visible = false; $Spieler.hud.film(); get_tree().get_first_node_in_group("raupe").abfahrt($Spieler.hud)
func zeige_hund(n: String) -> void: if hund(): hund().laut(n)
func zeige_gegnerhieb(n: String, dauer: float) -> void: var g := get_node_or_null("Dynamik/" + n); if g: g.schlag(dauer); Ton.ort(g, "hieb", -8.0, 0.1)
func zeige_ruf(n: String, was: int) -> void:
	var g := get_node_or_null("Dynamik/" + n); if g == null: return
	if was == 0: g.treffer(); Ton.ort(g, "schmerz%d" % randi_range(1, 3), 0.0, 0.12)
	elif was == 9: _klang(g.global_position, "tod", 0.0); _klang(g.global_position, "umfallen", -4.0)
	else: Ton.ort(g, "ruf%d" % was, 0.0, 0.12)

func partner(von: int, an: int, reichweite := 2.8) -> bool:
	if von == an or vorbei: return false
	var a: Node3D = Netz.ich if von == Netz.id() else Netz.figuren.get(von)
	var b: Node3D = Netz.ich if an == Netz.id() else Netz.figuren.get(an)
	if not is_instance_valid(a) or not is_instance_valid(b) or not a.lebt or a.liegt or not b.lebt: return false
	if a.global_position.distance_to(b.global_position) > reichweite: return false
	var p := a.global_position + Vector3.UP
	var q := b.global_position + Vector3.UP * 0.5
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, q, 33)).is_empty()
func host_ziehen(von: int, an: int) -> void:
	if not partner(von, an): return
	var a: Node3D = Netz.ich if von == Netz.id() else Netz.figuren.get(von)
	var b = Netz.ich if an == Netz.id() else Netz.figuren.get(an)
	if not b.liegt: return
	var jetzt := Time.get_ticks_msec()
	if jetzt - b.get_meta("griff", -1000) > 450 or b.get_meta("retter", 0) != von:
		b.set_meta("seit", jetzt)
	b.set_meta("griff", jetzt)
	b.set_meta("retter", von)
	Netz.an(an, "ziehen", [a.global_position, jetzt - b.get_meta("seit") > 700])
func host_reichen(von: int, an: int, a: StringName) -> void:
	if not Beute.ARTEN.has(a) or Beute.daten(a).has("patronen"): return
	if not partner(von, an):
		Netz.an(von, "bekommen", [[a]])
		return
	if a == &"verband": Netz.an(an, "verband")
	else: Netz.an(an, "bekommen", [[a]])

func host_tragen(von: int, an: int, aktiv: bool) -> void:
	if not partner(von, an): return
	var ziel: Node3D = Netz.ich if an == Netz.id() else Netz.figuren.get(an)
	if aktiv and not (ziel.schwer() if ziel is Spieler else ziel.schwer): return
	Netz.an(von, "tragen", [an if aktiv else 0])
	Netz.an(an, "tragen", [von if aktiv else 0])

func einlass(ort: Vector3, figuren: Array) -> float:
	var abstand := 100.0
	for f in figuren:
		if not f.lebt: continue
		var d := ort.distance_to(f.global_position)
		if d < 12: return -1
		var blick := PhysicsRayQueryParameters3D.create(f.global_position + Vector3.UP * 1.55, ort + Vector3.UP * 1.2, 33)
		if d < 42 and get_world_3d().direct_space_state.intersect_ray(blick).is_empty(): return -1
		abstand = minf(abstand, d)
	return abstand


func host_wurf(von: int, an: int, art: StringName) -> void:
	if not Beute.ARTEN.has(art) or Beute.daten(art).has("patronen"): return
	if not partner(von, an, 7.5):
		Netz.an(von, "bekommen", [[art]])
		return
	var a: Node3D = Netz.ich if von == Netz.id() else Netz.figuren.get(von)
	var b: Node3D = Netz.ich if an == Netz.id() else Netz.figuren.get(an)
	Netz.zeige("zuwurf", [a.global_position + Vector3.UP * 1.25, b.global_position + Vector3.UP, art])
	Netz.an(an, "bekommen", [[art]])

func zeige_zuwurf(a: Vector3, b: Vector3, art: StringName) -> void:
	var ding: Node3D = Beute.modell(art)
	add_child(ding)
	ding.global_position = a
	var tw := ding.create_tween()
	tw.tween_method(func(t: float) -> void:
		ding.global_position = a.lerp(b, t) + Vector3.UP * sin(PI * t) * 0.45
		ding.rotation.x = TAU * t, 0.0, 1.0, clampf(a.distance_to(b) / 12, 0.2, 0.55))
	tw.tween_callback(ding.queue_free)

func zeige_spannung(sekunden: float) -> void:
	$Verbindung.druck = clampf(sekunden, 0, 22)
func zeige_durchsage() -> void:
	$Verbindung.funk(1)
