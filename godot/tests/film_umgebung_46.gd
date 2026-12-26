extends SceneTree
# 4.6 (598, Auftrag Erfurt 22.12.): Film mit Ton zum Umweltklang aus daten/klang/umgebung.json, je Ort vorher und nachher mit
# derselben Kamera und Lage. „vorher“ heißt: derselbe Stand mit leerer Tafel (klang.gd umgebung = {}), also wie vor dem Anschluss.
# Schenke: der Held steht bei Borin, Borin trinkt (zu fester Zeit ausgelöst, damit beide Hälften dieselbe Bewegung zeigen).
# Höhle: erst bei den Fackeln im oberen Raum, dann am Wasserbecken links unten (der erste Tropfen ins Becken gleich zu Beginn).
# Braucht die gebauten Orte und Leute (godot/daten/*.bin, daten/leute). Aufruf im Ordner godot:
#   TEIL=hoehle --fixed-fps 30 --write-movie x.avi -s res://tests/film_umgebung_46.gd -- --film46
# Ausgabe: Zeilen „ABSCHNITT name von bis“ (Sekunden im Film) zum Schneiden.

const FPS := 30.0
const BAND_OBEN := 1870.0   # px: Schriftband unten im Schwarz (im zweiten Lauf deckte es oben die Fackelflamme)
const HOCH := Vector2i(1080, 2340)   # Bildgröße des Films (Fenster des Projekts)
const BILD_NACH := 0.5   # s nach Beginn eines Abschnitts: Lage im Bild ausgeben
const NAH_FILM := 6.0   # Bildbreite in Metern (Spiel: Kamera.FERN 9, Fingerzoom bis Kamera.NAH 3,4)
const BECKEN_GIEREN := -45.0   # 45-Grad-Stufe der Kamera wie im Spiel
var TEIL := OS.get_environment("TEIL") if OS.get_environment("TEIL") != "" else "beide"     # schenke, hoehle oder beide
var schild: Label
var spiel
var klang
var tafel := {}


func _initialize() -> void:
	_lauf.call_deferred()


func _t() -> float:
	return float(Engine.get_frames_drawn()) / FPS


func _deck() -> void:
	var deck := CanvasLayer.new()
	deck.layer = 100
	var band := ColorRect.new()
	band.color = Color(0.0, 0.0, 0.0, 0.7)
	band.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	band.offset_top = BAND_OBEN - 8.0
	band.offset_bottom = BAND_OBEN - 8.0 + 2.0 * 36.0 * 1.4 + 16.0
	deck.add_child(band)
	schild = Label.new()
	schild.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	schild.offset_top = BAND_OBEN
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	schild.add_theme_font_size_override("font_size", 36)
	schild.add_theme_color_override("font_outline_color", Color.BLACK)
	schild.add_theme_constant_override("outline_size", 8)
	deck.add_child(schild)
	root.add_child(deck)


func _ui_weg() -> void:
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false


func _stelle(t: Vector2i, blick: String, gieren := Kamera.NORD) -> void:
	# zweiter Filmlauf: näher (NAH_FILM) und je Ort gedreht (45-Grad-Stufe wie im Spiel), Lagen vorher ohne Bild gemessen
	spiel.held.setze(t, blick)
	spiel.kamera.gieren_ziel = gieren
	spiel.kamera.zoom = NAH_FILM
	spiel.kamera.springe()


func _person(id: String):
	for n in spiel.find_children("*", "Node3D", true, false):
		var d = n.get("daten")
		if d is Dictionary and String(d.get("id", "")) == id:
			return n
	return null


func _abschnitt(name: String, text: String, an: bool, s: float, dabei := Callable(), ziel := Vector3.INF) -> void:
	klang.umgebung = tafel if an else {}
	schild.text = text
	var von := _t()
	var ms := Time.get_ticks_msec()
	if dabei.is_valid():
		dabei.call()
	await create_timer(BILD_NACH).timeout
	_bild(name, ziel)
	await create_timer(s - BILD_NACH).timeout
	print("ABSCHNITT ", name, " %.2f %.2f" % [von, _t()])
	var sl := {}
	for k in klang._schleifen: sl[k] = snappedf(float(klang._schleifen[k].v), 0.01)
	print("KLANG ", name, " Schleifen ", sl, " im Abschnitt ", klang.protokoll.filter(func(e): return int(e.t) >= ms).map(func(e): return "%s %.2f x%d" % [e.was, e.pegel, int(e.get("n", 1))]))


# dritter Lauf: Lage im Bild (Anteil von Breite und Höhe) von Held und Gegenstand, auch im Messlauf ohne Bild
func _bild(name: String, ziel: Vector3) -> void:
	var vp: Vector2 = root.get_visible_rect().size
	var h: Vector2 = spiel.kamera.unproject_position(spiel.held.position + Vector3.UP)
	var z: Vector2 = spiel.kamera.unproject_position(ziel) if ziel != Vector3.INF else Vector2(-1, -1) * vp
	var licht := ""   # nächstes Licht der Karte am Ziel (Fackelflamme), nicht das des Helden
	if ziel != Vector3.INF:
		var best: Node3D = null
		for n in spiel.find_children("*", "OmniLight3D", true, false):
			if spiel.held.is_ancestor_of(n): continue
			if best == null or n.global_position.distance_to(ziel) < best.global_position.distance_to(ziel): best = n
		if best:
			var q: Vector2 = spiel.kamera.unproject_position(best.global_position)
			licht = " licht(%.2f,%.2f) hoehe %.2f" % [q.x / vp.x, q.y / vp.y, best.global_position.y]
	print("BILD %s held(%.2f,%.2f) ziel(%.2f,%.2f)%s groesse %s" % [name, h.x / vp.x, h.y / vp.y, z.x / vp.x, z.y / vp.y, licht, vp])


func _lauf() -> void:
	if DisplayServer.get_name() == "headless": root.size = HOCH   # Messlauf: dasselbe Hochformat wie der Film
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	klang = root.get_node_or_null("/root/Klang")
	tafel = klang.umgebung.duplicate(true)
	_deck()
	spiel.zustand.minuten = 12 * 60
	if TEIL != "hoehle": await _schenke()
	if TEIL != "schenke": await _hoehle()
	print("FILM46 fertig")
	quit(0)


func _schenke() -> void:
	# Schenke: Held neben Borin (7,3), Blick zu ihm
	klang.umgebung = {}
	spiel.betrete("inn", Vector2i(6, 3), "RIGHT")
	await create_timer(2.5).timeout
	_ui_weg()
	_stelle(Vector2i(6, 3), "RIGHT", 0.0)   # Borin sitzt seit 25.12. auf 7/3 (karten.json): der Held auf der freien Kachel 6/3 neben ihm, Blick nach rechts, Borin sitzt vor ihm
	var borin = _person("borin")
	var trinke := func():
		get_tree_timer(1.0).timeout.connect(func():
			if borin:
				borin.pause = "Ruhe_Trinken"
				borin.ruhe_bis = -1.0)
	print("BORIN ", borin != null)
	await _abschnitt("schenke_vorher", "Schenke VORHER: Borin trinkt, kein Becher zu hören", false, 7.0, trinke)
	if borin: borin.pause = "Stehen"
	await create_timer(0.5).timeout
	await _abschnitt("schenke_nachher", "Schenke NACHHER: Borin trinkt und stellt den Becher ab", true, 7.0, trinke)


func _hoehle() -> void:
	# Höhle: Fackeln oben, dann das Becken; bis „nachher“ ohne Tafel, damit vorher nichts Neues anklingt
	klang.umgebung = {}
	spiel.zustand.setze("cave_seen")
	spiel.betrete("cave", Vector2i(7, 2), "UP")
	if spiel.herde:
		spiel.herde.aus = true
		spiel.herde.process_mode = Node.PROCESS_MODE_DISABLED
	# der Held trägt die Fackel in der Nebenhand (wie im Spiel in der Höhle, spiel.gd fackel_neu): sonst liegt das Becken im Dunkeln;
	# sie klingt nicht (klang.gd kennt nur die Fackeln der Karte), vorher und nachher gleich
	spiel.held.fackel_neu(true, false, true)
	await create_timer(2.5).timeout
	_ui_weg()
	for an in [false, true]:
		var wort := "NACHHER" if an else "VORHER"
		# dritter Lauf: Fackel auf (7,2) (Schleife voll, 0,2), Becken von (4,13) mit Blick nach Nordost (-45 Grad): das Wasser liegt vor dem
		# Helden, die Truhe (4,14) daneben statt davor (Lagen vorher ohne Bild gemessen)
		_stelle(Vector2i(7, 2), "LEFT")
		klang.umgebung = tafel if an else {}
		await create_timer(0.6).timeout
		await _abschnitt("hoehle_fackel_" + wort.to_lower(), "Höhle %s: an den Fackeln%s" % [wort, ", sie knistern" if an else ", stumm"], an, 3.0, Callable(), spiel.karte.kachel_pos(Vector2i(6, 1)))
		_stelle(Vector2i(4, 13), "LEFT", BECKEN_GIEREN)
		klang._becken_ms = 300.0
		await _abschnitt("hoehle_becken_" + wort.to_lower(), "Höhle %s: am Wasserbecken%s" % [wort, ", Tropfen fallen hinein" if an else ", nur die Tropfen der Höhle"], an, 4.5, Callable(), spiel.karte.kachel_pos(Vector2i(3, 13)))


func get_tree_timer(s: float) -> SceneTreeTimer:
	return create_timer(s)
