extends SceneTree
# Mainz 23.12. (568 A, Plan 3.4; Chef 23.12.: Sammeln „ist ein aktiver Ack“, Zeichen B der Korb, beide Pflückbewegungen): Film im
# Spiel (spiel.tscn, Spielkamera nah, von der Seite), Flüsterwald am Mittag, höchstens 15 s:
#   1. der Held geht über ein Kraut, nichts passiert; 2. der Knopf zeigt den Korb (Standbild <AUS>/568-knopf.png, Knopf rot
#   eingerahmt); 3. Antippen: erste Bewegung der Liste (daten/sammeln.json), Meldung; 4. zweites Kraut: die zweite Bewegung.
# Mit BILD=<praefix> statt des Films zwei Standbilder im Moment „Hand am Ding“ (je Bewegung <praefix>-<Bewegung>.png), z. B. VOLK=DWARF.
# Umgebung: AUS = Ordner der Standbilder, VOLK (Vorgabe HUMAN), BILD. Aufruf im Ordner godot, mit Kaufmodellen:
#   AUS=… xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 \
#     --fixed-fps 30 --write-movie x.avi -s res://tests/film_sammeln_568.gd -- --film=568
var schild: Label
var spiel

func _initialize() -> void: _lauf.call_deferred()

func warte(s: float) -> void:
	for i in int(s * 30.0): await process_frame

func _deck() -> void:
	var deck := CanvasLayer.new()
	deck.layer = 100
	var band := ColorRect.new()
	band.color = Color(0, 0, 0, 0.7)
	band.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	band.offset_top = 200.0; band.offset_bottom = 300.0
	deck.add_child(band)
	schild = Label.new()
	schild.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	schild.offset_top = 215.0
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.add_theme_font_size_override("font_size", 48)
	deck.add_child(schild)
	root.add_child(deck)

# Kraut mit begehbaren Feldern an den Seiten [seiten] (rechts eines, fürs Hinlaufen links zwei), dort kein Kraut
func kraut_in_zeile(ohne: Array, seiten: Array) -> Vector2i:
	var k: Karte = spiel.karte
	for y in k.hoehe:
		for x in range(2, k.breite - 1):
			var t := Vector2i(x, y)
			if t in ohne or not spiel.kraut_da(t) or not k.begehbar(t): continue
			var frei := true
			for d in seiten:
				if not k.begehbar(t + d) or spiel.kraut_da(t + d) or not k.ausgang(t + d).is_empty(): frei = false
			if frei and t.distance_to(Vector2i(10, 9)) >= 4: return t
	return Vector2i(-1, -1)

func bild(pfad: String, rahmen: bool) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if rahmen:   # Knopf rot eingerahmt (Vorgabe des Chefs an Sokrates: Unterschiede rot einrahmen)
		var kn: Control = spiel.ui.aktion_knopf
		var r: Rect2 = (root.get_final_transform() * kn.get_global_rect()).grow(6.0)   # Spielmaß -> Bildpunkte
		var rot := Color(0.85, 0.1, 0.1)
		var d := 4
		img.fill_rect(Rect2i(int(r.position.x), int(r.position.y), int(r.size.x), d), rot)
		img.fill_rect(Rect2i(int(r.position.x), int(r.end.y) - d, int(r.size.x), d), rot)
		img.fill_rect(Rect2i(int(r.position.x), int(r.position.y), d, int(r.size.y)), rot)
		img.fill_rect(Rect2i(int(r.end.x) - d, int(r.position.y), d, int(r.size.y)), rot)
	img.save_png(pfad)
	print("FILM568 Bild ", pfad)

func tippe(name: String) -> void:
	var vor: int = spiel.zustand.anzahl("herbs")
	print("FILM568 Knopf %s, tippen (Bild %d)" % [spiel.ui.angebot, Engine.get_frames_drawn()])
	spiel.ui.aktion_knopf.pressed.emit()
	await process_frame
	print("FILM568 Bewegung %s (Liste: %s)" % [spiel.held.anim.current_animation if spiel.held.anim else "-", name])
	await warte(2.6)
	print("FILM568 gesammelt +%d" % (spiel.zustand.anzahl("herbs") - vor))

func _lauf() -> void:
	var volk := OS.get_environment("VOLK") if OS.get_environment("VOLK") != "" else "HUMAN"
	var aus := OS.get_environment("AUS") if OS.get_environment("AUS") != "" else "."
	var praefix := OS.get_environment("BILD")
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	spiel.betrete("forest", Vector2i(12, 25), "LEFT")
	var b := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(volk)), "Jägerkind")
	b.ausstatten()
	spiel.held.neu_figur({"herkunft": "Jägerkind", "volk": volk, "aussehen": HeldFigur.vorgabe("Jägerkind", "m", volk), "ausruestung": b.ausruestung})
	if spiel.herde:   # kein Überfall im Film
		spiel.herde.aus = true
		for st in spiel.herde.liste.duplicate(): st.visible = false
		spiel.herde.liste.clear()
	var kl = root.get_node_or_null("Klang")
	for i in 150:
		await process_frame
		if i > 20 and (kl == null or kl.schleier_pegel() >= 1.0): break
	var mess = spiel.ui.get("mess")
	if mess: mess.visible = false
	var liste: Array = spiel.sammel_daten()["arten"]["kraut"]["bewegungen"]
	print("FILM568 Bewegungen ", liste.map(func(x): return "%s %s" % [x["name"], spiel.held.hat_bewegung(String(x["name"]))]))
	var k1 := kraut_in_zeile([], [Vector2i(-2, 0), Vector2i(-1, 0), Vector2i(1, 0)])
	var k2 := kraut_in_zeile([k1], [Vector2i(1, 0)])
	print("FILM568 Kraeuter ", k1, " ", k2)
	if k1.x < 0 or k2.x < 0:
		print("FILM568 FEHLER kein Kraut mit freien Feldern")
		quit(1); return
	var kam: Kamera = spiel.kamera
	kam.nah = true
	kam.zoom = Kamera.NAH * 1.1
	kam.gieren_ziel = 0.0
	if praefix != "":   # Standbilder „Hand am Ding“ je Bewegung
		for i in 2:
			var kr := k1 if i == 0 else k2
			spiel.held.setze(kr + Vector2i(1, 0), "LEFT")
			kam.springe()
			await warte(1.0)
			var bw: Dictionary = spiel.sammel_wahl(liste, spiel.held.hat_bewegung, spiel.sammel_zug)
			spiel.ui.aktion_knopf.pressed.emit()
			await create_timer(float(bw.get("hand_s", 0.0))).timeout
			await bild("%s-%s.png" % [praefix, String(bw.get("name", "ohne"))], false)
			await warte(2.5)
		quit(0); return
	_deck()
	# 1. über das Kraut gehen
	spiel.held.setze(k1 - Vector2i(2, 0), "RIGHT")
	kam.springe()
	await warte(0.8)
	schild.text = "Drüberlaufen: nichts"
	var vor: int = spiel.zustand.anzahl("herbs")
	var ziel_x: float = spiel.karte.kachel_pos(k1 + Vector2i(1, 0)).x
	for i in 150:
		if spiel.held.position.x >= ziel_x: break
		spiel.held.richtung = Vector3(1, 0, 0)
		await process_frame
	spiel.held.richtung = Vector3.ZERO
	await warte(0.8)
	print("FILM568 ueber das Kraut: gesammelt +%d, Kraut da %s" % [spiel.zustand.anzahl("herbs") - vor, spiel.kraut_da(k1)])
	# 2. umdrehen, der Knopf zeigt den Korb
	spiel.held.drehe_zu(-PI / 2)
	await warte(0.8)
	schild.text = "Knopf: Sammeln"
	await warte(0.6)
	await bild(aus + "/568-knopf.png", true)
	await warte(0.6)
	# 3. Antippen, erste Bewegung
	schild.text = "Antippen"
	await tippe(String(spiel.sammel_wahl(liste, spiel.held.hat_bewegung, spiel.sammel_zug).get("name", "")))
	# 4. zweites Kraut, die andere Bewegung
	spiel.held.setze(k2 + Vector2i(1, 0), "LEFT")
	kam.springe()
	schild.text = "Zweites Kraut"
	await warte(0.8)
	await tippe(String(spiel.sammel_wahl(liste, spiel.held.hat_bewegung, spiel.sammel_zug).get("name", "")))
	print("FILM568 Ende Bild ", Engine.get_frames_drawn())
	quit(0)
