extends Node
## Bleibt ueber alle Runden erhalten: gefundene Notizen und wie die Runden ausgingen.

const DATEI := "user://logbuch.json"
var notizen: Array = []
var runden: Array = []
var fluege := 0

func _ready() -> void:
	if not FileAccess.file_exists(DATEI): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	if d is Dictionary: notizen = d.get("notizen", []); runden = d.get("runden", []); fluege = int(d.get("fluege", 0))
func _sichern() -> void:
	var f := FileAccess.open(DATEI, FileAccess.WRITE); if f: f.store_string(JSON.stringify({"notizen": notizen, "runden": runden, "fluege": fluege}, "\t"))
## true, wenn die Notiz neu ist
func fund(kennung: String) -> bool:
	if kennung in notizen: return false
	notizen.append(kennung); _sichern(); if notizen.size() >= 10: Profil.erfolg(&"notizen10")
	if notizen.size() >= Geschichte.NOTIZEN.size(): Profil.erfolg(&"notizen")
	return true
func runde(tage: int, tag: int, ende: String, besiegt: int) -> void:
	runden.push_front({"tage": tage, "tag": tag, "ende": ende, "besiegt": besiegt}); runden = runden.slice(0, 40)
	if ende.begins_with("Entkommen"): fluege += 1
	_sichern()
