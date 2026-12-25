class_name Ereignisse
extends Node3D
## Jeden Tag passiert etwas Unerwartetes. Der Host wuerfelt, alle sehen dasselbe.
## Neues Ereignis: Zeile in LISTE und eine Funktion _start_<kennung>().

## Kennung -> Gewicht, fruehester Tag, Uhrzeit von bis, Dauer in Stunden
const LISTE := {
	&"polarlicht": [3, 1, 19.0, 21.5, 5.0], &"boee": [3, 2, 9.0, 15.0, 5.0], &"generator": [2, 1, 18.5, 19.6, 6.5], &"kurzschluss": [2, 2, 9.0, 14.0, 5.0], &"telefon": [4, 1, 10.0, 16.0, 5.0],
	&"haendler": [4, 2, 9.0, 14.0, 6.0], &"verirrt": [4, 1, 10.0, 16.0, 9.0], &"winker": [4, 2, 20.0, 22.5, 6.0], &"auszug": [3, 2, 10.0, 15.0, 5.0], &"geschenk": [2, 1, 9.0, 12.0, 0.0],
}
const PLAETZE := [Vector3(-16.4, 0, 6.6), Vector3(30, 0, 3.4), Vector3(-9.4, 0, 12.4), Vector3(24, 0, -2), Vector3(-15.6, 0, -7.4)]
var aktiv := {}                 # Kennung -> bis (Spielstunde)
var daten := {}                 # Kennung -> Ort oder Aehnliches
var gewesen: Array = []         # damit sich nichts sofort wiederholt
var winker := 0                 # wie oft ihr ihm schon gefolgt seid
var versteckt: Array = []       # Figuren, deren Andenken schon in der Welt liegt
var von_selbst := true
var _tag := 0
var _um := -1.0
var _takt := 0.0
var _klingel: AudioStreamPlayer3D

func _ready() -> void: add_to_group("merkbar"); von_selbst = not OS.has_environment("SPIEL_TEST")
func _welt() -> Welt: return Netz.runde.get_node("Welt")
func laeuft(k: StringName) -> bool: return aktiv.has(k) and _welt().stunde < aktiv[k]
func merken() -> Dictionary: return {"a": aktiv, "d": daten, "g": gewesen, "w": winker, "v": versteckt, "t": _tag, "u": _um}
func erinnern(d: Dictionary) -> void: aktiv = d.a; daten = d.d; gewesen = d.g; winker = d.w; versteckt = d.v; _tag = d.t; _um = d.u

func _process(dt: float) -> void:
	_takt -= dt; if _takt > 0 or Netz.runde == null: return
	_takt = 0.3; _klingeln()
	var w := _welt(); if laeuft(&"polarlicht") and Netz.ich and not w.drinnen(Netz.ich.global_position): Profil.erfolg(&"polarlicht")
	if not Netz.host() or not Netz.runde.laeuft or Netz.runde.vorbei: return
	for k: StringName in aktiv.keys(): if w.stunde >= aktiv[k]: aktiv.erase(k); _vorbei(k); Netz.stand(self)
	if not von_selbst or not Netz.runde.netz_fertig: return
	if _tag != w.tag():
		_tag = w.tag(); var l := LISTE.keys().filter(func(k: StringName) -> bool: return LISTE[k][1] <= _tag and not k in gewesen.slice(-3) and not (k == &"generator" and w.regel("stromlos", false))); var s := 0
		if _tag == w.fenster_tag(): _um = INF; return
		for k: StringName in l: s += LISTE[k][0]
		var z: int = Netz.runde.zufall.randi_range(1, s)
		for k: StringName in l:
			z -= LISTE[k][0]
			if z <= 0: gewesen.append(k); _um = (_tag - 1) * 24.0 + Netz.runde.zufall.randf_range(LISTE[k][2], LISTE[k][3]); break
		for i in int(w.regel("geschenke", 0)): _start_geschenk(false)
		if w.regel("geschenke", 0): Netz.melde("Irgendwo im Flughafen liegen Geschenke.")
	if w.stunde >= _um and not gewesen.is_empty():
		_um = INF; if not w.schnell or gewesen[-1] == &"polarlicht": start(gewesen[-1])
func start(k: StringName) -> void:
	if not Netz.host(): return
	if LISTE[k][4] > 0: aktiv[k] = _welt().stunde + LISTE[k][4]
	call("_start_" + k); Netz.stand(self)
func beende(k: StringName) -> void: if aktiv.has(k): aktiv.erase(k); _vorbei(k); Netz.stand(self)
func _vorbei(k: StringName) -> void:
	match k:
		&"haendler", &"verirrt", &"winker": for n: Node in get_tree().get_nodes_in_group("besucher"): if n.get_meta("art", &"") == k: Netz.entferne(n)
		&"polarlicht": Netz.melde("Das Licht am Himmel verblasst.")
		&"boee": Netz.melde("Die Böe ist durch.")
func _zufall(l: Array) -> Variant: return l[Netz.runde.zufall.randi() % l.size()]
func _freie_koffer() -> Array: return get_tree().get_nodes_in_group("behaelter").filter(func(k: Behaelter) -> bool: return not k.offen and k.schloss == &"" and k.tabelle != "" and not k.is_queued_for_deletion())
func _wertvoll() -> StringName: return _zufall(Beute.STUFEN[2] + [&"schalldaempfer", &"mp", &"katana", &"jagdgewehr"]) if not _welt().regel("faust", false) else _zufall([&"katana", &"machete", &"feueraxt", &"vorschlaghammer", &"weste", &"bolzenschneider", &"kanister"])

func _start_polarlicht() -> void: Netz.melde("Der Himmel reißt auf. Seht nach draußen!")
func _start_boee() -> void: Netz.melde("Der Wind dreht. Die nächsten Stunden wird es viel kälter. Bleibt am Feuer!")
func _start_generator() -> void: Netz.melde("Irgendwo springt ein Generator an. Heute Nacht bleibt das Licht länger an.")
func _start_kurzschluss() -> void: Netz.melde("Ein Knall, dann ist es dunkel. Der Strom ist weg."); Netz.zeige("klang", [Vector3(-16, 1, 0), "treffer_hart", 4.0, 40.0])
func _start_telefon() -> void:
	var l := _freie_koffer().filter(func(k: Node) -> bool: return k is Koffer); if l.is_empty(): aktiv.erase(&"telefon"); return
	var k: Koffer = _zufall(l); k.inhalt.append(&"telefon"); k.inhalt.append(_wertvoll()); daten[&"telefon"] = [Netz.pfad(k), k.global_position]; Netz.melde("Hört ihr das? Irgendwo klingelt ein Telefon.")
func _start_haendler() -> void:
	var p: Vector3 = _zufall(PLAETZE); Netz.erzeuge("besucher", &"haendler", p, Netz.runde.zufall.randf() * TAU, {"saat": Netz.runde.zufall.randi() % 100000}); Netz.melde("Ein alter Mann zieht einen Schlitten herein: %s. Er bleibt ein paar Stunden." % _welt().ort(p)[0])
func _start_verirrt() -> void:
	var p: Vector3 = _zufall([Vector3(33, 0, -5.5), Vector3(-38, 0, 12), Vector3(-24, 0, -40), Vector3(44, 0, -38.6), Vector3(3, -3.4, 5.5), Vector3(-15, 0, 26)]); Netz.erzeuge("besucher", &"verirrt", p, Netz.runde.zufall.randf() * TAU, {"saat": Netz.runde.zufall.randi() % 100000}); Netz.melde("Jemand ruft um Hilfe. Es kommt aus dieser Richtung: %s. Bringt Verbandszeug mit." % _welt().ort(p)[0])
func _start_winker() -> void:
	Netz.erzeuge("besucher", &"winker", _zufall([Vector3(14, 0, -42), Vector3(-6, 0, -46), Vector3(26, 0, -30)]), 0.0, {}); Netz.melde("Draußen auf dem Vorfeld schwenkt jemand eine Lampe.")
func _start_auszug() -> void:
	var r: Node = Netz.runde; var l: Array = r.LAGER.keys().filter(func(g: StringName) -> bool: return r.revier_lebt(g) and not r.friede(g)); if l.is_empty(): aktiv.erase(&"auszug"); return
	var g: StringName = _zufall(l); daten[&"auszug"] = g; var ziel := Vector3(-2, 0, -40)
	for x: Gegner in get_tree().get_nodes_in_group("gegner"): if x.gruppe == g and x.revier and x.ahnungslos() and x.rang != &"anfuehrer": x.ausflug(ziel + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)), aktiv[&"auszug"])
	Netz.melde("%s: Fast alle ziehen aufs Vorfeld hinaus. Ihr Lager steht ein paar Stunden fast leer." % Gegner.GRUPPEN[g].name)
func _start_geschenk(sag := true) -> void:
	var l: Array = get_tree().get_nodes_in_group("behaelter").filter(func(k: Node3D) -> bool: return k is Koffer and k.global_position.y > -0.5 and k.global_position.y < 0.5 and not k.is_queued_for_deletion()); if l.is_empty(): return
	for i in 12:
		var k: Node3D = _zufall(l); var p := k.global_position + Vector3(1.1, 0, 0).rotated(Vector3.UP, Netz.runde.zufall.randf() * TAU); p.y = 0.02
		var f := PhysicsShapeQueryParameters3D.new(); var b := BoxShape3D.new(); b.size = Vector3(0.6, 0.5, 0.6); f.shape = b; f.transform.origin = p + Vector3(0, 0.35, 0); f.collision_mask = 1 | 2 | 8 | 32
		if not get_world_3d().direct_space_state.intersect_shape(f, 1).is_empty(): continue
		var inhalt := [_zufall([&"schokolade", &"kekse", &"tee", &"whisky"]), _zufall([&"muetze", &"handschuhe", &"stiefel", &"pullover", &"fernglas", &"lampe"]), _wertvoll()]
		Netz.erzeuge("besucher", &"geschenk", p, Netz.runde.zufall.randf() * TAU, {"inhalt": inhalt, "saat": Netz.runde.zufall.randi() % 1000}); break
	if sag: Netz.melde("Jemand hat ein Geschenk dagelassen. Es liegt irgendwo zwischen den Koffern.")

## Jede Figur hat ein Andenken. Es liegt in einem noch geschlossenen Behaelter in ihrer Gegend
func host_andenken(_id: int, h: StringName) -> void:
	if h in versteckt or not Figuren.HERKUNFT.has(h): return
	versteckt.append(h); var d: Dictionary = Figuren.HERKUNFT[h]; var w := _welt(); var l := get_tree().get_nodes_in_group("behaelter").filter(func(k: Behaelter) -> bool: return not k.offen and w.ort(k.global_position)[0] in d.wo and k.tabelle != "" and k.tabelle != "waffen" and not k is Leiche)
	if l.is_empty(): l = _freie_koffer()
	if l: _zufall(l).inhalt.append(d.andenken)
	Netz.stand(self)

## Alle hoeren dasselbe Telefon
func _klingeln() -> void:
	var an := laeuft(&"telefon") and daten.has(&"telefon")
	if an:
		var k := Netz.runde.get_node_or_null(NodePath(daten[&"telefon"][0])) as Behaelter; an = k != null and not k.offen
		if not an and Netz.host(): beende(&"telefon"); return
	if an and _klingel == null: _klingel = AudioStreamPlayer3D.new(); _klingel.stream = load("res://sounds/telefon.wav"); _klingel.unit_size = 7; _klingel.max_distance = 42; _klingel.volume_db = 2; add_child(_klingel); _klingel.global_position = daten[&"telefon"][1]; _klingel.play()
	elif an and not _klingel.playing: _klingel.play()
	elif not an and _klingel: _klingel.queue_free(); _klingel = null
