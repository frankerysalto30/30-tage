class_name Spieler
extends CharacterBody3D
## Ich-Perspektive: laufen, umsehen, ducken, springen, Dinge benutzen, kaempfen.

const GEHEN := 3.2
const RENNEN := 6.2
const SCHLEICHEN := 1.6
const SPRUNG := 3.9
const ZERLEGEN := 1.6
const VERBLUTEN := 75.0        # Sekunden am Boden, bis niemand mehr helfen kann

var inventar := Inventar.new()
var zustand := Zustand.new()
var zaehler := {"koffer": 0, "gebaut": 0, "zerlegt": 0, "gegessen": 0, "besiegt": 0}
var herkunft: StringName = &""
var staerken: Array = []
var wohl := {}                  # Gericht -> Stunde, bis zu der es noch wirkt
var offene_wahl := 0            # so viele Staerken darf man noch aussuchen
var kraft := {}                 # alles zusammengerechnet
var _gerettet := 0              # an diesem Tag hat "Nicht heute" schon geholfen
var schlaeft := false
var lebt := true
var liegt := false              # am Boden, ein Mitspieler kann aufhelfen
var rest := 0.0                 # Sekunden, bis es am Boden zu spaet ist
var ausdauer := 100.0
var waffe: StringName = &""
var guertel: Array[StringName] = [&"", &"", &""]   # zuletzt benutzt: Nahkampf, Schusswaffe, zum Werfen (fuer Vergleiche)
var raster: Array = []          # Kacheln im Rucksack: Platz -> Gegenstand, &"" = frei. Mengen stehen im Inventar
var leiste: Array = [&"", &"", &"", &"", &"", &"", &"", &"", &"", &""]   # die zehn Schnellplaetze, Tasten 1 bis 0
var platz := -1                 # gewaehlter Schnellplatz, -1 = Haende frei
var in_hand: StringName = &""   # was man haelt, wenn es keine Waffe ist
var trage_gleich: StringName = &""   # aus der Kiste direkt auf ein Kleiderfeld gezogen
var _leiste_nie: Array = []     # von Hand heruntergenommen: kommt nicht von allein zurueck
var magazin := {}               # Waffe -> Schuss im Magazin
var patronen := {&"munition": 0, &"schrot": 0, &"kartusche": 0, &"bolzen": 0, &"patronen_jagd": 0}
var aufsaetze := {}             # Waffe -> was daran geschraubt ist
var gesperrt: Array = []        # gemerkte Dinge: werden nie mit eingelagert
var laut := 0.0                 # Hoerweite der eigenen Schritte
var betaeubt := 0.0
var _abkling := 0.0
var _serie := 0
var _laden := -1.0
var _treffer_in := -1.0
var _streu := 0.0
var _ruettel := Vector2.ZERO
var _bett: Node3D
var _x_halten := 0.0
var _rennt := false
var welt: Welt
var bedienbar := true
var _halten := 0.0
var _blickpause := 0.0
var _hilfe := 0.0
var _begonnen := false
var _sprungwunsch := 0.0
var _bodenkontakt := 0.0
var _landung := 0.0
var _schritt := 0.0
var _hoehe := 1.68
var _schwank := 0.0
var _kopf_y := 1.68
var _blick := Vector2.ZERO
var _ziel: Node
var _herz := 0.0
var _sicher := 0.0
var _hocke := false

@onready var kopf: Node3D = $Kopf
@onready var kamera: Camera3D = $Kopf/Kamera
@onready var strahl: RayCast3D = $Kopf/Kamera/Strahl
@onready var lampe: SpotLight3D = $Kopf/Lampe
@onready var form: CollisionShape3D = $Form
@onready var decke: ShapeCast3D = $Decke
@onready var hud: Node = $HUD
@onready var bauen: Bauen = $Bauen
var haende: Haende
var beine := Gestalt.new()

func _ready() -> void:
	_blick = Vector2(rotation.y, 0)
	kopf.top_level = true
	add_to_group("spieler")
	welt = get_parent().get_node("Welt")
	haende = Haende.new(); kamera.add_child(haende)
	beine.modell = "mensch_spieler"
	add_child(beine)
	beine.hide()
	var aus := StandardMaterial3D.new()
	aus.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	aus.albedo_color = Color.TRANSPARENT
	for m: MeshInstance3D in beine.find_children("*", "MeshInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in m.mesh.get_surface_count():
			if m.mesh.surface_get_material(i).resource_path.get_file().get_basename() not in ["hose", "stiefel", "sohle"]:
				m.set_surface_override_material(i, aus)
	inventar.geaendert.connect(_aufsaetze_pruefen, CONNECT_DEFERRED); inventar.geaendert.connect(_raster_pruefen)
	hud.einrichten(self); _neu_rechnen()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

## Herkunft + Staerken + Regeln der Runde
func _neu_rechnen() -> void:
	kraft = Figuren.rechne(herkunft, staerken)
	for g: StringName in wohl: var w: Dictionary = Kochstelle.GERICHTE[g][4]; for k: String in w: kraft[k] = kraft.get(k, 0.0) + w[k] if k in Figuren.PLUS else kraft.get(k, 1.0) * w[k]
	kraft["heilung"] = welt.regel("heilung", 1.0); kraft["essen_satt"] = kraft.get("essen", 1.0); zustand.kraft = kraft; _hunger(); _traglast()
func kr(was: String) -> float: return kraft.get(was, 0.0 if was in Figuren.PLUS else 1.0)
## Neue Runde: Figur, Startgepaeck, persoenliche Geschichte
func beginne() -> void:
	herkunft = Profil.herkunft; _neu_rechnen(); if not Figuren.HERKUNFT.has(herkunft): return
	zaehler["saat"] = randi() % 100000; var d: Dictionary = Figuren.HERKUNFT[herkunft]; netz_bekommen(d.gepaeck); Netz.bitte(Netz.runde.ereignisse, "andenken", [herkunft]); hud.anfang()
	Netz.runde.get_node("Verbindung").anfang()
func lerne(s: StringName) -> void:
	if offene_wahl <= 0 or not Figuren.STAERKEN.has(s) or staerken.count(s) >= Figuren.STAERKEN[s][3]: return
	offene_wahl -= 1; staerken.append(s); _neu_rechnen(); ton("nehmen", -8); meldung("Neue Stärke: " + Figuren.STAERKEN[s][0]); Netz.figurstand()
func netz_erfolg(a: StringName) -> void: Profil.erfolg(a)
func netz_text(titel: String, text: String, unten: String) -> void: hud.zeige_text(titel, text, unten)

func _unhandled_input(e: InputEvent) -> void:
	if not bedienbar: return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_MIDDLE and bauen.plan == &"" and not liegt:
		var von := kamera.global_position
		var treffer := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von - kamera.global_basis.z * 80, 57, [get_rid()]))
		if treffer:
			Netz.bitte(welt, "marke", [&"gefahr" if treffer.collider is Gegner else &"treff", treffer.position])
			ton("klick")
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_blick -= (e as InputEventMouseMotion).screen_relative * Vector2(1, -1 if Einstellungen.umgekehrt else 1) * 0.0022 * Einstellungen.maus * (kamera.fov / 95.0 if zielt() or spaeht() else 1.0)
		_blick.y = clampf(_blick.y, -1.5, 1.5)
	elif e.is_action_pressed("lampe"):
		if inventar.hat(&"lampe"):
			ton("klick")
			if zustand.lampe <= 0: meldung("Die Batterien sind leer.")
			else: lampe.visible = not lampe.visible
		else: meldung("Du hast keine Taschenlampe. Vielleicht liegt hier irgendwo eine.")
	elif liegt: return
	elif e.is_action_pressed("haende_frei"): waehle(-1)
	elif e.is_action_pressed("weglegen"): _weglegen()
	elif e.is_action_pressed("alles"): nachladen()
	elif e.is_action_pressed("einlagern"): einlagern()
	elif e is InputEventMouseButton and e.pressed and bauen.plan == &"" and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: blaettern(-1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
	else:
		for i in 10: if e.is_action_pressed("platz%d" % (i + 1)): waehle(-1 if i == platz else i); return

func _process(dt: float) -> void:
	# Der Kopf haengt nicht an der Physik (60x pro Sekunde), sonst ruckelt das Umsehen
	_ruettel = _ruettel.lerp(Vector2.ZERO, 1 - exp(-9 * dt))
	if lebt:
		kopf.global_position = get_global_transform_interpolated().origin + Vector3(0, _kopf_y, 0)
		kopf.rotation = Vector3(clampf(_blick.y + _ruettel.y, -1.55, 1.55), _blick.x + _ruettel.x, 0.5 if liegt else _ruettel.x * 0.6)
	else: _zuschauen(dt)
	if lampe.visible and (zustand.lampe <= 0 or not inventar.hat(&"lampe")): lampe.visible = false
	lampe.light_energy = 9.0 * clampf(zustand.lampe / 12.0, 0.4, 1.0)   # schwache Batterie: dunkler, aber ruhig
	kamera.fov = lerpf(kamera.fov, 16.0 if spaeht() else Einstellungen.sichtfeld - (werte(waffe).get("zoom", 12.0) if zielt() else 0.0), 1 - exp(-14 * dt))
	_benutzen(dt); _kaempfen(dt); _schlafend(dt)
	if liegt and lebt:
		rest -= dt
		if rest <= 0: sterben()
	if zustand.gesundheit < 30 and lebt:
		_herz -= dt
		if _herz <= 0: _herz = 0.95; ton("herz", -14.0 + (30 - zustand.gesundheit) * 0.25)
	_sicher -= dt
	if _sicher <= 0: _sicher = 5.0; _wohl_pruefen(); Netz.figurstand()

func _physics_process(dt: float) -> void:
	var r := Vector2.ZERO
	var ducken: bool = form.shape.height < 1.5
	var geduckt := ducken
	if bedienbar and not liegt:
		r = Input.get_vector("links", "rechts", "vor", "zurueck")
		if Einstellungen.ducken_schalten:
			if Input.is_action_just_pressed("ducken"): _hocke = not _hocke
			elif _rennt or Input.is_action_just_pressed("springen"): _hocke = false
		else: _hocke = Input.is_action_pressed("ducken")
		ducken = _hocke or (ducken and decke.is_colliding())
	elif not decke.is_colliding(): ducken = false
	rotation.y = _blick.x
	var h := 1.05 if ducken else 1.8
	form.shape.height = h; form.position.y = h / 2
	_hoehe = lerpf(_hoehe, (1.25 if gehoben and gezogen > 0 else 0.35) if liegt else h - 0.12, 1.0 - exp(-(4 if liegt else 12) * dt))
	betaeubt = maxf(betaeubt - dt, 0)
	var will_rennen: bool = Input.is_action_pressed("rennen") and r.y < 0 and not zielt() and _laden < 0 and betaeubt <= 0
	if will_rennen and ausdauer <= 0: _rennt = false
	var tempo := SCHLEICHEN if ducken else (RENNEN if will_rennen and ausdauer > (0.0 if _rennt else 15.0) else GEHEN)
	if (ducken != geduckt or (not _rennt and tempo == RENNEN and r != Vector2.ZERO)) and lebt and not liegt:
		ton("stoff", -24 + 6 * haende.last, 0.11)
	_rennt = tempo == RENNEN and r != Vector2.ZERO
	ausdauer = clampf(ausdauer + (-7.0 * kr("ausdauer") if _rennt else (13.0 if zustand.satt > 15 else 6.0) * kr("erholung")) * dt, 0, 100)
	if zustand.waerme < 25 or zustand.gesundheit < 30: tempo *= 0.78
	if zielt() or spaeht(): tempo *= 0.55
	tempo *= kr("tempo")
	if betaeubt > 0: tempo *= 0.25
	# schweres Gepaeck bremst etwas
	if schmerzfrei <= 0:
		if leiden.has("Bruch"): tempo *= 0.60
		elif leiden.has("Verstauchung") or leiden.has("Erfrierung"): tempo *= 0.82
	if bergung: tempo = minf(tempo, 1.65)
	if tragpartner:
		var partner = Netz.figuren.get(tragpartner)
		if not is_instance_valid(partner) or partner.liegt or not partner.lebt or liegt or partner.global_position.distance_to(global_position) > 2.8 or (not schwer() and not partner.schwer):
			tragpartner = 0
		elif schwer(): tempo = minf(tempo * 1.13, RENNEN)
		else: tempo *= 0.96
	tempo *= 1.0 - (0.07 if zustand.auf(&"fuesse") != &"" else 0.15) * inventar.gewicht() / inventar.max_kg
	var ziel := (Basis(Vector3.UP, _blick.x) * Vector3(r.x, 0, r.y)) * tempo
	var zug := 1.0 - exp(-(11.0 if is_on_floor() else 2.0) * dt)
	if is_on_floor() and welt.eis() and not welt.drinnen(global_position):
		zug = 1 - exp(-dt * (6.0 if ducken or zustand.auf(&"fuesse") != &"" else 2.8))
	velocity.x = lerpf(velocity.x, ziel.x, zug)
	velocity.z = lerpf(velocity.z, ziel.z, zug)
	# Kurze Toleranz an Kanten und beim Absprung direkt nach dem Aufsetzen.
	var frei := lebt and bedienbar and not liegt and not ducken
	_sprungwunsch = maxf(0, _sprungwunsch - dt) if frei else 0.0
	if frei and Input.is_action_just_pressed("springen"): _sprungwunsch = 0.13
	_bodenkontakt = 0.10 if is_on_floor() and frei else maxf(0, _bodenkontakt - dt)
	if not is_on_floor(): velocity.y -= 11.0 * dt
	if _sprungwunsch > 0 and _bodenkontakt > 0 and ausdauer > 8:
		velocity.y = SPRUNG
		ausdauer -= 8
		_sprungwunsch = 0
		_bodenkontakt = 0
	var fall := -velocity.y
	if liegt and gezogen > 0:
		gezogen -= dt
		var weg := zugziel - global_position
		weg.y = 0
		var gleiten := weg.normalized() * clampf((weg.length() - 0.9) * 4, 0, 2.2)
		velocity.x = gleiten.x
		velocity.z = gleiten.z
	if lebt: move_and_slide()
	_landung *= exp(-12.0 * dt)
	if lebt and not liegt and is_on_floor() and fall > 2.8:
		if fall > 11: leiden["Bruch" if fall > 15 else "Verstauchung"] = 10.0 if fall > 15 else 3.0
		_landung = minf(0.065, fall * 0.009)
		_schritt = 0
		ton(Ton.schritt(global_position), -18.0 if ducken else -10.0, 0.08)
	# herumliegende Dinge leicht wegschieben
	for i in get_slide_collision_count():
		var k := get_slide_collision(i)
		if k.get_collider() is RigidBody3D: k.get_collider().apply_impulse(-k.get_normal() * 0.05, k.get_position() - k.get_collider().global_position)
	var v := Vector2(velocity.x, velocity.z).length()
	laut = 0.0
	if is_on_floor() and v > 0.4 and lebt:
		laut = (2.0 if ducken else (12.0 if _rennt else 6.0)) * kr("laut")
		_schritt += v * dt
		_schwank = lerpf(_schwank, minf(v / RENNEN, 1), 0.1)
		if _schritt > (1.45 if not _rennt else 2.15):
			_schritt = 0; ton(Ton.schritt(global_position), -26.0 if ducken else (-10.0 if _rennt else -15.0), 0.12)
	else: _schwank = lerpf(_schwank, 0.0, 0.1)
	var p := minf(_schritt / (1.45 if not _rennt else 2.15), 1.0) * PI
	_kopf_y = _hoehe - (sin(p) * 0.028 * _schwank + _landung) * Einstellungen.wackeln
	beine.visible = lebt and not liegt and _blick.y < -0.55
	beine.set_process(beine.visible)
	if beine.visible:
		beine.rotation.y = _blick.x - rotation.y
		beine.position = Vector3(0, 0, 0.37 if ducken else 0.62 + clampf(kamera.fov - 72, 0, 28) * 0.012).rotated(Vector3.UP, beine.rotation.y)
		beine.tempo = velocity
		beine.ducken = 1.0 if ducken else 0.0
		beine.verletzt = zustand.gesundheit < 35
	haende.last = clampf(inventar.gewicht() / inventar.max_kg, 0, 1)
	haende.hinkt = zustand.gesundheit < 35 or (schmerzfrei <= 0 and (leiden.has("Verstauchung") or leiden.has("Bruch")))
	haende.gehen = clampf(v / RENNEN, 0, 1); haende.rennt = _rennt; haende.umsehen(_blick, dt)

func _hunger() -> void: zustand.hunger = {10: 0.75, 30: 0.5}.get(Netz.tage, 1.0) * kr("hunger") * float(welt.regel("hunger", 1.0))
func geduckt() -> bool: return form.shape.height < 1.5
## Was die anderen von mir sehen
var _material_bis := 0
var _materialtext := ""
var _materialart := &""
func lage() -> Array:
	var f := (1 if geduckt() else 0) | (2 if liegt else 0) | (4 if schlaeft else 0) | (0 if lebt else 8) | (16 if lampe.visible else 0) | (32 if zielt() else 0) | (64 if zustand.gesundheit < 40 or leiden.has("Blutung") else 0)
	if zustand.auf(&"jacke") != &"": f |= 128
	if zustand.auf(&"kopf") != &"": f |= 256
	if zustand.auf(&"weste") != &"": f |= 512
	if schwer(): f |= 1024
	if liegt and gezogen > 0 and gehoben: f |= 4096
	if pflege_bis > Time.get_ticks_msec(): f |= 8192
	if bergung: f |= 16384
	if &"rucksack" in zustand.an: f |= 2048
	var daten := [global_position, _blick, velocity, f, waffe]
	if liegt: daten.append(ceili(rest))
	elif _hilfe > 0 and is_instance_valid(_ziel) and _ziel is Mitspieler:
		daten.append(0)
		daten.append(_ziel.id)
		daten.append(roundi(_hilfe * 100))
	if bauen.vorgemerkt != &"":
		while daten.size() < 8: daten.append(0)
		if _materialart != bauen.vorgemerkt or Time.get_ticks_msec() >= _material_bis:
			_materialart = bauen.vorgemerkt
			_materialtext = bauen.titel() + " · " + bauen.sammelziel()
			_material_bis = Time.get_ticks_msec() + 400
		daten.append(_materialtext)
	if _halten > 0 and is_instance_valid(_ziel) and (_ziel is Tuer or _ziel is Bauwerk):
		while daten.size() < 8: daten.append(0)
		if daten.size() == 8: daten.append("")
		daten.append(Netz.pfad(_ziel))
	return daten

func _benutzen(dt: float) -> void:
	var neu: Node = null
	if bedienbar and not liegt and bauen.plan == &"" and strahl.is_colliding():
		var k := strahl.get_collider() as Node
		if k and k.has_method("benutzen") and not k.is_queued_for_deletion(): neu = k
	# Ein kurzer Schwenk beim Aufhelfen pausiert die Aktion. Ohne Treffer gibt es keinen Fortschritt.
	if not is_instance_valid(_ziel) or _ziel.is_queued_for_deletion():
		_ziel = null
		_halten = 0
		_x_halten = 0
		_begonnen = false
	_hilfe = 0
	if bergung:
		var opfer = Netz.figuren.get(bergung)
		if bedienbar and not liegt and is_instance_valid(opfer) and opfer.liegt and global_position.distance_to(opfer.global_position) < 2.8 and Input.is_action_pressed("rennen") and Input.is_action_pressed("benutzen"):
			neu = opfer
		else: bergung = 0
	if neu != _ziel and _ziel is Mitspieler and _ziel.liegt and _halten > 0 and bedienbar and not liegt and bauen.plan == &"" and Input.is_action_pressed("benutzen"):
		_blickpause += dt
		if _blickpause <= 0.20 and global_position.distance_to(_ziel.global_position) <= 2.8:
			hud.zeige_hinweis("!Wieder auf " + _ziel.bezeichnung + " schauen", "", hud._ring, false)
			return
	_blickpause = 0
	if neu != _ziel: _halten = 0; _x_halten = 0; _begonnen = false
	_ziel = neu
	if bauen.plan != &"":
		hud.zeige_bau(); return
	if _ziel == null: hud.zeige_hinweis("", "", 0.0, false); return
	var eins: String = _ziel.hinweis(self); var zwei: String = _ziel.zweit(self)
	var alternativ: String = _ziel.zusatz(self) if _ziel.has_method("zusatz") else ""
	if alternativ != "":
		if Input.is_action_pressed("rennen"):
			eins = alternativ
			hud.zeige_hinweis(eins, "", 0, false)
			_halten = 0
			_begonnen = false
			if _ziel is Mitspieler and _ziel.liegt and Input.is_action_pressed("benutzen") and Time.get_ticks_msec() > ruf_ab:
				ruf_ab = Time.get_ticks_msec() + 100
				bergung = _ziel.id
				Netz.bitte(Netz.runde, "ziehen", [_ziel.id])
			elif Input.is_action_just_pressed("benutzen") and not eins.begins_with("!") : _ziel.aendern(self)
			return
		if eins.is_empty(): eins = "!" + _ziel.bezeichnung if _ziel is Mitspieler else "!Ausbau"
		eins += "   ·   " + Einstellungen.taste("rennen") + " + " + Einstellungen.taste("benutzen") + "  " + alternativ.trim_prefix("!")
	var flink := (0.7 if &"handschuhe" in zustand.an else 1.0) * kr("such")
	var dauer: float = _ziel.dauer() * flink; var zerlegen_ := ZERLEGEN * flink
	var gemeinsam := false
	if dauer > 0 and (_ziel is Tuer or _ziel is Bauwerk):
		for helfer in Netz.figuren.values():
			if is_instance_valid(helfer) and helfer.arbeit == Netz.pfad(_ziel) and helfer.global_position.distance_to(global_position) < 5:
				gemeinsam = true
				eins += " · zu zweit"
				break
	var anteil := _halten / dauer if dauer > 0 else 0.0
	if _x_halten > 0: anteil = _x_halten / zerlegen_
	if _ziel is Mitspieler and _ziel.liegt and _ziel.rest > 0:
		eins += "   ·   %d s übrig" % _ziel.rest
	hud.zeige_hinweis(eins, zwei, anteil, dauer > 0)
	# X: zerlegen
	if zwei != "" and not zwei.begins_with("!") and Input.is_action_pressed("zerlegen"):
		_halten = 0; _begonnen = false
		if _x_halten == 0: ton("zerlegen", -8)
		_x_halten += dt
		if _x_halten >= zerlegen_: _x_halten = 0; zaehler.zerlegt += 1; ton("zerlegen", -5); _ziel.zerlegen(self); _ziel = null
		return
	_x_halten = 0
	# E: benutzen. "!" am Anfang heisst: geht gerade nicht
	if eins == "" or eins.begins_with("!"): _halten = 0; _begonnen = false; return
	if dauer <= 0:
		if Input.is_action_just_pressed("benutzen"):
			haende.anfassen(_ziel is Tuer)
			_ziel.benutzen(self)
	elif Input.is_action_pressed("benutzen"):
		if not _begonnen:
			_begonnen = true
			if not _ziel is Mitspieler: haende.anfassen(_ziel is Tuer)
			_ziel.beginnt()
		_halten += dt * (1.7 if gemeinsam else 1.0)
		if _ziel is Mitspieler:
			_hilfe = clampf(_halten / dauer, 0, 1)
			_laden = -1
		if _halten >= dauer: _halten = 0; _begonnen = false; _ziel.benutzen(self)
	else: _halten = 0; _begonnen = false

# ---- Waffen ----
func werte(a: StringName) -> Dictionary: return Waffen.werte(a, aufsaetze.get(a, []))
## Fernglas vor den Augen?
func spaeht() -> bool: return bedienbar and not liegt and inventar.hat(&"fernglas") and (Input.is_action_pressed("fernglas") or in_hand == &"fernglas" and (Input.is_action_pressed("angriff") or Input.is_action_pressed("zielen")))
func anbauen(x: StringName) -> void:
	var u: Dictionary = Waffen.AUFSAETZE[x]; var ziel_: StringName = &""
	for a: StringName in [waffe, guertel[1]] + inventar.inhalt: if a in u.passt and inventar.hat(a) and not x in aufsaetze.get(a, []): ziel_ = a; break
	if ziel_ == &"": meldung("Dafür hast du keine passende Waffe."); return
	aufsaetze[ziel_] = aufsaetze.get(ziel_, []) + [x]; inventar.weg(x); ton("laden", -10); haende.aufsaetze(ziel_, aufsaetze[ziel_])
	meldung("%s an %s angebaut: %s" % [Beute.daten(x).name, Beute.daten(ziel_).name, u.text])
func abbauen(a: StringName) -> void:
	for x: StringName in aufsaetze.get(a, []): inventar.inhalt.append(x)
	aufsaetze.erase(a); magazin[a] = mini(magazin.get(a, 0), Waffen.ARTEN[a].magazin); haende.aufsaetze(a, []); ton("laden", -12); inventar.geaendert.emit()
## Ist die Waffe weggegeben, bleiben die Aufsaetze im Rucksack
func _aufsaetze_pruefen() -> void:
	for a: StringName in aufsaetze.keys(): if not inventar.hat(a): abbauen(a)
# ---- Kacheln im Rucksack und die zehn Schnellplaetze ----
const SPALTEN := 6
const KACHELN := 36
## Alles, was eine Kachel braucht: Gegenstand -> Menge. Munition zaehlt in Schuss
func bestand() -> Dictionary:
	var z := {}
	for a: StringName in inventar.inhalt: z[a] = z.get(a, 0) + 1
	for a: StringName in patronen: if patronen[a] > 0: z[a] = patronen[a]
	return z
## Bringt Kacheln und Inhalt zusammen: Verbrauchtes raus, Neues auf den ersten freien Platz. Gilt auch fuer Kisten
static func ordne(r: Array, arten: Array, mindestens := KACHELN) -> Array:
	var n := []; var da := {}
	for a: StringName in r: var ja := a in arten and not da.has(a); n.append(a if ja else &""); if ja: da[a] = true
	for a: StringName in arten:
		if da.has(a): continue
		var i := n.find(&""); if i < 0: n.append(a)
		else: n[i] = a
	while n.size() > mindestens and n[-1] == &"": n.pop_back()
	while n.size() < mindestens or n.size() % SPALTEN > 0: n.append(&"")
	return n
static func sortiere(arten: Array) -> Array:
	var aus := arten.duplicate(); aus.sort_custom(func(a: StringName, b: StringName) -> bool: return [Beute.gruppe(a), -Beute.stufe(a), Beute.daten(a).name] < [Beute.gruppe(b), -Beute.stufe(b), Beute.daten(b).name]); return aus
var wunsch := {}                 # Gegenstand -> Platz, auf dem er gleich landen soll (aus der Kiste gezogen)
func _raster_pruefen() -> void:
	var da := bestand()
	for a: StringName in wunsch.keys():
		if not da.has(a): continue
		var i: int = wunsch[a]; if not a in raster and i < raster.size() and raster[i] == &"": raster[i] = a
		wunsch.erase(a)
	raster = ordne(raster, da.keys())
func raster_lege(a: StringName, i: int) -> void:
	_raster_pruefen(); var alt := raster.find(a); if i < 0 or i >= raster.size() or alt == i: return
	if alt >= 0: raster[alt] = raster[i]
	raster[i] = a; _raster_pruefen()
## Einen Gegenstand auf einen Schnellplatz legen. Lag er schon auf einem anderen, tauschen die beiden
func leiste_lege(i: int, a: StringName) -> void:
	if i < 0 or i > 9 or a == &"" or Beute.daten(a).has("patronen"): return
	var alt := leiste.find(a); if alt == i: return
	if alt >= 0: leiste[alt] = leiste[i]
	leiste[i] = a; _leiste_nie.erase(a); platz = leiste.find(waffe if waffe != &"" else in_hand) if waffe != &"" or in_hand != &"" else -1
func leiste_leere(i: int) -> void:
	if i < 0 or leiste[i] == &"": return
	if not leiste[i] in _leiste_nie: _leiste_nie.append(leiste[i])
	leiste[i] = &""; if platz == i: platz = -1
## Neues Zeug kommt nur auf freie Plaetze, und nur, was man in die Hand nimmt
func _leiste_neu(a: StringName) -> void:
	if a in leiste or a in _leiste_nie: return
	var d := Beute.daten(a); if not (Waffen.ist_waffe(a) or d.get("wirkung", {}).has("satt") or d.get("wirkung", {}).has("gesundheit") or a in [&"lampe", &"fernglas"]): return
	var i := leiste.find(&"")
	if i < 0: for j in 10: if not inventar.hat(leiste[j]): i = j; break
	if i >= 0: leiste[i] = a
## Schnellplatz waehlen: nimmt den Gegenstand nur in die Hand, benutzt ihn nicht
func waehle(i: int) -> void:
	platz = i; var a: StringName = leiste[i] if i >= 0 else &""
	if a != &"" and not inventar.hat(a): a = &""
	if Waffen.ist_waffe(a): nimm_waffe(a)
	else: nimm_waffe(&""); in_hand = a; platz = i; haende.ding(a); if a != &"": ton("nehmen", -18)
	hud.gewaehlt()
func blaettern(r: int) -> void:
	for n in range(1, 11):
		var i := posmod((platz if platz >= 0 else (-1 if r > 0 else 0)) + r * n, 10)
		if leiste[i] == &"" or not inventar.hat(leiste[i]): continue
		if i != platz: waehle(i)
		return
## Linksklick mit etwas in der Hand
func benutze_hand() -> void:
	if not inventar.hat(in_hand): return
	var a := in_hand; var d := Beute.daten(a)
	if a == &"fernglas": return
	if a == &"lampe":
		ton("klick"); if zustand.lampe <= 0: meldung("Die Batterien sind leer.")
		else: lampe.visible = not lampe.visible
	elif d.get("wirkung", {}).has("satt") and zustand.satt > 96 and not d.wirkung.has("waerme"): meldung("Du bist satt.")
	elif d.get("wirkung", {}).has("gesundheit") and zustand.gesundheit > 96 and leiden.is_empty(): meldung("Dir fehlt nichts.")
	elif d.has("nutzen"):
		nutze(a)
		_abkling = 0.5
		if d.has("wirkung") and in_hand == a and a not in [&"powerbank", &"batterien"]:
			haende.pflege = d.wirkung.has("gesundheit") and not d.wirkung.has("satt")
			haende.aktion = 1.0
	else: meldung("%s: %s" % [d.name, d.info])
## G: was man in der Hand hat, auf den Boden legen
func _weglegen() -> void:
	var a := waffe if waffe != &"" else in_hand
	if a == &"": meldung("Du hast nichts in der Hand."); return
	var von := kamera.global_position
	var wurf := PhysicsRayQueryParameters3D.create(von, von - kamera.global_basis.z * 7, 37, [get_rid()])
	var ziel = get_world_3d().direct_space_state.intersect_ray(wurf).get("collider")
	if ziel is Mitspieler and ziel.lebt and not ziel.liegt and not Beute.daten(a).has("patronen") and inventar.weg(a):
		Netz.bitte(Netz.runde, "wurf", [ziel.id, a])
		haende.anfassen(false)
	else: ablegen(a)
	if not inventar.hat(a): waehle(-1)
func _kleid_frei(a: StringName) -> bool: return Zustand.ORT.has(a) and zustand.auf(Zustand.ORT[a]) == &""

## Kisten der Basis in der Naehe
func lagerkisten(weite := 8.0) -> Array:
	return get_tree().get_nodes_in_group("lagerkiste").filter(func(k: Node3D) -> bool: return not k.is_queued_for_deletion() and k.global_position.distance_to(global_position) < weite)
## Q: alles, wovon in einer Kiste in der Naehe schon etwas liegt, dorthin raeumen
func einlagern() -> int:
	var n := 0; var kisten := lagerkisten()
	if kisten.is_empty(): meldung("Keine Lagerkiste in der Nähe."); return 0
	for k: Kiste in kisten: n += einlagern_in(k)
	meldung("%d Dinge eingelagert" % n if n else "In den Kisten liegt nichts Gleiches."); return n
func schuss_ablegen(k: Behaelter, art: StringName, anzahl: int) -> int:
	var n := mini(anzahl, int(patronen.get(art, 0)))
	if n <= 0: return 0
	patronen[art] -= n
	inventar.geaendert.emit()
	Netz.bitte(k, "schuss_legen", [art, n])
	return n

func netz_schuss_zurueck(art: StringName, n: int) -> void:
	if n <= 0 or not patronen.has(art): return
	patronen[art] += n
	inventar.geaendert.emit()

func einlagern_in(k: Behaelter, gruppe := -1) -> int:
	var l := inventar.inhalt.filter(func(a: StringName) -> bool: return not a in gesperrt and not a in guertel and (a in k.inhalt if gruppe < 0 else Beute.gruppe(a) == gruppe))
	var schuss := 0
	if gruppe < 0:
		for art: StringName in patronen:
			if art in k.inhalt and art not in gesperrt:
				schuss += schuss_ablegen(k, art, patronen[art])
	if l.is_empty(): return schuss
	for a: StringName in l: inventar.inhalt.erase(a)
	inventar.geaendert.emit(); Netz.bitte(k, "einlagern", [l]); ton("nehmen"); return l.size() + schuss
func zielt() -> bool: return bedienbar and not liegt and _hilfe <= 0 and _blickpause <= 0 and Waffen.ist_schuss(waffe) and _laden < 0 and Input.is_action_pressed("zielen")
func nimm_waffe(a: StringName) -> void:
	if a != &"" and not inventar.hat(a): a = &""
	in_hand = &""; haende.ding(&""); platz = leiste.find(a) if a != &"" else -1
	if a == waffe: return
	_serie = 0; haende.pruefen = 0; waffe = a; _laden = -1; haende.waffe(a); _abkling = 0.35; _treffer_in = -1; ton("nehmen", -16)
	if a != &"": guertel[Waffen.platz(a)] = a
func _einstecken(a: StringName) -> void:
	_leiste_neu(a); if not Waffen.ist_waffe(a): return
	var p := Waffen.platz(a)
	if guertel[p] == &"" or not inventar.hat(guertel[p]): guertel[p] = a
func _wirf(a: StringName) -> void:
	if not inventar.hat(a): return
	inventar.weg(a); var vor := -kamera.global_basis.z; var von := kamera.global_position
	var t := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + vor * 0.7, 33))
	Netz.bitte(Netz.runde, "wirf", [a, von + vor * (0.45 if t.is_empty() else 0.05), vor * 13.0 + Vector3.UP * 2.6 + velocity * 0.5])
func vorrat() -> int: return patronen.get(Waffen.ARTEN[waffe].munition, 0) if Waffen.ist_schuss(waffe) else 0
func nachladen() -> void:
	if not Waffen.ist_schuss(waffe) or _laden >= 0 or _hilfe > 0 or _blickpause > 0: return
	var d := werte(waffe)
	if magazin.get(waffe, 0) >= d.magazin: return
	if vorrat() <= 0: meldung("Keine %s mehr." % Beute.daten(d.munition).name); return
	_laden = 0.0; ton("laden", -8)

func _kaempfen(dt: float) -> void:
	if _abkling < -0.24: _serie = 0
	haende.kaelte = clampf((25 - zustand.waerme) / 25.0, 0, 1)
	if not bedienbar or liegt or _rennt or _hilfe > 0 or _laden >= 0 or zielt() or Input.is_action_pressed("angriff") or _halten > 0:
		haende.pruefen = 0
	elif Input.is_action_just_pressed("pruefen") and Waffen.ist_schuss(waffe) and _abkling <= 0:
		haende.pruefen = 1.0
		ton("stoff", -21)
	haende.verband = 0.6 if bergung else _hilfe
	haende.hilft = bergung != 0 or _hilfe > 0 or _blickpause > 0
	_abkling -= dt; _streu = move_toward(_streu, 0, dt * 5)
	haende.hell(welt.helligkeit() * 0.7 + (0.3 if welt.strom else 0.0)); haende.zielen = zielt(); haende.laden = _laden
	if waffe != &"" and not inventar.hat(waffe): nimm_waffe(&"")
	if haende.aktion <= 0 and in_hand != &"" and not inventar.hat(in_hand): in_hand = &""; haende.ding(&"")
	var a: StringName = waffe if waffe != &"" else &"faust"; var d := werte(a)
	var wand := PhysicsRayQueryParameters3D.create(kamera.global_position, kamera.global_position - kamera.global_basis.z * 0.75, 33)
	haende.eng = move_toward(haende.eng, 1.0 if d.halt == "gewehr" and get_world_3d().direct_space_state.intersect_ray(wand) else 0.0, dt * 6)
	if _laden >= 0:
		var vorher := _laden
		_laden += dt / (d.laden * kr("laden") * Waffen.ladefaktor(waffe, magazin.get(waffe, 0)))
		if vorher < 0.72 and _laden >= 0.72 and magazin.get(waffe, 0) == 0 and waffe not in [&"armbrust", &"schrotflinte", &"taser"]:
			ton("verschluss", -13, 0.04)
		if _laden >= 1:
			_laden = -1; var n: int = mini(d.magazin - magazin.get(waffe, 0), patronen[d.munition]); patronen[d.munition] -= n; magazin[waffe] = magazin.get(waffe, 0) + n
	if _treffer_in >= 0:
		_treffer_in -= dt
		if _treffer_in < 0:
			if d.has("wurf"): _wirf(a)
			else: _hieb_trifft(d)
	if not bedienbar or liegt or schlaeft or bauen.plan != &"" or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not OS.has_environment("SPIEL_TEST"): return
	if _hilfe > 0 or _blickpause > 0: return
	if in_hand != &"":
		if Input.is_action_just_pressed("angriff") and _abkling <= 0: benutze_hand()
		return
	if Waffen.ist_schuss(a):
		if (Input.is_action_pressed("angriff") if d.get("auto", false) else Input.is_action_just_pressed("angriff")) and _abkling <= 0:
			if _laden >= 0 and a == &"schrotflinte" and magazin.get(a, 0) > 0: _laden = -1
			if _laden < 0: schiesse(a, d)
	elif Input.is_action_pressed("angriff") and _abkling <= 0:
		if ausdauer < 5: return
		var muede := 1.0 + 0.6 * (1.0 - clampf(ausdauer / 40.0, 0, 1)); _abkling = d.dauer * muede; _treffer_in = _abkling * 0.42; ausdauer = maxf(ausdauer - d.ausdauer * kr("ausdauer"), 0)
		haende.schlag(_abkling); ton("hieb", -12.0, 0.1); Netz.zeige("hieb", [Netz.id(), _abkling], false)
	elif Input.is_action_just_pressed("zielen") and _abkling <= 0 and ausdauer > 10:
		_abkling = 0.7; ausdauer -= 10; haende.schlag(0.45); ton("hieb", -16.0, 0.1)
		var z := _vor_mir(1.9, 0.35)
		if z.has("collider") and z.collider.has_method("host_treffer"): Netz.bitte(z.collider, "treffer", [4.0, -kamera.global_basis.z, false, 1.3, true]); ton("treffer", -12)

## Naechstes Ziel vor der Figur, mit etwas Breite, damit Schlaege nicht pixelgenau sein muessen
func _vor_mir(weite: float, breite: float) -> Dictionary:
	var raum := get_world_3d().direct_space_state; var von := kamera.global_position; var b := kamera.global_basis; var erstes := {}
	for v: Vector2 in [Vector2.ZERO, Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(-0.5, -0.5), Vector2(0.5, -0.5)]:
		var f := PhysicsRayQueryParameters3D.create(von, von + (-b.z + (b.x * v.x + b.y * v.y) * breite).normalized() * weite, 1 | 2 | 16 | 32); f.exclude = [get_rid()]
		var t := raum.intersect_ray(f)
		if t and t.collider.has_method("host_treffer"): return t
		if t and erstes.is_empty() and v == Vector2.ZERO: erstes = t
	return erstes
func _hieb_trifft(d: Dictionary) -> void:
	var t := _vor_mir(d.weite, 0.28)
	if t.is_empty(): return
	if t.collider.has_method("host_treffer"):
		var hinten: bool = d.has("hinten") and t.collider.ahnungslos()
		Netz.bitte(t.collider, "treffer", [d.schaden * kr("nahkampf") * (kr("meuchel") if t.collider.ahnungslos() else 1.0) * (d.hinten if hinten else 1.0) * randf_range(0.9, 1.1), -kamera.global_basis.z, t.position.y > t.collider.global_position.y + 1.5, d.get("betaeubt", 0.45), true]); hud.treffer(); Netz.zeige("treffer", [t.position, "koerper"])
	else: Netz.zeige("treffer", [t.position, "hart"]); Netz.bitte(Netz.runde, "laerm", [global_position, d.laerm])
	_ruettel += Vector2(0.012, -0.014)

func schiesse(a: StringName, d: Dictionary) -> void:
	_abkling = d.dauer
	if magazin.get(a, 0) <= 0:
		ton("leer", -10); _abkling = 0.3
		if vorrat() > 0: nachladen()
		return
	magazin[a] -= 1; haende.rueckstoss(); var raum := get_world_3d().direct_space_state; var von := kamera.global_position; var enden: Array = []
	var weit := deg_to_rad(d.streuung * kr("streu") * (0.35 if zielt() else 1.0) * (0.8 if geduckt() else 1.0) + (0.0 if a == &"schrotflinte" else _streu) + minf(velocity.length(), 5) * (0.1 if zielt() else 0.5))
	var schaden := {}
	for i in d.get("kugeln", 1):
		var b := kamera.global_basis; var w := randf() * TAU; var q := sqrt(randf()) * weit
		var f := PhysicsRayQueryParameters3D.create(von, von + (-b.z + (b.x * cos(w) + b.y * sin(w)) * tan(q)) * d.weite, 1 | 2 | 16 | 32); f.exclude = [get_rid()]
		var t := raum.intersect_ray(f)
		if t.is_empty(): enden.append([f.to, Vector3.ZERO, false]); continue
		var g: bool = t.collider.has_method("host_treffer"); var flaeche := str(t.collider.get_parent().name, t.collider.name).to_lower()
		var stoff := 0
		for wort in ["tor", "metall", "stahl", "spind", "blech", "auto"]:
			if wort in flaeche: stoff = 1
		if "holz" in flaeche or "palette" in flaeche: stoff = 2
		if "glas" in flaeche or "fenster" in flaeche: stoff = 3
		enden.append([t.position, t.normal, g, stoff])
		if g:
			var kopf_: bool = (t.position as Vector3).y > t.collider.global_position.y + (1.5 if not t.collider.geduckt else 1.0); var s: float = d.schaden * (2.6 * kr("kopf") if kopf_ else 1.0) * lerpf(1.0, 0.45, clampf(von.distance_to(t.position) / d.weite, 0, 1))
			var alt: Array = schaden.get(t.collider, [0.0, false]); schaden[t.collider] = [alt[0] + s, alt[1] or kopf_]
	for g: Node in schaden: Netz.bitte(g, "treffer", [schaden[g][0], -kamera.global_basis.z, schaden[g][1], d.get("betaeubt", 0.35), false]); hud.treffer(schaden[g][1])
	Netz.zeige("schuss", [Netz.id(), a, enden, d.has("leise")]); Netz.bitte(Netz.runde, "laerm", [global_position, d.laerm])
	_streu = minf(_streu + d.stoss * 0.55, 3.0); var st: float = d.stoss * (0.7 if zielt() else 1.0)
	_blick += Waffen.impuls(a, _serie) * 0.011 * st * (0.82 if geduckt() else 1.0)
	_serie += 1
	_ruettel += Vector2(randf_range(-0.4, 0.4), 1) * 0.012 * st
	if a == &"schrotflinte" and magazin[a] > 0: get_tree().create_timer(0.35).timeout.connect(func() -> void: ton("pumpen", -10))

# ---- Ueberleben ----
func vergehen(h: float, luft: float) -> void:
	if not lebt or liegt: return
	if schlaeft: luft += 5.0 # Unterlage und Decke
	var hund: Hund = Netz.runde.hund(); if schlaeft and hund and hund.zahm() and hund.global_position.distance_to(global_position) < 3.5: luft += 3.5
	verlauf(h)
	zustand.vergehen(h, luft, schlaeft, _rennt and not schlaeft)
	if lampe.visible: zustand.lampe = maxf(zustand.lampe - 9.0 * h * kr("lampe"), 0)
	if zustand.gesundheit <= 0: umfallen()

func umfallen() -> void:
	if not lebt or liegt or Netz.runde.vorbei: return
	if kr("zaeh") > 0 and _gerettet != welt.tag():
		_gerettet = welt.tag(); zustand.gesundheit = 25; zustand.waerme = maxf(zustand.waerme, 20); zustand.satt = maxf(zustand.satt, 10); ausdauer = 100; ton("herz", -4); meldung("Nicht heute."); Profil.erfolg(&"heute"); return
	# Keine verzögerten Schläge oder Nachladevorgänge nach dem Umfallen.
	_laden = -1
	_treffer_in = -1
	_hilfe = 0
	_halten = 0
	_blickpause = 0
	schlaeft = false
	bauen.abbrechen()
	hud.schliesse_alles()
	nimm_waffe(&"")
	platz = -1
	if Netz.allein() or Netz.namen.size() < 2: sterben(); return
	liegt = true; rest = VERBLUTEN; hud.am_boden(true); Netz.melde_von(self, "%s liegt am Boden und braucht Hilfe!")
func _alle_aufsaetze() -> Array[StringName]:
	var l: Array[StringName] = []
	for a: StringName in aufsaetze: l.append_array(aufsaetze[a])
	return l
func sterben() -> void:
	if not lebt: return
	lebt = false; liegt = false; bedienbar = false; hud.am_boden(false)
	if not inventar.inhalt.is_empty(): Netz.bitte(Netz.runde, "beutel", [inventar.inhalt + _alle_aufsaetze(), global_position])
	aufsaetze = {}; inventar.leeren(); inventar.max_kg = Inventar.MAX_KG; collision_layer = 0
	if Netz.allein(): Netz.loeschen(); hud.ende("tot")
	else: hud.tot(true); Netz.melde_von(self, "%s ist tot.")
func _zuschauen(dt: float) -> void:
	for f in Netz.alle_figuren():
		if f != self and f.lebt:
			kopf.rotation = Vector3(_blick.y * 0.5 - 0.15, _blick.x, 0); kopf.global_position = kopf.global_position.lerp(f.global_position + Vector3(0, 1.75, 0) + kopf.basis.z * 2.0, 1 - exp(-10 * dt)); return

func netz_schaden(menge: float, von: Vector3, betaeubt_ := 0.0) -> void:
	if not lebt or liegt or Netz.runde.vorbei: return
	menge *= (1.0 - zustand.schutz()) * kr("panzer") * float(welt.regel("schaden", 1.0)); zustand.gesundheit = maxf(zustand.gesundheit - menge, 0); zustand.grund = "im Kampf gestorben"; zustand.wunde()
	if menge >= 24 and not leiden.has("Blutung"): leiden["Blutung"] = 3.0
	betaeubt = maxf(betaeubt, betaeubt_); _ruettel += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 0.05; hud.getroffen(von, menge); ton("schmerz%d" % randi_range(1, 3), -8); ton("treffer", -8)
	if schlaeft: aufwachen("Du wirst angegriffen!")
	if zustand.gesundheit <= 0: umfallen()
func netz_aufhelfen(wer: String) -> void:
	if not liegt: return
	leiden.erase("Blutung")
	liegt = false; zustand.gesundheit = 30; zustand.waerme = maxf(zustand.waerme, 30); zustand.satt = maxf(zustand.satt, 15); hud.am_boden(false); meldung("%s hat dir aufgeholfen." % wer)
## Neuer Tag. Wer gestern gestorben ist, schleppt sich zurueck.
func netz_morgen(tag: int, ort: Vector3) -> void:
	if not lebt:
		lebt = true; collision_layer = 4; zustand = Zustand.new(); _neu_rechnen(); zustand.gesundheit = 45; zustand.satt = 40; zustand.waerme = 60; global_position = ort + Vector3(randf_range(-1, 1), 0.1, randf_range(-1, 1)); velocity = Vector3.ZERO; reset_physics_interpolation(); hud.tot(false); bedienbar = true
	if schlaeft: var l := welt.behaglich(global_position); _ausgeschlafen.call_deferred(l); aufwachen(""); var bett: StringName = {"Tower": &"tower", "Gepäckkeller": &"keller", "Flugzeugkabine": &"kabine"}.get(zaehler.get("schlaf", ""), &""); if bett != &"": Profil.erfolg(bett)
	offene_wahl += 1; hud.neuer_tag(tag); Netz.figurstand(); Profil.erlebt(tag)

func nutze(art: StringName) -> void:
	if not inventar.hat(art): return
	if Waffen.ist_waffe(art): nimm_waffe(art); return
	if Waffen.AUFSAETZE.has(art): anbauen(art); return
	if art in Zustand.WARM:
		if art in zustand.an: meldung("Davon trägst du schon eins."); return
		var alt := zustand.auf(Zustand.ORT[art]); if alt != &"": zustand.an.erase(alt)
		zustand.an.append(art); _traglast(); inventar.weg(art); ton("nehmen")
		if alt != &"" and not inventar.hinzu(alt): _fallen(alt, global_position + Vector3(0, 0.6, 0), Vector3.ZERO); meldung("%s passt nicht mehr in den Rucksack und liegt am Boden." % Beute.daten(alt).name)
		return
	if art == &"decke": inventar.weg(art); ton("zerlegen", -12); netz_bekommen([&"stoff", &"stoff"]); return
	if not Beute.daten(art).has("wirkung"): return
	if art in [&"powerbank", &"batterien"] and zustand.lampe >= 99.95:
		meldung("Taschenlampe voll")
		return
	var warm := welt.feuer_nah(global_position)
	behandeln(art)
	zustand.nutze(art, warm); inventar.weg(art)
	var w: Dictionary = Beute.daten(art).wirkung
	if w.has("satt"): zaehler.gegessen += 1; ton("essen", -8)
	else: ton("nehmen")
	if art == &"whisky": inventar.hinzu(&"leerflasche"); _einstecken(&"leerflasche")
	if warm and w.has("heiss"): meldung("Heiß vom Feuer. Das tut gut.")

func _traglast() -> void: inventar.max_kg = Inventar.MAX_KG + (6.0 if &"rucksack" in zustand.an else 0.0) + kr("kg")
func ausziehen(art: StringName) -> void:
	if inventar.gewicht() + Beute.daten(art).kg > (Inventar.MAX_KG + kr("kg") if art == &"rucksack" else inventar.max_kg): meldung("Dafür trägst du zu viel."); return
	zustand.an.erase(art); _traglast(); inventar.hinzu(art); ton("nehmen")

## Bekommt Dinge. Was nicht in den Rucksack passt, faellt auf den Boden.
func netz_bekommen(dinge: Array, ort := Vector3.INF) -> void:
	var rest_ := false
	for art: StringName in dinge:
		if _munition(art): continue
		if art == &"telefon": Profil.erfolg(&"telefon")
		if herkunft != &"" and art == Figuren.HERKUNFT[herkunft].andenken and zaehler.get("andenken", 0) == 0: _andenken()
		if _kleid_frei(art): zustand.an.append(art); _traglast(); inventar.geaendert.emit(); meldung("%s angezogen" % Beute.daten(art).name); continue   # wer friert, zieht es gleich an
		if inventar.hinzu(art):
			_einstecken(art); if art == trage_gleich: trage_gleich = &""; nutze(art)
			continue
		rest_ = true; _fallen(art, (global_position if ort == Vector3.INF else ort) + Vector3(randf_range(-0.3, 0.3), 0.5 + randf() * 0.4, randf_range(-0.3, 0.3)), Vector3.ZERO)
	if rest_: meldung("Rucksack voll. Der Rest liegt am Boden.")
func _andenken() -> void:
	zaehler["andenken"] = 1; offene_wahl += 1; var d: Dictionary = Figuren.HERKUNFT[herkunft]; Profil.finde_andenken(herkunft)
	hud.nachher(func() -> void: hud.zeige_text(Beute.daten(d.andenken).name, d.fund, "Dein Andenken. Du darfst dir eine zusätzliche Stärke aussuchen (%s)." % Einstellungen.taste("wahl")))
func _munition(art: StringName) -> bool:
	if not Beute.daten(art).has("patronen"): return false
	patronen[art] += Beute.daten(art).patronen; inventar.geaendert.emit(); return true

func _fallen(art: StringName, ort: Vector3, v: Vector3) -> void: Netz.bitte(Netz.runde, "fallen", [art, ort, v])

# ---- Schlafen: die Nacht vergeht schnell, sobald alle liegen ----
func schlafen(bett: Node3D) -> void:
	if schlaeft or not lebt or liegt: return
	zaehler["schlaf"] = welt.ort(global_position)[0]; schlaeft = true; bedienbar = false; velocity = Vector3.ZERO; lampe.visible = false; _bett = bett; hud.blende(1.0, 0.8)
func _schlafend(_dt: float) -> void:
	if not schlaeft: return
	hud.schlaf_uhr(welt.uhrzeit() + ("" if welt.schnell else "\nWarte auf die anderen …"))
	if Input.is_action_just_pressed("springen") and not welt.schnell: aufwachen("")
	elif zustand.waerme < 10: aufwachen("Du wachst zitternd auf. Hier ist es zu kalt.")
	elif not welt.ist_nacht() and welt.uhr() >= 7.0 and welt.uhr() < 12: aufwachen("")
func aufwachen(warum: String) -> void:
	if not schlaeft: return
	schlaeft = false; hud.blende(0.0, 0.8)
	if not hud.offen(): bedienbar = true
	if warum != "": meldung(warum)
	elif is_instance_valid(_bett) and _bett is Bauwerk and _bett.ausbau:
		zustand.gesundheit = minf(100, zustand.gesundheit + 15)
		zustand.waerme = minf(100, zustand.waerme + 20)

func zeige_koffer(k: Node) -> void:
	hud.oeffne_rucksack(k)

func netz_aufgehoben(art: StringName) -> void:
	var an_ := _kleid_frei(art); netz_bekommen([art]); ton("nehmen"); if an_: return
	meldung("%s eingesteckt" % Beute.daten(art).name if not Beute.daten(art).has("patronen") else "%d × %s" % [Beute.daten(art).patronen, Beute.daten(art).name])
func netz_gegessen(g: StringName) -> void:
	var d: Array = Kochstelle.GERICHTE[g]; var w: Dictionary = d[3]; zustand.satt = minf(zustand.satt + w.get("satt", 0) * kr("essen"), 100); zustand.waerme = minf(zustand.waerme + w.get("waerme", 0), 100); zustand.gesundheit = minf(zustand.gesundheit + w.get("gesundheit", 0) * kr("heil"), 100)
	zaehler.gegessen += 1; wohl[g] = welt.stunde + d[5]; _neu_rechnen(); ton("essen", -8); meldung("%s. %s, %d Stunden lang." % [d[0], d[6], int(d[5])])
func _wohl_pruefen() -> void:
	for g: StringName in wohl.keys(): if welt.stunde > wohl[g]: wohl.erase(g); _neu_rechnen(); meldung("%s wirkt nicht mehr." % Kochstelle.GERICHTE[g][0])
## Morgens nach einer Nacht im eigenen Lager
func _ausgeschlafen(l: Array) -> void:
	var n := l.size(); if n < 3: return
	zustand.gesundheit = minf(zustand.gesundheit + 12 * n, 100); ausdauer = 100; zaehler["gemuetlich"] = maxi(zaehler.get("gemuetlich", 0), n); Profil.gemuetlich(n)
	if n >= 5 and zaehler.get("ausgeschlafen", 0) == 0: zaehler["ausgeschlafen"] = 1; offene_wahl += 1; meldung("So gut hast du hier noch nie geschlafen. Eine Stärke mehr zum Aussuchen (%s)." % Einstellungen.taste("wahl"))
	else: meldung("Gut geschlafen. Gemütlichkeit %d von %d: %s." % [n, Welt.BEHAGLICH.size(), ", ".join(l)])
func netz_geweckt(t: String) -> void: if schlaeft: aufwachen(t)
## Ein Hund macht alles etwas besser
func gestreichelt() -> void: zustand.waerme = minf(zustand.waerme + 4, 100); ausdauer = 100; ton("streicheln", -14)
func netz_meldung(t: String) -> void: meldung(t)
func netz_ende(wie: String) -> void: hud.ende(wie)

func meldung(t: String) -> void:
	hud.meldung(t)

func ablegen(art: StringName) -> void:
	if Beute.daten(art).has("patronen"):
		if patronen[art] < Beute.daten(art).patronen: return
		patronen[art] -= Beute.daten(art).patronen
	elif not inventar.weg(art): return
	var vor := -kamera.global_basis.z
	# nicht durch eine Wand hindurch ablegen
	var frage := PhysicsRayQueryParameters3D.create(kamera.global_position, kamera.global_position + vor * 0.9, 33)
	var treffer_ := get_world_3d().direct_space_state.intersect_ray(frage)
	_fallen(art, (treffer_.position - vor * 0.3) if treffer_ else kamera.global_position + vor * 0.7 + Vector3(randf_range(-0.12, 0.12), randf_range(-0.1, 0.1), randf_range(-0.12, 0.12)), vor * 0.6)
	ton("nehmen")

# ---- Speichern ----
func merken() -> Dictionary:
	return {"leiden": leiden.duplicate(), "schmerzfrei": schmerzfrei, "inhalt": inventar.inhalt, "an": zustand.an, "satt": zustand.satt, "waerme": zustand.waerme, "gesundheit": zustand.gesundheit, "lampe": zustand.lampe, "ort": global_position, "blick": _blick, "patronen": patronen, "magazin": magazin, "guertel": guertel, "zaehler": zaehler, "lebt": lebt, "aufsaetze": aufsaetze, "gesperrt": gesperrt, "herkunft": herkunft, "staerken": staerken, "wahl": offene_wahl, "raster": raster.duplicate(), "leiste": leiste.duplicate(), "leiste_nie": _leiste_nie, "gerettet": _gerettet, "wohl": wohl, "bauziel": bauen.vorgemerkt}
func erinnern(d: Dictionary) -> void:
	leiden = d.get("leiden", {}).duplicate()
	schmerzfrei = d.get("schmerzfrei", 0.0)
	bauen.vormerken(d.get("bauziel", &""))
	herkunft = d.get("herkunft", &""); staerken = d.get("staerken", []); offene_wahl = d.get("wahl", 0); _gerettet = d.get("gerettet", 0); wohl = d.get("wohl", {}); _neu_rechnen()
	inventar.inhalt.assign(d.inhalt); zustand.an.assign(d.an); _traglast(); zustand.satt = d.satt; zustand.waerme = d.waerme; zustand.gesundheit = maxf(d.gesundheit, 20); zustand.lampe = d.lampe
	patronen.merge(d.patronen, true); magazin = d.magazin; aufsaetze = d.get("aufsaetze", {}); gesperrt = d.get("gesperrt", []); guertel.assign(d.guertel); guertel.resize(3); zaehler.merge(d.zaehler, true); raster = d.get("raster", []); _leiste_nie = d.get("leiste_nie", [])
	if d.has("leiste"): leiste = d.leiste
	else: for a: StringName in inventar.inhalt: _leiste_neu(a)
	global_position = d.ort + Vector3(0, 0.05, 0); _blick = d.blick; velocity = Vector3.ZERO; reset_physics_interpolation(); inventar.geaendert.emit()

func ton(n: String, db := -10.0, streu := 0.05) -> void:
	var t := AudioStreamPlayer.new(); t.stream = load("res://sounds/%s.wav" % n); t.volume_db = db; t.pitch_scale = randf_range(1 - streu, 1 + streu)
	if n.begins_with("schuss") or n.begins_with("schritt") or n.begins_with("blech") or n in ["hieb", "verschluss", "laden", "pumpen", "patrone", "armbrust"]:
		t.bus = Ton.raumklang(global_position)
	add_child(t); t.finished.connect(t.queue_free); t.play()
func netz_besiegt(_wer: String) -> void: zaehler.besiegt += 1

# Restdauer in Spielstunden. Alte Spielstände beginnen ohne Verletzungen.
var leiden := {}
var schmerzfrei := 0.0
var bergung := 0
var gehoben := false
var pflege_bis := 0
var gezogen := 0.0
var zugziel := Vector3.ZERO
var ruf_ab := 0
func diagnose() -> String:
	return " · ".join(leiden.keys())

func behandeln(a: StringName) -> void:
	match a:
		&"verband":
			leiden.erase("Blutung")
			leiden.erase("Verstauchung")
			if leiden.has("Bruch"): leiden["Bruch"] = minf(2, leiden["Bruch"])
		&"tabletten": schmerzfrei = 4
		&"antibiotika": leiden.erase("Infektion")

func verlauf(h: float) -> void:
	schmerzfrei = maxf(0, schmerzfrei - h)
	if zustand.waerme < 3 and not leiden.has("Erfrierung"): leiden["Erfrierung"] = 3.0
	for k in leiden.keys():
		if k == "Erfrierung" and zustand.waerme < 45: continue
		var zeit := minf(leiden[k], h)
		leiden[k] -= zeit
		if k == "Blutung" or k == "Infektion":
			zustand.gesundheit = maxf(0, zustand.gesundheit - zeit * (6 if k == "Blutung" else 1))
			if zustand.gesundheit <= 0: zustand.grund = k
		if leiden[k] <= 0:
			leiden.erase(k)
			if k == "Blutung": leiden["Infektion"] = 12.0

func netz_ziehen(p: Vector3, hoch := false) -> void:
	if liegt and global_position.distance_to(p) < 3:
		gehoben = hoch
		zugziel = p
		gezogen = 0.4 if hoch else 0.25
func netz_verband() -> void:
	behandeln(&"verband")
	zustand.gesundheit = minf(100, zustand.gesundheit + 45)
	meldung("Dein Verband wurde angelegt.")

func zusammen() -> bool:
	for f in Netz.figuren.values():
		if is_instance_valid(f) and f.lebt and not f.liegt and f.global_position.distance_to(global_position) < 2.8: return true
	return false

var tragpartner := 0
func schwer() -> bool:
	return inventar.hat(&"batterie") or inventar.hat(&"kanister")
func netz_tragen(id: int) -> void:
	tragpartner = id
	if id: meldung("Ihr tragt zusammen. Bleibt dicht beieinander.")
