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
	for p in [lang, gut, kurz, fremd]: DirAccess.remove_absolute(p)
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
