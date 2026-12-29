extends SceneTree
# Rücken-Umhang 552: Rechenzeit am Rechner mit und ohne Umhang. 24 Helden (Drehteller, Rennen) nebeneinander, je Lauf 600 Bilder
# ohne Bildtakt, gemessen die Zeit je Bild (Bewegung, Feder, Fall, Haut, Zeichnen); drei Läufe im Wechsel, der Median zählt.
# Nur mit Fenster und Kaufdaten:  godot --path . --rendering-driver vulkan --rendering-method mobile -s res://tests/umhang_zeit_552.gd
const N := 24
const BILDER := 600

func _initialize() -> void: _l.call_deferred()

func _mess(mit: bool) -> float:
	var reihe := GridContainer.new()
	reihe.columns = 8
	reihe.size = Vector2(1200, 700)
	root.add_child(reihe)
	for i in N:
		var hw := BrsHeld.fuer_spiel("Test", "Mensch", "Wachsoldat")
		var a: Dictionary = hw.ausruestung.duplicate()
		if mit: a["CLOAK"] = {"base": "cloak"}
		else: a.erase("CLOAK")
		var d := Drehteller.new({"herkunft": "Wachsoldat", "volk": "HUMAN", "aussehen": {"geschlecht": "m"}, "ausruestung": a}, 0.8, false)
		d.custom_minimum_size = Vector2(150, 250)
		reihe.add_child(d)
		if d.teller:
			var ap := Gebiet.finde(d.teller, "AnimationPlayer") as AnimationPlayer
			if ap:
				Gebiet.bewegungen(ap, ["Rennen"])
				if ap.has_animation("Rennen"): ap.play("Rennen")
	for i in 60: await process_frame
	var t0 := Time.get_ticks_usec()
	for i in BILDER: await process_frame
	var wand := (Time.get_ticks_usec() - t0) / 1000.0 / BILDER
	reihe.queue_free()
	for i in 10: await process_frame
	return wand

func _l() -> void:
	if not HauptmenueHelden.da():
		print("UMHANGZEIT552 ohne Kaufdaten"); quit(0); return
	Beute.plaetze_aus_probe = []
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var erg := {false: [], true: []}
	for lauf in 3:
		for mit in [false, true]:
			var r: float = await _mess(mit)
			erg[mit].append(r)
			print("UMHANGZEIT552 %s Umhang, Lauf %d: %.3f ms je Bild (%d Helden)" % ["mit" if mit else "ohne", lauf + 1, r, N])
	erg[false].sort(); erg[true].sort()
	print("UMHANGZEIT552 Median ohne %.3f ms, mit %.3f ms: der Umhang kostet je Held %.3f ms je Bild" % [erg[false][1], erg[true][1], (erg[true][1] - erg[false][1]) / N])
	quit(0)
