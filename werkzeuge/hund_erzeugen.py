"""Formt den Hund aus Abstandsfeldern, setzt Knochen und Gewichte. Fell entsteht im Shader (materialien/fell.gdshader).
UV und UV2 tragen die Ruhelage (fuer das Fellmuster), die Farbe das Fellbild, ihr Alpha die Felllaenge.
Aufruf: blender -b -P werkzeuge/hund_erzeugen.py"""
import bpy, os
import numpy as np
from mathutils import Vector
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "modelle")
# Blick nach +Y, oben +Z
K = {"rumpf": ((0, -.30, .57), (0, 0, .585), None), "brust": ((0, 0, .585), (0, .28, .60), "rumpf"), "hals": ((0, .28, .60), (0, .455, .79), "brust"), "kopf": ((0, .455, .79), (0, .70, .765), "hals"), "kiefer": ((0, .50, .765), (0, .665, .725), "kopf"),
     "schwanz1": ((0, -.36, .59), (0, -.44, .53), "rumpf"), "schwanz2": ((0, -.44, .53), (0, -.50, .42), "schwanz1"), "schwanz3": ((0, -.50, .42), (0, -.52, .28), "schwanz2")}
for s, x in (("L", -1), ("R", 1)):
    K.update({f"ohr.{s}": ((x * .058, .475, .865), (x * .080, .470, .975), "kopf"),
        f"vorn1.{s}": ((x * .085, .225, .51), (x * .095, .165, .36), "brust"), f"vorn2.{s}": ((x * .095, .165, .36), (x * .092, .195, .12), f"vorn1.{s}"), f"vorn3.{s}": ((x * .092, .195, .12), (x * .092, .25, .025), f"vorn2.{s}"),
        f"hint1.{s}": ((x * .080, -.27, .53), (x * .100, -.185, .345), "rumpf"), f"hint2.{s}": ((x * .100, -.185, .345), (x * .092, -.345, .185), f"hint1.{s}"), f"hint3.{s}": ((x * .092, -.345, .185), (x * .092, -.295, .025), f"hint2.{s}")})
H = .009; lo = np.array([-.20, -.64, -.03]); hi = np.array([.20, .78, 1.02]); n = np.ceil((hi - lo) / H).astype(int)
X, Y, Z = np.meshgrid(*[lo[i] + np.arange(n[i]) * H for i in range(3)], indexing="ij"); P = np.stack([X, Y, Z], -1).astype(np.float32); F = np.full(X.shape, 9., np.float32)
def weich(d, k):
    global F
    h = np.clip(.5 + .5 * (F - d) / k, 0, 1); F = F * (1 - h) + d * h - k * h * (1 - h)
def ei(c, r, k=.05, dreh=0.):
    q = P - np.array(c, np.float32); c_, s_ = np.cos(dreh), np.sin(dreh); q = np.stack([q[..., 0], q[..., 1] * c_ + q[..., 2] * s_, -q[..., 1] * s_ + q[..., 2] * c_], -1); r = np.array(r, np.float32)
    a = np.sqrt(((q / r) ** 2).sum(-1)); b = np.sqrt(((q / r ** 2) ** 2).sum(-1)); weich(a * (a - 1) / np.maximum(b, 1e-6), k)
def rohr(a, b, ra, rb, k=.03, platt=1.):
    a, b = np.array(a, np.float32), np.array(b, np.float32); q = P - a; v = b - a; t = np.clip((q @ v) / (v @ v), 0, 1); d = q - t[..., None] * v; d[..., 0] /= platt; weich(np.sqrt((d ** 2).sum(-1)) - (ra + (rb - ra) * t), k)
ei((0, .17, .485), (.118, .19, .165)); ei((0, .0, .52), (.112, .24, .125)); ei((0, -.22, .535), (.102, .16, .118)); ei((0, .285, .51), (.085, .09, .13))
rohr((0, .25, .57), (0, .44, .775), .115, .078, .06, .92)
ei((0, .485, .805), (.078, .092, .076), .04); rohr((0, .54, .795), (0, .665, .768), .042, .030, .035, .98); rohr((0, .52, .748), (0, .648, .728), .034, .020, .010, 1.0); ei((0, .688, .782), (.020, .016, .015), .010)
ei((-.034, .535, .822), (.026, .03, .022), .02); ei((.034, .535, .822), (.026, .03, .022), .02)
rohr((0, -.34, .585), (0, -.44, .53), .040, .042, .04); rohr((0, -.44, .53), (0, -.50, .42), .042, .046, .03); rohr((0, -.50, .42), (0, -.52, .27), .046, .016, .03)
for x in (-1, 1):
    ei((x * .082, .215, .475), (.050, .080, .115), .045, -.25); rohr((x * .092, .165, .37), (x * .092, .195, .13), .040, .024, .035); rohr((x * .092, .195, .13), (x * .092, .215, .045), .025, .026, .02); ei((x * .092, .238, .028), (.034, .050, .030), .018)
    ei((x * .078, -.255, .46), (.058, .092, .135), .045, .35); rohr((x * .096, -.19, .36), (x * .092, -.335, .195), .050, .025, .035); rohr((x * .092, -.340, .19), (x * .092, -.315, .05), .024, .024, .02); ei((x * .092, -.282, .028), (.032, .050, .029), .018)
    for z in (-1, 0, 1): ei((x * .092 + z * .019, .278 - abs(z) * .008, .020), (.012, .018, .017), .007); ei((x * .092 + z * .018, -.242 - abs(z) * .008, .020), (.011, .018, .016), .007)
    # Ohr: flache Muschel, vorn hohl
    q = P - np.array((x * .066, .468, .858), np.float32); t = np.clip(q[..., 2] / .120, -.1, 1); b = .036 * (1 - t) ** .72 + .001; mx = q[..., 0] - x * t * .016
    weich(np.maximum(np.maximum(np.sqrt(mx ** 2 + (q[..., 1] * .75) ** 2) - b, -(np.sqrt(mx ** 2 + (q[..., 1] - .020) ** 2) - b * .80)), np.maximum(q[..., 2] - .120, -q[..., 2] - .012)), .012)
# Surface Nets
def netz(F):
    S = F < 0; c = [(i, j, k) for i in (0, 1) for j in (0, 1) for k in (0, 1)]; m = tuple(s - 1 for s in F.shape)
    E = [F[i:m[0] + i, j:m[1] + j, k:m[2] + k] for i, j, k in c]; ni = sum((e < 0).astype(int) for e in E); akt = (ni > 0) & (ni < 8); idx = np.full(m, -1); idx[akt] = np.arange(akt.sum()); s = np.zeros((akt.sum(), 3)); w = np.zeros(akt.sum())
    for a in range(8):
        for b in range(a + 1, 8):
            d = [c[b][i] - c[a][i] for i in range(3)]
            if sum(map(abs, d)) != 1: continue
            fa, fb = E[a][akt], E[b][akt]; g = (fa < 0) != (fb < 0); t = np.where(g, fa / np.where(g, fa - fb, 1), 0); s += np.where(g[:, None], np.array(c[a]) + t[:, None] * np.array(d), 0); w += g
    V = lo + (np.argwhere(akt) + s / w[:, None]) * H; Q = []
    for ax in range(3):
        u, v = (ax + 1) % 3, (ax + 2) % 3; sl = [slice(1, m[i]) for i in range(3)]; sl[ax] = slice(0, m[ax]); sl2 = list(sl); sl2[ax] = slice(1, m[ax] + 1)
        A, B = S[tuple(sl)], S[tuple(sl2)]; o = np.argwhere(A != B) + np.array([0 if i == ax else 1 for i in range(3)]); vorw = A[A != B]; eu = np.eye(3, dtype=int)[u]; ev = np.eye(3, dtype=int)[v]
        q = np.stack([idx[tuple((o - a).T)] for a in (0 * eu, eu, eu + ev, ev)], 1); q[~vorw] = q[~vorw][:, ::-1]; Q.append(q)
    return V, np.concatenate(Q)
V, Q = netz(F)
for _ in range(3):   # glaetten
    s = np.zeros_like(V); c = np.zeros(len(V))
    for i in range(4): np.add.at(s, Q[:, i], V[Q[:, (i + 1) % 4]] + V[Q[:, i - 1]]); np.add.at(c, Q[:, i], 2)
    V += (s / c[:, None] - V) * .35
# Gewichte: Abstand zum Knochen, weich ueberblendet; Seiten getrennt
NB = list(K); D = np.zeros((len(V), len(NB)))
R = {"rumpf": .10, "brust": .13, "hals": .08, "kopf": .06, "kiefer": .012}
for i, b in enumerate(NB):
    a, e = np.array(K[b][0]), np.array(K[b][1]); v = e - a; t = np.clip(((V - a) @ v) / (v @ v), 0, 1); d = np.linalg.norm(V - a - t[:, None] * v, axis=1) - R.get(b, .03)
    if b.endswith(".L"): d = d + np.clip(V[:, 0] + .02, 0, 1) * 8
    if b.endswith(".R"): d = d + np.clip(-V[:, 0] + .02, 0, 1) * 8
    if b == "kiefer": d = np.where((V[:, 2] < .752) & (V[:, 1] > .53), -.05, .3)
    if b[:4] in ("vorn", "hint") and b[4] == "1": d += np.clip(.05 - np.abs(V[:, 0]), 0, 1) * 3
    if b.startswith("ohr"): d += np.clip(.875 - V[:, 2], 0, 1) * 6
    D[:, i] = d
D -= D.min(1, keepdims=True); W = np.exp(-(D / .022) ** 1.3)
E = np.unique(np.sort(np.concatenate([Q[:, [i, (i + 1) % 4]] for i in range(4)]), 1), axis=0)
for _ in range(5):
    S = W.copy(); c = np.ones(len(V)); np.add.at(S, E[:, 0], W[E[:, 1]]); np.add.at(S, E[:, 1], W[E[:, 0]]); np.add.at(c, E[:, 0], 1); np.add.at(c, E[:, 1], 1); ki = W[:, NB.index("kiefer")].copy(); W = S / c[:, None]
W[W < .03] = 0; W /= W.sum(1, keepdims=True)
# Fellbild: dunkler Sattel, helle Beine und Bauch, Maske
x, y, z = V.T; ru = lambda f, s: np.sin(x * f * 1.3 + s) * np.sin(y * f + s * 2) * np.sin(z * f * .9 + s * 3)
g = lambda a, b, t: np.clip((t - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((t - a) / (b - a), 0, 1))
def misch(c, d, m): return c * (1 - m[:, None]) + np.array(d) * m[:, None]
C = np.tile([.42, .27, .15], (len(V), 1)); C = misch(C, (.58, .44, .29), g(.47, .36, z + ru(30, 1) * .03) * (y < .40)); sat = g(.50, .60, z - np.abs(x) * .25 + ru(24, 2) * .03) * g(.45, .36, y) * g(-.50, -.42, y); C = misch(C, (.060, .050, .045), sat)
C = misch(C, (.075, .060, .050), g(-.47, -.505, y)); br = g(.30, .36, y) * g(.60, .50, z) ; C = misch(C, (.74, .66, .54), br)
C = misch(C, (.045, .038, .034), g(.555, .615, y) * g(.70, .74, z)); C = misch(C, (.60, .47, .32), g(.022, .05, np.abs(x)) * g(.80, .76, z) * g(.44, .47, y) * g(.58, .53, y)); C = misch(C, (.10, .075, .06), g(.485, .50, y) * g(.555, .54, y) * g(.835, .855, z) * g(.02, .0, np.abs(x)))
C = misch(C, (.05, .042, .038), g(.89, .93, z)); C = misch(C, (.006, .006, .007), g(.672, .680, y) * g(.76, .768, z))
L = np.full(len(V), .55); L = np.where(y > .5, .16, L); L = np.maximum(L, 1.0 * g(.20, .30, y) * g(.50, .40, y) * g(.38, .46, z)); L = np.maximum(L, 1.1 * g(-.38, -.44, y) * g(.24, .30, z)); L = np.minimum(L, .12 + 1.2 * g(.12, .44, z) + (y < -.42) * 1.0); L = np.where(z > .87, .14, L); L *= 1 - g(.655, .672, y); au = np.sqrt((np.abs(x) - .040) ** 2 + (y - .566) ** 2 + (z - .8215) ** 2); L *= g(.015, .034, au); C = misch(C, (.03, .025, .022), g(.024, .016, au)); L = np.clip(L * .9, 0, 1)
# ---- Blender
bpy.ops.wm.read_factory_settings(use_empty=True); me = bpy.data.meshes.new("Hund"); me.from_pydata(V.tolist(), [], Q.tolist()); me.update(); ob = bpy.data.objects.new("Hund", me); bpy.context.collection.objects.link(ob)
for p in me.polygons: p.use_smooth = True
li = np.array([l.vertex_index for l in me.loops]); u1 = me.uv_layers.new(name="a"); u2 = me.uv_layers.new(name="b"); u1.data.foreach_set("uv", np.stack([x[li], y[li]], 1).ravel()); u2.data.foreach_set("uv", np.stack([z[li], 0 * z[li]], 1).ravel())
ca = me.color_attributes.new("Farbe", "FLOAT_COLOR", "POINT"); ca.data.foreach_set("color", np.concatenate([C, L[:, None]], 1).ravel()); me.materials.append(bpy.data.materials.new("fell"))
teile = [ob]
def fest(o, knochen, mat):
    o.data.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat)); [setattr(p, "use_smooth", True) for p in o.data.polygons]; vg = o.vertex_groups.new(name=knochen); vg.add(range(len(o.data.vertices)), 1, "REPLACE"); teile.append(o)
for s in (-1, 1):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=.0150, location=(s * .0405, .566, .8215)); o = bpy.context.object; bpy.ops.object.transform_apply(); fest(o, "kopf", "auge")
bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=1, location=(0, .688, .783)); o = bpy.context.object; o.scale = (.0225, .017, .0165); bpy.ops.object.transform_apply(); fest(o, "kopf", "nase")
bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=1, location=(0, .60, .749)); o = bpy.context.object; o.scale = (.018, .055, .005); bpy.ops.object.transform_apply(); fest(o, "kiefer", "zunge")
bpy.ops.mesh.primitive_torus_add(major_radius=.106, minor_radius=.006, major_segments=40, location=(0, .345, .675), rotation=(-.85, 0, 0)); o = bpy.context.object; o.scale = (.95, 1, 2.6); bpy.ops.object.transform_apply(); fest(o, "hals", "halsband")
for i, b in enumerate(NB):
    vg = ob.vertex_groups.new(name=b)
    for j in np.nonzero(W[:, i])[0]: vg.add([int(j)], float(W[j, i]), "REPLACE")
ar = bpy.data.armatures.new("Knochen"); ao = bpy.data.objects.new("Knochen", ar); bpy.context.collection.objects.link(ao); bpy.context.view_layer.objects.active = ao; bpy.ops.object.mode_set(mode="EDIT")
for b, (a, e, el) in K.items():
    q = ar.edit_bones.new(b); q.head = a; q.tail = e
    if el: q.parent = ar.edit_bones[el]
bpy.ops.object.mode_set(mode="OBJECT")
for o in teile: o.parent = ao; m = o.modifiers.new("a", "ARMATURE"); m.object = ao
bpy.ops.object.select_all(action="SELECT"); bpy.ops.export_scene.gltf(filepath=f"{OUT}/hund.glb", export_format="GLB", export_yup=True, export_image_format="NONE", export_animations=False, export_skins=True, export_def_bones=False)
print("FERTIG hund", len(V), len(Q))
