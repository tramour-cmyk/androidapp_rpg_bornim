# 2.13 Kobold und Goblin (Chef 10.12., 22:19 „Ja zu 1 und 2“): im echten Kampf (Autopilot) zählt der Test je Gegner, welche Bewegungen
# er spielt. Verlangt: wer „Treffer2“ hat und mindestens zweimal getroffen wird, spielt beide Trefferbewegungen; wer „Abwehr“ hat und
# mindestens dreimal verfehlt wird, spielt sie; der Bogen des Spähers zählt nicht als Schild. Ob der Schild im Modell als Schild
# zählt (schild_kapseln), druckt er nur (offen, siehe figur.gd).
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/kobold_bew_213.gd [-- --gegner=KOBOLDS,GOBLINS,SCOUT --seed=7]
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")

var fehler := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var gegner := ["KOBOLDS", "GOBLINS", "SCOUT"]
	var saat := 7
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--gegner="):
			gegner = Array(a.substr(9).split(","))
		elif a.begins_with("--seed="):
			saat = int(a.substr(7))
	for g: String in gegner:
		await _kampf(g, saat)
	print("KOBOLDBEW %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


func _kampf(g: String, saat: int) -> void:
	seed(saat)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = g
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
	var gespielt := {}     # Kennung → {Bewegung: Zahl der Anfänge}
	var vor := {}
	var hat := {}
	for id in kf.figures:
		var f = kf.figures[id]
		if f.fighter.monster == null:
			continue
		gespielt[id] = {}
		hat[id] = [f.anim != null and f.anim.has_animation("Treffer2"), f.anim != null and f.anim.has_animation("Abwehr"), f.schild_kapseln().size(),
			f.find_children("Schild*", "MeshInstance3D", true, false).size(), Mars.koerper_of(f.fighter.monster) == Mars.SCOUT]
	var n := 0
	while n < 30 * 120:
		await process_frame
		n += 1
		for id in gespielt:
			var f = kf.figures[id]
			if f.anim == null:
				continue
			var nm := String(f.anim.current_animation)
			if nm != String(vor.get(id, "")) and nm != "":
				gespielt[id][nm] = int(gespielt[id].get(nm, 0)) + 1
			vor[id] = nm
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			break
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
			else:
				var c = kf.mars.current()
				var ts: Array = kf.mars.targets(c)
				kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	for id in gespielt:
		var s: Dictionary = gespielt[id]
		var h: Array = hat[id]
		var treffer := int(s.get("Treffer", 0)) + int(s.get("Treffer2", 0))
		var daneben := int(s.get("Abwehr", 0)) + int(s.get("Ausweichen", 0)) + int(s.get("Ausweichen links", 0)) + int(s.get("Ausweichen zurück", 0))
		var gut := true
		if h[0] and treffer >= 2 and (int(s.get("Treffer", 0)) == 0 or int(s.get("Treffer2", 0)) == 0):
			gut = false
		if h[1] and daneben >= 3 and int(s.get("Abwehr", 0)) == 0:
			gut = false
		# offen (11.12.): der Schild im Modell zählt noch nicht als Schild (figur.gd: der Kobold schlägt im Hieb durch ihn); nur Bericht
		if h[4] and h[2] > 0:
			gut = false     # der Bogen des Spähers zählt als Schild
		if not gut:
			fehler += 1
		print("KOBOLDBEW %s %s %s: Treffer2 %s, Abwehr %s, Schildkapseln %d, Netze „Schild“ %d, Späher %s; gespielt %s" % ["gut" if gut else "FEHLER", g, id,
			h[0], h[1], h[2], h[3], h[4], s])
	print("KOBOLDBEW %s: %d Bilder, Ausgang %s" % [g, n, kf.mars.outcome])
	p.queue_free()
	await process_frame
