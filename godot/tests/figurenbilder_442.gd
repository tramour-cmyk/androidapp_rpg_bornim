extends SceneTree
# 4.4.2 Bild je Figur (Chef 10.12., 11:58 „so ein kleines Bild vom Monster oder auch von NPCs“; 15:00 „Ja zu 2“): Leute und
# Dorftiere wie im Spiel (spiel.tscn, Spielshader, Tageslicht 12 Uhr), Spielkamera nah, Held ausgeblendet, Ausschnitt um die Figur.
# Monster fotografiert kampf/probe.tscn (NUR, NAH). Nur am Rechner mit Kaufmodellen, im Ordner godot:
#   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1080x2340x24" ~/godot/godot --rendering-driver vulkan
#     --rendering-method mobile --path . --resolution 1080x2340 -s res://tests/figurenbilder_442.gd -- --aus=<ordner> [--nur=pim]
var aus := "/tmp"
var nur := ""
var spiel: Node

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--nur="): nur = a.substr(6)
	_lauf.call_deferred()

func _warte(s: float) -> void:
	await create_timer(s).timeout

func _ui_aus() -> void:
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false

func _neben(wer: Node3D) -> Vector2i:
	var k: Vector2i = wer.kachel
	for d in [Vector2i(0, 2), Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, -2), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
		if spiel.karte.begehbar(k + d): return k + d
	return k + Vector2i(0, 1)

## Figur festhalten, der Kamera zuwenden, Ausschnitt um sie speichern
func _knips(wer: Node3D, name: String, hoehe: float) -> void:
	var held: Node3D = spiel.held
	held.setze(_neben(wer), "UP")
	var k: Camera3D = spiel.kamera
	spiel.kamera.zoom = Kamera.NAH
	spiel.kamera.nah = true
	spiel.kamera.springe()
	await _warte(0.5)
	held.visible = false
	wer.set("warte", 999.0)
	wer.set("ziel", Vector2i(-1, -1))
	wer.position = spiel.karte.kachel_pos(wer.kachel)
	var r := atan2(k.global_position.x - wer.global_position.x, k.global_position.z - wer.global_position.z)
	wer.set("blick", r)
	wer.rotation.y = r
	await _warte(1.5)
	wer.rotation.y = r
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var fuss := k.unproject_position(wer.global_position)
	var kopf := k.unproject_position(wer.global_position + Vector3(0, hoehe, 0))
	var h: float = maxf(absf(fuss.y - kopf.y), 40.0) * 1.35
	var mitte := (fuss + kopf) * 0.5
	var r2 := Rect2i(Vector2i(int(mitte.x - h * 0.4), int(mitte.y - h * 0.5)), Vector2i(int(h * 0.8), int(h)))
	r2 = r2.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	var p := "%s/%s.png" % [aus, name]
	img.get_region(r2).save_png(p)
	img.save_png("%s/ganz_%s.png" % [aus, name])
	print("FIGURENBILD %s %s Ausschnitt %s" % [name, wer.kachel, r2])
	held.visible = true

func _lauf() -> void:
	DirAccess.make_dir_recursive_absolute(aus)
	var kat: Dictionary = FigurenKatalog.daten()
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	var reiter: Dictionary = kat.get("reiter", {})
	var leute: Dictionary = reiter.get("leute", {})
	var tiere: Dictionary = reiter.get("dorftiere", {})
	var offen: Array = []
	for id in leute:
		if nur == "" or nur == id: offen.append([id, leute[id].get("orte", []), false])
	for id in tiere:
		if nur == "" or nur == id: offen.append([id, ["village"], true])
	for o in offen:
		var gefunden := false
		for ort in o[1]:
			if gefunden: break
			spiel.betrete(ort, Vector2i(2, 2), "UP")
			await _warte(1.5)
			_ui_aus()
			for l in spiel.leute.get_children():
				if gefunden or not l.visible or not bool(l.get("da")): continue
				var d: Dictionary = l.daten
				var passt: bool = String(d.get("tier", "")) == o[0] if o[2] else String(d.get("id", "")) == o[0]
				if passt:
					gefunden = true
					await _knips(l, o[0], 0.9 if o[2] else 1.9)
		if not gefunden: print("FIGURENBILD fehlt ", o[0], " in ", o[1])
	quit(0)
