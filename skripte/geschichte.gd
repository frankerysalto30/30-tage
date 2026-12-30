class_name Geschichte
extends RefCounted
## Alle Texte der Geschichte: Notizen zum Finden und Funksprueche. Hier laesst sich alles umschreiben.

## Kennung -> [Titel, Text]
const NOTIZEN := {
	"bett": ["Wäschestift auf einem Bettlaken", "Sven ist wach. Er möchte seine Geige wiederhaben. Habe ihm gesagt, ich frage bei der Wache. Er hat mit dem Löffel den Einsatz gegeben, als die Lampen wieder angingen."],
	"wache": ["Fundstück 171", "Geigenkasten, blau. Abgeholt von einer Frau im grünen Kittel. Sie musste sich mit beiden Händen abstützen, um das Formular auszufüllen. Ich hab den Kasten zum Bus getragen."],
	"bus": ["Fahrtenbuch der Linie 7", "Abfahrt verschoben. Motor eingefroren. Die Leute gehen zu Fuß zum Winterdienst. Einer hat mir seine Geige dagelassen, weil er einen Jungen tragen muss. Er sagt, die habe schon einen Absturz überlebt."],
	"reihe": ["Bordkarte mit abgerissener Ecke", "6A, Sven Dahl. Auf die Rückseite hat jemand einen Sitzplan gezeichnet. Der Platz daneben ist eingekreist. Darin steht in großen Buchstaben CELLO. Das hat jemand durchgestrichen und durch GEIGE ersetzt."],
	"busse": ["Aushang am Band 3", "Die Busse fahren ab Halle A, je Familie ein Gepäckstück. Wer seinen Koffer nicht findet: stehen lassen. Wir schicken sie nach.\n\nDarunter mit Kugelschreiber: Das war vor vier Tagen. Es ist kein Bus zurückgekommen."],
	"marit1": ["Zettel aus dem Funkraum", "Kanal 7, immer zur vollen Stunde. Die Frau heißt Marit und sitzt in Hövik an der Küste. Sie ist die Einzige, die noch antwortet.\n\nSie fragt jedes Mal zuerst, wie viele wir sind. Ich habe aufgehört, es ihr zu sagen.\n\nJ. Brandt, Funk"],
	"ove1": ["Bordbuch, letzte Seite", "Die Kleine in Hangar 2 fliegt noch. Ausgebaut habe ich: Batterie, Zündkerzen, Hydrauliköl. Sonst nimmt sie sich einer, der nicht fliegen kann, und dann haben wir gar nichts mehr.\n\nWas ich ausgebaut habe, habe ich verteilt. Jede der drei Gruppen hat ein Stück und weiß nicht, wozu es gut ist.\n\nOve"],
	"ove2": ["Rechnung auf einer Serviette", "420 km bis Hövik. Ein Kanister bringt mich ein Stück weit, die Tanks sind fast trocken. Jeder schwere Rucksack kostet Strecke.\n\nAlso: Kanister sammeln, Ballast hierlassen. Lieber einer mehr als einer zu wenig. Unter uns ist nur Eis."],
	"security1": ["Dienstplan Sicherheit", "Schicht 1: Halle. Schicht 2: Halle. Schicht 3: Halle.\nKeiner geht mehr allein in die Fracht.\n\nContainer 7 bleibt zu. Da liegt alles, was wir in dreißig Jahren an der Kontrolle eingesammelt haben, und die Lieferung für die Küstenwache. Der Schlüssel ist eine Karte, und die trägt jetzt der Chef selbst."],
	"security2": ["Meldung, nicht abgeschickt", "Die Leute aus der Ladenzeile haben gestern um Suppe gebeten. Wir haben nein gesagt. Heute Nacht hat jemand unsere Tür mit einem Skistock bearbeitet.\n\nWenn das noch zwei Wochen dauert, sind wir nicht mehr die Guten. Vielleicht sind wir es jetzt schon nicht mehr."],
	"fracht1": ["Schichtbuch Halle F", "Kerosin: 11 Kanister gezählt.\nKerosin: 9 Kanister gezählt.\nKerosin: 9.\nWir heizen damit den Aufenthaltsraum. Rolf sagt, das sei Wahnsinn. Rolf friert auch nicht so."],
	"fracht2": ["Zettel am Stapler", "Der Tankwagen auf dem Vorfeld ist noch halb voll, aber das Ventil friert zu. Mehr als einen Kanister auf einmal gibt er nicht her.\n\nNicht nachts gehen. Nils ist nachts gegangen."],
	"laden1": ["Kassenzettel, Rückseite", "Wir waren 61. Jetzt sind wir 14. Die anderen sind zu Fuß los, der Straße nach. Man sieht die Straße nicht.\n\nIch habe meiner Tochter gesagt, der Weihnachtsmann findet auch Flughäfen."],
	"laden2": ["Liste der Vorräte", "Pralinen, 40 Schachteln. Whisky, reichlich. Brot: nein.\nWer Whisky trinkt, friert später und dann schlimmer.\n\nRegel eins: Alles wird geteilt.\nRegel zwei: Was wir teilen, bestimmt Karin."],
	"karin": ["Schild an Karins Tisch", "TAUSCH\nEssen gegen Ruhe. Alles andere nach Absprache.\n\nWer hier etwas mitnimmt, ohne zu fragen, hat vierzehn Leute gegen sich. Wer fragt, hat vielleicht eine Suppe.\n\nKarin"],
	"rolf": ["Zettel am Gabelstapler", "Ich habe das Funkgerät der Security mitgehört. Die denken, wir hätten ihre Waffen. Wir denken, sie hätten unser Kerosin. Karin denkt, wir haben beide recht.\n\nWenn alle drei Gruppen zusammenlegen, reicht es für einen Flug. Für einen. Und genau deshalb legt keiner zusammen.\n\nRolf"],
	"abwurf": ["Funkprotokoll, Kanal 7", "Hövik hat ein Transportflugzeug, aber es kann hier nicht landen. Es kann nur darüber fliegen und etwas fallen lassen.\n\nRoter Rauch heißt: für uns. Leider sehen ihn alle.\n\nJ. Brandt, Funk"],
	"jonas": ["In Jonas' Jackentasche", "Ich habe Ove gefunden. Er sitzt im Räumfahrzeug, den Schlüssel noch in der Hand. Er sieht aus, als würde er auf besseres Wetter warten.\n\nMein Fuß ist hin, ich komme nicht mehr zurück. Es ist warm genug, wenn man sich nicht bewegt.\n\nWer das liest: Der letzte Kanister steht nicht im Hangar. Er steht hier. Und sagt Marit, sie soll das Licht an der Bahn anmachen. Ich hätte es gern gesehen.\n\nJ. Brandt"],
	"bamse": ["Hundemarke an einem Nagel, mit Zettel", "Bamse frisst alles außer Schokolade, die darf er nicht. Er tut so, als hätte er nie etwas bekommen. Das ist gelogen.\n\nEr findet alles, was nach Hangar riecht. Ich habe die Teile vor ihm verstecken wollen, da saß er schon davor und hat mich angesehen.\n\nWenn mir etwas passiert: Er kommt mit. Er hat Flugstunden, mehr als mancher Kapitän.\n\nOve"],
	"raupe": ["Zettel an der Werkstattwand", "Die Raupe:\n1 Kette geflickt mit Blech (hält bis Freitag)\n2 Schläuche: Klebeband!!\n3 Anlasser zieht vier Satz Batterien leer\n\nMit ihr käme man über die Bucht, wenn das Eis dick genug ist. Der Chef sagt, das sei Wahnsinn. Ove sagt, das sagt der Chef auch über Kaffee."],
	"winter1": ["Einsatzplan Winterdienst", "Mo: Startbahn räumen.\nDi: Startbahn räumen.\nMi: Startbahn räumen.\nDo: Startbahn suchen.\n\nHeizlüfter kaputt. Stiefel und Tee sind im Spind, der dritte klemmt."],
	"zoll": ["Quittung vom Zoll", "Eingezogen: ein Zierschwert, 82 cm, Herkunft Osaka. Der Herr sagt, es sei stumpf.\n\nEs ist nicht stumpf. Der Kollege hat jetzt neun Finger.\n\nMit der nächsten Fuhre in die Fracht."],
	"falk": ["Befehl Nr. 1, F. Falk", "Ab sofort gilt: Türen zu. Wer rein will, zahlt. Wer nicht zahlen kann, geht.\n\nIch weiß, wie das klingt. Ich habe eine Liste mit Kalorien und eine Liste mit Namen, und die zweite ist länger.\n\nDie Karte für Container 7 bleibt bei mir."],
	"nils": ["Zettel an der Kiste", "Rolf, falls ich nicht zurück bin: Nachts steht einer am Tankwagen und winkt mit einer Lampe. Ich dachte, das bist du.\n\nNils"],
	"keller1": ["Kladde der Gepäckabfertigung", "Band 3 steht. Die Koffer aus der Abflughalle rutschen noch bis zum Verteiler und bleiben dann liegen.\n\nVier Treppen führen hier herunter: Dienstgang, Fracht, Gates, Check-in. Wir haben immer gelacht, dass man durch den Keller schneller ist als oben durch die Kontrolle.\n\nJetzt lacht keiner, aber es stimmt noch."],
	"keller2": ["Mit Kreide an die Wand geschrieben", "Hier unten ist es wärmer als oben, und sie finden uns nicht. Sie laufen über uns hin und her und rufen.\n\nNur das Licht. Wer hier bleibt, braucht eine Lampe und gute Nerven. Man hört jeden Schritt und weiß nie, welche Treppe es ist."],
	"turm1": ["Wachbuch Tower, letzte Schicht", "04:10 Sicht null.\n04:40 Sicht null.\n05:15 Letzte Maschine abgewiesen. 212 Menschen, sie haben Danke gesagt.\n\nDie Kameras und das Bodenradar laufen, solange Strom da ist. Von hier oben sieht man auf dem Plan jeden, der sich bewegt. Nur helfen kann man keinem."],
	"turm2": ["Zettel im Treppenhaus", "Eine Tür, fünf Treppen, oben zwei Scheiben kaputt. Wer hier wohnt, sieht jeden kommen und kommt selbst nicht weg.\n\nNehmt Decken mit."],
	"bord": ["Ansage, von Hand notiert", "Meine Damen und Herren, hier spricht Ihr Kapitän. Wir warten weiterhin auf unsere Enteisung.\n\nWir haben die Tür am vierten Tag aufgemacht. Wer bleiben will, bleibt: Eine Treppe, eine Tür, und die Sitze geben gutes Futter für Decken ab. Platz ist allerdings wie immer keiner."],
	"lounge": ["Gästebuch der Polar Lounge", "Herrliche Aussicht, sehr freundliches Personal! Familie Aune\n\nVon hier oben sieht man, wie sie unten ihre Waffen putzen. Sie sehen uns auch. B.\n\nWhisky gut, Küche warm, Nachbarn schlimm. Ein Stern Abzug."],
	"winker1": ["Zettel im Schnee, in Folie", "Nicht erschrecken. Ich gehe, sobald jemand kommt, das ist besser für uns beide.\n\nWer nachts hier draußen ist, hat sich verlaufen. Das Licht zeigt immer zum Terminal. Der Kanister ist für die Maschine.\n\nN."],
	"winker2": ["Zweiter Zettel im Schnee", "Ihr schon wieder. Gut.\n\nMeine Augen sind hin, zu viel Weiß. Ich sehe nur noch hell und dunkel. Darum die Lampe: Wenn sie sich bewegt, weiß ich, dass ich es noch bin.\n\nSagt Rolf, das am Tankwagen war nicht der Wind.\n\nN."],
	"winker3": ["Dritter Zettel, sorgfältig gefaltet", "Ich bin Nils. Halle F, Nachtschicht, zweiundzwanzig Jahre.\n\nAls die Busse weg waren, sind noch neun Leute zu Fuß los, die Straße entlang. Ich habe sie mit der Lampe zurückgeholt, einen nach dem anderen. Seitdem höre ich nicht mehr auf.\n\nIhr fliegt bald. Wenn ihr über den Platz rollt, haltet auf mein Licht zu. Genau dahinter ist die Bahn frei. Ich habe sie jede Nacht ein Stück geräumt."],
	"gate": ["Durchsage, Manuskript", "Verehrte Fluggäste, Flug NV 902 nach Helsinki verspätet sich voraussichtlich um\n\n(Die Zeile ist elfmal durchgestrichen.)"],
	"wetter": ["Ausdruck Wetterdienst", "Ortsfester Polarwirbel. Der Kern wandert im Kreis und kommt zurück. Wenn er über uns steht, ist es für einige Stunden windstill. Das Auge.\n\nDanach kommt die Rückseite. Temperaturen unter dem, was unsere Skala hergibt."],
	"brandt2": ["Brief ohne Umschlag", "Marit, falls das jemand vorliest: Sie hatten recht mit dem Auge. Ich habe nachgerechnet. Ich gehe jetzt zu Fuß zum Hangar und sehe nach, ob Ove noch da ist. Wenn nicht, muss es jemand anders tun.\n\nSagen Sie nicht, wie viele wir sind. Sagen Sie, dass welche kommen.\n\nJonas"],
	"hangar": ["Mit Fettstift am Hangar", "OVE IST WEG. MASCHINE STEHT. TREIBSTOFF NEIN.\n\nDarunter, andere Schrift: dann hol halt welchen"],
}
## Funk: [ab welchem Anteil der Runde, Text]. {tage}, {rest}, {km} werden eingesetzt.
const FUNK := [
	[0.0, "Hövik hier, Kanal sieben. … Moment. Da ist jemand? Ich dachte, bei euch wäre keiner mehr. Ich heiße Marit. Hört zu: Der Sturm steht über euch fest. In {tage} Tagen kommt sein Auge, dann ist es ein paar Stunden still. Bis dahin: Feuer, Essen, Fenster zu. Meldet euch jeden Tag."],
	[0.12, "Marit hier. Ich habe die alten Pläne von eurem Flughafen gefunden. In Hangar 2 auf dem Vorfeld stand immer eine kleine Zweimotorige. Wenn die noch da ist, seht sie euch an. Raus geht es durch den Dienstgang."],
	[0.24, "Hövik. Ich habe früher mit Ove geredet, der hat die Kleine geflogen. Er wollte Teile ausbauen, damit sie keiner stiehlt: Batterie, Zündkerzen, Hydrauliköl. Und Enteiser braucht ihr, sonst hebt nichts ab. Fragt bei den anderen Gruppen. Oder fragt nicht."],
	[0.36, "Marit. Bis zu mir sind es {km} Kilometer, und dazwischen ist nur Eis. Sammelt Kerosin: in der Fracht, im Hangar, und auf dem Vorfeld steht ein Tankwagen. Und werft Ballast raus, bevor ihr fliegt."],
	[0.48, "Hört ihr mich? Gut. Hier sind heute zwei Fischer angekommen, über das Eis. Sie haben von Leuten in Uniform erzählt, die auf alles schießen. Falls das eure sind: nachts schlafen die auch nur. Geduckt gehen, leise sein."],
	[0.60, "Hövik an alle, die noch zählen. Es wird kälter. Jeden Tag ein, zwei Grad. Sucht euch einen kleinen Raum. Große Hallen kann man nicht heizen, das weiß hier jedes Kind."],
	[0.72, "Marit hier. Ich habe eure Lichter auf einem Satellitenbild gesehen. Ein winziger Punkt. Ich habe es ausgedruckt und an die Wand gehängt. Noch {rest} Tage."],
	[0.84, "Hövik. Ich habe die Landebahn räumen lassen. Zwölf Leute mit Schaufeln. Kommt also gefälligst. Noch {rest} Tage bis zum Auge."],
	[0.93, "Morgen ist es so weit. Ab acht Uhr wird es still, bis sechzehn Uhr, länger nicht. Alle Teile drin? Vollgetankt? Dann schlaft. Ich bleibe wach."],
	[1.0, "Es ist still, oder? Das ist das Auge. Ihr habt bis sechzehn Uhr. Einsteigen, alle, und Richtung Süden. Ich mache das Licht an der Bahn an. Bis gleich."],
]
## Einen Tag, bevor ein Bereich zufriert. {ort} wird eingesetzt
const FUNK_FROST := "Hövik, kurz und wichtig: Unsere Karte zeigt, dass die Kälte bei euch von außen nach innen wandert. {ort}: Morgen friert dort alles zu. Holt heute raus, was ihr braucht. Danach kommt ihr an die Kisten nur noch mit viel Geduld oder einem Feuer daneben."
const FUNK_DANACH := "Ich habe gewartet, bis es dunkel war. … Ihr lebt? Gut. Dann hört zu: Der Kern dreht noch eine Runde. In {rest} Tagen steht das Auge wieder über euch. Es wird kälter als alles bisher. Haltet durch."

static func funk(tag: int, fenster: int) -> String:
	var t: String
	if fenster > Netz.tage and tag <= fenster - 1 and tag <= Netz.tage + 2: t = FUNK_DANACH
	else:
		var a := clampf(float(tag - 1) / maxf(fenster - 1, 1), 0, 1); t = FUNK[0][1]
		for f: Array in FUNK: if a >= f[0] - 0.001: t = f[1]
		if tag == fenster - 1: t = FUNK[8][1]
	return t.format({"tage": fenster - 1, "rest": fenster - tag, "km": Flugzeug.ZIEL})

# Beilagen an den Fundorten. Auch nach der Runde im Logbuch lesbar.
const BEILAGEN := {
	"busse": ["Abriss einer Fahrkarte", "Sitz 14 ist durchgestrichen. Darunter zweimal in Kinderschrift „Papa steht lieber“. Auf der Rückseite hat jemand eine Lehne und zwei Räder an den Sitz gemalt."],
	"marit1": ["Kassette, Seite B", "Ein Junge liest die Fußballergebnisse vor. Nach jedem Verein lässt er eine Pause. Erst ganz am Ende hört man im Rauschen seinen Vater die Tabelle korrigieren."],
	"ove1": ["Unter dem Bordbuch", "Drei Striche pro Start, einer pro Landung. Oben steht „Wie oft muss ich dich bitten, Ove?“ Die letzte Zeile ist eine Entschuldigung für den tiefen Überflug bei der Hochzeit."],
	"security1": ["Diensttausch", "Maja übernimmt meine Nacht. Ich nehme dafür ihre beiden Sonntage. Wenn ich es bis zur Entbindung schaffe, heißt die Kleine Maja.\n\nMit Bleistift ergänzt · 3120 Gramm."],
	"security2": ["Fundbüro", "Der Ring ist wieder bei der Dame aus Bergen. Sie hatte ihn vor dem Abtasten in meinen Handschuh gesteckt. Ich hab ihr versprochen, im Bericht steht kein Wort davon."],
	"fracht1": ["Wiegeschein", "Kiste 44 hat nachts sechs Kilo verloren. Heute früh hat es darin miaut. Wer auch immer das Futter holt, soll bitte die Waage wieder auf null stellen."],
	"fracht2": ["Foto aus der Fahrerkabine", "Vier Männer stehen bis zur Hüfte im Schnee. Nur ihre Mützen sind bunt. Auf der Rückseite steht „August, unser bester Sommer bisher“."],
	"laden1": ["Quittung über 0 Kronen", "Ein Paar Kinderschuhe, Größe 28. Die alten stehen gewaschen im Regal bei den Souvenirs. Für das nächste Kind, dessen Füße über Nacht gewachsen sind."],
	"laden2": ["Bestellblock", "Am Fenster sitzt jeden Morgen ein Mann und bestellt für zwei. Heute hat er gefragt, ob ich zehn Minuten Pause machen kann. Der zweite Kaffee war für mich."],
	"karin": ["Zwischen den Münzen", "Bitte keine weiteren Eheringe. Ich habe vierzehn Stück in der Schublade und weiß nur noch bei neun, wem ich sie zurückgeben muss."],
	"jonas": ["Auf einem Stück Packpapier", "Wenn ich mit dem Stapler zweimal hupe, drückst du auf Aufnahme. Dann hört Mama, wie der Motor wieder läuft. Sag ihr bloß nicht, wie wir ihn anbekommen haben."],
	"bamse": ["Hundeschule", "Prüfung abgebrochen. Bamse hat die vermisste Person gefunden, ist bei ihr eingeschlafen und hat die Suchmannschaft erst beim Öffnen der Brotdose auf sich aufmerksam gemacht."],
	"winter1": ["Streubuch", "Nach jedem Räumen ist da eine neue schmale Spur. Heute bin ich ihr gefolgt. Auf dem Parkplatz fährt eine Frau mit ihrem Enkel Schlitten. Ich lasse die Ecke ab jetzt aus."],
	"zoll": ["Im Umschlag für Wertsachen", "Eine trockene Bohne in Watte. Die Großmutter hat sie aus ihrem Garten mitgegeben. Ich habe sie am Fenster eingepflanzt. Falls Sie wiederkommen, fragen Sie nach Arne."],
	"keller1": ["Anhänger 064", "Der rote Koffer kam viermal auf demselben Band vorbei. Beim fünften Mal saß ein Mädchen darauf. Sie wollte sehen, wo ihr Vater arbeitet."],
	"turm1": ["Rand des Wachbuchs", "Jeden Abend um sechs blinkt das Küchenlicht drüben am Hang dreimal. Heute habe ich mit der Landebahn geantwortet. Dafür kriege ich bestimmt Ärger."],
	"bord": ["Serviette aus Reihe 6", "Die Frau am Gang hat mir das Stricken beigebracht. Von hier bis zur Landung sollte es ein Schal werden. Inzwischen reicht er über beide Sitzreihen."],
	"lounge": ["Eintrag ohne Datum", "Wir haben den Flügel zum Fenster gerollt, damit der Mann unten auf dem Vorfeld uns spielen sehen kann. Er dirigiert mit den beiden Leuchtstäben."],
	"gate": ["Verlorene Postkarte", "Liebe Liv, ich bin zum ersten Mal geflogen. Beim Start hat ein fremder Mann meine Hand gehalten. Beim Landen habe ich seine gehalten. Er fliegt auch zum ersten Mal."]
}

static func lesetext(kennung: String) -> String:
	var text: String = NOTIZEN[kennung][1]
	if BEILAGEN.has(kennung):
		var blatt: Array = BEILAGEN[kennung]
		text += "\n\n" + blatt[0] + "\n" + blatt[1]
	return text
