class_name Inventar
extends RefCounted
## Der Rucksack einer Spielfigur. Im Koop hat jede Figur ihren eigenen.

signal geaendert

const MAX_KG := 12.0
var max_kg := MAX_KG         # mit Trekkingrucksack mehr
var inhalt: Array[StringName] = []

func gewicht() -> float:
	var s := 0.0
	for a in inhalt: s += Beute.daten(a).kg
	return s

func passt(art: StringName) -> bool:
	return gewicht() + Beute.daten(art).kg <= max_kg + 0.001

func hinzu(art: StringName) -> bool:
	if not passt(art): return false
	inhalt.append(art)
	geaendert.emit()
	return true

func weg(art: StringName) -> bool:
	var i := inhalt.find(art)
	if i < 0: return false
	inhalt.remove_at(i)
	geaendert.emit()
	return true

func hat(art: StringName) -> bool:
	return art in inhalt

func anzahl(art: StringName) -> int:
	return inhalt.count(art)

func leeren() -> void:
	inhalt.clear(); geaendert.emit()
