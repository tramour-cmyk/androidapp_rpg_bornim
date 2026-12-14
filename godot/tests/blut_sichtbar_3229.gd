# 322.9 (Chef 14.12., 16:07: „ich nehme Schaden, aber Blut gibt es keins mehr anscheinend … er zuckt dann auch irgendwie, aber kein
# Blut“): der echte Kampf gegen Grimmzahn und seine Wölfe im Autopilot, mit Bild. Beißt ein Tier den Helden und blutet er (ui.bleeding),
# zählt der Test in den Bildern danach die blutroten Bildpunkte um den Helden und zieht die des Bilds davor ab. Rot ist ein Punkt, dessen
# Rot über ROT_MIN liegt und das Doppelte von Grün und Blau übersteigt. Jeder Biss mit Blut muss mindestens PUNKTE_MIN neue rote Punkte
# zeigen; sonst ist das Blut am Handy nicht zu sehen.
# Aufruf (Bild nötig, nicht --headless):
#   xvfb-run -a -s "-screen 0 540x1170x24" godot --rendering-driver vulkan --rendering-method mobile --path godot --resolution 540x1170
#   --fixed-fps 30 -s res://tests/blut_sichtbar_3229.gd [-- --seed=11 --bilder=900 --bisse=3 --stufe=1 --tafel=<ordner>]
# Ende 1, wenn ein Biss mit Blut zu wenig Rot zeigt oder bis zum Ende kein Biss mit Blut kam.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const ROT_MIN := 0.3
const PUNKTE_MIN := 120     # bei 540x1170; Messung 14.12.: alte Werte 0, 8, 16 Punkte, neue 448–584 (Saat 11)
const NACH := 18            # so viele Bilder nach dem Blut wird gezählt
const KASTEN := 140         # halbe Seite des Kastens um den Helden (Bildpunkte)


func _initialize() -> void:
	_run.call_deferred()


func _rot(img: Image, mitte: Vector2) -> int:
	var n := 0
	var x0 := clampi(int(mitte.x) - KASTEN, 0, img.get_width() - 1)
	var x1 := clampi(int(mitte.x) + KASTEN, 0, img.get_width() - 1)
	var y0 := clampi(int(mitte.y) - KASTEN, 0, img.get_height() - 1)
	var y1 := clampi(int(mitte.y) + KASTEN, 0, img.get_height() - 1)
	for y in range(y0, y1, 2):
		for x in range(x0, x1, 2):
			var c := img.get_pixel(x, y)
			if c.r > ROT_MIN and c.r > 2.0 * c.g and c.r > 2.0 * c.b:
				n += 4
	return n


func _run() -> void:
	var saat := 11
	var bilder := 900
	var bisse_soll := 3
	var ordner := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seed="):
			saat = int(a.substr(7))
		elif a.begins_with("--bilder="):
			bilder = int(a.substr(9))
		elif a.begins_with("--bisse="):
			bisse_soll = int(a.substr(8))
		elif a.begins_with("--stufe="):     # Blutstufe des Menüs (0 Aus, 1 Dezent, 2 Deutlich); ohne: wie gespeichert
			Bedienung.lade()
			Bedienung.blut = int(a.substr(8))
		elif a.begins_with("--tafel="):
			ordner = a.substr(8)
	if DisplayServer.get_name() == "headless":
		print("BLUT FEHLER: braucht ein Bild (ohne --headless, mit xvfb-run)")
		quit(1)
		return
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
	kf.mars.find("merc").auto = true
	kf.mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var fehler := 0
	var bisse := 0
	var blut_nr := -1.0
	var vorher := 0
	var bis := -1
	var meist := 0
	var wer := ""
	var n := 0
	while n < bilder and (bisse < bisse_soll or bis >= 0):
		await process_frame
		n += 1
		var held = kf.figures.get("hero")
		var cam: Camera3D = kf.cam
		if held == null or cam == null:
			continue
		var img := root.get_viewport().get_texture().get_image()
		# unproject_position rechnet in der Fläche des Fensters (Streckung), das Bild hat die Bildpunkte des Bildschirms
		var mitte := cam.unproject_position(held.global_position + Vector3.UP * 1.1) * Vector2(img.get_size()) / root.get_visible_rect().size
		var rot := _rot(img, mitte)
		var bl: Dictionary = kf.ui.bleeding
		if bis < 0 and not bl.is_empty() and float(bl.get("t0", -1.0)) != blut_nr:
			blut_nr = float(bl.get("t0", -1.0))
			if str(bl.get("on", "")) == "hero" and kf.figures.has(str(bl.get("by", ""))) and kf.figures[str(bl.get("by", ""))].fighter.monster != null:
				bis = n + NACH
				meist = 0
				wer = str(bl.get("by", ""))
				print("BLUT   Biss %s>hero ab Bild %d, Held im Bild bei (%d, %d), vorher %d rote Punkte" % [wer, n, int(mitte.x), int(mitte.y), vorher])
				if ordner != "":
					img.save_png("%s/%s_%04d_vorher.png" % [ordner, wer, n])
		if bis >= 0:
			meist = maxi(meist, rot - vorher)
			if ordner != "" and (bis - n) % 6 == 0:
				img.save_png("%s/%s_%04d.png" % [ordner, wer, n])
			if n >= bis:
				bisse += 1
				var ok := meist >= PUNKTE_MIN
				if not ok:
					fehler += 1
				print("BLUT %s Biss %s>hero, Bild %d: %d neue rote Punkte um den Helden (mindestens %d)" % ["gut" if ok else "FEHLER", wer, n, meist, PUNKTE_MIN])
				bis = -1
		else:
			vorher = rot
		# wie sturz_kampf_438a: der Autopilot zieht, sonst greift der Held den ersten Gegner an
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			print("BLUT Kampf zu Ende (%s), Bild %d" % [kf.mars.outcome, n])
			break
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
			else:
				var c = kf.mars.current()
				var ts: Array = kf.mars.targets(c)
				kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	if bisse == 0:
		print("BLUT FEHLER: in %d Bildern kein Biss mit Blut am Helden" % n)
		fehler += 1
	print("BLUT %d Bisse, %d Fehler" % [bisse, fehler])
	quit(1 if fehler > 0 else 0)
