class_name Rast
extends RefCounted
# 390 (Rast, Resting.kt und Game.rest/drinkMead/Cmd.Rest): eine Rast kostet Zeit. Am Lagerfeuer „Rasten?“: 870.4 (DESIGN-BRS.md 12)
# Kurze Erholung 2 Stunden (Ausdauer voll; 1038 R1, Chef 12.11., 16:24: kein Leben mehr), Langes Ausruhen 9 Stunden (Leben, Mana, Ausdauer voll,
# Zustaende geheilt), lang nur einmal je Spieltag. In der Schenke Met (der fuenfte macht betrunken bis zur naechsten Rast) und ein Zimmer fuer Gold (lange Rast).
# Jede Rast beendet Ausdauertrank, Funken und Met. Texte aus texte.json „rast“ (TextExport.rast), Gegenprobe tests/rast_test.gd.

const KURZ_MIN := 2 * 60   # 870.4: Kurze Erholung
const LANG_MIN := 9 * 60   # 870.4: Langes Ausruhen
const BETRUNKEN := 5
const MET_PREIS := 2
const ZIMMER_PREIS := 5
const START := {"karte": "inn", "x": 8, "y": 2, "blick": "DOWN"}   # Story.START: in der Schenke rechts oben (604: kein Bett mehr unten)

# Game.interact, Texte dort ohne eigenen Namen (Game.kt Tile.CAMPFIRE, Tile.BED)
const FEUER_HOEHLE := {"de": "Das Feuer der Goblins. Es ist viel zu gefährlich, hier in der Höhle zu rasten.", "en": "The goblins' fire. It is far too dangerous to rest here in the cave."}
const FREMDES_BETT := {"de": "Ein weiches Bett.", "en": "A soft bed."}

# Was ein Met kostet: nichts, solange Rowena dem Helden von Bornim ausgibt (nach Kapitel 1, bis vom Lager erzaehlt ist)
static func met_preis(z: Zustand) -> int:
	return 0 if z.has(Geschichte.CHAPTER1_DONE) and not z.has(Geschichte.CAMP_TOLD) else MET_PREIS

static func lange_erlaubt(z: Zustand) -> bool: return z.lange_rast_tag != z.tag

# die Uhr weiter, Tag fuer Tag
static func vergeht(z: Zustand, minuten: int) -> void:
	var m := z.minuten + minuten
	while m >= 24 * 60:
		m -= 24 * 60
		z.tag += 1
	z.minuten = m

static func ausdauer_voll(z: Zustand) -> void:
	z.ausdauer = 1.0
	z.atemlos = false

# was jede Rast beendet
static func endet(z: Zustand) -> void:
	ausdauer_voll(z)
	z.ausdauer_trank = false
	z.funke = false
	z.met = 0

# Game.rest: art "kurz"/"lang", ort "feuer"/"schenke"/"zimmer"; ort_jetzt = wo der Held steht ({karte, x, y, blick}).
# Zurueck {"nein": Text} oder {"zeilen": [Text …], "klang": [..], "ort": neuer Platz oder {}}. Wer aufruft, blendet ab und auf,
# stellt die Leute und das Licht auf die neue Stunde (Game: sunCut, walkers.clear, mapChanged) und zeigt die Zeilen.
static func rasten(z: Zustand, hw: BrsHeld, art: String, ort: String, ort_jetzt: Dictionary) -> Dictionary:
	if art == "lang" and not lange_erlaubt(z): return {"nein": Sprache.r("longDone")}
	if ort != "feuer" and art == "kurz": return {}
	if ort != "feuer" and z.gold < ZIMMER_PREIS: return {"nein": Sprache.r("noGold")}
	var klang: Array = []
	if ort != "feuer":
		z.gold -= ZIMMER_PREIS
		klang.append("muenzen")
	klang.append("heilen")
	vergeht(z, LANG_MIN if art == "lang" else KURZ_MIN)
	var funkte := z.funke
	endet(z)
	var zeilen: Array = []
	if art == "lang":
		hw.voll()
		z.leiden.clear()
		z.lange_rast_tag = z.tag
		zeilen.append(Sprache.r("longRested" if ort == "feuer" else "roomRested"))   # 604: das Zimmer liegt oben
	else:   # 1038 R1: die Kurze Erholung gibt nur Ausdauer; Leben kommt aus Langem Ausruhen, Trank, Verband, Braten
		zeilen.append(Sprache.r("shortRested"))
	if funkte: zeilen.append(Sprache.r("sparkFaded"))
	# 114: ein Zimmer an Rowenas Theke gebucht: der Held wacht am Startplatz auf, nicht an der Theke (604: unten kein Bett)
	var neu := ort_jetzt.duplicate()
	if ort == "schenke" and String(ort_jetzt.get("karte", "")) == String(START["karte"]): neu = START.duplicate()
	z.wiederkehr = neu.duplicate()
	return {"zeilen": zeilen, "klang": klang, "ort": neu if neu != ort_jetzt else {}}

# ---------------------------------------------------------------- Braten am Lagerfeuer (966, DESIGN-BRS.md 8 „Kochen“; Chef 28.12., 18:46:
# „eine Aktion, die ich eigentlich willentlich auslösen will und nicht die automatisch geschieht“): der Held brät selbst, ein Ring
# (bratring.gd) wie im Kampf; Texte 972 (STORY-K1-FERTIGKEITEN.md), Zahlen werte.json „welt“ „braten“
const BRATEN_GUT := [   # [972.kochen.gut]
	["Außen knusprig, innen saftig: {0}.", "Crisp outside, juicy within: {0}."],
	["Du wendest im richtigen Augenblick. Fett zischt in der Glut: {0}.", "You turn it at just the right moment. Fat hisses in the embers: {0}."],
	["Gut durch, nicht verbrannt: {0}.", "Cooked through, not burnt: {0}."]]
const BRATEN_VERKOHLT := [   # [972.kochen.verkohlt]
	["Zu lange. Das Fleisch ist schwarz und hart wie Rinde.", "Too long. The meat is black and hard as bark."],
	["Die Flamme schlägt hoch, und das Stück verkohlt.", "The flame leaps up, and the meat chars."],
	["Verkohlt. Selbst die Wölfe würden es liegen lassen.", "Charred. Even the wolves wouldn't touch it."]]
const BRATEN_LEICHT := [["Das kannst du im Schlaf: {0}.", "You could do this in your sleep: {0}."]]   # [972.kochen.leicht]

static func braten_werte() -> Dictionary: return BrsHeld.welt()["braten"]

## liegt das Rezept unter dem Rang des Helden? Dann ohne Ring und fast ohne Uebung (966)
static func braet_leicht(hw: BrsHeld) -> bool: return BrsFertigkeit.rang(hw.fertigkeit("Kochen")) > int(braten_werte()["rang"])

## so viele ms braucht der Ring, bis er sich schliesst: mit Kochen langsamer (966 „wie Knacken“; Chef 29.12., 15:36)
static func braten_ring(hw: BrsHeld) -> float:
	return float(braten_werte()["ring_ms"]) + float(braten_werte()["ring_je_kochen"]) * hw.fertigkeit("Kochen")

## so viele ms darf der Tipp neben dem Schluss des Rings liegen
static func braten_fenster(hw: BrsHeld) -> float:
	return float(braten_werte()["fenster_ms"]) + float(braten_werte()["fenster_je_kochen"]) * hw.fertigkeit("Kochen")

## Ausgang des Bratens: gelungen wird alles rohe Fleisch zu Braten (972: „bei mehreren mit Anzahl“; 966: Uebung „einmal je Mahlzeit,
## nicht je Stück“); daneben ist „das Stück“ verloren (972), der Rest bleibt roh
static func braten(z: Zustand, hw: BrsHeld, gut: bool, zu_frueh := false) -> String:
	var n := z.anzahl("raw_meat")
	if n < 1: return ""
	var w := braten_werte()
	if not gut:
		z.weg("raw_meat", mini(n, int(w["verlust"])))
		if zu_frueh: return _wortlaut(z, "972.kochen.verkohlt.frueh", BRATEN_VERKOHLT.slice(1))   # „Zu lange“ stimmt dann nicht
		return _wortlaut(z, "972.kochen.verkohlt", BRATEN_VERKOHLT)
	var leicht := braet_leicht(hw)
	z.weg("raw_meat", n)
	z.dazu("roast_meat", n)
	z.uebe("Kochen", float(w["uebung"]) * (float(BrsFertigkeit.u()["leicht_min"]) if leicht else 1.0))
	var t := _wortlaut(z, "972.kochen.leicht" if leicht else "972.kochen.gut", BRATEN_LEICHT if leicht else BRATEN_GUT)
	var auf := z.fert_notiz()
	return t.replace("{0}", Laden.name("roast_meat") + (" ×%d" % n if n > 1 else "")) + ("\n" + auf if auf != "" else "")

# K1-120 Pfeile schnitzen am Lagerfeuer (Chef 30.12.); Zahlen werte.json „pfeile“ „schnitzen“; Texte Vorschlag vom 31.12., Abnahme offen
const SCHNITZEN := {"de": "Pfeile schnitzen", "en": "Whittle arrows"}
const SCHNITZEN_INFO := {"de": "%d Stunden, %d Pfeile", "en": "%d hours, %d arrows"}
const SCHNITZEN_INFO_1 := {"de": "%d Stunden, %d Pfeil", "en": "%d hours, %d arrow"}
# K1-121: dasselbe fuer die Armbrust ([gruppe] wie in werte.json „pfeile“); Einzahl und Mehrzahl sind auf Deutsch gleich
const SCHNITZEN_B := {"de": "Bolzen schnitzen", "en": "Whittle bolts"}
const SCHNITZEN_B_INFO := {"de": "%d Stunden, %d Bolzen", "en": "%d hours, %d bolts"}
const SCHNITZEN_B_INFO_1 := {"de": "%d Stunden, %d Bolzen", "en": "%d hours, %d bolt"}
static func schnitzen_text(gruppe: String) -> Dictionary: return SCHNITZEN_B if gruppe == "Armbrust" else SCHNITZEN
static func schnitz_art(gruppe: String) -> String: return Pfeile.fuer(String(Pfeile.w()["schnitzen"]["art"]), gruppe)
static func schnitzbar(z: Zustand, hw: BrsHeld, gruppe := "Bogen") -> int:
	return Pfeile.schnitzbar(hw.fertigkeit("Jagd"), z.anzahl(schnitz_art(gruppe)), z.koecher_platz(gruppe))

static func schnitzen_info(z: Zustand, hw: BrsHeld, gruppe := "Bogen") -> String:
	if z.koecher_platz(gruppe) < 1: return Sprache.t(Laden.KOECHER_VOLL)
	var n := schnitzbar(z, hw, gruppe)
	var worte: Array = [SCHNITZEN_B_INFO_1, SCHNITZEN_B_INFO] if gruppe == "Armbrust" else [SCHNITZEN_INFO_1, SCHNITZEN_INFO]
	return Sprache.t(worte[0 if n == 1 else 1]) % [int(Pfeile.w()["schnitzen"]["minuten"]) / 60, n]

## die Zeit vergeht, die Pfeile stecken im Koecher, Jagd ist geuebt; zurueck die Notiz („Geschnitzter Pfeil ×6“)
static func schnitze(z: Zustand, hw: BrsHeld, gruppe := "Bogen") -> String:
	var n := schnitzbar(z, hw, gruppe)
	if n < 1: return schnitzen_info(z, hw, gruppe)
	var id := schnitz_art(gruppe)
	vergeht(z, int(Pfeile.w()["schnitzen"]["minuten"]))
	z.dazu(id, n)
	z.uebe("Jagd")
	var auf := z.fert_notiz()
	return Laden.mit_anzahl(id, n) + ("\n" + auf if auf != "" else "")

## der naechste Wortlaut der Liste (504: nie zweimal derselbe hintereinander), gemerkt im Spielstand
static func _wortlaut(z: Zustand, marke: String, liste: Array) -> String:
	var i := Skript.wahl(z, marke, liste.size())
	z.varianten[marke] = [int((z.varianten.get(marke, [0, -1]) as Array)[0]) + 1, i]
	return String(liste[i][0 if Sprache.aktiv() == "de" else 1])

# Game.drinkMead: Ausdauer voll; der fuenfte macht betrunken; betrunken schenkt Rowena nicht mehr nach
static func met_trinken(z: Zustand, name: String) -> String:
	if z.betrunken(): return rowena_sagt(z, name, false)
	var preis := met_preis(z)
	if z.gold < preis: return Sprache.r("noGold")
	z.gold -= preis
	ausdauer_voll(z)
	z.met += 1
	return Sprache.r("drunkNow") if z.betrunken() else Sprache.r("meadDrunk")

# 525 (Game.sellMeat, 139): Rowena kauft an der Theke alles rohe Fleisch zum Preis von Thessa und Morwen; null, wenn keins da
static func fleisch_preis(z: Zustand, hw: BrsHeld) -> int: return z.anzahl("raw_meat") * Laden.verkaufspreis(hw, "raw_meat")

static func fleisch_verkaufen(z: Zustand, hw: BrsHeld) -> String:
	var n := z.anzahl("raw_meat")
	if n < 1: return ""
	Laden.new().verkaufe(z, hw, "raw_meat", n)
	return Sprache.r("meatThanks")

# Resting.rowenaSays: was Rowena sagt, wenn die Theke aufgeht; zweites = Zimmer statt Met
static func rowena_sagt(z: Zustand, name: String, zweites: bool) -> String:
	var k := "rowenaEnough" if z.betrunken() else ("rowenaRoom" if zweites else "rowenaMead")
	return Sprache.r(k).replace("{name}", name)

# Cmd.Rest (Tempel, Szene) und Cmd.Heal: ganz geheilt, Zustaende weg, Ausdauer voll; Rest setzt dazu den Wiederkehrort
static func heilen(z: Zustand, hw: BrsHeld, ort_jetzt: Dictionary = {}) -> void:
	hw.voll()
	z.leiden.clear()
	ausdauer_voll(z)
	if not ort_jetzt.is_empty(): z.wiederkehr = ort_jetzt.duplicate()
