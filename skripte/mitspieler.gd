class_name Mitspieler
extends StaticBody3D
## Die Figur eines anderen Spielers, so wie man sie von aussen sieht. Bekommt ihre Lage 20-mal pro Sekunde.

var schwer := false
var arbeit := ""
var oben := false
var auftrag := ""
var kleid := -1
var id := 0
var bezeichnung := ""
var letzter_stand := {}
var last: float:                 # Gewicht im Rucksack, zaehlt beim Abflug
	get: return letzter_stand.get("inhalt", []).reduce(func(s: float, a: StringName) -> float: return s + Beute.daten(a).kg, 0.0)
var liegt := false
var rest := 0
var hilft := 0
var fortschritt := 0
var lebt := true
var schlaeft := false
var laut := 0.0                 # Hoerweite der letzten Schritte, fuer Gegner
var ducken := false
var lampe_an := false
var tempo := Vector3.ZERO
var _ziel := Vector3.ZERO
var _dreh := 0.0
var _neu := true
var _g: Gestalt
var _schild: Label3D
var _form: CollisionShape3D
var _schritt := 0.0

func _ready() -> void:
	add_to_group("mitspieler")
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	collision_layer = 4; collision_mask = 0
	_g = Gestalt.new(); _g.modell = "mensch_spieler"; _g.variante = Netz.namen.keys().find(id); add_child(_g)
	_form = CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = 0.32; k.height = 1.8; _form.shape = k; _form.position.y = 0.9; add_child(_form)
	_schild = Label3D.new(); _schild.text = bezeichnung; _schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED; _schild.font = load("res://schriften/Inter-Medium.otf"); _schild.font_size = 40; _schild.pixel_size = 0.0026; _schild.outline_size = 10; _schild.modulate = Color(0.92, 0.92, 0.88, 0.85); _schild.position.y = 2.05; add_child(_schild)

func lage(l: Array) -> void:
	_ziel = l[0]; _dreh = l[1].x; _g.neigung = l[1].y; tempo = l[2]; _g.tempo = l[2]
	var f: int = l[3]; ducken = f & 1; liegt = f & 2; schlaeft = f & 4; lebt = not (f & 8); lampe_an = f & 16; _g.zielen = f & 32; _g.verletzt = (f & 64) != 0
	# Optionale Werte, ältere Mitspieler senden nur fünf Felder.
	rest = clampi(int(l[5]), 0, int(Spieler.VERBLUTEN)) if liegt and l.size() > 5 else 0
	hilft = int(l[6]) if lebt and not liegt and l.size() >= 8 else 0
	fortschritt = clampi(int(l[7]), 0, 100) if hilft else 0
	schwer = (f & 1024) != 0
	_g.gepaeck((f & 2048) != 0)
	oben = liegt and (f & 4096) != 0
	arbeit = str(l[9]).left(240) if l.size() > 9 else ""
	_g.verband = fortschritt / 100.0 if hilft else (0.55 if f & 24576 else 0.0)
	auftrag = str(l[8]).left(110) if l.size() > 8 else ""
	if kleid != (f & 896):
		kleid = f & 896
		Gestalt.faerbe(_g._sk, _g.modell, _g.variante, {"jacke": Color("394b41") if f & 512 else (Color("914930") if f & 128 else Color("495468")), "muetze": Color("ab753d") if f & 256 else Color("2a2a2b")})
	_g.liegt = liegt; _g.schlaeft = schlaeft; _g.tot = not lebt; _g.waffe(l[4])
	# Wer am Boden liegt, kann angesprochen werden (Ebene 8 = nur benutzbar)
	collision_layer = 12 if liegt and lebt else (12 if lebt and not schlaeft else 0); visible = lebt
	var h := 0.5 if liegt else 1.8; (_form.shape as CapsuleShape3D).height = maxf(h, 0.65); _form.position.y = maxf(h, 0.65) / 2
	if _neu: _neu = false; global_position = _ziel; rotation.y = _dreh

func _process(dt: float) -> void:
	if _neu: return
	if global_position.distance_to(_ziel) > 4.0: global_position = _ziel
	global_position = global_position.lerp(_ziel, 1 - exp(-14 * dt)); rotation.y = lerp_angle(rotation.y, _dreh, 1 - exp(-16 * dt))
	_g.ducken = move_toward(_g.ducken, 1.0 if ducken or hilft else 0.0, dt * 5); _g.lampe(lampe_an)
	_g.position.y = move_toward(_g.position.y, 0.9 if oben else 0.0, dt * 3)
	_form.position.y = (0.325 + _g.position.y) if liegt else 0.9
	_schild.position.y = 0.92 + _g.position.y if liegt else 2.05
	_schild.text = bezeichnung + ("  ·  %d s" % rest if rest > 0 else "  (am Boden)") if liegt else bezeichnung + ("  (schläft)" if schlaeft else "")
	if not liegt and auftrag != "" and is_instance_valid(Netz.ich) and Netz.ich.global_position.distance_to(global_position) < 6: _schild.text += "\n" + auftrag
	_schild.modulate = Color(1.0, 0.45, 0.35) if liegt else Color(0.92, 0.92, 0.88, 0.85)
	var v := tempo.length(); laut = 0.0 if v < 0.5 else (2.0 if ducken else (12.0 if v > 4.2 else 6.0))
	_schritt += v * dt
	if v > 0.5 and _schritt > (1.45 if v < 3.2 else 1.95):
		_schritt = 0; Ton.ort(self, Ton.schritt(global_position), -22.0 if ducken else (-8.0 if v < 3.2 else -3.0), 0.12)

func schlag(dauer: float) -> void: _g.schlag(dauer)
func rueckstoss() -> void: _g.rueckstoss()
func treffer() -> void: _g.treffer()
func muendung() -> Vector3: return _g.muendung()

# ---- Aufhelfen ----
func hinweis(_sp: Node) -> String: return "%s aufhelfen" % bezeichnung if liegt else ""
func dauer() -> float: return 4.0
func beginnt() -> void: pass
func zweit(_sp: Node) -> String: return ""
func benutzen(sp: Node) -> void:
	if liegt: Netz.bitte(Netz.runde, "aufhelfen", [id]); sp.ton("nehmen")

func zusatz(sp: Node) -> String:
	if liegt: return "Bergen · zum Tragen halten"
	if sp.in_hand == &"" and sp.tragpartner == id: return "Loslassen"
	if sp.in_hand == &"" and schwer: return "Mittragen"
	if sp.in_hand == &"verband": return "Verbinden"
	if sp.in_hand == &"" or Beute.daten(sp.in_hand).has("patronen"): return ""
	return Beute.daten(sp.in_hand).name + " übergeben"
func aendern(sp: Node) -> void:
	if liegt: return
	if sp.in_hand == &"" and (schwer or sp.tragpartner == id):
		Netz.bitte(Netz.runde, "tragen", [id, sp.tragpartner != id])
		return
	if not sp.inventar.hat(sp.in_hand): return
	var a: StringName = sp.in_hand
	if a == &"verband":
		sp.haende.pflege = true
		sp.haende.aktion = 1.0
		sp.pflege_bis = Time.get_ticks_msec() + 850
	sp.inventar.weg(a)
	Netz.bitte(Netz.runde, "reichen", [id, a])
