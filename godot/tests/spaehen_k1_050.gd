extends SceneTree
# K1-050: Deterministischer Test fuer Spaehen durch Verweilen (ohne Bodenring).
# Prueft Radius-Formel, Verweilzeit (~1,5 s) + Abbruch durch Bewegung, Dorf-Sperre,
# Nebel-/Sichtgrenze, alle 3 Fundarten (verborgene Kraeuter, dunkle Wandfackel, Lauerer),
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
	# 1. Radius-Formel
	pruefe(spiel_script_radius(0, 3) == 3, "Radius Start (0, 3) = 3")
	pruefe(spiel_script_radius(7, 3) == 4, "Radius (7, 3) = 4")
	pruefe(spiel_script_radius(20, 5) == 5, "Radius (20, 5) = 5")
	pruefe(spiel_script_radius(100, 10) == 14, "Radius (100, 10) = 14")
	pruefe(spiel_script_radius(-5, -2) == 3, "Radius negativ gekappt = 3")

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
	var f_dorf: Array = spiel.spaehen_takt(2.0)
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
	pruefe(anteil >= 0.10 and anteil <= 0.15, "verborgene Kraeuter liegen im Korridor 10-15%% aller f-Kacheln (%.2f%%)" % (anteil * 100.0))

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
	var f_fern: Array = spiel.spaehen_takt(1.6)
	pruefe(not spiel.kraut_verborgen_entdeckt(t_verb), "verborgenes Kraut ausser Reichweite/Sicht bleibt unentdeckt (f=%d)" % f_fern.size())

	# Nebel-Grenze direkt testen: auf Kraut-Kachel, aber nebel.sichtbar=0 -> darf NICHT gefunden werden
	spiel.held.setze(t_verb, "DOWN")
	spiel.nebel.sichtbar.fill(0)
	spiel.nebel.erkundet.fill(0)
	spiel.nebel.haeuser_werten()
	spiel._spaehen_reset()
	spiel.spaehen_takt(1.6)
	pruefe(not spiel.kraut_verborgen_entdeckt(t_verb), "Nebel/Sicht blockiert Spaehen-Fund auf nicht sichtbarer Kachel")

	# Jetzt mit Sicht: Verweilzeit pruefen (1,0 s reicht nicht, Bewegung setzt zurueck, 1,5 s loest aus)
	spiel.nebel.schluessel = ""
	spiel.nebel.neu_sehen(spiel.held.kachel, spiel.held.rotation.y)
	spiel._spaehen_reset()
	var vor_ueb := _uebung_spaehen()
	pruefe(spiel.spaehen_takt(1.0).is_empty(), "nach 1,0 s noch kein Spaehen")
	spiel.held.richtung = Vector3(1, 0, 0)
	spiel.spaehen_takt(0.1)
	spiel.held.richtung = Vector3.ZERO
	pruefe(spiel.spaehen_still_s == 0.0, "Bewegung setzt Verweil-Uhr zurueck")
	pruefe(spiel.spaehen_takt(1.4).is_empty(), "nach 1,4 s erneutem Stehen noch kein Spaehen")
	var f_kraut: Array = spiel.spaehen_takt(0.2)
	var hat_kraut := f_kraut.any(func(f): return f["art"] == "kraut" and f["kachel"] == t_verb)
	pruefe(hat_kraut, "verborgenes Kraut nach ~1,5 s gefunden")
	pruefe(spiel.kraut_da(t_verb), "entdecktes verborgenes Kraut ist sofort pflueckbar")
	pruefe(_uebung_spaehen() > vor_ueb, "Spaehen wurde beim Kraut-Fund geuebt (vor=%.2f nach=%.2f)" % [vor_ueb, _uebung_spaehen()])
	pruefe(spiel.zustand.fertigkeiten_stand()["bekannt"].has("Spähen"), "Spaehen ist in fert.bekannt")

	# Kein Farmen (Wieder-Takt & Reset)
	var nach_kraut := _uebung_spaehen()
	pruefe(spiel.spaehen_takt(2.5).is_empty(), "erneutes Verweilen an derselben Stelle liefert keinen Zweitfund")
	spiel._spaehen_reset()
	pruefe(spiel.spaehen_takt(1.6).is_empty(), "Reset + erneutes Verweilen liefert keinen Zweitfund")
	pruefe(is_equal_approx(_uebung_spaehen(), nach_kraut), "kein Farmen beim Stehenbleiben am selben Fund")

	# Pfluecken des verborgenen Krauts
	var herbs_vor: int = spiel.zustand.anzahl("herbs")
	spiel.pfluecke(t_verb)
	pruefe(spiel.zustand.anzahl("herbs") > herbs_vor and not spiel.kraut_da(t_verb), "entdecktes verborgenes Kraut laesst sich pfluecken und verschwindet")

	# 4. Lauerer auf der Karte (ohne herde.gd zu aendern)
	var h: Herde = spiel.herde
	var s_nah := Streuner.new()
	s_nah.karte = spiel.karte
	s_nah.art = "giant_spider"
	s_nah.nr = 77
	s_nah.kachel = spiel.held.kachel + Vector2i(1, 0)
	s_nah.heim = s_nah.kachel
	s_nah.visible = true
	h.liste.append(s_nah)
	var s_fern := Streuner.new()
	s_fern.karte = spiel.karte
	s_fern.art = "giant_spider"
	s_fern.nr = 78
	s_fern.kachel = spiel.held.kachel + Vector2i(8, 0)
	s_fern.heim = s_fern.kachel
	s_fern.visible = true
	h.liste.append(s_fern)
	spiel.nebel.schluessel = ""
	spiel.nebel.neu_sehen(spiel.held.kachel, spiel.held.rotation.y)
	var vor_lauer := _uebung_spaehen()
	var f_lauer: Array = spiel.spaehen_suche()
	pruefe(f_lauer.any(func(f): return f["art"] == "lauerer" and f["kachel"] == s_nah.kachel), "naher sichtbarer Lauerer wird entdeckt")
	pruefe(not f_lauer.any(func(f): return f["kachel"] == s_fern.kachel), "Lauerer ausserhalb des Radius wird nicht entdeckt")
	pruefe(_uebung_spaehen() > vor_lauer, "Spaehen wurde beim Lauerer-Fund geuebt")
	var nach_lauer := _uebung_spaehen()
	spiel.zustand.schritte += 100
	pruefe(spiel.spaehen_suche().is_empty() and is_equal_approx(_uebung_spaehen(), nach_lauer), "Lauerer farmt weder beim Wiederholen noch nach 100 Schritten")
	h.liste.erase(s_nah); s_nah.free()
	h.liste.erase(s_fern); s_fern.free()

	# Save/Load-Roundtrip auf Zustand
	var json_str := JSON.stringify(spiel.zustand.als_daten())
	var geladen: Zustand = Zustand.aus_daten(JSON.parse_string(json_str))
	pruefe(geladen.erspaeht.size() == spiel.zustand.erspaeht.size() and geladen.erspaeht.has(spiel.spaeh_kraut_key(t_verb)), "erspaeht ueberlebt Save/Load-Roundtrip")

	# Marken-Check (kein Bodenring, nur Label3D)
	pruefe(not spiel.gebiet.spaeh_marken.is_empty(), "Spaeh-Marken wurden angelegt")
	var nur_label: bool = spiel.gebiet.spaeh_marken.all(func(n): return n is Label3D)
	pruefe(nur_label, "alle Spaeh-Marken sind reine Label3D (kein Bodenring / Mesh / Light)")

	# 5. Hoehle: dunkle Wandfackel
	spiel.betrete("cave", Vector2i(10, 13), "LEFT")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	spiel.set_process(false)
	spiel.held.halt(); spiel.held.richtung = Vector3.ZERO
	spiel.nebel.schluessel = ""
	spiel.nebel.neu_sehen(spiel.held.kachel, spiel.held.rotation.y)
	var lichter_vor: int = spiel.gebiet.find_children("*", "Light3D", true, false).size()
	var vor_wf := _uebung_spaehen()
	spiel._spaehen_reset()
	var f_wf: Array = spiel.spaehen_takt(1.6)
	var hat_gang := f_wf.any(func(f): return f["art"] == "fackel" and f["id"] == "gang")
	var hat_teich := f_wf.any(func(f): return f["art"] == "fackel" and f["id"] == "teich")
	pruefe(hat_gang, "dunkle Wandfackel 'gang' im Radius gefunden")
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
	pruefe(spiel.spaehen_takt(1.6).is_empty() and is_equal_approx(_uebung_spaehen(), nach_wf), "Anzuenden/Loeschen der Fackel erlaubt kein Farmen")

	print("SPAEHEN_K1_050 %s (%d Fehler)" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(0 if fehler == 0 else 1)

func spiel_script_radius(sp: int, wh: int) -> int:
	var sk = load("res://skripte/spiel.gd")
	return sk.spaeh_radius(sp, wh)
