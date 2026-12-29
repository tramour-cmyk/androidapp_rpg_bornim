extends SceneTree
# Jede wählbare Kampfhandlung und jeder Zauber wirkt im Kerbenkampf (Chef 28.12.: was keine Wirkung hat, ist grau und nicht wählbar).
# Fund 29.12.: Finte und Schildwall waren wählbar, verbrauchten den Zug und taten nichts (kerbe.gd held_zug wollte an den Helden selbst
# heranrücken). Der Test geht alle Kennungen durch, je Lage über den Befehl der Bedienung (mars.act ["use", …]): entweder gesperrt
# (blocked) oder danach ist etwas geschehen; die Vorschau (rechnung) nennt dieselben Kosten, die der Zug nimmt.
# Aufruf: im Ordner godot, --headless -s res://tests/tun_wirkt.gd   (Exit 0 = alles gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const WAFFEN := {"H_HINTERHALT": "Dolche", "H_WUCHT": "Zweihänder", "H_ABSTAND": "Stangenwaffen", "H_SCHAEDEL": "Stumpfe Waffen",
	"H_GRIFF": "Faustkampf", "H_DURCH": "Armbrust", "H_ZWEI": "Wurfwaffen", "H_RUHIG": "Bogen"}

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0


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
	for tun: String in Mars.HANDLUNG.keys() + Mars.ZAUBER.keys():
		_tun(tun)
	_schildwall()
	_finte("H_FINTE")
	_finte("H_RUHIG")
	print("TUNWIRKT %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


## Kampf nach dem Beginn, der Held ist am Zug, ein Goblin steht nah (Fernkämpfer: weiter weg); [mit]: Platz des Gefährten, x < 0: allein
func _kampf(tun: String, mit: Vector2i, leben := 1.0) -> Mars:
	var W: Dictionary = Brs.lade()
	var gruppe: String = WAFFEN.get(tun, "Einhänder")
	var fern: bool = W.waffen[gruppe].art == "fern"
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": "longsword", "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": fern, "reach": false, "two": gruppe == "Zweihänder", "type": "SLASHING"}
	sheet.second = null
	sheet.skills = []
	sheet.brs = {"stufe": 3, "werte": {"kraft": 5, "gewandtheit": 5, "zaehigkeit": 5, "verstand": 5, "wille": 5, "wahrnehmung": 5},
		"fert": {gruppe: 60, "Schild": 60, "Evokation": 99, "Heilmagie": 99, "Bewahrung": 99, "Schutzmagie": 99}, "herkunft": "Wachsoldat", "ruestung": {"art": "keine"},
		"schild": {"art": "Schild"} if gruppe == "Einhänder" else {}, "faehigkeiten": [], "waffe": {"gruppe": gruppe, "art": W.waffen[gruppe].art}, "leben": 500, "mana": 90}
	var party: Array = [Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, null, skills)]
	if mit.x >= 0:
		party.append(Mars.hero_fighter("merc", "PARTY", mit, sheet.duplicate(true), 500, null, skills))
	var mo: Dictionary = (monsters["goblin"] as Dictionary).duplicate(true)
	mo.erase("special")
	var m := Mars.new(party, [Mars.monster_fighter("g0", Mars.SPOTS[0], mo, 9999)], tab, Wuerfel.new(3), Wuerfel.new(8), 0, false, "HERO_FIRST")
	var nichts := func(_t: Variant, _i: Variant) -> String: return Mars.NONE
	m.start(nichts)
	while m.current().id != "hero" and m.outcome == "ONGOING":
		m.act(["wait"], nichts)
	var h: Mars.Fighter = m.by_id("hero")
	var g: Mars.Fighter = m.by_id("g0")
	g.max_hp = 9999
	g.hp = 9999
	h.max_hp = 500
	h.hp = roundi(500 * leben)
	h.max_sp = 90
	h.sp = 90
	h.zauber = Mars.ZAUBER.keys()
	for s: String in Mars.HANDLUNG.keys() + Mars.ZAUBER.keys():
		h.uses[s] = 9
	m.arena_punkte["g0"] = m.arena_punkte["hero"] + Vector2(3.0 if fern or Mars.ZAUBER.has(tun) else 1.2, 0.0)
	return m


func _frei(m: Mars) -> void:
	m.listener = Callable()
	if m.ebene != null:
		m.ebene.mars = null
		m.ebene = null


func _stand(m: Mars) -> Array:
	var h: Mars.Fighter = m.by_id("hero")
	return [h.hp, h.naechster, h.schildwall, h.schutz, h.beistand]


## [tun] über den Befehl der Bedienung: [Angriffswürfe, Stand hat sich geändert, Kosten in der Vorschau, Kerben genommen]
func _zug(m: Mars, tun: String) -> Array:
	var h: Mars.Fighter = m.by_id("hero")
	var wuerfe := [0, 0]
	m.listener = func(e: Variant) -> void:
		if String(e.actor if e.actor != null else "") == "hero" and Mars.ist_angriff(e.roll):
			wuerfe[0] += 1
			wuerfe[1] = int(e.roll[3])
	var ziel := "hero" if Mars.ziel_von(tun) in ["SELF", "ALLY"] else "g0"
	var o := ["use", tun, ziel]
	var r: Dictionary = m.gk.rechnung(h, m.gk.plan_aus(h, o))
	var vorher := _stand(m)
	vorher[2] = false     # der eigene Zug beendet den alten Schildwall
	vorher[4] = maxi(0, int(vorher[4]) - 1)     # und zählt Beistand herunter
	var kerben := int(h.gl.kerben)
	m.act(o, func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	m.listener = Callable()
	return [wuerfe[0], _stand(m) != vorher, int(r.get("tun", 0)), kerben - int(h.gl.bereit), wuerfe[1]]


## Runde für Runde weiter, bis der Held wieder am Zug ist
func _wieder(m: Mars) -> void:
	while m.outcome == "ONGOING" and m.current().id != "hero":
		m.act(["wait"], func(_t: Variant, _i: Variant) -> String: return Mars.NONE)


func _tun(tun: String) -> void:
	# mit Gefährten daneben: verletzt, voll, dann dasselbe noch einmal im nächsten Zug; der Gefährte ist nach dem Helden dran, bis
	# dahin schlägt kein Gegner
	for leben: float in [0.5, 1.0]:
		var m := _kampf(tun, Vector2i(Mars.FRONT, 1), leben)
		var h: Mars.Fighter = m.by_id("hero")
		ok("%s wählbar" % tun, tun in m.moves(h))
		var frei_einmal := false
		for mal: int in 2:
			var was := "%s, Leben %d %%, %d. Mal" % [tun, roundi(leben * 100), mal + 1]
			if mal == 1:
				_wieder(m)
				h.hp = roundi(500 * leben)
				m.arena_punkte["g0"] = m.arena_punkte["hero"] + Vector2(3.0 if m.gk._waffe(h).art == "fern" or Mars.ZAUBER.has(tun) else 1.2, 0.0)
			if m.blocked(h, tun) != null:
				ok(was, true, "gesperrt")
				continue
			frei_einmal = true
			var e := _zug(m, tun)
			ok(was, int(e[0]) > 0 or bool(e[1]), "Würfe %d, Stand geändert %s" % [e[0], e[1]])
			ok(was + " Kosten", int(e[2]) > 0 and int(e[2]) == int(e[3]), "Vorschau %d, genommen %d" % [e[2], e[3]])
		ok("%s bei Leben %d %% frei" % [tun, roundi(leben * 100)], frei_einmal or (leben == 1.0 and tun in ["H_KRAFT", "Z_WUND"]))
		_frei(m)


## der Schildwall braucht einen Gefährten daneben, den Schlag gegen ihn fängt dann der Held
func _schildwall() -> void:
	for mit: Vector2i in [Vector2i(-1, 0), Vector2i(Mars.BACK, 0)]:
		var m := _kampf("H_SCHILDWALL", mit)
		ok("Schildwall ohne Gefährten daneben gesperrt", m.blocked(m.by_id("hero"), "H_SCHILDWALL") != null, str(mit))
		_frei(m)
	var n := _kampf("H_SCHILDWALL", Vector2i(Mars.FRONT, 1))
	_zug(n, "H_SCHILDWALL")
	n.gk.auf_held(n.by_id("g0"), n.by_id("merc"))
	ok("Schildwall fängt den Schlag", n.gk.getroffen == n.by_id("hero") and not n.by_id("hero").schildwall)
	n.by_id("merc").hp = 0
	ok("Gefährte gefallen: gesperrt", n.blocked(n.by_id("hero"), "H_SCHILDWALL") != null)
	_frei(n)


## Finte und Ruhige Hand: der nächste Schlag trifft um den Wert der Datei leichter, nur dieser
func _finte(tun: String) -> void:
	var plus := int(Brs.lade()["handlungen"][Mars.HANDLUNG[tun]]["naechster_treffer"])
	var m := _kampf(tun, Vector2i(Mars.FRONT, 1))
	var h: Mars.Fighter = m.by_id("hero")
	var g: Mars.Fighter = m.by_id("g0")
	g.b.abwehr = 120.0     # weit weg von der Obergrenze der Trefferchance
	var ohne: float = m.gk.treff_bonus(h, g, Kerbe.WAFFE)[1]
	_zug(m, tun)
	ok(tun + " hebt den nächsten Schlag", roundi(m.gk.treff_bonus(h, g, Kerbe.WAFFE)[1] - ohne) == plus, "%d Punkte" % plus)
	ok(tun + " nicht doppelt wählbar", m.blocked(h, tun) != null)
	var chance := []
	m.listener = func(e: Variant) -> void:
		if String(e.actor if e.actor != null else "") == "hero" and Mars.ist_angriff(e.roll):
			chance.append(int(e.roll[3]))
	m.gk.held_schlag(h, g, Kerbe.WAFFE)
	m.gk.held_schlag(h, g, Kerbe.WAFFE)
	ok(tun + " gilt für einen Schlag", chance.size() == 2 and chance[0] - chance[1] == plus, str(chance))
	_frei(m)
