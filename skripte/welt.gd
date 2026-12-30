class_name Welt
extends Node
## Uhr, Temperatur und Tageslicht. Der Host gibt die Zeit vor, die anderen ziehen nach.

signal morgen
signal strom_weg

const SEKUNDEN_PRO_STUNDE := 30.0   # ein ganzer Tag dauert 12 Minuten (wenn die Regeln nichts anderes sagen)
const START := 8.0
const LOCH := Vector3(3.9, 0, -9)   # kaputte Scheibe
const STROM_BIS := 20.0

var stunde := START                 # laeuft durch: 31.0 = 7 Uhr am zweiten Tag
var dicht := false                  # Scheibe mit Brettern vernagelt?
var strom := true
var _umgebung: Environment
var _sonden: Array[ReflectionProbe] = []
var _wind: AudioStreamPlayer3D
var _licht_takt := 0.0

## Werte aus den Regeln der Runde (regeln.gd)
var _regeln := {}
func regel(k: String, sonst: Variant) -> Variant: return _regeln.get(k, sonst)
func regeln_lesen() -> void:
	_regeln = Regeln.rechne(Netz.regeln)
	if fenster == 0 and regel("auge", 0) != 0 and Netz.tage > 3: fenster = Netz.tage + int(regel("auge", 0))
	for s in get_tree().get_nodes_in_group("spieler"): s._neu_rechnen()
func _ereignis(k: StringName) -> bool: var e: Ereignisse = get_parent().ereignisse; return e != null and e.laeuft(k)
## Notlicht: von 7 bis 20 Uhr, wenn nicht gerade etwas dazwischenkommt
func _strom_an() -> bool:
	if regel("stromlos", false) or _ereignis(&"kurzschluss"): return false
	for g in get_tree().get_nodes_in_group("generator"):
		if g is Bauwerk and g.strom_bis > stunde: return true
	return uhr() >= 7.0 and uhr() < STROM_BIS or _ereignis(&"generator")

func _ready() -> void:
	_regeln = Regeln.rechne(Netz.regeln); if regel("auge", 0) != 0 and Netz.tage > 3: fenster = Netz.tage + int(regel("auge", 0))
	add_to_group("welt"); add_to_group("merkbar")
	_einrichten.call_deferred()

func _einrichten() -> void:
	var we := get_tree().get_first_node_in_group("umgebung") as WorldEnvironment
	if we: _umgebung = we.environment
	for l: Light3D in get_tree().get_nodes_in_group("fensterlicht") + get_tree().get_nodes_in_group("himmel"): l.set_meta("kraft", l.light_energy)
	for l: Light3D in get_tree().get_nodes_in_group("strom"):
		if not l.has_meta("kraft"): l.set_meta("kraft", l.light_energy)
	_wind = get_parent().get_node_or_null("Licht/WindAmLoch")
	licht()

var schnell := false                # alle schlafen: die Nacht vergeht in Sekunden
var _voraus := 0.0
var _takt := 0.0

func _process(dt: float) -> void:
	var raum := get_parent()
	if raum.laeuft and not raum.vorbei:
		if Netz.host():
			schnell = _alle_schlafen()
			vergehen(minf(dt * 2.4, 0.1) if schnell else dt / regel("sekunden", SEKUNDEN_PRO_STUNDE))
			_takt -= dt
			if _takt <= 0 and Netz.offen: _takt = 0.1 if schnell else 1.0; for z in Netz.dabei: _zeit.rpc_id(z, stunde, schnell)
		elif not schnell:
			var h: float = dt / regel("sekunden", SEKUNDEN_PRO_STUNDE)
			if _voraus < 0.05: vergehen(h); _voraus += h
	if raum.laeuft and not raum.vorbei and not schnell: _warnung()
	_stimmung(dt); _wetter(dt); _licht_takt -= dt
	if _licht_takt <= 0: _licht_takt = 0.2; licht(); _zeige_frost()
@rpc("authority", "unreliable_ordered") func _zeit(s: float, schnell_: bool) -> void:
	schnell = schnell_; var h := s - stunde; _voraus = -minf(h, 0)
	if h > 0: vergehen(h)
## Das Gebaeude arbeitet unter dem Schnee: ab und zu knarrt, schlaegt oder heult es irgendwo
var _stimm := 12.0
var _musik: AudioStreamPlayer
var _zug: AudioStreamPlayer3D
var _boe := 0.0

func _luft(dt: float, p: Vector3) -> void:
	_boe -= dt
	if _zug != null:
		_zug.volume_db = move_toward(_zug.volume_db, -60.0 if dicht or auge() else -18.0 + 9.0 * sturm(), dt * 48)
		if _zug.volume_db <= -59.9: _zug.stop()
	if dicht or auge() or _boe > 0 or p.distance_squared_to(LOCH) > 400: return
	if _zug == null:
		_zug = AudioStreamPlayer3D.new()
		_zug.stream = preload("res://sounds/zugwind.wav")
		_zug.unit_size = 4
		_zug.max_distance = 23
		add_child(_zug)
		_zug.global_position = LOCH + Vector3.UP * 1.5
	_zug.volume_db = -34
	_zug.pitch_scale = randf_range(0.9, 1.05)
	_zug.bus = Ton.raumklang(_zug.global_position)
	_zug.play()
	_boe = randf_range(8, 15) - 2 * sturm()

func _stimmung(dt: float) -> void:
	var sp: Node3D = get_parent().get_node("Spieler"); _stimm -= dt
	_luft(dt, sp.global_position)
	if _stimm <= 0:
		_stimm = randf_range(14, 38); var a := randf() * TAU; var st := sturm()
		if drinnen(sp.global_position): get_parent()._klang(sp.global_position + Vector3(cos(a) * 11, 4, sin(a) * 11), ["knarren", "fern", "heulen", "traeger"][randi() % 4], -7.0 + 3.0 * st, 12.0)
	if _musik == null: _musik = AudioStreamPlayer.new(); _musik.stream = load("res://sounds/musik.wav"); _musik.volume_db = -60; _musik.bus = &"Musik"; add_child(_musik)
	# Im Auge des Sturms wird es still, dann hoert man die Musik
	_musik.volume_db = move_toward(_musik.volume_db, -16.0 if auge() else -60.0, dt * 6)
	if auge() and not _musik.playing: _musik.play()
	elif _musik.volume_db <= -59 and _musik.playing: _musik.stop()
func _alle_schlafen() -> bool:
	var einer := false
	for f in Netz.alle_figuren():
		if not f.lebt or f.liegt: continue
		if not f.schlaeft: return false
		einer = true
	return einer
## Marken auf dem Lageplan, fuer alle gleich: Art -> [Ort, wer]
var marken := {}
func host_marke(id: int, art: StringName, ort_: Vector3) -> void:
	if ort_.is_finite(): marken[art] = [ort_, Netz.namen.get(id, "")]
	else: marken.erase(art)
	for z in Netz.dabei: _marken.rpc_id(z, marken)
@rpc("authority", "reliable") func _marken(m: Dictionary) -> void: marken = m
func merken() -> Dictionary: return {"front": front, "stunde": stunde, "fenster": fenster, "verpasst": verpasst, "dicht": dicht, "marken": marken}
func erinnern(d: Dictionary) -> void:
	front = d.get("front", 0)
	marken = d.get("marken", {})
	fenster = d.fenster; verpasst = d.verpasst; stunde = d.stunde; strom = _strom_an(); licht()

# ---- Das Auge des Sturms: am letzten Tag ist es von 8 bis 16 Uhr still ----
const AUGE := [8.0, 16.0]
var fenster := 0                    # 0 = am letzten Tag der Runde
var verpasst := 0                   # so oft kam das Auge schon vorbei
func fenster_tag() -> int: return fenster if fenster > 0 else Netz.tage
func auge() -> bool: return tag() == fenster_tag() and uhr() >= AUGE[0] and uhr() < AUGE[1]
## 1 = voller Sturm, 0 = windstill
const HIMMEL := ["Schneesturm", "Sonnige Lücken", "Leichter Schnee", "Blizzard", "Eisregen", "Polarkälte"]
const WIND := [1.0, 0.12, 0.48, 1.36, 0.72, 0.86]
var front := randi_range(0, 119)

func lage_bei(h: float) -> int:
	var tag_nr := int((h - 7) / 24) + 1
	var zeit := fmod(h, 24)
	if tag_nr == fenster_tag(): return 1 if zeit >= 8 and zeit < 16 else 0
	if tag_nr <= 1: return 0
	var block := floori((h - 7) / 6)
	var art := posmod(hash(str(front, "/", block)), 6)
	var stufe := abschnitt(tag_nr, Netz.tage)
	if stufe == 0 and art in [3, 5]: return 2
	if stufe == 4 and zeit >= 19: return 4
	if stufe == 5 and (zeit < 7 or zeit >= 19): return 3
	if stufe >= 3 and art == 1: return 5
	return 2 if art == 1 and (zeit < 6 or zeit >= 18) else art

func eis() -> bool:
	return lage_bei(stunde) == 4 and not _ereignis(&"boee") and not _ereignis(&"polarlicht")

const ABSCHNITTE := ["Zuflucht", "Versorgungsflüge", "Revierkämpfe", "Versorgungsengpass", "Belagerung", "Sturmschäden", "Auge des Sturms"]
const RAT := ["Sucht Wärme und einen geschützten Schlafplatz.", "Tagsüber landen mehr Abwürfe auf dem Vorfeld.", "Die Gruppen schicken bewaffnete Trupps.", "Weniger Nachschub. Prüft eure Vorräte.", "Verstärkt Türen und haltet einen zweiten Weg frei.", "Kontrolliert Barrikaden nach der Nacht.", "Startfenster von 8 bis 16 Uhr. Prüft die Reichweite."]
static func abschnitt(n: int, dauer: int) -> int:
	var d := 1 + roundi(29.0 * (n - 1) / maxi(1, dauer - 1))
	var phase := 0
	for grenze in [6, 11, 16, 21, 26, 30]:
		if d >= grenze: phase += 1
	return phase
func phase() -> int: return abschnitt(tag(), Netz.tage)
func bericht() -> String:
	var dann := wechsel()
	var jetzt: String = HIMMEL[lage_bei(stunde)]
	if _ereignis(&"boee"): jetzt = "Sturmböen"
	elif _ereignis(&"polarlicht"): jetzt = "Polarlicht"
	return ABSCHNITTE[phase()] + " · " + RAT[phase()] + "\n" + "Vorfeld · %s · %.0f °C\nAb %02d Uhr voraussichtlich %s" % [jetzt, draussen(), int(dann) % 24, HIMMEL[lage_bei(dann)]]

func sturm() -> float:
	if _ereignis(&"boee"): return 1.5
	if _ereignis(&"polarlicht"): return 0.2
	if tag() != fenster_tag():
		var seit := fposmod(stunde - 7, 6)
		var staerke := lerpf(WIND[lage_bei(stunde - seit - 0.01)], WIND[lage_bei(stunde)], smoothstep(0, 0.4, seit))
		var vorlauf := smoothstep(5.1, 6, seit)
		return lerpf(staerke, maxf(staerke, WIND[lage_bei(stunde - seit + 6.01)]), vorlauf * 0.22)
	return 1.0 - smoothstep(7.3, 8.2, uhr()) * (1.0 - smoothstep(15.4, 16.2, uhr())) if uhr() >= 7.0 else 1.0
## Verpasst: Die Rueckseite kommt, und in ein paar Tagen dreht das Auge noch einmal vorbei
func _verpasst() -> void:
	verpasst += 1; fenster = fenster_tag() + clampi(Netz.tage / 4, 2, 6); Netz.stand(self)
	Netz.melde("Das Auge ist weitergezogen. Jetzt kommt die Rückseite des Sturms.")

func uhr() -> float: return fmod(stunde, 24.0)
func tag() -> int: return int((stunde - 7.0) / 24.0) + 1
func uhrzeit() -> String: return "%02d:%02d" % [int(uhr()), int(fmod(uhr(), 1.0) * 60)]
func ist_nacht() -> bool: return uhr() >= 18.0 or uhr() < 6.0

## Laesst Zeit vergehen, in Stunden. Schlafen ruft dasselbe in groesseren Schritten auf.
func vergehen(h: float) -> void:
	var vorher := stunde
	stunde += h
	for f in get_tree().get_nodes_in_group("feuer"): f.brennen(h)
	for s in get_tree().get_nodes_in_group("spieler"): s.vergehen(h, temperatur(s.global_position)) # nur die eigene Figur; Mitspieler rechnen selbst
	if Netz.host() and tag() == fenster_tag() and uhr() >= AUGE[1]: _verpasst()
	var an := _strom_an()
	if an != strom:
		strom = an
		if not strom: strom_weg.emit()
	if int((vorher - 7.0) / 24.0) != int((stunde - 7.0) / 24.0) and Netz.host(): _morgen()

## Ein neuer Tag beginnt: Tote kommen zurueck, der Spielstand wird gesichert
func _morgen() -> void:
	morgen.emit(); var ort := Vector3.ZERO
	for f in Netz.alle_figuren(): if f.lebt: ort = f.global_position
	Netz.an_alle("morgen", [tag(), ort])
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree(): Netz.sichern()

# ---- Temperatur ----
func draussen() -> float:
	var t := -16.0 + 9.0 * cos((uhr() - 14.0) / 24.0 * TAU)   # 14 Uhr: -7, 2 Uhr: -25
	t -= 7.0 * clampf(float(tag() - 1) / maxf(Netz.tage - 1, 1), 0, 1)   # es wird von Tag zu Tag kaelter
	t += float(regel("kalt", 0.0)) - (9.0 if _ereignis(&"boee") else 0.0)
	if lage_bei(stunde) == 5: t -= 6
	return t - 7.0 * verpasst + 6.0 * (1.0 - sturm())

## 0 = steht frei in der Halle, 1 = rundum vor Zugluft geschuetzt
func windschutz(pos: Vector3) -> float:
	var raum := (get_parent() as Node3D).get_world_3d().direct_space_state
	var treffer := 0
	for i in 16:
		var r := Vector3(cos(i * TAU / 16), 0, sin(i * TAU / 16))
		var f := PhysicsRayQueryParameters3D.create(pos + Vector3(0, 0.95, 0), pos + Vector3(0, 0.95, 0) + r * 2.8, 33)
		if raum.intersect_ray(f): treffer += 1
	return smoothstep(0.2, 0.9, treffer / 16.0)

## Bereiche: Name, Kasten, Schutz in Grad gegen draussen, wem er gehoert
const ORTE := [
	["Tiefgarage P2", AABB(Vector3(-6.5, -4.1, -39.5), Vector3(21, 3.3, 17)), 11.0, &""],
	["Wartungstunnel", AABB(Vector3(2.4, -4.1, -22.5), Vector3(3.2, 3.3, 13.4)), 10.0, &""],
	["Feuerwache", AABB(Vector3(30.5, 0, -26.5), Vector3(11, 4.4, 9)), 6.0, &""],
	["Gepäckkeller", AABB(Vector3(-25.4, -4.2, -8.4), Vector3(47, 3.55, 41.6)), 13.0, &""],
	["Tower", AABB(Vector3(14.6, 0, -29.9), Vector3(8.8, 14, 8.8)), 1.0, &""],
	["Lounge", AABB(Vector3(8, 3.4, 24), Vector3(12.2, 4, 9.5)), 13.0, &""],
	["Funkraum", AABB(Vector3(-20.3, 0, 2.2), Vector3(3.6, 4, 7)), 14.0, &""],
	["Dienstgang", AABB(Vector3(-20.4, 0, -9.2), Vector3(7.4, 4, 18.4)), 11.0, &""],
	["Gepäckausgabe", AABB(Vector3(-13.2, 0, -9.2), Vector3(26.4, 6, 18.4)), 7.5, &""],
	["Gates", AABB(Vector3(13.2, 0, -9.2), Vector3(31.4, 6, 18.4)), 8.0, &""],
	["Sicherheitszentrale", AABB(Vector3(8, 0, 24), Vector3(12.2, 4, 9.5)), 12.0, &"security"],
	["Abflughalle", AABB(Vector3(-20.2, 0, 9.2), Vector3(40.4, 9, 24.4)), 8.5, &"security"],
	["Ladenzeile", AABB(Vector3(20.2, 0, 9.2), Vector3(24.4, 6, 24.4)), 11.0, &"gestrandete"],
	["Frachthalle", AABB(Vector3(-48.4, 0, 9.2), Vector3(28.2, 10, 28.4)), 6.5, &"arbeiter"],
	["Hangar", AABB(Vector3(-52, 0, -44), Vector3(26, 11, 26)), 5.0, &""],
	["Winterdienst", AABB(Vector3(34, 0, -46), Vector3(14, 6, 10)), 9.0, &""],
]
func ort(pos: Vector3) -> Array:
	if pos.y > 2.0 and in_kabine(pos): return KABINE
	for o: Array in ORTE: if (o[1] as AABB).has_point(pos + Vector3(0, 0.5, 0)): return o
	return ["Vorfeld", AABB(), -7.0, &""]
## Die Verkehrsmaschine steht schraeg, darum mit eigener Rechnung
const KABINE := ["Flugzeugkabine", AABB(Vector3(-17, 2.4, -36), Vector3(23, 3.4, 9)), 9.0, &""]
static func in_kabine(pos: Vector3) -> bool:
	var p := (pos - Vector3(-3, 0, -31)).rotated(Vector3.UP, deg_to_rad(-14)); return p.x > -14 and p.x < 7.6 and absf(p.z) < 1.9 and p.y > 2.4 and p.y < 5.8
## Was fuer und gegen eine Basis an diesem Ort spricht; steht beim ersten Betreten unter dem Namen
const LAGE := {
	"Gepäckkeller": "Versteckt und mild, vier Treppen in alle Richtungen. Aber stockdunkel.",
	"Tower": "Der Lageplan zeigt von hier jeden Gegner. Nur eine Tür, dafür zugig und kalt.",
	"Flugzeugkabine": "Eine Treppe, eine Tür, viel Stoff. Aber eng.",
	"Lounge": "Küche und warm, viel Platz. Aber offen zur Halle, und die Security wohnt darunter.",
	"Funkraum": "Klein, warm und leicht zu verrammeln.",
	"Hangar": "Direkt am Flugzeug. Riesig und eiskalt.",
	"Winterdienst": "Abgelegen, mit Werkzeug. Weiter Weg über das Vorfeld.",
}

## Fuer den Lageplan: Raeume des Kellers und Treppen
const KELLERPLAN := [[-6.5, -39.5, 14.5, -22.5], [2.4, -22.5, 5.6, -8.0], [-12, -8, 12, 8], [-19.9, -3.9, -18.4, 1.0], [-19.9, 1.0, -12, 2.6], [-25.2, 9.7, -18.4, 11.2], [-19.9, 2.6, -18.4, 9.7], [12, 6, 21, 7.5], [-6.9, 31.3, -2.0, 32.8], [-2.4, 8, -0.2, 32.8]]
const TREPPEN := [[-19.2, -4.2, "K"], [-25.6, 10.4, "K"], [21.4, 6.8, "K"], [-7.3, 32.0, "K"], [7.1, 23.4, "L"], [-13.6, -23.4, "F"]]
## Bodenradar: laeuft mit Strom, solange jemand oben in der Kanzel ist
func radar() -> bool: return strom and Netz.alle_figuren().any(func(f: Node3D) -> bool: return f.lebt and f.global_position.y > 8.0 and ort(f.global_position)[0] == "Tower")

# ---- Zufrieren: von aussen nach innen, ein Bereich nach dem anderen ----
## [Bereich, ab welchem Anteil der Runde]
const FROST := [["Gates", 0.30], ["Hangar", 0.45], ["Frachthalle", 0.60], ["Abflughalle", 0.80]]
func frosttag(i: int) -> int: return maxi(2, 1 + ceili(FROST[i][1] * (Netz.tage - 1)))
func frost(ort_: String) -> bool:
	for i in FROST.size(): if FROST[i][0] == ort_: return tag() >= frosttag(i)
	return false
## Friert morgen etwas zu? Leer, wenn nicht
func frost_morgen() -> String:
	for i in FROST.size(): if frosttag(i) == tag() + 1: return FROST[i][0]
	return ""
## Kisten in zugefrorenen Bereichen klemmen, ausser neben einem Feuer
func vereist(pos: Vector3) -> bool: return frost(ort(pos)[0]) and not feuer_nah(pos)
var _frost_tag := -1
func _zeige_frost() -> void:
	if _frost_tag == tag(): return
	var neu := _frost_tag > 0; _frost_tag = tag()
	for k: Node3D in get_tree().get_nodes_in_group("frost"):
		var an := frost(k.get_meta("ort"))
		if an and not k.visible and neu and Netz.host(): Netz.melde("%s: Über Nacht ist hier alles zugefroren." % k.get_meta("ort"))
		k.visible = an

## Was ein Lager gemuetlich macht. Je mehr davon rund ums Bett steht, desto besser schlaeft man
const BEHAGLICH := {"feuer": "Feuer", "teppich": "Teppich", "sessel": "Sessel", "lichterkette": "Licht", "radio_lager": "Musik", "kochstelle": "Küche", "dartscheibe": "Darts", "hund": "Hund"}
func behaglich(pos: Vector3) -> Array:
	var l := []
	for g: String in BEHAGLICH:
		for n: Node3D in get_tree().get_nodes_in_group(g):
			if n.is_queued_for_deletion() or n.global_position.distance_to(pos) > 6.5 or g == "feuer" and not n.an or g == "radio_lager" and n.sender == 0 or g == "hund" and not n.zahm(): continue
			l.append(BEHAGLICH[g]); break
	return l
func drinnen(pos: Vector3) -> bool: return ort(pos)[0] != "Vorfeld"

func temperatur(pos: Vector3) -> float:
	var s := windschutz(pos); var o := ort(pos)
	var t: float = draussen() + o[2] + 5.0 * s
	if get_parent().has_node("Sturmspuren"): t -= get_parent().get_node("Sturmspuren").kaelte(pos)
	if o[0] == "Gepäckausgabe":
		if dicht: t += 2.5
		else: t -= 7.0 * clampf(1.0 - pos.distance_to(LOCH) / 9.0, 0, 1) * (1.0 - 0.7 * s)
	elif o[0] == "Gepäckkeller": t = maxf(lerpf(t, -4.0, 0.55), -12.0)   # die Erde gleicht aus: nachts und spaet in der Runde ein Vorteil
	if frost(o[0]): t -= 6.0
	var w := 0.0; var nah := INF
	for f in get_tree().get_nodes_in_group("feuer") + get_tree().get_nodes_in_group("glut"):
		if f.an: nah = minf(nah, f.global_position.distance_to(pos)); w += 32.0 * clampf(1.0 - f.global_position.distance_to(pos) / 5.0, 0, 1) * (0.65 + 0.35 * s)
	# Wer an einem brennenden Feuer steht, friert nie: 20 Grad im Zug, 26 in einer windstillen Ecke.
	# Erst ab gut zwei Metern Abstand zaehlt wieder, wie kalt der Raum ist
	return maxf(t + minf(w, 34.0), lerpf(20.0 + 6.0 * s, t, smoothstep(2.4, 6.0, nah)))

func feuer_nah(pos: Vector3) -> bool:
	return (get_tree().get_nodes_in_group("feuer") + get_tree().get_nodes_in_group("glut")).any(func(f: Node3D) -> bool: return f.an and f.global_position.distance_to(pos) < 3.0)

func abdichten() -> void:
	dicht = true
	var p := get_parent().get_node_or_null("Draussen/SchneeInnen") as GPUParticles3D
	if p: p.emitting = false
	if _wind: _wind.volume_db = -18

## Reisst der Sturm auf, sieht man zum ersten Mal den Himmel
var _nordlicht: Sky
var _taghimmel: Sky
func _himmel(auf: bool, t: float, nord := false, wind := 0.0) -> void:
	if nord:
		if _nordlicht == null: var m := ShaderMaterial.new(); m.shader = load("res://materialien/polarlicht.gdshader"); _nordlicht = Sky.new(); _nordlicht.sky_material = m; _nordlicht.radiance_size = Sky.RADIANCE_SIZE_64; _nordlicht.process_mode = Sky.PROCESS_MODE_INCREMENTAL
		_umgebung.sky = _nordlicht; _umgebung.background_mode = Environment.BG_SKY; _umgebung.background_energy_multiplier = 1.0; return
	if _umgebung.sky == _nordlicht: _umgebung.sky = _taghimmel
	if not auf: _umgebung.background_mode = Environment.BG_COLOR; return
	if _taghimmel == null:
		var m := ShaderMaterial.new()
		m.shader = preload("res://materialien/kueste.gdshader")
		m.set_shader_parameter("struktur",preload("res://texturen/rauschen.png"))
		_taghimmel = Sky.new()
		_taghimmel.sky_material = m
		_taghimmel.radiance_size = Sky.RADIANCE_SIZE_64
		_taghimmel.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	var luft := _taghimmel.sky_material as ShaderMaterial
	var windstaerke := clampf(wind,0,1)
	var abend := clampf(1.0-t,0,1)*(1.0-windstaerke)
	if luft.get_shader_parameter("sturm") != windstaerke: luft.set_shader_parameter("sturm",windstaerke)
	if luft.get_shader_parameter("abend") != abend: luft.set_shader_parameter("abend",abend)
	_umgebung.sky = _taghimmel
	_umgebung.background_mode = Environment.BG_SKY
	_umgebung.background_energy_multiplier = lerpf(0.027,1.0,t)

# ---- Draussen: Schnee um die Kamera, Nebel, lauter Wind ----
var _klar := 0.0
var _unten := false
var _oben := false                 # Blick aus dem Tower: ueber dem Schneetreiben
var _draussen := 0.0
func _wetter(dt: float) -> void:
	var kam := get_viewport().get_camera_3d(); if kam == null or _umgebung == null: return
	_oben = ort(kam.global_position)[0] == "Tower" and kam.global_position.y > 8.0
	# Tief im Keller sieht man von diesen Bereichen nichts: nicht zeichnen
	var unten := kam.global_position.y < -1.2
	if unten != _unten:
		_unten = unten
		for g: String in ["Draussen", "Vorfeld", "Hangar", "Winterdienst", "Tower", "Kabine", "Ladenzeile", "Lounge", "Moebel", "Koffer", "KofferHalle", "KofferGates", "Deko", "Spuren"]: var k := get_parent().get_node_or_null(g) as Node3D; if k: k.visible = not unten
	_draussen = move_toward(_draussen, 0.0 if drinnen(kam.global_position) else 1.0, dt * 1.6); var st := sturm()
	var s := get_parent().get_node_or_null("Vorfeld/SchneeSpieler") as GPUParticles3D
	if s:
		s.amount_ratio = clampf(st * 0.8, 0.08, 1)
		s.speed_scale = 1.9 if eis() else clampf(st, 0.5, 1.4)
		s.emitting = _draussen > 0.3 and st > 0.2; if s.emitting: s.global_position = kam.global_position + Vector3(-6, 2, 0)
	_umgebung.fog_enabled = _draussen > 0.01; _umgebung.fog_mode = Environment.FOG_MODE_EXPONENTIAL; _umgebung.fog_density = _draussen * lerpf(0.003, 0.026, st); _umgebung.fog_light_color = _umgebung.background_color; _umgebung.fog_light_energy = _umgebung.background_energy_multiplier; _umgebung.fog_sky_affect = 0.0
	if _umgebung.sky == _nordlicht and _nordlicht and _umgebung.background_mode == Environment.BG_SKY: _umgebung.fog_density *= 0.4; _umgebung.fog_light_color = Color(0.02, 0.05, 0.06); _umgebung.fog_light_energy = 1.0
	var w := get_parent().get_node_or_null("Licht/WindDraussen") as AudioStreamPlayer
	if w: w.volume_db = lerpf(-20.0, -5.0, _draussen) - 16.0 * (1.0 - st)

# ---- Tageslicht ----
func helligkeit() -> float:
	var u := uhr()
	return float(regel("licht", 1.0)) * smoothstep(6.3, 8.3, u) * (1.0 - smoothstep(15.3, 18.2, u))

func licht() -> void:
	var t := helligkeit()
	var k := lerpf(0.03, 1.0, t); var st := sturm(); var klar := clampf(1.0 - st,0,1) * t
	# Daemmerung: tieferes Blau
	var ton := Color(0.36, 0.52, 1.0).lerp(Color.WHITE, smoothstep(0.0, 0.7, t))
	RenderingServer.global_shader_parameter_set("tageslicht", k)
	for l: Light3D in get_tree().get_nodes_in_group("fensterlicht"):
		l.light_energy = l.get_meta("kraft", 4.2) * k; l.light_color = Color(0.64, 0.78, 1.0) * ton
	for l: Light3D in get_tree().get_nodes_in_group("himmel"): l.light_energy = l.get_meta("kraft", 0.55) * k * (1.0 + 1.5 * klar); l.light_color = (Color(0.72, 0.83, 1.0) * ton).lerp(Color(1.0, 0.90, 0.74), klar)
	for l: Light3D in get_tree().get_nodes_in_group("strom"): l.light_energy = l.get_meta("kraft", 1.0) if strom else 0.0
	for m: Node3D in get_tree().get_nodes_in_group("strom_sichtbar"): m.visible = strom
	var tafel := get_parent().get_node_or_null("Schilder/Ankunftstafel") as MeshInstance3D
	if tafel: (tafel.material_override as StandardMaterial3D).emission_energy_multiplier = 1.1 if strom else 0.0
	if _umgebung:
		_umgebung.background_energy_multiplier = 0.9 * k
		_umgebung.ambient_light_energy = lerpf(0.043, 0.265, t)
		var nord := _ereignis(&"polarlicht"); _himmel(t > 0.0 or nord, t, nord, st)
		if nord: _umgebung.ambient_light_energy = maxf(_umgebung.ambient_light_energy, 0.26)
		_umgebung.background_color = Color(0.50, 0.60, 0.72).lerp(Color(0.36, 0.55, 0.84), klar)
		_umgebung.ambient_light_color = Color(0.40, 0.56, 0.68) * ton if not _ereignis(&"polarlicht") or t > 0.3 else Color(0.22, 0.62, 0.46)
	for sonde: ReflectionProbe in get_tree().get_nodes_in_group("sonde"): sonde.intensity = lerpf(0.04, 1.0, t)
	var nebel := get_parent().get_node_or_null("Draussen/Schneesturm") as FogVolume
	if nebel: (nebel.material as FogMaterial).emission = Color(0.50, 0.545, 0.62) * ton * k; (nebel.material as FogMaterial).density = lerpf(0.004, 0.05, st) * (0.35 if _oben else 1.0)
	_klar = klar
	for g: GPUParticles3D in get_tree().get_nodes_in_group("flocken"):
		var m := (g.draw_pass_1 as QuadMesh).material as StandardMaterial3D
		if not m.has_meta("farbe"): m.set_meta("farbe", m.albedo_color) # am Material merken: es bleibt bei "Neue Runde" im Speicher
		var f: Color = m.get_meta("farbe"); var a := lerpf(0.10, 1.0, t); m.albedo_color = Color(f.r * a, f.g * a, f.b * a, f.a); g.amount_ratio = clampf(st, 0.12, 1.0)
	var wehe := load("res://materialien/schnee_draussen.tres") as ShaderMaterial
	wehe.set_shader_parameter("leuchten", 0.42 * k * (1.0 - 0.8 * klar)); wehe.set_shader_parameter("wind", clampf(st, 0.12, 1.4)); wehe.set_shader_parameter("tag", k)

var _gewarnt := -1.0

func wechsel() -> float:
	var dann := floorf((stunde - 7) / 6) * 6 + 13
	if tag() == fenster_tag():
		if uhr() >= 7 and uhr() < 8: return floorf(stunde / 24) * 24 + 8
		if auge(): return floorf(stunde / 24) * 24 + 16
	return dann

func _warnung() -> void:
	var dann := wechsel()
	if dann == _gewarnt or dann - stunde > 1.0: return
	var naechste := lage_bei(dann)
	if not auge() and (naechste < 3 or naechste == lage_bei(stunde)): return
	_gewarnt = dann
	var sp = get_parent().get_node("Spieler")
	sp.ton("funk", -17)
	if auge(): get_parent().get_node("Verbindung").funk(5)
	else: get_parent().get_node("Verbindung").funk(naechste - 1, "   ·   %02d Uhr" % (int(dann) % 24))
