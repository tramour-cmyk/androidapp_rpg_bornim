extends SceneTree
# 509 Film (unter 30 s): Frösche und Libellen am Teich im Flüsterwald, aus der Spielkamera bei Tag. Der Held steht gut 3 m vom
# ersten Frosch: Frösche sitzen und atmen, Libellen stehen und schießen über dem Wasser; dann geht er ans Ufer, der Frosch springt
# ins Wasser (Ringe); er geht zurück, der Frosch taucht auf, schwimmt und klettert hinaus. Mit --write-movie aufnehmen (godot.yml
# „Teichfilm 509“); MESS=1 ohne Bild: druckt je Abschnitt Lage des Froschs und ob Frosch und Libellen im Bild sind (G1).

var spiel
var frames := 0

func _initialize() -> void:
	_lauf.call_deferred()

func _process(_dt: float) -> bool:
	frames += 1
	return false

func _warte(s: float) -> void:
	await create_timer(s).timeout

func _blick(v: Vector2) -> String:
	if absf(v.x) > absf(v.y): return "RIGHT" if v.x > 0 else "LEFT"
	return "DOWN" if v.y > 0 else "UP"

func _im_bild(p: Vector3) -> bool:
	var cam: Camera3D = root.get_viewport().get_camera_3d()
	if cam == null or cam.is_position_behind(p): return false
	var s := cam.unproject_position(p)
	var r := root.get_viewport().get_visible_rect().size
	return s.x > 8 and s.y > 8 and s.x < r.x - 8 and s.y < r.y - 8

func _mess(was: String, t: Teichleben, f: Dictionary) -> void:
	var lagen := ["sitzt", "springt", "unter", "taucht auf", "schwimmt", "klettert"]
	var fn: Node3D = f["n"]
	var lib := t.libellen.map(func(l): return _im_bild((l["n"] as Node3D).global_position))
	var cam: Camera3D = root.get_viewport().get_camera_3d()
	var sp := cam.unproject_position(fn.global_position) if cam else Vector2.ZERO
	print("Teich 509 %s: Frosch bei %s am Schirm" % [was, sp])
	print("Teich 509 %s: Frosch %s, im Bild %s, Libellen im Bild %s, Held %s" % [was, lagen[int(f["lage"])], _im_bild(fn.global_position), lib, spiel.held.kachel])

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.ui.mess.visible = false
	spiel.ui.oben.visible = false
	spiel.zustand.minuten = 10 * 60
	spiel.betrete("forest", Vector2i(9, 30), "UP")
	if spiel.herde: spiel.herde.aus = true
	await _warte(1.0)
	var t: Teichleben = spiel.gebiet.teich
	if t == null or t.froesche.is_empty():
		print("Teich 509 FEHLER: kein Teichleben im Wald (%s)" % ("kein Knoten" if t == null else "keine Frösche"))
		quit(1); return
	print("Teich 509: %d Frösche, %d Libellen" % [t.froesche.size(), t.libellen.size()])
	# Ulrich 13.12.: der Frosch am weitesten vom Kartenrand (am Rand schiebt die Kamera den Ausschnitt zurück in die Karte)
	var f: Dictionary = t.froesche[0]
	var km: Karte = spiel.karte
	var bester := -1.0
	for g in t.froesche:
		var q: Vector2 = g["ufer"] / Karte.TS
		var r := minf(minf(q.x, km.breite - q.x), minf(q.y, km.hoehe - q.y))
		print("Teich 509 Frosch bei Kachel %s, %.1f Kacheln vom Rand" % [q.floor(), r])
		if r > bester: bester = r; f = g
	if OS.get_environment("FROSCH") != "": f = t.froesche[int(OS.get_environment("FROSCH"))]   # Ulrich: einen bestimmten zeigen
	var u: Vector2 = f["ufer"]; var wv: Vector2 = f["wasser"]
	var weg := (u - wv).normalized()
	var k: Karte = spiel.karte
	# Stand: gut 3 m vom Frosch landeinwärts, auf begehbarem Feld
	var start := Vector2i(-1, -1)
	for d in [4.0, 4.4, 3.8, 4.8, 3.6]:   # Ulrich 13.12.: weiter als ZURUECK (3,26 m), sonst taucht er nie auf
		for dreh in [0.0, 0.4, -0.4, 0.8, -0.8]:
			var p: Vector2 = u + weg.rotated(float(dreh)) * float(d)
			var kt: Vector2i = k.pos_kachel(Vector3(p.x, 0, p.y))
			if k.begehbar(kt): start = kt; break
		if start.x >= 0: break
	if start.x < 0:
		print("Teich 509 FEHLER: kein Standplatz beim Frosch"); quit(1); return
	spiel.held.setze(start, _blick(-weg))
	spiel.kamera.zoom = float(OS.get_environment("ZOOM")) if OS.get_environment("ZOOM") != "" else 3.4   # Ulrich 13.12.: näher (G4), Fingerzoom wie im Spiel
	# Ulrich 13.12.: die Spielkamera blickt auf die Mitte zwischen Held und Frosch statt auf den Helden (G4: Gegenstand gut sichtbar)
	var anker := Node3D.new()
	spiel.add_child(anker)
	anker.global_position = spiel.held.global_position * 0.3 + Vector3(u.x, 0, u.y) * 0.7
	spiel.kamera.ziel = anker
	spiel.kamera.springe()
	spiel.ui.textfeld.visible = false
	await _warte(6.0)
	_mess("Stand", t, f)
	if OS.get_environment("PROBEBILD") != "":   # Ulrich 13.12.: Probebild vom Stand vor dem Filmlauf (DESIGN-ABNAHME „Vor jeder Vorlage“)
		await RenderingServer.frame_post_draw
		root.get_viewport().get_texture().get_image().save_png(OS.get_environment("PROBEBILD"))
		quit(0); return
	# ans Ufer: der Frosch springt
	spiel.held.geh_zu(k.kachel_pos(k.pos_kachel(Vector3(u.x, 0, u.y))))   # aufs Feld des Froschs (Ufer, begehbar)
	await _warte(4.0)
	_mess("am Ufer", t, f)
	spiel.held.geh_zu(k.kachel_pos(start))
	await _warte(14.0)
	_mess("zurück", t, f)
	await _warte(4.0)
	_mess("Ende", t, f)
	print("Teich 509 Film fertig, %d Bilder" % frames)
	quit(0)
