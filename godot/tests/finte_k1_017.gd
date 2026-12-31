extends SceneTree
# K1-017 (Chef 31.12.2026: „Der Schlag nach Finte und Ruhiger Hand macht 1,5-fachen Schaden“, zusätzlich zum Trefferbonus): gleicher Schlag
# mit gleichen Würfeln, einmal mit und einmal ohne die Handlung davor, im Kerbenkampf (kerbe.gd held_schlag) und in der alten Rechnung
# (mars.gd _brs_waffe). Der Faktor steht in werte.json „handlungen“. Danach ist er weg, auch nach einem Fehlschlag oder Gegenschlag.
# Aufruf: im Ordner godot, --headless -s res://tests/finte_k1_017.gd   (Exit 0 = alles gut)
# Gegenprobe: … -- --ohne-faktor   nimmt den Faktor aus den Daten, der Test muss rot werden

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const WAFFE := {"H_FINTE": "Einhänder", "H_RUHIG": "Bogen"}
const FAKTOR := "naechster_schaden_faktor"
const SAATEN := 12
const RUNDUNG := 2.0     # beide Schäden sind auf ganze Punkte gerundet; der Grundwert ist hier so groß, dass das nicht zählt

var tab: Dictionary
var skills := {}
var monsters := {}
var k0 := {}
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
	k0 = (Brs.lade()["kampf"] as Dictionary).duplicate()
	for tun: String in WAFFE:
		var h: Dictionary = Brs.lade()["handlungen"][Mars.HANDLUNG[tun]]
		var faktor := float(h.get(FAKTOR, 1.0))
		ok(tun + " Faktor in den Daten", faktor > 1.0, str(faktor))
		if "--ohne-faktor" in OS.get_cmdline_user_args():
			h.erase(FAKTOR)
		_schaden(tun, faktor)
		_fehlschlag(tun)
		_vorschau(tun, faktor)
	_gegenschlag()
	_zauber()
	print("FINTE %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


## Trefferchance: 100 immer, 0 nie, -1 wie werte.json
func _treffer(prozent: int) -> void:
	var k: Dictionary = Brs.lade()["kampf"]
	k.trefferchance_min = k0.trefferchance_min if prozent < 0 else prozent
	k.trefferchance_max = k0.trefferchance_max if prozent < 0 else prozent


## Kampf nach dem Beginn, der Held ist am Zug, ein Goblin ohne Rüstung und mit sehr viel Leben in Reichweite
func _kampf(tun: String) -> Mars:
	var W: Dictionary = Brs.lade()
	var gruppe: String = WAFFE[tun]
	var fern: bool = W.waffen[gruppe].art == "fern"
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": "longsword", "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": fern, "reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.skills = []
	var werte := {"kraft": 5, "gewandtheit": 5, "zaehigkeit": 5, "verstand": 5, "wille": 5, "wahrnehmung": 5}
	werte[W.waffen[gruppe].grundwert] = 5000
	sheet.brs = {"stufe": 3, "werte": werte, "fert": {gruppe: 60, "Evokation": 60}, "herkunft": "Wachsoldat", "ruestung": {"art": "keine"},
		"schild": {}, "faehigkeiten": [], "waffe": {"gruppe": gruppe, "art": W.waffen[gruppe].art}, "leben": 500, "mana": 90}
	var mo: Dictionary = (monsters["goblin"] as Dictionary).duplicate(true)
	mo.erase("special")
	var m := Mars.new([Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, null, skills)],
			[Mars.monster_fighter("g0", Mars.SPOTS[0], mo, 9999)], tab, Wuerfel.new(3), Wuerfel.new(8), 0, false, "HERO_FIRST")
	m.start(_nichts)
	while m.current().id != "hero" and m.outcome == "ONGOING":
		m.act(["wait"], _nichts)
	var h: Mars.Fighter = m.by_id("hero")
	var g: Mars.Fighter = m.by_id("g0")
	h.max_hp = 500
	h.hp = 500
	h.max_sp = 90
	h.sp = 90
	g.max_hp = 100000000
	g.hp = g.max_hp
	g.b.ruestung = 0.0
	m.arena_punkte["g0"] = m.arena_punkte["hero"] + Vector2(3.0 if fern else 1.2, 0.0)
	return m


func _nichts(_t: Variant, _i: Variant) -> String:
	return Mars.NONE


func _frei(m: Mars) -> void:
	m.listener = Callable()
	if m.ebene != null:
		m.ebene.mars = null
		m.ebene = null


## Schaden eines Schlags mit den Würfeln der [saat]; [alt]: Rechnung von mars.gd, sonst die des Kerbenkampfs
func _schlag(m: Mars, saat: int, alt: bool, tun := Kerbe.WAFFE) -> int:
	var h: Mars.Fighter = m.by_id("hero")
	var g: Mars.Fighter = m.by_id("g0")
	m.dice = Wuerfel.new(saat)
	var vorher := g.hp
	if alt:
		m._weapon_attack(h, g)
	else:
		m.gk.held_schlag(h, g, tun)
	return vorher - g.hp


func _schaden(tun: String, faktor: float) -> void:
	_treffer(100)
	for alt: bool in [false, true]:
		var m := _kampf(tun)
		var h: Mars.Fighter = m.by_id("hero")
		var schlecht := []
		var danach := []
		for saat: int in SAATEN:
			var ohne := _schlag(m, saat, alt)
			m._handlung(h, tun, h)
			var mit := _schlag(m, saat, alt)
			var dann := _schlag(m, saat, alt)
			if ohne < 1000 or absf(mit - faktor * ohne) > RUNDUNG:
				schlecht.append([saat, ohne, mit])
			if dann != ohne:
				danach.append([saat, ohne, dann])
		var was := "%s, %s" % [tun, "alte Rechnung" if alt else "Kerbenkampf"]
		ok(was + ": Schaden × %s" % faktor, schlecht.is_empty(), "%d Saaten, falsch %s" % [SAATEN, schlecht])
		ok(was + ": der Schlag danach wie ohne", danach.is_empty(), "falsch %s" % [danach])
		_frei(m)
	# über den Befehl der Bedienung: der Zug der Handlung selbst schlägt nicht und merkt beides vor
	var n := _kampf(tun)
	var hn: Mars.Fighter = n.by_id("hero")
	var leben: int = n.by_id("g0").hp
	n.act(["use", tun, "hero"], _nichts)
	ok(tun + " über die Bedienung vorgemerkt", hn.naechster > 0.0 and is_equal_approx(hn.naechster_schaden, faktor) and n.by_id("g0").hp == leben,
			"+%s, × %s" % [hn.naechster, hn.naechster_schaden])
	_frei(n)
	_treffer(-1)


func _fehlschlag(tun: String) -> void:
	for alt: bool in [false, true]:
		var m := _kampf(tun)
		var h: Mars.Fighter = m.by_id("hero")
		_treffer(100)
		var ohne := _schlag(m, 1, alt)
		m._handlung(h, tun, h)
		_treffer(0)
		var daneben := _schlag(m, 1, alt)
		_treffer(100)
		var dann := _schlag(m, 1, alt)
		ok("%s, %s: nach dem Fehlschlag weg" % [tun, "alte Rechnung" if alt else "Kerbenkampf"],
				daneben == 0 and dann == ohne and h.naechster == 0.0 and h.naechster_schaden == 1.0, "%d, %d, %d" % [ohne, daneben, dann])
		_frei(m)
	_treffer(-1)


## Trefferchance der Vorschau gleich der des Wurfs (die Bedienung zeigt keinen Schaden); erwarteter Schaden des alten Autopiloten × Faktor
func _vorschau(tun: String, faktor: float) -> void:
	var m := _kampf(tun)
	var h: Mars.Fighter = m.by_id("hero")
	var g: Mars.Fighter = m.by_id("g0")
	g.b.abwehr = 120.0     # weit weg von der Obergrenze der Trefferchance
	var ohne: int = m.gk.aussicht(h, g, Kerbe.WAFFE)[0].chancen[0]
	m._handlung(h, tun, h)
	var mit: int = m.gk.aussicht(h, g, Kerbe.WAFFE)[0].chancen[0]
	var chance := []
	m.listener = func(e: Variant) -> void:
		if String(e.actor if e.actor != null else "") == "hero" and Mars.ist_angriff(e.roll):
			chance.append(int(e.roll[3]))
	_schlag(m, 1, false)
	m.listener = Callable()
	var plus := int(Brs.lade()["handlungen"][Mars.HANDLUNG[tun]]["naechster_treffer"])
	ok(tun + " Vorschau: Trefferchance wie der Wurf", chance == [mit] and mit - ohne == plus, "%d, %d, Wurf %s" % [ohne, mit, chance])
	_treffer(100)
	var e_ohne: float = m._erwartet_waffe(h, g)
	m._handlung(h, tun, h)
	var e_mit: float = m._erwartet_waffe(h, g)
	ok(tun + " erwarteter Schaden × %s" % faktor, is_equal_approx(e_mit, e_ohne * faktor), "%.1f, %.1f" % [e_ohne, e_mit])
	_treffer(-1)
	_frei(m)


## ein Gegenschlag ist auch der nächste Schlag: er bekommt den Faktor und verbraucht ihn (wie den Trefferbonus)
func _gegenschlag() -> void:
	_treffer(100)
	var faktor := float(Brs.lade()["handlungen"]["Finte"].get(FAKTOR, 1.0))
	var m := _kampf("H_FINTE")
	var h: Mars.Fighter = m.by_id("hero")
	var g: Mars.Fighter = m.by_id("g0")
	var n := []
	for mit: bool in [false, true]:
		if mit:
			m._handlung(h, "H_FINTE", h)
		h.gl.haltung = Kerbe.GEGENSCHLAG
		h.gl.bereit = 1
		m.dice = Wuerfel.new(4)
		var vorher := g.hp
		var schlug: bool = m.gk._gegenschlag(h, g)
		n.append(vorher - g.hp if schlug else -1)
	ok("Gegenschlag nach der Finte", faktor > 1.0 and n[0] > 1000 and absf(n[1] - faktor * n[0]) <= RUNDUNG and h.naechster == 0.0 and h.naechster_schaden == 1.0, str(n))
	_treffer(-1)
	_frei(m)


## ein Zauber ist kein Schlag: weder stärker noch verbraucht er den Vorteil
func _zauber() -> void:
	_treffer(100)
	var m := _kampf("H_FINTE")
	var h: Mars.Fighter = m.by_id("hero")
	var ohne := _schlag(m, 1, false, "Z_FUNKEN")
	m._handlung(h, "H_FINTE", h)
	var gemerkt := [h.naechster, h.naechster_schaden]
	var mit := _schlag(m, 1, false, "Z_FUNKEN")
	ok("Funkenpfeil nach der Finte unverändert", ohne > 0 and mit == ohne and [h.naechster, h.naechster_schaden] == gemerkt, "%d, %d" % [ohne, mit])
	_treffer(-1)
	_frei(m)
