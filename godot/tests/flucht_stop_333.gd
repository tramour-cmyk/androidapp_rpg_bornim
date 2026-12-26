# (a) Bello 26.12. (AUSTAUSCH.md:3862, 3868): nach Ende von _flucht_laufen ist die Figur unsichtbar,
# _process ist aus (set_process(false)) und die Rennbewegung ist gestoppt (anim.stop()).
# Zudem bleibt trittfest.gd bei nicht sichtbarer Figur inaktiv (and figur.visible).
# Läuft ohne Kaufmodelle im Logiksatz: im Ordner godot mit --headless --path . -s res://tests/flucht_stop_333.gd
extends SceneTree

const Figur = preload("res://kampf/figur.gd")
const Trittfest = preload("res://kampf/trittfest.gd")
const Mars = preload("res://regeln/mars.gd")

var fehler := 0
var geprueft := 0


func _pruefe(was: String, gut: bool, info := "") -> void:
	geprueft += 1
	if not gut:
		fehler += 1
		print("FEHLER FLUCHTSTOP333 %s%s" % [was, " (" + info + ")" if info != "" else ""])


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var tab := Tabellen.lade()
	var monsters := {}
	for m: Dictionary in tab.monsters:
		monsters[String(m.id)] = m

	var f: Figur = Figur.new()
	f.fighter = Mars.monster_fighter("ratte", Vector2i(Mars.FRONT, 0), monsters["giant_rat"], 20)
	f.anim = AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	var rennen := Animation.new()
	rennen.length = 0.5
	rennen.loop_mode = Animation.LOOP_LINEAR
	lib.add_animation("Rennen", rennen)
	f.anim.add_animation_library("", lib)
	f.add_child(f.anim)
	f.weg = {"Rennen": [0.0]}
	root.add_child(f)
	await process_frame

	f.position = Vector3.ZERO
	f.rotation.y = PI
	f.flieht = true
	f.visible = true
	f.set_process(true)
	f._flucht_laufen([Vector3(0.0, 0.0, -1.0)])
	var bis := Time.get_ticks_msec() + 12000
	while f.tween != null and f.tween.is_running() and Time.get_ticks_msec() < bis:
		await process_frame
	for _i in 3:
		await process_frame

	_pruefe("tween beendet", f.tween == null or not f.tween.is_running())
	_pruefe("not f.visible nach _flucht_laufen", not f.visible, "visible=%s" % str(f.visible))
	_pruefe("not f.is_processing() nach _flucht_laufen", not f.is_processing(), "is_processing=%s" % str(f.is_processing()))
	_pruefe("not f.anim.is_playing() nach _flucht_laufen", not f.anim.is_playing(), "is_playing=%s cur=%s" % [str(f.anim.is_playing()), String(f.anim.current_animation)])

	# Trittfest-Probe: bei sichtbarer Figur mit "Rennen" aktiv, bei nicht sichtbarer Figur trotz laufendem "Rennen" bleibt gang=false (fest wird geleert)
	var sk := Skeleton3D.new()
	var r_idx := sk.add_bone("root")
	sk.set_bone_rest(r_idx, Transform3D(Basis.IDENTITY, Vector3(0.0, 1.0, 0.0)))
	for nm: String in Trittfest.PFOTEN:
		var m_idx := sk.add_bone("mid_" + nm)
		sk.set_bone_parent(m_idx, r_idx)
		sk.set_bone_rest(m_idx, Transform3D(Basis.IDENTITY, Vector3(0.0, -0.5, 0.0)))
		var p_idx := sk.add_bone(nm)
		sk.set_bone_parent(p_idx, m_idx)
		sk.set_bone_rest(p_idx, Transform3D(Basis.IDENTITY, Vector3(0.0, -0.5, 0.0)))
	sk.reset_bone_poses()
	var tf: Trittfest = Trittfest.new()
	tf.figur = f
	sk.add_child(tf)
	root.add_child(sk)
	await process_frame
	f.down = false
	f.anim.play("Rennen")
	f.visible = true
	tf.fest = {"vpfoteL": Vector3(1.0, 0.0, 1.0)}
	tf._process_modification_with_delta(0.016)
	_pruefe("trittfest aktiv bei figur.visible", not tf.fest.is_empty(), "fest=%s" % str(tf.fest))
	f.visible = false
	tf.fest = {"vpfoteL": Vector3(1.0, 0.0, 1.0)}
	tf._process_modification_with_delta(0.016)
	_pruefe("trittfest inaktiv bei not figur.visible", tf.fest.is_empty(), "fest=%s" % str(tf.fest))

	sk.free()
	f.free()
	print("FLUCHTSTOP333 %d geprüft, %d Fehler" % [geprueft, fehler])
	quit(fehler)
