extends SceneTree
# Chef 14.12., 18:05 („im Kampf … aus der Tasche den Trank nehme und einen Leuchtfunken aktiviere“): kurzer Film, Kampfort Wald bei
# Nacht, der Held trinkt den Leuchtfunken aus der Tasche (eine Kerbe), der Funke steigt auf und leuchtet. Etwa 2 s davor, 5 s danach.
# Aufruf: xvfb-run godot --path godot --resolution 540x1170 --fixed-fps 30 --write-movie <pfad.avi> -s res://tests/film_funke_trinken.gd

const Aufruf = preload("res://kampf/aufruf.gd")


func _initialize() -> void:
	_run.call_deferred()


func _bilder(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	var a = Aufruf.new()
	root.add_child(a)
	var tab: Dictionary = Tabellen.lade()
	if not a.starte("WOLVES", BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat"), tab.probe.CLERIC.merc.hero, "wald", "nacht", 2, -1,
			int(tab.probe.CLERIC.merc.hp), 7, Callable(), {"eroeffnung": "HERO_FIRST", "tasche": {"spark_potion": 1}, "funke_dunkel": 1.0}):
		print("FILMFUNKE nicht gestartet")
		quit(1)
		return
	var k = a.kampf
	var n := 0
	while (k.verhuellt or k.busy or k.playing) and n < 30 * 30:
		await process_frame
		n += 1
	k.flaggen[preload("res://kampf/kampf_ui.gd").HINWEIS_KERBEN] = true
	await _bilder(30)
	if k.ui != null and k.ui.tip_offen: k.ui.tip_schliessen()
	await _bilder(30)
	print("FILMFUNKE vorher: ui %s, am Zug %s" % [k.ui != null, k.mars.current().id])
	k.order(["drink", "spark_potion", "hero"])
	await _bilder(150)
	print("FILMFUNKE Funke %s" % (k.figures["hero"].funke != null))
	quit(0)
