"""Zweiter Schritt nach scans_holen.py: blender -b -P werkzeuge/scans_umwandeln.py [-- name name]"""
import bpy, math, os, re, sys
from mathutils import Euler, Matrix, Vector
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); Z = os.environ.get("PH", "/tmp/ph")
exec(open(R + "/werkzeuge/scans_liste.py").read())
nur = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else None
def grenzen(l): P = [v.co for o in l for v in o.data.vertices]; return Vector(map(min, zip(*P))), Vector(map(max, zip(*P)))
def laden(d):
    vor = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=f"{Z}/mod/{d['ph']}/{d['ph']}.gltf"); bpy.context.view_layer.update(); neu = [o for o in bpy.data.objects if o not in vor]; L = []
    for o in [o for o in neu if o.type == "MESH"]:
        n = re.sub(r"\.\d+$", "", o.name)
        if d.get("nur") and not re.search(d["nur"], n) or d.get("ohne") and re.search(d["ohne"], n): continue
        m = o.data.copy(); m.transform(o.matrix_world); q = bpy.data.objects.new(n, m); bpy.context.scene.collection.objects.link(q); L.append(q)
    for o in neu: bpy.data.objects.remove(o)
    assert L, d
    g = d.get("gr", 1.0); g = (g,) * 3 if isinstance(g, (int, float)) else g; M = Matrix.Diagonal((*g, 1)) @ Euler([math.radians(x) for x in d.get("dreh", (0, 0, 0))]).to_matrix().to_4x4()
    for o in L: o.data.transform(M)
    lo, hi = grenzen(L); auf = d.get("auf", "boden"); p = Vector(d.get("pos", (0, 0, 0)))
    if auf == "boden": v = Vector((-(lo.x + hi.x) / 2, -(lo.y + hi.y) / 2, -lo.z))
    elif auf == "mitte": v = -(lo + hi) / 2
    elif auf == "roh": v = Vector((0, 0, 0))
    else: a, b = grenzen([o for o in L if auf in o.name]); v = -(a + b) / 2
    for o in L: o.data.transform(Matrix.Translation(v + p))
    return L
def eins(L, n, tris):
    for m in {o.data for o in L}:
        for i, x in enumerate(m.materials):
            t = re.sub(r"\.\d+$", "", x.name); t = t if t.startswith("ph_") else "ph_" + re.sub(r"\W", "_", t); m.materials[i] = bpy.data.materials.get(t) or bpy.data.materials.new(t)
    bpy.ops.object.select_all(action="DESELECT")
    for o in L: o.select_set(True)
    bpy.context.view_layer.objects.active = L[0]; bpy.ops.object.join(); o = bpy.context.object; o.name = n; o.data.calc_loop_triangles(); k = len(o.data.loop_triangles)
    if k > tris: x = o.modifiers.new("d", "DECIMATE"); x.ratio = tris / k; bpy.ops.object.modifier_apply(modifier="d")
    return o
for ziel, d in {**MODELLE, **DEKO}.items():
    if nur and ziel not in nur: continue
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for m in list(bpy.data.materials): bpy.data.materials.remove(m)
    L = laden(d); T = d.get("tris", 2000); E = []
    if d.get("deckel"):
        k = [o for o in L if d["deckel"] in o.name]; rest = [o for o in L if o not in k]; lo, hi = grenzen(k); a = eins(rest, "Kiste", int(T * .7)); b = eins(k, "Deckel", int(T * .3))
        s = Vector((0, hi.y, lo.z)); b.data.transform(Matrix.Translation(-s)); b.location = s; E = [a, b]
    else:
        for x in d.get("dazu", []): L += [eins(laden(x), "dazu", x.get("tris", 1500))]
        E = [eins(L, ziel, T + sum(x.get("tris", 1500) for x in d.get("dazu", [])))]
    bpy.ops.object.select_all(action="DESELECT")
    for o in E: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f"{R}/modelle/{ziel}.glb", export_format="GLB", use_selection=True, export_yup=True, export_image_format="NONE", export_apply=True)
print("FERTIG")
