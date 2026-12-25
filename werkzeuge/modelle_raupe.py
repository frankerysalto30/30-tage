"""Schneeraupe des Winterdienstes und Dinge fuers Lager (Radio, Lichterkette, Teppich, Sessel, Kochstelle, Dartscheibe).
Aufruf: blender -b -P werkzeuge/modelle_raupe.py   (Bausteine wie in modelle_flughafen.py)"""
import os
_d = os.path.dirname(os.path.abspath(__file__))
_f = open(os.path.join(_d, "modelle_flughafen.py")).read(); exec(_f[_f.index("import os, re"):_f.index("# Rolltor als zwei Teile")])
_e = open(os.path.join(_d, "modelle_erzeugen.py")).read(); exec(_e[_e.index("# ---------- Flugzeug draussen"):_e.index("# ---------- Beute ----------")])
# ---------- Schneeraupe, vorn ist -y ----------
reset(); T = []
for s in (-1, 1):
    x = s * 1.02
    # Kette: Stadionform aus Gliedern
    L, r = 1.35, .44; um = 4 * L + 2 * math.pi * r; n = 46
    for i in range(n):
        t = i / n * um
        if t < 2 * L: y, z, w = -L + t, .06, 0
        elif t < 2 * L + math.pi * r: a = (t - 2 * L) / r; y, z, w = L + r * math.sin(a), .06 + r - r * math.cos(a), a
        elif t < 4 * L + math.pi * r: y, z, w = L - (t - 2 * L - math.pi * r), .06 + 2 * r, math.pi
        else: a = (t - 4 * L - math.pi * r) / r; y, z, w = -L - r * math.sin(a), .06 + r + r * math.cos(a), math.pi + a
        T.append(box("gl", (x, y, z), (.74, .135, .035), "gummi", .006, 1, (w, "X")))
        if i % 2 == 0: T.append(box("st", (x, y + math.sin(w) * .04, z - math.cos(w) * .04), (.78, .03, .07), "metall", .004, 1, (w, "X")))
    for y in (-1.35, -.68, 0, .68, 1.35): T += [cyl("rad", (x - .22, y, .46), (x + .22, y, .46), .33 if abs(y) < 1 else .36, "schwarz", 26), cyl("na", (x + s * .20, y, .46), (x + s * .25, y, .46), .13, "gelb", 16)]
    T += [box("kasten", (x, 0, .50), (.30, 2.9, .30), "lack_dunkel", .02), box("schutz", (x, .1, 1.06), (.86, 3.3, .05), "rot", .02, 2), box("tritt", (s * 1.50, -.42, .72), (.16, .6, .04), "metall", .005)]
T += [box("rumpf", (0, .1, .82), (1.36, 3.7, .56), "lack_dunkel", .04), box("wanne", (0, -.45, 1.30), (1.86, 1.75, .52), "rot", .07, 3)]
# Fahrerhaus
T += [box("dach", (0, -.42, 2.52), (1.84, 1.66, .12), "rot", .05, 3), box("rueck", (0, .37, 2.0), (1.76, .06, 1.0), "rot", .02), box("fb", (0, -1.20, 1.60), (1.76, .08, .12), "rot", .02)]
for s in (-1, 1): T += [box("a", (s * .86, -1.13, 2.02), (.08, .08, .98), "rot", .015, 2, (-.10, "X")), box("b", (s * .88, -.30, 2.02), (.05, .08, .96), "rot", .01), box("c", (s * .87, .34, 2.02), (.08, .10, .96), "rot", .015), box("su", (s * .88, -.40, 1.55), (.05, 1.5, .08), "rot", .01),
    box("sg", (s * .875, -.40, 2.02), (.012, 1.46, .90), "scheibe", 0), box("gr", (s * .93, -.12, 1.64), (.03, .16, .03), "schwarz", .005), box("sp", (s * 1.10, -1.16, 2.10), (.18, .04, .30), "schwarz", .015), tube("sa", [(s * .90, -1.14, 2.26), (s * 1.10, -1.16, 2.26)], .012, "schwarz", .02, 8)]
T += [box("fs", (0, -1.135, 2.04), (1.66, .014, .92), "scheibe", 0, 1, (-.10, "X")), box("wi", (.30, -1.185, 1.86), (.02, .02, .55), "schwarz", .003, 1, (.7, "Y")), box("hs", (0, .405, 2.05), (1.3, .012, .6), "scheibe", 0)]
# Scheinwerfer, Warnleuchte, Auspuff
for x in (-.70, -.36, .36, .70): T += [cyl("sw", (x, -1.18, 2.66), (x, -1.06, 2.66), .085, "schwarz", 18), cyl("sl", (x, -1.186, 2.66), (x, -1.182, 2.66), .070, "roehre", 18)]
for x in (-.66, .66): T += [box("vs", (x, -1.325, 1.36), (.26, .03, .15), "schwarz", .01), box("vl", (x, -1.342, 1.36), (.21, .01, .10), "roehre", .003)]
T += [tube("bg", [(-.86, -1.12, 2.58), (-.80, -1.12, 2.66), (.80, -1.12, 2.66), (.86, -1.12, 2.58)], .02, "lack_dunkel", .04, 8), cyl("wl", (0, .1, 2.58), (0, .1, 2.72), .075, "gelb_klein", 20)]
T += [box("motor", (0, .95, 1.34), (1.62, .95, .55), "rot", .06, 3)] + [box("li", (0, .62 + i * .11, 1.62), (1.1, .05, .02), "schwarz", .004) for i in range(6)] + [cyl("au", (.68, .56, 1.5), (.68, .56, 2.62), .055, "metall", 18), cyl("ak", (.68, .56, 2.60), (.68, .50, 2.72), .056, "schwarz", 18)]
T += [box("prit", (0, 1.72, 1.16), (1.86, .72, .08), "bretter", .01)] + [box("gl2", (0, 2.06, 1.42), (1.86, .04, .05), "gelb", .008)] + [box("gp", (x, 2.06, 1.30), (.04, .04, .26), "gelb", .005) for x in (-.9, 0, .9)] + [box("ks", (-.45, 1.72, 1.35), (.62, .44, .30), "kiste" if False else "plane", .02)]
# Raeumschild: gebogen
for i in range(9): a = -.75 + i * .19; T.append(box("bl", (0, -2.32 + .72 * (1 - math.cos(a)) * -1 + .06, .62 + .72 * math.sin(a)), (3.15, .035, .155), "gelb", .004, 1, (-a, "X")))
T += [box("ms", (0, -2.44, .10), (3.2, .05, .10), "metall", .006)] + [box("rip", (x, -2.18, .62), (.05, .16, .95), "lack_dunkel", .01) for x in (-1.3, -.65, 0, .65, 1.3)]
for s in (-1, 1): T += [box("arm", (s * .52, -1.86, .60), (.12, .80, .14), "lack_dunkel", .015), cyl("hy", (s * .30, -1.35, .92), (s * .34, -2.15, .72), .035, "metall", 14)]
join("Schneeraupe", T); export("schneeraupe")

# ---------- Fuers Lager ----------
reset(); random.seed(3); T = [box("k", (0, 0, .13), (.34, .15, .22), "holz", .018, 3), box("f", (0, -.078, .13), (.30, .008, .18), "tuch", .003), cyl("kn", (.115, -.075, .075), (.115, -.10, .075), .022, "messing", 20), cyl("kn2", (.055, -.075, .065), (.055, -.095, .065), .013, "messing", 16),
    box("sk", (-.05, -.0835, .20), (.18, .003, .035), "papier", .002), box("ze", (-.08, -.086, .20), (.003, .003, .03), "rot_klein", 0), cyl("an", (.15, .05, .24), (.30, .06, .58), .003, "metall", 8), tube("gf", [(-.13, 0, .24), (-.12, 0, .29), (.12, 0, .29), (.13, 0, .24)], .009, "leder", .03, 8)]
join("Radio", T); export("radio_lager")
reset(); T = []
for i in range(2):   # zwei Staender, dazwischen durchhaengende Schnur mit Lampen
    x = -1.25 + i * 2.5; T += [box("st", (x, 0, 1.05), (.05, .05, 2.1), "holz", .006), box("f1", (x, 0, .03), (.5, .06, .06), "holz", .006), box("f2", (x, 0, .03), (.06, .5, .06), "holz", .006)]
pt = [(-1.25 + 2.5 * k / 24, 0, 2.05 - .34 * (1 - (2 * k / 24 - 1) ** 2)) for k in range(25)]; T.append(tube("sn", pt, .005, "schwarz", .05, 6))
for k in range(1, 24, 2): p = pt[k]; T += [cyl("fa", (p[0], 0, p[2]), (p[0], 0, p[2] - .035), .011, "schwarz", 10)]
join("Lichterkette", T); export("lichterkette")
reset(); T = [box("t", (0, 0, .008), (2.0, 1.35, .016), "teppich", .005)]
for s in (-1, 1): T += [box("fr", (s * 1.03, -.66 + i * .033, .004), (.07, .010, .004), "futter", 0) for i in range(41)]
join("Teppich", T); export("teppich")
reset(); T = [box("sitz", (0, -.05, .30), (.62, .62, .22), "stoff_blau", .07, 4), box("ki", (0, -.10, .44), (.54, .52, .14), "stoff_blau", .06, 4), box("le", (0, .30, .66), (.70, .20, .78), "stoff_blau", .08, 4, (-.16, "X")), box("dec", (.02, .20, .98), (.50, .34, .035), "kleid_b", .015, 3, (-.16, "X")), box("dec2", (.02, .06, .72), (.46, .03, .50), "kleid_b", .012, 3, (-.10, "X"))]
for s in (-1, 1): T += [box("ar", (s * .38, -.03, .42), (.16, .66, .40), "stoff_blau", .06, 4)] + [cyl("fu", (s * .30, y, 0), (s * .30, y, .19), .022, "holz", 12) for y in (-.27, .27)]
join("Sessel", T); export("sessel")
reset(); T = []   # Dreibein mit Kessel
for i in range(3): a = i * 2 * math.pi / 3 + .4; T.append(cyl("b", (.62 * math.cos(a), .62 * math.sin(a), 0), (.03 * math.cos(a), .03 * math.sin(a), 1.62), .016, "metall", 10))
T += [cyl("h", (0, 0, 1.60), (0, 0, 1.20), .006, "metall", 8), tube("bu", [(-.17, 0, 1.0), (-.12, 0, 1.17), (0, 0, 1.21), (.12, 0, 1.17), (.17, 0, 1.0)], .007, "metall", .05, 8)]
pr = [(0, .80), (.10, .80), (.155, .84), (.175, .92), (.172, 1.0), (.18, 1.01), (.168, 1.01), (.162, .92), (.14, .85), (0, .83)]; n = 36; bm = bmesh.new(); rg = [[bm.verts.new((r_ * math.cos(2 * math.pi * i / n), r_ * math.sin(2 * math.pi * i / n), z)) for i in range(n)] for r_, z in pr if r_ > 0]
for a, b in zip(rg, rg[1:]):
    for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
bm.faces.new(rg[0][::-1]); bm.faces.new(rg[-1]); T.append(obj("kessel", bm, "schwarz", 40)); T += [cyl("su", (0, 0, .955), (0, 0, .965), .160, "suppe", 32), box("kl", (.08, .05, 1.08), (.02, .02, .34), "holz", .006, 2, (.45, "Y"))]
join("Kochstelle", T); export("kochstelle")
reset(); T = [box("br", (0, .035, 1.55), (.72, .03, .72), "bretter", .004), cyl("ps", (-.22, .10, 0), (-.05, .05, 1.9), .025, "holz", 10), cyl("ps2", (.22, .10, 0), (.05, .05, 1.9), .025, "holz", 10), cyl("ps3", (0, .75, 0), (0, .06, 1.85), .022, "holz", 10)]
for r_, m_, d_ in ((.27, "schwarz", .0), (.225, "papier", .003), (.18, "rot_klein", .006), (.13, "papier", .009), (.08, "rot_klein", .012), (.03, "gelb_klein", .015)): T.append(cyl("ri", (0, .02, 1.55), (0, .004 - d_, 1.55), r_, m_, 40))
join("Dartscheibe", T); export("dartscheibe")
print("FERTIG raupe")
