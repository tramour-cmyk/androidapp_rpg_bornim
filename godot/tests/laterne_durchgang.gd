extends SceneTree
# Paula 10.12. (Chef 18:03, Handybild: am Markt von der Waescheleine ueber Laterne, Eimer bis zum Obststand „nicht mehr nach unten
# durch … weder links an der Laterne vorbei, noch unten, noch rechts“): Laterne 12/11 und Fass des Obststands 13/12 sperrten je eine
# ganze Kachel, schraeg dazwischen durfte niemand. Jetzt sperrt die Laterne nur ihren Fuss, die Ecke zum Fass
# ist frei; links sperren Zuber und Eimer 11/11 nur ihre Fuesse (gemessen, village „fuesse“, tools/blender348/v3/fuesse.py). Geprueft: Weg beim Tippen, Gang mit dem Joystick, nie im Fuss, nie durch eine Kachel hindurch.
# Ohne Bild. Aufruf: im Ordner godot mit -s res://tests/laterne_durchgang.gd -> „LATERNE n Fehler“

const LATERNE := Vector2i(12, 11)
var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if not ok: fehler += 1; print("FEHLER ", was)

func lauf(k: Karte, start: Vector2i, r: Vector3, ziel: Vector2i, sek: float) -> Array:
	var h := Held.new(k)
	root.add_child(h)
	h.setze(start, "DOWN")
	if r != Vector3.ZERO: h.richtung = r
	else: h.geh_zu(k.kachel_pos(ziel))
	var t := 0.0
	var nah := INF
	var auf_fest := true
	var lc := k.kachel_pos(LATERNE)
	while t < sek:
		h._process(1.0 / 30.0)
		t += 1.0 / 30.0
		nah = minf(nah, Vector2(h.position.x - lc.x, h.position.z - lc.z).length())
		if not k.frei_mitte(h.position): auf_fest = false
		if not k.begehbar(h.kachel): auf_fest = false
		var pk := k.pos_kachel(h.position)   # Pruefer 10.12.: held.kachel hoechstens eine Kachel neben der wahren Lage
		if maxi(absi(pk.x - h.kachel.x), absi(pk.y - h.kachel.y)) > 1: auf_fest = false
	var wo := h.kachel
	h.free()
	return [wo, nah, auf_fest]

func _lauf() -> void:
	var k := Karte.lade("village")
	pruefe(k.gemessen(LATERNE) and k.fuesse(LATERNE).size() > 0, "Laterne ohne gemessenen Fuss")
	pruefe(k.gemessen(Vector2i(11, 11)) and k.fuesse(Vector2i(11, 11)).size() > 0, "Zuber und Eimer 11/11 ohne gemessenen Fuss")
	pruefe(k.ecke_frei(Vector2i(13, 12)), "Ecke zwischen Laterne 12/11 und Fass 13/12 nicht frei")
	var fuss := k.leib   # naeher kommt die Koerpermitte keiner belegten Zelle (geprueft je Bild mit frei_mitte)
	pruefe(not k.begehbar(LATERNE), "Laterne begehbar")
	# Tippen: von der Wiese oberhalb der Laterne auf das Pflaster darunter, rechts an ihr vorbei (schraeg zwischen Laterne und Fass)
	var w := k.weg_eck(Vector2i(12, 10), Vector2i(12, 13))
	print("Weg 12/10 -> 12/13: ", w)
	pruefe(w.size() > 0 and w.size() <= 5, "Weg 12/10 -> 12/13 hat %d Kacheln (bisher ueber 13 Kacheln aussen herum)" % w.size())
	for p in w: pruefe(k.begehbar(p), "Weg fuehrt durch %s" % p)
	pruefe(k.weg_eck(Vector2i(13, 11), Vector2i(12, 12)).size() == 2, "kein schraeger Schritt 13/11 -> 12/12")
	pruefe(k.weg_eck(Vector2i(13, 11), LATERNE).is_empty(), "Weg auf die Laterne")
	# an einer Hausecke bleibt es wie bisher: schraeg nur zwischen zwei freien Kacheln (Haus 3..8/18..20, Weg 9/17 -> 8/16 ist frei)
	var e := k.weg_eck(Vector2i(9, 18), Vector2i(8, 17))
	pruefe(e.size() == 3, "an der Hausecke 8/18 schraeg vorbei: %s" % [e])
	# Held, getippt
	var g := lauf(k, Vector2i(12, 10), Vector3.ZERO, Vector2i(12, 13), 6.0)
	print("getippt: steht auf %s, naechste Naehe zur Laterne %.2f m" % [g[0], g[1]])
	pruefe(g[0] == Vector2i(12, 13), "getippt nicht angekommen (%s)" % g[0])
	pruefe(g[1] >= fuss - 0.01 and g[2], "getippt im Fuss der Laterne oder auf gesperrter Kachel")
	# Joystick schraeg links hinunter von rechts neben der Laterne
	var j := lauf(k, Vector2i(13, 11), Vector3(-0.6, 0, 1).normalized(), Vector2i.ZERO, 1.5)
	print("Joystick schraeg: steht auf %s, Naehe %.2f m" % [j[0], j[1]])
	pruefe(j[0].y >= 12 and j[0].x <= 12, "Joystick schraeg kommt nicht aufs Pflaster unter der Laterne (%s)" % j[0])
	pruefe(j[1] >= fuss - 0.01 and j[2], "Joystick schraeg im Fuss der Laterne")
	# Joystick fast gerade hinunter, von oberhalb der Laterne: gleitet an ihr vorbei, nicht durch sie
	for r in [Vector3(0.25, 0, 1), Vector3(-0.25, 0, 1), Vector3(0, 0, 1)]:
		var s := lauf(k, Vector2i(12, 10), r.normalized(), Vector2i.ZERO, 2.0)
		print("Joystick %s: steht auf %s, Naehe %.2f m" % [r, s[0], s[1]])
		pruefe(s[1] >= fuss - 0.01 and s[2], "Joystick %s im Fuss der Laterne" % r)
	# links an der Laterne vorbei, zwischen Laterne und Eimer (Chef: „weder links … noch rechts“)
	var links := false
	for r in [Vector3(0.2, 0, 1), Vector3(0.35, 0, 1), Vector3(-0.25, 0, 1)]:
		var l := lauf(k, Vector2i(11, 10) if r.x > 0 else Vector2i(12, 10), r.normalized(), Vector2i.ZERO, 2.5)
		print("links %s: steht auf %s, Naehe %.2f m, nie im Fuss %s" % [r, l[0], l[1], l[2]])
		pruefe(l[2] and l[1] >= fuss - 0.01, "links %s im Fuss eines Dings" % r)
		if l[0].y >= 12 and l[0].x <= 12: links = true
	pruefe(links, "links an der Laterne kommt man nicht vorbei")
	# Pruefer 10.12.: jeder gemessene Fuss liegt auf einem Kleinteil (veraltet sonst still, wenn ein Ort umgebaut wird)
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	for kid in alle["karten"]:
		var z: Array = alle["karten"][kid]["zeilen"]
		for key in alle["karten"][kid].get("fuesse", {}):
			if key == "_": continue
			var xy: PackedStringArray = String(key).split(",")
			var c := String(z[int(xy[1])])[int(xy[0])]
			pruefe(alle["kacheln"][c].get("kleinteil", false), "%s: Fuss %s liegt auf %s, keinem Kleinteil" % [kid, key, c])
	# Pruefer 10.12.: am Schlagbaum kommt der Held mit dem Joystick nicht vorbei (Zaun sperrt ganz), auch mit Auftrag nicht
	var kb := Karte.lade("village", {"quest_started": true})
	for fall in [[Vector2i(20, 3), Vector3(-1, 0, -1)], [Vector2i(15, 3), Vector3(1, 0, -1)], [Vector2i(17, 3), Vector3(0, 0, -1)]]:
		var h := Held.new(kb)
		root.add_child(h)
		h.setze(fall[0], "UP")
		var hinter := false
		for i in 120:
			h.richtung = (fall[1] as Vector3).normalized()
			h._process(1.0 / 30.0)
			if kb.pos_kachel(h.position).y <= 1: hinter = true
		pruefe(not hinter, "Schlagbaum von %s umgangen" % fall[0])
		h.free()
	print("LATERNE %d Fehler" % fehler)
	quit(1 if fehler else 0)
