# Film 304.3 (B304-Ü2, Frida): Kroggs Prankenhieb am Stand von Build 304, zweimal: Ring getroffen (GOOD), dann verfehlt (offen, NONE).
# Wie aufschlag_2024 (Probe, FIGHTER + CLERIC gegen KROGG, jeder Gegnerzug „paw“); Kamera von Kroggs linker Seite je Hieb.
# Aufruf: xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 540x1170 --write-movie <f>.avi --fixed-fps 30 -s res://tests/film_2024_304.gd
# Zeilen „FILM304 <bild> <ereignis>“ zum Schneiden.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const FPS := 30.0

var lb: Label
var stand := OS.get_environment("STAND")


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 7)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "KROGG"
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("START")) if OS.has_environment("START") else 2024)
	for i in 4:
		await process_frame
	var kf = p.fight
	kf.mars.find("merc").auto = true
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	var krogg = null
	for f in kf.figures.values():
		if f.fighter.monster != null and String(f.fighter.monster.id) == "bugbear":
			krogg = f
	var sk: Skeleton3D = krogg._find(krogg.model, "Skeleton3D")
	var hl := sk.find_bone("hand_l")
	var andere: Array = kf.figures.values().filter(func(f): return f != krogg)
	var hurt0 := {}
	for f in andere:
		hurt0[f] = f.hurt_at
	var cl := CanvasLayer.new()
	cl.layer = 128
	root.add_child(cl)
	lb = Label.new()
	lb.position = Vector2(12, 40)
	lb.add_theme_font_size_override("font_size", 22)
	lb.add_theme_color_override("font_color", Color.WHITE)
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", 6)
	cl.add_child(lb)
	var cam := Camera3D.new()     # wie film_hieb_844: eigene Kamera im Kampfort, Tusche nach ihr (ink_ziel)
	kf.add_child(cam)
	cam.fov = 40.0
	var held = kf.figures.values().filter(func(f): return f.fighter.id == "hero")[0]
	var vs: Vector2 = root.get_visible_rect().size
	Mars.test_gegnerzug = "paw"
	var n := 0
	var hieb_nr := 0
	var im_hieb := false
	var ring_seit := -1
	var art := ""
	var zuck := ""
	var zuck_bis := 0
	while n < int(FPS) * 180 and not (hieb_nr >= 2 and not im_hieb):
		await process_frame
		n += 1
		if Mars.test_gegnerzug == "":
			Mars.test_gegnerzug = "paw"
		var hieb: bool = String(krogg.anim.current_animation) == "Prankenhieb"
		if hieb and not im_hieb:
			hieb_nr += 1
			# Kamera von der Seite, quer zur Linie Krogg → Held, auf der Seite der linken Pranke; so nah, dass beide ganz im Kampfbild sind
			var k: Vector3 = krogg.global_position
			var zu: Vector3 = held.global_position - k
			zu.y = 0
			var vorn := zu.normalized()
			var quer := vorn.cross(Vector3.UP)
			var hand: Vector3 = sk.global_transform * sk.get_bone_global_pose(hl).origin
			if (hand - k).dot(quer) < 0:
				quer = -quer
			var z: Vector3 = k.lerp(held.global_position, 0.5) + Vector3(0, 1.1, 0)
			var punkte: Array = [k, k + Vector3(0, 2.6, 0), held.global_position, held.global_position + Vector3(0, 1.9, 0)]
			for i in 80:
				var d := 2.5 + i * 0.15
				cam.global_position = z + quer * d * cos(deg_to_rad(10.0)) + Vector3(0, d * sin(deg_to_rad(10.0)), 0)
				cam.look_at(z)
				if punkte.all(func(q): var s2: Vector2 = cam.unproject_position(q); return not cam.is_position_behind(q) and s2.x > vs.x * 0.06 and s2.x < vs.x * 0.94 and s2.y > vs.y * 0.08 and s2.y < vs.y * 0.58):
					break
			cam.make_current()
			kf.ink_ziel = z
			var hips: Vector3 = sk.global_transform * sk.get_bone_global_pose(0).origin
			print("FILM304 %d hieb %d anfang %s | krogg %s model %s bone0 %s hand %s | %s | vorn %s" % [n, hieb_nr, art, krogg.global_position, krogg.model.global_position, hips, hand, str(andere.map(func(f): return [f.fighter.id, f.global_position, f.model.global_position])), vorn])
		if im_hieb and not hieb:
			print("FILM304 %d hieb %d ende hp %s" % [n, hieb_nr, str(andere.map(func(f): return [f.fighter.id, f.fighter.hp]))])
		im_hieb = hieb
		for f in andere:
			if f.hurt_at != hurt0[f]:
				hurt0[f] = f.hurt_at
				zuck = "%s zuckt (Bild %d)" % [f.fighter.id, n]
				zuck_bis = n + 20
				print("FILM304 %d zuckt %s" % [n, f.fighter.id])
		if kf.ring_open:
			if ring_seit < 0:
				ring_seit = n
				art = "Ring verfehlt (offen gelassen)" if hieb_nr >= 1 else "Ring getroffen (GOOD)"
				print("FILM304 %d ring %s zug %s hp %s" % [n, art, kf.mars.current().id, str(andere.map(func(f): return [f.fighter.id, f.fighter.hp]))])
			if hieb_nr == 0 and n - ring_seit >= int(kf.RING_MS * kf.ring_faktor / 1000.0 * FPS):
				kf._answer_ring(Mars.GOOD)
		else:
			ring_seit = -1
		lb.text = "Film 304.3 · Build 304 %s\nKroggs Prankenhieb %d: %s\nBild %d  %s" % [stand, maxi(hieb_nr, 1), art, n, zuck if n < zuck_bis else ""]
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			print("FILM304 %d kampfende %s" % [n, kf.mars.outcome])
			break
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next():
				kf.go_on()
			else:
				var ts: Array = kf.mars.targets(kf.mars.current())
				kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	Mars.test_gegnerzug = ""
	print("FILM304 %d schluss hiebe %d" % [n, hieb_nr])
	quit(0)
