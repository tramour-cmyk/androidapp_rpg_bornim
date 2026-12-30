# Kettenhemd des Wachmanns Jorin (tools/blender348/v3/kettenhemd_jorin.py): Die Person im Spiel trägt das neue Hemd und den Wappenrock,
# sichtbar und mit eigenem Bild, und die Netze am Körper sind die angepassten (Dreiecke je Netz). Werte in kettenhemd_jorin.json.
# Run: godot --headless --path godot -s res://tests/kettenhemd_jorin.gd   (ohne Kaufdateien „ohne Kauf“, 0)
extends SceneTree

const WERTE := "res://tests/kettenhemd_jorin.json"


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var w: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WERTE))
	if not FileAccess.file_exists("res://daten/held_%s.bin" % w["modell"]):
		print("KETTENHEMDJORIN ohne Kauf, 0 Fehler")
		quit(0)
		return
	var m: Node3D = HeldFigur.person(String(w["person"]), [])
	var fehler := 0
	for netz: String in (w["dreiecke"] as Dictionary):
		var mi := m.find_child(netz, true, false) as MeshInstance3D if m != null else null
		var ist := 0
		var bild := false
		if mi != null and mi.visible:
			for s: int in mi.mesh.get_surface_count():
				ist += int((mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3.0)
				bild = mi.get_active_material(s) != null
		if ist != int(w["dreiecke"][netz]) or not bild:
			fehler += 1
			print("FEHLER %s: %d Dreiecke statt %d, Stoff %s" % [netz, ist, int(w["dreiecke"][netz]), bild])
	if m != null: m.free()
	print("KETTENHEMDJORIN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
