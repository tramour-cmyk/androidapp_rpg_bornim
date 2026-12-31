extends SceneTree
# K1-075 (Chef 31.12.2026): A der Schmiedelehrling flickt Metall selbst an Borins Amboss (STORY-K1-FERTIGKEITEN.md „Schmiedelehrling“),
# B der Wanderer beginnt mit der Waffe, die er gelernt hat, C wer Schutzmagie frei waehlt, kann den Bannschild sofort.
# Zuletzt der ganze Weg im Spiel (Schenke, Borin, Amboss).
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
	pruefe("ohne Schmieden nie", Flicken.kann(BrsHeld.fuer_spiel("Ida", "Mensch", "Wachsoldat"), z), false)
	pruefe("Schlaege nach Zustand", [70.0, 40.0, 0.0].map(func(p: float) -> int: return Flicken.schlaege(ding("dagger", p))), [1, 2, 3])
	pruefe("Schwert zu schwer, als Geselle nicht mehr", [Flicken.zu_schwer(hw, ding("longsword")), Flicken.zu_schwer(schmied(25)[1], ding("longsword"))], [true, false])
	pruefe("Dolch leicht erst als Geselle", [Flicken.leicht(hw, dolch), Flicken.leicht(schmied(25)[1], dolch)], [false, true])
	pruefe("Ring und Fenster wie beim Braten, wachsen mit Schmieden", [Flicken.ring(hw), Flicken.fenster(hw)], [1420.0, 360.0])
	# daneben: wie es war, keine Uebung; gelungen: makellos, eine Uebung, kein Gold
	z.gold = 30
	pruefe("daneben Text", Flicken.fertig(z, hw, dolch, false), "Der Hammer prallt ab. Das Stück bleibt, wie es war.")
	pruefe("daneben Stand", [Abnutzung.punkte(dolch), uebung(z), z.gold], [40.0, 0.0, 30])
	pruefe("gelungen Text", Flicken.fertig(z, hw, dolch, true).split("\n")[0], "Der letzte Schlag sitzt. Borin brummt; das ist fast ein Lob.")
	pruefe("gelungen Stand", [Abnutzung.punkte(dolch), uebung(z), z.gold], [100.0, 1.0, 30])
	n = schmied(25)
	z = n[0]
	dolch["haltbar"] = 0.0
	pruefe("leicht: Text, makellos, uebt nichts", [Flicken.fertig(z, n[1], dolch, true), Abnutzung.punkte(dolch), uebung(z)], ["Ein paar Schläge, und es sitzt.", 100.0, 0.0])
	pruefe("Schmieden waehlbar und ohne „wirkt noch nicht“", [BrsHeld.neu("Mensch", BrsHeld.WANDERER).kann_waehlen("Schmieden"), ErschaffungBrs.ohne_wirkung().has("Schmieden")], [true, false])
	teile += 1

func knoepfe(bef: Array) -> Array: return bef.filter(func(c: Dictionary) -> bool: return String(c["art"]) == "knopf").map(func(c: Dictionary) -> String: return Sprache.t(c["knopf"]))

func amboss_gespraech() -> void:
	var n := schmied(10)
	var z: Zustand = n[0]
	var bef := func() -> Array: return knoepfe(Geschichte.mit_flicken(Geschichte.gespraech("borin", z), n[1], z))
	pruefe("ohne Schaden nur Borins Knopf", bef.call(), ["Kannst du mein Zeug flicken?"])
	z.beutel.append(ding("dagger", 40.0))
	pruefe("mit Schaden beide", bef.call(), ["Kannst du mein Zeug flicken?", "Selbst flicken (Schmieden)"])
	pruefe("bei anderen nichts", knoepfe(Geschichte.mit_flicken(Geschichte.gespraech("jorin", z), n[1], z)), [])
	var b: Array = Geschichte.flicken_befehle(z)
	pruefe("erstes Mal: Satz zum Amboss", [b.size(), Sprache.t(b[0]["text"]), b[-1]["art"]], [3, "Hrmpf. Du willst selbst ran? Da ist der Amboss. Verbeul ihn mir nicht.", "flicken_liste"])
	z.varianten["954a.4.borin.amboss"] = [1, 0]
	pruefe("danach gleich die Liste", Geschichte.flicken_befehle(z), [{"art": "flicken_liste"}])
	var s: Array = Geschichte.nach_flicken_befehle("", n[1], z)
	pruefe("zu schwer", [Sprache.t(s[0]["text"]), knoepfe(s).size()], ["Hrmpf. Das ist nichts für deine Hände, noch nicht. Gib her.", 2])
	teile += 1

## der ganze Weg im Spiel: Borin in der Schenke, Liste, der Held am Amboss, je Schlag ein Ring; einmal daneben, einmal gelungen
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
	var dolch := ding("dagger", 40.0)
	z.beutel = [dolch] as Array[Dictionary]
	spiel.betrete("inn", Vector2i(4, 4), "UP")
	for i in 5: await process_frame
	var f: Vector2i = spiel.amboss_ort()
	pruefe("Amboss: feste Kachel bei Borin, Platz davor", [spiel.karte.begehbar(f), spiel._platz_neben(f)], [false, f + Vector2i(0, 1)])
	# der Held geht hin und wird nicht versetzt: vom Startplatz, von der Tuer, vom Platz bei Borin
	for von: Vector2i in [Vector2i(8, 2), Vector2i(4, 6), Vector2i(5, 3)]:
		spiel.held.setze(von)
		pruefe("Weg zum Amboss von %s" % von, spiel.held.geh_zu(spiel.karte.kachel_pos(f + Vector2i(0, 1))), true)
		spiel.held.halt()
	spiel.betrete("inn", f, "UP")
	pruefe("alter Spielstand auf der Kachel des Ambosses: davor", spiel.held.kachel, f + Vector2i(0, 1))
	spiel.betrete("inn", Vector2i(4, 4), "UP")
	for i in 5: await process_frame
	for runde: String in ["daneben", "gut"]:
		spiel.szene = [{"art": "flicken_liste"}]
		spiel.weiter()
		await process_frame
		pruefe("Liste offen", spiel.reparatur_schirm != null, true)
		if spiel.reparatur_schirm == null: break
		spiel.reparatur_schirm.gewaehlt.emit(dolch)
		pruefe("Oberflaeche weicht", [spiel.ui.visible, spiel.bratring != null], [false, true])
		var schlaege := 0
		var bilder := 0
		while spiel.bratring != null and bilder < 3000:
			bilder += 1
			if spiel.bratring.laeuft:
				if schlaege == 0:
					var d: Vector2i = spiel.held.kachel - f
					pruefe("Held am Amboss", absi(d.x) + absi(d.y), 1)
				pruefe("vor dem Ausgang nichts gebucht", Abnutzung.punkte(dolch), 40.0)
				schlaege += 1
				if runde == "gut": spiel.bratring.t_ms = spiel.bratring.ring_ms
				spiel.bratring.tippe()
			await process_frame
		pruefe("%s: Schlaege" % runde, schlaege, 2 if runde == "gut" else 1)
		pruefe("%s: Zustand, Gold" % runde, [Abnutzung.punkte(dolch), z.gold], [100.0 if runde == "gut" else 40.0, 7])
		pruefe("%s: Oberflaeche wieder da, Text steht" % runde, [spiel.ui.visible, spiel.ui.textfeld.visible], [true, true])
		pruefe("%s: Knoepfe" % runde, spiel.ui.knopf_text.contains("Selbst flicken"), runde == "daneben")
		spiel.ui.schliesse_text()
	spiel.queue_free()
	await process_frame
	teile += 1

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
	for volk: String in HeldFigur.VOLK_MODELL:
		for g: String in ["m", "w"]:
			await ein_schlag(spiel, volk, g, Vector2i(5, 3))
	spiel.queue_free()
	await process_frame
	teile += 1

func ein_schlag(spiel: Node, volk: String, g: String, stand: Vector2i) -> void:
	var wer := "%s %s" % [volk, g]
	var n := schmied(10)
	spiel.werte = n[1]
	spiel.zustand.brs = (n[1] as BrsHeld).als_daten()
	spiel.zustand.fert = (n[0] as Zustand).fert
	spiel.betrete("inn", stand, "DOWN")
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
