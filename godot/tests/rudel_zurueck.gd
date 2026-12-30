extends "res://tests/rudel_karte.gd"
# Der Anführer eines Rudels kommt nicht vorbei und geht ein Stück rückwärts (herde.gd _zuegle, streuner.gd geh_zurueck): nie auf eine
# Kachel, auf der schon einer steht, auch nicht der Held; und taucht der Held dabei auf, endet der Rückwärtsgang gleich, ohne Sprung.
# Aufruf: im Ordner godot --headless -s res://tests/rudel_zurueck.gd; maßgeblich ist die Zeile RUDELKARTE.

const BAHN: Array[Vector2i] = [Vector2i(2, 18), Vector2i(3, 18), Vector2i(4, 18), Vector2i(5, 17), Vector2i(6, 16), Vector2i(6, 15)]

func _start(bilder: int, zahl: int) -> Streuner:
	_herde("forest", Vector2i(18, 30), 1)
	h.enc = h.enc.duplicate()
	h.enc["streuner"] = 0
	var s := _setze("goblin", BAHN[0], zahl)
	s.gedreht = PI / 2
	s.blick = Vector2i(1, 0)
	s.geh_gang(BAHN, h.jetzt, h._ms_kachel(BAHN, 420))
	s.verweilen_bis = 1 << 40
	s.geste_ab = 1 << 40
	for i in bilder: h.schritt(DT)
	return s

## ein Begleiter klemmt dicht vor ihm fest (dort, wohin er geht): nach warte_auf_ms will er zurück
func _klemme(s: Streuner) -> void:
	var b := s.gefolge[0]
	var v := Begleiter.achse(s.gedreht)
	b.ort = Vector2(s.position.x, s.position.z) + (-v if s.rueck else v) * (2.0 * b.breit + float(Begleiter.leib("goblin")["hinten" if s.rueck else "vorn"]))
	b._stelle_hin()

func _lauf() -> void:
	spiel = SpielStub.new()
	root.add_child(spiel)
	spiel.add_child(spiel.held)
	spiel.add_child(spiel.leute)
	spiel.hw = BrsHeld.neu()
	werte = Begleiter.werte()
	Streuner.Figur.ruhe_laut_ms = 1 << 40
	# 1. was hinter ihm steht (der Begleiter vor ihm kommt nicht weg: er weicht hier nicht)
	var sonst := werte.duplicate(true)
	for k in ["weichen", "beschleunigen"]: werte[k] = 0.0
	for was in ["niemand", "der Held", "ein Keiler"]:
		Herde.beachten_nicht = true
		var s := _start(60, 1)
		var hinten := s.gang.kacheln[maxi(s.gang.index_bei(h.jetzt) - 1, 0)]
		var o: Streuner = null
		if was == "der Held": _held_auf(h.karte, hinten)
		elif was == "ein Keiler":
			o = _setze("boar", hinten, 0)
			o.verweilen_bis = 1 << 40
			o.naechst_ms = 1 << 40
			o.geste_ab = 1 << 40
		kaempfe.clear()
		var ging := false
		for i in int(12.0 / DT):
			_klemme(s)
			h.schritt(DT)
			ging = ging or s.rueck
			if ging and was == "niemand": break
			if not kaempfe.is_empty(): break
		if was == "niemand": pruefe(ging, "hinter ihm ist frei: er geht rückwärts")
		else: pruefe(not ging and s.kachel != hinten and kaempfe.is_empty(), "hinter ihm steht %s: er wartet" % was)
	for k in ["weichen", "beschleunigen"]: werte[k] = sonst[k]
	# 2. der Held taucht auf, während er rückwärts geht
	Herde.beachten_nicht = false
	for n in [40, 50, 60, 70, 80]:
		var dauer := {}
		var sprung := 0.0
		for r: bool in [false, true]:
			var s := _start(n, 0)
			if r: s.geh_zurueck(h.jetzt, h._ms_kachel(s.gang.kacheln, 420) / float(werte["zurueck_tempo"]))
			h.schritt(DT)
			h.frieden_bis = 0
			s.ruhig_bis = 0
			s.verweilen_bis = h.jetzt
			s.naechst_ms = h.jetzt
			_held_auf(h.karte, s.kachel + Vector2i(3, 0))
			var t0 := h.jetzt
			var d0 := s.position.distance_to(spiel.held.position)
			dauer[r] = 99.0
			for i in 250:
				var p := s.position
				h.schritt(DT)
				if r: sprung = maxf(sprung, p.distance_to(s.position))
				if s.position.distance_to(spiel.held.position) < d0 - 1.0 or not kaempfe.is_empty():
					dauer[r] = (h.jetzt - t0) / 1000.0
					break
		pruefe(dauer[true] < 3.2 and sprung < 0.2, "der Held taucht auf (Bild %d): rückwärts nach %.1f s einen Meter näher (vorwärts %.1f s, unter 3.2), größter Schritt je Bild %.2f m" % [n, dauer[true], dauer[false], sprung])
	# 3. der Held taucht auf, während er rückwärts geht (sein Gang hat dann nur noch die eine Kachel), und der Begleiter klemmt ihn
	# auch dabei fest: länger als warte_auf_ms, und es gibt kein Stück mehr, das er zurückgehen könnte
	for k in ["weichen", "beschleunigen"]: werte[k] = 0.0
	for n in [40, 50, 60, 70, 80]:
		Herde.beachten_nicht = true
		var s := _start(n, 1)
		s.geh_zurueck(h.jetzt, h._ms_kachel(s.gang.kacheln, 420) / float(werte["zurueck_tempo"]))
		for i in 6: h.schritt(DT)
		s.brich_ab(h.jetzt)
		var eine := s.gang != null and s.gang.kacheln.size() == 1
		var laengst := 0
		var heil := true
		for i in int(12.0 / DT):
			_klemme(s)
			var vor := s.stoss_ms
			h.schritt(DT)
			laengst = maxi(laengst, s.stoss_ms)
			# nach dem Fehler blieb stoss_ms auf 0 stehen, ohne dass er rückwärts ging
			if vor + int(DT * 1000.0) >= int(werte["warte_auf_ms"]) and s.stoss_ms == 0 and s.gang != null and s.gang.kacheln.size() == 1: heil = false
		pruefe(eine and laengst > int(werte["warte_auf_ms"]) and heil, "festgeklemmt mit nur einer Kachel vor sich (Bild %d): er wartet %.1f s, ohne umzukehren" % [n, laengst / 1000.0])
	for k in ["weichen", "beschleunigen"]: werte[k] = sonst[k]
	h.free()
	Herde.neues_spiel()
	print("RUDELKARTE %d Fehler" % fehler)
	quit(1 if fehler else 0)
