"""Baut alle 3D-Modelle. Aufruf: blender -b -P werkzeuge/modelle_erzeugen.py
Achsen hier: x rechts, y nach hinten, z oben. In Godot wird daraus x, -z, y."""
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix, noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "modelle")
random.seed(7)
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(n):
    return bpy.data.materials.get(n) or bpy.data.materials.new(n)
def uv(o, s=1.0):
    """Wuerfelprojektion in Metern"""
    me = o.data; l = me.uv_layers.get("UVMap") or me.uv_layers.new(name="UVMap")
    for p in me.polygons:
        n = p.normal; a = max(range(3), key=lambda i: abs(n[i]))
        for li in p.loop_indices:
            c = me.vertices[me.loops[li].vertex_index].co
            l.data[li].uv = ((c.y, c.z) if a == 0 else (c.x, c.z) if a == 1 else (c.x, c.y))
def obj(name, bm, m, smooth=40, bevel=0, seg=2):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o)
    for k in ([m] if isinstance(m, str) else m): me.materials.append(mat(k))
    if bevel:
        b = o.modifiers.new("b", "BEVEL"); b.width = bevel; b.segments = seg; b.limit_method = "ANGLE"; b.angle_limit = .6; b.harden_normals = False
    apply(o)
    for p in o.data.polygons: p.use_smooth = True
    o.data.use_auto_smooth = True; o.data.auto_smooth_angle = math.radians(smooth)
    uv(o); return o
def apply(o):
    dg = bpy.context.evaluated_depsgraph_get(); dg.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); o.data = me
def box(name, c, s, m, bevel=.004, seg=2, rot=None, smooth=40):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=s, verts=bm.verts)
    if rot: bmesh.ops.rotate(bm, matrix=Matrix.Rotation(rot[0], 3, rot[1]), verts=bm.verts)
    bmesh.ops.translate(bm, vec=c, verts=bm.verts)
    return obj(name, bm, m, smooth, bevel, seg)
def cyl(name, a, b, r, m, n=20, r2=None, bevel=0):
    a, b = Vector(a), Vector(b); d = b - a; bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=n, radius1=r, radius2=r if r2 is None else r2, depth=d.length)
    bmesh.ops.rotate(bm, matrix=d.to_track_quat("Z", "Y").to_matrix(), verts=bm.verts)
    bmesh.ops.translate(bm, vec=(a + b) / 2, verts=bm.verts)
    return obj(name, bm, m, 50, bevel)
def tube(name, pts, r, m, fillet=.05, n=10, closed=False):
    """Rohr entlang von Punkten mit runden Ecken"""
    P = [Vector(p) for p in pts]; path = []
    for i, p in enumerate(P):
        if not closed and i in (0, len(P) - 1): path.append(p); continue
        a, b = P[i - 1], P[(i + 1) % len(P)]
        f = min(fillet, (a - p).length * .49, (b - p).length * .49)
        s, e = p + (a - p).normalized() * f, p + (b - p).normalized() * f
        for k in range(7):
            t = k / 6; path.append(s.lerp(p, t).lerp(p.lerp(e, t), t))
    cu = bpy.data.curves.new(name, "CURVE"); cu.dimensions = "3D"; cu.bevel_depth = r; cu.bevel_resolution = max(1, n // 4 - 1); cu.use_fill_caps = True
    sp = cu.splines.new("POLY"); sp.points.add(len(path) - 1); sp.use_cyclic_u = closed
    for q, p in zip(sp.points, path): q.co = (*p, 1)
    t = bpy.data.objects.new(name, cu); bpy.context.collection.objects.link(t)
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(t.evaluated_get(dg)); bpy.data.objects.remove(t)
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); me.materials.clear(); me.materials.append(mat(m))
    for p in me.polygons: p.use_smooth = True
    uv(o); return o
def lathe(name, prof, m, n=28, at=(0, 0, 0)):
    bm = bmesh.new(); rings = []
    for r, z in prof: rings.append([bm.verts.new((at[0] + r * math.cos(2 * math.pi * i / n), at[1] + r * math.sin(2 * math.pi * i / n), at[2] + z)) for i in range(n)])
    for a, b in zip(rings, rings[1:]):
        for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    return obj(name, bm, m, 40)
def join(name, os_, origin=(0, 0, 0)):
    bpy.ops.object.select_all(action="DESELECT")
    for o in os_: o.select_set(True)
    bpy.context.view_layer.objects.active = os_[0]; bpy.ops.object.join(); o = bpy.context.object; o.name = name; o.data.name = name
    o.data.transform(Matrix.Translation(-Vector(origin))); o.location = origin; return o
def export(n):
    bpy.ops.export_scene.gltf(filepath=f"{OUT}/{n}.glb", export_format="GLB", export_apply=True, export_yup=True, export_tangents=False, export_materials="EXPORT", export_image_format="NONE")
    print("OK", n, sum(len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"))

# ---------- Koffer: liegt flach, Scharnier bei x = -B/2 ----------
def rrect(w, l, r, n=6):
    p = []
    for cx, cy, a0 in ((w / 2 - r, l / 2 - r, 0), (-w / 2 + r, l / 2 - r, 90), (-w / 2 + r, -l / 2 + r, 180), (w / 2 - r, -l / 2 + r, 270)):
        for k in range(n + 1):
            a = math.radians(a0 + 90 * k / n); p.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return p
def schale(name, B, L, h, mo, mi, up, r=.055, f=.035, t=.006):
    """offene Schale; up=False: Boden unten, Oeffnung bei z=0 nach oben"""
    bm = bmesh.new(); R_ = []
    def ring(off, z): R_.append([bm.verts.new((x, y, z)) for x, y in rrect(B - 2 * off, L - 2 * off, max(r - off * .6, .012))])
    ring(0, 0); ring(0, -h + f)
    for k in range(1, 6): a = math.pi / 2 * k / 5; ring(f * (1 - math.cos(a)), -h + f - f * math.sin(a))
    R2 = len(R_)
    ring(f + t, -h + t); ring(t, -h + f); ring(t, 0)
    for i, (a, b) in enumerate(zip(R_, R_[1:])):
        if i == R2 - 1: continue
        for k in range(len(a)):
            q = bm.faces.new((a[k], b[k], b[(k + 1) % len(a)], a[(k + 1) % len(a)])); q.material_index = 1 if i >= R2 else 0
    a, b = R_[-1], R_[0]
    for k in range(len(a)): bm.faces.new((a[k], b[k], b[(k + 1) % len(a)], a[(k + 1) % len(a)]))
    bm.faces.new(R_[R2 - 1]); q = bm.faces.new(R_[R2]); q.material_index = 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if up: bmesh.ops.scale(bm, vec=(1, 1, -1), verts=bm.verts); bmesh.ops.reverse_faces(bm, faces=bm.faces)
    return obj(name, bm, [mo, mi], 40)
def kleidung(name, w, l, h, m, seed, n=26):
    """weicher Haufen Stoff mit Falten"""
    bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=n, y_segments=n, size=.5)
    for v in bm.verts:
        x, y = v.co.x, v.co.y; e = min(1, (.5 - max(abs(x), abs(y))) * 9)
        q = Vector((x * 2.6 + seed * 7, y * 2.6, seed * 3.1))
        fa = 1 - abs(noise.noise(q + noise.noise_vector(q * .7) * .8)) * 2
        fb = 1 - abs(noise.noise(q * 2.3 + Vector((3, 9, 1)))) * 2
        v.co = (x * w * (1 + .05 * noise.noise(q * 2)), y * l * (1 + .05 * noise.noise(q * 2 + Vector((5, 5, 5)))), h * (.55 + .32 * fa + .14 * fb) * (e ** .5 if e > 0 else 0))
    return obj(name, bm, m, 80)
def koffer(datei, B, L, H, hart):
    reset(); hu, ho = H * .5, H * .5; z0 = .012
    mo = "huelle"
    U = [schale("u", B, L, hu, mo, "futter", False)]; D = [schale("d", B, L, ho, mo, "futter", True)]
    for o in U + D: o.data.transform(Matrix.Translation((0, 0, z0 + hu)))
    top, mid = z0 + H, z0 + hu
    if hart:
        n = 7
        for i in range(n):
            x = (i - (n - 1) / 2) * (B - .13) / (n - 1)
            D.append(box("r", (x, 0, top), (.022, L - .10, .012), mo, .005, 3)); U.append(box("r", (x, 0, z0), (.022, L - .10, .012), mo, .005, 3))
        for y in (-L * .22, L * .22):   # Schnappschloesser
            U.append(box("s", (B / 2 + .003, y, mid - .022), (.010, .06, .036), "metall", .003)); D.append(box("s", (B / 2 + .003, y, mid + .015), (.012, .045, .028), "metall", .003))
        U.append(box("rand", (0, 0, 0), (.001, .001, .001), "schwarz", 0))
    else:
        D += [box("t1", (0, -L * .13, top + .012), (B * .80, L * .52, .035), mo, .016, 4), box("t2", (0, L * .29, top + .008), (B * .80, L * .25, .026), mo, .012, 4)]
        for y, w in ((L * .13 - .012, B * .70), (L * .405, B * .70)): D.append(box("rv", (0, y, top + .026 if y < L * .2 else top + .018), (w, .010, .008), "schwarz", .002))
        D.append(box("zipper", (B * .33, L * .13 - .012, top + .032), (.035, .008, .005), "metall", .002))
    # Keder / Reissverschluss rundum
    for li, z in ((U, mid - .006), (D, mid + .006)):
        li.append(tube("k", [(x, y, z) for x, y in rrect(B + .004, L + .004, .055)], .0055, "schwarz", .001, 8, True))
    # Griffe seitlich und oben, Teleskopgriff, Rollen
    U.append(tube("g", [(B / 2 - .004, -.09, mid - .045), (B / 2 + .032, -.075, mid - .045), (B / 2 + .032, .075, mid - .045), (B / 2 - .004, .09, mid - .045)], .010, "schwarz", .02, 12))
    U.append(tube("g", [(-.09, L / 2 - .004, mid - .04), (-.075, L / 2 + .032, mid - .04), (.075, L / 2 + .032, mid - .04), (.09, L / 2 - .004, mid - .04)], .010, "schwarz", .02, 12))
    U.append(tube("t", [(-.10, L / 2 - .02, z0 + .035), (-.10, L / 2 + .05, z0 + .035), (.10, L / 2 + .05, z0 + .035), (.10, L / 2 - .02, z0 + .035)], .008, "metall", .015, 12))
    U.append(box("tg", (0, L / 2 + .052, z0 + .035), (.13, .026, .026), "schwarz", .008, 3))
    for x in (-B / 2 + .055, B / 2 - .055):
        for li, z in ((U, z0 + .045), (D, top - .045)):
            li.append(box("rg", (x, -L / 2 - .008, z), (.05, .03, .05), "schwarz", .008)); li.append(cyl("ro", (x - .013, -L / 2 - .034, z), (x + .013, -L / 2 - .034, z), .024, "gummi", 18, bevel=.004))
    # Innenleben: Spanngurte im Deckel
    for s in (-1, 1): D.append(box("sg", (0, s * L * .16, mid + .012), (B * .9, .028, .002), "schwarz", 0, rot=(s * .35, "Z")))
    join("Unterteil", U); join("Deckel", D, (-B / 2, 0, mid))
    k1 = kleidung("k1", B * .92, L * .93, hu * .62, "kleid_a", B * 10); k1.data.transform(Matrix.Translation((0, 0, z0 + .012)))
    teile = [k1]
    for i, (x, y, w, l, m) in enumerate(((-.22, .27, .44, .36, "kleid_b"), (.23, .24, .42, .40, "kleid_c"), (.20, -.27, .48, .34, "kleid_b"))):
        o = kleidung("k", w * B, l * L, hu * .42, m, i + 2 + B, 20); o.data.transform(Matrix.Translation((x * B, y * L, z0 + hu * .42))); teile.append(o)
    join("Kleidung", teile)
    an = [box("a", (B / 2 + .045, .10, mid - .05), (.055, .002, .11), "anhaenger", 0, rot=(.35, "X"))]
    join("Anhaenger", an)
    me = bpy.data.objects["Anhaenger"].data
    for p in me.polygons:
        for li in p.loop_indices:
            c = me.vertices[me.loops[li].vertex_index].co; me.uv_layers[0].data[li].uv = ((c.x - (B / 2 + .0175)) / .055, (c.z - (mid - .102)) / .104)
    export(datei)
koffer("koffer_gross", .50, .74, .30, True); koffer("koffer_kabine", .38, .55, .22, True); koffer("koffer_stoff", .45, .66, .27, False)

# ---------- Gepaeckband ----------
reset()
GL, GR, GB = 7.0, 1.55, .95   # gerade Laenge, Mittelradius, Bandbreite
def bahn(s):
    s %= 2 * GL + 2 * math.pi * GR
    if s < GL: return Vector((-GL / 2 + s, -GR)), Vector((0, -1))
    s -= GL
    if s < math.pi * GR: a = -math.pi / 2 + s / GR; return Vector((GL / 2 + GR * math.cos(a), GR * math.sin(a))), Vector((math.cos(a), math.sin(a)))
    s -= math.pi * GR
    if s < GL: return Vector((GL / 2 - s, GR)), Vector((0, 1))
    s -= GL; a = math.pi / 2 + s / GR; return Vector((-GL / 2 + GR * math.cos(a), GR * math.sin(a))), Vector((math.cos(a), math.sin(a)))
UM = 2 * GL + 2 * math.pi * GR
def sweep(name, prof, m, n=150, closed=False):
    bm = bmesh.new(); rs = []
    for i in range(n):
        p, q = bahn(UM * i / n); rs.append([bm.verts.new((p.x + q.x * o, p.y + q.y * o, z)) for o, z in prof])
    for i in range(n):
        a, b = rs[i], rs[(i + 1) % n]
        for k in range(len(prof) - 1): bm.faces.new((a[k], b[k], b[k + 1], a[k + 1]))
    return obj(name, bm, m, 35)
T = []
h = GB / 2
T.append(sweep("schuerze", [(h + .10, .05), (h + .10, .36)], "metall"))
T.append(sweep("sockel", [(h + .04, 0), (h + .04, .06), (h + .10, .06)], "schwarz"))
T.append(sweep("lippe", [(h + .10, .36), (h + .13, .37), (h + .14, .40), (h + .13, .43), (h + .06, .445), (h, .43), (h - .02, .38)], "gummi"))
T.append(sweep("innen", [(-h + .02, .38), (-h, .45), (-h - .05, .47), (-h - .10, .47), (-h - .16, .78), (-h - .22, .82)], "metall"))
bm = bmesh.new(); vs = []
for i in range(100): p, q = bahn(UM * i / 100); vs.append(bm.verts.new((p.x - q.x * (h + .22), p.y - q.y * (h + .22), .82)))
bm.faces.new(vs); T.append(obj("deckplatte", bm, "lack_hell"))
bm = bmesh.new(); nS = 92
for i in range(nS):
    R_ = []
    for k in range(9):
        o = -h + .01 + (GB - .02) * k / 8; bow = .10 * (1 - (2 * k / 8 - 1) ** 2)
        row = []
        for s, z in ((0, .400), (UM / nS * 1.18, .412), (UM / nS * 1.18, .396)):
            p, q = bahn(UM * i / nS + s + bow); row.append(bm.verts.new((p.x + q.x * o, p.y + q.y * o, z)))
        R_.append(row)
    for a, b in zip(R_, R_[1:]):
        for j in range(2): bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
for f in bm.faces:
    if f.normal.z < -.5: f.normal_flip()
T.append(obj("platten", bm, "gummi", 30)); join("Band", T); export("gepaeckband")

# ---------- Sitzreihe (4 Plaetze) ----------
reset(); T = []
def sitz(x, m="leder"):
    P = [(.02, .455), (.10, .435), (.30, .425), (.42, .435), (.455, .47), (.475, .56), (.50, .72), (.525, .90), (.53, .925)]
    W, D = .50, .035; bm = bmesh.new(); a, b = [], []
    for i, (y, z) in enumerate(P):
        j0, j1 = max(i - 1, 0), min(i + 1, len(P) - 1); t = Vector((P[j1][0] - P[j0][0], P[j1][1] - P[j0][1])).normalized(); n = Vector((-t.y, t.x))
        d = D * (.35 if i in (0, len(P) - 1) else 1)
        a.append([bm.verts.new((x + sx * W / 2, y + n.x * d, z + n.y * d - (.012 if abs(sx) < .5 else 0))) for sx in (-1, -.6, 0, .6, 1)]); b.append([bm.verts.new((x + sx * W / 2, y - n.x * .008, z - n.y * .008)) for sx in (-1, 1)])
    for i in range(len(P) - 1):
        for k in range(4): bm.faces.new((a[i][k], a[i][k + 1], a[i + 1][k + 1], a[i + 1][k]))
        bm.faces.new((b[i][0], b[i + 1][0], b[i + 1][1], b[i][1])); bm.faces.new((b[i][0], a[i][0], a[i + 1][0], b[i + 1][0])); bm.faces.new((a[i][4], b[i][1], b[i + 1][1], a[i + 1][4]))
    bm.faces.new((b[0][0], b[0][1], *a[0][::-1])); bm.faces.new((b[-1][1], b[-1][0], *a[-1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj("sitz", bm, m, 50, .008, 2)
for i in range(4):
    x = (i - 1.5) * .58; T.append(sitz(x)); T.append(box("tr", (x, .26, .395), (.07, .34, .03), "metall", .006))
    T.append(tube("lehne", [(x - .20, .50, .42), (x - .20, .565, .86)], .009, "metall")); T.append(tube("lehne", [(x + .20, .50, .42), (x + .20, .565, .86)], .009, "metall"))
for i in range(5):
    x = (i - 2) * .58
    T.append(tube("arm", [(x, .44, .38), (x, .44, .64), (x, .10, .64), (x, .14, .38)], .011, "metall", .05, 12)); T.append(box("pol", (x, .27, .656), (.05, .30, .022), "schwarz", .009, 3))
T.append(box("balken", (0, .27, .36), (2.36, .075, .05), "metall", .008))
for x in (-.87, .87):
    T.append(box("bein", (x, .27, .19), (.055, .055, .32), "metall", .008)); T.append(box("fuss", (x, .27, .022), (.07, .60, .035), "metall", .012, 3))
join("Sitzreihe", T); export("sitzreihe")

# ---------- Gepaeckwagen ----------
reset(); T = []
for s in (-1, 1):
    T.append(tube("r", [(s * .25, -.42, .17), (s * .30, .36, .17), (s * .28, .44, 1.0), (s * .28, .52, 1.04)], .015, "metall", .10, 12))
    for x, y in ((s * .27, .36), ): T.append(cyl("rad", (x - .018, y, .08), (x + .018, y, .08), .08, "gummi", 24, bevel=.008)); T.append(box("gab", (x, y, .13), (.05, .03, .10), "metall", .004))
T.append(cyl("rad", (-.02, -.36, .065), (.02, -.36, .065), .065, "gummi", 24, bevel=.008)); T.append(box("gab", (0, -.36, .13), (.055, .03, .08), "metall", .004))
T.append(tube("q", [(-.25, -.42, .17), (.25, -.42, .17)], .015, "metall")); T.append(tube("griff", [(-.29, .52, 1.04), (.29, .52, 1.04)], .021, "gummi", n=12))
for i in range(7): x = (i - 3) * .075; T.append(tube("d", [(x, -.42, .178), (x, .37, .178), (x, .40, .62)], .006, "metall", .04, 8))
for z in (.35, .50, .62): T.append(tube("q", [(-.29, .40, z), (.29, .40, z)], .007, "metall", n=8))
T.append(box("korb", (0, .30, .82), (.50, .20, .008), "metall", .002)); T.append(box("korbv", (0, .20, .87), (.50, .008, .10), "metall", .002))
T.append(box("tafel", (0, .425, .80), (.50, .012, .28), "gelb", .004)); join("Wagen", T); export("gepaeckwagen")

# ---------- Infotresen ----------
reset(); T = [box("k", (0, 0, .50), (3.2, .62, .98), "lack_dunkel", .01), box("p", (0, 0, 1.065), (3.36, .78, .05), "holz", .008, 3), box("s", (0, -.02, .05), (3.1, .60, .10), "schwarz", 0), box("lb", (0, -.315, .92), (3.2, .02, .05), "gelb", .003)]
for i in range(5): T.append(box("f", ((i - 2) * .64, -.313, .48), (.61, .014, .74), "holz", .004))
T.append(box("wand", (0, .05, 1.14), (.02, .4, .10), "schwarz", 0))
for x, r in ((-.8, .25), (.7, -.2)):
    T.append(box("ms", (x, .08, 1.10), (.24, .18, .015), "schwarz", .005)); T.append(box("mf", (x, .10, 1.19), (.04, .03, .18), "schwarz", .005)); T.append(box("mo", (x, .06, 1.40), (.54, .035, .33), "schwarz", .008, 3, (r * .0, "Z"))); T.append(box("gl", (x, .0415, 1.40), (.51, .003, .30), "bildschirm", 0))
    T.append(box("tast", (x, .28, 1.10), (.42, .14, .018), "schwarz", .005))
join("Tresen", T); export("tresen")

# ---------- Papierkorb, Absperrpfosten, Feuerloescher ----------
reset(); T = [lathe("t", [(.17, 0), (.18, .02), (.18, .70), (.185, .71), (.185, .74), (.15, .76), (.12, .76), (.12, .55)], "metall"), lathe("b", [(.185, .30), (.187, .305), (.187, .36), (.185, .365)], "schwarz")]
join("Papierkorb", T); export("papierkorb")
reset(); T = [lathe("p", [(.17, 0), (.17, .015), (.14, .035), (.035, .045), (.032, .06), (.032, .92), (.042, .925), (.042, 1.0), (.03, 1.01)], "metall")]
T.append(box("g", (.9, 0, .955), (1.74, .003, .05), "stoff_blau", 0)); T.append(lathe("p2", [(.17, 0), (.17, .015), (.14, .035), (.035, .045), (.032, .06), (.032, .92), (.042, .925), (.042, 1.0), (.03, 1.01)], "metall", at=(1.8, 0, 0)))
join("Absperrung", T); export("absperrung")
reset(); T = [lathe("f", [(.07, 0), (.082, .015), (.085, .04), (.085, .42), (.075, .46), (.045, .50), (.028, .515), (.028, .55)], "rot"), box("v", (0, 0, .57), (.05, .05, .05), "metall", .006), box("h", (.03, 0, .615), (.14, .024, .014), "schwarz", .004, rot=(-.25, "Y")), box("h2", (.03, 0, .585), (.12, .022, .012), "schwarz", .004), tube("s", [(-.02, 0, .565), (-.12, 0, .56), (-.125, 0, .20)], .011, "gummi", .07), lathe("et", [(.0855, .15), (.0862, .151), (.0862, .33), (.0855, .331)], "papier")]
join("Feuerloescher", T); export("feuerloescher")

# ---------- Saeule, Deckenleuchte, Rolltor, Lueftungsrohr ----------
reset(); T = [box("s", (0, 0, 2.6), (.62, .62, 5.2), "wand", .03, 3), box("v", (0, 0, .62), (.68, .68, 1.24), "metall", .025, 3), box("f", (0, 0, .06), (.71, .71, .12), "schwarz", .01), box("g", (0, 0, 1.25), (.69, .69, .03), "gelb", .004)]
join("Saeule", T); export("saeule")
reset(); T = [box("g", (0, 0, .03), (.60, 1.20, .06), "lack_hell", .004)]
for x in (-.15, .15): T.append(cyl("r", (x, -.55, -.005), (x, .55, -.005), .016, "roehre", 12))
for i in range(9): T.append(box("l", (0, (i - 4) * .13, -.02), (.56, .004, .035), "metall", 0))
join("Leuchte", T); export("leuchte")
reset(); bm = bmesh.new(); W, Hh = 4.4, 3.2; n = 40; prev = None
for i in range(n * 4 + 1):
    z = Hh * i / (n * 4); y = .018 * abs(math.sin(math.pi * i / 4)) ** .6; r = [bm.verts.new((s * W / 2, -y, z)) for s in (-1, 1)]
    if prev: bm.faces.new((prev[0], prev[1], r[1], r[0]))
    prev = r
T = [obj("l", bm, "lack_hell", 50), box("ka", (0, .05, Hh + .16), (W + .3, .42, .36), "lack_dunkel", .01), box("u", (0, -.01, .04), (W, .06, .08), "gummi", .006)]
for s in (-1, 1): T.append(box("sch", (s * (W / 2 + .06), 0, Hh / 2), (.12, .16, Hh), "metall", .006))
join("Rolltor", T); export("rolltor")
reset(); T = [cyl("r", (0, -4, 0), (0, 4, 0), .24, "metall", 28)]
for i in range(9): y = -4 + i; T.append(cyl("ri", (0, y - .02, 0), (0, y + .02, 0), .255, "metall", 28))
join("Rohr", T); export("rohr")

# ---------- Schneewehe (1 x 1, wird skaliert) ----------
reset(); bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=70, y_segments=50, size=.5)
for v in bm.verts:
    x, y = v.co.x, v.co.y; q = Vector((x * 3, y * 3, 4)); e = max(0, 1 - (abs(x) * 2) ** 3) * max(0, (y + .5)) ** 1.7
    v.co.z = max(0, e * (.8 + .5 * noise.noise(q)) + .035 * noise.noise(q * 3) * min(1, e * 6)) - .012
obj("Schneewehe", bm, "schnee", 90); export("schneewehe")

# ---------- Flugzeug draussen ----------
reset(); T = []; bm = bmesh.new(); rs = []; n = 32
for x, r, z in [(-18, .05, 3.2), (-17.8, .5, 3.25), (-17, 1.05, 3.35), (-15.8, 1.55, 3.6), (-14, 1.9, 3.8), (-13.65, 1.92, 3.82), (-12.75, 1.96, 3.86), (-12, 2.0, 3.9), (6, 2.0, 3.9), (10, 1.8, 4.1), (14, 1.2, 4.6), (17, .55, 5.1), (18, .15, 5.25)]: rs.append([bm.verts.new((x, r * math.cos(2 * math.pi * i / n), z + r * math.sin(2 * math.pi * i / n))) for i in range(n)])
for a, b in zip(rs, rs[1:]):
    for i in range(n):
        if abs(a[0].co.x + 13.65) < .01 and 13 <= i <= 18: continue   # offene Kabinentuer, hinein geht es in modelle_orte.py
        f = bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])); f.material_index = 1 if (sum(v.co.z for v in f.verts) / 4 > a[0].co.z + 1.35) else 0
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); T.append(obj("rumpf", bm, ["flugzeug", "schnee"], 60))
def fl(P, d, m):
    bm = bmesh.new(); a = [bm.verts.new(p) for p in P]; b = [bm.verts.new(Vector(p) + Vector(d)) for p in P]; bm.faces.new(a); bm.faces.new(b[::-1])
    for i in range(len(P)): bm.faces.new((a[i], b[i], b[(i + 1) % len(P)], a[(i + 1) % len(P)]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return obj("fl", bm, m, 30, .04)
for s in (-1, 1):
    for d, m, dz in (((0, 0, .25), "flugzeug", 0), ((0, 0, .12), "schnee", .26)):
        T.append(fl([(-4, s * 1.7, 2.9 + dz), (2.5, s * 1.7, 2.9 + dz), (6, s * 15, 4.0 + dz), (4.2, s * 15, 4.0 + dz)], d, m)); T.append(fl([(13, s * .8, 4.9 + dz * .7), (16.2, s * .8, 4.9 + dz * .7), (18, s * 5.5, 5.3 + dz * .7), (16.6, s * 5.5, 5.3 + dz * .7)], (0, 0, d[2] * .7), m))
    T.append(cyl("tw", (-4.6, s * 5, 1.95), (-1.2, s * 5, 1.95), 1.0, "flugzeug", 28, .72)); T.append(cyl("twi", (-4.62, s * 5, 1.95), (-4.5, s * 5, 1.95), .84, "schwarz", 28))
    T.append(cyl("fw", (1.6, s * 2.6, 0), (1.6, s * 2.6, 3), .12, "metall")); T.append(cyl("r", (1.6, s * 2.6 - .3, .5), (1.6, s * 2.6 + .3, .5), .52, "gummi", 24))
    if s > 0: T.append(box("tuer", (-13.2, s * 1.82, 3.9), (.9, .12, 1.7), "schwarz", .05))
    for i in range(26): T.append(box("fe", (-11.5 + i * .82, s * 1.985, 4.25), (.26, .05, .36), "schwarz", 0))
T.append(fl([(11.5, -.12, 5.4), (17.3, -.12, 5.4), (19, -.12, 11), (16.8, -.12, 11)], (0, .24, 0), "leitwerk")); T.append(cyl("bf", (-14, 0, 0), (-14, 0, 3), .1, "metall")); T.append(cyl("br", (-14, -.25, .4), (-14, .25, .4), .4, "gummi", 24))
T.append(box("cockpit", (-16.35, 0, 4.42), (.7, 1.7, .4), "schwarz", .1, 3, (-.55, "Y")))
join("Flugzeug", T); export("flugzeug")

# ---------- Beute ----------
def beute(n, T):
    o = join(n, T)
    for i, m in enumerate(o.data.materials):
        if m.name in ("rot", "schwarz", "gelb", "metall"): o.data.materials[i] = mat(m.name + "_klein")
    export("beute_" + n)
def gefaltet():
    """zusammengelegtes Kleidungsstueck aus weichen Lagen"""
    T = []
    for i, (w, l, h, z) in enumerate(((.30, .36, .030, .015), (.295, .35, .028, .041), (.285, .345, .026, .066))):
        o = box("l", (0, 0, 0), (w, l, h), "kleid_loot", .0125, 4, smooth=80); bm = bmesh.new(); bm.from_mesh(o.data)
        bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if e.calc_length() > .05], cuts=14, use_grid_fill=True)
        for v in bm.verts:
            q = Vector((v.co.x * 9, v.co.y * 7, i * 5)); v.co.z += .009 * noise.noise(q) + .004 * noise.noise(q * 3); v.co.x += .007 * noise.noise(q * 1.4 + Vector((4, 0, 0))); v.co.y += .007 * noise.noise(q * 1.4 + Vector((0, 7, 0))); v.co.z += z
        bm.to_mesh(o.data); bm.free(); o.data.update(); uv(o); T.append(o)
    return T
reset(); beute("flasche", [lathe("f", [(.028, 0), (.034, .006), (.034, .05), (.031, .06), (.034, .07), (.034, .15), (.026, .185), (.013, .205), (.013, .215)], "plastikflasche"), lathe("d", [(.015, .213), (.015, .232), (.013, .234)], "stoff_blau"), lathe("e", [(.0345, .085), (.035, .086), (.035, .135), (.0345, .136)], "papier")])
reset(); beute("schnaps", [lathe("f", [(.038, 0), (.042, .006), (.042, .15), (.036, .18), (.015, .205), (.015, .26)], "braunglas"), lathe("d", [(.017, .255), (.017, .285), (.015, .287)], "schwarz"), lathe("e", [(.0425, .04), (.043, .041), (.043, .125), (.0425, .126)], "papier")])
reset(); beute("dose", [lathe("f", [(.034, 0), (.037, .003), (.037, .006), (.036, .009), (.036, .099), (.037, .102), (.037, .105), (.034, .107), (.033, .104)], "metall"), lathe("e", [(.0362, .012), (.0368, .013), (.0368, .095), (.0362, .096)], "rot")])
reset(); beute("riegel", [box("r", (0, 0, .011), (.045, .13, .018), "verpackung", .007, 3), box("a", (0, .072, .011), (.047, .018, .002), "verpackung", 0), box("b", (0, -.072, .011), (.047, .018, .002), "verpackung", 0)])
reset(); beute("schachtel", [box("r", (0, 0, .02), (.075, .12, .04), "papier", .001), box("s", (0, .03, .0205), (.0765, .035, .0405), "rot", 0)])
reset(); beute("verband", [box("r", (0, 0, .03), (.13, .18, .06), "rot", .014, 4), box("k", (0, 0, .061), (.02, .065, .002), "papier", 0), box("k", (0, 0, .061), (.065, .02, .0021), "papier", 0), tube("rv", [(x, y, .03) for x, y in rrect(.132, .182, .015)], .003, "schwarz", .001, 8, True)])
reset(); beute("kleidung", gefaltet())
reset(); beute("lampe", [cyl("k", (0, -.07, .017), (0, .045, .017), .014, "schwarz", 24, bevel=.002), cyl("k2", (0, .045, .017), (0, .062, .017), .014, "schwarz", 24, .021), cyl("k3", (0, .062, .017), (0, .085, .017), .021, "schwarz", 24, bevel=.002), cyl("g", (0, .0851, .017), (0, .0856, .017), .017, "metall", 24), box("s", (0, .01, .031), (.008, .014, .005), "rot", .002)])
reset(); T = []
for i in range(4): x = (i - 1.5) * .0155; T += [cyl("b", (x, -.025, .0073), (x, .012, .0073), .0072, "schwarz", 16), cyl("b", (x, .012, .0073), (x, .024, .0073), .0072, "gelb", 16), cyl("p", (x, .024, .0073), (x, .026, .0073), .0028, "metall", 12)]
beute("batterien", T)
reset(); beute("feuerzeug", [box("k", (0, 0, .006), (.024, .056, .012), "rot", .004, 3), box("m", (0, .034, .006), (.022, .014, .0115), "metall", .002), cyl("r", (-.005, .038, .012), (.005, .038, .012), .004, "metall", 12)])
reset(); beute("klebeband", [lathe("a", [(.030, 0), (.052, 0), (.052, .048), (.030, .048), (.030, .001)], "klebeband", 36)])
reset(); T = [box("g", (0, -.01, .009), (.028, .10, .018), "metall", .004), box("g2", (0, -.01, .009), (.030, .07, .012), "rot", .003), box("kl", (.004, .075, .009), (.013, .07, .003), "metall", .001), box("z", (-.022, .035, .009), (.045, .010, .003), "metall", .001)]; beute("multitool", T)
reset(); beute("buch", [box("s", (.002, 0, .015), (.125, .185, .026), "papier", 0), box("o", (0, 0, .029), (.135, .195, .003), "stoff_blau", .001), box("u", (0, 0, .0015), (.135, .195, .003), "stoff_blau", .001), box("r", (-.066, 0, .015), (.004, .195, .028), "stoff_blau", .001)])
reset(); beute("powerbank", [box("k", (0, 0, .009), (.070, .14, .018), "schwarz", .006, 4), box("a", (0, .0695, .009), (.03, .002, .006), "metall", 0)])
reset(); beute("golfschlaeger", [cyl("s", (0, -.52, .02), (0, .42, .02), .0055, "metall", 12, .007), cyl("g", (0, .20, .02), (0, .45, .02), .0115, "gummi", 14, .014), cyl("h", (0, -.55, .02), (0, -.49, .02), .008, "schwarz", 12), box("kopf", (.035, -.545, .022), (.085, .022, .045), "metall", .007, 3, (.45, "X"))])

# ==================== Etappe 2 ====================
def brett(n, c, s, rot=None, m="bretter"):
    o = box(n, (0, 0, 0), s, m, .003, 1)
    lang = max(range(3), key=lambda i: s[i])   # Maserung laengs legen, jedes Brett woanders in der Textur
    q = random.random() * 3; me = o.data
    for p in me.polygons:
        a = max(range(3), key=lambda i: abs(p.normal[i])); quer = [i for i in range(3) if i != lang and i != a] or [(lang + 1) % 3]
        for li in p.loop_indices:
            v = me.vertices[me.loops[li].vertex_index].co; me.uv_layers[0].data[li].uv = (v[quer[0]] + q, v[lang] + q * 1.7)
    if rot: me.transform(Matrix.Rotation(rot[0], 4, rot[1]))
    me.transform(Matrix.Translation(c)); return o
# Palette 1,2 x 0,8
reset(); T = []
for y in (-.35, 0, .35): T.append(brett("k", (0, y, .011), (1.2, .10, .022))); T += [brett("kl", (x, y, .061), (.14, .10, .078)) for x in (-.53, 0, .53)]
for x in (-.53, 0, .53): T.append(brett("q", (x, 0, .111), (.14, .80, .022)))
for i in range(5): T.append(brett("d", (random.uniform(-.004, .004), -.34 + i * .17, .133), (1.2, .125 if i % 2 == 0 else .10, .022), (random.uniform(-.008, .008), "Z")))
join("Palette", T); export("palette")
# Feuertonne: halbes Fass mit Luftloechern und Feuerholz
reset(); n = 48; bm = bmesh.new(); prof = [(.0, .02), (.285, .02), (.29, 0), (.29, .03), (.285, .05), (.285, .24), (.297, .255), (.285, .27), (.285, .47), (.297, .485), (.285, .50), (.285, .66), (.298, .67), (.298, .685), (.275, .685), (.272, .10), (0, .10)]
rs = [[bm.verts.new((r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), z)) for i in range(n)] for r, z in prof]
for j, (a, b) in enumerate(zip(rs, rs[1:])):
    for i in range(n):
        if j == 5 and i % 6 in (0, 1): continue      # Loecher unten im Mantel
        bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
T = [obj("fass", bm, "tonne", 40)]
for i in range(9):
    a = i * 2.4; T.append(brett("h", (.09 * math.cos(a), .09 * math.sin(a), .44 + .02 * (i % 4)), (.05, .035, .52), (.30 + .12 * (i % 3), "X" if i % 2 else "Y"), "kohle"))
T.append(lathe("glut", [(.268, .30), (.20, .335), (.10, .35), (.02, .352)], "kohle", 24)); join("Feuertonne", T); export("feuertonne")
# Schlafplatz: Unterlage aus Kleidern, Decke, Kissen
def matte(w, l, h, z, m, seed, off=(0, 0), n=(26, 48), wulst=.02):
    bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=n[0], y_segments=n[1], size=.5)
    for v in bm.verts:
        x, y = v.co.x, v.co.y; e = min(1, (.5 - abs(x)) * w * 16) ** .5 * min(1, (.5 - abs(y)) * l * 16) ** .5 if max(abs(x), abs(y)) < .4999 else 0
        q = Vector((x * w * 5 + seed, y * l * 3.5, seed * 2)); fa = 1 - abs(noise.noise(q + noise.noise_vector(q * .8) * .7)) * 2
        v.co = (off[0] + x * w * (1 + .04 * noise.noise(q)), off[1] + y * l * (1 + .03 * noise.noise(q * 1.3)), z * (1 if e > 0 else .0) + e * (h + wulst * fa))
    return obj("m", bm, m, 80)
reset(); T = [matte(.92, 1.95, .055, 0, "kleid_c", 1), matte(.84, 1.80, .10, 0, "kleid_a", 4, (.01, .02)), matte(.90, 1.28, .145, 0, "kleid_b", 8, (0, -.28), wulst=.035), matte(.52, .34, .20, 0, "kleid_loot", 12, (0, .72), (22, 16), .03)]
join("Schlafplatz", T); export("schlafplatz")
# Windschutz: Bretterrahmen mit Plane, 2,0 x 1,9 m
reset(); T = []
for x in (-.97, 0, .97): T.append(brett("p", (x, .03, .95), (.08, .035, 1.9)))
for z in (.10, .98, 1.82): T.append(brett("r", (0, .062, z), (2.0, .028, .10), (random.uniform(-.012, .012), "Y")))
for x in (-.75, .75): T.append(brett("st", (x, .33, .42), (.07, .03, 1.0), (.62, "X"))); T.append(brett("f", (x, .36, .015), (.09, .75, .03)))
bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=50, y_segments=46, size=.5)
for v in bm.verts:
    x, z = v.co.x, v.co.y + .5; q = Vector((x * 5, z * 4, 3)); f = noise.noise(q + noise.noise_vector(q) * .5); h = abs(math.sin(x * 2 * math.pi)) * math.sin(math.pi * z)
    v.co = (x * 1.98, -.004 - .05 * h * (.6 + f) - .012 * abs(f), .04 + z * 1.84 - .03 * abs(math.sin(x * 2 * math.pi)) * (z > .97))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); T.append(obj("plane", bm, "plane", 80)); join("Windschutz", T); export("windschutz")
# Bretter vor der kaputten Scheibe (2,5 x 3,0)
reset(); T = []; z = .16; i = 0
while z < 3.0:
    b = random.uniform(.17, .24); T.append(brett("b", (random.uniform(-.03, .03), .03 + .03 * (i % 2), z + b / 2), (2.56, .028, b), (random.uniform(-.03, .03), "Y"))); z += b + random.uniform(-.005, .02); i += 1
for x, r in ((-.7, .05), (.65, -.07)): T.append(brett("v", (x, .10, 1.55), (.12, .03, 2.8), (r, "Y")))
join("Bretter", T); export("fensterbretter")
# Baumaterial
reset(); beute("holz", [brett("a", (-.045, 0, .012), (.08, .62, .022), (.05, "Z")), brett("b", (.045, .02, .012), (.07, .56, .022), (-.04, "Z")), brett("c", (0, -.01, .035), (.08, .60, .022), (.12, "Z"))])
reset(); T = [box("w", (0, 0, .022), (.045, .52, .004), "metall", .001, rot=(.06, "Z")), box("w2", (.021, 0, .010), (.004, .52, .022), "metall", .001, rot=(.06, "Z")), cyl("r", (-.07, -.22, .014), (-.03, .24, .014), .013, "metall", 14), cyl("r2", (.06, -.20, .010), (.085, .20, .010), .009, "metall", 12), box("pl", (-.02, .05, .032), (.13, .20, .003), "metall", .001, rot=(-.4, "Z"))]; beute("metall", T)
reset(); T = [matte(.24, .30, .05, 0, "kleid_loot", 21, n=(20, 24), wulst=.014), matte(.19, .22, .09, 0, "kleid_loot", 25, (.01, -.01), (18, 20), .016)]; beute("stoff", T)

# ==================== Waffen: Ursprung = rechte Hand, Griffachse = z, Lauf zeigt nach +y ====================
def lathe_y(n, pr, c, m="schwarz_klein"):
    o = lathe(n, pr, m, 28); bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm, geom=[f for f in bm.faces if len(f.verts) > 8], context="FACES_ONLY"); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free(); o.data.transform(Matrix.Rotation(-math.pi / 2, 4, "X")); o.data.transform(Matrix.Translation(c)); return o
def waffe(n, T): join(n, T); export("waffe_" + n)
def poly(name, pts, dicke, m, bevel=.002, c=(0, 0, 0)):
    """Seitenprofil (y, z) mit Dicke in x"""
    bm = bmesh.new(); a = [bm.verts.new((-dicke / 2 + c[0], y + c[1], z + c[2])) for y, z in pts]; b = [bm.verts.new((dicke / 2 + c[0], y + c[1], z + c[2])) for y, z in pts]
    bm.faces.new(a); bm.faces.new(b[::-1])
    for i in range(len(pts)): bm.faces.new((a[i], b[i], b[(i + 1) % len(pts)], a[(i + 1) % len(pts)]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return obj(name, bm, m, 35, bevel, 2)
reset(); waffe("golfschlaeger", [cyl("s", (0, 0, -.18), (0, 0, .78), .0065, "metall_klein", 14, .0045), cyl("g", (0, 0, -.22), (0, 0, .10), .0135, "gummi", 16, .011), cyl("h", (0, 0, .76), (0, .012, .82), .008, "metall_klein", 12), poly("k", [(-.012, .79), (.085, .772), (.092, .835), (.07, .858), (-.006, .835)], .020, "metall_klein", .005)])
reset(); T = [poly("st", [(-.013, -.28), (.016, -.28), (.019, -.22), (.013, -.1), (.015, .2), (.017, .46), (-.017, .46), (-.015, .2), (-.013, -.1), (-.019, -.23)], .022, "bretter", .007), poly("kl", [(-.03, .385), (.045, .385), (.10, .352), (.135, .345), (.128, .415), (.135, .485), (.10, .478), (.045, .445), (-.03, .445)], .030, "rot", .006), poly("sch", [(.105, .352), (.140, .338), (.146, .415), (.140, .492), (.105, .478)], .009, "metall_klein", .003), poly("sp", [(-.03, .43), (-.03, .40), (-.125, .375), (-.118, .392)], .018, "metall_klein", .003)]; waffe("feueraxt", T)
reset(); T = [tube("b", [(0, 0, -.22), (0, 0, .43), (0, .055, .475), (0, .085, .43)], .0105, "rot_klein", .05, 12), poly("e", [(.075, .445), (.095, .445), (.096, .39), (.088, .385)], .026, "metall_klein", .003), poly("e2", [(-.010, -.20), (.010, -.20), (.016, -.285), (.010, -.288)], .026, "metall_klein", .003)]; waffe("brechstange", T)
reset(); T = [poly("g", [(-.013, -.06), (.012, -.06), (.014, .045), (-.014, .05)], .020, "schwarz_klein", .006), poly("k", [(-.012, .05), (.018, .05), (.022, .14), (.010, .225), (-.004, .245), (-.012, .18)], .0028, "metall_klein", .0009)]; waffe("messer", T)
reset(); T = [cyl("s", (0, 0, -.45), (0, 0, .80), .0085, "metall_klein", 14, .006), cyl("sp", (0, 0, .80), (0, 0, .92), .006, "metall_klein", 10, .0006), cyl("g", (0, 0, -.07), (0, 0, .07), .014, "gummi", 16), box("tape", (0, 0, .74), (.022, .022, .10), "klebeband", .006)]; waffe("skistock", T)
reset(); T = [poly("gr", [(-.030, -.105), (.022, -.105), (.030, .012), (-.018, .018)], .029, "schwarz_klein", .006), poly("ra", [(-.040, .012), (.128, .012), (.130, .036), (-.045, .036)], .026, "schwarz_klein", .003), poly("sl", [(-.052, .036), (.132, .036), (.132, .064), (.126, .069), (-.050, .069)], .027, "waffenstahl", .003), tube("ab", [(0, .030, .014), (0, .062, -.004), (0, .058, -.030), (0, .026, -.030)], .0035, "schwarz_klein", .012, 8), poly("abz", [(.034, .010), (.042, .010), (.045, -.018), (.039, -.018)], .007, "waffenstahl", .001), cyl("l", (0, .128, .054), (0, .1335, .054), .0068, "schwarz_klein", 16), box("kv", (0, .122, .072), (.003, .008, .006), "metall_klein", .0005)] + [box("kh", (x, -.044, .072), (.007, .007, .007), "schwarz_klein", .0008) for x in (-.007, .007)] + [box("ri", (0, -.045 + i * .005, .052), (.0285, .002, .026), "schwarz_klein", 0) for i in range(5)]; waffe("pistole", T)
reset(); T = [poly("gr", [(-.030, -.10), (.020, -.10), (.028, .012), (-.018, .018)], .030, "schwarz_klein", .007), poly("ko", [(-.045, .012), (.115, .010), (.120, .030), (.105, .062), (-.040, .062)], .036, "gelb_klein", .007), box("ka", (0, .128, .036), (.034, .040, .040), "schwarz_klein", .005), poly("abz", [(.034, .010), (.042, .010), (.045, -.018), (.039, -.018)], .009, "schwarz_klein", .001), tube("ab", [(0, .030, .014), (0, .064, -.004), (0, .058, -.030), (0, .026, -.030)], .004, "schwarz_klein", .012, 8)]; waffe("taser", T)
reset(); T = [poly("sch", [(-.33, -.075), (-.33, .045), (-.05, .055), (-.01, .055), (.0, .022), (-.012, -.03), (-.03, -.095), (-.058, -.095), (-.062, -.02), (-.12, -.012)], .040, "holz", .010), box("ka", (0, .085, .045), (.040, .21, .062), "waffenstahl", .006), cyl("l", (0, .18, .062), (0, .66, .062), .0125, "waffenstahl", 22), cyl("l2", (0, .655, .062), (0, .664, .062), .0135, "waffenstahl", 22, .0125), cyl("m", (0, .18, .034), (0, .56, .034), .0125, "waffenstahl", 20), cyl("v", (0, .29, .034), (0, .47, .034), .022, "holz", 22, bevel=.004), tube("ab", [(0, .028, .02), (0, .072, .006), (0, .064, -.022), (0, .022, -.022)], .0038, "waffenstahl", .014, 8), poly("abz", [(.036, .014), (.044, .014), (.047, -.012), (.041, -.012)], .008, "waffenstahl", .001), cyl("ko", (0, .650, .076), (0, .650, .080), .0028, "metall_klein", 10)] + [cyl("ri", (0, .305 + i * .022, .034), (0, .313 + i * .022, .034), .0232, "holz", 22) for i in range(7)]; waffe("schrotflinte", T)
reset(); T = [poly("gr", [(-.045, -.10), (-.008, -.105), (.022, .012), (-.022, .018)], .030, "schwarz_klein", .007), poly("un", [(-.06, .010), (.175, .010), (.175, .048), (-.06, .048)], .036, "schwarz_klein", .004), poly("ob", [(-.06, .048), (.20, .048), (.20, .088), (-.055, .088)], .038, "waffenstahl", .005), poly("mag", [(.075, .015), (.135, .015), (.160, -.135), (.100, -.150)], .024, "schwarz_klein", .004), box("vs", (0, .315, .066), (.046, .235, .046), "schwarz_klein", .011, 4), cyl("l", (0, .43, .066), (0, .57, .066), .0085, "waffenstahl", 18), cyl("mf", (0, .57, .066), (0, .615, .066), .0125, "waffenstahl", 18), cyl("pu", (0, -.06, .060), (0, -.20, .060), .015, "waffenstahl", 18), poly("sc", [(-.17, .085), (-.285, .085), (-.290, -.045), (-.262, -.045), (-.225, .032), (-.17, .036)], .032, "schwarz_klein", .007), box("sr", (0, .11, .092), (.021, .50, .008), "schwarz_klein", .001), tube("ab", [(0, .026, .014), (0, .066, .0), (0, .062, -.026), (0, .020, -.026)], .0038, "schwarz_klein", .012, 8), poly("abz", [(.034, .012), (.042, .012), (.045, -.014), (.039, -.014)], .007, "waffenstahl", .001), lathe_y("op", [(.0185, .02), (.0215, .02), (.0215, .085), (.0185, .085), (.0185, .02)], (0, 0, .124)), cyl("rp", (0, .060, .124), (0, .0605, .124), .0011, "leuchtpunkt", 10), box("of", (0, .052, .103), (.018, .04, .014), "schwarz_klein", .002)] + [box("rs", (0, -.12 + i * .02 + .02, .0985), (.021, .009, .005), "schwarz_klein", 0) for i in range(23)]; waffe("sturmgewehr", T)
reset(); T = [box("k", (0, 0, .025), (.10, .07, .05), "karton", .002), box("e", (0, 0, .0505), (.08, .05, .001), "gelb_klein", 0)] + [cyl("p", (x, y, .05), (x, y, .058), .0046, "messing", 10) for x in (-.03, -.01, .01, .03) for y in (-.018, 0, .018)]; beute("munition", T)
reset(); T = [box("k", (0, 0, .03), (.11, .075, .06), "rot_klein", .002)] + [cyl("p", (x, y, .06), (x, y, .072), .0095, "messing", 12) for x in (-.036, -.012, .012, .036) for y in (-.02, .012)]; beute("schrot", T)
reset(); T = [box("k", (0, 0, .012), (.05, .06, .024), "gelb_klein", .004), box("k2", (0, .035, .012), (.045, .02, .02), "schwarz_klein", .003)]; beute("kartusche", T)
