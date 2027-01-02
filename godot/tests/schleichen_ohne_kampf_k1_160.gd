extends SceneTree
# K1-160 Schleichen üben auch ohne Angriff (Chef 02.01., 18:00): wer unbemerkt bis direkt neben einen Gegner schleicht, hat sofort so viel
# geübt wie beim gelungenen Anschleichen, je Gegner einmal, bis er neu erscheint. Ohne Bild, im Flüsterwald; der Held geht wirklich, das
# Spiel läuft Bild für Bild. Zahlen aus werte.json „schleichen“. Aufruf: im Ordner godot mit --fixed-fps 30 -s
# res://tests/schleichen_ohne_kampf_k1_160.gd; maßgeblich ist SCHLEICHEN_K1_160.

const T := Vector2i(15, 9)     # hier steht der Gegner
const HOCH := Vector3(0, 0, -1)
var fehler := 0
var spiel
var h: Herde
var angriffe := []
var stand: Dictionary

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

## ein Gegner allein auf der Karte, auf T mit Blick nach oben; der Held steht auf [held]
func stelle(art: String, held: Vector2i, begleiter := 0) -> Streuner:
	for s in h.liste: h._raeume(s)
	h.liste.clear()
	Herde.bestand[spiel.karte.id] = []
	angriffe.clear()
	h.frieden_bis = 0
	h.schonzeit = 1 << 30     # kein zufälliger Überfall im hohen Gras
	var d := {"art": art, "kachel": T, "heim": T, "blick": Vector2i(0, -1), "nr": 1, "begleiter": begleiter, "aufmerksam": Schleichen.werte()["aufmerksam"][0]}
	Herde.bestand[spiel.karte.id].append(d)
	var s: Streuner = h._zeige(d)
	s.verweilen_bis = 1 << 40; s.geste_ab = 1 << 40     # er steht, wie er blickt
	spiel.held.halt(); spiel.held.richtung = Vector3.ZERO
	spiel.held.setze(held, "UP")
	return s

func schleiche(an: bool) -> void:
	if spiel.held.schleicht != an: spiel.schleichen_um()

func bilder(n: int) -> void:
	for i in n: await process_frame

## er geht, bis er auf [ziel] steht (höchstens 6 s), und hält dort
func geh(richtung: Vector3, ziel: Vector2i) -> void:
	for i in 180:
		if spiel.held.kachel == ziel or not angriffe.is_empty(): break
		spiel.held.richtung = richtung
		await process_frame
	await bilder(2)
	spiel.held.richtung = Vector3.ZERO
	await bilder(1)
	pruefe(spiel.held.kachel == ziel and angriffe.is_empty(), "  er steht auf %s, kein Kampf %s" % [spiel.held.kachel, angriffe])

func geuebt() -> float: return float(stand["uebung"].get(Schleichen.FERTIGKEIT, 0.0))
func null_() -> void: stand["uebung"][Schleichen.FERTIGKEIT] = 0.0

func menge(s: Streuner, was: String) -> float:
	var gs: int = Begleiter.gruppe(s.art).reduce(func(a, x): return maxi(a, Kampfuebung.stufe_von(x)), 0)
	return float(Schleichen.werte()[was]) * BrsFertigkeit.faktor(gs, spiel.zustand.stufe())

func _lauf() -> void:
	Sprache.setze("de")
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await bilder(5)
	var b := BrsHeld.neu("Mensch", "Wachsoldat")
	b.ausstatten()
	var z: Zustand = spiel.zustand
	z.brs = b.als_daten(); z.fert = {}; z.brs_stufe = {}
	spiel.werte = null
	stand = z.fertigkeiten_stand()
	stand["werte"][Schleichen.FERTIGKEIT] = 40
	null_()
	spiel.betrete("forest", T + Vector2i(0, 3), "UP")
	await bilder(5)
	while spiel.ui.spricht(): spiel.ui.weiter()
	h = spiel.herde
	h.kampf.disconnect(spiel._kampf_auf_karte)
	h.kampf.connect(func(m, e, w): angriffe.append([m, e, w]))
	await _gelungen()
	await _begleiter()
	await _zaehlt_nicht()
	await _bemerkt()
	await _notiz()
	await _angriff()
	print("SCHLEICHEN_K1_160 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _gelungen() -> void:
	var s := stelle("goblin", T + Vector2i(0, 3))
	schleiche(true)
	await geh(HOCH, T + Vector2i(0, 2))
	pruefe(geuebt() == 0.0, "zwei Felder entfernt: noch nichts (%.2f)" % geuebt())
	await geh(HOCH, T + Vector2i(0, 1))
	pruefe(is_equal_approx(geuebt(), menge(s, "uebung")), "unbemerkt neben ihm: sofort geübt %.2f, soll %.2f" % [geuebt(), menge(s, "uebung")])
	pruefe(s.geuebt and bool(Herde.bestand[spiel.karte.id][0].get("geuebt", false)), "der Gegner ist vermerkt, auch nach dem Verlassen der Karte")
	pruefe(spiel.held.schleicht, "er schleicht weiter")
	# fort und wieder heran; dann entdeckt er ihn: beides zählt nicht noch einmal
	null_()
	await geh(-HOCH, T + Vector2i(0, 2))
	await geh(HOCH, T + Vector2i(0, 1))
	pruefe(s.geuebt and geuebt() == 0.0, "noch einmal heran: nichts mehr (%.2f)" % geuebt())
	h.bemerkt.emit(s)
	pruefe(s.geuebt and geuebt() == 0.0, "danach bemerkt: keine zweite Übung (%.2f)" % geuebt())
	# neu erschienen: zählt wieder
	s = stelle("goblin", T + Vector2i(0, 2))
	schleiche(true)
	await geh(HOCH, T + Vector2i(0, 1))
	pruefe(is_equal_approx(geuebt(), menge(s, "uebung")), "neu erschienen: zählt wieder %.2f" % geuebt())

## ein Begleiter steht für sein Rudel, wie beim Angriff (herde.gd bei)
func _begleiter() -> void:
	null_()
	var s := stelle("goblin", T + Vector2i(0, 3), 1)
	schleiche(true)
	var b: Begleiter = s.gefolge[0]
	b.wach = true; b.visible = true
	h.aus = false
	spiel.set_process(false)
	b.ort = Vector2(T) + Vector2(0.5, 1.5)
	b.position = spiel.karte.kachel_pos(T + Vector2i(0, 1))
	b.kachel = T + Vector2i(0, 1)
	spiel.held.setze(T + Vector2i(0, 2), "UP")
	spiel.held.richtung = HOCH
	pruefe(h.bei(T + Vector2i(0, 1)) == s, "der Begleiter steht neben ihm")
	spiel._schleichen_takt()
	spiel.held.richtung = Vector3.ZERO
	spiel.set_process(true)
	pruefe(is_equal_approx(geuebt(), menge(s, "uebung")), "neben einem Begleiter: das Rudel zählt %.2f" % geuebt())

func _zaehlt_nicht() -> void:
	null_()
	# schräg daneben ist kein Nachbarfeld
	var s := stelle("goblin", T + Vector2i(1, 2))
	schleiche(true)
	await geh(HOCH, T + Vector2i(1, 1))
	pruefe(geuebt() == 0.0, "schräg daneben: nichts")
	# erst neben ihm geduckt: er ist nicht herangeschlichen
	schleiche(false)
	s = stelle("goblin", T + Vector2i(0, 1))
	s.ruhig_bis = h.jetzt + 100000
	schleiche(true)
	await bilder(5)
	pruefe(geuebt() == 0.0, "stehend neben ihm geduckt: nichts")
	# der Gegner kann ihn gerade nicht entdecken: nach der Flucht, im Frieden, auf dem Heimweg, am Schutzort, im Prüfschalter
	for fall in ["nichts davon", "ruhig", "frieden", "heimweg", "schutz", "beachten_nicht", "flieht", "gewiss", "jagt", "aufrecht", "boss"]:
		null_()
		schleiche(false)
		s = stelle("dire_wolf" if fall == "boss" else "goblin", T + Vector2i(0, 1))
		spiel.set_process(false)
		if fall != "aufrecht": schleiche(true)
		match fall:
			"ruhig": s.ruhig_bis = h.jetzt + 100000
			"frieden": h.frieden_bis = h.jetzt + 100000
			"heimweg": s.heimweg = true
			"schutz": h.schutz = [{"x": T.x, "y": T.y + 1, "radius": 0}]
			"beachten_nicht": Herde.beachten_nicht = true
			"flieht": s.flieht = true
			"gewiss": s.verdacht = 1.0
			"jagt": s.jagt = true
		spiel.held.richtung = HOCH
		spiel._schleichen_takt()
		if fall == "nichts davon": pruefe(is_equal_approx(geuebt(), menge(s, "uebung")), "Gegenprobe im selben Aufbau: zählt %.2f" % geuebt())
		else: pruefe(h.bei(T) == s and geuebt() == 0.0 and not s.geuebt, "daneben, aber %s: nichts" % fall)
		spiel.held.richtung = Vector3.ZERO
		h.schutz = spiel.karte.daten.get("schutz", [])
		Herde.beachten_nicht = false
		spiel.set_process(true)

## vorher bemerkt: der Fehlschlag zählt wie bisher ein wenig, das Herankommen danach nicht mehr
func _bemerkt() -> void:
	null_()
	schleiche(false)
	var s := stelle("goblin", T + Vector2i(0, 2))
	schleiche(true)
	h.bemerkt.emit(s)
	var wenig := geuebt()
	pruefe(is_equal_approx(wenig, menge(s, "uebung_bemerkt")), "bemerkt: %.2f" % wenig)
	await geh(HOCH, T + Vector2i(0, 1))
	pruefe(geuebt() == wenig, "danach neben ihm: nichts dazu")

## die Rückmeldung wie bisher beim Üben: „Schleichen ↑ 11“
func _notiz() -> void:
	stand["werte"][Schleichen.FERTIGKEIT] = 10
	stand["uebung"][Schleichen.FERTIGKEIT] = BrsFertigkeit.bedarf(10) - 0.01
	spiel.zustand.fert_ev.clear()
	schleiche(false)
	stelle("goblin", T + Vector2i(0, 2))
	schleiche(true)
	await geh(HOCH, T + Vector2i(0, 1))
	pruefe(int(stand["werte"][Schleichen.FERTIGKEIT]) == 11 and spiel.ui.zeigt_kurz("Schleichen ↑ 11") and spiel.zustand.fert_ev.is_empty(), "der Aufstieg wird sofort gemeldet: Wert %d, offen %s" % [stand["werte"][Schleichen.FERTIGKEIT], spiel.zustand.fert_ev])

## der Angriff danach, mit dem echten Kampfbeginn: gilt als Anschleichen, übt aber nicht noch einmal
func _angriff() -> void:
	stand["werte"][Schleichen.FERTIGKEIT] = 40
	null_()
	schleiche(false)
	var s := stelle("goblin", T + Vector2i(0, 2))
	schleiche(true)
	await geh(HOCH, T + Vector2i(0, 1))
	var vorher := geuebt()
	h.greife_an(s)
	pruefe(angriffe.size() == 1 and angriffe[0][1] == "HERO_FIRST", "der Angriff danach: der Held beginnt %s" % [angriffe])
	spiel._kampf_auf_karte(s.art, "HERO_FIRST", s)
	pruefe(vorher > 0.0 and geuebt() == vorher, "und übt nicht noch einmal (%.2f, vorher %.2f)" % [geuebt(), vorher])
	pruefe(spiel.angeschlichen, "für die Bewährungsprobe zählt er weiter als Anschleichen")
