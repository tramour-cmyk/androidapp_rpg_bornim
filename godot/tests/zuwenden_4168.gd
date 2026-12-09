extends SceneTree
# 416.8 (Chef 31.10., 20:5x: „NPC dreht sich bei Interaktion zum Helden, nach etwa 10 s ignoriert er ihn wieder und spielt Leerlauf“):
# ohne Bild; im Dorf eine Person, die vom Helden weg blickt, wird angesprochen (spiel.sprich): nach 1,5 s blickt sie zum Helden
# (hoechstens 20 Grad daneben), geht der Held zur Seite, folgt ihr Blick; solange das Gespraech offen ist, bleibt sie zugewandt;
# 10 s nach dem Ende blickt sie wieder wie vorher. Braucht godot/daten wie im Bau. Aufruf: im Ordner godot mit
# -s res://tests/zuwenden_4168.gd -> „ZUWENDEN n Fehler“
# Tests sichten (Chef 08.12., 22:11: „zurück zur Tätigkeit, Test prüft beide Fälle“): einmal eine Person ohne Tätigkeit (blickt danach wie
# vorher), einmal eine mit Tätigkeit (4.3, leute.gd taetig_blick: blickt danach wieder zu ihrer Tätigkeit)

func _initialize() -> void:
	_lauf.call_deferred()

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func warte(s: float) -> void:
	await create_timer(s).timeout

func zum(l: Leute, p: Vector3) -> float:
	return rad_to_deg(absf(angle_difference(l.rotation.y, atan2(p.x - l.global_position.x, p.z - l.global_position.z))))

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("village", Vector2i(11, 7), "DOWN")
	await warte(1.0)   # Tests sichten: erst dann steht fest, wer heute eine Tätigkeit hat (leute.gd setze_taetig)
	await _fall(spiel, true)
	await _fall(spiel, false)
	print("ZUWENDEN %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _taetig(l: Leute) -> bool:
	return not l.taetig.is_empty() and not l.taetig.has("runde")

func _fall(spiel, mit_taetigkeit: bool) -> void:
	var k: Karte = spiel.karte
	var wer: Leute = null
	var stand := Vector2i.ZERO
	var seite := Vector2i.ZERO
	var namen := []
	for l in spiel.leute_liste():
		namen.append("%s%s" % [l.daten.get("id", "?"), "" if l.visible else "(weg)"])
		if wer != null or l.daten.has("tier") or not l.visible or not mit_taetigkeit: continue
		for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
			var q: Vector2i = Vector2i(d.y, d.x)
			if k.begehbar(l.kachel + d) and (k.begehbar(l.kachel + d + q) or k.begehbar(l.kachel + d - q)):
				wer = l; stand = l.kachel + d; seite = q if k.begehbar(l.kachel + d + q) else -q
				break
	if wer == null and not mit_taetigkeit:   # ohne Tätigkeit: Pim ohne Modell an seinem Platz (ohne Bewegungen keine Tätigkeit, leute.gd setze_taetig)
		var alle = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
		for p in alle["karten"]["village"]["leute"]:
			if String(p["id"]) != "pim": continue
			wer = Leute.new(k, {"id": "pim", "x": int(p["x"]), "y": int(p["y"]), "streifen": 0}, spiel.held)
			spiel.add_child(wer)
			wer.position = k.kachel_pos(wer.kachel)
		for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
			var q: Vector2i = Vector2i(d.y, d.x)
			if wer and k.begehbar(wer.kachel + d) and (k.begehbar(wer.kachel + d + q) or k.begehbar(wer.kachel + d - q)):
				stand = wer.kachel + d; seite = q if k.begehbar(wer.kachel + d + q) else -q
				break
		print("ohne gebaute Leute (", namen, "): Pim ohne Modell")
	if wer == null or stand == Vector2i.ZERO:
		pruefe(false, "keine Person %s Tätigkeit mit freiem Platz daneben (%s)" % ["mit" if mit_taetigkeit else "ohne", namen]); return
	print("== %s, %s Tätigkeit" % [wer.daten["id"], "mit" if mit_taetigkeit else "ohne"])
	var weg_vom := atan2(float(-(stand - wer.kachel).x), float(-(stand - wer.kachel).y))   # vom Helden weg
	wer.warte = 99.0          # streift im Test nicht los
	wer.schaut = false        # schaute sie schon zum Helden am Start, gälte ihr alter Blick als „vorher“
	if mit_taetigkeit:        # 4.3: ihre Tätigkeit (karten.json „taetigkeiten“), Blick vom Helden weg wie der Platz es vorgibt
		var n := "gespraech_%s" % wer.daten["id"]
		wer.setze_taetig(n if Karte.taetigkeiten.has(n) else "stand")
		wer.taetig_blick = weg_vom
		pruefe(_taetig(wer), "%s hat eine Tätigkeit (%s)" % [wer.daten["id"], wer.taetig_name])
	wer.blick = weg_vom
	wer.blick_vorher = weg_vom
	wer.rotation.y = weg_vom
	var vorher := wer.blick
	spiel.held.setze(stand, "UP")
	await process_frame
	pruefe(zum(wer, spiel.held.global_position) > 150.0, "%s blickt vorher weg (%.0f Grad)" % [wer.daten["id"], zum(wer, spiel.held.global_position)])
	spiel.sprich(wer)
	await warte(0.6)   # 416.8 (Chef 02.11., 10:52: „ein Ticken schneller“): DREH_ZU 2,5 rad/s, nach 0,6 s noch nicht ganz herum
	if true:
		pruefe(zum(wer, spiel.held.global_position) > 30.0, "nach 0,6 s schon herum, zu flott (%.0f Grad daneben)" % zum(wer, spiel.held.global_position))
	await warte(1.0)   # 180 Grad in 1,3 s (vorher DREH_STEH 1,4 rad/s, 2,2 s)
	pruefe(zum(wer, spiel.held.global_position) < 20.0, "nach 1,6 s zum Helden (%.0f Grad daneben)" % zum(wer, spiel.held.global_position))
	pruefe(Leute.still, "Gespraech offen")
	# der Held tritt zur Seite: der Blick folgt
	spiel.held.setze(stand + seite, "UP")
	await warte(1.5)
	pruefe(zum(wer, spiel.held.global_position) < 20.0, "folgt dem Helden zur Seite (%.0f Grad daneben)" % zum(wer, spiel.held.global_position))
	# Gespraech zu Ende (alle Zeilen weg)
	spiel.szene.clear()
	spiel.ui.textfeld.visible = false   # steuerung.gd spricht()
	await warte(5.0)
	pruefe(zum(wer, spiel.held.global_position) < 20.0, "5 s nach dem Gespraech noch zugewandt (%.0f Grad)" % zum(wer, spiel.held.global_position))
	await warte(8.0)
	if mit_taetigkeit:   # 4.3: nach dem Gespräch zurück an ihre Tätigkeit
		pruefe(_taetig(wer), "%s hat nach dem Gespräch noch ihre Tätigkeit (%s)" % [wer.daten["id"], wer.taetig_name])
		vorher = wer.taetig_blick
	var was := "zur Tätigkeit" if mit_taetigkeit else "wie vorher"
	pruefe(absf(rad_to_deg(angle_difference(wer.rotation.y, vorher))) < 20.0, "13 s nach dem Gespraech wieder %s (%.0f Grad daneben)" % [was, rad_to_deg(absf(angle_difference(wer.rotation.y, vorher)))])
	pruefe(wer.zugewandt_bis == 0, "niemandem mehr zugewandt")
	spiel.held.setze(Vector2i(11, 7), "DOWN")
	await warte(0.5)
