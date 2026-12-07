extends SceneTree
# 4.3 Leute am Markt (Chef 07.12.): Film je Taetigkeit, bis 15 s. Teil 1 Spielkamera in Handygroesse, Held steht auf dem Platz;
# Teil 2 nah von der Seite, ohne Held und Knoepfe. TAETIG=stand (Bram am Obststand, 10 Uhr). Oben FILM_TEXT.
# Aufruf im Ordner godot: TAETIG=stand FILM_TEXT="neu" godot --path . --resolution 540x1170 --fixed-fps 30 --write-movie x.avi
#   -s res://tests/film_markt_leute.gd -- --film-markt
# STAND=<ordner>: statt Film je Sekunde ein Bild (zum Selbstansehen)

# je Taetigkeit: Uhrzeit (Minuten), Kachel des Helden, Blick, Kamera nah (Gieren Grad, Bildbreite m), Mitte der Naehe
const TEILE := {"stand": {"uhr": 600, "held": Vector2i(14, 14), "blick": "UP", "gieren": 160.0, "zoom": 4.0, "mitte": Vector2i(14, 10)}}

var schild: Label
var STAND := OS.get_environment("STAND")


func _initialize() -> void:
	_lauf.call_deferred()


func _deck() -> void:
	var deck := CanvasLayer.new()
	deck.layer = 100
	var band := ColorRect.new()
	band.color = Color(0, 0, 0, 0.7)
	band.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	band.offset_top = 32.0
	band.offset_bottom = 120.0
	deck.add_child(band)
	schild = Label.new()
	schild.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	schild.offset_top = 40.0
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	schild.add_theme_font_size_override("font_size", 26)
	deck.add_child(schild)
	root.add_child(deck)


func _warte(s: float) -> void:
	for i in int(s * 30.0):
		await process_frame
		if STAND != "" and Engine.get_process_frames() % 30 == 0:
			root.get_texture().get_image().save_png("%s/b%05d.png" % [STAND, Engine.get_process_frames()])
			for l in root.find_children("Leute_*", "", true, false):
				if l.get("taetig_name") != "": print("TAETIG %d %s %s %s %s" % [Engine.get_process_frames(), l.name, l.kachel, l.anim.current_animation if l.anim else "", l.rotation.y])


func _lauf() -> void:
	var t: Dictionary = TEILE[OS.get_environment("TAETIG") if OS.get_environment("TAETIG") != "" else "stand"]
	if STAND != "": DirAccess.make_dir_recursive_absolute(STAND)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5:
		await process_frame
	spiel.zustand.minuten = int(t["uhr"])
	spiel.betrete("village", t["held"], t["blick"])
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var licht: float = 1.0 - spiel.tageslicht(int(t["uhr"]))
	spiel.licht.ziel = licht
	spiel.licht.stelle(licht)
	_deck()
	schild.text = OS.get_environment("FILM_TEXT") + "\nSpielkamera"
	await _warte(7.0)
	spiel.betrete("village", t["mitte"], "DOWN")
	for c in spiel.find_children("*", "CanvasLayer", true, false):
		if c.layer != 100: c.visible = false
	spiel.held.visible = false
	spiel.kamera.gieren_ziel = float(t["gieren"])
	spiel.kamera.zoom = float(t["zoom"])
	spiel.kamera.springe()
	schild.text = OS.get_environment("FILM_TEXT") + "\nnah von der Seite"
	await _warte(8.0)
	quit(0)
