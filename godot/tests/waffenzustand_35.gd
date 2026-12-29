extends SceneTree
# 3.5 „Leistung sinkt“ (Chef 28.12.: „Ja, dann folge ich natürlich deiner Empfehlung, weil ich wollte das ja sowieso haben, einbauen.“):
# Waffe, Brustrüstung und Schild wirken schon Benutzt und Beschädigt schwächer (werte.json „abnutzung“ „leistung“), im Kampfblatt und in
# jeder Anzeige gleich, nur Grundschaden und Schutzwert, mal Güte, nie doppelt. Makellos genau wie ohne Zustand, Defekt wie bisher.
# Im Kampf gilt der Zustand vom Beginn. Ohne Kaufmodelle, ohne Bild, Exit 0 oder 1.
# Aufruf: im Ordner godot mit -s res://tests/waffenzustand_35.gd

const Mars = preload("res://regeln/mars.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Kerbe = preload("res://regeln/kerbe.gd")

var fehler := 0

func pruefe(was: String, ist: Variant, soll: Variant) -> void:
	if (ist is float or soll is float) and absf(float(ist) - float(soll)) < 0.0001: return
	if ist != soll:
		fehler += 1
		print("FALSCH ", was, ": ", ist, " statt ", soll)

func stueck(uid: int, base: String, guete := 0) -> Dictionary:
	return {"uid": uid, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": guete, "rolls": [], "unique": null, "name_seed": 0}

func held(punkte: float, guete := 0) -> BrsHeld:
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.ausruestung["MAIN_HAND"] = stueck(1, "longsword", guete)
	hw.ausruestung["CHEST"] = stueck(2, "chain_shirt", guete)
	hw.ausruestung["OFF_HAND"] = stueck(3, "shield", guete)
	if punkte >= 0.0:
		for p: String in ["MAIN_HAND", "CHEST", "OFF_HAND"]: hw.ausruestung[p]["haltbar"] = punkte
	return hw

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	var L: Dictionary = BrsHeld.lade()["wirtschaft"]["abnutzung"]["leistung"]
	var gf: Array = BrsHeld.lade()["gegenstaende"]["guete_faktor"]
	var schwert := float(BrsHeld.lade()["waffen"]["Einhänder"]["schaden"])
	var ru: Dictionary = BrsHeld.lade()["ruestungen"]
	var kette := float(ru[BrsHeld.ruestung_von("chain_shirt")]["wert"])
	pruefe("Werte wie zugesagt", [L["Makellos"], L["Benutzt"], L["Beschädigt"], L["Defekt"]], [1.0, 0.95, 0.75, 0.0])
	var ohne := held(-1.0)
	pruefe("ohne Punkte = makellos, Kampfblatt gleich", JSON.stringify(ohne.mein_kampfblatt()), JSON.stringify(held(100.0).mein_kampfblatt()))
	for guete: int in [0, 1, 2]:
		for fall: Array in [[100.0, "Makellos"], [90.0, "Makellos"], [89.0, "Benutzt"], [50.0, "Benutzt"], [49.0, "Beschädigt"], [0.5, "Beschädigt"]]:
			var hw := held(float(fall[0]), guete)
			var f := float(gf[guete]) * float(L[fall[1]])
			var name_ := "%s (%s), Güte %d: " % [fall[1], fall[0], guete]
			# Kampfblatt und was der Kampf daraus rechnet: einmal Güte, einmal Zustand
			var kb := hw.mein_kampfblatt()
			var b := BrsKampf.aus_blatt(kb)
			pruefe(name_ + "Waffe im Kampf", b.waffe_faktor, f)
			pruefe(name_ + "Rüstung im Kampf", b.ruestung_faktor, f)
			pruefe(name_ + "Schild im Kampf", b.schild_faktor, f)
			# nur Grundschaden und Schutzwert: Fertigkeit, Grundwert, Leben, Waffengruppe bleiben
			for k: String in ["fert", "werte", "leben", "mana"]: pruefe(name_ + k + " unverändert", kb[k], held(-1.0, guete).mein_kampfblatt()[k])
			pruefe(name_ + "Grundschaden bleibt der der Gruppe", float(kb["waffe"]["grundschaden"]), schwert)
			# Anzeige gleich Rechnung
			var fk := 1.0 + (hw.fertigkeit("Einhänder")) * float(BrsHeld.lade()["kampf"]["fertigkeit_im_schaden_je_punkt"])
			pruefe(name_ + "Schaden im Heldenblatt", hw.schaden(), Brs.runde((schwert * f + hw.wert("kraft")) * fk))
			pruefe(name_ + "Schutzwert im Heldenblatt = Abzug im Kampf", hw.schutzwert(), Brs.runde(BrsKampf.held_abzug(b, true)))
			pruefe(name_ + "Schaden am Stück", Beute.schaden(hw.waffe()), Brs.runde(schwert * f))
			pruefe(name_ + "Schutzwert am Stück", Beute.schutzwert(hw.ding("CHEST")), Brs.runde(kette * f))
			pruefe(name_ + "Schutzwert am Schild", Beute.schutzwert(hw.schild()), Brs.runde(float(ru["schild_wert"]) * f))
			pruefe(name_ + "Preis hängt nicht am Zustand", Beute.preis(hw.waffe()), Beute.preis(stueck(1, "longsword", guete)))
	# Defekt wie bisher: Faust, keine Rüstung, kein Schild, keine zweite Minderung
	var d := held(0.0)
	var db := d.mein_kampfblatt()
	pruefe("Defekt: Faustkampf", d.waffengruppe(), "Faustkampf")
	pruefe("Defekt: Faust mit vollem Schaden", float(db["waffe"]["guete_faktor"]), 1.0)
	pruefe("Defekt: Schutzwert 0", d.schutzwert(), 0)
	pruefe("Defekt: kein Schild", (db["schild"] as Dictionary).is_empty(), true)
	pruefe("Defekt: das Stück zeigt, was es bringt", [Beute.schaden(d.waffe()), Beute.schutzwert(d.ding("CHEST"))], [0, 0])
	# was nicht abnutzt, bleibt
	pruefe("Ring nutzt nicht ab", Abnutzung.leistung({"base": "ring", "haltbar": 10.0}), 1.0)
	pruefe("nichts in der Hand", Abnutzung.leistung(null), 1.0)
	# Fenster des Stücks und Zeile in Tasche, Laden: derselbe Wert, daneben der Zustand
	var alt := held(30.0)
	var texte := PackedStringArray()
	for c: Variant in Menue.stueck_zeilen_von(alt, alt.waffe()):
		if c is Label: texte.append((c as Label).text.replace("\u00a0", " "))   # ohne_waise setzt geschützte Leerzeichen
	pruefe("Fenster: Schaden gemindert", "\n".join(texte).contains("Schaden %d · Schnitt" % Brs.runde(schwert * 0.75)), true)
	pruefe("Fenster: Zustand steht dabei", texte.has("Zustand: Beschädigt"), true)
	pruefe("Zeile in Tasche und Laden", Beute.listen_zeile(alt.waffe(), "de").contains("Schaden %d" % Brs.runde(schwert * 0.75)), true)
	# Borins Liste: unter dem Zustand der Wert
	var rz := ReparaturSchirm.stueck_zeile(alt.waffe(), "", true, func(): pass)
	var liste := PackedStringArray()
	for l: Node in rz.find_children("*", "Label", true, false): liste.append((l as Label).text)
	pruefe("Reparaturliste: Zustand und Wert", liste.has("Beschädigt") and liste.has("Schaden %d · Schnitt" % Brs.runde(schwert * 0.75)), true)
	rz.free()
	# Vergleich: dasselbe Schwert neu ist besser als das beschädigte in der Hand, umgekehrt schlechter; unter Makellosen kein Unterschied
	pruefe("neu gegen beschädigt: besser", Vergleich.von(alt, stueck(9, "longsword")).urteil(), 1)
	var kaputt := stueck(9, "longsword")
	kaputt["haltbar"] = 30.0
	pruefe("beschädigt gegen neu: schlechter", Vergleich.von(ohne, kaputt).urteil(), -1)
	pruefe("neu gegen neu: gleich", Vergleich.von(ohne, stueck(9, "longsword")).zeilen.size(), 0)
	_kampf()
	_zweitwaffe()
	print("WAFFENZUSTAND35 %d Fehler" % fehler)
	quit(1 if fehler else 0)

## ein Kampf mit fester Saat; [mitten] setzt die Punkte nach dem ersten Zug: die Spur darf sich nicht ändern
func _spur(punkte: float, mitten := -1.0) -> String:
	var tab := Tabellen.lade()
	var skills := {}
	for s: Variant in tab.skills: skills[s.id] = s
	var monsters := {}
	for m: Variant in tab.monsters: monsters[m.id] = m
	var hw := held(punkte)
	var spur := []
	for keim in 6:
		var dice := Wuerfel.new(350 + keim)
		var hero: Variant = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), Aufruf.blatt(hw), hw.max_leben(), null, skills)
		var mars := Mars.new([hero], Aufruf.gegner("SKELETT", monsters, dice), tab, dice, Wuerfel.new(77))
		mars.chosen = true
		var react := func(_t: Variant, _i: Variant) -> String: return Mars.NONE
		mars.start(react)
		var zuege := 0
		while mars.outcome == "ONGOING" and zuege < 200:
			zuege += 1
			mars.act(mars._auto_order(mars.current()), react)
			spur.append([hero.hp, mars.all.map(func(x: Variant) -> int: return x.hp)])
			if mitten >= 0.0:
				for p: String in ["MAIN_HAND", "CHEST", "OFF_HAND"]: hw.ausruestung[p]["haltbar"] = mitten
		if mitten >= 0.0:
			for p: String in ["MAIN_HAND", "CHEST", "OFF_HAND"]: hw.ausruestung[p]["haltbar"] = punkte
		if mars.ebene != null:     # Kreis Mars <-> Ebene lösen (wie brs_kampf_478)
			mars.ebene.mars = null
			mars.ebene = null
	return str(spur)

func _kampf() -> void:
	var voll := _spur(100.0)
	pruefe("Gleichlauf: makellos wie ohne Zustand", voll == _spur(-1.0), true)
	pruefe("Beschädigt spielt anders", voll != _spur(30.0), true)
	pruefe("Zustand vom Beginn gilt den ganzen Kampf", _spur(100.0, 30.0) == voll, true)

# ---------------------------------------------------------------- Zweitwaffe (28.12.): Güte, Zustand und Abnutzung wie die Hauptwaffe

## ein Gegner mit viel Leben und ohne Rüstung, sicherer Treffer: was der Held mit der Waffe in der Hand anrichtet; [kerben]: Rechnung der
## Kerben (Kerbe.held_schlag), sonst die alte (Mars._brs_waffe). [zweit] gezogen über den Waffenwechsel des Kampfes
func _aufbau(hw: BrsHeld, zieht: bool) -> Mars:
	var tab := Tabellen.lade()
	var wolf: Dictionary = {}
	for m: Variant in tab.monsters:
		if String(m.id) == "wolf": wolf = (m as Dictionary).duplicate(true)
	var sheet: Dictionary = Aufruf.blatt(hw, Aufruf.ersatzwaffe(hw))
	var hero: Variant = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 99, sheet.second, {})
	var foe: Variant = Mars.monster_fighter("g0", Vector2i(0, 0), wolf, 1)
	var mars := Mars.new([hero], [foe], tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
	mars.brs_einrichten()
	mars.kerbe = true
	mars.gk = Kerbe.new(mars)
	mars.gk._einrichten()
	if zieht: mars._draw(hero)
	return mars

func _loese(mars: Mars) -> void:
	if mars.ebene != null:
		mars.ebene.mars = null
		mars.ebene = null

## Schaden über viele Schläge mit fester Saat, Leben jedes Mal wieder voll
func _wucht(hw: BrsHeld, zieht: bool, kerben: bool) -> int:
	var mars := _aufbau(hw, zieht)
	var hero: Variant = mars.all[0]
	var foe: Variant = mars.all[1]
	var summe := 0
	for i in 60:
		foe.hp = 9999
		mars.dice = Wuerfel.new(400 + i)
		if kerben: mars.gk.held_schlag(hero, foe, Kerbe.WAFFE)
		else: mars._brs_waffe(hero, foe, false, false, null)
		summe += 9999 - int(foe.hp)
	_loese(mars)
	return summe

func _mit_zweiter(haupt: Dictionary, zweit: Variant) -> BrsHeld:
	var hw := held(-1.0)
	hw.ausruestung.erase("OFF_HAND")
	hw.ausruestung["MAIN_HAND"] = haupt
	hw.zweite = zweit
	return hw

func _mit_punkten(g: Dictionary, punkte: float) -> Dictionary:
	g["haltbar"] = punkte
	return g

func _zweitwaffe() -> void:
	# dieselbe Waffe einmal als Hauptwaffe, einmal als gezogene Zweitwaffe: gleicher Schaden bei jeder Güte und jedem Zustand
	for kerben: bool in [true, false]:
		var art := "Kerben" if kerben else "alt"
		for guete: int in [0, 1, 2]:
			var voll := 0
			for p: float in [100.0, 70.0, 30.0, 0.0]:
				var name_ := "Zweitwaffe (%s), Güte %d, Punkte %d: " % [art, guete, p]
				var als_haupt := _wucht(_mit_zweiter(_mit_punkten(stueck(1, "longsword", guete), p), null), false, kerben)
				var als_zweite := _wucht(_mit_zweiter(stueck(2, "longsword"), _mit_punkten(stueck(1, "longsword", guete), p)), true, kerben)
				pruefe(name_ + "wie als Hauptwaffe", als_zweite, als_haupt)
				if p == 100.0: voll = als_zweite
				else: pruefe(name_ + "schwächer als makellos", als_zweite < voll, true)
		# Wechsel im Kampf: jede Waffe behält ihren eigenen Faktor, hin und zurück
		var hw := _mit_zweiter(stueck(1, "longsword", 2), _mit_punkten(stueck(2, "longsword"), 30.0))
		var mars := _aufbau(hw, false)
		var hero: Variant = mars.all[0]
		var foe: Variant = mars.all[1]
		var reihe: Array = []
		for i in 3:
			var summe := 0
			for j in 40:
				foe.hp = 9999
				mars.dice = Wuerfel.new(700 + j)
				if kerben: mars.gk.held_schlag(hero, foe, Kerbe.WAFFE)
				else: mars._brs_waffe(hero, foe, false, false, null)
				summe += 9999 - int(foe.hp)
			reihe.append(summe)
			mars._draw(hero)
		_loese(mars)
		pruefe("Wechsel (%s): zurück bei der Hauptwaffe wie vorher" % art, reihe[2], reihe[0])
		pruefe("Wechsel (%s): die beschädigte schlägt schwächer" % art, reihe[1] < reihe[0], true)
	# Defekt gezogen: Faustkampf, auch für die Parade
	var kaputt := _mit_zweiter(stueck(1, "longsword"), _mit_punkten(stueck(2, "longsword"), 0.0))
	var b := BrsKampf.aus_blatt(kaputt.mein_kampfblatt())
	pruefe("Zweitwaffe defekt: Faustkampf", BrsKampf.waffe_held(b, {"id": "longsword"}, true), "Faustkampf")
	pruefe("Zweitwaffe defekt: die Hauptwaffe bleibt", BrsKampf.waffe_held(b, {"id": "longsword"}, false), "Einhänder")
	# Abnutzung: nur wenn mit ihr geschlagen wurde; Siegfenster und Abrechnung gleich
	for kerben: bool in [true, false]:
		for fall: Array in [["im Platz gelassen", false, false], ["gezogen, nicht geschlagen", true, false], ["gezogen und geschlagen", true, true]]:
			var hw := _mit_zweiter(stueck(1, "longsword"), _mit_punkten(stueck(2, "longsword"), 50.0))
			var mars := _aufbau(hw, bool(fall[1]))
			Abnutzung.kampf_beginn(2, 2, mars.all[0])
			if not bool(fall[1]) or bool(fall[2]):     # im Platz gelassen: geschlagen wird mit der Hauptwaffe
				if kerben: mars.gk.held_schlag(mars.all[0], mars.all[1], Kerbe.WAFFE)
				else: mars._brs_waffe(mars.all[0], mars.all[1], false, false, null)
			var name_ := "Abnutzung (%s), %s: " % ["Kerben" if kerben else "alt", fall[0]]
			var warnt := 1 if bool(fall[2]) else 0
			pruefe(name_ + "Zeilen im Siegfenster", Abnutzung.sieg_zeilen(hw).size(), warnt)
			pruefe(name_ + "das Siegfenster ändert nichts", float(hw.zweite["haltbar"]), 50.0)
			var vor := Abnutzung.punkte(hw.waffe())
			pruefe(name_ + "Warnungen", Abnutzung.nach_kampf(hw, 2, 2).size(), warnt)
			var verlust := vor - Abnutzung.punkte(hw.waffe())
			pruefe(name_ + "die Hauptwaffe nutzt ab wie bisher", verlust > 0.0, true)
			pruefe(name_ + "Zweitwaffe", 50.0 - float(hw.zweite["haltbar"]), verlust if bool(fall[2]) else 0.0)
			_loese(mars)
	Abnutzung.kampf_beginn(0, 1)
	var ruht := _mit_zweiter(stueck(1, "longsword"), stueck(2, "longsword"))
	Abnutzung.nach_kampf(ruht, 2, 2)
	pruefe("neuer Kampf: vom vorigen bleibt nichts", Abnutzung.punkte(ruht.zweite), 100.0)
