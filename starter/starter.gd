extends Control
## Holt beim Start die neueste Version von GitHub und startet dann das Spiel.
## version.json nennt Dateien mit Groesse und SHA-256. Geladen wird nur, was sich geaendert hat.
## Ohne Internet startet die zuletzt geladene Version.

const QUELLE := "https://github.com/frankerysalto30/30-tage/releases/latest/download/"
const EXE := "30TageSpiel.exe"
const PCK := "30TageSpiel.pck"
const ERLAUBT := [EXE, PCK]

var quelle := QUELLE
var ordner := ""
var _status: Label
var _klein: Label
var _balken: ProgressBar
var _knoepfe: HBoxContainer
var _http: HTTPRequest
var _soll := 0

func _ready() -> void:
	# Nur fuer Tests: andere Quelle
	if OS.has_environment("STARTER_QUELLE") and OS.has_feature("editor"): quelle = OS.get_environment("STARTER_QUELLE")
	ordner = OS.get_user_data_dir().path_join("spiel")
	DirAccess.make_dir_recursive_absolute(ordner)
	_oberflaeche(); _http = HTTPRequest.new(); _http.use_threads = true; add_child(_http)
	_los()

func _oberflaeche() -> void:
	RenderingServer.set_default_clear_color(Color(0.03, 0.037, 0.045))
	var t := Theme.new(); t.default_font = load("res://Inter-Medium.otf"); t.default_font_size = 20; theme = t
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 40); v.add_theme_constant_override("separation", 14); add_child(v)
	var n := Label.new(); n.text = "30 Tage"; n.add_theme_font_size_override("font_size", 42); v.add_child(n)
	_status = Label.new(); _status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(_status)
	_balken = ProgressBar.new(); _balken.show_percentage = false; _balken.custom_minimum_size.y = 8; _balken.visible = false; v.add_child(_balken)
	var a := StyleBoxFlat.new(); a.bg_color = Color(1, 1, 1, 0.1); var b := StyleBoxFlat.new(); b.bg_color = Color(0.93, 0.72, 0.16); _balken.add_theme_stylebox_override("background", a); _balken.add_theme_stylebox_override("fill", b)
	_klein = Label.new(); _klein.add_theme_font_size_override("font_size", 16); _klein.modulate = Color(0.65, 0.68, 0.7); v.add_child(_klein)
	_knoepfe = HBoxContainer.new(); _knoepfe.add_theme_constant_override("separation", 12); v.add_child(_knoepfe)

func _los() -> void:
	for k in _knoepfe.get_children(): k.queue_free()
	_status.text = "Suche nach Updates …"; _klein.text = ""
	var m := await _manifest()
	if m.is_empty():
		_ohne_update("Keine Verbindung zu den Updates."); return
	var fehlt: Array = []
	for n: String in m.dateien:
		if not _passt(ordner.path_join(n), m.dateien[n]):
			# Die .exe ist meist dieselbe wie die des Starters: kopieren statt laden
			if n == EXE and _passt(OS.get_executable_path(), m.dateien[n]) and DirAccess.copy_absolute(OS.get_executable_path(), ordner.path_join(n)) == OK: continue
			fehlt.append(n)
	for n: String in fehlt:
		if not await _lade(n, m.dateien[n], m.version): _ohne_update("Das Update konnte nicht geladen werden."); return
	# erst tauschen, wenn alles vollstaendig da ist
	for n: String in fehlt:
		var ziel := ordner.path_join(n)
		if FileAccess.file_exists(ziel) and DirAccess.remove_absolute(ziel) != OK:
			_ohne_update("Das Spiel läuft noch. Schließe es, um das Update einzuspielen."); return
		if DirAccess.rename_absolute(ziel + ".teil", ziel) != OK: _ohne_update("Das Update konnte nicht gespeichert werden."); return
	_klein.text = "Version %s" % m.version
	_spiele()

func _manifest() -> Dictionary:
	_http.download_file = ""; _http.timeout = 12; _http.body_size_limit = 65536
	if _http.request(quelle + "version.json", ["Cache-Control: no-cache"]) != OK: return {}
	var r: Array = await _http.request_completed
	if r[0] != HTTPRequest.RESULT_SUCCESS or r[1] != 200: return {}
	var j: Variant = JSON.parse_string((r[3] as PackedByteArray).get_string_from_utf8())
	if not (j is Dictionary and j.get("dateien") is Dictionary and j.has("version")): return {}
	for n: Variant in ERLAUBT: if not j.dateien.has(n): return {}
	for n: Variant in j.dateien:
		var d: Variant = j.dateien[n]
		if n not in ERLAUBT or not (d is Dictionary and str(d.get("sha256", "")).length() == 64 and d.has("groesse")): return {}
	return j

func _passt(pfad: String, d: Dictionary) -> bool:
	if not FileAccess.file_exists(pfad): return false
	var f := FileAccess.open(pfad, FileAccess.READ)
	if f == null or f.get_length() != int(d.groesse): return false
	f.close()
	return FileAccess.get_sha256(pfad) == d.sha256

func _lade(n: String, d: Dictionary, version: Variant) -> bool:
	_status.text = "Lade Version %s …" % version; _soll = int(d.groesse); _balken.visible = true; _balken.max_value = _soll
	var teil := ordner.path_join(n) + ".teil"
	_http.download_file = teil; _http.timeout = 0; _http.body_size_limit = _soll + 1
	if _http.request(quelle + n) != OK: return false
	var r: Array = await _http.request_completed
	_balken.visible = false; _soll = 0; _http.download_file = ""
	_klein.text = "Prüfe Dateien …"
	if r[0] == HTTPRequest.RESULT_SUCCESS and r[1] == 200 and _passt(teil, d): return true
	DirAccess.remove_absolute(teil); return false

func _process(_dt: float) -> void:
	if _soll > 0:
		var g := _http.get_downloaded_bytes(); _balken.value = g
		_klein.text = "%.0f von %.0f MB" % [g / 1048576.0, _soll / 1048576.0]

func _ohne_update(warum: String) -> void:
	_balken.visible = false
	if FileAccess.file_exists(ordner.path_join(EXE)) and FileAccess.file_exists(ordner.path_join(PCK)):
		_status.text = warum; _klein.text = "Starte die vorhandene Version."
		await get_tree().create_timer(1.8).timeout
		_spiele(); return
	_status.text = warum; _klein.text = "Beim ersten Start brauchst du Internet."
	_knopf("Nochmal versuchen", _los); _knopf("Beenden", get_tree().quit)

func _knopf(t: String, k: Callable) -> void:
	var b := Button.new(); b.text = t; b.pressed.connect(k); _knoepfe.add_child(b)

func _spiele() -> void:
	_status.text = "Spiel startet …"
	var exe := ordner.path_join(EXE)
	if OS.get_name() != "Windows": FileAccess.set_unix_permissions(exe, 0x1ED) # nur Tests unter Linux
	if OS.create_process(exe, OS.get_cmdline_user_args()) <= 0:
		_status.text = "Das Spiel ließ sich nicht starten."; _klein.text = "Vielleicht blockiert es der Virenschutz: " + ordner
		_knopf("Nochmal versuchen", _los); return
	await get_tree().create_timer(1.0).timeout
	get_tree().quit()
