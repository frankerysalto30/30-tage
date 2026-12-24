extends Node3D
## Startet eine Runde: verteilt die Beute und laesst defekte Lampen flackern.

## 0 = jede Runde anders. Eine feste Zahl ergibt immer dieselbe Beute.
@export var startwert := 0

func _ready() -> void:
	var z := RandomNumberGenerator.new()
	if startwert == 0: z.randomize()
	else: z.seed = startwert
	var alle := get_tree().get_nodes_in_group("koffer")
	for k: Koffer in alle: k.fuellen(z)
	Beute.absichern(alle, z)

func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for l: Light3D in get_tree().get_nodes_in_group("flackern"):
		var n := sin(t * 1.7 + l.position.x) + sin(t * 4.3) * 0.6 + sin(t * 0.37) * 1.2
		var an := 0.25 + 0.75 * float(fmod(t * 23.0, 1.0) > 0.5) if n > 1.7 else 1.0
		if not $Welt.strom: an = 0.0
		l.light_energy = l.get_meta("kraft") * an
		var r := l.get_node_or_null(^"Roehre") as MeshInstance3D
		if r: r.transparency = 0.0 if an > 0.6 else 0.6; r.visible = an > 0
