extends SceneTree
# K1-075 (Chef 31.12.2026): A der Schmiedelehrling flickt Metall selbst am Amboss vor Borins ausgebrannter Schmiede (STORY-K1-FERTIGKEITEN.md „Schmiedelehrling“);
# seit K1-141 (Chef 01.01., „Jeder kann alles machen“) auch jeder andere, sobald Borin davon erzählt hat (tests/amboss_alle_k1_141.gd),
# B der Wanderer beginnt mit der Waffe, die er gelernt hat, C wer Schutzmagie frei waehlt, kann den Bannschild sofort.
# Zuletzt der ganze Weg im Spiel (Dorf, Amboss antippen, Liste, Ringe).
# Aufruf im Ordner godot: --headless --path . -s res://tests/erschaffung_k1_075.gd -> „ERSCHAFFUNGK1075 n Fehler“
var fehler := 0
var teile := 0

func pruefe(was: String, ist: Variant, soll: Variant) -> void:
	if ist != soll:
		fehler += 1
		print("FEHLER ", was, ": ", ist, " statt ", soll)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	wanderer()
	bannschild()
	amboss_regeln()
	amboss_gespraech()
	await im_spiel()
	await schlagbild()
	pruefe("alle Teile bis zum Ende gelaufen", teile, 6)   # ein Skriptfehler bricht einen Teil still ab
	print("ERSCHAFFUNGK1075 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func ding(base: String, haltbar := 100.0, mehr := {}) -> Dictionary:
	var g := {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": haltbar}
	g.merge(mehr, true)
	return g

# ---------------------------------------------------------------- B
func waffe_von(wahl: Array) -> Array:
	var b := BrsHeld.neu("Mensch", BrsHeld.WANDERER)
	for f: String in wahl: b.waehle(f)
	pruefe("Wahl %s angenommen" % [wahl], b.wahl, wahl)
	b.ausstatten()
	return [String(b.waffe()["base"]), b.zweite, b.ausruestung.size()]

func wanderer() -> void:
	for x: Array in [[["Bogen"], "shortbow"], [["Dolche"], "dagger"], [["Stangenwaffen"], "spear"], [["Stumpfe Waffen"], "quarterstaff"],
			[["Wurfwaffen"], "throwing_knife"], [["Einhänder"], "shortsword"], [["Zweihänder"], "shortsword"], [["Armbrust"], "shortsword"],
			[["Faustkampf"], "shortsword"], [["Heilkunde", "Evokation"], "shortsword"], [[], "shortsword"],
			[["Bogen", "Dolche"], "shortbow"], [["Dolche", "Bogen"], "dagger"], [["Heilkunde", "Stangenwaffen"], "spear"]]:
		pruefe("Wanderer mit %s" % [x[0]], waffe_von(x[0]), [x[1], null, BrsHeld.welt()["start"][BrsHeld.WANDERER].size()])
	# jede Waffe der Zuordnung gibt es ab Stufe 1 und sie gehoert zu ihrer Fertigkeit
	var je: Dictionary = BrsHeld.welt()["start_waffe"][BrsHeld.WANDERER]
	for f: String in je:
		pruefe("%s ab Stufe 1" % f, [int(Katalog.eintrag(je[f])["stufe"]), BrsHeld.WAFFE_GRUPPE[je[f]]], [1, f])
	# alle anderen Herkuenfte wie bisher, auch mit gelernter Waffe
	for hk: String in BrsHeld.herkuenfte():
		if hk == BrsHeld.WANDERER: continue
		var b := BrsHeld.neu("Mensch", hk)
		b.wahl = ["Bogen"]
		pruefe("%s unveraendert" % hk, b.startausruestung(), BrsHeld.welt()["start"][hk])
	# ein alter Spielstand behaelt, was er traegt
	var alt := BrsHeld.neu("Elf", BrsHeld.WANDERER)
	alt.ausstatten()
	alt.wahl = ["Bogen"]
	var neu := BrsHeld.aus_spiel_daten(JSON.parse_string(JSON.stringify(alt.spiel_daten())))
	pruefe("Spielstand behaelt das Kurzschwert", String(neu.waffe()["base"]), "shortsword")
	teile += 1

# ---------------------------------------------------------------- C
func bannschild() -> void:
	var b := BrsHeld.neu("Mensch", BrsHeld.WANDERER)
	b.waehle("Schutzmagie")
	b.ausstatten()
	var z: Array = b.kampfblatt()["faehigkeiten"]
	pruefe("Schutzmagie gewaehlt: Bannschild", z.count("Bannschild"), 1)
	pruefe("Schutzmagie gewaehlt: nicht Arkanhaut", z.has("Arkanhaut"), false)
	var o := BrsHeld.neu("Mensch", BrsHeld.WANDERER)
	o.ausstatten()
	pruefe("ohne Schutzmagie kein Bannschild", (o.kampfblatt()["faehigkeiten"] as Array).has("Bannschild"), false)
	var l := BrsHeld.neu("Mensch", "Zauberlehrling")
	l.ausstatten()
	pruefe("Zauberlehrling: Bannschild genau einmal", (l.kampfblatt()["faehigkeiten"] as Array).count("Bannschild"), 1)
	pruefe("Staerke unveraendert", [int(BrsHeld.lade()["zauber"]["Bannschild"]["ruestung"]), int(BrsHeld.lade()["zauber"]["Bannschild"]["kosten"])], [2, 4])
	teile += 1

# ---------------------------------------------------------------- A
func schmied(wert: int) -> Array:
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Schmiedelehrling", z.neue_uid)
	z.brs = {"fertigkeiten": {"Schmieden": wert}}
	hw.geuebt = z.fertigkeiten_stand()["werte"]
	return [z, hw]

func uebung(z: Zustand) -> float: return float((z.fert.get("uebung", {}) as Dictionary).get("Schmieden", 0.0))

func mit(fert: String, k: int) -> BrsHeld:
	var hw := BrsHeld.fuer_spiel("Ida", "Mensch", BrsHeld.WANDERER)
	hw.geuebt = {fert: k}
	return hw

func amboss_regeln() -> void:
	# Metall und Rang je Stueck
	for x: Array in [["dagger", true, 0], ["mace", true, 0], ["throwing_knife", true, 0], ["longsword", true, 1], ["greatsword", true, 1], ["spear", true, 1],
			["shield", true, 1], ["chain_shirt", true, 1], ["helmet", true, 1], ["plate", true, 2], ["gauntlets", true, 2],
			["quarterstaff", false, 0], ["staff", false, 0], ["shortbow", false, 1], ["light_crossbow", false, 0], ["leather", false, 0], ["robe", false, 0], ["orb", false, 0]]:
		pruefe("Metall %s" % x[0], Flicken.metall(ding(x[0])), x[1])
		if x[1]: pruefe("Rang %s" % x[0], Flicken.rang(ding(x[0])), x[2])
	pruefe("Meisterwerk verlangt den Meister", Flicken.rang(ding("dagger", 50.0, {"guete": 2})), 2)
	var n := schmied(10)
	var z: Zustand = n[0]
	var hw: BrsHeld = n[1]
	pruefe("nichts zu flicken", Flicken.kann(hw, z), false)
	z.beutel.append(ding("dagger", 95.0)); z.beutel.append(ding("shortbow", 20.0)); z.beutel.append(ding("dagger", 20.0, {"rarity": "EPIC"}))
	pruefe("Makelloses, Holz und Magisches zaehlen nicht", Flicken.kann(hw, z), false)
	var dolch := ding("dagger", 40.0)
	z.beutel.append(dolch)
	pruefe("Dolch", [Flicken.kann(hw, z), Flicken.stuecke(hw, z).size()], [true, 1])
	for hk: String in BrsHeld.herkuenfte():
		var wer := BrsHeld.fuer_spiel("Ida", "Mensch", hk)
		wer.geuebt = {"Schmieden": 30}
		pruefe("%s: vor Borins Satz flickt nur der Schmiedelehrling, auch wenn er Schmieden geuebt hat" % hk, Flicken.kann(wer, z), hk == "Schmiedelehrling")
	pruefe("Schlaege nach Zustand", [70.0, 40.0, 0.0].map(func(p: float) -> int: return Flicken.schlaege(ding("dagger", p))), [3, 3, 3])
	pruefe("Schwert zu schwer, als Geselle nicht mehr", [Flicken.zu_schwer(hw, ding("longsword")), Flicken.zu_schwer(schmied(25)[1], ding("longsword"))], [true, false])
	pruefe("Dolch leicht erst als Geselle", [Flicken.leicht(hw, dolch), Flicken.leicht(schmied(25)[1], dolch)], [false, true])
	# K1-140: kurze Ringe, am Anfang knackig, mit Schmieden langsamer und breiter
	pruefe("Ring und Fenster wachsen mit Schmieden", [0, 10, 24].map(func(k: int) -> Array: return [Flicken.ring(schmied(k)[1]), Flicken.fenster(schmied(k)[1])]), [[700.0, 95.0], [900.0, 140.0], [1180.0, 203.0]])
	pruefe("Schmieden hat die kuerzesten Ringe", [0, 10, 24].all(func(k: int) -> bool: return Flicken.ring(schmied(k)[1]) < Laden.sud_ring(mit("Alchemie", k))[0] and Laden.sud_ring(mit("Alchemie", k))[0] < Rast.braten_ring(mit("Kochen", k))), true)
	# daneben (K1-141): eine Stufe schlechter, keine Uebung; gelungen: makellos, eine Uebung, kein Gold
	z.gold = 30
	pruefe("daneben Text", Flicken.fertig(z, hw, dolch, false), "Der Hammer rutscht ab. Jetzt ist es schlimmer als vorher. Das kann nur noch Borin richten.")
	pruefe("daneben Stand", [Abnutzung.punkte(dolch), uebung(z), z.gold], [0.0, 0.0, 30])
	pruefe("gelungen Text", Flicken.fertig(z, hw, dolch, true).split("\n")[0], "Du schreckst das Eisen ab. Es zischt, und es hält.")
	pruefe("gelungen Stand", [Abnutzung.punkte(dolch), uebung(z), z.gold], [100.0, 1.0, 30])
	n = schmied(25)
	z = n[0]
	dolch["haltbar"] = 0.0
	pruefe("leicht: Text, makellos, uebt nichts", [Flicken.fertig(z, n[1], dolch, true), Abnutzung.punkte(dolch), uebung(z)], ["Ein paar Schläge, und es sitzt.", 100.0, 0.0])
	# K1-141: die Saetze schicken den Helden zu Borin, er selbst sagt dort nichts (keine Rede, kein Hrmpf)
	pruefe("am Amboss draussen spricht Borin nicht", (Flicken.GUT + Flicken.DANEBEN + Flicken.LEICHT + Flicken.ANSEHEN).any(func(t: Array) -> bool: return ["„", "“", "Hrm", "sagt Borin", "says Borin", "brummt", "grunts"].any(func(w: String) -> bool: return t[0].contains(w) or t[1].contains(w))), false)
	var spaeter := ErschaffungBrs.tx(ErschaffungBrs.SPAETER)
	# in der Erschaffung; im Heldenmenü liest seit K1-141 jeder den Satz des Lehrlings (tests/amboss_alle_k1_141.gd)
	pruefe("Erklärung Schmieden: nur beim Lehrling ohne „noch nicht“", [ErschaffungBrs.erklaerung("fert", "Schmieden", "Schmiedelehrling"), ErschaffungBrs.erklaerung("fert", "Schmieden", BrsHeld.WANDERER).ends_with(spaeter), ErschaffungBrs.erklaerung("fert", "Runenkunde", "Schmiedelehrling").ends_with(spaeter)], ["Waffen und Rüstung aus Metall flicken.", true, true])
	pruefe("Schmieden bleibt in der freien Wahl gesperrt", BrsHeld.neu("Mensch", BrsHeld.WANDERER).kann_waehlen("Schmieden"), false)
	teile += 1

func knoepfe(bef: Array) -> Array: return bef.filter(func(c: Dictionary) -> bool: return String(c["art"]) == "knopf").map(func(c: Dictionary) -> String: return Sprache.t(c["knopf"]))

func amboss_gespraech() -> void:
	var n := schmied(10)
	var z: Zustand = n[0]
	z.beutel.append(ding("dagger", 40.0))
	pruefe("Borin flickt nur gegen Gold", knoepfe(Geschichte.gespraech("borin", z)), ["Kannst du mein Zeug flicken?"])
	# der Satz zum Amboss: nur mit Metall zu flicken, nur einmal, nur Borin; seit K1-141 auch fuer alle ohne Lehre, mit eigenem Wortlaut
	var sagt := func(wer: String, hw: BrsHeld, s: Zustand) -> Array: return [Geschichte.mit_amboss(wer, Geschichte.gespraech(wer, s), hw, s)].map(func(b: Array) -> Array: return [str(b).contains("draußen vor der Schmiede"), knoepfe(b).size()])[0]
	var fremd := Zustand.new()
	fremd.beutel.append(ding("dagger", 40.0))
	var ohne_lehre := str(Geschichte.mit_amboss("borin", Geschichte.gespraech("borin", fremd), BrsHeld.fuer_spiel("Ida", "Mensch", BrsHeld.WANDERER), fremd))
	pruefe("Wanderer: sein eigener Satz zum Amboss", [ohne_lehre.contains("Du willst selbst ran?"), ohne_lehre.contains("Du hast das Handwerk gelernt?")], [true, false])
	pruefe("Lehrling ohne Metall: kein Satz", sagt.call("borin", schmied(10)[1], schmied(10)[0]), [false, 1])
	pruefe("Rowena sagt nichts dazu", sagt.call("rowena", n[1], z)[0], false)
	pruefe("Lehrling: Borin zeigt ihm den Amboss, sein Knopf bleibt", sagt.call("borin", n[1], z), [true, 1])
	pruefe("nur einmal", sagt.call("borin", n[1], z), [false, 1])
	teile += 1

func tippe_amboss(spiel: Node, f: Vector2i) -> void:
	spiel.kamera.springe()
	await process_frame
	spiel._tippen(spiel.kamera.unproject_position(spiel.held.get_parent().to_global(spiel.karte.kachel_pos(f)) + Vector3.UP * 0.6))

## der ganze Weg im Spiel: im Dorf den Amboss antippen, Liste, je Schlag ein Ring; einmal daneben, einmal gelungen; die anderen nichts
func im_spiel() -> void:
	var spiel: Node = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var z: Zustand = spiel.zustand
	var n := schmied(10)
	spiel.werte = n[1]
	z.brs = (n[1] as BrsHeld).als_daten()
	z.fert = (n[0] as Zustand).fert
	z.gold = 7
	pruefe("kein Amboss in der Schenke", "".join(Karte.lade("inn", {}).zeilen).contains("@"), false)
	spiel.szene = []
	var start := Vector2i(29, 15)
	spiel.betrete("village", start, "UP")
	for i in 5: await process_frame
	var f: Vector2i = spiel.amboss_ort()
	var davor := f + Vector2i(0, 1)
	pruefe("Amboss: feste Kachel an der Schmiede, Platz davor", [spiel.karte.begehbar(f), spiel._amboss_platz()], [false, davor])
	for x in range(24, 32): pruefe("Weg zur Tuer frei %d/14" % x, spiel.karte.begehbar(Vector2i(x, 14)), true)
	pruefe("Klopfen an der Schmiede", spiel.angebot(Vector2i(30, 14))[0], "ENTER")
	pruefe("um den Amboss herum", spiel.karte.weg_eck(Vector2i(31, 14), Vector2i(33, 14)).size() > 2, true)
	pruefe("nichts zu flicken: kein Knopf am Amboss", spiel.angebot(davor), ["", ""])
	spiel.betrete("village", f, "UP")
	pruefe("alter Spielstand auf der Kachel des Ambosses: davor", spiel.held.kachel, davor)
	spiel.betrete("village", start, "UP")
	for i in 5: await process_frame
	var dolch := ding("dagger", 40.0)
	var schwert := ding("longsword", 40.0, {"uid": 2})
	spiel.ui.schliesse_text()   # der Tipp beim Betreten
	# nichts zu flicken: er geht hin, ein Satz
	z.beutel = [] as Array[Dictionary]
	await tippe_amboss(spiel, f)
	for i in 300:
		if spiel.ui.textfeld.visible: break
		await process_frame
	pruefe("nichts zu flicken: ein Satz, keine Liste", [spiel.held.kachel, spiel.reparatur_schirm, spiel.ui.textfeld.visible], [davor, null, true])
	spiel.ui.schliesse_text()
	spiel.betrete("village", start, "UP")
	for i in 5: await process_frame
	spiel.ui.schliesse_text()
	# jede andere Herkunft, auch mit geuebtem Schmieden: vor Borins Satz nur ansehen (K1-141)
	z.beutel = [dolch, schwert] as Array[Dictionary]
	var wanderer_ := BrsHeld.fuer_spiel("Ida", "Mensch", BrsHeld.WANDERER)
	wanderer_.geuebt = {"Schmieden": 30}
	spiel.werte = wanderer_
	await tippe_amboss(spiel, f)
	for i in 300:
		if spiel.ui.textfeld.visible: break
		await process_frame
	pruefe("Wanderer: kein Knopf am Amboss", spiel.angebot(davor), ["", ""])
	pruefe("Wanderer tippt auf den Amboss: er sieht ihn nur an", [spiel.held.kachel, spiel.reparatur_schirm, spiel.bratring, spiel.ui.textfeld.visible], [davor, null, null, true])
	spiel.ui.schliesse_text()
	spiel.held.setze(start, "UP")
	spiel.werte = n[1]
	# K1-133 (Chef 01.01., 337.2: „Keine Aktionstaste zum Schmieden / Flicken“): steht er davor, bietet der Aktionsknopf das Flicken an
	pruefe("Lehrling mit Metall zu flicken: Knopf am Amboss", spiel.angebot(davor), ["MEND", ""])
	spiel.held.setze(davor, "UP")
	spiel._aktion()
	pruefe("der Knopf öffnet die Liste", spiel.reparatur_schirm != null and spiel.reparatur_schirm.selbst, true)
	spiel.reparatur_schirm.zu.emit(false)
	await process_frame
	spiel.held.setze(start, "UP")
	# steht einer auf dem Platz davor, stellt er sich daneben
	var leute: Array = spiel.leute.get_children().filter(func(l: Node) -> bool: return l is Leute)
	if leute.is_empty():   # im Kerntest stehen ohne Kaufmodelle keine Dorfbewohner da; sonst ist das ein Fehler
		var kern := OS.get_environment("KERNTEST") == "1"
		print("Platz besetzt übersprungen (KERNTEST=1, ohne Kaufmodelle)" if kern else "Platz besetzt: keine Leute im Dorf")
		pruefe("Leute im Dorf", kern, true)
	else:
		var wer: Leute = leute[0]
		var wo := wer.kachel
		var sicht := wer.visible
		wer.visible = true   # der Nebel blendet Ferne aus
		wer.kachel = davor
		var neben: Vector2i = spiel._amboss_platz()
		pruefe("Platz davor besetzt: daneben", [neben != davor, spiel.karte.begehbar(neben), (neben - f).length_squared()], [true, true, 1])
		wer.kachel = wo
		wer.visible = sicht
	for runde: String in ["daneben", "gut"]:
		if runde == "gut":   # nachts im Regen geht es genauso
			z.minuten = 23 * 60
			Wetter.art = Wetter.Art.REGEN
			Wetter.stand = 1.0
			spiel.licht.stelle(1.0)
		await tippe_amboss(spiel, f)
		for i in 300:
			if spiel.reparatur_schirm != null: break
			await process_frame
		pruefe("%s: hingegangen, Liste offen" % runde, [spiel.held.kachel, spiel.reparatur_schirm != null], [davor, true])
		if spiel.reparatur_schirm == null: break
		pruefe("Schwert ueber dem Rang grau, Dolch frei, sonst keine Zeile", zeilen_frei(spiel.reparatur_schirm), [true, false])
		if runde == "daneben":   # das graue Schwert: der Satz, nichts gebucht; danach die Liste wieder auf
			spiel.reparatur_schirm.zu_schwer.emit()
			for i in 3: await process_frame
			pruefe("zu schwer: ein Satz, keine Liste", [spiel.reparatur_schirm, spiel.ui.textfeld.visible, Abnutzung.punkte(schwert)], [null, true, 40.0])
			spiel.ui.schliesse_text()
			spiel.oeffne_reparatur("", true)
		spiel.reparatur_schirm.gewaehlt.emit(dolch)
		pruefe("Oberflaeche weicht", [spiel.ui.visible, spiel.bratring != null], [false, true])
		var schlaege := 0
		var bilder := 0
		while spiel.bratring != null and bilder < 3000:
			bilder += 1
			if spiel.bratring.laeuft:
				if schlaege == 0: pruefe("Held vor der langen Seite", spiel.held.kachel, davor)
				pruefe("vor dem Ausgang nichts gebucht", Abnutzung.punkte(dolch), 40.0)
				schlaege += 1
				if runde == "gut": spiel.bratring.t_ms = spiel.bratring.ring_ms
				spiel.bratring.tippe()
			await process_frame
		pruefe("%s: Schlaege" % runde, schlaege, 3 if runde == "gut" else 1)
		pruefe("%s: Zustand, Gold" % runde, [Abnutzung.punkte(dolch), z.gold], [100.0 if runde == "gut" else 0.0, 7])   # K1-141: misslungen eine Stufe schlechter
		pruefe("%s: Oberflaeche wieder da, Text steht" % runde, [spiel.ui.visible, spiel.ui.textfeld.visible], [true, true])
		spiel.ui.schliesse_text()
		if runde == "daneben":   # K1-141: gesperrt, bis Borin es richtet; hier fuer die naechste Runde wie frisch verbeult
			pruefe("daneben: der Dolch ist gesperrt", Flicken.gesperrt(z, dolch), true)
			Flicken.entsperre(z, dolch)
			dolch["haltbar"] = 40.0
	Wetter.art = Wetter.Art.AUS
	Wetter.stand = 0.0
	# danach geht er frei weiter
	pruefe("Weg vom Amboss weg", spiel.held.geh_zu(spiel.karte.kachel_pos(start)), true)
	for i in 300:
		if spiel.held.kachel == start: break
		await process_frame
	pruefe("wieder am Start", spiel.held.kachel, start)
	spiel.queue_free()
	await process_frame
	teile += 1

func zeilen_frei(n: Node) -> Array:
	var a := [n.get_meta("frei")] if n.has_meta("frei") else []
	for k in n.get_children(): a += zeilen_frei(k)
	return a

## der Hammer trifft die Ambossbahn, bei jedem Volk, Mann und Frau, der echte Weg im Spiel, gemessen, waehrend der
## Hammer liegt. Die Bahn ist eben, 80 cm hoch und reicht von der Mitte 7 cm nach Norden und Sueden (Anvil_Log im Bausatz)
const LUFT_M := 0.01
const BAHN_HALB_M := 0.07
func schlagbild() -> void:
	if not HeldFigur.da():
		var kern := OS.get_environment("KERNTEST") == "1"
		print("Schlagbild übersprungen (KERNTEST=1, ohne Kaufmodelle)" if kern else "Schlagbild ohne Kaufmodelle")
		pruefe("Kaufmodelle da", kern, true)
		teile += 1
		return
	var spiel: Node = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("village", Vector2i(31, 15), "DOWN")
	for volk: String in HeldFigur.VOLK_MODELL:
		for g: String in ["m", "w"]:
			await ein_schlag(spiel, volk, g, Vector2i(31, 15))
	spiel.queue_free()
	await process_frame
	teile += 1

func ein_schlag(spiel: Node, volk: String, g: String, stand: Vector2i) -> void:
	var wer := "%s %s" % [volk, g]
	var n := schmied(10)
	spiel.werte = n[1]
	spiel.zustand.brs = (n[1] as BrsHeld).als_daten()
	spiel.zustand.fert = (n[0] as Zustand).fert
	var vm := HeldFigur.volk_modell(volk)
	spiel.held.neu_figur({"herkunft": "Schmiedelehrling", "volk": vm, "aussehen": HeldFigur.vorgabe("Schmiedelehrling", g, vm), "ausruestung": spiel.werte.ausruestung})
	spiel.held.setze(stand, "DOWN")
	for i in 5: await process_frame
	var bahn: Vector3 = spiel.held.get_parent().to_global(spiel.karte.kachel_pos(spiel.amboss_ort())) + Vector3.UP * float(spiel.karte.kacheln["@"]["hoch_cm"]) / 100.0
	spiel.flicke_am_amboss(ding("dagger", 70.0))
	var hoch := INF
	var weit := 0.0
	var stand_m := 0.0
	var neig := 0.0
	var beuge := 0.0
	for i in 1500:
		await process_frame
		var fh: Feuerhaende = spiel.held.feuerhaende
		if spiel.bratring == null: break
		if spiel.bratring.laeuft:
			spiel.bratring.t_ms = spiel.bratring.ring_ms
			spiel.bratring.tippe()
		if fh and fh.hammer and fh._hieb_t >= 0.0 and fh._hub() <= 0.0:
			var kopf := fh.hammer.get_child(1) as MeshInstance3D
			var tief := INF
			for e in 8: tief = minf(tief, (kopf.global_transform * kopf.get_aabb().get_endpoint(e)).y - bahn.y)
			hoch = tief if hoch == INF or absf(tief) > absf(hoch) else hoch   # das schlechteste Bild
			stand_m = Vector2(spiel.held.global_position.x - bahn.x, spiel.held.global_position.z - bahn.z).length()
			neig = fh._neigung
			beuge = -fh._auf
			weit = maxf(weit, Vector2(kopf.global_position.x - bahn.x, kopf.global_position.z - bahn.z).length())
	if OS.get_environment("MESSEN") != "": print("SCHLAG %-22s Kopf ueber der Bahn %6.1f cm, neben der Mitte %5.1f cm, Stand %.2f, Neigung %.0f, Beugung %.0f" % [wer, hoch * 100.0, weit * 100.0, stand_m, neig, beuge])
	pruefe("%s: Hammer auf der Bahn (Abstand %.1f cm)" % [wer, hoch * 100.0], absf(hoch) <= LUFT_M, true)
	pruefe("%s: ueber der Bahn, nicht daneben (%.1f cm)" % [wer, weit * 100.0], weit <= BAHN_HALB_M, true)
	spiel.ui.schliesse_text()
