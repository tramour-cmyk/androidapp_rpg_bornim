extends SceneTree
# Nach der Flucht lässt ein Monster den Helden Streuner.FLED_CALM_MS in Ruhe, auch über einen Ortswechsel: die Uhr der Herde läuft an
# allen Orten weiter und beginnt nur mit einem neuen Spiel neu. Aufruf: im Ordner godot mit -s res://tests/flucht_ortswechsel.gd
# -> „FLUCHTORTSWECHSEL n Fehler“

const ZUEGE := 5     # so oft höchstens neu ziehen

var fehler := 0
var spiel

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func hin(k: String, t: Vector2i) -> void:
	spiel.betrete(k, t, "DOWN")
	for i in 3: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()

func _lauf() -> void:
	if not FileAccess.file_exists("res://daten/forest.bin") and OS.get_environment("KERNTEST") == "1":
		print("ohne gebaute Modelle nicht geprüft"); print("FLUCHTORTSWECHSEL 0 Fehler"); quit(0); return
	Herde.beachten_nicht = false
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	for spielzeit: int in [0, 300000]:     # gleich zu Beginn und nach fünf Minuten im Wald
		for im_dorf: int in [0, 5000, 20000]:
			# Die Herde wird gewürfelt, in etwa 1 von 260 Würfen ohne Jäger: dann neu ziehen, ohne Jäger in ZUEGE Würfen rot
			var jaeger: Array = []
			for zug in ZUEGE:
				Herde.neues_spiel()
				await hin("village", Vector2i(8, 9))
				await hin("forest", Vector2i(13, 14))
				jaeger = spiel.herde.liste.filter(func(x): return x.temper() == "JAEGER")
				if not jaeger.is_empty(): break
			if jaeger.is_empty():
				pruefe(false, "kein Jäger im Wald in %d Würfen" % ZUEGE)
				continue
			spiel.set_process(false)
			var h: Herde = spiel.herde
			h.aus = true     # kein Kampf, während die Zeit vergeht
			while h.jetzt < spielzeit: h.schritt(1.0)
			var s: Streuner = jaeger[0]
			var nr := h.liste.find(s)
			h.nach_kampf(s, "FLED")
			var ab: int = h.jetzt
			spiel.set_process(true)
			await hin("village", Vector2i(8, 9))
			pruefe(spiel.herde == null, "im Dorf keine Herde")
			spiel.set_process(false)
			for i in im_dorf / 100: spiel._process(0.1)
			spiel.set_process(true)
			await hin("forest", Vector2i(13, 14))
			h = spiel.herde
			var rest: int = h.liste[nr].ruhig_bis - h.jetzt
			var soll := Streuner.FLED_CALM_MS - im_dorf
			pruefe(rest <= soll and rest > soll - 1500, "nach %d s im Wald und %d s im Dorf noch %d ms Ruhe (erwartet knapp %d)" % [spielzeit / 1000, im_dorf / 1000, rest, soll])
	Herde.neues_spiel()
	pruefe(Herde.uhr == 0 and Streuner.geste_zuletzt_ms <= -Streuner.GESTE_ABSTAND_MS, "neues Spiel: die Uhr beginnt neu, die letzte Geste sperrt nicht")
	print("FLUCHTORTSWECHSEL %d Fehler" % fehler)
	quit(1 if fehler else 0)
