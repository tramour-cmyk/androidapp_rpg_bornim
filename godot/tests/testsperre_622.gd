extends SceneTree
# 622 (Release-Bau, Release-Plan Kapitel 1 Block D): im Release-Bau gibt es keinen Testmodus (Testmodus.gesperrt).
# Prüft ohne Bild: (a) am Rechner und im Testbuild (Debug) ist nichts gesperrt, siebenmal Tippen schaltet wie bisher und das Menü
# zeigt den Reiter „Test“; (b) gesperrt liest lade() test.cfg nicht, siebenmal Tippen schaltet und schreibt nichts, ist_an() bleibt
# falsch, auch wenn „an“ direkt gesetzt ist, und das Menü hat den Reiter „Test“ nicht.
# Aufruf: im Ordner godot mit -s res://tests/testsperre_622.gd -> „TESTSPERRE622 0 Fehler“ (Exit 0)

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER 622: ", was)

func _initialize() -> void: _lauf.call_deferred()

## siebenmal (Testmodus.TIPPEN) auf das Firmenzeichen
func tippe(hm: Hauptmenue) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	for i in Testmodus.TIPPEN: hm._geheim(e)

func in_datei() -> bool:
	var c := ConfigFile.new()
	c.load(Testmodus.DATEI)
	return bool(c.get_value("test", "an", false))

## Zahl der Reiter in der Leiste des Menüs
func reiter(m: Menue) -> int:
	m.baue()
	return m.leiste.get_child_count()

func _lauf() -> void:
	Sprache.lade()
	# Stand des Rechners merken (wie schnellstart_1020): test.cfg und die Schalter stehen am Ende wie vorher
	var gab_datei := FileAccess.file_exists(Testmodus.DATEI)
	var vorher := FileAccess.get_file_as_string(Testmodus.DATEI) if gab_datei else ""
	var war_an := Testmodus.an
	var war_geladen := Testmodus.geladen
	var war_gesperrt := Testmodus.gesperrt

	# (a) Maß ist die Exportvorlage: am Rechner und im Testbuild (Debug) nicht gesperrt
	pruefe(Testmodus.gesperrt == (not OS.is_debug_build()), "Sperre folgt nicht der Exportvorlage")
	pruefe(not Testmodus.gesperrt, "am Rechner (Debug) gesperrt")
	Testmodus.gesperrt = false
	Testmodus.geladen = true
	Testmodus.an = false
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	await process_frame
	tippe(hm)
	pruefe(Testmodus.an and Testmodus.ist_an() and in_datei(), "Debug: siebenmal Tippen schaltet den Testmodus nicht an")
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Mira", "Elf", "Zauberlehrling", z.neue_uid)
	var m := Menue.new(hw, z)
	root.add_child(m)
	await process_frame
	var mit := reiter(m)
	tippe(hm)
	pruefe(not Testmodus.an and not in_datei(), "Debug: siebenmal Tippen schaltet den Testmodus nicht aus")
	var ohne := reiter(m)
	pruefe(mit == ohne + 1, "Debug: Menü mit Testmodus hat nicht genau einen Reiter mehr (%d, %d)" % [mit, ohne])

	# (b) gesperrt wie im Release-Bau; in test.cfg steht „an“ (etwa von einem Testbuild vorher)
	var c := ConfigFile.new()
	c.load(Testmodus.DATEI)
	c.set_value("test", "an", true)
	c.save(Testmodus.DATEI)
	Testmodus.gesperrt = true
	Testmodus.geladen = false
	Testmodus.an = false
	pruefe(not Testmodus.ist_an() and not Testmodus.an, "gesperrt: lade() liest test.cfg")
	pruefe(reiter(m) == ohne, "gesperrt: Menü zeigt den Reiter „Test“ (%d statt %d)" % [reiter(m), ohne])
	c.set_value("test", "an", false)
	c.save(Testmodus.DATEI)
	tippe(hm)
	pruefe(not Testmodus.an and not in_datei(), "gesperrt: siebenmal Tippen schaltet oder schreibt")
	Testmodus.umschalten()
	pruefe(not Testmodus.an and not in_datei(), "gesperrt: umschalten() schaltet oder schreibt")
	Testmodus.an = true   # wie spiel.gd pruefliste_bild
	pruefe(not Testmodus.ist_an(), "gesperrt: ist_an() wahr, wenn „an“ direkt gesetzt ist")
	pruefe(reiter(m) == ohne, "gesperrt: Menü zeigt den Reiter „Test“ bei direkt gesetztem „an“")

	# zurück auf den Stand des Rechners
	Testmodus.gesperrt = war_gesperrt
	Testmodus.an = war_an
	Testmodus.geladen = war_geladen
	if gab_datei:
		var f := FileAccess.open(Testmodus.DATEI, FileAccess.WRITE)
		f.store_string(vorher)
		f.close()
	else:
		DirAccess.remove_absolute(Testmodus.DATEI)
	hm.queue_free()
	m.queue_free()
	for i in 2: await process_frame
	# Modelle vor dem Ende freigeben wie in wischen_571, sonst Absturz beim Beenden (Exit 139)
	ModellSpeicher.leeren()
	for hs in HeldFigur.haare_szenen.values():
		if is_instance_valid(hs): hs.free()
	HeldFigur.haare_szenen.clear()
	if is_instance_valid(HeldFigur.bew_sk):
		HeldFigur.bew_sk.free()
		HeldFigur.bew_sk = null
	print("TESTSPERRE622 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
