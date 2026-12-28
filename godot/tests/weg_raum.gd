# Raum und Flucht, Schritt 3 (PROJEKTPLAN 2.3 Muss-Punkt (5); docs/regeln/raum-flucht.md R3 bis R5; Chef 07.12., 13:37/15:0x; Chef
# 08.12., 10:20 Frage 5 „Ausgänge für alle“; Chef 09.12., 14:15): Hindernisse und Ausgänge als Daten, Wegsuche der Ebene.
#  1. Wegsuche (regeln/weg.gd): gerade, wenn frei; um Kreis und Vieleck herum mit Abstand der eigenen Breite; kürzester Weg; zu eng
#     oder zugestellt: kein Weg.
#  2. Ebene: Heranrücken um ein Hindernis herum, nie hindurch; ohne Hindernis auf der Geraden Schritt für Schritt wie am Ort ohne Daten.
#  3. Flucht am vermessenen Ort: nur durch einen Ausgang, nie durch die Wand, um das Hindernis herum; Ausgang zugestellt: Sackgasse,
#     er bleibt (R3), auch in den Regeln (mars.gd _fort).
#  4. Daten (regeln/kampforte.json): jeder Kampfort (kampfort.gd PLAETZE, HOEHLENPLAETZE) hat Rand im Rechteck rand_m, Ausgänge,
#     Hindernisse im Feld; alle Startplätze frei; von jedem Startplatz ein Weg hinaus und zu jedem Startplatz der anderen Seite.
#  5. Requisiten des Höhlenlichts (daten/hoehlenlicht.json, Chef 28.12., 16:17): Feuer, Stein, Kisten, Pfosten und Standfackel im Feld
#     sind Hindernisse: kein Weg führt hindurch, um jedes führt ein Weg herum, und kein Startplatz verschiebt sich ihretwegen.
# Gegenprobe: WEG_GEGENPROBE=1 stellt in Fall 2 die Wegsuche ab (Regel gebrochen), der Test muss rot sein.
# Run: godot --headless --path godot -s res://tests/weg_raum.gd   (Exit 0 = alles gut)
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")
const Weg = preload("res://regeln/weg.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const HELD := "held:FIGHTER:longsword"
const EPS := 0.01     # Rechengenauigkeit in Metern, keine Spielzahl

var fehler := 0
var gut := 0
var gegenprobe := OS.get_environment("WEG_GEGENPROBE") == "1"


func _initialize() -> void:
	_suche()
	_heran()
	_gleich_ohne_hindernis()
	_flucht()
	_sackgasse()
	_regeln()
	_arten()
	_daten()
	_requisiten()
	print("WEGRAUM %d gut, %d falsch" % [gut, fehler])
	quit(1 if fehler > 0 else 0)


func ok(was: String, bed: bool, text: String) -> void:
	if bed:
		gut += 1
		print("  ok %s: %s" % [was, text])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [was, text])


static func _laenge(von: Vector2, w: PackedVector2Array) -> float:
	var l := 0.0
	var a := von
	for q: Vector2 in w:
		l += a.distance_to(q)
		a = q
	return l


## kleinster Abstand des Wegs zu den Sperren
static func _abstand(von: Vector2, w: PackedVector2Array, sperren: Array) -> float:
	var m := INF
	var a := von
	for q: Vector2 in w:
		for s: Dictionary in sperren:
			m = minf(m, Weg.abstand(a, q, s))
		a = q
	return m


static func _rechteck(bx: float, by: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-bx, -by), Vector2(bx, -by), Vector2(bx, by), Vector2(-bx, by)])


static func _waende(rand: PackedVector2Array, ausgaenge := []) -> Array:
	var aus := []
	for i in rand.size():
		if not i in ausgaenge:
			aus.append([rand[i], rand[(i + 1) % rand.size()]])
	return aus


func _suche() -> void:
	var rand := _rechteck(7.0, 5.0)
	var r := 0.3
	var a := Vector2(-3.0, 0.0)
	var b := Vector2(3.0, 0.0)
	var w := Weg.suche(a, PackedVector2Array([b]), r, rand, [], _waende(rand))
	ok("Suche gerade", w.size() == 1 and w[0].distance_to(b) < EPS, "ohne Sperre ein Stück gerade zum Ziel (%d Punkte)" % w.size())
	# Kreis mitten auf der Geraden: außen herum, Abstand mindestens die eigene Breite, Länge nahe am kürzesten Weg (Tangenten + Bogen)
	var fels := {"p": Vector2(0.0, 0.0), "r": 0.8}
	w = Weg.suche(a, PackedVector2Array([b]), r, rand, [fels], _waende(rand))
	var rho := 0.8 + r
	var tang := sqrt(9.0 - rho * rho)
	var best := 2.0 * tang + rho * (PI - 2.0 * acos(rho / 3.0))
	var l := _laenge(a, w)
	ok("Suche Kreis", w.size() >= 2 and _abstand(a, w, [fels]) >= r - EPS and l >= best - EPS and l <= best * 1.08,
		"um den Fels (0,8 m) herum: %d Punkte, Abstand %.2f m (Breite %.2f), Länge %.2f m (kürzester %.2f, gerade 6,00)" % [w.size(), _abstand(a, w, [fels]), r, l, best])
	# Vieleck (Teich): nie hinein, an der kürzeren Seite vorbei
	var teich := {"vieleck": PackedVector2Array([Vector2(-1.0, -0.5), Vector2(1.0, -0.5), Vector2(1.0, 3.0), Vector2(-1.0, 3.0)])}
	w = Weg.suche(a, PackedVector2Array([b]), r, rand, [teich], _waende(rand))
	var unten := true
	for q: Vector2 in w:
		unten = unten and q.y < 0.0 + EPS
	ok("Suche Vieleck", w.size() >= 2 and _abstand(a, w, [teich]) >= r - EPS and unten,
		"um den Teich an der kurzen Seite: %d Punkte, Abstand %.2f m, alle Punkte auf der kurzen Seite %s" % [w.size(), _abstand(a, w, [teich]), unten])
	# Lücke zwischen zwei Felsen: breit genug hindurch, zu eng außen herum
	var f1 := {"p": Vector2(0.0, 1.0), "r": 0.6}
	var f2 := {"p": Vector2(0.0, -1.0), "r": 0.6}
	var durch := Weg.suche(a, PackedVector2Array([b]), 0.3, rand, [f1, f2], _waende(rand))
	var aussen := Weg.suche(a, PackedVector2Array([b]), 0.5, rand, [f1, f2], _waende(rand))
	ok("Suche Lücke", durch.size() == 1 and aussen.size() >= 2 and _abstand(a, aussen, [f1, f2]) >= 0.5 - EPS,
		"Lücke 0,8 m: mit Breite 0,3 gerade hindurch (%d Punkt), mit Breite 0,5 außen herum (%d Punkte, Abstand %.2f m)" % [durch.size(), aussen.size(), _abstand(a, aussen, [f1, f2])])
	# Riegel von Wand zu Wand: kein Weg
	var riegel := {"vieleck": PackedVector2Array([Vector2(-0.3, -5.0), Vector2(0.3, -5.0), Vector2(0.3, 5.0), Vector2(-0.3, 5.0)])}
	w = Weg.suche(a, PackedVector2Array([b]), r, rand, [riegel], _waende(rand))
	ok("Suche Riegel", w.is_empty(), "Riegel von Wand zu Wand: kein Weg (%d Punkte)" % w.size())
	# Wand: der Weg bleibt im Rand, auch wenn außen herum kürzer wäre (einspringende Ecke)
	var winkel := PackedVector2Array([Vector2(-7, -5), Vector2(7, -5), Vector2(7, 5), Vector2(1, 5), Vector2(1, 0), Vector2(-1, 0), Vector2(-1, 5), Vector2(-7, 5)])
	a = Vector2(-3.0, 3.0)
	b = Vector2(3.0, 3.0)
	w = Weg.suche(a, PackedVector2Array([b]), r, winkel, [], _waende(winkel))
	var drin := true
	for q: Vector2 in w:
		drin = drin and Geometry2D.is_point_in_polygon(q, winkel)
	var wand_ab := INF
	var p0 := a
	for q: Vector2 in w:
		for wd: Array in _waende(winkel):
			wand_ab = minf(wand_ab, Weg.strecke_strecke(p0, q, wd[0], wd[1]))
		p0 = q
	ok("Suche Wand", w.size() >= 3 and drin and wand_ab >= r - EPS, "um die einspringende Wand: %d Punkte, alle im Rand %s, Abstand zur Wand %.2f m" % [w.size(), drin, wand_ab])


func _neu(fall: String, seed_ := 7) -> Ebene:
	var e := Ebene.new(seed_)
	e.fall = fall
	return e


## nie eine Kapsel in einem Hindernis; gibt die Zahl der Verstöße über alle Schritte (über bei_schritt gezählt)
func _wacht(e: Ebene, zaehler: Array, wand := false) -> void:
	e.bei_schritt = func(f: Ebene.Figur, _p: Vector2) -> bool:
		var k := Ebene.kapsel(f)
		for h: Dictionary in e.hindernisse:
			if e._hindernis_abstand(k, h) < -EPS:
				zaehler[0] += 1
		if not e.frei_fuer(f, k):
			zaehler[0] += 1
		if wand and not e.wand_frei(k):
			zaehler[0] += 1
		return false


func _heran() -> void:
	var e := _neu("umweg")
	var h := e.neu("held", "PARTY", HELD, Vector2(-3.0, 0.0))
	var w := e.neu("wolf", "FOES", "Wolf", Vector2(3.0, 0.0))
	e.hindernisse.append({"p": Vector2(0.0, 0.0), "r": 0.9, "weg": true, "schuss": true, "deckung": true, "hoehe": 1.2})
	if gegenprobe:
		e.hindernisse[0]["weg"] = false     # Regel gebrochen: das Hindernis sperrt nicht, der Wolf läuft hindurch
	var verstoss := [0]
	_wacht(e, verstoss)
	if gegenprobe:
		e.bei_schritt = func(f: Ebene.Figur, _p: Vector2) -> bool:
			if Arena.kapsel_abstand(Ebene.kapsel(f), [Vector2.ZERO, Vector2.ZERO, 0.9]) < -EPS:
				verstoss[0] += 1
			return false
	var gerade := ceili((w.p.distance_to(h.p)) / float(Arena.w()["schritt_m"]))
	var n := 0
	for zug in 4:
		if e.trifft(w, Ebene.bester(w), h):
			break
		n += e.heranruecken(w, h, 9)
	var quer := 0.0
	for z: String in e.protokoll:
		if "figur=wolf" in z and " y=" in z:
			quer = maxf(quer, absf(float(z.split(" y=")[1].split(" ")[0])))
	ok("Heranrücken Umweg", e.trifft(w, Ebene.bester(w), h) and verstoss[0] == 0 and quer > 0.9,
		"Wolf geht um den Fels (0,9 m) zum Helden: %d Schritte (gerade wären höchstens %d), größter Abstand von der Geraden %.2f m, %d Schritte in Fels oder Figur" % [n, gerade, quer, verstoss[0]])
	# Sture (setzt_ab false) gehen den Umweg auch: auf dem Umweg darf ein Schritt vom nächsten Feind wegführen? Nein: er wartet nicht
	# vor dem Fels, wenn der Weg herum nie weiter weg vom Feind führt
	var e2 := _neu("umweg_skelett")
	var h2 := e2.neu("held", "PARTY", HELD, Vector2(-3.0, 0.0))
	var s := e2.neu("skelett", "FOES", "Skelett:schwert", Vector2(3.0, 0.0))
	e2.hindernisse.append({"p": Vector2(0.0, 0.0), "r": 0.9, "weg": true, "schuss": true, "deckung": true, "hoehe": 1.2})
	var v2 := [0]
	_wacht(e2, v2)
	for zug in 8:
		if e2.trifft(s, Ebene.bester(s), h2):
			break
		e2.heranruecken(s, h2, 3)
	ok("Heranrücken Umweg stur", e2.trifft(s, Ebene.bester(s), h2) and v2[0] == 0,
		"Skelett (langsam, setzt sich nie ab) kommt um den Fels zum Helden (trifft %s), %d Schritte in Fels oder Figur" % [e2.trifft(s, Ebene.bester(s), h2), v2[0]])


## am vermessenen Ort ohne Hindernis auf der Geraden gehen alle Schritt für Schritt wie am Ort ohne Daten (die Wegsuche greift nur
## ein, wenn etwas im Weg steht)
func _gleich_ohne_hindernis() -> void:
	var zeilen := []
	for mit: bool in [false, true]:
		var e := _neu("gleich", 11)
		if mit:
			e.ort = "test"
			e.ausgaenge = [0, 1, 2, 3]
			e.hindernisse.append({"p": Vector2(0.0, 4.2), "r": 0.5, "weg": true, "schuss": true, "deckung": true, "hoehe": 1.0})
		var h := e.neu("held", "PARTY", HELD, Vector2(-3.2, 0.35))
		var w1 := e.neu("wolf1", "FOES", "Wolf", Vector2(3.65, -1.65))
		var w2 := e.neu("wolf2", "FOES", "Wolf", Vector2(3.1, 1.2))
		for zug in 3:
			e.heranruecken(w1, h, 9)
			e.heranruecken(w2, h, 9)
		zeilen.append("\n".join(e.protokoll.filter(func(z: String) -> bool: return not "hindernis" in z)))
	ok("Gleich ohne Hindernis", zeilen[0] == zeilen[1] and String(zeilen[0]).length() > 100,
		"zwei Wölfe zum Helden, Fels abseits: Protokoll am vermessenen Ort gleich dem ohne Daten (%d Zeichen)" % String(zeilen[0]).length())


## Testort: Rechteck 14 × 10, Ausgang nur die hintere Kante der Gruppe (x = −7, Kante 3) und ein Stück oben
func _ort(e: Ebene, ausgaenge: Array) -> void:
	e.ort = "test"
	e.rand = _rechteck(7.0, 5.0)
	e.ausgaenge = ausgaenge


func _flucht() -> void:
	# Wolf rechts, Ausgang nur links (Kante 3: x = −7); ein Fels auf der Geraden; der Held steht abseits
	var e := _neu("flucht_ausgang")
	_ort(e, [3])
	e.hindernisse.append({"p": Vector2(0.0, 0.0), "r": 1.0, "weg": true, "schuss": true, "deckung": true, "hoehe": 1.5})
	var w := e.neu("wolf", "FOES", "Wolf", Vector2(4.0, 0.0))
	e.neu("held", "PARTY", HELD, Vector2(2.0, -3.5))
	var verstoss := [0]
	_wacht(e, verstoss, true)
	var fort := e.flucht(w)
	var letzte := ""
	var schritte := 0
	for z: String in e.protokoll:
		if "figur=wolf" in z:
			letzte = z
			schritte += 1
	ok("Flucht Ausgang", fort and w.fort and "handlung=fort" in letzte and Ebene.kapsel(w)[0].x < -7.0 + float(w.k["r"]) + EPS and verstoss[0] == 0,
		"Wolf flieht von (4|0) um den Fels zum einzigen Ausgang links: fort %s bei x %.2f, %d Zeilen, %d Schritte in Fels, Figur oder Wand" % [fort, w.p.x, schritte, verstoss[0]])
	# nächster Rand ist Wand (rechts, 3 m), der Ausgang liegt 11 m weit links: er geht nicht durch die Wand
	var e2 := _neu("flucht_wand")
	_ort(e2, [3])
	var w2 := e2.neu("wolf", "FOES", "Wolf", Vector2(5.5, 3.0))
	var v2 := [0]
	_wacht(e2, v2, true)
	var fort2 := e2.flucht(w2)
	ok("Flucht nicht durch die Wand", fort2 and Ebene.kapsel(w2)[0].x < -7.0 + float(w2.k["r"]) + EPS and v2[0] == 0,
		"Wolf 1,5 m vor der rechten Wand flieht zum Ausgang links (x %.2f), %d Schritte in der Wand" % [w2.p.x, v2[0]])
	# ohne Daten (Rechteck, ganz Ausgang, R4) wie bisher: zum nächsten Rand
	var e3 := _neu("flucht_alt")
	var w3 := e3.neu("wolf", "FOES", "Wolf", Vector2(5.5, 3.0))
	var fort3 := e3.flucht(w3)
	ok("Flucht ohne Daten", fort3 and w3.p.x > 5.5, "ohne vermessenen Rand zum nächsten Rand wie bisher (x %.2f)" % w3.p.x)


func _sackgasse() -> void:
	# Ausgang: ein 1,6 m breites Stück unten (Vieleck mit eigener Kante); der Held steht darin
	var e := _neu("sackgasse")
	e.ort = "test"
	e.rand = PackedVector2Array([Vector2(-7, -5), Vector2(-0.8, -5), Vector2(0.8, -5), Vector2(7, -5), Vector2(7, 5), Vector2(-7, 5)])
	e.ausgaenge = [1]
	var w := e.neu("wolf", "FOES", "Wolf", Vector2(3.0, 2.0))
	var h := e.neu("held", "PARTY", HELD, Vector2(0.0, -4.3))
	h.blick = PI / 2.0
	var zu := e.sackgasse(w)
	var p0 := w.p
	var fort := e.flucht(w)
	var zeile := e.protokoll.filter(func(z: String) -> bool: return "handlung=sackgasse" in z).size()
	ok("Sackgasse", zu and not fort and not w.fort and zeile == 1 and w.p.distance_to(p0) < EPS and e.kein_ausweg.has("wolf"),
		"Held steht im einzigen Ausgang (1,6 m): Sackgasse %s, Wolf flieht nicht (fort %s), bleibt am Platz, Zeile „sackgasse“ %d" % [zu, fort, zeile])
	# der Held tritt zur Seite: der Weg ist frei
	h.p = Vector2(-4.0, -2.0)
	var frei := not e.sackgasse(w)
	var fort2 := e.flucht(w)
	ok("Sackgasse gelöst", frei and fort2 and absf(Ebene.kapsel(w)[0].x) < 0.8 and Ebene.kapsel(w)[0].y < -5.0 + float(w.k["r"]) + EPS and not e.kein_ausweg.has("wolf"),
		"Held zur Seite: keine Sackgasse %s, Wolf fort durch die Lücke bei (%.2f|%.2f)" % [frei, w.p.x, w.p.y])
	# der Held selbst (Warnung in Schritt 4): eingekreist an der Wand
	var e2 := _neu("sackgasse_held")
	_ort(e2, [1])     # Ausgang nur rechts (x = 7)
	var h2 := e2.neu("held", "PARTY", HELD, Vector2(-6.3, 4.3))
	var vor := e2.sackgasse(h2)
	e2.neu("wolf1", "FOES", "Wolf", Vector2(-5.3, 4.2)).blick = PI
	e2.neu("wolf2", "FOES", "Wolf", Vector2(-6.2, 3.3)).blick = PI / 2.0
	e2.neu("wolf3", "FOES", "Wolf", Vector2(-5.4, 3.3)).blick = PI * 0.75
	ok("Sackgasse Held", not vor and e2.sackgasse(h2), "Held in der Ecke: frei keine Sackgasse (%s), von drei Wölfen eingekreist Sackgasse (%s)" % [not vor, e2.sackgasse(h2)])


## lange und sture Arten am echten Ort (Prüferbefund 13.12.): Grimmzahn (lang) und Skelett (setzt sich nicht ab) fliehen vom
## Startplatz der Gegner an jedem Kampfort hinaus, auch mit dem Helden am Platz, nie durch Wand oder Kulisse; Heranrücken von dort
## kommt beim Helden an. Schuss und Deckung der Hindernisse bleiben bis Schritt 5 aus (kampforte.json regeln schuss_deckung)
func _arten() -> void:
	var start: Dictionary = Arena.w()["start_je_platz"]
	var pf: Array = start["FOES:vorn:allein"]
	var pp: Array = start["PARTY:vorn:allein"]
	var schlecht := PackedStringArray()
	var faelle := 0
	for kennung: String in Ebene.orte():
		for art: String in ["Grimmzahn", "Skelett:schwert", "Wolf"]:
			for tun: String in ["flucht", "heran"]:
				var e := Ebene.new(3)
				e.ort_setzen(kennung)
				e.fall = "arten"
				var h: Ebene.Figur = e.neu("h", "PARTY", HELD, Vector2(float(pp[0]), float(pp[1])), 0.0)
				h.p = e.freier_platz(h)
				var f: Ebene.Figur = e.neu("x", "FOES", art, Vector2(float(pf[0]), float(pf[1])), PI)
				f.p = e.freier_platz(f)
				var z := [0]
				_wacht(e, z, tun == "flucht")
				faelle += 1
				if tun == "flucht":
					if not e.flucht(f) or z[0] > 0:
						schlecht.append("%s %s flieht nicht (fort %s, Verstöße %d)" % [kennung, art, f.fort, z[0]])
				else:
					for zug in 12:
						if e.trifft(f, Ebene.bester(f), h):
							break
						e.heranruecken(f, h, 9)
					if not e.trifft(f, Ebene.bester(f), h) or z[0] > 0:
						schlecht.append("%s %s kommt nicht an (Verstöße %d)" % [kennung, art, z[0]])
	ok("Arten am Ort", schlecht.is_empty() and faelle > 0, "%d Fälle (lang, stur, Wolf; Flucht und Heranrücken an jedem Ort): %s" % [faelle, "alle gut" if schlecht.is_empty() else "; ".join(schlecht)])
	var e2 := Ebene.new(1)
	e2.ort_setzen("wald:lichtung")
	var eiche: Dictionary = e2.hindernisse[0]
	var mitte: Vector2 = eiche["p"]
	var s: Ebene.Figur = e2.neu("s", "FOES", "Goblin-Späher", mitte + Vector2(2.5, 0.0), PI)
	var z2: Ebene.Figur = e2.neu("h", "PARTY", "held:ROGUE:shortbow", mitte - Vector2(1.2, 0.0), 0.0)
	var an := bool(Ebene.ort_regeln().get("schuss_deckung", false))
	ok("Schuss erst Schritt 5", an or (e2.bahn(s, z2) == "" and not bool(eiche["schuss"]) and not bool(eiche["deckung"])),
		"Schalter schuss_deckung %s: Schussbahn über die Eiche „%s“ (aus: frei, Hindernisse sperren nur den Weg)" % [an, e2.bahn(s, z2)])


## in den Regeln: wer in der Sackgasse steht, ist nach der Flucht nicht fort und behält die Ansage (mars.gd _fort); mit Ausgang ist
## er fort
func _regeln() -> void:
	var tab: Dictionary = Tabellen.lade()
	var skills := {}
	for sk: Variant in tab.skills:
		skills[sk.id] = sk
	var wolf := {}
	for mo: Variant in tab.monsters:
		if String(mo.id) == "wolf":
			wolf = (mo as Dictionary).duplicate(true)
	wolf.erase("special")
	for zu: bool in [true, false]:
		Ebene.orte()["test:regeln"] = {"rand": [[-7, -5], [7, -5], [7, 5], [-7, 5]], "ausgaenge": [] if zu else [1], "hindernisse": []}
		var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
		var held := Mars.hero_fighter("held", "PARTY", Vector2i(0, 0), sheet, 500, null, skills)
		var foe := Mars.monster_fighter("g0", Vector2i(0, 0), wolf.duplicate(true), 999)
		var m := Mars.new([held], [foe], tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
		m.kampfort = "test:regeln"
		m.flucht_grund[foe.id] = "allein"
		m.intents[foe.id] = [m.I_FLEE, []]
		m._foe_turn(foe, Callable())     # sein Zug wie im Kampf (nimmt die Ansage, ruft _fort)
		var e: Ebene = m._ebene()
		ok("Regeln Sackgasse" if zu else "Regeln Ausgang", foe.fled == (not zu) and e.ort == "test:regeln" and m._flieht(foe) == zu,
			"Ort %s Ausgang: Wolf nach seinem Zug fort %s, Ansage der Flucht bleibt %s" % ["ohne" if zu else "mit", foe.fled, m._flieht(foe)])
	Ebene.orte().erase("test:regeln")
	# Aufstellen am vermessenen Ort: Überfall (hintere Gegner seitlich) an jedem Kampfort, niemand in Kulisse, Wand oder einem anderen
	var schlecht := PackedStringArray()
	var gerueckt := 0
	for kennung: String in Ebene.orte():
		var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
		var gruppe := [Mars.hero_fighter("held", "PARTY", Vector2i(0, 0), sheet, 500, null, skills),
			Mars.hero_fighter("soeldner", "PARTY", Vector2i(1, 0), sheet.duplicate(true), 500, null, skills)]
		var foes := []
		for i in 4:
			foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i / 2, i % 2), wolf.duplicate(true), 999))
		var m := Mars.new(gruppe, foes, tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "AMBUSHED")
		m.kampfort = kennung
		var e: Ebene = m._ebene()
		e._sync()
		gerueckt += m.arena_punkte.size()
		for f: Ebene.Figur in e.figuren:
			var k := Ebene.kapsel(f)
			if not e.frei_fuer(f, k) or not e.im_rand(k):
				schlecht.append("%s %s" % [kennung, f.id])
	ok("Regeln Aufstellen", schlecht.is_empty() and gerueckt > 0, "Überfall mit vier Wölfen an %d Kampforten: %d Figuren vom Startplatz gerückt, in Kulisse, Wand oder Figur: %s" % [
		Ebene.orte().size(), gerueckt, ", ".join(schlecht) if not schlecht.is_empty() else "keine"])


func _daten() -> void:
	var A := Arena.w()
	var rm: Array = A["rand_m"]
	var bx := float(rm[0]) / 2.0
	var by := float(rm[1]) / 2.0
	var Kampfort: GDScript = load("res://kampf/kampfort.gd")
	var soll := []
	for p: String in Kampfort.PLAETZE:
		soll.append("wald:" + p)
	for p: String in Kampfort.HOEHLENPLAETZE:
		soll.append("hoehle:" + p)
	var fehlt := soll.filter(func(k: String) -> bool: return not Ebene.orte().has(k))
	ok("Daten vollständig", fehlt.is_empty(), "%d Kampforte, ohne Daten: %s" % [soll.size(), ", ".join(fehlt) if not fehlt.is_empty() else "keiner"])
	var start: Dictionary = A["start_je_platz"]
	var im_feld := 0
	for kennung: String in soll:
		if not Ebene.orte().has(kennung):
			continue
		var e := Ebene.new(1)
		var hat := e.ort_setzen(kennung)
		var aussen := 0
		for q: Vector2 in e.rand:
			if absf(q.x) > bx + EPS or absf(q.y) > by + EPS:
				aussen += 1
		var mangel := PackedStringArray()
		if not hat or e.rand.size() < 3:
			mangel.append("kein Rand")
		if aussen > 0:
			mangel.append("%d Ecken außerhalb %s × %s m" % [aussen, rm[0], rm[1]])
		if e.ausgaenge.is_empty():
			mangel.append("kein Ausgang")
		for h: Dictionary in e.hindernisse:
			for feld: String in ["weg", "schuss", "deckung", "hoehe", "name"]:
				if not h.has(feld):
					mangel.append("Hindernis ohne „%s“" % feld)
			var mitte: Vector2 = h["p"] if h.has("p") else (h["vieleck"] as PackedVector2Array)[0]
			if h.has("vieleck"):
				mitte = Vector2.ZERO
				for q: Vector2 in h["vieleck"]:
					mitte += q / float((h["vieleck"] as PackedVector2Array).size())
			if Geometry2D.is_point_in_polygon(mitte, e.rand):
				im_feld += 1
			else:
				mangel.append("Hindernis „%s“ liegt nicht im Feld" % h.get("name", "?"))
		# Startplätze: frei und im Rand, sonst höchstens 1,5 m daneben ein freier Platz (ebene.gd freier_platz); Wege
		var figs := {}
		var gerueckt := PackedStringArray()
		var mitte := Vector2(float(start["PARTY:vorn:allein"][0]), float(start["PARTY:vorn:allein"][1]))
		for platz: String in start:
			if not start[platz] is Array:
				continue
			var seite := platz.split(":")[0]
			var p := Vector2(float(start[platz][0]), float(start[platz][1]))
			var einzel := Ebene.new(1)
			einzel.ort_setzen(kennung)
			var f := einzel.neu(platz, seite, HELD if seite == "PARTY" else "Wolf", p, 0.0 if seite == "PARTY" else (mitte - p).angle())
			var q := einzel.freier_platz(f, 1.5)
			if q == Vector2.INF:
				mangel.append("Startplatz %s: kein freier Platz bis 1,5 m" % platz)
				continue
			if q.distance_to(p) > EPS:
				gerueckt.append("%s %.1f m" % [platz, q.distance_to(p)])
			f.p = q
			if einzel.sackgasse(f):
				mangel.append("von %s kein Weg hinaus" % platz)
			figs[platz] = q
		for a: String in figs:
			for b: String in figs:
				if a.begins_with("FOES") and b.begins_with("PARTY"):
					var einzel := Ebene.new(1)
					einzel.ort_setzen(kennung)
					var f := einzel.neu(a, "FOES", "Wolf", figs[a])
					if einzel.weg_zum(f, figs[b]).is_empty():
						mangel.append("kein Weg %s nach %s" % [a, b])
		ok("Daten " + kennung, mangel.is_empty(), "Rand %d Ecken, %d Ausgänge, %d Hindernisse; %s" % [e.rand.size(), e.ausgaenge.size(), e.hindernisse.size(),
			("alle Startplätze mit Weg hinaus und zueinander; in der Kulisse, darum gerückt: %s" % (", ".join(gerueckt) if not gerueckt.is_empty() else "keiner")) if mangel.is_empty() else "; ".join(mangel)])
	ok("Daten Hindernisse im Feld", im_feld >= 3, "%d Hindernisse stehen im Feld (Chef 13.12., 11:51: „Hindernisse oder Objekte sich in der Arena befinden“)" % im_feld)


# ---------------------------------------------------------------- 5. Requisiten des Höhlenlichts
const FREI_ART := ["pilz", "wandfackel"]     # sperrt nicht (Bodenlicht) oder hängt an der Wand
const DAVOR_M := 2.2     # so weit vor und hinter der Requisite beginnt und endet der Probeweg

func _requisiten() -> void:
	var start: Dictionary = Arena.w()["start_je_platz"]
	var orte: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/hoehlenlicht.json"))["orte"]
	for platz: String in orte:
		var kennung := "hoehle:" + platz
		var mangel := PackedStringArray()
		var dinge := 0
		var wege := 0
		for s: Dictionary in orte[platz]["stuecke"]:
			if s["art"] in FREI_ART:
				continue
			dinge += 1
			var p := Vector2(float(s["pos"][0]), float(s["pos"][2]))
			for modell: String in [HELD, "Wolf"]:
				for i in 8:
					var e := Ebene.new(1)
					e.ort_setzen(kennung)
					var weit := Vector2.from_angle(TAU * i / 8.0) * DAVOR_M
					var f := e.neu("probe", "PARTY", modell, p + weit)
					var ziel := p - weit
					if not (_steht_frei(e, f, f.p) and _steht_frei(e, f, ziel)):
						continue     # Wand oder anderes Hindernis: von hier geht niemand los
					wege += 1
					var weg := e.weg_zum(f, ziel)
					if weg.is_empty():
						mangel.append("%s: %s kommt aus Richtung %d nicht herum" % [s["art"], modell, i * 45])
					var a := f.p
					for q: Vector2 in weg:
						if Geometry2D.get_closest_point_to_segment(p, a, q).distance_to(p) < e.breite(f) - EPS:
							mangel.append("%s: Weg von %s aus Richtung %d führt hindurch" % [s["art"], modell, i * 45])
						a = q
		# jeder Startplatz liegt mit den Requisiten genau dort, wo er ohne sie läge
		var mitte := Vector2(float(start["PARTY:vorn:allein"][0]), float(start["PARTY:vorn:allein"][1]))
		for stelle: String in start:
			if not start[stelle] is Array:
				continue
			var q := Vector2(float(start[stelle][0]), float(start[stelle][1]))
			var plaetze := []
			for mit: bool in [true, false]:
				var e := Ebene.new(1)
				e.ort_setzen(kennung)
				if not mit:
					e.hindernisse = e.hindernisse.filter(func(h: Dictionary) -> bool: return not _ist_requisite(e, h, orte[platz]["stuecke"]))
				var gruppe := stelle.begins_with("PARTY")
				plaetze.append(e.freier_platz(e.neu(stelle, stelle.get_slice(":", 0), HELD if gruppe else "Wolf", q, 0.0 if gruppe else (mitte - q).angle())))
			if (plaetze[0] as Vector2).distance_to(plaetze[1]) > EPS:
				mangel.append("Startplatz %s rückt um %.1f m" % [stelle, (plaetze[0] as Vector2).distance_to(plaetze[1])])
		ok("Requisiten " + kennung, mangel.is_empty() and (dinge == 0 or wege > 0), "%d im Feld, %d Probewege, keiner hindurch" % [dinge, wege] if mangel.is_empty() else "; ".join(mangel))


func _steht_frei(e: Ebene, f: Ebene.Figur, q: Vector2) -> bool:
	var k := e.kapsel_bei(f, q, 0.0)
	return e.im_rand(k) and e.frei_fuer(f, k)


func _ist_requisite(e: Ebene, h: Dictionary, stuecke: Array) -> bool:
	for s: Dictionary in stuecke:
		var p := Vector2(float(s["pos"][0]), float(s["pos"][2]))
		if not s["art"] in FREI_ART and e._hindernis_abstand([p, p, EPS], h) < 0.0:
			return true
	return false
