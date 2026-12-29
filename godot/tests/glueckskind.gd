extends SceneTree
# Glückskind des Hügelvolks (Chef 29.12.2026, 08:54): der erste Fehlschlag des Helden je Kampf wird neu gewürfelt, Meldung davor
# „Glück gehabt! Neuer Wurf!“. Je Angriffsart (Waffe, Zauber, Kampfhandlungen) derselbe Zug wie im Spiel (held_zug), der Würfel wirft
# fehl, bis die Meldung kommt. Dazu: der zweite Fehlschlag bleibt, nur Hügelvolk, nur der Held, nicht hinter voller Deckung, ein
# neuer Kampf hat neues Glück, der erste Wurf erscheint nicht als Schlag (eine Bewegung), Erschaffung ohne „wirkt noch nicht“.
# Mitten im Kampf speichert das Spiel nichts vom Kampf: geprüft wird, dass ein geladener Held des Hügelvolks sein Glück hat.
# Aufruf: im Ordner godot, --headless -s res://tests/glueckskind.gd   (Exit 0 = alles gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const ORTE := {"hero": Vector2(-6.078751, -1.982008), "g0": Vector2(-3.95, -0.10), "g1": Vector2(-3.0, 3.0)}     # wie aussicht_angriff.gd
const FERN := {"hero": Vector2(-3.0, 0.0), "g0": Vector2(1.5, 0.5), "g1": Vector2(-3.0, 3.0)}
const VERDECKT := {"hero": Vector2(-6.2, -1.38), "g0": Vector2(-2.0, -1.38), "g1": Vector2(-3.0, 3.0)}
const WAFFEN := {"H_HINTERHALT": "Dolche", "H_WUCHT": "Zweihänder", "H_ABSTAND": "Stangenwaffen", "H_SCHAEDEL": "Stumpfe Waffen",
	"H_GRIFF": "Faustkampf", "H_DURCH": "Armbrust", "H_ZWEI": "Wurfwaffen"}
const ZAUBER := ["Z_FUNKEN", "Z_ARKAN", "Z_GLEISS", "Z_STRAHLEN", "Z_FAECHER", "Z_GLUT"]

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0


## wirft immer [wert]: 0,999 geht fehl, 0 trifft
class Fest:
	extends "res://regeln/wuerfel.gd"
	var wert := 0.999
	func randf() -> float:
		return wert


func ok(was: String, bed: bool, wie := "") -> void:
	if bed:
		gut += 1
	else:
		fehler += 1
	print("%s %s: %s" % ["gut" if bed else "FALSCH", was, wie])


func _initialize() -> void:
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	for mo: Dictionary in tab.monsters:
		monsters[mo.id] = mo
	for tun: String in [Kerbe.WAFFE] + ZAUBER + WAFFEN.keys():
		_art(tun)
	_grenzen()
	_geladen()
	_erschaffung()
	print("GLUECKSKIND %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


func _kampf(gruppe: String, volk: String, orte: Dictionary, gefaehrte := "") -> Mars:
	var W: Dictionary = Brs.lade()
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": "longsword", "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": W.waffen[gruppe].art == "fern", "reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.level = 2
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = {"stufe": 2, "werte": {"kraft": 5, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 5, "wille": 4, "wahrnehmung": 4},
		"fert": {gruppe: 30, "Ausweichen": 10, "Evokation": 30, "Heilmagie": 20}, "herkunft": "Wachsoldat", "ruestung": {"art": "keine"},
		"schild": {}, "faehigkeiten": [], "waffe": {"gruppe": gruppe, "art": W.waffen[gruppe].art}, "leben": 500, "mana": 90, "volk": volk}
	var gruppe_: Array = [Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, null, skills)]
	if gefaehrte != "":
		var s2: Dictionary = sheet.duplicate(true)
		s2.brs.volk = gefaehrte
		gruppe_.append(Mars.hero_fighter("merc", "PARTY", Vector2i(Mars.FRONT, 1), s2, 500, null, skills))
	var foes := []
	for i: int in 2:
		var mo: Dictionary = (monsters["goblin"] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Mars.SPOTS[i], mo, 9999))
	var m := Mars.new(gruppe_, foes, tab, Fest.new(3), Wuerfel.new(8), 0, false, "NORMAL")
	m.kampfort = "wald:lichtung"
	m.kerbe = true
	m.gk = Kerbe.new(m)
	m.gk.react = func(_t: Variant, _i: Variant) -> String: return Mars.NONE
	m.gk._einrichten()
	m.gk.runde = 1
	for g: Mars.Fighter in foes:
		g.max_hp = 9999
		g.hp = 9999
	for h: Mars.Fighter in gruppe_:
		h.sp = 90
		for s: String in Mars.HANDLUNG.keys() + Mars.ZAUBER.keys():
			h.uses[s] = 9
	for id: String in orte:
		m.arena_punkte[id] = orte[id]
	return m


## ein Zug von [f] mit [tun] auf g0, dieselben Schritte wie im Spiel: was gesagt wurde, in der Folge [„glueck“, „treffer“, „fehl“];
## [wendet]: nach der Meldung trifft der Würfel
func _zug(m: Mars, tun: String, wendet: bool, wer := "hero") -> Array:
	var aus := []
	var f: Mars.Fighter = m.by_id(wer)
	(m.dice as Fest).wert = 0.999
	m.listener = func(e: Variant) -> void:
		if String(e.text) == String(Mars.GLUECKSKIND[m.lang]):
			aus.append("glueck")
			if e.spell != null or e.roll != null or e.target != null or String(e.actor) != "hero":
				aus.append("Meldung zeigt mehr als die Zeile")
			if wendet:
				(m.dice as Fest).wert = 0.0
		elif e.actor == wer and e.target != null and Mars.ist_angriff(e.roll):
			aus.append("treffer" if bool(e.roll[4]) else "fehl")
	m._haltungen_enden(f)
	f.gl.kerben = 9
	m.gk.held_zug(f, {"tun": tun, "ziel": "g0", "haltung": Kerbe.WEHR})
	m.listener = Callable()
	return aus


func _frei(m: Mars) -> void:
	if m.ebene != null:
		m.ebene.mars = null
		m.ebene = null


func _art(tun: String) -> void:
	var gruppe: String = WAFFEN.get(tun, "Einhänder")
	var orte: Dictionary = FERN if Mars.ZAUBER.has(tun) or tun in ["H_DURCH", "H_ZWEI"] else ORTE
	var m := _kampf(gruppe, "Hügelvolk", orte)
	var erst := _zug(m, tun, true)
	ok(tun + " erster Fehlschlag", erst.size() >= 2 and erst[0] == "glueck" and erst.count("glueck") == 1 and not erst.has("fehl"), str(erst))
	var dann := _zug(m, Kerbe.WAFFE if tun == "H_HINTERHALT" else tun, true)     # der Stich aus dem Hinterhalt geht nur als erster Schlag
	ok(tun + " zweiter Fehlschlag bleibt", dann.size() >= 1 and not dann.has("glueck") and not dann.has("treffer"), str(dann))
	_frei(m)
	m = _kampf(gruppe, "Hügelvolk", orte)
	var pech := _zug(m, tun, false)
	ok(tun + " neuer Wurf kann fehlgehen", pech.size() >= 2 and pech[0] == "glueck" and pech.count("glueck") == 1 and not pech.has("treffer"), str(pech))
	_frei(m)
	m = _kampf(gruppe, "Mensch", orte)
	var mensch := _zug(m, tun, true)
	ok(tun + " Mensch ohne Glück", mensch.size() == pech.size() - 1 and not mensch.has("glueck") and not mensch.has("treffer"), str(mensch))
	_frei(m)


func _grenzen() -> void:
	for v: String in BrsHeld.voelker():
		var m := _kampf("Einhänder", v, ORTE)
		ok("Volk %s" % v, _zug(m, Kerbe.WAFFE, true).has("glueck") == (v == "Hügelvolk"))
		_frei(m)
	# nur der Held: der Gefährte aus dem Hügelvolk nicht, und er verbraucht das Glück des Helden nicht
	var g := _kampf("Bogen", "Hügelvolk", FERN, "Hügelvolk")
	g.arena_punkte["merc"] = Vector2(-3.0, 1.5)
	var s := _zug(g, Kerbe.WAFFE, true, "merc")
	ok("Gefährte ohne Glück", s == ["fehl"], str(s))
	ok("Held danach mit Glück", _zug(g, Kerbe.WAFFE, true).has("glueck"))
	_frei(g)
	# hinter voller Deckung kein Glück, es bleibt für den nächsten Schlag
	var d := _kampf("Bogen", "Hügelvolk", VERDECKT)
	var zu := bool((d._ebene().treffer_lage(d.by_id("hero"), d.by_id("g0"))[1] as Dictionary).get("voll", false))
	ok("volle Deckung verbraucht nichts", zu and not d.gk.held_schlag(d.by_id("hero"), d.by_id("g0"), Kerbe.WAFFE) and d.glueck_genutzt.is_empty(), "gedeckt %s, genutzt %s" % [zu, d.glueck_genutzt])
	_frei(d)
	# Antwort (Gegenschlag, Wachschuss) zählt auch als Schlag des Helden
	var a := _kampf("Bogen", "Hügelvolk", FERN)
	a.gk.held_schlag(a.by_id("hero"), a.by_id("g0"), Kerbe.WAFFE, 0.0, 1.0, true)
	ok("Antwort nutzt das Glück", int(a.glueck_genutzt.get("hero", 0)) == 1)
	_frei(a)
	ok("neuer Kampf, neues Glück", _kampf("Einhänder", "Hügelvolk", ORTE).glueck_genutzt.is_empty())
	ok("Meldung", Mars.GLUECKSKIND == ["Glück gehabt! Neuer Wurf!", "Lucky! Reroll!"], str(Mars.GLUECKSKIND))


## ein gespeicherter Held des Hügelvolks (Stand ohne neues Feld) hat nach dem Laden sein Glück, und der Stand bekommt kein neues Feld
func _geladen() -> void:
	var daten: Dictionary = JSON.parse_string(JSON.stringify(BrsHeld.fuer_spiel("Probe", "Hügelvolk", "Wachsoldat").spiel_daten()))
	ok("Spielstand ohne Kampfzustand", not JSON.stringify(daten).to_lower().contains("glueck"))
	var h := BrsHeld.aus_spiel_daten(daten)
	var blatt: Dictionary = Aufruf.blatt(h, null)
	var f := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, h.max_leben(), blatt.second, skills)
	var m := Mars.new([f], [Mars.monster_fighter("g0", Mars.SPOTS[0], monsters["goblin"], 50)], tab, Wuerfel.new(3), Wuerfel.new(8))
	m.brs_einrichten()
	ok("geladener Held hat Glück", m.glueck_nimmt(f, 0.5) and not m.glueck_nimmt(f, 0.5))
	_frei(m)


func _erschaffung() -> void:
	Sprache.setze("de")
	ok("Erschaffung ohne „wirkt noch nicht“", not ErschaffungBrs.ohne_wirkung().has("Hügelvolk") \
			and not ErschaffungBrs.erklaerung("volk", "Hügelvolk").contains(Sprache.t(ErschaffungBrs.SPAETER)), ErschaffungBrs.erklaerung("volk", "Hügelvolk"))
