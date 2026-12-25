# 348.12f/348.12i: jede gekaufte Datei aus kampf/daten/kauf.txt und daten/kauf.txt liegt verschlüsselt („BKV1“) und wird mit dem
# Schlüssel des Laufs (schluessel.gd) wieder lesbar, wie figur.gd lade_bin sie lädt: Modelle und Bewegungen als glTF-Binärmodell
# („glTF“ am Anfang), Reliefbilder (daten/relief/*.bild) als JPEG.
# Stuttgart 25.12. (348.12i B, Chef 26.10.: Kaufmodelle nur verschlüsselt): auch daten/kauf.txt, und jedes Reliefbild, das nicht aus
# einer CC0-Quelle stammt (relief.json „frei“), muss in daten/kauf.txt stehen; vorher lagen diese Bilder offen im Bau.
# Run: godot --headless --path godot -s res://tests/kauf_entschluesseln.gd   (exit code 0 = alle lesbar)
extends SceneTree

const Figur = preload("res://kampf/figur.gd")


func _init() -> void:
	var fehler := 0
	var n := 0
	var zeilen := {}
	for liste in ["res://kampf/daten/kauf.txt", "res://daten/kauf.txt"]:
		if not FileAccess.file_exists(liste):
			print("%s fehlt" % liste)
			quit(1)
			return
		for zeile in FileAccess.get_file_as_string(liste).split("\n", false):
			var z := zeile.strip_edges()
			if z == "" or zeilen.has(z): continue
			zeilen[z] = true
			var p := "res://" + z
			n += 1
			var roh := FileAccess.get_file_as_bytes(p)
			var b := Figur.lade_bin(p)
			var verschl := roh.size() >= 4 and roh.slice(0, 4).get_string_from_ascii() == "BKV1"
			var bild := z.begins_with("daten/relief/")
			var lesbar := b.size() >= 4 and ((b[0] == 0xff and b[1] == 0xd8) if bild else b.slice(0, 4).get_string_from_ascii() == "glTF")
			if not (verschl and lesbar):
				fehler += 1
				print("FEHLER %s: verschlüsselt %s, entschlüsselt %s %s" % [p, verschl, "JPEG" if bild else "glTF", lesbar])
	# Reliefbilder aus Kaufpaketen: keines darf an der Liste vorbei im Bau liegen
	var relief: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/relief.json"))
	var bilder := 0
	for name in relief["quellen"]:
		var q := String(relief["quellen"][name])
		var frei := false
		for f in relief["frei"]:
			if q.begins_with(String(f)): frei = true
		var z := "daten/relief/%s.bild" % name
		if frei or not FileAccess.file_exists("res://" + z): continue
		bilder += 1
		if not zeilen.has(z):
			fehler += 1
			print("FEHLER %s: Reliefbild aus einem Kaufpaket steht nicht in daten/kauf.txt" % z)
	print("Kaufdateien: %d, verschlüsselt und lesbar %d; Reliefbilder aus Kaufpaketen: %d" % [n, n - fehler, bilder])
	quit(1 if fehler > 0 or n == 0 else 0)
