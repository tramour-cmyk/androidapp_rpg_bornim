extends SceneTree
# Chef 15.12., 09:43 (Build 329, Lage „Kampfwölfe“): „Ich hatte vorher auf der Gebietskarte noch einen Leuchtfunken und im Kampf aber
# keinen. Also wenn ich ihn vorher habe, sollte ich ihn im Kampf auch haben.“ Probekampf aus dem Reiter Test (auch über „Lage
# herstellen“) mit Testheld: brennt der Funke in der Welt, schwebt er im Kampf über dem Helden; ohne Funken keiner. Ohne Bild.
# Messwerkzeug am Rechner, nicht in godot.yml/logik.txt (Chef 14.12., 17:19: keine neuen Tests in die Läufe).
# Aufruf: im Ordner godot mit -s res://tests/funke_probe.gd -> „FUNKEPROBE n Fehler“

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func _kampf(spiel, alt) -> Object:
	var t0 := Time.get_ticks_msec()
	while (spiel.kampf == null or spiel.kampf == alt or spiel.kampf.mars == null) and Time.get_ticks_msec() - t0 < 15000: await process_frame
	for i in 5: await process_frame
	return spiel.kampf if spiel.kampf != alt else null

func _funke(k) -> Object:
	if k == null or not k.figures.has("hero"): return null
	return k.figures["hero"].funke

func _ende(spiel, k) -> void:
	k.finish()
	var t0 := Time.get_ticks_msec()
	while spiel.kampf_laeuft and Time.get_ticks_msec() - t0 < 15000: await process_frame
	for i in 10: await process_frame
	for m in spiel.find_children("*", "Menue", true, false): m.zu.emit()     # „Zurück zum Testmenü“ öffnete den Reiter
	for i in 10: await process_frame

func _lauf() -> void:
	Testmodus.probe_volk = "Mensch"; Testmodus.probe_waffe = "*"; Testmodus.probe_neben = "*"; Testmodus.probe_soeldner = ""
	Testmodus.probe_tasche = "zwei"; Testmodus.probe_leben = "voll"; Testmodus.probe_zeit = "nacht"
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	# mit Funken in der Welt, Probekampf mit Testheld (wie „Lage herstellen“ → probe, held „test“)
	spiel.zustand.funke = true
	spiel.test_tat("probe", ["WOLVES", "Wachsoldat", 1, true, "test"])
	var k = await _kampf(spiel, null)
	pruefe(k != null, "Probekampf 1 kommt nicht")
	var f = _funke(k)
	pruefe(f != null and f.visible and f.licht.visible, "Funke in der Welt, im Probekampf (Nacht) keiner oder ohne Licht")
	if f != null: pruefe(is_equal_approx(f.dunkel, float(Funke.daten()["kampf_dunkel"]["nacht"])), "Probekampf mit eigener Tageszeit: Dunkelheit %.2f statt Nacht" % f.dunkel)
	if k: await _ende(spiel, k)
	# ohne Funken: keiner
	spiel.zustand.funke = false
	spiel.test_tat("probe", ["WOLVES", "Wachsoldat", 1, true, "test"])
	var k2 = await _kampf(spiel, k)
	pruefe(k2 != null, "Probekampf 2 kommt nicht")
	pruefe(k2 != null and _funke(k2) == null, "ohne Funken in der Welt trotzdem einer im Probekampf")
	if k2: await _ende(spiel, k2)
	print("FUNKEPROBE %d Fehler" % fehler)
	quit(1 if fehler else 0)
