"""Stellt die Import-Dateien ein: Modelle nutzen die Materialien aus materialien/, Texturen bekommen Mipmaps."""
import glob, json, os, re, struct
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
for f in glob.glob(R + "/modelle/*.glb"):
    b = open(f, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n])
    pf = lambda n: ("ph/" if n.startswith("ph_") else "") + n
    mats = {m["name"]: {"use_external/enabled": True, "use_external/fallback_path": f"res://materialien/{pf(m['name'])}.tres", "use_external/path": f"res://materialien/{pf(m['name'])}.tres"} for m in j.get("materials", [])}
    for k in mats: assert os.path.exists(f"{R}/materialien/{pf(k)}.tres"), k
    p = f + ".import"; s = open(p).read()
    s = re.sub(r"_subresources=.*?(?=\n[a-z_]+/|\Z)", lambda m: "_subresources=" + json.dumps({"materials": mats}), s, flags=re.S); open(p, "w").write(s)
for f in glob.glob(R + "/texturen/*.png.import") + glob.glob(R + "/texturen/*.jpg.import") + glob.glob(R + "/texturen/ph/*.import"):
    s = open(f).read(); s = re.sub(r"compress/mode=\d", "compress/mode=2", s); s = s.replace("mipmaps/generate=false", "mipmaps/generate=true")
    s = re.sub(r"compress/normal_map=\d", f"compress/normal_map={1 if '_normal' in f else 0}", s); s = re.sub(r"detect_3d/compress_to=\d", "detect_3d/compress_to=0", s); open(f, "w").write(s)
for p in (R + "/sounds/wind.wav.import", R + "/sounds/feuer.wav.import", R + "/sounds/musik.wav.import", R + "/sounds/radio1.wav.import", R + "/sounds/radio2.wav.import"):
    s = open(p).read().replace("edit/loop_mode=0", "edit/loop_mode=2"); open(p, "w").write(s)
for f in glob.glob(R + "/texturen/symbole/*.png.import"):
    s = open(f).read().replace("mipmaps/generate=false", "mipmaps/generate=true"); s = re.sub(r"detect_3d/compress_to=\d", "detect_3d/compress_to=0", s); open(f, "w").write(s)
