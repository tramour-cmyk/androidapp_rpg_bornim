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
	zeilen += _platz_finden()
	zeilen += _angriff()
	zeilen += _absetzen()
	zeilen += _weicht_aus()
	zeilen += _ausweichen()
	zeilen += _flucht()
	zeilen += _schussbahn()
	for z: String in zeilen:
		print(z)
	_langsame()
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
	var kp := Vector2(0.6, 0.0)
	var k2 := e.neu("kobold2", "FOES", "Kobold", kp)
	e.log_start()
	var a4 := e.angriff(k2, h)
	var l4 := e.luecke_vorn(k2, h)
	var r4 := float(Ebene.bester(k2)["reichweite"])
	var o := _neu("angriff_ohne")
	var ho := o.neu("held", "PARTY", HELD, Vector2(-1.5, 0.0))
	var ko := o.neu("kobold2", "FOES", "Kobold", kp)
	o.log_start()
	var a5 := o.angriff(ko, ho)
	ok("Angriff", not a4 and a5 and l4 <= r4 + Ebene.GLEICH and _sauber(e) == "",
		"Speer des Kobolds (%.1f) bei Lücke %.2f zum Helden: mit dem Goblin dazwischen kein Treffer (Linie, erstes Ziel), ohne Goblin Treffer" % [r4, l4])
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

## 2188.4-Ü17 (Sokrates 03.12., 12:42): wen ein Angriff verfehlt, der weicht in der Ebene aus (ausweichen_m × Größe, rückwärts vom
## Angreifer, sonst schräg, nie näher, Blick zum Angreifer, Schritte ≤ schritt_m); Untote und Helden am Ort; 3D spielt den Punkt ab
func _weicht_aus() -> Array:
	var e := _neu("weicht_aus")
	var h := e.neu("held", "PARTY", HELD, Vector2(-1.0, 0.0))
	var w := e.neu("wolf", "FOES", "Wolf", Vector2(0.4, 0.0))
	w.p = e.platz_finden(w, h, Ebene.bester(w))
	w.blick = (h.p - w.p).angle()
	var s := e.neu("skelett", "FOES", "Skelett:schwert", Vector2(-1.0, 1.6))
	s.blick = (h.p - s.p).angle()
	var hinten := (w.p - h.p).normalized()
	var k := Ebene.kapsel(w)
	var ende: Vector2 = k[1] if (k[1] - h.p).length() > (k[0] - h.p).length() else k[0]
	e.hindernisse.append({"p": ende + hinten * (float(k[2]) + 0.35 + 0.3) + hinten.orthogonal() * 0.35, "r": 0.35, "weg": true, "schuss": true, "deckung": true, "hoehe": 1.0})
	e.log_start()
	var vor := w.p
	var sv := s.p
	var hv := h.p
	var n := 0
	var weit := 0.0
	var naeher := false
	if e.has_method("weicht_aus"):
		var a := w.p
		n = e.weicht_aus(w, h)
		for st: Array in e.wege.get("wolf", []):
			weit += a.distance_to(st[0])
			naeher = naeher or st[0].distance_to(h.p) < a.distance_to(h.p) - Ebene.GLEICH or a.distance_to(st[0]) > float(Arena.w()["schritt_m"]) + Ebene.GLEICH
			a = st[0]
		e.weicht_aus(s, h)
		e.weicht_aus(h, w)
	var soll := float(Arena.w().get("ausweichen_m", 0.0))
	var bl := absf(rad_to_deg(angle_difference(w.blick, (h.p - w.p).angle())))
	ok("Ausweichen beim Fehlschlag", n > 0 and soll > 0.0 and absf(weit - soll) < 0.01 and not naeher and bl < 1.0 and s.p == sv and h.p == hv and _sauber(e) == "",
		"Wolf weicht %d Schritte %.2f m (Regel %.2f) vom Helden weg (%.2f → %.2f m), nie näher, Blick zum Helden (%.0f° daneben); Skelett und Held am Ort (%s/%s), nie überlappt" % [
			n, weit, soll, vor.distance_to(hv), w.p.distance_to(h.p), bl, "ja" if s.p == sv else "nein", "ja" if h.p == hv else "nein"])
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
	var r := e.neu("ratte", "FOES", "Riesenratte", Vector2(0.1, 1.5))
	r.blick = PI
	e.neu("wolf", "FOES", "Wolf", Vector2(1.4, -1.6))
	e.hindernisse.append({"p": Vector2(0.1, 2.9), "r": 0.6, "weg": true, "schuss": true, "deckung": true, "hoehe": 1.5})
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


# ------------------------------------------------------------------------------------------------------------- Langsame

## Vorschlag (c) start_je_platz langsam_vor_m (Leitung 13:20, Sokrates 23:58): jede langsame Art (alle Kits) trifft im ersten Zug von
## jedem der sechs Gegnerplätze gegen drei Aufstellungen der Gruppe. Gegenprobe (EBENE_GEGENPROBE=1): ohne langsam_vor_m, muss rot sein
func _langsame() -> void:
	var S: Dictionary = Arena.w()["start_je_platz"]
	var P := func(k: String) -> Vector2: return Vector2(float(S[k][0]), float(S[k][1]))
	var gruppen := [["PARTY:vorn:0", "PARTY:vorn:1", "PARTY:hinten:allein"], ["PARTY:vorn:allein"], ["PARTY:vorn:allein", "PARTY:hinten:0", "PARTY:hinten:1"]]
	var keys := ["held:FIGHTER:longsword", "soeldner:CLERIC:quarterstaff", "soeldner:ROGUE:shortbow"]
	var arten := []
	var tempo: Dictionary = Brs.lade()["kerbe"]["tempo_gegner"]
	for k: String in _arten():
		if String(tempo.get(k.split(":")[0], "normal")) == "langsam":
			arten.append(k)
	var faelle := 0
	var falsch := []
	for art: String in arten:
		for platz: String in ["vorn:0", "vorn:1", "vorn:allein", "hinten:0", "hinten:1", "hinten:allein"]:
			for g: Array in gruppen:
				var e := Ebene.new(1)
				for i in g.size():
					e.neu("p%d" % i, "PARTY", keys[i], P.call(g[i]))
				var f := e.neu("g", "FOES", art, P.call("FOES:" + platz))
				if not gegenprobe:
					f.p.x -= float(S["langsam_vor_m"][art.split(":")[0]][platz])
				e.aufstellen(f)
				var feinde := e.figuren.filter(func(x: Ebene.Figur) -> bool: return x.seite == "PARTY")
				feinde.sort_custom(func(a: Ebene.Figur, b: Ebene.Figur) -> bool: return f.p.distance_to(a.p) < f.p.distance_to(b.p))
				var t: Ebene.Figur = feinde[0]
				var vorher := e.luecke_vorn(f, t)
				var n := e.heranruecken(f, t, Arena.weg_schritte(f.tempo))
				faelle += 1
				if not e.trifft(f, Ebene.bester(f), t) or vorher <= float(Ebene.bester(f)["reichweite"]):
					falsch.append("%s %s (%d Figuren): Lücke vorher %.2f, nach %d Schritten %.2f, Reichweite %.2f" % [art, platz, g.size(), vorher, n, e.luecke_vorn(f, t), float(Ebene.bester(f)["reichweite"])])
	for z: String in falsch.slice(0, 6):
		print("FALSCH Langsame: " + z)
	ok("Langsame", falsch.is_empty(), "%s treffen im ersten Zug von jedem der sechs Gegnerplätze (je drei Aufstellungen der Gruppe), keiner steht schon in Reichweite: %d Fälle, %d nicht" % [", ".join(arten), faelle, falsch.size()])


# ------------------------------------------------------------------------------------------------------------- Durchlauf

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
		if f.tempo == "langsam":
			f.p.x -= float(S["langsam_vor_m"][arten[i].split(":")[0]][plaetze[i].trim_prefix("FOES:")])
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
				var n := e.heranruecken(f, t, weg)
				if n > weg:
					v = "%s ging %d Schritte, Weg %d" % [f.id, n, weg]
				var a := Ebene.bester(f)
				if not a.is_empty() and e.angriff(f, t):
					var u := Vector2.from_angle(f.blick)
					var kt := Ebene.kapsel(t)
					var naechst := Geometry2D.get_closest_point_to_segment(f.p, kt[0], kt[1])
					var winkel := absf(rad_to_deg(u.angle_to(naechst - f.p))) if naechst.distance_to(f.p) > Ebene.GLEICH else 0.0
					var grenze := 90.0 if String(a["form"]) == "linie" else maxf(absf(float(a["von"])), absf(float(a["bis"]))) + 15.0
					var weit := Arena.punkt_kapsel(f.p, kt) - float(kt[2]) - float(f.k["vorn"])
					if weit > float(a["reichweite"]) + 0.01 or winkel > grenze:
						v = "%s trifft %s mit Lücke %.2f > Reichweite %.2f oder %.0f° neben dem Blick" % [f.id, t.id, weit, float(a["reichweite"]), winkel]
					if f.seite == "FOES":
						e.absetzen(f, t)
			if v == "":
				v = _sauber(e)
	return [v, "\n".join(e.protokoll), e.figuren.size()]
