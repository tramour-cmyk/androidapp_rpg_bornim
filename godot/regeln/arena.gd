# 1589.2 (DESIGN-GEGNER.md 1–3, 6; 1589.1 A, Chef 17.11., 22:33): Stufe 1 der Arena, unsichtbar. Jede Figur hat einen Punkt in Metern
# (2188.2: x zum Gegner, y quer, Ursprung Mitte, Regelseite 1), einen Umriss als Kapsel und eine Reichweite; Abstand (nah, mittel, fern; 2170),
# Versperren, Ziel je Denkweise mit Trägheit, Rollenwechsel, Flucht und die Ungunst der Fernwaffe im Nahkampf werden hier
# entschieden, nie im Bild. Startpunkte aus werte.json start_je_platz, Wege rechnet regeln/ebene.gd (2188.2); Zahlen aus werte.json „arena“.
# Vorbild (1589.2 Systemfrage): Trägheit als Schwelle für den Wechsel wie der „sticky bonus“ (strayspark.studio, „AI threat tables“,
# 31.08.2026) und US-Patent 6443733 (neues Ziel erst 150 Punkte besser); Versperren: durch
# den Raum eines feindlichen Wesens geht kein Weg, durch Verbündete schon; Schüsse gehen über Wesen hinweg (dort nur Deckung).
extends RefCounted

const Brs = preload("res://regeln/brs.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")

## Stellplätze wie kampfort.gd _stand (der Test arena_15892 hält beide gleich)
const FRONT_M := 1.4
const BACK_M := 2.9
const HALF_M := 0.9
const FOE_HALF_M := 1.2
const NEAR_M := 1.0
const ALONE_HERO_B := 0.35
const FOE_LEFT_BACK_M := 0.55
const FOE_LEFT_OUT_M := 0.45
const GLEICH := 0.001     # Rechengenauigkeit, keine Spielzahl

const GOBLINS := ["Goblin", "Kobold"]     # Gruppe aus werte.json „kennungen“
const GRAK := "hobgoblin_captain"
const RATTE := "giant_rat"


static func w() -> Dictionary:
	var a: Variant = Brs.lade().get("arena", {})
	return a if a is Dictionary else {}


static func _art(f: Mars.Fighter) -> Dictionary:
	return {} if f == null or f.monster == null else Brs.monster(String(f.monster.get("id", "")))


## Denkweise der Art (Instinkt, List, Stur, Plan); Gruppe: ""
static func denkweise(f: Mars.Fighter) -> String:
	return String(_art(f).get("denkweise", ""))


static func rollen(f: Mars.Fighter) -> Array:
	var r: Variant = _art(f).get("rolle", [])
	return r if r is Array else []


## Punkt in Metern (Ebene, Regelseite 2188 Abschnitt 1: x zum Gegner, Ursprung Mitte): gesetzt (mars.arena_punkte, die Ebene
## schreibt ihn, bis 2188.5 auch kampfort.gd) oder der Startpunkt seines Platzes (start_punkt)
static func punkt(mars: Mars, f: Mars.Fighter) -> Vector2:
	var p: Variant = mars.arena_punkte.get(f.id, null)
	if p != null:
		return p
	return start_punkt(mars, f)


## 2188.2 (c): Startaufstellung aus werte.json start_je_platz (Vorschlag, aus den Stellplätzen FRONT_M … übertragen). Überfall
## (Chef 06.12., DESIGN-GEGNER 11a Punkt 2: Eröffnung „Gegner zuerst“ oder Merkmal Überfall): die vordere Reihe der Gegner steht
## ueberfall_vor_m näher, die hintere seitlich der Gruppe (FOES:seitlich, allein auf der Seite des Söldners)
static func start_punkt(mars: Mars, f: Mars.Fighter) -> Vector2:
	var S: Dictionary = w()["start_je_platz"]
	var allein: bool = mars.all.filter(func(x: Mars.Fighter) -> bool: return x.side == f.side and x.standing() and x.place.x == f.place.x).size() <= 1
	if f.side == "FOES" and f.place.x == 1 and ueberfall(mars):
		var k := "FOES:seitlich:%s" % (str(f.place.y) if not allein else ("0" if _soeldner_y(mars) < 0.0 else "1"))
		return Vector2(float(S[k][0]), float(S[k][1]))
	var k := "%s:%s:%s" % [f.side, "hinten" if f.place.x == 1 else "vorn", "allein" if allein else str(f.place.y)]
	var p := Vector2(float(S[k][0]), float(S[k][1]))
	if f.side == "FOES" and (ueberfall(mars) or bool(f.b.get("ueberfall", false))):
		p.x -= float(S["ueberfall_vor_m"])
	return p


## Überfall auf die Gruppe: Eröffnung „Gegner zuerst“ (Hinterhalt) oder ein Gegner mit Merkmal Überfall, der zuerst schlägt (Krogg)
static func ueberfall(mars: Mars) -> bool:
	if mars.opening == "AMBUSHED":
		return true
	return bool(mars._ueberfall().get("gegner_zuerst", false)) and mars.all.any(func(x: Mars.Fighter) -> bool: return x.side == "FOES" and bool(x.b.get("ueberfall", false)))


## Startblick: wer im Überfall seitlich steht, schaut zur Mitte der vorderen Reihe der Gruppe; sonst INF (Ebene: Gegner −x, Gruppe +x)
static func start_blick(mars: Mars, f: Mars.Fighter) -> float:
	if not (f.side == "FOES" and f.place.x == 1 and ueberfall(mars)):
		return INF
	var S: Dictionary = w()["start_je_platz"]
	var m := (Vector2(float(S["PARTY:vorn:0"][0]), float(S["PARTY:vorn:0"][1])) + Vector2(float(S["PARTY:vorn:1"][0]), float(S["PARTY:vorn:1"][1]))) * 0.5
	return (m - start_punkt(mars, f)).angle()


## y des Söldners an seinem Startpunkt (0 ohne Söldner)
static func _soeldner_y(mars: Mars) -> float:
	for x: Mars.Fighter in mars.all:
		if x.side == "PARTY" and x.standing() and x.id == "merc":
			return start_punkt(mars, x).y
	return 0.0


static func umriss(f: Mars.Fighter) -> float:
	if f.monster != null and bool(Brs.kennung(String(f.monster.get("koerper", f.monster.get("id", "")))).get("vierbeiner", false)):
		return float(w().get("umriss_vierbeiner", 0.45))
	return float(w().get("umriss_mensch", 0.3))


## 2170 Stufe 2 (Abstände A, Chef 01.12., 11:42; DESIGN-GEGNER.md 1 Punkte 1–8): die eine Ableitung von nah, mittel, fern und
## gebunden. Dieselbe Rechnung in tools/sim444/arena.py; tests/abstand_2170_code.gd vergleicht Zeile für Zeile mit
## tools/sim444/abstand_2170_paare.txt. Alle Zahlen aus werte.json „arena“ (Messung Stufe 1), keine im Code.
## Kapsel des Modells [key] (werte.json kapsel_je_art); eine Art mit Kits ohne Kit: Median je Maß über die Kits; {} unbekannt
static func kapsel_von(key: String) -> Dictionary:
	var ks := _kits("kapsel_je_art", key)
	if ks.is_empty():
		return {}
	return {"r": _median(ks.map(func(k: Dictionary) -> float: return float(k["r"]))), "laenge": _median(ks.map(func(k: Dictionary) -> float: return float(k["laenge"]))),
		"achse": String(ks[0]["achse"]), "vorn": _median(ks.map(func(k: Dictionary) -> float: return float(k["vorn"])))}


## Vorstoß B (Chef 10.12., 06:09): die Körperform des Modells [key] (werte.json arena.form_je_art, gemessen mit tests/mass_2188.gd
## FORMJ); ein Kit ohne eigene Form wie kit_wie, eine Art ohne Kit das erste Kit; {} ohne Messung
static func form_von(key: String) -> Dictionary:
	var je: Dictionary = w().get("form_je_art", {})
	var k := String(w().get("kit_wie", {}).get(key, key))
	if je.has(k):
		return je[k]
	var ks := je.keys().filter(func(x: String) -> bool: return x.begins_with(k + ":"))
	ks.sort()
	return {} if ks.is_empty() else je[ks[0]]


## (10) Chef 20.12., 17:11 (Hiebe, die keinen Kumpel treffen): das Modell eines Gegners mit seiner Ausrüstung („Goblin:helm“), wie das Bild
## sie je Nummer verteilt (arena.kit_je_nr, figur.gd _gob_kit; tests/schwung_2012.gd hält beide gleich); ohne Eintrag nur das Modell
static func kit_key(f: Mars.Fighter) -> String:
	var key := modell(f)
	var kits: Array = w().get("kit_je_nr", {}).get(key, [])
	return key if f.monster == null or kits.is_empty() else "%s:%s" % [key, kits[(maxi(f.nr, 1) - 1) % kits.size()]]


## 1000, Chef 21.12. (Fund 1): die Stelle in „Hieb“, an der das Modell [key] („Goblin:helm“) die Waffe oben hält, [von, bis] in s
## (ausholen.gd): wie gebaut (arena.ausholen_gebaut), sonst gemessen (arena.ausholen_je_art, tests/ausholen_mess.gd), ohne Messung
## arena.ausholen_ohne_messung
static func ausholen_von(key: String) -> Array:
	return w().get("ausholen_gebaut", {}).get(key, w().get("ausholen_je_art", {}).get(key, w().get("ausholen_ohne_messung", [])))


## die Form [form] des Modells [key] mit dem gemessenen Schwung seiner Hiebe (arena.schwung_je_art, tests/schwung_mess.gd): „schwung“ je Hieb
## {s, bahn}. Hat die Ausrüstung eine eigene Schlagform, gelten ihre Hiebe statt der einen Form der Art. Gemerkt: dasselbe Objekt je Form
static var _form_schwung := {}
static var _form_schutz := Mutex.new()     # das Bild (figur.gd) und die Regeln fragen aus zwei Fäden
static func form_schwung(key: String, form: Dictionary) -> Dictionary:
	var je: Dictionary = w().get("schwung_je_art", {}).get(key, {})
	if je.is_empty() or form.is_empty():
		return form
	var an: Dictionary = (form.get("angriffe", {}) as Dictionary).duplicate()
	var k := "%s|%s" % [key, ",".join(an.keys())]
	_form_schutz.lock()
	if not _form_schwung.has(k):
		var neu := form.duplicate()
		neu["schwung"] = {}
		for n: String in je:
			if (je[n] as Dictionary).has("spitze"):
				an[n] = (je[n] as Dictionary).duplicate()
				(an[n] as Dictionary).erase("bahn")
			if an.has(n):
				neu["schwung"][n] = _schwung_raum(je[n])
		neu["angriffe"] = an
		neu["arme"] = w().get("arme_je_art", {}).get(key, [])
		# Chef 21.12. (Schild zur Waffe): wie nah die Waffe im Bild je Hieb und Abwehr dem Schild des Ziels kommt (tests/schild_naehe_mess.gd)
		neu["schild_naehe"] = w().get("schild_naehe_je_art", {}).get(key, {})
		_form_schwung[k] = neu
	var erg: Dictionary = _form_schwung[k]
	_form_schutz.unlock()
	return erg


## die Bahn eines Hiebs fertig für die Rechnung: je Bild [s, Kapseln [Ende, Ende, r, Mitte, Halbmesser der Hüllkugel]] (x vor, y seit, z
## hoch) und „weit“, der größte Abstand der Waffe von seinem Punkt
static func _schwung_raum(h: Dictionary) -> Dictionary:
	var bahn := []
	var weit := 0.0
	for bild: Array in h["bahn"]:
		var ks := []
		for c: Array in bild.slice(1):
			var a := Vector3(c[0], c[1], c[2])
			var b := Vector3(c[3], c[4], c[5])
			ks.append([a, b, float(c[6]), 0.5 * (a + b), 0.5 * a.distance_to(b) + float(c[6])])
			weit = maxf(weit, maxf(Vector2(a.x, a.y).length(), Vector2(b.x, b.y).length()) + float(c[6]))
		bahn.append([float(bild[0]), ks])
	return {"s": float(h["s"]), "bahn": bahn, "weit": weit}


## Stoß (Chef 30.12.: „Wir berechnen in der Ebene und stellen es 3D dar … da gehören alle Waffen rein“): die Stoßregel der Waffe von
## [key] (werte.json arena.vorstoss.stoss; letzter Teil des Schlüssels wie waffen_stopp.json klinge_ab, also für jede Figur, die diese
## Waffe führt). {}: die Waffe stößt nicht, für sie bleibt alles, wie es ist
static func stoss_regel(key: String) -> Dictionary:
	var lk := key.to_lower()
	return ((w().get("vorstoss", {}) as Dictionary).get("stoss", {}) as Dictionary).get(lk.get_slice(":", lk.get_slice_count(":") - 1), {})


## Halbmesser der Knochen als Ziel eines Hiebs, am Netz gemessen (werte.json arena.ziel_dicke_je_art): [[Teil des Namens, m], …]
static func ziel_dicke(key: String) -> Array:
	return (w().get("ziel_dicke_je_art", {}) as Dictionary).get(key, [])


## die Schlagform einer Figur, wie die Ebene mit ihr rechnet
static func form_figur(f: Mars.Fighter) -> Dictionary:
	return form_schwung(kit_key(f), form_von(modell(f)))


## K1-038: die Form [form] des Modells [key], solange es zur Ansage [wirkung] eine andere Haltung zeigt (form „haltungen“, gemessen mit
## tests/mass_2188.gd: der Wolf hockt bei „POUNCE“): ihr Körper statt dem der Grundhaltung. Ohne Messung dieselbe Form. Gemerkt:
## dasselbe Objekt je Form (ebene.gd _form_merk)
static var _form_haltung := {}
static func form_haltung(key: String, form: Dictionary, wirkung: String) -> Dictionary:
	var h: Dictionary = (form.get("haltungen", {}) as Dictionary).get(wirkung, {})
	if h.is_empty():
		return form
	var k := "%s|%s" % [key, wirkung]
	_form_schutz.lock()
	if not _form_haltung.has(k):
		_form_haltung[k] = form.merged(h, true)
	var aus: Dictionary = _form_haltung[k]
	_form_schutz.unlock()
	return aus


const STICH_SCHILD_DATEI := "res://daten/stich_schild.json"
static var _stich_schild: Dictionary = {}
static var _stich_schild_geladen := false


## K1-014: datengetriebene Vorgaben fuer Stich mit Schwert und Rapier auch mit Schild
static func stich_schild_daten() -> Dictionary:
	if not _stich_schild_geladen and FileAccess.file_exists(STICH_SCHILD_DATEI):
		_stich_schild_geladen = true
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(STICH_SCHILD_DATEI))
		if j is Dictionary:
			_stich_schild = j
	return _stich_schild


## K1-014: die mit Schild erlaubten Stich-Bewegungen fuer [key] (leer fuer alle uebrigen Waffen)
static func stich_schild_erlaubt(key: String) -> Array:
	var sd := stich_schild_daten()
	if sd.is_empty():
		return []
	var lk := key.to_lower()
	var teil := lk.get_slice(":", lk.get_slice_count(":") - 1) if lk.contains(":") else lk
	if teil in (sd.get("waffen_stich", []) as Array) or teil in (sd.get("waffen_nur_stich", []) as Array):
		return sd.get("stiche", []) as Array
	return []


## Chef 20.12. („Ja, fang an“): die Form [form] (Modell [key]) für einen Helden oder Gefährten mit oder ohne Schild. Ohne Schild führt er
## die gekauften Einhand-Hiebe P1_ statt des selbst gebauten „Hieb“ und der Schwerthiebe des Schildsatzes SS_, mit Schild neben SS_
## für Schwert und Rapier auch die datengetriebenen Stiche aus daten/stich_schild.json (K1-014; nie „Hieb“, sobald SS_ da ist).
## Formen ohne P1_ (Stab, Bogen) bleiben, wie sie sind. Gemerkt je Modell: ebene.gd _form_merk erkennt die Form am selben Objekt
static var _form_hand := {}
static func form_hand(key: String, form: Dictionary, schild: bool) -> Dictionary:
	var an: Dictionary = form.get("angriffe", {})
	if not an.keys().any(func(n: String) -> bool: return n.begins_with("P1_")) or not stoss_regel(key).is_empty():     # wer stößt, hat nur Stöße gemessen
		return form
	var k := "%s|%s" % [key, schild]
	if not _form_hand.has(k):
		var neu := form.duplicate()
		var hat_ss: bool = an.keys().any(func(n: String) -> bool: return n.begins_with("SS_"))
		var st_erlaubt: Array = stich_schild_erlaubt(key) if schild else []
		neu["angriffe"] = {}
		for n: String in an:
			if ((not n.begins_with("P1_") or n in st_erlaubt) and (n != "Hieb" or not hat_ss)) if schild else (n != "Hieb" and not n.begins_with("SS_")):
				neu["angriffe"][n] = an[n]
		_form_hand[k] = neu
	return _form_hand[k]


## 2188.2 (b), Regelseite 3 (Chef 02.12., 12:55): die Nahangriffe des Modells [key] als Regelzahlen, je Angriff {name, reichweite
## (m ab der Vorderkante), form (linie, bogen), von, bis (Grad), treffer (anfang, ende)} aus angriffe_je_art und angriffsarten;
## reichweite_je_figur geht vor; ein Kit ohne eigene Form wie kit_wie. Eine Art ohne Kit (im Kampf unbekannt): ihre Tabellenzeile
## (angriffe_je_art Skelett, Wiedergänger); fehlt sie, das erste Kit
static func angriffe_von(key: String) -> Array:
	var A: Dictionary = w()
	var je: Dictionary = A["angriffe_je_art"]
	var k := key
	if not je.has(k):
		var ks := je.keys().filter(func(x: String) -> bool: return x.begins_with(key + ":"))
		ks.sort()
		if ks.is_empty():
			return []
		k = ks[0]
	var out := []
	for n: String in je[k]:
		var a: Dictionary = A["angriffsarten"][n].duplicate()
		a["name"] = n
		# 2188.4: je Kit eigene Zahl (Skelett:speer), sonst die der Art
		var rjf: Dictionary = A.get("reichweite_je_figur", {})
		var eig: Dictionary = rjf.get(k, rjf.get(k.split(":")[0] if not k.begins_with("held:") and not k.begins_with("soeldner:") else k, {}))
		if eig.has(n):
			a["reichweite"] = float(eig[n])
		out.append(a)
	return out


## Reichweite des Modells [key]: der weiteste Nahangriff (Regelzahl, angriffe_von; eine Art ohne Kit: ihre Tabellenzeile in
## angriffe_je_art, Sokrates 02.12., 22:20, kein Median); -1: keiner
static func reichweite_von(key: String) -> float:
	var m := -1.0
	for a: Dictionary in angriffe_von(key):
		m = maxf(m, float(a["reichweite"]))
	return m


## Weg je Zug in Schritten; [kerben] > 0: Kerbensystem an, freier Weg (weg_je_zug_schritte) und jede Kerbe außer einer bringt
## kerbe_weg_schritte; ohne Kerben weg_ohne_kerben_schritte (Regelseite 4); gebunden: 0
static func weg_schritte(tempo: String, kerben := 0, gebunden_ := false) -> int:
	if gebunden_:
		return 0
	if kerben <= 0:
		return int(w()["weg_ohne_kerben_schritte"][tempo])
	return int(w()["weg_je_zug_schritte"][tempo]) + int(w()["kerbe_weg_schritte"]) * maxi(0, kerben - 1)


## Punkt 2–4: das Wort aus Sicht der Figur mit Reichweite [reich] (-1: keine) und Weg [weg] Schritten bei Lücke [l]
static func wort(reich: float, weg: int, schritt: float, l: float) -> String:
	if reich >= 0.0 and l <= reich + GLEICH:
		return "nah"
	if reich >= 0.0 and weg > 0 and l <= reich + weg * schritt + GLEICH:
		return "mittel"
	return "fern"


## Punkt 8: Lücke zwischen den Kapseln von [kf] an [pf] und [kt] an [pt], jede zum anderen gewandt
static func luecke_kapsel(pf: Vector2, kf: Dictionary, pt: Vector2, kt: Dictionary) -> float:
	var u := (pt - pf).normalized()
	var a := _strecke(pf, u, kf)
	var b := _strecke(pt, -u, kt)
	return strecke_strecke(a[0], a[1], b[0], b[1]) - float(kf["r"]) - float(kt["r"])


## Modell einer Figur: Gegner ihre Art (werte.json kennungen; Kit im Kampf unbekannt: Median der Kits), Menschengestalt nach ihrer
## Waffe in der Hand (held:…:<waffe>, gezogene Zweitwaffe eingeschlossen; Held und Söldner gleich gemessen); "" ohne Messung
static func modell(f: Mars.Fighter) -> String:
	if f.monster != null:
		return String(Brs.kennung(String(f.monster.get("id", ""))).get("art", ""))
	var mw: Variant = f.weapon()
	var wid := "" if mw == null else str(mw.id)
	for k: String in w().get("kapsel_je_art", {}):
		if k.begins_with("held:") and k.ends_with(":" + wid):
			return k
	return ""


## Kapsel der Figur; ohne Messung Kreis aus umriss_mensch oder umriss_vierbeiner (Frage 2170, Waffe ohne Messung, etwa Faust)
static func kapsel_figur(f: Mars.Fighter) -> Dictionary:
	var k := kapsel_von(modell(f))
	if k.is_empty():
		var r := umriss(f)
		k = {"r": r, "laenge": 0.0, "achse": "kreis", "vorn": r}
	return k


## Reichweite der Figur (Regelzahl, weitester Nahangriff); Menschengestalt mit Waffe ohne Eintrag: Faust (angriffsarten)
static func reichweite(f: Mars.Fighter) -> float:
	var m := modell(f)
	if m == "":
		return float(w()["angriffsarten"]["Faust"]["reichweite"]) if f.monster == null else -1.0
	return reichweite_von(m)


## Punkt 5: gebunden (Griff, Netz, Liegen): kein Weg, bis man sich löst. Festgesaugter Egel: im MARS kein Zustand (Befund 2170)
static func gebunden(f: Mars.Fighter) -> bool:
	return f.gegriffen_von != "" or f.held or f.prone


## Tempo: Gegner nach werte.json kerbe tempo_gegner; Menschengestalt das Tempo des Helden (Frage 2170 a)
static func tempo(mars: Mars, f: Mars.Fighter) -> String:
	if f.monster != null:
		return Kerbe.tempo_gegner(String(Brs.kennung(String(f.monster.get("id", ""))).get("art", "")))
	var h: Mars.Fighter = f
	for x: Mars.Fighter in mars.all:
		if x.id == "hero":
			h = x
	return Kerbe.tempo_held(h.b)


## Kerben zu Zugbeginn, wenn das Kerbensystem an ist (Regel 1, 15), sonst 0
static func kerben(mars: Mars, f: Mars.Fighter) -> int:
	if not mars.kerbe:
		return 0
	return int(Kerbe.w()["held"]) if f.side == "PARTY" else Kerbe.gegner_kerben(f.boss())


static func luecke(mars: Mars, f: Mars.Fighter, t: Mars.Fighter) -> float:
	return luecke_kapsel(punkt(mars, f), kapsel_figur(f), punkt(mars, t), kapsel_figur(t))


## Punkt 1–5: nah, mittel oder fern aus Sicht von [f] (am Zug) auf [t]
static func abstand(mars: Mars, f: Mars.Fighter, t: Mars.Fighter) -> String:
	return wort(reichweite(f), weg_schritte(tempo(mars, f), kerben(mars, f), gebunden(f)), float(w()["schritt_m"]), luecke(mars, f, t))


## nah aus einer der zwei Sichten (einer erreicht den anderen): Rollenwechsel und Ungunst der Fernwaffe (wie bisher „nah, wer die
## eigene Reichweite erreicht oder in der des anderen steht“)
static func nah(mars: Mars, f: Mars.Fighter, t: Mars.Fighter) -> bool:
	return abstand(mars, f, t) == "nah" or abstand(mars, t, f) == "nah"


## Punkt 4: Bogen und Zauber wirken bis zur Schussweite; null: ohne Grenze (Frage 2170 b)
static func schuss_reicht(mars: Mars, f: Mars.Fighter, t: Mars.Fighter, schussweite: Variant = null) -> bool:
	return schussweite == null or luecke(mars, f, t) <= float(schussweite) + GLEICH


static func _kits(tab: String, key: String) -> Array:
	var t: Dictionary = w().get(tab, {})
	if t.has(key):
		return [t[key]]
	var ks := t.keys().filter(func(k: String) -> bool: return k.begins_with(key + ":"))
	ks.sort()
	return ks.map(func(k: String) -> Variant: return t[k])


static func _median(v: Array) -> float:
	var s := v.duplicate()
	s.sort()
	var n := s.size()
	return float(s[n / 2]) if n % 2 == 1 else (float(s[n / 2 - 1]) + float(s[n / 2])) / 2.0


static func _strecke(p: Vector2, u: Vector2, k: Dictionary) -> Array:
	var c := p + u * (float(k["vorn"]) - float(k["r"]))
	var l := float(k["laenge"])
	match String(k["achse"]):
		"laengs":
			return [c, c - u * l]
		"quer":
			var v := u.orthogonal()
			return [c + v * l / 2.0, c - v * l / 2.0]
	return [c, c]


## Versperren (Abschnitt 3, Strecken-Kreis-Prüfung): der Weg von [f] zu [t] ist frei, wenn kein anderer Stehender auf der Seite von
## [t] mit seinem Umriss näher als beide Umrisse an der Strecke steht
static func frei(mars: Mars, f: Mars.Fighter, t: Mars.Fighter) -> bool:
	var a := punkt(mars, f)
	var b := punkt(mars, t)
	for x: Mars.Fighter in mars.all:
		if x == f or x == t or x.side != t.side or not x.standing():
			continue
		var c := punkt(mars, x)
		if c.distance_to(Geometry2D.get_closest_point_to_segment(c, a, b)) < umriss(x) + umriss(f) - GLEICH:
			return false
	return true


## wen [f] erreicht: Schützen alle (Schüsse gehen über Wesen hinweg), sonst wer frei steht; leer nie, solange einer steht
static func erreichbar(mars: Mars, f: Mars.Fighter) -> Array:
	var alle: Array = mars.feinde(f)
	if f.ranged():
		return alle
	var r := alle.filter(func(t: Mars.Fighter) -> bool: return frei(mars, f, t))
	return r if not r.is_empty() else alle


static func _naechster(mars: Mars, f: Mars.Fighter, unter: Array) -> Mars.Fighter:
	var best: Mars.Fighter = null
	for t: Mars.Fighter in unter:
		if best == null or luecke(mars, f, t) < luecke(mars, f, best) - GLEICH:
			best = t
	return best


static func _wunde(t: Mars.Fighter) -> float:
	return float(t.hp) / maxf(float(t.max_hp), 1.0)


## Abschnitt 3: das Ziel von [f] zu Beginn seines Zugs; [vorher] die Kennung des bisherigen Ziels (Trägheit). Plan: null (die
## Reihenfolge des Bosses bleibt bis 1589.5 die heutige Wahl in mars.gd)
static func ziel(mars: Mars, f: Mars.Fighter, vorher := "") -> Mars.Fighter:
	var dw := denkweise(f)
	if dw == "" or dw == "Plan":
		return null
	var reach := erreichbar(mars, f)
	if reach.is_empty():
		return null
	var neu: Mars.Fighter = null
	match dw:
		"Instinkt":
			# „bei gleichem Abstand“ wörtlich (nur Rechengenauigkeit); eine Spanne für „gleich“ hat keine Quelle (Frage 1589.2)
			var n: Mars.Fighter = _naechster(mars, f, reach)
			var gleich := reach.filter(func(t: Mars.Fighter) -> bool: return luecke(mars, f, t) < luecke(mars, f, n) + GLEICH)
			neu = n
			for t: Mars.Fighter in gleich:
				if _wunde(t) < _wunde(neu) - GLEICH:
					neu = t
		"List":
			var want: Mars.Fighter = null
			for t: Mars.Fighter in mars.feinde(f):     # der Schwächste; bei gleichem Leben der weiter hinten
				if want == null or t.hp < want.hp or (t.hp == want.hp and luecke(mars, f, t) > luecke(mars, f, want)):
					want = t
			neu = want if want in reach else _naechster(mars, f, reach)
		_:
			neu = _naechster(mars, f, reach)
	var alt: Mars.Fighter = null
	for t: Mars.Fighter in reach:
		if t.id == vorher:
			alt = t
	if alt == null or alt == neu or _deutlich_besser(mars, f, dw, neu, alt):
		return neu
	return alt


static func _deutlich_besser(mars: Mars, f: Mars.Fighter, dw: String, neu: Mars.Fighter, alt: Mars.Fighter) -> bool:
	if luecke(mars, f, neu) <= luecke(mars, f, alt) - float(w().get("traegheit_m", 1.0)) + GLEICH:
		return true
	if dw == "List":
		return float(neu.hp) <= float(alt.hp) * (1.0 - float(w().get("traegheit_leben", 0.25))) + GLEICH
	return false


## Abschnitt 4 Rollenwechsel: wer zwei Rollen hat, nimmt die zweite, sobald sein Ziel nah ist oder im Netz hängt; mit „rudel_ab“
## (Riesenratte, Tabelle 9 „Nahkampf, zu dritt Rudel“) nach der Zahl seiner Art, die steht
static func rolle_jetzt(mars: Mars, f: Mars.Fighter, t: Mars.Fighter) -> String:
	var r := rollen(f)
	if r.is_empty():
		return ""
	var ab := int(_art(f).get("rudel_ab", 0))
	if ab > 0 and r.size() > 1:
		var id := String(f.monster.get("id", ""))
		var art: Array = mars.all.filter(func(x: Mars.Fighter) -> bool: return x.side == f.side and x.standing() and x.monster != null and String(x.monster.get("id", "")) == id)
		return String(r[1]) if art.size() >= ab else String(r[0])
	if r.size() > 1 and t != null and (t.held or nah(mars, f, t)):
		return String(r[1])
	return String(r[0])


## 1a: Ungunst (Punkte) für [f], der mit einer Fernwaffe ([fern_waffe]) auf [t] schießt, während ein Gegner nah steht
static func ungunst(mars: Mars, f: Mars.Fighter, t: Mars.Fighter, fern_waffe: bool) -> int:
	if not fern_waffe:
		return 0
	for x: Mars.Fighter in mars.feinde(f) + [t]:
		if x.standing() and nah(mars, f, x):
			return int(w().get("fern_nah_ungunst", -25))
	return 0


## Abschnitt 6: warum [f] jetzt flieht („rudel“, „grak“, „allein“, „ratte“) oder ""; Untote, Säureschnecke, Bosse nie
static func flucht_grund(mars: Mars, f: Mars.Fighter) -> String:
	if f.side != "FOES" or not f.standing() or f.monster == null or denkweise(f) in ["Stur", "Plan", ""] or f.boss():
		return ""
	var W := w()
	var id := String(f.monster.get("id", ""))
	var gegner: Array = mars.all.filter(func(x: Mars.Fighter) -> bool: return x.side == "FOES")
	if f.follows != "":
		var leit: Mars.Fighter = mars.find(f.follows)
		if leit != null and leit.hp <= 0:
			var rudel: Array = gegner.filter(func(x: Mars.Fighter) -> bool: return x == leit or x.follows == f.follows)
			var besiegt := rudel.filter(func(x: Mars.Fighter) -> bool: return x.hp <= 0).size()
			if float(besiegt) >= float(rudel.size()) * float(W.get("rudel_besiegt", 0.5)) - GLEICH:
				return "rudel"
	var gruppe := String(Brs.kennung(id).get("gruppe", ""))
	if gruppe == "Goblin" and gegner.any(func(x: Mars.Fighter) -> bool: return x.monster != null and String(x.monster.get("id", "")) == GRAK and x.hp <= 0):
		return "grak"
	var stehen: Array = gegner.filter(func(x: Mars.Fighter) -> bool: return x.standing())
	if gruppe in GOBLINS and stehen.size() == 1 and float(f.hp) < float(f.max_hp) * float(W.get("allein_leben", 0.25)) - GLEICH:
		return "allein"
	if id == RATTE and f.hp < f.max_hp and not stehen.any(func(x: Mars.Fighter) -> bool: return x != f and x.monster != null and String(x.monster.get("id", "")) == RATTE):
		return "ratte"
	return ""


# ---------------------------------------------------------------------------------------------------------------------------------
# 1589.4 Stufe 3 (DESIGN-GEGNER.md 5, 11.3; Antworten Sokrates 24.11., 19:10, F1–F5): die Wege der Figuren. figur.gd fragt hier
# und spielt nur ab. Rechnet in Metern am Boden (x, z der Welt oder a, b der Arena: beides ist eine Drehung, Abstände bleiben).
# Systemfrage (Entwurf 1589.4-wegregeln.md): gerade Strecke Punkt zu Punkt, geprüft wie Versperren (Strecken-Kreis); ist sie
# versperrt, wird nicht umgangen, sondern gewartet oder der Vordere macht Platz (F1; Reynolds GDC 1999 nur bei Umweg, den es nicht gibt).

const QUER_GRAD := 45.0      # F2: beim Gehen liegen Weg und Blick höchstens so weit auseinander (außer dem einzelnen Seitschritt, F4)
const SCHRAEG_GRAD := 35.0   # F3: schräg rückwärts absetzen (Annahme, Chef am Film)
## Abschnitt 5 Ausnahmen (Homer): Untote (Skelett, Wiedergänger, Grabhund) und Krogg setzen sich nicht ab
const STUR := ["skeleton", "zombie", "ghoul", Mars.KROGG]


## setzt sich die Art [id] nach dem Angriff ab?
static func setzt_ab(id: String) -> bool:
	return not id in STUR


## 1589.4 (Chef 25.11., 09:55: „der Umriss jeder Figur folgt ihrer Form“): Umriss als Kapsel [p, q, r] am Boden: Strecke p–q,
## Halbmesser r; ein Kreis ist eine Kapsel mit p = q. Abstand zweier Kapseln = Abstand Strecke zu Strecke minus beide Halbmesser
## (Ericson, Real-Time Collision Detection, 2005, 4.5 und 5.1.9; Godot CapsuleShape2D). Ein Weg ist eine Kapsel entlang der Strecke.
## Aus dem Kasten am Boden [groesse] (lange und kurze Seite): r = halbe kurze Seite, Länge = lang − kurz, Achse [achse] längs der
## langen Seite
static func kapsel(mitte: Vector2, achse: Vector2, laenge: float, r: float) -> Array:
	var h := achse.normalized() * 0.5 * maxf(laenge, 0.0)
	return [mitte - h, mitte + h, r]


static func strecke_strecke(p1: Vector2, q1: Vector2, p2: Vector2, q2: Vector2) -> float:
	if Geometry2D.segment_intersects_segment(p1, q1, p2, q2) != null:
		return 0.0
	return minf(minf(p1.distance_to(Geometry2D.get_closest_point_to_segment(p1, p2, q2)),
			q1.distance_to(Geometry2D.get_closest_point_to_segment(q1, p2, q2))),
			minf(p2.distance_to(Geometry2D.get_closest_point_to_segment(p2, p1, q1)),
			q2.distance_to(Geometry2D.get_closest_point_to_segment(q2, p1, q1))))


## Abstand der Ränder zweier Kapseln (negativ: sie stecken ineinander)
static func kapsel_abstand(k1: Array, k2: Array) -> float:
	return strecke_strecke(k1[0], k1[1], k2[0], k2[1]) - float(k1[2]) - float(k2[2])


## Abstand des Punkts [c] zur Strecke der Kapsel [k] (liegt c im Umriss: kleiner als k[2])
static func punkt_kapsel(c: Vector2, k: Array) -> float:
	return c.distance_to(Geometry2D.get_closest_point_to_segment(c, k[0], k[1]))


## die Kapsel des Wegs [a] → [b] einer Figur mit [laenge] und [r]: sie geht längs (vorwärts oder rückwärts), ihre Strecke ragt
## an beiden Enden um die halbe Länge hinaus
static func weg_kapsel(a: Vector2, b: Vector2, laenge: float, r: float) -> Array:
	var d := (b - a).normalized() if a.distance_to(b) > GLEICH else Vector2.ZERO
	return [a - d * 0.5 * laenge, b + d * 0.5 * laenge, r]


## F1: ist der Weg [a] → [b] einer Figur mit Kapsel [laenge], [r] frei? [andere]: Kapseln [p, q, r] der anderen Stehenden
## Steckt sie am Start schon in einem anderen, sperrt der nur einen Weg, der ihm noch näher kommt (heraus darf sie immer).
## [ende]: ihre Kapsel am Ziel (oder mehrere: Bisshaltung, dann Ruhe), wie sie dort steht (die Kapsel dreht mit; leer: nicht geprüft); auch sie darf
## keinem näher kommen, als sie ihm am Start steht
static func strecke_frei(a: Vector2, b: Vector2, laenge: float, r: float, andere: Array, ende := []) -> bool:
	var weg := weg_kapsel(a, b, laenge, r)
	var start := weg_kapsel(a, a + (b - a) * GLEICH, laenge, r) if a.distance_to(b) > GLEICH else weg
	for x: Array in andere:
		var vorher := kapsel_abstand(start, x)
		var nah := kapsel_abstand(weg, x)
		if nah < -GLEICH and nah < vorher - GLEICH:
			return false
		for e: Array in kapseln(ende):
			var am_ziel := kapsel_abstand(e, x)
			if am_ziel < -GLEICH and am_ziel < vorher - GLEICH:
				return false
	return true


## eine Kapsel [p, q, r] oder eine Liste von Kapseln als Liste
static func kapseln(x: Array) -> Array:
	return [] if x.is_empty() else ([x] if x[0] is Vector2 else x)


## eine Kapsel [k] um [v] verschoben
static func schieb(k: Array, v: Vector2) -> Array:
	return [(k[0] as Vector2) + v, (k[1] as Vector2) + v, k[2]]


## Abschnitt 5: geht ein Gegner den Weg [weg] rückwärts? Ja, wenn er vom Feind ([zum_feind]) wegführt: dann das Gesicht zum Feind
## (nie der Rücken, F7); sonst auf der Stelle zum Weg drehen und vorwärts
static func rueckwaerts(weg: Vector2, zum_feind: Vector2) -> bool:
	return zum_feind != Vector2.ZERO and weg.dot(zum_feind) < 0.0


## Blick (Einheitsvektor) beim Gehen des Wegs [weg]: vorwärts in Wegrichtung, rückwärts entgegen; so liegt kein Weg quer zum Blick
static func blick_beim_gehen(weg: Vector2, rueck: bool) -> Vector2:
	var d := weg.normalized() if weg.length() > GLEICH else Vector2.ZERO
	return -d if rueck else d


## Abschnitt 5: wohin sich [id] nach dem Angriff absetzt: von [von] bis [weit] Meter gerade rückwärts vom Ziel ([ziel]) weg, sonst
## schräg rückwärts (±SCHRAEG_GRAD), sonst halb so weit; [frei] (Callable(Vector2) -> bool) prüft einen Punkt. Stur: bleibt.
## Kein Platz frei: bleibt stehen ([von])
static func absetzen(von: Vector2, ziel: Vector2, weit: float, id: String, frei: Callable) -> Vector2:
	if not setzt_ab(id) or weit <= GLEICH:
		return von
	var weg := (von - ziel).normalized() if von.distance_to(ziel) > GLEICH else Vector2.DOWN
	for k: float in [1.0, 0.5]:
		for w: float in [0.0, SCHRAEG_GRAD, -SCHRAEG_GRAD]:
			var p := von + weg.rotated(deg_to_rad(w)) * weit * k
			if frei.call(p):
				return p
	return von


## 1526 (Abschnitt 5, Sokrates 24.11., 21:50 (b)): wer vorn für einen hinteren Platz macht, weicht nur so weit, dass der Nachrücker
## vorbeikommt, nicht ganz nach hinten (alt: auf den Platz des Nachrückers, die hintere Reihe 5–7 m zurück, Runde 31 s): er bleibt, wo
## er steht ([steht]); kommt der Nachrücker, tritt er beiseite (beiseite, figur.gd _gasse)
static func platz_machen(steht: Vector2) -> Vector2:
	return steht


## geradewegs heran (Chef 18.11., 14:33, Ratte quer): ein Bissplatz liegt höchstens so weit um das Ziel herum (Grad); Flieger
## ([flieger]) bis FLIEGER_GRAD (Sokrates 25.11., 15:26 zu Ü21: flatternd, „beißt und löst sich“)
const FLIEGER_GRAD := 90.0
## [am_schild]: am Schild vorbei bis BISS_SCHILD_GRAD (F10, Chef 25.11., 17:02: kein Biss daneben; alt 709 bis 60°), der Weg bleibt geradewegs
const BISS_SCHILD_GRAD := 60.0
static func bissplatz_winkel(w: float, flieger := false, am_schild := false) -> bool:
	return absf(w) <= (FLIEGER_GRAD if flieger else (BISS_SCHILD_GRAD if am_schild else QUER_GRAD))


## Abschnitt 5 „der hintere wartet seitlich, bis der Weg frei ist“: Punkt einen Seitschritt quer zum Weg [von] → [nach], so weit,
## dass der Weg des Entgegenkommenden ([nach] → [von]) an ihm vorbeigeht (eigener Halbmesser [r] plus der Halbmesser des Kommenden,
## aus [andere]); links, sonst rechts, wo der Platz frei ist; sonst [von]. [laenge]: eigene Kapsel
static func seitlich(von: Vector2, nach: Vector2, laenge: float, r: float, andere: Array) -> Vector2:
	var w := nach - von
	if w.length() < GLEICH:
		return von
	var r2 := r
	var kommt := []
	for x: Array in andere:
		if punkt_kapsel(nach, x) < float(x[2]) + r:
			r2 = r + float(x[2])
			kommt = schieb(x, von - ((x[0] as Vector2) + (x[1] as Vector2)) * 0.5)
	var quer := Vector2(-w.y, w.x).normalized()
	var start := kapsel(von, quer, laenge, r)
	# 2071 (tausch_1041 0,56 m < 0,60): steht der Kommende danach auf [von], muss auch der eigene gerade Weg von dort nach [nach] an
	# ihm vorbeigehen; der Seitschritt nur so weit wie dafür nötig (Halbierung)
	if not kommt.is_empty():
		var frei_nach := func(d: float) -> bool: return kapsel_abstand(weg_kapsel(von + quer * d, nach, laenge, r), kommt) >= 0.0
		var hi := r2 + w.length()
		if not frei_nach.call(r2) and frei_nach.call(hi):
			var lo := r2
			for i in 14:
				var m := 0.5 * (lo + hi)
				if frei_nach.call(m):
					hi = m
				else:
					lo = m
			r2 = hi + GLEICH
	for sg: float in [1.0, -1.0]:
		var p := von + quer * sg * r2
		if strecke_frei(von, p, laenge, r, andere.filter(func(x: Array) -> bool: return kapsel_abstand(start, x) >= -GLEICH)):
			return p
	return von


## F1 „der Vordere macht Platz“: wohin ein Stehender mit Kapsel [k] beiseite tritt, damit der Weg [a] → [b] (Kapsel [laenge_w],
## [r_w] des Gehenden) an ihm vorbeigeht: quer zur Strecke auf die Seite, auf der er schon steht, nur so weit, bis der Weg frei ist
## (Sokrates 24.11., 21:08: höchstens bis zum nächsten freien Platz; nie auf die andere Seite); sein eigener Weg frei gegen
## [andere] (strecke_frei, Länge [laenge], Halbmesser k[2]); gibt den Schritt zurück, sonst Null (der Gehende wartet).
## Untote und Krogg treten nicht beiseite ([id], Abschnitt 5: sie weichen nicht)
## [ende_bei] (Callable(Vector2) -> Array): seine Kapsel nach einem Schritt, zum Gegner gedreht (strecke_frei [ende])
static func beiseite(a: Vector2, b: Vector2, laenge_w: float, r_w: float, k: Array, laenge: float, andere: Array, id := "", ende_bei := Callable(), ziel_w := []) -> Vector2:
	var c: Vector2 = ((k[0] as Vector2) + (k[1] as Vector2)) * 0.5
	var w := b - a
	if w.length() < GLEICH or not setzt_ab(id):
		return Vector2.ZERO
	var quer := Vector2(-w.y, w.x).normalized()
	var ab := (c - Geometry2D.get_closest_point_to_segment(c, a, b)).dot(quer)
	var sg := 1.0 if ab >= 0.0 else -1.0
	var weg := weg_kapsel(a, b, laenge_w, r_w)
	# frei nach einem Schritt [x] quer: seine Kapsel (am neuen Platz zum Gegner gedreht, [ende_bei]) gegen den Weg des Gehenden und
	# gegen dessen Kapsel am Ziel ([ziel_w], z. B. in Bisshaltung)
	var frei := func(x: float) -> bool:
		var e: Array = ende_bei.call(quer * sg * x) if ende_bei.is_valid() else schieb(k, quer * sg * x)
		return kapsel_abstand(weg, e) >= 0.0 and kapseln(ziel_w).all(func(z: Array) -> bool: return kapsel_abstand(z, e) >= 0.0)
	# höchstens: der Rand der eigenen Strecke, der dem Weg am nächsten liegt, rückt bis Halbmesser beider vom Weg weg, plus beide Längen
	# (Drehen am neuen Platz, Kapsel am Ziel); nur so weit wie nötig (Halbierung)
	var innen := minf(((k[0] as Vector2) - a).dot(quer) * sg, ((k[1] as Vector2) - a).dot(quer) * sg)
	var hi := maxf(0.0, r_w + float(k[2]) + GLEICH - innen) + laenge_w + laenge
	if not frei.call(hi):
		return Vector2.ZERO
	var lo := 0.0
	for i in 14:
		var m := 0.5 * (lo + hi)
		if frei.call(m):
			hi = m
		else:
			lo = m
	var p := c + quer * sg * (hi + GLEICH)
	if strecke_frei(c, p, laenge, float(k[2]), andere, ende_bei.call(p - c) if ende_bei.is_valid() else []):
		return p - c
	return Vector2.ZERO


## geradewegs heran (Chef 18.11., 14:33): liegt der Weg von [von] zum Angriffsplatz [platz] höchstens QUER_GRAD neben der Richtung
## zum Ziel [ziel], am Anfang wie am Ende? (kurzer Weg unter [kurz] Metern zählt nicht)
## [am_schild]: nur am Anfang des Wegs, zuletzt schräg zum Bissplatz bis BISS_SCHILD_GRAD um das Ziel (Variante a, Alter Ego 25.11.,
## 20:21 in Vertretung, Chef 17:52; F10)
static func geradewegs(von: Vector2, platz: Vector2, ziel: Vector2, kurz := 0.15, am_schild := false) -> bool:
	var w := platz - von
	if w.length() < kurz:
		return true
	# am Anfang und am Ende des Wegs (dazwischen liegt der Winkel zwischen beiden): wer neben dem Ziel ankommt, liefe zuletzt quer
	return absf(rad_to_deg(w.angle_to(ziel - von))) <= QUER_GRAD and \
			(am_schild or platz.distance_to(ziel) < GLEICH or absf(rad_to_deg(w.angle_to(ziel - platz))) <= QUER_GRAD)


## 1589.4 Rudel (DESIGN-GEGNER.md 4 „Einer greift an, die anderen stellen sich um den Helden (Einkreisen, Flanke)“; Chef 26.11.,
## 10:29). Vorbild: „Battle Circle“ / Kung-Fu-Kreis (Envato Tuts+, „Battle Circle AI: Let Your Player Feel Like They're Fighting
## Lots of Enemies“, gamedev-13535, abgerufen 26.11.2026; Unity 2018 Artificial Intelligence Cookbook, Packt 2018, „Building a
## fighting circle“, nach Kingdoms of Amalur): Plätze im gleichen Abstand um das Ziel, einer greift an, die anderen warten auf
## ihrem Platz. Einfachste Form hier: jeder Wartende steht an seinem Angriffsplatz ([weit], Mitte zu Mitte, wo er nach dem Angriff
## steht) und hat eine eigene Gasse zum Ziel (Kapsel von dort bis zum Stand beim Biss, [nah]), die keine andere Kapsel ([andere])
## und keine Gasse eines anderen ([gassen]) berührt; so greift jeder geradewegs an, und keiner muss beiseite. Gesucht von der
## Richtung, aus der er kommt ([von]), abwechselnd links und rechts herum, nur ein Platz, zu dem sein Weg frei ist; ohne freie Gasse
## bleibt er, wo er ist ([von]).
## Gibt [Platz, Gasse] zurück.
const RUDEL_SUCHE_GRAD := 5.0     # Suchschritt um das Ziel, Rechengenauigkeit, keine Spielzahl
## [bleib]: steht er schon so nah am Angriffsplatz (Abstand zum Ziel höchstens so viel neben [weit]) und ist seine Gasse frei, bleibt er
## stehen (kein Zurechtrücken um wenige Zentimeter, wenn sich das Ziel dreht: der Rand des Ziels ändert sich mit Blick und Schild)
static func rudel_platz(ziel: Vector2, von: Vector2, weit: float, nah: float, laenge: float, r: float, andere: Array, gassen: Array, bleib := 0.0) -> Array:
	var d0 := (von - ziel).normalized() if von.distance_to(ziel) > GLEICH else Vector2.RIGHT
	# am Platz dreht er sich zum Ziel (Wolf 3 stand sonst quer, weil die Drehung den Nachbarn streifte, wolf_mess_438): der Kreis, den
	# seine Kapsel beim Drehen überstreicht, bleibt frei
	var dreh_frei := func(p: Vector2) -> bool:
		var k := kapsel(p, Vector2.RIGHT, 0.0, r + 0.5 * laenge)
		return (andere + gassen).all(func(x: Array) -> bool: return kapsel_abstand(k, x) >= -GLEICH)
	if absf(von.distance_to(ziel) - weit) <= bleib:
		var g0 := weg_kapsel(von, ziel + d0 * minf(nah, weit), laenge, r)
		if (andere + gassen).all(func(x: Array) -> bool: return kapsel_abstand(g0, x) >= -GLEICH) and dreh_frei.call(von):
			return [von, g0]
	var n := int(180.0 / RUDEL_SUCHE_GRAD)
	for k in n + 1:
		for sg: float in ([1.0] if k == 0 or k == n else [1.0, -1.0]):
			var d := d0.rotated(deg_to_rad(RUDEL_SUCHE_GRAD * k * sg))
			var platz := ziel + d * weit
			var gasse := weg_kapsel(platz, ziel + d * minf(nah, weit), laenge, r)
			var frei := true
			for x: Array in andere + gassen:
				if kapsel_abstand(gasse, x) < -GLEICH:
					frei = false
					break
			# und er kommt geradewegs hin (strecke_frei, F1), sonst bliebe er hinten stehen (_walk_home: Weg versperrt); die Gasse eines
			# Wartenden darf er dabei kreuzen, nur nicht dessen Körper (wege_15894 Ersatzratte RATS: Ratte 3 fand 8 m hinter dem Helden
			# sieben freie Plätze, jeder Weg kreuzte die Gasse von Ratte 1 oder 2, sie blieb hinten stehen)
			if frei and dreh_frei.call(platz) and strecke_frei(von, platz, laenge, r, andere):
				return [platz, gasse]
	return [von, []]
