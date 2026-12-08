extends SceneTree
# Raum und Flucht, Schritt 2 (docs/entwurf/raum-flucht.md R1, R2; Chef 08.12., 10:20: Frage 1 A mit Kerben, Frage 2 A): Zurückweichen ist
# freies Gehen nach hinten, in der Ebene gerechnet. Im Kerbensystem (kerbe.gd held_zug, Plan „zurueck“ = Felder): erst die freien
# Felder, dann je Feld eine Kerbe, je Feld kerbe_weg_schritte Schritte; Blick zum nächsten Feind, nie den Rücken; der Rand ist eine
# Wand; um den Söldner herum; aus nah zuerst Lösen (1 Kerbe, der schnelle Nahe setzt nach, außer in Wehr); danach das Tun im selben Zug.
# Prüft je Fall den ganzen Ablauf (Punkte, Kerben, Schritte der Ebene, die ans Bild gehen).
# Run: godot --headless --path godot -s res://tests/zurueck_raum.gd   (Exit 0 = alle gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
const Brs = preload("res://regeln/brs.gd")
const Kerbbild = preload("res://kampf/kerbbild.gd")
const EPS := 0.01     # Rechengenauigkeit in Metern, keine Spielzahl
const GRAD := 1.0     # Rechengenauigkeit des Blicks in Grad, keine Spielzahl

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0
var K0 := {}


func _initialize() -> void:
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	K0 = (Brs.lade()["kampf"] as Dictionary).duplicate()
	_treffer(0)
	_frei()
	_kerben()
	_langsam()
	_rand()
	_soeldner()
	_loesen()
	_dann_schuss()
	_daumen()
	_vorschau_loesen()
	_treffer(-1)
	print("ZURUECK %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
		print("gut %s: %s" % [was, wie])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [was, wie])


func _treffer(a: int) -> void:
	var k: Dictionary = Brs.lade()["kampf"]
	k.trefferchance_min = K0.trefferchance_min if a < 0 else (100 if a == 1 else 0)
	k.trefferchance_max = K0.trefferchance_max if a < 0 else (100 if a == 1 else 0)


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


## Kampf im Kerbensystem mit der Ebene: [gruppe] gegen [ids], alle auf den Startpunkten (start_je_platz)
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


## die Schritte „zurueck“ der Ebene, die [f] seit dem Planen ging (gehen ans Bild mit der Meldung KERBE_ZURUECK)
func _schritte(m: Mars, f) -> Array:
	var out := []
	for e in m._take_log():
		for s in (e.get("wege", {}) as Dictionary).get(f.id, []):
			if String(s.h) == "zurueck":
				out.append(s)
	return out


## je Schritt: Blick zum nächsten Feind (nie den Rücken), Abstand zu ihm wächst, Kapsel im Rand, frei von allen anderen
func _sauber(m: Mars, f, schritte: Array) -> String:
	var E = m._ebene()
	var ef = E.finde(f.id)
	for s in schritte:
		var feind = null
		for x in E.figuren:
			if x.seite != ef.seite and (feind == null or x.p.distance_to(s.p) < feind.p.distance_to(s.p)):
				feind = x
		if absf(rad_to_deg(angle_difference(float(s.b), (feind.p - s.p).angle()))) > GRAD:
			return "Blick %.0f° neben dem Feind" % rad_to_deg(angle_difference(float(s.b), (feind.p - s.p).angle()))
		var k: Array = E.kapsel_bei(ef, s.p, float(s.b))
		if not E.im_rand(k):
			return "über den Rand bei %s" % s.p
		for x in E.figuren:
			if x != ef and Arena.kapsel_abstand(k, E.kapsel(x)) < -EPS:
				return "in %s bei %s" % [x.id, s.p]
	return ""


## Frage 1 A: ein Feld aus dem freien Weg (normal 1 Feld = 3 Schritte), keine Kerbe; Rest geht in die Haltung
func _frei() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["goblin"])
	var a := _p(m, h)
	m.gk.zug_beginnen(h)
	m._take_log()
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "zurueck": 1, "haltung": Kerbe.WEHR})
	var s := _schritte(m, h)
	var je := int(Arena.w()["kerbe_weg_schritte"])
	var weg := a.distance_to(_p(m, h))
	ok("R1 frei", s.size() == je and absf(weg - je * float(Arena.w()["schritt_m"])) < EPS and _p(m, h).x < a.x and int(h.gl.bereit) == 3
		and int(h.gl.frei) == 0 and _sauber(m, h, s) == "",
		"ein Feld frei: %d Schritte (Soll %d), %.2f m nach hinten, Kerben in Wehr %d (Soll 3), %s" % [s.size(), je, weg, int(h.gl.bereit), _sauber(m, h, s)])


## Chef 10:20: mehr Weg zurück gegen Kerben, je Kerbe 3 Schritte
func _kerben() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0), {"id": "shortbow", "waffe": "Bogen"})
	var m := _kampf([h], ["goblin"])
	m.arena_punkte["hero"] = Vector2(0.0, 0.0)
	m.arena_punkte["g0"] = Vector2(4.5, 0.0)
	m.gk.zug_beginnen(h)
	m._take_log()
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "zurueck": 2, "haltung": Kerbe.WEHR})
	var s := _schritte(m, h)
	var je := int(Arena.w()["kerbe_weg_schritte"])
	ok("R1 Kerbe", s.size() == 2 * je and int(h.gl.bereit) == 2 and _sauber(m, h, s) == "",
		"frei und eine Kerbe: %d Schritte (Soll %d), Kerben in Wehr %d (Soll 2), %s" % [s.size(), 2 * je, int(h.gl.bereit), _sauber(m, h, s)])


## Chef 10:20: der schwer Gerüstete (langsam, frei 0) weicht gegen eine Kerbe zurück
func _langsam() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0), {"ruestung": "Schwere Rüstung"})
	var m := _kampf([h], ["goblin"])
	m.gk.zug_beginnen(h)
	m._take_log()
	var frei0 := int(h.gl.frei)
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "zurueck": 1, "haltung": Kerbe.WEHR})
	var s := _schritte(m, h)
	var je := int(Arena.w()["kerbe_weg_schritte"])
	ok("R1 langsam", frei0 == 0 and s.size() == je and int(h.gl.bereit) == 2 and _sauber(m, h, s) == "",
		"schwere Rüstung (frei %d): %d Schritte für eine Kerbe (Soll %d), Kerben in Wehr %d (Soll 2), %s" % [frei0, s.size(), je, int(h.gl.bereit), _sauber(m, h, s)])


## R2: der Rand ist eine Wand; vom Startpunkt (3,8 m bis zum Rand) endet das Zurückweichen davor, Kerben nur für gegangene Felder
func _rand() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0), {"id": "shortbow", "waffe": "Bogen"})
	var m := _kampf([h], ["goblin"])
	m.gk.zug_beginnen(h)
	m._take_log()
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "zurueck": 3, "haltung": Kerbe.WEHR})
	var s := _schritte(m, h)
	var E = m._ebene()
	var ef = E.finde("hero")
	var je := int(Arena.w()["kerbe_weg_schritte"])
	var felder: int = ceili(float(s.size()) / je)
	var s_m := float(Arena.w()["schritt_m"])
	var weiter: Vector2 = ef.p + (ef.p - E.finde("g0").p).normalized() * s_m
	ok("R2 Rand", s.size() > 0 and s.size() < 3 * je and E.im_rand(E.kapsel(ef)) and not E.im_rand(E.kapsel_bei(ef, weiter, ef.blick))
		and int(h.gl.bereit) == 3 - (felder - 1) and _sauber(m, h, s) == "",
		"bis an den Rand: %d Schritte, x %.2f, ein Schritt weiter wäre draußen; %d Felder, Kerben in Wehr %d (Soll %d), %s"
		% [s.size(), ef.p.x, felder, int(h.gl.bereit), 3 - (felder - 1), _sauber(m, h, s)])
	# am Rand: kein Gleiten an ihm entlang (weiter als schräg nur um eine Figur herum); der Gegner steht schräg vorn
	m.arena_punkte["g0"] = Vector2(-1.0, 3.5)
	var p0 := _p(m, h)
	m.gk.zug_beginnen(h)
	m._take_log()
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "zurueck": 1, "haltung": Kerbe.WEHR})
	s = _schritte(m, h)
	ok("R2 Rand", s.size() <= 1 and absf(_p(m, h).y - p0.y) < 0.5 and int(h.gl.frei) == (1 if s.is_empty() else 0),
		"am Rand noch einmal zurück: %d Schritte (Soll höchstens 1), seitlich %.2f m (Soll unter 0,5)" % [s.size(), absf(_p(m, h).y - p0.y)])


## Frage 2 A: der Söldner steht hinter dem Held (start_je_platz hinten allein); der Held geht um ihn herum, nie in ihn
func _soeldner() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var s0 := _figur("merc", Vector2i(Mars.BACK, 0), {"id": "quarterstaff", "waffe": "Stumpfe Waffen"})
	var m := _kampf([h, s0], ["goblin"])
	var a := _p(m, h)
	var pm := _p(m, s0)
	m.gk.zug_beginnen(h)
	m._take_log()
	m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "zurueck": 2, "haltung": Kerbe.WEHR})
	var s := _schritte(m, h)
	var je := int(Arena.w()["kerbe_weg_schritte"])
	ok("Frage 2 A", s.size() > je and _p(m, h).x < pm.x + EPS and _p(m, s0) == pm and _sauber(m, h, s) == "",
		"Söldner hinten: %d Schritte (Soll über %d), Held von x %.2f bis %.2f, Söldner bleibt bei x %.2f, %s" % [s.size(), je, a.x, _p(m, h).x, pm.x, _sauber(m, h, s)])


## R1 mit Regel 3: aus nah zuerst Lösen (1 Kerbe), der schnelle Wolf setzt nach, außer in Wehr; dann der Weg
func _loesen() -> void:
	_treffer(1)
	for wehr in [false, true]:
		var h := _figur("hero", Vector2i(Mars.FRONT, 0))
		var m := _kampf([h], ["wolf"])
		var g = m.all[1]
		m.arena_punkte[g.id] = _p(m, h) + Vector2(float(Arena.kapsel_figur(h)["vorn"]) + float(Arena.kapsel_figur(g)["vorn"]) + 0.1, 0.0)
		var nah0: bool = m.gk.ab(g, h) == Kerbe.NAH
		var hp := h.hp
		m.gk.zug_beginnen(h)
		m._take_log()
		m.gk.held_zug(h, {"tun": Kerbe.WARTEN, "zurueck": 1, "haltung": Kerbe.WEHR if wehr else Kerbe.GEGENSCHLAG})
		var s := _schritte(m, h)
		var je := int(Arena.w()["kerbe_weg_schritte"])
		ok("R1 Lösen", nah0 and s.size() == je and (h.hp == hp) == wehr and int(h.gl.bereit) == 2 and m.gk.ab(g, h) != Kerbe.NAH and _sauber(m, h, s) == "",
			"aus nah (%s) %s: %d Schritte, Kerben übrig %d (Soll 2), %s, danach nicht mehr nah, %s" % [nah0, "in Wehr" if wehr else "ohne Wehr", s.size(),
			int(h.gl.bereit), "kein Nachsetzen" if h.hp == hp else "Wolf setzt nach", _sauber(m, h, s)])
	_treffer(0)


## DESIGN-KAMPF 336 (Chef 12:28): Zurückweichen und dann schießen im selben Zug; erst die Schritte, dann der Schuss
func _dann_schuss() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0), {"id": "shortbow", "waffe": "Bogen"})
	var m := _kampf([h], ["goblin"])
	var g = m.all[1]
	var a := _p(m, h)
	m.gk.zug_beginnen(h)
	m._take_log()
	m.gk.held_zug(h, {"tun": Kerbe.WAFFE, "ziel": g.id, "zurueck": 1, "haltung": Kerbe.WEHR})
	var log := m._take_log()
	var i_zur := -1
	var i_schuss := -1
	for i in log.size():
		if i_zur < 0 and str(log[i].get("cue", "")) == "KERBE_ZURUECK":
			i_zur = i
		if i_schuss < 0 and log[i].actor == h.id and log[i].target == g.id and log[i].roll != null:
			i_schuss = i
	ok("R1 dann Tun", i_zur >= 0 and i_schuss > i_zur and _p(m, h).x < a.x - EPS and int(h.gl.bereit) == 2,
		"erst zurück (Meldung %d), dann Schuss (Meldung %d), x %.2f → %.2f, Haltung %d (Soll 2)" % [i_zur, i_schuss, a.x, _p(m, h).x, int(h.gl.bereit)])


## Bedienung (Frage 1 A): am Daumen je Tipp auf „zurück“ ein Feld mehr, erst frei, dann je Feld eine Kerbe; die Kerben für das Tun bleiben;
## der Plan trägt die Felder, ohne Tipp keine
func _daumen() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["goblin"])
	m.gk.zug_beginnen(h)
	var gb = Kerbbild.new({"kampfort": {"mars": m}})
	gb.haltung = m.gk.vorschlag_haltung(h)
	var ohne: Dictionary = gb.plan(h, "g0")
	var seq := []
	for i in 5:
		gb._symbol(h, Kerbbild.ZURUECK)
		seq.append("%d/%d" % [gb.zurueck, gb.zurueck_kerben(h)])
	var frei := int(h.gl.frei)
	var max_f := frei + int(m.gk.rest_nach_tun(h))
	gb._symbol(h, Kerbbild.ZURUECK)
	var p: Dictionary = gb.plan(h, "g0")
	ok("Daumen", not ohne.has("zurueck") and seq[0] == "1/%d" % maxi(0, 1 - frei) and seq[max_f - 1] == "%d/%d" % [max_f, max_f - frei]
		and seq[max_f] == "0/0" and int(p.get("zurueck", 0)) == 6 % (max_f + 1),
		"je Tipp ein Feld (Felder/Kerben) %s, höchstens %d (frei %d + Rest nach dem Tun), dann 0; Plan %s" % [str(seq), max_f, frei, str(p)])


## Fund Kampf lesbar (08.12., 12:21): die Vorschau zählt die Kerbe fürs Lösen mit (aus nah, ein Feld zurück im freien Schritt);
## so viele Kerben, wie die Vorschau geschlagen zeigt, fehlen danach wirklich
func _vorschau_loesen() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf([h], ["wolf"])
	var g = m.all[1]
	m.arena_punkte[g.id] = _p(m, h) + Vector2(float(Arena.kapsel_figur(h)["vorn"]) + float(Arena.kapsel_figur(g)["vorn"]) + 0.1, 0.0)
	m.gk.zug_beginnen(h)
	var gb = Kerbbild.new({"kampfort": {"mars": m}})
	gb.haltung = Kerbe.WEHR
	gb.gewaehlt = true
	gb._symbol(h, Kerbbild.ZURUECK)
	var geschlagen: int = gb._plan_marken(h).count(Kerbe.M_GESCHLAGEN)
	var k0 := int(h.gl.kerben)
	m.gk.held_zug(h, gb.plan_haltung(h))
	var weg := k0 - int(h.gl.bereit)
	ok("Vorschau Lösen", m.gk.ab(g, h) != Kerbe.NAH and gb.zurueck == 1 and geschlagen == 1 and weg == geschlagen,
		"aus nah ein Feld zurück (frei %d): Vorschau geschlagen %d (Soll 1), im Zug weg %d" % [int(h.gl.get("frei", 0)), geschlagen, weg])
