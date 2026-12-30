extends RefCounted
## Zeitabstände in Spielstunden. Nach langer Nachtruhe keine nachgeholte Angriffskette.
static func naechster(jetzt: float, faktor: float, zufall: RandomNumberGenerator) -> float:
	if faktor < 1: return jetzt + zufall.randf_range(9, 14)
	var morgen := floorf(jetzt / 24.0) * 24.0 + 24.0
	return maxf(jetzt + 12.0, morgen + zufall.randf_range(9, 21))

static func staerke(zahl: int, wach: int, unterwegs: int, phase: int, schwere: int) -> int:
	if wach <= 0: return 0
	var grenze := 5 if wach == 1 else 7
	if schwere == 0: grenze -= 1
	elif schwere >= 2: grenze += 2
	if phase == 0: grenze = mini(grenze, 2)
	if phase == 5 and schwere < 2: grenze = mini(grenze, 3 + wach)
	return clampi(zahl, 0, maxi(0, grenze - unterwegs))
