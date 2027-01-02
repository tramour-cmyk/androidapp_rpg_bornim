extends SceneTree
# K1-090: Deterministischer Test fuer 5 verschlossene Truhen ohne Fallen (die fuenfte: Graks Truhe cave_4, K1-151, Chef 02.01., 16:01).
# Prueft: ding-lockpick.bild, Dietrich-Katalog & Thessa-Kauf (unbegrenzt, 5 Gold), Startbestand Herumtreiber (2 / andere 0),
# exakt 5 verschlossene Truhen ohne Fallen (forest_1 leicht, deep_3/deep_4/cave_2/cave_4 mittel), Freischaltung Schloesser knacken,
# wortgetreue Texte [954a.1.*], Bratring-Skalierung & Live-Ring, Knacken-Fehlschlag/-Erfolg/-Ohne-Dietrich/-Leicht,
# sowie Kraft-Aufbrechen (K1-157: leicht ab Kraft 5, mittel ab 7, sonst grau, truhe_aufbrechen_k1_157; 0 Uebung, 0 Dietrich, Laerm-Radius 7 Felder Manhattan in herde.gd).
# Aufruf: godot --headless --path godot -s res://tests/schloss_truhen_515.gd

var fehler := 0
var spiel

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func _uebung_knacken() -> float:
	var s: Dictionary = spiel.zustand.fertigkeiten_stand()
	if s.is_empty(): return 0.0
	return float(s["uebung"].get("Schlösser knacken", 0.0)) + float(s["werte"].get("Schlösser knacken", 0)) * 100.0

func _mache_streuner(art: String, pos: Vector2i) -> Streuner:
	var s := Streuner.new()
	s.karte = spiel.karte
	s.art = art
	s.kachel = pos
	s.von = pos
	s.heim = pos
	s.position = spiel.karte.kachel_pos(pos)
	s.jagt = false
	s.flieht = false
	s.ruhig_bis = 0
	return s

func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	var spiel_sk = load("res://skripte/spiel.gd")

	# 1. Icon ding-lockpick.bild vorhanden & lesbar
	var icon_pfad := "res://daten/ding-lockpick.bild"
	pruefe(FileAccess.file_exists(icon_pfad), "ding-lockpick.bild liegt in godot/daten/")
	if FileAccess.file_exists(icon_pfad):
		var f := FileAccess.open(icon_pfad, FileAccess.READ)
		pruefe(f.get_length() == 5282, "ding-lockpick.bild Dateigroesse bit-identisch (5282 B): %d" % f.get_length())
		f.close()
	var bild_tex := Kartenreiter.bild("ding-lockpick")
	pruefe(bild_tex != null and bild_tex.get_width() > 0, "ding-lockpick.bild laedt als Textur")

	# 2. Dietrich-Katalog, Preis 5, unbegrenzt bei Thessa, Texte wortgetreu
	var e := Katalog.eintrag("lockpick")
	pruefe(not e.is_empty(), "lockpick im Gegenstandskatalog")
	pruefe(Katalog.preis("lockpick") == 5, "lockpick Preis = 5 Gold (%d)" % Katalog.preis("lockpick"))
	pruefe(String(e.get("art", "")) == "werkzeug" and e.get("platz") == null, "lockpick ist Werkzeug ohne Ausruestungsplatz")
	pruefe(String(e.get("ding", {}).get("art", "")) == "LOCKPICK" and int(e.get("ding", {}).get("folge", 0)) == 29, "lockpick ding.art=LOCKPICK, folge=29")
	pruefe(String(e.get("name", {}).get("de", "")) == "Dietrich" and String(e.get("name", {}).get("en", "")) == "Lockpick", "[954a.1.dietrich] Name wortgetreu")
	pruefe(String(e.get("text", {}).get("de", "")) == "Ein gebogener Haken aus Federstahl. Billige brechen, gute verbiegen sich nur." and String(e.get("text", {}).get("en", "")) == "A bent hook of spring steel. Cheap ones snap; good ones only bend.", "[954a.1.dietrich.text] Beschreibung wortgetreu")
	var thessa_waren := Katalog.laden("Thessa")
	pruefe(thessa_waren.has("lockpick"), "Thessa fuehrt lockpick im unbegrenzten Vorrat")
	var lk_laden := Laden.new(thessa_waren)
	var lz := Zustand.new()
	lz.gold = 50
	var lhw := BrsHeld.neu("Mensch", "Wachsoldat")
	var kauf_msg := lk_laden.kaufe(lz, lhw, "lockpick", 6)
	pruefe(lz.anzahl("lockpick") == 6 and lz.gold == 20, "6 Dietriche bei Thessa gekauft (30 Gold, Rest %d, Bestand %d, %s)" % [lz.gold, lz.anzahl("lockpick"), kauf_msg])
	var kauf_msg2 := lk_laden.kaufe(lz, lhw, "lockpick", 4)
	pruefe(lz.anzahl("lockpick") == 10 and lz.gold == 0, "weitere 4 Dietriche unbegrenzt nachgekauft (Rest %d, Bestand %d, %s)" % [lz.gold, lz.anzahl("lockpick"), kauf_msg2])

	# 3. Startbestand: Herumtreiber = 2, alle anderen = 0
	var alle_hk: Array = BrsHeld.herkuenfte().duplicate()
	if not alle_hk.has(BrsHeld.WANDERER): alle_hk.append(BrsHeld.WANDERER)
	pruefe(alle_hk.has("Herumtreiber") and alle_hk.size() == 8, "Herkunftsliste vollstaendig (%d)" % alle_hk.size())
	for hk in alle_hk:
		var hz := Zustand.new()
		hz.brs = BrsHeld.neu("Mensch", String(hk)).als_daten()
		spiel_sk.startvorrat(hz)
		var soll := 2 if String(hk) == "Herumtreiber" else 0
		pruefe(hz.anzahl("lockpick") == soll, "Startbestand %s: %d Dietriche (soll %d)" % [hk, hz.anzahl("lockpick"), soll])
	var leer_z := Zustand.new()
	spiel_sk.startvorrat(leer_z)
	pruefe(leer_z.anzahl("lockpick") == 0, "Startbestand ohne brs: 0 Dietriche")

	# 4. Exakt 5 verschlossene Truhen ohne Fallen in karten.json
	var karten_txt := FileAccess.get_file_as_string("res://daten/karten.json")
	var karten_json = JSON.parse_string(karten_txt)
	var soll_schloss := {"forest_1": 1, "deep_3": 2, "deep_4": 2, "cave_2": 2, "cave_4": 2}
	var gefunden_schloss := {}
	var kisten_gesamt := 0
	var fallen_gesamt := 0
	var karten_dict: Dictionary = karten_json.get("karten", {})
	for kid in karten_dict:
		var kdat: Dictionary = karten_dict[kid]
		for ki in kdat.get("kisten", []):
			kisten_gesamt += 1
			if ki.has("falle"): fallen_gesamt += 1
			if ki.has("schloss") and int(ki["schloss"]) > 0:
				gefunden_schloss[String(ki["id"])] = int(ki["schloss"])
	pruefe(kisten_gesamt == 11, "insgesamt 11 Truhen in karten.json (%d)" % kisten_gesamt)
	pruefe(fallen_gesamt == 0, "0 Fallen an Truhen (%d)" % fallen_gesamt)
	pruefe(gefunden_schloss == soll_schloss, "exakt die 5 Truhen verschlossen: %s" % [gefunden_schloss])

	# 5. Schloesser knacken freigeschaltet + texte.json:643 angepasst
	pruefe(not (BrsHeld.e().get("nicht_waehlbar", []) as Array).has("Schlösser knacken"), "Schlösser knacken nicht in nicht_waehlbar")
	pruefe(not (BrsHeld.e().get("ohne_wirkung", []) as Array).has("Schlösser knacken"), "Schlösser knacken nicht in ohne_wirkung")
	pruefe(not ErschaffungBrs.ohne_wirkung().has("Schlösser knacken"), "ErschaffungBrs.ohne_wirkung() ohne Schlösser knacken")
	var wb := BrsHeld.neu("Elf", BrsHeld.WANDERER)
	wb.waehle("Schlösser knacken")
	pruefe(wb.wahl.has("Schlösser knacken"), "Wanderer kann Schlösser knacken waehlen")
	var hb_txt := FileAccess.get_file_as_string("res://daten/texte.json")
	pruefe(not hb_txt.contains("Erst später auf deiner Reise wirken: Schlösser knacken") and not hb_txt.contains("later on your journey: Lockpicking"), "Handbuch nennt Schlösser knacken nicht mehr unter erst spaeter")

	# 6. Wortgetreue [954a.1.*]-Texte
	pruefe(spiel_sk.schloss_text("knopf_knacken") == {"de": "Knacken (Schlösser knacken)", "en": "Pick (Lockpicking)"}, "[954a.1.knopf.knacken] wortgetreu")
	pruefe(spiel_sk.schloss_text("knopf_aufbrechen") == {"de": "Aufbrechen (Kraft)", "en": "Force (Strength)"}, "[954a.1.knopf.aufbrechen] wortgetreu")
	pruefe(spiel_sk.schloss_verschlossen(1) == {"de": "Verschlossen. Das Schloss ist alt und schlicht.", "en": "Locked. The lock is old and plain."}, "[954a.1.verschlossen] 1 wortgetreu")
	pruefe(spiel_sk.schloss_verschlossen(2) == {"de": "Verschlossen. Ein ordentliches Schloss, zwei Zuhaltungen.", "en": "Locked. A decent lock, two tumblers."}, "[954a.1.verschlossen] 2 wortgetreu")
	pruefe(spiel_sk.schloss_text("kein") == {"de": "Ohne Dietrich kommst du hier nicht weiter.", "en": "Without a lockpick you get no further here."}, "[954a.1.kein] wortgetreu")
	pruefe(spiel_sk.schloss_text("leicht") == {"de": "Ein Handgriff, und es ist offen.", "en": "One twist, and it's open."}, "[954a.1.leicht] wortgetreu")
	pruefe((spiel_sk.schloss_text("offen") as Array).size() == 3 and (spiel_sk.schloss_text("gebrochen") as Array).size() == 3 and (spiel_sk.schloss_text("aufgebrochen") as Array).size() == 3, "je 3 Wortlaute fuer offen/gebrochen/aufgebrochen")
	pruefe(String(spiel_sk.schloss_text("offen")[0]["de"]) == "Ein Klicken, und der Deckel gibt nach.", "[954a.1.offen] 1 wortgetreu")
	pruefe(String(spiel_sk.schloss_text("gebrochen")[0]["de"]) == "Knack. Der Dietrich ist hin.", "[954a.1.gebrochen] 1 wortgetreu")
	pruefe(String(spiel_sk.schloss_text("aufgebrochen")[0]["de"]) == "Du stemmst den Deckel auf. Holz splittert, laut.", "[954a.1.aufgebrochen] 1 wortgetreu")

	# 7. Zahlen & Ring-Skalierung (werte.json welt.knacken)
	var kw: Dictionary = spiel_sk.knacken_werte()
	pruefe(int(kw["kraft_laerm_felder"]) == 7, "kraft_laerm_felder = 7")
	pruefe(int(spiel_sk.knacken_stufe_daten(1)["ringe"]) == 1 and int(spiel_sk.knacken_stufe_daten(2)["ringe"]) == 2, "Zuhaltungen: leicht=1, mittel=2")
	var h0 := BrsHeld.neu("Mensch", "Wachsoldat")
	h0.verteilt["gewandtheit"] = 3; h0.mensch_frei = "kraft"; h0.geuebt = {"Schlösser knacken": 0}
	pruefe(is_equal_approx(spiel_sk.knacken_ring_ms(h0, 1), 750.0) and is_equal_approx(spiel_sk.knacken_fenster_ms(h0, 1), 130.0), "leicht bei 0/Gew 3: 750/130 ms")
	pruefe(is_equal_approx(spiel_sk.knacken_ring_ms(h0, 2), 630.0) and is_equal_approx(spiel_sk.knacken_fenster_ms(h0, 2), 110.0), "mittel bei 0/Gew 3: 630/110 ms")
	h0.verteilt["gewandtheit"] = 5; h0.geuebt = {"Schlösser knacken": 10}
	pruefe(is_equal_approx(spiel_sk.knacken_ring_ms(h0, 1), 800.0) and is_equal_approx(spiel_sk.knacken_fenster_ms(h0, 1), 144.0), "leicht bei 10/Gew 5: 800/144 ms")
	pruefe(is_equal_approx(spiel_sk.knacken_ring_ms(h0, 2), 680.0) and is_equal_approx(spiel_sk.knacken_fenster_ms(h0, 2), 124.0), "mittel bei 10/Gew 5: 680/124 ms")
	# Chef 01.01., 17:42 (Testbuild 337): auf niedriger Fertigkeit schneller; von 10 bis 25 gleichmaessig auf die Zeiten, die er dort gespielt hat
	for k: int in range(0, 60):
		h0.geuebt = {"Schlösser knacken": k}
		var vorher := [950.0 + 5.0 * k, 800.0 + 5.0 * k]
		for st in 2:
			var ms: float = spiel_sk.knacken_ring_ms(h0, st + 1)
			pruefe(ms <= vorher[st] + 0.01 and (k < 25 or is_equal_approx(ms, vorher[st])), "Ring bei %d, Stufe %d: %.0f, vorher %.0f" % [k, st + 1, ms, vorher[st]])
			if k > 0:
				h0.geuebt = {"Schlösser knacken": k - 1}
				pruefe(spiel_sk.knacken_ring_ms(h0, st + 1) < ms, "Ring bei %d langsamer als bei %d" % [k, k - 1])
				h0.geuebt = {"Schlösser knacken": k}
	# Chef 30.12., 23:18 und 23:23: so trifft es der neue Herumtreiber
	var ht := BrsHeld.neu("Mensch", "Herumtreiber")
	if ht.kann_waehlen("Schlösser knacken"): ht.waehle("Schlösser knacken")
	pruefe(is_equal_approx(spiel_sk.knacken_ring_ms(ht, 1), 800.0) and is_equal_approx(spiel_sk.knacken_fenster_ms(ht, 1), 150.0), "neuer Herumtreiber leicht 800/150 ms: %s/%s" % [spiel_sk.knacken_ring_ms(ht, 1), spiel_sk.knacken_fenster_ms(ht, 1)])
	pruefe(is_equal_approx(spiel_sk.knacken_ring_ms(ht, 2), 680.0) and is_equal_approx(spiel_sk.knacken_fenster_ms(ht, 2), 130.0), "neuer Herumtreiber mittel 680/130 ms: %s/%s" % [spiel_sk.knacken_ring_ms(ht, 2), spiel_sk.knacken_fenster_ms(ht, 2)])
	h0.verteilt["gewandtheit"] = 2; h0.geuebt = {"Schlösser knacken": 0}
	pruefe(is_equal_approx(spiel_sk.knacken_fenster_ms(h0, 1), 130.0), "Gewandtheit 2 senkt Fenster nicht unter 130 ms")
	h0.geuebt = {"Schlösser knacken": 0}
	pruefe(not spiel_sk.knackt_leicht(h0, 1) and not spiel_sk.knackt_leicht(h0, 2), "beide ab Anfaenger (Rang 0) per Ring")
	h0.geuebt = {"Schlösser knacken": 24}
	pruefe(not spiel_sk.knackt_leicht(h0, 1) and not spiel_sk.knackt_leicht(h0, 2), "Kapitel-1-Decke 24: beide weiter per Ring")
	h0.geuebt = {"Schlösser knacken": 25}
	pruefe(spiel_sk.knackt_leicht(h0, 1) and not spiel_sk.knackt_leicht(h0, 2), "ab Geselle (25): leicht ohne Ring, mittel mit Ring")
	h0.geuebt = {"Schlösser knacken": 50}
	pruefe(spiel_sk.knackt_leicht(h0, 2), "ab Meister (50): mittel ohne Ring")

	# Live Bratring-Mechanik pruefen (Treffer, Daneben, Zeitablauf)
	var br := Bratring.new()
	root.add_child(br)
	var erg_ring := []
	br.getippt.connect(func(ok: bool): erg_ring.append(ok))
	br.lauf(2600.0, 240.0, Vector3.INF)
	br.t_ms = 2500.0
	br.tippe()
	br.lauf(2600.0, 240.0, Vector3.INF)
	br.t_ms = 2000.0
	br.tippe()
	br.lauf(2100.0, 190.0, Vector3.INF)
	br.t_ms = 2300.0
	br._process(0.05)
	pruefe(erg_ring == [true, false, false], "Bratring Treffer/Daneben/Zeitablauf: %s" % [erg_ring])
	pruefe(not br.nach_aussen and br.satz.text == Sprache.t(Bratring.SATZ), "Ring hinein: Satz wie im Kampf")
	br.lauf(1000.0, 150.0, Vector3.INF, true)
	pruefe(br.nach_aussen and br.satz.text == Sprache.t(Bratring.SATZ_AUSSEN), "Ring nach aussen: eigener Satz")
	br.t_ms = 1100.0
	br.tippe()
	pruefe(erg_ring == [true, false, false, true], "Ring nach aussen: Treffer im Fenster")
	br.queue_free()

	# 8. Spielablauf: forest_1 (Knacken, kein Dietrich, Fehlschlag, Erfolg, leicht) & deep_3 (Kraft + Laerm 7 Felder)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	spiel.set_process(false)
	spiel.zustand.brs = BrsHeld.neu("Mensch", "Herumtreiber").als_daten()
	spiel.zustand.fert = {}
	spiel.zustand.brs_stufe = {}
	spiel.werte = null
	spiel.zustand.fertigkeiten_stand()
	spiel_sk.startvorrat(spiel.zustand)

	spiel.betrete("forest", Vector2i(16, 5), "UP")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	spiel.set_process(false)

	var k_f1: Dictionary = spiel.kiste(Vector2i(16, 4))
	pruefe(not k_f1.is_empty() and String(k_f1["id"]) == "forest_1" and int(k_f1["schloss"]) == 1, "forest_1 geladen mit schloss=1")
	pruefe(spiel.angebot(Vector2i(16, 5))[0] == "OPEN", "forest_1 zeigt weiter OPEN (wald_490 kompatibel)")

	# Oeffnen zeigt Schloss-Dialog mit 2 Knoepfen; Abbruch laesst Truhe zu
	spiel.oeffne_kiste(k_f1)
	pruefe(spiel.knopf_offen.size() == 2 and not spiel.zustand.has("kiste:forest_1"), "forest_1 oeffnet Schloss-Wahl mit 2 Knoepfen")
	pruefe(String(spiel.knopf_offen[0]["knopf"]["de"]) == "Knacken (Schlösser knacken)" and String(spiel.knopf_offen[1]["knopf"]["de"]) == "Aufbrechen (ab\u00a0Kraft\u00a05)" and bool(spiel.knopf_offen[1].get("aus", false)), "Knopf-Beschriftungen: Knacken wortgetreu, Aufbrechen grau mit noetiger Kraft (Herumtreiber Kraft %d)" % spiel.held_werte().wert("kraft"))
	spiel._knopf_ausgelassen()
	pruefe(not spiel.zustand.has("kiste:forest_1") and spiel.zustand.anzahl("lockpick") == 2, "Nicht jetzt laesst Truhe und Dietriche unberuehrt")

	# Ohne Dietrich: [954a.1.kein], 0 Uebung, Truhe zu
	spiel.zustand.taschen.erase("lockpick")
	var ueb_0 := _uebung_knacken()
	spiel.oeffne_kiste(k_f1)
	spiel._knopf_gewaehlt(0)
	pruefe(not spiel.zustand.has("kiste:forest_1") and is_equal_approx(_uebung_knacken(), ueb_0) and String(spiel.ui.text.text) == "Ohne Dietrich kommst du hier nicht weiter.", "ohne Dietrich: kein Knacken, Text [954a.1.kein] (%s)" % spiel.ui.text.text)
	while spiel.ui.spricht(): spiel.ui.naechste()

	var uebt_1 := float(spiel.knacken_stufe_daten(1)["uebung"]); var uebt_2 := float(spiel.knacken_stufe_daten(2)["uebung"])
	# Mit 2 Dietrichen: Fehlschlag bricht 1 Dietrich, uebt halb (K1-154, Chef 02.01., 16:16), Truhe zu
	spiel.zustand.dazu("lockpick", 2)
	var b_fail: Array = spiel.truhe_knacken_ergebnis(k_f1, false, false)
	pruefe(spiel.zustand.anzahl("lockpick") == 1 and not spiel.zustand.has("kiste:forest_1") and is_equal_approx(_uebung_knacken(), ueb_0 + 0.5 * uebt_1), "Fehlschlag: 1 Dietrich gebrochen, halbe Uebung (%.2f), Truhe zu" % (_uebung_knacken() - ueb_0))
	pruefe(b_fail.any(func(c): return String(c["art"]) == "sagen" and String(c["text"]["de"]) == "Knack. Der Dietrich ist hin."), "Fehlschlag liefert [954a.1.gebrochen]")

	# Erfolg: Dietrich bleibt, Uebung steigt, Truhe offen + Beute
	var b_ok: Array = spiel.truhe_knacken_ergebnis(k_f1, true, false)
	pruefe(spiel.zustand.anzahl("lockpick") == 1 and spiel.zustand.has("kiste:forest_1") and _uebung_knacken() > ueb_0, "Erfolg: Dietrich bleibt, Uebung gestiegen (%.2f -> %.2f), Truhe offen" % [ueb_0, _uebung_knacken()])
	pruefe(b_ok.any(func(c): return String(c["art"]) == "sagen" and String(c["text"]["de"]) == "Ein Klicken, und der Deckel gibt nach."), "Erfolg liefert [954a.1.offen]")
	pruefe(b_ok.any(func(c): return String(c["art"]) == "geben"), "Erfolg gibt Truheninhalt")
	pruefe(spiel.zustand.fertigkeiten_stand()["bekannt"].has("Schlösser knacken"), "Schlösser knacken in fert.bekannt")

	# K1-154: nur Schloss und Fertigkeit zaehlen, nicht Gebiet und Heldenstufe: auch mit Stufe 7 uebt ein Schloss voll, und ein mittleres
	# bringt von 0 auf 1
	var stufe_vor: int = spiel.zustand.brs_stufe["stufe"]
	for hs: int in [1, 7]:
		spiel.zustand.brs_stufe["stufe"] = hs
		for f: Array in [[1, true, uebt_1], [1, false, 0.5 * uebt_1], [2, true, uebt_2], [2, false, 0.5 * uebt_2]]:
			spiel.zustand.fert["werte"]["Schlösser knacken"] = 10; spiel.zustand.fert["uebung"]["Schlösser knacken"] = 0.0
			spiel.zustand.dazu("lockpick", 1)
			spiel.zustand.flaggen.erase("kiste:forest_1")
			var kopie: Dictionary = k_f1.duplicate(); kopie["schloss"] = f[0]
			spiel.truhe_knacken_ergebnis(kopie, f[1], false)
			var ueb := float(spiel.zustand.fert["uebung"]["Schlösser knacken"])
			pruefe(is_equal_approx(ueb, f[2]), "Heldenstufe %d, Schloss %d, %s: Uebung %.2f (soll %.2f)" % [hs, f[0], "offen" if f[1] else "gebrochen", ueb, f[2]])
	spiel.zustand.fert["werte"]["Schlösser knacken"] = 0; spiel.zustand.fert["uebung"]["Schlösser knacken"] = 0.0
	spiel.zustand.flaggen.erase("kiste:forest_1")
	var mittel: Dictionary = k_f1.duplicate(); mittel["schloss"] = 2
	spiel.truhe_knacken_ergebnis(mittel, true, false)
	pruefe(int(spiel.zustand.fert["werte"]["Schlösser knacken"]) == 1, "ein mittleres Schloss hebt von 0 auf 1, auch mit Heldenstufe 7")
	spiel.zustand.brs_stufe["stufe"] = stufe_vor

	# Leicht-Zweig (Rang > 0 -> forest_1 ohne Ring, Uebung * 0,1)
	spiel.zustand.flaggen.erase("kiste:forest_1")
	spiel.zustand.fert["werte"]["Schlösser knacken"] = 25
	spiel.zustand.fert["uebung"]["Schlösser knacken"] = 0.0
	var b_leicht: Array = spiel.truhe_knacken_ergebnis(k_f1, true, true)
	var ueb_leicht := float(spiel.zustand.fert["uebung"].get("Schlösser knacken", 0.0))
	pruefe(spiel.zustand.has("kiste:forest_1") and b_leicht.any(func(c): return String(c["art"]) == "sagen" and String(c["text"]["de"]) == "Ein Handgriff, und es ist offen."), "leicht: [954a.1.leicht] und Truhe offen")
	pruefe(ueb_leicht > 0.0 and ueb_leicht < 1.0, "leicht: reduzierte Uebung (%.3f)" % ueb_leicht)

	# Kraft-Aufbrechen in deep_forest an deep_3 (39, 31): mit Kraft 7 (K1-157), 0 Uebung, 0 Dietrich, Laerm-Radius 7 Manhattan
	spiel.betrete("deep_forest", Vector2i(38, 31), "RIGHT")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	spiel.set_process(false)
	spiel.zustand.fert["werte"]["Schlösser knacken"] = 0
	spiel.zustand.fert["uebung"]["Schlösser knacken"] = 0.0
	spiel.zustand.brs["verteilt"]["kraft"] = 7
	spiel.werte = null
	var k_d3: Dictionary = spiel.kiste(Vector2i(39, 31))
	pruefe(not k_d3.is_empty() and String(k_d3["id"]) == "deep_3" and int(k_d3["schloss"]) == 2, "deep_3 geladen mit schloss=2")
	var h: Herde = spiel.herde
	pruefe(h != null and h.sicher(spiel.held.kachel).is_empty(), "deep_3 liegt ausserhalb von Schutzkreisen")
	h.liste.clear()
	h.aus = false; h.beachten_nicht = false; h.frieden_bis = 0
	var s_j7 := _mache_streuner("wolf", Vector2i(32, 31))         # Manhattan 7 von (39,31)
	var s_j8 := _mache_streuner("wolf", Vector2i(31, 31))         # Manhattan 8 von (39,31)
	var s_l5 := _mache_streuner("giant_spider", Vector2i(39, 26)) # Manhattan 5 von (39,31)
	var s_w3 := _mache_streuner("giant_rat", Vector2i(36, 31))    # Manhattan 3 von (39,31)
	for s in [s_j7, s_j8, s_l5, s_w3]: h.liste.append(s)

	var lock_vor: int = spiel.zustand.anzahl("lockpick")
	var ueb_vor_kraft := _uebung_knacken()
	spiel.oeffne_kiste(k_d3)
	pruefe(spiel.knopf_offen.size() == 2 and String(spiel.knopf_offen[1]["knopf"]["de"]) == "Aufbrechen (Kraft)" and not spiel.knopf_offen[1].has("aus"), "mit Kraft 7: Aufbrechen waehlbar, Beschriftung wortgetreu")
	spiel._knopf_ausgelassen()
	var b_kraft: Array = spiel.truhe_aufbrechen_ergebnis(k_d3)
	pruefe(spiel.zustand.has("kiste:deep_3"), "Kraft-Aufbrechen oeffnet deep_3")
	pruefe(spiel.zustand.anzahl("lockpick") == lock_vor and is_equal_approx(_uebung_knacken(), ueb_vor_kraft), "Kraft-Aufbrechen: 0 Dietrich-Verbrauch, 0 Uebung")
	pruefe(b_kraft.any(func(c): return String(c["art"]) == "sagen" and String(c["text"]["de"]) == "Du stemmst den Deckel auf. Holz splittert, laut."), "Kraft-Aufbrechen liefert [954a.1.aufgebrochen]")
	pruefe(b_kraft.any(func(c): return String(c["art"]) == "gold" and int(c["anzahl"]) == 120), "Kraft-Aufbrechen gibt 120 Gold aus deep_3")
	pruefe(s_j7.jagt, "Laerm-Radius 7: Jaeger auf Manhattan-Distanz 7 wird angelockt")
	pruefe(s_l5.jagt, "Laerm-Radius 7: Lauerer auf Manhattan-Distanz 5 wird angelockt")
	pruefe(not s_j8.jagt, "Laerm-Radius 7: Jaeger auf Manhattan-Distanz 8 bleibt ruhig")
	pruefe(not s_w3.jagt, "Laerm-Radius 7: Wanderer auf Manhattan-Distanz 3 bleibt ruhig")

	# Schutzort sperrt Alarmierung
	s_j8.kachel = Vector2i(38, 30); s_j8.jagt = false
	spiel.held.setze(Vector2i(21, 21), "DOWN") # Morwens Feuer (schutz)
	pruefe(not h.sicher(spiel.held.kachel).is_empty(), "Morwens Feuer ist Schutzkreis")
	var w_schutz := h.laerm(Vector2i(39, 31), 7)
	pruefe(w_schutz.is_empty() and not s_j8.jagt, "Schutzkreis verhindert Laerm-Alarmierung")

	if fehler == 0:
		print("SCHLOSS_TRUHEN_515 gut (0 Fehler)")
		quit(0)
	else:
		print("SCHLOSS_TRUHEN_515 FEHLER (%d Fehler)" % fehler)
		quit(1)
