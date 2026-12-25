"""Erzeugt die Kampf- und Bediengeraeusche als sounds/*.wav (alles berechnet, keine fremden Aufnahmen)."""
import os, wave
import numpy as np
S = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sounds"); SR = 44100; Z = np.random.default_rng(5)
def band(n, a, b, w=.35):
    f = np.fft.rfftfreq(n, 1 / SR); s = np.exp(1j * Z.uniform(0, 2 * np.pi, len(f))); m = np.clip((f - a * (1 - w)) / (a * w + 1), 0, 1) * np.clip((b * (1 + w) - f) / (b * w + 1), 0, 1); x = np.fft.irfft(s * m, n); return x / np.abs(x).max()
def t(s): return np.arange(int(SR * s)) / SR
def wav(n, x, g=.8):
    x = np.asarray(x, float); x = x / np.abs(x).max() * g; k = min(len(x) // 4, 400); x[-k:] *= np.linspace(1, 0, k)
    with wave.open(f"{S}/{n}.wav", "wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x * 32767).astype("<i2").tobytes())
def hall(x, laenge=1.3, staerke=.22, tief=2600):
    n = len(x) + int(SR * laenge); q = np.arange(int(SR * laenge)) / SR; ir = band(len(q), 120, tief) * np.exp(-q * 4.6 / laenge); ir[:int(SR * .012)] = 0
    y = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(ir, n), n); y = y / np.abs(y).max() * staerke; y[:len(x)] += x / np.abs(x).max(); return y
def knall(d, tief, hoch, wumm):
    q = t(d); x = band(len(q), 200, hoch) * np.exp(-q * tief) + wumm * np.sin(2 * np.pi * (95 * q - 60 * q ** 2)) * np.exp(-q * tief * .55) + .7 * band(len(q), 60, 700) * np.exp(-q * tief * .4); x[:18] += np.linspace(0, 1.4, 18); return np.tanh(x * 2.6)
wav("schuss_pistole", hall(knall(.5, 26, 9000, .8), 1.5, .20), .85); wav("schuss_gewehr", hall(knall(.45, 24, 11000, .9), 1.6, .17), .85); wav("schuss_schrot", hall(knall(.8, 13, 6000, 1.5), 1.9, .28), .95)
q = t(.5); wav("taser", np.sign(np.sin(2 * np.pi * 27 * q)) * band(len(q), 1800, 9000) * (np.sin(2 * np.pi * 27 * q) > .35) * np.exp(-q * 3) + .8 * band(len(q), 500, 7000) * np.exp(-q * 70), .5)
def klack(d, a, b, k): q = t(d); return band(len(q), a, b) * np.exp(-q * k)
def reihe(l, d):
    x = np.zeros(int(SR * d))
    for z, y, g in l: i = int(z * SR); y = y[:len(x) - i]; x[i:i + len(y)] += y * g
    return x
wav("leer", klack(.09, 1800, 7000, 70), .3)
wav("laden", reihe([(.05, klack(.1, 900, 5000, 55), .6), (.35, klack(.12, 300, 2400, 40), .7), (.95, klack(.14, 400, 3200, 38), 1), (1.0, klack(.08, 1500, 7000, 70), .7), (1.35, klack(.09, 1200, 6500, 60), .9), (1.43, klack(.1, 900, 5000, 50), 1)], 1.6), .5)
wav("patrone", reihe([(0, klack(.07, 900, 5200, 60), .8), (.06, klack(.09, 500, 3000, 45), 1)], .2), .4)
wav("pumpen", reihe([(0, klack(.12, 500, 4200, 35), .9), (.17, klack(.13, 350, 3600, 32), 1)], .34), .55)
q = t(.34); h = np.exp(-((q - .13) / .06) ** 2); wav("hieb", band(len(q), 250, 1500) * h + .5 * band(len(q), 1200, 3800) * np.exp(-((q - .15) / .035) ** 2), .4)
q = t(.32); wav("treffer", np.sin(2 * np.pi * (110 * q - 130 * q ** 2)) * np.exp(-q * 26) + .7 * band(len(q), 150, 1400) * np.exp(-q * 42) + .2 * band(len(q), 1500, 4500) * np.exp(-q * 90), .7)
q = t(.4); wav("treffer_hart", sum(np.sin(2 * np.pi * f * q) * np.exp(-q * k) * a for f, k, a in ((710, 26, .5), (1330, 34, .4), (2470, 44, .3), (3910, 60, .2))) + .9 * band(len(q), 300, 5000) * np.exp(-q * 70), .5)
q = t(.5); wav("einschlag", band(len(q), 400, 6000) * np.exp(-q * 45) + .35 * band(len(q), 900, 8000) * np.exp(-q * 11) * (Z.random(len(q)) > .97), .45)
q = t(1.9); r = .5 + .5 * np.sin(2 * np.pi * 9.5 * q) ** 8; wav("tor", band(len(q), 90, 900) * r * np.minimum(1, q * 5) * np.minimum(1, (1.9 - q) * 6) + .35 * band(len(q), 1200, 5200) * r + .9 * reihe([(1.72, klack(.17, 60, 700, 22), 1)], 1.9), .6)
q = t(.9); wav("umfallen", reihe([(.0, klack(.3, 60, 420, 18), .8), (.22, klack(.35, 50, 380, 15), 1), (.24, klack(.4, 500, 2600, 16), .25)], .9), .6)
def stimme(d, f0, f1, form, rau):
    q = t(d); f = np.linspace(f0, f1, len(q)) * (1 + .02 * np.sin(2 * np.pi * 6 * q)); p = np.cumsum(f) / SR; x = ((p % 1) * 2 - 1) + rau * band(len(q), 200, 4000); X = np.fft.rfft(x); fr = np.fft.rfftfreq(len(x), 1 / SR); H = sum(a / (1 + ((fr - c) / b) ** 2) for c, b, a in form); return np.fft.irfft(X * H, len(x)) * np.minimum(1, q * 40) * np.exp(-q * 2.2 / d)
A = ((620, 90, 1), (1150, 120, .6), (2500, 200, .25)); O = ((430, 80, 1), (820, 100, .7), (2400, 200, .15))
wav("schmerz1", stimme(.34, 165, 105, A, .5), .5); wav("schmerz2", stimme(.28, 140, 96, O, .5), .5); wav("schmerz3", stimme(.42, 150, 84, A, .8), .5); wav("tod", stimme(.95, 150, 58, O, .9), .5)
wav("ruf1", reihe([(0, stimme(.22, 170, 185, A, .4), 1), (.24, stimme(.34, 200, 130, O, .4), 1)], .62), .55); wav("ruf2", stimme(.38, 150, 205, A, .4), .5); wav("ruf3", reihe([(0, stimme(.18, 130, 120, O, .3), .8), (.26, stimme(.30, 125, 145, O, .3), .8)], .6), .4)
q = t(2.2); wav("funk", band(len(q), 500, 3200) * (.35 + .35 * np.abs(band(len(q), 1, 7))) + .2 * np.sin(2 * np.pi * 1040 * q) * (np.abs(q - .14) < .07), .35)
q = t(.8); wav("herz", reihe([(0, np.sin(2 * np.pi * 48 * t(.16)) * np.exp(-t(.16) * 22), 1), (.2, np.sin(2 * np.pi * 42 * t(.18)) * np.exp(-t(.18) * 20), .7)], .8), .6)
q = t(4.0); g = 74; mo = sum(np.sin(2 * np.pi * g * k * q + k) / k ** .8 for k in range(1, 14)) * (1 + .25 * np.sin(2 * np.pi * 18.5 * q)) + 1.6 * band(len(q), 80, 1400); mo[:4000] = mo[:4000] * np.linspace(0, 1, 4000) + mo[-4000:] * np.linspace(1, 0, 4000); wav("motor", mo[:-4000], .5)
q = t(1.2); wav("ventil", band(len(q), 900, 6000) * np.minimum(1, q * 6) * np.minimum(1, (1.2 - q) * 4), .3)
# ---------- Armbrust, Jagdgewehr, Glas, Dosen, Feuer, Stimmung ----------
wav("schuss_jagd", hall(knall(.7, 16, 10000, 1.4), 2.4, .30), .95)
q = t(.45); wav("armbrust", np.sin(2 * np.pi * (190 * q - 90 * q ** 2)) * np.exp(-q * 20) + .8 * band(len(q), 500, 4200) * np.exp(-q * 60) + .3 * band(len(q), 1500, 6000) * np.exp(-((q - .07) / .05) ** 2), .55)
def klirr(d, fs, k): q = t(d); return sum(np.sin(2 * np.pi * f * q + f) * np.exp(-q * k * (1 + i * .3)) / (1 + i * .3) for i, f in enumerate(fs))
wav("glas", reihe([(0, klack(.25, 1500, 11000, 26), 1.0)] + [(float(z), klirr(.3, Z.uniform(2300, 8200, 4), 22), float(.30 * np.exp(-z * 3))) for z in Z.uniform(.01, .6, 22)], 1.0), .7)
wav("dosen", reihe([(float(z), klirr(.35, Z.uniform(650, 1200) * np.array([1, 2.32, 3.9, 5.1]), 18) + .8 * klack(.35, 500, 5000, 50), float(Z.uniform(.4, 1))) for z in np.sort(Z.uniform(0, 1.3, 13))], 1.8), .85)
q = t(1.4); wav("auflodern", band(len(q), 60, 900) * np.minimum(1, q * 14) * np.exp(-q * 2.6) + .3 * band(len(q), 900, 5000) * np.exp(-q * 5), .8)
q = t(2.6); f = 95 + 22 * np.sin(2 * np.pi * .7 * q) + 14 * np.sin(2 * np.pi * 1.9 * q); s = np.tanh(3 * np.sin(np.cumsum(f) * 2 * np.pi / SR)) * (.4 + .6 * np.abs(band(len(q), 2, 16))); wav("knarren", hall(s * np.sin(np.pi * q / 2.6) ** 2 + .15 * band(len(q), 300, 2000) * np.sin(np.pi * q / 2.6) ** 4, 1.6, .5, 1400), .5)
wav("fern", hall(reihe([(0, klack(.5, 40, 300, 12), 1), (.31, klack(.4, 50, 260, 15), .4)], .9), 2.8, .8, 600), .6)
q = t(5.0); g = np.sin(np.pi * q / 5) ** 2; f = 320 + 120 * np.sin(np.pi * q / 5) + 25 * np.sin(2 * np.pi * .9 * q); wav("heulen", band(len(q), 250, 700) * g + .45 * np.sin(np.cumsum(f) * 2 * np.pi / SR) * g * (.6 + .4 * band(len(q), 1, 5)), .35)
# ruhige Musik fuer das Hauptmenue und das Auge des Sturms: vier lange Akkorde, laeuft im Kreis
N = SR * 24; m = np.zeros(N); q = np.arange(SR * 10) / SR; h = np.sin(np.pi * q / 10) ** 1.5
for i, akk in enumerate(((55, 110, 164.8, 220, 261.6), (43.65, 87.3, 130.8, 220, 261.6), (65.4, 98, 130.8, 196, 329.6), (49, 98, 146.8, 196, 246.9))):
    y = sum((np.sin(2 * np.pi * f * q + k) + .5 * np.sin(2 * np.pi * f * 1.003 * q) + .22 * np.sin(2 * np.pi * 2 * f * q)) / (1 + .35 * k) for k, f in enumerate(akk)) * h; np.add.at(m, (np.arange(len(y)) + i * 6 * SR) % N, y)
    for j, f in enumerate((akk[4] * 2, akk[3] * 2)): a = np.arange(SR * 4) / SR; p = (np.sin(2 * np.pi * f * a) + .3 * np.sin(4 * np.pi * f * a)) * np.exp(-a * 1.6) * np.minimum(1, a * 60) * .55; np.add.at(m, (np.arange(len(p)) + int((i * 6 + 1.5 + j * 2.25) * SR)) % N, p)
x = m / np.abs(m).max() * .5
with wave.open(f"{S}/musik.wav", "wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x * 32767).astype("<i2").tobytes())
wav("schuss_leise", hall(.8 * band(int(SR * .22), 500, 4200) * np.exp(-t(.22) * 46) + .5 * band(int(SR * .22), 90, 420) * np.exp(-t(.22) * 30), .5, .06), .5)
# Altes Mobiltelefon: zwei kurze Laeufe, dann Pause
def piep(f, d): q = t(d); return (np.sign(np.sin(2 * np.pi * f * q)) * .35 + np.sin(2 * np.pi * f * q)) * np.minimum(1, np.minimum(q * 200, (d - q) * 200))
lauf = [(i * .12, piep(f, .11), .8) for i, f in enumerate((1319, 1175, 740, 831, 1109, 988, 587, 659, 988, 880, 554, 659, 880))]
wav("telefon", reihe(lauf + [(a + 1.9, b, g) for a, b, g in lauf], 5.4), .5)
# Hund: bellen, knurren, winseln, hecheln, schnueffeln
def gebell(d, f, laut=1.): q = t(d); fv = f * (1 + .9 * np.exp(-((q - .035) / .03) ** 2) - .35 * q / d); p = np.cumsum(fv) / SR; x = ((p % 1) * 2 - 1) * .8 + .6 * band(len(q), 400, 3500); X = np.fft.rfft(x); fr = np.fft.rfftfreq(len(x), 1 / SR); x = np.fft.irfft(X * sum(a / (1 + ((fr - c) / b) ** 2) for c, b, a in ((700, 160, 1), (1250, 220, .8), (2700, 400, .3))), len(x)); return x / np.abs(x).max() * np.minimum(1, q * 90) * np.exp(-q * 13) * laut
wav("bellen1", hall(reihe([(0, gebell(.24, 330), 1)], .3), .7, .12), .85); wav("bellen2", hall(reihe([(0, gebell(.2, 350), .9), (.27, gebell(.24, 315), 1)], .6), .7, .12), .85)
q = t(1.8); f = 62 + 9 * np.sin(2 * np.pi * .8 * q); p = np.cumsum(f) / SR; x = (((p % 1) * 2 - 1) + .5 * band(len(q), 120, 900)) * (.55 + .45 * np.sin(2 * np.pi * 23 * q)); X = np.fft.rfft(x); fr = np.fft.rfftfreq(len(x), 1 / SR); wav("knurren", np.fft.irfft(X * (1 / (1 + ((fr - 380) / 190) ** 2) + .4 / (1 + ((fr - 900) / 200) ** 2)), len(x)) * np.minimum(1, q * 4) * np.minimum(1, (1.8 - q) * 3), .55)
q = t(.9); f = 780 + 260 * np.sin(np.pi * q / .9) + 25 * np.sin(2 * np.pi * 11 * q); wav("winseln", (np.sin(2 * np.pi * np.cumsum(f) / SR) + .3 * np.sin(4 * np.pi * np.cumsum(f) / SR) + .05 * band(len(q), 600, 3000)) * np.sin(np.pi * q / .9) ** 1.4, .35)
wav("hecheln", reihe([(i * .29, band(int(SR * .2), 700 if i % 2 else 1100, 2800) * np.sin(np.pi * t(.2) / .2) ** 2, .8 if i % 2 else 1) for i in range(8)], 2.5), .22)
wav("schnueffeln", reihe([(z, band(int(SR * .1), 1200, 5200) * np.sin(np.pi * t(.1) / .1) ** 2, g) for z, g in ((0, .8), (.15, 1), (.3, .7), (.62, 1), (.76, .8), (.9, .9))], 1.1), .3)
q = t(.7); wav("streicheln", band(len(q), 900, 4200) * (.3 + .7 * np.sin(2 * np.pi * 2.9 * q) ** 2) * np.sin(np.pi * q / .7), .2)
# ---------- Radio: zwei Stuecke, die im Kreis laufen (22 kHz, klingt wie aus einem kleinen Lautsprecher) ----------
def funkton(n, x):
    N_ = len(x); f = np.fft.rfftfreq(N_, 1 / SR); x = np.fft.irfft(np.fft.rfft(x) * np.clip((f - 140) / 160, 0, 1) * np.clip((4600 - f) / 1500, 0, 1), N_); x = np.tanh(x / np.abs(x).max() * 1.7) + .012 * band(N_, 400, 5000); x = x[::2] / np.abs(x).max() * .5
    with wave.open(f"{S}/{n}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR // 2); w.writeframes((x * 32767).astype("<i2").tobytes())
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
def lege(m, z, y, g=1.): i = (np.arange(len(y)) + int(z * SR)) % len(m); np.add.at(m, i, y * g)
def zupf(f, d, k=5.): q = t(d); return sum(np.sin(2 * np.pi * f * h * q) * np.exp(-q * k * (1 + .6 * h)) / h for h in range(1, 7)) * np.minimum(1, q * 400)
def blaeser(f, d): q = t(d); fv = f * (1 + .006 * np.sin(2 * np.pi * 5.3 * q) * np.minimum(1, q * 3)); p = 2 * np.pi * np.cumsum(fv) / SR; return sum(np.sin(p * h) / h ** 1.25 for h in range(1, 9)) * np.minimum(1, q * 22) * np.minimum(1, (d - q) * 14)
# Swing in F: Bass geht, Gitarre schlaegt, Klarinette erzaehlt
bt = .40; ak = [(53, 57, 60, 62), (50, 53, 57, 60), (55, 58, 62, 65), (48, 52, 55, 58)] * 3 + [(58, 62, 65, 67), (59, 62, 65, 68), (53, 57, 60, 62), (48, 52, 55, 58)]
m = np.zeros(int(SR * bt * 4 * len(ak))); R_ = np.random.default_rng(12); leiter = [65, 67, 68, 69, 72, 74, 77, 79, 81]; pos = 4
for i, a in enumerate(ak):
    for b in range(4):
        z = (i * 4 + b) * bt; lege(m, z, zupf(hz(a[[0, 2, 1, 3][b]] - 12), .5, 4), .9); lege(m, z, sum(zupf(hz(n + 12), .16, 16) for n in a), .16 if b % 2 else .09); lege(m, z, klack(.09, 3000, 9000, 40), .05 if b % 2 == 0 else .10); lege(m, z + bt * .66, klack(.05, 3500, 9000, 60), .05 if b % 2 else 0)
    if i % 4 != 3:
        z = i * 4 * bt
        for d_ in ([1, .66, 1.34, 1], [1.5, .5, 2], [.66, .34, .66, .34, 2], [3, 1])[R_.integers(4)]:
            pos = int(np.clip(pos + R_.integers(-2, 3), 0, 8)); n = min(leiter, key=lambda q: abs(q - leiter[pos]) + (0 if (q % 12) in [x % 12 for x in a] else 1.5)); lege(m, z, blaeser(hz(n), d_ * bt * .92), .20); z += d_ * bt
funkton("radio1", m)
# Leises Klavier: fallende Akkorde, viel Platz
m = np.zeros(SR * 40); ak = [(45, 60, 64, 71), (41, 57, 64, 69), (48, 55, 64, 67), (43, 59, 62, 69), (45, 60, 64, 72), (38, 57, 65, 69), (41, 60, 65, 72), (40, 56, 62, 71)]
for i, a in enumerate(ak):
    for k_, n in enumerate(a): lege(m, i * 5 + k_ * .42, zupf(hz(n), 4.6, 1.0), .5 if k_ else .8)
    for z_, n in ((2.6, a[3] + 12), (3.3, a[2] + 12), (4.1, a[1] + 12)):
        if R_.random() > .25: lege(m, i * 5 + z_, zupf(hz(n), 3.5, 1.4), .30)
funkton("radio2", m)
# ---------- Schritte im Schnee (viele kleine Brueche) und auf Blech ----------
for i in range(4):
    d = .36; n = int(SR * d); q = t(d); x = np.zeros(n)
    for z in np.sort(np.concatenate([Z.uniform(.0, .10, 38), Z.uniform(.12, .27, 60)])):
        k = klack(.03, 700, Z.uniform(2200, 5200), Z.uniform(160, 420)); a = int(z * SR); k = k[:n - a]; x[a:a + len(k)] += k * Z.uniform(.2, 1) * (1 if z > .11 else .6)
    x += band(n, 90, 420) * np.exp(-((q - .05) / .035) ** 2) * 2.2 + band(n, 300, 1500) * np.exp(-((q - .19) / .06) ** 2) * .9; wav(f"schnee{i + 1}", x, .5)
    q = t(.42); f = 150 + 22 * i; wav(f"blech{i + 1}", sum(np.sin(2 * np.pi * f * v * q + v) * np.exp(-q * (9 + 6 * v)) / v for v in (1, 2.31, 3.9, 6.2)) + .9 * band(len(q), 200, 2600) * np.exp(-q * 60), .45)
