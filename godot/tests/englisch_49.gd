extends SceneTree
# 4.9 (Englisch durchgehend; Auftrag Fulda 22.12., Bestand Chemnitz Teil D, Fund F8): jeder Text in den Textdateien unter
# res://daten (alle .json, auch die im Bau erzeugten Kataloge gegenstaende.json und figuren.json) hat eine englische Fassung.
# Geprüft wird jedes Paar {"de": …, "en": …} und jedes Feld „…_de“ mit seinem „…_en“: Englisch da, nicht leer, bei Listen gleich
# lang, ohne deutsche Buchstaben (ä ö ü ß). Gleiche Fassungen (Eigennamen wie „Bornim“, „Goblin“) sind erlaubt. Felder mit „_“
# vorn sind Anmerkungen und zählen nicht. Ohne diesen Test fiele ein neuer Text ohne „en“ still auf Deutsch zurück (sprache.gd).
# Offene Stellen im Code (keine Textdatei) stehen in OFFEN mit Grund; der Test nennt sie und meldet, wenn eine erledigt ist.
# Nacht 22.12. (Fragen 2 bis 5, Chef „folgt der Empfehlung“): die alten englischen Namen aus docs/STORY-BRS-OBERFLAECHE.md:62-69
# („heute“-Spalte) und „fire flask“ stehen nirgends mehr in daten/, skripte/, regeln/; „Überragender“ (Güte heißt „Kostbarer“) auch
# nicht; der Heldenschirm (menue.gd) zeigt auf Englisch das englische Volksmerkmal (docs/STORY-BRS-ERSCHAFFUNG.md [954.1.volk.…]).
# Ohne Bild. Exit = Fehler; letzte Zeile „ENGLISCH49 …“. Aufruf: im Ordner godot  godot --headless --path . -s res://tests/englisch_49.gd

const ORDNER := "res://daten"
const DEUTSCH := ["ä", "ö", "ü", "ß", "Ä", "Ö", "Ü"]
# Datei, Wort darin, Grund. Wort weg heißt: Stelle erledigt, Zeile hier streichen.
const OFFEN := [
	["res://skripte/menue.gd", "Prozessorkerne: ", "Geräteangaben im Systemmenü nur deutsch; offene Frage 14 an den Chef (Bericht Chemnitz 22.12.)"],
	["res://skripte/messung.gd", "Bilder je Sekunde: ", "Messwerte unter den Geräteangaben nur deutsch; offene Frage 14 an den Chef"],
]

const ALT_NAMEN := ["Potion of Healing", "Potion of Greater Healing", "Potion of Superior Healing", "Alchemist's Fire",
	"Gauntlets of Ogre Power", "Cloak of Protection", "fire flask", "Überragender"]
const ALT_ORDNER := ["res://daten", "res://skripte", "res://regeln"]
# Die Schadensart Licht heißt englisch Sunfire (Chef 28.12.: „nimm halt Sunfire Damage“). Gesucht wird „Light“ nur dort, wo es die
# Schadensart nennt; echtes Licht (Fackel, „holy light“, „light armor“) bleibt frei.
const LICHT_ART := "(?i)\\blight damage|\\bfire (and|or) light\\b|\\bwater light\\b|\"light[,;] |[.] light[.;,]|\"Licht\"\\s*,\\s*(\"en\"\\s*:\\s*)?\"light\""
const LICHT_ORDNER := ["res://daten", "res://skripte", "res://regeln", "res://kampf"]
const LICHT_PROBE := {"Light damage": true, "fire and light keep it down": true, "Thrown. Light; harms": true, "\"en\": \"Light, undead only\"": true,
	"\"de\": \"Licht\",\n \"en\": \"Light\"": true, "[\"Licht\", \"light\"]": true, "holy water light;": true,
	"And if you have holy light: the undead burn": false, "You light the torch.": false, "\"de\": \"Hell\", \"en\": \"Light\"": false,
	"for light armor, robes": false, "fire and sunfire keep it down": false, "in image and motion, light and sound": false}

var fehler := 0
var paare := 0
var felder := 0
var dateien := 0
var leise := false   # Selbstprobe ohne Ausgabe


func pruefe(was: String, gut: bool) -> void:
	if not gut: fehler += 1
	print(("ok     " if gut else "FALSCH ") + was)


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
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
	# alte Namen (Fragen 2 bis 4)
	for o in ALT_ORDNER:
		for f in _dateien(o, [".json", ".gd"]):
			var text := FileAccess.get_file_as_string(f)
			for n in ALT_NAMEN:
				if text.containsn(n): pruefe("%s ohne alten Namen „%s“" % [f, n], false)
	# Schadensart Licht = Sunfire
	var licht := RegEx.create_from_string(LICHT_ART)
	for s in LICHT_PROBE:
		pruefe("Selbstprobe Schadensart %s" % JSON.stringify(s), (licht.search(s) != null) == LICHT_PROBE[s])
	for o in LICHT_ORDNER:
		for f in _dateien(o, [".json", ".gd"]):
			for t in licht.search_all(FileAccess.get_file_as_string(f)):
				pruefe("%s: Schadensart heißt noch „%s“ statt Sunfire" % [f, t.get_string().strip_edges()], false)
	# Volksmerkmal im Heldenschirm englisch (Frage 5)
	var alt_lang := Sprache.lang
	Sprache.lade()
	Sprache.lang = "en"   # nur im Speicher, keine Einstellung schreiben
	for volk in ErschaffungBrs.VOLK:
		var z := Zustand.new()
		var hw := BrsHeld.fuer_spiel("Mira", volk, "Wachsoldat", z.neue_uid)
		var de_name := hw.merkmal()
		var en_name := String(ErschaffungBrs.ERKLAER["volk"][volk]["en"]).get_slice(":", 0)
		var m := Menue.new(hw, z)
		root.add_child(m)
		await process_frame
		var t := " | ".join(PackedStringArray(m.find_children("*", "Label", true, false).map(func(l): return l.text)))
		pruefe("Heldenschirm %s englisch: „%s“ statt „%s“" % [volk, en_name, de_name], de_name != "" and t.contains(en_name) and not t.contains(de_name))
		m.queue_free()
		await process_frame
	Sprache.lang = alt_lang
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


func _dateien(pfad: String, endungen: Array) -> Array:
	var aus := []
	var d := DirAccess.open(pfad)
	if d == null:
		return aus
	for f in d.get_files():
		if endungen.any(func(e): return f.ends_with(e)):
			aus.append(pfad.path_join(f))
	for u in d.get_directories():
		aus.append_array(_dateien(pfad.path_join(u), endungen))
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
