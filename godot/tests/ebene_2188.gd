# 2188.2 (e): die Ebene (regeln/ebene.gd) rechnet allein. Je Handlung ein Fall mit Kollision (Heranrücken, Platz finden, Angriff,
# Absetzen, Ausweichen, Flucht, Schussbahn), dazu ein Hindernis im Weg und eines im Schuss; Ausgabe EBENE je Schritt (Tafel
# tools/ebene_tafel_2188.py). Dann der Durchlauf: jede Gegnerart Kapitel 1 mit Kits gegen die Gruppe (Held Langschwert, Kleriker,
# Bogenschützin), je 20 Seeds, mit den Behauptungen: nie zwei Formen überlappt, nie durch Feinde, Rand nur auf der Flucht, jeder
# Treffer mit Lücke ≤ Reichweite in Blickrichtung, Weg je Zug ≤ Schritte, gleicher Seed gleiche Punkte.
# Gegenprobe: EBENE_GEGENPROBE=1 stellt im Durchlauf einen Gegner in den Helden (Regel gebrochen), der Test muss rot sein.
# Run: godot --headless --path godot -s res://tests/ebene_2188.gd   (Exit 0 = alles gut)
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")
const SEEDS := 20
const RUNDEN := 6
const HELD := "held:FIGHTER:longsword"

var fehler := 0
var gut := 0
var gegenprobe := OS.get_environment("EBENE_GEGENPROBE") == "1"


func _initialize() -> void:
	var zeilen := []
	zeilen += _heranruecken()
	zeilen += _zu_nah()
	zeilen += _platz_finden()
	zeilen += _angriff()
	zeilen += _absetzen()
	zeilen += _ausweichen()
	zeilen += _flucht()
	zeilen += _schussbahn()
	_vorstoss()
	_groesse()
	for z: String in zeilen:
		print(z)
	# Fall Langsame (treffen im ersten Zug) entfällt: in der Ebene geht ein Langsamer je Zug nur seine Schritte (Chef 06.12.)
	_durchlauf()
	print("EBENE2188 %d gut, %d falsch" % [gut, fehler])
	quit(1 if fehler > 0 else 0)


func ok(was: String, bed: bool, text: String) -> void:
	if bed:
		gut += 1
		print("  ok %s: %s" % [was, text])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [was, text])


## keine zwei Formen überlappt, kein Stehender außerhalb des Rands
func _sauber(e: Ebene) -> String:
	var fs := e.figuren.filter(func(x: Ebene.Figur) -> bool: return not x.fort)
	for f: Ebene.Figur in fs:
		for hd: Dictionary in e.hindernisse:
			if Arena.kapsel_abstand(Ebene.kapsel(f), [hd["p"], hd["p"], float(hd["r"])]) < -Ebene.GLEICH:
				return "%s steckt im Hindernis" % f.id
	for i in fs.size():
		if not e.im_rand(Ebene.kapsel(fs[i])):
			return "%s außerhalb des Rands" % fs[i].id
		for j in range(i + 1, fs.size()):
			var l := Arena.kapsel_abstand(Ebene.kapsel(fs[i]), Ebene.kapsel(fs[j]))
			if l < -Ebene.GLEICH:
				return "%s und %s überlappen %.2f m" % [fs[i].id, fs[j].id, -l]
	return ""


func _neu(fall: String, seed_ := 1) -> Ebene:
	var e := Ebene.new(seed_)
	e.fall = fall
	return e


# ------------------------------------------------------------------------------------------------------------- sieben Handlungen

func _heranruecken() -> Array:
	var e := _neu("heranruecken")
	var h := e.neu("held", "PARTY", HELD, Vector2(-2.4, 0.0))
	var k := e.neu("kleriker", "PARTY", "soeldner:CLERIC:quarterstaff", Vector2(-2.4, 1.0))
	var w := e.neu("wolf", "FOES", "Wolf", Vector2(2.6, 0.6))
	e.hindernisse.append({"p": Vector2(0.2, 0.3), "r": 0.5, "weg": true, "schuss": true, "deckung": true, "hoehe": 1.0})
	e.log_start()
	var leer := ""
	e.bei_schritt = func(_f, _p) -> bool:
		if leer == "":
			leer = _sauber(e)
		return false
	var n := e.heranruecken(w, h, 9)
	ok("Heranrücken", e.trifft(w, Ebene.bester(w), h) and n <= 9 and leer == "" and _sauber(e) == "",
		"Wolf um den Fels (Hindernis im Weg) an den Helden, %d Schritte ≤ 9, trifft, nie überlappt (Kleriker daneben)" % n)
	var wege := e.protokoll.filter(func(z: String) -> bool: return "figur=wolf" in z and "handlung=ausweichen" in z).size()
	ok("Heranrücken", wege > 0, "Hindernis im Weg umgangen: %d Schritte Ausweichen" % wege)
	return e.protokoll


## A4 (Chef 06.12., 19:03): ein Wolf zu nah am Helden und quer, Drehen am Platz geht nicht (er stäke am Ende im Helden): er setzt
## direkt zurück bis zum Angriffsplatz, steht dort zum Helden und trifft im selben Zug; Weggehen ohne Angriff gibt es nicht
func _zu_nah() -> Array:
	var e := _neu("zu_nah")
	var h := e.neu("held", "PARTY", HELD, Vector2(0.0, 0.0))
	var w := e.neu("wolf", "FOES", "Wolf", Vector2(1.0, 0.0), PI / 2.0)
	e.log_start()
	var d0 := w.p.distance_to(h.p)
	var n := e.heranruecken(w, h, 9)
	var ap := e.angriffsplatz(w, h, false)
	var zurueck := e.protokoll.filter(func(z: String) -> bool: return "figur=wolf" in z and "handlung=absetzen" in z).size()
	ok("Zu nah", d0 < ap and e.trifft(w, Ebene.bester(w), h) and zurueck == 1 and absf(w.p.distance_to(h.p) - ap) < 0.05 and _sauber(e) == "",
		"Wolf %.2f m am Helden (Angriffsplatz %.2f m), quer: %d Schritt zurück auf %.2f m, %d Schritte, trifft, nie überlappt" % [d0, ap, zurueck, w.p.distance_to(h.p), n])
	return e.protokoll


func _platz_finden() -> Array:
	var e := _neu("platz_finden")
	var h := e.neu("held", "PARTY", HELD, Vector2(-1.0, 0.0))
	var w1 := e.neu("wolf1", "FOES", "Wolf", Vector2.ZERO)
	w1.p = e.platz_finden(w1, h, Ebene.bester(w1))
	w1.blick = (h.p - w1.p).angle()
	var w2 := e.neu("wolf2", "FOES", "Wolf", Vector2(2.4, 1.2))
	e.log_start()
	var p := e.platz_finden(w2, h, Ebene.bester(w2))
	var n := e.heranruecken(w2, h, 9)
	ok("Platz finden", p != Vector2.INF and e.trifft(w2, Ebene.bester(w2), h) and _sauber(e) == "",
		"zweiter Wolf findet neben dem ersten einen freien Platz am Helden (%.2f, %.2f), %d Schritte, trifft, nie überlappt" % [p.x, p.y, n])
	return e.protokoll


func _angriff() -> Array:
	var e := _neu("angriff")
	var h := e.neu("held", "PARTY", HELD, Vector2(-1.5, 0.0))
	var g := e.neu("goblin", "FOES", "Goblin", Vector2(0.0, 0.0))
	var w := e.neu("wolf", "FOES", "Wolf", Vector2(1.6, 1.5))
	var k := e.neu("kobold", "FOES", "Kobold", Vector2(0.4, -1.8))
	e.log_start()
	var a1 := e.angriff(g, h)
	var a2 := e.angriff(w, h)
	var a3 := e.angriff(h, k)
	ok("Angriff", a1 and not a2 and not a3 and _sauber(e) == "",
		"Goblin (Schwerthieb 1,0) trifft bei Lücke %.2f; Wolf (Biss 0,4) bei Lücke %.2f nicht; Held trifft den Kobold bei Lücke %.2f nicht" % [e.luecke_vorn(g, h), e.luecke_vorn(w, h), e.luecke_vorn(h, k)])
	# Linie trifft das erste Ziel (Prüfer 2188.2-Ü6): der Kobold steht so nah, dass sein Speer (1,5) den Helden ohne den Goblin träfe;
	# Gegenprobe dieselbe Stellung ohne Goblin in einer zweiten Ebene (Fall angriff_ohne): trifft
	# 2188.4 (Messung 05.12.): der Kobold reicht gemessen (Speer 0,61) nicht mehr über den Goblin; dieselbe Probe mit dem Speer des Skeletts
	var kp := Vector2(0.6, 0.0)
	var k2 := e.neu("kobold2", "FOES", "Skelett:speer", kp)
	e.log_start()
	var a4 := e.angriff(k2, h)
	var l4 := e.luecke_vorn(k2, h)
	var r4 := float(Ebene.bester(k2)["reichweite"])
	var o := _neu("angriff_ohne")
	var ho := o.neu("held", "PARTY", HELD, Vector2(-1.5, 0.0))
	var ko := o.neu("kobold2", "FOES", "Skelett:speer", kp)
	o.log_start()
	var a5 := o.angriff(ko, ho)
	ok("Angriff", not a4 and a5 and l4 <= r4 + Ebene.GLEICH and _sauber(e) == "",
		"Speer des Skeletts (%.2f) bei Lücke %.2f zum Helden: mit dem Goblin dazwischen kein Treffer (Linie, erstes Ziel), ohne Goblin Treffer" % [r4, l4])
	return e.protokoll + o.protokoll


func _absetzen() -> Array:
	var e := _neu("absetzen")
	var h := e.neu("held", "PARTY", HELD, Vector2(-1.0, 0.0))
	var w := e.neu("wolf", "FOES", "Wolf", Vector2(0.4, 0.0))
	w.p = e.platz_finden(w, h, Ebene.bester(w))
	w.blick = (h.p - w.p).angle()
	var s := e.neu("skelett", "FOES", "Skelett:schwert", Vector2(-1.0, 1.6))
	s.blick = (h.p - s.p).angle()
	var hinten := (w.p - h.p).normalized()
	var schritt := float(Arena.w()["schritt_m"])
	# Fels genau hinter dem Wolf (Prüfer 2188.2-Ü6): der gerade Schritt zurück ist gesperrt, der schräge frei
	var k := Ebene.kapsel(w)
	var ende: Vector2 = k[1] if (k[1] - h.p).length() > (k[0] - h.p).length() else k[0]
	var fels_r := 0.35
	e.hindernisse.append({"p": ende + hinten * (float(k[2]) + fels_r + schritt * 0.5) + hinten.orthogonal() * 0.35, "r": fels_r, "weg": true, "schuss": true, "deckung": true, "hoehe": 1.0})
	var gerade_frei := e.stellung_frei(w, w.p + hinten * schritt, (h.p - (w.p + hinten * schritt)).angle())
	e.log_start()
	var vor := w.p
	var n := e.absetzen(w, h)
	var winkel := absf(rad_to_deg(angle_difference((w.p - vor).angle(), hinten.angle())))
	var bl := absf(rad_to_deg(angle_difference(w.blick, (h.p - w.p).angle())))
	var ns := e.absetzen(s, h)
	ok("Absetzen", n == int(Arena.w()["absetzen_schritte"]) and not gerade_frei and winkel > 1.0 and w.p.distance_to(h.p) > vor.distance_to(h.p)
		and bl < 1.0 and ns == 0 and _sauber(e) == "",
		"Fels hinter dem Wolf sperrt den geraden Schritt zurück (%s); Wolf setzt sich %d Schritt %.0f° schräg ab (%.2f m), Blick zum Helden (%.0f° daneben), Skelett bleibt, nie überlappt" % [
			"gesperrt" if not gerade_frei else "frei", n, winkel, vor.distance_to(w.p), bl])
	return e.protokoll


func _ausweichen() -> Array:
	var e := _neu("ausweichen")
	var h := e.neu("held", "PARTY", HELD, Vector2(-2.4, 0.0))
	var g1 := e.neu("goblin", "FOES", "Goblin", Vector2(2.0, 0.0))
	var g2 := e.neu("kobold", "FOES", "Kobold", Vector2(0.3, 0.0))
	g2.blick = PI / 2.0
	e.log_start()
	var leer := ""
	e.bei_schritt = func(_f, _p) -> bool:
		if leer == "":
			leer = _sauber(e)
		return false
	var n := e.heranruecken(g1, h, 6)
	var aus := e.protokoll.filter(func(z: String) -> bool: return "figur=goblin" in z and "handlung=ausweichen" in z).size()
	ok("Ausweichen", aus > 0 and e.trifft(g1, Ebene.bester(g1), h) and leer == "" and _sauber(e) == "",
		"Goblin geht um den Kobold herum statt zu warten (%d von %d Schritten Ausweichen), trifft danach, nie überlappt" % [aus, n])
	return e.protokoll


func _flucht() -> Array:
	var e := _neu("flucht")
	var h := e.neu("held", "PARTY", HELD, Vector2(-1.0, 0.0))
	# 2188.4 (Messung 05.12.): die gemessene Ratte ist 1,4 m lang und stößt sich am alten Platz beim Drehen am Hindernis; sie steht
	# darum schon zum Rand gewandt, das Hindernis liegt gerade vor ihr
	var r := e.neu("ratte", "FOES", "Riesenratte", Vector2(0.1, 0.3))
	r.blick = PI / 2.0
	e.neu("wolf", "FOES", "Wolf", Vector2(1.4, -1.6))
	e.hindernisse.append({"p": Vector2(0.1, 2.6), "r": 0.6, "weg": true, "schuss": true, "deckung": true, "hoehe": 1.5})
	e.log_start()
	var schritte := [0]
	var leer := ""
	e.bei_schritt = func(_f, _p) -> bool:
		schritte[0] += 1
		if leer == "":
			leer = _sauber(e) if not r.fort else ""
		return false
	var fort := e.flucht(r)
	var weg: int = Arena.weg_schritte("schnell")
	var aus := e.protokoll.filter(func(z: String) -> bool: return "figur=ratte" in z and "handlung=ausweichen" in z).size()
	ok("Flucht", fort and leer == "" and r.p.y > 3.5 and aus > 0, "Ratte flieht ums Hindernis (%d Schritte Ausweichen) bis zum Rand und ist fort: %d Schritte (Weg je Zug %d gilt nicht), Wachschuss-Rückruf je Schritt" % [aus, schritte[0], weg])
	return e.protokoll


func _schussbahn() -> Array:
	# drei Fälle je eigene Ebene (Prüfer 2188.2-Ü6: getrennt erkennbar): schussbahn, schussbahn_ueber, schussbahn_fels
	var e := _neu("schussbahn")
	var h := e.neu("held", "PARTY", HELD, Vector2(-2.4, 0.0))
	var s := e.neu("spaeher", "FOES", "Goblin-Späher", Vector2(2.9, 0.0))
	var g := e.neu("goblin", "FOES", "Goblin", Vector2(1.4, 0.0))
	e.log_start()
	var sperrt := e.bahn(s, h)
	var t := e.schuss(s, h)
	ok("Schussbahn", sperrt == "goblin" and t == h and e.bahn(s, h) == "" and _sauber(e) == "",
		"Späher (1,20 m) schießt nicht durch den Goblin (1,10 m, nur 0,10 kleiner): Seitschritt nach (%.2f, %.2f), dann frei" % [s.p.x, s.p.y])
	# deutlich kleiner: Bogenschützin (1,75) über die Ratte (0,55) hinweg
	var u := _neu("schussbahn_ueber")
	var b := u.neu("bogen", "PARTY", "soeldner:ROGUE:shortbow", Vector2(-3.4, 0.0))
	var r := u.neu("ratte", "FOES", "Riesenratte", Vector2(-0.5, 0.0))
	r.blick = PI
	var w := u.neu("wolf", "FOES", "Wolf", Vector2(2.6, 0.0))
	u.log_start()
	ok("Schussbahn", u.bahn(b, w) == "" and u.schuss(b, w) == w and "ueber=ratte" in u.protokoll[-1],
		"Bogenschützin (1,75 m) schießt über die Ratte (0,55 m) auf den Wolf")
	# Hindernis im Schuss: hoher Fels vor dem Wolf, Seitschritt gesperrt durch Formen: anderes Ziel
	var f := _neu("schussbahn_fels")
	var b2 := f.neu("bogen", "PARTY", "soeldner:ROGUE:shortbow", Vector2(-3.4, 0.0))
	var w2 := f.neu("wolf", "FOES", "Wolf", Vector2(2.6, 0.0))
	f.neu("spaeher", "FOES", "Goblin-Späher", Vector2(0.4, 2.2))
	f.hindernisse.append({"p": Vector2(1.15, 0.0), "r": 0.3, "weg": true, "schuss": true, "deckung": true, "hoehe": 2.5})
	f.neu("krieger_o", "PARTY", "soeldner:FIGHTER:longsword", Vector2(-3.4, 0.75))
	f.neu("krieger_u", "PARTY", "soeldner:FIGHTER:longsword", Vector2(-3.4, -0.75))
	f.log_start()
	var t2 := f.schuss(b2, w2)
	ok("Schussbahn", f.bahn(b2, w2) == "hindernis" and t2 != null and t2 != w2, "Fels (2,5 m) sperrt den Schuss auf den Wolf, Seitschritt zu, anderes Ziel: %s" % ("–" if t2 == null else t2.id))
	return e.protokoll + u.protokoll + f.protokoll


# ------------------------------------------------------------------------------------------------------------- Durchlauf

## Vorstoß B (Chef 10.12., 06:09: „Spitze am Körper, nicht im Schild“): der Wolf beißt den Helden mit Schild von vorn und von der
## Schildseite; nach dem Vorstoß der Ebene sind die Zähne am Körper oder der Schild steht davor, nie stecken Zähne oder Leib in Schild
## oder Klinge; daneben bleibt er weiter weg; das Skelett (setzt sich nicht ab) stößt nicht vor
func _vorstoss() -> void:
	var V: Dictionary = Ebene.W()["vorstoss"]
	var fein := float(V["suche_m"]) + 0.011
	for fall: Array in [["vorn", Vector2(2.7, 0.0)], ["Schildseite", Vector2(0.3, -2.7)], ["Schwertseite", Vector2(0.3, 2.7)]]:
		var e := _neu("vorstoss_" + String(fall[0]))
		var h := e.neu("held", "PARTY", HELD, Vector2(0.0, 0.0))
		e.neu("goblin", "FOES", "Goblin", Vector2(1.4, 0.0))     # der nächste Feind: zu ihm schaut der Held
		var w := e.neu("wolf", "FOES", "Wolf", fall[1])
		if String(fall[0]) == "vorn":
			e.figuren.remove_at(1)
		w.blick = (h.p - w.p).angle()
		var vor: Dictionary = e.vorstoss(w, h)
		var paar: Array = vor.get("Biss", [])
		if paar.size() < 2:
			ok("Vorstoß " + String(fall[0]), false, "keine Weiten für „Biss“ (Messung form_je_art fehlt?)")
			continue
		var a: Dictionary = w.form["angriffe"]["Biss"]
		var tb: float = e._bild_blick(h)
		var leib_h := Ebene.form_bei(h.form["koerper"], h.p, tb)
		var halt: Dictionary = h.form.get("abwehr", h.form["kampf"])
		var hind := Ebene.form_bei(halt["schild"] + halt["waffe"], h.p, tb)
		var u := Vector2.from_angle(w.blick)
		var mess := func(weit: float) -> Array:
			var sp := Ebene.form_bei(a["spitze"], w.p + u * weit, w.blick)
			var lb := Ebene.form_bei(a["leib"], w.p + u * weit, w.blick)
			return [Ebene.form_luecke(sp, leib_h), minf(Ebene.form_luecke(sp, hind), Ebene.form_luecke(lb, hind))]
		var t: Array = mess.call(float(paar[0]))
		var d: Array = mess.call(float(paar[1]))
		var luft := float(V["biss"]["luft"])
		var am_ziel: bool = float(t[0]) <= -float(V["biss"]["tief"]) + fein or float(t[1]) <= luft + fein or float(paar[0]) >= float(V["max_m"]) - fein
		ok("Vorstoß " + String(fall[0]), float(paar[0]) > 0.0 and am_ziel and float(t[1]) >= luft - fein and float(d[1]) >= luft - fein and float(paar[1]) <= float(paar[0]) \
				and float(d[0]) >= float(t[0]),
			"Wolf stößt %.2f m vor (daneben %.2f): Zähne %.2f m zum Körper, Schild und Klinge %.2f m frei; daneben %.2f m vor dem Körper" % [paar[0], paar[1], t[0], t[1], d[0]])
	# Gegenprüfung 10.12. (Prüfer C): Hieb des Helden, Ersatzbewegung „*“, Ziel ohne gemessenen Körper, Spinne (schießt in den Regeln,
	# beißt im Bild), Held ohne Waffe als Ziel (kein Schild, keine Klinge)
	var e3 := _neu("vorstoss_hieb")
	var h3 := e3.neu("held", "PARTY", HELD, Vector2(0.0, 0.0))
	var g3 := e3.neu("goblin", "FOES", "Goblin", Vector2(2.2, 0.0))
	g3.blick = PI
	var v3: Dictionary = e3.vorstoss(h3, g3)
	var hieb_ok := not v3.is_empty()
	var text3 := ""
	for hn: String in h3.form["angriffe"]:
		var pr: Array = v3.get(hn, [])
		if pr.size() < 2:
			hieb_ok = false
			text3 += "%s fehlt; " % hn
			continue
		var a3: Dictionary = h3.form["angriffe"][hn]
		var leib_g := Ebene.form_bei(g3.form["koerper"], g3.p, e3._bild_blick(g3))
		var l_t := Ebene.form_luecke(Ebene.form_bei(a3["spitze"], h3.p + Vector2(float(pr[0]), 0.0), 0.0), leib_g)
		var l_d := Ebene.form_luecke(Ebene.form_bei(a3["spitze"], h3.p + Vector2(float(pr[1]), 0.0), 0.0), leib_g)
		var l_leib := Ebene.form_luecke(Ebene.form_bei(a3["leib"], h3.p + Vector2(float(pr[0]), 0.0), 0.0), leib_g)
		# die Klinge ist im gemessenen Bild der Bewegung im Körper; oder sie kommt ihm nirgends näher (über den kleinen Goblin
		# schwingt sie hinweg), dann steht der Held dort, wo sie ihm am nächsten ist
		var l_min := INF
		for i in int(float(V["max_m"]) / float(V["suche_m"])) + 1:
			l_min = minf(l_min, Ebene.form_luecke(Ebene.form_bei(a3["spitze"], h3.p + Vector2(i * float(V["suche_m"]), 0.0), 0.0), leib_g))
		if not (float(pr[1]) <= float(pr[0]) and l_d >= l_t - fein and l_leib >= float(V["hieb"]["luft"]) - fein \
				and (l_t <= -float(V["hieb"]["tief"]) + fein or float(pr[0]) >= float(V["max_m"]) - fein or l_leib <= float(V["hieb"]["luft"]) + fein or l_t <= l_min + fein)):
			hieb_ok = false
		text3 += "%s %.2f m (daneben %.2f), Klinge %.2f m zum Körper; " % [hn, pr[0], pr[1], l_t]
	ok("Vorstoß Hieb", hieb_ok and v3.has("*"), "Held auf Goblin: " + text3 + "Ersatz „*“ %s" % str(v3.get("*", [])))
	var e4 := _neu("vorstoss_egel")
	var h4 := e4.neu("held", "PARTY", HELD, Vector2(0.0, 0.0))
	var eg := e4.neu("egel", "FOES", "Riesenegel", Vector2(2.0, 0.0))
	eg.blick = PI
	var v4: Dictionary = e4.vorstoss(h4, eg)
	ok("Vorstoß Ziel ohne Körper", (eg.form.get("koerper", []) as Array).is_empty() and v4.has("Hieb") and float(v4["Hieb"][0]) > 0.0 and float(v4["Hieb"][1]) <= float(v4["Hieb"][0]),
		"der Egel hat keinen gemessenen Körper, der Held stößt zum Umriss auf halber Höhe %s vor" % str(v4.get("Hieb", [])))
	var e5 := _neu("vorstoss_spinne")
	var h5 := e5.neu("held", "PARTY", HELD, Vector2(0.0, 0.0))
	var sp5 := e5.neu("spinne", "FOES", "Riesenspinne", Vector2(2.6, 0.0))
	sp5.blick = PI
	var v5: Dictionary = e5.vorstoss(sp5, h5)
	var sp_ok := true
	for hn: String in ["Biss", "Bisskette", "*"]:
		var pr5: Array = v5.get(hn, [])
		sp_ok = sp_ok and pr5.size() == 2 and float(pr5[0]) > 0.0 and float(pr5[1]) <= float(pr5[0])
	ok("Vorstoß Spinne", sp_ok, "die Spinne stößt mit Biss, Bisskette und jeder anderen Bewegung vor: %s" % str(v5))
	var e6 := _neu("vorstoss_faust")
	var h6 := e6.neu("held", "PARTY", HELD, Vector2(0.0, 0.0))
	var mit: Array = e6.vorstoss(e6.neu("wolf", "FOES", "Wolf", Vector2(0.3, -2.7), PI / 2.0), h6).get("Biss", [])
	h6.form = h6.form.duplicate()
	h6.form.erase("kampf")
	h6.form.erase("abwehr")
	var ohne: Array = e6.vorstoss(e6.figuren[1], h6).get("Biss", [])
	ok("Vorstoß ohne Schild", mit.size() == 2 and ohne.size() == 2 and float(ohne[1]) >= float(mit[1]) and float(ohne[0]) >= float(mit[0]),
		"von der Schildseite: mit Schild %s, ohne Schild und Klinge (Held ohne Waffe) %s" % [str(mit), str(ohne)])
	var e2 := _neu("vorstoss_stur")
	var h2 := e2.neu("held", "PARTY", HELD, Vector2(0.0, 0.0))
	var sk := e2.neu("skelett", "FOES", "Skelett:schwert", Vector2(2.0, 0.0))
	ok("Vorstoß stur", e2.vorstoss(sk, h2).is_empty(), "das Skelett setzt sich nicht ab und stößt nicht vor")


## Größe beim Treffen (Chef 10.12., 07:38): die sichtbare Fläche wächst mit der Größe des Ziels, ein Tier zeigt von der Seite mehr als
## von vorn, und ein Hindernis mit Deckung nimmt dem Kleinen mehr als dem Großen
func _groesse() -> void:
	var e := _neu("groesse")
	var h := e.neu("held", "PARTY", HELD, Vector2(-3.0, 0.0))
	var r := e.neu("ratte", "FOES", "Riesenratte", Vector2(0.0, 0.0))
	var g := e.neu("grimm", "FOES", "Grimmzahn", Vector2(0.0, 3.0))
	var fr := e.sichtflaeche(h, r)
	var fg := e.sichtflaeche(h, g)
	var fh := e.sichtflaeche(r, h)
	r.blick = PI / 2.0
	var fr_seite := e.sichtflaeche(h, r)
	ok("Größe", fr < fh and fh < fg and fr_seite > fr, "sichtbar: Ratte %.2f m² (von der Seite %.2f), Held %.2f, Grimmzahn %.2f" % [fr, fr_seite, fh, fg])
	e.hindernisse.append({"p": Vector2(-1.5, 0.0), "r": 0.4, "weg": true, "schuss": false, "deckung": true, "hoehe": 0.4})
	var fr_d := e.sichtflaeche(h, r)
	var fh_d := e.sichtflaeche(r, h)
	ok("Größe Deckung", fr_d < fr_seite and fh_d < fh and fr_d / fr_seite < fh_d / fh,
		"hinter einem Hindernis von 0,4 m: Ratte %.2f m² (%.0f %%), Held %.2f m² (%.0f %%)" % [fr_d, 100.0 * fr_d / fr_seite, fh_d, 100.0 * fh_d / fh])


func _arten() -> Array:
	var A := Arena.w()
	var out := []
	for k: String in A["angriffe_je_art"].keys():
		if not k.begins_with("held:") and not k.begins_with("soeldner:"):
			out.append(k)
	out.sort()
	return out


func _durchlauf() -> void:
	var kaempfe := 0
	var figuren := 0
	var verstoss := 0
	var treffer := 0
	var fort := 0
	var schritte := 0
	for art: String in _arten():
		for sd in range(1, SEEDS + 1):
			var p1 := _kampf(art, sd)
			var p2 := _kampf(art, sd)
			kaempfe += 1
			figuren += int(p1[2])
			treffer += String(p1[1]).count("treffer=ja")
			fort += String(p1[1]).count("handlung=fort")
			schritte += String(p1[1]).count("handlung=heranruecken") + String(p1[1]).count("handlung=ausweichen") + String(p1[1]).count("handlung=absetzen") + String(p1[1]).count("handlung=flucht")
			if String(p1[0]) != "":
				verstoss += 1
				if verstoss <= 10 or sd == 1:
					print("FALSCH Durchlauf %s Seed %d: %s" % [art, sd, p1[0]])
			if p1[1] != p2[1]:
				verstoss += 1
				print("FALSCH Durchlauf %s Seed %d: gleicher Seed, andere Punkte" % [art, sd])
	var je := {}
	for k: String in _gruppen_schluessel():
		je[k] = 0
	for sd in range(1, SEEDS + 1):
		for k: String in _gruppe(sd):
			je[k] += _arten().size()
	var zj := []
	for k: String in je:
		zj.append("%s %d" % [k, je[k]])
	print("  Gruppe je Schlüssel (Figuren im Durchlauf): " + ", ".join(zj))
	ok("Durchlauf", verstoss == 0 and je.values().min() > 0, "%d Arten mit Kits × %d Seeds = %d Kämpfe (%d Figuren), je zweimal gerechnet: %d Schritte, %d Treffer, %d fort, %d Verstöße" % [_arten().size(), SEEDS, kaempfe, figuren, schritte, treffer, fort, verstoss])


## Held- und Söldnerschlüssel aus kapsel_je_art, sortiert
func _gruppen_schluessel() -> Array:
	var out := []
	for k: String in Arena.w()["kapsel_je_art"].keys():
		if k.begins_with("held:") or k.begins_with("soeldner:"):
			out.append(k)
	out.sort()
	return out


## drei Schlüssel für Seed [sd]: der Reihe nach, damit alle gleich oft kämpfen
func _gruppe(sd: int) -> Array:
	var ks := _gruppen_schluessel()
	return [ks[(3 * (sd - 1)) % ks.size()], ks[(3 * (sd - 1) + 1) % ks.size()], ks[(3 * (sd - 1) + 2) % ks.size()]]


## ein Kampf nur auf der Ebene: Gruppe gegen drei der Art (Boss mit Begleitung), in Runde 4 flieht einer der zweiten und dritten; gibt [Verstoß oder "", Protokoll, Figuren]
func _kampf(art: String, sd: int) -> Array:
	var e := Ebene.new(sd)
	e.fall = "durchlauf"
	var S: Dictionary = Arena.w()["start_je_platz"]
	var P := func(k: String) -> Vector2: return Vector2(float(S[k][0]), float(S[k][1]))
	# Gruppe wechselt je Seed über alle Held- und Söldnerschlüssel aus kapsel_je_art (Sokrates 23:58, 2188.2-Ü17 (2))
	var gk := _gruppe(sd)
	var gp := ["PARTY:vorn:0", "PARTY:vorn:1", "PARTY:hinten:allein"]
	for i in 3:
		e.neu(["held", "gefaehrte", "hinten"][i], "PARTY", gk[i], P.call(gp[i]))
	# Bosse mit ihrer Begleitung (Krogg und Grak mit Goblins, Grimmzahn mit seiner Leibwache aus Wölfen), sonst drei der Art
	var mit := {"Krogg": "Goblin", "Grak": "Goblin", "Grimmzahn": "Wolf"}
	var arten := [art, mit[art], mit[art]] if mit.has(art) else [art, art, art]
	var plaetze := ["FOES:vorn:0", "FOES:vorn:1", "FOES:hinten:allein"]
	for i in 3:
		var f := e.neu("g%d" % i, "FOES", arten[i], P.call(plaetze[i]))
		e.aufstellen(f)
	if gegenprobe and art == "Wolf" and sd == 1:
		e.finde("g0").p = e.finde("held").p
	var v := _sauber(e)
	var flieht := "g%d" % (1 + sd % 2)
	for runde in RUNDEN:
		var reihe := e.figuren.duplicate()
		for i in range(reihe.size() - 1, 0, -1):
			var j := e.rng.randi_range(0, i)
			var t = reihe[i]
			reihe[i] = reihe[j]
			reihe[j] = t
		for f: Ebene.Figur in reihe:
			if v != "" or f.fort:
				continue
			if runde == 3 and f.id == flieht:
				e.flucht(f)
				v = _sauber(e)
				continue
			var feinde := e.figuren.filter(func(x: Ebene.Figur) -> bool: return x.seite != f.seite and not x.fort)
			if feinde.is_empty():
				continue
			feinde.sort_custom(func(a: Ebene.Figur, b: Ebene.Figur) -> bool: return f.p.distance_to(a.p) < f.p.distance_to(b.p))
			var t: Ebene.Figur = feinde[0]
			if f.fern >= 0.0 and Ebene.bester(f).is_empty():
				e.schuss(f, t)
			else:
				var weg: int = Arena.weg_schritte(f.tempo)
				# Heranrücken nie weg vom Ziel (Chef 06.12., „A“, Funde 305): kein Schritt vergrößert den Abstand zum Ziel
				var dl := [f.p.distance_to(t.p), ""]
				e.bei_schritt = func(ff: Ebene.Figur, q: Vector2) -> bool:
					if ff == f and q.distance_to(t.p) > float(dl[0]) + Ebene.GLEICH and String(dl[1]) == "":
						dl[1] = "%s ging beim Heranrücken von %.2f auf %.2f m weg von %s" % [f.id, float(dl[0]), q.distance_to(t.p), t.id]
					dl[0] = q.distance_to(t.p)
					return false
				var n := e.heranruecken(f, t, weg)
				e.bei_schritt = Callable()
				if n > weg:
					v = "%s ging %d Schritte, Weg %d" % [f.id, n, weg]
				if String(dl[1]) != "":
					v = String(dl[1])
				var a := Ebene.bester(f)
				if not a.is_empty() and e.angriff(f, t):
					var u := Vector2.from_angle(f.blick)
					var kt := Ebene.kapsel(t)
					var naechst := Geometry2D.get_closest_point_to_segment(f.p, kt[0], kt[1])
					var winkel := absf(rad_to_deg(u.angle_to(naechst - f.p))) if naechst.distance_to(f.p) > Ebene.GLEICH else 0.0
					# 2188.4 (Messung 05.12.): der kleinste Winkel zur Form (Strecke mit Halbmesser), nicht zur nächsten Stelle der Mittellinie;
					# große und breite Formen (Spinne r 0,80, Fledermaus 1,7 m Flügel) ragen in den Bogen
					for i in 21:
						var q: Vector2 = (kt[0] as Vector2).lerp(kt[1], i / 20.0)
						var dq := q.distance_to(f.p)
						var wq := 0.0 if dq <= float(kt[2]) else maxf(0.0, absf(rad_to_deg(u.angle_to(q - f.p))) - rad_to_deg(asin(float(kt[2]) / dq)))
						winkel = minf(winkel, wq)
					var grenze := 90.0 if String(a["form"]) == "linie" else maxf(absf(float(a["von"])), absf(float(a["bis"]))) + 15.0
					var weit := Arena.punkt_kapsel(f.p, kt) - float(kt[2]) - float(f.k["vorn"])
					if weit > float(a["reichweite"]) + 0.01 or winkel > grenze:
						v = "%s trifft %s mit Lücke %.2f > Reichweite %.2f oder %.0f° neben dem Blick" % [f.id, t.id, weit, float(a["reichweite"]), winkel]
					if f.seite == "FOES":
						e.absetzen(f, t)
			if v == "":
				v = _sauber(e)
	return [v, "\n".join(e.protokoll), e.figuren.size()]
