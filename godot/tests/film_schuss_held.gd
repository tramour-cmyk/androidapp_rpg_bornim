# (7) Teil B, Film zur Vorlage (kein Test): Probekampf, Held und Söldner als Jägerkind mit Kurzbogen (werte.json „Jägerkind“), beide
# vom Autopiloten gespielt, Spielkamera, ganze Oberfläche. Schreibt je Schuss „FILMSCHUSS <wer> bild <n>“ (zum Schneiden).
# GEGNER= (Vorgabe WOLVES), SAAT=, SEKUNDEN= (Vorgabe 60), OHNE_SOELDNER=1, OUT=<Ordner>: Einzelbilder je Schuss.
# Aufruf im Ordner godot: xvfb-run … godot --path . --resolution 540x1170 --write-movie <datei>.avi --fixed-fps 30 -s res://tests/film_schuss_held.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")

var out := OS.get_environment("OUT")


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var p: Variant = Probe.new()
	p.hero_cls = "ROGUE"
	p.merc_cls = "ROGUE"
	p.ohne_soeldner = OS.get_environment("OHNE_SOELDNER") != ""
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else 7)
	for i in 12:
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		print("FILMSCHUSS FEHLER: kein Kampf")
		quit(1)
		return
	if not Signatur.wache(kf, self, "Film Schuss"):
		quit(1)
		return
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true     # die Erklärung zum ersten Kampf deckt sonst das untere Feld
	kf.ui.tip_schliessen()
	var m: Variant = kf.mars
	for f: Variant in m.all:
		if f.side == "PARTY":
			f.auto = true
		f.max_hp = 999
		f.hp = 999
	for id: Variant in kf.figures:
		var fg: Variant = kf.figures[id]
		if fg.fighter.monster == null:
			print("FILMSCHUSS %s kauf %s Waffe %s Bewegungen %s" % [id, fg.kauf, fg._waffe_id(), fg.anim != null and fg.anim.has_animation("Schuss_ganz")])
	# NAH=<id> (hero, merc): eigene Kamera schräg hinter diesem Schützen, ohne Oberfläche (nur zur Sichtung der Bewegung)
	var nah := OS.get_environment("NAH")
	var cam: Camera3D = null
	if nah != "" and kf.figures.has(nah):
		cam = Camera3D.new()
		cam.fov = 45.0
		kf.add_child(cam)
		kf.ui.visible = false
	var sek := float(OS.get_environment("SEKUNDEN")) if OS.get_environment("SEKUNDEN") != "" else 60.0
	var n := 0
	var lief := {}
	var bilder := {}
	while n < int(sek * 30.0):
		await process_frame
		n += 1
		if cam != null:
			var by: Variant = kf.figures[nah]
			var vor: Vector3 = Vector3(sin(by.rotation.y), 0, cos(by.rotation.y))
			var quer := Vector3(-vor.z, 0, vor.x)
			var seite := float(OS.get_environment("SEITE")) if OS.get_environment("SEITE") != "" else 1.0
			cam.global_position = by.global_position - vor * 1.6 * (1.0 if OS.get_environment("VORN") == "" else -1.0) + quer * 2.6 * seite + Vector3.UP * 1.5
			cam.look_at(by.global_position + Vector3.UP * 1.1)
			cam.make_current()
		for id: Variant in kf.figures:
			var fg: Variant = kf.figures[id]
			var sh: Variant = fg.schuss_held
			var an: bool = sh != null and sh.t >= 0.0
			if an and not lief.get(id, false):
				print("FILMSCHUSS %s bild %d (%.1f s) LOS %.2f DAUER %.2f" % [id, n, n / 30.0, sh.LOS, sh.DAUER])
				bilder[id] = int(bilder.get(id, 0)) + 1
			if an and OS.get_environment("MESS") != "":     # Abstand Zughand–Bogenhand je Bild (wann löst die Hand?)
				var sk := fg._find(fg.model, "Skeleton3D") as Skeleton3D
				var hr: Vector3 = sk.get_bone_global_pose(sk.find_bone("hand_r")).origin
				var hl: Vector3 = sk.get_bone_global_pose(sk.find_bone("hand_l")).origin
				print("FILMSCHUSS MESS %s t %.3f abstand %.3f hand_r_y %.3f" % [id, sh.t, hr.distance_to(hl), hr.y])
			if an and out != "":
				for tz: float in [0.1, 0.5, 0.9, 1.3, 1.7, 2.1, 2.5]:
					var name := "%s-%d-t%03d" % [id, int(bilder.get(id, 0)), int(tz * 100)]
					if sh.t >= tz and not lief.has(name):
						lief[name] = true
						root.get_texture().get_image().save_png("%s/schuss-%s.png" % [out, name])
			lief[id] = an
		if m.outcome != "ONGOING":
			break
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		kf.go_on()
	print("FILMSCHUSS fertig nach %.1f s, Schüsse %s" % [n / 30.0, bilder])
	quit(0)
