"""Schilder, Plakate und Lageplan fuer den grossen Flughafen (Schrift Inter)."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); T = R + "/texturen"; Z = np.random.default_rng(3)
F = lambda s, w="Bold": ImageFont.truetype(f"{R}/schriften/Inter-{w}.otf", s)
SW = (24, 24, 26); GE = (232, 178, 22); WE = (235, 235, 230)
def dreck(im, st=.25):
    n = np.asarray(Image.fromarray((Z.random((12, 12)) * 255).astype(np.uint8)).resize(im.size, 3)).astype(np.float32) / 255; m = np.asarray(Image.fromarray((Z.random((90, 90)) * 255).astype(np.uint8)).resize(im.size, 3)).astype(np.float32) / 255
    a = np.asarray(im.convert("RGB")).astype(np.float32); k = np.clip((n * .65 + m * .35 - .42) * 3.2, 0, 1); return Image.fromarray((a * (1 - st * k[..., None])).astype(np.uint8))
def schild(n, oben, unten, zeichen=None, grund=GE, schrift=SW, gr=(2048, 384)):
    im = Image.new("RGB", gr, grund); d = ImageDraw.Draw(im); x = 90
    if zeichen: d.rounded_rectangle((60, 60, 324, 324), 24, fill=schrift); d.text((192, 192), zeichen, font=F(190 if len(zeichen) < 2 else 120), fill=grund, anchor="mm"); x = 390
    d.text((x, 130), oben, font=F(150), fill=schrift, anchor="lm"); d.text((x + 4, 268), unten, font=F(96, "Regular"), fill=schrift, anchor="lm"); dreck(im).save(f"{T}/schild_{n}.png")
schild("sicherheit", "Sicherheitskontrolle", "Security", "S"); schild("halle", "Abflughalle", "Departures", "A"); schild("fracht", "Fracht", "Cargo", "F"); schild("gates", "Gates A1–A4", "Gates", "G"); schild("laeden", "Läden und Essen", "Shops & food", "L"); schild("dienst", "Nur Personal", "Staff only", "!", (150, 32, 28), WE)
schild("tausch", "TAUSCH", "Essen gegen Ruhe", None, (196, 186, 160), (60, 24, 18)); schild("hangar", "Hangar 2", "Allgemeine Luftfahrt", "H", (30, 40, 52), WE); schild("funk", "Funkraum", "Radio room", None, (30, 40, 52), WE)
def laden(n, t, grund, farbe, unter=""):
    im = Image.new("RGB", (2048, 384), grund); d = ImageDraw.Draw(im); d.text((1024, 175 if unter else 192), t, font=F(230), fill=farbe, anchor="mm")
    if unter: d.text((1024, 325), unter, font=F(64, "Medium"), fill=farbe, anchor="mm")
    dreck(im, .18).save(f"{T}/laden_{n}.png")
laden("duty", "POLAR DUTY FREE", (16, 26, 48), (222, 196, 130), "Spirituosen · Süßwaren · Reisebedarf"); laden("burger", "BURGER NORD", (152, 28, 22), (246, 226, 186), "seit 1987, heute geschlossen"); laden("buch", "Seitenwind", (28, 62, 54), (232, 226, 208), "Bücher und Zeitschriften")
def plakat(n, titel, zeilen, grund, farbe, tf):
    im = Image.new("RGB", (768, 1086), grund); d = ImageDraw.Draw(im); d.text((60, 120), titel, font=F(82), fill=tf, anchor="lm")
    for i, z in enumerate(zeilen): d.text((60, 260 + i * 66), z, font=F(46, "Medium"), fill=farbe, anchor="lm")
    dreck(im, .35).save(f"{T}/plakat_{n}.png")
plakat("waffen", "ACHTUNG", ["Flüssigkeiten, Messer,", "Schusswaffen und", "Skistöcke bitte am", "Schalter abgeben.", "", "Abgegebene Waffen", "lagern in der Fracht,", "Container 7."], (30, 40, 52), WE, GE)
plakat("evak", "RÄUMUNG", ["Tag 1: Busse ab Halle A", "Tag 2: Busse ab Halle A", "Tag 3: keine Busse", "", "Wer das liest:", "Funkraum, Kanal 7."], (222, 220, 212), SW, (150, 32, 28))
plakat("reise", "HÖVIK", ["420 Kilometer südlich.", "Sechs Grad plus.", "", "Direktflug ab 79 Euro."], (24, 78, 104), WE, (250, 214, 130))
schild("winter", "Winterdienst", "Zutritt nur für Personal", "W", (30, 40, 52), WE)
schild("keller", "Gepäckkeller", "Zutritt verboten", "K", (30, 40, 52), WE); schild("turm", "Tower", "Flugsicherung", "T", (30, 40, 52), WE); schild("lounge", "Polar Lounge", "Business Class", "P", (28, 34, 40), (222, 196, 130))
schild("warnung", "SPERRGEBIET", "Kein Zutritt. Security schießt.", "!", (150, 32, 28), WE); schild("dienstgang", "Dienstgang", "Funkraum · Sicherer Weg", ">", (24, 92, 58), WE)
