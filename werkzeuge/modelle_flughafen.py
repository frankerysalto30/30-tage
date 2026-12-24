"""Baut die Einrichtung des grossen Flughafens. Aufruf: blender -b -P werkzeuge/modelle_flughafen.py
Achsen wie in modelle_erzeugen.py: Vorderseite zeigt nach -y (in Godot +z)."""
import os, re
_q = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "modelle_erzeugen.py")).read()
exec(_q[:_q.index("# ---------- Koffer: liegt flach")])            # Bausteine box, cyl, tube, lathe, join, export
exec(_q[_q.index("def beute(n, T):"):_q.index("def gefaltet")])
exec(_q[_q.index("def brett("):_q.index("# Palette 1,2 x 0,8")])
exec(_q[_q.index("def poly("):_q.index('reset(); waffe("golfschlaeger"')])
random.seed(21)
def platte(p, d, m, bevel=.004):
    """Flaeche aus Punkten p, um d ausgezogen"""
    bm = bmesh.new(); a = [bm.verts.new(q) for q in p]; b = [bm.verts.new(Vector(q) + Vector(d)) for q in p]; bm.faces.new(a); bm.faces.new(b[::-1])
    for i in range(len(p)): bm.faces.new((a[i], b[i], b[(i + 1) % len(p)], a[(i + 1) % len(p)]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return obj("pl", bm, m, 30, bevel)
def zwei(n, T, deckel, D, angel):
    """Modell mit beweglichem Teil: Knoten 'Deckel' dreht sich um den Punkt angel"""
    join(n, T); join("Deckel", D, angel); export(deckel)

# Rolltor als zwei Teile: Rahmen und Panzer (Panzer faehrt hoch)
def tor(datei, W, Hh, m):
    reset(); bm = bmesh.new(); n = int(Hh * 12); prev = None
    for i in range(n * 4 + 1):
        z = Hh * i / (n * 4); y = .018 * abs(math.sin(math.pi * i / 4)) ** .6; r = [bm.verts.new((s * W / 2, -y, z)) for s in (-1, 1)]
        if prev: bm.faces.new((prev[0], prev[1], r[1], r[0]))
        prev = r
    P = [obj("l", bm, m, 50)]; o2 = P[0].copy(); o2.data = P[0].data.copy(); bpy.context.collection.objects.link(o2); o2.data.transform(Matrix.Diagonal((1, -1, 1, 1))); o2.data.flip_normals()
    P += [o2, box("u", (0, 0, .04), (W, .07, .08), "gummi", .006), box("g", (0, -.05, .85), (.32, .04, .05), "metall", .008)]
    T = [box("ka", (0, 0, Hh + .20), (W + .3, .46, .42), "lack_dunkel", .01)] + [box("sch", (s * (W / 2 + .06), 0, Hh / 2), (.12, .20, Hh), "metall", .006) for s in (-1, 1)]
    zwei("Rahmen", T, datei, P, (0, 0, 0))
tor("tor", 4.4, 3.2, "lack_hell")
# Tuer: Rahmen und Blatt; Angel links
reset(); T = [box("r", (s * .545, 0, 1.075), (.09, .34, 2.15), "rahmen", .006) for s in (-1, 1)] + [box("o", (0, 0, 2.17), (1.18, .34, .10), "rahmen", .006)]
D = [box("b", (0, 0, 1.055), (.98, .055, 2.09), "lack_hell", .004), box("f", (.18, 0, 1.55), (.20, .060, .62), "glas_optik", .004), box("fr", (.18, 0, 1.55), (.26, .058, .68), "rahmen", .004), box("s", (0, 0, .14), (.90, .062, .22), "metall", .003)]
for y in (-.055, .055): D += [cyl("k", (.40, 0, 1.03), (.40, y, 1.03), .011, "metall", 12), tube("g", [(.40, y, 1.03), (.27, y, 1.03)], .010, "metall", .02, 8), cyl("ro", (.40, y * .5, 1.03), (.40, y * .62, 1.03), .026, "metall", 20)]
zwei("Rahmen", T, "tuer", D, (-.49, 0, 0))
# Check-in-Schalter 2,4 m breit
reset(); T = [box("k", (0, .1, .52), (1.35, .62, 1.04), "holz", .008), box("p", (0, .05, 1.065), (1.45, .78, .045), "lack_dunkel", .010), box("s", (0, -.215, .06), (1.35, .02, .12), "metall", .002), box("st", (0, -.222, .62), (1.30, .012, .06), "gelb", .002), box("w", (1.12, .15, .17), (.72, 1.1, .34), "metall", .01), box("bd", (1.12, .12, .355), (.60, 1.0, .035), "gummi", .012), box("sw", (.80, .2, .55), (.05, .9, .44), "lack_dunkel", .01), box("sw2", (1.46, .2, .55), (.05, .9, .44), "lack_dunkel", .01),
     box("m", (-.30, .22, 1.36), (.48, .04, .30), "schwarz", .008), box("bs", (-.30, .243, 1.36), (.44, .004, .26), "bildschirm", 0), cyl("mf", (-.30, .22, 1.08), (-.30, .22, 1.24), .022, "metall", 14), box("mb", (-.30, .22, 1.095), (.22, .17, .014), "schwarz", .004), box("ta", (-.28, .42, 1.10), (.42, .14, .022), "schwarz", .004), box("dr", (.38, .22, 1.17), (.26, .30, .16), "lack_dunkel", .015), box("pf", (0, .12, 2.35), (2.3, .10, .50), "schwarz", .01), cyl("a1", (-1.05, .12, 2.6), (-1.05, .12, 3.4), .018, "metall", 10), cyl("a2", (1.05, .12, 2.6), (1.05, .12, 3.4), .018, "metall", 10)]
join("Checkin", T); export("checkin")
# Sicherheitskontrolle: Torsonde und Roentgengeraet
reset(); T = [box("s", (s * .47, 0, 1.08), (.10, .52, 2.16), "lack_hell", .02, 3) for s in (-1, 1)] + [box("o", (0, 0, 2.23), (1.04, .52, .15), "lack_hell", .02, 3), box("l", (0, -.262, 2.23), (.30, .01, .05), "rot", 0)] + [box("lp", (s * .47, -.262, 1.3), (.025, .006, 1.2), "gelb", 0) for s in (-1, 1)]
join("Sonde", T); export("torsonde")
reset(); T = [box("k", (0, 0, 1.0), (1.25, .92, 1.12), "lack_hell", .04, 3), box("u", (0, 0, .30), (3.6, .74, .30), "lack_dunkel", .02), box("b", (0, 0, .615), (3.7, .60, .05), "gummi", .02), box("ho", (0, 0, .82), (1.27, .64, .40), "schwarz", 0)] + [box("w", (x, s * .37, .64), (3.7 / 2 - .6, .03, .10), "metall", .004) for x in (-1.22, 1.22) for s in (-1, 1)] + [box("f", (x, y, .08), (.10, .10, .16), "metall", .004) for x in (-1.6, -.5, .5, 1.6) for y in (-.28, .28)] + [box("lp", (0, -.463, 1.25), (.5, .006, .14), "gelb", .002), box("la", (s * .64, 0, .82) if False else (.0, 0, 1.585), (.18, .18, .05), "rot", .01)]
for s in (-1, 1): T += [box("lam", (s * .642, (i - 2.5) * .10, .80), (.006, .094, .36), "gummi", 0) for i in range(6)]
join("Roentgen", T); export("roentgen")
# Ladenregal, 1,2 m, zweiseitig, mit Resten
def ware(x, z, y, w, art):
    T = []; a = x
    while a < x + w:
        b = random.uniform(.05, .11); h = random.uniform(.08, .22)
        if random.random() < .45: T.append(box("w", (a + b / 2, y + random.uniform(-.05, .05), z + h / 2), (b * .92, random.uniform(.05, .14), h), random.choice(art), .003, 1, (random.uniform(-.25, .25), "Z")))
        a += b
    return T
def regal(datei, art, holz=False):
    reset(); m = "holz" if holz else "lack_hell"; T = [box("r", (0, 0, .82), (1.2, .03, 1.62), m, .003), box("s", (0, 0, .06), (1.2, .78, .12), "lack_dunkel", .004)] + [box("sw", (s * .605, 0, .82), (.025, .80, 1.64), m, .004) for s in (-1, 1)]
    for z in (.14, .52, .88, 1.24):
        for s in (-1, 1): T += [box("b", (0, s * .20, z), (1.19, .37, .022), m, .002), box("l", (0, s * .392, z + .003), (1.19, .010, .035), "gelb" if not holz else "metall", 0)] + ware(-.56, z + .012, s * .24, 1.1, art)
    join("Regal", T); export(datei)
regal("regal_laden", ["verpackung", "rot_klein", "karton", "papier", "stoff_blau", "gelb_klein"]); regal("regal_buch", ["stoff_blau", "papier", "rot_klein", "leder", "karton"], True); regal("regal_duty", ["braunglas", "verpackung", "karton", "papier"])
# Schwerlastregal 2,7 x 1,1 x 4,2 mit Paletten und Kartons
def karton(c, s, r=0, m="karton"): return [box("k", c, s, m, .006, 1, (r, "Z")), box("kb", (c[0], c[1], c[2] + s[2] / 2 + .001), (s[0] * .99, .05, .002), "klebeband", 0, 1, (r, "Z"))]
for v in range(2):
    reset(); T = []
    for x in (-1.35, 1.35):
        for y in (-.5, .5): T.append(box("st", (x, y, 2.1), (.10, .07, 4.2), "stoff_blau", .006))
        for i in range(5): T.append(box("di", (x, 0, .5 + i * .8), (.03, 1.06, .04), "metall", 0, 1, ((-1) ** i * .55, "X")))
    for z in (.95, 2.25, 3.55):
        for y in (-.5, .5): T.append(box("tr", (0, y, z), (2.62, .05, .13), "gelb" if False else "rot", .005))
        T.append(box("bo", (0, 0, z + .055), (2.6, 1.02, .02), "metall", 0))
    for z in (0, 1.03, 2.33):
        for x in (-.66, .66):
            if random.random() < .25: continue
            T += [brett("pa", (x, y, z + .06), (1.15, .10, .10)) for y in (-.34, 0, .34)] + [brett("pd", (x, -.36 + i * .18, z + .125), (1.15, .13, .02)) for i in range(5)]; h = z + .14
            for i in range(random.randint(1, 5)): sx, sy, sz = random.uniform(.3, .55), random.uniform(.3, .45), random.uniform(.22, .42); T += karton((x + random.uniform(-.28, .28), (-.2 if i % 2 else .2) + random.uniform(-.05, .05), h + sz / 2 + (.0 if i < 2 else .36)), (sx, sy, sz), random.uniform(-.2, .2))
    join("Lager", T); export(f"regal_lager{v + 1}")
# Durchsuchbar: Holzkiste, Metallspind, Werkzeugschrank, Vorratskiste, Kuehltruhe
reset(); T = [brett("w", (0, s * .38, .11 + i * .20), (1.1, .025, .18)) for s in (-1, 1) for i in range(3)] + [brett("w", (s * .54, 0, .11 + i * .20), (.025, .74, .18)) for s in (-1, 1) for i in range(3)] + [brett("e", (x, y, .31), (.06, .06, .62)) for x in (-.50, .50) for y in (-.34, .34)] + [brett("bo", (0, 0, .03), (1.06, .74, .03))]
D = [brett("d", (0, -.32 + i * .16, .645), (1.14, .15, .025)) for i in range(5)] + [brett("dl", (x, 0, .625), (.08, .72, .02)) for x in (-.4, .4)]; zwei("Kiste", T, "kiste_holz", D, (0, .40, .635))
reset(); T = [box("r", (0, .235, .92), (.60, .02, 1.80), "lack_dunkel", .003), box("b", (0, 0, .04), (.60, .48, .08), "lack_dunkel", .003), box("o", (0, 0, 1.82), (.60, .48, .03), "lack_dunkel", .003)] + [box("s", (s * .29, 0, .92), (.02, .48, 1.80), "lack_dunkel", .003) for s in (-1, 1)] + [box("f", (0, .01, 1.48), (.56, .44, .02), "lack_dunkel", .002), cyl("st", (-.28, .02, 1.40), (.28, .02, 1.40), .010, "metall", 10)]
D = [box("t", (0, -.24, .94), (.57, .022, 1.74), "lack_hell", .004), box("g", (.20, -.258, 1.0), (.022, .018, .13), "metall", .004), box("sch", (0, -.2525, 1.66), (.16, .003, .06), "papier", 0)] + [box("l", (0, -.2525, 1.50 - i * .035), (.30, .003, .012), "schwarz", 0) for i in range(5)]; zwei("Spind", T, "spind", D, (-.285, -.24, 0))
reset(); T = [box("u", (0, 0, .27), (1.0, .52, .50), "lack_dunkel", .02), box("ri", (0, 0, .43), (1.02, .54, .03), "metall", .004), box("i", (0, 0, .515), (.94, .46, .012), "schwarz", 0)] + [box("e", (x, y, .27), (.05, .05, .52), "metall", .008) for x in (-.49, .49) for y in (-.25, .25)]
D = [box("d", (0, 0, .565), (1.0, .52, .09), "lack_dunkel", .02), box("v", (-.28, -.265, .52), (.06, .02, .09), "metall", .004), box("v", (.28, -.265, .52), (.06, .02, .09), "metall", .004), box("g", (0, -.27, .50), (.20, .02, .025), "metall", .006), box("st", (0, 0, .6105), (.5, .12, .001), "gelb", 0)]; zwei("Box", T, "kiste_metall", D, (0, .26, .52))
reset(); T = [box("u", (0, 0, .41), (1.3, .66, .80), "lack_hell", .03), box("i", (0, 0, .812), (1.18, .54, .008), "schwarz", 0), box("li", (0, -.335, .62), (1.28, .006, .10), "stoff_blau", 0)]; D = [box("d", (0, 0, .85), (1.3, .66, .07), "lack_hell", .02), box("g", (0, -.34, .85), (.3, .03, .03), "metall", .008)]; zwei("Truhe", T, "truhe", D, (0, .33, .82))
# Fluggeraete-Trolley
reset(); T = [box("k", (0, .01, .53), (.30, .78, .92), "metall", .015), box("t", (0, 0, 1.01), (.32, .82, .03), "lack_dunkel", .01)] + [cyl("r", (x - .012, y, .035), (x + .012, y, .035), .035, "gummi", 16) for x in (-.11, .11) for y in (-.32, .32)]; D = [box("d", (0, -.392, .53), (.285, .02, .88), "metall", .008), box("g", (0, -.41, .90), (.16, .02, .025), "rot", .006)]; zwei("Trolley", T, "trolley", D, (-.143, -.39, .1))
# Waffencontainer (6 m) mit Tueren an der Stirnseite (-y)
reset(); W, L, Hh = 2.44, 6.0, 2.6; T = [box("bo", (0, 0, .08), (W, L, .16), "schwarz", .01)]
def wellen(x0, y0, x1, y1, m="container"):
    bm = bmesh.new(); prev = None; d = Vector((x1 - x0, y1 - y0, 0)); q = Vector((-d.y, d.x, 0)).normalized(); n = int(d.length / .07)
    for i in range(n + 1):
        t = i / n; tief = .035 if i % 4 in (1, 2) else 0; p = Vector((x0, y0, 0)) + d * t + q * tief; r = [bm.verts.new((p.x, p.y, z)) for z in (.16, Hh - .10)]
        if prev: bm.faces.new((prev[0], r[0], r[1], prev[1]))
        prev = r
    a = obj("w", bm, m, 20); b = a.copy(); b.data = a.data.copy(); bpy.context.collection.objects.link(b); b.data.flip_normals(); return [a, b]
T += wellen(-W / 2, -L / 2, -W / 2, L / 2) + wellen(W / 2, L / 2, W / 2, -L / 2) + wellen(-W / 2, L / 2, W / 2, L / 2) + [box("da", (0, 0, Hh - .05), (W, L, .06), "container", .01)]
for x in (-W / 2, W / 2): T += [box("ec", (x, y, Hh / 2), (.12, .12, Hh), "container", .01) for y in (-L / 2, L / 2)] + [box("ho", (x, 0, z), (.10, L, .12), "container", .01) for z in (.09, Hh - .05)]
for y in (-L / 2, L / 2): T += [box("qu", (0, y, z), (W, .10, .12), "container", .01) for z in (.09, Hh - .05)]
T += [box("ks", (-.75, 1.5 - i * 1.1, .42), (.7, .95, .5), "lack_dunkel", .02) for i in range(3)] + [box("ri", (.95, 1.2, 1.2 + i * .5), (.35, 3.2, .03), "metall", .003) for i in range(2)]
D = []
for s in (-1, 1): D += [box("t", (s * .58, -L / 2 - .02, Hh / 2 + .01), (1.13, .05, Hh - .24), "container", .012)] + [cyl("st", (s * x, -L / 2 - .07, .2), (s * x, -L / 2 - .07, Hh - .2), .016, "metall", 12) for x in (.22, .85)] + [box("gr", (s * .45, -L / 2 - .09, 1.1), (.42, .02, .035), "metall", .005)]
D.append(box("wa", (.58, -L / 2 - .047, 1.75), (.62, .004, .42), "gelb", 0))
join("Container", T); join("Deckel", D, (-W / 2, -L / 2, 0)); export("container")
# Frachtcontainer als Kulisse
for n_, m in (("a", "stoff_blau"), ("b", "rot")):
    reset(); T = wellen(-W / 2, -L / 2, -W / 2, L / 2, m) + wellen(W / 2, L / 2, W / 2, -L / 2, m) + wellen(-W / 2, L / 2, W / 2, L / 2, m) + [box("t", (0, -L / 2, Hh / 2), (W, .06, Hh - .2), m, .01), box("da", (0, 0, Hh - .05), (W, L, .06), m, .01), box("bo", (0, 0, .08), (W, L, .16), "schwarz", .01)] + [box("ec", (x, y, Hh / 2), (.12, .12, Hh), m, .01) for x in (-W / 2, W / 2) for y in (-L / 2, L / 2)] + [cyl("st", (x, -L / 2 - .05, .2), (x, -L / 2 - .05, Hh - .2), .016, "metall", 12) for x in (-.85, -.25, .25, .85)]
    join("Frachtcontainer", T); export("frachtcontainer_" + n_)
# Gabelstapler
reset(); T = [box("k", (0, .25, .62), (1.05, 1.5, .62), "gelb", .07, 3), box("gg", (0, 1.0, .72), (1.02, .36, .84), "schwarz", .10, 3), box("si", (0, .35, 1.02), (.50, .50, .14), "leder", .05, 3), box("sl", (0, .60, 1.32), (.48, .12, .52), "leder", .05, 3), box("ar", (0, -.42, 1.05), (.80, .12, .40), "schwarz", .03), cyl("lr", (0, -.28, 1.22), (0, -.10, 1.34), .018, "schwarz", 12), lathe("lk", [(.15, 0), (.17, .012), (.15, .024)], "gummi", 24, (0, -.08, 1.35))]
for x in (-.46, .46): T += [tube("d", [(x, -.42, 1.0), (x, -.32, 2.12), (x, .85, 2.12), (x, .98, 1.1)], .028, "schwarz", .10, 10), box("m", (x * .72, -.72, 1.12), (.09, .14, 2.16), "metall", .008), box("z", (x * .62, -1.32, .09), (.12, 1.10, .045), "metall", .006), box("zv", (x * .62, -.80, .42), (.12, .05, .70), "metall", .004), cyl("rv", (x - .10 * (1 if x > 0 else -1) * 0, -.32, .30), (x + (.16 if x > 0 else -.16), -.32, .30), .30, "gummi", 28, bevel=.02), cyl("rh", (x, .86, .24), (x + (.14 if x > 0 else -.14), .86, .24), .24, "gummi", 28, bevel=.02), cyl("nv", (x + (.17 if x > 0 else -.17), -.32, .30), (x + (.18 if x > 0 else -.18), -.32, .30), .15, "metall", 20)]
T += [box("dq", (0, .27, 2.12), (.92, .06, .03), "schwarz", 0), box("q", (0, -.74, 2.16), (.74, .10, .08), "metall", .006), box("q2", (0, -.74, .55), (.74, .08, .10), "metall", .006), cyl("zy", (0, -.70, .3), (0, -.70, 2.0), .035, "metall", 14)] + [box("dg", (0, y, 2.125), (.90, .03, .025), "schwarz", 0) for y in (-.12, .02, .16, .38, .52, .66)]; join("Stapler", T); export("gabelstapler")
# Tankwagen (Quelle fuer Kerosin)
reset(); prof = [(.02, 0), (.8, .0), (1.02, .12), (1.05, .3), (1.05, 4.6), (1.02, 4.78), (.8, 4.9), (.02, 4.9)]; ta = lathe("ta", prof, "metall", 40); ta.data.transform(Matrix.Rotation(-math.pi / 2, 4, "X")); ta.data.transform(Matrix.Diagonal((1.05, 1, .88, 1))); ta.data.transform(Matrix.Translation((0, -1.4, 1.95)))
T = [ta, box("ra", (0, .4, .82), (.9, 7.0, .22), "schwarz", .02), box("ka", (0, -2.55, 1.62), (2.2, 1.75, 1.75), "gelb", .12, 3), box("ws", (0, -3.40, 2.02), (1.9, .10, .75), "schwarz", .03), box("st", (0, -3.50, .85), (2.2, .20, .36), "schwarz", .04), box("wa", (0, 1.05, 1.95), (1.92, 1.4, .30), "gelb", .02)] + [box("ss", (s * 1.10, -2.65, 2.02), (.03, .95, .68), "schwarz", .02) for s in (-1, 1)] + [box("li", (s * .80, -3.615, .88), (.30, .03, .16), "roehre", .02) for s in (-1, 1)]
for x in (-.95, .95):
    for y in (-2.6, 1.6, 2.7): T += [cyl("r", (x - .16, y, .50), (x + .16, y, .50), .50, "gummi", 32, bevel=.04), cyl("n", (x - .165, y, .50), (x + .165, y, .50), .26, "metall", 20)]
T += [box("sk", (1.06, .3, 1.05), (.36, 1.5, .62), "lack_hell", .02), box("skg", (1.25, .3, 1.05), (.012, 1.3, .48), "lack_dunkel", .004), tube("sl", [(1.26, .1, 1.1), (1.42, .1, .95), (1.44, .3, .5), (1.40, .8, .12), (1.45, 1.4, .06), (1.9, 1.9, .05)], .035, "gummi", .25, 12), cyl("za", (1.88, 1.88, .05), (2.10, 2.12, .05), .045, "rot", 14)]; join("Tankwagen", T); export("tankwagen")
# Kleines Fluchtflugzeug: Hochdecker mit zwei Propellern. Nase zeigt nach -y
reset(); T = []; bm = bmesh.new(); n = 28; rs = []
for y, w, h, z in [(-4.95, .06, .06, 1.62), (-4.8, .28, .26, 1.60), (-4.3, .55, .50, 1.58), (-3.7, .72, .66, 1.60), (-3.1, .80, .92, 1.78), (-2.4, .84, 1.02, 1.86), (1.6, .84, 1.02, 1.86), (3.0, .66, .82, 2.02), (4.6, .40, .52, 2.26), (5.9, .14, .22, 2.45), (6.1, .04, .06, 2.47)]:
    r = []
    for i in range(n): a = 2 * math.pi * i / n; c, s = math.cos(a), math.sin(a); e = .72; r.append(bm.verts.new((math.copysign(abs(c) ** e, c) * w, y, z + math.copysign(abs(s) ** e, s) * h)))
    rs.append(r)
for a, b in zip(rs, rs[1:]):
    for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
bm.faces.new(rs[0]); bm.faces.new(rs[-1][::-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); T.append(obj("rumpf", bm, "flugzeug", 50))
def fluegel(p, d, m):
    """Fluegelprofil zwischen innen und aussen: p = [(x, y_vorn, tiefe, z), ...]"""
    bm = bmesh.new(); rs = []
    for x, y, t, z in p: rs.append([bm.verts.new((x, y + t * u, z + d * t * h)) for u, h in ((0, .1), (.05, .45), (.25, .75), (.55, .6), (1, .05), (.55, -.25), (.25, -.35), (.05, -.2))])
    for a, b in zip(rs, rs[1:]):
        for i in range(8): bm.faces.new((a[i], a[(i + 1) % 8], b[(i + 1) % 8], b[i]))
    bm.faces.new(rs[0]); bm.faces.new(rs[-1][::-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return obj("fl", bm, m, 40)
T.append(fluegel([(-8.6, -1.35, 1.35, 3.02), (-2, -1.55, 1.75, 2.90), (2, -1.55, 1.75, 2.90), (8.6, -1.35, 1.35, 3.02)], .16, "flugzeug")); T.append(fluegel([(-2.9, 5.0, .9, 2.75), (0, 4.8, 1.2, 2.75), (2.9, 5.0, .9, 2.75)], .12, "flugzeug"))
T.append(platte([(-.05, 3.9, 2.7), (-.05, 4.9, 4.45), (-.05, 5.75, 4.45), (-.05, 6.0, 2.5)], (.10, 0, 0), "leitwerk", .03)); D = []
for s in (-1, 1):
    x = s * 2.55; k = lathe("go", [(.05, 0), (.20, .06), (.33, .35), (.36, .9), (.33, 1.7), (.20, 2.4), (.05, 2.75)], "leitwerk", 26); k.data.transform(Matrix.Rotation(-math.pi / 2, 4, "X")); k.data.transform(Matrix.Translation((x, -2.65, 2.62))); T.append(k)
    T += [cyl("ei", (x, -2.62, 2.40), (x, -2.3, 2.38), .11, "schwarz", 16), tube("af", [(x + s * .32, -1.7, 2.5), (x + s * .52, -1.45, 2.42)], .06, "metall", .05, 10), tube("str", [(s * .72, -.55, 1.05), (s * 3.3, -.75, 2.90)], .055, "flugzeug", .01, 10)]
    T += [tube("fw", [(s * .55, -.35, 1.05), (s * 1.45, -.25, .48)], .07, "metall", .01, 10), cyl("ra", (s * 1.45, -.25, .42), (s * 1.70, -.25, .42), .42, "gummi", 28, bevel=.05), cyl("rn", (s * 1.70, -.25, .42), (s * 1.715, -.25, .42), .20, "metall", 18)]
    T += [box("sf", (s * .835, -1.3 + i * .82, 2.12), (.02, .46, .42), "schwarz", .05, 3) for i in range(4)]
    P = [lathe("sp", [(.02, 0), (.10, .04), (.15, .16), (.16, .24)], "metall", 20)]; P[0].data.transform(Matrix.Rotation(-math.pi / 2, 4, "X")); P[0].data.transform(Matrix.Translation((x, -2.90, 2.62)))
    for i in range(3):
        a = i * 2 * math.pi / 3; b = box("bl", (0, 0, .62), (.17, .025, 1.05), "schwarz", .011, 2, (.35, "Z")); sp = box("bs", (0, 0, 1.12), (.165, .027, .10), "gelb", .008, 2, (.35, "Z"))
        for q in (b, sp): q.data.transform(Matrix.Rotation(a, 4, "Y")); q.data.transform(Matrix.Translation((x, -2.78, 2.62))); P.append(q)
    D.append((P, (x, -2.78, 2.62)))
T += [box("fr", (0, -3.18, 2.42), (1.30, .85, .42), "schwarz", .16, 4, (-.50, "X")), box("fst", (0, -3.2, 2.44), (.05, .90, .44), "flugzeug", .01, 2, (-.50, "X")), box("ts", (-.86, 1.05, 1.80), (.02, .95, 1.30), "lack_hell", .02), box("tg", (-.875, .75, 1.75), (.02, .14, .03), "metall", .004), box("st1", (0, 0, 1.90), (1.70, 6.2, .10), "stoff_blau", .01) if False else box("sr", (-.850, .5, 1.42), (.02, 5.4, .09), "stoff_blau", 0), box("sr", (.850, .5, 1.42), (.02, 5.4, .09), "stoff_blau", 0), tube("bf", [(0, -4.05, 1.1), (0, -4.15, .40)], .06, "metall", .01, 10), cyl("br", (-.10, -4.15, .30), (.10, -4.15, .30), .30, "gummi", 26, bevel=.04), box("tr", (-1.05, 1.05, .62), (.36, .5, .03), "metall", .004)]
join("Rumpf", T)
for i, (P, o) in enumerate(D): join(f"Propeller{i + 1}", P, o)
export("fluchtflugzeug")
# Kleinkram: Tisch, Stuhl, Buerotisch, Funkgeraet, Grilltheke, Kasse, Generator, Notiz, Feldbett, Trennwand
reset(); T = [cyl("p", (0, 0, .72), (0, 0, .75), .36, "holz", 32, bevel=.006), cyl("f", (0, 0, .03), (0, 0, .72), .035, "metall", 16), cyl("b", (0, 0, 0), (0, 0, .03), .22, "lack_dunkel", 28, bevel=.008)]; join("Tisch", T); export("bistrotisch")
reset(); T = [box("s", (0, 0, .45), (.40, .40, .03), "rot", .012, 3), box("l", (0, .19, .74), (.38, .025, .30), "rot", .012, 3)] + [tube("b", [(x, -.17, 0), (x, -.17, .44), (x, .18, .44), (x, .20, 0)], .011, "metall", .04, 8) for x in (-.18, .18)] + [tube("r", [(x, .18, .44), (x, .20, .86)], .011, "metall", .02, 8) for x in (-.16, .16)]; join("Stuhl", T); export("bistrostuhl")
reset(); T = [box("p", (0, 0, .74), (1.6, .76, .035), "holz", .004), box("c", (.52, .02, .36), (.42, .66, .70), "lack_hell", .008)] + [box("sg", (.52, -.318, .16 + i * .22), (.36, .012, .19), "lack_dunkel", .003) for i in range(3)] + [box("bn", (-.76, y, .36), (.04, .04, .72), "metall", .004) for y in (-.33, .33)] + [box("m", (-.2, .18, 1.02), (.52, .04, .32), "schwarz", .008), box("mb", (-.2, .16, 1.02), (.48, .004, .28), "bildschirm", 0), cyl("mf", (-.2, .18, .76), (-.2, .18, .90), .02, "metall", 12), box("ta", (-.2, -.12, .768), (.44, .15, .02), "schwarz", .004)] + [box("pa", (.42 + random.uniform(-.1, .1), -.05, .760 + i * .002), (.21, .29, .002), "papier", 0, 1, (random.uniform(-.5, .5), "Z")) for i in range(5)]; join("Schreibtisch", T); export("schreibtisch")
reset(); T = [box("k", (0, 0, .13), (.52, .34, .26), "lack_dunkel", .012, 3), box("f", (0, -.172, .13), (.49, .008, .22), "metall_klein", .003), box("an", (-.10, -.178, .175), (.20, .006, .07), "bildschirm_gruen", 0), lathe("kn", [(.001, 0), (.030, 0), (.028, .022), (.001, .024)], "schwarz_klein", 24)] + [cyl("kk", (.06 + i * .055, -.176, .08), (.06 + i * .055, -.192, .08), .014, "schwarz_klein", 16) for i in range(3)] + [box("lt", (-.10, -.178, .07), (.20, .005, .07), "schwarz_klein", 0), tube("gr", [(-.27, -.12, .12), (-.31, -.12, .13), (-.31, .12, .13), (-.27, .12, .12)], .008, "metall_klein", .02, 8), cyl("ant", (.22, .12, .26), (.22, .12, 1.25), .004, "metall_klein", 8, .002), box("mi", (.36, -.16, .035), (.055, .09, .035), "schwarz_klein", .010, 3), tube("ka", [(.34, -.12, .04), (.34, .0, .02), (.30, -.10, .02), (.24, -.17, .05)], .004, "schwarz_klein", .03, 8)]
T[3].data.transform(Matrix.Rotation(math.pi / 2, 4, "X")); T[3].data.transform(Matrix.Translation((.16, -.172, .17))); join("Funk", T); export("funkgeraet")
reset(); T = [box("k", (0, 0, .46), (2.4, .75, .92), "metall", .010), box("g", (-.5, 0, .935), (1.1, .62, .03), "kohle", .004), box("fr", (.72, 0, .93), (.5, .5, .02), "schwarz", .004), box("ha", (0, .08, 2.15), (2.5, .95, .45), "metall", .05, 2), box("hf", (0, -.38, 1.95), (2.5, .02, .10), "metall", .003), box("wa", (0, .42, 1.45), (2.5, .02, 1.0), "metall", .002)] + [box("l", (-.95 + i * .10, 0, .955), (.05, .60, .012), "metall", 0) for i in range(10)] + [cyl("kn", (-.9 + i * .25, -.376, .75), (-.9 + i * .25, -.40, .75), .025, "schwarz", 16) for i in range(6)]; join("Grill", T); export("grill")
reset(); T = [box("k", (0, 0, .50), (2.0, .60, 1.0), "holz", .008), box("p", (0, 0, 1.02), (2.08, .70, .04), "lack_dunkel", .010), box("ka", (.45, .05, 1.12), (.34, .36, .15), "schwarz", .02), box("bs", (.45, .12, 1.32), (.30, .03, .22), "schwarz", .008, 2, (-.25, "X")), box("st", (0, -.302, .75), (1.95, .006, .10), "gelb", 0)]; join("Kasse", T); export("kasse")
reset(); T = [box("k", (0, 0, .58), (1.5, .75, .72), "gelb", .03), box("ra", (0, 0, .15), (1.6, .82, .10), "schwarz", .02), box("gi", (.72 + .035, 0, .58), (.012, .55, .45), "schwarz", 0), box("bf", (-.35, -.38, .70), (.42, .012, .26), "metall", .004), cyl("au", (.45, .1, .94), (.45, .1, 1.25), .035, "metall", 14), box("lp", (-.45, -.388, .76), (.05, .006, .03), "roehre", 0)] + [box("ls", (.30, -.378, .40 + i * .06), (.55, .006, .025), "schwarz", 0) for i in range(6)] + [cyl("r", (x, s * .42, .16), (x, s * .52, .16), .16, "gummi", 22, bevel=.01) for x in (-.55, .55) for s in (-1, 1)]; join("Generator", T); export("generator")
reset(); bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=8, y_segments=10, size=.5)
for v in bm.verts: v.co = (v.co.x * .148, v.co.y * .21, .004 + .006 * noise.noise(Vector((v.co.x * 3, v.co.y * 3, 1))) + .012 * max(0, abs(v.co.x) - .35) * 4)
o = obj("z", bm, "papier", 80); o2 = box("li", (0, .0, .006), (.10, .001, .0006), "schwarz_klein", 0); T = [o] + [box("li", (-.005 * (i % 3), .07 - i * .014, .009), (.105 - .02 * (i % 4 == 3), .0022, .0008), "schwarz_klein", 0) for i in range(10)] + [o2]; join("Notiz", T); export("notiz")
reset(); T = [box("w", (0, 0, .95), (2.4, .06, 1.7), "stoff_blau", .015)] + [box("p", (x, 0, .95), (.06, .08, 1.9), "metall", .008) for x in (-1.22, 1.22)] + [box("f", (x, 0, .02), (.08, .5, .04), "metall", .008) for x in (-1.22, 1.22)]; join("Trennwand", T); export("trennwand")
# Fuer Gegnerlager: Sandsaecke-Ersatz aus gestapelten Koffern als Deckung
reset(); T = []
for r in range(3):
    for i in range(4 - (r % 2)): T.append(box("ko", (-.95 + i * .64 + (r % 2) * .32, random.uniform(-.05, .05), .16 + r * .31), (.60, .44, .30), random.choice(["huelle", "leder", "huelle", "stoff_blau", "lack_dunkel"]), .045, 3, (random.uniform(-.09, .09), "Z")))
join("Barrikade", T); export("barrikade")
# ---------- neue Beute ----------
reset(); beute("kanister", [box("k", (0, 0, .19), (.17, .34, .34), "stoff_blau", .035, 4), box("r", (0, -.02, .20), (.174, .22, .05), "stoff_blau", .01), cyl("v", (0, .12, .35), (0, .12, .395), .028, "schwarz", 18), tube("g", [(0, -.13, .35), (0, -.11, .405), (0, .05, .405), (0, .07, .35)], .014, "stoff_blau", .03, 10), box("e", (.0865, 0, .20), (.001, .14, .12), "gelb", 0)])
reset(); beute("batterie", [box("k", (0, 0, .10), (.18, .30, .19), "schwarz", .010, 2), box("d", (0, 0, .205), (.184, .304, .025), "gelb", .006), cyl("p", (0, .09, .21), (0, .09, .24), .012, "messing", 14), cyl("p", (0, -.09, .21), (0, -.09, .24), .012, "messing", 14), tube("g", [(.05, -.12, .21), (.05, -.10, .26), (.05, .10, .26), (.05, .12, .21)], .008, "schwarz", .03, 8), box("e", (.0915, 0, .10), (.001, .20, .09), "papier", 0)])
reset(); beute("zuendkerzen", [box("k", (0, 0, .025), (.12, .17, .05), "karton", .002)] + [cyl("z", (x, -.05, .052), (x, .03, .052), .010, "papier", 14) for x in (-.036, 0, .036)] + [cyl("z2", (x, .03, .052), (x, .065, .052), .008, "metall", 12) for x in (-.036, 0, .036)])
reset(); beute("hydraulik", [lathe("f", [(.05, 0), (.055, .006), (.055, .17), (.045, .20), (.02, .215), (.02, .24), (.001, .24)], "rot", 26), lathe("e", [(.0555, .04), (.056, .042), (.056, .14), (.0555, .142)], "papier", 26)])
reset(); beute("enteiser", [box("k", (0, 0, .15), (.13, .22, .29), "stoff_blau", .025, 4), cyl("v", (0, .06, .29), (0, .06, .33), .022, "rot", 16), box("e", (.0655, 0, .15), (.001, .15, .15), "papier", 0)])
reset(); beute("karte", [box("k", (0, 0, .002), (.054, .086, .002), "papier", .0006), box("s", (0, .025, .0032), (.054, .016, .0004), "stoff_blau", 0), box("c", (0, -.012, .0032), (.022, .028, .0004), "metall", 0), tube("b", [(0, .046, .002), (-.05, .12, .002), (.05, .16, .002), (0, .046, .002)], .003, "stoff_blau", .02, 6)])
if False: beute("werkzeugkasten", [box("k", (0, 0, .09), (.20, .42, .17), "rot", .012, 2), box("d", (0, 0, .19), (.20, .42, .05), "rot", .015, 2), tube("g", [(0, -.10, .21), (0, -.09, .26), (0, .09, .26), (0, .10, .21)], .010, "schwarz", .02, 8)] + [box("v", (-.103, y, .165), (.01, .04, .06), "metall", .003) for y in (-.12, .12)])
reset(); beute("schokolade", [box("k", (0, 0, .006), (.075, .16, .011), "stoff_blau", .003), box("f", (0, .06, .0065), (.0755, .035, .0112), "metall", .003)])
reset(); beute("rucksack", [box("k", (0, 0, .12), (.32, .48, .22), "rucksack", .06, 5), box("t", (0, -.02, .22), (.24, .28, .08), "rucksack", .03, 4), tube("g", [(0, .20, .20), (0, .28, .21), (.02, .22, .10)], .010, "guertel", .02, 8)])
# ---------- weitere Waffen: Griff im Ursprung, Lauf nach +y, Klinge nach +z ----------
def waffe(n, T): join(n, T); export("waffe_" + n)
def rohr_y(n, prof, m, c): o = lathe(n, prof, m, 28); o.data.transform(Matrix.Rotation(-math.pi / 2, 4, "X")); o.data.transform(Matrix.Translation(c)); return o
reset(); waffe("hockeyschlaeger", [box("s", (0, 0, .28), (.019, .030, 1.10), "holz", .005, 2), box("g", (0, 0, -.16), (.024, .034, .22), "schwarz_klein", .007), poly("k", [(-.016, .82), (.018, .80), (.05, .855), (.27, .895), (.275, .965), (.03, .945), (-.014, .90)], .013, "holz", .004), box("t", (0, .15, .918), (.0145, .17, .072), "schwarz_klein", .003, 1, (.17, "X"))])
reset(); P = lathe("p", [(.001, 0), (.118, 0), (.138, .042), (.142, .042), (.122, -.006), (.001, -.006)], "waffenstahl", 40); P.data.transform(Matrix.Rotation(math.pi / 2, 4, "X")); P.data.transform(Matrix.Translation((0, .02, .32))); waffe("bratpfanne", [P, poly("g", [(-.008, -.09), (.012, -.09), (.012, .20), (-.006, .20)], .026, "schwarz_klein", .006), cyl("n", (0, .0, .17), (0, .012, .20), .012, "metall_klein", 12)])
reset(); T = [poly("sch", [(-.36, -.095), (-.36, .035), (-.22, .050), (-.06, .036), (.0, .030), (.34, .036), (.42, .034), (.42, .012), (.10, -.002), (.02, .0), (-.025, -.075), (-.055, -.080), (-.065, -.02), (-.16, -.035)], .042, "holz", .011), cyl("l", (0, .02, .052), (0, .72, .052), .0095, "waffenstahl", 22, .0078), cyl("vk", (0, -.075, .052), (0, .07, .052), .0165, "waffenstahl", 22), tube("rep", [(.014, -.045, .052), (.045, -.045, .042), (.062, -.045, .020)], .0052, "metall_klein", .01, 10), lathe("rk", [(.001, -.010), (.0095, -.006), (.0105, 0), (.0095, .006), (.001, .010)], "schwarz_klein", 16, (.064, -.045, .016)), box("sk", (0, -.363, -.03), (.040, .012, .128), "gummi", .004), rohr_y("zf", [(.0165, -.11), (.0205, -.10), (.0205, -.045), (.0135, -.025), (.0135, .11), (.0245, .15), (.0245, .20), (.0225, .20), (.0225, .19), (.001, .19)], "schwarz_klein", (0, .02, .105)), cyl("li", (0, -.089, .105), (0, -.088, .105), .0160, "glas_optik", 24), cyl("tu", (0, .06, .117), (0, .06, .134), .0095, "schwarz_klein", 18), tube("ab", [(0, .028, .004), (0, .072, -.006), (0, .064, -.030), (0, .020, -.032)], .0035, "waffenstahl", .012, 8), poly("abz", [(.036, .004), (.043, .004), (.046, -.020), (.040, -.020)], .007, "waffenstahl", .001)] + [box("mo", (0, y, .078), (.016, .020, .030), "waffenstahl", .002) for y in (-.03, .09)]; waffe("jagdgewehr", T)
reset(); T = [poly("gr", [(-.040, -.10), (-.004, -.10), (.020, .012), (-.022, .016)], .029, "schwarz_klein", .007), box("ge", (0, .055, .046), (.038, .27, .062), "waffenstahl", .010, 3), poly("mag", [(.070, .015), (.098, .015), (.108, -.165), (.080, -.170)], .021, "schwarz_klein", .003), cyl("l", (0, .18, .050), (0, .27, .050), .0095, "waffenstahl", 18), cyl("sd", (0, .20, .050), (0, .235, .050), .0145, "waffenstahl", 18), box("vg", (0, .150, .004), (.032, .070, .030), "schwarz_klein", .008, 3), box("sr", (0, .05, .080), (.018, .22, .007), "schwarz_klein", .001), box("ks", (0, .165, .095), (.004, .010, .024), "schwarz_klein", .001), tube("sc", [(.016, -.08, .058), (.016, -.27, .052), (.016, -.275, -.045), (-.016, -.275, -.045), (-.016, -.27, .052), (-.016, -.08, .058)], .0055, "waffenstahl", .012, 10), tube("ab", [(0, .024, .014), (0, .060, .0), (0, .056, -.024), (0, .016, -.026)], .0036, "schwarz_klein", .012, 8), poly("abz", [(.032, .012), (.040, .012), (.043, -.013), (.037, -.013)], .007, "waffenstahl", .001)] + [box("kh", (x, -.045, .091), (.005, .006, .018), "schwarz_klein", .0008) for x in (-.007, .007)]; waffe("mp", T)
reset(); T = [poly("sch", [(-.30, -.085), (-.30, .038), (-.10, .046), (.34, .040), (.36, .018), (.06, .002), (.0, .012), (-.024, -.080), (-.055, -.085), (-.062, -.015), (-.15, -.022)], .036, "schwarz_klein", .009), box("sw", (0, .16, .046), (.012, .38, .010), "metall_klein", .001), box("mi", (0, .325, .036), (.052, .05, .036), "waffenstahl", .008), tube("bg", [(-.30, .19, .040), (-.17, .29, .040), (0, .335, .040), (.17, .29, .040), (.30, .19, .040)], .0085, "waffenstahl", .10, 10), tube("sn", [(-.30, .19, .042), (0, .030, .054), (.30, .19, .042)], .0016, "papier", .001, 6), cyl("bo", (0, .03, .058), (0, .36, .058), .0036, "rot_klein", 10), cyl("sp", (0, .36, .058), (0, .39, .058), .0050, "metall_klein", 10, .0006), tube("fu", [(-.045, .345, .030), (-.05, .43, .030), (.05, .43, .030), (.045, .345, .030)], .005, "metall_klein", .02, 8), box("kh", (0, -.03, .084), (.022, .012, .024), "schwarz_klein", .002), box("kv", (0, .30, .078), (.004, .008, .030), "metall_klein", .0008), tube("ab", [(0, .028, .008), (0, .068, -.004), (0, .062, -.028), (0, .020, -.030)], .0036, "schwarz_klein", .012, 8), poly("abz", [(.036, .006), (.043, .006), (.046, -.018), (.040, -.018)], .007, "metall_klein", .001)]; waffe("armbrust", T)
def flasche(glas): return lathe("f", [(.001, -.10), (.036, -.10), (.040, -.092), (.040, .055), (.030, .085), (.0145, .115), (.0135, .165), (.0165, .168), (.0165, .180), (.011, .181), (.001, .176)], glas, 30)
reset(); waffe("molotow", [flasche("braunglas"), cyl("e", (0, 0, -.06), (0, 0, .03), .0405, "papier", 30), tube("t", [(0, 0, .165), (.002, .004, .205), (.022, .014, .222), (.040, .020, .190), (.048, .026, .150)], .0105, "kleid_b", .03, 9)])
reset(); waffe("leerflasche", [flasche("braunglas"), cyl("e", (0, 0, -.06), (0, 0, .03), .0405, "papier", 30)])
reset(); beute("bolzen", [T for i in range(4) for T in (cyl("b", (-.03 + i * .02, -.17, .008), (-.03 + i * .02, .13, .008), .0036, "rot", 10), cyl("s", (-.03 + i * .02, .13, .008), (-.03 + i * .02, .165, .008), .0052, "metall", 10, .0006), box("fe", (-.03 + i * .02, -.15, .008), (.014, .035, .001), "gelb", 0))])
# ---------- Bauwerke zum Verteidigen ----------
reset(); T = [brett("p", (s * .98, 0, .36), (.07, .07, .72)) for s in (-1, 1)] + [brett("f", (s * .98, 0, .02), (.10, .50, .04)) for s in (-1, 1)] + [tube("d", [(-.98, 0, z), (0, .0, z - .02), (.98, 0, z)], .0022, "metall_klein", .1, 6) for z in (.30, .56)]
for i in range(7): x = -.75 + i * .25; T += [cyl("do", (x, .0, .46 - .02 * (i % 2)), (x + .012, .01, .36 - .02 * (i % 2)), .034, "metall" if i % 3 else "rot", 20, bevel=.003), cyl("fa", (x, 0, .55), (x, 0, .46), .0012, "papier", 6)]
join("Alarm", T); export("alarm")
reset(); T = [brett("b", (0, -.17 + i * .17, .02), (1.3, .15, .035), ) for i in range(3)] + [brett("q", (x, 0, .0), (.10, .5, .02)) for x in (-.5, .5)]
for i in range(26):
    for j in range(5):
        if random.random() < .72: x, y = -.6 + i * .048 + random.uniform(-.012, .012), -.21 + j * .105 + random.uniform(-.02, .02); T.append(cyl("n", (x, y, .03), (x + random.uniform(-.008, .008), y + random.uniform(-.008, .008), .105), .0026, "metall", 6, .0006))
join("Nagelbrett", T); export("nagelbrett")
print("FERTIG")
