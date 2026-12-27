# Gift der Riesenspinne (Testbuild 334.7, mars.gd OWN_INTENTS): giant_spider darf nicht in OWN_INTENTS stehen,
# sonst bricht _foe_wounds() vor match "POISON" ab und die Spinne vergiftet zu 0 %.
# Prueft 30+ gelandete Spinnenbisse im Kerbenkampf und 25+ gelandete Giftbisse (I_VENOM) ohne Kerben gegen die
# theoretische Chance aus werte.json ("proben"). Dazu Gift-Ticks am Helden.
# Aufruf: godot --headless --path godot -s res://tests/spinne_gift_test.gd   (Exit 0 = Spinne vergiftet wie erwartet)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Kerbe = preload("res://regeln/kerbe.gd")

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _noop(_e) -> void:
	pass


func _react_none(_t, _i) -> String:
	return Mars.NONE


func _baue(seed_val: int, kerbe_an: bool, start_hp := 500) -> Dictionary:
	var tabellen: Dictionary = Tabellen.lade()
	var dice := Wuerfel.new(seed_val + 1)
	var skills := {}
	for s in tabellen.skills:
		skills[s.id] = s
	var monsters := {}
	for mo in tabellen.monsters:
		monsters[mo.id] = mo
		if Brs.name(String(mo.id)) != "":
			mo.de = Brs.name(String(mo.id))
			mo.en = Brs.name(String(mo.id), 1)
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
	h.name = "Alrik"
	var hb: Dictionary = Aufruf.blatt(h, Aufruf.ersatzwaffe(h))
	var hf: Mars.Fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hb, start_hp, hb.second, skills)
	hf.max_hp = start_hp
	hf.hp = start_hp
	var foes: Array = Aufruf.gegner("SPINNE", monsters, dice)
	Mars.held_unsterblich = false
	Mars.test_kerbe = kerbe_an
	Mars.test_gegnerzug = ""
	Mars.test_ausweichen = false
	var m := Mars.new([hf], foes, tabellen, dice, Wuerfel.new(seed_val + 999), 0, false, "NORMAL")
	m.kerbe = kerbe_an
	if not kerbe_an:
		m.gk = null
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	m.listener = Callable(self, "_noop")
	return {"mars": m, "hero": hf, "foe": foes[0]}


func _erwartete_giftchance(m, hf, fo) -> float:
	var P: Dictionary = m._proben()
	var basis := float(P.get("basis", 50.0))
	var je := float(P.get("je_punkt", 5.0))
	var st_je := float(P.get("je_stufe", 5.0))
	var zaeh := float(hf.b.werte.get("zaehigkeit", 5))
	var geg := float(fo.b.get("wert", P.get("gegner_grundwert", 5)))
	var st_h := float(int(hf.b.stufe))
	var st_g := float(int(fo.b.stufe))
	var abw_chance := clampf((basis + je * (zaeh - geg) + st_je * (st_h - st_g)) / 100.0, 0.05, 0.95)
	return 1.0 - abw_chance


func _reihe(label: String, kerbe_an: bool, ziel_bisse: int) -> Dictionary:
	var landed := 0
	var attempts := 0
	var poisoned := 0
	var resisted := 0
	var ticks := 0
	var erwartet := -1.0
	for s in range(1, 80):
		if landed >= ziel_bisse:
			break
		var ctx := _baue(s * 17, kerbe_an, 500)
		var m = ctx["mars"]
		var hero = ctx["hero"]
		var fo = ctx["foe"]
		if erwartet < 0.0:
			erwartet = _erwartete_giftchance(m, hero, fo)
		m.start(Callable(self, "_react_none"))
		for r in range(1, 25):
			if landed >= ziel_bisse or m.outcome != "ONGOING":
				break
			if kerbe_an:
				m.gk.stelle(fo, Kerbe.NAH, hero)
				fo.gl.plan = {"gross": false, "art": "schlag", "zeigt_gross": false, "ziel": hero.id}
			else:
				m.arena_punkte[hero.id] = Vector2(-1.2, 0.0)
				m.arena_punkte[fo.id] = Vector2(0.0, 0.0)
				if m.current().side == "FOES":
					m.proceed(Callable(self, "_react_none"))
					continue
			var evs: Array = m.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}], Callable(self, "_react_none")) if kerbe_an else m.act(["wait"], Callable(self, "_react_none"))
			for ev in evs:
				if ev.actor == fo.id and ev.target == hero.id and ev.roll != null:
					attempts += 1
					if bool(ev.roll[4]):
						landed += 1
				if String(ev.get("status_id", "")) == "POISON" and String(ev.get("status_art", "")) == "on":
					poisoned += 1
				if ev.target == hero.id and String(ev.get("text", "")).contains("widersteht der Wirkung"):
					resisted += 1
				if ev.target == hero.id and String(ev.get("text", "")).contains("Gift zehrt"):
					ticks += 1
	var quote := float(poisoned) / maxf(1.0, float(landed))
	print("%s: %d Versuche, %d Treffer, %d vergiftet (%.1f %%, erwartet ~%.1f %%), %d widerstanden, %d Ticks" % [
		label, attempts, landed, poisoned, quote * 100.0, erwartet * 100.0, resisted, ticks])
	if landed < 20:
		fehler += 1
		print("FEHLER %s: nur %d gelandete Bisse (mind. 20)" % [label, landed])
	if poisoned <= 0:
		fehler += 1
		print("FEHLER %s: 0 Vergiftungen bei %d Treffern (erwartet ~%.1f %%)" % [label, landed, erwartet * 100.0])
	elif absf(quote - erwartet) > 0.30:
		fehler += 1
		print("FEHLER %s: Vergiftungsquote %.1f %% zu weit weg von %.1f %%" % [label, quote * 100.0, erwartet * 100.0])
	if ticks <= 0:
		fehler += 1
		print("FEHLER %s: keine Gift-Ticks am Helden" % label)
	return {"landed": landed, "poisoned": poisoned, "erwartet": erwartet, "ticks": ticks}


func _lauf() -> void:
	var r1 := _reihe("KERBE_SPINNE", true, 30)
	var r2 := _reihe("ALT_SPINNE", false, 25)
	if Mars.SPIDER in Mars.OWN_INTENTS:
		fehler += 1
		print("FEHLER Mars.SPIDER steht noch in OWN_INTENTS")
	print("SPINNE_GIFT Kerbe=%d/%d Alt=%d/%d %d Fehler" % [
		int(r1["poisoned"]), int(r1["landed"]), int(r2["poisoned"]), int(r2["landed"]), fehler])
	quit(1 if fehler > 0 else 0)
