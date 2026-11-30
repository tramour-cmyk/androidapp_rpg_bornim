extends SceneTree
# 1720 (Chef 18.11., 23:14, Bilder t300.3 Wald, t300.4 Hoehle): „Vordergrund deckt bis zur halben Bildflaeche schwarz ab (Baumkronen,
# Felswand); Spielflaeche bleibt sichtbar“. Misst je Stelle in der Spielkamera (540 x 1170 wie am Handy, mittags, ohne Bedienleiste),
# wie viel der gesehenen Spielflaeche um den Helden fast schwarz erscheint: Bodenpunkte (3 x 3 je Kachel) auf jeder begehbaren Kachel
# im Umkreis von 6 Kacheln, die der Held gerade sieht (Nebel 2 = in Sicht: dort malt der Nebel nichts), auf das Bild gerechnet.
# Getrennt gezaehlt (nur zur Auskunft, nicht fuer Rot): Bodenpunkte auf gesehenen Kacheln ausser Sicht (Nebel 1) und auf nie gesehenen
# (Nebel 0, bleibt nach der Spielregel schwarz). Mitte ist die Kachel des Helden, bei dorf_blatt_19_15 die Kachel der Kamera (19/15).
# Fast schwarz: hellster Farbkanal unter 20 von 255. Begruendung: der Nebel malt Schwarz, das die Anpassung der Umgebung zum dunkelsten
# Ton des Spiels hebt (nebel.gdshader: 14,14,14 wie Tusche und Randdunkel, Hoehle 0); beleuchteter Boden liegt mittags weit darueber
# (gemessen 1720, Rueckmeldung). Rot, wenn an einer Stelle mehr als GRENZE der Bodenpunkte fast schwarz sind.
# Aufruf im Ordner godot: xvfb-run -a -s "-screen 0 540x1170x24" godot --path . --rendering-method mobile --resolution 540x1170
#   -s res://tests/vordergrund_1720.gd -- [--aus=<ordner>] [--nebel=aus] [--loch=aus] [--vorn=A|B] [--stelle=<name>]
# --aus: Bilder je Stelle (fuer alt/A/B); --nebel=aus: Testmodus.alles_sichtbar (Sichtlinie aus); --loch=aus: kein Loch im Laub
# und in der Felswand; --vorn: Gebiet.vorn (A dunkel durchscheinend, B ausgeblendet; ohne: wie im Spiel).

const DUNKEL := 20          # hellster Kanal darunter: fast schwarz (siehe Kopf)
const GRENZE := 0.10        # Anteil fast schwarzer Bodenpunkte, ab dem die Stelle rot ist
const UMKREIS := 6          # Kacheln um den Helden (Sicht am Tag 5,2, Fackel 6,5: nebel.gd)
# Stellen des Auftrags 1720 (5. Umsetzen): Wald 11/19 und 9/12, Hoehle Krogg, Hoehle 10/9 mit Fackel, Dorf 12/12, Dorf mit Kamera der
# Pruefblaetter (spiel.gd leute_blatt: Kamera auf Kachel 19/15, Held 25/9; 2124 Teil 2)
const STELLEN := [["wald_11_19", "forest", Vector2i(11, 19)], ["tiefwald_9_12", "deep_forest", Vector2i(9, 12)],
	["hoehle_krogg", "station", "Krogg"], ["hoehle_10_9", "cave", Vector2i(10, 9)], ["dorf_12_12", "village", Vector2i(12, 12)],
	["dorf_blatt_19_15", "village", Vector2i(25, 9)]]


func _initialize() -> void: _lauf.call_deferred()


func _arg(k: String, d := "") -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="): return a.substr(k.length() + 3)
	return d


func _lauf() -> void:
	var aus := _arg("aus")
	if aus != "": DirAccess.make_dir_recursive_absolute(aus)
	Gebiet.ohne_loch = _arg("loch") == "aus"
	Gebiet.vorn = _arg("vorn")
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	Herde.beachten_nicht = true
	var rot := 0
	var gezaehlt := 0
	for s in STELLEN:
		if _arg("stelle") != "" and _arg("stelle") != s[0]: continue
		spiel.zustand.minuten = 12 * 60
		if s[1] == "station": await spiel.test_tat("station", [s[2]])
		else: spiel.betrete(s[1], s[2], "DOWN")
		await create_timer(1.5).timeout
		for i in 80:
			if not spiel.ui.spricht() and spiel.szene.is_empty(): break
			spiel.ui.naechste()
			await process_frame
		spiel.zustand.minuten = 12 * 60
		spiel.licht_nach_uhr(true)
		if s[0] == "hoehle_10_9": spiel.held.fackel_neu(true, false, true)   # t300.4: mit Fackel
		spiel.ui.mess.visible = false
		spiel.ui.oben.visible = false
		spiel.ui.leiste.visible = false
		# Sichtlinie aus erst jetzt (Lauf 46455054431: vorher kamen sichtbare Monster heran, Kampf statt Bild)
		Testmodus.alles_sichtbar = _arg("nebel") == "aus"
		if s[0] == "dorf_blatt_19_15":   # wie leute_blatt: Kamera auf 19/15, der Held bleibt auf 25/9
			var ziel := Node3D.new()
			spiel.add_child(ziel)
			ziel.position = spiel.karte.kachel_pos(Vector2i(19, 15))
			spiel.kamera.ziel = ziel
			spiel.kamera.springe()
		for i in 60: await process_frame
		var img: Image = root.get_texture().get_image()
		var m := _messen(spiel, img, Vector2i(19, 15) if s[0] == "dorf_blatt_19_15" else spiel.held.kachel)
		var draw := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var ist_rot: bool = m[1] > 0 and float(m[0]) / m[1] > GRENZE
		if m[1] > 0: gezaehlt += 1
		if ist_rot: rot += 1
		print("VORN1720 %s karte=%s held=%s sicht_schwarz=%d/%d (%.0f %%) gesehen_schwarz=%d/%d nie_schwarz=%d/%d bild_schwarz=%.0f %% aufrufe=%d %s" % [
			s[0], spiel.karte.id, spiel.held.kachel, m[0], m[1], 100.0 * m[0] / maxi(m[1], 1), m[4], m[5], m[6], m[7], 100.0 * m[2], draw,
			"ROT" if ist_rot else ("ohne Bodenpunkt im Bild" if m[1] == 0 else "gut")])
		if aus != "":
			img.save_png("%s/%s.png" % [aus, s[0]])
			var f := FileAccess.open("%s/%s.txt" % [aus, s[0]], FileAccess.WRITE)
			f.store_string("%d %d %d\n%s" % [m[0], m[1], draw, " ".join(m[3])])
	print("VORN1720 ENDE rot=%d gezaehlt=%d" % [rot, gezaehlt])
	quit(1 if rot > 0 else 0)


# [fast schwarze Bodenpunkte in Sicht, Bodenpunkte in Sicht im Bild, Anteil fast schwarzer Bildpunkte im ganzen Bild,
#  Liste "x,y,Nebel,0|1", schwarz/alle gesehen ausser Sicht, schwarz/alle nie gesehen]
func _messen(spiel, img: Image, h: Vector2i) -> Array:
	var cam: Camera3D = root.get_viewport().get_camera_3d()
	var y0: float = spiel.held.global_position.y
	var n := [0, 0, 0]          # je Nebelwert 0 nie gesehen, 1 gesehen, 2 in Sicht
	var schwarz := [0, 0, 0]
	var punkte: Array = []
	for dy in range(-UMKREIS, UMKREIS + 1):
		for dx in range(-UMKREIS, UMKREIS + 1):
			var t := h + Vector2i(dx, dy)
			if dx * dx + dy * dy > UMKREIS * UMKREIS or not spiel.karte.begehbar(t): continue
			var nb: int = spiel.nebel.nebel(t.x, t.y) if spiel.nebel.an and not Testmodus.alles_sichtbar else 2
			var c: Vector3 = spiel.karte.kachel_pos(t)
			for j in 3:
				for i in 3:
					var p := Vector3(c.x + (i - 1) * 0.3 * Karte.TS, y0, c.z + (j - 1) * 0.3 * Karte.TS)
					if cam.is_position_behind(p): continue
					# Lauf 46455054431: unproject_position rechnet im Bild des Projekts (1080x2340, canvas_items), das Bild ist 540x1170
					var q := cam.unproject_position(p) * Vector2(img.get_size()) / cam.get_viewport().get_visible_rect().size
					var x := int(q.x); var y := int(q.y)
					if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
					var col := img.get_pixel(x, y)
					var d := maxf(col.r, maxf(col.g, col.b)) * 255.0 < DUNKEL
					n[nb] += 1
					if d: schwarz[nb] += 1
					punkte.append("%d,%d,%d,%d" % [x, y, nb, 1 if d else 0])
	var ganz := 0
	for y in range(0, img.get_height(), 4):
		for x in range(0, img.get_width(), 4):
			var col := img.get_pixel(x, y)
			if maxf(col.r, maxf(col.g, col.b)) * 255.0 < DUNKEL: ganz += 1
	return [schwarz[2], n[2], float(ganz) / ((img.get_height() / 4) * (img.get_width() / 4)), punkte, schwarz[1], n[1], schwarz[0], n[0]]
