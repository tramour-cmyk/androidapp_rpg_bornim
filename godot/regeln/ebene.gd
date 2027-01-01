# 2188.2 (DESIGN-GEGNER.md 11a Schritt 2, Regelseite docs/entwurf/2188-regelseite.md, Chef 02.12., 13:14): die Ebene rechnet allein.
# Je Figur Punkt (x, y in m, Ursprung Mitte, x zum Gegner), Blick (Winkel), Form (Kapsel aus kapsel_je_art, sonst Kreis), Höhe und
# Angriffe; Rand als Vieleck, Hindernisse als Formen (sperrt Weg, sperrt Schuss, gibt Deckung, Höhe). Jede Handlung geht Schritt für
# Schritt und prüft nach jedem Schritt Formen, Hindernisse und Rand; nach jedem Schritt ruft sie [bei_schritt] (Wachschuss: true
# unterbricht). Zufall nur aus dem Seed der Ebene. Alle Zahlen aus werte.json „arena“ (arena.gd w()), keine im Code. 3D liest ab (2188.5).
# Jede Handlung schreibt Zeilen „EBENE …“ in [protokoll] (Tafel tools/ebene_tafel_2188.py, Test tests/ebene_2188.gd).
extends RefCounted

const Arena = preload("res://regeln/arena.gd")
const Brs = preload("res://regeln/brs.gd")
const Weg = preload("res://regeln/weg.gd")
const GLEICH := 0.001     # Rechengenauigkeit, keine Spielzahl
const SUCHE_GRAD := 10.0     # Suchschritt um das Ziel und beim Ausweichen, Rechengenauigkeit
const AUSWEICH_GRAD := [0.0, 20.0, -20.0, 40.0, -40.0, 60.0, -60.0, 80.0, -80.0]


class Figur:
	var id: String
	var seite: String     # PARTY, FOES
	var modell: String     # Schlüssel wie kapsel_je_art
	var kit := ""     # optionaler Kit-Schlüssel wie "Goblin:kappe" für Waffenregeln
	var p := Vector2.ZERO
	var blick := 0.0     # Winkel in der Ebene (rad), 0 = +x
	var k := {}     # r, laenge, achse, vorn
	var hoehe_ziel := -1.0     # Größe beim Treffen: Höhe als Ziel (Held und Gefährten nach ihrem Volk), -1: hoehe
	var form := {}     # Vorstoß B: Körperform (werte.json arena.form_je_art): koerper, kampf/abwehr {schild, waffe}, angriffe
	var hoehe := 1.75
	var angriffe: Array = []     # arena.gd angriffe_von
	var fern := -1.0     # Schussweite, -1 keine
	var tempo := "normal"
	var setzt_ab := true
	var fort := false
	var denkweise := ""     # 2188.4 (DESIGN-GEGNER.md 5): Instinkt, List, Stur, Plan; Gruppe ""


var figuren: Array = []
var _liste_schutz := Mutex.new()     # Fund 5 Berta (09.12.): _sync tauscht figuren im Faden der Regeln, finde liest im Bild
var hindernisse: Array = []     # {"p": Vector2, "r": float} oder {"vieleck": PackedVector2Array}, dazu weg, schuss, deckung, hoehe
var rand := PackedVector2Array()
## Raum und Flucht Schritt 3 (R4): Kennung des Kampforts („wald:teich“, regeln/kampforte.json; "" = Rechteck rand_m, ganz Ausgang) und
## die Kanten des Rands, die Ausgang sind (Kante i: rand[i] bis rand[i + 1]); die übrigen Kanten sind Wand, auch für den Fliehenden
var ort := ""
var ausgaenge: Array = []
var rng := RandomNumberGenerator.new()
var protokoll: Array = []
var fall := ""
var bei_schritt := Callable()     # (Figur, Vector2) -> bool: true unterbricht (Wachschuss)
## 2188.4 (Chef 05.12.: 3D spielt nur ab): je Figur die Schritte seit dem letzten Abholen im Kampf, [{h: Handlung, p: Punkt, b: Blick}];
## mars.gd gibt sie mit jeder Meldung ans Bild (wege_nehmen), das sie der Reihe nach abspielt
var wege := {}
## Klemmen-Speicher je Zug und Figur (_klemme_zurueck, Osnabrück B): verhindert Pendeln über mehrere feld()-Aufrufe eines Zugs
var _klemme_zahl: Dictionary = {}
var _klemme_besucht: Dictionary = {}
## K1-132 (Chef 01.01., 16:27): Gegner, die feststeckten und einen Weg für ihre ganze Form gehen (_formweg_gehen), bis sie am Platz sind
var _formweg := {}          # Gegner → [Punkt des Ziels, übrige Lagen [Punkt, Blick]]
var _formweg_ohne := {}     # Gegner → Lage aller Figuren, in der es keinen solchen Weg gab (nicht jeden Zug neu suchen)


## Klemmen-Speicher für den neuen Zug von [id] (leer: alle Figuren) leeren
func klemme_reset(id: String = "") -> void:
	if id == "":
		_klemme_zahl.clear()
		_klemme_besucht.clear()
	else:
		_klemme_zahl.erase(id)
		_klemme_besucht.erase(id)


func _klemme_schon_besucht(id: String, p: Vector2) -> bool:
	if not _klemme_besucht.has(id):
		return false
	var liste: Array = _klemme_besucht[id]
	for q_v: Variant in liste:
		if p.distance_to(q_v as Vector2) < 0.05:
			return true
	return false


func _init(seed_ := 1) -> void:
	rng.seed = seed_
	ort_setzen("")


static func W() -> Dictionary:
	return Arena.w()


# --------------------------------------------------------------------------------------------------------------- Kampfort

static var _orte := {}
static var _ort_regeln := {}
## Daten der Kampforte (regeln/kampforte.json „orte“): je Kennung Rand (Vieleck in m), Ausgänge (Kanten), Hindernisse
static func orte() -> Dictionary:
	if _orte.is_empty():
		var roh: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://regeln/kampforte.json"))
		if roh is Dictionary and (roh as Dictionary).get("orte") is Dictionary:
			_orte = roh["orte"]
			_ort_regeln = roh.get("regeln", {})
	return _orte


## Schalter und Zahlen zu den Kampforten (kampforte.json „regeln“)
static func ort_regeln() -> Dictionary:
	orte()
	return _ort_regeln


static func _punkte(liste: Array) -> PackedVector2Array:
	var v := PackedVector2Array()
	for q: Array in liste:
		v.append(Vector2(float(q[0]), float(q[1])))
	return v


## Rand, Ausgänge und Hindernisse des Kampforts [kennung] setzen (R4, R5); unbekannt oder "": das Rechteck rand_m, ganz Ausgang, ohne
## Hindernisse (wie bisher). Gibt true, wenn der Ort Daten hat
func ort_setzen(kennung: String) -> bool:
	var O: Dictionary = orte().get(kennung, {})
	hindernisse = []
	ausgaenge = []
	ort = ""
	var rm: Array = Arena.w()["rand_m"]
	var bx := float(rm[0]) / 2.0
	var by := float(rm[1]) / 2.0
	rand = PackedVector2Array([Vector2(-bx, -by), Vector2(bx, -by), Vector2(bx, by), Vector2(-bx, by)])
	if O.is_empty():
		return false
	ort = kennung
	rand = _punkte(O["rand"])
	for i: Variant in O["ausgaenge"]:
		ausgaenge.append(int(i))
	for h: Dictionary in O.get("hindernisse", []):
		var x := h.duplicate()
		if x.has("vieleck"):
			x["vieleck"] = _punkte(h["vieleck"])
		else:
			x["p"] = Vector2(float(h["p"][0]), float(h["p"][1]))
		if not bool(ort_regeln().get("schuss_deckung", false)):     # Schritt 5 schaltet ein: bis dahin sperren Hindernisse nur den Weg
			x["schuss"] = false
			x["deckung"] = false
		hindernisse.append(x)
	return true


## Kante [i] des Rands ist Ausgang (ohne Ort: jede, R4)
func ist_ausgang(i: int) -> bool:
	return ort == "" or i in ausgaenge


## die Wände [[a, b], …]: für den Fliehenden nur die Kanten, die kein Ausgang sind; sonst der ganze Rand (R2)
func waende(fuer_flucht: bool) -> Array:
	var aus := []
	for i in rand.size():
		if not fuer_flucht or not ist_ausgang(i):
			aus.append([rand[i], rand[(i + 1) % rand.size()]])
	return aus


## die Ausgänge als Strecken [[a, b], …]
func ausgang_strecken() -> Array:
	var aus := []
	for i in rand.size():
		if ist_ausgang(i):
			aus.append([rand[i], rand[(i + 1) % rand.size()]])
	return aus


## gibt es hier etwas, um das ein Weg herumführen muss (Hindernis oder vermessener Rand)? Sonst gilt das Gehen wie bisher
func hat_raum() -> bool:
	return ort != "" or not hindernisse.is_empty()


## halbe Breite von [f] beim Gehen (Blick in Wegrichtung): der Halbmesser, bei querer Kapsel dazu die halbe Länge
func breite(f: Figur) -> float:
	return float(f.k["r"]) + (float(f.k["laenge"]) * 0.5 if String(f.k["achse"]) == "quer" else 0.0)


## Kreis, in den die Form in jeder Drehung passt (lange Figuren: für den Weg, wenn der schmale am Drehen scheitert)
func umkreis(f: Figur) -> float:
	return float(f.k["r"]) + float(f.k["laenge"]) * 0.5


## was [f] den Weg sperrt: Hindernisse mit „sperrt Weg“ und die anderen stehenden Figuren (durch Feinde kein Weg, Verbündete nie
## ineinander; Regelseite 2188 Abschnitt 5), außer [ohne]
func sperren(f: Figur, ohne := [], mit_figuren := true) -> Array:
	var aus := []
	for h: Dictionary in hindernisse:
		if bool(h.get("weg", true)) and not _ueberfliegt(f, h):
			aus.append(h)
	if mit_figuren:
		for x: Figur in figuren:
			if x != f and not x.fort and not x in ohne:
				aus.append({"kapsel": kapsel(x)})
	return aus


## kürzester freier Weg von [f] nach [ziel] (Punkte nach dem eigenen bis zum Ziel; leer: kein Weg), um Hindernisse und Figuren
## außer [ohne]
func weg_zum(f: Figur, ziel: Vector2, ohne := []) -> PackedVector2Array:
	return Weg.suche(f.p, PackedVector2Array([ziel]), breite(f), rand, sperren(f, ohne), waende(false))


## kürzester freier Weg von [f] hinaus durch einen Ausgang (letzter Punkt hinter dem Ausgang; leer: kein Weg, Sackgasse)
func weg_hinaus(f: Figur, weit := false) -> PackedVector2Array:
	var r := umkreis(f) if weit else breite(f)
	return Weg.suche(f.p, Weg.ausgang_ziele(r, rand, ausgang_strecken()), r, rand, sperren(f), waende(true), true)


## R3: steht [f] in der Sackgasse (kein freier Weg zu einem Ausgang)? Für die Warnung vor dem Bestätigen (Schritt 4)
func sackgasse(f: Figur) -> bool:
	return weg_hinaus(f).is_empty()


## (6) Draufsicht (Raum und Flucht Schritt 4): [f] stünde an [p] in der Sackgasse? Wie sackgasse, nur vom Geisterplatz aus
func sackgasse_bei(f: Figur, p: Vector2) -> bool:
	var r := breite(f)
	return Weg.suche(p, Weg.ausgang_ziele(r, rand, ausgang_strecken()), r, rand, sperren(f), waende(true), true).is_empty()


## der nächste Punkt zu [f].p, an dem [f] (mit seinem Blick) frei und im Rand steht: der eigene, sonst in Ringen von 0,1 m bis
## [weit] m (16 Richtungen, die erste freie, von der ein Weg zu einem Ausgang führt); Vector2.INF: keiner
const PLATZ_RING_M := 0.1     # Rechengenauigkeit der Platzsuche (Ringabstand, Richtungen je Ring), keine Spielzahl
const PLATZ_RICHTUNGEN := 16
func freier_platz(f: Figur, weit := -1.0) -> Vector2:
	if weit < 0.0:
		weit = float(ort_regeln().get("aufstellen_weit_m", 0.0))
	var p0 := f.p
	var aus := Vector2.INF
	for ring in range(0, int(weit / PLATZ_RING_M) + 1):
		for i in (PLATZ_RICHTUNGEN if ring > 0 else 1):
			var q := p0 + Vector2.from_angle(TAU * i / float(PLATZ_RICHTUNGEN)) * (ring * PLATZ_RING_M)
			var k := kapsel_bei(f, q, f.blick)
			if frei_fuer(f, k) and im_rand(k) and _angebunden(f, q):
				aus = q
				break
		if aus != Vector2.INF:
			break
	return aus


## führt von [q] ein Weg für [f] zu einem Ausgang (ohne die Figuren zu zählen)? Sonst läge der Platz in einer Nische der Kulisse
func _angebunden(f: Figur, q: Vector2) -> bool:
	if ort == "":
		return true
	var r := breite(f)
	return not Weg.suche(q, Weg.ausgang_ziele(r, rand, ausgang_strecken()), r, rand, sperren(f, [], false), waende(true), true).is_empty()


## Schritt 3: Startaufstellung am vermessenen Kampfort. Wer auf seinem Startplatz (werte.json start_je_platz) in der Kulisse, in der
## Wand oder in einem anderen stünde (Überfall seitlich am Waldrand, enger Gang, große Gegner), rückt auf den nächsten freien Platz;
## die Gruppe zuerst. Schreibt mars.arena_punkte; gibt Kennung → Weg in m der Verschobenen zurück
func aufstellen_am_ort() -> Dictionary:
	var aus := {}
	if ort == "" or mars == null:
		return aus
	_sync()
	var reihe := figuren.duplicate()
	reihe.sort_custom(func(a: Figur, b: Figur) -> bool: return a.seite == "PARTY" and b.seite != "PARTY")
	for f: Figur in reihe:
		var q := freier_platz(f)
		if q != Vector2.INF and q.distance_to(f.p) > GLEICH:
			aus[f.id] = q.distance_to(f.p)
			f.p = q
			mars.punkte_setzen({f.id: q})
	return aus


## liegt die Kapsel [k] frei von den Wänden (für den Fliehenden: Kanten, die kein Ausgang sind)?
func wand_frei(k: Array) -> bool:
	for w: Array in waende(true):
		if Arena.strecke_strecke(k[0], k[1], w[0], w[1]) < float(k[2]) - GLEICH:
			return false
	return true


## ist die Kapsel [k] hinaus: ihre Mitte außerhalb des Rands oder sie reicht an einen Ausgang?
func hinaus(p: Vector2, k: Array) -> bool:
	if not Geometry2D.is_point_in_polygon(p, rand):
		return true
	for g: Array in ausgang_strecken():
		if Arena.strecke_strecke(k[0], k[1], g[0], g[1]) < float(k[2]) - GLEICH:
			return true
	return false


## Figur aus dem Modell [key] (kapsel_je_art; Kit ohne eigene Form wie kit_wie; Art mit Kits ohne Kit: arena.gd kapsel_von)
## [liste]: dahin statt in figuren (_sync baut im Faden eine neue Liste, Fund 5 Berta 09.12.)
func neu(id: String, seite: String, key: String, p: Vector2, blick := INF, liste: Variant = null) -> Figur:
	var A := W()
	var f := Figur.new()
	f.id = id
	f.seite = seite
	f.modell = key
	var form_key := String(A.get("kit_wie", {}).get(key, key))
	f.k = Arena.kapsel_von(form_key)
	if f.k.is_empty():
		f.k = {"r": float(A["umriss_mensch"]), "laenge": 0.0, "achse": "kreis", "vorn": float(A["umriss_mensch"])}
	if key.begins_with("held:") or key.begins_with("soeldner:"):
		f.hoehe = float(A["hoehe_volk"]["Mensch"])
	else:
		f.hoehe = float(A["hoehe_je_art"].get(form_key, A["hoehe_je_art"].get(_erstes_kit(A["hoehe_je_art"], form_key), 1.0)))
	f.form = Arena.form_von(key)
	f.angriffe = Arena.angriffe_von(key)
	var fk: Variant = A["fern_je_art"].get(key, A["fern_je_art"].get(key.split(":")[0], null))
	f.fern = -1.0 if fk == null else float(A["schussweite_je"][fk])
	var art := key.split(":")[0]
	if not key.begins_with("held:") and not key.begins_with("soeldner:"):
		f.tempo = String(Brs.lade()["kerbe"]["tempo_gegner"].get(art, "normal"))
		f.setzt_ab = not art in _stur_arten()
	f.p = p
	f.blick = blick if blick != INF else (0.0 if seite == "PARTY" else PI)
	(figuren if liste == null else liste as Array).append(f)
	return f


static func _erstes_kit(t: Dictionary, key: String) -> String:
	var ks := t.keys().filter(func(x: String) -> bool: return x.begins_with(key + ":"))
	ks.sort()
	return "" if ks.is_empty() else String(ks[0])


## Arten, die sich nicht absetzen (arena.gd STUR über werte.json kennungen)
static func _stur_arten() -> Array:
	var out := []
	for id: String in Arena.STUR:
		out.append(String(Brs.kennung(id).get("art", "")))
	return out


## Startaufstellung (Vorschlag start_je_platz): schneidet die Form von [f] am Startpunkt eine andere, rückt sie in Stufen von 0,1 m
## von der Mitte weg (Gegner nach +x, Gruppe nach −x), bis sie frei ist; gibt die Verschiebung in m zurück
func aufstellen(f: Figur) -> float:
	var weg := 0.0
	var sg := 1.0 if f.seite == "FOES" else -1.0
	while not frei_fuer(f, kapsel(f)) and weg < 3.0:
		f.p.x += sg * 0.1
		weg += 0.1
	return weg


func finde(id: String) -> Figur:
	_liste_schutz.lock()
	var liste := figuren     # eigener Verweis: ein Tausch in _sync lässt diese Liste unberührt
	_liste_schutz.unlock()
	for f: Figur in liste:
		if f.id == id:
			return f
	return null


# --------------------------------------------------------------------------------------------------------------- Formen

## Kapsel [p, q, r] der Figur [f] an [p] mit Blick [b]: Vorderkante in Blickrichtung (Regelseite 2)
static func kapsel_bei(f: Figur, p: Vector2, b: float) -> Array:
	var u := Vector2.from_angle(b)
	var r := float(f.k["r"])
	var c := p + u * (float(f.k["vorn"]) - r)
	var l := float(f.k["laenge"])
	match String(f.k["achse"]):
		"laengs":
			return [c, c - u * l, r]
		"quer":
			var v := u.orthogonal()
			return [c + v * l / 2.0, c - v * l / 2.0, r]
	return [c, c, r]


static func kapsel(f: Figur) -> Array:
	return kapsel_bei(f, f.p, f.blick)


## Konrad 14.12. (wege_15894 BATS „durch“: Held im Bild 163° anders gedreht als sein Blick in den Regeln, sein Umriss mit dem Schild
## vorn lag in der Ebene auf der anderen Seite; die Fledermaus stand mit der Körpermitte im gezeigten Umriss): die Kapsel von [x], wie
## das Bild sie zeigt (Held und Gefährten zum nächsten Feind, _bild_blick); für den Platz am Ziel (platz_finden, angriffsplatz)
func kapsel_gezeigt(x: Figur) -> Array:
	return kapsel_bei(x, x.p, _bild_blick(x))


func _hindernis_abstand(k: Array, h: Dictionary) -> float:
	if h.has("vieleck"):
		var v: PackedVector2Array = h["vieleck"]
		if Geometry2D.is_point_in_polygon(k[0], v):
			return -1.0
		var m := INF
		for i in v.size():
			m = minf(m, Arena.strecke_strecke(k[0], k[1], v[i], v[(i + 1) % v.size()]))
		return m - float(k[2])
	return Arena.kapsel_abstand(k, [h["p"], h["p"], float(h["r"])])


## ist die Kapsel [k] von [f] frei von anderen Figuren und Hindernissen, die den Weg sperren? [ohne]: Figuren, die nicht zählen
func frei_fuer(f: Figur, k: Array, ohne := []) -> bool:
	for x: Figur in figuren:
		if x == f or x.fort or x in ohne:
			continue
		if Arena.kapsel_abstand(k, kapsel(x)) < -GLEICH:
			return false
	for h: Dictionary in hindernisse:
		if bool(h.get("weg", true)) and not _ueberfliegt(f, h) and _hindernis_abstand(k, h) < -GLEICH:
			return false
	return true


## liegt die Kapsel [k] ganz im Rand?
func im_rand(k: Array) -> bool:
	for q: Vector2 in [k[0], k[1]]:
		if not Geometry2D.is_point_in_polygon(q, rand):
			return false
		for i in rand.size():
			var a := rand[i]
			var b := rand[(i + 1) % rand.size()]
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)) < float(k[2]) - GLEICH:
				return false
	return true


## Stellung [p], [b] erlaubt: frei und (außer auf der Flucht) im Rand; der Übergang von der jetzigen Stellung in Zwischenstufen frei
## (durch Feinde kein Weg, Verbündete nie ineinander)
func stellung_frei(f: Figur, p: Vector2, b: float, flucht := false) -> bool:
	for i in range(1, 5):
		var t := float(i) / 4.0
		var k := kapsel_bei(f, f.p.lerp(p, t), lerp_angle(f.blick, b, t))
		if not frei_fuer(f, k):
			return false
		if not flucht and not im_rand(k):
			return false
		if flucht and ort != "" and not wand_frei(k):     # Schritt 3: auch der Fliehende geht nicht durch die Wand, nur durch Ausgänge
			return false
	return true


# --------------------------------------------------------------------------------------------------------------- Angriff

## Regelseite 3: trifft der Angriff [a] von [f] (an seiner Stellung) das Ziel [t]? Linie: gerade nach vorn ab der Vorderkante bis zur
## Reichweite, das erste Ziel auf der Linie; Bogen von–bis: Strahlen um die Blickrichtung, Halbmesser Vorderkante + Reichweite
## (Anfang und Ende entscheiden nur den Zeitpunkt, mehrere Ziele regeln die Flächenangriffe später)
func trifft(f: Figur, a: Dictionary, t: Figur) -> bool:
	var u := Vector2.from_angle(f.blick)
	var kt := kapsel(t)
	var vorn := f.p + u * float(f.k["vorn"])
	if String(a["form"]) == "linie":
		var ende := vorn + u * float(a["reichweite"])
		if Arena.strecke_strecke(vorn, ende, kt[0], kt[1]) > float(kt[2]) + GLEICH:
			return false
		var bis_t := _treffpunkt_abstand(vorn, ende, kt)
		for x: Figur in figuren:     # das erste Ziel auf der Linie
			if x != f and x != t and not x.fort:
				var kx := kapsel(x)
				if Arena.strecke_strecke(vorn, ende, kx[0], kx[1]) <= float(kx[2]) and _treffpunkt_abstand(vorn, ende, kx) < bis_t - GLEICH:
					return false
		return true
	var halb := float(f.k["vorn"]) + float(a["reichweite"])
	var g := float(a["von"])
	while g <= float(a["bis"]) + GLEICH:
		var e := f.p + u.rotated(deg_to_rad(g)) * halb
		if Arena.strecke_strecke(f.p, e, kt[0], kt[1]) <= float(kt[2]) + GLEICH:
			return true
		g += 5.0
	return false


## wie weit entlang [a]→[b] die Kapsel [k] zuerst berührt wird (Halbierung)
static func _treffpunkt_abstand(a: Vector2, b: Vector2, k: Array) -> float:
	var lo := 0.0
	var hi := 1.0
	for i in 14:
		var m := 0.5 * (lo + hi)
		if Arena.strecke_strecke(a, a.lerp(b, m), k[0], k[1]) <= float(k[2]):
			hi = m
		else:
			lo = m
	return hi * a.distance_to(b)


## der Angriff mit der größten Reichweite; {} ohne Nahangriff
static func bester(f: Figur) -> Dictionary:
	var best := {}
	for a: Dictionary in f.angriffe:
		if best.is_empty() or float(a["reichweite"]) > float(best["reichweite"]):
			best = a
	return best


## Lücke von der Vorderkante in Blickrichtung zur Form von [t] (für die Prüfung „Treffer mit Lücke ≤ Reichweite“)
func luecke_vorn(f: Figur, t: Figur) -> float:
	var vorn := f.p + Vector2.from_angle(f.blick) * float(f.k["vorn"])
	return Arena.punkt_kapsel(vorn, kapsel(t)) - float(kapsel(t)[2])


# --------------------------------------------------------------------------------------------------------------- Schritte

var _aufnahme: Variant = null     # (5a) Fluchtplan: statt zu protokollieren nimmt _log die Schritte auf ({h, p, b, id})
func _log(handlung: String, f: Figur, zusatz := "") -> void:
	if _aufnahme != null:
		(_aufnahme as Array).append({"h": handlung, "p": f.p, "b": f.blick, "id": f.id})
		return
	var t := "EBENE fall=%s handlung=%s figur=%s modell=%s seite=%s x=%.2f y=%.2f blick=%d r=%.2f laenge=%.2f achse=%s vorn=%.2f reich=%.2f form=%s von=%d bis=%d" % [
		fall, handlung, f.id, f.modell.replace(" ", "_"), f.seite, f.p.x, f.p.y, roundi(rad_to_deg(f.blick)), float(f.k["r"]), float(f.k["laenge"]),
		f.k["achse"], float(f.k["vorn"]), float(bester(f).get("reichweite", -1.0)), bester(f).get("form", "-"), int(bester(f).get("von", 0)),
		int(bester(f).get("bis", 0))]
	protokoll.append(t + ("" if zusatz == "" else " " + zusatz))
	if fall == "kampf" and handlung != "start":
		if not wege.has(f.id):
			wege[f.id] = []
		wege[f.id].append({"h": handlung, "p": f.p, "b": f.blick})


## 2.3 (Chef 09.12., 17:56): der Blick jeder Figur jetzt (mars.gd _say schreibt ihn in die Meldung). Alle (seit Schritt 4 auch die Gegner) schauen in
## Ruhe zum nächsten stehenden Feind, Gegner mit Ansage zu deren Ziel (zuwende_ziel) (2179; vorher wählte das Bild: figur.gd _partei_blick); ihr Blick in den Regeln (Figur.blick: Weg,
## Angriff) bleibt davon frei, sonst kostete die Drehung zurück zum Weg Schritte (testmenue_555, kerbe_arena_2152 Regel 17)
var blicke_gesperrt: Array[String] = []     # 1072: Gegner, deren Blick nach Regel 438 nicht frei zum Ziel gedreht werden konnte
func blicke_jetzt(uebernehmen := false) -> Dictionary:
	var b := {}
	blicke_gesperrt.clear()
	_liste_schutz.lock()
	for f: Figur in figuren:
		b[f.id] = f.blick
		# Schritt 4 (Chef 14.12., 15:00 „die Ebene berechnet das“): auch Gegner (mit Ansage zu deren Ziel, zuwende_ziel)
		# VORRANG 3 (Testbuild 333): Held und Gefaehrten schauen nach einem feindlichen Angriff zum aktuellen Angreifer (nicht Gegner, dreh_1072/2065)
		var nf: Figur = zuwende_ziel(f) if f.seite != "PARTY" else _angreifer_ziel(f)     # Charlotte 15.12. (dreh_1072/2065): Gegner zum Ziel der Ansage
		if nf == null:
			nf = _naechster_am_rand(f)
		if nf != null:
			b[f.id] = (nf.p - f.p).angle()
			# Schritt 4 (Sokrates 14.12., 15:58: „Drehprüfung in die Ebene“): ein Gegner dreht in Ruhe nur so weit, wie sein Körper
			# frei bleibt (Figuren, Hindernisse, Rand); vorher prüfte das Bild (figur.gd _face_sanft) und hielt ihn ohne Ebene fest
			if f.seite != "PARTY" and not stellung_frei(f, f.p, b[f.id]):
				blicke_gesperrt.append(f.id)
				var bt := f.blick
				for n in range(1, 9):
					var bn := lerp_angle(f.blick, float(b[f.id]), n / 8.0)
					var kn := kapsel_bei(f, f.p, bn)
					if not (frei_fuer(f, kn) and im_rand(kn)):
						break
					bt = bn
				b[f.id] = bt
			# Konrad 14.12. (wolf_mess_438 „Wolf in Wolf“): ein Gegner rechnet ab der Meldung mit dem Blick, den das Bild zeigt; vorher
			# rechnete die Ebene Vorstoß und Plätze mit einem anderen Blick als dem gezeigten [uebernehmen]: nur die Meldung (mars.gd _say)
			if f.seite != "PARTY" and uebernehmen:
				f.blick = float(b[f.id])
	_liste_schutz.unlock()
	return b


## 2188.4: die Schritte seit dem letzten Abholen, danach leer
func wege_nehmen() -> Dictionary:
	var w := wege
	wege = {}
	return w


## alle Figuren und Hindernisse als Startzeilen
func log_start() -> void:
	for f: Figur in figuren:
		_log("start", f)
	for h: Dictionary in hindernisse:
		if h.has("vieleck"):
			var ecken := PackedStringArray()
			for q: Vector2 in h["vieleck"]:
				ecken.append("%.2f,%.2f" % [q.x, q.y])
			protokoll.append("EBENE fall=%s hindernis vieleck=%s weg=%s schuss=%s hoehe=%.2f" % [fall, ";".join(ecken),
				h.get("weg", true), h.get("schuss", true), float(h.get("hoehe", 2.0))])
			continue
		protokoll.append("EBENE fall=%s hindernis x=%.2f y=%.2f r=%.2f weg=%s schuss=%s hoehe=%.2f" % [fall, h["p"].x, h["p"].y, float(h["r"]),
			h.get("weg", true), h.get("schuss", true), float(h.get("hoehe", 2.0))])


## Drehen (Vorschlag werte.json drehen): Kosten in Schritten je angefangene 90°; eine Kapsel prüft jede Zwischenstellung (Anstoßen).
## Gibt die Kosten zurück, -1: stößt an (oder ragt außer auf der Flucht über den Rand), Blick bleibt
func drehen(f: Figur, b: float, flucht := false, ziel: Figur = null) -> int:
	var D: Dictionary = W()["drehen"]
	var d := absf(angle_difference(f.blick, b))
	var lang := float(f.k["laenge"]) > GLEICH
	if d < deg_to_rad(1.0):
		# Konrad 14.12. (ebene_2188 Durchlauf Grimmzahn Seed 17: Wolf g1 drehte beim Biss unter 1° ungeprüft und stak 0,00x m in g2;
		# 1,49 m lang schwenkt das Heck bei 1° um 0,03 m): auch die kleine Drehung nur, wenn die Form frei bleibt
		if lang and not frei_fuer(f, kapsel_bei(f, f.p, b), [ziel] if ziel != null else []):
			return -1
		f.blick = b
		return 0
	if lang:
		var n := ceili(rad_to_deg(d) / float(D["pruef_grad"]))
		for i in range(1, n + 1):
			var k := kapsel_bei(f, f.p, lerp_angle(f.blick, b, float(i) / n))
			# A2 (Chef 06.12.): unterwegs darf die Drehung das Ziel [ziel] streifen, am Ende steht sie in keiner Figur
			if not frei_fuer(f, k, [ziel] if ziel != null and i < n else []) or (not flucht and not im_rand(k)):
				return -1
	f.blick = b
	return ceili(rad_to_deg(d) / 90.0 - GLEICH) * int(D["schritte_je_90"]["kapsel" if lang else "kreis"])


## ein Schritt (höchstens schritt_m) von [f] Richtung [ziel]; Blick [blick_nach] (Callable(Vector2) -> float, Punkt -> Blick);
## ist der gerade Schritt versperrt, weicht er aus (Ausweichen statt Warten, Seite aus dem Seed); gibt "" (kein freier Schritt),
## [handlung] oder "ausweichen" zurück
func schritt(f: Figur, ziel: Vector2, handlung: String, blick_nach: Callable, flucht := false, zu: Figur = null) -> String:
	var s := float(W()["schritt_m"])
	var d := ziel - f.p
	if d.length() < GLEICH:
		return ""
	var len := minf(s, d.length())
	var seite := 1.0 if rng.randf() < 0.5 else -1.0
	for g: float in AUSWEICH_GRAD:
		var q := f.p + d.normalized().rotated(deg_to_rad(g * seite)) * len
		if q.distance_to(ziel) >= d.length() - GLEICH:
			continue
		# Untote und Krogg setzen sich nicht ab (Chef 05.12., 22:03: „A“): kein Schritt weiter weg vom nächsten Feind
		if not f.setzt_ab and not (flucht and ort != "") and _feind_abstand(f, q) > _feind_abstand(f, f.p) + GLEICH:
			continue
		# Heranrücken nie weg vom Ziel [zu] (Chef 06.12., „A“, Funde 305: Rückschritt vor dem Angriff, wer nicht frei drehen kann)
		if zu != null and q.distance_to(zu.p) > f.p.distance_to(zu.p) + GLEICH:
			continue
		var b: float = blick_nach.call(q)
		# 2188.4 Sichtung (wolf_mess_438: Wolf in Wolf am Zwischenpunkt): das Bild geht mit dem Blick in Gehrichtung; auch so muss die
		# Stellung frei sein
		var bg := (q - f.p).angle()
		if stellung_frei(f, q, b, flucht) and (flucht or absf(angle_difference(b, bg)) < deg_to_rad(1.0) or frei_fuer(f, kapsel_bei(f, q, bg))):
			f.p = q
			f.blick = b
			var h := handlung if g == 0.0 else "ausweichen"
			_log(h, f)
			return h
	if not flucht and zu != null:
		var dir: Vector2 = d.normalized()
		var lo: float = 0.0
		var hi: float = len
		var best_l: float = 0.0
		var best_q: Vector2 = f.p
		var best_b: float = f.blick
		for _i: int in 10:
			var mid: float = 0.5 * (lo + hi)
			if mid < 0.002:
				break
			var q: Vector2 = f.p + dir * mid
			var b: float = blick_nach.call(q)
			var bg: float = (q - f.p).angle()
			var ok_ab: bool = f.setzt_ab or _feind_abstand(f, q) <= _feind_abstand(f, f.p) + GLEICH
			var ok_zu: bool = q.distance_to(zu.p) <= f.p.distance_to(zu.p) + GLEICH
			if ok_ab and ok_zu and stellung_frei(f, q, b, false) and (absf(angle_difference(b, bg)) < deg_to_rad(1.0) or frei_fuer(f, kapsel_bei(f, q, bg))):
				best_l = mid
				best_q = q
				best_b = b
				lo = mid
			else:
				hi = mid
		if best_l >= 0.002 and best_q.distance_to(f.p) > GLEICH:
			f.p = best_q
			f.blick = best_b
			_log(handlung, f)
			return handlung
	return ""


## Abstand von [p] zum nächsten stehenden Feind von [f]
func _feind_abstand(f: Figur, p: Vector2) -> float:
	var m := INF
	for x: Figur in figuren:
		if x.seite != f.seite and not x.fort:
			m = minf(m, p.distance_to(x.p))
	return m


# --------------------------------------------------------------------------------------------------------------- Handlungen

## Platz finden (Regelseite 5): der nächste Punkt am Ziel [t], von dem [f] mit [a] trifft und an dem seine Form keine andere schneidet;
## gesucht von der Richtung, aus der er kommt, abwechselnd links und rechts. INF-Vektor: kein Platz
func platz_finden(f: Figur, t: Figur, a: Dictionary) -> Vector2:
	var d0 := (f.p - t.p).normalized() if f.p.distance_to(t.p) > GLEICH else Vector2.RIGHT
	# Sowohl kapsel(t) (Regeln/frei_fuer/ebene_2188) als auch kapsel_gezeigt(t) (Bild/wege_15894 BATS) freihalten,
	# damit platz_finden und frei_fuer einander nie widersprechen und kein Gegner im gezeigten Umriss steht.
	var kt: Array = kapsel(t)
	var kg: Array = kapsel_gezeigt(t)
	var n := int(180.0 / SUCHE_GRAD)
	var alt_p := f.p
	var alt_b := f.blick
	for i in n + 1:
		for sg: float in ([1.0] if i == 0 or i == n else [1.0, -1.0]):
			var d := d0.rotated(deg_to_rad(SUCHE_GRAD * i * sg))
			# nächster Abstand ohne Überschneiden mit dem Ziel, dann halbe Reichweite hinein (Halbierung)
			var lo := 0.0
			var hi := 8.0
			for j in 16:
				var m := 0.5 * (lo + hi)
				var k := kapsel_bei(f, t.p + d * m, (-d).angle())
				if minf(Arena.kapsel_abstand(k, kt), Arena.kapsel_abstand(k, kg)) < 0.0:
					lo = m
				else:
					hi = m
			var rein := _hinein(f, t, a, d, hi)
			var p := t.p + d * (hi + rein)
			f.p = p
			f.blick = (-d).angle()
			var kf: Array = kapsel(f)
			var ok := trifft(f, a, t) and Arena.kapsel_abstand(kf, kg) >= -GLEICH and frei_fuer(f, kf) and im_rand(kf)
			if ok and _stoesst(f) and not _reicht_hier(f, t):
				var sx := float(W()["vorstoss"]["reicht_m"])
				var x := rein - sx
				var da := false
				while x >= -GLEICH:
					var px := t.p + d * (hi + maxf(x, 0.0))
					f.p = px
					var kx: Array = kapsel(f)
					if trifft(f, a, t) and Arena.kapsel_abstand(kx, kg) >= -GLEICH and frei_fuer(f, kx) and im_rand(kx) and _reicht_hier(f, t):
						p = px
						da = true
						break
					x -= sx
				# Stoß (Chef 30.12.): wer stößt, steht auf halber Reichweite zu nah (der Schaft wäre im Körper); sein Platz liegt weiter außen
				x = rein + sx
				while not da and not _stoss_regel(f).is_empty() and x <= float(a["reichweite"]) + GLEICH:
					f.p = t.p + d * (hi + x)
					var kx: Array = kapsel(f)
					if trifft(f, a, t) and frei_fuer(f, kx) and im_rand(kx) and _reicht_hier(f, t):
						p = f.p
						da = true
					x += sx
			f.p = alt_p
			f.blick = alt_b
			if ok:
				return p
	return Vector2.INF


## 2188.4 Teil 2 (Chef 05.12.: Bild nimmt Ebene-Maße): Abstand Mitte zu Mitte, an dem [f] [t] angreift (wie platz_finden aus seiner
## Richtung, halbe Reichweite hinein) plus Absetzen; ohne Nahangriff INF
## Gerda 16.12. (Absturz in dreh_2065, signal 11 in _naechster_am_rand über kapsel_gezeigt): das Bild fragt das im eigenen Faden
## (figur.gd angriffsplatz_m), während der Faden der Regeln die Figurenliste tauscht (_sync); darum wie die übrigen Aufrufe von außen
## nur einer zur selben Zeit
func angriffsplatz(f: Figur, t: Figur, mit_absetzen := true) -> float:
	_faden_schutz.lock()
	var m := _angriffsplatz_in(f, t, mit_absetzen)
	_faden_schutz.unlock()
	return m


func _angriffsplatz_in(f: Figur, t: Figur, mit_absetzen: bool) -> float:
	var a := bester(f)
	if a.is_empty():
		return INF
	var d := (f.p - t.p).normalized() if f.p.distance_to(t.p) > GLEICH else Vector2.RIGHT
	var kt: Array = kapsel(t)
	var kg: Array = kapsel_gezeigt(t)
	var lo := 0.0
	var hi := 8.0
	for j in 16:
		var m := 0.5 * (lo + hi)
		var km: Array = kapsel_bei(f, t.p + d * m, (-d).angle())
		if minf(Arena.kapsel_abstand(km, kt), Arena.kapsel_abstand(km, kg)) < 0.0:
			lo = m
		else:
			hi = m
	var ab := float(W()["absetzen_schritte"]) * float(W()["schritt_m"]) if mit_absetzen and f.setzt_ab else 0.0
	return hi + _hinein(f, t, a, d, hi) + ab


## 438a (Sokrates 11.12., 10:09 nach dem Kampfgrundsatz des Chefs, 08:26: ein Treffer endet sichtbar am Körper): so weit über die
## Berührung der Umrisse ([kontakt], Richtung [d] vom Ziel) hinaus steht [f] zum Angriff [a] vor [t]. Sonst die halbe Reichweite
## (Regelseite 5). Wer nicht vorstößt (Untote, Krogg, Grabhund: setzt_ab false) und gemessene Angriffe hat, steht so nah, dass die
## Spitze jeder seiner Bewegungen von dort den gemessenen Körper des Ziels erreicht („tief“, arena.vorstoss): der weiteste solche
## Abstand innerhalb der Reichweite in Schritten von suche_m; reicht keiner, der mit der kleinsten Lücke
func _hinein(f: Figur, t: Figur, a: Dictionary, d: Vector2, kontakt: float) -> float:
	var voll := float(a["reichweite"]) * 0.5
	var V: Dictionary = W().get("vorstoss", {})
	var angriffe: Dictionary = f.form.get("angriffe", {})
	if _stoesst(f) or V.is_empty() or angriffe.is_empty():
		return voll
	# Offenbach 17.12. (198): derselbe Körper wie beim Schlag und bei „reicht“ (_vorstoss_in, _reicht_hier): Glieder in Kampfhaltung;
	# mit den Gliedern im Stehen fehlten dem Skelett am Platz 0,07 m, und es griff nie an
	var leib_t := form_bei((t.form.get("koerper", []) as Array) + (gesenkt(t.form.get("kampf", {}), klinge_tief(f, t)).get("glieder", t.form.get("glieder", [])) as Array), t.p, _bild_blick(t))
	if leib_t.is_empty():
		return voll
	var fein := float(V["suche_m"])
	var b := (-d).angle()
	var best := voll
	var best_l := INF
	var x := float(a["reichweite"]) - fein     # von der vollen Reichweite an: der Aufschlag des Skeletts liegt 1,65 m vor ihm
	while x >= -GLEICH:
		var q := t.p + d * (kontakt + maxf(x, 0.0))
		var l := -INF     # die Bewegung, die am wenigsten reicht, entscheidet (das Bild wählt unter ihnen)
		for hn: String in angriffe:
			var R: Dictionary = V["biss" if bool(angriffe[hn].get("biss", false)) else "hieb"]
			l = maxf(l, form_luecke(form_bei(angriffe[hn]["spitze"], q, b), leib_t) + float(R["tief"]))
		if l <= fein + GLEICH:
			return maxf(x, 0.0)
		if l < best_l:
			best_l = l
			best = maxf(x, 0.0)
		x -= fein
	return best


## Heranrücken (Regelseite 5): kürzester freier Weg zum Platz am Ziel, Schritt für Schritt, bis der Angriff trifft; höchstens [weg]
## Schritte (Drehen zieht ab). Gibt die Zahl der Schritte zurück
func heranruecken(f: Figur, t: Figur, weg: int) -> int:
	var a := bester(f)
	if a.is_empty():
		return 0
	var zum := func(q: Vector2) -> float: return (t.p - q).angle()
	var rest := weg
	var plaetze := PackedVector2Array()
	if _formweg.has(f.id):
		var g := _formweg_gehen(f, t, a, rest)
		if g > 0:
			return g
	var k := drehen(f, zum.call(f.p), false, t)
	rest -= maxi(k, 0)
	var n := 0
	if k < 0 and rest > 0 and _seitschritt_zum(f, t, zum):
		n += 1
		rest -= 1
	elif k < 0 and rest > 0 and f.seite == "FOES" and f.setzt_ab and _zurueck_zum_platz(f, t, zum):     # Untote und Krogg nie zurück (wege_15894 stur)
		n += 1
		rest -= 1
	# Offenbach 17.12. (198 A, Entscheid Sokrates 23:41): steht ein Sturer (setzt_ab false) so nah, dass sein Schlag hinter dem Körper
	# durchgeht (_reicht_hier), tritt er einen Schritt zurück an seinen Platz und schlägt dann (wie 193 B)
	if rest > 0 and f.seite == "FOES" and not _stoesst(f) and trifft(f, a, t) and not _reicht_hier(f, t) and _stur_zurueck(f, t, zum):
		# er steht jetzt, wo sein Schlag ankommt (_stur_zurueck prüft _reicht_hier); ginge er weiter, liefe er über den Platz hinaus vom
		# Helden weg (ebene_2188, Skelett Seed 8: 1,42 auf 1,74 m; K1-037)
		return n + 1
	var platz := platz_finden(f, t, a)
	var ziel := t.p if platz == Vector2.INF else platz
	# 438a: wer nicht vorstößt, geht bis an seinen Platz (dort erreicht seine Spitze den Körper, _hinein), nicht nur in Reichweite
	var bis_platz := not _stoesst(f) and platz != Vector2.INF
	# (9) 169 B: Held, Gefährten und (Chef 17.12., 22:09 „198, ja.“) Gegner gehen weiter an ihren Platz, solange von hier kein Hieb
	# den Körper erreicht (_reicht_hier)
	while rest > 0 and (not trifft(f, a, t) or (bis_platz and f.p.distance_to(platz) > 0.5 * float(W()["schritt_m"]))
			or (platz != Vector2.INF and f.p.distance_to(platz) > GLEICH and not _reicht_hier(f, t))):
		# Schritt 3: steht ein Hindernis oder eine Wand auf der Geraden zum Platz, geht er den kürzesten freien Weg darum herum
		# (Regelseite 5: „kürzester freier Weg“); auf dem Umweg darf ein Schritt vom Ziel wegführen
		var zw := _umweg(f, ziel, t)
		# Osnabrück A (Chef 17.12., 18:30 „193. A und B“; Build 331 Felsen: Wolf 3 lief geradeaus, wich an Wolf 1 aus und steckte mit
		# der Schnauze zwischen Wolf 1 und 2): ein Gegner plant den Weg von Anfang an für den Umkreis seiner Form um Figuren und
		# Hindernisse, sonst für seine Breite; findet sich keiner, geht er wie bisher
		if hat_raum() and f.seite == "FOES" and not Weg.frei(f.p, ziel, umkreis(f), sperren(f, [t]), waende(false), true, true):
			if plaetze.is_empty():
				plaetze = _plaetze(f, t, a, ziel)
			var rund := Weg.suche(f.p, plaetze, umkreis(f), rand, sperren(f, [t]), waende(false))
			if rund.is_empty():
				rund = weg_zum(f, ziel, [t])
			elif rund[rund.size() - 1] != ziel:
				ziel = rund[rund.size() - 1]     # der nächste Platz am Ziel, zu dem seine ganze Form einen Weg hat
				platz = ziel
			if not rund.is_empty():
				zw = rund[0]
		var h := schritt(f, zw, "heranruecken", zum, false, t if zw == ziel else null)
		if h == "" and hat_raum():
			# am Kampfort steckt er sonst fest (lange Form quer am Hindernis, kein Platz zum Drehen): Weg für den Umkreis der Form
			# planen, mit Blick in Gehrichtung gehen, sonst mit dem alten Blick; gedreht wird, sobald Platz ist
			var weit := Weg.suche(f.p, PackedVector2Array([ziel]), umkreis(f), rand, sperren(f, [t]), waende(false))
			var zw2: Vector2 = zw if weit.is_empty() else weit[0]
			var gb := (zw2 - f.p).angle()
			var zu2: Figur = t if zw2 == ziel else null
			h = schritt(f, zw2, "heranruecken", func(_q: Vector2) -> float: return gb, false, zu2)
			if h == "":
				h = schritt(f, zw2, "heranruecken", func(_q: Vector2) -> float: return f.blick, false, zu2)
		# Osnabrück B (Chef 17.12., 18:30 „193. A und B“): steckt ein Gegner fest (kein Schritt zum Ziel, kein Umweg), tritt er
		# zurück (höchstens arena.klemme_zurueck_schritte je Zug/Figur; Ausnahme von „nie weg vom Ziel“, Chef 06.12. „A“) und setzt neu an
		if h == "" and f.seite == "FOES" and hat_raum() and int(_klemme_zahl.get(f.id, 0)) < int(W()["klemme_zurueck_schritte"]):
			var vor_klemme: Vector2 = f.p
			if _klemme_zurueck(f, t, ziel):
				h = "zurueck"
				_klemme_zahl[f.id] = int(_klemme_zahl.get(f.id, 0)) + 1
				var bes: Array = _klemme_besucht[f.id] if _klemme_besucht.has(f.id) else []
				bes.append(vor_klemme)
				_klemme_besucht[f.id] = bes
		if h == "":
			var fw := _formweg_gehen(f, t, a, rest)
			if fw == 0:
				_log("wartet", f)
			n += fw
			break
		n += 1
		rest -= 1
		if h != "zurueck" and _klemme_schon_besucht(f.id, f.p):
			var fw := _formweg_gehen(f, t, a, rest)
			if fw == 0:
				_log("wartet", f)
			n += fw
			break
		if bei_schritt.is_valid() and bool(bei_schritt.call(f, f.p)):
			_log("unterbrochen", f)
			break
	return n


## K1-132 (Chef 01.01., 16:27: ein Gegner bleibt nicht stehen, obwohl ein Weg frei ist): die Wegsuche rechnet mit einem Kreis. Für den
## Umkreis einer langen Form ist oft jeder Weg zu schmal, für die halbe Breite führt er durch Lücken, in denen sie sich nicht drehen
## kann. Wer so feststeckt, geht höchstens [schritte] Schritte auf einem Weg, auf dem seine ganze Form Lage für Lage frei ist
## (_formweg_suchen), und bleibt dabei, bis er am Platz steht. Gibt die Schritte zurück, 0: kein solcher Weg. Untote und Krogg
## (setzt_ab false) nicht: sie gehen nie weiter weg vom Feind (Chef 05.12., 22:03 „A“)
func _formweg_gehen(f: Figur, t: Figur, a: Dictionary, schritte: int) -> int:
	var alt: Array = _formweg.get(f.id, [])     # [Punkt des Ziels, übrige Lagen] vom letzten Mal; gilt nur, wenn er noch am Anfang steht (ein Wachschuss hält ihn unterwegs auf)
	_formweg.erase(f.id)
	if f.seite != "FOES" or not f.setzt_ab or not hat_raum() or schritte <= 0:
		return 0
	var weg: Array = alt[1] if not alt.is_empty() and t.p.distance_to(alt[0]) < GLEICH and f.p.distance_to(alt[1][0][0]) <= float(W()["schritt_m"]) + GLEICH and stellung_frei(f, alt[1][0][0], alt[1][0][1]) else []
	if weg.is_empty():
		weg = _formweg_neu(f, t, a)
	var n := 0
	var s := float(W()["schritt_m"]) + GLEICH
	while not weg.is_empty() and n < schritte:
		var lang := 0.0
		while not weg.is_empty() and (lang == 0.0 or lang + f.p.distance_to(weg[0][0]) <= s):
			if not stellung_frei(f, weg[0][0], weg[0][1]):     # inzwischen steht dort jemand
				return n
			lang += maxf(f.p.distance_to(weg[0][0]), GLEICH)
			f.p = weg[0][0]
			f.blick = weg[0][1]
			_log("heranruecken", f)
			weg = weg.slice(1)
		n += 1
		if bei_schritt.is_valid() and bool(bei_schritt.call(f, f.p)):
			_log("unterbrochen", f)
			break
	if not weg.is_empty():
		_formweg[f.id] = [t.p, weg]
	return n


func _formweg_neu(f: Figur, t: Figur, a: Dictionary) -> Array:
	var raster := Vector2.ONE * float(W()["schritt_m"]) * 0.5
	var lage := [f.p.snapped(raster)]
	for x: Figur in figuren:
		if x != f and not x.fort:
			lage.append_array([x.id, x.p.snapped(raster)])
	if _formweg_ohne.get(f.id) == lage:
		return []
	var weg := []
	var platz := platz_finden(f, t, a)
	if platz != Vector2.INF:
		var plaetze := _plaetze(f, t, a, platz)
		if not Weg.suche(f.p, plaetze, float(f.k["r"]), rand, sperren(f, [t]), waende(false)).is_empty():     # schon für die schmalste Seite zu: für die Form erst recht
			weg = _formweg_suchen(f, t, plaetze)
	if weg.is_empty():
		_formweg_ohne[f.id] = lage
	return weg


## Weg für die ganze Form von [f] zu einem der [plaetze] am Ziel [t]: Lagen [Punkt, Blick] im Raster von schritt_m / 2 und 45°, vorwärts
## (geradeaus oder mit einer Achteldrehung) oder rückwärts, jeder Übergang mit stellung_frei geprüft, kürzester zuerst (A*).
## Höchstens arena.formweg_lagen Lagen; leer: keiner gefunden
func _formweg_suchen(f: Figur, t: Figur, plaetze: PackedVector2Array) -> Array:
	var p0 := f.p
	var b0 := f.blick
	var g := float(W()["schritt_m"]) * 0.5
	var von := {}          # Lage (x, y, Achtel) → Lage davor
	var kosten := {}
	var faecher := {}      # Länge in halben Rasterschritten → offene Lagen
	var frei := {}         # Lage → steht die Form dort frei
	var luft := {}         # Rasterpunkt → Abstand zum nächsten Hindernis, zur nächsten Figur, zum Rand (spart die genaue Prüfung im Freien)
	var hinder := sperren(f) + waende(false).map(func(w: Array) -> Dictionary: return {"kapsel": [w[0], w[1], 0.0]})
	var weit := maxf(umkreis(f), float(f.k["vorn"])) + 2.0 * g
	var start := Vector3i(0, 0, -1)
	var rest_bis := func(q: Vector2) -> float:
		var m := INF
		for z: Vector2 in plaetze:
			m = minf(m, q.distance_to(z))
		return m
	kosten[start] = 0.0
	faecher[0] = [start]
	var stufe := 0
	var letzte := 0
	var zu := {}
	var ende := Vector3i.ZERO
	var ziel := Vector2.INF
	while stufe <= letzte and ziel == Vector2.INF and zu.size() < int(W()["formweg_lagen"]):
		if not faecher.has(stufe) or (faecher[stufe] as Array).is_empty():
			stufe += 1
			continue
		var c: Vector3i = (faecher[stufe] as Array).pop_front()
		if zu.has(c):
			continue
		zu[c] = true
		f.p = p0 + Vector2(c.x, c.y) * g
		f.blick = b0 if c.z < 0 else c.z * TAU / 8.0
		for z: Vector2 in plaetze:
			if f.p.distance_to(z) <= 2.0 * g and stellung_frei(f, z, (t.p - z).angle()):
				ziel = z
				ende = c
				break
		if ziel != Vector2.INF:
			break
		var naechste: Array[Vector3i] = []
		for d: int in (range(8) if c.z < 0 else [c.z, (c.z + 1) % 8, (c.z + 7) % 8]):
			var v := Vector2i(Vector2.from_angle(d * TAU / 8.0).round())
			naechste.append(Vector3i(c.x + v.x, c.y + v.y, d))
			if c.z < 0 or d == c.z:
				naechste.append(Vector3i(c.x - v.x, c.y - v.y, d))
		for q: Vector3i in naechste:
			if zu.has(q):
				continue
			var qp := p0 + Vector2(q.x, q.y) * g
			var qb := q.z * TAU / 8.0
			var neu: float = kosten[c] + f.p.distance_to(qp)
			if neu >= float(kosten.get(q, INF)) - GLEICH:
				continue
			var punkt := Vector2i(q.x, q.y)
			if not luft.has(punkt):
				var m := INF if Geometry2D.is_point_in_polygon(qp, rand) else 0.0
				for h: Dictionary in hinder:
					m = minf(m, Weg.abstand(qp, qp, h))
				luft[punkt] = m
			if float(luft[punkt]) < float(f.k["r"]) - GLEICH:
				continue
			if float(luft[punkt]) < weit:
				if not frei.has(q):
					var k := kapsel_bei(f, qp, qb)
					frei[q] = frei_fuer(f, k) and im_rand(k)
				if not frei[q] or not stellung_frei(f, qp, qb):
					continue
			kosten[q] = neu
			von[q] = c
			var fach := maxi(stufe, int((neu + float(rest_bis.call(qp))) / (0.5 * g)))
			if not faecher.has(fach):
				faecher[fach] = []
			(faecher[fach] as Array).append(q)
			letzte = maxi(letzte, fach)
	f.p = p0
	f.blick = b0
	if ziel == Vector2.INF:
		return []
	var aus := [[ziel, (t.p - ziel).angle()]]
	while ende != start:
		aus.push_front([p0 + Vector2(ende.x, ende.y) * g, ende.z * TAU / 8.0])
		ende = von[ende]
	return aus


## Osnabrück A: alle Plätze am Ziel [t] (wie platz_finden je SUCHE_GRAD rundum), an denen [f] mit [a] trifft und frei steht; [ziel]
## (der Platz aus platz_finden) zuerst
func _plaetze(f: Figur, t: Figur, a: Dictionary, ziel: Vector2) -> PackedVector2Array:
	var aus := PackedVector2Array([ziel])
	var kt: Array = kapsel(t)
	var kg: Array = kapsel_gezeigt(t)
	var alt_p := f.p
	var alt_b := f.blick
	for i in int(360.0 / SUCHE_GRAD):
		var d := Vector2.RIGHT.rotated(deg_to_rad(SUCHE_GRAD * i))
		var lo := 0.0
		var hi := 8.0
		for j in 16:
			var m := 0.5 * (lo + hi)
			var km: Array = kapsel_bei(f, t.p + d * m, (-d).angle())
			if minf(Arena.kapsel_abstand(km, kt), Arena.kapsel_abstand(km, kg)) < 0.0:
				lo = m
			else:
				hi = m
		var p := t.p + d * (hi + _hinein(f, t, a, d, hi))
		f.p = p
		f.blick = (-d).angle()
		var kf: Array = kapsel(f)
		if trifft(f, a, t) and Arena.kapsel_abstand(kf, kg) >= -GLEICH and frei_fuer(f, kf) and im_rand(kf):
			aus.append(p)
	f.p = alt_p
	f.blick = alt_b
	return aus


## Osnabrück B: ein Schritt (schritt_m) von [f] weg von [t], Blick bleibt (rückwärts); gewählt wird die erste freie Richtung um
## „gerade zurück“ (AUSWEICH_GRAD), zuerst eine, von der ein Weg für den Umkreis der Form zum [ziel] führt; gibt true zurück, wenn es ging
func _klemme_zurueck(f: Figur, t: Figur, ziel: Vector2) -> bool:
	var s := float(W()["schritt_m"])
	var weg := (f.p - t.p).normalized() if f.p.distance_to(t.p) > GLEICH else Vector2.from_angle(f.blick + PI)
	for mit_weg: bool in [true, false]:
		for g: float in AUSWEICH_GRAD:
			var q := f.p + weg.rotated(deg_to_rad(g)) * s
			if _klemme_schon_besucht(f.id, q) or not stellung_frei(f, q, f.blick):
				continue
			if mit_weg and Weg.suche(q, PackedVector2Array([ziel]), umkreis(f), rand, sperren(f, [t]), waende(false)).is_empty():
				continue
			if not mit_weg and Weg.suche(q, PackedVector2Array([ziel]), breite(f), rand, sperren(f, [t]), waende(false)).is_empty():
				continue
			f.p = q
			_log("zurueck", f, "klemme=ja")
			return true
	return false


## der nächste Punkt auf dem Weg von [f] nach [ziel] (am Ziel steht [t]): [ziel] selbst, wenn kein Hindernis und keine Wand auf der
## Geraden liegt (dann gilt das Gehen wie bisher, Figuren weicht der Schritt aus) oder kein Weg herumführt
func _umweg(f: Figur, ziel: Vector2, t: Figur) -> Vector2:
	if not hat_raum() or Weg.frei(f.p, ziel, breite(f), sperren(f, [], false), waende(false), true, true):
		return ziel
	var w := weg_zum(f, ziel, [t])
	return ziel if w.is_empty() else w[0]


## A3 (Chef 06.12., Funde 305): wer am Platz nicht zum Ziel [t] drehen kann, tritt schräg nach vorn oder zur Seite (höchstens ein
## Schritt, nie weiter weg vom Ziel) und dreht dort; gibt true zurück, wenn es ging
const SEIT_GRAD := [45.0, 60.0, 75.0, 90.0]
func _seitschritt_zum(f: Figur, t: Figur, zum: Callable) -> bool:
	var s := float(W()["schritt_m"])
	var d0 := (t.p - f.p).normalized()
	var p0 := f.p
	var b0 := f.blick
	var seite := 1.0 if rng.randf() < 0.5 else -1.0
	for g: float in SEIT_GRAD:
		for sg: float in [seite, -seite]:
			for l: float in [s, s * 0.5]:
				var q := p0 + d0.rotated(deg_to_rad(g * sg)) * l
				if q.distance_to(t.p) > p0.distance_to(t.p) + GLEICH or not stellung_frei(f, q, b0):
					continue
				f.p = q
				f.blick = b0
				if drehen(f, zum.call(q), false, t) >= 0:
					_log("seitschritt", f, "ziel=%s" % t.id)
					return true
				f.p = p0
				f.blick = b0
	return false


## A4 (Chef 06.12., 19:03, Grundregel): ein Monster, das näher als sein Angriffsplatz steht und nicht zum Ziel [t] drehen kann, setzt
## direkt zurück bis zum Angriffsplatz, dreht dort und greift im selben Zug an; geht das nicht (Platz belegt, trifft dort nicht),
## bleibt es stehen (Weggehen ohne Angriff bleibt verboten). Gibt true zurück, wenn es ging
func _zurueck_zum_platz(f: Figur, t: Figur, zum: Callable) -> bool:
	var ap := angriffsplatz(f, t, false)
	var d := f.p.distance_to(t.p)
	if d >= ap - GLEICH or d < GLEICH:
		return false
	var q := t.p + (f.p - t.p).normalized() * ap
	if q.distance_to(f.p) > float(W()["schritt_m"]) * float(W()["absetzen_schritte"]) + GLEICH or not stellung_frei(f, q, f.blick):
		return false
	var p0 := f.p
	var b0 := f.blick
	f.p = q
	if drehen(f, zum.call(q), false, t) >= 0 and trifft(f, bester(f), t):
		_log("absetzen", f, "ziel=%s a4=ja" % t.id)
		return true
	f.p = p0
	f.blick = b0
	return false


## 198 A: der Sture [f] tritt höchstens einen Schritt (schritt_m) geradewegs vom Ziel [t] zurück an seinen Angriffsplatz, wenn der
## frei ist und sein Schlag von dort den Körper erreicht; sonst bleibt er stehen. Gibt true zurück, wenn es ging
func _stur_zurueck(f: Figur, t: Figur, zum: Callable) -> bool:
	var ap := _angriffsplatz_in(f, t, false)
	var d := f.p.distance_to(t.p)
	if ap == INF or d >= ap - GLEICH or d < GLEICH:
		return false
	var q := t.p + (f.p - t.p).normalized() * ap
	# frei mit dem Blick zum Ziel, den er dort hat (er tritt zum Ziel gewandt zurück; kein eigener Drehschritt im Protokoll)
	if q.distance_to(f.p) > float(W()["schritt_m"]) + GLEICH or not stellung_frei(f, q, zum.call(q)):
		return false
	var p0 := f.p
	var b0 := f.blick
	f.p = q
	f.blick = zum.call(q)
	if _reicht_hier(f, t):
		_log("zurueck", f, "ziel=%s stur=ja" % t.id)
		return true
	f.p = p0
	f.blick = b0
	return false


## Angriff (Regelseite 3): zum Ziel drehen, trifft nach der Regel oder nicht; Zeile mit Lücke und Reichweite
func angriff(f: Figur, t: Figur) -> bool:
	var a := bester(f)
	if a.is_empty():
		return false
	drehen(f, (t.p - f.p).angle())
	var ja := trifft(f, a, t)
	_log("angriff", f, "ziel=%s angriff=%s treffer=%s luecke=%.2f" % [t.id, String(a["name"]).replace(" ", "_"), "ja" if ja else "nein", luecke_vorn(f, t)])
	# Vorstoß B: der Schritt nennt dem Bild, wie weit die Angriffsbewegung vorstößt; nur, wenn ein Bild zuhört (Rechenzeit ohne Bild)
	if fall == "kampf" and (mars == null or mars.listener.is_valid() and not mars.quick_run):
		var w: Array = wege[f.id]
		var v0 := vorstoss(f, t)
		w[w.size() - 1]["vor"] = v0 if not v0.is_empty() else wehr_am_platz(f, t)
		if (w[w.size() - 1]["vor"] as Dictionary).has("blick"):     # 438a Teil 2: der Sture zielt (wehr_am_platz)
			f.blick = float(w[w.size() - 1]["vor"]["blick"])
			if w[w.size() - 1].has("b"):
				w[w.size() - 1]["b"] = f.blick
	return ja


# --------------------------------------------------------------------------------------------------------------- Körperform

## Vorstoß B (Chef 10.12., 06:09; Emil Schritt 5, Befund a): die Kapseln [ks] der Körperform ([vor, seit, hoch, vor, seit, hoch, r] im
## eigenen Raum, werte.json arena.form_je_art) einer Figur am Punkt [p] mit Blick [b]: [[a, b, r] …], Vector3(x, y der Ebene, Höhe)
static func form_bei(ks: Array, p: Vector2, b: float) -> Array:
	var u := Vector2.from_angle(b)
	var s := Vector2(u.y, -u.x)     # eigenes +x (Bild: Basis(UP, Gier) * x) in der Ebene
	var out := []
	for c: Array in ks:
		var a2 := p + u * float(c[0]) + s * float(c[1])
		var b2 := p + u * float(c[3]) + s * float(c[4])
		out.append([Vector3(a2.x, a2.y, float(c[2])), Vector3(b2.x, b2.y, float(c[5])), float(c[6])])
	return out


## kleinster Abstand zweier Strecken im Raum (Rechnung, keine Spielzahl)
static func _strecken_raum(p1: Vector3, q1: Vector3, p2: Vector3, q2: Vector3) -> float:
	var d1 := q1 - p1
	var d2 := q2 - p2
	var r := p1 - p2
	var a := d1.dot(d1)
	var e := d2.dot(d2)
	var f := d2.dot(r)
	var s := 0.0
	var t := 0.0
	if a <= 1e-9 and e <= 1e-9:
		return p1.distance_to(p2)
	if a <= 1e-9:
		t = clampf(f / e, 0.0, 1.0)
	else:
		var c := d1.dot(r)
		if e <= 1e-9:
			s = clampf(-c / a, 0.0, 1.0)
		else:
			var b := d1.dot(d2)
			var nenner := a * e - b * b
			if nenner > 1e-9:
				s = clampf((b * f - c * e) / nenner, 0.0, 1.0)
			t = (b * s + f) / e
			if t < 0.0:
				t = 0.0
				s = clampf(-c / a, 0.0, 1.0)
			elif t > 1.0:
				t = 1.0
				s = clampf((b - c) / a, 0.0, 1.0)
	return (p1 + d1 * s).distance_to(p2 + d2 * t)


## kleinste Lücke zwischen den Kapseln [x] und [y] (unter 0: ineinander); INF, wenn eine Liste leer ist
static func form_luecke(x: Array, y: Array) -> float:
	var m := INF
	# Rechenzeit (438a Teil 2, gemessen 13.12.: die Schnauzenbahn eines Bisses hat 91 Kapseln, ein Vorstoß kostete etwa 18 ms): ein
	# Paar, dessen Hüllkugeln schon weiter auseinander liegen als die kleinste Lücke bisher, kann sie nicht mehr verkleinern und
	# wird nicht gerechnet. Das Ergebnis bleibt dasselbe (FORM_GROB: Spielraum der Rechnung, keine Spielzahl)
	var xm: Array[Vector3] = []
	var xr := PackedFloat64Array()
	for a: Array in x:
		var a0: Vector3 = a[0]
		var a1: Vector3 = a[1]
		xm.append((a0 + a1) * 0.5)
		xr.append(a0.distance_to(a1) * 0.5 + float(a[2]))
	var n := x.size()
	for b: Array in y:
		var b0: Vector3 = b[0]
		var b1: Vector3 = b[1]
		var bm := (b0 + b1) * 0.5
		var br := b0.distance_to(b1) * 0.5 + float(b[2]) + m + FORM_GROB
		for i: int in n:
			if bm.distance_to(xm[i]) - xr[i] >= br:
				continue
			var a: Array = x[i]
			var d := _strecken_raum(a[0], a[1], b0, b1) - float(a[2]) - float(b[2])
			if d < m:
				m = d
				br = b0.distance_to(b1) * 0.5 + float(b[2]) + m + FORM_GROB
	return m
const FORM_GROB := 0.001


## wohin [f] im Bild schaut: Gegner ihr Blick, Held und Gefährten zum nächsten stehenden Feind (wie blicke_jetzt)
func _bild_blick(f: Figur) -> float:
	if f.seite == "PARTY":
		var nf := _naechster_am_rand(f)
		if nf != null:
			return (nf.p - f.p).angle()
	return f.blick


## Vorstoß B (Chef 10.12., 06:09: die Ebene rechnet den Vorstoß, „Spitze am Körper, nicht im Schild“; vorher rechnete das Bild:
## figur.gd _vorstoss mit hieb_plan). [f] steht zum Ziel [t] gedreht. Je Angriffsbewegung von [f] (form.angriffe) zwei Weiten in m in
## Blickrichtung, [Treffer, daneben]: so weit rückt er im Angriff vor, bis seine Spitze (Klinge, Zähne) arena.vorstoss „tief“ im
## Körper des Ziels ist (daneben: „daneben“ davor); von dort so weit zurück, bis sein Leib „luft“ vor Körper, Schild und (beim Biss)
## Waffe des Ziels bleibt und die Spitze „luft“ vor Schild und Waffe; nie in andere Figuren, der eigene Punkt bleibt vor dem Umriss
## des Ziels, höchstens max_m. Wer sich nicht absetzt und nicht beißt (Skelett, Wiedergänger, Krogg), stößt nicht vor (_stoesst). Der Punkt der Figur bleibt.
## Schild und Waffe des Ziels in der Haltung „abwehr“ (wer einen Schild führt, stößt ihn vor), sonst „kampf“
## 438a Teil 2 (aufruf_399 „Testende zu spät“, Hinweis Übermut 13.12., 14:53; gemessen: ein Biss auf den Helden mit Schild rechnet
## 0,4 bis 0,9 s, der Rest eines Gegnerzugs 1,9 s, auf main 0,09 s): läuft der Rest des Zugs ohne Bild (kampfort._skip_beats, Chef
## 05.11. „muss vorher wirken“), rechnet die Ebene keinen Vorstoß mehr, ihn sähe niemand
var eilt := false
func vorstoss(f: Figur, t: Figur, blick := NAN) -> Dictionary:
	if eilt or not _stoesst(f):
		return {}
	return _vorstoss_in(f, t, blick, false)


## 438a: wer nicht vorstößt (Untote, Krogg), schlägt von seinem Platz; die Ebene nennt trotzdem die Abwehrbewegung des Ziels, an der
## der Schlag beim Treffer vorbeikommt und die ihn beim Fehlschlag fängt: {"wehr": …, "frei": …} wie vorstoss, ohne Weiten
func wehr_am_platz(f: Figur, t: Figur, blick := NAN) -> Dictionary:
	if eilt:
		return {}
	var nr0 := int(wehr_nr.get(t.id, 0))
	var v := _vorstoss_in(f, t, blick, true)
	var out := {}
	# 438a Teil 2 (Skelett mit Speer: der Stoß auf Halshöhe ging 1 bis 7 cm am Hals vorbei, Schritte macht der Sture nicht): er zielt,
	# dreht sich also um wenige Grad (arena.vorstoss.ziel_grad, der Reihe nach), bis die Spitze beim Treffer am Körper ist; „blick“
	# nennt den neuen Blick, die Ebene und das Bild drehen ihn dorthin
	if int(v.get("_offen", 0)) > 0:
		var b0 := f.blick if is_nan(blick) else blick
		for g: float in (W().get("vorstoss", {}).get("ziel_grad", []) as Array):
			wehr_nr[t.id] = nr0
			var v2 := _vorstoss_in(f, t, b0 + deg_to_rad(g), true)
			if int(v2.get("_offen", 0)) == 0:
				v = v2
				out["blick"] = b0 + deg_to_rad(g)
				break
		wehr_nr[t.id] = nr0 + 1
	for k: String in ["wehr", "frei", "niedrig", "reicht", "tief", "schwung"]:
		if v.has(k):
			out[k] = v[k]
	return out


## so weit (m) darf [f] im Hieb zurücktreten: Stoß nach seiner Regel [sr], Waffe für beide Hände nach arena.vorstoss.hieb.zweihand
static func _rueck_weit(f: Figur, sr: Dictionary, ab_k: float, R: Dictionary) -> float:
	if not sr.is_empty():
		return float(sr.get("rueck_m", 0.0))
	var base := float(R.get("rueck_m", 0.0))
	var fkey := f.kit if f.kit != "" else f.modell
	var wid := fkey.get_slice(":", fkey.get_slice_count(":") - 1) if fkey.contains(":") else fkey
	if base > 0.0 and ab_k > 0.0 and String(Katalog.eintrag(wid).get("platz", "")) == "beide_haende":
		# K1-040: beginnt der treffende Teil weiter vorn als griff_m, tritt er um dieses Mehr weiter zurück. Gemessen an der Linie vom
		# Griff (form angriffe spitze, erste Strecke), die ab_k in Griff und treffenden Teil teilt
		var zh: Dictionary = R.get("zweihand", {})
		var beginn := 0.0
		for hn: String in f.form.get("angriffe", {}):
			var sp: Array = (f.form["angriffe"][hn] as Dictionary).get("spitze", [])
			if not sp.is_empty():
				beginn = maxf(beginn, Vector3(sp[0][0], sp[0][1], sp[0][2]).distance_to(Vector3(sp[0][3], sp[0][4], sp[0][5])) * ab_k)
		return maxf(base, float(zh.get("rueck_m", 0.0)) + maxf(0.0, beginn - float(zh.get("griff_m", INF))))
	return base


## [nur_reicht]: nur die Frage, ob beim Treffer eine gemessene Bewegung ankommt (_reicht_hier); dieselbe Rechnung, sie endet bei der
## ersten, die ankommt, und lässt weg, was darauf keinen Einfluss hat (Ersatz „*“, daneben, Schwung). Gibt nur „reicht“
func _vorstoss_in(f: Figur, t: Figur, blick: float, am_platz: bool, nur_reicht := false) -> Dictionary:
	var out := {}
	var V: Dictionary = W().get("vorstoss", {})
	if V.is_empty():
		return out
	var fb := f.blick if is_nan(blick) else blick     # [blick]: mit diesem Blick statt dem der Figur (schlag: ihr Blick in den Regeln bleibt)
	var tb := _bild_blick(t)
	var kt := kapsel_bei(t, t.p, tb)
	# 438a Teil 2 (Sokrates 12.12., 22:08, nach Chef 11.12., 08:26/08:28 „Die Ebene rechnet, das 3D-Bild zeigt nur“): senkt das Ziel
	# gegen diesen Angreifer die Klinge (klinge_tief), rechnet die Ebene Waffe und Arme in der gesenkten Haltung (form „tief“)
	var tief := klinge_tief(f, t)
	var leib_t := form_bei((t.form.get("koerper", []) as Array) + (gesenkt(t.form.get("kampf", {}), tief).get("glieder", t.form.get("glieder", [])) as Array), t.p, tb)
	if leib_t.is_empty():     # Ziel ohne gemessenen Körper (ohne Gerüst, etwa der Egel): sein Umriss auf halber Höhe
		var eh := float(V["ersatz_hoehe"]) * t.hoehe
		leib_t = [[Vector3(kt[0].x, kt[0].y, eh), Vector3(kt[1].x, kt[1].y, eh), float(kt[2])]]
	# Schild und Waffe des Ziels in der Abwehr, wenn es eine hat: die Messung gibt „abwehr“ nur, wer Schwert und Schild führt (wie
	# figur.gd blockt(), vorher ABWEHR_VOR). Versuch 10.12.: beim Treffer die Kampfhaltung, dann endet der Biss von vorn 0,67 m vor
	# dem Körper (ebene_2188 „Vorstoß vorn“); darum für Treffer und daneben dieselbe Haltung
	var halt: Dictionary = gesenkt(t.form.get("abwehr", t.form.get("kampf", {})), tief)
	# 438a (Chef 11.12., 08:26: „da muss ein sichtbarer Treffer sein bzw. ein sichtbarer Fehlangriff (da in diesem Fall mit Schild
	# abgewehrt)“; 08:28: „Das ist aus Arena, Ebenenberechnung, Rechnung nicht aus Bildern“): wer Abwehrbewegungen hat (form „wehr“,
	# gemessen im Bild des Kontakts), bekommt von der Ebene je Angriff zwei genannt: beim Treffer eine, an der die Spitze vorbei an den
	# Körper kommt (der Schild zu hoch für den Wolf, zu tief für Grimmzahn), daneben eine, deren Schild die Spitze fängt. Reihum, damit
	# es wechselt; passt keine, gilt die Haltung „abwehr“ wie bisher und kein Name. Das Bild spielt die genannte nur ab
	var wehr: Dictionary = t.form.get("wehr", {})
	var namen: Array = wehr.keys()
	namen.sort()
	var ab := int(wehr_nr.get(t.id, 0))
	if not namen.is_empty():
		wehr_nr[t.id] = ab + 1
		# 438a (Film 19, Tafel 07: beim Treffer des Wolfs lag der Schild flach wie ein Tablett vor dem Helden): reihum wie bisher, aber
		# zuerst die Abwehrbewegungen, deren Schild steil genug steht (arena.vorstoss.schild_steil_grad); die flachen nur, wenn keine
		# steile passt. Der Treffer kommt dann an einem Schild vorbei, der zur falschen Seite oder zu tief steht
		var reihe := []
		for i: int in namen.size():
			reihe.append(namen[(ab + i) % namen.size()])
		var steil := float(V.get("schild_steil_grad", 0.0))
		namen = reihe.filter(func(n: String) -> bool: return schild_neigung(wehr[n]) >= steil) \
				+ reihe.filter(func(n: String) -> bool: return schild_neigung(wehr[n]) < steil)
		# 438a Teil 2 (Film 28, zwei Prüfer; Sokrates 13.12., 02:28: „tiefe Abwehr gegen kleine Beißer. Schild vor dem Leib, Schwerthand
		# zur Seite“): gegen einen Beißer, der kleiner ist als das Ziel, zuerst die Abwehrbewegungen, deren Schild auf seiner Höhe steht
		# und deren Waffe nicht vor dem Schild liegt; sonst lag die Schwertfaust auf dem Kopf des Wolfs (SS_ParryLeft)
		if f.hoehe < t.hoehe and _beisst(f):
			namen = namen.filter(func(n: String) -> bool: return wehr_tief(wehr[n], f.hoehe)) \
					+ namen.filter(func(n: String) -> bool: return not wehr_tief(wehr[n], f.hoehe))
		ab = 0
	# 438a (Chef 11.12., 10:56: „abwehren kann er mit Schild oder Waffen“, oder er weicht aus): die Regel rechnet den besten der drei
	# Werte (BrsKampf.held_abwehr); danach fängt beim Fehlschlag der Schild oder die Waffe, oder das Ziel weicht aus (keine Abwehrbewegung)
	var art_ab := abwehr_art(t)
	var lagen := {"": [leib_t, halt]}
	for nm: String in namen:
		var wl: Dictionary = gesenkt(wehr[nm], tief)
		lagen[nm] = [form_bei((wl.get("koerper", []) as Array) + (wl.get("glieder", []) as Array), t.p, tb), wl]
	var max_m := 0.0 if am_platz else float(V["max_m"])
	# Oldenburg (Chef 16.12., 12:54 „148 ja“, Leipzigs Fehleranalyse: der Held hält beim Heranrücken am Rand der Reichweite, sobald
	# trifft wahr ist, bis 0,75 m vor seinem Platz; von dort reichte der Vorstoß mit max_m nicht): Held und Gefährten treten im Schlag
	# bis an ihren Platz heran (wie platz_finden, ohne Absetzen) und stoßen von dort wie dort vor; „heran“ nennt dem Bild das Stück,
	# das es mit Schritten geht. Der Punkt in den Regeln bleibt, Kerben und Würfel bleiben
	var heran := 0.0
	if not am_platz and f.seite == "PARTY" and not bester(f).is_empty():
		var pm := _angriffsplatz_in(f, t, false)
		if pm != INF:
			heran = maxf(0.0, f.p.distance_to(t.p) - pm)
			max_m += heran
	var fein := float(V["suche_m"])
	var angriffe: Dictionary = (f.form.get("angriffe", {}) as Dictionary).duplicate()
	# für jede Bewegung ohne Messung („*“): die Spitze der Regeln (Vorderkante + Reichweite) auf Höhe des Ziels
	if not nur_reicht and not bester(f).is_empty():
		var hoch := 0.0
		for c: Array in leib_t:
			hoch += 0.5 * (c[0].z + c[1].z) / leib_t.size()
		var sp := float(f.k["vorn"]) + float(bester(f)["reichweite"])
		angriffe["*"] = {"biss": String(bester(f)["name"]) == "Biss", "spitze": [[sp, 0.0, hoch, sp, 0.0, hoch, 0.0]], "leib": []}
	var wahl := {}
	var frei := {}
	var frei_seit := {}
	var seit := {}
	# Chef 21.12., 17:58 („Ja, Stich ändern“; schwung_2012: der enge Stich streifte in der Dreierlage den Arm eines Kumpels, 3 cm tief):
	# je engem Hieb die Rechnung, ob er seitlich versetzt noch an den Körper kommt; _schwung_wahl fragt sie nur, wenn kein Hieb frei ist
	var eng := {}
	# Theo (Chef 14.12., 20:04: gegen sehr bodennahe Gegner „nutzt es nichts, wenn du oben drüber schlägst … da müssen wir von oben
	# nach unten drauf schlagen“; schon 595, Chef 11.11., 20:09, seit 2188.4 Teil 2 nur noch im toten Bildweg figur.gd _held_schlag):
	# ist das Ziel niedrig (Oberkante seines Körpers höchstens arena.vorstoss.hieb.niedrig_m), rechnet die Ebene jeden Hieb, der das
	# Bild seiner tiefsten Klinge gemessen hat (form angriffe „tief“, nur Held und Gefährten), mit diesem Bild und nennt dem Bild
	# unter „niedrig“, welche Hiebe so an den Körper kommen („reicht“) und wann sie aufschlagen („t“). Das Bild wählt nur daraus
	var oben_t := -INF
	for c: Array in leib_t:
		oben_t = maxf(oben_t, maxf((c[0] as Vector3).z, (c[1] as Vector3).z) + float(c[2]))
	var nied: bool = oben_t <= float((V.get("hieb", {}) as Dictionary).get("niedrig_m", -INF))
	var nied_reicht := []
	var nied_t := {}
	# Rudolf (Chef 15.12., 06:32: „die Berechnung, ob es Treffer gibt oder nicht, erfolgt in der Ebene. Und die Visualisierung ist ja
	# nur die Umsetzung“): gegen jedes Ziel nennt die Ebene dem Bild, welche Bewegungen beim Treffer an seinen Körper kommen („reicht“),
	# und für Hiebe, die das nur mit dem Bild ihrer tiefsten Klinge schaffen, Weite, Aufschlag und Versatz („tief“: [Weite, t, seit]).
	# Reine Zusatzausgabe: Würfel, Weiten und alle anderen Angaben bleiben, wie sie sind; das Bild wählt nur unter diesen Hieben
	var alle_reicht := []
	var sauber_reicht := []
	var tief_alt := {}
	var stoesse := {}     # Stoß (Chef 30.12.): je Bewegung das auf das Ziel geneigte Bild
	var eindring := {}
	# (9) 170 (Chef 16.12., 16:37 „169b und 170.“): Hiebe nur gegen niedrige Ziele (arena.vorstoss.hieb.nur_niedrig, der Schlag von
	# oben mit dem Dolch); reichen sie, nennt die Ebene unter „niedrig“ nur sie
	var nur_nied: Array = (V.get("hieb", {}) as Dictionary).get("nur_niedrig", [])
	for hn: String in angriffe:
		if hn in nur_nied and not nied:
			continue
		var fkey := f.kit if f.kit != "" else f.modell
		if hn == "Stich" and _ohne_stich(fkey):
			continue
		var a: Dictionary = angriffe[hn]
		var biss := bool(a.get("biss", false))
		var ab_k := 0.0 if biss else _klinge_ab(fkey)
		var gr_r := _griff_r_von(fkey)
		var t_main := float(a.get("t", -1.0))
		# Stoß (Chef 30.12.): führt er eine Waffe mit Stoßregel, neigt die Ebene das gemessene Bild auf die Höhe des Ziels (stoss_bild)
		var sr: Dictionary = {} if not a.has("dreh") else _stoss_regel(f)
		if not sr.is_empty():
			a = stoss_bild(a, sr, leib_t, f.p, fb)
			if nur_reicht:     # _stoss_roh: kommt die Spitze nirgends an, endet die Rechnung sofort; der Wert ist der weiteste Versatz
				a["nur_reicht"] = (V.get("seit_m", []) as Array).reduce(func(m: float, sm: float) -> float: return maxf(m, absf(sm)), 0.0)
			stoesse[hn] = a
		if nied and a.has("tief") and not biss and sr.is_empty():
			var t_nied := float(a["tief"]["t"])
			var sp_nied: Array = a["tief"]["spitze"]
			var lb_nied: Array = a["tief"].get("leib", [])
			# 332.5: schlägt die Hauptbewegung schon früher bis auf den Boden durch (Dolch_oben Langschwert: 0,63 s bei -0,02 m statt
			# Ruhen im Boden bis 1,23 s bei -0,16 m), zählt dieser erste Bodenaufschlag statt des späteren Tiefstpunkts
			var sp_main: Array = a.get("spitze", [])
			if t_main > 0.0 and t_main < t_nied and not sp_main.is_empty() and _min_hoch(sp_main) <= 0.0:
				t_nied = t_main
				sp_nied = sp_main
				lb_nied = a.get("leib", [])
			nied_t[hn] = t_nied
			a = {"biss": false, "spitze": sp_nied, "leib": lb_nied, "t": t_nied}
		elif not biss and ab_k > 0.0 and t_main > 0.0 and (f.form.get("schwung", {}) as Dictionary).has(hn) and sr.is_empty():
			var gb := _griff_bahn(f.form["schwung"][hn], maxf(0.0, t_main - _griff_vorlauf_s), t_main, ab_k, gr_r)
			if not gb.is_empty():
				a = a.duplicate()
				a["griff_bahn"] = gb
		var R: Dictionary = V["biss" if biss else "hieb"]
		var paar := []
		var gewaehlt := []
		for daneben: bool in ([false] if nur_reicht else [false, true]):
			var erg := []
			var name := ""
			for i: int in (0 if daneben and art_ab == "Ausweichen" else namen.size()):
				var nm: String = namen[(ab + i) % namen.size()]
				var e2 := _stoss(f, fb, a, biss, R, lagen[nm][0], lagen[nm][1], t, kt, tb, daneben, max_m, fein, daneben and art_ab == "Waffe")
				# Treffer: die Spitze ist am Körper; daneben: der Schild hält sie („luft“ davor, näher am Schild als am Körper), und in
				# dieser Haltung käme auch ein Treffer nicht an ihm vorbei
				var passt: bool = float(e2[1]) <= -float(R["tief"]) + fein + GLEICH
				if daneben:
					var gf := float(e2[3]) if art_ab == "Waffe" else float(e2[2])     # Lücke zu dem, was fängt
					passt = gf <= float(R["luft"]) + fein + GLEICH and gf >= float(R["luft"]) - fein - GLEICH \
							and float(e2[1]) > gf and (art_ab != "Waffe" or float(e2[2]) > gf) and (art_ab != "Schild" or float(e2[3]) >= gf - GLEICH) \
							and float(_stoss(f, fb, a, biss, R, lagen[nm][0], lagen[nm][1], t, kt, tb, false, max_m, fein)[1]) > -float(R["tief"]) + fein + GLEICH
				# 438a (Film 19): ehe ein flacher Schild drankommt, versucht die Ebene den seitlichen Versatz an den steilen
				if not passt and not daneben and not am_platz and schild_neigung(wehr[nm]) >= float(V.get("schild_steil_grad", 0.0)):
					for sm: float in (V.get("seit_m", []) as Array):
						var e4 := _stoss(f, fb, a, biss, R, lagen[nm][0], lagen[nm][1], t, kt, tb, false, max_m, fein, false, sm)
						if float(e4[1]) <= -float(R["tief"]) + fein + GLEICH:
							e2 = e4
							seit[hn] = Vector2.from_angle(fb).orthogonal() * sm
							passt = true
							break
				if passt:
					erg = e2
					name = nm
					break
			if erg.is_empty():
				erg = _stoss(f, fb, a, biss, R, leib_t, halt, t, kt, tb, daneben, max_m, fein)
			# 438a: zielt der Angriff genau auf die Körpermitte, geht die Spitze bei schmalen Zielen seitlich vorbei (Egel zwischen den
			# Unterschenkeln, Kobold von schräg: 4 bis 9 cm neben dem Körper). Dann versetzt die Ebene den Vorstoß seitlich
			# (arena.vorstoss.seit_m, der Reihe nach), bis die Spitze am Körper ist; das Bild geht den Versatz mit („seit“).
			# Steht der Angreifer schon in Reichweite und bräuchte geradeaus trotzdem Vorstoß (Klinge streift seitlich vorbei, Faust käme
			# ans Ziel), wählt die Ebene den kürzeren Gesamtweg mit seitlichem Versatz statt unnötig tief in den Gegner vorzustoßen.
			var in_rw := not bester(f).is_empty() and trifft(f, bester(f), t)
			if not daneben and not am_platz and float(erg[0]) < INF and (float(erg[1]) > -float(R["tief"]) + fein + GLEICH or (not biss and in_rw and float(erg[0]) > GLEICH)):
				var traf := float(erg[1]) <= -float(R["tief"]) + fein + GLEICH
				var best_weg := float(erg[0]) if traf else INF
				for sm: float in (V.get("seit_m", []) as Array):
					if traf and absf(sm) >= best_weg - GLEICH:
						continue
					var e3 := _stoss(f, fb, a, biss, R, lagen[name][0], lagen[name][1], t, kt, tb, false, max_m, fein, false, sm)
					if float(e3[1]) <= -float(R["tief"]) + fein + GLEICH:
						var weg_s := Vector2(maxf(float(e3[0]), 0.0), sm).length()
						if not traf or weg_s < best_weg - GLEICH:
							erg = e3
							seit[hn] = Vector2.from_angle(fb).orthogonal() * sm
							best_weg = weg_s
							traf = true
							if not (not biss and best_weg > GLEICH):
								break
			# (9) 170 (Chef 16.12., 16:33: der Stich geht „rechts neben den 100-Füßer“; Film von vorn 16.12.: Spitze 0,12 m neben der
			# Mitte): der Schlag von oben (nur_niedrig) landet um den Versatz seiner Spitze (form angriffe tief, eigenes x) neben der Linie
			# zum Ziel; die Ebene versetzt den Vorstoß um genau diesen Versatz zurück, wenn die Spitze dann noch am Körper ist (Bild: „seit“)
			if not daneben and not am_platz and hn in nur_nied and nied and not seit.has(hn):
				var sm := -float((a["spitze"][0] as Array)[4])
				var e7 := _stoss(f, fb, a, biss, R, lagen[name][0], lagen[name][1], t, kt, tb, false, max_m, fein, false, sm)
				if float(e7[1]) <= -float(R["tief"]) + fein + GLEICH:
					erg = e7
					seit[hn] = Vector2.from_angle(fb).orthogonal() * sm
			# 438a Teil 2: reicht auch das nicht (oder klemmt bei w = 0 noch der Griff am Ziel) und es ist ein Hieb, tritt der Angreifer zurück
			var rueck := 0.0 if biss or daneben or am_platz else _rueck_weit(f, sr, ab_k, R)     # Stoß: kein geschenkter Schritt zurück
			var griff_eng: bool = erg.size() > 4 and float(erg[4]) < float(R["luft"]) - GLEICH
			if rueck > 0.0 and (float(erg[1]) > -float(R["tief"]) + fein + GLEICH or (float(erg[0]) <= GLEICH and griff_eng)) and not seit.has(hn):
				var e5 := _stoss(f, fb, a, biss, R, lagen[name][0], lagen[name][1], t, kt, tb, false, max_m, fein, false, 0.0, -1.0, rueck)
				if float(e5[1]) <= -float(R["tief"]) + fein + GLEICH and (e5.size() <= 4 or float(e5[4]) >= float(R["luft"]) - GLEICH):
					erg = e5
			if not daneben and not am_platz and not biss and lagen.has(name) and float(erg[1]) <= -float(R["tief"]) + fein + GLEICH:
				var lage: Array = lagen[name]
				eng[hn] = func(sm: float) -> float:
					var e8 := _stoss(f, fb, a, biss, R, lage[0], lage[1], t, kt, tb, false, max_m, fein, false, sm)
					return snappedf(maxf(float(e8[0]), 0.0), 0.01) if float(e8[1]) <= -float(R["tief"]) + fein + GLEICH else -1.0
			paar.append(snappedf(maxf(float(erg[0]), -rueck), 0.01))
			# Chef 21.12. („Schild zur Waffe führen“: die Axt hielt an der Schulterkante, der Schild stand vor der Brust): fängt der Schild
			# nach der Regel, gilt die Abwehr, bei der die Waffe im Bild dem Schild am nächsten kommt (gemessen je Hieb, _schild_wahl).
			# Ohne Messung wie bisher: passt keine Abwehr genau, nennt die Ebene trotzdem eine (die erste der Reihe)
			if daneben and art_ab == "Schild" and not namen.is_empty():
				var gemessen := wehr_probe if wehr.has(wehr_probe) else _schild_wahl(f, t, hn, namen)
				if gemessen != "":
					name = gemessen
				elif name == "":
					name = namen[ab % namen.size()]
			gewaehlt.append(name)
			if not daneben and nied_t.has(hn) and float(erg[1]) <= -float(R["tief"]) + fein + GLEICH:
				nied_reicht.append(hn)
			if not daneben and hn != "*":
				if float(erg[1]) <= -float(R["tief"]) + fein + GLEICH:
					if sr.is_empty():
						alle_reicht.append(hn)
					if erg.size() <= 4 or float(erg[4]) >= float(R["luft"]) - GLEICH:
						sauber_reicht.append(hn)
						if not sr.is_empty():     # so tief dringt die Waffe ein: das Bild hält sie erst dort an (oder am Umkehrpunkt des Stoßes)
							eindring[hn] = float(a["eindring"])
				elif not nied and not biss and (angriffe[hn] as Dictionary).has("tief") and sr.is_empty():
					var at: Dictionary = {"biss": false, "spitze": angriffe[hn]["tief"]["spitze"], "leib": angriffe[hn]["tief"].get("leib", [])}
					if ab_k > 0.0 and (f.form.get("schwung", {}) as Dictionary).has(hn):
						var t_bis := float(angriffe[hn]["tief"]["t"])
						var t_von := maxf(0.0, float((angriffe[hn] as Dictionary).get("t", t_bis)) - _griff_vorlauf_s)
						var gbt := _griff_bahn(f.form["schwung"][hn], t_von, t_bis, ab_k, gr_r)
						if not gbt.is_empty():
							at["griff_bahn"] = gbt
					for sm: float in [0.0] + ([] if am_platz else (V.get("seit_m", []) as Array)):
						var e6 := _stoss(f, fb, at, false, R, lagen[name][0], lagen[name][1], t, kt, tb, false, max_m, fein, false, sm)
						if float(e6[1]) <= -float(R["tief"]) + fein + GLEICH and (e6.size() <= 4 or float(e6[4]) >= float(R["luft"]) - GLEICH):
							tief_alt[hn] = [snappedf(maxf(float(e6[0]), 0.0), 0.01), float(angriffe[hn]["tief"]["t"]), Vector2.from_angle(fb).orthogonal() * sm]
							break
		if nur_reicht:
			if not sauber_reicht.is_empty() or not alle_reicht.is_empty():
				return {"reicht": [hn]}
			continue
		gewaehlt.append(art_ab)
		out[hn] = paar
		if am_platz and hn != "*" and float(_stoss(f, fb, a, biss, R, lagen[String(gewaehlt[0])][0], lagen[String(gewaehlt[0])][1], t, kt, tb, false, max_m, fein)[1]) > -float(R["tief"]) + fein + GLEICH:
			out["_offen"] = int(out.get("_offen", 0)) + 1     # vom Platz kommt die Spitze beim Treffer nicht an den Körper (wehr_am_platz zielt dann)
		# 438a „daneben“ ohne Abwehr: das Ziel bleibt in seiner Haltung stehen, der Angriff endet „daneben“ vor ihm; -1, wenn die
		# Spitze dabei im Körper stünde (der Angreifer steht schon zu nah): dann weicht das Ziel im Bild aus
		var fr := _stoss(f, fb, a, biss, R, leib_t, halt, t, kt, tb, true, max_m, fein)
		frei[hn] = snappedf(maxf(float(fr[0]), 0.0), 0.01) if float(fr[1]) >= 0.0 else -1.0
		# Film 14 und 17 (zwei Prüfer, 11.12.): geradeaus endete „daneben“ an Schwertspitze oder Schildkante und las sich als Biss in
		# die Waffe. Darum hält der Vorstoß beim „daneben“ von Schild und Waffe denselben Abstand wie vom Körper
		# Film 35 (Chef 13.12., 12:17: der rechte Wolf „hat das erste Mal auch ins Nirgendwo gebissen“, „steht falsch“; gemessen: er
		# ging seitlich am Ziel vorbei, 72° neben dem Helden in Grimmzahn hinein, und stand danach 58° neben seinem Ziel): der
		# seitliche Weg am Ziel vorbei (frei_seit) entfällt, jeder Beißer bleibt gerade wie Grimmzahn
		if not am_platz and float(fr[1]) >= 0.0:
			var ds := float(R["daneben_klein"]) if biss and f.hoehe < float(R["klein_m"]) else float(R["daneben"])
			frei[hn] = snappedf(maxf(float(_stoss(f, fb, a, biss, R, leib_t, halt, t, kt, tb, true, max_m, fein, false, 0.0, ds)[0]), 0.0), 0.01)
		wahl[hn] = gewaehlt
	if not out.is_empty() and not out.has("*"):     # ohne Nahangriff in den Regeln (die Spinne schießt dort): die kürzeste gemessene Weite
		var kurz := [INF, INF]
		for hn: String in out:
			kurz = [minf(kurz[0], out[hn][0]), minf(kurz[1], out[hn][1])]
		out["*"] = kurz
	if not namen.is_empty() and not out.is_empty():
		out["wehr"] = wahl
	if not out.is_empty():
		out["frei"] = frei
	if not seit.is_empty():
		out["seit"] = seit
	if not nied_t.is_empty() and not out.is_empty():
		var vorrang := nied_reicht.filter(func(x: Variant) -> bool: return x in nur_nied)
		out["niedrig"] = {"reicht": vorrang if not vorrang.is_empty() else nied_reicht, "t": nied_t}
	if not out.is_empty():
		out["reicht"] = sauber_reicht if not sauber_reicht.is_empty() else alle_reicht
		if not tief_alt.is_empty():
			out["tief"] = tief_alt
	if not stoesse.is_empty() and not out.is_empty():     # Stoß: Neigung je Bewegung und Tiefe je Treffer für das Bild, das kein Ziel rechnet
		out["neig"] = {}
		for hn: String in stoesse:
			out["neig"][hn] = float(stoesse[hn]["neig"])
		out["eindring"] = eindring
	if not frei_seit.is_empty():
		out["frei_seit"] = frei_seit
	if f.form.has("schwung") and not out.is_empty():
		out["schwung"] = _schwung_wahl(f, t, fb, out, heran, eng)
	if heran > GLEICH and not out.is_empty():
		out["heran"] = snappedf(heran, 0.01)
	return out


## 438a Teil 2: senkt [t] gegen den Angreifer [f] die Klinge? Wie das Bild (figur.gd _klinge_ziel, regeln/klinge.json): nur wer die
## gesenkte Haltung gemessen hat (form kampf „tief“), gegen einen Beißer, der ihn um ab_hoehe überragt
static var klinge_regel := {}
func klinge_tief(f: Figur, t: Figur) -> bool:
	if not (t.form.get("kampf", {}) as Dictionary).has("tief"):
		return false
	if klinge_regel.is_empty():
		klinge_regel = JSON.parse_string(FileAccess.get_file_as_string("res://regeln/klinge.json"))
	if f.hoehe < t.hoehe * float(klinge_regel.get("ab_hoehe", INF)):
		return false
	for hn: String in (f.form.get("angriffe", {}) as Dictionary):
		if bool(f.form["angriffe"][hn].get("biss", false)):
			return true
	return false


## die Haltung [h] (schild, waffe, glieder) mit gesenkter Klinge, wenn [tief] und gemessen (form „tief“: waffe, glieder)
static func gesenkt(h: Dictionary, tief: bool) -> Dictionary:
	if not tief or not h.has("tief"):
		return h
	var o := h.duplicate()
	o.merge(h["tief"], true)
	return o


## kleinste Höhe (m) einer gemessenen Kapselliste (spitze)
static func _min_hoch(kapseln: Array) -> float:
	var h := INF
	for c: Array in kapseln:
		h = minf(h, minf(float(c[2]), float(c[5])) - float(c[6]))
	return h


## stößt [f] im Angriff vor? Wer sich absetzt, und (438a, Sokrates 11.12., 10:50: „Er stößt im Biss vor wie jedes andere Tier“) wer
## beißt, auch wenn er sich nie absetzt (Grabhund: seine Schnauze käme sonst nur mit überlappenden Umrissen an den Körper)
func _stoesst(f: Figur) -> bool:
	if f.setzt_ab:
		return true
	# Schalter werte.json arena.vorstoss.sture_beisser; an seit Chef 11.12., 11:10 (👍 Telegram 5646), wege_15894 „stur“ nimmt den
	# Rückweg aus dem eigenen Vorstoß aus
	if not bool(W().get("vorstoss", {}).get("sture_beisser", false)):
		return false
	for hn: String in (f.form.get("angriffe", {}) as Dictionary):
		if bool(f.form["angriffe"][hn].get("biss", false)):
			return true
	return false


func _beisst(f: Figur) -> bool:
	for hn: String in (f.form.get("angriffe", {}) as Dictionary):
		if bool(f.form["angriffe"][hn].get("biss", false)):
			return true
	return false


## 438a Teil 2: steht der Schild der Haltung [halt] auf der Höhe eines Beißers der Höhe [hoch] (Unterkante nicht darüber) und liegt
## die Waffe nicht vor dem Schild (vorn = +x der Messung)? Ohne Schild oder Waffe: nein
static func wehr_tief(halt: Dictionary, hoch: float) -> bool:
	var s: Array = halt.get("schild", [])
	var w: Array = halt.get("waffe", [])
	if s.is_empty() or w.is_empty():
		return false
	var unten := INF
	var vorn_s := 0.0
	for c: Array in s:
		unten = minf(unten, minf(float(c[2]), float(c[5])))
		vorn_s += 0.5 * (float(c[0]) + float(c[3])) / s.size()
	var vorn_w := -INF
	for c: Array in w:
		vorn_w = maxf(vorn_w, maxf(float(c[0]), float(c[3])))
	return unten <= hoch and vorn_w <= vorn_s


## 438a: reihum durch die Abwehrbewegungen je Ziel (vorstoss)
var wehr_nr := {}
var wehr_probe := ""     # Messschalter (tests/schild_naehe_mess.gd): fängt der Schild, gilt diese Abwehr
var diag_an := false     # 438a Messwerkzeug: _stoss schreibt je zurückgenommener Weite nach diag, was ihn aufhielt
var diag := []


## 438a (Film 19, Tafel 07): wie steil der Schild einer Haltung [halt] steht, in Grad (90 = aufrecht, 0 = waagerecht wie ein Tablett),
## aus seinen gemessenen Durchmessern (form „schild“: Strecken über die Scheibe); 90 ohne Schild
static func schild_neigung(halt: Dictionary) -> float:
	var s: Array = halt.get("schild", [])
	var n := Vector3.ZERO
	for i: int in s.size():
		for j: int in range(i + 1, s.size()):
			var a := Vector3(s[i][3] - s[i][0], s[i][4] - s[i][1], s[i][5] - s[i][2])
			var b := Vector3(s[j][3] - s[j][0], s[j][4] - s[j][1], s[j][5] - s[j][2])
			var k := a.cross(b)
			if k.length() > n.length():     # das Paar, das am besten quer zueinander liegt
				n = k
	if n.length() < 1e-9:
		return 90.0
	return rad_to_deg(acos(clampf(absf(n.normalized().z), 0.0, 1.0)))


## Stoß (Chef 30.12.): die Stoßregel der Waffe, die [f] führt (Arena.stoss_regel); {} = er stößt nicht
static func _stoss_regel(f: Figur) -> Dictionary:
	return Arena.stoss_regel(f.kit if f.kit != "" else f.modell)


## Stoß (Chef 30.12.: „Das System muss per se abstrakt genug sein, um es auf jeden zu treffenden Körper und jede zu treffende Höhe
## anzupassen“): das gemessene Bild [a] eines Stoßes (spitze: Waffenlinie vom Griff zur Spitze, dreh: Drehpunkt) für ein Ziel mit dem
## Körper [leib_t] (Kapseln in der Ebene), gestoßen von [p] mit Blick [fb]. Die Waffenlinie wird um den Drehpunkt in der Ebene vor/hoch
## geneigt, bis die Spitze auf der Höhe des Rumpfs liegt: von den Körperteilen, über die die Stoßlinie in der Draufsicht führt, die
## dicksten (ab regel ziel_anteil des dicksten), davon das höchste; führt sie über keins, das nächste daneben. Höchstens regel
## neig_grad. Dazu „neig“ (Grad, + nach oben) und „eindring“ (m)
const ZIEL_PROBEN := [0.5, 0.25, 0.75, 0.0, 1.0]     # Stellen längs eines Körperteils, Rechengenauigkeit
static func stoss_bild(a: Dictionary, sr: Dictionary, leib_t: Array, p: Vector2, fb: float) -> Dictionary:
	var u := Vector2.from_angle(fb)
	var hoch := NAN
	var dick := 0.0     # das dickste Körperteil auf der Stoßlinie
	var neben := INF     # ohne eins auf der Linie: so weit liegt das nächste neben ihr
	var auf := []     # [Halbmesser, Höhe der Mitte]
	for c: Array in leib_t:
		var r := float(c[2])
		var mitte := 0.5 * ((c[0] as Vector3).z + (c[1] as Vector3).z)
		for g: float in ZIEL_PROBEN:
			var q: Vector3 = (c[0] as Vector3).lerp(c[1], g)
			var d := Vector2(q.x, q.y) - p
			var quer := absf(d.cross(u))
			if d.dot(u) <= 0.0:
				continue
			if quer <= r:
				auf.append([r, mitte])
				dick = maxf(dick, r)
				break
			elif auf.is_empty() and quer - r < neben - GLEICH:
				neben = quer - r
				hoch = mitte
	if not auf.is_empty():
		hoch = -INF
		for e: Array in auf:
			if float(e[0]) >= float(sr["ziel_anteil"]) * dick - GLEICH:
				hoch = maxf(hoch, float(e[1]))
	var dreh := Vector2(float(a["dreh"][0]), float(a["dreh"][2]))     # vor, hoch
	var sp: Array = a["spitze"][0]
	var arm := Vector2(float(sp[3]), float(sp[5])) - dreh     # vom Drehpunkt zur Spitze
	var neig := 0.0
	if not is_nan(hoch) and arm.length() > GLEICH:
		neig = snappedf(clampf(rad_to_deg(asin(clampf((hoch - dreh.y) / arm.length(), -1.0, 1.0)) - arm.angle()),
				float(sr["neig_grad"][0]), float(sr["neig_grad"][1])), 0.1)
	var out := a.duplicate()
	var linie := []
	for c: Array in a["spitze"]:
		var e := c.duplicate()
		for i: int in [0, 3]:
			var v := (Vector2(float(c[i]), float(c[i + 2])) - dreh).rotated(deg_to_rad(neig)) + dreh
			e[i] = v.x
			e[i + 2] = v.y
		linie.append(e)
	out["spitze"] = linie
	out["neig"] = neig
	out["eindring"] = float(sr["tief_m"])
	return out


## Stoß: so viel der Klinge [kl] (Kapseln in der Ebene, die erste von der Wurzel zur Spitze) steckt von der Spitze an ohne Lücke im
## Körper [leib], gemessen in Schritten [fein]; -1: die Spitze selbst ist nicht im Körper
static func klinge_im_leib(kl: Array, leib: Array, fein: float) -> float:
	var spitze: Vector3 = kl[0][1]
	var lang: float = (kl[0][0] as Vector3).distance_to(spitze)
	var s := 0.0
	while s <= lang + GLEICH:
		var q := spitze.move_toward(kl[0][0], s)
		var drin := false
		for c: Array in leib:
			if Geometry3D.get_closest_point_to_segment(q, c[0], c[1]).distance_to(q) <= float(c[2]):
				drin = true
				break
		if not drin:
			return s - fein if s > 0.0 else -1.0
		s += fein
	return lang


## ein Vorstoß von [f] (Blick [fb]) mit der Bewegung [a] gegen den Körper [leib_t] des Ziels [t] in der Haltung [halt] (schild,
## waffe): [Weite m, Lücke Spitze–Körper, Lücke Spitze–Schild] am Ende
func _stoss(f: Figur, fb: float, a: Dictionary, biss: bool, R: Dictionary, leib_t: Array, halt: Dictionary, t: Figur, kt: Array, tb: float,
		daneben: bool, max_m: float, fein: float, mit_waffe := false, seit := 0.0, luft_spitze := -1.0, rueck := 0.0) -> Array:
	if eilt:     # der Rest des Zugs läuft ohne Bild: auch die laufende Rechnung endet sofort, ihr Ergebnis sieht niemand
		return [0.0, INF, INF, INF, INF]
	if diag_an or a.has("nur_reicht"):
		return _stoss_roh(f, fb, a, biss, R, leib_t, halt, t, kt, tb, daneben, max_m, fein, mit_waffe, seit, luft_spitze, rueck)
	# 438a Teil 2 (gemessen 13.12.: ein Biss auf den Helden mit Schild rechnete 0,4 bis 0,9 s, dieselben Vorstöße je Angriff zwei-
	# bis dreimal; Sokrates 15:41 nach Chef 12.12., 12:29 „flüssig entscheidet“): dieselbe Frage bei derselben Lage aller Figuren
	# rechnet die Ebene nur einmal. Der Schlüssel nennt alles, wovon das Ergebnis abhängt; die Formen der Figuren stehen fest
	var lage := []
	for x: Figur in figuren:
		lage.append([x.id, x.p, _bild_blick(x), x.fort])
	var key := [f.id, f.p, fb, a, biss, leib_t, halt, t.id, t.p, tb, daneben, max_m, fein, mit_waffe, seit, luft_spitze, rueck, lage]
	_stoss_schloss.lock()
	var da: Variant = _stoss_merk.get(key)
	_stoss_schloss.unlock()
	if da != null:
		return (da as Array).duplicate()
	var erg := _stoss_roh(f, fb, a, biss, R, leib_t, halt, t, kt, tb, daneben, max_m, fein, mit_waffe, seit, luft_spitze, rueck)
	_stoss_schloss.lock()
	if _stoss_merk.size() >= STOSS_MERK_MAX:
		_stoss_merk.clear()
	_stoss_merk[key] = erg.duplicate()
	_stoss_schloss.unlock()
	return erg


static var _stopp_cfg := {}
static var _klinge_ab_tab := {}
static var _griff_r_tab := {}
static var _ohne_stich_tab := []
static var _griff_r := 0.0
static var _griff_vorlauf_s := 0.0
static var _griff_schritt_s := 0.0
static func _stopp_laden() -> void:
	if _stopp_cfg.is_empty() and FileAccess.file_exists("res://regeln/waffen_stopp.json"):
		var roh: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://regeln/waffen_stopp.json"))
		if roh is Dictionary:
			_stopp_cfg = roh
			_klinge_ab_tab = {}
			var ka: Dictionary = _stopp_cfg.get("klinge_ab", {})
			for k: Variant in ka:
				_klinge_ab_tab[String(k).to_lower()] = ka[k]
			_griff_r_tab = {}
			var gr: Dictionary = _stopp_cfg.get("griff_r_je", {})
			for k: Variant in gr:
				_griff_r_tab[String(k).to_lower()] = gr[k]
			_ohne_stich_tab = (_stopp_cfg.get("ohne_stich", []) as Array).map(func(x: Variant) -> String: return String(x).to_lower())
			_griff_r = float(_stopp_cfg.get("griff_r_m", 0.0))
			_griff_vorlauf_s = float(_stopp_cfg.get("griff_vorlauf_s", 0.0))
			_griff_schritt_s = float(_stopp_cfg.get("griff_schritt_s", 0.03))


## Anteil ab Griffmitte bis Spitze (regeln/waffen_stopp.json „klinge_ab“), ab dem die Klinge trifft; der Griff bleibt vor dem Körper
static func _klinge_ab(key: String) -> float:
	_stopp_laden()
	if _klinge_ab_tab.is_empty():
		return 0.0
	var lk := key.to_lower()
	var teil := lk.get_slice(":", lk.get_slice_count(":") - 1) if lk.contains(":") else lk
	return float(_klinge_ab_tab.get(teil, _klinge_ab_tab.get(lk, _klinge_ab_tab.get("*", 0.0))))


## Halbmesser (m) von Griff/Parierstange/Faust der Waffe in der Ebenenplanung
static func _griff_r_von(key: String) -> float:
	_stopp_laden()
	var lk := key.to_lower()
	var teil := lk.get_slice(":", lk.get_slice_count(":") - 1) if lk.contains(":") else lk
	return float(_griff_r_tab.get(teil, _griff_r_tab.get(lk, _griff_r_tab.get("*", _griff_r))))


## Waffen ohne Stichspitze vorn (regeln/waffen_stopp.json „ohne_stich“): Stich entfällt
static func _ohne_stich(key: String) -> bool:
	_stopp_laden()
	var lk := key.to_lower()
	var teil := lk.get_slice(":", lk.get_slice_count(":") - 1) if lk.contains(":") else lk
	return lk in _ohne_stich_tab or teil in _ohne_stich_tab


## Griffbahn eines Schwungs im Zeitfenster [t_von, t_bis] als Kapseln mit Halbmesser [gr_r]
static func _griff_bahn(sw: Dictionary, t_von: float, t_bis: float, ab_k: float, gr_r: float) -> Array:
	var out := []
	var letzt := -INF
	for bild: Array in (sw.get("bahn", []) as Array):
		var t := float(bild[0])
		if t < t_von - GLEICH or t > t_bis + GLEICH:
			continue
		if t - letzt < _griff_schritt_s and absf(t - t_bis) > _griff_schritt_s:
			continue
		letzt = t
		# Hat die Waffe eine Linie ohne Dicke, ist nur sie der Griff; die dicken Teile daneben sind das Blatt (Großaxt, K1-038)
		var linie: bool = (bild[1] as Array).any(func(k: Array) -> bool: return float(k[2]) <= GLEICH)
		for c: Array in (bild[1] as Array):
			if linie and float(c[2]) > GLEICH:
				continue
			var p0: Vector3 = c[0]
			var p1: Vector3 = c[1]
			if p0.distance_to(p1) > GLEICH:
				var pm := p0.lerp(p1, ab_k)
				out.append([p0.x, p0.y, p0.z, pm.x, pm.y, pm.z, gr_r])
	return out


## die erste Weite ab [w] in Schritten [fein], an der die Waffe [sp] (Bild der Bewegung, vor [ab] in Richtung [u]) dem Körper [leib]
## auf [bis] nahe kommt; über [max_m], wenn an keiner. Je Schritt ändert sich die Lücke höchstens um fein: Schritte, die [bis] noch
## nicht erreichen können, werden übersprungen. Auf dem ganzen Weg bleiben Höhe der Waffe und ihr Abstand quer zu ihm gleich:
## Körperteile, die dort schon weiter als [bis] weg sind, werden gar nicht erst gerechnet
static func _weite_bis(sp: Array, ab: Vector2, u: Vector2, fb: float, leib: Array, w: float, max_m: float, fein: float, bis: float) -> float:
	var n := u.orthogonal()
	var lo := Vector2.INF     # Raum der Waffe quer zum Weg und in der Höhe, um [bis] erweitert
	var hi := -Vector2.INF
	for c: Array in form_bei(sp, ab, fb):
		var rand_c := Vector2.ONE * (float(c[2]) + bis + FORM_GROB)
		for i: int in 2:
			var e := Vector2(n.x * c[i].x + n.y * c[i].y, c[i].z)
			lo = lo.min(e - rand_c)
			hi = hi.max(e + rand_c)
	var nah := []
	for c: Array in leib:
		var a: Vector3 = c[0]
		var b: Vector3 = c[1]
		var r: float = c[2]
		if maxf(a.z, b.z) + r < lo.y or minf(a.z, b.z) - r > hi.y:
			continue
		var qa := n.x * a.x + n.y * a.y
		var qb := n.x * b.x + n.y * b.y
		if maxf(qa, qb) + r >= lo.x and minf(qa, qb) - r <= hi.x:
			nah.append(c)
	if nah.is_empty():
		return INF
	while w <= max_m + GLEICH:
		var l := form_luecke(form_bei(sp, ab + u * w, fb), nah)
		if l <= bis:
			break
		w += fein
		for _j: int in maxi(0, int(floor((l - bis) / fein - 0.01))):
			w += fein
	return w


const STOSS_MERK_MAX := 4000     # Einträge; darüber beginnt die Merkliste neu (Speicher, keine Spielzahl)
var _stoss_merk := {}
var _stoss_schloss := Mutex.new()
func _stoss_roh(f: Figur, fb: float, a: Dictionary, biss: bool, R: Dictionary, leib_t: Array, halt: Dictionary, t: Figur, kt: Array, tb: float,
		daneben: bool, max_m: float, fein: float, mit_waffe := false, seit := 0.0, luft_spitze := -1.0, rueck := 0.0) -> Array:
	var u := Vector2.from_angle(fb)
	var ab := f.p + u.orthogonal() * seit     # [seit]: der Vorstoß geht um so viel seitlich versetzt (vorstoss „seit“)
	var schild := form_bei(halt.get("schild", []), t.p, tb)
	var waffe := form_bei(halt.get("waffe", []), t.p, tb)
	# 438a: wer keinen Schild führt, hält dem Treffer eines Bisses nichts entgegen (Wolf gegen den Stab: der Biss endete 0,17 m vor
	# dem Körper); daneben fängt ihn die Waffe wie bisher
	# [mit_waffe]: die Parade mit der Waffe fängt auch den Hieb
	var hind := schild + (waffe if mit_waffe or (biss and (daneben or not schild.is_empty())) else [])
	var luft := float(R["luft"])
	var soll := -float(R["tief"])
	if daneben:
		soll = float(R["daneben_klein"]) if biss and f.hoehe < float(R["klein_m"]) else float(R["daneben"])
	# 438a, gemessen und zurückgenommen: ohne die Bedingung „eigener Punkt und Körpermitte vor dem Umriss des Ziels“ kämen Egel,
	# Fledermaus, Ratte an den Körper (treffer_koerper_438a 390 → 340 offen), wege_15894 zählt das aber als „durch“ (56 statt 2)
	# 438a Teil 2, Chef 12.12., 22:50 „Ja zu 1“ (Schalter arena.vorstoss.biss.im_umriss, an): im Biss dürfen eigener Punkt und Körpermitte
	# in den Umriss des Ziels; der Leib bleibt wie immer „luft“ vor dem Körper
	var sp_roh: Array = a["spitze"]
	var leib_roh: Array = a.get("leib", [])
	var fkey := f.kit if f.kit != "" else f.modell
	var ab_k := 0.0 if biss or bool(a.get("stich", false)) else _klinge_ab(fkey)
	if ab_k > 0.0:
		var kl: Array = []
		var gr: Array = []
		var gr_st := _griff_r_von(fkey)
		for c: Array in sp_roh:
			var p0 := Vector3(float(c[0]), float(c[1]), float(c[2]))
			var p1 := Vector3(float(c[3]), float(c[4]), float(c[5]))
			if p0.distance_to(p1) > GLEICH and float(c[6]) <= GLEICH:
				var pm := p0.lerp(p1, ab_k)
				kl.append([pm.x, pm.y, pm.z, p1.x, p1.y, p1.z, c[6]])
				gr.append([p0.x, p0.y, p0.z, pm.x, pm.y, pm.z, gr_st])
			else:
				kl.append(c)
		if not gr.is_empty():
			sp_roh = kl
			leib_roh = leib_roh + gr
	if not biss:
		var gb_roh: Array = a.get("griff_bahn", [])
		if not gb_roh.is_empty():
			leib_roh = leib_roh + gb_roh
	var im_umriss := biss and bool(R.get("im_umriss", false))
	var w := 0.0
	var best := 0.0
	var best_l := INF
	var da := false
	# Rechenzeit (Stoß, nur die Frage „kommt er an“, _reicht_hier): kommt die Spitze auf dem ganzen Weg nie so nah, wie ein Treffer
	# zählt (soll und ein Schritt, _vorstoss_in), ist die Antwort nein; die engste Stelle zu suchen, ändert daran nichts. Bleibt sie
	# noch um den weitesten seitlichen Versatz (a „nur_reicht“) weiter weg, kommt sie auch versetzt nicht an: Weite INF
	if a.has("nur_reicht"):
		var zaehlt := soll + fein + GLEICH
		w = _weite_bis(sp_roh, ab, u, fb, leib_t, w, max_m, fein, zaehlt + float(a["nur_reicht"]))
		if w > max_m + GLEICH:
			return [INF, INF, INF, INF, -INF]
		w = _weite_bis(sp_roh, ab, u, fb, leib_t, w, max_m, fein, zaehlt)
		if w > max_m + GLEICH:
			return [0.0, INF, INF, INF, -INF]
	# Rechenzeit (438a Teil 2): die Spitze rückt je Schritt um fein vor, die Lücke ändert sich je Schritt höchstens um fein. Der
	# erste Durchgang überspringt darum die Schritte, an denen sie soll noch nicht erreichen kann, und findet denselben ersten
	# Schritt mit Lücke <= soll; erreicht er soll nie, rechnet der Durchgang darunter wie bisher jeden Schritt (kleinste Lücke)
	if not diag_an:
		w = _weite_bis(sp_roh, ab, u, fb, leib_t, w, max_m, fein, soll)
		da = w <= max_m + GLEICH
	if not da:
		w = 0.0
	while not da and w <= max_m + GLEICH:
		var l := form_luecke(form_bei(sp_roh, ab + u * w, fb), leib_t)
		if l < best_l:
			best_l = l
			best = w
		if l <= soll:
			da = true
			break
		w += fein
	# Stoß (Chef 29.12.: die Spitze dringt sichtbar ein): nach der ersten Berührung weiter, bis so viel Klinge im Körper steckt, wie
	# die Waffe eindringt (a „eindring“, klinge_im_leib); tritt die Spitze vorher wieder aus (dünner Körper), bleibt sie am tiefsten Punkt
	if da and not daneben and a.has("eindring"):
		var w_tief := w
		var tief_da := klinge_im_leib(form_bei(sp_roh, ab + u * w, fb), leib_t, fein)
		var x := w
		var klinge := Vector3(sp_roh[0][0], sp_roh[0][1], sp_roh[0][2]).distance_to(Vector3(sp_roh[0][3], sp_roh[0][4], sp_roh[0][5]))
		while tief_da < float(a["eindring"]) and x + fein <= max_m + GLEICH and x - w <= klinge:
			x += fein
			var tief_x := klinge_im_leib(form_bei(sp_roh, ab + u * x, fb), leib_t, fein)
			if tief_x > tief_da:
				tief_da = tief_x
				w_tief = x
			elif tief_x < 0.0 and tief_da > 0.0:
				break
		w = w_tief
	# 438a (sturz_kampf_438a, GRIMM: der Söldner stand 0,9 m neben dem Helden, der breite Umriss Grimmzahns kam an ihm nicht vorbei,
	# der Biss endete 0,3 m vor dem Helden): andere Figuren sperren den Vorstoß mit ihrer gemessenen Körperform („luft“ davor), nur
	# ohne Messung mit dem Umriss; Hindernisse wie bisher
	var mit_form := [t]
	var andere := []
	for x: Figur in (figuren if maxf(w, best) > GLEICH or rueck > 0.0 else []):     # Rechenzeit: ohne Weg fragt niemand danach
		if x != f and x != t and not x.fort and not (x.form.get("koerper", []) as Array).is_empty():
			# Konrad 14.12. (wolf_mess_438 „Wolf in Wolf“ 0,10 m, „Wölfe durcheinander“): die eigene Seite sperrt den Vorstoß mit ihrem
			# Umriss (frei_fuer), wie wolf_mess_438 und wege_15894 messen; die Form gilt nur für die andere Seite (438a, Söldner neben dem Helden)
			if x.seite != f.seite:
				mit_form.append(x)
			andere += form_bei((x.form.get("koerper", []) as Array) + (x.form.get("glieder", []) as Array), x.p, _bild_blick(x))
	# 438a Teil 2 (Goblin von schräg, Grak von hinten: der Aufschlag ihres Hiebs liegt weiter vorn als das Ziel steht, die Klinge
	# schlägt hinter dem Körper durch die Luft): [rueck] > 0 sucht rückwärts, bis die Spitze am Körper ist; nur, wenn der Platz frei ist
	if not da and rueck > 0.0:
		var wr := -fein
		while wr >= -rueck - GLEICH:
			var qr := ab + u * wr
			var spr := form_bei(sp_roh, qr, fb)
			if form_luecke(spr, leib_t) <= soll:
				var lbr := form_bei(leib_roh, qr, fb)
				var eng_r := minf(form_luecke(lbr, leib_t + hind), form_luecke(spr, hind))
				if eng_r >= luft and frei_fuer(f, kapsel_bei(f, qr, fb), mit_form) and form_luecke(lbr + spr, andere) >= luft:
					return [wr, form_luecke(spr, leib_t), form_luecke(spr, schild), form_luecke(spr, waffe), eng_r]
			wr -= fein
	if not da:
		w = best
	while w > GLEICH:
		var q := ab + u * w
		var leib := form_bei(leib_roh, q, fb)
		var spitze := form_bei(sp_roh, q, fb)
		var k := kapsel_bei(f, q, fb)
		var eng := minf(form_luecke(leib, leib_t + hind), form_luecke(spitze, hind))
		if eng >= luft and (luft_spitze < 0.0 or form_luecke(spitze, schild + waffe) >= luft_spitze) and frei_fuer(f, k, mit_form) \
				and form_luecke(leib + spitze, andere) >= luft \
				and (im_umriss or (Arena.punkt_kapsel(q, kt) >= float(kt[2]) and Arena.punkt_kapsel(0.5 * (k[0] + k[1]), kt) >= float(kt[2]))):
			break
		if diag_an:     # 438a Messwerkzeug (tests/treffer_grund_438a.gd): was hält den Vorstoß bei dieser Weite auf?
			diag.append([snappedf(w, 0.01), {"Leib an Körper": form_luecke(leib, leib_t) < luft, "Leib an Schild/Waffe": form_luecke(leib, hind) < luft,
					"Spitze an Schild/Waffe": form_luecke(spitze, hind) < luft, "andere Figur": not frei_fuer(f, k, mit_form) or form_luecke(leib + spitze, andere) < luft,
					"eigener Punkt im Umriss": Arena.punkt_kapsel(q, kt) < float(kt[2]), "Körpermitte im Umriss": Arena.punkt_kapsel(0.5 * (k[0] + k[1]), kt) < float(kt[2])}])
		w -= fein
		# wie oben: fehlt dem Leib noch mehr als ein Schritt bis „luft“, bleibt es auch an den nächsten Schritten zu eng
		for _j: int in (0 if diag_an else maxi(0, int(floor((luft - eng) / fein - 0.01)))):
			if w <= GLEICH:
				break
			w -= fein
	w = maxf(w, 0.0)
	var lb_w := form_bei(leib_roh, ab + u * w, fb)
	var sp := form_bei(sp_roh, ab + u * w, fb)
	var eng_w := minf(form_luecke(lb_w, leib_t + hind), form_luecke(sp, hind))
	if not biss and not daneben and rueck > 0.0 and w <= GLEICH and (eng_w < luft or form_luecke(sp, leib_t) > soll):
		var zh: Dictionary = R.get("zweihand", {})
		var luft_r := float(zh["luft_m"]) if not zh.is_empty() and rueck >= float(zh["rueck_m"]) and eng_w < -float(zh["eng_m"]) else luft
		var wr := -fein
		while wr >= -rueck - GLEICH:
			var qr := ab + u * wr
			var spr := form_bei(sp_roh, qr, fb)
			if form_luecke(spr, leib_t) > soll:
				break
			var lbr := form_bei(leib_roh, qr, fb)
			var eng_r := minf(form_luecke(lbr, leib_t + hind), form_luecke(spr, hind))
			if eng_r >= luft_r and (luft_spitze < 0.0 or form_luecke(spr, schild + waffe) >= luft_spitze) \
					and frei_fuer(f, kapsel_bei(f, qr, fb), mit_form) and form_luecke(lbr + spr, andere) >= luft:
				return [wr, form_luecke(spr, leib_t), form_luecke(spr, schild), form_luecke(spr, waffe), eng_r]
			wr -= fein
	# Stoß: steckt die Spitze nicht im Körper (zu nah: sie ist hindurch; oder nur die Schneide streift ihn), ist das kein sauberer Stoß
	if not daneben and a.has("eindring") and klinge_im_leib(sp, leib_t, fein) <= 0.0:
		eng_w = -INF
	return [w, form_luecke(sp, leib_t), form_luecke(sp, schild), form_luecke(sp, waffe), eng_w]


## (10) Schwung (Chef 20.12., 17:11: Hiebe, die keinen Kumpel treffen). Bis dahin prüfte die Ebene andere Figuren nur im Bild des Aufschlags;
## Ausholen und Durchschwung gingen bis 20 cm durch den Nachbarn. Jetzt kennt sie die ganze Bahn der Waffe (Arena.form_schwung)
func _schwung_regel(k: String) -> float:
	return float((W().get("vorstoss", {}).get("schwung", {}) as Dictionary).get(k, 0.0))


## Körper von [x] mit Armen (Kapseln in der Ebene), an [p] mit Blick [b]; leer ohne Messung
static func _leib_bei(x: Figur, p: Vector2, b: float) -> Array:
	return form_bei((x.form.get("koerper", []) as Array) + (x.form.get("glieder", []) as Array) + (x.form.get("arme", []) as Array), p, b)


## kleinste Lücke der Waffe von [f] (an [p], Blick [b]) im ganzen Hieb [hn] zu den Kapseln [wen]; INF ohne gemessenen Schwung. Der Vorstoß
## [vor] geht bis zum Aufschlag hin und danach bis [rest] zurück, mit denselben Kurven wie das Bild (figur.gd _ebene_angriff). Gerechnet
## im Raum von [f] (x vor, y seit, z hoch). Ist eine Lücke unter [genug] gefunden, hört sie auf
static func schwung_luecke(f: Figur, p: Vector2, b: float, hn: String, vor: Vector2, rest: Vector2, wen: Array, genug := -INF) -> float:
	var sw: Dictionary = (f.form.get("schwung", {}) as Dictionary).get(hn, {})
	if sw.is_empty() or wen.is_empty():
		return INF
	var u := Vector2.from_angle(b)
	var s := Vector2(u.y, -u.x)     # wie form_bei
	var v := Vector3(vor.dot(u), vor.dot(s), 0.0)
	var r := Vector3(rest.dot(u), rest.dot(s), 0.0)
	var weit := float(sw["weit"]) + maxf(v.length(), r.length())
	var m := INF
	var ziele := []
	for c: Array in wen:
		var d0 := Vector2(c[0].x, c[0].y) - p
		var d1 := Vector2(c[1].x, c[1].y) - p
		var a3 := Vector3(d0.dot(u), d0.dot(s), c[0].z)
		var b3 := Vector3(d1.dot(u), d1.dot(s), c[1].z)
		var mitte := 0.5 * (a3 + b3)
		var halb := 0.5 * a3.distance_to(b3) + float(c[2])
		var fern := Vector2(mitte.x, mitte.y).length() - halb - weit
		if fern >= 0.0 and fern >= _schwung_fern():     # so weit reicht keine Stelle der Bahn
			m = minf(m, fern)
		else:
			ziele.append([a3, b3, float(c[2]), mitte, halb])
	if ziele.is_empty():
		return m
	var auf := maxf(float(f.form["angriffe"][hn]["t"]), GLEICH)
	var ende := maxf(float(sw["s"]) - auf, GLEICH)
	for bild: Array in sw["bahn"]:
		var t: float = bild[0]
		var q := v * sin(0.5 * PI * t / auf) if t < auf else r + (v - r) * (0.5 + 0.5 * cos(PI * minf((t - auf) / ende, 1.0)))
		for w: Array in bild[1]:
			var wm: Vector3 = w[3] + q
			for c: Array in ziele:
				# wie form_luecke: was schon mit der Hüllkugel weiter weg ist, wird nicht gerechnet
				if wm.distance_to(c[3]) - float(w[4]) - float(c[4]) < m:
					m = minf(m, _strecken_raum(w[0] + q, w[1] + q, c[0], c[1]) - float(w[2]) - float(c[2]))
					if m < genug:
						return m
	return m


## ab dieser Lücke zählt eine Figur nicht mehr als im Weg des Schwungs (arena.vorstoss.schwung.luft_m)
static func _schwung_fern() -> float:
	return float((W().get("vorstoss", {}).get("schwung", {}) as Dictionary).get("luft_m", 0.0))


## die Hiebe, unter denen das Bild wählt: von denen, die das Ziel erreichen, die ohne Berührung eines anderen; gibt es keinen, der, der am
## wenigsten in ihn geht. [vs]: Ergebnis von _vorstoss_in, [heran]: so weit tritt er vorher heran
func _schwung_wahl(f: Figur, t: Figur, fb: float, vs: Dictionary, heran: float, eng := {}) -> Array:
	var tief: Dictionary = vs.get("tief", {})
	var namen: Array = (vs["niedrig"] as Dictionary)["reicht"] if vs.has("niedrig") else (vs["reicht"] as Array) + tief.keys()
	if namen.is_empty():
		var fkey := f.kit if f.kit != "" else f.modell
		namen = (f.form["angriffe"] as Dictionary).keys().filter(func(hn: String) -> bool: return not (hn == "Stich" and _ohne_stich(fkey)))
	var andere := []
	for x: Figur in figuren:
		if x != f and x != t and not x.fort:
			andere += _leib_bei(x, x.p, _bild_blick(x))
	var u := Vector2.from_angle(fb)
	var frei := []
	var best := ""
	var best_l := -INF
	for hn: String in namen:
		if not vs.has(hn):
			continue
		var treffer: Vector2 = u * float(vs[hn][0]) + (vs.get("seit", {}) as Dictionary).get(hn, Vector2.ZERO)
		if tief.has(hn) and not hn in (vs["reicht"] as Array):
			treffer = u * float(tief[hn][0]) + tief[hn][2]
		var l := INF
		for vor: Vector2 in [treffer, u * float(vs[hn][1])]:
			l = minf(l, schwung_luecke(f, f.p, fb, hn, vor, u * minf(heran, maxf(vor.dot(u), 0.0)), andere))
		if l >= _schwung_regel("luft_m"):
			frei.append(hn)
		if l > best_l or best == "":
			best_l = l
			best = hn
	# Chef 20.12. „Ja, so bauen – aber mit festem Rahmen“: der enge Stich nur, wenn ein Kumpel den anderen Hieben im Weg steht
	var nur_eng: Array = W()["vorstoss"]["schwung"].get("nur_eng", [])
	# Chef 21.12., 17:58 („Ja, Stich ändern“): ist kein Hieb frei, geht der enge Hieb seitlich versetzt (eng_seit_m, der Reihe nach),
	# wenn er noch an den Körper kommt: der erste Versatz, mit dem er frei ist, sonst der mit der größten Lücke, wenn sie größer ist
	# als ohne Versatz. Das Bild geht den Versatz bei Treffer und Fehlschlag mit („seit“, „seit_immer“)
	if frei.is_empty():
		var luft_s := _schwung_regel("luft_m")
		var eng_kand := nur_eng.filter(func(x: String) -> bool: return x in namen)
		for hn: String in namen:
			if not hn in eng_kand:
				eng_kand.append(hn)
		var best_gut := [best_l, 0.0, Vector2.ZERO, ""]     # Lücke, Weite, Versatz, Hieb
		for hn: String in eng_kand:
			if not vs.has(hn) or not eng.has(hn):
				continue
			for sm: float in (W()["vorstoss"]["schwung"].get("eng_seit_m", []) as Array):
				var w: float = (eng[hn] as Callable).call(sm)
				if w < 0.0:
					continue
				var ab := u.orthogonal() * sm
				var l := INF
				for vor: Vector2 in [u * w + ab, u * float(vs[hn][1]) + ab]:
					l = minf(l, schwung_luecke(f, f.p, fb, hn, vor, u * minf(heran, maxf(vor.dot(u), 0.0)), andere))
				if l > float(best_gut[0]):
					best_gut = [l, w, ab, hn]
				if l >= luft_s:
					vs[hn] = [w, vs[hn][1]]
					if not vs.has("seit"):
						vs["seit"] = {}
					vs["seit"][hn] = ab
					vs["seit_immer"] = [hn]
					return [hn]
		if float(best_gut[0]) < luft_s and not vs.has("niedrig"):
			var fkey := f.kit if f.kit != "" else f.modell
			for hn: String in (f.form["angriffe"] as Dictionary):
				if hn in namen or not vs.has(hn) or (hn == "Stich" and _ohne_stich(fkey)):
					continue
				var sv: Vector2 = (vs.get("seit", {}) as Dictionary).get(hn, Vector2.ZERO)
				var l := INF
				for vor: Vector2 in [u * float(vs[hn][0]) + sv, u * float(vs[hn][1])]:
					l = minf(l, schwung_luecke(f, f.p, fb, hn, vor, u * minf(heran, maxf(vor.dot(u), 0.0)), andere))
				if l >= luft_s:
					return [hn]
				if l > float(best_gut[0]):
					best_gut = [l, float(vs[hn][0]), sv, hn]
		if String(best_gut[3]) != "":
			var bhn := String(best_gut[3])
			vs[bhn] = [float(best_gut[1]), vs[bhn][1]]
			if not vs.has("seit"):
				vs["seit"] = {}
			vs["seit"][bhn] = best_gut[2]
			vs["seit_immer"] = [bhn]
			return [bhn]
	var weite: Array = frei.filter(func(x: String) -> bool: return not x in nur_eng)
	return weite if not weite.is_empty() else (frei if not frei.is_empty() else ([best] if best != "" else []))


## 438a: Abwehrart je Figur fest vorgegeben (Tests ohne Regelblatt)
var abwehr_fest := {}


## die Abwehr aus [namen] (in ihrer Reihe), bei der die Waffe von [f] im Hieb [hn] dem Schild von [t] im Bild am nächsten kommt
## (werte.json arena.schild_naehe_je_art, gemessen mit tests/schild_naehe_mess.gd); was höchstens arena.vorstoss.schild_naehe_gleich_m
## hinter der besten liegt, gilt als gleich gut, davon die erste der Reihe (so wechselt die Bewegung weiter); "" ohne Messung
func _schild_wahl(f: Figur, t: Figur, hn: String, namen: Array) -> String:
	var je: Dictionary = (f.form.get("schild_naehe", {}) as Dictionary).get(t.modell, {}).get(hn, {})
	var best := INF
	for nm: String in namen:
		if je.has(nm):
			best = minf(best, float(je[nm]))
	for nm: String in namen:
		if je.has(nm) and float(je[nm]) <= best + float(Arena.w()["vorstoss"].get("schild_naehe_gleich_m", 0.0)):
			return nm
	return ""


## 438a: womit [t] nach der Regel abwehrt: „Schild“, „Waffe“, „Ausweichen“; "" ohne Regelblatt (Gegner, Ebene allein im Test)
func abwehr_art(t: Figur) -> String:
	if abwehr_fest.has(t.id):
		return String(abwehr_fest[t.id])
	if mars == null or not mars.has_method("abwehr_name"):
		return ""
	return String(mars.abwehr_name(t.id))


## Absetzen (Regelseite 5): absetzen_schritte rückwärts vom Feind [von] weg, sonst schräg rückwärts (Arena.SCHRAEG_GRAD), Blick zum
## Feind, nie den Rücken; Untote und Krogg nie
func absetzen(f: Figur, von: Figur, schritte := -1) -> int:
	if not f.setzt_ab:
		_log("bleibt", f)
		return 0
	if schritte < 0:
		schritte = int(W()["absetzen_schritte"])
	var s := float(W()["schritt_m"])
	var zum := func(q: Vector2) -> float: return (von.p - q).angle()
	var n := 0
	for i in schritte:
		var weg := (f.p - von.p).normalized()
		var ok := false
		for g: float in [0.0, Arena.SCHRAEG_GRAD, -Arena.SCHRAEG_GRAD]:
			var q := f.p + weg.rotated(deg_to_rad(g)) * s
			var b: float = zum.call(q)
			if stellung_frei(f, q, b):
				f.p = q
				f.blick = b
				_log("absetzen", f)
				ok = true
				break
		if not ok:
			break
		n += 1
	return n


## Raum und Flucht R1, R2 (docs/regeln/raum-flucht.md, Chef 08.12., 10:20): Zurückweichen ist freies Gehen nach hinten. [f] geht
## höchstens [schritte] Schritte weg vom nächsten Feind, Blick zu ihm (nie den Rücken), gerade oder schräg; steht eine Figur im Weg,
## um sie herum (AUSWEICH_GRAD bis ±80°, Frage 2 A); der Rand ist eine Wand (stellung_frei ohne Flucht), kein Gleiten an ihm entlang. Unterwegs [bei_schritt].
## Gibt die Zahl der gegangenen Schritte
func zurueckweichen(f: Figur, schritte: int) -> int:
	var s := float(W()["schritt_m"])
	var n := 0
	for i in schritte:
		var feind := _naechster_feind(f)
		var weg := (f.p - feind.p).normalized() if feind != null and f.p.distance_to(feind.p) > GLEICH \
				else Vector2(-1.0 if f.seite == "PARTY" else 1.0, 0.0)
		var seite := 1.0 if rng.randf() < 0.5 else -1.0
		# weiter als schräg (Arena.SCHRAEG_GRAD) nur um eine Figur herum, nie am Rand entlang (R2: der Rand ist eine Wand)
		var q0 := f.p + weg * s
		var um_figur := not frei_fuer(f, kapsel_bei(f, q0, (feind.p - q0).angle() if feind != null else f.blick))
		var ok := false
		for g: float in AUSWEICH_GRAD:
			if absf(g) > Arena.SCHRAEG_GRAD and not um_figur:
				continue
			var q := f.p + weg.rotated(deg_to_rad(g * seite)) * s
			var b := (feind.p - q).angle() if feind != null else f.blick
			if stellung_frei(f, q, b):
				f.p = q
				f.blick = b
				_log("zurueck", f)
				ok = true
				break
		if not ok:
			break
		n += 1
		if bei_schritt.is_valid() and bool(bei_schritt.call(f, f.p)):
			_log("unterbrochen", f)
			break
	return n


## der nächste stehende Feind von [f] (null: keiner)
func _naechster_feind(f: Figur) -> Figur:
	var t: Figur = null
	for x: Figur in figuren:
		if x.seite != f.seite and not x.fort and (t == null or x.p.distance_to(f.p) < t.p.distance_to(f.p)):
			t = x
	return t


## Flucht (Regelseite 5): auf kürzestem freiem Weg zum Rand ohne Schrittgrenze, Blick in Wegrichtung; am Rand fort. Unterwegs
## [bei_schritt] (Wachschuss). Gibt true, wenn fort
func flucht(f: Figur) -> bool:
	if ort != "":
		return _flucht_ausgang(f)
	var ziele := []
	for i in rand.size():
		var q := Geometry2D.get_closest_point_to_segment(f.p, rand[i], rand[(i + 1) % rand.size()])
		ziele.append(q + (q - f.p).normalized() * float(f.k["r"]))
	ziele.sort_custom(func(a: Vector2, b: Vector2) -> bool: return f.p.distance_to(a) < f.p.distance_to(b))
	var vorwaerts := func(q: Vector2) -> float: return (q - f.p).angle() if q.distance_to(f.p) > GLEICH else f.blick
	for z: Vector2 in ziele:
		var zz: Vector2 = z
		var weg_blick := func(q: Vector2) -> float: return (zz - q).angle()
		drehen(f, weg_blick.call(f.p), true)
		for i in 200:
			if hinaus(f.p, kapsel(f)):
				f.fort = true
				_log("fort", f)
				return true
			if schritt(f, zz, "flucht", weg_blick, true) == "":
				break
			if bei_schritt.is_valid() and bool(bei_schritt.call(f, f.p)):
				_log("unterbrochen", f)
				return false
	return false


## Schritt 3 (R3, R4; Chef 08.12., 10:20 Frage 5: Ausgänge für alle): Flucht am vermessenen Kampfort: auf dem kürzesten freien Weg zu
## einem Ausgang und hinaus, ohne Schrittgrenze, Blick in Wegrichtung. Kein Weg (Sackgasse): er bleibt, Zeile „sackgasse“, false.
## [kein_ausweg] merkt es für die Regeln (mars.gd _fort)
var kein_ausweg := {}
const FLUCHT_VERSUCHE := 4     # Rechengrenze, keine Spielzahl
func _flucht_ausgang(f: Figur) -> bool:
	kein_ausweg.erase(f.id)
	for versuch in FLUCHT_VERSUCHE:     # neu planen, wenn ein Schritt des Wegs an der echten Form scheitert
		var pfad := weg_hinaus(f, versuch % 2 == 1)     # abwechselnd schmal (Breite) und weit (Umkreis) geplant
		if pfad.is_empty():
			continue
		var steckt := false
		for z: Vector2 in pfad:
			var zz: Vector2 = z
			var weg_blick := func(q: Vector2) -> float: return (zz - q).angle() if zz.distance_to(q) > GLEICH else f.blick
			drehen(f, weg_blick.call(f.p), true)
			for i in 200:
				if hinaus(f.p, kapsel(f)):
					f.fort = true
					_log("fort", f)
					return true
				if f.p.distance_to(zz) < GLEICH:
					break
				# kann er sich am Platz nicht in Wegrichtung drehen (lange Form an Wand oder Kulisse), geht er mit dem alten Blick los
				# und dreht, sobald Platz ist
				if schritt(f, zz, "flucht", weg_blick, true) == "" and schritt(f, zz, "flucht", func(_q: Vector2) -> float: return f.blick, true) == "":
					steckt = true
					break
				if bei_schritt.is_valid() and bool(bei_schritt.call(f, f.p)):
					_log("unterbrochen", f)
					return false
			if steckt:
				break
		if not steckt:
			break
	if hinaus(f.p, kapsel(f)):
		f.fort = true
		_log("fort", f)
		return true
	kein_ausweg[f.id] = true
	_log("sackgasse", f)
	return false


## Schussbahn mit Höhe (Regelseite 6): Strecke vom Schützen zum Ziel; jede Form darauf sperrt, außer sie ist mindestens schuss_ueber_m
## kleiner als der Schütze (dann geht der Schuss darüber); Hindernisse mit „sperrt Schuss“ ebenso nach Höhe. Gibt die sperrende
## Figur-Kennung oder Hindernis „hindernis“ zurück, "" frei
func bahn(f: Figur, t: Figur, von := Vector2.INF) -> String:
	var a := f.p if von == Vector2.INF else von
	var ueber := float(W()["schuss_ueber_m"])
	for x: Figur in figuren:
		if x == f or x == t or x.fort:
			continue
		var kx := kapsel(x)
		if Arena.strecke_strecke(a, t.p, kx[0], kx[1]) <= float(kx[2]) and x.hoehe > f.hoehe - ueber + GLEICH:
			return x.id
	for h: Dictionary in hindernisse:
		if bool(h.get("schuss", true)) and float(h.get("hoehe", 2.0)) > f.hoehe - ueber + GLEICH:
			if Weg.abstand(a, t.p, h) <= GLEICH if h.has("vieleck") else Arena.strecke_strecke(a, t.p, h["p"], h["p"]) <= float(h["r"]):
				return "hindernis"
	return ""


## Schuss: in Schussweite (ab dem eigenen Punkt bis zur Form des Ziels) und freie Bahn; sonst ein Seitschritt (Seite aus dem Seed),
## sonst ein anderes Ziel in Schussweite mit freier Bahn. Gibt das getroffene Ziel oder null
func schuss(f: Figur, t: Figur) -> Figur:
	if f.fern < 0.0:
		return null
	var in_weite := func(x: Figur) -> bool: return Arena.punkt_kapsel(f.p, kapsel(x)) - float(kapsel(x)[2]) <= f.fern + GLEICH
	if in_weite.call(t):
		var sperrt := bahn(f, t)
		if sperrt == "":
			drehen(f, (t.p - f.p).angle())
			_log("schuss", f, "ziel=%s ueber=%s" % [t.id, _ueberschossen(f, t)])
			return t
		var s := float(W()["schritt_m"])
		var quer := (t.p - f.p).normalized().orthogonal()
		var sg := 1.0 if rng.randf() < 0.5 else -1.0
		for z: float in [sg, -sg]:
			var q := f.p + quer * z * s
			var b := (t.p - q).angle()
			if stellung_frei(f, q, b) and bahn(f, t, q) == "":
				f.p = q
				f.blick = b
				_log("seitschritt", f, "sperrt=%s" % sperrt)
				_log("schuss", f, "ziel=%s ueber=%s" % [t.id, _ueberschossen(f, t)])
				return t
	for x: Figur in figuren:
		if x != t and x.seite != f.seite and not x.fort and in_weite.call(x) and bahn(f, x) == "":
			drehen(f, (x.p - f.p).angle())
			_log("schuss", f, "ziel=%s anderes_ziel=ja statt=%s ueber=%s" % [x.id, t.id, _ueberschossen(f, x)])
			return x
	_log("kein_schuss", f, "ziel=%s" % t.id)
	return null


## wer zwischen [f] und [t] steht und überschossen wird (kleiner als der Schütze − schuss_ueber_m)
func _ueberschossen(f: Figur, t: Figur) -> String:
	var ids := []
	for x: Figur in figuren:
		if x != f and x != t and not x.fort:
			var kx := kapsel(x)
			if Arena.strecke_strecke(f.p, t.p, kx[0], kx[1]) <= float(kx[2]):
				ids.append(x.id)
	return "-" if ids.is_empty() else ",".join(ids)


# --------------------------------------------------------------------------------------------------------------- MARS

## 2188.2 (d): die Ebene im Kampf. Figuren aus den Stehenden von [mars] (Punkt Arena.punkt, Modell Arena.modell), Blick aus dem
## letzten Stand; nach jeder Handlung die Punkte in mars.arena_punkte (bis 2188.5 schreibt kampfort.gd sie aus dem Bild nach)
var _mars_ref: WeakRef = null
var mars: RefCounted:
	get:
		return _mars_ref.get_ref() as RefCounted if _mars_ref != null else null
	set(v):
		_mars_ref = weakref(v) if v != null else null
var blicke := {}


## Seed der Ebene aus dem Würfel des Kampfs (Regelseite 7: ein Seed je Kampf), ohne Würfel 1
static func fuer(m: RefCounted) -> RefCounted:
	var sd := 1
	var d: Variant = m.get("dice")
	if d != null and d.get("rng") is RandomNumberGenerator:
		sd = int(d.rng.seed)
	var e: RefCounted = load("res://regeln/ebene.gd").new(sd)
	e.mars = m
	var k: Variant = m.get("kampfort")
	if k is String and e.ort_setzen(k):
		e.aufstellen_am_ort()
	return e


## 2.3 (Chef 09.12., 17:56; wie Fund 5 Berta): das Bedienfeld fragt im Faden des Bilds nach „nah“ (kerbbild.gd über kerbe.gd ab); nah
## liest die Figuren neu (_sync) und stellt Blick und Punkt kurz um. Seit die Regeln ihre Punkte aus der Ebene nehmen (teil, loesen),
## darf das nicht in ihre Rechnung fallen: es läuft immer nur ein Aufruf von außen zur selben Zeit
var _faden_schutz := Mutex.new()
## gedachte Plätze einer Vorschau (treffer_lage, geh_probe; unter _faden_schutz): Kennung → Punkt, gilt in _sync vor mars.arena_punkte.
## Das Bild liest mars.arena_punkte zugleich und darf sie nie sehen
var _probe := {}
var blick_sync := {}     # Blick je Figur beim letzten _sync (2188.4 Sichtung: stille Drehung melden)
func _sync() -> void:
	for f: Figur in figuren:
		blicke[f.id] = f.blick
	# Fund 5 Berta (09.12.): _sync läuft im Faden der Regeln (kampfort.gd _run), das Bild liest figuren zugleich (figur.gd
	# _ebene_form); darum die neue Liste erst bauen und dann tauschen, nie die gelesene leeren oder füllen
	var bau: Array = []
	for x: Variant in mars.all:
		if not x.standing():
			continue
		var key := _modell_key(x)
		var f := neu(x.id, x.side, key, _probe[x.id] if _probe.has(x.id) else Arena.punkt(mars, x), float(blicke.get(x.id, Arena.start_blick(mars, x))), bau)
		if x.monster != null:
			f.kit = Arena.kit_key(x)
		if x.monster == null and key.ends_with(":longsword") and x.main_weapon() == null:
			f.angriffe = [W()["angriffsarten"]["Faust"].merged({"name": "Faust"})]
		f.form = _form_fuer(x) if x.monster == null else _form_gegner(x)
		f.tempo = Arena.tempo(mars, x)
		if x.monster == null:
			f.hoehe_ziel = float(W()["hoehe_volk"].get(mars._volk(x), f.hoehe))
		f.denkweise = Arena.denkweise(x)
		blick_sync[f.id] = f.blick
	_liste_schutz.lock()
	figuren = bau
	_liste_schutz.unlock()


func _zurueck() -> void:
	_zuwenden()
	_drehungen_melden()
	mars.punkte_setzen(_punkte_figuren())
	for f: Figur in figuren:
		blicke[f.id] = f.blick


func _punkte_figuren() -> Dictionary:
	var punkte := {}
	for f: Figur in figuren:
		punkte[f.id] = f.p
	return punkte


## 2188.4 (C, Chef 06.12., Staffel a): ein Feld des Kerbensystems in Schritten der Ebene: [x] rückt [schritte] Schritte zu [ziel]
## heran (Regeln wie heranruecken, nie weiter weg, A3, A4), die Schritte gehen ans Bild; gibt den neuen Punkt zurück (mars.arena_punkte
## setzt kerbe.gd)
func feld(x: RefCounted, ziel: RefCounted, schritte: int) -> Vector2:
	_faden_schutz.lock()
	var erg := _feld_in(x, ziel, schritte)
	_faden_schutz.unlock()
	return erg


func _feld_in(x: RefCounted, ziel: RefCounted, schritte: int) -> Vector2:
	_sync()
	var f := finde(x.id)
	var t := finde(ziel.id)
	if f == null or t == null:
		return Arena.punkt(mars, x)
	fall = "kampf"
	_feld = {"id": f.id, "ab": (wege.get(f.id, []) as Array).size(), "von": f.p, "blick": f.blick, "rest": []}
	heranruecken(f, t, schritte)
	_zuwenden()
	_drehungen_melden()
	var andere := {}
	for g: Figur in figuren:
		blicke[g.id] = g.blick
		if g != f:
			andere[g.id] = g.p     # Gerda 16.12. (109): ein Gegner, der zum Drehen abgesetzt hat (_absetzen_zum_drehen)
	if mars != null:
		mars.punkte_setzen(andere)
	_feld["ziel"] = f.p
	_feld["blick_ziel"] = f.blick
	return f.p


## 2.3 „Bild rechnet nichts mehr selbst“ (Chef 09.12., 17:56: Punkte schreibt nur die Ebene; ablesen_2188 „nicht von der Ebene“): ein
## Teil des letzten Felds von [x] (kerbe.gd _teil: an der Grenze der Reichweite antwortet der andere). [nach] liegt auf der Geraden
## Start–Ende des Felds; die Figur hält am ersten Schritt der Ebene, der mindestens so weit ist (nie zwischen zwei Schritten), die
## Schritte danach gehen erst mit dem nächsten Teil ans Bild. Gibt ihren Punkt zurück
var _feld := {}
func teil(x: RefCounted, nach: Vector2) -> Vector2:
	_faden_schutz.lock()
	var erg := _teil_in(x, nach)
	_faden_schutz.unlock()
	return erg


func _teil_in(x: RefCounted, nach: Vector2) -> Vector2:
	var f := finde(x.id)
	if f == null or _feld.is_empty() or String(_feld["id"]) != String(x.id) or not _feld.has("ziel"):
		return nach
	if not _feld.has("pfad"):     # beim ersten Teil: die Schritte dieses Felds aus wege nehmen, sie gehen Teil für Teil zurück
		var alle: Array = wege.get(f.id, [])
		var ab := mini(int(_feld["ab"]), alle.size())
		_feld["pfad"] = alle.slice(ab)
		alle.resize(ab)
		if alle.is_empty():
			wege.erase(f.id)
		_feld["lang"] = 0.0     # so weit auf dem Pfad ist die Figur schon
		_feld["hier"] = _feld["von"]
	var pfad: Array = _feld["pfad"]
	var von: Vector2 = _feld["von"]
	var ziel: Vector2 = _feld["ziel"]
	var ganz_gerade := von.distance_to(ziel)
	var ganz := 0.0
	var a := von
	for st: Dictionary in pfad:
		ganz += a.distance_to(st["p"])
		a = st["p"]
	# [nach] liegt auf der Geraden Start–Ende; derselbe Anteil auf dem Pfad der Ebene (gerader Pfad: derselbe Punkt)
	var soll := ganz if ganz_gerade <= GLEICH or nach.distance_to(ziel) <= GLEICH else ganz * clampf(von.distance_to(nach) / ganz_gerade, 0.0, 1.0)
	var raus: Array = []
	var lang := 0.0
	a = von
	var rest: Array = []
	var hier: Vector2 = _feld["hier"]
	var blick := f.blick
	for i in pfad.size():
		var st: Dictionary = pfad[i]
		var l := a.distance_to(st["p"])
		if lang + l <= soll + GLEICH:     # ganzer Schritt
			raus.append(st)
			hier = st["p"]
			blick = float(st["b"])
		elif soll > lang + GLEICH and soll > float(_feld["lang"]) + GLEICH:     # die Grenze liegt in diesem Schritt: ein kürzerer Schritt bis dorthin
			var q := a.lerp(st["p"], (soll - lang) / l)
			raus.append({"h": st["h"], "p": q, "b": st["b"]})
			hier = q
			blick = float(st["b"])
			rest = [st] + pfad.slice(i + 1)
			break
		else:
			rest = pfad.slice(i)
			break
		lang += l
		a = st["p"]
	# was schon gegangen ist, zählt nicht doppelt: der Pfad beginnt ab jetzt hier
	_feld["pfad"] = rest
	_feld["von"] = hier
	_feld["lang"] = 0.0
	if not raus.is_empty():
		if not wege.has(f.id):
			wege[f.id] = []
		(wege[f.id] as Array).append_array(raus)
	_feld["hier"] = hier
	f.p = hier if not rest.is_empty() else ziel
	f.blick = blick if not rest.is_empty() else float(_feld["blick_ziel"])
	blicke[f.id] = f.blick
	return f.p


## 2.3 (Chef 09.12., 17:56): [x] geht von [von] weg, bis die Mitten [weite_m] auseinander sind (Lösen, „Auf Abstand“, Schleudern im
## Kerbensystem; vorher setzte kerbe.gd den Punkt selbst, ohne Schritte, das Bild blieb stehen): Schritte wie absetzen (rückwärts,
## Blick zum Feind, frei und im Rand), der letzte so kurz wie nötig; auch für Arten, die sich sonst nicht absetzen. Gibt den neuen Punkt zurück
func loesen(x: RefCounted, von: RefCounted, weite_m: float) -> Vector2:
	_faden_schutz.lock()
	var erg := _loesen_in(x, von, weite_m)
	_faden_schutz.unlock()
	return erg


func _loesen_in(x: RefCounted, von: RefCounted, weite_m: float) -> Vector2:
	_sync()
	var f := finde(x.id)
	var t := finde(von.id)
	if f == null or t == null:
		return Arena.punkt(mars, x)
	fall = "kampf"
	var s := float(W()["schritt_m"])
	for i in 20:
		var fehlt := weite_m - f.p.distance_to(t.p)
		if fehlt <= GLEICH * 0.01:
			break
		var weg := (f.p - t.p).normalized() if f.p.distance_to(t.p) > GLEICH else Vector2(-1.0 if f.seite == "PARTY" else 1.0, 0.0)
		var ok := false
		for g: float in [0.0, Arena.SCHRAEG_GRAD, -Arena.SCHRAEG_GRAD]:
			var q := f.p + weg.rotated(deg_to_rad(g)) * minf(s, fehlt)     # der letzte Schritt darf kürzer sein
			var b := (t.p - q).angle()
			if stellung_frei(f, q, b):
				f.p = q
				f.blick = b
				_log("absetzen", f)
				ok = true
				break
		if not ok:
			break
	_zurueck()
	return f.p


## 2.3 (Chef 09.12., 17:56): nach einem Platztausch (mars.gd, die Punkte der beiden sind getauscht) liest die Ebene ihre Figuren neu
func tausch() -> void:
	_faden_schutz.lock()
	_tausch_in()
	_faden_schutz.unlock()


func _tausch_in() -> void:
	_sync()


## 2188.4 Sichtung (dreh_1072, Schnecke 20° neben dem Blick der Ebene): eine Drehung ohne eigenen Schritt (drehen am Platz vor Angriff,
## Schuss oder Warten) geht als Schritt „drehen“ ans Bild, sonst blieb der Rumpf im Bild beim alten Blick
func _drehungen_melden() -> void:
	if fall != "kampf":
		return
	for f: Figur in figuren:
		if f.fort or not blick_sync.has(f.id):
			continue
		var w: Array = wege.get(f.id, [])
		var b0: float = float(w[w.size() - 1]["b"]) if not w.is_empty() else float(blick_sync[f.id])
		if absf(angle_difference(b0, f.blick)) >= deg_to_rad(1.0):
			_log("drehen", f, "still=ja")


## 2188.4 Sichtung (Chef 07.12., 17:04, 4/6 a): nach jeder Handlung dreht jeder stehende Gegner zum nächsten Feind (angesagt: zum Ziel
## der Ansage, wie dreh_1072), ohne Zeit; das Bild
## spielt die Drehung mit Schritten (dreh_1072, dreh_2065: der Held lief an, die Wölfe standen bis 89° daneben). Wer flieht, dreht nicht;
## stößt die Drehung an, bleibt der Blick. Später (DESIGN-GEGNER 11a): mit Schleichen und Angriff in den Rücken nur zum Angreifer
func _zuwenden() -> void:
	if fall != "kampf":
		return
	for f: Figur in figuren:
		if f.seite != "FOES" or f.fort:
			continue
		var x: Variant = mars.find(f.id) if mars != null else null
		if x != null and (x.fled or not x.standing() or mars.flucht_grund.has(f.id)):
			continue
		var t: Figur = zuwende_ziel(f)     # angesagt: zum Ziel der Ansage (ohne Ansage das letzte, solange es steht)
		if t == null:
			for g: Figur in figuren:
				if g.seite != f.seite and not g.fort and (t == null or g.p.distance_to(f.p) < t.p.distance_to(f.p)):
					t = g
		if t == null:
			continue
		var b := (t.p - f.p).angle()
		if absf(angle_difference(f.blick, b)) < deg_to_rad(1.0):
			continue
		var dz := drehen(f, b, false, t)
		if dz < 0 and (_zu_nah_zum_drehen(f, t, b) or _dreh_hindernis(f, b, t) != Vector2.INF):
			dz = _absetzen_zum_drehen(f, t, b)
			b = f.blick
		if dz >= 0:
			_log("drehen", f, "zu=%s" % t.id)


## Gerda 16.12. (Chef 16.12., 06:44 zu 109 „ja, da folge ich deinem Rat“: ein Wolf dicht am Helden tritt ein Stück zurück, statt sich
## schräg zu drehen; dreh_2065: Kopf wäre 0,4–0,5 m im Helden, er blieb 38° schräg): die Drehung zum Ziel [t] stößt an, und am Ende
## stünde [f] im Ziel selbst
func _zu_nah_zum_drehen(f: Figur, t: Figur, b: float) -> bool:
	return Arena.kapsel_abstand(kapsel_bei(f, f.p, b), kapsel(t)) < -GLEICH


## Rückfall auf Ausgangsstellung und -protokoll, wenn _absetzen_zum_drehen keinen freien Platz findet (Regel 438)
func _dreh_rollback(f: Figur, p0: Vector2, b0: float, wege_vorher: int, prot_vorher: int) -> void:
	f.p = p0
	f.blick = b0
	if wege.has(f.id):
		wege[f.id] = (wege[f.id] as Array).slice(0, wege_vorher)
	protokoll = protokoll.slice(0, prot_vorher)


## erster Punkt eines statischen Hindernisses (z. B. Baumstamm), das drehen(f, b_ziel, false, ziel) im Schwenk sperrt (Vector2.INF: keins)
func _dreh_hindernis(f: Figur, b_ziel: float, ziel: Figur) -> Vector2:
	var D: Dictionary = W()["drehen"]
	var d: float = absf(angle_difference(f.blick, b_ziel))
	var n: int = maxi(1, ceili(rad_to_deg(d) / float(D["pruef_grad"])))
	for i: int in range(1, n + 1):
		var k: Array = kapsel_bei(f, f.p, lerp_angle(f.blick, b_ziel, float(i) / float(n)))
		for h: Dictionary in hindernisse:
			if bool(h.get("weg", true)) and not _ueberfliegt(f, h) and _hindernis_abstand(k, h) < -GLEICH:
				if h.has("vieleck"):
					var v: PackedVector2Array = h["vieleck"]
					var best_p: Vector2 = f.p
					var best_d: float = INF
					for j: int in v.size():
						var cp: Vector2 = Geometry2D.get_closest_point_to_segment(f.p, v[j], v[(j + 1) % v.size()])
						var cd: float = f.p.distance_to(cp)
						if cd < best_d:
							best_d = cd
							best_p = cp
					return best_p
				return h["p"] as Vector2
		if ziel != null and i < n and not frei_fuer(f, k, [ziel]):
			return Vector2.INF
	return Vector2.INF


## Ausweichrichtungen beim durch ein Hindernis blockierten Drehen: zuerst weg vom Hindernis, dann quer zur Zielachse
func _dreh_ausweich_richtungen(f: Figur, t: Figur, blocker: Vector2) -> Array[Vector2]:
	var aus: Array[Vector2] = []
	var weg_bl: Vector2 = Vector2.ZERO
	if blocker != Vector2.INF and f.p.distance_to(blocker) > GLEICH:
		weg_bl = (f.p - blocker).normalized()
		aus.append(weg_bl)
	var zu_ziel: Vector2 = (t.p - f.p).normalized() if f.p.distance_to(t.p) > GLEICH else Vector2.RIGHT
	var q1: Vector2 = zu_ziel.orthogonal()
	var q2: Vector2 = -q1
	var quer: Array[Vector2] = []
	if weg_bl == Vector2.ZERO or q1.dot(weg_bl) >= q2.dot(weg_bl):
		quer.append(q1)
		quer.append(q2)
	else:
		quer.append(q2)
		quer.append(q1)
	for q: Vector2 in quer:
		var doppelt: bool = false
		for e: Vector2 in aus:
			if e.dot(q) > 0.95:
				doppelt = true
				break
		if not doppelt:
			aus.append(q)
	return aus


## dann setzt [f] in Schritten (höchstens absetzen_schritte, wie beim Absetzen) vom Ziel weg (zu nah) oder in 1–2 kleinen Schritten
## weg vom blockierenden Hindernis/Stamm bzw. quer zur Zielachse ab, bis drehen(f, b) klappt;
## unterwegs darf es das Ziel streifen (A2, wie drehen), sonst nichts. Gibt 0 zurück (Blick zum Ziel) oder -1 (bleibt, wie es war)
func _absetzen_zum_drehen(f: Figur, t: Figur, b_ziel: float = INF) -> int:
	var s: float = float(W()["schritt_m"])
	var max_schritte: int = int(W()["absetzen_schritte"])
	var p0: Vector2 = f.p
	var b0: float = f.blick
	var wege_vorher: int = (wege.get(f.id, []) as Array).size()
	var prot_vorher: int = protokoll.size()
	var b_start: float = b_ziel if is_finite(b_ziel) else (t.p - f.p).angle()
	if _zu_nah_zum_drehen(f, t, b_start):
		for _i: int in max_schritte:
			var weg: Vector2 = (f.p - t.p).normalized() if f.p.distance_to(t.p) > GLEICH else Vector2.RIGHT
			var q: Vector2 = f.p + weg * s
			var b: float = (t.p - q).angle()
			var frei: bool = true
			for k: int in range(1, 5):
				var kk: Array = kapsel_bei(f, f.p.lerp(q, k / 4.0), lerp_angle(f.blick, b, k / 4.0))
				if not frei_fuer(f, kk, [t] if k < 4 else []) or not im_rand(kk):
					frei = false
					break
			if not frei:
				break
			f.p = q
			f.blick = b
			_log("absetzen", f, "zu=%s drehen=ja" % t.id)
			if not _zu_nah_zum_drehen(f, t, b):
				return 0     # den Punkt in den Regeln schreibt, wer _zuwenden ruft (_zurueck, _feld_in); die Vorschau (heran_felder) nicht
		_dreh_rollback(f, p0, b0, wege_vorher, prot_vorher)
		return -1
	var blocker: Vector2 = _dreh_hindernis(f, b_start, t)
	if blocker == Vector2.INF:
		return -1
	var richtungen: Array[Vector2] = _dreh_ausweich_richtungen(f, t, blocker)
	for weite: float in [s * 0.5, s]:
		for richt: Vector2 in richtungen:
			var cur_p: Vector2 = p0
			var cur_b: float = b0
			for i: int in max_schritte:
				var q: Vector2 = p0 + richt * (weite * float(i + 1))
				if weite * float(i + 1) > s * float(max_schritte) + GLEICH:
					break
				var b: float = (t.p - q).angle()
				var schritt_frei: bool = true
				for k: int in range(1, 5):
					var kk: Array = kapsel_bei(f, cur_p.lerp(q, k / 4.0), lerp_angle(cur_b, b, k / 4.0))
					if not frei_fuer(f, kk, [t] if k < 4 else []) or not im_rand(kk):
						schritt_frei = false
						break
				if not schritt_frei:
					break
				f.p = q
				f.blick = b0
				cur_p = q
				cur_b = b
				_log("absetzen", f, "zu=%s drehen=ja" % t.id)
				if not _zu_nah_zum_drehen(f, t, b) and drehen(f, b, false, t) >= 0:
					return 0
				f.blick = cur_b
			_dreh_rollback(f, p0, b0, wege_vorher, prot_vorher)
	# kein freier Platz: zurück auf den alten Stand, die Schritte gelten nicht (Regel 438)
	_dreh_rollback(f, p0, b0, wege_vorher, prot_vorher)
	return -1


## Charlotte 15.12. (dreh_1072/dreh_2065, Sokrates 16:26 „die Ebene merkt sich das letzte Ziel wie das Bild“): wohin ein Gegner in Ruhe
## schaut: zum Ziel seiner Ansage; ohne Ansage (vereitelt, „setzt ein“) zum letzten angesagten Ziel, solange es steht (wie das Bild,
## kampfort.gd Regel 2065); sonst null (dann der nächste Feind). Eine Stelle für _zuwenden und blicke_jetzt
var _letztes_ziel := {}     # Kennung -> Kennung des letzten angesagten Ziels
var angreifer_von: Dictionary = {}     # PARTY-Kennung -> Kennung des letzten Feinds, der diese Figur angriff
func _angreifer_ziel(f: Figur) -> Figur:
	var id: Variant = angreifer_von.get(f.id)
	if id == null:
		return null
	var t := finde(String(id))
	var x: Variant = mars.find(String(id)) if mars != null and t != null else null
	if t == null or t.fort or t.seite == f.seite or (x != null and not x.standing()):
		angreifer_von.erase(f.id)
		return null
	return t


func zuwende_ziel(f: Figur) -> Figur:
	var plan: Variant = mars.intents.get(f.id, null) if mars != null else null
	if plan is Array and (plan[1] as Array).size() > 0:
		_letztes_ziel[f.id] = String(plan[1][0])
	var id: Variant = _letztes_ziel.get(f.id)
	if id == null:
		return null
	var t := finde(String(id))
	var x: Variant = mars.find(String(id)) if mars != null and t != null else null
	if t == null or t.fort or t.seite == f.seite or (x != null and not x.standing()):
		_letztes_ziel.erase(f.id)
		return null
	return t


## 2179 (blick_2179): der nächste Feind von [f], gemessen von seinem Punkt zur Form des Feinds
func _naechster_am_rand(f: Figur) -> Figur:
	var t: Figur = null
	var best := INF
	_liste_schutz.lock()
	var liste := figuren     # Gerda 16.12.: eigener Verweis wie finde, ein Tausch in _sync lässt diese Liste unberührt
	_liste_schutz.unlock()
	for g: Figur in liste:
		var x: Variant = mars.find(g.id) if mars != null else null
		if g.seite != f.seite and not g.fort and (x == null or x.standing()):
			var d := Arena.kapsel_abstand([f.p, f.p, 0.0], kapsel(g))
			if d < best:
				best = d
				t = g
	return t


## Größe beim Treffen (Chef 10.12., 07:38: „ob unsere natürliche Größe halt auch beeinflusst, wie leicht ich getroffen werden kann“,
## „Hindernisse und Deckung“): die Fläche in m², die [f] von [t] sieht: Breite des Umrisses quer zur Blicklinie mal Höhe; ein
## Hindernis mit Deckung auf der Linie verdeckt das Ziel bis zu seiner eigenen Höhe (hinter dem hüfthohen Stein bleibt vom Kleinen
## weniger übrig als vom Großen)
func sichtflaeche(f: Figur, t: Figur) -> float:
	var d := t.p - f.p
	var quer := d.normalized().orthogonal() if d.length() > GLEICH else Vector2.UP
	var k := kapsel(t)
	var breite := 2.0 * float(k[2]) + absf(((k[1] as Vector2) - (k[0] as Vector2)).dot(quer))
	var hoch := t.hoehe_ziel if t.hoehe_ziel > 0.0 else t.hoehe
	var verdeckt := 0.0
	var ueber := _ueber(f, t)
	for h: Dictionary in hindernisse:
		if not bool(h.get("deckung", false)) or float(h.get("hoehe", 0.0)) < ueber:
			continue
		if _auf_linie(f.p, t.p, h):
			verdeckt = maxf(verdeckt, float(h.get("hoehe", 0.0)))
	return breite * maxf(hoch - verdeckt, 0.0)


## (7) Teil A (Chef 15.12., 07:25, Frage 47: Flieger kommen „über alles bis Hüfthöhe hinweg“, Hohes hält sie auf): [f] fliegt und
## [h] ist niedriger als die Hüfte (halbe Höhe eines Menschen, hoehe_volk): es sperrt ihm weder Weg noch Platz
func _ueberfliegt(f: Figur, h: Dictionary) -> bool:
	return fliegt(f) and float(h.get("hoehe", 2.0)) < 0.5 * float(W()["hoehe_volk"]["Mensch"])


## für das Bild: um wie viel m der Flieger [id] am Punkt [p] der Ebene steigt, damit er über dem Hindernis fliegt wie sonst über dem
## Boden: über dem Hindernis dessen Höhe, davor und dahinter auf der Breite seines Umkreises ansteigend
func flughub(id: String, p: Vector2) -> float:
	var f := finde(id)
	if not fliegt(f):
		return 0.0
	var rampe := umkreis(f)
	var hub := 0.0
	for h: Dictionary in hindernisse:
		if _ueberfliegt(f, h):
			var d: float = Weg.abstand(p, p, h) if h.has("vieleck") else maxf(p.distance_to(h["p"]) - float(h["r"]), 0.0)
			hub = maxf(hub, float(h.get("hoehe", 2.0)) * clampf(1.0 - d / maxf(rampe, GLEICH), 0.0, 1.0))
	return hub


## (7) Teil A: bis zu welcher Höhe ein Hindernis den Angriff von [f] auf [t] nicht stört. Flieger kommen über alles bis Hüfthöhe
## hinweg, Hohes hält sie auf (Chef 15.12., 07:25, Frage 47; Hüfte = halbe Höhe eines Menschen, hoehe_volk). Wer im Nahkampf
## heranreicht, schlägt über alles hinweg, was niedriger ist als seine Hüfte (Chef 14.12., 22:13, 42 B; Hüfte = halbe Höhe des
## Angreifers, Sokrates 15.12., 07:10). Sonst 0: jedes Hindernis mit Deckung zählt
func _ueber(f: Figur, t: Figur) -> float:
	if fliegt(f):
		return 0.5 * float(W()["hoehe_volk"]["Mensch"])
	var a := bester(f)
	if a.is_empty():
		return 0.0
	var b := f.blick
	f.blick = (t.p - f.p).angle()
	var heran := trifft(f, a, t)
	f.blick = b
	return 0.5 * (f.hoehe_ziel if f.hoehe_ziel > 0.0 else f.hoehe) if heran else 0.0


func _auf_linie(a: Vector2, b: Vector2, h: Dictionary) -> bool:
	return Weg.abstand(a, b, h) <= GLEICH if h.has("vieleck") else Arena.strecke_strecke(a, b, h["p"], h["p"]) <= float(h["r"])


## (7) Teil A (Chef 14.12., 22:13, 42 D „nein, schützt nicht“; Frage: „Schützt Deckung gegen Flieger wie Fledermäuse?“): die Arten in
## werte.json arena.flieger kommen von oben
func fliegt(f: Figur) -> bool:
	return f != null and f.modell in (W().get("flieger", []) as Array)


## (7) Teil A (Chef 11.12., 10:57: „Deckung, dann treffe ich den Gegner auch nicht, weil dann schlage ich ja die Deckung“; 14.12.,
## 07:28: „Hängt von der Höhe der Deckung ab, ob sie vollen Schutz bietet oder nicht“; 14.12., 22:13, 42 A: volle Deckung schützt
## ganz): die Deckung von [ziel] gegen einen Angriff von [x]. {} ohne Deckung; sonst voll (das Hindernis ist mindestens so hoch wie
## das Ziel: kein Treffer möglich), punkte (so viele Prozentpunkte nimmt die Deckung der Trefferchance, aus der Größe beim Treffen,
## arena.groesse), p (wo die Linie vom Angreifer die Deckung erreicht, Ebene), hoehe (m), name
func deckung(x: RefCounted, ziel: RefCounted) -> Dictionary:
	_faden_schutz.lock()
	var erg := _deckung_in(x, ziel)
	_faden_schutz.unlock()
	return erg


## nur für die Gegenprobe des Kerntests tests/deckung_form.gd: aus rechnet die Deckung wie früher zum Punkt des Ziels (im Spiel immer an)
static var deckung_zur_form := true


## der Punkt der Form von [t], der [von] am nächsten liegt (lange Figuren: der Kopf, nicht die Mitte). Bello 25.12., Grimmzahn
## Lage 2: sein Kopf stand 0,70 m frei vor dem Helden, sein Punkt hinter dem Stamm; die Linie Punkt zu Punkt gab volle Deckung
func _ziel_punkt(von: Vector2, t: Figur) -> Vector2:
	if not deckung_zur_form:
		return t.p
	var k := kapsel(t)
	return Geometry2D.get_closest_point_to_segment(von, k[0], k[1])


## nur für die Gegenprobe des Kerntests tests/deckung_form.gd: aus rechnet die Deckung wie zuvor vom Punkt des Angreifers (im Spiel immer an)
static var deckung_von_form := true
## nur für dieselbe Gegenprobe: aus nimmt die Form des Angreifers mit dem Blick, den er gerade hat (im Spiel immer an)
static var deckung_blick_zum_ziel := true


## die Linie der Deckung [von, zu]: die zwei Punkte der Formen von Angreifer [f] und Ziel [t], die einander am nächsten liegen.
## Bello 25.12., Freigabe Gemini (Gegenrichtung zu _ziel_punkt): Grimmzahns Biss in Lage 2 kam von seinem Punkt hinter dem Stamm,
## sein Kopf stand frei vor dem Helden. Die Form des Angreifers gilt, als blicke er zum Ziel (er dreht sich für den Angriff
## dorthin): die Deckung hängt nur von den Stellungen ab, nicht davon, wohin er vorher blickte
func _deckung_linie(f: Figur, t: Figur) -> Array:
	if not deckung_zur_form or not deckung_von_form:
		return [f.p, _ziel_punkt(f.p, t)]
	var kf := kapsel_bei(f, f.p, (t.p - f.p).angle()) if deckung_blick_zum_ziel and f.p.distance_to(t.p) > GLEICH else kapsel(f)
	var kt := kapsel(t)
	var pp := Geometry2D.get_closest_points_between_segments(kf[0], kf[1], kt[0], kt[1])
	return [pp[0], pp[1]]


func _deckung_in(x: RefCounted, ziel: RefCounted) -> Dictionary:
	if x == null or ziel == null or hindernisse.is_empty():
		return {}
	_sync()
	var f := finde(x.id)
	var t := finde(ziel.id)
	if f == null or t == null:
		return {}
	var bestes := {}
	var ueber := _ueber(f, t)
	var linie := _deckung_linie(f, t)
	var fp: Vector2 = linie[0]
	var zp: Vector2 = linie[1]
	for h: Dictionary in hindernisse:
		if bool(h.get("deckung", false)) and float(h.get("hoehe", 0.0)) >= ueber and _auf_linie(fp, zp, h) and float(h.get("hoehe", 0.0)) > float(bestes.get("hoehe", 0.0)):
			bestes = h
	if bestes.is_empty():
		return {}
	var hoch := t.hoehe_ziel if t.hoehe_ziel > 0.0 else t.hoehe
	var frei := sichtflaeche_frei(f, t)
	var sicht := sichtflaeche(f, t)
	var G: Dictionary = W().get("groesse", {})
	var punkte := 0.0
	if float(G.get("wirkung", 0.0)) != 0.0 and frei > 0.0:
		punkte = float(G["wirkung"]) * log(frei / maxf(sicht, float(G["flaeche_min"]))) / log(2.0)
	# wo die Linie die Deckung erreicht: in kleinen Schritten vom Angreifer zum Ziel
	var punkt := fp.lerp(zp, 0.5)
	var n := maxi(int(ceil(fp.distance_to(zp) / 0.05)), 1)
	for i: int in n + 1:
		var q := fp.lerp(zp, float(i) / float(n))
		if _auf_linie(q, q, bestes):
			punkt = q
			break
	return {"voll": float(bestes["hoehe"]) >= hoch - GLEICH, "punkte": maxf(punkte, 0.0), "p": punkt, "hoehe": float(bestes["hoehe"]), "name": String(bestes.get("name", ""))}


## (7) Vorschau: [Punkte der Größe, Deckung] von [x] gegen [ziel], als stünde [x] auf [px] (INF: wo er steht); ohne Wirkung
func treffer_lage(x: RefCounted, ziel: RefCounted, px := Vector2.INF) -> Array:
	_faden_schutz.lock()
	if px != Vector2.INF:
		_probe = {x.id: px}
	var erg := [_groesse_in(x, ziel), _deckung_in(x, ziel)]
	if px != Vector2.INF:
		_probe = {}
		_sync()
	_faden_schutz.unlock()
	return erg


## Prozentpunkte auf die Trefferchance von [x] gegen [ziel]: arena.groesse.wirkung je Verdopplung (Halbierung: minus) der sichtbaren
## Fläche gegenüber dem Bezug (arena.groesse.bezug von vorn, ohne Deckung); ganz verdeckt wie die kleinste Fläche „flaeche_min“
func groesse_punkte(x: RefCounted, ziel: RefCounted) -> float:
	_faden_schutz.lock()
	var erg := _groesse_in(x, ziel)
	_faden_schutz.unlock()
	return erg


func _groesse_in(x: RefCounted, ziel: RefCounted) -> float:
	var G: Dictionary = W().get("groesse", {})
	if x == null or ziel == null or float(G.get("wirkung", 0.0)) == 0.0:
		return 0.0
	_sync()
	var f := finde(x.id)
	var t := finde(ziel.id)
	if f == null or t == null:
		return 0.0
	var kb: Dictionary = Arena.kapsel_von(String(G["bezug"]))
	if kb.is_empty():
		return 0.0
	var bezug := (2.0 * float(kb["r"]) + (float(kb["laenge"]) if String(kb["achse"]) == "quer" else 0.0)) * float(W()["hoehe_volk"]["Mensch"])
	return float(G["wirkung"]) * log(maxf(sichtflaeche(f, t), float(G["flaeche_min"])) / bezug) / log(2.0)


## Vorstoß B (Chef 10.12., 06:09): ein Nahangriff von [x] auf [ziel] ohne Zug der Ebene (Kerbensystem: der Schlag kommt als
## Würfelmeldung; Arten, die in den Regeln schießen und im Bild beißen). mars.gd _say schreibt das Ergebnis als „schlag“ in die
## Meldung: {p: Punkt, b: Blick zum Ziel, vor: vorstoss()}; das Bild spielt den Angriff dort (vorher baute es den Schritt selbst).
## Leer, wenn die Ebene den Angriff schon als Schritt führt (zug). Der Blick der Figur in den Regeln bleibt
func schlag(x: RefCounted, ziel: RefCounted) -> Dictionary:
	_faden_schutz.lock()
	var erg := _schlag_in(x, ziel)
	_faden_schutz.unlock()
	return erg


func _schlag_in(x: RefCounted, ziel: RefCounted) -> Dictionary:
	if x == null or ziel == null:
		return {}
	if x.side == "FOES" and ziel.side == "PARTY":
		angreifer_von[String(ziel.id)] = String(x.id)
	elif x.side == "PARTY" and ziel.side == "FOES":
		angreifer_von.erase(String(x.id))
	# ohne _sync und ohne den Blick der Figur zu ändern: die Meldung liest nur, was die Ebene nach der letzten Handlung weiß
	var f := finde(x.id)
	if f == null:
		_sync()
		f = finde(x.id)
	if f == null or (wege.get(f.id, []) as Array).any(func(st: Dictionary) -> bool: return String(st["h"]) == "angriff"):
		return {}
	var t := finde(ziel.id)
	if t == null:     # der Schlag hat das Ziel schon gefällt: seine Form am letzten Punkt
		t = neu(ziel.id, ziel.side, _modell_key(ziel), Arena.punkt(mars, ziel), float(blicke.get(ziel.id, Arena.start_blick(mars, ziel))), [])
	if ziel.monster != null:     # die Ansage kann seit der letzten Handlung gewechselt haben: gerechnet wird die Haltung dieser Meldung
		t.form = _form_gegner(ziel)
	var b := (t.p - f.p).angle() if f.p.distance_to(t.p) > GLEICH else f.blick
	var v1 := vorstoss(f, t, b)
	if v1.is_empty():
		v1 = wehr_am_platz(f, t, b)
		b = float(v1.get("blick", b))     # 438a Teil 2: der Sture zielt
	return {"p": f.p, "b": b, "vor": v1}


## K1-038: die Form des Gegners [x] in der Haltung, die seine Ansage zeigt (mars.intents; das Bild liest dieselbe Ansage aus der
## Meldung, figur.gd announce)
func _form_gegner(x: Variant) -> Dictionary:
	var plan: Array = (mars.intents as Dictionary).get(x.id, [])
	var wirkung: Variant = null if plan.is_empty() else (plan[0] as Dictionary).get("effect")
	return Arena.form_haltung(Arena.kit_key(x), Arena.form_figur(x), "" if wirkung == null else String(wirkung))


func _modell_key(x: Variant) -> String:
	var key := Arena.modell(x)
	if key == "":
		key = "held:FIGHTER:longsword" if x.monster == null else ""
	return key


## Körperform von [x]: wie sein Modell; Held oder Gefährte mit einer Waffe ohne Messung (etwa die Faust) hat den Körper des
## Bezugsmodells, aber weder Schild noch Klinge
func _form_fuer(x: Variant) -> Dictionary:
	var form := Arena.form_von(_modell_key(x))
	if x.monster == null:
		form = Arena.form_hand(_modell_key(x), form, bool(x.b.get("schild", false)))     # Chef 20.12.: ohne Schild die Einhand-Hiebe P1_
	if x.monster == null and Arena.modell(x) == "" and not form.is_empty():
		form = form.duplicate()
		form.erase("kampf")
		form.erase("abwehr")
		return form
	return Arena.form_schwung(_modell_key(x), form)


## 2188.4 (C): erreicht [x] [ziel] von seinem Punkt aus, zu ihm gedreht, mit seinem besten Nahangriff (Kerbensystem „nah“)?
func nah(x: RefCounted, ziel: RefCounted, px := Vector2.INF, pz := Vector2.INF) -> bool:
	_faden_schutz.lock()
	var erg := _nah_in(x, ziel, px, pz)
	_faden_schutz.unlock()
	return erg


func _nah_in(x: RefCounted, ziel: RefCounted, px: Vector2, pz: Vector2) -> bool:
	_sync()
	var f := finde(x.id)
	var t := finde(ziel.id)
	if f == null or t == null or bester(f).is_empty():
		return false
	if px != Vector2.INF:     # [px], [pz]: an diesen Punkten statt an ihren (ein Wegstück, kerbe.gd _grenze_t)
		f.p = px
	if pz != Vector2.INF:
		t.p = pz
	var b := f.blick
	f.blick = (t.p - f.p).angle()
	var ja := trifft(f, bester(f), t) and _reicht_hier(f, t)
	f.blick = b
	return ja


## Stoß (Chef 29.12.: „zu nah heißt kein Stoß, erst zurückweichen oder die Waffe wechseln“): steht [x] mit einer Stoßwaffe so nah an
## [ziel], dass kein Stoß sauber ankommt, obwohl es weiter weg (noch in Reichweite) einer täte? Gibt, wie weit er dafür gerade
## zurück müsste (m); 0: nicht zu nah, auch für alle, die nicht stoßen
func zu_nah(x: RefCounted, ziel: RefCounted) -> float:
	_faden_schutz.lock()
	_sync()
	var f := finde(x.id)
	var t := finde(ziel.id)
	var weit := 0.0 if f == null or t == null else _zu_nah_fig(f, t)
	_faden_schutz.unlock()
	return weit


func _zu_nah_fig(f: Figur, t: Figur) -> float:
	var a := bester(f)
	if a.is_empty() or _stoss_regel(f).is_empty():
		return 0.0
	var p0 := f.p
	var b0 := f.blick
	f.blick = (t.p - f.p).angle()
	var weit := 0.0
	if trifft(f, a, t) and not _reicht_hier(f, t):
		var weg := (p0 - t.p).normalized() if p0.distance_to(t.p) > GLEICH else Vector2.from_angle(b0 + PI)
		var x := float(W()["vorstoss"]["reicht_m"])
		while weit == 0.0:
			f.p = p0 + weg * x
			if not trifft(f, a, t):
				break
			if _reicht_hier(f, t):
				weit = x
			x += float(W()["vorstoss"]["reicht_m"])
	f.p = p0
	f.blick = b0
	return weit


## im Zug von [x] gegen [ziel]: Fernkampf die Schussbahn, sonst Heranrücken (Weg Arena.weg_schritte). Gibt true, wenn das Ziel in
## Reichweite ist und der Angriff (Schuss) stattfindet: nur dann würfelt MARS (Chef 05.12., 18:32, DESIGN-GEGNER.md 5)
func zug(x: RefCounted, ziel: RefCounted) -> bool:
	_faden_schutz.lock()
	var erg := _zug_in(x, ziel)
	_faden_schutz.unlock()
	return erg


func _zug_in(x: RefCounted, ziel: RefCounted) -> bool:
	if x == null or ziel == null:
		return false
	_sync()
	var f := finde(x.id)
	var t := finde(ziel.id)
	if f == null or t == null:
		return false
	fall = "kampf"
	klemme_reset(f.id)
	var ok := false
	if x.ranged() and f.fern >= 0.0:
		ok = schuss(f, t) != null
	else:
		var p0 := f.p
		var b0 := f.blick
		var n0: int = (wege.get(f.id, []) as Array).size()
		var l0 := protokoll.size()
		heranruecken(f, t, Arena.weg_schritte(f.tempo, Arena.kerben(mars, x), Arena.gebunden(x)))
		# 2188.4 (wie der Durchlauf in tests/ebene_2188.gd): in Reichweite zum Ziel drehen und angreifen, ein Gegner setzt danach ab
		# (Absetzen 2 Schritte, Chef 05.12., 13:59); das Bild spielt Angriff und Absetzen aus diesen Schritten
		# Offenbach 17.12. (Chef 22:09 „198, ja.“; Prüfer 23:55: skel2 würfelte am Platz mit 0,10 m Lücke): ein Gegner würfelt nur, wenn
		# sein Schlag von hier den Körper erreicht (_reicht_hier); sonst bleibt er, wo heranruecken ihn hinbrachte
		if not bester(f).is_empty() and trifft(f, bester(f), t) and (f.seite != "FOES" or _reicht_hier(f, t)) \
				and (_stoss_regel(f).is_empty() or _reicht_hier(f, t)):     # Stoß: auch Held und Gefährten würfeln nur, wenn er ankommt
			ok = angriff(f, t)
			if f.seite == "FOES":
				absetzen(f, t)
		elif f.seite == "FOES" and f.denkweise == "List":
			_knapp_davor(f, t, p0, b0, n0, l0)
	_zurueck()
	return ok


## 2188.4 (DESIGN-GEGNER.md 5, „In fremde Reichweite ohne Angriff“): wer mit List kämpft und in diesem Zug nicht angreifen kann, bleibt
## auf dem letzten Schritt seines Wegs, an dem das Ziel (zu ihm gedreht) ihn nicht erreicht; die Schritte danach nimmt er zurück
func _knapp_davor(f: Figur, t: Figur, p0: Vector2, b0: float, n0: int, l0: int) -> void:
	var w: Array = wege.get(f.id, [])
	var bleib := n0
	for i in range(n0, w.size()):
		if String(w[i]["h"]) in ["wartet", "unterbrochen"] or _erreicht(t, f, w[i]["p"], w[i]["b"]):
			break
		bleib = i + 1
	if bleib >= w.size():
		return
	f.p = p0 if bleib == n0 else w[bleib - 1]["p"]
	f.blick = b0 if bleib == n0 else w[bleib - 1]["b"]
	w.resize(bleib)
	protokoll.resize(l0 + (bleib - n0))
	_log("wartet", f, "list=ja")


## erreicht [t], zu [f] gedreht, mit seinem besten Angriff die Figur [f] an [p] mit Blick [b]?
func _erreicht(t: Figur, f: Figur, p: Vector2, b: float) -> bool:
	var a := bester(t)
	if a.is_empty():
		return false
	var fp := f.p
	var fb := f.blick
	var tb := t.blick
	f.p = p
	f.blick = b
	t.blick = (p - t.p).angle()
	var ja := trifft(t, a, f)
	f.p = fp
	f.blick = fb
	t.blick = tb
	return ja


## Raum und Flucht R1: [x] weicht im Kampf höchstens [schritte] Schritte zurück (zurueckweichen); die Schritte gehen ans Bild, die
## Punkte nach mars.arena_punkte. Gibt die Zahl der gegangenen Schritte
func zurueck(x: RefCounted, schritte: int) -> int:
	_faden_schutz.lock()
	var erg := _zurueck_in(x, schritte)
	_faden_schutz.unlock()
	return erg


func _zurueck_in(x: RefCounted, schritte: int) -> int:
	_sync()
	var f := finde(x.id)
	if f == null:
		return 0
	fall = "kampf"
	var n := zurueckweichen(f, schritte)
	_zurueck()
	return n


## (6) Draufsicht, gemeinsame Rechnung ohne Wirkung (kerbe.gd rechnung): Weg von [x] nach [hin] als Punkte ab seinem Punkt (der
## erste ist sein Punkt; leer: kein Weg). Liest die Figuren neu und lässt alles, wie es war
func pfad(x: RefCounted, hin: Vector2) -> PackedVector2Array:
	_faden_schutz.lock()
	_sync()
	var f := finde(x.id)
	var aus := PackedVector2Array()
	if f != null:
		var w := weg_zum(f, hin)
		if not w.is_empty() or f.p.distance_to(hin) <= GLEICH:
			aus.append(f.p)
			aus.append_array(w)
	_faden_schutz.unlock()
	return aus


## Schritte (je schritt_m auf dem Weg, über Ecken hinweg) für die Punkte [pfad]: so zählt die Rechnung, so geht gehe()
static func pfad_schritte(pfad: PackedVector2Array) -> int:
	var lang := 0.0
	for i in range(1, pfad.size()):
		lang += pfad[i - 1].distance_to(pfad[i])
	return ceili(lang / float(W()["schritt_m"]) - GLEICH)


## (6) Vorschau des Heranrückens (Tipp auf einen Gegner ohne Geisterplatz), ohne Wirkung: Feld für Feld wie feld() (je [je]
## Schritte, danach drehen sich die Gegner zu wie im Kampf), höchstens [hoechstens] Felder, bis [x] [ziel] erreicht. Zufall, Wege,
## Blicke und Protokoll stehen danach wie vorher. Gibt [Felder, erreicht, Weg als Punkte ab seinem Punkt]
func heran_felder(x: RefCounted, ziel: RefCounted, je: int, hoechstens: int) -> Array:
	_faden_schutz.lock()
	var st := rng.state
	var w := wege.duplicate(true)
	var pl := protokoll.size()
	var bl := blicke.duplicate()
	var bs := blick_sync.duplicate()
	var kz := _klemme_zahl.duplicate()
	var kb := _klemme_besucht.duplicate(true)
	var fa := fall
	_sync()
	var f := finde(x.id)
	var t := finde(ziel.id)
	var aus := [0, false, PackedVector2Array()]
	if f != null and t != null and not bester(f).is_empty():
		fall = "kampf"
		klemme_reset(f.id)
		var n := 0
		var pfad := PackedVector2Array([f.p])
		while not _trifft_zu(f, t) and n < hoechstens:
			var ab := (wege.get(f.id, []) as Array).size()
			heranruecken(f, t, je)
			for schr: Dictionary in (wege.get(f.id, []) as Array).slice(ab):
				pfad.append(schr["p"])
			_zuwenden()
			n += 1     # wie im Zug (kerbe.gd held_zug): jedes Feld kostet, auch eins ohne Schritt
		aus = [n, _trifft_zu(f, t), pfad]
	rng.state = st
	wege = w
	protokoll.resize(pl)
	blicke = bl
	_blicke_der_figuren(bl)
	blick_sync = bs
	_klemme_zahl = kz
	_klemme_besucht = kb
	fall = fa
	_sync()
	_faden_schutz.unlock()
	return aus


## wie _nah_in an den Punkten, wie sie stehen: zum Ziel gedreht, bester Nahangriff
## nach einer Probe (heran_felder, geh_probe): die Figuren wieder mit ihren Blicken von vorher; _sync liest die Blicke aus den Figuren,
## sonst bliebe die Drehung der Probe stehen (Prüfer 14.12.: die Vorschau drehte den Helden, der Zug sparte dann eine Drehung)
func _blicke_der_figuren(bl: Dictionary) -> void:
	for f: Figur in figuren:
		if bl.has(f.id):
			f.blick = float(bl[f.id])


func _trifft_zu(f: Figur, t: Figur) -> bool:
	var b := f.blick
	f.blick = (t.p - f.p).angle()
	var ja := trifft(f, bester(f), t) and _reicht_hier(f, t)
	f.blick = b
	return ja


## (9) 169 B (Chef 16.12., 16:37 „169b und 170.“; Vorlage Sokrates 16:37: „Die Ebene weiß schon heute, ob von einem Platz aus ein Hieb
## reicht. Reicht keiner, würfelt sie auch keinen Treffer, und der Held muss seitlich heran“): kommt von hier, zum Ziel gedreht, kein
## gemessener Hieb von Held oder Gefährte an den Körper des Ziels (vorstoss „reicht“, „niedrig“, „tief“), ist das Ziel für ihn nicht
## nah: kein Würfel, die Vorschau zeigt kein Tun, er rückt weiter an seinen Platz. Ohne gemessene Hiebe (Faust, „*“) oder ohne
## gemessenen Körper des Ziels wie bisher. Die Abwehrfolge (wehr_nr) bleibt unberührt
static var _reicht_merk := {}     # über Kämpfe hinweg: der Schlüssel nennt nur Formen, Richtung und Abstand
## Kennung der Form einer Figur für _reicht_merk: der Inhalt wird nur gehasht, wenn die Figur eine andere Form bekam
var _form_kennung := {}
func _form_merk(x: Figur) -> int:
	var m: Array = _form_kennung.get(x.id, [])
	if m.is_empty() or not is_same(m[0], x.form):
		m = [x.form, x.form.hash()]
		_form_kennung[x.id] = m
	return int(m[1])


## Offenbach 17.12. (Chef 17.12., 22:09 „198, ja.“): 169 B gilt auch für Gegner mit gemessenen Waffenschlägen (Skelett, Kobold,
## Krogg, Goblin …); wer nur beißt (alle gemessenen Angriffe „biss“), wie bisher
func _reicht_hier(f: Figur, t: Figur) -> bool:
	if (t.form.get("koerper", []) as Array).is_empty():
		return true
	var angriffe: Dictionary = f.form.get("angriffe", {})
	if angriffe.keys().filter(func(x: Variant) -> bool: return String(x) != "*" and not bool((angriffe[x] as Dictionary).get("biss", false))).is_empty():
		return true
	var V: Dictionary = W().get("vorstoss", {})
	if V.is_empty():
		return true
	# Stoß (Chef 30.12.; 29.12.: zu nah heißt kein Stoß): wer stößt, hat keinen Rückschritt und keinen Ersatz; hier gilt genau die
	# Rechnung des Schlags (_vorstoss_in mit Blick zum Ziel), nicht das grobe Raster darunter. Die Abwehrfolge bleibt unberührt
	if not _stoss_regel(f).is_empty():
		var nr: Variant = wehr_nr.get(t.id)
		var eilte := eilt
		eilt = false
		var vs := _vorstoss_in(f, t, (t.p - f.p).angle(), false, true)
		eilt = eilte
		if nr == null:
			wehr_nr.erase(t.id)
		else:
			wehr_nr[t.id] = nr
		return not (vs.get("reicht", []) as Array).is_empty()
	# Rechenzeit (Kerntest 16.12.: der volle Vorstoß je nah-Frage ließ brs_kampf_478, ring_597, ebene_2188 die Zeit reißen): gerader
	# Vorstoß jeder gemessenen Bewegung (und ihres tiefsten Bilds) gegen den Körper in Kampfhaltung, ohne Abwehrbewegungen; gemerkt
	# je Form des Angreifers, Form des Ziels, Richtung zum Ziel (auf dessen Blick bezogen), Abstand (arena.vorstoss.reicht_grad, reicht_m);
	# geschlagen wird mit Blick zum Ziel wie in schlag()
	var tb := _bild_blick(t)
	var rel := wrapf(rad_to_deg((f.p - t.p).angle() - tb), 0.0, 360.0)
	var grad := maxf(float(V.get("reicht_grad", 10.0)), 1.0)
	var ab_m := maxf(float(V.get("reicht_m", 0.1)), 0.01)
	var key := [_form_merk(f), _form_merk(t), roundi(rel / grad), roundi(f.p.distance_to(t.p) / ab_m)]
	if _reicht_merk.has(key):
		return bool(_reicht_merk[key])
	var fb := (t.p - f.p).angle()     # geschlagen wird mit Blick zum Ziel (schlag: b)
	var kt := kapsel_bei(t, t.p, tb)
	var tief := klinge_tief(f, t)
	var leib_t := form_bei((t.form.get("koerper", []) as Array) + (gesenkt(t.form.get("kampf", {}), tief).get("glieder", t.form.get("glieder", [])) as Array), t.p, tb)
	var halt: Dictionary = gesenkt(t.form.get("kampf", {}), tief)
	# Offenbach 17.12. (Chef 22:09 „198, ja.“; Messung 23:35: Skelett und Krogg meldeten „reicht“ mit Vorstoß, schlagen aber vom
	# Platz): wer nicht vorstößt (_stoesst), wird wie sein Schlag gerechnet (wehr_am_platz): vom Platz, ohne Versatz und Rückschritt
	var stoesst := _stoesst(f)
	var max_m := float(V["max_m"]) if stoesst else 0.0
	var pm := _angriffsplatz_in(f, t, false) if f.seite == "PARTY" else INF     # im Schlag heran treten nur Held und Gefährten (_vorstoss_in)
	if pm != INF:
		max_m += maxf(0.0, f.p.distance_to(t.p) - pm)
	var oben_t := -INF
	for c: Array in leib_t:
		oben_t = maxf(oben_t, maxf((c[0] as Vector3).z, (c[1] as Vector3).z) + float(c[2]))
	var nied: bool = oben_t <= float((V.get("hieb", {}) as Dictionary).get("niedrig_m", -INF))
	var nur_nied: Array = (V.get("hieb", {}) as Dictionary).get("nur_niedrig", [])
	var R: Dictionary = V["hieb"]
	var war_eilt := eilt
	eilt = false
	var ja := false
	for hn: String in angriffe:
		if ja or hn == "*" or (hn in nur_nied and not nied) or bool((angriffe[hn] as Dictionary).get("biss", false)):
			continue
		var bilder := [angriffe[hn]]
		if (angriffe[hn] as Dictionary).has("tief"):
			bilder.append({"biss": false, "spitze": angriffe[hn]["tief"]["spitze"], "leib": angriffe[hn]["tief"].get("leib", [])})
		for a: Dictionary in bilder:
			# wie _vorstoss_in: gerade, seitlich versetzt (seit_m), der Schlag von oben auf die Mitte, im Schlag zurück (rueck_m)
			var sms := [0.0] + ((V.get("seit_m", []) as Array) if stoesst else [])
			if hn in nur_nied:
				sms.append(-float((a["spitze"][0] as Array)[4]))
			for sm: float in sms:
				if not ja and float(_stoss(f, fb, a, false, R, leib_t, halt, t, kt, tb, false, max_m, float(V["suche_m"]), false, sm)[1]) <= -float(R["tief"]) + float(V["suche_m"]) + GLEICH:
					ja = true
			var rm := _rueck_weit(f, {}, _klinge_ab(f.kit if f.kit != "" else f.modell), R)
			if not ja and stoesst and rm > 0.0 and float(_stoss(f, fb, a, false, R, leib_t, halt, t, kt, tb, false, max_m, float(V["suche_m"]), false, 0.0, -1.0, rm)[1]) <= -float(R["tief"]) + float(V["suche_m"]) + GLEICH:
				ja = true
	eilt = war_eilt
	if _reicht_merk.size() > 4000:
		_reicht_merk.clear()
	_reicht_merk[key] = ja
	return ja


## (6) R3 vom Geisterplatz: stünde [x] an [p] in der Sackgasse?
func sackgasse_von(x: RefCounted, p: Vector2) -> bool:
	_faden_schutz.lock()
	_sync()
	var f := finde(x.id)
	var ja := f != null and sackgasse_bei(f, p)
	_faden_schutz.unlock()
	return ja


## (6) freies Gehen: [x] geht höchstens [schritte] Schritte auf dem Weg [pfad] (aus pfad(), erster Punkt sein Punkt), je Schritt
## schritt_m auf dem Weg, Blick in Gehrichtung (weg vom nächsten Feind rückwärts mit Blick zu ihm, R1), jeder Schritt geprüft (Formen,
## Rand); gibt die gegangenen Schritte zurück. [probe]: nur gedacht (geh_probe), die Punkte gehen nach _probe
func gehe(x: RefCounted, pfad: PackedVector2Array, schritte: int, zuwenden := true, probe := false) -> int:
	_faden_schutz.lock()
	_sync()
	var f := finde(x.id)
	var n := 0
	if f != null and pfad.size() >= 2:
		fall = "kampf"
		var s := float(W()["schritt_m"])
		var lang := 0.0
		for i in range(1, pfad.size()):
			lang += pfad[i - 1].distance_to(pfad[i])
		while n < schritte:
			var weit := minf(float(n + 1) * s, lang)
			var q := _auf_pfad(pfad, weit)
			var b := (q - f.p).angle() if q.distance_to(f.p) > GLEICH else f.blick
			# R1 (Chef 08.12., 10:20): ein Schritt weg vom nächsten Feind ist Zurückweichen, Blick zu ihm, nie den Rücken (F7)
			var feind := _naechster_feind(f)
			var art := "gehen"
			if feind != null and (q - f.p).dot(feind.p - f.p) < 0.0:
				b = (feind.p - q).angle()
				art = "zurueck"
			if not stellung_frei(f, q, b):
				break
			f.p = q
			f.blick = b
			_log(art, f)
			n += 1
			if weit >= lang - GLEICH:
				break
		if zuwenden:
			_zurueck()
		else:     # Chef 14.12., 15:49 („ich klicke dahin, dass dann meine Figur auch dahin läuft“): unterwegs drehen sich die Gegner
			# noch nicht zu; ihre langen Körper schoben sich sonst nach jedem Feld in den geplanten Weg und hielten ihn an
			if probe:
				_probe = _punkte_figuren()
			else:
				mars.punkte_setzen(_punkte_figuren())
			for g: Figur in figuren:
				blicke[g.id] = g.blick
	_faden_schutz.unlock()
	return n


## (Chef 14.12., 15:49) Vorschau des freien Gehens ohne Wirkung: [x] geht den Weg [pfad] Feld für Feld wie kerbe.gd _gehen (je [je]
## Schritte, höchstens [felder] Felder, ohne Zuwenden), danach steht alles wie vorher. Gibt [Endpunkt, Felder mit Schritt, Schritte]
func geh_probe(x: RefCounted, pfad: PackedVector2Array, felder: int, je: int) -> Array:
	_faden_schutz.lock()
	var st := rng.state
	var w := wege.duplicate(true)
	var pl := protokoll.size()
	var bl := blicke.duplicate()
	var bs := blick_sync.duplicate()
	var fa := fall
	var gegangen := 0
	var benutzt := 0
	var ende := Vector2.INF
	for i in felder:
		var n := gehe(x, _kerbe_pfad_ab(pfad, gegangen), je, false, true)
		gegangen += n
		if n > 0:
			benutzt += 1
		if n < je:
			break
	var f := finde(x.id)
	if f != null:
		ende = f.p
	rng.state = st
	wege = w
	protokoll.resize(pl)
	blicke = bl
	_blicke_der_figuren(bl)
	blick_sync = bs
	fall = fa
	_probe = {}
	_sync()
	_faden_schutz.unlock()
	return [ende, benutzt, gegangen]


## der Rest des Wegs [pfad] nach [n] Schritten (wie kerbe.gd _pfad_ab)
static func _kerbe_pfad_ab(pfad: PackedVector2Array, n: int) -> PackedVector2Array:
	return load("res://regeln/kerbe.gd")._pfad_ab(pfad, n)


## nach einem Gang ohne Zuwenden (gehe … false): jetzt drehen sich die Gegner zu
func zuwenden_jetzt() -> void:
	_faden_schutz.lock()
	_sync()
	fall = "kampf"
	_zurueck()
	_faden_schutz.unlock()


static func _auf_pfad(pfad: PackedVector2Array, weit: float) -> Vector2:
	var a := pfad[0]
	for i in range(1, pfad.size()):
		var l := a.distance_to(pfad[i])
		if weit <= l + GLEICH:
			return a.lerp(pfad[i], clampf(weit / maxf(l, GLEICH), 0.0, 1.0))
		weit -= l
		a = pfad[i]
	return pfad[pfad.size() - 1]


## Flucht von [x] bis zum Rand
## Gibt false nur, wenn er in der Sackgasse steht (kein Weg zu einem Ausgang, R3)
func fliehe(x: RefCounted) -> bool:
	_faden_schutz.lock()
	var erg := _fliehe_in(x)
	_faden_schutz.unlock()
	return erg


func _fliehe_in(x: RefCounted) -> bool:
	_sync()
	var f := finde(x.id)
	if f == null:
		return true
	fall = "kampf"
	flucht(f)
	_zurueck()
	return not kein_ausweg.has(f.id)


# --------------------------------------------------------------------------------------------------------------- (5a) Durchbruch

## (5a) Durchbruch statt Sperre (Chef 13.12., 22:05/22:08; raum-flucht.md R3) und Freischlag beim Vorbeifliehen (Chef 13.12., 16:39,
## beide Seiten). Eine Rechnung für Vorschau und Ausführung: die Ebene plant die Flucht von [x], ohne etwas zu verändern:
## {frei: Weg hinaus ohne Durchbruch, moeglich: er kommt hinaus (frei oder per Durchbruch), sperrer: Kennungen der Feinde am Weg,
## stoss: Kennung → Platz, auf den der Sperrer beiseitegestoßen wird, schritte: [{h, p, b}] des Fliehenden bis hinaus,
## schlaeger: [{id, i}] wer mit Nahangriff in Reichweite kommt und ab welchem Schritt (Sperrer i 0), flaeche: Kennung → [Fläche des
## Fliehenden von ihm aus, seine Fläche vom Fliehenden aus] (Größe der Probe)}. [verbrauch] false (Vorschau): der Würfel der Ebene
## bleibt, wie er war; true (Ausführung): er läuft wie bei der Flucht vorher
func flucht_plan(x: RefCounted, verbrauch := false) -> Dictionary:
	_faden_schutz.lock()
	_sync()
	var f := finde(x.id)
	var erg := {"frei": false, "moeglich": false, "sperrer": [], "stoss": {}, "schritte": [], "schlaeger": [], "flaeche": {}}
	if f != null:
		var zustand := rng.state
		erg = _flucht_plan_in(f)
		if not verbrauch:
			rng.state = zustand
	_faden_schutz.unlock()
	return erg


## (5a) Befreien: der Plan des Durchbruchs zum Platz [hin] statt hinaus (wie flucht_plan; zusätzlich „pfad“: der Weg nach dem
## Beiseitedrücken mit dem Startpunkt). frei: es gibt einen Weg ohne Durchbruch
func durchbruch_plan(x: RefCounted, hin: Vector2, verbrauch := false) -> Dictionary:
	_faden_schutz.lock()
	_sync()
	var f := finde(x.id)
	var erg := {"frei": false, "moeglich": false, "sperrer": [], "stoss": {}, "schritte": [], "schlaeger": [], "flaeche": {}, "pfad": PackedVector2Array()}
	if f != null:
		var zustand := rng.state
		erg = _flucht_plan_in(f, hin)
		if not verbrauch:
			rng.state = zustand
	_faden_schutz.unlock()
	return erg


## kann [f] den Weg [w] (Punkte nach seinem) Schritt für Schritt gehen, wie gehe() prüft (Stellung frei mit dem Blick, den gehe() setzt)?
## Ändert nichts
func _gangbar(f: Figur, w: PackedVector2Array) -> bool:
	if w.is_empty():
		return false
	var p0 := f.p
	var b0 := f.blick
	var pfad := PackedVector2Array([f.p]) + w
	var lang := 0.0
	for i in range(1, pfad.size()):
		lang += pfad[i - 1].distance_to(pfad[i])
	var s := float(W()["schritt_m"])
	var ja := true
	var n := 0
	while true:
		var weit := minf(float(n + 1) * s, lang)
		var q := _auf_pfad(pfad, weit)
		var b := (q - f.p).angle() if q.distance_to(f.p) > GLEICH else f.blick
		var feind := _naechster_feind(f)
		if feind != null and (q - f.p).dot(feind.p - f.p) < 0.0:
			b = (feind.p - q).angle()
		if not stellung_frei(f, q, b):
			ja = false
			break
		f.p = q
		f.blick = b
		n += 1
		if weit >= lang - GLEICH:
			break
	f.p = p0
	f.blick = b0
	return ja


## die Schritte auf dem Weg [punkte] (je schritt_m, der letzte am Ziel), Blick in Wegrichtung, als „gehen“
func _schritte_auf(punkte: PackedVector2Array, b0: float) -> Array:
	var aus := []
	var lang := 0.0
	for i in range(1, punkte.size()):
		lang += punkte[i - 1].distance_to(punkte[i])
	var s := float(W()["schritt_m"])
	var vor := punkte[0]
	var b := b0
	var n := 1
	while true:
		var weit := minf(float(n) * s, lang)
		var q := _auf_pfad(punkte, weit)
		b = (q - vor).angle() if q.distance_to(vor) > GLEICH else b
		aus.append({"h": "gehen", "p": q, "b": b})
		vor = q
		if weit >= lang - GLEICH:
			break
		n += 1
	return aus


func _flucht_plan_in(f: Figur, hin := Vector2.INF) -> Dictionary:
	var zum := hin != Vector2.INF     # Befreien zu einem Platz statt Flucht hinaus
	var erg := {"frei": false, "moeglich": false, "sperrer": [], "stoss": {}, "schritte": [], "schlaeger": [], "flaeche": {}, "pfad": PackedVector2Array()}
	var stand := {}
	for x: Figur in figuren:
		stand[x.id] = [x.p, x.blick, x.fort]
	var feinde := figuren.filter(func(x: Figur) -> bool: return x.seite != f.seite and not x.fort)
	for x: Figur in feinde:     # Fläche von vorn, wie sie vor dem Durchbruch dastehen (vor jedem Beiseitedrücken)
		erg["flaeche"][x.id] = [sichtflaeche_frei(x, f), sichtflaeche_frei(f, x)]
	if zum and not frei_fuer(f, kapsel_bei(f, hin, f.blick)):     # Befreien nur zu einem freien Platz (steht dort einer, kein Durchbruch)
		return erg
	# Build 329 (Chef 15.12., 10:09 „ich kann da nicht hinter die Wölfe klicken“): die Wegsuche rechnet den Körper als Kreis um seinen
	# Punkt, die Ebene als Kapsel, die bis 0,2 m vor dem Punkt steht (form_je_art „vorn“); am Gegner fand sie so einen Umweg, auf dem er
	# keinen Schritt weit kam, und der Platz galt als frei. Frei ist der Weg darum nur, wenn er ihn Schritt für Schritt gehen kann
	var sim := {"fort": _gangbar(f, weg_zum(f, hin))} if zum else _flucht_sim(f, stand)
	if bool(sim["fort"]):
		erg["frei"] = true
		erg["moeglich"] = true
		erg["schritte"] = sim.get("schritte", [])
	else:
		# Weg hinaus, bei dem Feinde nicht sperren (Hindernisse, Wände, Verbündete wie immer); schmal, sonst weit geplant
		var pfad := PackedVector2Array()
		var r := breite(f)
		for weit: bool in ([false] if zum else [false, true]):
			r = umkreis(f) if weit else breite(f)
			if zum:
				pfad = Weg.suche(f.p, PackedVector2Array([hin]), r, rand, sperren(f, feinde), waende(false))
			else:
				pfad = Weg.suche(f.p, Weg.ausgang_ziele(r, rand, ausgang_strecken()), r, rand, sperren(f, feinde), waende(true), true)
			if not pfad.is_empty():
				break
		if not pfad.is_empty():
			var punkte := PackedVector2Array([f.p]) + pfad
			for x: Figur in feinde:
				var k := kapsel(x)
				for i in range(1, punkte.size()):
					if Arena.strecke_strecke(punkte[i - 1], punkte[i], k[0], k[1]) < float(k[2]) + r - GLEICH:
						erg["sperrer"].append(x.id)
						break
			# Reihenfolge des Beiseitestoßens: die erste, in der jeder Sperrer einen Platz findet
			var alle_weg := false
			for reihe: Array in _reihen(erg["sperrer"]):
				alle_weg = true
				erg["stoss"] = {}
				for id: String in reihe:
					var x := finde(id)
					var st: Array = _stoss_platz(x, punkte, r)
					if st.is_empty():
						alle_weg = false
						break
					x.p = st[0]
					x.blick = st[1]
					erg["stoss"][id] = st
				if alle_weg:
					break
				for id: String in erg["sperrer"]:
					finde(id).p = stand[id][0]
					finde(id).blick = stand[id][1]
			if alle_weg and not erg["sperrer"].is_empty() and zum:
				var w2 := weg_zum(f, hin)
				if not w2.is_empty():
					erg["moeglich"] = true
					erg["pfad"] = PackedVector2Array([f.p]) + w2
					erg["schritte"] = _schritte_auf(erg["pfad"], f.blick)
			elif alle_weg and not erg["sperrer"].is_empty():
				var sim2 := _flucht_sim(f, {})
				if bool(sim2["fort"]):
					erg["moeglich"] = true
					erg["schritte"] = sim2["schritte"]
	if bool(erg["moeglich"]):
		_schlaeger(f, erg)
	for x: Figur in figuren:
		if stand.has(x.id):
			x.p = stand[x.id][0]
			x.blick = stand[x.id][1]
			x.fort = stand[x.id][2]
	return erg


## die Flucht von [f] zur Probe gehen (flucht wie im Kampf), die Schritte aufnehmen, dann [f] zurückstellen. {fort, schritte}
func _flucht_sim(f: Figur, _stand: Dictionary) -> Dictionary:
	var p0 := f.p
	var b0 := f.blick
	var alt_fall := fall
	var alt_kein := kein_ausweg.has(f.id)
	var alt_bei := bei_schritt
	bei_schritt = Callable()
	_aufnahme = []
	var fort_ := flucht(f)
	var schritte: Array = (_aufnahme as Array).filter(func(s: Dictionary) -> bool: return s["id"] == f.id and String(s["h"]) != "fort" and String(s["h"]) != "sackgasse")
	_aufnahme = null
	bei_schritt = alt_bei
	fall = alt_fall
	if alt_kein:
		kein_ausweg[f.id] = true
	else:
		kein_ausweg.erase(f.id)
	f.p = p0
	f.blick = b0
	f.fort = false
	return {"fort": fort_, "schritte": schritte}


## nächster freier Platz für den Sperrer [x] neben dem Weg [punkte] (Abstand zur Wegmitte mehr als [r] plus seine Dicke), höchstens
## durchbruch.stoss_weit_m weit, im Rand, mit dem eigenen Blick oder gedreht (lange Figuren schwenken beiseite); [Punkt, Blick], leer: keiner
const STOSS_DREH := [0.0, 45.0, -45.0, 90.0, -90.0, 135.0, -135.0, 180.0]     # Suchschritte der Drehung, Rechengenauigkeit
func _stoss_platz(x: Figur, punkte: PackedVector2Array, r: float) -> Array:
	var weit := float(W().get("durchbruch", {}).get("stoss_weit_m", 0.0))
	for ring in range(0, int(weit / PLATZ_RING_M) + 1):
		var best: Array = []
		for i in (PLATZ_RICHTUNGEN if ring > 0 else 1):
			var q := x.p + Vector2.from_angle(TAU * i / float(PLATZ_RICHTUNGEN)) * (ring * PLATZ_RING_M)
			for dg: float in STOSS_DREH:
				var b := x.blick + deg_to_rad(dg)
				var k := kapsel_bei(x, q, b)
				var frei := true
				for j in range(1, punkte.size()):
					if Arena.strecke_strecke(punkte[j - 1], punkte[j], k[0], k[1]) < float(k[2]) + r + GLEICH:
						frei = false
						break
				if frei and frei_fuer(x, k) and im_rand(k):
					best = [q, b]
					break
			if not best.is_empty():
				return best
	return []


## alle Reihenfolgen von [ids] (höchstens STOSS_REIHEN_MAX Sperrer werden umgestellt, Rechengrenze)
const STOSS_REIHEN_MAX := 4
static func _reihen(ids: Array) -> Array:
	if ids.size() <= 1 or ids.size() > STOSS_REIHEN_MAX:
		return [ids]
	var aus := []
	for i in ids.size():
		var rest := ids.duplicate()
		rest.remove_at(i)
		for t: Array in _reihen(rest):
			aus.append([ids[i]] + t)
	return aus


## wer schlägt frei: jeder Feind mit Nahangriff, der [f] an einem Schritt der Flucht trifft (trifft, Blick zu ihm), einmal, ab dem ersten
## solchen Schritt; Sperrer am Anfang (i 0). Prüft auch den Startplatz
func _schlaeger(f: Figur, erg: Dictionary) -> void:
	var schon := {}
	for id: String in erg["sperrer"]:     # Sperrer schlagen frei, wenn sie einen Nahangriff haben (wie jeder Freischlag)
		schon[id] = true
		var s := finde(id)
		if s != null and not bester(s).is_empty():
			erg["schlaeger"].append({"id": id, "i": 0})
	var orte: Array = [{"p": f.p, "b": f.blick}] + Array(erg["schritte"])
	for i in orte.size():
		f.p = orte[i]["p"]
		f.blick = orte[i]["b"]
		if i > 0 and hinaus(f.p, kapsel(f)):
			break
		for y: Figur in figuren:
			if y.seite == f.seite or y.fort or schon.has(y.id) or bester(y).is_empty():
				continue
			var b := y.blick
			y.blick = (f.p - y.p).angle() if f.p.distance_to(y.p) > GLEICH else y.blick
			var ja := trifft(y, bester(y), f)
			y.blick = b
			if ja:
				schon[y.id] = true
				erg["schlaeger"].append({"id": y.id, "i": i})


## Fläche von [t], wie [f] sie von vorn sieht, ohne Deckung (Größe im Durchbruch; sichtflaeche ohne Hindernisse)
func sichtflaeche_frei(f: Figur, t: Figur) -> float:
	var d := t.p - f.p
	var quer := d.normalized().orthogonal() if d.length() > GLEICH else Vector2.UP
	var k := kapsel(t)
	var br := 2.0 * float(k[2]) + absf(((k[1] as Vector2) - (k[0] as Vector2)).dot(quer))
	return br * (t.hoehe_ziel if t.hoehe_ziel > 0.0 else t.hoehe)


## (5a) Ausführung des Plans [plan] von flucht_plan: stößt beim ersten Aufruf die Sperrer beiseite (Schritt „gestossen“), dann geht
## [x] die Schritte von [von] bis [bis] (ausschließlich; -1: alle). [letzter]: das Stück ist das letzte, die Schritte heißen wie bei
## der Flucht und am Ende ist er fort; sonst heißen sie „gehen“ (das Bild geht bis zum nächsten Freischlag). Gibt true, wenn fort
func flucht_gehen(x: RefCounted, plan: Dictionary, von: int, bis: int, letzter: bool) -> bool:
	_faden_schutz.lock()
	_sync()
	fall = "kampf"
	var fort_ := false
	var f := finde(x.id)
	var schritte: Array = plan["schritte"]
	if bis < 0 or bis > schritte.size():
		bis = schritte.size()
	if not plan.has("gestossen"):
		plan["gestossen"] = []
	if f != null:
		for i in range(von, bis):
			# (5a, Chef 14.12., 14:57 „der geht zur Seite … ich breche da nicht durch“): ein Sperrer wird erst beiseitegestoßen, wenn der
			# Fliehende ihn erreicht (sein Körper am nächsten Schritt den des Sperrers berührt); „warte“: so viele Schritte läuft er bis dahin
			var k: Array = kapsel_bei(f, schritte[i]["p"], schritte[i]["b"])
			for id: String in plan["stoss"]:
				if id in plan["gestossen"]:
					continue
				var s := finde(id)
				if s == null:
					continue
				var ks: Array = kapsel(s)
				if Arena.strecke_strecke(k[0], k[1], ks[0], ks[1]) < float(k[2]) + float(ks[2]) + GLEICH:
					_durch_stoss(s, plan["stoss"][id], f.id, i - von)
					plan["gestossen"].append(id)
			f.p = schritte[i]["p"]
			f.blick = schritte[i]["b"]
			_log(String(schritte[i]["h"]) if letzter else "rennen", f)     # (5a) bis zum letzten Freischlag oder zum Platz: gerannt
		if bis == schritte.size():
			for id: String in plan["stoss"]:     # wen der Weg nicht berührt hat (Rechengrenze), am Ende
				if not id in plan["gestossen"]:
					_durch_stoss(finde(id), plan["stoss"][id], f.id, bis - von)
					plan["gestossen"].append(id)
			# (5a, Chef 14.12., 14:57 „warum dreht sich dann der Wolf … nicht wieder zum Held?“): die Gestoßenen drehen sich zu ihm,
			# auch dem Fliehenden nach (zu seinem letzten Punkt)
			for id: String in plan["gestossen"]:
				var s := finde(id)
				if s == null:
					continue
				var b := (f.p - s.p).angle() if f.p.distance_to(s.p) > GLEICH else s.blick
				if absf(angle_difference(s.blick, b)) <= GLEICH:
					continue
				if stellung_frei(s, s.p, b):
					s.blick = b
					_log("drehen", s)
					continue
				# reicht der Platz zum Drehen nicht (lange Figur neben dem Weg), tritt er dabei so wenig wie nötig beiseite,
				# höchstens durchbruch.zurueckdrehen_tritt_m; ohne freien Platz bleibt er, wie er steht
				var q := _dreh_tritt(s, f.p)
				if q.size() == 2:
					s.p = q[0]
					s.blick = q[1]
					_log("seitschritt", s)
					continue
				# auch dafür kein Platz (Baum, Wand): so weit zu ihm, wie es frei bleibt
				var bt := s.blick
				for n in range(1, 9):
					var bn := lerp_angle(s.blick, b, n / 8.0)
					var kn := kapsel_bei(s, s.p, bn)
					if not (frei_fuer(s, kn) and im_rand(kn)):
						break
					bt = bn
				if absf(angle_difference(s.blick, bt)) > GLEICH:
					s.blick = bt
					_log("drehen", s)
		if letzter and bool(plan["moeglich"]):
			f.fort = true
			_log("fort", f)
			fort_ = true
	_zurueck()
	_faden_schutz.unlock()
	return fort_


## (5a) [s] wird auf [st] ([Punkt, Blick]) gestoßen; [von] läuft bis dahin [n] Schritte (für das Bild: erst dann der Stoß)
func _durch_stoss(s: Figur, st: Array, von: String, n: int) -> void:
	if s == null:
		return
	s.p = st[0]
	s.blick = st[1]
	_log("gestossen", s)
	if fall == "kampf" and wege.has(s.id) and not (wege[s.id] as Array).is_empty():
		(wege[s.id] as Array)[-1]["warte"] = [von, n]


## (5a) nächster Platz höchstens durchbruch.zurueckdrehen_tritt_m neben [s], an dem er zu [ziel] blickt und den er frei erreicht;
## [Punkt, Blick], leer: keiner
func _dreh_tritt(s: Figur, ziel: Vector2) -> Array:
	var weit := float(W().get("durchbruch", {}).get("zurueckdrehen_tritt_m", 0.0))
	for ring in range(1, roundi(weit / PLATZ_RING_M) + 1):
		for i in PLATZ_RICHTUNGEN:
			var q := s.p + Vector2.from_angle(TAU * i / float(PLATZ_RICHTUNGEN)) * (ring * PLATZ_RING_M)
			if q.distance_to(ziel) <= GLEICH:
				continue
			var b := (ziel - q).angle()
			if stellung_frei(s, q, b):
				return [q, b]
	return []
