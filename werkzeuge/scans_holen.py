"""Holt gescannte Modelle und Oberflaechen von Poly Haven (CC0, https://polyhaven.com/license) und legt sie verkleinert ab.
1. python3 werkzeuge/scans_holen.py             laedt nach /tmp/ph, schreibt Texturen und werkzeuge/scans.json
2. blender -b -P werkzeuge/scans_umwandeln.py   passt die Modelle an und schreibt modelle/*.glb"""
import concurrent.futures as cf, json, os, re, subprocess
import numpy as np
from PIL import Image
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); Z = os.environ.get("PH", "/tmp/ph"); UA = "game-asset-fetch/1.0"
exec(open(R + "/werkzeuge/scans_liste.py").read())
def get(u, z):
    if os.path.exists(z) and os.path.getsize(z): return
    os.makedirs(os.path.dirname(z), exist_ok=True); subprocess.run(["curl", "-sfL", "--retry", "4", "-A", UA, "-o", z, u], check=True)
def files(i): z = f"{Z}/info/{i}.json"; get(f"https://api.polyhaven.com/files/{i}", z); return json.load(open(z))
def modell(i):
    g = files(i)["gltf"]["1k"]["gltf"]; b = f"{Z}/mod/{i}/"; get(g["url"], b + i + ".gltf")
    for p, d in g["include"].items(): get(d["url"], b + p)
def flaeche(i, res):
    f = files(i)
    for m in ("Diffuse", "nor_gl", "arm"): get(f[m][res]["jpg"]["url"], f"{Z}/tex/{i}_{m}_{res}.jpg")
def bild(p, gr): im = Image.open(p).convert("RGB"); return im if max(im.size) <= gr else im.resize((gr, gr), Image.LANCZOS)
if __name__ == "__main__":
    T = R + "/texturen/ph"; os.makedirs(T, exist_ok=True); groesse = {}
    for v in [x for d in [*MODELLE.values(), *DEKO.values()] for x in [d, *d.get("dazu", [])]]: groesse[v["ph"]] = max(groesse.get(v["ph"], 0), v.get("tex", 512))
    with cf.ThreadPoolExecutor(8) as e: list(e.map(modell, groesse)); list(e.map(lambda n: flaeche(FLAECHEN[n]["ph"], FLAECHEN[n].get("res", "1k")), FLAECHEN))
    M = {}
    def mat(a):
        i, gr = a; b = f"{Z}/mod/{i}/"; g = json.load(open(b + i + ".gltf"))
        for m in g["materials"]:
            p = m.get("pbrMetallicRoughness", {}); n = "ph_" + re.sub(r"\W", "_", m["name"]); d = {"alpha": m.get("alphaMode", "OPAQUE") != "OPAQUE", "farbe": p.get("baseColorFactor", [1, 1, 1, 1]), "rauh": p.get("roughnessFactor", 1), "metall": p.get("metallicFactor", 1)}
            for k, t in (("bild", p.get("baseColorTexture")), ("normale", m.get("normalTexture")), ("arm", p.get("metallicRoughnessTexture"))):
                if t is None: continue
                q = b + g["images"][g["textures"][t["index"]]["source"]]["uri"]; z = f"{n}_{ {'bild': 'farbe', 'normale': 'normal', 'arm': 'orm'}[k] }"
                if d["alpha"] and k == "bild": im = Image.open(q); im.resize((min(gr, im.size[0]),) * 2, Image.LANCZOS).save(f"{T}/{z}.png"); d[k] = z + ".png"
                else: bild(q, gr).save(f"{T}/{z}.jpg", quality=88); d[k] = z + ".jpg"
            M[n] = d
    with cf.ThreadPoolExecutor(4) as e: list(e.map(mat, groesse.items()))
    json.dump(M, open(R + "/werkzeuge/scans.json", "w"), indent=1, sort_keys=True)
    # Oberflaechen ersetzen die berechneten gleichen Namens. grau = entfaerbt und auf eine mittlere Helligkeit gebracht, damit die Materialfarbe wirkt
    for n, d in FLAECHEN.items():
        q = f"{Z}/tex/{d['ph']}_%s_{d.get('res', '1k')}.jpg"; f = np.asarray(Image.open(q % "Diffuse").convert("RGB")).astype(np.float32) / 255
        if "grau" in d: g_ = f.mean(-1, keepdims=True); f = np.repeat(np.clip((g_ / g_.mean() - 1) * d.get("kontrast", 1.0) + 1, 0, 2) * d["grau"], 3, -1)
        f = np.clip(f * d.get("hell", 1.0), 0, 1); Image.fromarray((f * 255).astype(np.uint8)).save(f"{R}/texturen/{n}_farbe.jpg", quality=90)
        Image.open(q % "nor_gl").convert("RGB").save(f"{R}/texturen/{n}_normal.jpg", quality=92); Image.open(q % "arm").convert("RGB").save(f"{R}/texturen/{n}_orm.jpg", quality=88)
        for k in ("farbe", "normal", "orm"):
            for x in (".png", ".png.import"):
                p = f"{R}/texturen/{n}_{k}{x}"
                if os.path.exists(p): os.remove(p)
