extends SceneTree
# K1-050: Deterministischer Test fuer Spaehen durch Verweilen (ohne Bodenring).
# Prueft Radius-Formel, lineare Wartezeit (3,0 s bei 1 -> 2,0 s bei 50 -> 1,0 s bei 100) + Abbruch durch Bewegung,
# 160-Grad-Blickfeld (+-80 Grad, rundum erst durch eigene Drehung) bei Nebel rundum, Kopfschwenk-Konstante,
# Dorf-Sperre, Nebel-/Sichtgrenze, alle 3 Fundarten (verborgene Kraeuter, dunkle Wandfackel, Lauerer),
# einmaliges Ueben je Fund, kein Farmen (auch nach Save/Load & An/Aus-Loeschen),
# kein Bodenring und kein helles Fackel-Leuchten.
# Aufruf: godot --headless --path godot -s res://tests/spaehen_k1_050.gd

var fehler := 0
var spiel

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func _uebung_spaehen() -> float:
	var s: Dictionary = spiel.zustand.fertigkeiten_stand()
	if s.is_empty(): return 0.0
	return float(s["uebung"].get("Spähen", 0.0)) + float(s["werte"].get("Spähen", 0)) * 100.0

func _lauf() -> void:
	Sprache.setze("de")
	# 1. Radius-, Wartezeit-Formel & Blickfeld-/Kopfschwenk-Konstanten
	pruefe(spiel_script_radius(0, 3) == 3, "Radius Start (0, 3) = 3")
	pruefe(spiel_script_radius(7, 3) == 4, "Radius (7, 3) = 4")
	pruefe(spiel_script_radius(20, 5) == 5, "Radius (20, 5) = 5")
	pruefe(spiel_script_radius(100, 10) == 14, "Radius (100, 10) = 14")
	pruefe(spiel_script_radius(-5, -2) == 3, "Radius negativ gekappt = 3")
	pruefe(absf(spiel_script_warte(0) - 3.0) < 0.001, "Wartezeit bei Spaehen 0 = 3,0 s")
	pruefe(absf(spiel_script_warte(1) - 3.0) < 0.001, "Wartezeit bei Spaehen 1 = 3,0 s")
	pruefe(absf(spiel_script_warte(50) - 2.0) < 0.02, "Wartezeit bei Spaehen 50 ~ 2,0 s (%.3f s)" % spiel_script_warte(50))
	pruefe(absf(spiel_script_warte(100) - 1.0) < 0.001, "Wartezeit bei Spaehen 100 = 1,0 s")
	var sk_const = load("res://skripte/spiel.gd")
	var sw: Dictionary = sk_const.spaehen_werte()
	pruefe(not BrsHeld.welt().get("spaehen", {}).is_empty(), "welt.spaehen in werte.json vorhanden")
	pruefe(absf(float(sw["blick_grad"]) - 80.0) < 0.001, "Blickfeld-Halbwinkel = 80 Grad (160 Grad gesamt)")
	pruefe(float(sw["kopf_grad"]) >= 65.0 and float(sw["kopf_grad"]) <= 75.0, "Kopfschwenk liegt in +-65..75 Grad (%.1f)" % float(sw["kopf_grad"]))

	# Spiel starten (wie schleichen_karte.gd)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	spiel.set_process(false)
	spiel.zustand.brs = BrsHeld.neu().als_daten()
	spiel.zustand.fert = {}
	spiel.zustand.brs_stufe = {}
	spiel.werte = null
	spiel.zustand.fertigkeiten_stand()

	# 2. Dorf: kein Spaehen
	spiel.held.halt(); spiel.held.richtung = Vector3.ZERO
	var f_dorf: Array = spiel.spaehen_takt(3.5)
	pruefe(f_dorf.is_empty() and spiel.zustand.erspaeht.is_empty(), "im Dorf kein Spaehen")

	# 3. Wald: Kraeuter-Verteilung & echte verborgene Kraeuter
	spiel.betrete("forest", Vector2i(16, 9), "DOWN")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	spiel.set_process(false)
	spiel.held.halt(); spiel.held.richtung = Vector3.ZERO
	spiel.zustand.tag = 1
	spiel.zustand.minuten = 12 * 60
	spiel.zustand.gepflueckt.clear()
	spiel.zustand.erspaeht.clear()

	# Verteilung ueber 100 Tage pruefen (forest + deep_forest)
	var ges_f := 0
	var ges_verb := 0
	var ueberschneidung := 0
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var t := Vector2i(x, y)
			if spiel.karte.zeichen(t) != "f": continue
			for tag in range(1, 101):
				spiel.zustand.tag = tag
				var off: bool = spiel.kraut_offen_da(t)
				var verb: bool = spiel.kraut_verborgen_da(t)
				if off and verb: ueberschneidung += 1
				ges_f += 1
				if verb: ges_verb += 1
	var anteil := float(ges_verb) / maxf(1.0, float(ges_f))
	print("STAT forest 100 Tage: verb=%d / f=%d (%.2f%% aller f, %.2f%% der leeren)" % [ges_verb, ges_f, anteil * 100.0, anteil * 200.0])
	pruefe(ueberschneidung == 0, "offene und verborgene Kraeuter ueberschneiden sich nie")
	# Chef 30.12., 23:45 („ich finde nie irgendwo irgendwas“) und 23:50 („Ja, das Spähen so erweitern“): etwa fuenf statt zwei je Wald
	pruefe(anteil >= 0.22 and anteil <= 0.28, "verborgene Kraeuter liegen im Korridor 22-28%% aller f-Kacheln (%.2f%%)" % (anteil * 100.0))
	pruefe(float(ges_verb) / 100.0 >= 4.5 and float(ges_verb) / 100.0 <= 6.5, "im Mittel etwa fuenf versteckte Kraeuter je Tag (%.1f)" % (float(ges_verb) / 100.0))

	# Tag 1: konkretes verborgenes Kraut finden
	spiel.zustand.tag = 1
	spiel.zustand.minuten = 12 * 60
	var t_verb := Vector2i(-1, -1)
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var t := Vector2i(x, y)
			if spiel.kraut_verborgen_da(t):
				t_verb = t
				break
		if t_verb.x >= 0: break
	pruefe(t_verb.x >= 0, "verborgenes Kraut auf Tag 1 in forest vorhanden: %s" % str(t_verb))
	pruefe(not spiel.kraut_da(t_verb), "verborgenes Kraut ist vor dem Spaehen unsichtbar / nicht pflueckbar")

	# Held weiter weg (ausser Sicht / Reichweite): darf NICHT gefunden werden
	spiel.held.setze(Vector2i(1, 1), "DOWN")
	spiel.nebel.neu_sehen(spiel.held.kachel, spiel.held.rotation.y)
	spiel._spaehen_reset()
	var f_fern: Array = spiel.spaehen_takt(3.1)
	pruefe(not spiel.kraut_verborgen_entdeckt(t_verb), "verborgenes Kraut ausser Reichweite/Sicht bleibt unentdeckt (f=%d)" % f_fern.size())

	# Nebel-Grenze direkt testen: auf Kraut-Kachel, aber nebel.sichtbar=0 -> darf NICHT gefunden werden
	spiel.held.setze(t_verb, "DOWN")
	spiel.nebel.sichtbar.fill(0)
	spiel.nebel.erkundet.fill(0)
	spiel.nebel.haeuser_werten()
	spiel._spaehen_reset()
	spiel.spaehen_takt(3.1)
	pruefe(not spiel.kraut_verborgen_entdeckt(t_verb), "Nebel/Sicht blockiert Spaehen-Fund auf nicht sichtbarer Kachel")

	# Nebel bleibt rundum (Chef 505 C): Kachel hinter dem Helden bleibt im Nebel sichtbar
	spiel.nebel.schluessel = ""
	spiel.nebel.neu_sehen(spiel.held.kachel, spiel.held.rotation.y)
	var k_hinten := t_verb + Vector2i(0, -1)
	pruefe(Nebel.form == "kreis" and (not spiel.nebel.innen(k_hinten.x, k_hinten.y) or spiel.nebel.zeigt(k_hinten)), "Kartensicht (Nebel) bleibt rundum (form=%s)" % Nebel.form)

	# 160-Grad-Blickfeld beim Kraut: abgewandt (>80 Grad) kein Fund, zugewandt (<=80 Grad) schon
	var kraut_test_abgewandt := false
	for paare in [[Vector2i(0, -1), "UP", "DOWN"], [Vector2i(0, 1), "DOWN", "UP"], [Vector2i(-1, 0), "LEFT", "RIGHT"], [Vector2i(1, 0), "RIGHT", "LEFT"]]:
		var pos_n: Vector2i = t_verb + paare[0]
		if not spiel.karte.begehbar(pos_n): continue
		spiel.held.setze(pos_n, String(paare[1]))
		spiel.nebel.schluessel = ""
		spiel.nebel.neu_sehen(spiel.held.kachel, spiel.held.rotation.y)
		if not spiel.nebel.zeigt(t_verb): continue
		spiel._spaehen_reset()
		spiel.spaehen_takt(3.1)
		pruefe(not spiel.kraut_verborgen_entdeckt(t_verb), "verborgenes Kraut hinter dem Helden (180 Grad) wird nicht gefunden")
		spiel.held.setze(pos_n, String(paare[2]))
		spiel._spaehen_reset()
		var f_vor_kraut: Array = spiel.spaehen_takt(3.1)
		pruefe(spiel.kraut_verborgen_entdeckt(t_verb) and f_vor_kraut.any(func(f): return f["art"] == "kraut" and f["kachel"] == t_verb), "verborgenes Kraut vor dem Helden (0 Grad) nach Drehung gefunden")
		spiel.zustand.erspaeht.erase(spiel.spaeh_kraut_key(t_verb))
		kraut_test_abgewandt = true
		break
	pruefe(kraut_test_abgewandt, "begehbare Nachbarkachel fuer Kraut-Blickfeldtest gefunden")

	# Jetzt auf Kraut-Kachel: Verweilzeit je Koennen (1 -> ~3,0 s, 50 -> ~2,0 s, 100 -> ~1,0 s) & Bewegungsabbruch
	spiel.held.setze(t_verb, "DOWN")
	spiel.nebel.schluessel = ""
	spiel.nebel.neu_sehen(spiel.held.kachel, spiel.held.rotation.y)
	spiel.zustand.fert["werte"]["Spähen"] = 1
	spiel._spaehen_reset()
	var vor_ueb := _uebung_spaehen()
	pruefe(spiel.spaehen_takt(2.9).is_empty(), "Spaehen 1: nach 2,9 s noch kein Fund")
	spiel.held.richtung = Vector3(1, 0, 0)
	spiel.spaehen_takt(0.1)
	spiel.held.richtung = Vector3.ZERO
	pruefe(spiel.spaehen_still_s == 0.0, "Bewegung setzt Verweil-Uhr zurueck")
	pruefe(spiel.spaehen_takt(2.9).is_empty(), "Spaehen 1: nach 2,9 s erneutem Stehen noch kein Fund")
	var f_kraut: Array = spiel.spaehen_takt(0.2)
	var hat_kraut := f_kraut.any(func(f): return f["art"] == "kraut" and f["kachel"] == t_verb)
	pruefe(hat_kraut, "Spaehen 1: verborgenes Kraut bei ~3,0 s (3,1 s) gefunden")
	pruefe(spiel.kraut_da(t_verb), "entdecktes verborgenes Kraut ist sofort pflueckbar")
	pruefe(_uebung_spaehen() > vor_ueb, "Spaehen wurde beim Kraut-Fund geuebt (vor=%.2f nach=%.2f)" % [vor_ueb, _uebung_spaehen()])
	pruefe(spiel.zustand.fertigkeiten_stand()["bekannt"].has("Spähen"), "Spaehen ist in fert.bekannt")

	# Wartezeit bei Spaehen 50 (~2,0 s) und 100 (~1,0 s)
	spiel.zustand.erspaeht.erase(spiel.spaeh_kraut_key(t_verb))
	spiel.zustand.fert["werte"]["Spähen"] = 50
	spiel._spaehen_reset()
	pruefe(spiel.spaehen_takt(1.9).is_empty(), "Spaehen 50: nach 1,9 s noch kein Fund")
	var f_50: Array = spiel.spaehen_takt(0.2)
	pruefe(f_50.any(func(f): return f["art"] == "kraut" and f["kachel"] == t_verb), "Spaehen 50: Fund bei ~2,0 s (2,1 s)")

	spiel.zustand.erspaeht.erase(spiel.spaeh_kraut_key(t_verb))
	spiel.zustand.fert["werte"]["Spähen"] = 100
	spiel._spaehen_reset()
	pruefe(spiel.spaehen_takt(0.9).is_empty(), "Spaehen 100: nach 0,9 s noch kein Fund")
	var f_100: Array = spiel.spaehen_takt(0.2)
	pruefe(f_100.any(func(f): return f["art"] == "kraut" and f["kachel"] == t_verb), "Spaehen 100: Fund bei ~1,0 s (1,1 s)")
	spiel.zustand.fert["werte"]["Spähen"] = 1

	# Kein Farmen (Wieder-Takt & Reset)
	var nach_kraut := _uebung_spaehen()
	pruefe(spiel.spaehen_takt(2.5).is_empty(), "erneutes Verweilen an derselben Stelle liefert keinen Zweitfund")
	spiel._spaehen_reset()
	pruefe(spiel.spaehen_takt(3.1).is_empty(), "Reset + erneutes Verweilen liefert keinen Zweitfund")
	pruefe(is_equal_approx(_uebung_spaehen(), nach_kraut), "kein Farmen beim Stehenbleiben am selben Fund")

	# Pfluecken des verborgenen Krauts
	var herbs_vor: int = spiel.zustand.anzahl("herbs")
	spiel.pfluecke(t_verb)
	pruefe(spiel.zustand.anzahl("herbs") > herbs_vor and not spiel.kraut_da(t_verb), "entdecktes verborgenes Kraut laesst sich pfluecken und verschwindet")

	# 4. Lauerer auf der Karte (ohne herde.gd zu aendern): 160-Grad-Kegel vorn (+-80 Grad), nicht dahinter
	spiel.held.setze(Vector2i(16, 9), "DOWN")
	spiel.nebel.schluessel = ""
	spiel.nebel.neu_sehen(spiel.held.kachel, spiel.held.rotation.y)
	var h: Herde = spiel.herde
	var s_nah := Streuner.new()
	s_nah.karte = spiel.karte
	s_nah.art = "giant_spider"
	s_nah.nr = 77
	s_nah.kachel = spiel.held.kachel + Vector2i(0, 1)    # 0 Grad (genau vorn)
	s_nah.heim = s_nah.kachel
	s_nah.visible = true
	h.liste.append(s_nah)
	var s_grenze := Streuner.new()
	s_grenze.karte = spiel.karte
	s_grenze.art = "giant_spider"
	s_grenze.nr = 79
	s_grenze.kachel = spiel.held.kachel + Vector2i(2, 1) # ~63 Grad (<=80 Grad, noch im Kegel)
	s_grenze.heim = s_grenze.kachel
	s_grenze.visible = true
	h.liste.append(s_grenze)
	var s_seite := Streuner.new()
	s_seite.karte = spiel.karte
	s_seite.art = "giant_spider"
	s_seite.nr = 80
	s_seite.kachel = spiel.held.kachel + Vector2i(1, 0)  # 90 Grad (>80 Grad, nicht im Kegel)
	s_seite.heim = s_seite.kachel
	s_seite.visible = true
	h.liste.append(s_seite)
	var s_hinten := Streuner.new()
	s_hinten.karte = spiel.karte
	s_hinten.art = "giant_spider"
	s_hinten.nr = 81
	s_hinten.kachel = spiel.held.kachel + Vector2i(0, -1) # 180 Grad (hinter dem Helden)
	s_hinten.heim = s_hinten.kachel
	s_hinten.visible = true
	h.liste.append(s_hinten)
	var s_fern := Streuner.new()
	s_fern.karte = spiel.karte
	s_fern.art = "giant_spider"
	s_fern.nr = 78
	s_fern.kachel = spiel.held.kachel + Vector2i(0, 8)   # 0 Grad, aber ausser Radius
	s_fern.heim = s_fern.kachel
	s_fern.visible = true
	h.liste.append(s_fern)
	# Sicht der Testkacheln sicherstellen (falls ein Baum dazwischen stuende)
	for st: Streuner in [s_nah, s_grenze, s_seite, s_hinten]:
		spiel.nebel.sichtbar[st.kachel.y * spiel.nebel.breite + st.kachel.x] = 1
	var vor_lauer := _uebung_spaehen()
	var f_lauer: Array = spiel.spaehen_suche()
	pruefe(f_lauer.any(func(f): return f["art"] == "lauerer" and f["kachel"] == s_nah.kachel), "naher sichtbarer Lauerer vorn (0 Grad) wird entdeckt")
	pruefe(f_lauer.any(func(f): return f["art"] == "lauerer" and f["kachel"] == s_grenze.kachel), "sichtbarer Lauerer im Kegel (~63 Grad <= 80 Grad) wird entdeckt")
	pruefe(not f_lauer.any(func(f): return f["kachel"] == s_seite.kachel), "Lauerer seitlich (90 Grad > 80 Grad) wird nicht entdeckt")
	pruefe(not f_lauer.any(func(f): return f["kachel"] == s_hinten.kachel), "Lauerer hinter dem Helden (180 Grad > 80 Grad) wird nicht entdeckt")
	pruefe(not f_lauer.any(func(f): return f["kachel"] == s_fern.kachel), "Lauerer ausserhalb des Radius wird nicht entdeckt")
	pruefe(_uebung_spaehen() > vor_lauer, "Spaehen wurde beim Lauerer-Fund geuebt")
	# Held dreht sich selbst nach hinten (UP): erst jetzt wird der Lauerer dort entdeckt
	spiel.held.setze(Vector2i(16, 9), "UP")
	var f_umgedreht: Array = spiel.spaehen_suche()
	pruefe(f_umgedreht.any(func(f): return f["art"] == "lauerer" and f["kachel"] == s_hinten.kachel), "nach eigener Drehung nach hinten (UP) wird der Lauerer entdeckt")
	var nach_lauer := _uebung_spaehen()
	spiel.zustand.schritte += 100
	pruefe(spiel.spaehen_suche().is_empty() and is_equal_approx(_uebung_spaehen(), nach_lauer), "Lauerer farmt weder beim Wiederholen noch nach 100 Schritten")
	for st: Streuner in [s_nah, s_grenze, s_seite, s_hinten, s_fern]:
		h.liste.erase(st); st.free()

	# 4b. Gegner und Truhen in Sicht (Chef 30.12., 23:50): weiter als der Umkreis, nur vorn, nur sichtbar, jeder einmal; mit Koennen genauer
	h.liste.clear()
	spiel.held.setze(Vector2i(16, 9), "DOWN")
	spiel.zustand.fert["werte"]["Spähen"] = 1
	var rad: int = spiel._spaeh_radius_jetzt()
	var woelfe := []
	for e in [[0, rad + 1], [0, rad * 2 + 1], [0, -2]]:
		var st := Streuner.new()
		st.karte = spiel.karte; st.art = "wolf"; st.nr = 90 + woelfe.size(); st.visible = true
		st.kachel = spiel.held.kachel + Vector2i(e[0], e[1]); st.heim = st.kachel
		spiel.nebel.sichtbar[st.kachel.y * spiel.nebel.breite + st.kachel.x] = 1
		h.liste.append(st); woelfe.append(st)
	spiel.nebel.sichtbar[woelfe[0].kachel.y * spiel.nebel.breite + woelfe[0].kachel.x] = 0
	pruefe(not spiel.spaehen_suche().any(func(f): return f["art"] == "gegner"), "Gegner im Nebel wird nicht genannt")
	spiel.nebel.sichtbar[woelfe[0].kachel.y * spiel.nebel.breite + woelfe[0].kachel.x] = 1
	var vor_g := _uebung_spaehen()
	var f_g: Array = spiel.spaehen_suche().filter(func(f): return f["art"] == "gegner")
	pruefe(f_g.size() == 1 and f_g[0]["kachel"] == woelfe[0].kachel and String(f_g[0]["name"]) == Brs.name("wolf"), "Gegner vorn in Sicht mit Namen, ohne Stufe, nicht der ferne und nicht der hinten (%s)" % [f_g])
	var nach_g := _uebung_spaehen()
	pruefe(nach_g > vor_g and spiel.spaehen_suche().filter(func(f): return f["art"] == "gegner").is_empty(), "jeder Gegner wird einmal genannt und uebt")
	spiel.spaehen_lauerer_seen.clear()
	spiel.zustand.fert["werte"]["Spähen"] = int(sw["stufe_ab"])
	var f_g2: Array = spiel.spaehen_suche().filter(func(f): return f["art"] == "gegner")
	pruefe(f_g2.size() >= 1 and String(f_g2[0]["name"]).begins_with(Brs.name("wolf") + ", Stufe "), "mit mehr Koennen dazu die Stufe (%s)" % [f_g2])
	spiel.spaehen_lauerer_seen.clear()
	woelfe[0].jagt = true
	pruefe(not spiel.spaehen_suche().any(func(f): return f["kachel"] == woelfe[0].kachel), "wer schon jagt, wird nicht genannt")
	for st in woelfe: h.liste.erase(st); st.free()
	spiel.zustand.fert["werte"]["Spähen"] = 1
	for kasten: Dictionary in spiel.karte.daten["kisten"]:
		if String(kasten["id"]) != "forest_1": continue
		var kt := Vector2i(int(kasten["x"]), int(kasten["y"]))
		var truhe := func() -> Array: return spiel.spaehen_suche().filter(func(f): return f["art"] == "truhe" and f["kachel"] == kt)
		spiel.held.setze(kt + Vector2i(0, 1), "UP")
		spiel.nebel.sichtbar[kt.y * spiel.nebel.breite + kt.x] = 1
		spiel.zustand.erspaeht.erase("truhe:forest_1")
		spiel.zustand.setze("kiste:forest_1")
		pruefe(truhe.call().is_empty(), "geoeffnete Truhe wird nicht genannt")
		spiel.zustand.flaggen.erase("kiste:forest_1")
		pruefe(truhe.call().size() == 1 and truhe.call().is_empty(), "ungeoeffnete Truhe wird einmal genannt")

	# Save/Load-Roundtrip auf Zustand
	var json_str := JSON.stringify(spiel.zustand.als_daten())
	var geladen: Zustand = Zustand.aus_daten(JSON.parse_string(json_str))
	pruefe(geladen.erspaeht.size() == spiel.zustand.erspaeht.size() and geladen.erspaeht.has(spiel.spaeh_kraut_key(t_verb)), "erspaeht ueberlebt Save/Load-Roundtrip")

	# Marken-Check (kein Bodenring, nur Label3D)
	pruefe(not spiel.gebiet.spaeh_marken.is_empty(), "Spaeh-Marken wurden angelegt")
	var nur_label: bool = spiel.gebiet.spaeh_marken.all(func(n): return n is Label3D)
	pruefe(nur_label, "alle Spaeh-Marken sind reine Label3D (kein Bodenring / Mesh / Light)")

	# 5. Hoehle: dunkle Wandfackel (erst abgewandt = kein Fund, zugewandt = Fund)
	spiel.betrete("cave", Vector2i(10, 13), "RIGHT")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	spiel.set_process(false)
	spiel.held.halt(); spiel.held.richtung = Vector3.ZERO
	spiel.nebel.schluessel = ""
	spiel.nebel.neu_sehen(spiel.held.kachel, spiel.held.rotation.y)
	var lichter_vor: int = spiel.gebiet.find_children("*", "Light3D", true, false).size()
	var vor_wf := _uebung_spaehen()
	spiel._spaehen_reset()
	pruefe(spiel.spaehen_takt(3.1).is_empty(), "abgewandte dunkle Wandfackel 'gang' hinter dem Helden wird nicht gefunden")
	spiel.held.setze(Vector2i(10, 13), "LEFT")
	spiel._spaehen_reset()
	var f_wf: Array = spiel.spaehen_takt(3.1)
	var hat_gang := f_wf.any(func(f): return f["art"] == "fackel" and f["id"] == "gang")
	var hat_teich := f_wf.any(func(f): return f["art"] == "fackel" and f["id"] == "teich")
	pruefe(hat_gang, "dunkle Wandfackel 'gang' im Blickfeld & Radius gefunden")
	pruefe(not hat_teich, "ferne Wandfackel 'teich' ausserhalb des Radius nicht gefunden")
	pruefe(_uebung_spaehen() > vor_wf, "Spaehen wurde bei dunkler Wandfackel geuebt")
	var wf_gang: Dictionary = Wandfackeln.bei(spiel.karte, Vector2i(9, 13), Vector2i(10, 13))
	pruefe(not wf_gang.is_empty() and not Wandfackeln.brennt(spiel.karte, wf_gang), "dunkle Wandfackel bleibt aus (kein Leuchten)")
	var lichter_nach: int = spiel.gebiet.find_children("*", "Light3D", true, false).size()
	pruefe(lichter_nach == lichter_vor, "Spaehen erzeugt kein neues Light3D in der Hoehle (%d == %d)" % [lichter_nach, lichter_vor])
	# An/Aus/Loeschen farmt nicht
	var nach_wf := _uebung_spaehen()
	spiel.zustand.setze(Wandfackeln.merker(wf_gang))
	spiel.zustand.flaggen.erase(Wandfackeln.merker(wf_gang))
	spiel._spaehen_reset()
	pruefe(spiel.spaehen_takt(3.1).is_empty() and is_equal_approx(_uebung_spaehen(), nach_wf), "Anzuenden/Loeschen der Fackel erlaubt kein Farmen")

	print("SPAEHEN_K1_050 %s (%d Fehler)" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(0 if fehler == 0 else 1)

func spiel_script_radius(sp: int, wh: int) -> int:
	var sk = load("res://skripte/spiel.gd")
	return sk.spaeh_radius(sp, wh)

func spiel_script_warte(sp: int) -> float:
	var sk = load("res://skripte/spiel.gd")
	return sk.spaeh_warte_s(sp)
