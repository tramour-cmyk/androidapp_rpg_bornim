# 2188.5 (d): Beleg Wolfsrudel alt gegen neu. Probekampf WOLVES, Seed SEED (Held und Söldner wie ablesen_2188 für diesen Seed),
# Autopilot, am Ende von Zug ZUG (gezählt wie ablesen_2188) hält das Abspielen an; je Wolf sein Punkt der Ebene (Meldung „punkte“)
# als Ring am Boden, beschriftet mit Figur, Zug, Commit (COMMIT) und Abstand Figur–Punkt in m; Bild in Handygröße nach BILD.
# Aufruf: SEED=n ZUG=n COMMIT=… BILD=/pfad.png xvfb-run godot --path godot --fixed-fps 30 --resolution 540x1170 -s res://tests/bild_ablesen_2188.gd
# Zeile BILD2188 je Wolf mit Punkt, Bild und Abstand; Exit 1, wenn der Zug nicht kam.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const HELD := ["FIGHTER", "ROGUE", "WIZARD", "CLERIC", "FIGHTER"]
const SOELDNER := ["CLERIC", "FIGHTER", "ROGUE", "WIZARD", "WIZARD"]
const RUHE_MAX := 30 * 12


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var s := int(OS.get_environment("SEED"))
	var ziel_zug := int(OS.get_environment("ZUG"))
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
	var zug := 0
	var letzter = null
	var ring_bilder := 0
	for n in 30 * 240:
		await process_frame
		if not kf.playing and kf.shown is Dictionary and kf.shown.get("actor") != null:
			letzter = kf.shown.actor
		var naechst = null
		if not kf.playing and not kf.beats.is_empty():
			var b: Dictionary = kf.beats[0]
			naechst = b.say.get("actor") if b.has("say") else ("ende" if b.has("done") else null)
		var aus: bool = kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty()
		if letzter != null and ((naechst != null and naechst != letzter) or aus):
			zug += 1
			if zug == ziel_zug:
				kf.messpause = true
				var w := 0
				while w < RUHE_MAX and _unterwegs(kf):
					await process_frame
					w += 1
				_ringe(kf, zug, letzter)
				for i in 10:
					await process_frame
				root.get_texture().get_image().save_png(OS.get_environment("BILD"))
				quit(0)
				return
			letzter = null
		if aus:
			break
		if kf.ring_open:
			ring_bilder += 1
			if ring_bilder > 90:
				kf._answer_ring("NONE")
		else:
			ring_bilder = 0
		if not kf.busy and not kf.playing and kf.beats.is_empty() and not kf.ring_open and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
	print("BILD2188 Zug %d kam nicht (%d Züge)" % [ziel_zug, zug])
	quit(1)


func _unterwegs(kf) -> bool:
	for fig in kf.figures.values():
		if fig.visible and not fig.down and fig.dead_at < 0 and (fig.unterwegs() or (fig.tween and fig.tween.is_running())):
			return true
	return false


func _ringe(kf, zug: int, wer) -> void:
	var pk: Dictionary = kf.shown.get("punkte", {})
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.8, 0.2)
	mat.no_depth_test = true
	for id in pk:
		var f = kf.mars.find(id)
		if f == null or f.side != "FOES" or not kf.figures.has(id) or kf.shown.hp.get(id, 0) <= 0:
			continue
		var fig = kf.figures[id]
		var q: Vector2 = pk[id]
		var w: Vector3 = kf._ground(q.x, q.y)
		var d := Vector2(fig.position.x - w.x, fig.position.z - w.z).length()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.28
		torus.outer_radius = 0.36
		var ring := MeshInstance3D.new()
		ring.mesh = torus
		ring.material_override = mat
		ring.position = w + Vector3(0, 0.03, 0)
		kf.add_child(ring)
		var l := Label3D.new()
		l.text = "%s Zug %d\n%s\n%.2f m" % [id, zug, OS.get_environment("COMMIT"), d]
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.fixed_size = true
		l.pixel_size = 0.0012
		l.font_size = 30
		l.outline_size = 8
		l.modulate = Color(1.0, 0.85, 0.3)
		l.position = w + Vector3(0, 0.15, 0)
		kf.add_child(l)
		print("BILD2188 Zug %d (von %s) %s: Punkt %s, Bild %s, Abstand %.3f m" % [zug, wer, id, q, kf._arena(fig.position), d])
