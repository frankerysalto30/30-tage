class_name Zustand
extends RefCounted
## Wie es einer Spielfigur geht. Alle Werte 0 bis 100, alle Raten pro Spielstunde.

const HUNGER := 4.6           # Saettigung, die pro Stunde verloren geht
const WOHLTEMPERATUR := 10.0  # gefuehlte Temperatur, bei der man weder auskuehlt noch waermer wird
const AUSKUEHLEN := 0.75      # Waermeverlust je Grad darunter
const AUFWAERMEN := 1.6       # Waermegewinn je Grad darueber
const SCHADEN_KAELTE := 16.0
const SCHADEN_HUNGER := 5.0
const WARM := {&"weste": 1.0, &"jacke": 7.0, &"pullover": 4.0, &"rucksack": 0.0, &"handschuhe": 1.5, &"stiefel": 2.5, &"muetze": 1.5, &"windjacke": 4.0, &"parka": 10.0, &"kapuzenpulli": 2.5, &"fellmuetze": 3.0, &"faeustlinge": 3.0, &"schneestiefel": 4.0}
## Wohin ein Kleidungsstueck gehoert. An jeder Stelle traegt man nur eins
const ORT := {&"muetze": &"kopf", &"fellmuetze": &"kopf", &"windjacke": &"jacke", &"jacke": &"jacke", &"parka": &"jacke", &"kapuzenpulli": &"pullover", &"pullover": &"pullover", &"weste": &"weste", &"handschuhe": &"haende", &"faeustlinge": &"haende", &"stiefel": &"fuesse", &"schneestiefel": &"fuesse", &"rucksack": &"ruecken"}
const STELLEN := {&"kopf": "Kopf", &"jacke": "Jacke", &"pullover": "Pullover", &"weste": "Weste", &"haende": "Hände", &"fuesse": "Füße", &"ruecken": "Rücken"}

var kraft := {}               # Herkunft, Staerken und Regeln zusammen (spieler.gd: _neu_rechnen)
var hunger := 1.0             # in langen Runden weniger, sonst reicht der Flughafen nicht
var satt := 65.0
var waerme := 80.0
var gesundheit := 100.0
var lampe := 100.0            # Ladung der Taschenlampe
var an: Array[StringName] = []
var gefuehlt := 0.0
var trend := 0.0
var grund := ""

## Was gerade an dieser Stelle sitzt, &"" = nichts
func auf(stelle: StringName) -> StringName:
	for a in an: if ORT[a] == stelle: return a
	return &""
## Anteil des Schadens, den die Schutzweste schluckt
func schutz() -> float: return 0.35 if &"weste" in an else 0.0
## Nach einem Treffer heilt man eine Weile nicht von allein
func wunde() -> void: _wund = 2.0
var _wund := 0.0

func kleidung() -> float:
	var s: float = kraft.get("warm", 0.0)
	for k in an: s += WARM[k]
	return s

func vergehen(h: float, luft: float, schlaeft := false, rennt := false) -> void:
	if gesundheit <= 0: return
	gefuehlt = luft + kleidung()
	var d := gefuehlt - WOHLTEMPERATUR + (3.0 if rennt else 0.0)
	trend = d * AUSKUEHLEN if d < 0 else minf(d * AUFWAERMEN, 38.0)
	waerme = clampf(waerme + trend * h, 0, 100)
	satt = clampf(satt - HUNGER * hunger * h * (0.6 if schlaeft else (1.6 if rennt else 1.0)), 0, 100)
	var g := 0.0
	if waerme <= 0: g -= SCHADEN_KAELTE; grund = "erfroren"
	if satt <= 0: g -= SCHADEN_HUNGER; if waerme > 0: grund = "verhungert"
	_wund = maxf(_wund - h, 0)
	if g == 0 and _wund <= 0 and satt > 40 and waerme > 40: g = ((3.0 if schlaeft else 1.5) + kraft.get("regen", 0.0)) * kraft.get("heilung", 1.0)
	gesundheit = clampf(gesundheit + g * h, 0, 100)

## Wirkung eines Gegenstands. warm = es brennt ein Feuer in der Naehe.
func nutze(art: StringName, warm: bool) -> void:
	var w: Dictionary = Beute.daten(art).get("wirkung", {})
	satt = minf(satt + w.get("satt", 0) * kraft.get("essen_satt", 1.0), 100)
	waerme = minf(waerme + w.get("waerme", 0) + (w.get("heiss", 0) if warm else 0), 100)
	gesundheit = minf(gesundheit + w.get("gesundheit", 0) * kraft.get("heil", 1.0), 100)
	if w.has("lampe"): lampe = 100
	if w.has("ladung"): lampe = minf(100, lampe + w.ladung)
