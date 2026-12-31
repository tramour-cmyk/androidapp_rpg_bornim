extends SceneTree
# K1-007 Hörprobe: Der Held geht in der Höhle durch den Gang zu Krogg (oder zu Grak) und bleibt vor ihm stehen; Spielkamera, Nebel
# und Klang wie im Spiel, die übrigen Monster greifen nicht an. Zeile „BOSSFILM …“ je Laut (Sekunde im Film, Abstand, Pegel).
# Nur mit Fenster, Kaufdaten und --write-movie, im Ordner godot:
#   godot --rendering-method mobile --path . --resolution 540x1170 --fixed-fps 30 --write-movie <x.avi> \
#     -s res://probe/film_bosslaut_k1_007.gd -- --boss=krogg

const WEGE := {"krogg": [Vector2i(11, 14), Vector2i(15, 10)], "grak": [Vector2i(11, 14), Vector2i(11, 5)]}
var spiel: Node

func warte(s: float) -> void:
	for i in int(s * 30.0): await process_frame

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var wer := "krogg"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--boss="): wer = a.substr(7)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await warte(0.5)
	Testmodus.station("Krogg" if wer == "krogg" else "Grak", spiel.zustand)
	if wer == "grak": spiel.zustand.setze(Geschichte.GATE_OPEN)
	spiel.zustand.funke = true     # mit Leuchtfunke, sonst ist im Film kaum etwas zu sehen
	spiel.betrete("cave", WEGE[wer][0], "UP")
	spiel.flaggen_neu()
	if spiel.herde: spiel.herde.aus = true
	for n in ["mess", "oben", "leiste"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	spiel.ui.sage([])
	await warte(2.0)
	var boss: Leute = null
	for l in spiel.leute.get_children():
		if String(l.daten.get("id", "")) == wer: boss = l
	if boss == null or boss.modell == null:
		print("BOSSFILM FEHLER ohne %s" % wer); quit(1); return
	var klang := root.get_node("Klang")
	var b0 := Engine.get_process_frames()
	print("BOSSFILM Beginn bei Bild %d" % b0)
	var gesehen := {}
	spiel.held.geh_zu(spiel.karte.kachel_pos(WEGE[wer][1]))
	for i in int(13.9 * 30.0):
		await process_frame
		for e in klang.protokoll:
			if String(e.was).begins_with("idle_") and not gesehen.has(e.t):
				gesehen[e.t] = true
				print("BOSSFILM %.1f s %s Pegel %.2f, Held %s, Boss %s, sichtbar %s, Raum %s" % [i / 30.0, e.was, e.pegel, spiel.held.kachel, boss.kachel, boss.visible, klang.raum])
	print("BOSSFILM fertig, %d Laute, Stehen %.1f s" % [gesehen.size(), boss.anim.get_animation("Stehen").length])
	quit(0)
