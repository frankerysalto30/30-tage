extends Node
## Zusammen spielen. Einer eroeffnet (Host) und entscheidet alles, was gemeinsam ist: Beute, Gebautes, Feuer, Uhr, Gegner.
## Allein gespielt laeuft derselbe Weg, nur ohne Leitung.
##
## Die drei wichtigsten Aufrufe:
##   Netz.bitte(objekt, "nimm", [..])   Figur -> Host: ruft dort objekt.host_nimm(id, ..) auf
##   Netz.stand(objekt)                 Host -> alle: schickt objekt.merken() an objekt.erinnern()
##   Netz.an(id, "bekommen", [..])      Host -> eine Figur: ruft dort netz_bekommen(..) auf

signal geaendert
signal hinweis(text: String)

const PORT := 24630
const SUCHPORT := 24631
const DATEI := "user://spielstand.dat"
const ABC := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const MAX := 4
const FORMAT := 2                # erhoehen, wenn alte Spielstaende nicht mehr zur Karte passen

var runde: Node3D                # die laufende Karte
var ich: Spieler
var namen := {}                  # id -> Name
var dabei: Array[int] = []       # Mitspieler, die fertig geladen haben (nur Host)
var figuren := {}                # id -> Mitspieler
var regeln := {}                 # Schwierigkeit, Beute, Tageslaenge, Umstand (siehe regeln.gd)
var tage := 10                   # Laenge der Runde
var offen := false               # koennen Mitspieler dazukommen?
var laden := {}                  # Spielstand, der beim Start eingelesen wird
var gesichert := {}              # Name -> Figur (Rucksack, Werte), fuer Rueckkehrer
var weg: Array[String] = []      # entfernte Dinge aus der Karte
var zaehler := 0
var code_netz := ""              # Adresse im eigenen WLAN, geht auch ganz ohne Internet
var code_raum := ""              # der Code fuer Mitspieler, ueberall gueltig (siehe treffpunkt.gd)
var internet_info := ""
var _upnp: UPNP
var _treff: Treffpunkt
var _aussen := {}                # wie dieser PC von aussen zu sehen ist
var _router_adresse := ""        # hat der Router den Port geoeffnet? Dann seine Adresse
var _loecher: Array = []         # wohin gerade angeklopft wird: [Adresse, Port, bis wann]
var _klopf_takt := 0.0
var _wach_takt := 0.0
var _versuch := 0                # zaehlt hoch, damit alte Verbindungsversuche aufhoeren
var _probiert := false
var _seit := 0
var _faden: Thread
var _suche: PacketPeerUDP
var _ruf: PacketPeerUDP
var _ruf_takt := 0.0
var _lage_takt := 0.0
var lobby := false               # alle warten im Menue zusammen auf den Start
var plan := {}                   # was der Host in der Lobby eingestellt hat: regeln, tage, stand (weiterspielen ab Tag)
var _wartet: Array[int] = []     # Mitspieler, die schneller geladen haben als der Host
var gefunden := {}               # Adresse -> Name (Spiele im selben WLAN)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(func(_id: int) -> void: pass)
	multiplayer.peer_disconnected.connect(_getrennt)
	multiplayer.connected_to_server.connect(func() -> void: _hallo.rpc_id(1, Einstellungen.name_, version()))
	multiplayer.connection_failed.connect(func() -> void: if _probiert: return; verlassen(); hinweis.emit("Keine Verbindung. Stimmt der Code, und ist das Spiel drüben offen?"))
	multiplayer.server_disconnected.connect(func() -> void: _zum_menue("Die Verbindung wurde beendet."))

func version() -> String: return str(ProjectSettings.get_setting("application/config/version", "lokal"))
func host() -> bool: return multiplayer.is_server()
func id() -> int: return multiplayer.get_unique_id()
func allein() -> bool: return not offen and host()

# ---------- Eroeffnen, beitreten, verlassen ----------
func neu(tage_: int, stand_ := {}, mit_anderen := false, regeln_ := {}) -> bool:
	if mit_anderen and not oeffnen(): return false
	var andere := []; if offen: for z: int in namen: if z != 1: andere.append(z)
	var alle := namen.duplicate(); lobby = false; _wartet.clear()
	tage = tage_; regeln = stand_.get("regeln", {}) if stand_ else regeln_; laden = stand_; gesichert = stand_.get("figuren", {}) if stand_ else {}
	_leeren(); alle[1] = Einstellungen.name_; namen = alle if andere else {1: Einstellungen.name_}
	for z: int in andere: _lade.rpc_id(z, tage, regeln, namen[z])
	get_tree().paused = false; get_tree().change_scene_to_file("res://szenen/raum.tscn")
	return true

## Lobby aufmachen: Der Code gilt sofort, gespielt wird erst, wenn der Host startet
func lobby_auf(plan_: Dictionary) -> bool:
	if not oeffnen(): return false
	lobby = true; plan = plan_; namen = {1: Einstellungen.name_}; geaendert.emit(); return true
func plane(plan_: Dictionary) -> void: plan = plan_; _lobby_an_alle()
func _lobby_an_alle() -> void:
	for z: int in namen: if z != 1: _lobby.rpc_id(z, namen, plan)
	geaendert.emit()
@rpc("authority", "reliable") func _lobby(namen_: Dictionary, plan_: Dictionary) -> void:
	var neu_ := not lobby; lobby = true; namen = namen_; plan = plan_
	if neu_ and runde != null: _ins_menue()
	geaendert.emit()
## Nach der Runde: alle zurueck in dieselbe Lobby, Code und Verbindung bleiben
func zur_lobby() -> void:
	if not host(): return
	lobby = true; plan = {"regeln": regeln, "tage": tage}; _lobby_an_alle(); _ins_menue()
func _ins_menue() -> void: _leeren(); get_tree().paused = false; get_tree().change_scene_to_file("res://szenen/menue.tscn")
func code_lesbar() -> String: return code_raum.left(4) + " " + code_raum.substr(4)

func oeffnen() -> bool:
	if offen: return true
	_aussen = Treffpunkt.von_aussen(PORT)
	var p := ENetMultiplayerPeer.new()
	if _aussen.is_empty() or p.create_server(PORT, MAX - 1) != OK:
		hinweis.emit("Port %d ist belegt. Läuft das Spiel schon einmal?" % PORT); return false
	multiplayer.multiplayer_peer = p; offen = true
	for a in IP.get_local_addresses():
		if a.count(".") == 3 and (a.begins_with("192.168.") or a.begins_with("10.") or a.begins_with("172.")): code_netz = code(a); break
	if code_netz == "":
		for a in IP.get_local_addresses(): if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."): code_netz = code(a)
	_ruf = PacketPeerUDP.new(); _ruf.set_broadcast_enabled(true); _ruf.set_dest_address("255.255.255.255", SUCHPORT)
	_seit = Time.get_ticks_msec(); internet_info = "Dein Mitspieler gibt den Code unter „Zusammen spielen“ > „Beitreten“ ein."; _router_adresse = ""
	if Treffpunkt.erlaubt(): code_raum = _neuer_code(); _treff = Treffpunkt.new(); add_child(_treff); _treff.nachricht.connect(_am_treffpunkt); _treff.oeffne(code_raum)
	if not OS.has_environment("SPIEL_TEST"): _faden = Thread.new(); _faden.start(_router)
	geaendert.emit(); return true

## Bittet den Router per UPnP, den Port durchzulassen. Dauert ein paar Sekunden, darum im Hintergrund.
func _router() -> void:
	var u := UPNP.new(); var gut := false; var adresse := ""
	if u.discover(2500, 2, "InternetGatewayDevice") == UPNP.UPNP_RESULT_SUCCESS and u.get_gateway() and u.get_gateway().is_valid_gateway():
		gut = u.add_port_mapping(PORT, PORT, "30 Tage", "UDP", 0) == UPNP.UPNP_RESULT_SUCCESS; adresse = u.query_external_address()
	_router_fertig.call_deferred(u, gut, adresse)
func _router_fertig(u: UPNP, gut: bool, adresse: String) -> void:
	if _faden: _faden.wait_to_finish(); _faden = null
	_upnp = u if gut else null
	_router_adresse = adresse if gut and adresse.is_valid_ip_address() else ""; geaendert.emit()

# ---------- Uebers Internet zusammenfinden ----------
func _neuer_code() -> String:
	var s := ""
	for b in Crypto.new().generate_random_bytes(8): s += ABC[b % 32]
	return s
func _lesbar(c: String) -> String: return c.to_upper().replace(" ", "").replace("-", "").replace("0", "Q").replace("O", "Q").replace("1", "J").replace("I", "J")
func eigene_adressen() -> Array: return Array(IP.get_local_addresses()).filter(func(a: String) -> bool: return a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254.")).slice(0, 6)
func _weg(x: Variant) -> Array:
	var t := str(x); var a := t.get_slice(":", 0); var p := int(t.get_slice(":", 1)); return [a, p] if a.count(".") == 3 and a.is_valid_ip_address() and p > 1023 and p < 65536 else []
## Host: Jemand hat den Code eingegeben. Antworten und in seine Richtung anklopfen
func _am_treffpunkt(d: Dictionary) -> void:
	if not host() or d.get("a") != "hallo" or not d.get("wege") is Array: return
	var bis := Time.get_ticks_msec() + 60000; var meine := []
	for x: Variant in (d.wege as Array).slice(0, 8):
		var q := _weg(x); if q.is_empty(): continue
		_loecher = _loecher.filter(func(l: Array) -> bool: return l[0] != q[0] or l[1] != q[1]); _loecher.append([q[0], q[1], bis])
	_loecher = _loecher.slice(-24)
	if _aussen.ip != "": meine.append("%s:%d" % [_aussen.ip, _aussen.port])
	if _router_adresse != "" and not "%s:%d" % [_router_adresse, PORT] in meine: meine.append("%s:%d" % [_router_adresse, PORT])
	_treff.sende({"a": "hier", "n": d.get("n"), "v": version(), "wege": meine, "netz": eigene_adressen().map(func(a: String) -> String: return "%s:%d" % [a, PORT])})
## Haelt die Tuer im Router offen und klopft bei denen an, die gerade dazukommen wollen
func _anklopfen(dt: float) -> void:
	var e := (multiplayer.multiplayer_peer as ENetMultiplayerPeer).host; if e == null: return
	_wach_takt -= dt
	if _wach_takt <= 0: _wach_takt = 12.0; if _aussen.get("stun", []): e.socket_send(_aussen.stun[0], _aussen.stun[1], Treffpunkt.frage())
	_klopf_takt -= dt
	if _klopf_takt <= 0 and _loecher:
		_klopf_takt = 0.2; _loecher = _loecher.filter(func(l: Array) -> bool: return l[2] > Time.get_ticks_msec())
		for l: Array in _loecher: e.socket_send(l[0], l[1], Treffpunkt.klopfen)
func treff_text() -> String:
	if _treff and not _treff.bereit() and Time.get_ticks_msec() - _seit > 12000: return "Keine Verbindung zum Internet-Treffpunkt. Im selben WLAN geht der Code darunter."
	return internet_info

func beitreten(ziel: String) -> void:
	var a := ziel.strip_edges(); _versuch += 1; _probiert = false; _treff_weg()
	if not a.is_valid_ip_address():
		if _lesbar(a).length() == 8: _ueber_treffpunkt(_lesbar(a)); return
		a = adresse_von(a)
	if a == "": hinweis.emit("Diesen Code gibt es nicht. Er hat 8 Zeichen, zum Beispiel K7QF 2MBX."); return
	var p := ENetMultiplayerPeer.new()
	if p.create_client(a, PORT) != OK: hinweis.emit("Verbindung nicht möglich."); return
	multiplayer.multiplayer_peer = p; offen = true; hinweis.emit("Verbinde …")
## Gast: den Host am Treffpunkt ansprechen, dann alle Wege zu ihm der Reihe nach versuchen
func _ueber_treffpunkt(c: String) -> void:
	var v := _versuch; hinweis.emit("Suche das Spiel …"); await get_tree().process_frame; if v != _versuch: return
	var ich_ := Treffpunkt.von_aussen(0); var hier: int = ich_.get("hier", 0); var wege := eigene_adressen().map(func(a: String) -> String: return "%s:%d" % [a, hier]); if ich_.get("ip", ""): wege.push_front("%s:%d" % [ich_.ip, ich_.port])
	var antwort := {}; var n := randi() % 1000000000; _treff = Treffpunkt.new(); add_child(_treff)
	_treff.nachricht.connect(func(d: Dictionary) -> void: if d.get("a") == "hier" and int(d.get("n", -1)) == n: antwort.merge(d, true)); _treff.oeffne(c)
	var t0 := Time.get_ticks_msec(); var naechste := 0
	while antwort.is_empty() and Time.get_ticks_msec() - t0 < 25000:
		if _treff.bereit() and Time.get_ticks_msec() > naechste: naechste = Time.get_ticks_msec() + 5000; _treff.sende({"a": "hallo", "n": n, "wege": wege})
		await get_tree().process_frame; if v != _versuch: return
	var erreicht := _treff.bereit(); _treff_weg()
	if antwort.is_empty(): hinweis.emit("Unter diesem Code ist gerade kein Spiel offen. Stimmt der Code, und läuft das Spiel drüben noch?" if erreicht else "Keine Verbindung zum Internet-Treffpunkt. Bist du online?"); return
	if antwort.get("v") != version(): hinweis.emit("Verschiedene Versionen (%s und %s). Bitte beide das Spiel über den Starter neu starten." % [antwort.get("v"), version()]); return
	var ziele: Array = antwort.get("wege", []) if antwort.get("wege") is Array else []; var nah: Array = antwort.get("netz", []) if antwort.get("netz") is Array else []
	# Gleiche Adresse nach aussen heisst: selbes WLAN, dann zuerst den kurzen Weg
	ziele = nah + ziele if ziele.any(func(x: Variant) -> bool: return str(x).get_slice(":", 0) == ich_.get("ip", "")) else ziele + nah
	for runde_ in 2:
		for x: Variant in ziele:
			var q := _weg(x); if q.is_empty(): continue
			hinweis.emit("Spiel gefunden. Verbinde …"); var p := ENetMultiplayerPeer.new(); if p.create_client(q[0], q[1], 0, 0, 0, hier) != OK: continue
			_probiert = true; multiplayer.multiplayer_peer = p; offen = true; var t1 := Time.get_ticks_msec(); var frist := 6000 if x in antwort.wege else 2500
			while p.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING and Time.get_ticks_msec() - t1 < frist:
				await get_tree().process_frame; if v != _versuch: return
			if p.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED: _probiert = false; return
			p.close(); multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new(); offen = false; await get_tree().process_frame; if v != _versuch: return
	_probiert = false; hinweis.emit("Das Spiel ist offen, aber eure Router lassen euch nicht zueinander. Versucht, dass der andere eröffnet, oder nutzt ein VPN wie Radmin VPN.")
func _treff_weg() -> void: if _treff: _treff.queue_free(); _treff = null
## Seite „Beitreten“ verlassen, bevor die Verbindung steht
func abbrechen() -> void: if _treff or _probiert: verlassen()

func verlassen() -> void:
	_versuch += 1; _probiert = false; _treff_weg(); _loecher = []; _router_adresse = ""; offen = false; code_netz = ""; code_raum = ""; internet_info = ""; suchen(false); _ruf = null
	if _upnp: _upnp.delete_port_mapping(PORT, "UDP"); _upnp = null
	if not multiplayer.multiplayer_peer is OfflineMultiplayerPeer: multiplayer.multiplayer_peer.close(); multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	lobby = false; plan = {}; _wartet.clear(); _leeren(); namen = {}
func _leeren() -> void:
	# Bis zum Szenenwechsel kann noch ein Physikschritt anstehen.
	if is_instance_valid(runde) and runde.is_inside_tree():
		runde.laeuft = false
		runde.process_mode = Node.PROCESS_MODE_DISABLED
	dabei.clear(); weg.clear(); zaehler = 0; figuren = {}; runde = null; ich = null
func _zum_menue(text: String) -> void:
	verlassen(); get_tree().paused = false; get_tree().change_scene_to_file("res://szenen/menue.tscn")
	await get_tree().process_frame; await get_tree().process_frame; hinweis.emit(text)
func zum_menue() -> void:
	if host() and ich and ich.lebt: sichern()
	_zum_menue("")
func _exit_tree() -> void:
	if _upnp: _upnp.delete_port_mapping(PORT, "UDP")
	if _faden: _faden.wait_to_finish()

# ---------- Beitrittscode: die Adresse als 7 Zeichen ----------
func code(a: String) -> String:
	var t := a.split("."); var n := 0
	for i in 4: n = n * 256 + int(t[i])
	n = (n ^ 0x5A3C96E1) * 8 + (n % 7)   # letzte Stelle prueft auf Tippfehler
	var s := ""
	for i in 7: s = ABC[n % 32] + s; n /= 32
	return s
func adresse_von(c: String) -> String:
	var n := 0; c = _lesbar(c)
	if c.length() != 7: return ""
	for z in c:
		var i := ABC.find(z)
		if i < 0: return ""
		n = n * 32 + i
	var a := (n / 8) ^ 0x5A3C96E1
	if a % 7 != n % 8 or a > 0xFFFFFFFF: return ""
	return "%d.%d.%d.%d" % [a >> 24, (a >> 16) & 255, (a >> 8) & 255, a & 255]

# ---------- Spiele im selben WLAN finden ----------
func suchen(an: bool) -> void:
	gefunden = {}
	if not an: _suche = null; return
	_suche = PacketPeerUDP.new()
	if _suche.bind(SUCHPORT) != OK: _suche = null
func _process(dt: float) -> void:
	if _wartet and host() and runde and is_instance_valid(runde) and runde.laeuft: for z: int in _wartet.duplicate(): _wartet.erase(z); _einlassen(z)
	if offen and host() and multiplayer.multiplayer_peer is ENetMultiplayerPeer: _anklopfen(dt)
	if _ruf and offen and host():
		_ruf_takt -= dt
		if _ruf_takt <= 0: _ruf_takt = 1.5; _ruf.put_packet(("30TAGE|%s|%s" % [version(), Einstellungen.name_]).to_utf8_buffer())
	if _suche:
		while _suche.get_available_packet_count() > 0:
			var t := _suche.get_packet().get_string_from_utf8().split("|"); var a := _suche.get_packet_ip()
			if t.size() == 3 and t[0] == "30TAGE" and not gefunden.has(a): gefunden[a] = t[2].left(16); geaendert.emit()
	if offen and ich and is_instance_valid(ich):
		_lage_takt -= dt
		if _lage_takt <= 0:
			_lage_takt = 0.05
			if host():
				for z in dabei: _lage.rpc_id(z, 1, ich.lage())
			elif multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED: _lage_an_host.rpc_id(1, ich.lage())

# ---------- Dazukommen ----------
@rpc("any_peer", "reliable") func _hallo(name_: String, v: String) -> void:
	var z := multiplayer.get_remote_sender_id()
	if v != version(): _abgelehnt.rpc_id(z, "Verschiedene Versionen (%s und %s). Bitte beide das Spiel über den Starter neu starten." % [version(), v]); return
	name_ = name_.strip_edges().left(16)
	while name_ in namen.values() or name_ == "": name_ += "2"
	namen[z] = name_
	if lobby: _lobby_an_alle()
	else: _lade.rpc_id(z, tage, regeln, name_)
@rpc("authority", "reliable") func _abgelehnt(t: String) -> void: verlassen(); hinweis.emit(t)
@rpc("authority", "reliable") func _lade(tage_: int, regeln_: Dictionary, _name: String) -> void:
	lobby = false; _leeren(); tage = tage_; regeln = regeln_; laden = {}; get_tree().paused = false; get_tree().change_scene_to_file("res://szenen/raum.tscn")
## Die Karte ist geladen. Als Gast jetzt den Stand vom Host holen.
func bereit(r: Node3D, sp: Spieler) -> void:
	runde = r; ich = sp
	if not host(): _bereit.rpc_id(1)
@rpc("any_peer", "reliable") func _bereit() -> void:
	var z := multiplayer.get_remote_sender_id()
	if namen.has(z) and not lobby and not z in _wartet: _wartet.append(z)
## Erst wenn die Karte des Hosts selbst fertig ist, bekommen die Mitspieler ihren Stand
func _einlassen(z: int) -> void:
	if not namen.has(z): return
	_schnappschuss.rpc_id(z, schnappschuss(), namen, gesichert.get(namen[z], {}))
	dabei.append(z)
	for a in dabei: _wer.rpc_id(a, namen)
	_wer(namen); melde("%s ist dabei." % namen[z])
@rpc("authority", "reliable") func _schnappschuss(s: Dictionary, namen_: Dictionary, figur: Dictionary) -> void:
	if runde == null: return
	namen = namen_; einlesen(s); runde.get_node("Welt").regeln_lesen(); if figur: ich.erinnern(figur)
	else: ich.beginne()
	geaendert.emit()
@rpc("authority", "reliable") func _wer(n: Dictionary) -> void:
	namen = n
	for z: int in figuren.keys():
		if not namen.has(z): figuren[z].queue_free(); figuren.erase(z)
	for z: int in namen:
		if z != id() and not figuren.has(z) and (z == 1 or not host() or z in dabei):
			var m := Mitspieler.new(); m.id = z; m.name = "Mitspieler%d" % z; m.bezeichnung = namen[z]; runde.add_child(m); figuren[z] = m
	geaendert.emit()
func _getrennt(z: int) -> void:
	if not host() or not namen.has(z): return
	if figuren.has(z): gesichert[namen[z]] = figuren[z].letzter_stand; 
	var n: String = namen[z]; namen.erase(z); dabei.erase(z); _wartet.erase(z)
	if lobby: _lobby_an_alle(); return
	melde("%s ist weg." % n); _wer(namen)
	for a in dabei: _wer.rpc_id(a, namen)

# ---------- Lage der Figuren, 20-mal pro Sekunde ----------
@rpc("any_peer", "unreliable_ordered") func _lage_an_host(l: Array) -> void:
	var z := multiplayer.get_remote_sender_id(); _lage(z, l)
	for a in dabei: if a != z: _lage.rpc_id(a, z, l)
@rpc("authority", "unreliable_ordered") func _lage(z: int, l: Array) -> void:
	if figuren.has(z) and is_instance_valid(figuren[z]): figuren[z].lage(l)
## Wo sind alle lebenden Figuren? (fuer Gegner, Feuer, Schlafen)
func alle_figuren() -> Array[Node3D]:
	var a: Array[Node3D] = []
	if ich and is_instance_valid(ich): a.append(ich)
	for m: Mitspieler in figuren.values(): if is_instance_valid(m): a.append(m)
	return a

# ---------- Gemeinsame Dinge ----------
func _knoten(pfad: String) -> Node: return runde.get_node_or_null(NodePath(pfad)) if runde and is_instance_valid(runde) else null
func pfad(n: Node) -> String: return str(runde.get_path_to(n))
func bitte(objekt: Node, was: String, daten := []) -> void:
	if host(): objekt.callv("host_" + was, [id()] + daten)
	else: _bitte.rpc_id(1, pfad(objekt), was, daten)
@rpc("any_peer", "reliable") func _bitte(p: String, was: String, daten: Array) -> void:
	var k := _knoten(p)
	if k and not k.is_queued_for_deletion() and k.has_method("host_" + was): k.callv("host_" + was, [multiplayer.get_remote_sender_id()] + daten)
	elif was == "tausche" and daten.size() >= 2: an(multiplayer.get_remote_sender_id(), "bekommen", [daten[1]])
	elif was == "schuss_legen": an(multiplayer.get_remote_sender_id(), "schuss_zurueck", daten)
	elif was == "einlagern": an(multiplayer.get_remote_sender_id(), "bekommen", [daten[0]])
	elif was in ["lege", "nachlegen"]: an(multiplayer.get_remote_sender_id(), "bekommen", [[daten[0]]])  # Ziel ist weg: Ding zurueck
func stand(objekt: Node) -> void:
	if not host() or dabei.is_empty(): return
	for z in dabei: _stand.rpc_id(z, pfad(objekt), objekt.merken())
@rpc("authority", "reliable") func _stand(p: String, d: Dictionary) -> void:
	var k := _knoten(p); if k: k.erinnern(d)
func an(z: int, was: String, daten := []) -> void:
	if z == id():
		if ich: ich.callv("netz_" + was, daten)
	elif z in dabei: _an.rpc_id(z, was, daten)
@rpc("authority", "reliable") func _an(was: String, daten: Array) -> void:
	if ich and ich.has_method("netz_" + was): ich.callv("netz_" + was, daten)
func an_alle(was: String, daten := []) -> void:
	an(id(), was, daten); for z in dabei: an(z, was, daten)
func melde_von(_sp: Node, t: String) -> void:
	if host(): melde(t % namen.get(1, ""))
	else: _melde_von.rpc_id(1, t)
@rpc("any_peer", "reliable") func _melde_von(t: String) -> void: melde(t % namen.get(multiplayer.get_remote_sender_id(), ""))
func melde(t: String) -> void: an_alle("meldung", [t])
## Kurze Ereignisse zum Sehen und Hoeren (Schuesse, Schlaege, Geraeusche). Kommt von jedem, geht an alle anderen.
func zeige(was: String, daten := [], auch_ich := true) -> void:
	if auch_ich and runde: runde.callv("zeige_" + was, daten)
	if host(): for z in dabei: _zeige.rpc_id(z, was, daten)
	elif offen: _zeige.rpc_id(1, was, daten)
@rpc("any_peer", "reliable") func _zeige(was: String, daten: Array) -> void:
	if runde and runde.has_method("zeige_" + was): runde.callv("zeige_" + was, daten)
	if host(): var v := multiplayer.get_remote_sender_id(); for z in dabei: if z != v: _zeige.rpc_id(z, was, daten)

func entferne(n: Node) -> void:
	if not host() or n.is_queued_for_deletion(): return
	var p := pfad(n)
	if not p.begins_with("Dynamik/"): weg.append(p)
	_weg_damit(n); for z in dabei: _entferne.rpc_id(z, p)
@rpc("authority", "reliable") func _entferne(p: String) -> void:
	var k := _knoten(p); if k: _weg_damit(k)
## Was auf dem Ding lag, faellt danach zu Boden (raum.gd)
func _weg_damit(n: Node) -> void:
	if n is Node3D and not n is Gegenstand and not n is Gegner: runde.nachrutschen(n.global_position)
	n.queue_free()
## Neues Ding in der Welt. typ: ding, bau, leiche ... (siehe raum.gd: dyn)
func erzeuge(typ: String, art: StringName, ort: Vector3, dreh := 0.0, extra := {}) -> Node:
	zaehler += 1; var n := "d%d" % zaehler
	for z in dabei: _erzeuge.rpc_id(z, n, typ, art, ort, dreh, extra)
	return _erzeuge(n, typ, art, ort, dreh, extra)
@rpc("authority", "reliable") func _erzeuge(n: String, typ: String, art: StringName, ort: Vector3, dreh: float, extra: Dictionary) -> Node:
	if runde == null: return null
	var k: Node3D = runde.dyn(typ, art, extra); k.name = n; k.set_meta("dyn", [typ, art, extra]); k.position = ort; k.rotation.y = dreh
	runde.get_node("Dynamik").add_child(k); return k

# ---------- Spielstand: derselbe fuer Dazukommen und Speichern ----------
func schnappschuss() -> Dictionary:
	var d := []; var s := {}
	for k: Node3D in runde.get_node("Dynamik").get_children():
		if not k.is_queued_for_deletion() and k.has_meta("dyn"): d.append([str(k.name)] + k.get_meta("dyn") + [k.position, k.rotation.y])
	for k in get_tree().get_nodes_in_group("merkbar"): if not k.is_queued_for_deletion(): s[pfad(k)] = k.merken()
	return {"weg": weg, "dyn": d, "stand": s, "zaehler": zaehler, "tage": tage, "regeln": regeln}
func einlesen(s: Dictionary) -> void:
	weg.assign(s.weg); zaehler = s.zaehler; tage = s.tage
	for p in weg: var k := _knoten(p); if k: runde.nachrutschen(k.global_position); k.get_parent().remove_child(k); k.queue_free()
	for k in runde.get_node("Dynamik").get_children(): runde.get_node("Dynamik").remove_child(k); k.queue_free()
	for d: Array in s.dyn: _erzeuge(d[0], d[1], d[2], d[4], d[5], d[3])
	for p: String in s.stand: var k := _knoten(p); if k: k.erinnern(s.stand[p])

func sichern() -> void:
	if not host() or runde == null: return
	gesichert[namen.get(1, "")] = ich.merken()
	for z: int in figuren: if namen.has(z) and is_instance_valid(figuren[z]) and figuren[z].letzter_stand: gesichert[namen[z]] = figuren[z].letzter_stand
	var s := schnappschuss(); s["zeitplan"] = runde.zeitplan(); s["figuren"] = gesichert; s["host"] = namen.get(1, ""); s["format"] = FORMAT
	var f := FileAccess.open(DATEI + ".neu", FileAccess.WRITE)
	if f == null:
		melde("Spielstand kann nicht geschrieben werden.")
		return
	f.store_var(s)
	f.flush()
	var fehler := f.get_error()
	f.close()
	if fehler != OK or _lesen(DATEI + ".neu").is_empty():
		melde("Speichern fehlgeschlagen. Der letzte Spielstand bleibt bestehen.")
		return
	if not _lesen(DATEI).is_empty():
		if DirAccess.copy_absolute(DATEI, DATEI + ".vorher") != OK:
			melde("Sicherungskopie fehlgeschlagen. Bitte freien Speicher prüfen.")
			return
	if DirAccess.rename_absolute(DATEI + ".neu", DATEI) != OK:
		melde("Spielstand konnte nicht ersetzt werden.")
var aus_kopie := false
func spielstand() -> Dictionary:
	aus_kopie = false
	var jetzt := _lesen(DATEI)
	if not jetzt.is_empty(): return jetzt
	var kopie := _lesen(DATEI + ".vorher")
	aus_kopie = not kopie.is_empty()
	return kopie

func _lesen(pfad_: String) -> Dictionary:
	var f := FileAccess.open(pfad_, FileAccess.READ)
	if f == null: return {}
	if f.get_length() < 8: return {}
	var s: Variant = f.get_var()
	if not s is Dictionary or s.get("format", 0) != FORMAT: return {}
	if not s.has_all(["stand","dyn","weg","tage","figuren","host","zaehler"]): return {}
	if not s.stand is Dictionary or not s.stand.get("Welt") is Dictionary or not s.stand.Welt.has("stunde"): return {}
	return s
func loeschen() -> void:
	for datei in [DATEI, DATEI + ".vorher", DATEI + ".neu"]:
		if FileAccess.file_exists(datei): DirAccess.remove_absolute(datei)
## Gaeste schicken ihren Rucksack regelmaessig, damit der Host ihn mitspeichern kann
@rpc("any_peer", "reliable") func _figurstand(d: Dictionary) -> void:
	var z := multiplayer.get_remote_sender_id(); if figuren.has(z): figuren[z].letzter_stand = d
func figurstand() -> void:
	if not host() and offen: _figurstand.rpc_id(1, ich.merken())
