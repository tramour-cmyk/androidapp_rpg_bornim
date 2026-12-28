# Auftrag C (Bello 26.12., 21:52): Bei RING=PERFECT gegen Krogg kam EVADED direkt ohne vorherige GOOD-Meldung.
# kampfort.gd rief strike() vor announce() auf, sodass figur.gd mit ang==null fälschlich „Hieb“ statt „Prankenhieb“ spielte.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/krogg_prankenhieb_perfect_test.gd
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Figur = preload("res://kampf/figur.gd")


class _SpyFig extends Figur:
	var ang_at_strike: String = ""
	var strike_called: bool = false

	func strike(_other, _e := {}) -> int:
		strike_called = true
		ang_at_strike = String(angesagt.get("id", "")) if angesagt is Dictionary else "null"
		return 0

	func announce(intent, at = null) -> void:
		if intent != null:
			angesagt = intent
		aim = at


var fehler := 0
var sim_ms := 0.0


func _initialize() -> void:
	_run.call_deferred()


func _pruefe(ok: bool, msg: String) -> void:
	if ok:
		print("gut  ", msg)
	else:
		print("FEHLER KROGG_PERFECT ", msg)
		fehler += 1


func _run() -> void:
	var tables: Dictionary = Tabellen.lade()
	var seed_val := 1
	var dice = Wuerfel.new(seed_val + 1)
	var skills := {}
	for s in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m in tables.monsters:
		monsters[m.id] = m
	var hs: Dictionary = tables.probe["FIGHTER"].hero
	var ms: Dictionary = tables.probe["ROGUE"].merc
	var party := [
		Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs.hero, int(hs.hp), hs.hero.second, skills),
		Mars.hero_fighter("merc", "PARTY", Vector2i(Mars.BACK, 0), ms.hero, int(ms.hp), ms.hero.second, skills),
	]
	var foes: Array = Aufruf.gegner("KROGG", monsters, dice)
	var prev_zug: String = Mars.test_gegnerzug
	Mars.test_gegnerzug = "paw"
	var kf: Node3D = Kampfort.new()
	kf.ort = "hoehle"
	kf.platz = "halle"
	kf.tempo_knopf = false
	kf.flaggen = {
		Mars.GESEHEN_RING: true,
		Mars.GESEHEN_RING_JETZT: true,
		Mars.GESEHEN_GEGEN_WOLF: true,
		"kampf_hinweis_reihe": true,
		"kampf_hinweis_kerben": true,
	}
	if not kf.setup(party, foes, tables, {"potion": 2}, func(_o): pass, seed_val, {"eroeffnung": "AMBUSHED"}):
		Mars.test_gegnerzug = prev_zug
		_pruefe(false, "Kampfort.setup fehlgeschlagen")
		quit(1)
		return
	root.add_child(kf)
	kf.ui.uhr = func() -> int: return int(round(sim_ms))
	await process_frame

	var fb = kf.figures.get("krogg", null)
	if fb == null:
		_pruefe(false, "krogg fehlt in figures")
		quit(1)
		return

	var has_paw_anim: bool = fb.anim != null and fb.anim.has_animation("Prankenhieb")
	print("INFO has_paw_anim=%s pranke=%s" % [str(has_paw_anim), str(fb.pranke)])

	if has_paw_anim:
		var ring_answered := false
		var saw_paw := false
		var saw_hieb_before_paw := false
		var paw_ang_seen := false
		for _i in 220:
			sim_ms += 1000.0 / 30.0
			await process_frame
			if kf.ring_open and not ring_answered:
				var el := sim_ms - float(kf.ring_start)
				if el >= float(kf.RING_MS) * float(kf.ring_faktor):
					kf._answer_ring(Mars.PERFECT)
					ring_answered = true
			var cur_a := String(fb.anim.current_animation) if fb.anim != null else ""
			var cur_ang := String(fb.angesagt.get("id", "")) if fb.angesagt is Dictionary else "null"
			if cur_ang == "paw":
				paw_ang_seen = true
			if cur_a == "Prankenhieb":
				saw_paw = true
				break
			if cur_a == "Hieb" and ring_answered:
				saw_hieb_before_paw = true
				break

		_pruefe(ring_answered, "RING=PERFECT wurde beantwortet")
		_pruefe(paw_ang_seen, "Kroggs angesagt.id == 'paw' wurde gesetzt")
		_pruefe(saw_paw and not saw_hieb_before_paw, "Bei RING=PERFECT spielt Krogg 'Prankenhieb' statt 'Hieb' (saw_paw=%s, hieb=%s)" % [str(saw_paw), str(saw_hieb_before_paw)])
	else:
		# Ohne Kaufmodell (reiner Linux-Logiklauf): Animation 'Prankenhieb' ist nicht messbar; Spy-Figur prueft ehrlich,
		# dass kampfort.gd bei EVADED 'paw' VOR strike() setzt (schlaegt bei Rueckbau von kampfort.gd fehl).
		var spy := _SpyFig.new()
		spy.fighter = fb.fighter
		spy.kampfort = kf
		spy.angesagt = null
		kf.add_child(spy)
		var orig_fb = kf.figures["krogg"]
		kf.figures["krogg"] = spy
		var e_fake := {
			"actor": "krogg",
			"target": "hero",
			"cue": "EVADED",
			"text": "Ansgar weicht aus.",
			"roll": ["BRS", 10, 0, 50, false, 0, false, false],
			"spell": null,
			"damage": 0,
			"hp": {"hero": 30, "merc": 20, "krogg": 55},
			"places": {"hero": Vector2i(0, 0), "merc": Vector2i(1, 0), "krogg": Vector2i(0, 0)},
			"intents": {"krogg": [{"id": "paw", "name": ["Prankenhieb", "Paw swipe"], "kind": "STRIKE", "extra": [2, 6, 0], "strong": true, "ring": true, "breakable": false, "effect": "", "break_any": false}, ["hero"]]},
			"drawn": {},
			"hidden": {},
			"status": {},
			"wege": {},
		}
		kf._play_say(e_fake)
		await process_frame
		_pruefe(spy.strike_called and spy.ang_at_strike == "paw", "Ohne Kaufmodell setzt EVADED 'paw' VOR strike() (called=%s ang_at_strike=%s)" % [str(spy.strike_called), spy.ang_at_strike])
		kf.figures["krogg"] = orig_fb
		spy.queue_free()

	kf.set_process(false)
	kf.busy = true
	kf.playing = false
	kf.ring_open = false
	if kf.worker and kf.worker.is_started():
		kf.end_asked = "QUIT"
		kf.ring_sem.post()
		kf.worker.wait_to_finish()
	kf.queue_free()
	Mars.test_gegnerzug = prev_zug
	if has_paw_anim:
		print("KROGG_PERFECT %d Fehler" % fehler)
	else:
		print("KROGG_PERFECT ohne Daten (bugbear-krogg.bin fehlt; Prankenhieb-Animation nicht geprueft, Spy %d Fehler)" % fehler)
	quit(fehler)
