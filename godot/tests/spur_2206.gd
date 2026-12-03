extends SceneTree
## 2206: Klingenspur „klingenspur“ (R3 steel_slash, TrefferFx.spur) headless. Ohne R3 im Bau: übersprungen, Exit 0.
## Rot war: Parse-Fehler addons/reeboo_trails/trail_3d.gd „TrailStyle“ nicht deklariert (Klassen-Cache ohne R3).
func _init() -> void:
	await process_frame
	if not ResourceLoader.exists("res://addons/reeboo_trails/trail_3d.gd"):
		print("2206 R3 nicht da, übersprungen")
		quit(0)
		return
	var TF: Script = load("res://kampf/treffer_fx.gd")
	var welt := Node3D.new()
	root.add_child(welt)
	var k := Node3D.new()
	welt.add_child(k)
	var p: String = TF.pfad("klingenspur")
	print("2206 aktiv=", TF.aktiv(), " stil=", p, " da=", ResourceLoader.exists(p), " skript=", load(TF.SPUR_SKRIPT))
	var tr: Variant = TF.spur("klingenspur", welt, k, 0.0, 0.3, Vector3.ZERO, Vector3(0, 1, 0))
	var n := int(TF.gezeigt.get("klingenspur", 0))
	print("2206 spur=", tr, " gezeigt[klingenspur]=", n)
	# alle Fremd-Addons reeboo_* mit class_name: jedes Skript lädt ohne Parse-Fehler
	var skripte: Array[String] = []
	for d in DirAccess.get_directories_at("res://addons"):
		if d.begins_with("reeboo_"):
			_sammeln("res://addons/" + d, skripte)
	var schlecht := 0
	var addons := {}
	for s in skripte:
		addons[s.split("/")[3]] = true
		var sk: Script = load(s)
		if sk == null or not sk.can_instantiate():
			schlecht += 1
			print("2206 FEHLER ", s)
	print("2206 class_name-Skripte=", skripte.size(), " Addons=", addons.keys(), " fehlerhaft=", schlecht)
	quit(0 if n > 0 and tr != null and schlecht == 0 else 1)


func _sammeln(pfad: String, aus: Array[String]) -> void:
	for f in DirAccess.get_files_at(pfad):
		if f.ends_with(".gd"):
			var t := FileAccess.get_file_as_string(pfad + "/" + f)
			if t.begins_with("class_name ") or t.contains("\nclass_name "):
				aus.append(pfad + "/" + f)
	for d in DirAccess.get_directories_at(pfad):
		_sammeln(pfad + "/" + d, aus)
