extends SceneTree
# 1753 Beleg: Hörprobe und Film mit Ton im Flüsterwald (spiel.tscn, Spielkamera), Form Probe 1 (120): ein Jäger kommt von 11 Feldern
# bis vor die Bemerkgrenze, dreht ab, kommt wieder, bemerkt den Helden (Herde wie im Spiel), greift an, Kampf. Die anderen Monster
# sind ruhig (zählen nicht). Je 0,5 s eine Zeile „SPUR1753 t=… dist naehe bemerkt musik spur hz“ (Pegel als Zahl).
# Nur mit Fenster und --write-movie, im Ordner godot:
#   PROBE=1753 xvfb-run -a godot --path . --resolution 540x1170 --write-movie <x.avi> --fixed-fps 30 -s res://tests/spur_film_1753.gd -- --commit=<c>

var spiel
var h: Herde
var wolf: Streuner
var titel: Label
var commit := "?"
var t0 := -1
var steuern := true


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--commit="): commit = a.substr(9)
	_lauf.call_deferred()


func _process(_dt: float) -> bool:
	if h != null and wolf != null and is_instance_valid(wolf) and steuern:
		wolf.naechst_ms = h.jetzt + 100000     # die Herde lässt ihn, das Skript führt ihn
	if t0 >= 0 and (Engine.get_process_frames() - t0) % 15 == 0:
		var k = root.get_node_or_null("/root/Klang")
		var st: Dictionary = k.spur_stand() if k else {}
		var d := -1
		if wolf != null and is_instance_valid(wolf) and spiel.held: d = absi(wolf.kachel.x - spiel.held.kachel.x) + absi(wolf.kachel.y - spiel.held.kachel.y)
		print("SPUR1753 t=%.1f szene=%s dist=%d naehe=%.2f bemerkt=%s musik=%.2f spur=%s %.2f hz=%d" % [(Engine.get_process_frames() - t0) / 30.0,
			k.szene if k else "", d, float(k.spur_lage.get("naehe", 0.0)) if k else 0.0, k.spur_lage.get("bemerkt", false) if k else false,
			st.get("musik", 0.0), st.get("name", ""), st.get("pegel", 0.0), st.get("hz", 0.0)])
	return false


func warte(s: float) -> void:
	for i in int(s * 30.0):
		await process_frame


func _dist() -> int:
	return absi(wolf.kachel.x - spiel.held.kachel.x) + absi(wolf.kachel.y - spiel.held.kachel.y)


## den Wolf den Weg [w] entlang gehen lassen, bis [bis] Felder vor dem Helden (oder ans Ende), je Feld [ms]
func _gehe(w: Array, ab: int, richtung: int, bis: int, ms := 700) -> int:
	var i := ab
	while i + richtung >= 0 and i + richtung < w.size():
		if richtung > 0 and _dist() <= bis: break
		if richtung < 0 and _dist() >= bis: break
		var n: Vector2i = w[i + richtung]
		var d := n - wolf.kachel
		wolf.von = wolf.kachel
		wolf.kachel = n
		wolf.blick = d
		wolf.bewegt_ms = h.jetzt + wolf.wende_ms(d)
		wolf.schritt_ms = int(ms * spiel.karte.schritt(n))
		i += richtung
		await warte((ms + wolf.wende_ms(d)) / 1000.0)
	return i


func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var weg: Dictionary = {}
	for a in spiel.karte.daten.get("ausgaenge", []):
		if String(a["ziel"]["karte"]) == "forest": weg = a; break
	await spiel.geh_hinaus(weg)
	for i in 10: await process_frame
	h = spiel.herde
	if spiel.karte.id != "forest" or h == null:
		print("SPUR1753 FEHLER nicht im Wald"); quit(1); return
	for s in h.liste: s.ruhig_bis = 1 << 40
	var r: int = h.reichweite()
	# Held auf einem freien Feld ohne Schutzort, Wolf 10–12 Felder fort mit einem Weg zu ihm
	var ein: Vector2i = spiel.held.kachel
	var hp := Vector2i(-1, -1)
	var start := Vector2i(-1, -1)
	var pfad: Array = []
	var kandidaten: Array = []
	for y in spiel.karte.hoehe:
		for x in spiel.karte.breite:
			var q := Vector2i(x, y)
			var m := absi(q.x - ein.x) + absi(q.y - ein.y)
			if m >= 4 and m <= 20 and h.frei(q) and h.sicher(q).is_empty() and h.liste.all(func(o): return absi(o.kachel.x - q.x) + absi(o.kachel.y - q.y) > 6):
				kandidaten.append(q)
	kandidaten.sort_custom(func(a, b): return absi(a.x - ein.x) + absi(a.y - ein.y) < absi(b.x - ein.x) + absi(b.y - ein.y))
	for kh in kandidaten:
		if not pfad.is_empty(): break
		for y in spiel.karte.hoehe:
			if not pfad.is_empty(): break
			for x in spiel.karte.breite:
				var q := Vector2i(x, y)
				var m := absi(q.x - kh.x) + absi(q.y - kh.y)
				if m < 10 or m > 12 or not h.frei(q): continue
				var w: Array = spiel.karte.weg(q, kh)
				if w.size() < 10 or w.size() > 16: continue
				if w.slice(0, w.size() - 1).all(func(p): return h.frei(p) and h.sicher(p).is_empty()):
					start = q; pfad = w; hp = kh
					break
	if pfad.is_empty():
		print("SPUR1753 FEHLER kein Weg, Eingang %s" % ein); quit(1); return
	spiel.held.setze(hp)
	for i in 5: await process_frame
	var d := {"art": "wolf", "kachel": start, "heim": start, "blick": Vector2i(0, 1), "nr": 1}
	Herde.bestand[spiel.karte.id].append(d)
	wolf = h._zeige(d)
	print("SPUR1753 Wolf %s (%s) ab %s, Held %s, Bemerkgrenze %d, Weg %d Felder" % [wolf.art, wolf.temper(), start, hp, r, pfad.size()])
	spiel.laufen_will = false
	spiel.kamera.kneifen(1.35)
	spiel.kamera.springe()
	var ebene := CanvasLayer.new()
	ebene.layer = 60
	root.add_child(ebene)
	titel = Label.new()
	titel.add_theme_font_size_override("font_size", 26)
	titel.add_theme_color_override("font_color", Color(0.96, 0.93, 0.85))
	titel.add_theme_color_override("font_outline_color", Color.BLACK)
	titel.add_theme_constant_override("outline_size", 8)
	titel.position = Vector2(20, 90)
	ebene.add_child(titel)
	var zeige := func(was: String): titel.text = "1753 Streicherspur · Wolf (Jäger) · %s\n%s" % [commit, was]
	zeige.call("Wald, Wolf fern")
	await warte(3.0)
	t0 = Engine.get_process_frames()
	print("SPUR1753 start bild=%d" % t0)
	await warte(3.0)
	zeige.call("Wolf kommt")
	var i := await _gehe(pfad, 0, 1, r + 1)
	print("SPUR1753 MARKE nah t=%.1f" % ((Engine.get_process_frames() - t0) / 30.0))
	await warte(3.0)
	zeige.call("Wolf dreht ab")
	i = await _gehe(pfad, i, -1, 11)
	await warte(5.0)
	zeige.call("Wolf kommt wieder")
	i = await _gehe(pfad, i, 1, r + 1)
	await warte(1.5)
	zeige.call("Wolf bemerkt den Helden: Stille")
	i = await _gehe(pfad, i, 1, r)
	steuern = false
	wolf.heim = wolf.kachel     # jagt von hier aus (sonst gibt er nach 9 Feldern vom Heim auf)
	wolf.naechst_ms = h.jetzt
	print("SPUR1753 MARKE bemerkt t=%.1f" % ((Engine.get_process_frames() - t0) / 30.0))
	var n := 0
	while not spiel.im_kampf and n < 30 * 15:
		await process_frame
		n += 1
	print("SPUR1753 MARKE kampf t=%.1f im_kampf=%s" % [(Engine.get_process_frames() - t0) / 30.0, spiel.im_kampf])
	zeige.call("Kampf")
	await warte(14.0)
	t0 = -1
	print("SPUR1753 fertig")
	quit(0)
