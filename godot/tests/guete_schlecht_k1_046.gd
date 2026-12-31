extends SceneTree
# K1-046: Guetestufe 'Schlecht' (-1) nach docs/DESIGN-BRS.md & Spielstand-Kompatibilitaet (0 = Normal).
# Prueft: Faktoren (Schaden/Schutz 0.85, Preis 0.5, Abnutzung 1.5), Kampfblatt (inkl. Zweitwaffe),
# Beute-Vorkommen (gewoehnlich ja, Boss nein), alte Spielstaende (spielstand_v2_1111.json + guete=0 -> 100 % Normal),
# DE+EN Anzeige in Ausruestung, Beutel, Laden und Gegenstandsfenster.
# Aufruf: im Ordner godot mit -s res://tests/guete_schlecht_k1_046.gd -> "GUETESCHLECHT 0 Fehler"

const BrsKampf = preload("res://regeln/brs_kampf.gd")

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void:
	_lauf.call_deferred()

func _texte(n: Node) -> Array:
	return n.find_children("*", "Label", true, false).map(func(l): return (l as Label).text.replace(char(0xA0), " "))

func _stueck(uid: int, base: String, guete := 0, haltbar := -1.0) -> Dictionary:
	var d := {"uid": uid, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": guete, "rolls": [], "unique": null, "name_seed": 0}
	if haltbar >= 0.0: d["haltbar"] = haltbar
	return d

func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	# 1. Faktoren und Namen DE + EN
	pruefe(Beute.guete_von({}) == 0, "fehlendes guete-Feld -> 0 (Normal)")
	pruefe(Beute.guete_von({"guete": -1}) == -1, "guete=-1 -> -1 (Schlecht)")
	pruefe(is_equal_approx(Beute.guete_faktor_von(-1), 0.85), "Faktor Schlecht = 0.85")
	pruefe(is_equal_approx(Beute.guete_faktor_von(0), 1.0), "Faktor Normal = 1.0")
	pruefe(is_equal_approx(Beute.guete_faktor_von(1), 1.15), "Faktor Gut = 1.15")
	pruefe(is_equal_approx(Beute.guete_faktor_von(2), 1.3), "Faktor Meisterhaft = 1.3")
	pruefe(is_equal_approx(Beute.guete_preis_von(-1), 0.5), "Preisfaktor Schlecht = 0.5")
	pruefe(Beute.guete_name(-1, "de") == "Schlecht" and Beute.guete_name(-1, "en") == "Poor", "Name Schlecht DE+EN")
	pruefe(Beute.guete_name(0, "de") == "Normal" and Beute.guete_name(0, "en") == "Common", "Name Normal DE+EN")
	# 2. Schaden & Schutz & Kampfblatt (inkl. Zweitwaffe, Ruestung, Schild)
	var ls_sl := _stueck(1, "longsword", -1)
	var ls_no := _stueck(2, "longsword", 0)
	var cm_sl := _stueck(3, "chain_mail", -1)
	var cm_no := _stueck(4, "chain_mail", 0)
	var sh_sl := _stueck(5, "round_shield", -1)
	var sh_no := _stueck(6, "round_shield", 0)
	pruefe(Beute.schaden(ls_sl) == 5 and Beute.schaden(ls_no) == 6, "Langschwert Schaden Schlecht=5 vs Normal=6 (%d/%d)" % [Beute.schaden(ls_sl), Beute.schaden(ls_no)])
	pruefe(Beute.schutzwert(cm_sl) == 4 and Beute.schutzwert(cm_no) == 5, "Kettenpanzer Schutzwert Schlecht=4 vs Normal=5 (%d/%d)" % [Beute.schutzwert(cm_sl), Beute.schutzwert(cm_no)])
	pruefe(Beute.schutzwert(sh_sl) == 2 and Beute.schutzwert(sh_no) == 2, "Schild Schutzwert Schlecht/Normal (%d/%d)" % [Beute.schutzwert(sh_sl), Beute.schutzwert(sh_no)])
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat")
	hw.ausruestung["MAIN_HAND"] = ls_no
	hw.ausruestung["CHEST"] = cm_no
	hw.ausruestung["OFF_HAND"] = sh_no
	hw.zweite = _stueck(7, "dagger", 0)
	var sch_no := hw.schaden()
	var zw_no := hw.schaden_mit(hw.zweite)
	var schutz_no := hw.schutzwert()
	hw.ausruestung["MAIN_HAND"] = ls_sl
	hw.ausruestung["CHEST"] = cm_sl
	hw.ausruestung["OFF_HAND"] = sh_sl
	hw.zweite = _stueck(8, "dagger", -1)
	pruefe(hw.schaden() < sch_no, "Held Schaden mit Schlecht kleiner (%d < %d)" % [hw.schaden(), sch_no])
	pruefe(hw.schaden_mit(hw.zweite) < zw_no, "Zweitwaffe Schaden mit Schlecht kleiner (%d < %d)" % [hw.schaden_mit(hw.zweite), zw_no])
	pruefe(hw.schutzwert() < schutz_no, "Schutzwert mit Schlecht kleiner (%d < %d)" % [hw.schutzwert(), schutz_no])
	var kb := hw.mein_kampfblatt()
	var b := BrsKampf.aus_blatt(kb)
	pruefe(int(kb["waffe"]["guete"]) == -1, "Kampfblatt waffe.guete == -1")
	pruefe(is_equal_approx(float(b["waffe_faktor"]), 0.85), "Kampfblatt waffe_faktor == 0.85 (nicht 1.3!), ist %s" % b["waffe_faktor"])
	pruefe(is_equal_approx(float(b["ruestung_faktor"]), 0.85), "Kampfblatt ruestung_faktor == 0.85, ist %s" % b["ruestung_faktor"])
	pruefe(is_equal_approx(float(b["schild_faktor"]), 0.85), "Kampfblatt schild_faktor == 0.85, ist %s" % b["schild_faktor"])
	pruefe(is_equal_approx(float(b["zweite_faktor"]), 0.85), "Kampfblatt zweite_faktor == 0.85, ist %s" % b["zweite_faktor"])
	# 3. Abnutzung 1.5
	pruefe(is_equal_approx(Abnutzung.verlust(ls_sl, 3, 3), 6.0), "Abnutzung Schlecht 6.0 je Kampf (1.5x)")
	pruefe(is_equal_approx(Abnutzung.verlust(ls_no, 3, 3), 4.0), "Abnutzung Normal 4.0 je Kampf (1.0x)")
	pruefe(is_equal_approx(Abnutzung.faktor(ls_sl), 0.85), "Abnutzung.faktor Schlecht Makellos == 0.85")
	pruefe(is_equal_approx(Abnutzung.faktor(_stueck(9, "longsword", -1, 70.0)), 0.85 * 0.95), "Abnutzung.faktor Schlecht Benutzt")
	var hw_ab := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw_ab.ausruestung["MAIN_HAND"] = _stueck(10, "longsword", -1)
	var besch := 0
	var def := 0
	for k in range(1, 20):
		Abnutzung.nach_kampf(hw_ab, 2, 2)
		var st := Abnutzung.stufe(hw_ab.ausruestung["MAIN_HAND"])
		if st == 2 and besch == 0: besch = k
		if st == 3 and def == 0: def = k
	pruefe(besch == 9 and def == 17, "Schlecht nutzt 1.5x schneller ab: Beschaedigt=%d (soll 9), Defekt=%d (soll 17)" % [besch, def])
	# 4. Preis, Laden & Reparatur
	pruefe(Beute.preis(ls_sl) < Beute.preis(ls_no), "Preis Schlecht (%d) < Normal (%d)" % [Beute.preis(ls_sl), Beute.preis(ls_no)])
	pruefe(Beute.preis(ls_sl) == Beute.preis(ls_no) / 2, "Preis Schlecht halb so hoch wie Normal (%d vs %d)" % [Beute.preis(ls_sl), Beute.preis(ls_no)])
	var z := Zustand.new()
	z.gold = 100
	var l := Laden.new([])
	var ls_bag := ls_sl.duplicate()
	ls_bag["uid"] = z.neue_uid()
	z.beutel.append(ls_bag)
	var vp_sl := Laden.verkaufspreis_von(hw, ls_bag)
	var vp_no := Laden.verkaufspreis_von(hw, ls_no)
	pruefe(vp_sl < vp_no and vp_sl >= 1, "Laden Verkaufspreis Schlecht (%d) < Normal (%d)" % [vp_sl, vp_no])
	l.verkaufe_ausruestung(z, hw, 0)
	pruefe(z.beutel.is_empty() and l.rueckkauf.size() == 1 and int(l.rueckkauf[0]["ausruestung"]["guete"]) == -1, "Laden Rueckkauf behaelt guete=-1")
	l.zurueck(z, 0)
	pruefe(z.beutel.size() == 1 and int(z.beutel[0]["guete"]) == -1, "Laden Zurueckkaufen behaelt guete=-1")
	var rep_sl := Reparatur.preis(_stueck(11, "longsword", -1, 40.0))
	var rep_no := Reparatur.preis(_stueck(12, "longsword", 0, 40.0))
	pruefe(rep_sl < rep_no, "Reparaturpreis Schlecht (%d) < Normal (%d)" % [rep_sl, rep_no])
	# 5. Beute-Vorkommen (gewoehnlich mit Schlecht, Bosse nie Schlecht)
	var w := KotlinZufall.new(46)
	var n_sl := 0
	var n_boss_sl := 0
	for i in 400:
		if Beute.wuerfle_guete(w, false, 1) == -1: n_sl += 1
		if Beute.wuerfle_guete(w, true, 1) == -1: n_boss_sl += 1
	pruefe(n_sl > 20 and n_sl < 120, "Gewoehnliche Beute wuerfelt Schlecht (%d/400)" % n_sl)
	pruefe(n_boss_sl == 0, "Besondere/Boss-Beute nie Schlecht (%d)" % n_boss_sl)
	# 6. Spielstand-Kompatibilitaet (alte Stände mit guete=0 / ohne guete bleiben 100 % Normal!)
	var alt_txt := FileAccess.get_file_as_string("res://tests/golden/spielstand_v2_1111.json")
	var alt_d: Dictionary = JSON.parse_string(alt_txt)
	var alt_h := BrsHeld.aus_spiel_daten(alt_d["held"])
	var alt_z := Zustand.aus_daten(alt_d["zustand"])
	for p in alt_h.ausruestung:
		var g: Dictionary = alt_h.ausruestung[p]
		pruefe(Beute.guete_von(g) == 0 and is_equal_approx(Beute.guete_faktor(g), 1.0), "Alter Spielstand %s bleibt Normal (0)" % p)
	for g in alt_z.beutel:
		pruefe(Beute.guete_von(g) == 0 and is_equal_approx(Beute.guete_faktor(g), 1.0), "Alter Spielstand Beutel bleibt Normal (0)")
	var z_rt := Zustand.new()
	z_rt.beutel = [_stueck(101, "longsword", -1), _stueck(102, "longsword", 0), _stueck(103, "longsword", 1), _stueck(104, "longsword", 2)]
	var z_rt2 := Zustand.aus_daten(JSON.parse_string(JSON.stringify(z_rt.als_daten())))
	pruefe(z_rt2.beutel.map(func(x): return int(x["guete"])) == [-1, 0, 1, 2], "Spielstand Roundtrip [-1, 0, 1, 2]")
	# 7. Anzeige DE + EN in Ausruestung, Beutel, Laden und Vergleich
	var ebene := CanvasLayer.new()
	root.add_child(ebene)
	for sp: Array in [["de", "Güte: Schlecht", "Schaden", "Schlechter"], ["en", "Quality: Poor", "Damage", "Worse"]]:
		Sprache.setze(sp[0])
		var hz := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat")
		var zz := Zustand.new()
		zz.gold = 80
		hz.ausruestung["MAIN_HAND"] = _stueck(zz.neue_uid(), "longsword", 0)
		var b_sl := _stueck(zz.neue_uid(), "longsword", -1)
		zz.ausruestung_dazu(b_sl)
		var vg := Vergleich.von(hz, b_sl)
		pruefe(vg.urteil() == -1 and vg.satz().contains(sp[3]), "%s Vergleich Schlecht vs Normal: %s" % [sp[0], vg.satz()])
		var m := Menue.new(hz, zz)
		ebene.add_child(m)
		m.reiter = "ausruestung"; m.baue()
		await process_frame
		var ta := _texte(m.inhalt)
		var idx := ta.find(sp[2])
		pruefe(idx >= 0 and ta[idx + 1] == str(hz.schaden()), "%s Ausruestung Normal Schaden: %s" % [sp[0], ta.slice(idx, idx + 2)])
		hz.ausruestung["MAIN_HAND"] = b_sl
		m.baue()
		await process_frame
		var ta_sl := _texte(m.inhalt)
		idx = ta_sl.find(sp[2])
		pruefe(idx >= 0 and ta_sl[idx + 1] == str(hz.schaden()), "%s Ausruestung Schlecht Schaden: %s" % [sp[0], ta_sl.slice(idx, idx + 2)])
		hz.ausruestung["MAIN_HAND"] = _stueck(zz.neue_uid(), "longsword", 0)
		var f := m.fenster_b(b_sl)
		await process_frame
		var tf := _texte(f)
		pruefe(tf.has(sp[1]), "%s Fenster zeigt %s: %s" % [sp[0], sp[1], tf])
		var g_lbl: Array = f.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text == sp[1])
		pruefe(not g_lbl.is_empty() and (g_lbl[0] as Label).get_theme_color("font_color") == Menue.SCHLECHT_FARBE, "%s Schlecht-Zeile hat SCHLECHT_FARBE" % sp[0])
		f.queue_free()
		m.free()
		var ls_ui := LadenSchirm.new(hz, zz, Laden.new([]))
		ebene.add_child(ls_ui)
		ls_ui.seite = "verkaufen"; ls_ui.baue()
		await process_frame
		var tl := _texte(ls_ui.inhalt)
		pruefe(tl.any(func(x): return String(x).contains("%s 5" % sp[2])), "%s Laden zeigt reduzierten Schaden 5: %s" % [sp[0], tl])
		ls_ui.stueck(b_sl, false)
		await process_frame
		var ts := _texte(ls_ui)
		pruefe(ts.has(sp[1]), "%s Laden-Fenster zeigt %s: %s" % [sp[0], sp[1], ts])
		ls_ui.free()
	ebene.free()
	Sprache.setze("de")
	print("GUETESCHLECHT %d Fehler" % fehler)
	quit(1 if fehler else 0)
