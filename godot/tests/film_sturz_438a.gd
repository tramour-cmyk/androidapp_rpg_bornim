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
	var bild_bei: Array[int] = []
	var gegner := "GRIMM"
	var seite := false
	var blick_frei: Array = []
	var frei_cam: Camera3D = null
	var frei_vorn := Vector3.ZERO
	var biss_bilder := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seed="):
			saat = int(a.substr(7))
		elif a.begins_with("--stuerze="):
			genug = int(a.substr(10))
		elif a.begins_with("--zoom="):
			zoom = float(a.substr(7))
		elif a.begins_with("--bilder="):
			ordner = a.substr(9)
		elif a.begins_with("--bild_bei="):     # Einzelbilder an diesen Bildnummern nach --bilder=<ordner> (ohne Film)
			for x in a.substr(11).split(","):
				bild_bei.append(int(x))
		elif a.begins_with("--gegner="):     # anderer Probekampf (BATS, RATS …)
			gegner = a.substr(9)
		elif a.begins_with("--biss_bilder="):     # so viele Einzelbilder, je eines je 2 Bilder, solange ein Tier im Biss ist und dem Helden nah
			biss_bilder = int(a.substr(14))
		elif a.begins_with("--blick="):     # Chef 13.12., 16:20: derselbe Sturz „aus einer anderen Perspektive“: Grad um den Helden (0 = vor ihm), Abstand m, Höhe m
			blick_frei = Array(a.substr(8).split(",")).map(func(x: String) -> float: return float(x))
		elif a == "--seite":     # eigene Kamera von der Seite, schräg von oben, auf Held und nächsten Gegner (Abstand im Biss beurteilen)
			seite = true
		elif a == "--ui":
			mit_ui = true
		elif a.begins_with("--grenze="):
			grenze = int(a.substr(9))
	seed(saat)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = gegner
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
	var deck_klinge := {}
	var deck_kopf := {}
	var deck_bild := {}
	var laut := OS.get_cmdline_user_args().has("--laut")
	var seit_cam: Camera3D = null
	if seite:
		seit_cam = Camera3D.new()
		seit_cam.fov = 28.0
		cam.get_parent().add_child(seit_cam)
	var lag := false
	var nach := 0
	var n := 0
	while n < grenze:
		await process_frame
		n += 1
		# die Kamera bleibt auf dem Punkt des Helden in der Ebene (er geht im Kampf zum Gegner; im Sturz bleibt der Punkt stehen)
		# 438a Teil 2 (Film 37, zwei Prüfer: beim Sturz nach hinten lag der Kopf 1 s außerhalb des Bilds; der Liegende reicht bis
		# 1,8 m hinter seinen Punkt): solange er fällt oder liegt, folgt die herangezogene Kamera des Films seinem Becken
		var hm: Vector3 = held.global_position
		if String(held.liegt_lage) != "":
			var hsk: Array = held.find_children("*", "Skeleton3D", true, false)
			if not hsk.is_empty() and (hsk[0] as Skeleton3D).find_bone("pelvis") >= 0:
				var bw: Vector3 = (hsk[0] as Skeleton3D).global_transform * (hsk[0] as Skeleton3D).get_bone_global_pose((hsk[0] as Skeleton3D).find_bone("pelvis")).origin
				hm = Vector3(bw.x, hm.y, bw.z)
		var hp := cam.unproject_position(hm + Vector3(0, 0.9 * held.scale.y, 0))
		var soll := Vector2(vs.x * 0.5, vs.y * 0.42)
		var pp: float = cam.size / vs.y
		var ziel := Vector2(kf.base_off.x + (hp.x - soll.x) * pp, kf.base_off.y - (hp.y - soll.y) * pp)
		kf.base_off = kf.base_off.lerp(ziel, 0.08)
		cam.frustum_offset = kf.base_off
		if blick_frei.size() >= 3:
			if frei_cam == null:
				frei_cam = Camera3D.new()
				frei_cam.fov = 46.0
				cam.get_parent().add_child(frei_cam)
			if String(held.liegt_lage) == "" or frei_vorn == Vector3.ZERO:     # die Richtung steht, solange er fällt und liegt
				frei_vorn = held.global_transform.basis.z
				frei_vorn.y = 0.0
				frei_vorn = frei_vorn.normalized()
			var fz: Vector3 = hm + Vector3(0, 0.5, 0)
			var fp: Vector3 = fz + frei_vorn.rotated(Vector3.UP, deg_to_rad(float(blick_frei[0]))) * float(blick_frei[1]) + Vector3(0, float(blick_frei[2]) - 0.5, 0)
			frei_cam.global_position = frei_cam.global_position.lerp(fp, 1.0 if n < 3 else 0.08)
			frei_cam.look_at(fz)
			frei_cam.make_current()
		if seit_cam != null:
			var nah = null
			for o in kf.figures.values():
				if o.fighter.side != held.fighter.side and o.visible and (nah == null or o.global_position.distance_to(held.global_position) < nah.global_position.distance_to(held.global_position)):
					nah = o
			if nah != null:
				var d: Vector3 = nah.global_position - held.global_position
				d.y = 0.0
				d = d.normalized()
				var mitte: Vector3 = held.global_position + d * 0.35 + Vector3(0, 0.7, 0)
				seit_cam.global_position = seit_cam.global_position.lerp(mitte + d.cross(Vector3.UP) * 4.2 + Vector3(0, 1.6, 0), 1.0 if n < 3 else 0.1)
				seit_cam.look_at(mitte)
				seit_cam.make_current()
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
		# 438a Teil 2 (Film 19: die Schwertspitze steht im Bild an Schnauze oder Auge des Beißers, die Schnauze vor dem Kopf des Helden;
		# gemessen war kein Durchstich): Deckung im Bild. Je Bild, in dem ein Beißer steht: liegt die Klinge eines Menschen im Bild
		# über dem Kopf des Beißers (Abstand der Strecken im Bild unter ihrem Halbmesser) und davor, obwohl sie im Raum frei ist?
		# Und liegt der Kopf des Beißers im Bild über dem Kopf des Helden und davor?
		for bz in kf.figures.values():
			if bz.fighter.monster == null or not bz.visible or bz.down:
				continue
			var kopf_b := []
			for kp in bz.kapseln():
				if kp.size() >= 4 and bz.KOPF_TEILE.any(func(x: String) -> bool: return String(kp[3]).contains(x)):
					kopf_b.append(kp)
			if kopf_b.is_empty():
				continue
			var vor := -cam.global_transform.basis.z
			# Bildpunkte je Meter am Kopf des Beißers (die Kamera ist perspektivisch mit versetztem Sichtkegel)
			var px: float = cam.unproject_position(kopf_b[0][0]).distance_to(cam.unproject_position((kopf_b[0][0] as Vector3) + cam.global_transform.basis.x))
			for mz in kf.figures.values():
				if mz.fighter.monster != null or not mz.visible or mz.down or mz.liegt_lage != "":
					continue
				for ge in mz.traegt():
					if String(ge[2]) == "" or ["shield", "bow", "staff"].any(func(w: String) -> bool: return String(ge[2]).to_lower().contains(w)):
						continue
					var gb: AABB = ge[1]
					var la := gb.get_longest_axis_index()
					var m0 := gb.get_center()
					var e0 := m0
					var e1 := m0
					e0[la] = gb.position[la]
					e1[la] = gb.end[la]
					var w0: Vector3 = (ge[0] as Transform3D) * e0
					var w1: Vector3 = (ge[0] as Transform3D) * e1
					var eng := INF
					var raum := INF
					var davor := false
					for kp in kopf_b:
						var pq := Geometry2D.get_closest_points_between_segments(cam.unproject_position(w0), cam.unproject_position(w1), cam.unproject_position(kp[0]), cam.unproject_position(kp[1]))
						var d2 := pq[0].distance_to(pq[1]) - float(kp[2]) * px
						var p3 := Geometry3D.get_closest_points_between_segments(w0, w1, kp[0], kp[1])
						raum = minf(raum, p3[0].distance_to(p3[1]) - float(kp[2]))
						if d2 < eng:
							eng = d2
							davor = (0.5 * (w0 + w1)).dot(vor) < (0.5 * ((kp[0] as Vector3) + (kp[1] as Vector3))).dot(vor)
					if eng < 0.0 and davor and raum > 0.0 and int(deck_bild.get(bz.fighter.id + mz.fighter.id, -1)) != n:
						deck_bild[bz.fighter.id + mz.fighter.id] = n
						deck_klinge[bz.fighter.id] = int(deck_klinge.get(bz.fighter.id, 0)) + 1
						if laut:
							print("FILM Deckung Bild %d: %s von %s vor dem Kopf von %s, im Raum %.2f m frei (%s)" % [n, ge[2], mz.fighter.id, bz.fighter.id, raum, mz.anim.assigned_animation])
				if mz != held:
					continue
				for hk in mz.kapseln():
					if hk.size() < 4 or not String(hk[3]).contains("Head"):
						continue
					for kp in kopf_b:
						var pq2 := Geometry2D.get_closest_points_between_segments(cam.unproject_position(hk[0]), cam.unproject_position(hk[1]), cam.unproject_position(kp[0]), cam.unproject_position(kp[1]))
						if pq2[0].distance_to(pq2[1]) - (float(kp[2]) + float(hk[2])) * px < 0.0 and (0.5 * ((kp[0] as Vector3) + (kp[1] as Vector3))).dot(vor) < (0.5 * ((hk[0] as Vector3) + (hk[1] as Vector3))).dot(vor):
							deck_kopf[bz.fighter.id] = int(deck_kopf.get(bz.fighter.id, 0)) + 1
							if laut:
								print("FILM Deckung Bild %d: Kopf von %s vor dem Kopf des Helden (%s)" % [n, bz.fighter.id, bz.anim.assigned_animation])
							break
					break
		if biss_bilder > 0 and ordner != "" and n % 2 == 0:
			for bz in kf.figures.values():
				if bz.fighter.monster != null and bz.visible and not bz.down and bz.anim != null and String(bz.anim.current_animation).contains("iss") and bz.schnauze_luecke(held) < 0.6:
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("%s/biss_%05d.png" % [ordner, n])
					print("FILM Biss Bild %d: %s %s, Schnauze–Körper %.2f m" % [n, bz.fighter.id, bz.anim.current_animation, bz.schnauze_luecke(held)])
					biss_bilder -= 1
					break
		if n in bild_bei and ordner != "":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/bild_%05d.png" % [ordner, n])
			print("FILM Bild %d gesichert: Held %s|%s, Höhe %.2f m, Klinge gesenkt %.2f; Höhen %s" % [n, held.anim.current_animation, held.anim.assigned_animation, held.hoehe_oben(), held.klinge_tief.gewicht if held.klinge_tief != null else -1.0,
					str(kf.figures.values().map(func(x) -> String: return "%s %.2f" % [x.fighter.id, x.hoehe_oben()]))])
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
	print("FILM Deckung: Klinge vor dem Kopf des Beißers (im Raum frei) %s Bilder; Kopf des Beißers vor dem Kopf des Helden %s Bilder" % [str(deck_klinge), str(deck_kopf)])
	print("FILM Ende Bild %d (%d gezählt), %d Stürze, Ausgang %s" % [Engine.get_frames_drawn() - start, n, stuerze, kf.mars.outcome])
	quit(0)
