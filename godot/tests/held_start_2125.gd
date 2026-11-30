extends SceneTree
# 2125 (Fund Jana 30.11., 11:44: „Person am Brunnen wirkt nackt“): Bildskripte und Filme (spiel.gd --bilder, film_staffel_4583,
# spielbild_1655 …) bauen das Spiel ohne starte(); held_werte() machte dann einen Helden ohne Startausrüstung, und seit 431h
# (ff327ff03a) zeigt ein leerer Platz den Leib. Im Spiel legt starte() die Startausrüstung an (werte.ausstatten).
# Prüft: (1) Spiel ohne starte(): der Held trägt die Startausrüstung seiner Herkunft (Oberkörper, Beine belegt);
# (2) Knoten der Figur am Brunnen (Kachel 16/17, wie bilder() vor leute.png; Leute des Dorfs tragen mit „modell“ immer die ganze
# Tracht, heldfigur.gd kleide);
# (3) mit Kaufmodellen: am Helden ist ein Teil des Oberkörpers zu sehen (sonst „ohne Modelle“).
# Aufruf: godot --headless --path godot -s res://tests/held_start_2125.gd   -> „HELDSTART2125 0 Fehler“, Ende 0/1

var falsch := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var hw: BrsHeld = spiel.held_werte()
	var start: Array = BrsHeld.welt().get("start", {}).get(hw.herkunft, [])
	print("Held %s, Plätze %s, Start %s" % [hw.herkunft, hw.ausruestung.keys(), start])
	pruefe(hw.ausruestung.has("CHEST"), "Held ohne starte(): Oberkörper leer")
	pruefe(hw.ausruestung.has("LEGS"), "Held ohne starte(): Beine leer")
	for p in hw.ausruestung:
		var b := String((hw.ausruestung[p] as Dictionary).get("base", ""))
		pruefe(b in start, "Platz %s: %s nicht aus der Startausrüstung" % [p, b])
	spiel.betrete("village", Vector2i(16, 17), "UP")
	for i in 3: await process_frame
	print("am Brunnen (Kachel 16/17): %s, Knoten %s" % [spiel.held.kachel, spiel.held.modell.name if spiel.held.modell else "-"])
	if spiel.held.modell and spiel.held.modell.has_meta("tracht"):
		var tr: Dictionary = HeldFigur.lade_info().get("trachten", {}).get(String(spiel.held.modell.get_meta("tracht", "")), {})
		var rumpf: Array = tr.get("teile", {}).get("CHEST", [])
		var sicht := 0
		for mi in spiel.held.modell.find_children("*", "MeshInstance3D", true, false):
			if String(mi.name) in rumpf and mi.visible: sicht += 1
		print("Oberkörper-Teile sichtbar: %d von %d" % [sicht, rumpf.size()])
		pruefe(rumpf.is_empty() or sicht > 0, "Held am Brunnen ohne Oberkörper-Teil (nackt)")
	else:
		print("HELDSTART2125 ohne Modelle: Figur nicht geprüft")
	print("HELDSTART2125 %d Fehler" % falsch)
	quit(1 if falsch else 0)
