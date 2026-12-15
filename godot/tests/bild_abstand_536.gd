# Werkzeug am Rechner (kein Lauftest, Wolfgang 14.12.): Bild der Spielkamera zu abstand_536, Wolfsrudel mit Namen (langes Drücken),
# Autopilot wie abstand_536, Bilder zu festen Bildnummern. Vorher/nachher: auf beiden Ständen laufen lassen.
# Aufruf im Ordner godot: xvfb-run -a godot --path . --resolution 540x1170 --fixed-fps 30 -s res://tests/bild_abstand_536.gd -- --aus=<Ordner>
extends SceneTree

const Probe = preload("res://kampf/probe.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var aus := "user://bild_536"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="):
			aus = a.substr(6)
	DirAccess.make_dir_recursive_absolute(aus)
	var foe := OS.get_environment("GEGNER") if OS.has_environment("GEGNER") else "RUDEL"
	var s := int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 7
	var bilder := [100, 220, 340, 460, 580, 700]
	seed(s)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = foe
	root.add_child(p)
	await process_frame
	p._start(s)
	for i in 4:
		await process_frame
	var kf = p.fight
	kf.mars.find("merc").auto = true
	kf.mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var n := 0
	while n <= bilder[bilder.size() - 1] and kf.mars.outcome == "ONGOING":
		var mit := (n / 60) % 2 == 1
		kf.ui.names_until = Time.get_ticks_msec() + 3000 if mit else 0
		await process_frame
		n += 1
		if n in bilder:
			await RenderingServer.frame_post_draw
			var pfad := "%s/%s-%d-%04d.png" % [aus, foe, s, n]
			root.get_texture().get_image().save_png(pfad)
			print("BILD536 ", pfad, " Ansagen ", kf.ui.sign_of.size())
		if not kf.busy and not kf.playing and kf.beats.is_empty() and not kf.ring_open:
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
	quit(0)
