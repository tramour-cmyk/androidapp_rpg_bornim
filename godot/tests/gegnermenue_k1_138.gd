extends SceneTree
# K1-138 (Chef 01.01., 👍 454514489, 454514491): Menü am Gegner. Teil 1: die gezeigte Schadensspanne gegen echte Treffer über viele
# Saaten; Teil 2 echter Kampfort mit echten Tipps: Kreise, Zeile, gesperrt mit Grund, Pfeilwechsel und Schuss in einem Plan, Rand.
# K1-166: das Angriffsmenü steht beim Ziel, das am Helden bei ihm (Chef 02.01.); kein „kommst nicht heran“ gegen den eigenen Plan; der
# Wachschuss nennt die neue Pfeilart; nach dem Kampf keine Kerbzeichen; die Ansagen im Bild sind die, die gelten.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/gegnermenue_k1_138.gd -> „GEGNERMENUE_K1_138 0 Fehler“

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const HOLZ := "arrow_wood"
const STAHL := "arrow_steel"
const BRAND := "arrow_fire"
const ALLE := ["Z_FUNKEN", "Z_ARKAN", "Z_STRAHLEN", "Z_FAECHER", "Z_GLUT", "Z_GLEISS"]
const SAATEN := 250     # am 01.01. mit 500 grün; 250 halten den Vorflug unter seinen 120 s

var fehler := 0
var tab: Dictionary
var skills := {}
var monsters := {}
var kf: Variant
var ui: Variant
var kb: Variant


func _initialize() -> void:
	_lauf.call_deferred()


func ok(bed: bool, was: String) -> void:
	if not bed:
		fehler += 1
	print("%s %s" % ["gut:" if bed else "FEHLER", was])


func _stueck(base: String) -> Dictionary:
	return {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}


func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills: skills[s.id] = s
	for mo: Dictionary in tab.monsters: monsters[mo.id] = mo
	if not Kerbe.new(null).has_method("spanne"):
		ok(false, "kerbe.gd spanne fehlt: keine Schadensspanne")
	else:
		_spannen()
		_wechsel_regeln()
	await _zauberer()
	await _bogen()
	await _gefaehrte()
	await _am_ziel()
	await _nicht_heran()
	await _wachschuss()
	await _zu_ende()
	print("GEGNERMENUE_K1_138 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


# ---------------------------------------------------------------- 1. Spanne gegen echte Treffer

## Kampf allein mit Regeln: [x] herkunft, waffe, gegner, tun, stufe, pfeil, schwach, trank, satt, naechster, kennt
func _regelkampf(x: Dictionary, saat: int) -> Mars:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", x.herkunft)
	bh.anlegen(_stueck(x.waffe))
	var sheet: Dictionary = Aufruf.blatt(bh, null)
	sheet.brs = bh.kampfblatt(int(x.get("stufe", 4)), bh.getragen(), {"Bogen": 60, "Evokation": 40, "Heilmagie": 30, "Einhänder": 45})
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, null, skills)
	if x.has("pfeil"):
		held.pfeile = {HOLZ: 9, STAHL: 9, BRAND: 9}
		held.pfeil = x.pfeil
	var g := Mars.monster_fighter("g0", Vector2i(0, 0), (monsters[x.gegner] as Dictionary).duplicate(true), 1)
	var m := Mars.new([held], [g], tab, Wuerfel.new(saat * 2 + 1), Wuerfel.new(saat * 2 + 2), 0, true)
	m.kerbe = true
	m.start(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	for f: Variant in [held, g]:
		f.max_hp = 9999
		f.hp = 9999
	held.max_sp = 99
	held.sp = 99
	held.zauber = ALLE.duplicate()
	if x.has("verstand"):
		held.b = held.b.duplicate(true)
		held.b.werte.verstand = x.verstand
	if x.has("ruestung"):
		g.b = g.b.duplicate(true)
		g.b.ruestung = x.ruestung
	if x.get("schwach", false):
		m._inflict(held, "WEAK", 9)
	held.naechster_schaden = float(x.get("naechster", 1.0))
	if x.get("kennt", false):
		for typ: String in (g.b.get("schwaeche", {}) as Dictionary): m.schwaeche_gesagt[m.art_of(g.monster) + "|" + typ] = true
	held.gl.kerben = 3
	held.gl.marken = [Kerbe.M_FREI, Kerbe.M_FREI, Kerbe.M_FREI]
	return m


func _treffer(name: String, x: Dictionary) -> void:
	var gezeigt := []
	var echt := []
	var aussen := []
	for saat in SAATEN:
		var m := _regelkampf(x, saat)
		var h := m.lead()
		var g: Variant = m.by_id("g0")
		var p := {"tun": x.tun, "ziel": "g0", "haltung": Kerbe.WEHR, "vertiefen": int(x.get("vertiefen", 0))}
		var n := int(m.gk.rechnung(h, p)["vertiefen"])     # wie die Zeile: was der Weg übrig lässt
		var s: Array = m.gk.spanne(h, g, x.tun, n)
		if gezeigt.is_empty():
			gezeigt = s
		if s != gezeigt:
			ok(false, "%s: die Spanne hängt an der Saat (%s, %s)" % [name, s, gezeigt])
			return
		for e: Dictionary in m.act(["KERBE", p]):
			if e.actor != "hero" or e.target != "g0" or not e.roll is Array:
				continue
			if not e.roll[4] or e.roll[7]:     # daneben oder kritisch
				if x.tun != "Z_STRAHLEN":
					break
				continue
			echt.append(int(e.damage))
			if int(e.damage) < int(s[0]) or int(e.damage) > int(s[1]):
				aussen.append(e.damage)
			if x.tun != "Z_STRAHLEN":     # danach kommen nur noch Antworten auf die Gegner
				break
	if echt.is_empty():
		ok(false, "%s: kein Treffer" % name)
		return
	var luft := 1 + int((gezeigt[1] - gezeigt[0]) * 0.1)
	var held_schwaecher: bool = x.get("glueck", false)     # der Glückstreffer (1 %) hebt das obere Ende, darum dort seltener erreicht
	ok(aussen.is_empty() and echt.min() <= gezeigt[0] + luft and (echt.max() >= gezeigt[1] - luft or held_schwaecher),
			"%s: gezeigt %d–%d, %d Treffer von %d bis %d%s" % [name, gezeigt[0], gezeigt[1], echt.size(), echt.min(), echt.max(), ", außerhalb %s" % [aussen.slice(0, 5)] if not aussen.is_empty() else ""])


func _spannen() -> void:
	var nah := {"herkunft": "Wachsoldat", "waffe": "longsword", "gegner": "wolf", "tun": Kerbe.WAFFE}
	var bogen := {"herkunft": "Jägerkind", "waffe": "shortbow", "gegner": "wolf", "tun": Kerbe.WAFFE, "pfeil": HOLZ}
	var zau := {"herkunft": "Zauberlehrling", "waffe": "quarterstaff", "gegner": "wolf", "tun": "Z_FUNKEN"}
	_treffer("Nahkampf", nah)
	_treffer("Nahkampf, zwei Kerben vertieft", nah.merged({"vertiefen": 2}))
	_treffer("Nahkampf, geschwächt", nah.merged({"schwach": true}))
	_treffer("Nahkampf, Rüstung 6", nah.merged({"ruestung": 6}))
	_treffer("Nahkampf, Rüstung 60 fängt alles", nah.merged({"ruestung": 60}))
	_treffer("Nahkampf nach der Finte", nah.merged({"naechster": 1.5}))
	_treffer("Nahkampf, Stufe 1 gegen Stärkeren", nah.merged({"stufe": 1, "gegner": "giant_spider", "glueck": true}))
	for p: String in [HOLZ, STAHL, BRAND]:
		_treffer("Bogen, %s" % p, bogen.merged({"pfeil": p}, true))
		_treffer("Bogen, %s, Rüstung 6" % p, bogen.merged({"pfeil": p, "ruestung": 6}, true))
	_treffer("Bogen, vertieft und geschwächt", bogen.merged({"vertiefen": 1, "schwach": true}))
	for z: String in ALLE:
		_treffer(z, zau.merged({"tun": z}, true))
		_treffer(z + ", geschwächt, Rüstung 6", zau.merged({"tun": z, "schwach": true, "ruestung": 6}, true))
	_treffer("Funkenpfeil, zwei Kerben vertieft", zau.merged({"vertiefen": 2}))
	for h: String in ["H_WUCHT", "H_SCHAEDEL", "H_GRIFF", "H_DURCH", "H_ABSTAND"]:
		_treffer(h, nah.merged({"tun": h, "ruestung": 6}, true))

	# Schwäche: erst bekannt in der Zahl (Chef 01.01., 19:53)
	var art := ""
	for id: String in monsters:
		if float((Brs.monster(id).get("schwaeche", {}) as Dictionary).get("feuer", 1.0)) > 1.0:
			art = id
			break
	var fall := zau.merged({"gegner": art, "verstand": 3}, true)     # unter „wissen_verstand_ab“: er sieht Schwächen nicht von selbst
	_treffer("Funkenpfeil gegen %s, Schwäche bekannt" % art, fall.merged({"kennt": true}))
	var m := _regelkampf(fall, 1)
	var m2 := _regelkampf(fall.merged({"kennt": true}), 1)
	var ohne: Array = m.gk.spanne(m.lead(), m.by_id("g0"), "Z_FUNKEN")
	var mit: Array = m2.gk.spanne(m2.lead(), m2.by_id("g0"), "Z_FUNKEN")
	m.by_id("g0").b = m.by_id("g0").b.duplicate(true)
	m.by_id("g0").b.schwaeche = {}
	ok(not m.kennt_schwaechen() and ohne == m.gk.spanne(m.lead(), m.by_id("g0"), "Z_FUNKEN") and int(mit[1]) > int(ohne[1]), "unbekannte Schwäche bleibt aus der Zahl (%s), bekannt zählt sie (%s)" % [ohne, mit])
	Brs.letzter_streif = true
	Brs.letzter_abgefangen = true
	var vor: Array = [m.lead().pfeile, m.lead().naechster_schaden, m.lead().sp, m.schwaeche_gesagt.size()]
	m.gk.spanne(m.lead(), m.by_id("g0"), Kerbe.WAFFE)
	ok(Brs.letzter_streif and Brs.letzter_abgefangen and vor == [m.lead().pfeile, m.lead().naechster_schaden, m.lead().sp, m.schwaeche_gesagt.size()], "die Anzeige ändert nichts")
	Brs.letzter_streif = false
	Brs.letzter_abgefangen = false


func _wechsel_regeln() -> void:
	var x := {"herkunft": "Jägerkind", "waffe": "shortbow", "gegner": "wolf", "tun": Kerbe.WAFFE, "pfeil": HOLZ}
	var p := {"tun": Kerbe.WAFFE, "ziel": "g0", "haltung": Kerbe.WEHR, "pfeil_vor": BRAND}
	var m := _regelkampf(x, 3)
	var h := m.lead()
	var r: Dictionary = m.gk.rechnung(h, p)
	ok(r.reicht and r.wechsel == 1 and r.tun == 1 and r.halt == 1 and int(h.gl.kerben) == 3 and h.pfeil == HOLZ, "Wechsel und Schuss kosten zusammen zwei Kerben, gerechnet ist nichts getan")
	m.act(["KERBE", p])
	ok(h.pfeile == {HOLZ: 9, STAHL: 9, BRAND: 8} and h.pfeil == BRAND, "ausgeführt: gewechselt und mit der neuen Art geschossen (%s)" % h.pfeile)
	m = _regelkampf(x, 3)
	h = m.lead()
	h.gl.kerben = 1
	r = m.gk.rechnung(h, p)
	ok(not r.reicht and r.wechsel == 1 and r.tun == 0, "eine Kerbe reicht nicht für beides")
	h.gl.kerben = 2
	p["vertiefen"] = 2
	r = m.gk.rechnung(h, p)
	ok(r.reicht and r.vertiefen == 0 and r.halt == 0, "mit zwei Kerben bleibt nichts zum Vertiefen")


# ---------------------------------------------------------------- 2. Bedienung

func _warte(k: int) -> void:
	for i in k:
		await process_frame
		if kf != null and is_instance_valid(kf) and kf.ring_open:
			kf._answer_ring(Mars.GOOD)


func _starte(foe: String, held: String, begleiter: String, lage: Dictionary, merc_selbst := false) -> Variant:
	root.size = Vector2i(540, 1170)
	var h: Variant = Testmodus.probeheld(held, 6)
	var s: Variant = Testmodus.probeheld(begleiter, 6)
	(h if held == "Zauberlehrling" else s).geuebt["Evokation"] = 30
	lage["flaggen"] = {Mars.GESEHEN_RING: true}
	var a: Variant = Aufruf.new()
	root.add_child(a)
	a.starte(foe, h, s, "hoehle", "tag", 2, -1, -1, 7, Callable(), lage)
	kf = a.kampf
	await _warte(4)
	ui = kf.ui
	kb = ui.kerbe
	ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / 30.0)
	_sprache(0)
	for x: Variant in kf.mars.fighters():
		x.max_hp = 900
		x.hp = 900
	kf.mars.find("merc").auto = not merc_selbst
	if kf.tor != "": kf.tor_wahl(false)
	return a


func _sprache(l: int) -> void:
	ui.lang = l
	kf.mars.lang = l
	ui.refresh()


func _ende(a: Variant) -> void:
	kf.queue_free()     # der Kampfort hängt an der Wurzel: sonst zeichnet und hört er unter dem nächsten weiter
	kf = null
	a.queue_free()
	for i in 5: await process_frame


func _wahl(wer := "hero") -> Variant:
	for i in 2400:
		await _warte(1)
		var f: Variant = kb.waehlender()
		if f != null and not kf.busy and kf.beats.is_empty() and not kf.verhuellt:
			if f.id == wer:
				ui.tip_schliessen()
				return f
			kf.order(["wait"])
	ok(false, "keine Wahl für %s" % wer)
	return null


func _tippe(p: Vector2) -> void:
	for an: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = p
		ev.pressed = an
		ui._scene_input(ev)
		await _warte(3)


func _gegner(g: Variant) -> void:
	await _tippe(kb._mitte_mass(g)[0])


func _kreis(tun: String) -> void:
	if not kb.gegner_rects.has(tun):
		ok(false, "kein Kreis %s (%s)" % [tun, kb.gegner_rects.keys()])
		return
	await _tippe((kb.gegner_rects[tun] as Rect2).get_center())


func _knopf(anfang: String) -> Button:
	for b: Button in ui.orders.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion() and not b.has_meta("kerbfeld") and b.text.to_upper().begins_with(anfang.to_upper()): return b
	return null


func _druecke(anfang: String) -> void:
	var b := _knopf(anfang)
	if b == null or b.disabled:
		ok(false, "Knopf „%s“ fehlt oder ist grau" % anfang)
		return
	b.pressed.emit()
	await _warte(3)


func _felder() -> Array:
	return kb.felder(kb.waehlender()).map(func(e: Array) -> String: return kb.feld_wort(e))


func _zeile() -> Array:
	return kb.gegner_zeile().map(func(t: Array) -> String: return str(t[0]))


## die Kreise: groß genug, im freien Bild, keiner auf einem anderen oder auf einem Schalter. K1-166, Chef 02.01., 21:00: „das, was verdeckt
## wird, ist ja kein Problem. Ich kann es ja jederzeit ausblenden, das Kontextmenü.“ Darum zählen Ansage, Balken und Gegner hier nicht
## mehr; dafür prüft _am_ziel, dass das Menü beim Ziel steht
func _lage_pruefen(wo: String, n: int) -> void:
	var auf := []
	var dp: float = ui.dp
	var bild: Vector2 = root.get_visible_rect().size
	var rs: Array = kb.gegner_rects.values()
	var sperren: Array = [ui.karte_rect, ui.tempo_rect, ui.dice_rect, ui.hilfe_rect].filter(func(q: Rect2) -> bool: return q.has_area())
	if ui.schnell_knopf.is_visible_in_tree(): sperren.append(ui.schnell_knopf.get_global_rect())
	for i in rs.size():
		var q: Rect2 = rs[i]
		var c := q.get_center()
		if q.size.x < 48 * dp or q.size.y < 48 * dp: auf.append("zu klein")
		if c.x < 24 * dp or c.x > bild.x - 24 * dp or c.y - 24 * dp < ui.turns_bottom or c.y + 24 * dp > bild.y - ui.panel_height(): auf.append("%s außerhalb" % q)
		for j in i:
			if c.distance_to((rs[j] as Rect2).get_center()) < 48 * dp: auf.append("%d auf %d" % [i, j])
		for s: Rect2 in sperren:
			if c.distance_to(c.clamp(s.position, s.end)) < 24 * dp: auf.append("%d auf %s" % [i, s])
	ok(rs.size() == n and auf.is_empty(), "%s: %d Kreise frei und antippbar %s" % [wo, rs.size(), auf])


func _zauberer() -> void:
	var a: Variant = await _starte("SPINNE2", "Zauberlehrling", "Wachsoldat", {"platz": "gang"})
	var f: Variant = await _wahl()
	if f == null or not "gegner_rects" in kb:
		ok(false, "kein Menü am Gegner")
		await _ende(a)
		return
	await _warte(60)
	var g: Variant = kf.mars.by_id("great_spider")
	await _gegner(g)
	ok(String(kb.vs.plan.get("tun", "")) == Kerbe.WAFFE and kb.vs.marke == g.id, "der erste Tipp bleibt der Waffenschlag")
	_lage_pruefen("Zauberer", 1 + f.zauber.filter(func(s: String) -> bool: return Mars.ziel_von(s) in ["FOE", "ROW"]).size())
	var s: Array = kf.mars.gk.spanne(f, g, Kerbe.WAFFE)
	ok(_zeile()[0] == "Schlag" and "%d–%d Schaden" % s in _zeile() and "Weg" in _zeile() and not kb.vs.kosten_rect.has_area(), "Zeile des Schlags mit Weg, kein Schild am Ziel (%s)" % [_zeile()])
	var orte: Dictionary = kb.gegner_rects.duplicate()
	await _kreis("Z_FUNKEN")
	s = kf.mars.gk.spanne(f, g, "Z_FUNKEN")
	ok(kb.vs.plan.get("order", []) == ["use", "Z_FUNKEN", g.id] and _felder()[0] == "Funkenpfeil" and _zeile() == ["Funkenpfeil", "%d %%" % kb.vs.r.aussicht[0].chancen[0], "%d–%d Schaden" % s, "1", "4 Mana"],
			"Funkenpfeil gewählt: Chance, Schaden, Kerbe, Mana (%s)" % [_zeile()])
	ok(kb.gegner_rects == orte, "der Bogen bleibt beim Wählen stehen")
	await _kreis("Z_STRAHLEN")
	ok("2" in _zeile() or "1" in _zeile() and _zeile().any(func(t: String) -> bool: return t.begins_with("3 × ") and t.ends_with("Schaden")), "Glutstrahlen: drei Strahlen (%s)" % [_zeile()])
	await _kreis("Z_FAECHER")
	ok(kb.vs.r.aussicht.size() < 2 or kb.vs.kosten_rect.has_area() and kb.gegner_rects.values().all(func(q: Rect2) -> bool: return not q.grow(-3).intersects(kb.vs.kosten_rect)), "Flammenfächer: das Schild mit allen Zielen weicht den Kreisen aus")
	await _kreis(Kerbe.WAFFE)
	ok(String(kb.vs.plan.get("tun", "")) == Kerbe.WAFFE, "zurück zum Schlag")

	f.sp = 5     # gesperrt
	kf.shown.sp[f.id] = 5
	await _warte(3)
	var plan: Dictionary = kb.vs.plan.duplicate(true)
	await _kreis("Z_STRAHLEN")
	ok(kb.vs.plan == plan and kb.gegner_warum() == "Glutstrahlen: Nicht genug Mana.", "gesperrt: der Plan bleibt, der Grund steht da (%s)" % kb.gegner_warum())
	_sprache(1)
	ok(kb.gegner_warum() == "Ember Rays: Not enough mana.", "englisch: %s" % kb.gegner_warum())
	await _kreis("Z_FUNKEN")
	ok(kb.gegner_warum() == "" and _zeile()[0] == "Spark Bolt" and _zeile()[2].ends_with(" damage") and _zeile()[-1] == "4 Mana", "englische Zeile (%s)" % [_zeile()])
	_sprache(0)
	await _druecke("Abbrechen")
	ok(kb.gegner_rects.is_empty() and _zeile().is_empty(), "Abbrechen: Menü und Zeile fort")

	f.sp = f.max_sp
	f.zauber = ALLE.duplicate()     # mehr als fünf Zeichen, jeder Gegner, kleine Höhe, große Schrift
	for hoch: int in [1170, 960]:
		root.size = Vector2i(540, hoch)
		for fak: float in [1.0, 1.3]:
			Stil.schriftfaktor = fak
			for l: int in [0, 1]:
				_sprache(l)
				for x: Variant in kf.mars.gk.gegner():
					await _warte(10)
					await _gegner(x)
					_lage_pruefen("%d hoch, Schrift %.1f, %s, %s" % [hoch, fak, ["de", "en"][l], x.id], 7)
					for tun: String in ["Z_STRAHLEN", "Z_FAECHER", Kerbe.WAFFE]:
						await _kreis(tun)
						var reihen: Array = kb._reihen(kb.gegner_zeile(), ui.log_area.size.x, ui.sp(15))
						var breit: float = reihen.map(func(z: Array) -> float: return z.reduce(func(w: float, t: Array) -> float: return w + kb._teil_breit(t, ui.sp(15)) + 7 * ui.dp, -7.0 * ui.dp)).max()
						if reihen.size() > 3 or breit > ui.log_area.size.x or ui.log_area.size.y < (maxi(2, reihen.size())) * kb.ZEILE_DP * ui.dp:
							ok(false, "Zeile passt nicht: %d Reihen, %.0f von %s" % [reihen.size(), breit, ui.log_area.size])
					kb.abbrechen(f)
	Stil.schriftfaktor = 1.0
	await _ende(a)


func _bogen() -> void:
	ok(Pfeile.w().get("probekampf", {}).size() >= 3, "werte.json: der Probekampf hat mehrere Pfeilarten")
	var a: Variant = await _starte("SCOUT", "Jägerkind", "Wachsoldat", {"platz": "halle", "pfeile": {HOLZ: 14, STAHL: 6, BRAND: 5}, "pfeil": HOLZ})
	var f: Variant = await _wahl()
	if f == null or not "gegner_rects" in kb:
		await _ende(a)
		return
	var g: Variant = kf.mars.gk.gegner()[0]
	await _gegner(g)
	_lage_pruefen("Bogen", 1)
	ok(_zeile().slice(0, 2) == ["Schuss", "Holzpfeil"] and _knopf("Angriff").text == "ANGRIFF ×14" and kb.schuss_zahl(f) == 14, "Schuss mit Art; Knopf und Menü zeigen dieselbe Zahl (%s)" % [_zeile()])
	await _druecke("Abbrechen")

	await _druecke("Wechsel")     # der Wechsel verfällt nicht beim Tipp auf den Gegner
	await _druecke("Brandpfeil")
	await _gegner(g)
	ok(_felder() == ["Wechsel", "Schuss ×5", "Wehr"] or _felder().slice(0, 2) == ["Wechsel", "Schuss ×5"], "Wechsel und Schuss stehen zusammen im Plan (%s)" % [_felder()])
	ok("Brandpfeil" in _zeile() and "%d–%d Schaden" % kf.mars.gk.spanne(f, g, Kerbe.WAFFE, 0, BRAND) in _zeile() and "Wechsel" in _zeile() and _knopf("Angriff").text == "ANGRIFF ×5", "Zeile und Knopf mit der neuen Art (%s)" % [_zeile()])
	await _druecke("Abbrechen")
	ok(f.pfeilart() == HOLZ and int(f.gl.kerben) == 3 and _knopf("Angriff").text == "ANGRIFF ×14", "Abbrechen nimmt beides zurück")
	await _gegner(g)
	ok(_felder()[0] == "Schuss ×14", "danach schießt er wieder den eingelegten Pfeil (%s)" % [_felder()])
	await _druecke("Abbrechen")

	var kerben := int(f.gl.kerben)
	f.gl.kerben = 1
	ui.refresh()
	await _druecke("Wechsel")
	await _druecke("Brandpfeil")
	await _gegner(g)
	ok(_felder() == ["Wechsel"] and not kb.vs.reicht() and _knopf("Bestätigen").disabled and kb.gegner_warum() == "reicht nicht", "eine Kerbe: der Grund steht da, der Wechsel bleibt (%s, %s)" % [_felder(), kb.gegner_warum()])
	await _druecke("Abbrechen")
	f.gl.kerben = kerben
	ui.refresh()

	await _druecke("Wechsel")
	await _druecke("Brandpfeil")
	await _gegner(g)
	await _druecke("Bestätigen")
	var gesehen := {}
	for i in 400:
		if not kf.busy: break
		gesehen[str(ui.orders.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.has_meta("kerbfeld") and not b.is_queued_for_deletion()).map(func(b: Button) -> String: return b.text))] = true
		await _warte(1)
	ok(gesehen.keys().all(func(t: String) -> bool: return t.begins_with("[\"Wechsel\", \"Schuss") or not t.contains("Schuss")), "beim Abspielen bleiben Wechsel und Schuss stehen (%s)" % [gesehen.keys()])
	f = await _wahl()
	ok(f != null and f.pfeilart() == BRAND and int(f.verschossen.get(BRAND, 0)) >= 1 and int(f.verschossen.get(HOLZ, 0)) == 0, "ein „Bestätigen“ führt beides aus (%s)" % [f.verschossen if f != null else {}])
	await _ende(a)


func _gefaehrte() -> void:
	var a: Variant = await _starte("SPINNE2", "Wachsoldat", "Zauberlehrling", {"platz": "gang"}, true)
	var f: Variant = await _wahl("merc")
	if f == null or not "gegner_rects" in kb:
		await _ende(a)
		return
	await _warte(30)
	var g: Variant = kf.mars.gk.gegner()[0]
	await _gegner(g)
	_lage_pruefen("Gefährte", 1 + f.zauber.filter(func(s: String) -> bool: return Mars.ziel_von(s) in ["FOE", "ROW"]).size())
	await _kreis("Z_FUNKEN")
	ok(kb.vs.plan.get("order", []) == ["use", "Z_FUNKEN", g.id] and _zeile()[0] == "Funkenpfeil", "der Gefährte zaubert aus dem Menü (%s)" % [_zeile()])
	var mana: int = f.sp
	await _druecke("Bestätigen")
	await _warte(10)
	ok(f.sp == mana - 4, "bestätigt: 4 Mana weg")
	await _ende(a)


# ---------------------------------------------------------------- 3. K1-166

## jeder Kreis näher am Ziel als am Helden und höchstens so weit weg, wie der Bogen reicht; [luft]: so weit wandert das Bild, bevor er neu sucht
func _nah_am_ziel(wo: String, f: Variant, g: Variant) -> bool:
	var dp: float = ui.dp
	var luft := 14.0 * dp
	var bild := Rect2(0, 0, root.get_visible_rect().size.x, root.get_visible_rect().size.y - ui.panel_height())
	var ziel: Vector2 = (kb._mitte_mass(g)[0] as Vector2).clamp(bild.position, bild.end)
	var held: Vector2 = kb._mitte_mass(f)[0]
	var auf := []
	var rs: Array = kb.gegner_rects.values()
	if rs.is_empty(): auf.append("kein Menü")
	for i in rs.size():
		var c: Vector2 = (rs[i] as Rect2).get_center()
		if c.distance_to(held) + luft < c.distance_to(ziel): auf.append("Kreis %d beim Helden (%d dp, Ziel %d dp, die beiden %d dp auseinander)" % [i, c.distance_to(held) / dp, c.distance_to(ziel) / dp, held.distance_to(ziel) / dp])
		if c.distance_to(ziel) > 250.0 * dp: auf.append("Kreis %d weit weg (%d dp)" % [i, c.distance_to(ziel) / dp])
		if not bild.grow(-23 * dp).has_point(c): auf.append("Kreis %d außerhalb" % i)
		for j in i:
			if c.distance_to((rs[j] as Rect2).get_center()) < 48 * dp: auf.append("%d auf %d" % [i, j])
	if not auf.is_empty(): ok(false, "%s: %s" % [wo, auf])
	return auf.is_empty()


## die Ansagen, die das Bild zeigt, sind die, nach denen die Gegner handeln
func _ansagen_gleich() -> bool:
	return kf.mars.intents.keys().all(func(id: String) -> bool: return kf.shown.intents.has(id) and kf.shown.intents[id][0].name == kf.mars.intents[id][0].name)


func _am_ziel() -> void:
	var n := 0
	var gut := 0
	var held_gut := 0
	var held_n := 0
	var veraltet := []
	for lage: Array in [["GOBLINS", "Zauberlehrling", "Wachsoldat", "halle", 3], ["WOLVES", "Zauberlehrling", "Wachsoldat", "gang", 2], ["RUDEL", "Wachsoldat", "Zauberlehrling", "halle", 1],
			["GRAK", "Zauberlehrling", "Wachsoldat", "halle", 1], ["SCOUTS", "Jägerkind", "Wachsoldat", "gang", 1]]     # Spinnen: _zauberer:
		var a: Variant = await _starte(lage[0], lage[1], lage[2], {"platz": lage[3]})
		for runde: int in lage[4]:     # Gegner, Held, Gefährte, Platz, Züge
			var f: Variant = await _wahl()
			if f == null: break
			if not _ansagen_gleich(): veraltet.append("%s Zug %d" % [lage[0], runde + 1])
			if lage[1] == "Zauberlehrling": f.zauber = ALLE.duplicate()
			await _warte(25)
			for dreh: float in [0.0, 60.0, -60.0]:     # gedreht und wieder zurück
				if dreh != 0.0:
					kf.kamera_drehen(dreh)
					await _warte(8)
				for g: Variant in kf.mars.gk.gegner().filter(func(x: Variant) -> bool: return x.standing()):
					kb.vs.tipp(f, kb.plan(f, g.id), g.id)     # wie der Tipp auf ihn; steht ein anderer davor, träfe der Finger den
					await _warte(6)
					n += 1
					if _nah_am_ziel("%s, %s, Zug %d, gedreht %d, %s" % [lage[0], lage[1], runde + 1, dreh, g.id], f, g): gut += 1
					kb.abbrechen(f)
					await _warte(2)
					if not kb.gegner_rects.is_empty(): ok(false, "nach „Abbrechen“ steht das Menü noch da")
			await _warte(6)
			kb.offen = true     # die Reaktionen bleiben beim Helden
			ui.refresh()
			await _warte(4)
			held_n += 1
			var m0: Array = kb._mitte_mass(f)
			if kb.gegner_rects.is_empty() and not kb.symbol_rects.is_empty() and kb.symbol_rects.values().all(func(q: Rect2) -> bool: return q.get_center().distance_to(m0[0]) < 200.0 * ui.dp): held_gut += 1
			kb.offen = false
			ui.refresh()
			await _warte(2)
			kf.order(["wait"])
			await _warte(2)
		await _ende(a)
	ok(n >= 50 and gut == n, "das Angriffsmenü steht beim Ziel, nicht beim Helden (%d von %d Lagen)" % [gut, n])
	ok(held_n >= 8 and held_gut == held_n, "die Reaktionen stehen beim Helden (%d von %d)" % [held_gut, held_n])
	ok(veraltet.is_empty(), "die Ansagen im Bild sind die geltenden %s" % [veraltet])


## mit echten Tipps: Gegner, daneben, Held
func _handgriffe(f: Variant, g: Variant) -> void:
	await _gegner(g)
	ok(not kb.gegner_rects.is_empty() and kb.symbol_rects.is_empty(), "Tipp auf den Gegner: Menü am Gegner")
	await _druecke("Abbrechen")
	ok(kb.gegner_rects.is_empty() and not kb.vs.steht(), "„Abbrechen“ blendet es aus, alle Schilder sind frei")
	await _gegner(g)
	var sr: Rect2 = kf.scene_rect()
	var frei := sr.position + sr.size * Vector2(0.5, 0.8)     # Boden neben allen Figuren
	await _tippe(frei)
	ok(kb.gegner_rects.is_empty(), "ein Tipp daneben auf den Boden blendet es aus")
	kb.abbrechen(f)
	await _warte(2)
	await _tippe(kb._mitte_mass(f)[0])
	ok(not kb.symbol_rects.is_empty() and kb.gegner_rects.is_empty(), "Tipp auf den Helden: Reaktionen am Helden")
	await _tippe(kb._mitte_mass(f)[0])


## der Satz „… ist hinter …, du kommst nicht heran.“ steht nur da, wenn der Plan es wirklich nicht schafft
func _nicht_heran() -> void:
	var a: Variant = await _starte("GOBLINS", "Wachsoldat", "Wachsoldat", {"platz": "halle"})
	var f: Variant = await _wahl()
	if f == null:
		await _ende(a)
		return
	await _warte(40)
	await _handgriffe(f, kf.mars.gk.gegner()[0])
	var satz := String(kb.text("nicht_heran")).split("}")[-1].strip_edges()
	var heran := 0
	var falsch := []
	for runde in 3:
		for g: Variant in kf.mars.gk.gegner().filter(func(x: Variant) -> bool: return x.standing()):
			ui.log_line("-")
			kb.vs.leeren()
			await _gegner(g)
			if kb.vs.marke != g.id or kf.mars.targets(f).has(g): continue
			var da := str(ui.lines[-1]).contains(satz)
			var schafft: bool = int(kb.vs.r.get("tun", 0)) > 0 or bool(kb.vs.r.get("zu_nah", false))
			if schafft: heran += 1
			if da and schafft: falsch.append(g.id)
			kb.abbrechen(f)
		kf.order(["wait"])
		f = await _wahl()
		if f == null: break
		await _warte(20)
	ok(heran > 0 and falsch.is_empty(), "kein „%s“, wenn der Plan heranführt und zuschlägt (%d Lagen) %s" % [satz, heran, falsch])
	await _ende(a)


## der Wachschuss mit dem letzten Holzpfeil sagt wie der Schuss im eigenen Zug, womit es weitergeht
func _wachschuss() -> void:
	var x := {"herkunft": "Jägerkind", "waffe": "shortbow", "gegner": "wolf", "tun": Kerbe.WAFFE, "pfeil": HOLZ}
	var gefunden := false
	var texte := []
	for saat in 40:
		var m := _regelkampf(x, saat)
		var h := m.lead()
		h.pfeile = {HOLZ: 1, STAHL: 9}
		h.zauber = []     # sonst wirkt der Wachschuss einen Zauber
		h.gl.haltung = Kerbe.WACHSCHUSS
		h.gl.bereit = 1
		m._take_log()
		m.gk._wachschuss(h, m.by_id("g0"))
		texte = m._take_log().map(func(e: Dictionary) -> String: return String(e.text))
		if int(h.pfeile.get(HOLZ, 0)) > 0: continue
		gefunden = texte.any(func(t: String) -> bool: return t.contains("mehr. Weiter mit"))
		break
	ok(gefunden, "Wachschuss mit dem letzten Pfeil: „Keine … mehr. Weiter mit …“ (%s)" % [texte])


## nach dem letzten Schlag: keine Kerben, Haltungspfeile und Randmarken mehr, auch nicht an den Gefährten
func _zu_ende() -> void:
	for sieg: bool in [true, false]:
		var a: Variant = await _starte("WOLF2", "Wachsoldat", "Wachsoldat", {"platz": "halle"})
		if await _wahl() == null:
			await _ende(a)
			return
		await _warte(20)
		kf.mars.test_end(sieg)
		for i in 300:
			if not kf.busy and kf.beats.is_empty(): break
			await _warte(1)
		ui.overlay.queue_redraw()
		await _warte(4)
		ok(kb.holz_rects.is_empty() and ui.rand_marken.is_empty(), "%s: keine Kerbzeichen mehr im Bild (%d)" % ["Sieg" if sieg else "Niederlage", kb.holz_rects.size()])
		await _ende(a)
