extends SceneTree
# Samuel: PipelineAblage.heile kürzt eine zu lange Pipeline-Ablage (Godot 4.7.2, #124983) auf Kopf plus Länge laut Kopf und lässt
# gültige, zu kurze und fremde Dateien unberührt. Künstliche Dateien in user://vulkan, danach gelöscht. Exit 1 bei Fehler.
var fehler := 0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(PipelineAblage.ORDNER)
	var lang := _datei("pipelines.pruefung.lang.cache", 869, 100, 120)
	var gut := _datei("pipelines.pruefung.gut.cache", 869, 100, 100)
	var kurz := _datei("pipelines.pruefung.kurz.cache", 869, 100, 60)
	var fremd := _datei("pipelines.pruefung.fremd.cache", 123, 100, 120)
	var vorher := FileAccess.get_file_as_bytes(lang)
	_pruefe("Befund nennt zu lang", PipelineAblage.befund().contains("pipelines.pruefung.lang.cache 0 KB zu lang"), true)
	_pruefe("eine gekürzt", PipelineAblage.heile(), 1)
	_pruefe("zu lang: Kopf plus Daten", FileAccess.get_file_as_bytes(lang).size(), PipelineAblage.KOPF + 100)
	_pruefe("zu lang: Bytes gleich", FileAccess.get_file_as_bytes(lang) == vorher.slice(0, PipelineAblage.KOPF + 100), true)
	_pruefe("gültig bleibt", FileAccess.get_file_as_bytes(gut).size(), PipelineAblage.KOPF + 100)
	_pruefe("zu kurz bleibt", FileAccess.get_file_as_bytes(kurz).size(), PipelineAblage.KOPF + 60)
	_pruefe("fremd bleibt", FileAccess.get_file_as_bytes(fremd).size(), PipelineAblage.KOPF + 120)
	_pruefe("zweimal: nichts mehr", PipelineAblage.heile(), 0)
	# Rostock 25.12. (Build 333, A56: 19 Minuten lang nicht geheilt): die Heilung darf an keiner Nebendatei und an keinem Umbenennen
	# hängen. Hier ist der Name der früheren Nebendatei „.neu“ durch einen Ordner belegt; die Ablage wird trotzdem gekürzt.
	var belegt := _datei("pipelines.pruefung.belegt.cache", 869, 100, 120)
	DirAccess.make_dir_recursive_absolute(belegt + ".neu")
	_pruefe("Nebenname belegt: trotzdem gekürzt", PipelineAblage.heile(), 1)
	_pruefe("Nebenname belegt: Kopf plus Daten", FileAccess.get_file_as_bytes(belegt).size(), PipelineAblage.KOPF + 100)
	DirAccess.remove_absolute(belegt + ".neu")
	# ein Rest „.neu“ aus der früheren Fassung (am Handy, wenn das Umbenennen scheiterte) wird weggeräumt
	var rest := _datei("pipelines.pruefung.gut.cache.neu", 869, 100, 100)
	_pruefe("Rest .neu: nichts zu kürzen", PipelineAblage.heile(), 0)
	_pruefe("Rest .neu ist weg", FileAccess.file_exists(rest), false)
	# Rostock 24.12. (Build 332, A56): Godot schreibt die Ablage später erneut zu lang; der Zeitgeber heilt sie jedes Mal wieder
	_pruefe("Abstand steht in den Daten", PipelineAblage.wieder_s() > 0.0, true)
	var t := PipelineAblage.wache(root)
	_pruefe("Zeitgeber läuft im Abstand der Daten", t != null and t.autostart and is_equal_approx(t.wait_time, PipelineAblage.wieder_s()), true)
	if t != null:
		await process_frame   # der Zeitgeber steht erst jetzt im Baum
		t.wait_time = 0.1     # nur im Test: nicht den Abstand des Spiels abwarten
		for runde in 2:
			lang = _datei("pipelines.pruefung.lang.cache", 869, 100, 120)
			_pruefe("Gegenprobe %d: wieder zu lang" % (runde + 1), FileAccess.get_file_as_bytes(lang).size(), PipelineAblage.KOPF + 120)
			t.start()
			await t.timeout
			_pruefe("Zeitgeber heilt, Runde %d" % (runde + 1), FileAccess.get_file_as_bytes(lang).size(), PipelineAblage.KOPF + 100)
			_pruefe("Befund gültig, Runde %d" % (runde + 1), PipelineAblage.befund().contains("pipelines.pruefung.lang.cache 0 KB gültig"), true)
		t.queue_free()
	for p in [lang, gut, kurz, fremd, belegt]: DirAccess.remove_absolute(p)
	print("PIPELINEABLAGE %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _datei(n: String, magie: int, soll: int, ist: int) -> String:
	var p := PipelineAblage.ORDNER.path_join(n)
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_32(magie); f.store_32(soll)
	for i in PipelineAblage.KOPF - 8: f.store_8(7)
	for i in ist: f.store_8(i % 251)
	f.close()
	return p

func _pruefe(was: String, ist, soll) -> void:
	if ist != soll:
		fehler += 1
		print("PIPELINEABLAGE FEHLER %s: %s statt %s" % [was, ist, soll])
