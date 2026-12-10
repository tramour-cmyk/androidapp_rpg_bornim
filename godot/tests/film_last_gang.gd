extends SceneTree
# Ypsilon (Chef 10.12., 06:12: Rennen unter Last „wie Zeitlupe … ich bleibe in der Luft“; Zwerg geht „staksig“): Film im Spiel, mit Ton.
# Der Held rennt im Wald Zeile 25 entlang und geht zurück, nahe Spielkamera, von der Seite. Oben steht die Fassung.
# Umgebung: ART = heute|tempo|schwer|deckel (Held.last_gang), LAST=1 (so viel in der Tasche, dass das Tempo auf tempo_min fällt),
#   ERST=gehen: erst gehen, dann zurück rennen (sonst umgekehrt), GIER = Blickwinkel der Kamera (Vorgabe 0: von der Seite),
#   LINKS = Spalte, an der er umkehrt (Vorgabe 3), RUNDEN = so oft hin und zurück (Vorgabe 1),
#   ZOOM = Abstand der Kamera mal Kamera.NAH (Vorgabe 1,1; kleiner ist näher),
#   VOLK (Vorgabe Mensch: HUMAN; DWARF, HALFLING), ZWERG = Fassung des Gangs dieses Volkes (HeldFigur.zwerg_gang, werte.json gang_volk), TITEL = Zeile oben,
#   BILD=<datei.png>: nur ein Standbild nach 1,2 s Rennen (Probe vor dem Filmlauf), UHR = Minuten des Tages (Vorgabe 600)
# Aufruf im Ordner godot, mit Kaufmodellen:
#   ART=tempo LAST=1 TITEL="…" xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 \
#     --fixed-fps 30 --write-movie x.avi -s res://tests/film_last_gang.gd -- --film
var schild: Label

func _initialize() -> void: _lauf.call_deferred()

func _deck(text: String) -> void:
	var deck := CanvasLayer.new()
	deck.layer = 100
	var band := ColorRect.new()
	band.color = Color(0, 0, 0, 0.7)
	band.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	band.offset_top = 32.0; band.offset_bottom = 120.0
	deck.add_child(band)
	schild = Label.new()
	schild.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	schild.offset_top = 40.0
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	schild.add_theme_font_size_override("font_size", 26)
	schild.text = text
	deck.add_child(schild)
	root.add_child(deck)

func _gehe(spiel, nach_x: float, rennen: bool, s: float) -> void:
	var richtung := Vector3(-1, 0, 0) if spiel.held.position.x > nach_x else Vector3(1, 0, 0)
	spiel.laufen_will = rennen
	for n in int(s * 30.0):
		spiel.held.richtung = richtung
		spiel.zustand.ausdauer = 1.0; spiel.zustand.atemlos = false   # der Atem ist hier nicht der Prüfgegenstand: er geht ihm im Film nie aus
		await process_frame
		if n == 60: print("FILMLAST ", "Rennen" if rennen else "Gehen", " gedrückt: ", spiel.held.anim.current_animation, " Takt ", snappedf(spiel.held.anim.speed_scale, 0.01), " Tempo ", snappedf(spiel.held.tempo_jetzt, 0.01), " m/s")
		if (spiel.held.position.x - nach_x) * richtung.x >= 0.0: break
	spiel.held.richtung = Vector3.ZERO
	spiel.laufen_will = false

func _lauf() -> void:
	var art := OS.get_environment("ART")
	var volk := OS.get_environment("VOLK") if OS.get_environment("VOLK") != "" else "HUMAN"
	var bild := OS.get_environment("BILD")
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = int(OS.get_environment("UHR")) if OS.get_environment("UHR") != "" else 600
	if art != "": Held.last_gang = art
	if OS.get_environment("ZWERG") != "": HeldFigur.zwerg_gang = OS.get_environment("ZWERG")
	spiel.betrete("forest", Vector2i(12, 25), "LEFT")
	var b := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(volk)), "Jägerkind")
	b.ausstatten()
	spiel.held.neu_figur({"herkunft": "Jägerkind", "volk": volk, "aussehen": HeldFigur.vorgabe("Jägerkind", "m", volk), "ausruestung": b.ausruestung})
	if OS.get_environment("LAST") != "":
		var hw = spiel.held_werte()
		spiel.zustand.taschen["wolf_pelt"] = int(spiel.zustand.taschen.get("wolf_pelt", 0)) + 3 * Tragkraft.grenze(hw, spiel.zustand)
		print("FILMLAST Last ", Tragkraft.anzeige(hw, spiel.zustand), " Tempo x ", Tragkraft.tempo(Tragkraft.last(hw, spiel.zustand), Tragkraft.grenze(hw, spiel.zustand)))
	if spiel.herde:   # kein Überfall im Film
		spiel.herde.aus = true
		for st in spiel.herde.liste.duplicate(): st.visible = false
		spiel.herde.liste.clear()
	var kl = root.get_node_or_null("Klang")
	for i in 150:
		await process_frame
		if i > 20 and (kl == null or kl.schleier_pegel() >= 1.0): break
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var rechts := Vector2i(12, 25)   # Wald, Zeile 25 wie film_schritte_47: Gras, Weg, Gras
	var links := Vector2i(int(OS.get_environment("LINKS")) if OS.get_environment("LINKS") != "" else 3, 25)   # ab Spalte 5 hohes Gras: verdeckt dem Zwerg die Beine
	spiel.held.setze(rechts, "LEFT")
	var k: Kamera = spiel.kamera
	k.nah = true
	k.zoom = Kamera.NAH * (float(OS.get_environment("ZOOM")) if OS.get_environment("ZOOM") != "" else 1.1)
	k.gieren_ziel = float(OS.get_environment("GIER")) if OS.get_environment("GIER") != "" else 0.0
	k.springe()
	_deck(OS.get_environment("TITEL"))
	for i in 20: await process_frame
	var xl: float = spiel.karte.kachel_pos(links).x
	var xr: float = spiel.karte.kachel_pos(rechts).x
	if bild != "":
		spiel.laufen_will = true
		for n in 36:
			spiel.held.richtung = Vector3(-1, 0, 0)
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(bild)
		print("FILMLAST Bild ", bild, " Bewegung ", spiel.held.anim.current_animation, " Takt ", snappedf(spiel.held.anim.speed_scale, 0.01), " Tempo ", snappedf(spiel.held.tempo_jetzt, 0.01))
		quit(0); return
	var titel := OS.get_environment("TITEL")
	var erst_rennen := OS.get_environment("ERST") != "gehen"
	print("FILMLAST Start Bild ", Engine.get_frames_drawn())
	for teil in 2 * (int(OS.get_environment("RUNDEN")) if OS.get_environment("RUNDEN") != "" else 1):
		var rennen := erst_rennen == (teil % 2 == 0)
		schild.text = "%s\n%s" % [titel, "Rennen" if rennen else "Gehen"]
		await _gehe(spiel, xl if teil % 2 == 0 else xr, rennen, 4.5)
		for i in 12: await process_frame
	print("FILMLAST Ende Bild ", Engine.get_frames_drawn())
	if kl: for z in kl.protokoll_zeilen(): print("KLANG ", z)
	quit(0)
