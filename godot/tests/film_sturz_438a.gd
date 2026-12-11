# 438a (Chef 10.12., 22:18): Film aus der Spielkamera, herangezogen auf den Helden. Der echte Kampf gegen Grimmzahn im Autopilot;
# die Regeln entscheiden, wann er umgerissen wird und wann er aufsteht. Druckt je Sturz „FILM fällt Bild n“ und „FILM steht Bild n“
# (Bild des Films), damit der Film auf die Stürze geschnitten werden kann.
# Aufruf: xvfb-run godot --path godot --rendering-driver vulkan --rendering-method mobile --resolution 540x1170
#   --write-movie <datei>.avi --fixed-fps 30 -s res://tests/film_sturz_438a.gd -- [--seed=7 --stuerze=3 --zoom=0.30 --bilder=<ordner>]
#   --bilder: statt Film je Sturz Einzelbilder (alle 6 Bilder) in den Ordner
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var saat := 7
	var genug := 3
	var zoom := 0.38     # der stehende Held füllt diesen Anteil der Bildhöhe
	var ordner := ""
	var grenze := 30 * 150
	var mit_ui := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seed="):
			saat = int(a.substr(7))
		elif a.begins_with("--stuerze="):
			genug = int(a.substr(10))
		elif a.begins_with("--zoom="):
			zoom = float(a.substr(7))
		elif a.begins_with("--bilder="):
			ordner = a.substr(9)
		elif a == "--ui":
			mit_ui = true
		elif a.begins_with("--grenze="):
			grenze = int(a.substr(9))
	seed(saat)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "GRIMM"
	root.add_child(p)
	await process_frame
	p._start(saat)
	for i in 4:
		await process_frame
	var kf = p.fight
	var held = kf.figures["hero"]
	# Spielkamera herangezogen: der Held etwas unter der Mitte, damit er auch liegend ganz im Bild bleibt (G1)
	var cam: Camera3D = kf.cam
	var vs: Vector2 = root.get_visible_rect().size
	var fuss := cam.unproject_position(held.global_position)
	var kopf := cam.unproject_position(held.global_position + Vector3(0, 1.85 * held.scale.y, 0))
	var z := clampf(vs.y * zoom / maxf(fuss.y - kopf.y, 1.0), 1.0, 6.0)
	# ohne Bedienfeld und Hinweistafel: sie verdecken den Liegenden (er fällt zur Kamera hin); der Held steht im oberen Drittel
	if kf.ui != null and not mit_ui:
		kf.ui.visible = false
	var c := Vector2(fuss.x, (fuss.y + kopf.y) * 0.5 + vs.y * 0.10 / z)
	var per: float = kf.base_size / vs.y
	cam.size = kf.base_size / z
	cam.frustum_offset = Vector2(kf.base_off.x + (c.x - vs.x / 2.0) * per, kf.base_off.y - (c.y - vs.y / 2.0) * per)
	kf.base_size = cam.size
	kf.base_off = cam.frustum_offset
	if not Signatur.wache(kf, self, "Film Sturz 438a"):
		return
	kf.mars.find("merc").auto = true
	kf.mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var start := Engine.get_frames_drawn()
	print("FILM Start Bild %d, Zoom %.2f" % [start, z])
	var stuerze := 0
	var lag := false
	var nach := 0
	var n := 0
	while n < grenze:
		await process_frame
		n += 1
		# die Kamera bleibt auf dem Punkt des Helden in der Ebene (er geht im Kampf zum Gegner; im Sturz bleibt der Punkt stehen)
		var hp := cam.unproject_position(held.global_position + Vector3(0, 0.9 * held.scale.y, 0))
		var soll := Vector2(vs.x * 0.5, vs.y * 0.42)
		var pp: float = cam.size / vs.y
		var ziel := Vector2(kf.base_off.x + (hp.x - soll.x) * pp, kf.base_off.y - (hp.y - soll.y) * pp)
		kf.base_off = kf.base_off.lerp(ziel, 0.08)
		cam.frustum_offset = kf.base_off
		# Bericht wie biss_2071: steckt ein Beißer im Biss in der Klinge eines Menschen, steht das Bild im Protokoll (zum Wiederfinden)
		for bz in kf.figures.values():
			if bz.fighter.monster == null or not bz.visible or bz.down or bz.anim == null or not String(bz.anim.current_animation).contains("iss"):
				continue
			for mz in kf.figures.values():
				if mz.fighter.monster != null or not mz.visible or mz.down:
					continue
				for ge in mz.traegt():
					if ["shield", "bow", "staff"].any(func(w: String) -> bool: return String(ge[2]).to_lower().contains(w)):
						continue
					var kinv: Transform3D = (ge[0] as Transform3D).affine_inverse()
					var kbox: AABB = ge[1]
					var ksc: float = absf((ge[0] as Transform3D).basis.get_scale().x)
					var ktief := -INF
					for kp in bz.kapseln():
						for kj in 5:
							var kq: Vector3 = kinv * (kp[0] as Vector3).lerp(kp[1], kj / 4.0)
							var kdx := maxf(kbox.position.x - kq.x, kq.x - kbox.end.x)
							var kdy := maxf(kbox.position.y - kq.y, kq.y - kbox.end.y)
							var kdz := maxf(kbox.position.z - kq.z, kq.z - kbox.end.z)
							ktief = maxf(ktief, kp[2] - (maxf(kdx, maxf(kdy, kdz)) if kdx <= 0 and kdy <= 0 and kdz <= 0 else Vector3(maxf(kdx, 0), maxf(kdy, 0), maxf(kdz, 0)).length()) * ksc)
					if ktief > 0.03:
						print("FILM Klinge Bild %d: %s im Biss %.3f m in %s von %s (%s)" % [Engine.get_frames_drawn() - start, bz.fighter.id, ktief, ge[2], mz.fighter.id, mz.anim.assigned_animation])
		var liegt: bool = held.liegt_lage != ""
		if liegt and not lag:
			lag = true
			nach = 0
			print("FILM fällt Bild %d, Lage %s" % [Engine.get_frames_drawn() - start, held.liegt_lage])
		if lag and ordner != "" and n % 6 == 0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/sturz%d_%05d_%s.png" % [ordner, stuerze + 1, n, String(held.anim.assigned_animation)])
		if lag and not liegt:
			nach += 1
			if nach == 1:
				print("FILM steht Bild %d" % [Engine.get_frames_drawn() - start])
			if nach > 45:
				lag = false
				stuerze += 1
				if stuerze >= genug:
					break
		if held.down or kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			break
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
			else:
				var cur = kf.mars.current()
				var ts: Array = kf.mars.targets(cur)
				kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	print("FILM Ende Bild %d, %d Stürze, Ausgang %s" % [Engine.get_frames_drawn() - start, stuerze, kf.mars.outcome])
	quit(0)
