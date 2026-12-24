"""Verkehrsflugzeug mit begehbarer Kabine, Fluggasttreppe und Einrichtung der neuen Orte.
Aufruf: blender -b -P werkzeuge/modelle_orte.py   (Bausteine wie in modelle_flughafen.py)"""
import os
_d = os.path.dirname(os.path.abspath(__file__))
_f = open(os.path.join(_d, "modelle_flughafen.py")).read(); exec(_f[_f.index("import os, re"):_f.index("# Rolltor als zwei Teile")])
_e = open(os.path.join(_d, "modelle_erzeugen.py")).read(); exec(_e[_e.index("# ---------- Flugzeug draussen"):_e.index("# ---------- Beute ----------")])

# ---------- Kabine: gleiche Achsen wie das Flugzeug, Boden bei z = 2.8 ----------
R_, ZM, ZB, X0, X1 = 1.84, 3.87, 2.80, -13.9, 7.5
reset(); T = []; bm = bmesh.new(); n = 32; xs = [X0, -13.65, -12.75] + [-12.75 + (X1 + 12.75) * i / 10 for i in range(1, 11)]
rg = [[bm.verts.new((x, R_ * math.cos(2 * math.pi * i / n), ZM + R_ * math.sin(2 * math.pi * i / n))) for i in range(n)] for x in xs]
for j, (a, b) in enumerate(zip(rg, rg[1:])):
    for i in range(n):
        if j == 1 and 13 <= i <= 18 or (a[i].co.z < ZB and a[(i + 1) % n].co.z < ZB): continue
        bm.faces.new((a[(i + 1) % n], a[i], b[i], b[(i + 1) % n]))   # Vorderseite nach innen
for k, r in ((X0, 1), (X1, -1)):
    f = [bm.verts.new((k, R_ * math.cos(2 * math.pi * i / n), ZM + R_ * math.sin(2 * math.pi * i / n))) for i in range(n)]; bm.faces.new(f[::r])
bm.normal_update()
for f in bm.faces:
    m_ = f.calc_center_median(); zu = Vector((-m_.x * .001, -m_.y, ZM - m_.z)) if len(f.verts) == 4 else Vector((-(m_.x + 3), 0, 0))
    if f.normal.dot(zu) < 0: f.normal_flip()
T.append(obj("schale", bm, "lack_hell", 60))
T.append(box("bo", ((X0 + X1) / 2, 0, ZB - .03), (X1 - X0, 3.1, .06), "stoff_blau", 0)); T.append(box("gang", (-2.2, 0, ZB + .002), (19, .5, .006), "schwarz", 0))
for s in (-1, 1):
    for i in range(16):   # Gepaeckfaecher
        x = -10.6 + i * 1.12
        T.append(box("fach", (x, s * 1.17, 4.86), (1.09, .56, .36), "lack_hell", .05, 3)); T.append(box("griff", (x, s * .885, 4.74), (.16, .012, .03), "schwarz", .003))
    T.append(box("leiste", (-2.2, s * 1.02, 4.655), (18, .22, .02), "schwarz", 0))
    for i in range(23):
        x = -11.5 + i * .82; T.append(box("fr", (x, s * 1.800, 4.25), (.36, .03, .46), "lack_hell", .03, 2)); T.append(box("fe", (x, s * 1.780, 4.25), (.24, .012, .34), "bullauge", 0))
for y in (-.62, .62): T.append(box("licht", (-2.2, y, 5.36), (18, .12, .03), "roehre", 0))
# Tuerrahmen, Cockpittuer, Trennwand mit Vorhangstange
for x in (-13.68, -12.72): T.append(box("tr", (x, -1.80, 3.84), (.07, .30, 2.12), "metall", .01))
T.append(box("tro", (-13.2, -1.62, 4.93), (1.02, .55, .07), "metall", .01)); T.append(box("trs", (-13.2, -1.80, 2.80), (.92, .36, .05), "metall", .005))
T += [box("ct", (X0 + .03, 0, 3.80), (.05, .74, 1.95), "lack_dunkel", .01), box("cg", (X0 + .07, .28, 3.75), (.05, .04, .16), "metall", .006), box("cs", (X0 + .06, 0, 4.35), (.02, .30, .10), "gelb", .002)]
for s in (-1, 1): T.append(box("tw", (-11.9, s * 1.12, 3.82), (.05, 1.05, 2.02), "lack_hell", .01))
T.append(box("ku", (-13.2, 1.32, 3.35), (1.1, .62, 1.1), "metall", .01)); T.append(box("kp", (-13.2, 1.28, 3.92), (1.14, .70, .04), "schwarz", .008))
for i in range(3): T.append(box("kf", (-13.55 + i * .35, 1.0, 3.35), (.32, .02, .96), "lack_hell", .01)); T.append(box("kg", (-13.55 + i * .35, .985, 3.70), (.12, .02, .02), "schwarz", .002))
join("Kabine", T); export("kabine")

# ---------- Doppelsitz, blickt nach +y ... ----------
reset(); T = []
for x in (-.26, .26):
    T += [box("po", (x, 0, .40), (.46, .46, .13), "stoff_blau", .05, 3), box("le", (x, -.25, .78), (.45, .11, .72), "stoff_blau", .05, 3, (.14, "X")), box("ko", (x, -.315, 1.16), (.30, .09, .20), "leder", .04, 3, (.14, "X")), box("gu", (x, .02, .475), (.05, .40, .008), "schwarz", .001)]
    T += [box("ti", (x, -.345, .80), (.38, .02, .26), "schwarz", .008, 2, (.14, "X"))]
for x in (-.52, 0, .52): T.append(box("al", (x, -.04, .60), (.045, .42, .05), "schwarz", .015))
for x in (-.36, .36): T += [box("be", (x, 0, .17), (.04, .36, .34), "metall", .006)]
join("Flugsitz", T); export("flugsitz")

# ---------- Fluggasttreppe: Austritt oben bei y = 0, z = 2.8, Fuss bei y = -5 ----------
reset(); T = []; N = 14
for i in range(N): z = 2.8 * (i + 1) / N; y = -5.0 + 4.0 * (i + .5) / N; T.append(box("st", (0, y, z - .02), (1.24, 4.0 / N + .03, .04), "metall", .004)); T.append(box("ka", (0, y - 2.0 / N, z - .02), (1.24, .02, .045), "gelb", .002))
T.append(box("po", (0, -.5, 2.77), (1.30, 1.0, .06), "metall", .005))
for s in (-1, 1):
    x = s * .68
    T += [tube("wa", [(x, -5.05, .10), (x, -1.0, 2.70), (x, 0, 2.70)], .055, "lack_hell", .02, 10), tube("ge", [(x, -5.0, .2), (x, -5.0, 1.05), (x, -1.0, 3.80), (x, -.02, 3.80), (x, -.02, 2.8)], .024, "gelb", .12, 12)]
    T += [tube("m", [(x, -4.98, .65), (x, -1.0, 3.32), (x, -.04, 3.32)], .014, "metall", .05, 8)] + [cyl("p", (x, y, z), (x, y, z + 1.0), .016, "metall", 10) for y, z in ((-4, .75), (-3, 1.45), (-2, 2.1), (-1, 2.8))]
    T += [cyl("rad", (s * .60, y, .22), (s * .76, y, .22), .22, "gummi", 22) for y in (-3.6, -.9)] + [box("fu", (x, y, z / 2 + .1), (.08, .08, z), "lack_dunkel", .006) for y, z in ((-3.6, .85), (-.9, 2.55), (-2.0, 1.95))]
T += [box("q", (0, y, .35), (1.36, .08, .08), "lack_dunkel", .006) for y in (-3.6, -.9)] + [box("sch", (0, -4.98, 1.25), (1.36, .012, .02), "gelb", 0)]
join("Fluggasttreppe", T); export("fluggasttreppe")

# ---------- Pult der Fluglotsen ----------
reset(); T = [box("k", (0, .10, .38), (2.0, .55, .76), "lack_dunkel", .015), box("pl", (0, 0, .78), (2.06, .80, .05), "schwarz", .012), box("sch", (0, .26, .98), (2.0, .30, .36), "lack_dunkel", .02, 2, (-.35, "X"))]
for i in range(3): x = -.66 + i * .66; T += [box("r", (x, .10, 1.02), (.56, .04, .36), "schwarz", .012, 2, (-.35, "X")), box("b", (x, .078, 1.02), (.50, .01, .30), "bildschirm_gruen" if i == 1 else "bildschirm", .001, 1, (-.35, "X"))]
random.seed(4)
for i in range(26): T.append(box("kn", (-.9 + (i % 13) * .15, -.22 + .10 * (i // 13), .815), (.05, .04, .02), random.choice(["rot_klein", "gelb_klein", "lack_hell", "lack_hell"]), .004))
T += [tube("mi", [(.86, -.05, .80), (.86, -.10, 1.02), (.84, -.22, 1.10)], .008, "schwarz", .05, 8), cyl("mk", (.84, -.21, 1.10), (.835, -.25, 1.115), .018, "schwarz", 14)]
join("Lotsenpult", T); export("lotsenpult")
print("FERTIG")
