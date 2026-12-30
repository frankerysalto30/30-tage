class_name Gestalt
extends Node3D
## Ein animierter Mensch. Alle Bewegungen werden berechnet: Beine per IK, Arme greifen die Waffe.
## Blickt wie alles in Godot nach -Z; das Modell selbst blickt nach +Z und steckt gedreht darin.

const FARBEN := {
	"arme": [{"jacke": Color(0.09, 0.10, 0.12)}],
	"mensch_spieler": [{"jacke": Color(0.16, 0.07, 0.05), "tuch": Color(0.16, 0.15, 0.13)}, {"jacke": Color(0.05, 0.10, 0.17), "tuch": Color(0.20, 0.17, 0.10)}, {"jacke": Color(0.09, 0.13, 0.08), "tuch": Color(0.07, 0.07, 0.08)}, {"jacke": Color(0.22, 0.15, 0.05), "tuch": Color(0.10, 0.12, 0.15)}],
	"mensch_security": [{"jacke": Color(0.035, 0.045, 0.07), "weste": Color(0.03, 0.032, 0.036), "hose": Color(0.035, 0.038, 0.045), "tuch": Color(0.03, 0.03, 0.035)}],
	"mensch_arbeiter": [{"jacke": Color(0.09, 0.10, 0.12), "weste": Color(0.62, 0.21, 0.03), "hose": Color(0.06, 0.08, 0.12), "tuch": Color(0.18, 0.15, 0.11)}, {"jacke": Color(0.12, 0.10, 0.08), "weste": Color(0.50, 0.46, 0.05), "hose": Color(0.07, 0.07, 0.07)}],
	"mensch_pluenderer": [{"jacke": Color(0.14, 0.13, 0.10), "tuch": Color(0.20, 0.06, 0.05)}, {"jacke": Color(0.07, 0.09, 0.11), "hose": Color(0.12, 0.11, 0.09)}, {"jacke": Color(0.17, 0.10, 0.07), "tuch": Color(0.08, 0.09, 0.07)}, {"jacke": Color(0.10, 0.11, 0.07), "muetze": Color(0.17, 0.07, 0.03)}, {"jacke": Color(0.20, 0.19, 0.18), "tuch": Color(0.06, 0.07, 0.09)}],
}
const HAUT := [Color(0.62, 0.42, 0.33), Color(0.50, 0.32, 0.23), Color(0.34, 0.20, 0.13), Color(0.66, 0.47, 0.38)]

var modell := "mensch_pluenderer"
var variante := 0
var eigen := {}                # Farben, die von der Gruppe abweichen
## Vorgaben von aussen
var tempo := Vector3.ZERO      # Geschwindigkeit in Weltkoordinaten
var neigung := 0.0             # Blick hoch/runter
var ducken := 0.0
var zielen := false
var tot := false
var liegt := false             # am Boden, kann gerettet werden
var schlaeft := false

var _sk: Skeleton3D
var _k := {}                   # Name -> Index
var _ruhe: Array[Transform3D] = []
var _g := {}                   # aktuelle globale Lage der Hauptknochen
var _phase := 0.0
var _schlag := -1.0
var _schlagdauer := 0.6
var verletzt := false
var _hinken := 0.0
var _seite := 0.0
var _schub := 0.0
var _zuck := 0.0
var _rueck := 0.0
var _fall := 0.0
var sturztempo := 0.0
var _seite_hieb := 0.18
var _wunde: MeshInstance3D
var _wundstelle := Vector3.ZERO

func impuls(richtung: Vector3, kopf: bool) -> void:
	_seite_hieb = clampf(global_basis.x.dot(richtung) * 0.75, -0.65, 0.65)
	_zuck = 1.0 if kopf else 0.83

func _spur() -> void:
	if not _wunde and (verletzt or tot):
		_wunde = MeshInstance3D.new()
		var stoff := StandardMaterial3D.new()
		stoff.albedo_color = Color("581e1b")
		stoff.roughness = 0.82
		var fleck := SphereMesh.new()
		fleck.radius = 0.063
		fleck.height = 0.15
		fleck.radial_segments = 10
		fleck.rings = 5
		fleck.material = stoff
		_wunde.mesh = fleck
		_wunde.visibility_range_end = 12
		_wunde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_sk.add_child(_wunde)
		_wundstelle = Vector3(0.09 if variante%2 else -0.09, 1.37, 0.143)
	if _wunde:
		_wunde.visible = verletzt or tot
		if _wunde.visible:
			var delta: Transform3D = _g["brust"] * _ruhe[_k["brust"]].affine_inverse()
			_wunde.transform = delta * Transform3D(Basis.IDENTITY.scaled(Vector3(0.93,1.22,0.41)), _wundstelle)

var _v := Vector3.ZERO
var _ziel := 0.0
var _waffe: Node3D
var _waffe_art: StringName = &""
var _wt := Transform3D()       # Lage der Waffe im Skelettraum
var _licht: SpotLight3D

func _ready() -> void:
	var m: Node3D = (load("res://modelle/%s.glb" % modell) as PackedScene).instantiate()
	m.rotation.y = PI; add_child(m)
	_sk = m.find_children("*", "Skeleton3D", true, false)[0]
	faerbe(_sk, modell, variante, eigen)
	if modell.begins_with("mensch_"): _details()
	for i in _sk.get_bone_count(): _k[_sk.get_bone_name(i)] = i; _ruhe.append(_sk.get_bone_global_rest(i))
	for s: String in ["L", "R"]: greifen(_sk, _k, _ruhe, s, 1.0)

static func faerbe(sk: Skeleton3D, modell_: String, variante_: int, eigen_ := {}) -> void:
	var f: Dictionary = FARBEN[modell_][variante_ % FARBEN[modell_].size()].duplicate(); f["haut"] = HAUT[variante_ % HAUT.size()]; f.merge(eigen_, true)
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_material(i) as StandardMaterial3D
			var n := a.resource_path.get_file().get_basename()
			if f.has(n):
				var b: StandardMaterial3D = a.duplicate()
				b.albedo_color = f[n]
				if n == "haut": b.roughness = 0.78
				if n in ["jacke","weste","hose","tuch"]:
					b.roughness = 0.91
					b.rim_enabled = true
					b.rim = 0.13
					b.rim_tint = 0.72
				mi.set_surface_override_material(i, b)

## Finger zur Faust schliessen (staerke 0..1)
static func greifen(sk: Skeleton3D, k: Dictionary, ruhe: Array[Transform3D], s: String, staerke: float, abzug := false) -> void:
	var a0 := (ruhe[k["finger21." + s]].origin - ruhe[k["finger51." + s]].origin).normalized(); var achse := a0 * (1.0 if s == "R" else -1.0)
	var vor := (ruhe[k["finger31." + s]].origin - ruhe[k["hand." + s]].origin).normalized(); var innen := vor.cross(a0).normalized() * (-1.0 if s == "R" else 1.0)
	for n in range(2, 6):
		var winkel := [58.0, 82.0, 48.0]
		if abzug and n == 2: winkel = [19.0, 53.0, 35.0]
		for j in range(1, 4):
			var b: int = k["finger%d%d.%s" % [n, j, s]]
			sk.set_bone_pose_rotation(b, sk.get_bone_rest(b).basis.get_rotation_quaternion() * Quaternion((ruhe[b].basis.orthonormalized().inverse() * achse).normalized(), deg_to_rad(winkel[j - 1]) * staerke))
	# Der Daumen legt sich quer vor die geschlossenen Finger
	var eltern := ruhe[k["hand." + s]].basis.orthonormalized()
	var wege: Array[Vector3] = [vor * 0.75 + innen * 0.62 + a0 * 0.25, vor * 0.55 + innen * 0.55 - a0 * 0.45, vor * 0.15 + innen * 0.25 - a0 * 0.95]
	for j in 3:
		var b: int = k["finger1%d.%s" % [j + 1, s]]; var r := ruhe[b].basis.orthonormalized()
		var lang := (ruhe[k["finger1%d.%s" % [j + 2, s]]].origin - ruhe[b].origin).normalized() if j < 2 else r.y
		var ziel := Basis(_bogen(lang, lang.slerp(wege[j].normalized(), staerke))) * r
		sk.set_bone_pose_rotation(b, (eltern.inverse() * ziel).get_rotation_quaternion()); eltern = ziel

func waffe(art: StringName) -> void:
	if art == _waffe_art: return
	_waffe_art = art
	if _waffe: _waffe.queue_free(); _waffe = null
	if art != &"" and Waffen.ARTEN.has(art) and Waffen.ARTEN[art].modell != "":
		_waffe = (load("res://modelle/%s.glb" % Waffen.ARTEN[art].modell) as PackedScene).instantiate(); _sk.add_child(_waffe)

func schlag(dauer: float) -> void: _schlag = 0.0; _schlagdauer = dauer
func rueckstoss() -> void: _rueck = 1.0
func treffer() -> void: _zuck = 1.0
func muendung() -> Vector3:
	var d: Dictionary = Waffen.ARTEN.get(_waffe_art, {})
	return _waffe.global_transform * (d.get("muendung", Vector3(0, 0.05, -0.2)) as Vector3) if _waffe else global_position + Vector3(0, 1.4, 0)
func lampe(an: bool) -> void:
	if an and _licht == null:
		_licht = SpotLight3D.new(); _licht.spot_range = 18; _licht.spot_angle = 26; _licht.light_energy = 6; _licht.light_color = Color(1, 0.93, 0.8); _licht.shadow_enabled = true; _licht.position = Vector3(0.1, 1.35, -0.3); add_child(_licht)
	if _licht: _licht.visible = an; _licht.rotation.x = neigung

# ---------- Berechnung im Skelettraum (+Z vorne, +X links der Figur) ----------
func _dreh(b: String, eltern: String, q: Quaternion, o: Variant = null) -> void:
	var r := _ruhe[_k[b]]; var dp := _delta(eltern)
	var ursprung: Vector3 = o if o != null else (_g[eltern].origin + dp * (r.origin - _ruhe[_k[eltern]].origin) if eltern != "" else r.origin)
	_g[b] = Transform3D(Basis(q) * dp * r.basis.orthonormalized(), ursprung)
func _delta(b: String) -> Basis:
	return Basis() if b == "" else _g[b].basis * _ruhe[_k[b]].basis.orthonormalized().inverse()
func _punkt(b: String, eltern: String) -> Vector3:
	return _g[eltern].origin + _delta(eltern) * (_ruhe[_k[b]].origin - _ruhe[_k[eltern]].origin)
## Knochen b so drehen, dass sein Kind bei "auf" liegt
func _richte(b: String, eltern: String, kind: String, auf: Vector3) -> void:
	var o := _punkt(b, eltern); var d0 := _delta(eltern) * (_ruhe[_k[kind]].origin - _ruhe[_k[b]].origin).normalized(); var d1 := (auf - o).normalized()
	_dreh(b, eltern, _bogen(d0, d1), o)
static func _bogen(a: Vector3, b: Vector3) -> Quaternion:
	if a.dot(b) < -0.9999: return Quaternion(a.cross(Vector3.RIGHT if absf(a.x) < 0.9 else Vector3.UP).normalized(), PI)
	return Quaternion(a, b)
func _glied(oben: String, mitte: String, ende: String, eltern: String, ziel: Vector3, pol: Vector3) -> void:
	var s := _punkt(oben, eltern); var a := (_ruhe[_k[mitte]].origin - _ruhe[_k[oben]].origin).length(); var b := (_ruhe[_k[ende]].origin - _ruhe[_k[mitte]].origin).length()
	var d := ziel - s; var l := clampf(d.length(), absf(a - b) + 0.01, a + b - 0.002); d = d.normalized()
	var c := (a * a + l * l - b * b) / (2 * a * l); var quer := (pol - d * pol.dot(d)).normalized()
	_richte(oben, eltern, mitte, s + d * a * c + quer * a * sqrt(maxf(1 - c * c, 0)))
	_richte(mitte, oben, ende, s + d * l)
## Hand: hd = Richtung Handgelenk zu Knoecheln, achse = Richtung vom kleinen zum Zeigefinger
func _hand(s: String, griff: Vector3, hd: Vector3, achse: Vector3, pol: Vector3) -> void:
	var h := "hand." + s; var vz := -1.0 if s == "R" else 1.0
	var innen := hd.cross(achse).normalized() * vz
	_glied("oberarm." + s, "unterarm." + s, h, "schulter." + s, griff - hd * 0.085 - innen * 0.028, pol)
	var d0 := (_ruhe[_k["finger31." + s]].origin - _ruhe[_k[h]].origin).normalized(); var t0 := _ruhe[_k["finger21." + s]].origin - _ruhe[_k["finger51." + s]].origin
	var von := Basis(d0, (t0 - d0 * t0.dot(d0)).normalized(), Vector3.ZERO); von.z = von.x.cross(von.y)
	var nach := Basis(hd, (achse - hd * achse.dot(hd)).normalized(), Vector3.ZERO); nach.z = nach.x.cross(nach.y)
	_g[h] = Transform3D(nach * von.transposed() * _ruhe[_k[h]].basis.orthonormalized(), _punkt(h, "unterarm." + s))

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	var kam := get_viewport().get_camera_3d()
	if kam and kam.global_position.distance_squared_to(global_position) > 3600: return
	# Weltgeschwindigkeit in Figurraum: x links, z vorne
	var vorher := _v.z
	var lok := global_basis.orthonormalized().inverse() * tempo; _v = _v.lerp(Vector3(-lok.x, 0, -lok.z), 1 - exp(-10 * dt))
	# Gewicht beim Anlaufen, Bremsen und seitlichen Ausweichen verlagern.
	var wach := not (liegt or tot or schlaeft)
	var weich := 1.0 - exp(-8.0 * dt)
	_seite = lerpf(_seite, clampf(_v.x / 4.0, -1, 1) if wach else 0.0, weich)
	_schub = lerpf(_schub, clampf((_v.z - vorher) / maxf(dt * 18, 0.001), -1, 1) if wach else 0.0, weich)
	_hinken = move_toward(_hinken, 1.0 if verletzt and wach else 0.0, dt * 3.0)
	var v := _v.length(); _ziel = move_toward(_ziel, 1.0 if zielen else 0.0, dt * 5)
	if _schlag >= 0: _schlag += dt / _schlagdauer; if _schlag >= 1: _schlag = -1
	_zuck = move_toward(_zuck, 0, dt * 3.5); _rueck = move_toward(_rueck, 0, dt * 7)
	if tot:
		# Winkelbeschleunigung eines um den Fußpunkt kippenden Körpers.
		sturztempo += dt * 10.2 * sin(maxf(0.23, _fall * PI / 2))
		_fall = minf(1, _fall + dt * sturztempo / (PI / 2))
		if _fall >= 1: sturztempo = 0
	else:
		_fall = move_toward(_fall, 1.0 if liegt or schlaeft else 0.0, dt * (1.9 if liegt else 1.4))
	var schritt := lerpf(1.25, 2.3, clampf((v - 1.2) / 3.6, 0, 1)); _phase = fmod(_phase + v * dt / schritt, 1.0)
	_pose(v, schritt)

func _pose(v: float, schritt: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0 + variante * 1.7
	var geh := clampf(v / 1.2, 0, 1); var lauf := clampf((v - 2.2) / 2.4, 0, 1); var p := _phase * TAU
	if not augen.is_empty(): _blinzeln(t)
	var ruhe := (1.0 - geh) * (1.0 - _ziel) * (1.0 - _fall)
	var gewicht := sin(t * 0.92) * ruhe
	var schonung := _hinken * geh * maxf(0.0, sin(p))
	var becken_y := 0.02 + 0.046 * schonung + 0.04 * _zuck + 0.30 * ducken + 0.035 * lauf - absf(sin(p)) * 0.028 * geh * (1 + lauf)
	var vor := _v / maxf(v, 0.01)
	var bp := _ruhe[_k["becken"]].origin + Vector3(sin(p) * 0.015 * geh + 0.026 * schonung + 0.016 * gewicht, -becken_y, -0.10 * ducken)
	_dreh("becken", "", Quaternion(Vector3.UP, sin(p) * 0.12 * geh) * Quaternion(Vector3.RIGHT, 0.06 * geh + 0.12 * lauf + 0.35 * ducken), bp)
	var hieb := _hieb()
	var beuge := 0.02 + 0.13 * _schub + 0.07 * _hinken - 0.085 * _rueck + 0.03 * sin(t * 1.6) * (1 - geh) + 0.10 * lauf + 0.10 * ducken - neigung * 0.25 + _zuck * 0.35 + hieb.y * 0.25
	var dreh_o := _zuck * _seite_hieb - sin(p) * 0.10 * geh + hieb.x * 0.5 + (0.0 if _waffe_art == &"" else -0.18)
	_dreh("bauch", "becken", Quaternion(Vector3.FORWARD, _seite * 0.14 + 0.09 * schonung - 0.026 * gewicht) * Quaternion(Vector3.UP, dreh_o * 0.5 - sin(p) * 0.06 * geh) * Quaternion(Vector3.RIGHT, beuge * 0.5))
	_dreh("brust", "bauch", Quaternion(Vector3.UP, dreh_o * 0.5) * Quaternion(Vector3.RIGHT, beuge * 0.5))
	_dreh("hals", "brust", Quaternion(Vector3.UP, -dreh_o * 0.45) * Quaternion(Vector3.RIGHT, -beuge * 0.5 - neigung * 0.3 - 0.16 * ducken))
	_dreh("kopf", "hals", Quaternion(Vector3.UP, -dreh_o * 0.45 + sin(t * 0.66) * 0.09 * ruhe + smoothstep(0.73, 1, sin(t * 0.81)) * 0.19 * ruhe) * Quaternion(Vector3.RIGHT, -beuge * 0.4 - neigung * 0.35 - 0.16 * ducken))
	for s: String in ["L", "R"]:
		var vz := 1.0 if s == "L" else -1.0; var ph := p + (0.0 if s == "L" else PI)
		var weite := schritt * 0.27 * geh; var heb := (1.0 - (0.45 * _hinken if s == "R" else 0.0)) * maxf(0, cos(ph)) * lerpf(0.09, 0.20, lauf) * geh
		var fuss := Vector3(vz * lerpf(0.115, 0.07, geh * 0.6), _ruhe[_k["fuss." + s]].origin.y + heb, 0) + vor * sin(ph) * weite * (1.0 if v > 0.05 else 0.0) + Vector3(0, 0, -0.03 - 0.06 * lauf + (0.14 * vz * (1 - geh) * (0.5 + ducken)))
		_glied("oberschenkel." + s, "unterschenkel." + s, "fuss." + s, "becken", fuss, Vector3(vz * 0.12, 0, 1))
		_dreh("fuss." + s, "", Quaternion(Vector3.UP, vz * 0.16) * Quaternion(Vector3.RIGHT, (maxf(0, -sin(ph)) * 0.5 - maxf(0, sin(ph)) * maxf(0, cos(ph)) * 0.35) * geh), _punkt("fuss." + s, "unterschenkel." + s))
		_dreh("schulter." + s, "brust", Quaternion.IDENTITY)
	var d: Dictionary = Waffen.ARTEN.get(_waffe_art, {})
	var halt: String = d.get("halt", "leer")
	var br: Transform3D = _g["brust"]; var bd := _delta("brust"); var bo := br.origin + bd * Vector3(0, 0.18, 0)
	var blick := Basis(Vector3.RIGHT, -neigung)  # hoch schauen = negative Drehung um +X, da +Z vorne
	if halt == "leer":
		for s: String in ["L", "R"]:
			var vz := 1.0 if s == "L" else -1.0; var ph := p + (PI if s == "L" else 0.0)
			var h := bo + bd * (Vector3(vz * 0.27, -0.44 + 0.22 * lauf, 0.07 + 0.10 * lauf) + Vector3(-vz * 0.05 * lauf, absf(sin(ph)) * 0.05, sin(ph) * lerpf(0.16, 0.26, lauf)) * geh)
			var st := bo + blick * Vector3(vz * 0.12, 0.02, 0.36); var w := _ziel
			if _schlag >= 0 and s == "R": w = 1; st = bo + bd * Vector3(-0.10, 0.05, 0.22 + 0.36 * sin(_schlag * PI))
			h = h.lerp(st, w)
			_hand(s, h, (Vector3(0, -0.8, 0.5 + 0.4 * lauf).lerp(Vector3(-vz * 0.3, 0.5, 0.8), w)).normalized(), Vector3(-vz * 0.4, 0.3 + w, 0.7 * (1 - w)).normalized(), Vector3(vz * 0.5, -0.4, -1))
	else:
		# Waffe zuerst platzieren, dann greifen die Haende danach. x: rechts ist negativ
		var ruhig := Transform3D(); var bereit := Transform3D()
		var schwing := Vector3(sin(p) * 0.02, absf(sin(p)) * 0.02, 0) * geh
		if halt == "gewehr":
			ruhig = Transform3D(Basis(Vector3.UP, 0.55) * Basis(Vector3.RIGHT, 0.55), Vector3(-0.12, -0.16, 0.24)); bereit = Transform3D(blick, Vector3(-0.09, 0.13, 0.27))
		elif halt == "pistole":
			ruhig = Transform3D(Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, 0.75), Vector3(-0.10, -0.24, 0.30)); bereit = Transform3D(blick, blick * Vector3(-0.03, 0.14, 0.50))
		else:
			var lang: bool = d.has("links")
			ruhig = Transform3D(Basis(Vector3.BACK, -0.35 if lang else -0.1) * Basis(Vector3.RIGHT, 0.35), Vector3(-0.17 if lang else -0.24, -0.26, 0.27)); bereit = Transform3D(Basis(Vector3.BACK, 0.45) * Basis(Vector3.RIGHT, -0.25), Vector3(-0.22, -0.02, 0.26))
		var lage := ruhig.interpolate_with(bereit, smoothstep(0, 1, _ziel))
		if halt in ["gewehr", "pistole"]: lage = lage * Transform3D(Basis(Vector3.RIGHT, -_rueck * 0.12), Vector3(0, 0, -_rueck * 0.05))
		elif _schlag >= 0: lage = _schlaglage(lage)
		lage.origin += schwing
		_wt = Transform3D((Basis(Vector3.UP, 0) if _ziel > 0.5 or _schlag >= 0 else bd.orthonormalized()) * lage.basis, bo + (bd.orthonormalized() if _ziel < 0.5 else Basis()) * lage.origin)
		if _waffe: _waffe.transform = _wt * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		var wb := _wt.basis.orthonormalized()
		_hand("R", _wt.origin, wb * Vector3(0, 0, 1), wb.y, Vector3(-0.6, -0.8, -0.5))
		if d.has("links"):
			var l: Vector3 = d.links; var lp := _wt * Vector3(-l.x, l.y, -l.z)
			if halt == "schlag": _hand("L", lp, wb * Vector3(0, 0, 1), wb.y, Vector3(0.7, -0.7, -0.3))
			elif halt == "pistole": _hand("L", lp, (wb * Vector3(-0.25, 0.1, 1)).normalized(), wb.y, Vector3(0.6, -0.8, -0.3))
			else: _hand("L", lp, (wb * Vector3(-0.75, 0.15, 0.7)).normalized(), (wb * Vector3(0.6, 0.0, 0.8)).normalized(), Vector3(0.5, -0.9, 0.1))
		else: _hand("L", bo + bd * Vector3(0.26, -0.36, 0.12 - sin(p) * 0.15 * geh), Vector3(0, -0.7, 0.7), Vector3(-0.4, 0.3, 0.7).normalized(), Vector3(0.5, -0.4, -1))
	_anwenden()

## (Drehung des Oberkoerpers, Beugung) waehrend eines Schlags
func _hieb() -> Vector2:
	if _schlag < 0: return Vector2.ZERO
	var s := _schlag
	if s < 0.35: return Vector2(-smoothstep(0, 0.35, s) * 0.9, -0.3)
	return Vector2(lerpf(-0.9, 0.9, smoothstep(0.35, 0.6, s)) * (1 - smoothstep(0.7, 1, s)), 0.8 * smoothstep(0.35, 0.55, s) * (1 - smoothstep(0.7, 1, s)))
func _schlaglage(ruhe_: Transform3D) -> Transform3D:
	var aus := Transform3D(Basis(Vector3.BACK, 0.9) * Basis(Vector3.RIGHT, -0.9), Vector3(-0.30, 0.16, 0.10)); var ein := Transform3D(Basis(Vector3.BACK, -0.9) * Basis(Vector3.RIGHT, 1.55), Vector3(0.02, -0.10, 0.44))
	if _schlag < 0.35: return ruhe_.interpolate_with(aus, smoothstep(0, 0.35, _schlag))
	if _schlag < 0.55: return aus.interpolate_with(ein, smoothstep(0.35, 0.55, _schlag))
	return ein.interpolate_with(ruhe_, smoothstep(0.62, 1, _schlag))

func _anwenden() -> void:
	if modell != "arme" and verband > 0 and _fall <= 0:
		_reichen(Vector3(0.09, 0.67 + 0.04 * sin(verband * TAU * 3), 0.43), smoothstep(0, 0.12, verband))
	# Umfallen: der ganze Koerper kippt nach hinten auf den Ruecken
	if _fall > 0:
		var f := _fall if tot else _fall * _fall * (3 - 2 * _fall); var k := Transform3D(Basis(Vector3.UP, (0.04 if tot else 0.4) * f) * Basis(Vector3.RIGHT, -PI / 2 * f), Vector3(0, 0.16 * f, (0.34 if tot else 0.5) * f))
		for b: String in _g: _g[b] = k * _g[b]
		if _waffe: _waffe.visible = _fall < 0.5
	elif _waffe: _waffe.visible = true
	if modell.begins_with("mensch_"): _spur()
	for b: String in _g:
		var i: int = _k[b]; var e := _sk.get_bone_parent(i)
		var lokal: Transform3D = _g[b] if e < 0 else (_g[_sk.get_bone_name(e)] as Transform3D).affine_inverse() * _g[b]
		_sk.set_bone_pose_rotation(i, lokal.basis.get_rotation_quaternion())
		if e < 0: _sk.set_bone_pose_position(i, lokal.origin)

var verband := 0.0
var gepaeckstellen: Array = []
var augen: Array[ShaderMaterial] = []
var lid := -1.0
var haelt_gepaeck := true

func gepaeck(an: bool) -> void:
	if haelt_gepaeck == an: return
	haelt_gepaeck = an
	for teil in gepaeckstellen:
		teil[0].set_surface_override_material(teil[1], null if an else teil[2])

func _details() -> void:
	for mi: MeshInstance3D in _sk.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if not a: continue
			var art := a.resource_path.get_file().get_basename()
			if art == "rucksack":
				var aus := StandardMaterial3D.new()
				aus.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				aus.albedo_color = Color.TRANSPARENT
				gepaeckstellen.append([mi, i, aus])
			if art in ["iris", "augapfel"]:
				var m := ShaderMaterial.new()
				m.shader = preload("res://materialien/blick.gdshader")
				m.set_shader_parameter("haut", HAUT[variante % HAUT.size()])
				m.set_shader_parameter("iris", 1.0 if art == "iris" else 0.0)
				var farbe: Color = [Color("493329"), Color("314847"), Color("493e2b")][variante % 3] if art == "iris" else Color("cdc7bd")
				m.set_shader_parameter("farbe", farbe)
				mi.set_surface_override_material(i,m)
				augen.append(m)
	if modell == "mensch_spieler": gepaeck(false)

func _blinzeln(t: float) -> void:
	var u := fmod(t + abs(variante) * 1.31, 3.8 + (variante % 4) * 0.51)
	var neu := 1.0 if tot or schlaeft else smoothstep(0,0.07,u) * (1 - smoothstep(0.09,0.22,u))
	if is_equal_approx(neu, lid): return
	lid = neu
	for m in augen:
		m.set_shader_parameter("lid", lid)
		if lid > 0 and lid < 1 and _g.has("kopf"):
			var inv: Transform3D = _ruhe[_k["kopf"]] * _g["kopf"].affine_inverse()
			m.set_shader_parameter("ebene", Vector4(inv.basis.x.y,inv.basis.y.y,inv.basis.z.y,inv.origin.y))

func _reichen(ziel: Vector3, gewicht: float) -> void:
	var start: Vector3 = _g["hand.L"].origin
	_hand("L", start.lerp(ziel, gewicht), Vector3(-0.2, -0.3, 0.93).normalized(), Vector3(-0.92, 0.38, 0).normalized(), Vector3(0.7, -1, -0.25))
