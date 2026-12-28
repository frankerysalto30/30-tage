class_name Treffpunkt
extends Node
## Bringt zwei Spiele uebers Internet zusammen, ohne dass jemand den Router einstellt.
## Beide fragen einen STUN-Server, unter welcher Adresse sie von aussen zu sehen sind. Diese Adressen tauschen sie
## verschluesselt ueber einen oeffentlichen Nachrichtendienst aus (ntfy). Thema und Schluessel ergeben sich aus dem Code.
## Danach schicken beide gleichzeitig Pakete zueinander: So laesst jeder Router die Antwort des anderen durch.

signal nachricht(d: Dictionary)
const DIENSTE := ["https://ntfy.sh", "https://ntfy.envs.net", "https://ntfy.adminforge.de"]
const STUN := ["stun.l.google.com:19302", "stun.cloudflare.com:3478"]
const KENNUNG := "30Tage-Spiel"
## So ein Paket oeffnet nur den Weg. ENet erkennt es als ungueltig und wirft es weg
static var klopfen := PackedByteArray([1, 1, 0, 0, 0, 0, 0, 0])
var _thema := ""
var _schluessel := PackedByteArray()
var _pruefschluessel := PackedByteArray()
var _stroeme: Array[Dictionary] = []

static func _liste(umgebung: String, sonst: Array) -> Array: return Array(OS.get_environment(umgebung).split(",")) if OS.has_environment(umgebung) else sonst
## In Tests nur mit nachgebauten Diensten
static func erlaubt() -> bool: return not OS.has_environment("SPIEL_TEST") or OS.has_environment("SPIEL_TREFF")

func oeffne(code: String) -> void:
	_thema = "t30" + ("thema|" + code).sha256_text().left(40); _schluessel = ("schluessel|" + code).sha256_buffer(); _pruefschluessel = ("pruefen|" + code).sha256_buffer()
	for u: String in _liste("SPIEL_TREFF", DIENSTE): _stroeme.append({"url": u, "http": null, "warte": 0.0, "an": false, "rest": PackedByteArray(), "still": 0.0})
func bereit() -> bool: return _stroeme.any(func(s: Dictionary) -> bool: return s.an)

# ---------- Zuhoeren: eine offene Leitung je Dienst ----------
func _process(dt: float) -> void:
	for s in _stroeme:
		if s.http == null:
			s.warte -= dt; if s.warte > 0: continue
			var u: String = s.url; var tls := u.begins_with("https://"); var h := u.get_slice("://", 1); var k := HTTPClient.new(); s.rest = PackedByteArray(); s.still = 0.0; s["gefragt"] = false
			if k.connect_to_host(h.get_slice(":", 0), int(h.get_slice(":", 1)) if ":" in h else (443 if tls else 80), TLSOptions.client() if tls else null) != OK: s.warte = 5.0; continue
			s.http = k
		var c: HTTPClient = s.http; c.poll(); s.still += dt
		match c.get_status():
			HTTPClient.STATUS_RESOLVING, HTTPClient.STATUS_CONNECTING, HTTPClient.STATUS_REQUESTING: if s.still > 15: _neu(s, 3.0)
			HTTPClient.STATUS_CONNECTED:
				if s.gefragt or c.request(HTTPClient.METHOD_GET, "/%s/json" % _thema, ["User-Agent: " + KENNUNG]) != OK: _neu(s, 20.0)
				s.gefragt = true
			HTTPClient.STATUS_BODY:
				if c.get_response_code() != 200: _neu(s, 30.0); continue
				var b := c.read_response_body_chunk(); if b.is_empty():
					if s.still > 100: _neu(s, 1.0)   # sonst kommt mindestens alle 45 Sekunden ein Lebenszeichen
					continue
				s.still = 0.0; s.rest.append_array(b); var ende: int = s.rest.rfind(10); if ende < 0: continue
				var t: String = s.rest.slice(0, ende).get_string_from_utf8(); s.rest = s.rest.slice(ende + 1)
				for z in t.split("\n", false): _zeile(s, z)
			_: _neu(s, 4.0)
func _neu(s: Dictionary, warte: float) -> void: s.http.close(); s.http = null; s.an = false; s.warte = warte
func _zeile(s: Dictionary, z: String) -> void:
	var d: Variant = JSON.parse_string(z); if not d is Dictionary: return
	if d.get("event", "") == "open": s.an = true
	elif d.get("event", "") == "message": var n := _auf(str(d.get("message", ""))); if n: nachricht.emit(n)

func sende(d: Dictionary) -> void:
	var t := _zu(d)
	for s in _stroeme:
		var r := HTTPRequest.new(); r.timeout = 8.0; add_child(r); r.request_completed.connect(func(_a: int, _b: int, _c: PackedStringArray, _d: PackedByteArray) -> void: r.queue_free())
		if r.request("%s/%s" % [s.url, _thema], ["User-Agent: " + KENNUNG, "Cache: no", "Firebase: no"], HTTPClient.METHOD_POST, t) != OK: r.queue_free()

# ---------- Verschluesseln: der Dienst sieht nur Zeichensalat ----------
func _zu(d: Dictionary) -> String:
	var b := JSON.stringify(d).to_utf8_buffer(); var f := 16 - b.size() % 16
	for i in f: b.append(f)
	var iv := Crypto.new().generate_random_bytes(16); var a := AESContext.new(); a.start(AESContext.MODE_CBC_ENCRYPT, _schluessel, iv); var g := iv + a.update(b); a.finish()
	return Marshalls.raw_to_base64(g + Crypto.new().hmac_digest(HashingContext.HASH_SHA256, _pruefschluessel, g))
func _auf(t: String) -> Dictionary:
	if t.length() > 4000 or t.length() < 80: return {}
	var g := Marshalls.base64_to_raw(t); var n := g.size() - 32; if n < 32 or n % 16 != 0: return {}
	if not Crypto.new().constant_time_compare(Crypto.new().hmac_digest(HashingContext.HASH_SHA256, _pruefschluessel, g.slice(0, n)), g.slice(n)): return {}
	var a := AESContext.new(); a.start(AESContext.MODE_CBC_DECRYPT, _schluessel, g.slice(0, 16)); var b := a.update(g.slice(16, n)); a.finish()
	var d: Variant = JSON.parse_string(b.slice(0, b.size() - b[-1]).get_string_from_utf8()); return d if d is Dictionary else {}

# ---------- Wie sieht man mich von aussen? ----------
static var _namen := {}
## Namen der STUN-Server schon im Menue aufloesen, dann geht es nachher sofort
static func vorbereiten() -> void:
	if not erlaubt(): return
	for s: String in _liste("SPIEL_STUN", STUN): var h := s.get_slice(":", 0); if not h.is_valid_ip_address() and not _namen.has(h): _namen[h] = IP.resolve_hostname_queue_item(h, IP.TYPE_IPV4)
static func _ip(h: String) -> String:
	if h.is_valid_ip_address(): return h
	if _namen.get(h, IP.RESOLVER_INVALID_ID) == IP.RESOLVER_INVALID_ID: return ""
	match IP.get_resolve_item_status(_namen[h]):
		IP.RESOLVER_STATUS_DONE: return IP.get_resolve_item_address(_namen[h])
		IP.RESOLVER_STATUS_ERROR: IP.erase_resolve_item(_namen[h]); _namen.erase(h)
	return ""
static func frage() -> PackedByteArray: return PackedByteArray([0, 1, 0, 0, 0x21, 0x12, 0xA4, 0x42]) + Crypto.new().generate_random_bytes(12)
## Fragt vom Anschluss port aus (0 = irgendeiner). Wartet hoechstens gut eine Sekunde.
## Ergebnis: ip und port von aussen ("" = keine Antwort), hier = eigener Anschluss, stun = Server, der geantwortet hat; leer = Anschluss belegt
static func von_aussen(port: int) -> Dictionary:
	var u := PacketPeerUDP.new(); if u.bind(port, "0.0.0.0") != OK: return {}
	var e := {"ip": "", "port": 0, "hier": u.get_local_port(), "stun": []}; if not erlaubt(): u.close(); return e
	vorbereiten(); var f := frage(); var t0 := Time.get_ticks_msec(); var zuletzt := -999; var wege := {}
	while Time.get_ticks_msec() - t0 < 1300 and e.ip == "":
		if Time.get_ticks_msec() - zuletzt > 250:
			zuletzt = Time.get_ticks_msec()
			for s: String in _liste("SPIEL_STUN", STUN): var ip := _ip(s.get_slice(":", 0)); if ip != "": u.set_dest_address(ip, int(s.get_slice(":", 1))); u.put_packet(f); wege[ip] = int(s.get_slice(":", 1))
		while u.get_available_packet_count() > 0 and e.ip == "":
			var p := u.get_packet(); var von := u.get_packet_ip(); if p.size() < 20 or p[0] != 1 or p[1] != 1 or p.slice(4, 20) != f.slice(4): continue
			var i := 20
			while i + 4 <= p.size():
				var art := p[i] * 256 + p[i + 1]; var n := p[i + 2] * 256 + p[i + 3]
				if art == 0x20 and n >= 8 and i + 12 <= p.size() and p[i + 5] == 1:
					e.port = (p[i + 6] * 256 + p[i + 7]) ^ 0x2112; e.ip = "%d.%d.%d.%d" % [p[i + 8] ^ 0x21, p[i + 9] ^ 0x12, p[i + 10] ^ 0xA4, p[i + 11] ^ 0x42]; e.stun = [von, wege.get(von, 3478)]
				i += 4 + n + (4 - n % 4) % 4
		OS.delay_msec(4)
	u.close(); return e
