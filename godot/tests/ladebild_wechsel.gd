extends SceneTree
# Ladebild beim Gebietswechsel zu Fuß (Chef 26.12. auf „Sollen beim Wechsel zu Fuß in ein anderes Gebiet die Ladebilder gezeigt
# werden, während Haustüren im Dorf schwarz bleiben, ja oder nein?“: „Ja, dann Haustüren nicht.“).
# (1) Daten: jeder offene Ausgang aus daten/karten.json in einen anderen Ort ist entweder Haustür oder Gebietswechsel
#     (Ortsblende.haustuer, Liste blende.dorf). Gegenprobe an einer zweiten Quelle: Haustür ist genau der Wechsel, an dem ein Raum
#     (karten.json art INTERIOR) beteiligt ist. Für jeden Gebietswechsel gibt es zur Ankunftskachel bei Tag und bei Nacht ein
#     Ladebild, und die Datei ist da (Ladebild.namen).
# (2) Lauf ohne Bildschirm: der Held geht aus dem Dorf in die Schenke und zurück (keine Ladeblende verlangt), dann aus dem
#     Flüsterwald in den Tiefen Wald (Ladeblende für das Ziel und die Ankunftskachel verlangt, spiel.ladeblende_fuer).
# Zeile „LADEWECHSEL n Fehler, …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless -s res://tests/ladebild_wechsel.gd

const PLATZ := 4
var fehler := 0


func _initialize() -> void: _lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	if not ok:
		print("FEHLER ", was)
		fehler += 1


func _lauf() -> void:
	var karten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]
	var tabelle: Dictionary = Ladebild.daten()
	var tueren := 0
	var gebiete := 0
	for von: String in karten:
		for a: Dictionary in karten[von].get("ausgaenge", []):
			var nach := String(a["ziel"]["karte"])
			if nach == von or bool(a.get("verschlossen", false)):
				continue
			var raum: bool = String(karten[von]["art"]) == "INTERIOR" or String(karten[nach]["art"]) == "INTERIOR"
			var tuer: bool = Ortsblende.haustuer(von, nach)
			_pruef(tuer == raum, "%s -> %s: Haustür %s, aber Raum beteiligt %s" % [von, nach, str(tuer), str(raum)])
			if tuer:
				tueren += 1
				_pruef(Ortsblende.art_fuer(von, nach, false) == "BLINK", "%s -> %s: Haustür ist nicht BLINK" % [von, nach])
				continue
			gebiete += 1
			_pruef(Ortsblende.art_fuer(von, nach, false, []) == "FULL", "%s -> %s: Gebietswechsel ohne Name und Satz" % [von, nach])
			var kachel := Vector2i(int(a["ziel"]["x"]), int(a["ziel"]["y"]))
			for tag: bool in [true, false]:
				var namen: Array = Ladebild.namen(tabelle.get("orte", {}).get(nach, []), kachel, tag, float(tabelle.get("teilort_spanne", 3)))
				_pruef(not namen.is_empty(), "%s -> %s %s: kein Ladebild zur Ankunftskachel %s" % [von, nach, "Tag" if tag else "Nacht", str(kachel)])
				for n: String in namen:
					_pruef(FileAccess.file_exists(Ladebild.BILDER + n + ".bild"), "%s -> %s: Bild %s fehlt" % [von, nach, n])
	_pruef(tueren > 0 and gebiete > 0, "Daten: %d Haustüren, %d Gebietswechsel" % [tueren, gebiete])
	# (2) Lauf
	var z := Zustand.new()
	z.setze(Geschichte.INTRO_DONE)
	z.minuten = 10 * 60
	var hw := BrsHeld.neu()
	hw.voll()
	Spielstand.platz = PLATZ
	Spielstand.speichere(z, hw, {"karte": "village", "x": 6, "y": 6, "blick": "UP"})
	Hauptmenue.vorspann_gezeigt = true
	var spiel: Variant = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 20: await process_frame
	spiel.starte({"platz": PLATZ, "laden": true})
	for i in 120: await process_frame
	spiel.ladeblende_fuer.clear()
	var hinein: Dictionary = karten["village"]["ausgaenge"].filter(func(a: Dictionary) -> bool: return String(a["ziel"]["karte"]) == "inn")[0]
	await spiel.geh_hinaus(spiel.karte.ausgang(Vector2i(int(hinein["x"]), int(hinein["y"]))))
	_pruef(spiel.karte.id == "inn" and spiel.ladeblende_fuer.is_empty(), "Haustür hinein: Ort %s, Ladeblenden %s" % [spiel.karte.id, str(spiel.ladeblende_fuer)])
	var hinaus: Dictionary = karten["inn"]["ausgaenge"][0]
	await spiel.geh_hinaus(spiel.karte.ausgang(Vector2i(int(hinaus["x"]), int(hinaus["y"]))))
	_pruef(spiel.karte.id == "village" and spiel.ladeblende_fuer.is_empty(), "Haustür hinaus: Ort %s, Ladeblenden %s" % [spiel.karte.id, str(spiel.ladeblende_fuer)])
	var weg: Dictionary = karten["forest"]["ausgaenge"].filter(func(a: Dictionary) -> bool: return String(a["ziel"]["karte"]) == "deep_forest")[0]
	spiel.betrete("forest", Vector2i(int(weg["x"]) - 1, int(weg["y"])), "RIGHT")
	for i in 30: await process_frame
	await spiel.geh_hinaus(spiel.karte.ausgang(Vector2i(int(weg["x"]), int(weg["y"]))))
	var soll: Array = [["deep_forest", Vector2i(int(weg["ziel"]["x"]), int(weg["ziel"]["y"]))]]
	_pruef(spiel.karte.id == "deep_forest" and spiel.ladeblende_fuer == soll, "Gebietswechsel: Ort %s, Ladeblenden %s statt %s" % [spiel.karte.id, str(spiel.ladeblende_fuer), str(soll)])
	Spielstand.loesche(PLATZ)
	print("LADEWECHSEL %d Fehler, %d Haustüren, %d Gebietswechsel in den Daten" % [fehler, tueren, gebiete])
	quit(1 if fehler > 0 else 0)
