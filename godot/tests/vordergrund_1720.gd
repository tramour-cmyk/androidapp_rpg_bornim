extends SceneTree
# 1720 (Chef 18.11., 23:14, Bilder t300.3 Wald, t300.4 Hoehle): „Vordergrund deckt bis zur halben Bildflaeche schwarz ab (Baumkronen,
# Felswand); Spielflaeche bleibt sichtbar“. Chef 30.11., 20:19 (1720 A): Messung ueber die ganze Spielflaeche um den Helden, je Schalter
# (Nebel, Licht, Vordergrund) ohne Kampf. Misst je Stelle in der Spielkamera (540 x 1170 wie am Handy, mittags, ohne Bedienleiste):
# Bodenpunkte (3 x 3 je Kachel) auf jeder begehbaren Kachel der Karte, deren Punkt im Bild 540 x 1170 liegt (ganze sichtbare
# Spielflaeche), getrennt nach Nebel der Kachel (0 nie gesehen, 1 gesehen, 2 in Sicht; Nebel der Karte, auch wenn der Schalter Nebel aus
# ihn nicht malt). Mitte (nur fuer die Liste) ist die Kachel des Helden, bei dorf_blatt_19_15 die Kachel der Kamera (19/15).
# Fast schwarz: hellster Farbkanal unter 20 von 255 (nebel.gdshader malt 14,14,14 wie Tusche und Randdunkel, Hoehle 0; beleuchteter
# Boden liegt mittags weit darueber). Rot, wenn an einer Stelle mehr als GRENZE der Bodenpunkte in Sicht (Nebel 2) fast schwarz sind.
# Ohne Kampf: die Herde ruht (Herde.aus, angehalten) vor dem ersten Bild; je Stelle stehen Kampf und Zahl der Monster im Protokoll.
# Aufruf im Ordner godot: xvfb-run -a -s "-screen 0 1080x2340x24" godot --path . --rendering-method mobile --resolution 540x1170
#   -s res://tests/vordergrund_1720.gd -- [--aus=<ordner>] [--sicht=aus] [--licht=mittag] [--loch=aus] [--vorn=A|B] [--stelle=<name>]
# Schalter (je Lauf eines Godot-Prozesses): --sicht=aus Testmodus.alles_sichtbar (kein Nebel, keine Sichtlinie; nicht --nebel=: das
# startet den Bildlauf spiel.gd 505c, der den Helden zu den Ausgaengen fuehrt, Lauf 46455054431 und lokal 01.12.); --licht=mittag Hoehle
# und Grundriss wie draussen am Mittag; --loch=aus kein Loch im Laub und in der Felswand; --vorn Gebiet.vorn (A dunkel durchscheinend,
# B ausgeblendet; ohne: wie im Spiel). --aus: Bild und Bodenpunkte je Stelle (<stelle>.png, <stelle>.txt: Kopf, dann x,y,Nebel,schwarz).

const DUNKEL := 20          # hellster Kanal darunter: fast schwarz (siehe Kopf)
const GRENZE := 0.10        # Anteil fast schwarzer Bodenpunkte in Sicht, ab dem die Stelle rot ist
const SUCHE := 16           # Kacheln um die Mitte, deren Punkte auf das Bild gerechnet werden (Bild zeigt hoechstens etwa 12 hoch)
# Stellen des Auftrags 1720 (5. Umsetzen): Wald 11/19, Tiefwald 9/12, Hoehle Krogg, Hoehle 10/9 mit Fackel, Dorf 12/12, Dorf mit
# Kamera der Pruefblaetter (spiel.gd leute_blatt: Kamera auf 19/15, Held 25/9), bild_2127 (2140: Dorf 19/15 Blick nach oben, Kamera nah)
const STELLEN := [["wald_11_19", "forest", Vector2i(11, 19)], ["tiefwald_9_12", "deep_forest", Vector2i(9, 12)],
	["hoehle_krogg", "station", "Krogg"], ["hoehle_10_9", "cave", Vector2i(10, 9)], ["dorf_12_12", "village", Vector2i(12, 12)],
	["dorf_blatt_19_15", "village", Vector2i(25, 9)], ["bild_2127", "village", Vector2i(19, 15)]]


func _initialize() -> void: _lauf.call_deferred()


func _arg(k: String, d := "") -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="): return a.substr(k.length() + 3)
	return d


func _ruhe(spiel) -> void:   # ohne Kampf: Monster stehen still und beachten den Helden nicht
	Herde.beachten_nicht = true
	if spiel.herde:
		spiel.herde.aus = true
		spiel.herde.process_mode = Node.PROCESS_MODE_DISABLED


func _lauf() -> void:
	var aus := _arg("aus")
	if aus != "": DirAccess.make_dir_recursive_absolute(aus)
	Gebiet.ohne_loch = _arg("loch") == "aus"
	Gebiet.vorn = _arg("vorn")
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var rot := 0
	var gezaehlt := 0
	for s in STELLEN:
		if _arg("stelle") != "" and _arg("stelle") != s[0]: continue
		Testmodus.alles_sichtbar = false
		spiel.zustand.minuten = 12 * 60
		if s[1] == "station": await spiel.test_tat("station", [s[2]])
		else: spiel.betrete(s[1], s[2], "UP" if s[0] == "bild_2127" else "DOWN")
		_ruhe(spiel)
		await create_timer(1.5).timeout
		for i in 80:
			if not spiel.ui.spricht() and spiel.szene.is_empty(): break
			spiel.ui.naechste()
			await process_frame
		_ruhe(spiel)
		# Mittag wie bild_2127 (licht_nach_uhr wirkt mit Argumenten nicht)
		spiel.zustand.minuten = 12 * 60
		if _arg("licht") == "mittag":
			spiel.licht.innen = false
			spiel.licht.hoehle = false
		spiel.licht.ziel = 0.0
		spiel.licht.stelle(0.0)
		if s[0] == "hoehle_10_9": spiel.held.fackel_neu(true, false, true)   # t300.4: mit Fackel
		for n in ["mess", "oben", "leiste", "textfeld"]:
			var k = spiel.ui.get(n)
			if k: k.visible = false
		Testmodus.alles_sichtbar = _arg("sicht") == "aus"
		var mitte: Vector2i = spiel.held.kachel
		if s[0] == "dorf_blatt_19_15":   # wie leute_blatt: Kamera auf 19/15, der Held bleibt auf 25/9
			var ziel := Node3D.new()
			spiel.add_child(ziel)
			ziel.position = spiel.karte.kachel_pos(Vector2i(19, 15))
			spiel.kamera.ziel = ziel
			spiel.kamera.springe()
			mitte = Vector2i(19, 15)
		if s[0] == "bild_2127":   # wie probe/bild_2127.gd: Kamera nah
			spiel.kamera.nah = true
			spiel.kamera.zoom = spiel.kamera.NAH
			spiel.kamera.springe()
		for i in 60: await process_frame
		await RenderingServer.frame_post_draw
		var img: Image = root.get_texture().get_image()
		var m := _messen(spiel, img, mitte)
		var draw := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var monster: int = spiel.herde.liste.size() if spiel.herde else 0
		var sp: Array = m[0]
		var al: Array = m[1]
		var ist_rot: bool = al[2] > 0 and float(sp[2]) / al[2] > GRENZE
		if al[2] > 0: gezaehlt += 1
		if ist_rot: rot += 1
		var kopf := "VORN1720 %s karte=%s held=%s mitte=%s sicht=%d/%d (%.0f %%) gesehen=%d/%d nie=%d/%d bild_schwarz=%.0f %% aufrufe=%d kampf=%s monster=%d %s" % [
			s[0], spiel.karte.id, spiel.held.kachel, mitte, sp[2], al[2], 100.0 * sp[2] / maxi(al[2], 1), sp[1], al[1], sp[0], al[0],
			100.0 * m[2], draw, spiel.kampf_laeuft, monster, "ROT" if ist_rot else ("ohne Bodenpunkt in Sicht" if al[2] == 0 else "gut")]
		print(kopf)
		if aus != "":
			img.save_png("%s/%s.png" % [aus, s[0]])
			var f := FileAccess.open("%s/%s.txt" % [aus, s[0]], FileAccess.WRITE)
			f.store_string(kopf + "\n" + "\n".join(m[3]) + "\n")
	print("VORN1720 ENDE rot=%d gezaehlt=%d" % [rot, gezaehlt])
	quit(1 if rot > 0 else 0)


# [schwarz je Nebel 0/1/2, alle je Nebel 0/1/2, Anteil fast schwarzer Bildpunkte im ganzen Bild, Liste "x,y,Nebel,0|1"]
func _messen(spiel, img: Image, h: Vector2i) -> Array:
	var cam: Camera3D = root.get_viewport().get_camera_3d()
	var y0: float = spiel.held.global_position.y
	var n := [0, 0, 0]
	var schwarz := [0, 0, 0]
	var punkte: Array = []
	# unproject_position rechnet im Bild des Projekts (1080x2340, canvas_items), das Bild ist 540x1170 (Lauf 46455054431, Florian 18:12):
	# erst umrechnen, dann die Grenzen im Bild pruefen
	var faktor := Vector2(img.get_size()) / cam.get_viewport().get_visible_rect().size
	for dy in range(-SUCHE, SUCHE + 1):
		for dx in range(-SUCHE, SUCHE + 1):
			var t := h + Vector2i(dx, dy)
			if not spiel.karte.begehbar(t): continue
			var nb: int = spiel.nebel.nebel(t.x, t.y) if spiel.nebel and spiel.nebel.an else 2
			var c: Vector3 = spiel.karte.kachel_pos(t)
			for j in 3:
				for i in 3:
					var p := Vector3(c.x + (i - 1) * 0.3 * Karte.TS, y0, c.z + (j - 1) * 0.3 * Karte.TS)
					if cam.is_position_behind(p): continue
					var q := cam.unproject_position(p) * faktor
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
	return [schwarz, n, float(ganz) / ((img.get_height() / 4) * (img.get_width() / 4)), punkte]
