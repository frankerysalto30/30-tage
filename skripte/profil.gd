extends Node
## Bleibt ueber alle Runden: Erfahrung, Stufe, Figur, Erfolge, Rekorde. Neue Figuren werden mit der Stufe frei.

signal neuer_erfolg(kennung: StringName)
const DATEI := "user://profil.json"
## Kennung -> Name, Bedingung, Punkte
const ERFOLGE := {
	&"flucht": ["Bis gleich, Marit", "Entkomme mit dem Flugzeug", 100], &"flucht10": ["Zehn Tage Eis", "Entkomme in einer Runde mit 10 Tagen oder mehr", 200], &"flucht30": ["30 Tage", "Entkomme in einer Runde mit 30 Tagen", 600], &"hart": ["Aus anderem Holz", "Entkomme auf „Hart“", 250], &"friedlich": ["Saubere Hände", "Entkomme, ohne jemanden zu besiegen", 300], &"vier": ["Alle an Bord", "Entkomme mit mindestens einem Mitspieler", 100],
	&"tag3": ["Dritter Morgen", "Erlebe Tag 3", 30], &"tag7": ["Eine Woche", "Erlebe Tag 7", 80], &"tag15": ["Halbzeit", "Erlebe Tag 15", 200],
	&"sieger10": ["Unbequem", "Besiege insgesamt 10 Gegner", 40], &"sieger100": ["Der Schrecken von Halle F", "Besiege insgesamt 100 Gegner", 200], &"falk": ["Befehl verweigert", "Besiege Kommandant Falk", 80],
	&"koffer100": ["Fundbüro", "Durchsuche insgesamt 100 Behälter", 50], &"koffer1000": ["Zollfrei", "Durchsuche insgesamt 1000 Behälter", 250], &"bau50": ["Häuslich", "Baue insgesamt 50 Dinge", 60],
	&"darts": ["Unter Druck ruhig", "Wirf 100 Punkte mit drei Pfeilen", 80], &"koch": ["Küche geöffnet", "Koche dein erstes Gericht", 30], &"koch5": ["Fünf Gänge", "Koche fünf verschiedene Gerichte", 120], &"heim": ["Fast wie zu Hause", "Schlafe in einem Lager mit Gemütlichkeit 5", 80], &"heim8": ["Will gar nicht weg", "Schlafe in einem Lager mit Gemütlichkeit 8", 200], &"eis": ["Über das Eis", "Entkomme mit der Schneeraupe", 150],
	&"hund": ["Bitte nicht füttern", "Freunde dich mit Oves Hund an", 60], &"hund_flucht": ["Wir lassen niemanden zurück", "Entkomme zusammen mit Bamse", 150],
	&"andenken": ["Etwas Eigenes", "Finde dein Andenken", 80], &"andenken_alle": ["Acht Leben", "Finde das Andenken jeder Figur", 400], &"notizen10": ["Leseratte", "Finde 10 Notizen", 50], &"notizen": ["Chronik", "Finde alle Notizen", 300], &"auftraege5": ["Auf euch ist Verlass", "Erledige 5 Aufträge in einer Runde", 100],
	&"winker": ["Der Mann mit der Lampe", "Folge dem Licht auf dem Vorfeld", 60], &"winker3": ["Nils", "Erfahre, wer da winkt", 150], &"polarlicht": ["Nordlicht", "Sieh das Polarlicht von draußen", 50], &"telefon": ["Falsch verbunden", "Finde das klingelnde Telefon", 50], &"haendler": ["Guter Handel", "Tausche mit dem Mann mit dem Schlitten", 40], &"retter": ["Hier entlang", "Rette jemanden, der sich verlaufen hat", 60],
	&"tower": ["Zimmer mit Aussicht", "Verschlafe eine Nacht im Tower", 60], &"keller": ["Unter Tage", "Verschlafe eine Nacht im Gepäckkeller", 60], &"kabine": ["Holzklasse", "Verschlafe eine Nacht in der Flugzeugkabine", 60], &"heute": ["Nicht heute", "Überlebe, was dich umgeworfen hätte", 50],
}
var punkte := 0
var herkunft: StringName = &"durchreise"
var erfolge: Array = []
var andenken: Array = []        # Figuren, deren Andenken gefunden ist
var summe := {}                 # alles zusammengezaehlt: koffer, besiegt, gebaut ...
var rekorde := {}               # Rundenlaenge -> bester Tag
var letzte_regeln := {}

func _ready() -> void:
	if OS.has_environment("SPIEL_TEST"): herkunft = &""
	if not FileAccess.file_exists(DATEI): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI)); if not d is Dictionary: return
	punkte = int(d.get("punkte", 0)); erfolge = d.get("erfolge", []).map(func(x: String) -> StringName: return StringName(x)); andenken = d.get("andenken", []).map(func(x: String) -> StringName: return StringName(x)); summe = d.get("summe", {}); rekorde = d.get("rekorde", {}); letzte_regeln = d.get("regeln", {})
	if Figuren.HERKUNFT.has(StringName(d.get("herkunft", ""))): herkunft = StringName(d.herkunft)
	if herkunft != &"" and Figuren.HERKUNFT[herkunft].stufe > stufe(): herkunft = &"durchreise"
func sichern() -> void:
	var f := FileAccess.open(DATEI, FileAccess.WRITE); if f: f.store_string(JSON.stringify({"punkte": punkte, "herkunft": herkunft, "erfolge": erfolge, "andenken": andenken, "summe": summe, "rekorde": rekorde, "regeln": letzte_regeln}, "\t"))

## Stufe 2 ab 150 Punkten, dann jedes Mal etwas mehr
static func ab(s: int) -> int: return 75 * s * (s - 1)
func stufe() -> int:
	var s := 1
	while punkte >= ab(s + 1): s += 1
	return s
func titel() -> String: return ["Gestrandet", "Wach geworden", "Frostfest", "Findig", "Ortskundig", "Sturmerprobt", "Wintertauglich", "Legende von Nordfeld"][mini(stufe() - 1, 7)]
func erfolg(k: StringName) -> void:
	if k in erfolge or not ERFOLGE.has(k): return
	erfolge.append(k); punkte += ERFOLGE[k][2]; sichern(); neuer_erfolg.emit(k)
func finde_andenken(h: StringName) -> void:
	if not h in andenken: andenken.append(h)
	erfolg(&"andenken"); if andenken.size() >= Figuren.HERKUNFT.size(): erfolg(&"andenken_alle")
	sichern()
func gekocht(g: StringName) -> void:
	var l: Array = summe.get("gerichte", []); if not String(g) in l: l.append(String(g)); summe["gerichte"] = l; sichern()
	erfolg(&"koch"); if l.size() >= 5: erfolg(&"koch5")
func gemuetlich(n: int) -> void: if n >= 5: erfolg(&"heim"); if n >= 8: erfolg(&"heim8")
func erlebt(tag: int) -> void:
	for t: int in [3, 7, 15]: if tag >= t: erfolg(StringName("tag%d" % t))
	var b: String = str(Netz.tage); rekorde[b] = maxi(int(rekorde.get(b, 0)), tag); sichern()
## Zaehlt eine Runde ab. Gibt die Abrechnung zurueck: [[Zeile, Punkte], ..]
func runde_ende(tag: int, wie: String, z: Dictionary, auftraege: int, regeln: Dictionary, mitspieler: int) -> Array:
	for k: String in ["koffer", "besiegt", "gebaut", "zerlegt"]: summe[k] = int(summe.get(k, 0)) + int(z.get(k, 0))
	var weg := wie in ["entkommen", "knapp", "eis"]; var l := [["Tage überstanden: %d" % (tag - 1 if not weg else tag), 15 * (tag - 1 if not weg else tag)], ["Durchsucht, gebaut, zerlegt", mini((int(z.koffer) * 2 + int(z.gebaut) * 2 + int(z.zerlegt)) / 2, 40 + 20 * tag)], ["Gegner besiegt", mini(int(z.besiegt) * 4, 40 + 15 * tag)], ["Aufträge", auftraege * 20]]
	if weg: l.append(["Entkommen", {3: 60, 5: 120, 10: 300, 30: 1000}.get(Netz.tage, 100) * {"entkommen": 100, "eis": 65}.get(wie, 50) / 100]); if wie == "eis": erfolg(&"eis")
	var m: float = Regeln.rechne(regeln).get("punkte", 1.0); var s := 0; for q: Array in l: s += q[1]
	if not is_equal_approx(m, 1.0): l.append(["Umstände und Regeln × %s" % str(snappedf(m, 0.01)).replace(".", ","), roundi(s * m) - s])
	punkte += roundi(s * m); l = l.filter(func(q: Array) -> bool: return q[1] != 0)
	if weg:
		if wie != "eis": erfolg(&"flucht")
		if Netz.tage >= 10: erfolg(&"flucht10")
		if Netz.tage >= 30: erfolg(&"flucht30")
		if regeln.get("schwer", 1) == 2: erfolg(&"hart")
		if int(z.besiegt) == 0: erfolg(&"friedlich")
		if mitspieler > 0: erfolg(&"vier")
	for q: Array in [["besiegt", 10, &"sieger10"], ["besiegt", 100, &"sieger100"], ["koffer", 100, &"koffer100"], ["koffer", 1000, &"koffer1000"], ["gebaut", 50, &"bau50"]]: if summe[q[0]] >= q[1]: erfolg(q[2])
	sichern(); return l
