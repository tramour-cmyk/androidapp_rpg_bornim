extends SceneTree
# (6) Raum und Flucht Schritt 4 (PROJEKTPLAN 2.3 (6); Chef 09.12., 14:15 „Ja zu 1“; 13.12., 22:06, 22:09): Vorschau bei jedem Tipp,
# Bestätigen, freies Gehen zum Geisterplatz. Prüft:
#  1. Gleichheit: die Vorschau (kerbe.gd rechnung) = die Ausführung (held_zug): Gehen (Felder, freie Felder, Kerben, Punkt), Rest und
#     Haltungsvorschlag, Lösen aus der Nähe, Ziele vom Geisterplatz (hingehen und zuschlagen), Heranrücken ohne Geisterplatz, Flucht
#     (Chance, wer nachsetzt).
#  2. Ohne Bestätigen geschieht nichts: der erste Tipp stellt nur die Vorschau, erst ein zweiter Tipp aufs selbe Ziel oder der Knopf
#     löst aus; reichen die Kerben nicht, sind beide gesperrt; ✗ nimmt die Vorschau, nichts bezahlt; der Knopf ohne Vorschau stellt
#     nur die Vorschau.
#  3. Sackgasse: die Warnung „nur per Durchbruch“ steht, wo die Prüfung vom Geisterplatz aus wahr ist (ebene.gd sackgasse_bei).
#  4. Ein Gefährte (Söldner „merc“) wird geplant und geht den geplanten Weg.
# Gegenprobe: VORSCHAU_GEGENPROBE=1 bricht je Fall die Regel (anderer Platz als vorgeschaut, Auslösen schon beim ersten Tipp, Sperre
# aus, ✗ wirkt nicht, Warnung ohne Sackgasse, Gefährte geht woandershin, Haltung neu am Ziel); jede Prüfung muss für sich rot sein.
#  5. Haltungsvorschlag beim Bestätigen; Handlungen der Knopfzeile (Decken, Trank) erst als Vorschau, gesperrt, wenn es nicht reicht.
# Run: godot --headless --path godot -s res://tests/vorschau_6.gd   (Exit 0 = alle gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
const Brs = preload("res://regeln/brs.gd")
const Kerbbild = preload("res://kampf/kerbbild.gd")
const EPS := 0.01     # Rechengenauigkeit in Metern, keine Spielzahl

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0
var gegenprobe := OS.get_environment("VORSCHAU_GEGENPROBE") == "1"


## Bedienfeld zum Prüfen: zählt, was ausgelöst wird (kampfort.order), sonst nichts
class Ort:
	extends RefCounted
	var mars
	var befehle: Array = []
	func order(o: Array) -> void:
		befehle.append(o)


class Feld:
	extends RefCounted
	var kampfort := Ort.new()
	var dp := 1.0
	var lang := 0
	func refresh() -> void:
		pass


func _initialize() -> void:
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	_gehen()
	_loesen()
	_ziel_vom_geist()
	_heran()
	_flucht()
	_bestaetigen()
	_sackgasse()
	_gefaehrte()
	_haltung_weg()
	_handlung()
	print("VORSCHAU %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
		print("gut %s: %s" % [was, wie])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [was, wie])


func _figur(id: String, platz: Vector2i, o := {}) -> Mars.Fighter:
	var waffe: String = o.get("waffe", "Einhänder")
	var W := Brs.lade()
	var k := {"stufe": 2, "werte": {"kraft": 5, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4},
		"fert": {waffe: 10, "Ausweichen": 10}, "herkunft": "Wachsoldat", "ruestung": {"art": o.get("ruestung", "keine")},
		"schild": {}, "faehigkeiten": [], "waffe": {"gruppe": waffe, "art": W.waffen[waffe].art}, "leben": 500, "mana": 40, "volk": "Mensch"}
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": String(o.get("id", "longsword")), "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": W.waffen[waffe].art == "fern",
		"reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.level = 2
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = k
	return Mars.hero_fighter(id, "PARTY", platz, sheet, 500, null, skills)


func _kampf(gruppe: Array, ids: Array) -> Mars:
	var foes := []
	for i in ids.size():
		var mo: Dictionary = (monsters[ids[i]] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), mo, 999))
	var m := Mars.new(gruppe, foes, tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
	m.kerbe = true
	m.gk = Kerbe.new(m)
	m.gk.react = func(_t, _i) -> String: return Mars.NONE
	m.gk._einrichten()
	m.gk.runde = 1
	return m


func _p(m: Mars, f) -> Vector2:
	return Arena.punkt(m, f)


func _bild(m: Mars) -> Kerbbild:
	var ui := Feld.new()
	ui.kampfort.mars = m
	return Kerbbild.new(ui)


## führt [p] aus und vergleicht mit der Rechnung [r] von vorher: Kerben weg, Rest in der Haltung, Haltung, Punkt am Ende des Wegs
func _gleich(m: Mars, f, p: Dictionary, r: Dictionary) -> String:
	var k0 := int(f.gl.kerben)
	var frei0 := int(f.gl.frei)
	var q := p.duplicate()
	if gegenprobe and q.get("hin") is Vector2:
		q["hin"] = q["hin"] + Vector2(-1.5, 0.0)     # Gegenprobe: ein anderer Platz als vorgeschaut
	m.gk.held_zug(f, q)
	var aus := []
	var weg := int(r["loesen"]) + int(r["weg_kerben"])
	var bezahlt := k0 - int(f.gl.bereit) - int(r["tun"]) - int(r["vertiefen"])
	if bezahlt != weg:
		aus.append("Weg und Lösen %d, Vorschau %d" % [bezahlt, weg])
	if int(f.gl.bereit) != int(r["halt"]):
		aus.append("Rest in der Haltung %d, Vorschau %d" % [int(f.gl.bereit), int(r["halt"])])
	if int(r["halt"]) > 0 and String(f.gl.haltung) != String(r["haltung"]):
		aus.append("Haltung %s, Vorschau %s" % [f.gl.haltung, r["haltung"]])
	if frei0 - int(f.gl.frei) != int(r["frei"]):
		aus.append("freie Felder %d, Vorschau %d" % [frei0 - int(f.gl.frei), int(r["frei"])])
	var pfad: PackedVector2Array = r["pfad"]
	if pfad.size() > 0 and _p(m, f).distance_to(pfad[pfad.size() - 1]) > EPS:
		aus.append("steht bei %s, Vorschau %s" % [_p(m, f), pfad[pfad.size() - 1]])
	return ", ".join(aus)


## 1a: Gehen zum Platz: zwei Felder (das erste frei, das zweite eine Kerbe), Rest in den Haltungsvorschlag
func _gehen() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["goblin"])
	m.arena_punkte["hero"] = Vector2(-3.0, 0.0)
	m.arena_punkte["g0"] = Vector2(4.5, 0.0)
	m.gk.zug_beginnen(h)
	var feld_m := float(Arena.w()["kerbe_weg_schritte"]) * float(Arena.w()["schritt_m"])
	var p := {"tun": Kerbe.WARTEN, "hin": Vector2(-3.0 + feld_m * 1.5, 1.0), "haltung": Kerbe.AUTO}
	var r: Dictionary = m.gk.rechnung(h, p)
	var d := _gleich(m, h, p, r)
	ok("Gleich Gehen", d == "" and int(r["felder"]) == 2 and int(r["weg_kerben"]) == 1 and bool(r["reicht"]),
		"%d Felder (Soll 2), Kerben für den Weg %d (Soll 1), Rest %d in %s; %s" % [int(r["felder"]), int(r["weg_kerben"]), int(r["halt"]), r["haltung"], d if d != "" else "Ausführung wie Vorschau"])


## 1b: aus nah zuerst Lösen (Regel 3), dann der Weg nach hinten; die Vorschau nennt den schnellen Nahen, der nachsetzt
func _loesen() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["wolf"])
	var g = m.all[1]
	m.arena_punkte[g.id] = _p(m, h) + Vector2(float(Arena.kapsel_figur(h)["vorn"]) + float(Arena.kapsel_figur(g)["vorn"]) + 0.1, 0.0)
	m.gk.zug_beginnen(h)
	var p := {"tun": Kerbe.WARTEN, "hin": _p(m, h) + Vector2(-1.4, 0.0), "haltung": Kerbe.WEHR}
	var r: Dictionary = m.gk.rechnung(h, p)
	var nah: bool = m.gk.ab(g, h) == Kerbe.NAH
	var d := _gleich(m, h, p, r)
	ok("Gleich Lösen", nah and int(r["loesen"]) == 1 and d == "",
		"nah %s, Lösen %d (Soll 1), Weg %d Kerben; %s" % [nah, int(r["loesen"]), int(r["weg_kerben"]), d if d != "" else "Ausführung wie Vorschau"])


## 1c: vom Geisterplatz neben dem Gegner: er steht in den Zielen, hingehen und zuschlagen kostet wie vorgeschaut
func _ziel_vom_geist() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["goblin"])
	m.arena_punkte["hero"] = Vector2(-2.0, 0.0)
	m.arena_punkte["g0"] = Vector2(1.5, 1.0)
	m.gk.zug_beginnen(h)
	var hin := Vector2(1.5, 1.0) - Vector2(float(Arena.kapsel_figur(h)["vorn"]) + float(Arena.kapsel_figur(m.all[1])["vorn"]) + 0.05, 0.0)
	var p := {"tun": Kerbe.WAFFE, "ziel": "g0", "hin": hin, "vertiefen": 0, "haltung": Kerbe.AUTO}
	var r: Dictionary = m.gk.rechnung(h, p)
	var leer: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.WARTEN, "hin": Vector2(-2.0, -3.0)})
	m._take_log()
	var d := _gleich(m, h, p, r)
	var schlug := false
	for e in m._take_log():
		if e.get("actor") == "hero" and e.get("target") == "g0":
			schlug = true
	ok("Gleich Ziel vom Geisterplatz", "g0" in r["ziele"] and not "g0" in leer["ziele"] and int(r["tun"]) == 1 and schlug and d == "",
		"Ziele vom Platz %s (Soll g0), vom fernen Platz %s (Soll leer), Tun %d, geschlagen %s; %s" % [r["ziele"], leer["ziele"], int(r["tun"]), schlug, d if d != "" else "Ausführung wie Vorschau"])


## 1d: ein Tipp auf den Gegner ohne Geisterplatz: Heranrücken wie held_zug (freie Felder, dann Kerben), vorher gerechnet
func _heran() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["goblin"])
	m.gk.zug_beginnen(h)
	var p := {"tun": Kerbe.WAFFE, "ziel": "g0", "vertiefen": 0, "haltung": Kerbe.AUTO}
	var r: Dictionary = m.gk.rechnung(h, p)
	var k0 := int(h.gl.kerben)
	var frei0 := int(h.gl.frei)
	if gegenprobe:
		m.arena_punkte["hero"] = _p(m, h) + Vector2(-2.0, 0.0)     # Gegenprobe: er steht nicht mehr, wo vorgeschaut
	m.gk.held_zug(h, p)
	var weg := k0 - int(h.gl.bereit) - int(r["tun"]) - int(r["vertiefen"])
	ok("Gleich Heranrücken", int(r["felder"]) > 0 and weg == int(r["weg_kerben"]) and frei0 - int(h.gl.frei) == int(r["frei"]) and int(h.gl.bereit) == int(r["halt"]),
		"%d Felder, Kerben für den Weg %d (Vorschau %d), frei %d (Vorschau %d), Rest %d (Vorschau %d)" % [int(r["felder"]), weg, int(r["weg_kerben"]),
		frei0 - int(h.gl.frei), int(r["frei"]), int(h.gl.bereit), int(r["halt"])])


## 1e: Flucht-Vorschau: Chance wie die Probe von _flee, der schnelle Nahe setzt nach (Regel 13)
func _flucht() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["wolf"])
	var g = m.all[1]
	m.arena_punkte[g.id] = _p(m, h) + Vector2(float(Arena.kapsel_figur(h)["vorn"]) + float(Arena.kapsel_figur(g)["vorn"]) + 0.1, 0.0)
	m.gk.zug_beginnen(h)
	var r: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.FLIEHEN})
	# die Probe nachrechnen: so viele Würfe unter der Chance gelingen
	var gelingt := 0
	for i in 200:
		var m2 := _kampf([_figur("hero", Vector2i(Mars.FRONT, 0))], ["wolf"])
		m2.dice = Wuerfel.new(100 + i)
		var w := Wuerfel.new(100 + i)
		var soll: bool = w.next_int(0, 100) < int(r["chance"]) + (50 if gegenprobe else 0)
		m2._flee(m2.all[0])
		if (m2.outcome == "FLED") == soll:
			gelingt += 1
	var schnell: bool = String(g.gl.get("tempo", "")) == "schnell"
	ok("Gleich Flucht", gelingt == 200 and ((g.id in r["nachsetzen"]) == schnell),
		"Chance %d %%: %d von 200 Proben wie vorgeschaut; nachsetzen %s (Wolf schnell %s)" % [int(r["chance"]), gelingt, r["nachsetzen"], schnell])


## 2: erster Tipp nur Vorschau, zweiter löst aus; Knopf; Sperre wenn die Kerben nicht reichen; ✗ ohne Kosten; Knopf ohne Vorschau
func _bestaetigen() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["goblin"])
	m.arena_punkte["hero"] = Vector2(-3.0, 0.0)
	m.arena_punkte["g0"] = Vector2(4.5, 0.0)
	m.gk.zug_beginnen(h)
	var kb := _bild(m)
	var ort: Ort = kb.ui.kampfort
	var k0 := int(h.gl.kerben)
	var p := {"tun": Kerbe.WARTEN, "hin": Vector2(-2.0, 0.5), "haltung": Kerbe.AUTO}
	kb.vs.tipp(h, p, "platz")
	if gegenprobe:
		kb.vs.bestaetigen(h)     # Gegenprobe: schon der erste Tipp löst aus
	var erst := ort.befehle.size()
	kb.vs.tipp(h, p, "platz")
	var zweit := ort.befehle.size()
	ok("Erster Tipp nur Vorschau", erst == 0 and zweit == 1 and int(h.gl.kerben) == k0,
		"nach dem ersten Tipp %d Befehle (Soll 0), nach dem zweiten aufs selbe Ziel %d (Soll 1), Kerben unberührt %s" % [erst, zweit, int(h.gl.kerben) == k0])
	# ein anderer Platz ist ein neues Ziel: wieder nur Vorschau
	kb.vs.leeren()
	var n0 := ort.befehle.size()
	kb.vs.tipp(h, p, "platz")
	kb.vs.tipp(h, p if gegenprobe else {"tun": Kerbe.WARTEN, "hin": Vector2(-3.0, 2.5)}, "platz")     # Gegenprobe: dasselbe Ziel
	ok("Anderes Ziel nur Vorschau", ort.befehle.size() - n0 == 0 and kb.vs.steht(), "neue Befehle %d (Soll 0), Vorschau steht %s" % [ort.befehle.size() - n0, kb.vs.steht()])
	# Knopf löst die stehende Vorschau aus
	n0 = ort.befehle.size()
	if gegenprobe:
		kb.vs.leeren()     # Gegenprobe: der Knopf findet keine Vorschau
	kb.vs.knopf(h, [])
	ok("Knopf löst aus", ort.befehle.size() - n0 == 1 and not kb.vs.steht(), "neue Befehle %d (Soll 1)" % (ort.befehle.size() - n0))
	# ✗: Vorschau weg, nichts bezahlt
	n0 = ort.befehle.size()
	kb.vs.tipp(h, p, "platz")
	if not gegenprobe:     # Gegenprobe: ✗ wirkt nicht
		kb.vs.leeren()
	kb.vs.knopf(h, [])
	ok("Vorschau weg", ort.befehle.size() - n0 == 0 and int(h.gl.kerben) == k0, "neue Befehle %d (Soll 0), Kerben %d (Soll %d)" % [ort.befehle.size() - n0, int(h.gl.kerben), k0])
	# Knopf ohne Vorschau mit einem Ziel: setzt nur die Vorschau
	n0 = ort.befehle.size()
	kb.vs.knopf(h, [m.all[1]])
	if gegenprobe:
		kb.vs.bestaetigen(h)     # Gegenprobe: der Knopf löst gleich aus
	ok("Knopf ohne Vorschau", ort.befehle.size() - n0 == 0 and kb.vs.steht() and kb.vs.marke == "g0", "neue Befehle %d (Soll 0), Vorschau auf %s" % [ort.befehle.size() - n0, kb.vs.marke])
	kb.vs.leeren()
	# 322.6 (Chef 14.12., 15:44 „laufen, soweit ich kann“; 15:49 „ich klicke dahin, dass dann meine Figur auch dahin läuft“; vorher
	# Auftrag (6) Fassung 10: zu weit = gesperrt): zu weit geht er so weit er kann, die Vorschau kürzt den Weg und lässt bestätigen
	var weit := {"tun": Kerbe.WARTEN, "hin": Vector2(6.0, 4.0)}
	kb.vs.tipp(h, weit, "platz")
	var gekuerzt: bool = kb.vs.reicht() and bool(kb.vs.r.get("gekuerzt", false))
	kb.vs.leeren()
	# reicht nicht: kein Weg (außerhalb des Rands); weder zweiter Tipp noch Knopf lösen aus
	var aussen := {"tun": Kerbe.WARTEN, "hin": Vector2(30.0, 0.0)}
	n0 = ort.befehle.size()
	kb.vs.tipp(h, aussen, "platz")
	var reicht: bool = kb.vs.reicht()
	if gegenprobe:
		kb.vs.r["reicht"] = true     # Gegenprobe: ohne Sperre
	kb.vs.tipp(h, aussen, "platz")
	kb.vs.tipp(h, aussen, "platz")
	kb.vs.knopf(h, [])
	ok("Reicht nicht gesperrt", gekuerzt != gegenprobe and not reicht and ort.befehle.size() - n0 == 0, "zu weit: gekürzt und bestätigbar %s (Soll ja); ohne Weg: reicht %s (Soll nein), neue Befehle %d (Soll 0)" % [gekuerzt, reicht, ort.befehle.size() - n0])


## 3: Warnung „nur per Durchbruch“ genau dort, wo vom Geisterplatz kein Weg hinaus führt
func _sackgasse() -> void:
	var drin := _ring(true)
	var frei := _ring(false)
	ok("Sackgasse vom Geisterplatz", drin[0] and not frei[0] and drin[1] == drin[0] and frei[1] == frei[0],
		"im Kreis der Gegner: Prüfung %s, Warnung %s; außerhalb: Prüfung %s, Warnung %s" % [drin[0], drin[1], frei[0], frei[1]])


## vier Goblins im Kreis um (0, 0); der Held steht darin ([innen]) oder weit draußen und plant einen Platz neben sich.
## Gibt [Prüfung der Ebene vom Platz, Warnung der Vorschau]
func _ring(innen: bool) -> Array:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["goblin", "goblin", "goblin", "goblin"])
	var start := Vector2.ZERO if innen else Vector2(-4.5, 3.0)
	m.arena_punkte["hero"] = start
	for i in 4:     # durch Feinde kein Weg (Regelseite 2188 Abschnitt 5)
		m.arena_punkte["g%d" % i] = Vector2.from_angle(TAU * (i + 0.5) / 4.0) * 0.8
	m.gk.zug_beginnen(h)
	var hin := start + Vector2(0.1, 0.0)
	var r: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.WARTEN, "hin": hin})
	var E = m._ebene()
	E._sync()
	var soll: bool = E.sackgasse_bei(E.finde("hero"), hin)
	return [soll, bool(r["sackgasse"]) != (gegenprobe and not innen)]


## 4: ein Gefährte wird geplant und geht den geplanten Weg (figurunabhängig, Söldner „merc“)
func _gefaehrte() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var s := _figur("merc", Vector2i(Mars.BACK, 0))
	var m := _kampf([h, s], ["goblin"])
	m.gk.zug_beginnen(s)
	var hin := _p(m, s) + Vector2(0.5, 2.0)
	var p := {"tun": Kerbe.WARTEN, "hin": hin, "haltung": Kerbe.AUTO}
	var r: Dictionary = m.gk.rechnung(s, p)
	var d := _gleich(m, s, p, r)
	ok("Gefährte geplant", (r["pfad"] as PackedVector2Array).size() >= 2 and d == "" and _p(m, s).distance_to(hin) < EPS,
		"Söldner nach %s: steht bei %s; %s" % [hin, _p(m, s), d if d != "" else "Ausführung wie Vorschau"])


## 1f: Haltungsvorschlag beim Bestätigen (Prüfer 13.12.): ein Bogenschütze geht aus der Nähe weg. Die Vorschau rechnet am alten Platz
## (nah: Wehr); ausgeführt wird, was das Bestätigen schickt, und das ist dieselbe Haltung (nicht neu am Ziel gewählt: Wachschuss)
func _haltung_weg() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0), {"waffe": "Bogen", "id": "shortbow"})
	var m := _kampf([h], ["goblin"])
	var g = m.all[1]
	m.arena_punkte[g.id] = _p(m, h) + Vector2(float(Arena.kapsel_figur(h)["vorn"]) + float(Arena.kapsel_figur(g)["vorn"]) + 0.1, 0.0)
	m.gk.zug_beginnen(h)
	var kb := _bild(m)
	var ort: Ort = kb.ui.kampfort
	var feld_m := float(Arena.w()["kerbe_weg_schritte"]) * float(Arena.w()["schritt_m"])
	var p := {"tun": Kerbe.WARTEN, "hin": _p(m, h) + Vector2(-feld_m * 1.5, 0.0), "haltung": Kerbe.AUTO}
	kb.vs.tipp(h, p, "platz")
	var r: Dictionary = kb.vs.r.duplicate()
	kb.vs.tipp(h, p, "platz")
	var q: Dictionary = ort.befehle[0][1] if ort.befehle.size() == 1 and ort.befehle[0][0] == "KERBE" else {}
	if gegenprobe:
		q = p     # Gegenprobe: der Plan ohne den gezeigten Vorschlag
	m.gk.held_zug(h, q)
	ok("Gleich Haltung nach dem Weg", int(r["halt"]) > 0 and String(h.gl.haltung) == String(r["haltung"]) and m.gk.ab(g, h) != Kerbe.NAH,
		"Vorschau %s mit %d Kerben, ausgeführt %s mit %d; danach fern %s" % [r["haltung"], int(r["halt"]), h.gl.haltung, int(h.gl.bereit), m.gk.ab(g, h) != Kerbe.NAH])


## 2b: eine Handlung der Knopfzeile (Decken, Trank) zeigt erst die Vorschau; ein zweiter Tipp darauf löst den Befehl wie bisher aus;
## reicht es nicht (der Trank schon getrunken), ist sie gesperrt
func _handlung() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["goblin"])
	m.gk.zug_beginnen(h)
	var kb := _bild(m)
	var ort: Ort = kb.ui.kampfort
	kb.vs.handlung(h, ["guard"], "Decken")
	if gegenprobe:
		kb.vs.bestaetigen(h)     # Gegenprobe: schon der erste Tipp löst aus
	var steht: bool = kb.vs.steht()
	kb.vs.handlung(h, ["guard"], "Decken")     # der zweite Tipp auf eine Handlung löst nicht aus (Auftrag: nur Gegner oder Platz)
	var erst := ort.befehle.size()
	kb.vs.knopf(h, [])
	ok("Handlung erst Vorschau", erst == 0 and steht and ort.befehle.size() == 1 and ort.befehle[0] == ["guard"],
		"nach zwei Tipps %d Befehle (Soll 0, Vorschau %s), nach Bestätigen %s (Soll [guard])" % [erst, steht, ort.befehle])
	kb.vs.leeren()
	var n1 := ort.befehle.size()
	kb.vs.tipp(h, {"tun": Kerbe.FLIEHEN}, "flucht")
	if gegenprobe:
		kb.vs.bestaetigen(h)     # Gegenprobe: Flucht ohne Bestätigen-Knopf
	kb.vs.tipp(h, {"tun": Kerbe.FLIEHEN}, "flucht")
	ok("Flucht nur mit Bestätigen", ort.befehle.size() - n1 == 0 and kb.vs.marke == "flucht",
		"nach zwei Tipps auf Flucht %d neue Befehle (Soll 0), Vorschau %s" % [ort.befehle.size() - n1, kb.vs.marke])
	kb.vs.leeren()
	h.gl.trank_genommen = true
	var n0 := ort.befehle.size()
	kb.vs.handlung(h, ["drink", "potion", "hero"], "Trank")
	var reicht: bool = kb.vs.reicht()
	kb.vs.handlung(h, ["drink", "potion", "hero"], "Trank")
	if gegenprobe:
		kb.vs.r["reicht"] = true     # Gegenprobe: ohne Sperre
	kb.vs.knopf(h, [])
	ok("Handlung reicht nicht gesperrt", not reicht and ort.befehle.size() - n0 == 0, "reicht %s (Soll nein), neue Befehle %d (Soll 0)" % [reicht, ort.befehle.size() - n0])
