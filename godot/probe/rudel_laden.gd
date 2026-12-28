extends SceneTree
# Rudel auf der Karte: Betreten wie im Spiel (betrete, dann die Ortsblende aus spiel.gd ortsworte), mit und ohne Rudel, kalt (kein
# Modell im Speicher, wie beim ersten Mal nach dem Start) und warm. Zeile RUDELLADEN je Lage: Aufbau ms, Blende ms, zusammen; Begleiter,
# die beim Aufgehen fertig sind; dann 10 s Spiel mit stehendem Helden: die längsten Bilder. Aufruf wie rudel_bild_mess.gd, Zusatz -- --rudelladen

const LAGEN := [["forest", Vector2i(9, 17)], ["deep_forest", Vector2i(21, 18)]]

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 10: await process_frame
	Engine.max_fps = 0
	Herde.beachten_nicht = true
	spiel.zustand.minuten = 720
	for lauf in 2:
		for l in LAGEN.slice(1):
			for art in ["FULL kalt", "NAME warm", "NAME warm"]:
				for an in ([false, true] if lauf % 2 == 0 else [true, false]):
					Begleiter.werte()["an"] = an
					if art == "FULL kalt": ModellSpeicher.leeren()
					else:     # alles schon einmal gelesen
						var da = spiel.herde
						if da != null: da._baue_alle()
					Ortsblende.besuche = [] if art == "FULL kalt" else [l[0], l[0], l[0], l[0], l[0]]
					seed(7)
					Herde.bestand[l[0]] = load("res://probe/rudel_bild_mess.gd").new()._bestand([l[0], "", l[1], []], 7 if l[0] == "forest" else 13)
					spiel.blende.color.a = 1.0
					var t0 := Time.get_ticks_msec()
					spiel.betrete(l[0], l[1], "DOWN")
					var t1 := Time.get_ticks_msec()
					seed(7)     # derselbe Satz, dieselbe Lesezeit
					Ortsblende.letzter["satz"] = null
					await spiel.ortsworte("forest" if l[0] != "forest" else "deep_forest", false)
					var t2 := Time.get_ticks_msec()
					var alle := []
					for s in spiel.herde._rudel(): alle.append_array(s.gefolge)
					var fertig := alle.filter(func(b: Begleiter) -> bool: return b.bau == Begleiter.FERTIG).size()
					var bild: Array[float] = []
					var vor := Time.get_ticks_usec()
					while Time.get_ticks_msec() - t2 < 10000:
						await process_frame
						var n := Time.get_ticks_usec()
						bild.append((n - vor) / 1000.0)
						vor = n
					bild.sort()
					print("RUDELLADEN lauf %d %s %s rudel=%s aufbau=%d blende=%d zusammen=%d fertig=%d/%d danach median=%.1f längste=%s" % [lauf, l[0], art, an, t1 - t0, t2 - t1, t2 - t0, fertig, alle.size(), bild[int(bild.size() / 2.0)], bild.slice(-4).map(func(x: float) -> int: return int(x))])
	quit(0)
