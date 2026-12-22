extends SceneTree
# 4.9 (Englisch durchgehend; Auftrag Fulda 22.12., Bestand Chemnitz Teil D, Fund F8): jeder Text in den Textdateien unter
# res://daten (alle .json, auch die im Bau erzeugten Kataloge gegenstaende.json und figuren.json) hat eine englische Fassung.
# Geprüft wird jedes Paar {"de": …, "en": …} und jedes Feld „…_de“ mit seinem „…_en“: Englisch da, nicht leer, bei Listen gleich
# lang, ohne deutsche Buchstaben (ä ö ü ß). Gleiche Fassungen (Eigennamen wie „Bornim“, „Goblin“) sind erlaubt. Felder mit „_“
# vorn sind Anmerkungen und zählen nicht. Ohne diesen Test fiele ein neuer Text ohne „en“ still auf Deutsch zurück (sprache.gd).
# Offene Stellen im Code (keine Textdatei) stehen in OFFEN mit Grund; der Test nennt sie und meldet, wenn eine erledigt ist.
# Ohne Bild. Exit = Fehler; letzte Zeile „ENGLISCH49 …“. Aufruf: im Ordner godot  godot --headless --path . -s res://tests/englisch_49.gd

const ORDNER := "res://daten"
const DEUTSCH := ["ä", "ö", "ü", "ß", "Ä", "Ö", "Ü"]
# Datei, Wort darin, Grund. Wort weg heißt: Stelle erledigt, Zeile hier streichen.
const OFFEN := [
	["res://skripte/menue.gd", "Prozessorkerne: ", "Geräteangaben im Systemmenü nur deutsch; offene Frage 14 an den Chef (Bericht Chemnitz 22.12.)"],
	["res://skripte/messung.gd", "Bilder je Sekunde: ", "Messwerte unter den Geräteangaben nur deutsch; offene Frage 14 an den Chef"],
]

var fehler := 0
var paare := 0
var felder := 0
var dateien := 0
var leise := false   # Selbstprobe ohne Ausgabe


func pruefe(was: String, gut: bool) -> void:
	if not gut: fehler += 1
	print(("ok     " if gut else "FALSCH ") + was)


func _initialize() -> void:
	# Selbstprobe: die Prüfung erkennt fehlendes, leeres und deutsches Englisch, kurze Listen und Felder ohne „_en“
	var schlecht := [{"de": "Haus"}, {"de": "Haus", "en": ""}, {"de": "Söldner", "en": "Söldner"}, {"de": ["a", "b"], "en": ["a"]},
		{"name_de": "Haus"}]
	for s in schlecht:
		var f0 := fehler
		leise = true
		_geh(s, "Selbstprobe", "")
		leise = false
		var erkannt := fehler > f0
		fehler = f0
		pruefe("Selbstprobe erkennt %s" % JSON.stringify(s), erkannt)
	paare = 0
	felder = 0
	for k in ["gegenstaende.json", "figuren.json"]:   # im Bau erzeugt („Karten und Texte“), müssen mitgeprüft werden
		pruefe("Katalog %s da" % k, FileAccess.file_exists(ORDNER.path_join(k)))
	for f in _json_dateien(ORDNER):
		var d = JSON.parse_string(FileAccess.get_file_as_string(f))
		if d == null:
			continue   # keine JSON-Daten (z. B. leer); Lesefehler prüfen andere Tests
		var vorher := fehler
		var p0 := paare
		var f0 := felder
		_geh(d, f, "")
		if paare > p0 or felder > f0:
			dateien += 1
			pruefe("%s: %d Paare, %d Felder, alle mit Englisch" % [f, paare - p0, felder - f0], fehler == vorher)
	pruefe("Textdateien gefunden (%d)" % dateien, dateien > 0)
	for o in OFFEN:
		var da: bool = FileAccess.get_file_as_string(o[0]).contains(o[1])
		if da:
			print("offen  %s „%s“: %s" % [o[0], o[1], o[2]])
		pruefe("offene Stelle %s noch da (sonst aus OFFEN streichen)" % o[0], da)
	print("ENGLISCH49 %d Dateien, %d Paare, %d Felder, %d Fehler" % [dateien, paare, felder, fehler])
	quit(fehler)


func _json_dateien(pfad: String) -> Array:
	var aus := []
	var d := DirAccess.open(pfad)
	if d == null:
		return aus
	for f in d.get_files():
		if f.ends_with(".json"):
			aus.append(pfad.path_join(f))
	for u in d.get_directories():
		aus.append_array(_json_dateien(pfad.path_join(u)))
	return aus


func _englisch_gut(en, wo: String) -> bool:
	if not (en is String) or String(en).strip_edges() == "":
		if not leise: print("FALSCH %s: Englisch fehlt oder ist leer" % wo)
		return false
	for z in DEUTSCH:
		if String(en).contains(z):
			if not leise: print("FALSCH %s: deutscher Buchstabe im Englischen: %s" % [wo, en])
			return false
	return true


func _geh(x, datei: String, pfad: String) -> void:
	if x is Dictionary:
		if x.has("de"):
			paare += 1
			var wo := "%s %s" % [datei, pfad]
			var de = x["de"]
			var en = x.get("en")
			if de is Array:
				if not (en is Array) or (en as Array).size() != (de as Array).size():
					fehler += 1
					if not leise: print("FALSCH %s: Liste Englisch fehlt oder ist anders lang" % wo)
				else:
					for e in en:
						if not _englisch_gut(e, wo): fehler += 1
			elif not _englisch_gut(en, wo):
				fehler += 1
		for k in x:
			var s := String(k)
			if s.begins_with("_"):
				continue
			if s.ends_with("_de"):
				felder += 1
				if not _englisch_gut(x.get(s.trim_suffix("_de") + "_en"), "%s %s.%s" % [datei, pfad, s]): fehler += 1
			_geh(x[k], datei, pfad + "." + s)
	elif x is Array:
		for i in (x as Array).size():
			_geh(x[i], datei, "%s[%d]" % [pfad, i])
