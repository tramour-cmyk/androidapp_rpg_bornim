extends SceneTree
# Bello 28.12. (Fund: drei Kräuter im Flüsterwald ließen sich nicht pflücken, ohne Meldung): jedes Kraut jeder Karte lässt sich pflücken,
# von seiner Kachel und von jeder freien daneben, mit jeder Bewegung aus daten/sammeln.json, die der Held hat. Wie im Spiel: der Knopf
# bietet Sammeln an, ein Tippen, danach ist das Kraut weg, und die Hand war im Moment hand_s am Kraut (werte.json „sammeln_haltung“,
# hand_am_kraut_m). Kommt er zu keiner Stelle hin, pflückt er im Stand; das wird gezählt. Ohne Kaufmodelle fehlen die Bewegungen,
# dann zählt nur das Pflücken. Aufruf: im Ordner godot mit --fixed-fps 30 -s res://tests/kraeuter_alle_568.gd; maßgeblich ist KRAEUTER568.

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var liste: Array = spiel.sammel_daten()["arten"]["kraut"]["bewegungen"]
	var grenze := float(BrsHeld.lade()["sammeln_haltung"]["pruefung"]["hand_am_kraut_m"])
	var kraeuter := 0
	var versuche := 0
	var im_stand := 0
	for id: String in Karte.namen.keys():
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"].get(id, {})
		if String(j.get("art", "")) != "FOREST": continue
		spiel.zustand.gepflueckt.clear()
		spiel.betrete(id, Vector2i(1, 1), "DOWN")
		for i in 3: await process_frame
		while spiel.ui.spricht(): spiel.ui.weiter()
		if spiel.herde:
			spiel.herde.aus = true
			for s in spiel.herde.liste: s.queue_free()
			spiel.herde.liste.clear()
		var kr := {}
		for x in spiel.karte.breite:
			for y in spiel.karte.hoehe:
				if spiel.karte.zeichen(Vector2i(x, y)) == "f": kr[Vector2i(x, y)] = true
		kraeuter += kr.size()
		for tag in 40:     # jeden Tag wachsen andere
			if kr.is_empty(): break
			spiel.zustand.tag += 1
			spiel.zustand.gepflueckt.clear()
			for t: Vector2i in kr.keys():
				spiel.zustand.gepflueckt.clear()
				if not spiel.kraut_da(t): continue
				kr.erase(t)
				for d in [Vector2i.ZERO, Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
					if not spiel.karte.begehbar(t + d) or not spiel.karte.ausgang(t + d).is_empty(): continue
					for zug in liste.size():
						var bw: Dictionary = spiel.sammel_wahl(liste, spiel.held.hat_bewegung, zug)
						if zug > 0 and bw == spiel.sammel_wahl(liste, spiel.held.hat_bewegung, 0): continue
						var e: Array = await _pfluecke(spiel, t, d, zug, bw)
						if e.is_empty(): continue
						versuche += 1
						if e[0] and e[2]: im_stand += 1
						elif not e[0] or e[1] > grenze:
							fehler += 1
							print("FEHLER %s, Kraut %s, Held auf %s, %s: %s" % [id, t, t + d, bw.get("name", "ohne Bewegung"), "nicht gepflückt" if not e[0] else "Hand %.2f m daneben" % e[1]])
		for t in kr:
			fehler += 1
			print("FEHLER %s, Kraut %s wächst an keinem Tag" % [id, t])
	if versuche == 0:
		fehler += 1
		print("FEHLER kein Kraut gefunden")
	print("KRAEUTER568 %d Kräuter, %d Versuche, %d im Stand, Bewegungen %s: %d Fehler" % [kraeuter, versuche, im_stand,
		liste.map(func(b): return String(b["name"])).filter(spiel.held.hat_bewegung), fehler])
	quit(1 if fehler else 0)

## [gepflückt, Hand waagrecht vom Kraut im Moment hand_s (m), im Stand ohne einen Schritt und Hand nicht am Kraut]; leer, wenn der Knopf etwas anderes anbietet
func _pfluecke(spiel, t: Vector2i, d: Vector2i, zug: int, bw: Dictionary) -> Array:
	var h = spiel.held
	h.richtung = Vector3(0, 0, 0.2)     # bricht die vorige Bewegung ab
	await process_frame
	h.richtung = Vector3.ZERO
	for i in 60:
		if not h.sammelt() and not spiel.sammel_hin and h.wende == "": break
		await process_frame
	# nur dieses Kraut steht: der Knopf nimmt sonst das vor dem Helden zuerst
	for x in spiel.karte.breite:
		for y in spiel.karte.hoehe: spiel.zustand.gepflueckt["%s:%d:%d" % [spiel.karte.id, x, y]] = spiel.kraut_heute()
	spiel.zustand.gepflueckt.erase("%s:%d:%d" % [spiel.karte.id, t.x, t.y])
	spiel.kraeuter_neu()
	h.setze(t + d, "DOWN")
	if d != Vector2i.ZERO: h.rotation.y = atan2(-d.x, -d.y)
	for i in 2: await process_frame
	if spiel.angebot(t + d)[0] != "GATHER": return []
	spiel.sammel_zug = zug
	var von: Vector3 = h.position
	spiel._aktion()
	var weit := 0.0
	for i in 200:
		await process_frame
		if not bw.is_empty() and h.sammelt() and h.anim.current_animation == String(bw["name"]) and h.anim.current_animation_position <= float(bw["hand_s"]) + 0.04:
			weit = _hand(spiel, t)
		if not spiel.kraut_da(t): return [true, weit, weit > 0.05 and h.position.distance_to(von) < 0.01]
	return [false, 0.0, false]

func _hand(spiel, t: Vector2i) -> float:
	var sk := Gebiet.finde(spiel.held.modell, "Skeleton3D") as Skeleton3D
	var m := Vector3.ZERO
	for bn in ["index_01_r", "middle_01_r", "pinky_01_r"]: m += (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(bn))).origin / 3.0
	var k: Vector3 = spiel.gebiet.to_global(spiel.gebiet.kraut_lage(t))
	return Vector2(m.x - k.x, m.z - k.z).length()
