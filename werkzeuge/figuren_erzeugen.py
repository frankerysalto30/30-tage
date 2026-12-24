"""Baut die Menschen aus dem CC0-Grundkoerper von MakeHuman; Kleidung, Farben und Formen sind selbst erzeugt.
Einmalig: git clone --depth 1 https://github.com/makehumancommunity/makehuman /tmp/mh/a
Aufruf: MH=/tmp/mh/a/makehuman/data blender -b -P werkzeuge/figuren_erzeugen.py"""
import bpy, json, math, os, sys
import numpy as np
from mathutils import Vector, noise
MH = os.environ.get("MH", "/tmp/mh/a/makehuman/data"); OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "modelle")
V, F, G, g = [], [], [], ""
for z in open(MH + "/3dobjs/base.obj"):
    t = z.split()
    if not t: continue
    if t[0] == "v": V.append([float(x) for x in t[1:4]])
    elif t[0] == "g": g = t[1]
    elif t[0] == "f": F.append([int(x.split("/")[0]) - 1 for x in t[1:]]); G.append(g)
V = np.array(V)
def ziel(n, w):
    for z in open(f"{MH}/targets/macrodetails/{n}.target"):
        if z[0] == "#" or not z.strip(): continue
        a = z.split(); V[int(a[0])] += w * np.array([float(x) for x in a[1:4]])
ziel("caucasian-male-young", .6); ziel("asian-male-young", .4); ziel("universal-male-young-averagemuscle-averageweight", .7); ziel("universal-male-young-maxmuscle-averageweight", .3)
R = json.load(open(MH + "/rigs/default.mhskel")); W = json.load(open(MH + "/rigs/default_weights.mhw"))["weights"]
J = {k: V[v].mean(0) for k, v in R["joints"].items()}
V[:, 1] -= V[[i for f, gg in zip(F, G) if gg == "body" for i in f], 1].min(); J = {k: V[v].mean(0) for k, v in R["joints"].items()}
gr = V[[i for f, gg in zip(F, G) if gg == "body" for i in f], 1].max(); SK = 1.80 / gr; V *= SK; J = {k: v * SK for k, v in J.items()}
# ---- vereinfachtes Skelett: neuer Name -> (Anfang, Ende, Eltern, alte Knochen)
B = {"becken": ("root", "spine05", None), "bauch": ("spine05", "spine03", "becken"), "brust": ("spine03", "neck01", "bauch"), "hals": ("neck01", "head", "brust"), "kopf": ("head", None, "hals")}
for s in "LR":
    B.update({f"schulter.{s}": (f"clavicle.{s}", f"upperarm01.{s}", "brust"), f"oberarm.{s}": (f"upperarm01.{s}", f"lowerarm01.{s}", f"schulter.{s}"), f"unterarm.{s}": (f"lowerarm01.{s}", f"wrist.{s}", f"oberarm.{s}"), f"hand.{s}": (f"wrist.{s}", f"finger3-1.{s}", f"unterarm.{s}"),
              f"oberschenkel.{s}": (f"upperleg01.{s}", f"lowerleg01.{s}", "becken"), f"unterschenkel.{s}": (f"lowerleg01.{s}", f"foot.{s}", f"oberschenkel.{s}"), f"fuss.{s}": (f"foot.{s}", f"toe1-1.{s}", f"unterschenkel.{s}")})
    for n in range(1, 6):
        for k in range(1, 4): B[f"finger{n}{k}.{s}"] = (f"finger{n}-{k}.{s}", f"finger{n}-{k+1}.{s}" if k < 3 else None, f"hand.{s}" if k == 1 else f"finger{n}{k-1}.{s}")
start = {b[0]: n for n, b in B.items()}; alt = {}
for n in R["bones"]:
    q = n
    while q not in start: q = R["bones"][q]["parent"]
    alt[n] = start[q]
NB = list(B); idx = {n: i for i, n in enumerate(NB)}; GW = np.zeros((len(V), len(NB)))
for o, l in W.items():
    for i, w in l: GW[i, idx[alt[o]]] += w
GW /= np.maximum(GW.sum(1, keepdims=True), 1e-9)
def teil(*n): return GW[:, [idx[x] for x in NB if x.split(".")[0].rstrip("0123456789") in n or x in n or x.split(".")[0] in n]].sum(1)
KF = [f for f, gg in zip(F, G) if gg == "body"]
E = np.array(sorted({tuple(sorted((f[i], f[(i + 1) % len(f)]))) for f in KF for i in range(len(f))}))
def glatt(P, n, w=.5, maske=None):
    P = P.copy()
    for _ in range(n):
        S = np.zeros_like(P); C = np.zeros(len(P)); np.add.at(S, E[:, 0], P[E[:, 1]]); np.add.at(S, E[:, 1], P[E[:, 0]]); np.add.at(C, E[:, 0], 1); np.add.at(C, E[:, 1], 1)
        d = np.where(C[:, None] > 0, S / np.maximum(C, 1)[:, None] - P, 0); P += d * w * (1 if maske is None else maske[:, None])
    return P
def normalen(P):
    N = np.zeros_like(P)
    for f in KF:
        n = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]])
        for i in f: N[i] += n
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
def zu(p): return Vector((p[0], -p[2], p[1]))
def mat(n): return bpy.data.materials.get(n) or bpy.data.materials.new(n)
def schicht(name, material, maske, dicke, weich=6, falten=0., fs=16., rand=.012, seed=0, strecke=(1, 1, 1), faces=None):
    """Kleidungsstueck: glatter, nach aussen versetzter Koerper mit Falten"""
    P = glatt(V, weich); N = glatt(normalen(P), 3); d = dicke(P) if callable(dicke) else np.full(len(P), dicke)
    # maske ist ein Feld: innen > 0. Flaechen am Rand werden genau an der Null-Linie abgeschnitten
    m_ = np.minimum(maske, 1.); m_ = np.where(np.abs(m_) < 1e-5, 1e-5, m_); vs, gw, neu, fl = [], [], {}, []
    def punkt(i):
        if i not in neu:
            q = Vector((P[i][0] * strecke[0], P[i][1] * strecke[1], P[i][2] * strecke[2])) * fs + Vector((seed, 0, 0)); f_ = 1 - abs(noise.noise(q + noise.noise_vector(q * .6) * .9)) * 2.2
            neu[i] = len(vs); vs.append(np.array(P[i] + N[i] * (d[i] + falten * f_))); gw.append(GW[i])
        return neu[i]
    def schnitt(i, j):
        k = (min(i, j), max(i, j))
        if k not in neu:
            i, j = k; t = m_[i] / (m_[i] - m_[j]); a_, b_ = lose(i), lose(j); neu[k] = len(vs); vs.append(a_ * (1 - t) + b_ * t); gw.append(GW[i] * (1 - t) + GW[j] * t)
        return neu[k]
    def lose(i):
        q = Vector((P[i][0] * strecke[0], P[i][1] * strecke[1], P[i][2] * strecke[2])) * fs + Vector((seed, 0, 0)); f_ = 1 - abs(noise.noise(q + noise.noise_vector(q * .6) * .9)) * 2.2
        return np.array(P[i] + N[i] * (d[i] + falten * f_))
    for f in (faces or KF):
        if not any(m_[i] > 0 for i in f): continue
        r = []
        for k, i in enumerate(f):
            j = f[(k + 1) % len(f)]
            if m_[i] > 0: r.append(punkt(i))
            if (m_[i] > 0) != (m_[j] > 0): r.append(schnitt(i, j))
        if len(r) > 2: fl.append(r)
    return netz(name, material, [zu(v) for v in vs], fl, np.array(gw), rand)
def feld(*t, weich=0):
    f = np.minimum.reduce([np.asarray(x, float) for x in t])
    return glatt(f[:, None], weich)[:, 0] if weich else f
HAUTP = np.zeros(len(V), bool); HAUTP[[i for f in KF for i in f]] = True
def stiefel(s):
    """Schnuerstiefel aus Ringen vom Schaft bis zur Spitze: (vorn/oben, hinten/unten, halbe Breite)"""
    n_ = ".L" if J["foot.L____head"][0] * s > 0 else ".R"; m = HAUTP & (fuss > .5) & (V[:, 0] * s > 0); zv, zh = V[m][:, 2].max() + .012, V[m][:, 2].min() - .008; L = zv - zh; k = J["foot" + n_ + "____head"]; mx = lambda z: k[0] + s * .045 * (z - .08) / .2
    def wade_(y): q = V[HAUTP & (wade > .5) & (V[:, 0] * s > 0) & (np.abs(Y - y) < .02)]; return q[:, 2].max() - zh + .022, q[:, 2].min() - zh - .020, np.ptp(q[:, 0]) / 2 + .020, (q[:, 0].max() + q[:, 0].min()) / 2
    r = []
    for y in (.285, .28, .24, .20, .16): a_, b_, w_, x_ = wade_(max(y, .16)); r.append(((a_, y), (b_, y), w_ - (.006 if y == .285 else 0), x_))
    u = L / .285; x0 = r[-1][3]
    for q in [((.128, .128), (-.004, .10), .050), ((.136, .114), (-.008, .050), .047), ((.150, .104), (-.004, .012), .046), ((.165, .096), (.06, .008), .047), ((.19, .084), (.15, .006), .051), ((.22, .072), (.205, .006), .054), ((.25, .062), (.245, .007), .050), ((.272, .050), (.270, .010), .038), ((.282, .038), (.281, .014), .022), ((.285, .028), (.285, .022), .006)]: r.append(((q[0][0] * u, q[0][1]), (q[1][0] * u, q[1][1]), q[2], None))
    vs, fs, gw = [], [], []; n = 26
    for i, (a_, b_, w_, x_) in enumerate(r):
        c = ((a_[0] + b_[0]) / 2, (a_[1] + b_[1]) / 2); h = ((a_[0] - b_[0]) / 2, (a_[1] - b_[1]) / 2)
        for j in range(n):
            t = 2 * math.pi * j / n; co, si = math.cos(t), math.sin(t); e = .82; co, si = math.copysign(abs(co) ** e, co), math.copysign(abs(si) ** e, si)
            z = c[0] + h[0] * co; y = c[1] + h[1] * co; fa = 0 if i > 9 else .0022 * noise.noise(Vector((t * 2, y * 45, s)))
            y += .0035 * (abs((i * 2 + 1) % 3 - 1)) * max(0, co - .75) * (i in range(5, 12)); x = (x_ if x_ is not None else x0 * max(0, 1 - z / .1) + mx(z) * min(1, z / .1)) + (w_ + fa) * si
            vs.append(zu((x, y, z + zh))); t_ = min(1, max(0, (y - .07) / .09)); g_ = np.zeros(len(NB)); g_[idx["unterschenkel" + n_]] = t_; g_[idx["fuss" + n_]] = 1 - t_; gw.append(g_)
    for i in range(len(r) - 1):
        for j in range(n): fs.append([i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j])
    fs.append([(len(r) - 1) * n + j for j in range(n)]); T = [netz("stiefel", "stiefel", vs, fs, np.array(gw), 0)]
    vs, fs = [], []; um = [(0, -.010, .0), (.02, 0, .040), (.06, 0, .049), (.12, 0, .047), (.17, 0, .053), (.215, 0, .058), (.25, 0, .054), (.275, 0, .041), (.292, 0, .012)]; rd = [(z * u, w) for z, _, w in um]; rd[0] = (-.012, .018); ring = [(z, w) for z, w in rd] + [(z, -w) for z, w in rd[::-1]]
    for y, e in ((.0, .003), (.006, 0), (.026, 0), (.030, .004)):
        for z, w in ring: vs.append(zu((mx(z) + math.copysign(max(abs(w) - e, .002), w), y, zh + z)))
    n = len(ring)
    for i in range(3):
        for j in range(n): fs.append([i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j])
    fs += [list(range(n))[::-1], [3 * n + j for j in range(n)]]; T.append(fest(("sohle", vs, fs, "sohle"), "fuss" + n_))
    for o in T:
        bm = __import__("bmesh").new(); bm.from_mesh(o.data); __import__("bmesh").ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free()
    return T
def netz(name, material, vs, fs, gw, rand=0):
    me = bpy.data.meshes.new(name); me.from_pydata(vs, [], fs); me.update(); o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); me.materials.append(mat(material))
    for j, n in enumerate(NB):
        w = gw[:, j]; k = np.nonzero(w > .01)[0]
        if len(k):
            vg = o.vertex_groups.new(name=n)
            for i in k: vg.add([int(i)], float(w[i]), "REPLACE")
    if rand:
        m = o.modifiers.new("s", "SOLIDIFY"); m.thickness = rand; m.offset = -1; m.use_rim_only = True
        bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier="s")
    for p in o.data.polygons: p.use_smooth = True
    l = o.data.uv_layers.new(name="UVMap")
    for p in o.data.polygons:
        a = max(range(3), key=lambda i: abs(p.normal[i]))
        for li in p.loop_indices: c = o.data.vertices[o.data.loops[li].vertex_index].co; l.data[li].uv = ((c.y, c.z) if a == 0 else (c.x, c.z) if a == 1 else (c.x, c.y))
    return o
def fest(o_, knochen):
    gw = np.zeros((len(o_[1]), len(NB))); gw[:, idx[knochen]] = 1; return netz(o_[0], o_[3], o_[1], o_[2], gw)
def kasten(n, c, s, m, r=.012):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0)); o = bpy.context.object; o.scale = s; bpy.ops.object.transform_apply(); b = o.modifiers.new("b", "BEVEL"); b.width = r; b.segments = 3; bpy.ops.object.modifier_apply(modifier="b")
    vs = [v.co + Vector(c) for v in o.data.vertices]; fs = [list(p.vertices) for p in o.data.polygons]; bpy.data.objects.remove(o); return n, vs, fs, m
def skelett():
    a = bpy.data.armatures.new("Skelett"); o = bpy.data.objects.new("Skelett", a); bpy.context.collection.objects.link(o); bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode="EDIT")
    for n, (h, t, e) in B.items():
        b = a.edit_bones.new(n); b.head = zu(J[h + "____head"]); b.tail = zu(J[t + "____head"]) if t else zu(J[h + "____tail"])
        if n == "kopf": b.tail = b.head + Vector((0, 0, .18))
        if (b.tail - b.head).length < .004: b.tail = b.head + Vector((0, 0, .02))
        if e: b.parent = a.edit_bones[e]
    bpy.ops.object.mode_set(mode="OBJECT"); return o
def export(n, teile, sk):
    bpy.ops.object.select_all(action="DESELECT")
    for o in teile: o.select_set(True)
    bpy.context.view_layer.objects.active = teile[0]; bpy.ops.object.join(); k = bpy.context.object; k.name = "Koerper"; k.parent = sk; m = k.modifiers.new("a", "ARMATURE"); m.object = sk
    bpy.ops.export_scene.gltf(filepath=f"{OUT}/{n}.glb", export_format="GLB", export_yup=True, export_image_format="NONE", export_animations=False, export_skins=True, export_def_bones=False)
    print("OK", n, len(k.data.polygons))
Y = V[:, 1]; X = np.abs(V[:, 0]); Z = V[:, 2]
kopf = teil("kopf"); hals = teil("hals"); hand = teil("hand", "finger"); fuss = teil("fuss"); bein = teil("oberschenkel"); wade = teil("unterschenkel"); arm = teil("oberarm", "unterarm"); rumpf = teil("becken", "bauch", "brust", "schulter")
SCHRITT = J["root____head"][1]; HUEFTE = J["upperleg01.L____head"][1]; HALS = J["neck01____head"][1]; KOPF = J["head____head"]; AUGE = V[[i for f, gg in zip(F, G) if gg == "helper-l-eye" for i in f]]; AY = AUGE[:, 1].mean(); AR = np.ptp(AUGE[:, 0]) / 2
ARM_HAND = np.array([J["wrist.L____head"], J["lowerarm01.L____head"]])
def armlage(P):
    """0 am Handgelenk, 1 am Ellbogen"""
    a, b = ARM_HAND; q = P.copy(); q[:, 0] = np.abs(q[:, 0]); return ((q - a) @ (b - a)) / ((b - a) @ (b - a))
def figur(datei, weste=None, rucksack=False, muetze="muetze", nur_arme=False, dick=1.):
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for a in list(bpy.data.armatures): bpy.data.armatures.remove(a)
    sk = skelett(); T = []; al = armlage(V)
    glied = feld(np.where(arm + hand > .5, (al + .02) * .5, 9.)); ist_jacke = feld(Y - HUEFTE + .10, HALS + .035 - Y, glied, np.where((al > .5) | (arm + hand < .5), 1, .75 - hand), np.where(teil("kopf") > .5, -1, 1))
    def d_jacke(P):
        d = np.full(len(P), .030 * dick); d += .010 * dick * np.sin(np.clip((P[:, 1] - HUEFTE) / .11, -9, 9) * np.pi) * (arm < .5); d -= .012 * np.clip((P[:, 1] - HALS + .08) / .1, 0, 1); d += .007 * np.sin(al * 14) * (arm > .5) * (al > 0); return d
    if nur_arme:
        ist_jacke = feld(ist_jacke, (arm + hand - .55) * .1)
    T.append(schicht("jacke", "jacke", ist_jacke, d_jacke, 10 if nur_arme else 12, .011 if nur_arme else .010, 17, .02, 3))
    T.append(schicht("handschuh", "handschuh", feld((hand + teil("unterarm") - .5), (.20 - al) * .5, np.where(X > ARM_HAND[1][0], 1, -1)), .0045, 1, .0008, 60, .006, 5))
    if not nur_arme:
        T.append(schicht("hose", "hose", feld((bein + wade + fuss + rumpf - .5), HUEFTE + .06 - Y, Y - .22, (.5 - arm - hand)), lambda P: .014 + .008 * np.clip((.55 - P[:, 1]) / .4, 0, 1), 7, .007, 11, .015, 9, (1, .6, 1)))
        T += stiefel(1) + stiefel(-1)
        T.append(schicht("gesicht", "haut", feld((kopf - .3) * .2, .055 - np.abs(Y - AY), Z - KOPF[2] + .02), 0., 0))
        eye = [f for f, gg in zip(F, G) if gg in ("helper-l-eye", "helper-r-eye")]
        P = V; vor = AUGE[:, 2].max()
        for m_, w_ in (("augapfel", False), ("iris", True)):
            fl = [f for f in eye if (np.mean([V[i][2] for i in f]) > vor - AR * .30) == w_]; ben = sorted({i for f in fl for i in f}); neu = {o: k for k, o in enumerate(ben)}; gw = np.zeros((len(ben), len(NB))); gw[:, idx["kopf"]] = 1
            T.append(netz(m_, m_, [zu(V[i]) for i in ben], [[neu[i] for i in f] for f in fl], gw))
        # Schlauchtuch ueber Mund und Nase bis in den Kragen
        T.append(schicht("tuch", "tuch", feld((kopf + hals - .4) * .3, AY - .017 + .014 * np.clip((KOPF[2] + .06 - Z) / .08, 0, 1) - Y, Y - HALS + .05), lambda P: .007 + .012 * np.clip((HALS + .07 - P[:, 1]) / .08, 0, 1), 5, .004, 24, .006, 17, (1, 2.2, 1)))
        if muetze: T.append(schicht("muetze", "muetze", feld((kopf - .5) * .3, Y - AY - .026 + .055 * np.clip((KOPF[2] + .05 - Z) / .09, 0, 1)), .013, 10, .0025, 26, .012, 21))
        # Kragen / Kapuze im Nacken
        vs, fs = [], []; n = 40; k_ = 12
        for i in range(n):
            a = 2 * math.pi * i / n; hin = (1 - math.cos(a)) / 2; r = .092 + .022 * hin
            for j in range(k_):
                b_ = 2 * math.pi * j / k_; rr = .024 + .030 * hin; qx = noise.noise(Vector((a * 3, b_, 4))) * .008
                vs.append(Vector(((r + (rr + qx) * math.cos(b_)) * math.sin(a), -(J["neck01____head"][2] + .012 + (r + (rr + qx) * math.cos(b_)) * math.cos(a)), HALS + .012 + .010 * hin + (rr * 1.05 + qx) * math.sin(b_))))
        for i in range(n):
            for j in range(k_): fs.append([i * k_ + j, i * k_ + (j + 1) % k_, ((i + 1) % n) * k_ + (j + 1) % k_, ((i + 1) % n) * k_ + j])
        T.append(fest(("kragen", vs, [f[::-1] for f in fs], "jacke"), "brust"))
        if weste: T.append(schicht("weste", "weste", feld(np.where(rumpf + arm > .6, 1, -1), Y - HUEFTE - .04, HALS - .02 - Y, .155 + .05 * np.clip((HALS - .30 - Y) / .08, 0, 1) - .02 * np.clip((Y - HALS + .12) / .1, 0, 1) - X, np.where(al < .9, -1, 1) if False else np.ones(len(V))), .058 * dick, 16, .003, 12, .03, 27))
        if weste == "schutz":
            by = J["spine03____head"]; vz = -(V[(rumpf > .8) & (np.abs(Y - by[1] + .02) < .05)][:, 2].max() + .078)
            for x in (-.09, 0, .09): T.append(fest(kasten("tasche", (x, vz, by[1] - .06), (.078, .038, .13), "weste"), "bauch"))
        # Guertel
        T.append(schicht("guertel", "guertel", feld((rumpf + bein - .7) * .2, .024 - np.abs(Y - HUEFTE - .02)), .044 * dick, 16, 0, 1, .012))
        if rucksack:
            by = J["spine03____head"][1]; hz = -(V[(rumpf > .8) & (np.abs(Y - by) < .1)][:, 2].min() - .03)
            for q in (("r", (0, hz + .10, by + .10), (.31, .18, .46), "rucksack", .05), ("r2", (0, hz + .21, by + .02), (.24, .07, .24), "rucksack", .03), ("r3", (0, hz + .10, by + .37), (.34, .13, .11), "tuch", .05)): T.append(fest(kasten(*q), "brust"))
            for x in (-.105, .105): T.append(schicht("gurt", "guertel", feld((rumpf - .5) * .2, .022 - np.abs(V[:, 0] - x), Y - by + .05, HALS + .02 - Y), .046, 14, 0, 1, .012))
    export(datei, T, sk)
figur("mensch_pluenderer"); figur("mensch_security", "schutz", muetze="muetze"); figur("mensch_arbeiter", "warn", dick=.9); figur("mensch_spieler", rucksack=True); figur("arme", nur_arme=True)
