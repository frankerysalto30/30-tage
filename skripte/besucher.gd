class_name Besucher
extends StaticBody3D
## Leute, die nur ein paar Stunden da sind: der Haendler mit dem Schlitten, jemand Verirrtes, der Winker mit der Lampe.

var art: StringName
var saat := 0
var _g: Gestalt
var _licht: OmniLight3D
var _fertig := false
const VERIRRT := [
	["Studentin aus Turku", "„Ich wollte nur das Ladegerät holen. Das war vorgestern.“\n\nSie trinkt, wärmt sich die Hände und zeichnet euch etwas auf eine Bordkarte. „Der Pilot hat mir gesagt, wo er seine Teile versteckt. Ich dachte, er macht Witze.“"],
	["Vertreter für Tiefkühlkost", "„Ich verkaufe Tiefkühlkost“, sagt er und lacht, bis er husten muss. „Wissen Sie, was das Schlimmste ist? Ich habe Provision bekommen.“\n\nEr hat unterwegs mitgezählt, was wo liegt. Berufskrankheit."],
	["Großmutter mit Strickzeug", "„Na endlich. Ich habe schon gedacht, ich muss selbst gehen.“ Sie hat in drei Tagen zwei Mützen gestrickt und jedem Plünderer, der vorbeikam, die Meinung gesagt.\n\nKeiner hat ihr etwas getan. Alle hatten plötzlich Mützen."],
	["Tontechniker einer Band", "„Neun Kisten Verstärker und kein einziger Heizlüfter.“ Er hat gehört, worüber die Gruppen nachts reden, durch die Lüftungsschächte. Es war hauptsächlich Heimweh.\n\nUnd ein bisschen, wo die Flugzeugteile liegen."],
]
const TAUSCH := [
	[{&"suppe": 2}, [&"munition", &"munition"]], [{&"whisky": 1}, [&"schalldaempfer"]], [{&"schokolade": 2}, [&"leuchtpunkt"]], [{&"batterien": 2}, [&"grossmagazin"]], [{&"decke": 1, &"suppe": 1}, [&"kanister"]], [{&"whisky": 2}, [&"weste"]],
	[{&"metall": 4}, [&"machete"]], [{&"holz": 4}, [&"gas", &"gas"]], [{&"buch": 2}, [&"stiefel"]], [{&"tee": 1}, [&"verband", &"tabletten"]], [{&"powerbank": 1}, [&"fernglas"]], [{&"kekse": 2}, [&"rucksack"]], [{&"feuerzeug": 1, &"stoff": 2}, [&"molotow", &"molotow", &"molotow"]],
	[{&"tabletten": 2}, [&"patronen_jagd", &"bolzen"]], [{&"pullover": 1}, [&"tee", &"suppe", &"suppe"]], [{&"klebeband": 2}, [&"katana"]],
]
var genutzt: Array = []

func einrichten(a: StringName, d: Dictionary) -> void: art = a; saat = d.get("saat", 0)
func _ready() -> void:
	add_to_group("besucher"); add_to_group("merkbar"); set_meta("art", art); collision_layer = 9 if art == &"haendler" else 8; collision_mask = 0
	_g = Gestalt.new(); _g.modell = "mensch_pluenderer" if art != &"winker" else "mensch_arbeiter"; _g.variante = saat % 7 if art != &"winker" else 1; _g.liegt = art == &"verirrt"; add_child(_g)
	var f := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(0.8, 1.8, 0.8) if art != &"verirrt" else Vector3(1.2, 0.8, 1.9); f.shape = b; f.position.y = b.size.y / 2; add_child(f)
	if art == &"haendler":
		var s := Node3D.new(); add_child(s); s.position = Vector3(1.2, 0, 0.2); s.rotation.y = 0.3
		for q: Array in [["palette", Vector3(0, 0, 0), 0.75], ["kiste_holz", Vector3(0, 0.12, -0.1), 0.6], ["beute_rucksack", Vector3(0.1, 0.52, 0), 1.2], ["laterne", Vector3(-0.55, 0, 0.7), 0.55]]: var m: Node3D = (load("res://modelle/%s.glb" % q[0]) as PackedScene).instantiate(); s.add_child(m); m.position = q[1]; m.scale = Vector3.ONE * q[2]
	if art != &"verirrt":
		_licht = OmniLight3D.new(); _licht.light_color = Color(1.0, 0.72, 0.36); _licht.omni_range = 7.0 if art == &"haendler" else 16.0; _licht.light_energy = 1.6 if art == &"haendler" else 7.0; _licht.position = Vector3(0.7, 1.1, 0.6); _licht.light_volumetric_fog_energy = 3.0 if art == &"winker" else 0.6; add_child(_licht)
		if art == &"winker":
			var k := MeshInstance3D.new(); var ku := SphereMesh.new(); ku.radius = 0.11; ku.height = 0.22; k.mesh = ku; var st := StandardMaterial3D.new(); st.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; st.albedo_color = Color(9, 5.4, 2.0); st.disable_fog = true; k.material_override = st; k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _licht.add_child(k)
func _process(_dt: float) -> void:
	if art != &"winker" or Netz.runde == null: return
	var t := Time.get_ticks_msec() / 1000.0; _licht.position = Vector3(sin(t * 2.2) * 0.75, 1.75 + 0.25 * cos(t * 4.4), -0.3)
	var nah: Node3D = null
	for f in Netz.alle_figuren(): if f.lebt and (nah == null or f.global_position.distance_to(global_position) < nah.global_position.distance_to(global_position)): nah = f
	if nah: rotation.y = atan2(global_position.x - nah.global_position.x, global_position.z - nah.global_position.z)
	if Netz.host() and not _fertig and nah and nah.global_position.distance_to(global_position) < 9.0: _fertig = true; _verschwinde()
## Kommt jemand nah heran, ist er weg. Etwas bleibt immer zurueck
func _verschwinde() -> void:
	var e: Ereignisse = Netz.runde.ereignisse; e.winker = mini(e.winker + 1, 3); var p := global_position
	Netz.zeige("klang", [p, "heulen", 2.0, 20.0]); Netz.erzeuge("notiz", StringName("winker%d" % e.winker), p + Vector3(0, 0.03, 0), 0.4)
	for a: StringName in [[&"kanister", &"tee"], [&"kanister", &"gas"], [&"kanister", &"katana", &"munition"]][e.winker - 1]: Netz.erzeuge("ding", a, p + Vector3(randf_range(-0.7, 0.7), 0.5, randf_range(-0.7, 0.7)), randf() * TAU)
	Netz.an_alle("erfolg", [&"winker"]); if e.winker == 3: Netz.an_alle("erfolg", [&"winker3"])
	Netz.melde("Das Licht geht aus. Da ist niemand. Nur Spuren, und etwas im Schnee."); e.beende(&"winker")

func heute() -> Array:
	var z := RandomNumberGenerator.new(); z.seed = saat; var l := range(TAUSCH.size()); var aus := []
	if Netz.runde.get_node("Welt").regel("faust", false): l = l.filter(func(i: int) -> bool: return not TAUSCH[i][1].any(func(a: StringName) -> bool: return Beute.daten(a).has("patronen") or Waffen.AUFSAETZE.has(a)))
	for i in 5: aus.append(TAUSCH[l.pop_at(z.randi() % l.size())])
	return aus
func hinweis(sp: Node) -> String:
	match art:
		&"haendler": return "Mit dem Mann mit dem Schlitten handeln"
		&"verirrt": return "Versorgen   (Verbandszeug)" if sp.inventar.hat(&"verband") else ("Versorgen   (Tee)" if sp.inventar.hat(&"tee") else "!Braucht Verbandszeug oder heißen Tee")
	return ""
func zweit(_sp: Node) -> String: return ""
func dauer() -> float: return 2.5 if art == &"verirrt" else 0.0
func beginnt() -> void: Ton.ort(self, "zerlegen", -14.0)
func benutzen(sp: Node) -> void:
	if art == &"haendler": sp.hud.oeffne_haendler(self); return
	var a: StringName = &"verband" if sp.inventar.hat(&"verband") else &"tee"; if art == &"verirrt" and sp.inventar.weg(a): Netz.bitte(self, "versorge", [a])
func host_versorge(id: int, a: StringName) -> void:
	if _fertig: Netz.an(id, "bekommen", [[a]]); return
	_fertig = true; var v: Array = VERIRRT[saat % VERIRRT.size()]; var r: Node = Netz.runde
	Netz.an(id, "text", [v[0], v[1], "Die Flugzeugteile stehen jetzt auf eurem Lageplan. Dazu gibt es etwas aus der Manteltasche."]); Netz.an(id, "bekommen", [[[&"schokolade", &"munition"], [&"suppe", &"gas"], [&"muetze", &"tee"], [&"batterien", &"batterien", &"leuchtpunkt"]][saat % 4]])
	r.auftraege.spuren = true; Netz.stand(r.auftraege); Netz.an_alle("erfolg", [&"retter"]); r.ereignisse.beende(&"verirrt")
func host_tausche(id: int, i: int, gegeben: Array) -> void:
	if not gegeben.all(func(a: Variant) -> bool: return a is StringName and Beute.ARTEN.has(a)): return
	if i < 0 or i >= 5 or i in genutzt or Rucksackfenster.zaehle(gegeben) != heute()[i][0]:
		Netz.an(id, "bekommen", [gegeben])
		return
	genutzt.append(i); Netz.stand(self); Netz.an(id, "bekommen", [heute()[i][1]]); Netz.an(id, "erfolg", [&"haendler"])
func merken() -> Dictionary: return {"g": genutzt}
func erinnern(d: Dictionary) -> void: genutzt = d.g
