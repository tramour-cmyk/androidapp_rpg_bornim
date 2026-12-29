extends "../tests/schleichen_karte.gd"
# Wie oft gelingt das Anschleichen? Echte Herde (herde.gd) im Flüsterwald, ein Modellspieler, jeder Versuch mit eigener Saat; Start 6,5
# Felder entfernt aus zufälliger Richtung, der Gegner streift. Werte und Aufruf: lauf.sh, Auswertung: tabelle.py.
# Umgebung: WER „Volk:Herkunft,…“, PUNKTE „0,24,49,100“ (geübte Punkte), ARTEN „wolf,goblin“, WIE „klug,stur,vorn,trippel“, N je Zelle,
# Art und Lauf, SAAT, SATZ (JSON: andere Werte für welt.schleichen, nur im Speicher), XVON/XBIS (Aufmerksamkeit frei gestreut)
#   klug: weicht dem Blick aus, geht von hinten, hält beim Aufhorchen an, geht unter 1,9 Feldern durch; sieht alles 0,25 s später
#   stur: geradeaus; vorn: geradeaus, der Gegner blickt ihm zu Beginn entgegen; trippel: stur, ein Viertel gehen, eine halbe Sekunde stehen
# Eine Zeile je Versuch: V Volk Herkunft Punkte Art Spielweise dahinter(0/1) Aufmerksamkeit Ergebnis(1 gelungen, 2 bemerkt, 0 nach 60 s
# offen) Sekunden Winkel(zu seinem Blick bei 3 Feldern, -1 nie so nah)
var los := []
var orte := []
var sek := 0.0
var blick_nah := -1.0     # Winkel zu seinem Blick, als der Held auf drei Felder heran war
var frei_wahl := RandomNumberGenerator.new()
func e(k: String, v: String) -> String: return OS.get_environment(k) if OS.get_environment(k) != "" else v
func _lauf() -> void:
	Sprache.setze("de")
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("forest", Vector2i(16, 9), "DOWN")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	h = spiel.herde
	h.kampf.disconnect(spiel._kampf_auf_karte)
	h.kampf.connect(func(m, er, w): los.append([er, h.erschlichen(w)]))
	h.bemerkt.disconnect(spiel._schleichen_bemerkt)
	spiel.set_process(false); spiel.held.set_process(false); spiel.held.set_physics_process(false); h.set_process(false)
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var k := Vector2i(x, y)
			for a in 16:
				var frei := true
				for q in 27:
					var kk: Vector2i = spiel.karte.pos_kachel(spiel.karte.kachel_pos(k) + Vector3(sin(a * TAU / 16), 0, cos(a * TAU / 16)) * q * 0.25 * Karte.TS)
					if not spiel.karte.begehbar(kk) or not h.sicher(kk).is_empty(): frei = false; break
				if frei: orte.append([k, a * TAU / 16])
	var w: Dictionary = Schleichen.werte()
	var satz: Dictionary = JSON.parse_string(e("SATZ", "{}"))
	for k in satz: w[k] = satz[k]
	var t0 := Time.get_ticks_msec()
	var saat := int(e("SAAT", "0"))
	for vh in e("WER", "Mensch:Wachsoldat").split(","):
		var volk: String = vh.get_slice(":", 0); var her: String = vh.get_slice(":", 1)
		var b := BrsHeld.neu(volk, her); b.ausstatten()
		spiel.werte = b
		var start := int(b.fertigkeit("Schleichen"))
		for f in e("PUNKTE", "0").split(","):
			b.geuebt["Schleichen"] = int(f)
			for art in e("ARTEN", "wolf,goblin").split(","):
				for wie in e("WIE", "klug,stur,vorn").split(","):
					for i in int(e("N", "20")):
						seed(hash("%d %d %s" % [saat, i, art])); h.zufall.seed = randi(); h.zufall_rudel.seed = randi(); h.zufall_aufmerksam.seed = randi()
						var r := _versuch(art, wie)
						print("V %s %s %s %s %s %d %.4f %d %.1f %d" % [volk, her, f, art, wie, r[1], r[2], r[0], sek, blick_nah])
	print("ZEIT %d ms, Orte %d" % [Time.get_ticks_msec() - t0, orte.size()])
	quit()
func _versuch(art: String, wie: String) -> Array:
	los.clear(); angriffe.clear(); blick_nah = -1.0
	var ow: Array = orte[randi() % orte.size()]
	var t: Vector2i = ow[0]
	var blicke := [Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0)]
	var blick: Vector2i = blicke[randi() % 4]
	if wie == "vorn":     # er blickt dem Helden entgegen
		blicke.sort_custom(func(a, b): return Vector2(a).dot(Vector2(sin(ow[1]), cos(ow[1]))) > Vector2(b).dot(Vector2(sin(ow[1]), cos(ow[1]))))
		blick = blicke[0]
	schleiche(true)
	var s := stelle(art, t, blick, t, maxi(0, Begleiter.gruppe(art).size() - 1))
	s.aufmerksam = h.zufall_aufmerksam.randf_range(Schleichen.werte()["aufmerksam"][0], Schleichen.werte()["aufmerksam"][1])
	if e("XVON", "") != "": s.aufmerksam = exp(randf_range(log(float(e("XVON", ""))), log(float(e("XBIS", "")))))
	s.verweilen_bis = 0; s.geste_ab = h.jetzt + 1000
	spiel.held.schleicht = true
	spiel.held.position = s.position + Vector3(sin(ow[1]), 0, cos(ow[1])) * 6.5 * Karte.TS
	var hinter := int(Schleichen.winkel(s.position, s.gedreht, spiel.held.position) >= 120.0)
	var v: float = spiel.karte.gehen * Karte.TS * float(Schleichen.werte()["tempo"]) * spiel.held.volk_tempo
	var gemerkt := []     # was der Spieler sieht, kommt 0,25 s später an
	var seite := 1.0 if randf() < 0.5 else -1.0
	for n in 1200:
		sek = n * 0.05
		var zu: Vector3 = s.position - spiel.held.position
		zu.y = 0
		var d := zu.length() / Karte.TS
		if d <= 3.0 and blick_nah < 0.0: blick_nah = Schleichen.winkel(s.position, s.gedreht, spiel.held.position)
		var geht := true
		var weg := zu.normalized()
		if wie == "klug":
			gemerkt.append([s.stutzt or s.verdacht > 0.0, Schleichen.winkel(s.position, s.gedreht, spiel.held.position)])
			var g: Array = gemerkt[maxi(0, gemerkt.size() - 6)]
			if g[0]: geht = d < 1.9     # horcht er auf: stehen bleiben, kurz vor dem Ziel durch
			elif g[1] < 125.0:
				# vor oder neben ihm: draußen bleiben und hinter ihn gehen
				var ab := 4.6
				var t1 := Vector3(-weg.z, 0, weg.x)
				var kreuz := sin(angle_difference(s.gedreht, atan2(-zu.x, -zu.z)))
				if absf(kreuz) > 0.2: seite = signf(kreuz)
				# weiter in die Richtung, in der der Winkel zum Blick wächst
				var p: Vector3 = spiel.held.position + t1 * 0.3
				if Schleichen.winkel(s.position, s.gedreht, p) < Schleichen.winkel(s.position, s.gedreht, spiel.held.position - t1 * 0.3): t1 = -t1
				if g[1] < 5.0: t1 *= seite
				weg = (t1 + weg * clampf(d - ab, -1.0, 1.0)).normalized()
				geht = spiel.karte.begehbar(spiel.karte.pos_kachel(spiel.held.position + weg * 0.4))
				if not geht and d < ab - 0.5:
					weg = -zu.normalized()
					geht = spiel.karte.begehbar(spiel.karte.pos_kachel(spiel.held.position + weg * 0.4))
			elif d > 1.4: geht = spiel.karte.begehbar(spiel.karte.pos_kachel(spiel.held.position + weg * 0.4))
		if wie == "trippel": geht = n % 15 < 5     # ein Viertel gehen, eine halbe Sekunde stehen, stur geradeaus
		spiel.held.richtung = weg if geht else Vector3.ZERO
		if geht: spiel.held.position += weg * v * 0.05
		spiel.held.kachel = spiel.karte.pos_kachel(spiel.held.position)
		spiel.held.rotation.y = atan2(zu.x, zu.z)
		h.schritt(0.05)
		if los.is_empty():
			if s.jagt: return [2, hinter, s.aufmerksam]
			var m: Streuner = spiel.monster_vorn()
			if m != null: h.greife_an(m)
		if not los.is_empty(): return [1 if los[0][1] else 2, hinter, s.aufmerksam]
	return [0, hinter, s.aufmerksam]
