extends SceneTree
# Ladeblenden (Bello 26.12., Fund im Bestand: kein Test für Dateien und Abdeckung): jedes Bild, das daten/ladebild.json nennt,
# liegt als lesbares Bild unter daten/ladebild/ (bei "tag" auch „<name>_tag“), jede betretbare Karte aus daten/karten.json hat
# mindestens ein Motiv, kein Ort der Tabelle ohne Karte, keine Bilddatei ohne Eintrag. Fehlt ein Bild, zeigt das Spiel ohne
# Meldung nur Schwarz (ladebild.gd vorlade).
# Aufruf: im Ordner godot mit -s res://tests/ladebild_bestand.gd

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if ist != soll:
		fehler += 1
		print("FEHLER ", was, ": ", ist, " statt ", soll)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var orte: Dictionary = Ladebild.daten().get("orte", {})
	var karten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json")).get("karten", {})
	pruefe("Karten gelesen", karten.is_empty(), false)
	for k in karten:
		pruefe("Karte %s hat ein Motiv" % k, (orte.get(k, []) as Array).is_empty(), false)
	var soll := {}
	for o in orte:
		pruefe("Ort %s ist eine Karte" % o, karten.has(o), true)
		for a in orte[o]:
			var namen := [String(a["name"])]
			if bool(a.get("tag", false)):
				namen.append(String(a["name"]) + "_tag")
			pruefe("Kachel von %s" % a["name"], a.get("kachel") is Array and (a["kachel"] as Array).size() == 2, true)
			for n in namen:
				pruefe("Name %s nur einmal" % n, soll.has(n), false)
				soll[n] = true
				var pfad: String = Ladebild.BILDER + n + ".bild"
				pruefe("Datei " + pfad, FileAccess.file_exists(pfad), true)
				var img := Image.new()
				var b := FileAccess.get_file_as_bytes(pfad)
				pruefe("Bild lesbar " + n, img.load_jpg_from_buffer(b) == OK or img.load_png_from_buffer(b) == OK, true)
	for f in DirAccess.get_files_at(Ladebild.BILDER):
		if f.ends_with(".bild"):
			pruefe("Datei %s steht in der Tabelle" % f, soll.has(f.trim_suffix(".bild")), true)
	print("LADEBILDBESTAND %d Fehler, %d Bilder in %d Orten" % [fehler, soll.size(), orte.size()])
	quit(1 if fehler else 0)
