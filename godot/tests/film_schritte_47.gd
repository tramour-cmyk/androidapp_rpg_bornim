extends SceneTree
# 4.7 Schritte je Untergrund (Chef 08.12., 09:32 über Sokrates: Probe im Wald, Abnahme am Film): der Held geht im Wald Zeile 25
# von Gras über den Weg ins hohe Gras und rennt zurück, erst mit den alten Schritten (Gras, Erde), dann mit den neuen (Waldboden,
# hohes Gras; daten/klang/schritte.json). Oben steht, was gerade klingt.
# Aufruf im Ordner godot (Film mit Ton):
#   ORT=forest xvfb-run -a godot --path . --resolution 540x1170 --fixed-fps 30 --write-movie x.avi -s res://tests/film_schritte_47.gd -- --film-schritte
# MESS=1 (ohne --write-movie, ohne --fixed-fps): ein Gang mit dem Stand im Baum, Bilder je Sekunde (Zeile BILDRATE47)

var KlangS = load("res://klang/klang.gd")   # ohne Typ: MESS misst auch den Stand vor 4.7 (ohne schritt_tabelle)
# je Ort: Karte, Start, Ziel (Kachel), Blick
const ORTE := {"forest": {"start": Vector2i(12, 25), "ziel": Vector2i(2, 25)}}
# die Zuordnung vor 4.7 (klang.gd bis 08.12.), nur für den Vergleich im Film
const ALT := {"art": {"FOREST": {"*": "step_grass", "PATH": "step_earth", "CAVE_ENTRANCE": "step_earth", "BRIDGE": "step_wood"}}}

var schild: Label
var MESS := OS.get_environment("MESS") != ""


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


func _ohne_knoepfe(spiel) -> void:
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false


## geht (oder rennt) bis zur Kachel x, höchstens s Sekunden; zählt Bilder und Zeit für die Bildrate
func _gehe(spiel, nach_x: int, rennen: bool, s: float, zaehl: Array) -> void:
	var richtung := Vector3(-1, 0, 0) if spiel.karte.pos_kachel(spiel.held.position).x > nach_x else Vector3(1, 0, 0)
	spiel.laufen_will = rennen
	var t0 := Time.get_ticks_usec()
	var n := 0
	while n < int(s * 30.0):
		spiel.held.richtung = richtung
		await process_frame
		n += 1
		if (spiel.karte.pos_kachel(spiel.held.position).x - nach_x) * int(-richtung.x) <= 0:
			break
	spiel.held.richtung = Vector3.ZERO
	spiel.laufen_will = false
	zaehl[0] += n
	zaehl[1] += float(Time.get_ticks_usec() - t0) / 1e6
	for i in 15:
		await process_frame


func _lauf() -> void:
	var ort := OS.get_environment("ORT") if OS.get_environment("ORT") != "" else "forest"
	var o: Dictionary = ORTE[ort]
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5:
		await process_frame
	_deck()
	var neu: Dictionary = {} if MESS else KlangS.call("schritt_tabelle").duplicate(true)
	var zaehl := [0, 0.0]
	for teil in (["neu"] if MESS else ["alt", "neu"]):
		if not MESS:
			KlangS.set("schritte", neu.duplicate(true))
			if teil == "alt":
				KlangS.get("schritte")["art"]["FOREST"] = ALT["art"]["FOREST"]
		spiel.zustand.minuten = 600
		spiel.betrete(ort, o["start"], "LEFT")
		# erst gehen, wenn die Ortsblende fort ist (sonst schweigen die Schritte, klang.gd schleier_pegel)
		var kl = root.get_node_or_null("Klang")
		for i in 150:
			await process_frame
			if i > 20 and (kl == null or kl.schleier_pegel() >= 1.0):
				break
		_ohne_knoepfe(spiel)
		spiel.kamera.gieren_ziel = Kamera.NORD
		var wort := "vorher: Gras, Weg = Erde" if teil == "alt" else "neu: Gras und Weg = Waldboden, hohes Gras"
		schild.text = "4.7 Schritte im Wald, %s\nGehen: Gras → Weg → Gras → hohes Gras" % wort
		await _gehe(spiel, o["ziel"].x, false, 9.0, zaehl)
		schild.text = "4.7 Schritte im Wald, %s\nRennen zurück: hohes Gras → Gras → Weg" % wort
		await _gehe(spiel, o["start"].x, true, 6.0, zaehl)
	if MESS:
		print("BILDRATE47 %s %d Bilder in %.1f s = %.1f Bilder je s" % [ort, zaehl[0], zaehl[1], zaehl[0] / maxf(0.001, zaehl[1])])
	var kl = root.get_node_or_null("Klang")
	if kl: for z in kl.protokoll_zeilen(): print("KLANG ", z)
	quit(0)
