extends SceneTree
# 1505: Die Physik übernimmt einen Sterbenden bei jeder Bildrate im selben Takt und mit derselben Geschwindigkeit. tod_ragdoll_1215
# läuft seit dem 29.12. mit festem Bildtakt und sieht das nicht mehr. Der Test startet sich selbst zweimal, mit 30 und mit 60 Bildern
# je Sekunde (--fixed-fps gilt für ein ganzes Programm), und vergleicht je einen Goblin und ein Skelett (Gift, ohne Stoß).
# Braucht die gebauten Modelle, darum nicht im Logiksatz.
# Exit 1 bei Fehlern. Aufruf: im Ordner godot mit -s res://tests/uebernahme_1505.gd

const ARTEN := ["GOBLINS", "SKELETONS"]
const TOD_TAKT := 40            # Takte der Physik von Kampfbeginn bis zum Tod; gerade, damit er bei 30 Bildern auf eine Bildgrenze fällt
const GRENZE_MPS := 0.05      # gemessen 29.12.: heute 0,0000 (14 Läufe, auch unter Last und auf einem Kern), mit zurückgebautem 1505 0,42 (Goblin) und 0,99 (Skelett)

var _r = null
var _seit := 0
var _werte := []


## läuft nach allen Figuren: Takt und Geschwindigkeiten im Augenblick der Übernahme
class Schreiber extends Node:
	var melde: Callable
	func _process(_d: float) -> void: melde.call()
	func _physics_process(_d: float) -> void: melde.call()


func _initialize() -> void:
	(_kind if "kind" in OS.get_cmdline_user_args() else _vergleich).call_deferred()


func _schreibe() -> void:
	if _r == null or _r.phase != "physik":
		return
	_werte = [Engine.get_physics_frames() - _seit]
	for n in _r.koerper:
		var v: Vector3 = (_r.koerper[n] as RigidBody3D).linear_velocity
		_werte.append([n, v.x, v.y, v.z])
	_r = null


func _kind() -> void:
	preload("res://kampf/figur.gd").ragdoll_probe = true
	preload("res://kampf/ragdoll.gd").bildrate_pruefen = false
	var s := Schreiber.new()
	s.melde = _schreibe
	s.process_priority = 200
	s.process_physics_priority = 200
	root.add_child(s)
	for art in ARTEN:
		var p = preload("res://kampf/probe.gd").new()
		p.hero_cls = "FIGHTER"
		p.merc_cls = "CLERIC"
		p.foe = art
		root.add_child(p)
		await process_frame
		p._start(5)
		var feinde := []
		for i in 60:
			feinde = p.fight.figures.values().filter(func(f): return f.fighter.monster != null)
			if not feinde.is_empty():
				break
			await process_frame
		if feinde.is_empty():
			print("KIND1505 %s []" % art)
			continue
		var fig = feinde[0]
		await physics_frame
		_seit = Engine.get_physics_frames()
		while Engine.get_physics_frames() - _seit < TOD_TAKT:
			await physics_frame
		fig.tod_treffer = {"art": "still", "anteil": 0.6, "kritisch": false, "glied": "brust"}
		seed(7)
		_werte = []
		_seit = Engine.get_physics_frames()
		fig.die()
		_r = fig.ragdoll
		for i in 120:
			if _r == null:
				break
			await physics_frame
		print("KIND1505 %s %s" % [art, JSON.stringify(_werte)])
		p.fight.queue_free()
		p.queue_free()
		await process_frame
	quit()


func _lauf(bilder: int) -> Dictionary:
	var aus := []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--fixed-fps", str(bilder),
		"--quit-after", "3000", "-s", "res://tests/uebernahme_1505.gd", "--", "kind"], aus, true)
	var werte := {}
	for z in String(aus[0]).split("\n"):
		if z.begins_with("KIND1505 "):
			werte[z.get_slice(" ", 1)] = JSON.parse_string(z.substr(z.find("[")))
		elif z.contains("SCRIPT ERROR"):
			print(z)
	return werte


func _vergleich() -> void:
	var fehler := 0
	var a := _lauf(30)
	var b := _lauf(60)
	for art in ARTEN:
		var x: Array = a.get(art, [])
		var y: Array = b.get(art, [])
		if x.size() < 2 or x.size() != y.size():
			print("UEBERNAHME1505 %s: FEHLER (keine Übernahme gemessen: %d und %d Werte)" % [art, x.size(), y.size()])
			fehler += 1
			continue
		var weit := 0.0
		var wo := ""
		var tempo := 0.0
		for i in range(1, x.size()):
			var vx := Vector3(x[i][1], x[i][2], x[i][3])
			var vy := Vector3(y[i][1], y[i][2], y[i][3])
			tempo = maxf(tempo, vy.length())
			if vx.distance_to(vy) >= weit:
				weit = vx.distance_to(vy)
				wo = String(x[i][0])
		var gut: bool = int(x[0]) == int(y[0]) and weit < GRENZE_MPS
		print("UEBERNAHME1505 %s: %s (Übernahme nach %d und %d Takten, Geschwindigkeit höchstens %.4f m/s verschieden: %s, schnellstes Glied %.2f m/s)" % [art,
			"gut" if gut else "FEHLER", int(x[0]), int(y[0]), weit, wo, tempo])
		fehler += 0 if gut else 1
	print("UEBERNAHME1505 %s" % ("alles gut" if fehler == 0 else "%d Fehler" % fehler))
	quit(1 if fehler > 0 else 0)
