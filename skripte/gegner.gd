class_name Gegner
extends CharacterBody3D
## Ein Mensch aus einer der drei Gruppen. Denkt nur beim Host; die anderen sehen seine Lage.

enum Z { WACHT, STREIFT, SUCHT, KAEMPFT, FLIEHT, BETAEUBT, DUELL }
const GRUPPEN := {
	&"gestrandete": {"name": "Gestrandete", "modell": "mensch_pluenderer", "leben": 70.0, "sicht": 17.0, "mut": 0.45, "beute": "gestrandete", "waffen": {&"faust": 4, &"golfschlaeger": 3, &"messer": 3, &"skistock": 3, &"brechstange": 1, &"hockeyschlaeger": 2, &"bratpfanne": 2}},
	&"arbeiter": {"name": "Frachtarbeiter", "modell": "mensch_arbeiter", "leben": 105.0, "sicht": 17.0, "mut": 0.7, "beute": "arbeiter", "waffen": {&"brechstange": 5, &"feueraxt": 3, &"schrotflinte": 1}},
	&"security": {"name": "Security", "modell": "mensch_security", "leben": 115.0, "sicht": 24.0, "mut": 1.0, "beute": "security", "waffen": {&"pistole": 6, &"taser": 2, &"mp": 2, &"sturmgewehr": 1}},
}
## Besondere Leute innerhalb der Gruppen. Werte sind Faktoren
const RAENGE := {
	&"laeufer": {"name": "Läufer", "leben": 0.7, "tempo": 1.32, "groesse": 0.96, "schaden": 0.9, "waffen": [&"messer", &"machete", &"baseballschlaeger"], "beute": [&"tee"], "farben": {"jacke": Color(0.23, 0.25, 0.27), "hose": Color(0.05, 0.05, 0.06)}},
	&"brecher": {"name": "Brecher", "leben": 1.9, "tempo": 0.84, "groesse": 1.13, "schaden": 1.25, "tuer": 3.2, "waffen": [&"vorschlaghammer"], "beute": [&"suppe", &"metall"], "farben": {"jacke": Color(0.13, 0.035, 0.025), "weste": Color(0.05, 0.05, 0.05), "tuch": Color(0.05, 0.05, 0.05)}},
	&"brandstifter": {"name": "Brandstifter", "leben": 0.9, "tempo": 1.0, "groesse": 1.0, "schaden": 1.0, "waffen": [&"rohrzange", &"beil"], "beute": [&"molotow", &"feuerzeug"], "farben": {"tuch": Color(0.55, 0.16, 0.02), "jacke": Color(0.07, 0.06, 0.05)}},
	&"schild": {"name": "Gepanzerter", "leben": 1.45, "tempo": 0.92, "groesse": 1.05, "schaden": 1.0, "panzer": 0.55, "waffen": [&"schrotflinte", &"mp"], "beute": [&"weste"], "farben": {"weste": Color(0.10, 0.105, 0.09), "jacke": Color(0.02, 0.02, 0.022)}},
	&"anfuehrer": {"name": "Kommandant Falk", "leben": 2.5, "tempo": 1.0, "groesse": 1.06, "schaden": 1.15, "panzer": 0.7, "waffen": [&"mp"], "beute": [&"weste", &"schalldaempfer", &"munition"], "farben": {"jacke": Color(0.16, 0.02, 0.02), "weste": Color(0.02, 0.02, 0.02), "muetze": Color(0.12, 0.015, 0.015)}},
}
const GEHT := 1.25
const LAEUFT := 4.5

var gruppe: StringName = &"gestrandete"
var rang: StringName = &""
var _r := {}                    # Werte des Rangs, leer = einfaches Mitglied
var _wurf_in := 3.0
var waffe: StringName = &"faust"
var variante := 0
var leben := 70.0
var zustand := Z.WACHT
var mehr: Array = []            # traegt er immer bei sich, z. B. die Zugangskarte
var posten: Array = []          # Orte, zwischen denen er streift
var argwohn := 0.0              # 0..1, ab 1 greift er an
var geduckt := false
var revier := true              # gehoert hierher; Ueberfaelle verschwinden irgendwann wieder
var _nav: NavigationAgent3D
var _g: Gestalt
var _form: CollisionShape3D
var _denk := 0.0
var _ziel: Node3D
var _letzter := Vector3.ZERO    # wo zuletzt gesehen oder gehoert
var _warte := 0.0
var _blind := 0.0               # Sekunden ohne Sicht auf das Ziel
var _hieb := -1.0
var _pause := 0.0
var _salve := 0
var _lahm := 0.0
var _seite := 1.0
var _schritt := 0.0
var _sicht_da := false
var _start := Vector3.ZERO
var _heim: Array = []          # Posten, solange er unterwegs ist
var _heim_ab := 0.0
var _netzlage: Array = []
var _klemmt := 0.0
var _unterwegs := false

static func wuerfle_waffe(g: StringName, z: RandomNumberGenerator, tag: int) -> StringName:
	var w: Dictionary = GRUPPEN[g].waffen; var s := 0
	for n: int in w.values(): s += n
	var r := z.randi_range(1, s)
	for a: StringName in w:
		r -= w[a]
		if r <= 0: return a if tag > 1 or not a in [&"schrotflinte", &"sturmgewehr", &"mp"] else w.keys()[0]
	return &"faust"

func einrichten(g: StringName, extra: Dictionary) -> void:
	gruppe = g; variante = extra.get("variante", 0); waffe = extra.get("waffe", &"faust"); leben = GRUPPEN[g].leben; posten = extra.get("posten", []); mehr = extra.get("mehr", []).duplicate(); revier = not posten.is_empty()
	rang = extra.get("rang", &""); _r = RAENGE.get(rang, {})
	if _r:
		leben *= _r.leben; if not waffe in _r.waffen: waffe = _r.waffen[variante % _r.waffen.size()]
	if Waffen.ist_schuss(waffe) and Netz.runde and Netz.runde.get_node("Welt").regel("faust", false): waffe = [&"brechstange", &"baseballschlaeger", &"messer", &"rohrzange"][variante % 4]
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	collision_layer = 16; collision_mask = 1 | 4 | 16 | 32; floor_snap_length = 0.4
	_form = CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = 0.32; k.height = 1.8; _form.shape = k; _form.position.y = 0.9; add_child(_form)
	_g = Gestalt.new(); _g.modell = GRUPPEN[g].modell; _g.variante = variante; if _r: _g.eigen = _r.farben; _g.scale = Vector3.ONE * _r.groesse
	add_child(_g)
	floor_snap_length = 0.45; floor_max_angle = deg_to_rad(48); _nav = NavigationAgent3D.new(); _nav.path_desired_distance = 0.5; _nav.target_desired_distance = 0.6; _nav.radius = 0.4; add_child(_nav)
func _ready() -> void:
	add_to_group("gegner"); add_to_group("merkbar"); _g.waffe(waffe); _start = global_position; _seite = 1.0 if variante % 2 else -1.0; _denk = randf() * 0.2
	if revier: zustand = Z.STREIFT if posten.size() > 1 else Z.WACHT

func ahnungslos() -> bool: return zustand in [Z.WACHT, Z.STREIFT, Z.BETAEUBT]
func bezeichnung() -> String: return _r.name if _r else {&"gestrandete": "Gestrandeter", &"arbeiter": "Frachtarbeiter", &"security": "Security"}[gruppe]
## Karin hat Waffenruhe befohlen
func friedlich() -> bool: return revier and Netz.runde.friede(gruppe)
func beruhigen() -> void:
	if revier and zustand in [Z.SUCHT, Z.KAEMPFT]: zustand = Z.STREIFT; _ziel = null; argwohn = 0; _unterwegs = false; _hieb = -1
## Lebt hier und ist kein Eindringling (gilt auch bei den Gaesten)
func heimisch() -> bool: return revier
func ist_schuetze() -> bool: return Waffen.ist_schuss(waffe)
func geduckt_() -> bool: return geduckt

# ---------- Wahrnehmen ----------
func _hell(f: Node3D) -> float:
	var w: Node = Netz.runde.get_node("Welt")
	if f.lampe_an if f is Mitspieler else f.lampe.visible: return 1.4
	var h := clampf(w.helligkeit() + (0.45 if w.strom else 0.0), 0.22, 1.0)
	if w.feuer_nah(f.global_position): h = maxf(h, 0.9)
	return h
func _sieht(f: Node3D) -> float:
	var auge := global_position + Vector3(0, 1.65, 0); var hocke: bool = f.geduckt() if f is Spieler else f.ducken; var ziel := f.global_position + Vector3(0, 0.8 if hocke else 1.4, 0)
	var d := auge.distance_to(ziel); var weite: float = GRUPPEN[gruppe].sicht * lerpf(0.45, 1.0, _hell(f)) * (0.62 if hocke else 1.0) * (1.6 if zustand == Z.KAEMPFT else 1.0)
	if d > weite: return 0.0
	var w := (-global_basis.z).angle_to(Vector3(ziel.x - auge.x, 0, ziel.z - auge.z))
	if w > deg_to_rad(62) and d > (1.6 if hocke else 2.6) and zustand != Z.KAEMPFT: return 0.0
	var fr := PhysicsRayQueryParameters3D.create(auge, ziel, 33)
	if get_world_3d().direct_space_state.intersect_ray(fr): return 0.0
	return clampf(1.25 - d / weite, 0.15, 1.0)
func hoert(ort: Vector3, weite: float) -> void:
	var d := global_position.distance_to(ort)
	if aufgegeben or zustand == Z.DUELL or d > weite or friedlich() or zustand in [Z.KAEMPFT, Z.BETAEUBT, Z.FLIEHT]: return
	if d > weite * 0.55 and get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1.6, 0), ort + Vector3(0, 1, 0), 33)): return
	argwohn = maxf(argwohn, 0.5); suche(ort, weite > 25)
## Zieht fuer ein paar Stunden woanders hin (Ereignis "auszug")
func frei_fuer_zug() -> bool:
	return not aufgegeben and not ruht and revier and rang != &"anfuehrer" and _heim.is_empty() and zustand in [Z.WACHT, Z.STREIFT] and not is_queued_for_deletion()

func zum_lager(ort: Vector3, bis: float) -> void:
	ausflug(ort, bis)
	posten = [ort]
	_nav.target_position = ort
	_unterwegs = true

func zurueck() -> void:
	if _heim.is_empty(): return
	posten = _heim
	_heim = []
	_unterwegs = false
	_warte = 0

func ausflug(ziel: Vector3, bis: float) -> void:
	if _heim.is_empty(): _heim = posten
	posten = [ziel, ziel + Vector3(3, 0, 2), ziel - Vector3(3, 0, 1)]; _heim_ab = bis; zustand = Z.STREIFT; _warte = 0; _unterwegs = false
func suche(ort: Vector3, schnell := false) -> void:
	if aufgegeben: return
	if zustand != Z.SUCHT and ahnungslos(): Netz.zeige("ruf", [str(name), 3])
	zustand = Z.SUCHT; _letzter = ort; _warte = randf_range(5, 9); _unterwegs = schnell; _nav.target_position = ort

func _wahrnehmen(dt: float) -> void:
	_sicht_da = false; var beste := 0.0
	if aufgegeben or friedlich(): argwohn = 0; return
	if ruht and ahnungslos():
		for f in Netz.alle_figuren():
			if f.global_position.distance_to(global_position) < 2 or f.laut > global_position.distance_to(f.global_position): ruht = false
		if ruht: return
	for f in Netz.alle_figuren():
		if not f.lebt or f.liegt: continue
		var s := _sieht(f)
		if s > beste:
			beste = s
			_ziel = f
		if f.laut > 0 and zustand != Z.KAEMPFT and f.global_position.distance_to(global_position) < f.laut: hoert(f.global_position, f.laut)
	if beste > 0:
		_sicht_da = true; _letzter = _ziel.global_position; _blind = 0; argwohn = minf(argwohn + dt * beste * (3.2 if zustand == Z.SUCHT else 1.9), 1)
		if argwohn >= 1 and zustand not in [Z.KAEMPFT, Z.FLIEHT, Z.BETAEUBT]: _alarm()
		elif argwohn > 0.45 and ahnungslos(): suche(_letzter)
	else: _blind += dt; if ahnungslos(): argwohn = maxf(argwohn - dt * 0.12, 0)
## Die Security warnt erst: Wer sofort umkehrt, kommt davon. Wer bleibt oder angreift, nicht
const WARNZEIT := 4.0
var _warnung := 0.0
var _gewarnt := false
func _warne(zeit: float) -> void: _gewarnt = true; _warnung = zeit; zustand = Z.KAEMPFT; _pause = randf_range(0.3, 0.9)
func _alarm() -> void:
	if aufgegeben or friedlich(): return
	var warnen: bool = gruppe == &"security" and revier and not verrat and not _gewarnt and leben >= GRUPPEN[gruppe].leben * _r.get("leben", 1.0) - 0.1 and _ziel != null and is_instance_valid(_ziel) and global_position.distance_to(_ziel.global_position) > 3.5
	zustand = Z.KAEMPFT; _pause = randf_range(0.3, 0.7); Netz.zeige("ruf", [str(name), 1 + variante % 2])
	if warnen:
		_warne(WARNZEIT); Netz.melde("Security: „Halt! Hier ist Schluss. Umdrehen, sofort!“")
		for g: Gegner in get_tree().get_nodes_in_group("gegner"): if g != self and g.gruppe == gruppe and g.revier and not g._gewarnt and g.ahnungslos() and g.global_position.distance_to(global_position) < 16: g._ziel = _ziel; g._letzter = _letzter; g._blind = 0; g.argwohn = 1; g._warne(WARNZEIT + randf_range(0.2, 0.8))
		return
	for g: Gegner in get_tree().get_nodes_in_group("gegner"): if g != self and g.gruppe == gruppe and g.global_position.distance_to(global_position) < 16 and g.zustand not in [Z.KAEMPFT, Z.BETAEUBT, Z.FLIEHT]: g.argwohn = 0.9; g.suche(_letzter, true)

# ---------- Handeln ----------
func _physics_process(dt: float) -> void:
	if not Netz.host(): _folge(dt); return
	if not Netz.runde.laeuft or not Netz.runde.netz_fertig or Netz.runde.vorbei: return
	plan_in -= dt
	rast -= dt
	ausweichzeit -= dt
	if plan_in <= 0:
		plan_in = randf_range(1.7, 2.4)
		dienst(Netz.runde.get_node("Welt").stunde)
		if zustand == Z.KAEMPFT and ist_schuetze() and is_instance_valid(_ziel) and _warnung <= 0 and _sicht_da and _ziel.global_position.distance_to(global_position) > 6:
			deckung(_ziel.global_position - global_position)
	_denk -= dt
	if _denk <= 0: _denk = 0.15; _wahrnehmen(0.15); if _heim and Netz.runde.get_node("Welt").stunde > _heim_ab: zurueck()
	var tempo := 0.0; var schau := Vector3.ZERO; _pause -= dt; geduckt = false
	if aufgegeben:
		geduckt = true
	elif zustand in [Z.WACHT, Z.STREIFT] and (ruht or rast > 0 or is_instance_valid(dienstziel)):
		if rast > 0: geduckt = true
		elif not ruht:
			_nav.target_position = dienstziel.global_position
			if global_position.distance_to(dienstziel.global_position) < 1.8: versorge(Netz.runde.get_node("Welt").stunde)
			else: tempo = GEHT
	else:
		match zustand:
			Z.WACHT:
				if _warte > 0: _warte -= dt
				else: _warte = randf_range(4, 9); rotation.y += randf_range(-0.9, 0.9)
			Z.STREIFT:
				if _warte > 0: _warte -= dt
				elif _nav.is_navigation_finished() or not _unterwegs:
					if _unterwegs: _warte = randf_range(3, 10); _unterwegs = false
					else: _nav.target_position = posten[randi() % posten.size()] + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)); _unterwegs = true
				else: tempo = GEHT
			Z.SUCHT:
				if _nav.is_navigation_finished() or global_position.distance_to(_letzter) < 1.2:
					_warte -= dt; schau = -global_basis.z.rotated(Vector3.UP, sin(_warte * 1.3) * 0.05); _unterwegs = false
					if _warte <= 0:
						if revier: zustand = Z.STREIFT; argwohn = 0.2; _unterwegs = false; _gewarnt = false
						else: _weiter()
				else: tempo = LAEUFT * 0.8 if _unterwegs else GEHT * 1.5
			Z.DUELL:
				var aktion := _duell(dt)
				tempo = aktion[0]
				schau = aktion[1]
			Z.KAEMPFT: var a := _kampf(dt); tempo = a[0]; schau = a[1]
			Z.FLIEHT:
				tempo = LAEUFT * 1.05
				if _nav.is_navigation_finished() or _warte < 0: zustand = Z.WACHT; leben = maxf(leben, 30); argwohn = 0; _warte = 8; if not revier: Netz.entferne(self); return
				_warte -= dt
			Z.BETAEUBT:
				_lahm -= dt
				if _lahm <= 0: zustand = Z.SUCHT; argwohn = 0.8; suche(_letzter, true)
	tempo *= _r.get("tempo", 1.0); _hindernis(dt)
	var ziel := Vector3.ZERO
	if tempo > 0 and not _nav.is_navigation_finished():
		var n := _nav.get_next_path_position() - global_position; n.y = 0
		ziel = n.normalized() * tempo
		if schau == Vector3.ZERO: schau = n
		var tuer := _tuer_im_weg(n.normalized())
		if tuer and _an_der_tuer(tuer, dt): ziel = Vector3.ZERO; _klemmt = 0
		# Festgelaufen? Kurz ausweichen
		_klemmt = _klemmt + dt if get_real_velocity().length() < tempo * 0.2 else 0.0
		if _klemmt > 1.2: ziel = ziel.rotated(Vector3.UP, PI / 2 * _seite); if _klemmt > 1.9: _klemmt = 0; _seite = -_seite
	velocity.x = lerpf(velocity.x, ziel.x, 1 - exp(-9 * dt)); velocity.z = lerpf(velocity.z, ziel.z, 1 - exp(-9 * dt)); velocity.y = 0.0 if is_on_floor() else velocity.y - 11 * dt
	if schau.length_squared() > 0.0001: rotation.y = lerp_angle(rotation.y, atan2(-schau.x, -schau.z), 1 - exp(-(9 if zustand == Z.KAEMPFT else 5) * dt))
	move_and_slide(); _zeigen(dt)

func _tuer_im_weg(r: Vector3) -> Tuer:
	var t := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1.1, 0), global_position + Vector3(0, 1.1, 0) + r * 0.95, 32))
	return t.collider as Tuer if t else null
## Eine gebaute Wand versperrt den Weg: einreissen
var _an_wand := 0.0
func _hindernis(dt: float) -> void:
	if zustand not in [Z.KAEMPFT, Z.SUCHT] or not (_klemmt > 0.4 or _nav.is_navigation_finished() or not _nav.is_target_reachable()): _an_wand = 0; return
	_an_wand += dt; if _an_wand < 1.3: return
	_an_wand = 0; var vor := -global_basis.z
	if zustand == Z.KAEMPFT and _ziel and is_instance_valid(_ziel): vor = _ziel.global_position - global_position; vor.y = 0; vor = vor.normalized()
	if ist_schuetze() and _sicht_da: return
	var t := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 0.6, 0), global_position + Vector3(0, 0.6, 0) + vor * 1.5, 1))
	if t and t.collider is Bauwerk and t.collider.leben > 0: t.collider.schlag(randf_range(12, 20) * _r.get("tuer", 1.0), self); Netz.zeige("gegnerhieb", [str(name), 0.8])
## Tuer aufmachen, Tor hochstemmen oder Bretter einschlagen. true = noch beschaeftigt
var _an_tuer := 0.0
func _an_der_tuer(t: Tuer, dt: float) -> bool:
	if t.offen: return false
	_an_tuer += dt
	if t.riegel > 0 or t.sperre:
		if _an_tuer > 1.1: _an_tuer = 0; t.schlag(randf_range(6, 11) * _r.get("tuer", 1.0), self); Netz.zeige("gegnerhieb", [str(name), 0.8])
	elif _an_tuer > (2.8 if t.tor else 0.5): _an_tuer = 0; t.host_stelle(1, true, self)
	return true

## Naechster Schritt eines Ueberfalls: weiter suchen oder abziehen
func _weiter() -> void:
	# Ohne Sichtkontakt nur die letzte Spur absuchen.
	if randf() < 0.3 or _start.distance_to(global_position) > 85:
		zustand = Z.FLIEHT
		_warte = 25
		_nav.target_position = _start
	else:
		var richtung := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		suche(_letzter + richtung * randf_range(3, 8))

# Nur der Host simuliert den Kampf. Das Spielerziel bleibt davon getrennt.
var rivale: Gegner
var _ausholen := -1.0
var _weg_in := 0.0

func freie_sicht(g: Gegner) -> bool:
	var hoehe := Vector3.UP * 1.15
	var strahl := PhysicsRayQueryParameters3D.create(global_position + hoehe, g.global_position + hoehe, 33)
	return get_world_3d().direct_space_state.intersect_ray(strahl).is_empty()

func herausfordern(g: Gegner) -> void:
	rivale = g
	zustand = Z.DUELL
	_pause = 0.65
	_weg_in = 0
	_ausholen = -1
	_unterwegs = false
	_hieb = -1

func ablassen() -> void:
	rivale = null
	_ausholen = -1
	if zustand == Z.DUELL:
		zustand = Z.STREIFT
		_unterwegs = false
		_warte = 0

func _duell(dt: float) -> Array:
	if not is_instance_valid(rivale) or rivale.is_queued_for_deletion() or rivale.zustand != Z.DUELL or (friedlich() and rivale.friedlich()) or rivale.aufgegeben:
		ablassen()
		return [0.0, Vector3.ZERO]
	var zu := rivale.global_position - global_position
	var d := zu.length()
	zu.y = 0
	var w: Dictionary = Waffen.ARTEN[waffe]
	var schuss := ist_schuetze()
	var reichweite := minf(w.weite, 9.0) if schuss else float(w.weite)
	var nah := d <= reichweite and freie_sicht(rivale)
	if _ausholen >= 0:
		_ausholen -= dt
		if _ausholen < 0 and nah: _rivalentreffer(w, false)
		return [0.0, zu]
	if not nah:
		_weg_in -= dt
		if _weg_in <= 0:
			_weg_in = 0.25
			_nav.target_position = rivale.global_position
		return [LAEUFT * 0.8, zu]
	if _pause <= 0 and (-global_basis.z).dot(zu.normalized()) > 0.75:
		_pause = maxf(0.65, w.dauer) + 0.25
		if schuss:
			_rivalentreffer(w, true)
		else:
			_ausholen = w.dauer * 0.48
			Netz.zeige("gegnerhieb", [str(name), w.dauer])
	return [0.0, zu]

func _rivalentreffer(w: Dictionary, schuss: bool) -> void:
	var punkt := rivale.global_position + Vector3.UP * 1.15
	if schuss:
		Netz.zeige("schuss", [str(name), waffe, [[punkt, Vector3.ZERO, true]]])
	else:
		Netz.zeige("treffer", [punkt, "koerper"])
	Netz.runde.laerm(global_position, w.laerm * 0.55, self)
	var schaden := clampf(w.schaden * 0.65 * w.get("kugeln", 1), 6, 32)
	rivale.leben -= schaden * rivale._r.get("panzer", 0.72 if rivale.gruppe == &"security" else 1.0)
	if rivale.leben <= 0:
		rivale._stirbt(-1)
	else:
		Netz.zeige("ruf", [str(rivale.name), 0])

func _kampf(dt: float) -> Array:
	if _ziel == null or not is_instance_valid(_ziel) or not _ziel.lebt or _ziel.liegt: zustand = Z.SUCHT; argwohn = 0.6; suche(_letzter); return [0.0, Vector3.ZERO]
	if _blind > 6: argwohn = 0.7; suche(_letzter, true); return [0.0, Vector3.ZERO]
	var zu := (_ziel.global_position if _sicht_da else _letzter) - global_position; var d := zu.length(); zu.y = 0; var w: Dictionary = Waffen.ARTEN[waffe]
	if _warnung > 0:
		_warnung -= dt
		if _blind > 0.7: _warnung = 0; _gewarnt = false; argwohn = 0.3; zustand = Z.STREIFT; _unterwegs = false; _warte = 3.0   # umgekehrt: laufen lassen
		return [0.0, zu]
	_wurf_in -= dt
	if rang == &"brandstifter" and _wurf_in <= 0 and _sicht_da and d > 4.5 and d < 14:
		_wurf_in = randf_range(7, 11); _pause = 1.0; Netz.zeige("gegnerhieb", [str(name), 0.8]); _wirf(_ziel.global_position)
		return [0.0, zu]
	if _hieb >= 0:
		_hieb -= dt
		if _hieb < 0 and d < w.weite + 0.35 and _sicht_da and (-global_basis.z).angle_to(zu) < 0.9:
			_schade(_ziel, w.schaden * 0.55 * randf_range(0.8, 1.2)); Netz.zeige("treffer", [_ziel.global_position + Vector3(0, 1.2, 0), "koerper"])
		return [0.4 if _hieb > 0.2 else 0.0, zu]
	if ist_schuetze():
		geduckt = _sicht_da and fmod(Time.get_ticks_msec() / 1000.0 + variante, 7.0) < 3.0 and d > 7
		if _sicht_da and _pause <= 0:
			_pause = w.dauer * randf_range(1.6, 2.6) if _salve > 0 else randf_range(1.0, 2.1); _salve = _salve - 1 if _salve > 0 else (randi_range(1, 3) if not w.get("auto", false) else randi_range(3, 6))
			if d < w.weite:
				if schussbahn_frei(_ziel.global_position):
					_feuere(w, d)
				else:
					_pause = 0.36
					_salve = 0
					zielpunkt = global_position + zu.normalized().cross(Vector3.UP) * _seite * 1.8
					ausweichzeit = 0.7
		if ausweichzeit > 0:
			_nav.target_position = zielpunkt
			return [LAEUFT if global_position.distance_to(zielpunkt) > 0.6 else 0.0, zu]
		if waffe == &"taser" and d > 5.5 or d > 15 or not _sicht_da: _nav.target_position = _letzter; return [LAEUFT if d > 9 else GEHT * 1.6, zu if _sicht_da else Vector3.ZERO]
		if d < 4.5 and waffe != &"taser": _nav.target_position = global_position - zu.normalized() * 3; return [GEHT * 1.7, zu]
		_nav.target_position = global_position + zu.normalized().cross(Vector3.UP) * _seite * 2.5
		if randf() < dt * 0.4: _seite = -_seite
		return [0.0 if geduckt or _salve > 0 else GEHT, zu]
	if d < w.weite * 0.92 and _sicht_da:
		if _pause <= 0: _hieb = w.dauer * 0.62; _pause = w.dauer + randf_range(0.5, 1.1); Netz.zeige("gegnerhieb", [str(name), w.dauer * 1.25])
		return [0.0, zu]
	_nav.target_position = _ziel.global_position if _sicht_da else _letzter
	return [LAEUFT, zu if d < 3 else Vector3.ZERO]
func _wirf(ort: Vector3) -> void:
	var von := global_position + Vector3(0, 1.75, 0) - global_basis.z * 0.75; var weg := ort - von; var zeit := clampf(Vector2(weg.x, weg.z).length() / 10.5, 0.35, 1.5)
	Netz.erzeuge("wurf", &"molotow", von, 0.0, {"v": Vector3(weg.x / zeit, weg.y / zeit + 4.9 * zeit, weg.z / zeit)})
func _schade(f: Node3D, s: float, lahm := 0.0) -> void: s *= _r.get("schaden", 1.0); Netz.an(f.id if f is Mitspieler else 1, "schaden", [s, global_position, lahm])
## An den ersten Tagen zielen alle schlechter, danach mit jedem Tag etwas besser
func _ruhe_hand() -> float: return clampf(0.5 + 0.12 * Netz.runde.get_node("Welt").tag(), 0.6, 1.0)
func _feuere(w: Dictionary, d: float) -> void:
	var von := global_position + Vector3(0, 1.5, 0); var auf := _ziel.global_position + Vector3(0, 0.7 if (_ziel.geduckt() if _ziel is Spieler else _ziel.ducken) else 1.2, 0); var v: Vector3 = _ziel.velocity if _ziel is Spieler else _ziel.tempo
	var chance := clampf(1.0 - d / 32.0, 0.1, 0.85) * (0.6 if v.length() > 4.2 else 1.0) * _ruhe_hand() * lerpf(0.6, 1.0, _hell(_ziel)) * (0.8 if auf.y - _ziel.global_position.y < 1 else 1.0)
	var enden := []; var summe := 0.0
	for i in w.get("kugeln", 1):
		var tr := randf() < chance; var p := auf + (Vector3(randf_range(-0.12, 0.12), randf_range(-0.2, 0.2), 0) if tr else Vector3(randf_range(-1, 1), randf_range(-0.5, 0.9), randf_range(-1, 1)).normalized() * randf_range(0.5, 1.3)); var r := (p - von).normalized()
		var f := PhysicsRayQueryParameters3D.create(von, p if tr else von + r * 40, 33); var t := get_world_3d().direct_space_state.intersect_ray(f)
		if t: enden.append([t.position, t.normal, false])
		else: enden.append([f.to, Vector3.ZERO, tr]); if tr: summe += w.schaden * 0.30
	if summe > 0: _schade(_ziel, summe if waffe != &"taser" else 5.0, w.get("betaeubt", 0.0) * 0.4)
	Netz.zeige("schuss", [str(name), waffe, enden]); Netz.runde.laerm(global_position, w.laerm * 0.5)

func host_treffer(id: int, schaden: float, richtung: Vector3, kopf: bool, lahm: float, nah: bool) -> void:
	if is_queued_for_deletion(): return
	if ahnungslos() and nah: schaden *= 1.6
	if not kopf: schaden *= _r.get("panzer", 0.72 if gruppe == &"security" else 1.0)
	if rang in [&"brecher", &"anfuehrer"] and lahm < 6: lahm *= 0.4   # so leicht bringt die nichts aus dem Tritt
	if id > 0 and gruppe == Tausch.FREMD and revier: Netz.runde.bruch()
	if id > 0 and revier and not verrat: Netz.runde.get_node("Abkommen").bruch(gruppe)
	elif id > 0 and revier and friedlich(): Netz.runde.get_node("Abkommen").bruch(gruppe)
	if id > 0: verrat = true
	ruht = false
	aufgegeben = false
	_gewarnt = true; _warnung = 0; for g: Gegner in get_tree().get_nodes_in_group("gegner"): if g.gruppe == gruppe: g._warnung = 0
	leben -= schaden; velocity += Vector3(richtung.x, 0, richtung.z).normalized() * (2.6 if nah else 1.0); _g.treffer(); _hieb = -1 if lahm > 0.3 else _hieb; _pause = maxf(_pause, lahm)
	if leben <= 0: _stirbt(id, richtung, schaden); return
	Netz.zeige("impuls", [str(name), richtung, kopf])
	Netz.zeige("ruf", [str(name), 0]); argwohn = 1; _letzter = global_position - richtung * 4
	for f in Netz.alle_figuren(): if (f.id if f is Mitspieler else 1) == id: _ziel = f; _letzter = f.global_position
	if lahm > 1: zustand = Z.BETAEUBT; _lahm = lahm; _g.schlaeft = lahm > 3; return
	if id > 0 and revier and rang == &"" and leben < 13 and (leben <= 6 or randf() < 0.45):
		aufgegeben = true
		zustand = Z.WACHT
		argwohn = 0
		Netz.melde("%s: „Ich gebe auf! Habt ihr einen Verband?“" % GRUPPEN[gruppe].name)
		return
	if rang != &"anfuehrer" and leben < GRUPPEN[gruppe].leben * 0.35 and randf() > GRUPPEN[gruppe].mut: zustand = Z.FLIEHT; _warte = 14; _nav.target_position = _start; return
	if id == 0: suche(global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))
	elif zustand != Z.BETAEUBT: _alarm(); _blind = 0
## In einer Brandpfuetze: nichts wie weg
func brennt(feuer: Vector3) -> void:
	if zustand in [Z.BETAEUBT, Z.FLIEHT]: return
	var r := global_position - feuer; r.y = 0; suche(global_position + (r if r.length() > 0.2 else Vector3.RIGHT).normalized() * 6, true)
func fallrichtung(stoss: Vector3) -> float:
	var richtung := Vector3(stoss.x, 0, stoss.z)
	if richtung.length_squared() < 0.01: richtung = global_basis.z
	var raum := get_world_3d().direct_space_state
	var start := global_position + Vector3.UP * 0.43
	for winkel in [0.0, PI/3, -PI/3, PI]:
		var weg := richtung.normalized().rotated(Vector3.UP, winkel)
		var ende := start + weg * 1.55
		if raum.intersect_ray(PhysicsRayQueryParameters3D.create(start, ende, 33)): continue
		if raum.intersect_ray(PhysicsRayQueryParameters3D.create(ende, ende - Vector3.UP, 33)): return atan2(weg.x, weg.z)
	return rotation.y

func _stirbt(id: int, stoss := Vector3.ZERO, schaden := 30.0) -> void:
	var z: RandomNumberGenerator = Netz.runde.zufall; var i := Beute.wuerfle(GRUPPEN[gruppe].beute, z); var faust_: bool = Netz.runde.get_node("Welt").regel("faust", false); if faust_: i = i.filter(func(a: StringName) -> bool: return not Beute.daten(a).has("patronen"))
	if waffe != &"faust": i.append(waffe)
	for a: StringName in mehr + _r.get("beute", []): i.append(a)
	if id >= 0:
		Netz.runde.auftraege.ereignis("besiege", gruppe, id)
		if rang != &"": Netz.runde.auftraege.ereignis("besiege", rang, id)
		if rang == &"anfuehrer": Netz.an_alle("erfolg", [&"falk"])
	Netz.zeige("ruf", [str(name), 9])
	if id > 0: Netz.an(id, "besiegt", [GRUPPEN[gruppe].name])
	Netz.entferne(self)
	Netz.erzeuge("leiche", gruppe, global_position, fallrichtung(stoss), {"stoss": clampf(schaden / 45, 0.45, 2.4), "variante": variante, "inhalt": i, "rang": rang})
	for g: Gegner in get_tree().get_nodes_in_group("gegner"): if g != self: g.hoert(global_position, 9)

# ---------- Zeigen und Netz ----------
func zeichen() -> int: return (512 if aufgegeben else 0) | (256 if _g.verletzt else 0) | (1 if geduckt else 0) | (2 if zustand in [Z.KAEMPFT, Z.DUELL] and ist_schuetze() else 0) | (4 if _g.schlaeft else 0) | (8 if ahnungslos() else 0) | (roundi(argwohn * 15) << 4)
func lage(e: Array) -> void:
	if _netzlage.is_empty(): global_position = e[1]
	_netzlage = e; var f: int = e[3]; aufgegeben = (f & 512) != 0; geduckt = f & 1; _g.schlaeft = f & 4; zustand = Z.WACHT if f & 8 else Z.KAEMPFT; argwohn = ((f >> 4) & 15) / 15.0; _g.verletzt = (f & 256) != 0; velocity = e[4]
func _folge(dt: float) -> void:
	if _netzlage.is_empty(): return
	global_position = global_position.lerp(_netzlage[1], 1 - exp(-9 * dt)); rotation.y = lerp_angle(rotation.y, _netzlage[2], 1 - exp(-9 * dt)); _zeigen(dt)
func _zeigen(dt: float) -> void:
	collision_layer = 24 if aufgegeben else 16
	if Netz.host(): _g.verletzt = leben < GRUPPEN[gruppe].leben * _r.get("leben", 1.0) * 0.4
	if Netz.host() and zustand != Z.BETAEUBT: _g.schlaeft = ruht and ahnungslos() and not aufgegeben
	_g.tempo = Vector3(velocity.x, 0, velocity.z); _g.ducken = move_toward(_g.ducken, 1.0 if geduckt else 0.0, dt * 4); _g.zielen = zustand in [Z.KAEMPFT, Z.DUELL]
	if _ziel and is_instance_valid(_ziel) and zustand == Z.KAEMPFT: _g.neigung = lerpf(_g.neigung, clampf((_ziel.global_position.y - global_position.y) / maxf(global_position.distance_to(_ziel.global_position), 1), -0.5, 0.5), 0.1)
	var h := 1.15 if geduckt else 1.8; (_form.shape as CapsuleShape3D).height = h; _form.position.y = h / 2
	var v := velocity.length(); _schritt += v * dt
	if v > 0.4 and _schritt > (1.4 if v < 2.5 else 1.9): _schritt = 0; Ton.ort(self, Ton.schritt(global_position), -5.0 if v < 2.5 else 0.0, 0.14)
func rueckstoss() -> void: _g.rueckstoss()
func muendung() -> Vector3: return _g.muendung()
func schlag(d: float) -> void: _g.schlag(d)
func treffer() -> void: _g.treffer()

func merken() -> Dictionary: return {"verrat": verrat, "aufgabe": aufgegeben, "mahlzeit": mahlzeit, "hilfe_ab": hilfe_ab, "leben": leben, "ort": global_position, "start": _start, "mehr": mehr.duplicate()}
func erinnern(d: Dictionary) -> void:
	verrat = d.get("verrat", false)
	aufgegeben = d.get("aufgabe", false)
	mahlzeit = d.get("mahlzeit", -1)
	hilfe_ab = d.get("hilfe_ab", 0.0)
	leben = d.leben; global_position = d.ort; _start = d.start; mehr = d.get("mehr", mehr).duplicate()

# Dienstplan und Erinnerungen liegen beim Host. Nur sichtbare Posen gehen übers Netz.
var verrat := false
var aufgegeben := false
var ruht := false
var mahlzeit := -1
var hilfe_ab := 0.0
var plan_in := 0.0
var ausweichzeit := 0.0
var zielpunkt := Vector3.ZERO
var dienstziel: Node3D
var rast := 0.0

func dienst(stunde: float) -> void:
	ruht = false
	dienstziel = null
	if _warte > 0 or not revier or zustand not in [Z.WACHT, Z.STREIFT] or _heim or argwohn > 0.2 or aufgegeben: return
	var schicht := posmod(hash(str(name)), 3)
	var u := fmod(stunde, 24)
	if rang == &"" and u < 6 and int(u / 2) == schicht:
		ruht = true
		return
	for g: Gegner in get_tree().get_nodes_in_group("gegner"):
		if g == self or g.gruppe != gruppe or g.aufgegeben or g.hilfe_ab > stunde or g.leben > GRUPPEN[gruppe].leben * 0.5: continue
		if global_position.distance_to(g.global_position) > 10 or not freie_sicht(g): continue
		dienstziel = g
		return
	if u < 11 + schicht or mahlzeit == int(stunde / 24): return
	for k: Kiste in get_tree().get_nodes_in_group("lager"):
		if k.lager != gruppe or k.offen or k.inhalt.size() < 2: continue
		if global_position.distance_to(k.global_position) > 28: continue
		for a in k.inhalt:
			if Beute.daten(a).get("wirkung", {}).get("satt", 0) >= 15:
				dienstziel = k
				return

func versorge(stunde: float) -> void:
	if dienstziel is Gegner:
		var g := dienstziel as Gegner
		if g.hilfe_ab > stunde or not freie_sicht(g): return
		g.leben = minf(GRUPPEN[gruppe].leben, g.leben + 16)
		g.hilfe_ab = stunde + 12
	elif dienstziel is Kiste:
		var k := dienstziel as Kiste
		if k.offen or k.inhalt.size() < 2: return
		for a in k.inhalt:
			if Beute.daten(a).get("wirkung", {}).get("satt", 0) < 15: continue
			k.inhalt.erase(a)
			k.geaendert.emit()
			Netz.stand(k)
			mahlzeit = int(stunde / 24)
			leben = minf(GRUPPEN[gruppe].leben * _r.get("leben", 1.0), leben + 8)
			break
	rast = 2.4
	dienstziel = null

func deckung(zu: Vector3) -> void:
	var quer := zu.normalized().cross(Vector3.UP)
	var auge := _ziel.global_position + Vector3.UP * 1.4
	for seite: float in [_seite, -_seite]:
		var punkt := global_position + quer * seite * 3.2
		var raum := get_world_3d().direct_space_state
		if raum.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP, punkt + Vector3.UP, 1)): continue
		if raum.intersect_ray(PhysicsRayQueryParameters3D.create(auge, punkt + Vector3.UP * 0.8, 1)):
			zielpunkt = punkt
			ausweichzeit = 1.9
			return
	for g: Gegner in get_tree().get_nodes_in_group("gegner"):
		if g != self and g.gruppe == gruppe and g.zustand == Z.KAEMPFT and g._ziel == _ziel:
			if g.global_position.distance_to(global_position) > 14: continue
			# Einer hält die Position, der andere nähert sich seitlich.
			if str(name) < str(g.name) or g.ausweichzeit > 0: return
			var abstand := 2.5 if gruppe == &"security" else 4.0
			zielpunkt = global_position + quer * _seite * abstand + zu.normalized() * (0.0 if gruppe == &"security" else 1.5)
			ausweichzeit = 1.6
			return

static func in_linie(von: Vector3, auf: Vector3, person: Vector3) -> bool:
	var strecke := auf - von
	var t := (person - von).dot(strecke) / maxf(strecke.length_squared(), 0.001)
	return t > 0 and t < 1 and person.distance_squared_to(von + strecke * t) < 0.36

func schussbahn_frei(auf: Vector3) -> bool:
	for g: Gegner in get_tree().get_nodes_in_group("gegner"):
		if g == self or g.gruppe != gruppe or g.leben <= 0 or g.geduckt: continue
		if in_linie(global_position, auf, g.global_position): return false
	return true


func hinweis(sp: Node) -> String:
	if not aufgegeben: return ""
	return "Verbinden und gehen lassen" if sp.inventar.hat(&"verband") else "Verschonen · kurze Waffenruhe"
func beginnt() -> void: pass
func dauer() -> float: return 1.2
func zweit(_sp: Node) -> String: return ""
func benutzen(sp: Node) -> void:
	if aufgegeben: Netz.bitte(self, "schonen", [sp.inventar.weg(&"verband")])
func host_schonen(id: int, verbinden: bool) -> void:
	var sp = Netz.ich if id == Netz.id() else Netz.figuren.get(id)
	if not aufgegeben or not is_instance_valid(sp) or sp.global_position.distance_to(global_position) > 3 or not sp.lebt or sp.liegt:
		if verbinden: Netz.an(id, "bekommen", [[&"verband"]])
		return
	aufgegeben = false
	verrat = false
	leben = 36 if verbinden else maxf(leben, 15)
	_ziel = null
	_unterwegs = false
	zustand = Z.STREIFT
	Netz.runde.get_node("Abkommen").helfen(gruppe, verbinden)
