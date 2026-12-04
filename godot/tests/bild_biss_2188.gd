# 2188.4 (Sokrates 04.12., 09:54 zu Ü70 (ii)): Standbild aus der Spielkamera, alt gegen neu: Probekampf Wölfe, Seed SEED (Held und
# Söldner wie bild_ablesen_2188), Autopilot; beginnt ein Wolf seinen Biss (Bewegung „Biss“ oder „Sprungbiss“) zum NR-ten Mal, wartet
# das Bild NACH_S Sekunden und speichert die Spielkamera nach BILD; oben die Zeile TITEL (Commit), am beißenden Wolf sein Name.
# Aufruf: SEED=4 NR=1 NACH_S=1.0 TITEL="neu 0c1c1ca73c" BILD=/pfad.png xvfb-run godot --path godot --fixed-fps 30 --resolution 540x1170
#   -s res://tests/bild_biss_2188.gd   (Exit 1, wenn kein solcher Biss kam)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const HELD := ["FIGHTER", "ROGUE", "WIZARD", "CLERIC", "FIGHTER"]
const SOELDNER := ["CLERIC", "FIGHTER", "ROGUE", "WIZARD", "WIZARD"]


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _lauf() -> void:
	var s := int(_env("SEED", "4"))
	var nr := int(_env("NR", "1"))
	var nach := int(float(_env("NACH_S", "1.0")) * 30.0)
	seed(s)
	var p = Probe.new()
	p.hero_cls = HELD[(s - 1) % HELD.size()]
	p.merc_cls = SOELDNER[(s - 1) % SOELDNER.size()]
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(s)
	for i in 4:
		await process_frame
	var kf = p.fight
	kf.mars.find("hero").auto = true
	kf.mars.find("merc").auto = true
	kf.mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var biss := {}
	var zahl := 0
	var ring_bilder := 0
	for n in 30 * 240:
		await process_frame
		for id in kf.figures:
			var f = kf.figures[id]
			if f.fighter.monster == null or f.anim == null:
				continue
			var an := String(f.anim.current_animation)
			var beisst := an in ["Biss", "Sprungbiss"]
			if beisst and not biss.get(id, false):
				zahl += 1
				if zahl == nr:
					for i in nach:
						await process_frame
					_schild(kf, f)
					for i in 3:
						await process_frame
					root.get_texture().get_image().save_png(OS.get_environment("BILD"))
					print("BILDBISS2188 %s Biss %d, %.2f s danach, Bild %d" % [id, nr, nach / 30.0, n])
					quit(0)
					return
			biss[id] = beisst
		if kf.ring_open:
			ring_bilder += 1
			if ring_bilder > 90:
				kf._answer_ring("NONE")
		else:
			ring_bilder = 0
		if not kf.busy and not kf.playing and kf.beats.is_empty() and not kf.ring_open and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
	print("BILDBISS2188 Biss %d kam nicht (%d Bisse)" % [nr, zahl])
	quit(1)


func _schild(kf, f) -> void:
	var ui := CanvasLayer.new()
	ui.layer = 120
	var t := Label.new()
	t.text = _env("TITEL", "")
	t.position = Vector2(16, 16)
	t.add_theme_font_size_override("font_size", 30)
	t.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	t.add_theme_constant_override("outline_size", 8)
	ui.add_child(t)
	root.add_child(ui)
	var l := Label3D.new()
	l.text = String(f.fighter.name(0))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.fixed_size = true
	l.pixel_size = 0.0012
	l.font_size = 30
	l.outline_size = 8
	l.modulate = Color(1.0, 0.85, 0.3)
	l.position = f.position + Vector3(0, 1.2, 0)
	kf.add_child(l)
