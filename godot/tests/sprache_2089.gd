extends SceneTree
# 2089 (Fund Prüfer und Sokrates 29.11., 16:30: im Dorffilm 458.3 stand am Schlagbaum Englisch): ein Testlauf (-s-Skript oder
# --write-movie) ist deutsch, auch ohne Argument, mit englisch gespeicherter Wahl und englischem Gerät; nur --sprache=en macht ihn
# englisch. Auf dem Handy (kein -s, kein Film) wie bisher: gespeicherte Wahl, sonst Gerätesprache (390). Ohne Bild. Exit = Fehler.
# Aufruf: im Ordner godot  LANG=en_US.UTF-8 godot --headless --path . -s res://tests/sprache_2089.gd [-- --sprache=en]

var fehler := 0


func pruefe(was: String, gut: bool) -> void:
	if not gut: fehler += 1
	print(("ok     " if gut else "FALSCH ") + was)


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var en := OS.get_cmdline_user_args().has("--sprache=en")
	var soll := "en" if en else "de"
	# gespeicherte Wahl Englisch; die echte Datei sichern und danach zurücklegen
	var alt := FileAccess.get_file_as_bytes(Sprache.DATEI) if FileAccess.file_exists(Sprache.DATEI) else PackedByteArray()
	var c := ConfigFile.new()
	c.set_value("spiel", "sprache", "en")
	c.save(Sprache.DATEI)
	Sprache.lang = ""
	print("Gerät %s, gespeichert en, Argumente %s" % [OS.get_locale_language(), OS.get_cmdline_user_args()])

	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 3: await process_frame
	print("Sprache.aktiv() = %s" % Sprache.aktiv())
	pruefe("Sprache.aktiv() == \"%s\"" % soll, Sprache.aktiv() == soll)
	var text := Sprache.t(Geschichte.schlagbaum(spiel.zustand))
	print("Geschichte.schlagbaum: %s" % text)
	pruefe("Schlagbaumtext %s" % soll, text == String(Geschichte.BARRIER_DOWN[soll]))
	for i in 3:   # alle drei Fassungen (504.1 Varianten), wie sie im Kasten stehen
		var z: Array = spiel.zeilen(spiel.variiere([{"text": Geschichte.schlagbaum(spiel.zustand)}]))
		var s := String(z[0]["text"])
		var bekannt: bool = s == String(Geschichte.BARRIER_DOWN[soll])
		for v in Varianten.V["504.schlagbaum"]["v"]: bekannt = bekannt or s == String(v[0][0 if soll == "de" else 1])
		pruefe("Kasten %s: %s" % [soll, s], bekannt)

	# Handy: kein -s, kein Film; Wahl wie bisher (gespeichert, sonst Gerät)
	var S: GDScript = load("res://skripte/sprache.gd")
	if not S.get_script_method_list().any(func(m): return m["name"] == "waehle"):
		pruefe("Sprache.waehle fehlt (vor 2089)", false)
	else:
		var handy := PackedStringArray(["--main-pack", "x.pck"])
		var leer := PackedStringArray()
		pruefe("Handy: gespeichert en, Gerät de -> en", S.call("waehle", "en", "de", handy, leer, "") == "en")
		pruefe("Handy: gespeichert de, Gerät en -> de", S.call("waehle", "de", "en", handy, leer, "") == "de")
		pruefe("Handy: nichts gespeichert, Gerät de -> de", S.call("waehle", "", "de", handy, leer, "") == "de")
		pruefe("Handy: nichts gespeichert, Gerät en -> en", S.call("waehle", "", "en", handy, leer, "") == "en")
		pruefe("Handy: nichts gespeichert, Gerät fr -> en", S.call("waehle", "", "fr", handy, leer, "") == "en")
		pruefe("Test -s: gespeichert en, Gerät en -> de", S.call("waehle", "en", "en", PackedStringArray(["-s", "res://t.gd"]), leer, "") == "de")
		pruefe("Test --script -> de", S.call("waehle", "en", "en", PackedStringArray(["--script", "res://t.gd"]), leer, "") == "de")
		pruefe("Film -> de", S.call("waehle", "en", "en", PackedStringArray(["--write-movie", "/tmp/f.avi"]), leer, "/tmp/f.avi") == "de")
		pruefe("Test mit --sprache=en -> en", S.call("waehle", "de", "de", PackedStringArray(["-s", "res://t.gd"]), PackedStringArray(["--sprache=en"]), "") == "en")

	if alt.is_empty(): DirAccess.remove_absolute(ProjectSettings.globalize_path(Sprache.DATEI))
	else:
		var f := FileAccess.open(Sprache.DATEI, FileAccess.WRITE)
		f.store_buffer(alt)
		f.close()
	print("SPRACHE2089 %s %d Fehler" % [soll, fehler])
	quit(fehler)
