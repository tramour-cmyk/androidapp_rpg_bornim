extends SceneTree
# 4.3 Leute am Markt (Chef 07.12.): Film je Taetigkeit, bis 15 s, mit Ton (Klaenge der Taetigkeit). Je Platz der Taetigkeit (Chef
# 21:0x: je Tag ein anderer) ein Tag: erst die Spielkamera (Standardansicht, Held auf dem Platz), dann nah auf die Person und einmal
# gedreht (Chef 20:4x: „kein Hinten und Vorne … Kamera frei drehen und zoomen“). Oben FILM_TEXT.
# Aufruf im Ordner godot: TAETIG=stand FILM_TEXT="neu" godot --path . --resolution 540x1170 --fixed-fps 30 --write-movie x.avi
#   -s res://tests/film_markt_leute.gd -- --film-markt
# STAND=<ordner>: dazu je Sekunde ein Bild (zum Selbstansehen); Zeilen TAETIG im Protokoll: Person, Kachel, Bewegung, Blick

# je Taetigkeit: Uhrzeit (Minuten), wer, Kachel des Helden; je Platz Sekunden Spielkamera, nah, Drehung nah (Grad)
const TEILE := {"stand": {"uhr": 600, "wer": "bram", "held": Vector2i(17, 14), "spiel_s": 1.5, "nah_s": 3.5, "drehung": 180.0},
	"reifen": {"uhr": 540, "wer": "pim", "held": Vector2i(19, 16), "spiel_s": 5.0, "nah_s": 10.0, "drehung": 120.0, "still": true},
	"brunnen": {"uhr": 990, "wer": "liska", "held": Vector2i(19, 17), "spiel_s": 4.0, "nah_s": 11.0, "drehung": 150.0, "still": true},
	"gwenna": {"uhr": 990, "wer": "gwenna", "held": Vector2i(19, 17), "spiel_s": 1.0, "nah_s": 14.0, "drehung": 90.0, "still": true}}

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
				if l.get("taetig_name") != "": print("TAETIG %d %s %s %s %.2f" % [Engine.get_process_frames(), l.name, l.kachel, l.anim.current_animation if l.anim else "", l.rotation.y])


func _person(id: String):
	for l in root.find_children("Leute_" + id, "", true, false): return l
	return null


func _ohne_knoepfe(spiel) -> void:
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false


func _lauf() -> void:
	var name := OS.get_environment("TAETIG") if OS.get_environment("TAETIG") != "" else "stand"
	var t: Dictionary = TEILE[name]
	if STAND != "": DirAccess.make_dir_recursive_absolute(STAND)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5:
		await process_frame
	_deck()
	var plaetze: Array = Karte.taetigkeiten.get(name, {}).get("plaetze", [{}])
	for i in plaetze.size():
		# den ersten Tag suchen, an dem die Person diesen Platz nimmt
		spiel.zustand.minuten = int(t["uhr"])
		spiel.betrete("village", t["held"], "UP")
		await process_frame
		var p = _person(String(t["wer"]))
		for tg in range(1, 60):
			spiel.zustand.tag = tg
			if p == null or p.platz_heute(name) == plaetze[i]: break
		spiel.betrete("village", t["held"], "UP")
		await process_frame   # die Leute des vorigen Betretens sind fort
		_ohne_knoepfe(spiel)
		var licht: float = 1.0 - spiel.tageslicht(int(t["uhr"]))
		spiel.licht.ziel = licht
		spiel.licht.stelle(licht)
		p = _person(String(t["wer"]))
		if p and not p.taetig.has("runde"): p.ruhe_bis = 1.0
		if t.get("still", false):   # der Held steht schon lange still (LANGWEILIG): sie machen weiter, statt herzuschauen
			for l in root.find_children("Leute_*", "", true, false):
				l.held_still_kachel = t["held"]
				l.held_still = 99.0   # im kurzen Film kommt der erste Einschub (mit Klang) nach 1 s statt nach 2–4 Schleifen
		var k: Array = plaetze[i].get("kachel", [])
		schild.text = OS.get_environment("FILM_TEXT") + "\nTag %d, Platz %d von %d %s: Spielkamera" % [spiel.zustand.tag, i + 1, plaetze.size(), k]
		await _warte(float(t["spiel_s"]))
		if p: spiel.kamera.ziel = p   # Pruefgegenstand mittig (Profil Figur)
		spiel.kamera.zoom = Kamera.NAH
		schild.text = OS.get_environment("FILM_TEXT") + "\nTag %d, Platz %d %s: nah" % [spiel.zustand.tag, i + 1, k]
		await _warte(float(t["nah_s"]) * 0.5)
		spiel.kamera.gieren_ziel = Kamera.NORD + float(t["drehung"])
		schild.text = OS.get_environment("FILM_TEXT") + "\nTag %d, Platz %d %s: nah, gedreht" % [spiel.zustand.tag, i + 1, k]
		await _warte(float(t["nah_s"]) * 0.5)
		spiel.kamera.gieren_ziel = Kamera.NORD
		var kl = root.get_node_or_null("Klang")
		if kl: for z in kl.protokoll_zeilen(): print("KLANG ", z)
	quit(0)
