class_name Hund
extends CharacterBody3D
## Bamse, der Hund des Piloten Ove. Hungrig und scheu; wer ihm zu essen gibt, dem folgt er.
## Er warnt vor Gegnern, beisst im Kampf zu, schnueffelt Flugzeugteile auf und bringt morgens etwas mit. Er stirbt nie.

enum Z { SCHEU, FOLGT, BLEIBT, BEISST, WUND, SPUER }
const NAME := "Bamse"
## Hier kann er in einer Runde liegen
const ORTE := [Vector3(4, -3.4, -2), Vector3(-8, -3.4, 5), Vector3(-17, 0, 3.4), Vector3(36, 0, 2), Vector3(43.5, 0, -41.5), Vector3(-38, 0, -30), Vector3(-1.3, -3.4, 22)]
const HOLT := [&"holz", &"stoff", &"metall", &"batterien", &"riegel", &"munition", &"suppe", &"klebeband", &"feuerzeug", &"verband", &"schokolade", &"whisky"]
const SPUEREN := [&"batterie", &"zuendkerzen", &"hydraulik", &"enteiser", &"kanister", &"karte"]
var zustand := Z.SCHEU
var herr := 0                   # wem er folgt (Kennung), 0 = niemand
var satt := 0.0                 # Stunden, bis er wieder Hunger hat
var kraft := 3                  # so viele Kaempfe haelt er aus, bis er sich ausruhen muss
var platz := Vector3.ZERO       # wo er bleiben soll
var gemeldet: Array = []        # Behaelter, an denen er schon angeschlagen hat
var _g: Hundekoerper
var _nav: NavigationAgent3D
var _denk := 0.0
var _beiss := 0.0
var _opfer: Gegner
var _knurr := 0.0
var _laut := 8.0
var _spur: Node3D
var _spur_ab := 20.0
var _ruhe := 0.0
var _streichel := 0.0
var _netz: Array = []
var _schritt := 0.0
var _uhr := -1.0
var _tempo := 0.0

func _ready() -> void:
	add_to_group("hund"); add_to_group("merkbar"); collision_layer = 8; collision_mask = 1; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	floor_snap_length = 0.45; floor_max_angle = deg_to_rad(48)
	var f := CollisionShape3D.new(); var b := CapsuleShape3D.new(); b.radius = 0.24; b.height = 0.95; f.shape = b; f.rotation.x = PI / 2; f.position.y = 0.42; add_child(f)
	var k := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = 0.24; k.shape = s; k.position.y = 0.24; add_child(k)
	_g = Hundekoerper.new(); add_child(_g); _nav = NavigationAgent3D.new(); _nav.path_desired_distance = 0.5; _nav.target_desired_distance = 0.8; add_child(_nav); platz = global_position

func zahm() -> bool: return zustand != Z.SCHEU
func _figur(id: int) -> Node3D:
	for f in Netz.alle_figuren(): if (f.id if f is Mitspieler else 1) == id: return f
	return null
func _welt() -> Welt: return Netz.runde.get_node("Welt")

# ---------- Benutzen ----------
func _futter(sp: Node) -> StringName:
	var beste: StringName = &""; var w := 1e9
	for a: StringName in sp.inventar.inhalt:
		var s: float = Beute.daten(a).get("wirkung", {}).get("satt", 0); if s >= 8 and s < w and not a in sp.gesperrt and a != &"schokolade": w = s; beste = a
	return beste
func hinweis(sp: Node) -> String:
	if zustand == Z.WUND: return "Verbinden   (Verbandszeug)" if sp.inventar.hat(&"verband") else "Streicheln   (er ruht sich aus, Verbandszeug hilft)"
	if zustand == Z.SCHEU or satt <= 0:
		var f := _futter(sp); if f != &"": return "Füttern   (%s)" % Beute.daten(f).name
		return "!Er zittert und schaut auf deinen Rucksack. Etwas zu essen würde helfen" if zustand == Z.SCHEU else "Streicheln   (er hat Hunger)"
	return "%s streicheln" % NAME
func zweit(_sp: Node) -> String:
	if not zahm() or zustand == Z.WUND: return ""
	return "Komm mit" if zustand == Z.BLEIBT else "Bleib hier"
func dauer() -> float: return 0.9
func beginnt() -> void: pass
func benutzen(sp: Node) -> void:
	if zustand == Z.WUND and sp.inventar.weg(&"verband"): Netz.bitte(self, "pflege"); return
	if zustand == Z.SCHEU or satt <= 0:
		var f := _futter(sp); if f != &"" and sp.inventar.weg(f): Netz.bitte(self, "futter", [f]); return
	if zahm(): Netz.bitte(self, "streicheln"); sp.gestreichelt()
func zerlegen(_sp: Node) -> void: Netz.bitte(self, "platz")
func host_futter(id: int, a: StringName) -> void:
	satt = 20.0; Netz.zeige("klang", [global_position, "essen", -4.0, 5.0])
	if zustand == Z.SCHEU:
		zustand = Z.FOLGT; herr = id; Netz.an_alle("erfolg", [&"hund"]); Netz.an(id, "text", [NAME, "Er frisst dir aus der Hand, ohne dich aus den Augen zu lassen. Dann leckt er sich die Schnauze und setzt sich auf deinen Fuß.\n\nAm Halsband hängt eine Marke: „%s. Gehört zu Ove, Hangar 2. Bitte nicht füttern.“\n\nDafür ist es jetzt zu spät." % NAME, "%s folgt dir. E streichelt ihn, X lässt ihn warten. Er warnt dich, hilft im Kampf und riecht, wo Flugzeugteile liegen." % NAME])
	elif herr == 0: herr = id
	Netz.stand(self)
func host_pflege(_id: int) -> void: kraft = 3; zustand = Z.FOLGT; Netz.zeige("klang", [global_position, "bellen1", -2.0, 8.0]); Netz.stand(self)
func host_streicheln(id: int) -> void:
	_streichel = 3.0; if zustand != Z.WUND and herr != id: herr = id; Netz.melde("%s folgt jetzt %s." % [NAME, Netz.namen.get(id, "dir")])
	Netz.zeige("hund", ["hecheln"]); Netz.stand(self)
func host_platz(id: int) -> void:
	if zustand == Z.BLEIBT: zustand = Z.FOLGT; herr = id
	else: zustand = Z.BLEIBT; platz = global_position; _opfer = null
	Netz.zeige("klang", [global_position, "bellen1", -4.0, 8.0]); Netz.stand(self)

# ---------- Denken (nur beim Host) ----------
func _physics_process(dt: float) -> void:
	if not Netz.host(): _folge(dt); return
	if not Netz.runde.laeuft or not Netz.runde.netz_fertig: return
	var w := _welt(); var h := 0.0 if _uhr < 0 else w.stunde - _uhr; _uhr = w.stunde
	if zahm():
		satt = maxf(satt - h, 0)
		if zustand == Z.WUND: _ruhe -= h; if _ruhe <= 0: kraft = 3; zustand = Z.FOLGT; Netz.melde("%s ist wieder auf den Beinen." % NAME); Netz.stand(self)
	_denk -= dt; _beiss -= dt; _knurr -= dt; _streichel -= dt; _laut -= dt; _spur_ab -= dt
	if _denk <= 0: _denk = 0.25; _denken()
	var ziel := global_position; var nah := 0.8; var schau := Vector3.ZERO; var h_ := _figur(herr); _g.schnueffelt = false
	match zustand:
		Z.SCHEU:
			for f in Netz.alle_figuren(): if f.lebt and f.global_position.distance_to(global_position) < 5: schau = f.global_position - global_position
			if _laut <= 0: _laut = randf_range(7, 13); Netz.zeige("klang", [global_position, "winseln", 1.0, 11.0])
		Z.FOLGT, Z.WUND:
			if h_ and h_.lebt: ziel = h_.global_position; nah = 2.4 if _tempo < 0.1 else 1.7; schau = ziel - global_position
		Z.BLEIBT: ziel = platz; nah = 0.7
		Z.BEISST:
			if is_instance_valid(_opfer) and not _opfer.is_queued_for_deletion() and h_ and h_.global_position.distance_to(_opfer.global_position) < 17: ziel = _opfer.global_position; nah = 1.05; schau = ziel - global_position; _zubeissen()
			else: zustand = Z.FOLGT; _opfer = null
		Z.SPUER:
			if is_instance_valid(_spur) and h_ and h_.global_position.distance_to(global_position) < 22 and _spur_ab > 0:
				ziel = _spur.global_position; nah = 1.3; schau = ziel - global_position; _g.schnueffelt = _tempo > 0.1 or fmod(_spur_ab, 5.0) > 1.5
				if global_position.distance_to(ziel) < 2.2 and _laut <= 0: _laut = 4.5; Netz.zeige("hund", ["bellen2"])
			else: zustand = Z.FOLGT; _spur = null; _spur_ab = 25.0
	var d := Vector2(ziel.x - global_position.x, ziel.z - global_position.z).length(); var hoehe := absf(ziel.y - global_position.y); var tempo := 0.0
	if d > nah or hoehe > 1.5: tempo = clampf(1.3 + (d - nah) * 0.9, 1.3, 6.2) if zustand != Z.WUND else 1.2; if hoehe > 1.5: tempo = maxf(tempo, 4.6)
	if zustand == Z.SCHEU: tempo = 0.0
	# Weit weg oder festgelaufen: Er kennt Wege, die ihr nicht kennt
	if zustand in [Z.FOLGT, Z.WUND] and h_ and (d > 32 or hoehe > 3 and d < 1.5): _nachholen(h_)
	var zug := Vector3.ZERO
	if tempo > 0:
		if _nav.target_position.distance_to(ziel) > 0.6: _nav.target_position = ziel
		if not _nav.is_navigation_finished(): zug = _nav.get_next_path_position() - global_position; zug.y = 0; zug = zug.normalized() * tempo; schau = zug
	velocity.x = lerpf(velocity.x, zug.x, 1 - exp(-7 * dt)); velocity.z = lerpf(velocity.z, zug.z, 1 - exp(-7 * dt)); velocity.y = 0.0 if is_on_floor() else velocity.y - 11 * dt
	if schau.length_squared() > 0.01: rotation.y = lerp_angle(rotation.y, atan2(-schau.x, -schau.z), 1 - exp(-6 * dt))
	# Kommt er nicht weiter, springt er: auf das Gepaeckband, ueber Koffer
	_klemmt = _klemmt + dt if tempo > 0 and Vector2(get_real_velocity().x, get_real_velocity().z).length() < tempo * 0.25 else 0.0
	if _klemmt > 0.35 and is_on_floor(): _klemmt = 0.0; _spruenge += 1; velocity = zug.normalized() * 2.6 + Vector3(0, 4.0, 0)
	if _tempo > 1.5 and is_on_floor(): _spruenge = 0
	if _spruenge > 6 and h_ and zustand in [Z.FOLGT, Z.WUND] and h_.global_position.distance_to(global_position) > 6: _spruenge = 0; _nachholen(h_)
	move_and_slide(); _tempo = Vector2(velocity.x, velocity.z).length(); _zeigen(dt)
func _nachholen(f: Node3D) -> void:
	var hinten := f.global_position + (f.global_basis.z if f is Spieler else Vector3.BACK) * 3.0
	global_position = NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, hinten) + Vector3(0, 0.1, 0); velocity = Vector3.ZERO
func _denken() -> void:
	if not zahm(): return
	var h_ := _figur(herr); if h_ == null or not h_.lebt: for f in Netz.alle_figuren(): if f.lebt: herr = f.id if f is Mitspieler else 1; h_ = f
	var nah: Gegner = null; var weit := 24.0; var kampf: Gegner = null
	for g: Gegner in get_tree().get_nodes_in_group("gegner"):
		if g.friedlich() or g.zustand == Gegner.Z.FLIEHT: continue
		var d := g.global_position.distance_to(global_position) + absf(g.global_position.y - global_position.y) * 3
		if d < weit: weit = d; nah = g
		if g.zustand == Gegner.Z.KAEMPFT and h_ and g.global_position.distance_to(h_.global_position) < 13 and (kampf == null or d < kampf.global_position.distance_to(global_position)): kampf = g
	if kampf and zustand in [Z.FOLGT, Z.SPUER] and kraft > 0: zustand = Z.BEISST; _opfer = kampf; Netz.zeige("klang", [global_position, "bellen2", 4.0, 14.0]); Netz.stand(self); return
	# Hungrig passt er nicht auf
	if nah and satt > 0 and _knurr <= 0 and zustand in [Z.FOLGT, Z.BLEIBT, Z.SPUER] and weit < 20:
		_knurr = 45.0; Netz.zeige("hund", ["knurren"]); var schlafend: bool = h_ != null and h_.schlaeft
		Netz.melde("%s knurrt. Da ist jemand%s." % [NAME, _richtung(h_, nah.global_position) if h_ else ""])
		if schlafend or zustand == Z.BLEIBT and nah.zustand != Gegner.Z.STREIFT: Netz.zeige("klang", [global_position, "bellen2", 6.0, 30.0]); Netz.an_alle("geweckt", ["%s bellt. Jemand kommt!" % NAME])
		return
	if zustand == Z.FOLGT and _spur_ab <= 0 and satt > 0 and h_ and (nah == null or weit > 9):
		_spur_ab = 4.0
		for k: Behaelter in get_tree().get_nodes_in_group("behaelter"):
			if k in gemeldet or k.global_position.distance_to(h_.global_position) > 13 or absf(k.global_position.y - h_.global_position.y) > 2 or k.is_in_group("lagerkiste"): continue
			if k.inhalt.any(func(a: StringName) -> bool: return a in SPUEREN or String(a).begins_with("a_")):
				gemeldet.append(k); _spur = k; zustand = Z.SPUER; _spur_ab = 30.0; _laut = 0.0; Netz.zeige("hund", ["schnueffeln"]); Netz.melde("%s hat etwas in der Nase." % NAME); return
func _richtung(h_: Node3D, ort: Vector3) -> String:
	if absf(ort.y - h_.global_position.y) > 2.4: return " über euch" if ort.y > h_.global_position.y else " unter euch"
	var o: String = _welt().ort(ort)[0]; return ", Richtung %s" % o if o != _welt().ort(h_.global_position)[0] else " ganz in der Nähe"
func _zubeissen() -> void:
	if _beiss > 0 or global_position.distance_to(_opfer.global_position) > 1.6: return
	_beiss = 1.7; Netz.zeige("hund", ["knurren"]); Netz.zeige("treffer", [_opfer.global_position + Vector3(0, 0.6, 0), "koerper"])
	_opfer.host_treffer(herr, 11.0, _opfer.global_position - global_position, false, 1.2, true)
	if randf() < 0.16:
		kraft -= 1; Netz.zeige("klang", [global_position, "winseln", 4.0, 12.0])
		if kraft <= 0: zustand = Z.WUND; _ruhe = 12.0; _opfer = null; Netz.melde("%s ist verletzt und zieht sich zurück. Verbandszeug hilft." % NAME); Netz.stand(self)
## Morgens liegt manchmal etwas vor dem Bett
func morgens() -> void:
	gemeldet.clear(); if not zahm() or zustand == Z.WUND: return
	var h_ := _figur(herr); if h_ == null: return
	if satt <= 0: Netz.melde("%s sitzt vor deinem Rucksack und schaut dich an. Er hat Hunger." % NAME); return
	if randf() < 0.65:
		var a: StringName = HOLT[randi() % HOLT.size()]; Netz.erzeuge("ding", a, h_.global_position + Vector3(0.6, 0.5, 0.4), randf() * TAU); Netz.melde("%s hat dir etwas gebracht: %s." % [NAME, Beute.daten(a).name])

# ---------- Zeigen und Netz ----------
func laut(n: String) -> void:
	_g.maul(0.55 if n.begins_with("bellen") else 0.0); Ton.ort(self, n, 0.0 if n.begins_with("bellen") else -4.0, 0.08, 9.0)
func _zeigen(dt: float) -> void:
	_g.tempo = _tempo; _g.angst = 1.0 if zustand == Z.SCHEU else (0.35 if zustand == Z.WUND else 0.0)
	_g.freude = 0.0 if zustand == Z.SCHEU else (1.0 if _streichel > 0 else (0.15 if satt <= 0 or zustand == Z.WUND else 0.5))
	_ruhe_t = 0.0 if _tempo > 0.15 or zustand in [Z.BEISST, Z.SPUER] else _ruhe_t + dt
	_g.haltung = Hundekoerper.H.LIEGT if zustand in [Z.SCHEU, Z.WUND] and _tempo < 0.15 or _ruhe_t > 14 else (Hundekoerper.H.SITZT if _ruhe_t > 1.6 else Hundekoerper.H.STEHT)
	var f := _naechster(); _g.blick = Vector2.ZERO
	if f and _tempo < 1 and f.global_position.distance_to(global_position) < 5:
		var r := to_local(f.global_position + Vector3(0, 1.5, 0)); _g.blick = Vector2(clampf(atan2(-r.x, -r.z), -1.0, 1.0), clampf((r.y - 0.8) / maxf(Vector2(r.x, r.z).length(), 0.6), -0.3, 0.8))
	_schritt += _tempo * dt
	if _schritt > 0.8: _schritt = 0; Ton.ort(self, "schritt%d" % randi_range(1, 4), -22.0, 0.3, 4.0)
var _ruhe_t := 0.0
var _klemmt := 0.0
var _spruenge := 0
func _naechster() -> Node3D:
	var b: Node3D = null
	for f in Netz.alle_figuren(): if f.lebt and (b == null or f.global_position.distance_to(global_position) < b.global_position.distance_to(global_position)): b = f
	return b
func zeichen() -> int: return zustand | (8 if _g.schnueffelt else 0) | (16 if _streichel > 0 else 0) | (32 if satt > 0 else 0)
func lage(e: Array) -> void:
	if _netz.is_empty(): global_position = e[1]
	_netz = e; var z: int = e[3]; zustand = (z & 7) as Z; _g.schnueffelt = z & 8; _streichel = 1.0 if z & 16 else 0.0; satt = maxf(satt, 1.0) if z & 32 else 0.0; _tempo = Vector2(e[4].x, e[4].z).length()
func _folge(dt: float) -> void:
	if _netz.is_empty(): return
	global_position = global_position.lerp(_netz[1], 1 - exp(-9 * dt)); rotation.y = lerp_angle(rotation.y, _netz[2], 1 - exp(-9 * dt)); _zeigen(dt)
func merken() -> Dictionary: return {"z": zustand if zustand not in [Z.BEISST, Z.SPUER] else Z.FOLGT, "h": herr, "s": satt, "k": kraft, "o": global_position, "p": platz, "r": _ruhe}
func erinnern(d: Dictionary) -> void:
	zustand = d.z; herr = d.h; satt = d.s; kraft = d.k; platz = d.p; _ruhe = d.r; if Netz.host() or _netz.is_empty(): global_position = d.o
