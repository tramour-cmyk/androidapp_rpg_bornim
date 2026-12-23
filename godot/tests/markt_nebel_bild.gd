extends SceneTree
# 4.3 Fund „Nebel am Markt, unterer Bildteil schwarz“ (Plan 4.3, 08.12.): Ursache am Bild belegen. Kein Test in den Läufen, nur
# Werkzeug am Rechner. Drei Bilder aus der Spielkamera am Markt, Tag: (1) Held direkt auf den Markt gesetzt wie in den Filmen der
# Leute am Markt (film_markt_leute.gd, kein Weg vorher), (2) derselbe Platz, nachdem der Held vom Südausgang über den Markt gegangen
# ist, (3) Sichtlinie aus (Testmodus „alles_sichtbar“). Je Bild zählt NEBELZAHL, wie viele Kacheln im Bild nie gesehen sind.
# Aufruf im Ordner godot:
#   godot --rendering-method mobile --path . --resolution 540x1170 -s res://tests/markt_nebel_bild.gd -- --aus=<ordner>
const PLATZ := Vector2i(17, 14)   # wie film_markt_leute.gd „stand“
const WEG := [Vector2i(17, 30), Vector2i(17, 26), Vector2i(17, 22), Vector2i(17, 18), Vector2i(17, 16), Vector2i(17, 14)]
var spiel


func _initialize() -> void: _lauf.call_deferred()


func _nie_gesehen_im_bild() -> int:
	var cam: Camera3D = spiel.kamera.get_viewport().get_camera_3d()
	var g: Vector2 = spiel.get_viewport().get_visible_rect().size
	var n := 0
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var p: Vector2 = cam.unproject_position(spiel.karte.kachel_pos(Vector2i(x, y)))
			if p.x < 0 or p.y < 0 or p.x > g.x or p.y > g.y: continue
			if spiel.nebel.nebel(x, y) == 0: n += 1
	return n


func _bild(aus: String, name: String) -> void:
	spiel.kamera.springe()
	await create_timer(1.5).timeout
	spiel.ui.textfeld.visible = false
	await spiel.knips("%s/%s.png" % [aus, name])
	print("NEBELZAHL %s nie gesehen im Bild: %d, Held %s" % [name, _nie_gesehen_im_bild(), spiel.held.kachel])


func _lauf() -> void:
	var aus := "/tmp"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
	DirAccess.make_dir_recursive_absolute(aus)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 10 * 60
	spiel.betrete("village", PLATZ, "UP")
	await create_timer(1.5).timeout
	spiel.nebel.vergiss()   # frischer Spielstand: nichts erkundet, wie in den Filmen
	await create_timer(1.0).timeout
	await _bild(aus, "1_gesetzt")
	for t in WEG:   # Weg vom Südausgang: jede Station sehen lassen
		spiel.held.setze(t, "UP")
		spiel.kamera.springe()
		await create_timer(0.6).timeout
	await _bild(aus, "2_gegangen")
	Testmodus.alles_sichtbar = true
	await create_timer(1.0).timeout
	await _bild(aus, "3_sichtlinie_aus")
	quit()
