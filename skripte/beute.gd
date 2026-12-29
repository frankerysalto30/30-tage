extends Node
## Alle Gegenstaende im Spiel und was in welchem Koffer liegen kann.
## Neuen Gegenstand anlegen: unten eine Zeile ergaenzen und in KOFFER_INHALT eintragen.

const ARTEN := {
	&"wasser": {"name": "Wasserflasche", "kg": 0.5, "modell": "flasche", "info": "Am Feuer wärmt es auch.", "nutzen": "Trinken", "wirkung": {"satt": 8, "heiss": 12}},
	&"whisky": {"name": "Whisky", "kg": 0.9, "modell": "schnaps", "info": "Duty-free. Wärmt, brennt, desinfiziert.", "nutzen": "Trinken", "wirkung": {"satt": 4, "waerme": 18}},
	&"suppe": {"name": "Dosensuppe", "kg": 0.4, "modell": "dose", "info": "Macht satt. Am Feuer gegessen wärmt sie.", "nutzen": "Essen", "wirkung": {"satt": 38, "heiss": 20}},
	&"riegel": {"name": "Müsliriegel", "kg": 0.1, "modell": "riegel", "info": "Klein, leicht, füllt kaum den Magen.", "nutzen": "Essen", "wirkung": {"satt": 16}},
	&"kekse": {"name": "Kekse", "kg": 0.3, "modell": "schachtel", "info": "Als Mitbringsel gedacht.", "nutzen": "Essen", "wirkung": {"satt": 26}},
	&"verband": {"name": "Verbandszeug", "kg": 0.4, "modell": "verband", "info": "Heilt deutlich.", "nutzen": "Verbinden", "wirkung": {"gesundheit": 45}},
	&"antibiotika": {"name": "Antibiotika", "kg": 0.1, "modell": "schachtel", "info": "Gegen infizierte Wunden.", "nutzen": "Einnehmen", "wirkung": {"gesundheit": 5}},
	&"tabletten": {"name": "Schmerztabletten", "kg": 0.1, "modell": "schachtel", "info": "Lindern ein wenig.", "nutzen": "Nehmen", "wirkung": {"gesundheit": 18}},
	&"jacke": {"name": "Winterjacke", "kg": 1.6, "modell": "kleidung", "farbe": Color(0.10, 0.16, 0.22), "info": "Angezogen wiegt sie nichts im Rucksack.", "nutzen": "Anziehen"},
	&"pullover": {"name": "Wollpullover", "kg": 0.7, "modell": "kleidung", "farbe": Color(0.34, 0.20, 0.13), "info": "Kratzt, hält warm. Passt unter die Jacke.", "nutzen": "Anziehen"},
	&"windjacke": {"name": "Windjacke", "kg": 0.6, "modell": "kleidung", "farbe": Color(0.42, 0.09, 0.05), "info": "Dünn, aber besser als nichts.", "nutzen": "Anziehen"},
	&"parka": {"name": "Polarparka", "kg": 2.4, "modell": "kleidung", "farbe": Color(0.52, 0.22, 0.03), "info": "Vom Vorfeldpersonal. Gemacht für genau dieses Wetter.", "nutzen": "Anziehen"},
	&"kapuzenpulli": {"name": "Kapuzenpulli", "kg": 0.5, "modell": "kleidung", "farbe": Color(0.13, 0.19, 0.14), "info": "„Nordfeld 2019“. Passt unter die Jacke.", "nutzen": "Anziehen"},
	&"decke": {"name": "Reisedecke", "kg": 0.9, "modell": "kleidung", "farbe": Color(0.35, 0.33, 0.30), "info": "Lässt sich zu 2 Stoff zerreißen.", "nutzen": "Zerreißen"},
	&"lampe": {"name": "Taschenlampe", "kg": 0.3, "modell": "lampe", "info": "Mit F ein- und ausschalten."},
	&"batterien": {"name": "Batterien", "kg": 0.1, "modell": "batterien", "info": "Für die Taschenlampe.", "nutzen": "Einlegen", "wirkung": {"lampe": 1}},
	&"feuerzeug": {"name": "Feuerzeug", "kg": 0.05, "modell": "feuerzeug", "info": "Halb voll. Damit zündest du das Feuer an."},
	&"klebeband": {"name": "Panzertape", "kg": 0.3, "modell": "klebeband_neu", "info": "Zum Abdichten der kaputten Scheibe."},
	&"multitool": {"name": "Multitool", "kg": 0.25, "modell": "multitool", "info": "Damit lassen sich Sitzbänke zerlegen."},
	&"powerbank": {"name": "Powerbank", "kg": 0.35, "modell": "powerbank", "info": "Restladung für die Taschenlampe. Auch zum Tauschen.", "nutzen": "Lampe laden", "wirkung": {"ladung": 55}},
	&"buch": {"name": "Taschenbuch", "kg": 0.4, "modell": "buch", "info": "Lesestoff oder Brennstoff. Brennt kurz."},
	&"golfschlaeger": {"name": "Golfschläger", "kg": 0.6, "modell": "golfschlaeger", "info": "Eisen 7. Liegt gut in der Hand.", "nutzen": "Ziehen"},
	&"messer": {"name": "Jagdmesser", "kg": 0.3, "modell": "=waffe_messer", "info": "Schnell und leise. Von hinten tödlich.", "nutzen": "Ziehen"},
	&"skistock": {"name": "Skistock-Speer", "kg": 0.6, "modell": "=waffe_skistock", "info": "Angespitzt und getapt. Große Reichweite.", "nutzen": "Ziehen"},
	&"brechstange": {"name": "Brechstange", "kg": 1.6, "modell": "=waffe_brechstange", "info": "Waffe und Dosenöffner für verschlossene Kisten.", "nutzen": "Ziehen"},
	&"feueraxt": {"name": "Feueraxt", "kg": 2.4, "modell": "=waffe_feueraxt", "info": "Langsam, aber ein Treffer reicht meistens.", "nutzen": "Ziehen"},
	&"taser": {"name": "Taser", "kg": 0.4, "modell": "=waffe_taser", "info": "Legt einen Gegner für Sekunden lahm. Fast lautlos.", "nutzen": "Ziehen"},
	&"pistole": {"name": "Dienstpistole", "kg": 1.0, "modell": "=waffe_pistole", "info": "9 mm, 12 Schuss. Jeder im Umkreis hört das.", "nutzen": "Ziehen"},
	&"schrotflinte": {"name": "Schrotflinte", "kg": 3.2, "modell": "=waffe_schrotflinte", "info": "Fünf Schuss. Auf kurze Entfernung verheerend.", "nutzen": "Ziehen"},
	&"sturmgewehr": {"name": "Sturmgewehr", "kg": 3.6, "modell": "=waffe_sturmgewehr", "info": "Aus dem Waffencontainer. 30 Schuss, 9 mm.", "nutzen": "Ziehen"},
	&"hockeyschlaeger": {"name": "Hockeyschläger", "kg": 0.8, "modell": "=waffe_hockeyschlaeger", "info": "Aus dem Sperrgepäck. Weiter Schwung.", "nutzen": "Ziehen"},
	&"bratpfanne": {"name": "Bratpfanne", "kg": 1.3, "modell": "=waffe_bratpfanne", "info": "Gusseisen. Wer sie abbekommt, sieht Sterne.", "nutzen": "Ziehen"},
	&"armbrust": {"name": "Armbrust", "kg": 2.6, "modell": "=waffe_armbrust", "info": "Ein Bolzen, fast lautlos. Danach dauert es.", "nutzen": "Ziehen"},
	&"mp": {"name": "Maschinenpistole", "kg": 2.3, "modell": "=waffe_mp", "info": "Klein, schnell, durstig. 25 Schuss, 9 mm.", "nutzen": "Ziehen"},
	&"jagdgewehr": {"name": "Jagdgewehr", "kg": 3.4, "modell": "=waffe_jagdgewehr", "info": "Mit Zielfernrohr. Ein Treffer genügt.", "nutzen": "Ziehen"},
	&"molotow": {"name": "Brandflasche", "kg": 0.9, "modell": "=waffe_molotow", "info": "Linksklick wirft. Brennt neun Sekunden.", "nutzen": "Ziehen"},
	&"leerflasche": {"name": "Leere Flasche", "kg": 0.4, "modell": "=waffe_leerflasche", "info": "Werfen lenkt ab: Alle sehen dort nach.", "nutzen": "Ziehen"},
	&"bolzen": {"name": "Armbrustbolzen", "kg": 0.0, "modell": "bolzen", "patronen": 4, "info": "Für die Armbrust."},
	&"patronen_jagd": {"name": "Jagdpatronen", "kg": 0.0, "modell": "schrot", "patronen": 5, "info": "Für das Jagdgewehr."},
	&"munition": {"name": "9-mm-Munition", "kg": 0.0, "modell": "munition", "patronen": 12, "info": "Für Pistole, Maschinenpistole und Sturmgewehr."},
	&"schrot": {"name": "Schrotpatronen", "kg": 0.0, "modell": "schrot", "patronen": 6, "info": "Für die Schrotflinte."},
	&"kartusche": {"name": "Taser-Kartuschen", "kg": 0.0, "modell": "kartusche", "patronen": 2, "info": "Für den Taser."},
	&"weste": {"name": "Schutzweste", "kg": 2.5, "modell": "kleidung", "farbe": Color(0.03, 0.032, 0.036), "info": "Schluckt ein Drittel des Schadens.", "nutzen": "Anziehen"},
	&"machete": {"name": "Machete", "kg": 0.7, "modell": "=waffe_machete", "info": "Aus der Asservatenkammer. Schnell und scharf.", "nutzen": "Ziehen"},
	&"beil": {"name": "Beil", "kg": 1.0, "modell": "=waffe_beil", "info": "Kurz und kräftig. Spaltet auch Holz.", "nutzen": "Ziehen"},
	&"baseballschlaeger": {"name": "Baseballschläger", "kg": 0.9, "modell": "=waffe_baseballschlaeger", "info": "Esche. Bringt fast jeden aus dem Tritt.", "nutzen": "Ziehen"},
	&"rohrzange": {"name": "Rohrzange", "kg": 1.4, "modell": "=waffe_rohrzange", "info": "Schwer in der Hand, schnell im Schlag.", "nutzen": "Ziehen"},
	&"vorschlaghammer": {"name": "Vorschlaghammer", "kg": 4.2, "modell": "=waffe_vorschlaghammer", "info": "Quälend langsam. Wer ihn abbekommt, bleibt liegen.", "nutzen": "Ziehen"},
	&"katana": {"name": "Zierschwert", "kg": 1.1, "modell": "=waffe_katana", "info": "Beschlagnahmt am Zoll. Gar nicht so sehr Zierde.", "nutzen": "Ziehen"},
	&"schalldaempfer": {"name": "Schalldämpfer", "kg": 0.3, "modell": "schalldaempfer", "info": "Für Pistole, MP, Sturm- und Jagdgewehr.", "nutzen": "Anbauen"},
	&"grossmagazin": {"name": "Großes Magazin", "kg": 0.3, "modell": "grossmagazin", "info": "Für Pistole, MP und Sturmgewehr.", "nutzen": "Anbauen"},
	&"leuchtpunkt": {"name": "Leuchtpunktvisier", "kg": 0.2, "modell": "leuchtpunkt", "info": "Für alle Schusswaffen ohne Zielfernrohr.", "nutzen": "Anbauen"},
	&"handschuhe": {"name": "Arbeitshandschuhe", "kg": 0.2, "modell": "handschuhe", "info": "Warme Finger. Aufbrechen und Zerlegen geht schneller.", "nutzen": "Anziehen"},
	&"stiefel": {"name": "Gefütterte Stiefel", "kg": 1.4, "modell": "stiefel", "info": "Warm und fest. Schwere Rucksäcke bremsen dich weniger.", "nutzen": "Anziehen"},
	&"muetze": {"name": "Wollmütze", "kg": 0.1, "modell": "kleidung", "farbe": Color(0.24, 0.05, 0.04), "info": "Von jemandes Oma gestrickt.", "nutzen": "Anziehen"},
	&"fellmuetze": {"name": "Fellmütze", "kg": 0.2, "modell": "kleidung", "farbe": Color(0.20, 0.12, 0.06), "info": "Mit Ohrenklappen. Sieht albern aus, ist es nicht.", "nutzen": "Anziehen"},
	&"faeustlinge": {"name": "Daunenfäustlinge", "kg": 0.2, "modell": "handschuhe", "farbe": Color(0.05, 0.10, 0.20), "info": "Sehr warm, aber zum Arbeiten zu dick.", "nutzen": "Anziehen"},
	&"schneestiefel": {"name": "Schneestiefel", "kg": 1.8, "modell": "stiefel", "farbe": Color(0.10, 0.10, 0.11), "info": "Bis zum Knie gefüttert. Schwere Rucksäcke bremsen dich weniger.", "nutzen": "Anziehen"},
	&"tee": {"name": "Thermoskanne Tee", "kg": 0.8, "modell": "thermoskanne", "info": "Noch heiß. Wärmt überall, auch ohne Feuer.", "nutzen": "Trinken", "wirkung": {"satt": 5, "waerme": 32}},
	&"fernglas": {"name": "Fernglas", "kg": 0.6, "modell": "fernglas", "info": "V halten. Zeigt auch, was jemand bei sich trägt."},
	&"gas": {"name": "Gaskartusche", "kg": 1.5, "modell": "gas", "info": "Brennt 18 Stunden in der Feuertonne."},
	&"bolzenschneider": {"name": "Bolzenschneider", "kg": 2.2, "modell": "bolzenschneider", "info": "Öffnet verschlossene Kisten schnell und fast lautlos."},
	&"kinderbuch": {"name": "Kinderbuch mit Widmung", "kg": 0.3, "modell": "buch", "info": "„Für Lina, damit das Warten kürzer wird.“"},
	&"telefon": {"name": "Altes Mobiltelefon", "kg": 0.2, "modell": "powerbank", "info": "Fünf Anrufe in Abwesenheit: „Zuhause“."},
	&"a_postkarte": {"name": "Stapel Postkarten", "kg": 0.1, "modell": "buch", "info": "Jemandes Andenken."},
	&"a_rezepte": {"name": "Rezeptheft", "kg": 0.2, "modell": "buch", "info": "Jemandes Andenken."},
	&"a_schluessel": {"name": "Zehnerschlüssel, blauer Griff", "kg": 0.3, "modell": "multitool", "info": "Jemandes Andenken."},
	&"a_abzeichen": {"name": "Abzeichen vom Rettungsdienst", "kg": 0.05, "modell": "karte", "info": "Jemandes Andenken."},
	&"a_schluesselbund": {"name": "Schlüsselbund mit Bär", "kg": 0.2, "modell": "multitool", "info": "Jemandes Andenken."},
	&"a_foto": {"name": "Gipfelfoto", "kg": 0.05, "modell": "karte", "info": "Jemandes Andenken."},
	&"a_uhr": {"name": "Taschenuhr mit Gravur", "kg": 0.1, "modell": "feuerzeug", "info": "Jemandes Andenken."},
	&"a_flugbuch": {"name": "Flugbuch", "kg": 0.3, "modell": "buch", "info": "Jemandes Andenken."},
	&"schokolade": {"name": "Schokolade", "kg": 0.1, "modell": "schokolade", "info": "Zartbitter, zollfrei.", "nutzen": "Essen", "wirkung": {"satt": 14, "waerme": 4}},
	&"rucksack": {"name": "Trekkingrucksack", "kg": 1.2, "modell": "rucksack", "info": "Aufgesetzt trägst du 6 kg mehr.", "nutzen": "Aufsetzen"},
	&"karte": {"name": "Zugangskarte", "kg": 0.02, "modell": "karte", "info": "Security, Stufe 3. Öffnet Container 7 in der Fracht."},
	&"kanister": {"name": "Kerosinkanister", "kg": 5.0, "modell": "kanister", "info": "Für das Flugzeug in Hangar 2. Schwer."},
	&"batterie": {"name": "Flugzeugbatterie", "kg": 4.0, "modell": "batterie", "info": "24 Volt. Gehört in das Flugzeug in Hangar 2."},
	&"zuendkerzen": {"name": "Zündkerzen", "kg": 0.3, "modell": "zuendkerzen", "info": "Ein Satz für zwei Motoren. Für das Flugzeug."},
	&"hydraulik": {"name": "Hydrauliköl", "kg": 1.0, "modell": "hydraulik", "info": "Rot und zäh. Für das Flugzeug."},
	&"enteiser": {"name": "Enteiser", "kg": 2.5, "modell": "enteiser", "info": "Ohne den hebt bei dieser Kälte nichts ab."},
	&"holz": {"name": "Holz", "kg": 0.8, "modell": "holz", "info": "Zum Bauen oder Heizen."},
	&"metall": {"name": "Metall", "kg": 0.8, "modell": "metall", "info": "Bleche und Rohre."},
	&"stoff": {"name": "Stoff", "kg": 0.25, "modell": "stoff", "farbe": Color(0.24, 0.25, 0.24), "info": "Zum Bauen, brennt zur Not."},
}

## Tabelle -> Gegenstand -> Gewichtung (hoeher = haeufiger). "_zahl" = von bis wie viele Stuecke, "_fest" = immer dabei
const TABELLEN := {
	"p2": {"_zahl": [1, 2], "_fest": [&"multitool"], &"metall": 3, &"gas": 1},
	"technikfach": {"_zahl": [1, 2], "_fest": [&"batterien"], &"klebeband": 4, &"metall": 2},
	"tresor": {"_zahl": [1, 2], "_fest": [&"weste"], &"munition": 3, &"verband": 2},
	"wehr": {"_zahl": [1, 2], "_fest": [&"feueraxt"], &"verband": 3, &"handschuhe": 2},
	"apotheke": {"_zahl": [2, 3], "_fest": [&"antibiotika"], &"tabletten": 3, &"verband": 3},
	"polizei": {"_zahl": [1, 2], "_fest": [&"pistole"], &"munition": 3, &"weste": 1},
	"vip": {"_zahl": [1, 2], "_fest": [&"schokolade"], &"whisky": 2, &"powerbank": 1},
	"wrack": {"_zahl": [1, 2], "_fest": [&"leuchtpunkt"], &"metall": 2, &"batterien": 1},
	"koffer_gross": {"_zahl": [1, 4], &"jacke": 4, &"windjacke": 4, &"parka": 1, &"pullover": 5, &"kapuzenpulli": 4, &"fellmuetze": 1, &"whisky": 3, &"decke": 3, &"suppe": 4, &"buch": 4, &"klebeband": 3, &"verband": 3, &"kekse": 4, &"wasser": 3, &"messer": 1, &"skistock": 1, &"hockeyschlaeger": 1, &"muetze": 3, &"handschuhe": 2, &"stiefel": 2, &"baseballschlaeger": 1, &"fernglas": 1, &"tee": 1},
	"koffer_kabine": {"_zahl": [1, 4], &"powerbank": 5, &"riegel": 6, &"tabletten": 5, &"buch": 4, &"wasser": 5, &"batterien": 4, &"pullover": 3, &"kapuzenpulli": 3, &"feuerzeug": 2, &"muetze": 3, &"handschuhe": 2, &"tee": 2, &"schokolade": 2},
	"koffer_stoff": {"_zahl": [1, 4], &"multitool": 3, &"klebeband": 4, &"batterien": 4, &"feuerzeug": 4, &"suppe": 4, &"riegel": 5, &"decke": 4, &"verband": 3, &"jacke": 2, &"windjacke": 2, &"faeustlinge": 1, &"wasser": 4, &"messer": 2, &"golfschlaeger": 1, &"skistock": 2, &"muetze": 2, &"handschuhe": 3, &"fernglas": 2, &"machete": 1, &"baseballschlaeger": 1, &"tee": 2},
	"duty": {"_zahl": [1, 3], &"whisky": 6, &"schokolade": 8, &"kekse": 5, &"batterien": 2, &"decke": 2, &"fernglas": 1, &"muetze": 1},
	"burger": {"_zahl": [2, 4], &"leerflasche": 3, &"suppe": 7, &"wasser": 5, &"kekse": 4, &"riegel": 3, &"messer": 2, &"bratpfanne": 4, &"gas": 2, &"tee": 3},
	"buch": {"_zahl": [1, 3], &"buch": 9, &"schokolade": 3, &"riegel": 3, &"batterien": 2, &"wasser": 2},
	"trolley": {"_zahl": [2, 4], &"wasser": 6, &"kekse": 5, &"schokolade": 5, &"riegel": 4, &"whisky": 3, &"decke": 3, &"tee": 3},
	"fracht": {"_zahl": [2, 4], &"parka": 1, &"schneestiefel": 1, &"metall": 6, &"holz": 5, &"stoff": 4, &"klebeband": 3, &"jacke": 2, &"suppe": 3, &"rucksack": 2, &"skistock": 2, &"brechstange": 1, &"golfschlaeger": 1, &"hockeyschlaeger": 2, &"armbrust": 1, &"bolzen": 1, &"patronen_jagd": 1, &"stiefel": 2, &"handschuhe": 2, &"gas": 2, &"vorschlaghammer": 1, &"bolzenschneider": 1, &"katana": 1, &"baseballschlaeger": 1},
	"werkzeug": {"_zahl": [2, 3], &"multitool": 4, &"brechstange": 3, &"klebeband": 4, &"batterien": 3, &"lampe": 2, &"metall": 3, &"schrot": 1, &"kartusche": 1, &"rohrzange": 3, &"beil": 2, &"bolzenschneider": 2, &"handschuhe": 3, &"gas": 2},
	"spind_personal": {"_zahl": [1, 3], &"jacke": 3, &"windjacke": 2, &"kapuzenpulli": 2, &"pullover": 4, &"suppe": 4, &"riegel": 5, &"feuerzeug": 3, &"lampe": 2, &"messer": 1, &"tabletten": 3, &"rucksack": 1, &"stiefel": 2, &"handschuhe": 2, &"muetze": 2, &"tee": 3, &"baseballschlaeger": 1},
	"spind_security": {"_zahl": [2, 4], &"munition": 6, &"weste": 3, &"taser": 2, &"kartusche": 4, &"verband": 3, &"batterien": 2, &"pistole": 2, &"schalldaempfer": 1, &"leuchtpunkt": 1, &"grossmagazin": 1, &"fernglas": 1},
	"keller": {"_zahl": [3, 5], &"fellmuetze": 2, &"faeustlinge": 2, &"batterien": 5, &"multitool": 3, &"lampe": 3, &"powerbank": 4, &"handschuhe": 4, &"muetze": 4, &"fernglas": 2, &"rucksack": 3, &"katana": 1, &"leuchtpunkt": 1, &"kartusche": 2, &"verband": 4, &"skistock": 2, &"golfschlaeger": 3, &"whisky": 3},
	"tower": {"_zahl": [2, 4], &"fernglas": 4, &"batterien": 5, &"verband": 4, &"tee": 4, &"suppe": 3, &"decke": 3, &"lampe": 3, &"kartusche": 2, &"patronen_jagd": 2, &"leuchtpunkt": 1},
	"bord": {"_zahl": [3, 4], &"verband": 6, &"antibiotika": 4, &"tabletten": 6, &"decke": 5, &"wasser": 5, &"kekse": 4, &"batterien": 3, &"feueraxt": 2, &"whisky": 3},
	"lounge": {"_zahl": [3, 5], &"suppe": 6, &"schokolade": 5, &"wasser": 5, &"kekse": 5, &"tee": 4, &"messer": 2, &"bratpfanne": 2, &"gas": 3},
	"lounge_bar": {"_zahl": [2, 4], &"whisky": 9, &"kekse": 3, &"schokolade": 4, &"feuerzeug": 3, &"stoff": 3},
	"spind_winter": {"_zahl": [2, 4], &"parka": 3, &"schneestiefel": 3, &"faeustlinge": 3, &"fellmuetze": 3, &"stiefel": 4, &"handschuhe": 5, &"muetze": 4, &"jacke": 3, &"tee": 4, &"suppe": 3, &"gas": 3, &"whisky": 2, &"batterien": 2, &"beil": 1},
	"waffen": {"_fest": [&"sturmgewehr", &"jagdgewehr", &"patronen_jagd", &"weste"], "_zahl": [2, 3], &"munition": 6, &"schrot": 5, &"verband": 2, &"mp": 4, &"patronen_jagd": 3, &"bolzen": 3, &"schalldaempfer": 4, &"leuchtpunkt": 4, &"grossmagazin": 4, &"katana": 3, &"machete": 3},
	"hangar": {"_zahl": [1, 3], &"metall": 5, &"klebeband": 4, &"multitool": 2, &"holz": 4, &"batterien": 2, &"feueraxt": 1, &"armbrust": 2, &"bolzen": 3, &"gas": 3, &"rohrzange": 2, &"vorschlaghammer": 1, &"stiefel": 1},
	"abwurf": {"_fest": [&"verband", &"suppe", &"suppe", &"kanister"], "_zahl": [3, 4], &"munition": 5, &"patronen_jagd": 3, &"schokolade": 4, &"verband": 3, &"batterien": 2, &"bolzen": 2, &"mp": 1, &"jacke": 2, &"stiefel": 2, &"tee": 3, &"schalldaempfer": 1, &"leuchtpunkt": 1, &"grossmagazin": 1},
	"lager_gestrandete": {"_zahl": [3, 5], &"leerflasche": 2, &"suppe": 7, &"kekse": 5, &"schokolade": 5, &"wasser": 5, &"whisky": 3, &"decke": 3, &"verband": 1, &"tabletten": 2},
	"lager_arbeiter": {"_zahl": [3, 4], &"suppe": 7, &"holz": 5, &"whisky": 3, &"verband": 2, &"schrot": 3, &"kekse": 3, &"feueraxt": 1, &"gas": 3, &"vorschlaghammer": 1, &"beil": 1},
	"lager_security": {"_zahl": [3, 4], &"munition": 6, &"suppe": 6, &"verband": 4, &"riegel": 5, &"kartusche": 3, &"wasser": 4, &"leuchtpunkt": 1, &"grossmagazin": 1, &"schalldaempfer": 1},
	"gestrandete": {"_zahl": [1, 3], &"riegel": 5, &"kekse": 4, &"suppe": 4, &"wasser": 4, &"tabletten": 3, &"feuerzeug": 2, &"batterien": 2, &"verband": 1},
	"security": {"_zahl": [1, 3], &"munition": 6, &"kartusche": 4, &"verband": 4, &"batterien": 3, &"suppe": 3, &"schrot": 2},
	"arbeiter": {"_zahl": [1, 3], &"suppe": 5, &"klebeband": 3, &"multitool": 2, &"schrot": 2, &"feuerzeug": 2, &"verband": 2, &"whisky": 3, &"gas": 1, &"handschuhe": 2},
}

## Seltenheit: 0 gewoehnlich (steht hier nicht), 1 brauchbar, 2 selten, 3 sehr selten
const STUFEN := {
	1: [&"verband", &"multitool", &"messer", &"rohrzange", &"baseballschlaeger", &"beil", &"stiefel", &"jacke", &"fellmuetze", &"faeustlinge", &"taser", &"munition", &"schrot", &"brechstange", &"molotow", &"gas", &"tee", &"hockeyschlaeger", &"rucksack", &"fernglas"],
	2: [&"weste", &"parka", &"schneestiefel", &"pistole", &"schrotflinte", &"armbrust", &"machete", &"feueraxt", &"vorschlaghammer", &"bolzenschneider", &"grossmagazin", &"leuchtpunkt", &"patronen_jagd", &"kanister"],
	3: [&"sturmgewehr", &"mp", &"jagdgewehr", &"katana", &"schalldaempfer", &"karte", &"batterie", &"zuendkerzen", &"hydraulik", &"enteiser", &"kinderbuch", &"telefon", &"a_postkarte", &"a_rezepte", &"a_schluessel", &"a_abzeichen", &"a_schluesselbund", &"a_foto", &"a_uhr", &"a_flugbuch"],
}
const STUFENFARBE := [Color(0.42, 0.45, 0.48), Color(0.40, 0.68, 0.45), Color(0.32, 0.58, 0.88), Color(0.93, 0.66, 0.18)]
func stufe(a: StringName) -> int:
	for s: int in STUFEN: if a in STUFEN[s]: return s
	return 0
## Reihenfolge und Ueberschriften im Rucksack
const GRUPPEN := ["Waffen", "Kleidung", "Essen und Medizin", "Werkzeug", "Baumaterial", "Für die Flucht"]
func gruppe(a: StringName) -> int:
	if Waffen.ist_waffe(a) or Waffen.AUFSAETZE.has(a) or ARTEN[a].has("patronen"): return 0
	if a in Zustand.WARM: return 1
	if ARTEN[a].has("wirkung") and a != &"batterien": return 2
	if a in [&"holz", &"metall", &"stoff", &"klebeband", &"buch", &"decke", &"gas"]: return 4
	if a in [&"kanister", &"batterie", &"zuendkerzen", &"hydraulik", &"enteiser", &"karte"]: return 5
	return 3

func daten(art: StringName) -> Dictionary:
	return ARTEN[art]

func modell(art: StringName) -> Node3D:
	var d: Dictionary = ARTEN[art]
	var szene: PackedScene = load("res://modelle/%s.glb" % (d.modell.substr(1) if d.modell.begins_with("=") else "beute_" + d.modell))
	var n: Node3D = szene.instantiate()
	if d.has("farbe"):
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			var stoff: StandardMaterial3D = m.mesh.surface_get_material(0).duplicate()
			stoff.albedo_color = d.farbe
			m.material_override = stoff
	return n

## Die Bilder bleiben im Speicher: Wer sie nur kurz laedt und zeichnet, bekommt sonst eine weisse Flaeche
var _bilder := {}
func symbol(art: StringName) -> Texture2D:
	if not _bilder.has(art): _bilder[art] = load("res://texturen/symbole/%s.png" % art)
	return _bilder[art]

## reichlich > 1 legt mehr hinein, < 1 weniger
func wuerfle(name_: String, zufall: RandomNumberGenerator, reichlich := 1.0) -> Array[StringName]:
	var erg: Array[StringName] = []
	if not TABELLEN.has(name_): return erg
	var tabelle: Dictionary = TABELLEN[name_].duplicate(); var zahl: Array = tabelle["_zahl"]; tabelle.erase("_zahl")
	erg.assign(tabelle.get("_fest", [])); tabelle.erase("_fest")
	for i in maxi(1, roundi(zufall.randi_range(zahl[0], zahl[1]) * reichlich)):
		var summe := 0
		for g: int in tabelle.values(): summe += g
		if summe == 0: break
		var wurf := zufall.randi_range(1, summe)
		for art: StringName in tabelle:
			wurf -= tabelle[art]
			if wurf <= 0:
				erg.append(art)
				tabelle.erase(art) # nichts doppelt im selben Behaelter
				break
	return erg

func kg(wert: float) -> String:
	return ("%.2f" % wert).trim_suffix("0").replace(".", ",") + " kg"

## Startwerte absichern: ohne Werkzeug, Tape, Jacke und Essen waere der Tag nicht zu schaffen
func absichern(alle: Array, zufall: RandomNumberGenerator) -> void:
	var koffer := alle.filter(func(k: Node3D) -> bool: return absf(k.global_position.x) < 13 and absf(k.global_position.z) < 9)   # die Gepaeckausgabe, wo alle anfangen
	if koffer.is_empty(): return
	var soll := {&"multitool": 1, &"klebeband": 1, &"jacke": 1, &"pullover": 1, &"verband": 1, &"suppe": 2, &"riegel": 2, &"kekse": 1, &"muetze": 1}
	for art: StringName in soll:
		var da := 0
		for k: Koffer in koffer: da += k.inhalt.count(art)
		while da < soll[art]:
			var k: Koffer = koffer[zufall.randi() % koffer.size()]
			if k.inhalt.size() < 5 and art not in k.inhalt: k.inhalt.append(art); da += 1
	for k: Koffer in koffer: k._auslegen()

func kosten(k: Dictionary) -> String:
	var t: PackedStringArray = []
	for a: StringName in k: t.append("%d %s" % [k[a], ARTEN[a].name])
	return ", ".join(t)

func liste(a: Array) -> String:
	var z := {}
	for x: StringName in a: z[x] = z.get(x, 0) + 1
	return kosten(z)
