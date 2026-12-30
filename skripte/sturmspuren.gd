extends Node3D
## Feste Plätze für Schäden und Lagerwechsel, mit dem Host gespeichert.
var stufe := 0
var besetzt := {}
var treffer: Array = []
var fenster: MeshInstance3D
var ort := Vector3.ZERO
var schnee: MeshInstance3D
var lampen: Array[Light3D] = []
var regelzeit := 0.0
var schutz: Node3D
var welt: Welt

func _ready() -> void:
	add_to_group("merkbar")
	welt = get_parent().get_node("Welt")
	for pane: MeshInstance3D in get_parent().get_node("Gates").find_children("Scheibe*", "MeshInstance3D", true, false):
		if pane.global_position.y > 2.5 and (not fenster or absf(pane.global_position.x-26) < absf(fenster.global_position.x-26)): fenster = pane
	if fenster:
		ort = fenster.global_position
		schnee = MeshInstance3D.new()
		var verwehung := SphereMesh.new()
		verwehung.material = preload("res://materialien/schnee_draussen.tres")
		schnee.mesh = verwehung
		schnee.position = Vector3(ort.x,-0.14,ort.z+0.65)
		schnee.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(schnee)
	for l: Light3D in get_tree().get_nodes_in_group("flackern"):
		if welt.ort(l.global_position - Vector3.UP*2)[0] in ["Gates","Ladenzeile"]: lampen.append(l)
	_bild()

func _process(dt: float) -> void:
	if stufe < 3: return
	regelzeit -= dt
	if regelzeit > 0: return
	regelzeit = 0.45
	var generator := false
	for g in get_tree().get_nodes_in_group("generator"):
		if g is Bauwerk and g.strom_bis > welt.stunde: generator = true
	for l in lampen:
		var kaputt := l.global_position.z < 9 or stufe >= 5
		if kaputt: l.visible = generator and welt.strom

func morgens() -> void:
	var r := get_parent()
	var phase := welt.phase()
	if phase > stufe:
		if phase >= 2 and stufe < 2 and fenster:
			Netz.zeige("klang", [ort, "glas", -6.0, 9.0])
			Netz.melde("Am Gate ist eine obere Scheibe geplatzt. Die Zugluft erreicht die Sitzreihen.")
		if phase >= 3 and stufe < 3: Netz.melde("Stromausfall an den Gates. Ein laufender Generator überbrückt den Schaden.")
		if phase >= 5 and stufe < 5: Netz.melde("Auch die Ladenzeile hängt jetzt am Notstrom.")
		stufe = phase
	if stufe >= 3:
		for k: Kiste in get_tree().get_nodes_in_group("lager"):
			if r.revier_lebt(k.lager): continue
			for gruppe in [&"arbeiter",&"gestrandete",&"security"]:
				if gruppe == k.lager or not r.revier_lebt(gruppe): continue
				var pfad := Netz.pfad(k)
				besetzt[pfad] = gruppe
				k.lager = gruppe
				for g: Gegner in get_tree().get_nodes_in_group("gegner"):
					if g.gruppe == gruppe and g.frei_fuer_zug():
						g.zum_lager(k.global_position, welt.stunde + 20)
						break
				Netz.melde("%s übernehmen ein Lager in %s." % [Gegner.GRUPPEN[gruppe].name, welt.ort(k.global_position)[0]])
				break
	_bild()
	Netz.stand(self)

func _bild() -> void:
	if fenster:
		fenster.visible = stufe < 2
		schnee.visible = stufe >= 2
		schnee.scale = Vector3(3.0, 0.6 + 0.11*stufe, 2.2 + 0.42*stufe)
	if stufe >= 3 and not schutz:
		schutz = Node3D.new()
		add_child(schutz)
		for p in [Vector3(-36,0,13), Vector3(36,0,24)]:
			var b: Node3D = preload("res://modelle/barrikade.glb").instantiate()
			b.position = p
			schutz.add_child(b)
			var k := StaticBody3D.new()
			var f := CollisionShape3D.new()
			var q := BoxShape3D.new()
			q.size = Vector3(2.4,0.92,0.46)
			f.shape = q
			f.position.y = 0.46
			k.add_child(f)
			b.add_child(k)
		get_parent().geaendert()
	for pfad in besetzt:
		var k := get_parent().get_node_or_null(pfad) as Kiste
		if k: k.lager = besetzt[pfad]

func kaelte(p: Vector3) -> float:
	if stufe < 2 or not fenster: return 0
	return (1.0 - smoothstep(1,6,p.distance_to(ort - Vector3.UP*3))) * (3 + stufe)

func spur(p: Vector3, n: Vector3) -> void:
	treffer.append([p,n])
	if treffer.size() > 60: treffer.pop_front()

func merken() -> Dictionary:
	return {"stufe":stufe,"lager":besetzt,"spuren":treffer}

func erinnern(d: Dictionary) -> void:
	stufe = d.get("stufe",0)
	besetzt = d.get("lager",{}).duplicate()
	_bild()
	var neu: Array = d.get("spuren",[])
	if treffer == neu: return
	var r := get_parent()
	for alt in r._spuren: alt.queue_free()
	r._spuren.clear()
	treffer = neu.duplicate(true)
	for x in treffer: r._loch(x[0],x[1],false)
