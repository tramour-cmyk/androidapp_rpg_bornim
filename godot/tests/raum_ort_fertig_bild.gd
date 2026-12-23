extends SceneTree
# 4.3 „Ort fertig“ für die vier Räume (Schenke, Kramladen, Haus des Ältesten, Tempel): Standbilder aus Sicht des Helden in der
# Spielkamera, je Raum zwei Stellen (gleich hinter der Tür, dicht bei den Leuten), mittags und um 23 Uhr. Kein Test in den Läufen,
# nur Werkzeug am Rechner. Leiste bleibt (Spielansicht), Textfeld aus.
# Aufruf im Ordner godot:
#   godot --rendering-method mobile --path . --resolution 540x1170 -s res://tests/raum_ort_fertig_bild.gd -- --aus=<ordner>
# --nur=<raum> nur einen Raum. Je Bild eine Zeile RAUMBILD: Raum, Stelle, Uhrzeit, Leute mit Kachel und ob im Bild.
const STELLEN := {
	"inn": [["tuer", Vector2i(4, 6), "UP"], ["leute", Vector2i(5, 4), "RIGHT"], ["wirtin", Vector2i(3, 2), "LEFT"]],
	"shop": [["tuer", Vector2i(4, 5), "UP"], ["leute", Vector2i(6, 2), "LEFT"]],
	"elder": [["tuer", Vector2i(4, 4), "UP"], ["leute", Vector2i(6, 4), "RIGHT"]],
	"temple": [["tuer", Vector2i(4, 5), "UP"], ["leute", Vector2i(4, 3), "UP"]],
}
var spiel


func _initialize() -> void: _lauf.call_deferred()


func _im_bild(p: Vector3) -> bool:
	var cam: Camera3D = spiel.kamera.get_viewport().get_camera_3d()
	var g: Vector2 = spiel.get_viewport().get_visible_rect().size
	var q := cam.unproject_position(p + Vector3(0, 1.0, 0))
	return not cam.is_position_behind(p) and q.x >= 0 and q.y >= 0 and q.x <= g.x and q.y <= g.y


func _bild(aus: String, raum: String, stelle: String, uhr: String) -> void:
	spiel.ui.sage([])
	spiel.ui.textfeld.visible = false
	await spiel.knips("%s/%s_%s_%s.png" % [aus, raum, stelle, uhr])
	var wer := []
	if spiel.leute:
		for l in spiel.leute.get_children():
			wer.append("%s %s %s" % [l.daten["id"], l.kachel, "im Bild" if _im_bild(l.global_position) and l.visible else "NICHT im Bild"])
	print("RAUMBILD %s %s %s Held %s Leute %s" % [raum, stelle, uhr, spiel.held.kachel, wer])


func _lauf() -> void:
	var aus := "/tmp"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
	var nur := ""   # --nur=<raum>: nur dieser Raum
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = a.substr(6)
	DirAccess.make_dir_recursive_absolute(aus)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.ui.mess.visible = false
	for raum in STELLEN:
		if nur != "" and raum != nur: continue
		for s in STELLEN[raum]:
			for uhr in ["tag", "nacht"]:
				var nacht: bool = uhr == "nacht"
				spiel.zustand.minuten = (23 if nacht else 12) * 60
				spiel.licht.ziel = 1.0 if nacht else 0.0
				spiel.licht.stelle(spiel.licht.ziel)
				spiel.betrete(raum, s[1], s[2])
				await create_timer(1.5).timeout
				spiel.licht.stelle(spiel.licht.ziel)
				spiel._nacht(spiel.licht.ziel)
				spiel.kamera.springe()
				await create_timer(1.5).timeout
				await _bild(aus, raum, s[0], uhr)
	quit()
