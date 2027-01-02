extends SceneTree
# K1-163 (Fund K1-162, 02.01.): Wer neben Lyra gespeichert hatte, stand nach dem Laden in Graks neuer Truhe und kam nicht mehr weg.
# A im Spiel: auf dem Feld der Truhe und des Ambosses ankommen, dann mit dem Stick wirklich gehen. B alle Karten: jedes gesperrte Feld
# führt auf ein freies, von dem ein Ausgang erreichbar ist; freie Felder und jede gewöhnliche Ankunft bleiben, wie sie sind.
# Aufruf im Ordner godot: --headless --path . --fixed-fps 30 -s res://tests/laden_gesperrt_k1_163.gd -> „LADEN_K1_163 n Fehler“
var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var spiel: Node = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await process_frame
	for fall: Array in [["cave", "cave_4"], ["village", "@"]]:
		var k := Karte.lade(String(fall[0]), {})
		var t := _feld(k, String(fall[1]))
		pruefe(t.x >= 0 and not k.begehbar(t), "%s: das Feld von %s ist gesperrt" % fall)
		spiel.betrete(String(fall[0]), t, "DOWN")
		for i: int in 3: await process_frame
		pruefe(spiel.karte.begehbar(spiel.held.kachel), "%s: der Held steht auf freiem Boden, ist auf %s" % [fall[0], spiel.held.kachel])
		var weg := 0.0
		for r: Vector3 in [Vector3.BACK, Vector3.FORWARD, Vector3.LEFT, Vector3.RIGHT]:
			var von: Vector3 = spiel.held.position
			spiel.held.richtung = r
			for i: int in 15: await process_frame
			spiel.held.richtung = Vector3.ZERO
			weg = maxf(weg, von.distance_to(spiel.held.position))
		pruefe(weg > 0.3, "%s: er kann gehen, weitester Weg %.2f m" % [fall[0], weg])
	spiel.queue_free()
	await process_frame
	var felder := 0
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	for id: String in alle["karten"]: felder += _karte(id)
	pruefe(felder > 1000, "alle Karten abgesucht, %d Felder" % felder)
	print("LADEN_K1_163 %d Fehler (%d Felder)" % [fehler, felder])
	quit(1 if fehler else 0)

func _feld(k: Karte, was: String) -> Vector2i:
	for y: int in k.hoehe:
		for x: int in k.breite:
			if k.zeichen(Vector2i(x, y)) == was: return Vector2i(x, y)
	for tr: Dictionary in k.daten.get("kisten", []):
		if String(tr.get("id", "")) == was: return Vector2i(int(tr["x"]), int(tr["y"]))
	return Vector2i(-1, -1)

func _karte(id: String) -> int:
	var k := Karte.lade(id, {})
	# von jedem Ausgang aus erreichbar
	var offen: Array[Vector2i] = []
	var da := {}
	for a: Vector2i in k.ausgaenge: offen.append(a); da[a] = true
	while not offen.is_empty():
		var v: Vector2i = offen.pop_back()
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not da.has(v + d) and k.begehbar(v + d):
				da[v + d] = true
				offen.append(v + d)
	var n := 0
	for y: int in k.hoehe:
		for x: int in k.breite:
			var t := Vector2i(x, y)
			var z := k.ankunft(t)
			n += 1
			if k.begehbar(t) or k.tuer(t): pruefe(z == t, "%s %s: freies Feld verschoben nach %s" % [id, t, z])
			else: pruefe(k.begehbar(z) and da.has(z), "%s %s: landet auf %s ohne Weg hinaus" % [id, t, z])
	for a: Dictionary in k.daten["ausgaenge"]:
		if not a.get("ziel") is Dictionary: continue
		var o: Dictionary = a["ziel"]
		var ziel := Vector2i(int(o["x"]), int(o["y"]))
		var kz := Karte.lade(String(o["karte"]), {})
		pruefe(kz.ankunft(ziel) == ziel, "%s: Ankunft %s %s verschoben" % [id, o["karte"], ziel])
	return n
