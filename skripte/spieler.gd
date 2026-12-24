class_name Spieler
extends CharacterBody3D
## Ich-Perspektive: laufen, umsehen, ducken, springen, Dinge benutzen.

const GEHEN := 2.7
const RENNEN := 4.8
const SCHLEICHEN := 1.4
const SPRUNG := 3.9
const ZERLEGEN := 1.6

var inventar := Inventar.new()
var zustand := Zustand.new()
var zaehler := {"koffer": 0, "gebaut": 0, "zerlegt": 0, "gegessen": 0}
var schlaeft := false
var lebt := true
var _bett: Node3D
var _x_halten := 0.0
var _rennt := false
var welt: Welt
var bedienbar := true
var _halten := 0.0
var _begonnen := false
var _schritt := 0.0
var _hoehe := 1.68
var _schwank := 0.0
var _kopf_y := 1.68
var _blick := Vector2.ZERO
var _ziel: Node

@onready var kopf: Node3D = $Kopf
@onready var kamera: Camera3D = $Kopf/Kamera
@onready var strahl: RayCast3D = $Kopf/Kamera/Strahl
@onready var lampe: SpotLight3D = $Kopf/Lampe
@onready var form: CollisionShape3D = $Form
@onready var decke: ShapeCast3D = $Decke
@onready var hud: Node = $HUD
@onready var bauen: Bauen = $Bauen

func _ready() -> void:
	_blick = Vector2(rotation.y, 0)
	kopf.top_level = true
	add_to_group("spieler")
	welt = get_parent().get_node("Welt")
	hud.einrichten(self)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(e: InputEvent) -> void:
	if not bedienbar: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_blick -= (e as InputEventMouseMotion).screen_relative * 0.0022 * Einstellungen.maus
		_blick.y = clampf(_blick.y, -1.5, 1.5)
	elif e.is_action_pressed("lampe"):
		if inventar.hat(&"lampe"):
			ton("klick")
			if zustand.lampe <= 0: meldung("Die Batterien sind leer.")
			else: lampe.visible = not lampe.visible
		else: meldung("Du hast keine Taschenlampe. Vielleicht liegt hier irgendwo eine.")

func _process(dt: float) -> void:
	# Der Kopf haengt nicht an der Physik (60x pro Sekunde), sonst ruckelt das Umsehen
	kopf.global_position = get_global_transform_interpolated().origin + Vector3(0, _kopf_y, 0)
	kopf.rotation = Vector3(_blick.y, _blick.x, 0)
	if lampe.visible and (zustand.lampe <= 0 or not inventar.hat(&"lampe")): lampe.visible = false
	lampe.light_energy = 9.0 * (1.0 if zustand.lampe > 12 else 0.35 + 0.3 * randf())
	_benutzen(dt)

func _physics_process(dt: float) -> void:
	var r := Vector2.ZERO
	var ducken: bool = form.shape.height < 1.5
	if bedienbar:
		r = Input.get_vector("links", "rechts", "vor", "zurueck")
		ducken = Input.is_action_pressed("ducken") or (ducken and decke.is_colliding())
	elif not decke.is_colliding(): ducken = false
	rotation.y = _blick.x
	var h := 1.05 if ducken else 1.8
	form.shape.height = h; form.position.y = h / 2
	_hoehe = lerpf(_hoehe, h - 0.12, 1.0 - exp(-12 * dt))
	var tempo := SCHLEICHEN if ducken else (RENNEN if Input.is_action_pressed("rennen") and r.y < 0 else GEHEN)
	_rennt = tempo == RENNEN and r != Vector2.ZERO
	if zustand.waerme < 25 or zustand.gesundheit < 30: tempo *= 0.78
	# schweres Gepaeck bremst etwas
	tempo *= 1.0 - 0.15 * inventar.gewicht() / Inventar.MAX_KG
	var ziel := (Basis(Vector3.UP, _blick.x) * Vector3(r.x, 0, r.y)) * tempo
	var zug := 1.0 - exp(-(11.0 if is_on_floor() else 2.0) * dt)
	velocity.x = lerpf(velocity.x, ziel.x, zug)
	velocity.z = lerpf(velocity.z, ziel.z, zug)
	if not is_on_floor(): velocity.y -= 11.0 * dt
	elif bedienbar and Input.is_action_just_pressed("springen") and not ducken: velocity.y = SPRUNG
	move_and_slide()
	# herumliegende Dinge leicht wegschieben
	for i in get_slide_collision_count():
		var k := get_slide_collision(i)
		if k.get_collider() is RigidBody3D: k.get_collider().apply_impulse(-k.get_normal() * 0.05, k.get_position() - k.get_collider().global_position)
	var v := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and v > 0.4:
		_schritt += v * dt
		_schwank = lerpf(_schwank, minf(v / RENNEN, 1), 0.1)
		if _schritt > (1.45 if v < 3.2 else 1.95):
			_schritt = 0; ton("schritt%d" % randi_range(1, 4), -26.0 if ducken else (-15.0 if v < 3.2 else -10.0), 0.12)
	else: _schwank = lerpf(_schwank, 0.0, 0.1)
	var p := _schritt / (1.45 if v < 3.2 else 1.95) * PI
	_kopf_y = _hoehe - sin(p) * 0.028 * _schwank

func _benutzen(dt: float) -> void:
	var neu: Node = null
	if bedienbar and bauen.plan == &"" and strahl.is_colliding():
		var k := strahl.get_collider() as Node
		if k and k.has_method("benutzen") and not k.is_queued_for_deletion(): neu = k
	if not is_instance_valid(_ziel): _ziel = null
	if neu != _ziel: _halten = 0; _x_halten = 0; _begonnen = false
	_ziel = neu
	if bauen.plan != &"":
		hud.zeige_bau(); return
	if _ziel == null: hud.zeige_hinweis("", "", 0.0, false); return
	var eins: String = _ziel.hinweis(self); var zwei: String = _ziel.zweit(self)
	var dauer: float = _ziel.dauer()
	var anteil := _halten / dauer if dauer > 0 else 0.0
	if _x_halten > 0: anteil = _x_halten / ZERLEGEN
	hud.zeige_hinweis(eins, zwei, anteil, dauer > 0)
	# X: zerlegen
	if zwei != "" and not zwei.begins_with("!") and Input.is_action_pressed("zerlegen"):
		if _x_halten == 0: ton("zerlegen", -8)
		_x_halten += dt
		if _x_halten >= ZERLEGEN: _x_halten = 0; zaehler.zerlegt += 1; _ziel.zerlegen(self); ton("zerlegen", -5); _ziel = null
		return
	_x_halten = 0
	# E: benutzen. "!" am Anfang heisst: geht gerade nicht
	if eins == "" or (eins.begins_with("!")): _halten = 0; return
	if dauer <= 0:
		if Input.is_action_just_pressed("benutzen"): _ziel.benutzen(self)
	elif Input.is_action_pressed("benutzen"):
		if not _begonnen: _begonnen = true; _ziel.beginnt()
		_halten += dt
		if _halten >= dauer: _halten = 0; _begonnen = false; _ziel.benutzen(self)
	else: _halten = 0; _begonnen = false

# ---- Ueberleben ----
func vergehen(h: float, luft: float) -> void:
	if not lebt: return
	if schlaeft: luft += 5.0 # Unterlage und Decke
	zustand.vergehen(h, luft, schlaeft, _rennt and not schlaeft)
	if lampe.visible: zustand.lampe = maxf(zustand.lampe - 9.0 * h, 0)
	if zustand.gesundheit <= 0: lebt = false; schlaeft = false; bedienbar = false; hud.ende(false)

func nutze(art: StringName) -> void:
	if not inventar.hat(art): return
	if art in Zustand.WARM:
		if art in zustand.an: meldung("Davon trägst du schon eins."); return
		zustand.an.append(art); inventar.weg(art); ton("nehmen"); return
	if art == &"decke": inventar.weg(art); ton("zerlegen", -12); bekommen(&"stoff", global_position); bekommen(&"stoff", global_position); return
	var warm := welt.feuer_nah(global_position)
	zustand.nutze(art, warm); inventar.weg(art)
	var w: Dictionary = Beute.daten(art).wirkung
	if w.has("satt"): zaehler.gegessen += 1; ton("essen", -8)
	else: ton("nehmen")
	if warm and w.has("heiss"): meldung("Heiß vom Feuer. Das tut gut.")

func ausziehen(art: StringName) -> void:
	if not inventar.passt(art): meldung("Der Rucksack ist zu schwer dafür."); return
	zustand.an.erase(art); inventar.hinzu(art); ton("nehmen")

## Bekommt etwas. Was nicht in den Rucksack passt, faellt auf den Boden.
func bekommen(art: StringName, ort: Vector3) -> void:
	if inventar.hinzu(art): return
	_fallen(art, ort + Vector3(randf_range(-0.3, 0.3), 0.5 + randf() * 0.4, randf_range(-0.3, 0.3)))
	meldung("Rucksack voll. Der Rest liegt am Boden.")

func _fallen(art: StringName, ort: Vector3) -> Gegenstand:
	var g: Gegenstand = load("res://szenen/gegenstand.tscn").instantiate()
	g.art = art
	get_parent().add_child(g)
	g.global_position = ort
	g.rotation.y = randf() * TAU
	g.reset_physics_interpolation()
	return g

func schlafen(bett: Node3D) -> void:
	if schlaeft or not lebt: return
	schlaeft = true; bedienbar = false; velocity = Vector3.ZERO; lampe.visible = false; _bett = bett
	var bis: float = welt.stunde + fposmod(7.0 - welt.uhr(), 24.0)
	await hud.blende(1.0, 0.8)
	var warum := ""
	while schlaeft and welt.stunde < bis:
		var schritt := minf(get_process_delta_time() * 2.4, 0.1)
		welt.vergehen(minf(schritt, bis - welt.stunde + 0.001))
		hud.schlaf_uhr(welt.uhrzeit())
		if zustand.waerme < 10: warum = "Du wachst zitternd auf. Hier ist es zu kalt."; break
		await get_tree().process_frame
	if not lebt: return
	schlaeft = false
	await hud.blende(0.0, 0.8)
	if not hud.offen(): bedienbar = true
	if warum != "": meldung(warum)

func zeige_koffer(k: Node) -> void:
	hud.oeffne_rucksack(k)

func aufgehoben(art: StringName) -> void:
	ton("nehmen")
	meldung("%s eingesteckt" % Beute.daten(art).name)

func meldung(t: String) -> void:
	hud.meldung(t)

func ablegen(art: StringName) -> void:
	if not inventar.weg(art): return
	var vor := -kamera.global_basis.z
	# nicht durch eine Wand hindurch ablegen
	var frage := PhysicsRayQueryParameters3D.create(kamera.global_position, kamera.global_position + vor * 0.9, 1)
	var treffer := get_world_3d().direct_space_state.intersect_ray(frage)
	var g := _fallen(art, (treffer.position - vor * 0.3) if treffer else kamera.global_position + vor * 0.7)
	g.linear_velocity = vor * 0.6
	ton("nehmen")

func ton(n: String, db := -10.0, streu := 0.05) -> void:
	var t := AudioStreamPlayer.new(); t.stream = load("res://sounds/%s.wav" % n); t.volume_db = db; t.pitch_scale = randf_range(1 - streu, 1 + streu)
	add_child(t); t.finished.connect(t.queue_free); t.play()
