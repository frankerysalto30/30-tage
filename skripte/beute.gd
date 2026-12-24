extends Node
## Alle Gegenstaende im Spiel und was in welchem Koffer liegen kann.
## Neuen Gegenstand anlegen: unten eine Zeile ergaenzen und in KOFFER_INHALT eintragen.

const ARTEN := {
	&"wasser": {"name": "Wasserflasche", "kg": 0.5, "modell": "flasche", "info": "Noch versiegelt. Nicht ganz gefroren."},
	&"whisky": {"name": "Whisky", "kg": 0.9, "modell": "schnaps", "info": "Duty-free. Wärmt, brennt, desinfiziert."},
	&"suppe": {"name": "Dosensuppe", "kg": 0.4, "modell": "dose", "info": "Eine ganze Mahlzeit, warm noch besser."},
	&"riegel": {"name": "Müsliriegel", "kg": 0.1, "modell": "riegel", "info": "Klein, leicht, füllt kaum den Magen."},
	&"kekse": {"name": "Kekse", "kg": 0.3, "modell": "schachtel", "info": "Als Mitbringsel gedacht."},
	&"verband": {"name": "Verbandszeug", "kg": 0.4, "modell": "verband", "info": "Reise-Set, fast vollständig."},
	&"tabletten": {"name": "Schmerztabletten", "kg": 0.1, "modell": "schachtel", "info": "Zwölf Stück."},
	&"jacke": {"name": "Winterjacke", "kg": 1.6, "modell": "kleidung", "farbe": Color(0.10, 0.16, 0.22), "info": "Dick gefüttert. Schwer, aber warm."},
	&"pullover": {"name": "Wollpullover", "kg": 0.7, "modell": "kleidung", "farbe": Color(0.34, 0.20, 0.13), "info": "Kratzt. Hält warm."},
	&"decke": {"name": "Reisedecke", "kg": 0.9, "modell": "kleidung", "farbe": Color(0.35, 0.33, 0.30), "info": "Dünn, besser als nichts."},
	&"lampe": {"name": "Taschenlampe", "kg": 0.3, "modell": "lampe", "info": "Mit F ein- und ausschalten."},
	&"batterien": {"name": "Batterien", "kg": 0.1, "modell": "batterien", "info": "Vier Stück."},
	&"feuerzeug": {"name": "Feuerzeug", "kg": 0.05, "modell": "feuerzeug", "info": "Halb voll."},
	&"klebeband": {"name": "Panzertape", "kg": 0.3, "modell": "klebeband", "info": "Hält alles zusammen."},
	&"multitool": {"name": "Multitool", "kg": 0.25, "modell": "multitool", "info": "Zange, Messer, Schraubendreher."},
	&"powerbank": {"name": "Powerbank", "kg": 0.35, "modell": "powerbank", "info": "Noch zwei Striche."},
	&"buch": {"name": "Taschenbuch", "kg": 0.4, "modell": "buch", "info": "Lesestoff oder Brennstoff."},
	&"golfschlaeger": {"name": "Golfschläger", "kg": 0.6, "modell": "golfschlaeger", "info": "Eisen 7. Liegt gut in der Hand."},
}

## Kofferart -> Gegenstand -> Gewichtung (hoeher = haeufiger)
const KOFFER_INHALT := {
	0: {&"jacke": 5, &"pullover": 6, &"whisky": 3, &"decke": 3, &"suppe": 4, &"buch": 4, &"klebeband": 3, &"verband": 3, &"kekse": 4, &"wasser": 3},
	1: {&"powerbank": 5, &"riegel": 6, &"tabletten": 5, &"buch": 4, &"wasser": 5, &"batterien": 4, &"pullover": 3, &"feuerzeug": 2},
	2: {&"multitool": 3, &"klebeband": 4, &"batterien": 4, &"feuerzeug": 4, &"suppe": 4, &"riegel": 5, &"decke": 4, &"verband": 3, &"jacke": 2, &"wasser": 4},
}

func daten(art: StringName) -> Dictionary:
	return ARTEN[art]

func modell(art: StringName) -> Node3D:
	var d: Dictionary = ARTEN[art]
	var szene: PackedScene = load("res://modelle/beute_%s.glb" % d.modell)
	var n: Node3D = szene.instantiate()
	if d.has("farbe"):
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			var stoff: StandardMaterial3D = m.mesh.surface_get_material(0).duplicate()
			stoff.albedo_color = d.farbe
			m.material_override = stoff
	return n

func symbol(art: StringName) -> Texture2D:
	return load("res://texturen/symbole/%s.png" % art)

func wuerfle(kofferart: int, zufall: RandomNumberGenerator) -> Array[StringName]:
	var tabelle: Dictionary = KOFFER_INHALT[kofferart].duplicate()
	var erg: Array[StringName] = []
	for i in zufall.randi_range(1, 4):
		var summe := 0
		for g: int in tabelle.values(): summe += g
		var wurf := zufall.randi_range(1, summe)
		for art: StringName in tabelle:
			wurf -= tabelle[art]
			if wurf <= 0:
				erg.append(art)
				tabelle.erase(art) # nichts doppelt im selben Koffer
				break
	return erg

func kg(wert: float) -> String:
	return ("%.2f" % wert).trim_suffix("0").replace(".", ",") + " kg"
