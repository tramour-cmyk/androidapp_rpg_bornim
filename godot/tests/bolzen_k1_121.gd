extends SceneTree
# K1-121 (Chef 30.12., 18:50 und 18:56: „dass wir die getrennt kaufen und verwalten müssen. Weil ein Pfeil kannst du nicht mit einer
# Armbrust schießen und einen Bolzen nicht mit einem Bogen“): Bolzen sind dieselben fünf Arten wie die Pfeile (regeln/pfeile.gd), nur
# für die Armbrust. Geprüft, ohne Bild; Zahlen aus werte.json „pfeile“ und dem Gegenstandskatalog:
# 1. Daten: fünf Arten, dieselben Faktoren und Preise wie ihr Pfeil, Namen deutsch und englisch, Bild, nicht verkäuflich
# 2. Kampf: die Armbrust verschießt nur Bolzen, der Bogen nur Pfeile; Art leer, alles leer, Zweitwaffe, Fäuste; Wirkung; Gefährte
# 3. beide Waffen zugleich: jede Waffe behält ihre Wahl; Wechsel der Art kostet eine Kerbe; der Autopilot schießt weiter
# 4. nach dem Kampf die Hälfte, Gift und Brand weg; Beute nur mit Armbrust, Pfeile des Spähers unverändert
# 5. Kauf, Obergrenze und Schnitzen je Waffe für sich, mit eigenen Worten
# 6. Spielstand: vor den Pfeilen, mit Pfeilen ohne Bolzen, neu; je einmal nachgetragen; „Nachtwache“ zählt
# 7. Ausrüstungsbild: je Waffe eine Zeile, eigene Wahl, der Schaden folgt; Kampfort: Auswahl, Worte, Probekampf
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/bolzen_k1_121.gd -> „BOLZEN_K1_121 0 Fehler“

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Lohn = preload("res://regeln/lohn.gd")
const PAARE := {"bolt_whittled": "arrow_whittled", "bolt_wood": "arrow_wood", "bolt_steel": "arrow_steel", "bolt_poison": "arrow_poison", "bolt_fire": "arrow_fire"}
const NAMEN := {"bolt_whittled": ["Geschnitzter Bolzen", "Whittled Bolt"], "bolt_wood": ["Holzbolzen", "Wooden Bolt"], "bolt_steel": ["Bolzen mit Stahlspitze", "Steel-Tipped Bolt"],
	"bolt_poison": ["Giftbolzen", "Poison Bolt"], "bolt_fire": ["Brandbolzen", "Flaming Bolt"]}
const ARMBRUST := "light_crossbow"
const BOGEN := "shortbow"
const HOLZ := "bolt_wood"
const STAHL := "bolt_steel"
const GIFT := "bolt_poison"
const BRAND := "bolt_fire"

var fehler := 0
var tab: Dictionary
var skills := {}
var monsters := {}
var kf: Variant


func _initialize() -> void:
	_lauf.call_deferred()


func ok(bed: bool, was: String) -> void:
	if not bed: fehler += 1
	print("%s %s" % ["gut:" if bed else "FEHLER", was])


func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills: skills[s.id] = s
	for mo: Dictionary in tab.monsters: monsters[mo.id] = mo
	_daten()
	if Katalog.hat(HOLZ):     # vor dem Bau bricht der Rest mitten im Lauf ab
		_kampf_regeln()
		_beide()
		_danach()
		_beute()
		_kauf()
		_schnitzen()
		_stand()
		await _ausruestung()
		await _kampfort()
	print("BOLZEN_K1_121 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


func _stueck(base: String) -> Dictionary:
	return {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}


func _kampf(vorrat: Variant, art := "", haupt := ARMBRUST, zweite := "", gegner := "wolf") -> Mars:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	bh.zweite = _stueck(zweite) if zweite != "" else null
	bh.anlegen(_stueck(haupt) if haupt != "crossbow_nightwatch" else Beute.einzel(haupt, 9802, 3))
	var sheet: Dictionary = Aufruf.blatt(bh, bh.zweite)
	sheet.brs = bh.kampfblatt(3, bh.getragen(), {"Bogen": 60, "Armbrust": 60})
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, sheet.second, skills)
	held.pfeile = vorrat.duplicate() if vorrat != null else null
	held.pfeil = art
	var g := Mars.monster_fighter("g0", Vector2i(0, 0), (monsters[gegner] as Dictionary).duplicate(true), 1)
	var m := Mars.new([held], [g], tab, Wuerfel.new(7), Wuerfel.new(8), 0, true)
	m.kerbe = true
	m.start(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	for f: Variant in [held, g]:
		f.max_hp = 9999
		f.hp = 9999
	held.gl.kerben = 3
	held.gl.marken = [Kerbe.M_FREI, Kerbe.M_FREI, Kerbe.M_FREI]
	return m


func _schuss(m: Mars) -> Array:
	return m.act(["KERBE", {"tun": Kerbe.WAFFE, "ziel": "g0", "haltung": Kerbe.WEHR}])


func _worte(l: Array) -> String:
	return " | ".join(l.map(func(e: Variant) -> String: return String(e.text)))


func _daten() -> void:
	for id: String in PAARE:
		var da := Katalog.hat(id) and Pfeile.ist(id)
		ok(da, "%s: im Katalog und in werte.json" % id)
		if not da: continue
		var a: Dictionary = Pfeile.art(id)
		var b: Dictionary = Pfeile.art(PAARE[id])
		ok(["schaden", "ruestung", "zustand", "runden", "zurueck", "buendel"].all(func(k: String) -> bool: return a.get(k) == b.get(k)), "%s: dieselben Faktoren wie %s" % [id, PAARE[id]])
		ok(Katalog.preis(id) == Katalog.preis(PAARE[id]) and Pfeile.buendel(id) == Pfeile.buendel(PAARE[id]), "%s: derselbe Preis, dasselbe Bündel" % id)
		ok(Pfeile.passt(id, "Armbrust") and not Pfeile.passt(id, "Bogen") and not Pfeile.passt(PAARE[id], "Armbrust"), "%s: nur für die Armbrust" % id)
		ok([Pfeile.anzeige(id, 0), Pfeile.anzeige(id, 1)] == NAMEN[id], "%s: „%s“, „%s“" % [id, Pfeile.anzeige(id, 0), Pfeile.anzeige(id, 1)])
		for form: String in ["keine", "mit"]:
			ok(Pfeile.name_form(id, form, 0).contains("olzen") and Pfeile.name_form(id, form, 1).contains("bolts"), "%s: Wortform „%s“" % [id, form])
		ok(not Laden.verkaeuflich(id) and FileAccess.file_exists("res://daten/ding-%s.bild" % id), "%s: nicht verkäuflich, hat ein Bild" % id)


func _kampf_regeln() -> void:
	for waffe: String in [ARMBRUST, "crossbow_nightwatch"]:
		var m := _kampf({HOLZ: 3, STAHL: 2, "arrow_wood": 9}, STAHL, waffe)
		var h := m.lead()
		ok(h.wuerfe() == 5 and h.schuss_zahl() == 2 and h.pfeilart() == STAHL and h.pfeilarten() == [HOLZ, STAHL], "%s: zählt nur die Bolzen (%d)" % [waffe, h.wuerfe()])
		_schuss(m)
		ok(h.pfeile == {HOLZ: 3, STAHL: 1, "arrow_wood": 9} and h.verschossen == {STAHL: 1}, "%s: ein Schuss nimmt einen Bolzen der gewählten Art" % waffe)
	var m := _kampf({"arrow_wood": 9}, "arrow_wood")
	m.leere_ablegen(m.lead())
	ok(m.lead().weapon() == null and m.lead().pfeile == {"arrow_wood": 9}, "nur Pfeile im Köcher: die Armbrust schießt nicht")
	m = _kampf({HOLZ: 9}, HOLZ, BOGEN)
	m.leere_ablegen(m.lead())
	ok(m.lead().weapon() == null and m.lead().pfeile == {HOLZ: 9}, "nur Bolzen im Köcher: der Bogen schießt nicht")

	m = _kampf({GIFT: 1, "bolt_whittled": 1}, GIFT, ARMBRUST, "dagger")
	_schuss(m)
	ok(m.lead().pfeilart() == "bolt_whittled", "Giftbolzen leer: weiter mit geschnitzten")
	ok(_worte(_schuss(m)).contains("Keine Giftbolzen mehr. Weiter mit geschnitzten Bolzen."), "der Wechsel der Art wird gesagt")
	ok(_worte(_schuss(m)).contains("Der Köcher ist leer.") and m.lead().weapon().id == "dagger" and not m.can_draw(m.lead()), "alles leer: die Zweitwaffe, zurück geht es nicht")
	m = _kampf({STAHL: 1, HOLZ: 2}, STAHL)
	m.lang = 1
	_schuss(m)
	ok(_worte(_schuss(m)).contains("Out of steel-tipped bolts. Switching to wooden bolts."), "englisch: bolts")
	m = _kampf({HOLZ: 1}, HOLZ)
	_schuss(m)
	m.leere_ablegen(m.lead())
	ok(m.lead().weapon() == null, "ohne Zweitwaffe bleiben die Fäuste")

	for a: Array in [[GIFT, "POISON"], [BRAND, "BURN"], [HOLZ, ""]]:
		m = _kampf({a[0]: 5}, a[0])
		var g := m.by_id("g0")
		g.b.abwehr = -1000.0
		m.gk.held_schlag(m.lead(), g, Kerbe.WAFFE, 0.0, 1.0, true)
		ok(g.status.size() == (1 if a[1] != "" else 0) and int(g.status.get(a[1], 0)) == int(Pfeile.art(a[0]).get("runden", 0)), "%s: Zustand „%s“" % a)
	var ohne := _treffer(null, "")
	ok(_treffer({HOLZ: 5}, HOLZ) == ohne, "Holzbolzen treffen wie die Armbrust vorher (%d)" % ohne)
	ok(_treffer({"bolt_whittled": 5}, "bolt_whittled") < ohne and ohne < _treffer({STAHL: 5}, STAHL), "geschnitzt schwächer, Stahlspitze härter")
	m = _kampf(null)
	_schuss(m)
	ok(m.lead().wuerfe() == -1 and m.lead().weapon().id.contains("crossbow"), "ohne Köcher (Gefährte, Übungskampf) schießt die Armbrust ohne Zählen")


func _treffer(vorrat: Variant, art: String) -> int:
	var m := _kampf(vorrat, art)
	var g := m.by_id("g0")
	g.b.ruestung = 6.0
	g.b.abwehr = -1000.0
	m.gk.held_schlag(m.lead(), g, Kerbe.WAFFE)
	return 9999 - g.hp


func _beide() -> void:
	var vorrat := {"arrow_wood": 5, "arrow_steel": 5, HOLZ: 5, BRAND: 5}
	var m := _kampf(vorrat, "arrow_steel," + BRAND, BOGEN, ARMBRUST)
	var h := m.lead()
	ok(h.pfeilart() == "arrow_steel" and h.pfeilarten() == ["arrow_wood", "arrow_steel"], "Bogen in der Hand: seine Wahl")
	m.act(["arrow", HOLZ])
	ok(int(h.gl.kerben) == 3 and h.pfeilart() == "arrow_steel", "mit dem Bogen lässt sich kein Bolzen einlegen")
	m.act(["draw"])
	ok(h.pfeilart() == BRAND and h.pfeilarten() == [HOLZ, BRAND] and int(h.gl.kerben) == 3, "Armbrust gezogen: ihre eigene Wahl, kostenlos")
	m.act(["arrow", HOLZ])
	ok(h.pfeilart() == HOLZ and int(h.gl.kerben) == 3 - int(Brs.lade()["kerbe"]["pfeil_wechseln"]), "anderer Bolzen: kostet wie beim Pfeil")
	_schuss(m)
	ok(h.pfeile[HOLZ] == 4 and h.verschossen == {HOLZ: 1}, "geschossen wird der Bolzen")
	h.drawn = false
	ok(h.pfeilart() == "arrow_steel", "zurück am Bogen gilt noch dessen Wahl")
	m = _kampf({"arrow_wood": 2, HOLZ: 1}, "", ARMBRUST, BOGEN)
	_schuss(m)
	m.leere_ablegen(m.lead())
	ok(m.lead().weapon().id == BOGEN and m.lead().wuerfe() == 2, "Bolzen fort: der Held greift zum Bogen")
	m = _kampf({HOLZ: 30, STAHL: 3}, HOLZ)
	m.set_autopilot(true)
	for i in 12:
		if m.outcome == "ONGOING" and m.pilot_next():
			m.proceed(func(_t: Variant, _i: Variant) -> String: return Mars.NONE)
	ok(m.lead().pfeile[HOLZ] < 30 and m.lead().pfeile[STAHL] == 3, "die Automatik schießt Bolzen und wechselt nicht (%s)" % m.lead().pfeile)


func _danach() -> void:
	var z := Zustand.new()
	z.koecher = {"arrow_wood": 10, HOLZ: 10, GIFT: 3, BRAND: 3}
	var v := {"arrow_wood": 3, HOLZ: 5, GIFT: 2, BRAND: 3}
	ok(z.pfeile_abrechnen(v, true) == 5 and z.koecher == {"arrow_wood": 9, HOLZ: 8, GIFT: 1}, "nach dem Sieg die Hälfte, aufgerundet; Gift und Brand sind weg (%s)" % z.koecher)
	ok(z.pfeile_abrechnen({HOLZ: 5}, false) == 0 and z.anzahl(HOLZ) == 3, "ohne Sieg bleiben sie liegen")
	ok(Laden.aufgesammelt(Pfeile.zurueck(v)) == "2 Pfeile aufgesammelt.\n3 Bolzen aufgesammelt.", "aufgesammelt wird je Sorte genannt")
	ok(Laden.aufgesammelt({HOLZ: 1}) == "1 Bolzen aufgesammelt." and Laden.aufgesammelt({"arrow_wood": 1}) == "1 Pfeil aufgesammelt." and Laden.aufgesammelt({}) == "", "Einzahl, und nichts ohne Fund")
	Sprache.setze("en")
	ok(Laden.aufgesammelt({HOLZ: 1, STAHL: 2}) == "3 bolts recovered." and Laden.aufgesammelt({HOLZ: 1}) == "1 bolt recovered.", "englisch")
	Sprache.setze("de")


## Beute aus 200 gewonnenen Kämpfen: Kennung -> Kämpfe, in denen sie dabei war
func _lohn(gegner: String, vorrat: Variant, haupt: String, zweite := "", vorher := Callable()) -> Dictionary:
	var aus := {}
	for i in 200:
		var m := _kampf(vorrat, "", haupt, zweite, gegner)
		if vorher.is_valid(): vorher.call(m)
		m.outcome = "WON"
		m.by_id("g0").hp = 0
		var r: Dictionary = Lohn.reward(m, {}, Wuerfel.new(i))
		for id: String in Pfeile.alle():
			var n: int = r.items.count(id)
			if n == 0: continue
			aus[id] = int(aus.get(id, 0)) + 1
			if aus[id] == 1: ok(n == int(Pfeile.beute(gegner)[id][1]) and r.lines.count("Beute: %s ×%d!" % [Pfeile.anzeige(id, 0), n]) == 1, "%s: „%s ×%d“ in einer Zeile" % [gegner, Pfeile.anzeige(id, 0), n])
	return aus


func _beute() -> void:
	var b: Dictionary = Pfeile.w()["beute"]
	ok(b["goblin_archer"].keys() == ["arrow_wood"], "der Späher trägt nur Pfeile")
	var wer: String = b.keys().filter(func(k: String) -> bool: return b[k].has(HOLZ))[0]
	ok(b[wer][HOLZ] == b["goblin_archer"]["arrow_wood"], "%s: Bolzen mit Chance und Zahl der Pfeile" % wer)
	var n := _lohn(wer, {HOLZ: 5}, ARMBRUST)
	ok(n.keys() == [HOLZ] and absf(n[HOLZ] / 200.0 - float(b[wer][HOLZ][0])) < 0.12, "%s lässt Bolzen da: %s von 200" % [wer, n])
	ok(_lohn(wer, {HOLZ: 5}, BOGEN, ARMBRUST).has(HOLZ), "auch mit der Armbrust als Zweitwaffe")
	ok(_lohn(wer, {}, ARMBRUST, "", func(m: Mars) -> void: m.leere_ablegen(m.lead())).has(HOLZ), "auch wenn die Bolzen ausgegangen sind")
	ok(_lohn(wer, {}, "dagger", ARMBRUST, func(m: Mars) -> void:
		m.lead().drawn = true
		m.leere_ablegen(m.lead())).has(HOLZ), "auch aus der leeren Zweitwaffe")
	ok(_lohn(wer, {HOLZ: 5}, BOGEN).is_empty() and _lohn(wer, null, ARMBRUST).is_empty(), "ohne Armbrust und im Probekampf keine")
	var bogen := _lohn("goblin_archer", {"arrow_wood": 5}, BOGEN)
	ok(bogen.keys() == ["arrow_wood"] and bogen == _lohn("goblin_archer", {HOLZ: 5}, ARMBRUST), "die Pfeile des Spähers hängen nicht an der Waffe (%s)" % bogen)


func _kauf() -> void:
	var hw := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	var waren := Katalog.laden("Thessa")
	for id: String in PAARE:
		ok((id in waren) == (Pfeile.buendel(id) > 1), "%s: %s bei Thessa" % [id, "zu kaufen" if id in waren else "nicht"])
	var laden := Laden.new(waren, false)
	var z := Zustand.new()
	z.gold = 1000
	z.dazu("arrow_wood", 1000)
	ok(laden.kaufe(z, hw, HOLZ, 2) == "Gekauft: Holzbolzen ×%d." % (2 * Pfeile.buendel(HOLZ)) or z.anzahl(HOLZ) == 2 * Pfeile.buendel(HOLZ), "zwei Bündel bei vollen Pfeilen")
	ok(z.gold == 1000 - 2 * Laden.kaufpreis(hw, HOLZ) and z.anzahl("arrow_wood") == Pfeile.hoechstens() and z.taschen.is_empty(), "bezahlt, Pfeile unberührt")
	ok(Laden.koecher_voll(z, "arrow_wood") and not Laden.koecher_voll(z, STAHL), "voll mit Pfeilen heißt nicht voll mit Bolzen")
	z.dazu(STAHL, 1000)
	ok(z.koecher_platz("Armbrust") == 0 and z.anzahl(HOLZ) + z.anzahl(STAHL) == Pfeile.hoechstens(), "dieselbe Obergrenze, für sich gezählt")
	var vor := z.gold
	ok(laden.kaufe(z, hw, GIFT, 1) == "Der Köcher ist voll." and z.gold == vor and Laden.kann_kaufen(z, hw, GIFT) == 0, "kein Platz: kein Kauf, kein Gold weg")


func _schnitzen() -> void:
	var s: Dictionary = Pfeile.w()["schnitzen"]
	var hw := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	var z := Zustand.new()
	z.koecher = {"arrow_whittled": int(s["hoechstens"])}
	var n := Rast.schnitzbar(z, hw, "Armbrust")
	var t := z.tag * 1440 + z.minuten
	ok(n > 0 and Rast.schnitzbar(z, hw) == 0, "genug Pfeile geschnitzt: Bolzen gehen noch (%d)" % n)
	ok(Rast.schnitzen_info(z, hw, "Armbrust") == "2 Stunden, %d Bolzen" % n and Sprache.t(Rast.schnitzen_text("Armbrust")) == "Bolzen schnitzen", "der Knopf nennt Bolzen, Zeit und Zahl")
	var notiz := Rast.schnitze(z, hw, "Armbrust")
	ok(z.anzahl("bolt_whittled") == n and z.anzahl("arrow_whittled") == int(s["hoechstens"]) and z.tag * 1440 + z.minuten == t + int(s["minuten"]) and notiz.begins_with("Geschnitzter Bolzen ×%d" % n), "geschnitzt: %s" % notiz)
	Sprache.setze("en")
	ok(Rast.schnitzen_info(Zustand.new(), hw, "Armbrust") == "2 hours, %d bolts" % n and Sprache.t(Rast.schnitzen_text("Armbrust")) == "Whittle bolts" and Sprache.t(Rast.schnitzen_text("Bogen")) == "Whittle arrows", "englisch")
	Sprache.setze("de")


func _stand() -> void:
	var soll := int(Pfeile.w()["alter_stand"]["arrow_wood"])
	for alt: Array in [["vor den Pfeilen", false], ["mit Pfeilen, ohne Bolzen", true]]:
		for wo: String in ["angelegt", "Zweitwaffe", "Rucksack", "Nachtwache", "beide", "nur Bogen", "keine"]:
			var h := BrsHeld.fuer_spiel("T", "Mensch", "Wachsoldat")
			var d := Zustand.new().als_daten()
			d.erase("koecher_kennt")
			if alt[1]: d["koecher"] = {"arrow_steel": 2}
			else: d.erase("koecher")
			var a := Zustand.aus_daten(JSON.parse_string(JSON.stringify(d)))
			match wo:
				"angelegt": h.anlegen(_stueck(ARMBRUST))
				"Zweitwaffe": h.zweite = _stueck(ARMBRUST)
				"Rucksack": a.beutel.append(_stueck(ARMBRUST))
				"Nachtwache": h.zweite = Beute.einzel("crossbow_nightwatch", 9802, 3)
				"beide":
					h.anlegen(_stueck(ARMBRUST))
					a.beutel.append(_stueck(BOGEN))
				"nur Bogen": h.zweite = _stueck(BOGEN)
			var vorher := Zustand.aus_daten(JSON.parse_string(JSON.stringify(a.als_daten())))     # gespeichert, bevor nachgetragen ist
			vorher.beutel = a.beutel
			for x: Zustand in [a, vorher]:
				x.koecher_nachtragen(h)
				var erwartet := {"arrow_steel": 2} if alt[1] else {}
				if wo in ["beide", "nur Bogen"] and not alt[1]: erwartet["arrow_wood"] = soll
				if not wo in ["nur Bogen", "keine"]: erwartet[HOLZ] = soll
				ok(x.koecher == erwartet, "Stand %s, %s: %s" % [alt[0], wo, x.koecher])
			a.koecher.clear()
			var wieder := Zustand.aus_daten(JSON.parse_string(JSON.stringify(a.als_daten())))
			wieder.beutel = a.beutel
			wieder.koecher_nachtragen(h)
			ok(wieder.koecher.is_empty(), "nur einmal (%s, %s)" % [alt[0], wo])
	var z := Zustand.new()
	z.dazu(HOLZ, 7)
	z.pfeil = Pfeile.waehle(Pfeile.waehle("", "arrow_fire"), HOLZ)
	var neu := Zustand.aus_daten(JSON.parse_string(JSON.stringify(z.als_daten())))
	ok(neu.koecher == {HOLZ: 7} and neu.pfeil == z.pfeil and not neu.koecher_fehlt, "Bolzen und beide Wahlen stehen im Spielstand")
	ok(Pfeile.waehle(z.pfeil, "arrow_steel") == HOLZ + ",arrow_steel" and Pfeile.waehle(z.pfeil, STAHL) == "arrow_fire," + STAHL, "eine neue Wahl ersetzt nur die ihrer Waffe")


func _tippe(c: Control) -> void:
	for unten: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = unten
		c.gui_input.emit(e)
	await create_timer(0.4).timeout


func _alle_texte(n: Node) -> String:
	return " | ".join(PackedStringArray(n.find_children("*", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text.replace(char(0xA0), " "))))


func _ausruestung() -> void:
	var z := Zustand.new()
	z.koecher = {"arrow_wood": 18, HOLZ: 14, STAHL: 6}
	var hw := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind", z.neue_uid)
	hw.zweite = _stueck(ARMBRUST)
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	m.reiter = "ausruestung"
	m.baue()
	await process_frame
	var t := _alle_texte(m)
	ok(t.contains("Pfeile: Holzpfeil | Tippen: Pfeilart wählen | 18") and t.contains("Bolzen: Holzbolzen | Tippen: Bolzenart wählen | 14"), "beide Waffen: je eine Zeile mit Art und Zahl")
	await _tippe(m.find_child("Bolzenzeile", true, false))
	ok(m.find_children("Pfeil_bolt_*", "", true, false).size() == 5 and m.find_children("Pfeil_arrow_*", "", true, false).is_empty(), "die Bolzenzeile klappt nur die Bolzen auf")
	var bogen := m.schaden_mit_pfeil(hw.waffe())
	var arm := m.schaden_mit_pfeil(hw.zweite)
	await _tippe(m.find_child("Pfeil_bolt_poison", true, false))
	ok(z.pfeil == "", "eine Art ohne Vorrat ist nicht wählbar")
	await _tippe(m.find_child("Pfeil_bolt_steel", true, false))
	ok(m.pfeilart("Armbrust") == STAHL and m.pfeilart("Bogen") == "arrow_wood" and _alle_texte(m).contains("Bolzen: Bolzen mit Stahlspitze"), "die Wahl gilt nur für die Armbrust")
	ok(m.schaden_mit_pfeil(hw.zweite) > arm and m.schaden_mit_pfeil(hw.waffe()) == bogen, "der angezeigte Schaden folgt dem Bolzen nur bei der Armbrust")
	await _tippe(m.find_child("Pfeilzeile", true, false))
	ok(m.find_children("Pfeil_arrow_*", "", true, false).size() == 5 and m.find_children("Pfeil_bolt_*", "", true, false).is_empty(), "die Pfeilzeile klappt nur die Pfeile auf")
	z.koecher = {"arrow_wood": 3}
	m.baue()
	t = _alle_texte(m)
	ok(t.contains("Bolzen: Köcher leer") and t.contains("Pfeile: Holzpfeil") and m.find_child("Bolzenzeile", true, false) == null, "ohne Bolzen sagt es die Zeile der Armbrust, die Pfeile bleiben")
	Sprache.setze("en")
	z.koecher = {HOLZ: 2}
	m.baue()
	t = _alle_texte(m)
	ok(t.contains("Bolts: Wooden Bolt | Tap to choose bolts | 2"), "englisch")
	Sprache.setze("de")
	m.queue_free()
	hw = BrsHeld.fuer_spiel("T", "Mensch", "Wachsoldat", z.neue_uid)
	hw.anlegen(_stueck(ARMBRUST))
	m = Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	m.reiter = "ausruestung"
	m.baue()
	ok(m.find_child("Pfeilzeile", true, false) == null and m.find_child("Bolzenzeile", true, false) != null and not _alle_texte(m).contains("Pfeil"), "nur Armbrust: kein Wort von Pfeilen")
	m.queue_free()
	await process_frame


# ---------------------------------------------------------------- Kampfort

func _warte(k: int) -> void:
	for i in k:
		await process_frame
		if kf != null and is_instance_valid(kf) and kf.ring_open: kf._answer_ring(Mars.GOOD)


func _wahl() -> Variant:
	for i in 2400:
		await _warte(1)
		var f: Variant = kf.ui.kerbe.waehlender()
		if f != null and not kf.busy and kf.beats.is_empty() and not kf.verhuellt:
			if f.id == "hero":
				kf.ui.tip_schliessen()
				return f
			kf.order(["wait"])
	ok(false, "keine Wahl für den Helden")
	return null


func _knoepfe() -> Array:
	return kf.ui.orders.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion() and b.is_visible_in_tree() and not b.has_meta("kerbfeld"))


func _finde(anfang: String) -> Button:
	for b: Button in _knoepfe():
		if b.text.to_upper().begins_with(anfang.to_upper()): return b
	return null


func _druecke(anfang: String) -> void:
	var b := _finde(anfang)
	if b == null or b.disabled:
		ok(false, "Knopf „%s“ fehlt oder ist grau (%s)" % [anfang, _knoepfe().map(func(x: Button) -> String: return x.text)])
		return
	b.pressed.emit()
	await _warte(3)


func _zeilen() -> Array:
	return kf.ui.kerbe.planzeilen().map(func(z: Array) -> String: return String(z[0]))


func _kampfort() -> void:
	root.size = Vector2i(540, 1170)
	var h: Variant = Testmodus.probeheld("Jägerkind", 6)
	h.zweite = h.waffe()
	h.anlegen(_stueck(ARMBRUST))
	var soeldner: Variant = Testmodus.probeheld("Wachsoldat", 6)
	soeldner.anlegen(_stueck(ARMBRUST))
	var a: Variant = Aufruf.new()
	root.add_child(a)
	a.starte("SCOUT", h, soeldner, "hoehle", "tag", 2, -1, -1, 7, Callable(), {"platz": "halle", "flaggen": {Mars.GESEHEN_RING: true}, "pfeile": Pfeile.w()["probekampf"], "pfeil": ""})
	kf = a.kampf
	await _warte(4)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / 30.0)
	kf.ui.lang = 0
	for x: Variant in kf.mars.fighters():
		x.max_hp = 900
		x.hp = 900
	if kf.tor != "": kf.tor_wahl(false)
	var f: Variant = await _wahl()
	if f == null: return
	var p: Dictionary = Pfeile.w()["probekampf"]
	ok(_finde("Angriff ×%d" % p[HOLZ]) != null and "Holzbolzen ×%d" % p[HOLZ] in _zeilen(), "Probekampf mit Armbrust: Bolzen mit Zahl (%s)" % [_zeilen()])
	ok(kf.mars.find("merc").pfeile == null and kf.mars.find("merc").wuerfe() == -1, "der Gefährte mit Armbrust schießt ohne Zählen")
	await _druecke("Wechsel")
	var namen: Array = _knoepfe().map(func(b: Button) -> String: return b.text)
	for s: String in ["HOLZBOLZEN ×%d" % p[HOLZ], "BOLZEN MIT STAHLSPITZE ×%d" % p[STAHL], "BRANDBOLZEN ×%d" % p[BRAND]]:
		ok(s in namen, "unter „Wechsel“ steht %s" % s)
	ok(not namen.any(func(s: String) -> bool: return s.contains("PFEIL")), "und kein Pfeil (%s)" % [namen])
	await _druecke("Brandbolzen")
	ok("Brandbolzen ×%d" % p[BRAND] in _zeilen() and f.pfeilart() == HOLZ, "Vorschau: noch nichts getan")
	await _druecke("Bestätigen")
	f = await _wahl()
	ok(f.pfeilart() == BRAND and int(f.gl.kerben) == 2, "bestätigt: Brandbolzen für eine Kerbe")
	await _druecke("Wechsel")
	await _druecke("Waffe: ")
	f = await _wahl()
	ok(f.pfeilart() == "arrow_wood" and "Holzpfeil ×%d" % p["arrow_wood"] in _zeilen(), "zum Bogen gewechselt: Pfeile (%s)" % [_zeilen()])
	var kn: Node = kf.figures["hero"].model.find_child("HeldKoecher", true, false)
	if kn == null and OS.get_environment("KERNTEST") == "1" and not FileAccess.file_exists(HeldFigur.KOECHER_VOLL_BIN):
		print("übersprungen: Köcher im Bild, ohne Kaufmodelle (%s)" % HeldFigur.KOECHER_VOLL_BIN)
	else:
		ok(kn != null and kn.find_child("Koecher_Bolzen", true, false) == null and kn.find_child("Koecher_Pfeile", true, false).visible, "zum Bogen zeigt der Köcher nur Pfeile")
	kf.figures["hero"].koecher_voll = true
	for id: String in f.pfeile:
		if Pfeile.passt(id, "Bogen"): f.pfeile[id] = 0
	kf.ui.refresh()
	# Chef 02.01., 12:30: der Köcher gehört auch zur Armbrust und zeigt den Vorrat der Waffe in der Hand
	ok(Tragen.art_von(String(f.weapon().id)) == "armbrust" and kf.figures["hero"].koecher_voll, "ohne Pfeile nimmt er die Armbrust, der Köcher zeigt die Bolzen")
	for id: String in f.pfeile: f.pfeile[id] = 0
	kf.ui.refresh()
	ok(not kf.figures["hero"].koecher_voll, "ohne Bolzen und Pfeile ist der Köcher leer")
	kf = null
	a.queue_free()
	for i in 5: await process_frame
