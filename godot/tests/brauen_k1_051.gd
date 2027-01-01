extends SceneTree
# K1-051 (DESIGN-BRS.md 8 „Alchemie“, 966, Chef 11.11., 15:58 „mit Ring“): der Held braut selbst an Morwens Kessel. Ring perfekt, gut,
# daneben; Übung einmal je Sud und nur, wenn er gelingt; Zutaten genau einmal weg; vor dem Tipp und beim Abbrechen nichts; Morwens
# Brauen gegen Münzen und das Braten am Feuer wie bisher. Zuletzt der ganze Weg im Spiel (Tiefer Wald, Morwens Feuer).
# Aufruf im Ordner godot: --headless --path . -s res://tests/brauen_k1_051.gd -> „BRAUENK1051 n Fehler“
const KH := preload("res://tests/knopf_hilfe.gd")
var fehler := 0

func pruefe(was: String, ist: Variant, soll: Variant) -> void:
	if ist != soll:
		fehler += 1
		print("FEHLER ", was, ": ", ist, " statt ", soll)

func _initialize() -> void: _lauf.call_deferred()

func neu(alchemie: int, kraut := 6, gold := 100) -> Array:
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	z.brs = {"fertigkeiten": {"Alchemie": alchemie}}
	hw.geuebt = z.fertigkeiten_stand()["werte"]
	z.gold = gold
	z.dazu("herbs", kraut)
	return [z, hw]

func rezept(id: String) -> Dictionary: return Laden.rezepte().filter(func(r: Dictionary) -> bool: return String(r["ergebnis"]) == id)[0]
func uebung(z: Zustand) -> float: return float((z.fert.get("uebung", {}) as Dictionary).get("Alchemie", 0.0))
func stand(z: Zustand) -> Array: return [z.anzahl("herbs"), z.gold, z.anzahl("potion")]
static func nie() -> float: return 0.999
static func immer() -> float: return 0.0

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	regeln()
	await ring()
	await schirm()
	await im_spiel()
	print("BRAUENK1051 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func regeln() -> void:
	var w := Laden.sud_werte()
	var heil := rezept("potion")
	var l := Laden.new([], true)
	pruefe("jedes Rezept Morwens hat Rang und Uebung", Laden.rezepte().all(func(r: Dictionary) -> bool: return (w["rezepte"] as Dictionary).has(String(r["ergebnis"]))), true)
	# Rezept, Zutaten, Gold unverändert
	pruefe("Rezept Heiltrank", [heil["zutaten"], int(heil["gold"])], [{"herbs": 2.0}, 5])
	# gut: ein Trank, Zutaten und Gold genau einmal, Übung
	var n := neu(0)
	var z: Zustand = n[0]
	pruefe("gut Text", l.braue_selbst(z, n[1], heil, 1, "gut", nie), "Der Sud wird klar und dunkel. Du füllst ab: Heiltrank.")
	pruefe("gut Stand", stand(z), [4, 95, 1])
	pruefe("gut Uebung", uebung(z), float(w["rezepte"]["potion"]["uebung"]))
	pruefe("Wortlaut wechselt", l.braue_selbst(z, n[1], heil, 1, "gut", nie).begins_with("Der Sud wird klar"), false)
	pruefe("Alchemie steigt durch das Brauen", BrsFertigkeit.wert(z.fertigkeiten_stand(), "Alchemie"), 1)
	# perfekt: bessere Chance auf den zweiten Trank
	var genau := float(w["perfekt_zweiter"]) - 0.01
	n = neu(0); z = n[0]
	pruefe("perfekt Text", l.braue_selbst(z, n[1], heil, 1, "perfekt", func() -> float: return genau).split("\n")[0], "Mit deinem Wissen reicht es für einen zweiten: Heiltrank ×2.")
	pruefe("perfekt Stand", stand(z), [4, 95, 2])
	n = neu(0); z = n[0]
	l.braue_selbst(z, n[1], heil, 1, "gut", func() -> float: return genau)
	pruefe("gut bei demselben Wurf: einer", stand(z), [4, 95, 1])
	n = neu(10); z = n[0]
	l.braue_selbst(z, n[1], heil, 1, "gut", func() -> float: return 0.09)
	pruefe("gut mit Alchemie 10: Chance wie bei Morwen", stand(z), [4, 95, 2])
	# daneben: Zutaten des Suds weg, kein Trank, keine Übung, Gold bleibt
	n = neu(0); z = n[0]
	pruefe("daneben Text", l.braue_selbst(z, n[1], heil, 2, "daneben", immer), "Zu heiß. Der Sud wird braun und stinkt. Alles ist hin.")
	pruefe("daneben Stand", stand(z), [2, 100, 0])
	pruefe("daneben ohne Uebung", uebung(z), 0.0)
	# mehrere: ein Ring, eine Übung, Anzahl im Text
	n = neu(0); z = n[0]
	pruefe("drei Text", l.braue_selbst(z, n[1], heil, 3, "gut", nie).split("\n")[0].ends_with(": Heiltrank ×3."), true)
	pruefe("drei Stand", stand(z), [0, 85, 3])
	pruefe("Uebung einmal je Sud", uebung(z), float(w["rezepte"]["potion"]["uebung"]))
	pruefe("ohne Zutaten nichts", [l.braue_selbst(z, n[1], heil, 1, "gut", nie), stand(z)], [Sprache.l("missing"), [0, 85, 3]])
	# Schwierigkeit und Rang
	pruefe("schweres Rezept uebt mehr", float(w["rezepte"]["greater_potion"]["uebung"]) > float(w["rezepte"]["potion"]["uebung"]), true)
	pruefe("Ring bis Rangende, darueber ohne", [Laden.sud_leicht(neu(24)[1], heil), Laden.sud_leicht(neu(25)[1], heil), Laden.sud_leicht(neu(25)[1], rezept("greater_potion"))], [false, true, false])
	n = neu(25); z = n[0]
	pruefe("leicht Text", l.braue_selbst(z, n[1], heil, 1, "leicht", nie).split("\n")[0], "Das geht dir leicht von der Hand: Heiltrank.")
	pruefe("leicht Uebung", snappedf(uebung(z), 0.001), 0.1)
	# Morwen braut wie bisher, ohne Übung
	n = neu(0); z = n[0]
	pruefe("Morwen Text", l.braue_mehr(z, n[1], heil, 2, nie), "Morwen braut dir: Heiltrank ×2.")
	pruefe("Morwen Stand", [stand(z), uebung(z)], [[2, 90, 2], 0.0])
	# Braten: Zahlen und Gang unberührt
	var b := Rast.braten_werte()
	pruefe("Braten Zahlen", [b["ring_ms"], b["ring_je_kochen"], b["fenster_ms"], b["fenster_je_kochen"], b["uebung"], b["verlust"]].map(func(x: Variant) -> int: return int(x)), [900, 46, 100, 9, 1, 1])
	z.dazu("raw_meat", 2)
	Rast.braten(z, n[1], true)
	pruefe("Braten uebt Kochen, nicht Alchemie", [float(z.fert["uebung"]["Kochen"]), uebung(z), z.anzahl("roast_meat")], [1.0, 0.0, 2])

func ring() -> void:
	var hw: BrsHeld = neu(0)[1]
	# K1-140: zwei Ringe, erst hinein, dann hinaus; Zahlen bei Können 0, 10, 24
	var je := [0, 10, 24].map(func(k: int) -> Array: return [Laden.sud_ring(neu(k)[1]), Laden.sud_fenster(neu(k)[1])])
	pruefe("Ring und Fenster wachsen mit Alchemie", je, [[[850.0, 850.0], 110.0], [[1100.0, 1100.0], 160.0], [[1450.0, 1450.0], 230.0]])
	for fall: Array in [[0.0, "perfekt"], [-80.0, "perfekt"], [-100.0, "gut"], [100.0, "gut"], [-200.0, "daneben"], [-400.0, "daneben"], [INF, "daneben"]]:
		var r := Bratring.new()
		root.add_child(r)
		r.set_process(false)
		var aus := []
		var richtung := []
		r.getippt.connect(func(g: bool) -> void: aus.append(g); richtung.append(r.nach_aussen))
		var ende := []
		var los := func() -> void: ende.append(await r.lauf(Laden.sud_ring(hw), Laden.sud_fenster(hw), Vector3.INF))
		los.call()
		r.t_ms = r.ring_ms
		r.tippe()   # hinein sitzt; der zweite Ring kommt von innen
		pruefe("nach dem ersten Ring noch nicht fertig", ende, [])
		while not r.laeuft: await process_frame
		while r.laeuft:
			r._process(0.01)
			if r.t_ms >= r.ring_ms + float(fall[0]) - 0.1: r.tippe()
		pruefe("Ring bei %s" % fall[0], Laden.sud_guete(ende[0], r.t_ms - r.ring_ms), fall[1])
		pruefe("hinein, dann hinaus", [aus.size(), richtung, r.satz.text], [2, [false, true], Sprache.t(Bratring.SATZ_AUSSEN)])
		r.queue_free()
	# sitzt schon der erste nicht, kommt kein zweiter
	var v := Bratring.new()
	root.add_child(v)
	v.set_process(false)
	var schluss := []
	var lauf_v := func() -> void: schluss.append(await v.lauf(Laden.sud_ring(hw), Laden.sud_fenster(hw), Vector3.INF))
	lauf_v.call()
	v.tippe()
	pruefe("hinein daneben: Schluss", [schluss, v.laeuft], [[false], false])
	v.queue_free()

func schirm() -> void:
	var n := neu(0)
	var z: Zustand = n[0]
	for nah: bool in [false, true]:
		var s := LadenSchirm.new(n[1], z, Laden.new([], true))
		s.am_kessel = nah
		root.add_child(s)
		await process_frame
		var ruf := []
		s.selbst.connect(func(r: Dictionary, k: int) -> void: ruf.append([String(r["ergebnis"]), k]))
		s.braukasten_c(rezept("potion"), 2)
		await process_frame
		var selbst := s.find_child("BrauenSelbst", true, false)
		var lassen := s.find_child("BrauenLassen", true, false)
		pruefe("Knoepfe am Kessel %s" % nah, [selbst != null, lassen != null], [nah, nah])
		if nah and selbst and lassen:
			pruefe("Wortlaut der Knoepfe", [KH.text(selbst), KH.text(lassen)], ["BRAUEN (ALCHEMIE) ×2", "BRAUEN LASSEN ×2"])
			KH.tippe(selbst)
			pruefe("selbst brauen: gerufen, noch nichts verbraucht", [ruf, stand(z)], [[["potion", 2]], [6, 100, 0]])
		s.queue_free()
		await process_frame

## der ganze Weg im Spiel: neben Morwen, der Held geht ans Feuer, der Ring, der Laden mit dem Ausgang
func im_spiel() -> void:
	var spiel: Node = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.gold = 100
	spiel.zustand.dazu("herbs", 6)
	spiel.betrete("deep_forest", Vector2i(26, 30), "LEFT")
	for i in 5: await process_frame
	if spiel.herde: spiel.herde.aus = true
	var z: Zustand = spiel.zustand
	var vor := stand(z)
	spiel.oeffne_laden([], true, false, "morwen")
	await process_frame
	pruefe("Kessel nah", [spiel.laden_schirm.am_kessel, spiel.kessel_platz()[0]], [true, Vector2i(23, 30)])
	for runde: String in ["daneben", "gut"]:
		spiel.braue_am_kessel(rezept("potion"), 1)
		pruefe("Laden weicht", [spiel.laden_schirm.visible, spiel.bratring != null], [false, true])
		var i := 0
		var satz_vor_ring := false
		while not spiel.bratring.laeuft and i < 3000:
			satz_vor_ring = satz_vor_ring or spiel.bratring.satz.visible
			i += 1
			await process_frame
		pruefe("Hinweis erst mit dem Ring", [satz_vor_ring, spiel.bratring.satz.visible, i > 1], [false, true, true])
		pruefe("Ring laeuft, noch nichts verbraucht", [spiel.bratring.laeuft, stand(z)], [true, vor])
		Zurueck.taste(self)
		pruefe("Android-Taste im Ring: nichts verbraucht, Laden offen", [stand(z), spiel.laden != null], [vor, true])
		var n: Vector2i = spiel.held.kachel - Vector2i(23, 30)
		pruefe("Held am Kessel", absi(n.x) + absi(n.y), 1)
		if runde == "gut":
			spiel.bratring.t_ms = spiel.bratring.ring_ms - 100.0
			spiel.bratring.tippe()
			pruefe("nach dem ersten Ring noch nichts verbraucht", stand(z), vor)
			while not spiel.bratring.laeuft: await process_frame
			pruefe("der zweite Ring kommt von innen", spiel.bratring.nach_aussen, true)
			spiel.bratring.t_ms = spiel.bratring.ring_ms - 100.0
		spiel.bratring.tippe()
		while spiel.bratring != null: await process_frame
		vor = [vor[0] - 2, vor[1] - (5 if runde == "gut" else 0), z.anzahl("potion")]
		pruefe("%s: genau einmal verbraucht" % runde, stand(z), vor)
		pruefe("%s: Trank" % runde, z.anzahl("potion") >= 1, runde == "gut")
		pruefe("%s: Laden wieder da mit Satz" % runde, [spiel.laden_schirm.visible, spiel.laden_schirm.notiz.text != ""], [true, true])
	spiel.queue_free()
	await process_frame
