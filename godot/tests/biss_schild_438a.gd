# 438a Schritt 1 (Sokrates 11.12., 08:17: „nur messen“): Messwerkzeug, kein Urteil. Wie nah kommt die Spitze eines Bisses dem Körper
# des Helden mit Schild nach dem Vorstoß der Ebene (ebene.gd vorstoss), je Beißer und je Winkel um den Helden?
# Winkel 0° = vor dem Helden (dorthin schaut er, dort steht der Schild), + = Schwertseite, − = Schildseite, 180° = Rücken.
# Der Blick des Helden steht fest, als stünde vorn ein näherer Feind (im Spiel schaut er zum nächsten stehenden Feind); der steht
# hier nicht im Weg. Abstand des Beißers: sein Platz (Umriss an Umriss plus halbe Reichweite, wie platz_finden) und der Rand seiner
# Reichweite. Dazu der Fall aus dem Film: Grimmzahn hinter dem Wolf.
# Run: godot --headless --path godot -s res://tests/biss_schild_438a.gd [-- --art=Wolf]
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")
const HELD := "held:FIGHTER:longsword"
const WINKEL := [0, -30, -60, -90, -135, 180, 135, 90, 60, 30]


func _initialize() -> void:
	var nur := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--art="):
			nur = a.trim_prefix("--art=")
	var V: Dictionary = Ebene.W()["vorstoss"]
	var formen: Dictionary = Ebene.W()["form_je_art"]
	var arten := []
	for k: String in formen:
		for hn: String in formen[k].get("angriffe", {}):
			if bool(formen[k]["angriffe"][hn].get("biss", false)) and not k in arten:
				arten.append(k)
	print("BISS vorstoss=%s" % str(V))
	print("BISS Spalten: art winkel abstand | bewegung vor_m | spitze_koerper spitze_schild spitze_waffe leib_schild | hoehe_spitze | urteil")
	var zahl := {}
	for art: String in arten:
		if nur != "" and art != nur:
			continue
		zahl[art] = {"platz": [], "rand": []}
		for g: int in WINKEL:
			for wo: String in ["platz", "rand"]:
				var e := Ebene.new(1)
				var h := e.neu("held", "PARTY", HELD, Vector2.ZERO, 0.0)
				h.seite = "FOES"     # nur damit _bild_blick seinen festen Blick nimmt (kein näherer Feind im Weg)
				var d := Vector2.from_angle(deg_to_rad(float(g)))
				var w := e.neu("b", "FOES", art, d * 4.0, (-d).angle())
				var r := float(Ebene.bester(w).get("reichweite", 0.0))
				var platz := e.angriffsplatz(w, h, false)
				var ab := platz if wo == "platz" else platz + r * 0.5 - 0.01
				w.p = d * ab
				var zeile := _mess(e, w, h, V)
				for z: Array in zeile:
					print("BISS %s %4d %s %.2f | %s %.2f | %.2f %.2f %.2f %.2f | %.2f | %s" % [art.replace(" ", "_"), g, wo, ab, z[0], z[1], z[2], z[3], z[4], z[5], z[6], z[7]])
					if String(z[0]) == "Biss" and String(z[7]) == "am Körper":
						zahl[art][wo].append(g)
	for art: String in zahl:
		print("BISS-SUMME %s: am Körper vom Platz bei %s, vom Rand der Reichweite bei %s" % [art, str(zahl[art]["platz"]), str(zahl[art]["rand"])])
	_film(V)
	quit(0)


## je Bissbewegung von [w] auf [h]: [name, vor_m, Spitze–Körper, Spitze–Schild, Spitze–Waffe, Leib–Schild/Waffe, Höhe der Spitze, Urteil]
func _mess(e: Ebene, w: Ebene.Figur, h: Ebene.Figur, V: Dictionary) -> Array:
	var out := []
	var vor: Dictionary = e.vorstoss(w, h)
	var tb: float = e._bild_blick(h)
	var leib_h := Ebene.form_bei(h.form["koerper"], h.p, tb)
	var halt: Dictionary = h.form.get("abwehr", h.form["kampf"])
	var schild := Ebene.form_bei(halt.get("schild", []), h.p, tb)
	var waffe := Ebene.form_bei(halt.get("waffe", []), h.p, tb)
	var u := Vector2.from_angle(w.blick)
	var fein := float(V["suche_m"]) + 0.011
	for hn: String in w.form.get("angriffe", {}):
		var a: Dictionary = w.form["angriffe"][hn]
		if not bool(a.get("biss", false)) or not vor.has(hn):
			continue
		var weit := float(vor[hn][0])
		var sp := Ebene.form_bei(a["spitze"], w.p + u * weit, w.blick)
		var lb := Ebene.form_bei(a.get("leib", []), w.p + u * weit, w.blick)
		var sk := Ebene.form_luecke(sp, leib_h)
		var ss := Ebene.form_luecke(sp, schild)
		var sw := Ebene.form_luecke(sp, waffe)
		var ls := Ebene.form_luecke(lb, schild + waffe)
		var hoch := 0.0
		for c: Array in sp:
			hoch += 0.5 * (c[0].z + c[1].z) / sp.size()
		var nah := INF     # kleinste Lücke Spitze–Körper irgendwo auf dem Weg, ohne Schild, Waffe und andere Figuren
		var x := 0.0
		while x <= float(V["max_m"]) + 0.001:
			nah = minf(nah, Ebene.form_luecke(Ebene.form_bei(a["spitze"], w.p + u * x, w.blick), leib_h))
			x += float(V["suche_m"])
		var urteil := "am Körper"
		if sk > -float(V["biss"]["tief"]) + fein:
			var luft := float(V["biss"]["luft"]) + fein
			if nah > -float(V["biss"]["tief"]) + fein:
				urteil = "erreicht den Körper nie (Weg nah %.2f)" % nah
			elif ss <= luft or (ls <= luft and ss <= sw):
				urteil = "Schild davor"
			elif sw <= luft or ls <= luft:
				urteil = "Waffe davor"
			else:
				urteil = "Leib oder andere Figur sperrt"
		out.append([hn, weit, sk, ss, sw, ls, hoch, urteil])
	return out


## der Fall aus dem Film (sturz_kampf_438a --seed=7): Wolf vor dem Helden an seinem Platz, Grimmzahn dahinter; wie weit kommt wer?
func _film(V: Dictionary) -> void:
	for seit: float in [0.0, 0.6, 1.2]:
		var e := Ebene.new(1)
		var h := e.neu("held", "PARTY", HELD, Vector2.ZERO, 0.0)
		var w := e.neu("wolf", "FOES", "Wolf", Vector2(4.0, 0.0), PI)
		w.p = Vector2(e.angriffsplatz(w, h, false), 0.0)
		var g := e.neu("grimm", "FOES", "Grimmzahn", Vector2(3.29, seit))
		g.blick = (h.p - g.p).angle()
		var trifft := e.trifft(g, Ebene.bester(g), h)
		for z: Array in _mess(e, g, h, V):
			print("BISS-FILM Grimmzahn bei (3.29, %.1f) hinter Wolf bei %.2f: trifft nach Regel %s | %s vor %.2f | Körper %.2f Schild %.2f Waffe %.2f | %s" % [
				seit, w.p.x, str(trifft), z[0], z[1], z[2], z[3], z[4], z[7]])
		e.figuren.erase(w)
		for z: Array in _mess(e, g, h, V):
			print("BISS-FILM   ohne den Wolf: %s vor %.2f | Körper %.2f Schild %.2f Waffe %.2f | %s" % [z[0], z[1], z[2], z[3], z[4], z[7]])
