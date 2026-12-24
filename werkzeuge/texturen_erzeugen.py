"""Erzeugt alle Oberflaechen, Schilder und Geraeusche. Aufruf: python3 werkzeuge/texturen_erzeugen.py"""
import os, wave
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
T = os.path.join(R, "texturen"); S = os.path.join(R, "sounds")
rng = np.random.default_rng(30)
N = 1024
fx = np.fft.fftfreq(N)[:, None] * N; fy = np.fft.rfftfreq(N)[None, :] * N

def noise(beta=1.8, lo=1, hi=400, sx=1.0, sy=1.0):
    """kachelbares Rauschen 0..1; sx/sy strecken die Struktur"""
    f = np.sqrt((fx * sy) ** 2 + (fy * sx) ** 2) + 1e-6
    amp = np.where((f >= lo) & (f <= hi), f ** (-beta / 1.0), 0)
    n = np.fft.irfft2(amp * np.exp(2j * np.pi * rng.random(f.shape)), s=(N, N))
    n = (n - n.mean()) / (n.std() + 1e-9)
    return np.clip(n / 5 + .5, 0, 1).astype(np.float32)
def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def save(name, col, h, rough, strength=2.0, metal=None):
    col = np.clip(col, 0, 1)
    Image.fromarray((col * 255).astype(np.uint8)).save(f"{T}/{name}_farbe.png")
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * strength * 8
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * strength * 8
    l = np.sqrt(dx * dx + dy * dy + 1)
    n = np.stack([-dx / l, dy / l, 1 / l], -1) * .5 + .5
    Image.fromarray((n * 255).astype(np.uint8)).save(f"{T}/{name}_normal.png")
    ao = np.clip(1 - (Hblur(h) - h) * 3, 0, 1)
    orm = np.stack([ao, np.clip(rough, 0, 1), np.zeros_like(ao) if metal is None else metal], -1)
    Image.fromarray((orm * 255).astype(np.uint8)).save(f"{T}/{name}_orm.png")
def Hblur(h):
    f = np.sqrt(fx ** 2 + fy ** 2)
    return np.fft.irfft2(np.fft.rfft2(h) * np.exp(-(f / 40) ** 2), s=(N, N))
def rgb(c, m=None):
    c = np.array(c, np.float32); return np.ones((N, N, 1)) * c if m is None else c * m[..., None]
def mix(a, b, m): return a * (1 - m[..., None]) + b * m[..., None]
yy, xx = np.mgrid[0:N, 0:N] / N

# Steinboden: 2,4 m Kachel mit 4x4 Platten zu 60 cm
g = 4; u = (xx * g) % 1; v = (yy * g) % 1
edge = np.minimum(np.minimum(u, 1 - u), np.minimum(v, 1 - v))
fuge = 1 - ss(.004, .011, edge)
pid = ((xx * g).astype(int) + g * (yy * g).astype(int))
tone = rng.normal(0, .025, g * g)[pid]
sp = noise(.2, 60, 400); sp2 = noise(.4, 30, 200); wolke = noise(1.6, 2, 60)
c = rgb((.43, .42, .40)) + tone[..., None] + (wolke - .5)[..., None] * .16
c = mix(c, rgb((.20, .20, .20)), ss(.64, .72, sp) * .75); c = mix(c, rgb((.72, .70, .66)), ss(.66, .74, sp2) * .6)
kr = ss(.80, .86, noise(.9, 4, 300, 1, 14)) + ss(.80, .86, noise(.9, 4, 300, 14, 1))
c = mix(c, rgb((.12, .115, .11)), fuge * .85)
save("boden", c, -fuge * .5 + kr * -.04 + wolke * .02, .22 + wolke * .28 + fuge * .5 + kr * .2, 1.0)

# Sichtbeton / verputzte Wand
a = noise(1.7, 1, 300); b = noise(.7, 20, 400); lauf = noise(1.5, 2, 200, 1, 9)
c = rgb((.56, .56, .545)) + ((a - .5) * .22 + (b - .5) * .10)[..., None]
c = mix(c, rgb((.34, .32, .29)), ss(.58, .85, lauf) * .55)
por = ss(.76, .84, noise(.3, 60, 300))
save("wand", c * (1 - por[..., None] * .35), a * .25 + b * .15 - por * .4, .78 + (a - .5) * .2, 1.2)

# Lackiertes Metall mit Kratzern und Abplatzern
a = noise(1.7, 2, 300); k = ss(.78, .84, noise(.8, 6, 400, 1, 20)); ab = ss(.80, .83, noise(1.4, 4, 300))
c = rgb((.80, .80, .80)) + (a - .5)[..., None] * .16
c = mix(c, rgb((.33, .30, .27)), ab * .8)
save("lack", c, -ab * .3 - k * .1 + b * .04, .42 + (a - .5) * .35 + ab * .35, 1.0, ab * .4)

# Gebuerstetes Metall
br = noise(.5, 8, 500, 1, 40); fl = noise(1.8, 1, 60)
c = rgb((.60, .61, .62)) + ((br - .5) * .16 + (fl - .5) * .14)[..., None]
save("metall", c, br * .12, .32 + (fl - .5) * .35 + (br - .5) * .18, .7, np.ones((N, N)))

# Gummi
a = noise(1.5, 2, 400); f = noise(.2, 100, 480)
c = rgb((.055, .055, .058)) + ((a - .45) * .06)[..., None]
save("gummi", c, f * .2 + a * .1, .62 + (a - .5) * .45, 1.0)

# Kofferkunststoff (Narbung)
f = noise(.3, 90, 420); a = noise(1.7, 2, 200); k = ss(.80, .85, noise(.8, 5, 400, 6, 1))
c = rgb((.86, .86, .86)) + (a - .5)[..., None] * .12 + k[..., None] * .1
save("kunststoff", c, f * .3 - k * .12, .44 + (a - .5) * .25 + k * .15, .9)

# Gewebe
w = 128; tu = np.sin(xx * np.pi * 2 * w); tv = np.sin(yy * np.pi * 2 * w)
chk = ((xx * w * 2).astype(int) + (yy * w * 2).astype(int)) % 2
h = np.where(chk == 0, np.abs(tu), np.abs(tv)); a = noise(1.5, 2, 300)
c = rgb((.78, .78, .78)) * (.72 + .28 * h[..., None]) + (a - .5)[..., None] * .18
save("stoff", c, h * .4 + a * .3, .88 + (a - .5) * .1, .9)

# Leder / Kunstleder
z = noise(.9, 25, 160); a = noise(1.7, 2, 200); z = np.abs(z - .5) * 2
c = rgb((.75, .75, .75)) * (.75 + .5 * z[..., None]).clip(0, 1) + (a - .5)[..., None] * .12
save("leder", c, ss(0, .25, z) * .5, .50 + (a - .5) * .4, .8)

# Deckenplatte 60x60 (Mineralfaser): eine Kachel
e = np.minimum(np.minimum(xx, 1 - xx), np.minimum(yy, 1 - yy))
rahmen = 1 - ss(.018, .021, e); loch = ss(.70, .75, noise(.3, 40, 160)); fleck = ss(.55, .9, noise(1.9, 1, 60))
c = rgb((.66, .655, .63)) - loch[..., None] * .28
c = mix(c, rgb((.70, .70, .70)), rahmen)
save("decke", c, rahmen * .5 - loch * .4, .92 - rahmen * .5, 1.0)

# Holzlaminat
j = noise(1.4, 1, 200, 1, 14); fa = noise(.4, 40, 500, 1, 30)
m = (np.sin((j * 14)) * .5 + .5)
c = mix(rgb((.30, .20, .125)), rgb((.43, .30, .19)), m * .6 + fa * .4)
save("holz", c, fa * .1, .48 + (fa - .5) * .2, .5)

# Rohe Bretter (Fichte, verwittert)
j = noise(1.3, 1, 200, 1, 18); fa = noise(.4, 40, 500, 1, 34); m = np.sin(j * 26) * .5 + .5; a = noise(1.6, 1, 60)
c = mix(rgb((.42, .32, .215)), rgb((.60, .485, .345)), m * .55 + fa * .45) * (.72 + .56 * a[..., None])
ri = ss(.80, .86, noise(.7, 5, 400, 1, 30)); c = mix(c, rgb((.12, .09, .065)), ri * .7)
save("bretter", c, fa * .3 + m * .1 - ri * .4, .82 + (fa - .5) * .2, 1.0)
# Rostiges Fass
a = noise(1.5, 1, 300); r_ = ss(.40, .60, a * .75 + .25 * noise(.8, 10, 400)); b_ = noise(1.2, 4, 400)
c = mix(rgb((.10, .135, .17)), rgb((.27, .135, .065)) * (.6 + .8 * b_[..., None]), r_); c = mix(c, rgb((.03, .027, .025)), ss(.55, .8, noise(1.6, 1, 40)) * .7)
save("tonne", c, r_ * .3 + b_ * .3 * r_, .55 + r_ * .35, 1.2, (1 - r_) * .5)

# Schnee
a = noise(1.6, 2, 300); f = noise(.3, 60, 480); d = noise(1.9, 1, 14)
c = rgb((.86, .885, .92)) + ((a - .5) * .06 + (f - .5) * .05)[..., None]
save("schnee", c, a * .5 + f * .12 + d * .8, .82 - ss(.75, .8, f) * .35, 1.3)

# Gemustertes Hemd / Strick fuer Kleidung
p = (np.sin(xx * np.pi * 2 * 60) > 0).astype(float)
st = np.abs(((yy * 60 + np.abs(((xx * 60) % 1) - .5) * 1.2) % 1) - .5) * 2
c = rgb((.8, .8, .8)) * (.6 + .4 * st[..., None])
save("strick", c, st * .6, .93 + 0 * st, 1.0)

# Schmutzmaske und Rauschen fuer Shader, Eisblumen (Alpha) fuers Glas
Image.fromarray((np.stack([noise(1.6, 1, 120), noise(1.9, 1, 14), noise(.9, 4, 300)], -1) * 255).astype(np.uint8)).save(f"{T}/rauschen.png")

# ---------- Schilder ----------
F = lambda s, w="Bold": ImageFont.truetype(f"{R}/schriften/Inter-{w}.otf", s)
def dreck(im, st=.25):
    im = im.convert("RGB"); a = np.asarray(im).astype(np.float32)
    n = np.asarray(Image.fromarray((noise(1.5, 1, 200) * 255).astype(np.uint8)).resize(im.size)).astype(np.float32) / 255
    return Image.fromarray(np.clip(a * (1 - st * ss(.35, .8, n)[..., None]), 0, 255).astype(np.uint8))
def pfeil(d, x, y, s, rot, col):
    pts = np.array([(-.5, 0), (0, -.5), (.08, -.38), (-.22, -.09), (.5, -.09), (.5, .09), (-.22, .09), (.08, .38), (0, .5)]) * s
    c_, s_ = np.cos(np.radians(rot)), np.sin(np.radians(rot))
    d.polygon([(x + px * c_ - py * s_, y + px * s_ + py * c_) for px, py in pts], fill=col)
SW = (24, 24, 26); GE = (232, 178, 22); WE = (235, 235, 230)
im = Image.new("RGB", (2048, 384), GE); d = ImageDraw.Draw(im)
d.rounded_rectangle((60, 60, 324, 324), 24, fill=SW); d.text((192, 192), "3", font=F(220), fill=GE, anchor="mm")
d.text((390, 130), "Gepäckausgabe", font=F(150), fill=SW, anchor="lm"); d.text((394, 268), "Baggage claim", font=F(96, "Regular"), fill=SW, anchor="lm")
dreck(im).save(f"{T}/schild_gepaeck.png")
im = Image.new("RGB", (2048, 512), SW); d = ImageDraw.Draw(im)
for i, (t, e_, r_) in enumerate([("Sicherheitskontrolle", "Security", 0), ("Buchladen · Burger", "Shops & food", 0), ("Gates A1–A9", "Gates", 90)]):
    y = 90 + i * 166
    pfeil(d, 110, y, 100, r_, GE); d.text((210, y), t, font=F(92), fill=WE, anchor="lm"); d.text((1960, y), e_, font=F(64, "Regular"), fill=(160, 160, 158), anchor="rm")
dreck(im).save(f"{T}/schild_wege.png")
im = Image.new("RGB", (1536, 1024), (9, 12, 16)); d = ImageDraw.Draw(im)
d.rectangle((0, 0, 1536, 120), fill=(18, 40, 66)); d.text((40, 60), "Ankunft  Arrivals", font=F(64), fill=WE, anchor="lm"); d.text((1496, 60), "03:17", font=F(64), fill=GE, anchor="rm")
fl = [("14:05", "NV 218", "Oslo", "Annulliert"), ("14:20", "KR 4471", "Reykjavík", "Annulliert"), ("14:35", "NV 902", "Helsinki", "Annulliert"), ("15:10", "TL 77", "Zürich", "Umgeleitet"), ("15:25", "KR 1130", "Tromsø", "Annulliert"), ("15:50", "NV 341", "Riga", "Kein Kontakt"), ("16:05", "TL 530", "Wien", "Annulliert"), ("16:40", "KR 88", "Bergen", "Annulliert")]
for i, (z, n_, o, s_) in enumerate(fl):
    y = 180 + i * 96
    if i % 2 == 0: d.rectangle((0, y - 48, 1536, y + 48), fill=(15, 20, 27))
    for x, t, col in ((40, z, WE), (260, n_, (150, 165, 180)), (560, o, WE), (1040, s_, (236, 92, 66) if s_ != "Umgeleitet" else GE)): d.text((x, y), t, font=F(56, "Medium"), fill=col, anchor="lm")
d.text((40, 976), "Alle Flüge eingestellt. Bitte bleiben Sie im Gebäude.", font=F(46, "Medium"), fill=GE, anchor="lm")
im.save(f"{T}/tafel.png")
im = Image.new("RGB", (768, 384), (8, 110, 62)); d = ImageDraw.Draw(im)
d.ellipse((250, 60, 306, 116), fill=WE); d.line([(270, 125), (225, 215)], fill=WE, width=44); d.line([(262, 140), (330, 190)], fill=WE, width=22); d.line([(258, 140), (180, 160)], fill=WE, width=22)
d.line([(228, 215), (290, 260), (268, 330)], fill=WE, width=26); d.line([(224, 210), (190, 280), (120, 300)], fill=WE, width=26)
d.rectangle((60, 60, 90, 330), fill=WE); pfeil(d, 560, 192, 220, 0, WE)
im.save(f"{T}/notausgang.png")
im = Image.new("RGB", (768, 1086), (222, 220, 212)); d = ImageDraw.Draw(im)
d.rectangle((0, 0, 768, 190), fill=(150, 32, 28)); d.text((384, 95), "STURMWARNUNG", font=F(78), fill=WE, anchor="mm")
for i, t in enumerate(["Der Flugbetrieb ist bis", "auf Weiteres eingestellt.", "", "Verlassen Sie das", "Gebäude nicht.", "", "Räumfahrzeuge sind", "nicht mehr unterwegs."]): d.text((60, 280 + i * 72), t, font=F(50, "Medium"), fill=SW, anchor="lm")
d.text((60, 990), "Flughafenleitung", font=F(38, "Regular"), fill=(90, 90, 90), anchor="lm")
dreck(im, .35).save(f"{T}/aushang.png")
im = Image.new("RGB", (256, 512), (238, 236, 228)); d = ImageDraw.Draw(im)
d.rectangle((0, 0, 256, 90), fill=(30, 72, 120)); d.text((128, 45), "OSL", font=F(64), fill=WE, anchor="mm")
x = 20
while x < 230:
    b_ = int(rng.integers(3, 10)); d.rectangle((x, 130, x + b_, 420), fill=SW); x += b_ + int(rng.integers(3, 9))
d.text((128, 460), "NV 902", font=F(44), fill=SW, anchor="mm"); im.save(f"{T}/anhaenger.png")

# ---------- Geraeusche ----------
SR = 44100
def wav(n, x, g=.8):
    x = x / (np.abs(x).max() + 1e-9) * g
    with wave.open(f"{S}/{n}.wav", "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x * 32767).astype(np.int16).tobytes())
def band(n, lo, hi, p=0.):
    X = np.fft.rfft(rng.normal(size=n)); f = np.fft.rfftfreq(n, 1 / SR) + 1
    return np.fft.irfft(X * (1 / (1 + (lo / f) ** 4)) * (1 / (1 + (f / hi) ** 4)) * f ** -p, n)
n = SR * 24; t = np.arange(n) / SR
def slow(k): return sum(np.sin(2 * np.pi * t * i / 24 + rng.random() * 6.28) / (1 + i * .3) for i in range(1, k)) / 3
e1 = np.clip(.55 + .4 * slow(9), .05, 2); e2 = np.clip(.3 + .5 * slow(14), 0, 2)
def nrm(x): return x / x.std()
heul = nrm(band(n, 330, 420, 0)) * np.clip(slow(12), 0, 1) ** 2
wav("wind", nrm(band(n, 40, 260, .4)) * e1 + .35 * nrm(band(n, 300, 900, .5)) * e2 + .10 * heul, .75)
for i in range(4):
    m = int(SR * .22); q = np.arange(m) / SR
    wav(f"schritt{i+1}", nrm(band(m, 60, 420)) * np.exp(-q * 38) + .25 * nrm(band(m, 1500, 5200)) * np.exp(-((q - .03) / .022) ** 2), .5)
m = int(SR * 1.1); q = np.arange(m) / SR; fr = 60 + 70 * q
z = nrm(band(m, 1800, 7000)) * (.35 + .65 * (np.sin(2 * np.pi * np.cumsum(fr) / SR) > .2)) * np.sin(np.pi * np.clip(q / 1.1, 0, 1)) ** .5
wav("reissverschluss", z, .35)
m = int(SR * .35); q = np.arange(m) / SR
wav("deckel", nrm(band(m, 70, 500)) * np.exp(-q * 22) + .3 * nrm(band(m, 900, 3000)) * np.exp(-q * 60), .6)
wav("nehmen", nrm(band(int(SR * .25), 500, 3800)) * np.exp(-((np.arange(int(SR * .25)) / SR - .09) / .05) ** 2), .35)
m = int(SR * .06); q = np.arange(m) / SR; wav("klick", np.sin(2 * np.pi * 1900 * q) * np.exp(-q * 160) + .4 * nrm(band(m, 1000, 6000)) * np.exp(-q * 200), .35)

# ---------- Etappe 2 ----------
rng = np.random.default_rng(52)
n = SR * 12
k = np.zeros(n)
for _ in range(210):   # Knacken
    p_ = int(rng.integers(0, n - 3000)); l_ = int(rng.integers(150, 1400)); k[p_:p_ + l_] += band(l_, 700, 6500) * np.exp(-np.arange(l_) / l_ * 7) * rng.random() ** 3 * 9
wav("feuer", nrm(band(n, 60, 480, .3)) * .33 + nrm(band(n, 500, 2400, .4)) * .07 + k, .7)
m = int(SR * .5); q = np.arange(m) / SR
kn = nrm(band(m, 200, 2600)); wav("zerlegen", kn * (np.exp(-q * 30) + .7 * np.exp(-np.clip(q - .17, 0, 9) * 34) * (q > .17) + .5 * np.exp(-np.clip(q - .30, 0, 9) * 26) * (q > .30)), .6)
m = int(SR * .4); q = np.arange(m) / SR; wav("bauen", nrm(band(m, 90, 900)) * (np.exp(-q * 32) + .8 * np.exp(-np.clip(q - .2, 0, 9) * 32) * (q > .2)), .7)
m = int(SR * .7); q = np.arange(m) / SR; wav("anzuenden", nrm(band(m, 1500, 6000)) * np.exp(-q * 45) + .8 * nrm(band(m, 120, 900)) * np.clip((q - .1) * 5, 0, 1) * np.exp(-np.clip(q - .3, 0, 9) * 7), .5)
m = int(SR * .5); q = np.arange(m) / SR; wav("essen", nrm(band(m, 500, 3200)) * (.5 + .5 * np.sin(2 * np.pi * 7 * q)) ** 3 * np.exp(-q * 4), .35)

# Jackenstoff: dichtes Nylon mit Knitterfalten, abgewetzten Graten und Schmutz in den Falten
def verzerrt(h, a, b, k): return h[(np.arange(N)[:, None] + (a * k).astype(int)) % N, (np.arange(N)[None, :] + (b * k).astype(int)) % N]
wa, wb = noise(2.2, 1, 12) - .5, noise(2.2, 1, 12) - .5
gr = sum(g_ * (1 - np.clip(np.abs(verzerrt(noise(1.5, l_, l_ * 5, s1, s2), wa, wb, 260) - .5) * k_, 0, 1)) ** 1.6 for g_, l_, s1, s2, k_ in ((1.0, 2, 1.0, 2.2, 7), (.55, 5, 2.0, 1.0, 6), (.25, 12, 1.0, 1.0, 5)))
gr = gr / gr.max(); rip = np.maximum(ss(.88, 1, np.abs(np.sin(xx * np.pi * 90))), ss(.88, 1, np.abs(np.sin(yy * np.pi * 90)))); fein = noise(.4, 120, 400); sch = noise(1.7, 2, 200)
c = rgb((.72, .72, .72)) * (.80 + .26 * gr[..., None] + .06 * rip[..., None]) * (1 - .30 * ss(.52, .75, sch)[..., None]) + (fein - .5)[..., None] * .10
save("jacke", c, gr * 1.5 + rip * .035 + fein * .05, .70 + (sch - .5) * .25 - gr * .12, 1.6)

# Flamme und Rauch als weiche, ausgefranste Flecken (nur Deckkraft)
M = 256; v_, u_ = np.mgrid[0:M, 0:M] / (M - 1.0); st = noise(1.4, 3, 60)[:M * 2:2, :M * 2:2]; st2 = noise(1.6, 2, 40)[M * 2:M * 4:2, :M * 2:2]
br = .40 * np.sin(np.clip(v_, 0, 1) ** 1.5 * np.pi) ** .8 + .015; x_ = u_ - .5 + (st - .5) * .42 * (1 - v_)
fl = ss(1.0, .25, np.abs(x_) / br) * ss(0, .25, v_) * ss(1.0, .86, v_) * (.35 + .65 * ss(.32, .62, st2 + v_ * .22))
r_ = np.hypot(u_ - .5, v_ - .5) * 2 + (st - .5) * .9; ra = ss(.95, .15, r_) * (.45 + .55 * ss(.3, .7, st2)) * ss(1, .8, np.hypot(u_ - .5, v_ - .5) * 2)
for n_, a_ in (("flamme", fl), ("rauch", ra)): Image.fromarray(np.dstack([np.full((M, M, 3), 255, np.uint8), (np.clip(a_, 0, 1) * 255).astype(np.uint8)])).save(f"{T}/{n_}.png")
