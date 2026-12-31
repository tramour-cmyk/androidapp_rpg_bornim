extends SceneTree
# Wurfmesser (Chef 28.12.2026, 15:44 „auch Wurfwaffen wie Messer und Shuriken“, 15:46 „Schleichen und Wurfmesser vor der
# Veröffentlichung“; Plan docs/STORY-K1-FERTIGKEITEN.md „Wurfwaffen“). Geprüft, ohne Bild:
# 1. Bündel: Startausrüstung des Jägerkinds in der Zweitwaffe, immer bei Thessa (die übrige Ware bleibt), nicht in der Beute, Truhe „Elstern“
# 2. Kampf: Wurfwaffe aus der Ferne, 1 Kerbe, jeder Wurf (auch Wachschuss, zwei bei „Zwei auf einmal“) nimmt ein Messer; Übung der Fertigkeit
# 3. nach dem letzten: Rest in der Wehr (Vorschau gleich Ausführung), am nächsten Zug die andere Waffe, ohne sie die Fäuste; das kostet
#    weder Kerbe noch den freien Waffenwechsel
# 4. nach dem Kampf alle wieder da; ein Spielstand ohne Bündel lädt wie bisher
# 5. im Kampfort: der Spieler sieht vor dem Wurf, wie viele er hat; beim letzten Wurf fragt das Bild noch die Wurfwaffe ab, die neue
#    Waffe steht erst bei der nächsten Wahl da
# 6. die Fertigkeit wirkt: wählbar, ohne den Satz „Wirkt erst später“, nicht im Handbuchsatz
# 7. Zustand (3.5): defekt kein Wurf und keine Zahl, geschlagen wird wie mit Fäusten; reparierbar; nutzt nur ab, wenn geworfen wurde
# Aufruf: im Ordner godot mit -s res://tests/wurfmesser.gd   (Exit 0 = gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const KH := preload("res://tests/knopf_hilfe.gd")
const MESSER := "throwing_knife"
const GRUPPE := "Wurfwaffen"

var fehler := 0
var tab: Dictionary
var skills := {}
var monsters := {}


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(ok: bool, was: String) -> void:
	if ok:
		print("gut: ", was)
	else:
		fehler += 1
		print("FEHLER ", was)


func _stueck(base: String) -> Dictionary:
	return {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}


## Kampf des Jägerkinds mit [haupt] und [zweite] gegen einen Gegner mit viel Leben, der Held ist am Zug; [fert]: Wurfwaffen
func _kampf(haupt: String, zweite: String, fert := 10, gegner := "wolf") -> Mars:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	bh.zweite = _stueck(zweite) if zweite != "" else null
	if haupt != "":
		bh.anlegen(_stueck(haupt))
	var sheet: Dictionary = Aufruf.blatt(bh, bh.zweite)
	sheet.brs = bh.kampfblatt(2, bh.getragen(), {GRUPPE: fert})
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, sheet.second, skills)
	var g := Mars.monster_fighter("g0", Vector2i(0, 0), (monsters[gegner] as Dictionary).duplicate(true), 1)
	var m := Mars.new([held], [g], tab, Wuerfel.new(7), Wuerfel.new(8), 0, false)
	m.kerbe = true
	m.start(func(_t, _i) -> String: return Mars.NONE)
	held.max_hp = 500
	held.hp = 500
	g.max_hp = 9999
	g.hp = 9999
	return m


func _wurf(m: Mars, haltung := "wehr") -> Array:
	return m.act(["KERBE", {"tun": Kerbe.WAFFE, "ziel": "g0", "haltung": haltung}])


func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	if not BrsHeld.daten()["grundformen"].has(MESSER):
		print("FEHLER kein Wurfmesser im Gegenstandskatalog")
		print("WURFMESSER 1 Fehler")
		quit(1)
		return
	var zahl := int(BrsHeld.daten()["grundformen"][MESSER]["wuerfe"])
	_besitz(zahl)
	_wuerfe(zahl)
	_leer(zahl)
	_danach(zahl)
	_zustand(zahl)
	_fertigkeit()
	_karte()
	await _im_kampfort(zahl)
	await _defekt_im_kampfort()
	print("WURFMESSER %d Fehler" % fehler)
	quit(0 if fehler == 0 else 1)


func _besitz(zahl: int) -> void:
	pruefe(zahl == 3, "ein Bündel sind drei Messer ([870.14.truhe.wurf], abgenommenes Modell)")
	for hk in Brs.lade()["welt"]["start"]:
		var h := BrsHeld.fuer_spiel("T", "Mensch", String(hk))
		pruefe((h.zweite is Dictionary and h.zweite["base"] == MESSER) == (hk == "Jägerkind"), "%s beginnt %s Bündel" % [hk, "mit einem" if hk == "Jägerkind" else "ohne"])
	var jk := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	pruefe(jk.waffe()["base"] == "shortbow", "das Jägerkind behält den Bogen als Hauptwaffe")
	for stufe in [1, 3, 6]:
		jk.stufe = stufe
		for siege in [0, 8, 40]:
			var ware := Beute.ladenware(jk, siege)
			# gleich hinter der gewürfelten Ware (Fackel, dann fünf magische), damit seine Kennung in alten Spielständen dieselbe bleibt (K1-031)
			var i: int = ware.find_custom(func(g): return g["base"] == "torch") + 6
			pruefe(ware.filter(func(g): return g["base"] == MESSER).size() == 1 and ware[i]["base"] == MESSER and int(ware[i]["uid"]) == -(i + 1), "Thessa hat ein Bündel, Stufe %d, %d Siege" % [stufe, siege])
	pruefe(not MESSER in Beute.grundformen(), "nicht in zufälliger Beute und Ware")
	pruefe(Beute.preis(_stueck(MESSER)) > 0, "Preis nach der Regel aller Waffen (%d)" % Beute.preis(_stueck(MESSER)))
	var id := Geschichte.truhen_waffe({GRUPPE: 20, "Dolche": 12})
	pruefe(Katalog.eintrag(id).get("grundform") == MESSER and Katalog.eintrag(id)["name"]["de"] == "Elstern", "die Truhe gibt dem Werfer die Elstern")


func _wuerfe(zahl: int) -> void:
	var m := _kampf(MESSER, "")
	var h: Mars.Fighter = m.lead()
	pruefe(h.ranged() and h.wuerfe() == zahl and m.gk.aktion_fern(h) == Kerbe.WAFFE, "Fernwaffe mit %d Messern" % zahl)
	pruefe(m.gk.haltungen(h)[0] == Kerbe.WACHSCHUSS, "Haltung Wachschuss wie beim Bogen")
	var r: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.WAFFE, "ziel": "g0", "haltung": Kerbe.WACHSCHUSS})
	pruefe(int(r.tun) == 1 and bool(r.reicht) and r.haltung == Kerbe.WACHSCHUSS, "ein Wurf kostet eine Kerbe, die Aussicht steht da (%s)" % str(r.get("treffer", {})))
	pruefe(m.gk.treff_bonus(h, m.by_id("g0"), Kerbe.WAFFE)[0] == GRUPPE, "es trifft die Fertigkeit Wurfwaffen")
	_wurf(m)
	pruefe(h.wuerfe() == zahl - 1, "ein Wurf nimmt ein Messer")
	# Wachschuss
	m = _kampf(MESSER, "")
	h = m.lead()
	h.gl.bereit = 1
	h.gl.haltung = Kerbe.WACHSCHUSS
	m.gk._wachschuss(h, m.by_id("g0"))
	pruefe(h.wuerfe() == zahl - 1, "ein Wachschuss nimmt ein Messer")
	# Zwei auf einmal
	m = _kampf(MESSER, "", 25)
	h = m.lead()
	pruefe("H_ZWEI" in m.moves(h) and m.blocked(h, "H_ZWEI") == null, "„Zwei auf einmal“ ab 25")
	pruefe("H_ZWEI" not in _kampf("shortbow", MESSER, 25).moves(_kampf("shortbow", MESSER, 25).lead()), "nicht mit dem Bogen in der Hand")
	m.act(["KERBE", {"tun": "H_ZWEI", "ziel": "g0", "haltung": Kerbe.WEHR}])
	pruefe(h.wuerfe() == zahl - 2, "„Zwei auf einmal“ nimmt zwei Messer")
	pruefe(m.blocked(h, "H_ZWEI") != null, "mit einem Messer gesperrt")
	# Übung: jeder Treffer übt die Gruppe der Waffe in der Hand
	pruefe(BrsHeld.WAFFE_GRUPPE.get(MESSER) == GRUPPE and preload("res://regeln/brs_kampf.gd").waffe_von(h.weapon()) == GRUPPE, "geübt wird Wurfwaffen (kampfuebung.gd)")
	# der Schild bleibt
	var ws := BrsHeld.fuer_spiel("T", "Mensch", "Wachsoldat")
	ws.anlegen(_stueck(MESSER))
	pruefe(ws.schild() != null and Aufruf.blatt(ws).schild != "", "mit Schild in der anderen Hand")


func _leer(zahl: int) -> void:
	for fall in [["Messer in der Hand, Schwert dazu", MESSER, "longsword", "longsword"], ["Bogen, Messer gezogen", "shortbow", MESSER, "shortbow"], ["nur Messer", MESSER, "", ""]]:
		var m := _kampf(fall[1], fall[2])
		var h: Mars.Fighter = m.lead()
		if fall[2] == MESSER:
			m.act(["draw"])
			pruefe(h.weapon().id == MESSER and h.wuerfe() == zahl, "%s: von Hand gezogen" % fall[0])
		for i in zahl - 1:
			_wurf(m)
		var plan := {"tun": Kerbe.WAFFE, "ziel": "g0", "haltung": Kerbe.WACHSCHUSS}
		var kerben := int(h.gl.kerben)
		var r: Dictionary = m.gk.rechnung(h, plan)
		pruefe(r.haltung == Kerbe.WEHR and int(r.halt) == kerben - 1, "%s: die Vorschau des letzten Wurfs zeigt den Rest in der Wehr" % fall[0])
		var log: Array = m.act(["KERBE", plan])
		pruefe(log.any(func(e) -> bool: return e.cue == "KERBE_HALTUNG_WEHR") and not log.any(func(e) -> bool: return e.cue == "KERBE_HALTUNG_WACHSCHUSS"), "%s: so geschieht es" % fall[0])
		pruefe(h.ranged() and h.weapon().id == MESSER, "%s: bis zum nächsten Zug bleibt es für das Bild ein Wurf" % fall[0])
		m.leere_ablegen(h)     # wie das Bedienfeld vor der Wahl
		pruefe((h.weapon().id if h.weapon() != null else "") == fall[3], "%s: danach %s" % [fall[0], fall[3] if fall[3] != "" else "die Fäuste"])
		pruefe(int(h.gl.kerben) == m.gk.zug_kerben(0, false) and not bool(h.gl.gewechselt), "%s: keine Kerbe und kein freier Wechsel verbraucht" % fall[0])
		if fall[3] == "":
			pruefe(m.gk._waffe(h).gruppe == "Faustkampf" and not h.ranged() and not m.can_draw(h), "%s: Faustkampf" % fall[0])
		log = m.act(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}])
		var satz := Mars.fmt(Mars.X.MSG72_DRAWS, 0, [h.name(0), BrsHeld.daten()["grundformen"][fall[3]]["de"]]) if fall[3] != "" else ""
		pruefe(log.filter(func(e) -> bool: return e.text == satz).size() == 1 if satz != "" else not log.any(func(e) -> bool: return String(e.text).contains("wechselt")), "%s: der Wechsel steht einmal im Bericht" % fall[0])


func _danach(zahl: int) -> void:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	var vorher := JSON.stringify(bh.spiel_daten())
	var b: Dictionary = Aufruf.blatt(bh, bh.zweite)
	var f := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), b, 50, b.second, skills)
	f.geworfen = [0, zahl]
	f.drawn = true
	Mars.new([f], [], tab, Wuerfel.new(1), Wuerfel.new(2), 0, false).leere_ablegen(f)
	pruefe(f.weapon().id == "shortbow" and JSON.stringify(bh.spiel_daten()) == vorher, "leer geworfen: am Helden der Welt fehlt nichts, gleich wie der Kampf endet")
	var neu: Dictionary = Aufruf.blatt(bh, bh.zweite)
	pruefe(int(neu.second.wuerfe) == zahl, "im nächsten Kampf sind alle %d wieder da" % zahl)
	var alt: Dictionary = JSON.parse_string(vorher)
	pruefe(BrsHeld.aus_spiel_daten(alt).zweite["base"] == MESSER, "der Spielstand behält das Bündel")
	alt.erase("zweite")
	pruefe(BrsHeld.aus_spiel_daten(alt).zweite == null, "ein alter Spielstand lädt wie bisher, ohne Bündel")


## Jägerkind mit dem Bündel als Haupt- oder zweite Waffe bei [punkte] Zustand
func _mit_buendel(haupt: bool, punkte: float) -> BrsHeld:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	var messer := _stueck(MESSER)
	messer["haltbar"] = punkte
	bh.anlegen(messer if haupt else _stueck("longsword"))
	bh.zweite = _stueck("longsword") if haupt else messer
	return bh


## Kampf dieses Helden, das Bündel in der Hand
func _kampf_von(bh: BrsHeld, haupt: bool) -> Mars:
	var sheet: Dictionary = Aufruf.blatt(bh, bh.zweite)
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, sheet.second, skills)
	var g := Mars.monster_fighter("g0", Vector2i(0, 0), (monsters["wolf"] as Dictionary).duplicate(true), 1)
	var m := Mars.new([held], [g], tab, Wuerfel.new(7), Wuerfel.new(8), 0, false)
	m.kerbe = true
	m.start(func(_t, _i) -> String: return Mars.NONE)
	for f in m.all:
		f.max_hp = 9999
		f.hp = 9999
	if not haupt:
		m.act(["draw"])
	Abnutzung.kampf_beginn(2, 2, held)
	return m


func _zustand(zahl: int) -> void:
	for haupt: bool in [true, false]:
		var wo := "Hauptwaffe" if haupt else "Zweitwaffe"
		# defekt
		var bh := _mit_buendel(haupt, 0.0)
		var messer: Dictionary = bh.waffe() if haupt else bh.zweite
		var m := _kampf_von(bh, haupt)
		var h: Mars.Fighter = m.lead()
		pruefe(h.weapon().id == MESSER and not h.ranged() and h.wuerfe() == -1 and m.gk.aktion_fern(h) == "", "defekt, %s: kein Wurf auf Entfernung, keine Zahl" % wo)
		var faust := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
		faust.ausruestung.erase("MAIN_HAND")
		var fm := _kampf_von(faust, true)
		var fh: Mars.Fighter = fm.lead()
		pruefe(m.gk._waffe(h).gruppe == "Faustkampf" and m.gk._waffe(h).schaden == fm.gk._waffe(fh).schaden and is_equal_approx(BrsKampf.faktor_held(h.b, h.zweite()), 1.0), "defekt, %s: schlägt wie mit Fäusten" % wo)
		pruefe(m.blocked(h, "H_ZWEI") != null or not "H_ZWEI" in m.moves(h), "defekt, %s: kein „Zwei auf einmal“" % wo)
		pruefe(Kerbe.WACHSCHUSS not in m.gk.haltungen(h), "defekt, %s: kein Wachschuss" % wo)
		m.gk.held_schlag(h, m.by_id("g0"), Kerbe.WAFFE)
		m.leere_ablegen(h)
		pruefe(h.geworfen == [0, 0] and h.weapon().id == MESSER, "defekt, %s: der Schlag nimmt kein Messer" % wo)
		# reparieren
		var z := Zustand.new()
		z.gold = 1000
		pruefe(messer in Reparatur.angebot(bh, z)["stuecke"] and Reparatur.preis(messer) > 0, "defekt, %s: der Handwerker nimmt es an (%d Gold)" % [wo, Reparatur.preis(messer)])
		pruefe(Reparatur.einzeln(z, messer), "defekt, %s: repariert" % wo)
		m = _kampf_von(bh, haupt)
		pruefe(m.lead().ranged() and m.lead().wuerfe() == zahl, "repariert, %s: wieder %d Würfe" % [wo, zahl])
		# Abnutzung
		for wirft: bool in [false, true]:
			bh = _mit_buendel(haupt, 50.0)
			messer = bh.waffe() if haupt else bh.zweite
			m = _kampf_von(bh, haupt)
			if wirft:
				_wurf(m)
			var was := "%s, %s" % [wo, "geworfen" if wirft else "nicht geworfen"]
			pruefe(Abnutzung.sieg_zeilen(bh).size() == int(wirft) and Abnutzung.punkte(messer) == 50.0, "%s: Warnung im Siegfenster %s" % [was, "steht" if wirft else "fehlt"])
			Abnutzung.nach_kampf(bh, 2, 2)
			pruefe((Abnutzung.punkte(messer) < 50.0) == wirft, "%s: %s" % [was, "nutzt ab" if wirft else "nutzt nicht ab"])
	# leer geworfen, ohne andere Waffe: Güte und Zustand des Bündels gelten nicht für die Fäuste
	var nur := _mit_buendel(true, 100.0)
	nur.zweite = null
	nur.waffe()["guete"] = 2
	var mn := _kampf_von(nur, true)
	pruefe(BrsKampf.faktor_held(mn.lead().b, false) > 1.0, "meisterhaftes Bündel trifft härter")
	mn.lead().geworfen[0] = zahl
	mn.leere_ablegen(mn.lead())
	pruefe(is_equal_approx(BrsKampf.faktor_held(mn.lead().b, false), 1.0), "danach die Fäuste ohne seine Güte")
	Abnutzung.kampf_beginn(0, 1)


func _defekt_im_kampfort() -> void:
	for haupt: bool in [true, false]:
		var a := Aufruf.new()
		root.add_child(a)
		var bh := _mit_buendel(haupt, 0.0)
		pruefe(a.starte("GOBLINS", bh, null, "wald", "tag", 0, -1, -1, 5), "defekt: Kampf im Kampfort beginnt")
		var k: Node = a.kampf
		Engine.time_scale = 8.0
		for f in k.mars.all:
			f.max_hp = 5000
			f.hp = 5000
		pruefe(await _warte(k), "defekt: der Held kommt zum Zug")
		if haupt:
			pruefe(_knopf(k, "Angriff").to_upper() == "ANGRIFF", "defekt in der Hand: keine Zahl am Angriff")
		else:
			k.ui._set_pick("place")
			pruefe(_knopf(k, "Waffe: ").to_upper() == "WAFFE: WURFMESSER", "defekt als Zweitwaffe: keine Zahl am Wechsel (%s)" % _knopf(k, "Waffe: "))
		Engine.time_scale = 1.0
		a.queue_free()
		await process_frame


## wartet, bis der Held wählt und alles gezeigt ist; false: der Kampf ist aus oder es dauert zu lange
func _warte(k: Node) -> bool:
	for i in 3600:
		await process_frame
		if k.mars.outcome != "ONGOING":
			return false
		if k.ui != null and not k.busy and not k.playing and k.beats.is_empty() and k.mars.current() == k.mars.lead():
			return true
	return false


func _knopf(k: Node, anfang: String) -> String:
	k.ui.refresh()
	for b in k.ui.orders.find_children("*", "Button", true, false):
		var t: String = KH.text(b)
		if t.to_upper().begins_with(anfang.to_upper()):
			return t
	return ""


func _im_kampfort(zahl: int) -> void:
	var a := Aufruf.new()
	root.add_child(a)
	var bh := BrsHeld.fuer_spiel("T", "Mensch", "Jägerkind")
	pruefe(a.starte("GOBLINS", bh, null, "wald", "tag", 0, -1, -1, 5), "Kampf im Kampfort beginnt")
	var k: Node = a.kampf
	Engine.time_scale = 8.0
	for f in k.mars.all:
		f.max_hp = 5000
		f.hp = 5000
	if not await _warte(k):
		pruefe(false, "der Held kommt zum Zug")
		return
	var h: Mars.Fighter = k.mars.lead()
	pruefe(_knopf(k, "Angriff").to_upper() == "ANGRIFF", "mit dem Bogen steht keine Zahl am Angriff")
	k.ui._set_pick("place")
	pruefe(_knopf(k, "Waffe: ").ends_with("×%d" % zahl), "der Waffenwechsel nennt die Zahl (%s)" % _knopf(k, "Waffe: "))
	# Chef 30.12., 23:40: „Waffe: Wurfmesser“ antippen, dann gleich den Gegner, ohne „Bestätigen“ dazwischen: er wirft und läuft nicht mit der alten Waffe hin
	for b: Button in k.ui.orders.find_children("*", "Button", true, false):
		if b.text.to_lower().begins_with("waffe: "): b.pressed.emit(); break
	await _warte(k)
	pruefe(h.weapon().id == MESSER and not k.ui.kerbe.vs.steht(), "der Wechsel gilt mit dem Antippen, nichts wartet auf „Bestätigen“")
	var erster: String = k.mars.targets(h)[0].id
	k.ui.kerbe.vs.tipp(h, k.ui.kerbe.plan(h, erster), erster)
	pruefe(int(k.ui.kerbe.vs.r.get("tun", 0)) == 1 and int(k.ui.kerbe.vs.r.get("felder", -1)) == 0, "ein Tipp auf den Gegner plant den Wurf, keinen Weg (%s)" % [k.ui.kerbe.vs.r])
	k.ui.kerbe.vs.leeren()
	k.ui.refresh()
	for i in zahl:
		pruefe(_knopf(k, "Angriff").ends_with("×%d" % (zahl - i)), "vor Wurf %d steht „%s“" % [i + 1, _knopf(k, "Angriff")])
		var ziel: String = k.mars.targets(h)[0].id
		k.order(["KERBE", {"tun": Kerbe.WAFFE, "ziel": ziel, "haltung": Kerbe.WEHR}])
		var immer := true
		while k.busy or k.playing or not k.beats.is_empty():
			if k.busy:
				immer = immer and h.ranged() and h.weapon().id == MESSER
			await process_frame
		pruefe(immer, "Wurf %d: das Bild fragt durchweg die Wurfwaffe ab" % (i + 1))
		await _warte(k)
	pruefe(_knopf(k, "Angriff").to_upper() == "ANGRIFF" and h.weapon().id == "shortbow", "nach dem letzten steht der Bogen zur Wahl")
	pruefe(int(h.gl.kerben) == k.mars.gk.zug_kerben(0, false) and not bool(h.gl.gewechselt), "mit allen Kerben und dem freien Wechsel")
	Engine.time_scale = 1.0
	a.queue_free()
	await process_frame


func _fertigkeit() -> void:
	pruefe(not GRUPPE in BrsHeld.e().get("nicht_waehlbar", []), "wählbar in der Erschaffung")
	pruefe(not GRUPPE in ErschaffungBrs.ohne_wirkung(), "ohne „Wirkt erst später“")
	var hb := FileAccess.get_file_as_string("res://daten/texte.json")
	pruefe(hb.contains("Erst später auf deiner Reise wirken: ") and not hb.contains("Reise wirken: Wurfwaffen") and not hb.contains("on your journey: Throwing"), "das Handbuch nennt sie nicht mehr unter „erst später“")
	pruefe(hb.contains("**Gewandtheit**: Schaden mit Dolch, Bogen und Wurfwaffe,") and hb.contains("**Agility**: damage with daggers, bows and throwing weapons,"), "das Handbuch nennt sie bei der Gewandtheit [423.werte]")


## Karte des Stücks (Laden, Tasche, Ausrüstung): Würfe je Kampf aus der Grundform gleich unter dem Grundwert, nur an der Wurfwaffe
func _karte() -> void:
	var bh := BrsHeld.fuer_spiel("Thora", "Mensch", "Jägerkind", func() -> int: return 1)
	var n := int(Beute.grundform(MESSER)["wuerfe"])
	for f: Array in [["de", "Würfe: %d je Kampf" % n, "Schaden mit ", "Würfe"], ["en", "Throws: %d per battle" % n, "Damage with ", "Throws"]]:
		Sprache.setze(String(f[0]))
		for karte: Callable in [Menue.stueck_zeilen_von, Menue.stueck_zeilen_b]:
			var t := _zeilen(karte.call(bh, _stueck(MESSER)))
			var i := t.find(String(f[1]))
			pruefe(i > 0 and t[i - 1].begins_with(String(f[2])), "%s (%s): „%s“ unter dem Grundwert (%s)" % [karte.get_method(), f[0], f[1], t])
			for base: String in ["longsword", "shortbow"]:
				var o := _zeilen(karte.call(bh, _stueck(base)))
				pruefe(not o.is_empty() and not " ".join(o).contains(String(f[3])), "%s (%s): %s ohne Würfe" % [karte.get_method(), f[0], base])
	Sprache.setze("de")


func _zeilen(karte: Array) -> PackedStringArray:
	var aus: PackedStringArray = []
	for c: Node in karte:
		if c is Label: aus.append((c as Label).text.replace("\u00a0", " "))
		for l: Label in c.find_children("*", "Label", true, false): aus.append(l.text.replace("\u00a0", " "))
		c.free()
	return aus
