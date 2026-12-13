# Cäsar 12.12. (Teil B, UV-Kugel-Plan; Projektplan 2.16): Textwache. Blender 5.2 legt UV-Kugeln je Lauf mit anderer Flaechenreihenfolge an,
# darum nehmen alle Bauskripte unter tools/blender348 Kugeln nur aus tools/blender348/uvkugel.py (feste Reihenfolge). Rot ist jeder
# direkte Aufruf von bmesh.ops.create_uvsphere oder bpy.ops.mesh.primitive_uv_sphere_add und jedes 'uv_sphere' (getattr) ausserhalb
# von uvkugel.py; Kommentare zaehlen nicht. Ausnahmen mit Grund in AUSNAHMEN.
# Run: godot --headless --path godot -s res://tests/uvkugel_wache.gd   (Exit 0 = alles gut)
extends SceneTree

const WURZEL := "../tools/blender348"
const MUSTER := ["create_uvsphere(", "primitive_uv_sphere_add(", "'uv_sphere'", "\"uv_sphere\""]
# v3/pruefblatt.py: Fackelkopf nur im Pruefbild (render, hide_render), geht in keine Spieldatei und in keinen Kauf-Cache-Block
const AUSNAHMEN := ["uvkugel.py", "v3/pruefblatt.py"]

var fehler := 0
var dateien := 0


func _initialize() -> void:
	var wurzel := ProjectSettings.globalize_path("res://").path_join(WURZEL).simplify_path()
	_ordner(wurzel, "")
	print("UVKUGEL %d Skripte, %d direkte Kugelaufrufe" % [dateien, fehler])
	quit(1 if fehler > 0 else 0)


func _ordner(pfad: String, rel: String) -> void:
	var d := DirAccess.open(pfad)
	if d == null:
		print("FEHLER kein Ordner %s" % pfad); fehler += 1; return
	for n in d.get_directories():
		if not n.begins_with(".") and n != "__pycache__":
			_ordner(pfad.path_join(n), rel.path_join(n) if rel != "" else n)
	for n in d.get_files():
		if not n.ends_with(".py"): continue
		var r := rel.path_join(n) if rel != "" else n
		if r in AUSNAHMEN: continue
		dateien += 1
		var zeilen := FileAccess.get_file_as_string(pfad.path_join(n)).split("\n")
		for i in zeilen.size():
			var code: String = zeilen[i].split("#", true, 1)[0]
			for m in MUSTER:
				if code.contains(m):
					fehler += 1
					print("FEHLER %s:%d direkter Kugelaufruf %s (statt uvkugel.py)" % [r, i + 1, m])
