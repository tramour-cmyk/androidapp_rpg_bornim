# 2077: Bild zum Beleg. Kampf BATS wie biss_2071 (FIGHTER, ROGUE, Seed 7, Autopilot, ZEIT 3), Spielkamera. Im ersten Biss der
# Fledermaus gegen den Helden je Bild Kopf, Kiefer, Zunge gegen den Körper (wie biss_2071); am tiefsten Bild ein Bildschirmbild und
# die Lage des Kopfes am Schirm (zum Markieren). Eigener Schalter --bild2077 (probe.gd nimmt --bild= für sein Vergleichsbild). Aufruf mit Fenster (xvfb-run), im Ordner godot:
#   godot --path . --resolution 540x1170 --fixed-fps 30 -s res://tests/bild_2077.gd -- --bild2077=/pfad/name   (ohne Fenster nur Zahlen)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const BISS_TEILE := ["head", "jaw", "tongue", "kopf", "fang", "mouth", "maul", "schnauze", "beak"]
const ZEIT := 3.0

var ziel_bild := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bild2077="):
			ziel_bild = a.substr(11)
	Engine.time_scale = ZEIT
	_lauf.call_deferred()


func _lauf() -> void:
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "ROGUE"
	p.foe = "BATS"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 6:
		await process_frame
	var kf = p.fight
	for i in 15:
		await process_frame
	var mars = kf.mars
	for f in mars.fighters():
		if f.side == "PARTY":
			f.auto = true
	mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var bild := 0
	var best := -INF
	var im_biss := false
	var fenster: bool = DisplayServer.get_name() != "headless"
	while bild < 200 and mars.outcome == "ONGOING":
		await process_frame
		bild += 1
		var a = null
		var b = null
		for f in kf.figures.values():
			if String(f.fighter.id) == "wolf1":
				a = f
			elif String(f.fighter.id) == "hero":
				b = f
		if a == null or b == null or a.anim == null:
			continue
		if String(a.anim.current_animation) != "Biss" or a.angriff_ziel != b:
			if im_biss:
				break     # nur der erste Biss an den Helden
			continue
		im_biss = true
		var kt := -INF
		var kopf := Vector3.ZERO
		for c in a.kapseln():
			var nm := String(c[3]).to_lower() if c.size() > 3 else ""
			if not BISS_TEILE.any(func(x): return nm.contains(x)):
				continue
			for m in b.kapseln():
				var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(c[0], c[1], m[0], m[1])
				var t: float = float(c[2]) + float(m[2]) - pq[0].distance_to(pq[1])
				if t > kt:
					kt = t
					kopf = pq[0]
		var cam: Camera3D = root.get_viewport().get_camera_3d()
		var px: Vector2 = cam.unproject_position(kopf) if cam else Vector2.ZERO
		print("BILD2077 Bild %d %s→%s Kopf im Körper %.3f m, Bewegung %s %.2f, Kopf am Schirm %d %d von %s" % [bild, a.fighter.id, b.fighter.id, kt, a.anim.current_animation, a.anim.current_animation_position, px.x, px.y, root.get_viewport().get_visible_rect().size])
		if kt > best:
			best = kt
			if fenster and ziel_bild != "":
				# zu Beginn des Bildes zeigt die Textur das zuletzt gezeichnete, also den eben gemessenen Stand
				var img: Image = root.get_texture().get_image()
				img.save_png("%s.png" % ziel_bild)
				print("BILD2077 gespeichert Bild %d, %.3f m, Kopf %d %d, Bild %dx%d" % [bild, kt, px.x, px.y, img.get_width(), img.get_height()])
	print("BILD2077 tiefste %.3f m" % best)
	quit(0)
