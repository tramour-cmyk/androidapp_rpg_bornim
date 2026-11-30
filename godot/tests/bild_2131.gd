extends SceneTree
# 2131 Beleg: Person im Dorf von vorn im Stehen (Stehen, Bild 0), Spielkamera nah wie modular_2121 (spiel.tscn, Spielshader, Tusche),
# Bild in Handygröße; dazu Bildpunkt von Kopf und Hals für den Ausschnitt (tools/messung_2131/bild_2131.py).
# Aufruf im Ordner godot, mit Kaufmodellen:
#   xvfb-run -a ~/godot/godot --rendering-driver opengl3 --path . --resolution 1080x2340 -s res://tests/bild_2131.gd -- --aus=<ordner> --art=alt|neu
const PROBE := ["bram", "rowena"]

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var aus := "/tmp"; var art := "neu"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--art="): art = a.substr(6)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var platz: Vector3 = spiel.held.global_position + Vector3(-1.0, 0.0, 2.0)   # wie modular_2121: freies Pflaster, nichts davor
	spiel.held.visible = false
	var alle: Array = spiel.leute.get_children().filter(func(l): return l is Leute)
	for id in PROBE:
		var wer: Leute = null
		for l in alle:
			if String(l.daten.get("id", "")) == id: wer = l
		if wer == null or wer.anim == null:
			print("BILD2131 FEHLER %s fehlt" % id); continue
		for l in alle:
			l.da = l == wer
			l.visible = l == wer
		wer.set_process(false)
		wer.set_physics_process(false)
		wer.global_position = platz
		wer.kachel = spiel.held.kachel
		wer.drinnen = false
		wer.da = true
		wer.show()
		wer.rotation.y = 0.0
		var ap := wer.anim
		ap.speed_scale = 0.0
		ap.play("Stehen", 0.0)
		ap.seek(0.0, true)
		var k: Kamera = spiel.kamera
		k.ziel = wer
		k.nah = true
		k.zoom = Kamera.NAH
		k.gieren_ziel = 0.0
		k.springe()
		for i in 8: await process_frame
		await RenderingServer.frame_post_draw
		var p := "%s/%s_%s.png" % [aus, id, art]
		root.get_texture().get_image().save_png(p)
		var sk := Gebiet.finde(wer, "Skeleton3D") as Skeleton3D
		var kopf := k.unproject_position(sk.to_global(sk.get_bone_global_pose(sk.find_bone("Head")).origin))
		var hals := k.unproject_position(sk.to_global(sk.get_bone_global_pose(sk.find_bone("neck_01")).origin))
		var fuss := k.unproject_position(wer.global_position)
		print("BILD2131 %s %s Kopf %d %d Hals %d %d Fuss %d %d" % [id, p, int(kopf.x), int(kopf.y), int(hals.x), int(hals.y), int(fuss.x), int(fuss.y)])
	quit(0)
