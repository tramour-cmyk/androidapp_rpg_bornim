extends SceneTree
# Mainz 24.12. (Plan 2.3c, Chefwort 187; Release-Plan Block B): Steinhaut und Berserkertrank wirken im Kampf wie in der Simulation
# (tools/sim444/sim.py, werte.json „kampftraenke“): Steinhaut „runden“ Runden lang Schaden × (1 − schutz × Wirkung), Berserkertrank
# „runden“ Züge lang Waffenschaden × (1 + schaden_plus × Wirkung), nicht für Zauber; Wirkung nach Alchemie des Trinkers. Beide stehen
# in der Kampftasche (Gegenstandskatalog „kampftasche“), nur für den, der am Zug ist, und nicht doppelt.
# Aufruf: im Ordner godot mit -s res://tests/kampftraenke_23c.gd -> „TRAENKE23C 0 Fehler“
const Mars = preload("res://regeln/mars.gd")
const AufrufS = preload("res://kampf/aufruf.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")

const STEIN := "stoneskin_potion"
const BERS := "berserker_potion"
const SCHLAEGE := 40     # so viele Schläge je Vergleich (mit und ohne Trank, gleiche Würfel)
const WUCHT := 20.0     # Faktor auf den Schaden der Ratte im Vergleich: ihr Biss allein kommt nicht durch die Rüstung des Probehelden

var f := 0

func pruefe(was: String, ist, soll) -> void:
	if ist == soll:
		print("gut ", was)
	else:
		f += 1
		print("FEHLER %s: %s statt %s" % [was, str(ist), str(soll)])

func _initialize() -> void: _lauf.call_deferred()

var tab
var a
var skills := {}
var monsters := {}

func _kampf(seed: int, tasche: Dictionary):
	var held = a._kaempfer("hero", tab.probe.FIGHTER.hero.hero, int(tab.probe.FIGHTER.hero.hp), Vector2i(Mars.FRONT, 0), skills)
	var foes = AufrufS.gegner("RATTE", monsters, Wuerfel.new(seed + 1))
	var m = Mars.new([held], foes, tab, Wuerfel.new(seed), Wuerfel.new(seed + 279), 0, false, "HERO_FIRST")
	for k in tasche: m.potions[k] = int(tasche[k])
	m.start(func(_t, _x): return "NONE")
	return m

func _gegner(m):
	var g = m.all.filter(func(x): return x.side == "FOES" and x.standing())[0]
	g.max_hp = 100000
	g.hp = 100000
	return g

# Schaden, den [n] Schläge des Helden ([tun]) am Gegner machen; [trank]: Regel, die dabei wirkt ("" keine)
func _schlaege(seed: int, tun: String, trank: String, wirkung: float) -> int:
	var m = _kampf(seed, {})
	var h = m.find("hero")
	var g = _gegner(m)
	if trank != "": h.trank[trank] = {"runden": SCHLAEGE, "wirkung": wirkung}
	for i in SCHLAEGE:
		m.gk.held_schlag(h, g, tun)
	return g.max_hp - g.hp

# Schaden, den [n] Angriffe des Gegners am Helden machen
func _treffer(seed: int, trank: String, wirkung: float) -> int:
	var m = _kampf(seed, {})
	var h = m.find("hero")
	var g = _gegner(m)
	h.max_hp = 100000
	h.hp = 100000
	if trank != "": h.trank[trank] = {"runden": SCHLAEGE, "wirkung": wirkung}
	for i in SCHLAEGE:
		m.gk.auf_held(g, h, WUCHT)
	return h.max_hp - h.hp

func _lauf() -> void:
	tab = Tabellen.lade()
	for s in tab.skills: skills[s.id] = s
	for m in tab.monsters: monsters[m.id] = m
	a = AufrufS.new()
	a.tabellen = tab
	var kt: Dictionary = Mars.BrsKampf.w().get("kampftraenke", {})
	var stein: Dictionary = kt["Steinhaut"]
	var bers: Dictionary = kt["Berserkertrank"]

	# 1. Katalog und Tabellen: beide in der Kampftasche, zum Trinken, mit ihrer Regel
	pruefe("Kampftasche im Katalog", [Katalog.kampftasche_folge().has(STEIN), Katalog.kampftasche_folge().has(BERS)], [true, true])
	for paar in [[STEIN, "Steinhaut"], [BERS, "Berserkertrank"]]:
		var it: Array = tab.items.filter(func(x): return String(x.id) == paar[0])
		pruefe("%s in den Tabellen: Trank mit Regel" % paar[0], [it.size(), String(it[0].get("kind", "")) if it.size() > 0 else "", String(it[0].get("brs", "")) if it.size() > 0 else ""], [1, "POTION", paar[1]])

	# 2. trinken: verbraucht, wirkt „runden“ lang, nicht doppelt; Wirkung nach Alchemie des Trinkers
	var m = _kampf(1, {STEIN: 2, BERS: 2})
	var held = m.find("hero")
	pruefe("Held am Zug", m.outcome == "ONGOING" and m.current() == held, true)
	var alch := float(held.b.get("fert", {}).get("Alchemie", 0))
	var wirkung := clampf(float(kt["wirkung_grund"]) + float(kt["wirkung_je_alchemie"]) * alch, 0.0, float(kt["wirkung_max"]))
	var soll_stein := maxf(0.0, 1.0 - float(stein["schutz"]) * wirkung)
	var soll_bers := 1.0 + float(bers["schaden_plus"]) * wirkung
	print("Alchemie %.0f, Wirkung %.2f, Steinhaut × %.3f, Berserkertrank × %.3f" % [alch, wirkung, soll_stein, soll_bers])
	pruefe("vor dem Trinken: trinkbar, hilft, ohne Wirkung", [m.drinkable().has(STEIN), m.drinkable().has(BERS), m.drink_helps(STEIN, held), m.steinhaut_schaden(held, 1000), m.berserker_faktor(held)], [true, true, true, 1000, 1.0])
	var bericht: Array = m.act(["drink", STEIN, "hero"], func(_t, _x): return "NONE")
	pruefe("Steinhaut getrunken: verbraucht, wirkt", [int(m.potions[STEIN]), int(held.trank.get("Steinhaut", {}).get("runden", 0))], [1, int(stein["runden"])])
	pruefe("Steinhaut: Schaden × (1 − schutz × Wirkung)", m.steinhaut_schaden(held, 1000), roundi(1000 * soll_stein))
	pruefe("Steinhaut: nicht doppelt", [m.drink_helps(STEIN, held), m.drinkable().has(STEIN)], [false, false])
	# Chef 25.12. (Story Frage 11 von 11): die Meldung nennt, wer trinkt, nicht mehr den Text aus dem Laden
	var text: String = "%s trinkt (Steinhaut): Die Haut wird grau und hart wie Stein." % held.name(0)
	pruefe("Meldung beim Trinken: wer trinkt, kein Ladentext", bericht.any(func(e): return e.cue == "DRINK" and e.text == text), true)

	# 3. herunterzählen: je eigenem Zugbeginn eine Runde, danach ohne Wirkung und wieder trinkbar
	for i in int(stein["runden"]) - 1:
		m._traenke_zaehlen(held)
	pruefe("Steinhaut nach runden − 1 Zugbeginnen noch da", m.steinhaut_schaden(held, 1000), roundi(1000 * soll_stein))
	var vor_ende: int = m._log.size()
	m._traenke_zaehlen(held)
	var ende: String = "Die Steinhaut von %s reißt auf und fällt ab." % held.name(0)
	pruefe("Meldung am Ende der Steinhaut, genau einmal", m._log.slice(vor_ende).filter(func(e): return e.text == ende).size(), 1)
	pruefe("Steinhaut nach „runden“ Zugbeginnen weg", [held.trank.has("Steinhaut"), m.steinhaut_schaden(held, 1000), m.drink_helps(STEIN, held)], [false, 1000, true])

	# 4. Berserkertrank
	var m2 = _kampf(2, {BERS: 1})
	var h2 = m2.find("hero")
	if m2.outcome == "ONGOING" and m2.current() == h2:
		var bericht2: Array = m2.act(["drink", BERS, "hero"], func(_t, _x): return "NONE")
		var text2: String = "%s trinkt (Berserkertrank): Das Blut kocht, und die Waffe wird leicht." % h2.name(0)
		pruefe("Meldung beim Trinken des Berserkertranks", bericht2.any(func(e): return e.cue == "DRINK" and e.text == text2), true)
		pruefe("Berserkertrank getrunken: verbraucht, wirkt", [int(m2.potions[BERS]), int(h2.trank.get("Berserkertrank", {}).get("runden", 0))], [0, int(bers["runden"])])
		pruefe("Berserkertrank: Waffenschaden × (1 + schaden_plus × Wirkung)", m2.berserker_faktor(h2), soll_bers)
		pruefe("Berserkertrank schützt nicht", m2.steinhaut_schaden(h2, 1000), 1000)
		for i in int(bers["runden"]):
			m2._traenke_zaehlen(h2)
		var ende2: String = "Die Raserei verlässt %s. Zurück bleibt ein Geschmack von Eisen." % h2.name(0)
		pruefe("Meldung am Ende des Berserkertranks, genau einmal", m2._log.filter(func(e): return e.text == ende2).size(), 1)
		pruefe("Berserkertrank nach „runden“ Zugbeginnen weg", m2.berserker_faktor(h2), 1.0)
	else:
		f += 1; print("FEHLER Held nicht am Zug (Berserkertrank)")

	# 5. der Zugbeginn im Kampf zählt wirklich (kerbe.gd zug_beginnen): nach dem eigenen Zug und dem der Gegner eine Runde weniger
	var m3 = _kampf(3, {STEIN: 1})
	var h3 = m3.find("hero")
	_gegner(m3)
	h3.max_hp = 100000
	h3.hp = 100000
	m3.act(["drink", STEIN, "hero"], func(_t, _x): return "NONE")
	m3.act(["wait"], func(_t, _x): return "NONE")
	for i in 20:
		if m3.outcome != "ONGOING" or m3.current() == h3: break
		m3.proceed(func(_t, _x): return "NONE")
	pruefe("nächster eigener Zug: eine Runde weniger", [m3.current() == h3, int(h3.trank.get("Steinhaut", {}).get("runden", 0))], [true, int(stein["runden"]) - 1])

	# 6. im Schlag selbst, gleiche Würfel mit und ohne Trank
	var ohne := _schlaege(11, "waffe", "", wirkung)
	var mit := _schlaege(11, "waffe", "Berserkertrank", wirkung)
	print("Waffe: %d Schaden ohne, %d mit Berserkertrank (%.2f)" % [ohne, mit, float(mit) / maxf(1.0, ohne)])
	pruefe("Waffe mit Berserkertrank härter", ohne > 0 and mit > ohne, true)
	var z_ohne := _schlaege(12, "Z_FUNKEN", "", wirkung)
	var z_mit := _schlaege(12, "Z_FUNKEN", "Berserkertrank", wirkung)
	print("Funkenpfeil: %d Schaden ohne, %d mit Berserkertrank" % [z_ohne, z_mit])
	pruefe("Zauber mit Berserkertrank gleich", z_ohne > 0 and z_mit == z_ohne, true)
	var t_ohne := _treffer(13, "", wirkung)
	var t_mit := _treffer(13, "Steinhaut", wirkung)
	print("Gegner auf Held: %d Schaden ohne, %d mit Steinhaut (%.2f)" % [t_ohne, t_mit, float(t_mit) / maxf(1.0, t_ohne)])
	pruefe("Treffer mit Steinhaut schwächer", t_ohne > 0 and t_mit < t_ohne, true)
	var unverwundbar := _treffer(13, "Steinhaut", float(kt["wirkung_max"]))
	pruefe("Steinhaut bei höchster Wirkung: Schaden × (1 − schutz × wirkung_max)", unverwundbar <= roundi(t_ohne * maxf(0.0, 1.0 - float(stein["schutz"]) * float(kt["wirkung_max"]))) + SCHLAEGE, true)

	# 7. Bezug (Chefwort 187, Chef 17.12., 15:06 „4 ja“: Morwen verkauft beide): im Vorrat bei Morwen, Kauf zum Katalogpreis
	Sprache.lade()
	var morwen: Array = Katalog.laden("Morwen")
	var laden := Laden.new(morwen, true)
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", Zustand.new().neue_uid)
	for id in [STEIN, BERS]:
		pruefe("%s bei Morwen im Vorrat" % id, morwen.has(id), true)
		pruefe("%s nicht bei Thessa oder Osric" % id, Katalog.laden("Thessa").has(id) or Katalog.laden("Osric").has(id), false)
		var preis: int = Laden.kaufpreis(hw, id)
		pruefe("%s hat einen Preis" % id, Katalog.preis(id) > 0 and preis > 0, true)
		var z := Zustand.new()
		z.gold = preis - 1
		laden.kaufe(z, hw, id)
		pruefe("%s: ein Gold zu wenig, kein Kauf" % id, [z.anzahl(id), z.gold], [0, preis - 1])
		z.gold = preis
		laden.kaufe(z, hw, id)
		pruefe("%s: gekauft, Gold weg, Trank in der Tasche" % id, [z.anzahl(id), z.gold], [1, 0])

	print("TRAENKE23C %d Fehler" % f)
	quit(f)
