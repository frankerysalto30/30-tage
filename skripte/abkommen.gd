extends Node
## Die Lager handeln beim Tageswechsel. Nur der Host ändert den Ruf.
var ruf := {}
var bis := {}
var letzter_tag := 0
var hilfe := 0.0

func _ready() -> void: add_to_group("merkbar")

func merken() -> Dictionary:
	return {"ruf": ruf.duplicate(), "bis": bis.duplicate(), "tag": letzter_tag}

func erinnern(d: Dictionary) -> void:
	ruf = d.get("ruf", {}).duplicate()
	bis = d.get("bis", {}).duplicate()
	letzter_tag = d.get("tag", 0)

func ruhe(g: StringName) -> bool:
	return bis.get(g, 0.0) > get_parent().get_node("Welt").stunde

func bruch(g: StringName) -> void:
	if not ruf.has(g) and not bis.has(g):
		ruf[g] = -1
	elif ruf.get(g, 0) <= -2: return
	else: ruf[g] = -2
	if ruhe(g): Netz.melde("%s bricht das Abkommen." % Gegner.GRUPPEN[g].name)
	bis.erase(g)
	Netz.stand(self)

func helfen(g: StringName, verband: bool) -> void:
	ruf[g] = mini(3, ruf.get(g, 0) + (2 if verband else 1))
	var dauer := 24 if ruf[g] >= 1 else 6
	var w: Welt = get_parent().get_node("Welt")
	bis[g] = maxf(bis.get(g, 0.0), w.stunde + dauer)
	for wach: Gegner in get_tree().get_nodes_in_group("gegner"):
		if wach.gruppe == g: wach.beruhigen()
	Netz.melde("%s · %d Stunden Waffenruhe%s" % [Gegner.GRUPPEN[g].name, dauer, " · gibt euch Deckung" if ruf[g] >= 1 else ""])
	Netz.stand(self)

func morgens() -> void:
	var w: Welt = get_parent().get_node("Welt")
	if w.tag() <= letzter_tag: return
	letzter_tag = w.tag()
	if letzter_tag % 3 != 0: return
	for a: Kiste in get_tree().get_nodes_in_group("lager"):
		if not ruhe(a.lager) or a.inhalt.is_empty(): continue
		for b: Kiste in get_tree().get_nodes_in_group("lager"):
			if a.lager == b.lager or not ruhe(b.lager) or b.inhalt.is_empty(): continue
			for i in b.inhalt.size():
				if b.inhalt[i] == a.inhalt[0]: continue
				var ware: StringName = a.inhalt[0]
				a.inhalt[0] = b.inhalt[i]
				b.inhalt[i] = ware
				for k in [a, b]:
					k.geaendert.emit()
					Netz.stand(k)
				Netz.melde("%s und %s tauschen %s gegen %s." % [Gegner.GRUPPEN[a.lager].name, Gegner.GRUPPEN[b.lager].name, Beute.daten(ware).name, Beute.daten(a.inhalt[0]).name])
				return

func _process(dt: float) -> void:
	if not Netz.host() or ruf.is_empty() or not get_parent().laeuft or get_parent().vorbei: return
	hilfe -= dt
	if hilfe > 0: return
	hilfe = 1.0
	var leute := get_tree().get_nodes_in_group("gegner")
	for wach: Gegner in leute:
		if ruf.get(wach.gruppe, 0) < 1 or not ruhe(wach.gruppe) or not wach.frei_fuer_zug(): continue
		for feind: Gegner in leute:
			if feind.gruppe == wach.gruppe or feind.zustand != Gegner.Z.KAEMPFT or feind.friedlich() or feind.aufgegeben: continue
			if wach.global_position.distance_to(feind.global_position) > 9 or not wach.freie_sicht(feind): continue
			wach.herausfordern(feind)
			feind.herausfordern(wach)
			return
