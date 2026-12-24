class_name Spieler
extends CharacterBody3D
## Ich-Perspektive: laufen, umsehen, ducken, springen, Dinge benutzen.

const GEHEN := 2.7
const RENNEN := 4.8
const SCHLEICHEN := 1.4
const SPRUNG := 3.9
const REICHWEITE := 2.3

var inventar := Inventar.new()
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

func _ready() -> void:
	_blick = Vector2(rotation.y, 0)
	kopf.top_level = true
	hud.einrichten(self)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(e: InputEvent) -> void:
	if not bedienbar: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_blick -= (e as InputEventMouseMotion).screen_relative * 0.0022 * Einstellungen.maus
		_blick.y = clampf(_blick.y, -1.5, 1.5)
	elif e.is_action_pressed("lampe"):
		if inventar.hat(&"lampe"):
			lampe.visible = not lampe.visible; ton("klick")
		else: meldung("Du hast keine Taschenlampe. Vielleicht liegt hier irgendwo eine.")

func _process(dt: float) -> void:
	# Der Kopf haengt nicht an der Physik (60x pro Sekunde), sonst ruckelt das Umsehen
	kopf.global_position = get_global_transform_interpolated().origin + Vector3(0, _kopf_y, 0)
	kopf.rotation = Vector3(_blick.y, _blick.x, 0)
	if lampe.visible and not inventar.hat(&"lampe"): lampe.visible = false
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
	if bedienbar and strahl.is_colliding():
		var k := strahl.get_collider() as Node
		if k and k.has_method("benutzen"): neu = k
	if neu != _ziel: _halten = 0; _begonnen = false
	_ziel = neu
	var dauer: float = _ziel.dauer() if _ziel else 0.0
	hud.zeige_hinweis(_ziel.hinweis(self) if _ziel else "", _halten / dauer if dauer > 0 else 0.0, dauer > 0)
	if _ziel == null: return
	if dauer <= 0:
		if Input.is_action_just_pressed("benutzen"): _ziel.benutzen(self)
	elif Input.is_action_pressed("benutzen"):
		if not _begonnen: _begonnen = true; _ziel.beginnt()
		_halten += dt
		if _halten >= dauer: _halten = 0; _begonnen = false; _ziel.benutzen(self)
	else: _halten = 0; _begonnen = false

func zeige_koffer(k: Node) -> void:
	hud.oeffne_rucksack(k)

func aufgehoben(art: StringName) -> void:
	ton("nehmen")
	meldung("%s eingesteckt" % Beute.daten(art).name)

func meldung(t: String) -> void:
	hud.meldung(t)

func ablegen(art: StringName) -> void:
	if not inventar.weg(art): return
	var g: Gegenstand = load("res://szenen/gegenstand.tscn").instantiate()
	g.art = art
	get_parent().add_child(g)
	var vor := -kamera.global_basis.z
	# nicht durch eine Wand hindurch ablegen
	var frage := PhysicsRayQueryParameters3D.create(kamera.global_position, kamera.global_position + vor * 0.9, 1)
	var treffer := get_world_3d().direct_space_state.intersect_ray(frage)
	g.global_position = (treffer.position - vor * 0.3) if treffer else kamera.global_position + vor * 0.7
	g.rotation.y = randf() * TAU
	g.reset_physics_interpolation()
	g.linear_velocity = vor * 0.6
	ton("nehmen")

func ton(n: String, db := -10.0, streu := 0.05) -> void:
	var t := AudioStreamPlayer.new(); t.stream = load("res://sounds/%s.wav" % n); t.volume_db = db; t.pitch_scale = randf_range(1 - streu, 1 + streu)
	add_child(t); t.finished.connect(t.queue_free); t.play()
