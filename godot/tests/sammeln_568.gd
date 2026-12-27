extends SceneTree
# Mainz 23.12. (Plan 3.4, 568 A; Chef 10.12.: „nicht einfach durch Rüberrennen Sachen eingesammelt … ein aktiver Akt“; 23.12.:
# „ein Icon pushen, nämlich dann das Sammeln-Icon“, Zeichen B der Korb): Heilkraut im Flüsterwald. Drüberlaufen sammelt nichts;
# auf dem Kraut und davor zeigt der Aktionsknopf GATHER; Antippen sammelt genau einmal (+1 bis 3), danach ist das Kraut weg und
# der Knopf zeigt nicht mehr Sammeln. Ohne Kaufmodelle (keine Bewegung) wird sofort gutgeschrieben, mit Modellen nach „Hand am Ding“.
# Aufruf: im Ordner godot mit -s res://tests/sammeln_568.gd; maßgeblich ist die Zeile SAMMELN568.

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	var ok: bool = ist == soll
	print(("gut   " if ok else "FEHLER ") + was + ("" if ok else ": %s statt %s" % [ist, soll]))
	if not ok: fehler += 1

func _initialize() -> void:
	_lauf.call_deferred()

# eine Kachel mit Kraut, frei, mit freiem Feld darunter ohne Kraut, fern von Garrick
func kraut_mit_feld(spiel, ohne: Array) -> Vector2i:
	var k: Karte = spiel.karte
	for y in k.hoehe:
		for x in k.breite:
			var t := Vector2i(x, y)
			if t in ohne or not spiel.kraut_da(t) or not k.begehbar(t): continue
			var u := t + Vector2i(0, 1)
			if not k.begehbar(u) or spiel.kraut_da(u) or not k.ausgang(u).is_empty() or t.distance_to(Vector2i(10, 9)) < 4: continue
			return t
	return Vector2i(-1, -1)

func warte_auf_kraeuter(spiel, vor: int) -> void:
	for i in 200:   # mit Modellen geht er erst zum Kraut (sammel_stand), dann läuft die Bewegung bis „Hand am Ding“; höchstens 10 s
		if spiel.zustand.anzahl("herbs") != vor: return
		await create_timer(0.05).timeout

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("forest", Vector2i(1, 1), "DOWN")
	for i in 3: await process_frame
	if spiel.herde != null:   # wie auftraege_542: kein Tier neben dem Helden
		spiel.herde.aus = true
		for s in spiel.herde.liste: s.queue_free()
		spiel.herde.liste.clear()
	var z: Zustand = spiel.zustand
	var k := kraut_mit_feld(spiel, [])
	pruefe("Kraut mit freiem Feld davor", k.x >= 0, true)
	if k.x < 0:
		_ende(); return
	# 1. Drüberlaufen sammelt nichts
	var vor := z.anzahl("herbs")
	spiel.held.setze(k, "UP")
	for i in 3: await process_frame
	pruefe("über das Kraut gelaufen: nichts gesammelt", [z.anzahl("herbs"), spiel.kraut_da(k)], [vor, true])
	# 2. der Knopf zeigt Sammeln
	pruefe("auf dem Kraut: Knopf Sammeln", [spiel.angebot(k)[0], spiel.ui.angebot], ["GATHER", "GATHER"])
	# 3. Antippen sammelt genau einmal
	spiel._aktion()
	await warte_auf_kraeuter(spiel, vor)
	for i in 3: await process_frame
	var n: int = z.anzahl("herbs") - vor
	pruefe("Antippen sammelt +1 bis 3, Kraut weg", [n >= 1 and n <= 3, spiel.kraut_da(k), spiel.gebiet.kraeuter.has(k)], [true, false, false])
	pruefe("danach kein Sammeln mehr", [spiel.angebot(k)[0] == "GATHER", spiel.ui.angebot == "GATHER"], [false, false])
	var nach := z.anzahl("herbs")
	spiel._aktion()
	for i in 30: await process_frame
	pruefe("zweites Antippen: nichts mehr", z.anzahl("herbs"), nach)
	# 4. vor dem Kraut stehen, Blick zum Kraut: Knopf Sammeln, Antippen sammelt
	var k2 := kraut_mit_feld(spiel, [k])
	pruefe("zweites Kraut mit freiem Feld davor", k2.x >= 0, true)
	if k2.x >= 0:
		for i in 100:   # mit Modellen läuft die Bewegung von 3. noch (bis 2,4 s); solange zählt kein neues Antippen
			if not spiel.held.sammelt(): break
			await create_timer(0.05).timeout
		var feld := k2 + Vector2i(0, 1)
		spiel.held.setze(feld, "UP")
		spiel.held.rotation.y = PI
		for i in 3: await process_frame
		pruefe("vor dem Kraut: Knopf Sammeln", spiel.angebot(feld)[0], "GATHER")
		vor = z.anzahl("herbs")
		spiel._aktion()
		await warte_auf_kraeuter(spiel, vor)
		pruefe("vor dem Kraut: Antippen sammelt", [z.anzahl("herbs") > vor, spiel.kraut_da(k2)], [true, false])
	# 5. Chef 23.12. („nicht immer die gleiche Bewegung“): die Bewegungen der Liste abwechselnd; eine, die im Bau fehlt, wird
	# übersprungen; fehlt jede, wird trotzdem gesammelt (oben: ohne Kaufmodelle hat der Held keine)
	var liste: Array = spiel.sammel_daten()["arten"]["kraut"]["bewegungen"]
	pruefe("Liste Kraut: Pfluecken und Aufheben", liste.map(func(b): return b["name"]), ["Pfluecken", "Aufheben"])
	var beide := func(n: String) -> bool: return true
	var ohne_pf := func(n: String) -> bool: return n != "Pfluecken"
	var keine := func(n: String) -> bool: return false
	var w := func(hat: Callable) -> Array: return range(4).map(func(i): return String(spiel.sammel_wahl(liste, hat, i).get("name", "")))
	pruefe("beide da: abwechselnd", w.call(beide), ["Pfluecken", "Aufheben", "Pfluecken", "Aufheben"])
	pruefe("Pfluecken fehlt im Bau: immer Aufheben", w.call(ohne_pf), ["Aufheben", "Aufheben", "Aufheben", "Aufheben"])
	pruefe("keine da: keine Bewegung", w.call(keine), ["", "", "", ""])
	if not spiel.held.hat_bewegung("Aufheben") and not spiel.held.hat_bewegung("Pfluecken"):
		pruefe("Held ohne jede Bewegung der Liste: trotzdem gesammelt", z.anzahl("herbs") > nach, true)
	else:
		print("Bewegungen des Helden: Pfluecken %s, Aufheben %s" % [spiel.held.hat_bewegung("Pfluecken"), spiel.held.hat_bewegung("Aufheben")])
	# 6. Sokrates 23.12.: gutgeschrieben erst bei „Hand am Ding“, Losgehen vorher bricht ab. Ohne Kaufmodelle bekommt der Held hier
	# (nur im Test) leere Ersatzbewegungen mit den Namen aus sammeln.json; mit Kaufmodellen gelten die echten. Rostock 27.12.: auch der
	# eigene Held (daten/held.bin ohne Kaufpakete) hat keine Sammelbewegung, nur Stehen und Gehen; ergänzt wird, was fehlt
	var h = spiel.held
	if liste.any(func(b): return not h.hat_bewegung(String(b["name"]))): ersatz(h, liste)
	var kr: Array = []
	for i in 3:
		kr.append(kraut_mit_feld(spiel, [k, k2] + kr))
	pruefe("drei Kräuter für den Abbruch", kr.all(func(t): return t.x >= 0), true)
	if kr.all(func(t): return t.x >= 0):
		# (1) stehen bleiben: nicht vor, aber bei „Hand am Ding“
		vor = z.anzahl("herbs")
		var hand := await tippe_bei(spiel, kr[0], liste)
		await create_timer(hand * 0.5).timeout
		pruefe("(1) vor „Hand am Ding“ noch nichts", [z.anzahl("herbs"), spiel.kraut_da(kr[0]), h.sammelt()], [vor, true, true])
		await create_timer(hand * 0.5 + 0.15).timeout
		pruefe("(1) bei „Hand am Ding“ in der Tasche", [z.anzahl("herbs") > vor, spiel.kraut_da(kr[0])], [true, false])
		await create_timer(ERSATZ_S).timeout
		# (2) losgehen vor „Hand am Ding“: nichts, Kraut bleibt, danach erneut sammelbar
		vor = z.anzahl("herbs")
		hand = await tippe_bei(spiel, kr[1], liste)
		await create_timer(hand * 0.4).timeout
		await losgehen(h)
		await create_timer(hand + 0.2).timeout
		pruefe("(2) losgegangen: nichts in der Tasche, Kraut liegt", [z.anzahl("herbs"), spiel.kraut_da(kr[1]), h.sammelt()], [vor, true, false])
		hand = await tippe_bei(spiel, kr[1], liste)
		await create_timer(hand + 0.15).timeout
		pruefe("(2) danach erneut gesammelt", [z.anzahl("herbs") > vor, spiel.kraut_da(kr[1])], [true, false])
		await create_timer(ERSATZ_S).timeout
		# (3) losgehen nach „Hand am Ding“: bleibt gutgeschrieben
		vor = z.anzahl("herbs")
		hand = await tippe_bei(spiel, kr[2], liste)
		await create_timer(hand + 0.15).timeout
		var drin: int = z.anzahl("herbs")
		await losgehen(h)
		await create_timer(0.5).timeout
		pruefe("(3) nach „Hand am Ding“ losgegangen: bleibt gutgeschrieben", [drin > vor, z.anzahl("herbs"), spiel.kraut_da(kr[2])], [true, drin, false])
	_ende()

const ERSATZ_S := 2.0   # Länge der Ersatzbewegungen (länger als jede „Hand am Ding“ in sammeln.json)

# nur im Test: leere Bewegungen (Stehen, Gehen, Rennen und die Sammelbewegungen), wie held.gd sie abfragt, soweit sie dem Helden
# fehlen; ohne AnimationPlayer bekommt er einen
func ersatz(h, liste: Array) -> void:
	if h.anim == null:
		h.anim = AnimationPlayer.new()
		h.add_child(h.anim)
	var ap: AnimationPlayer = h.anim
	if not ap.has_animation_library(""): ap.add_animation_library("", AnimationLibrary.new())
	var neu := []
	for n in ["Stehen", "Gehen", "Rennen"] + liste.map(func(b): return String(b["name"])):
		if ap.has_animation(n): continue
		var a := Animation.new()
		a.length = ERSATZ_S
		ap.get_animation_library("").add_animation(n, a)
		neu.append(n)
	ap.play("Stehen")
	print("Ersatzbewegungen: %s" % [neu])

# vor das Kraut stellen, Blick zum Kraut, antippen; gibt „Hand am Ding“ der gewählten Bewegung
func tippe_bei(spiel, t: Vector2i, liste: Array) -> float:
	for i in 100:   # eine laufende Sammelbewegung (mit Modellen bis 2,4 s) nimmt kein neues Antippen an
		if not spiel.held.sammelt(): break
		await create_timer(0.05).timeout
	spiel.held.setze(t + Vector2i(0, 1), "UP")
	spiel.held.rotation.y = PI
	for i in 3: await process_frame
	var b: Dictionary = spiel.sammel_wahl(liste, spiel.held.hat_bewegung, spiel.sammel_zug)
	spiel._aktion()
	await process_frame
	for i in 100:   # mit Modellen geht er erst zum Kraut (Mainz 23.12., sammel_stand); „Hand am Ding“ zählt ab Beginn der Bewegung
		if spiel.held.sammelt(): break
		await create_timer(0.05).timeout
	print("getippt bei %s: %s, Hand am Ding %.3f s, Bewegung %s" % [t, b.get("name", ""), float(b.get("hand_s", 0.0)), spiel.held.anim.current_animation])
	return float(b.get("hand_s", 0.0))

func losgehen(h) -> void:
	h.richtung = Vector3(0, 0, 1)   # vom Kraut weg
	for i in 6: await process_frame
	h.richtung = Vector3.ZERO

func _ende() -> void:
	print("SAMMELN568 %d Fehler" % fehler)
	quit(1 if fehler else 0)
