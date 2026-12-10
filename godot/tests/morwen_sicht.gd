extends SceneTree
# Cäsar 10.12. (Chef 10.12., 11:03: Knopf zum Sprechen da, Morwen nicht zu sehen; nach Neustart da): Morwen im Tiefen Flüsterwald
# nachts (00:30) von jeder Kachel in Sprechweite und aus jeder Kamerarichtung (45-Grad-Schritte wie die Drehung im Spiel). Je Lage
# zwei Bilder, Morwen an und aus; gezählt werden die Bildpunkte, die sich unterscheiden (0 = nicht zu sehen).
# Aufruf: godot --path . -s res://tests/morwen_sicht.gd [-- --sicht=<ordner>]

var spiel
const KACHELN := [Vector2i(24, 30), Vector2i(25, 31), Vector2i(24, 31)]

func _initialize() -> void:
	_lauf.call_deferred()

func bild() -> Image:
	for i in 4: await process_frame
	return root.get_texture().get_image()

func unterschied(a: Image, b: Image) -> int:
	var n := 0
	for y in range(0, a.get_height(), 2):
		for x in range(0, a.get_width(), 2):
			var p := a.get_pixel(x, y); var q := b.get_pixel(x, y)
			if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.06: n += 1
	return n

func _lauf() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sicht="): dir = a.substr(8)
	if dir != "": DirAccess.make_dir_recursive_absolute(dir)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 30   # 00:30 wie im Bild des Chefs
	spiel.betrete("deep_forest", Vector2i(24, 31), "UP")
	for i in 10: await process_frame
	if spiel.herde: spiel.herde.aus = true
	spiel.licht.ziel = 1.0
	spiel.licht.stelle(1.0)
	spiel._nacht(1.0)
	spiel.ui.mess.visible = false
	var morwen: Node3D = null
	for l in spiel.leute_liste():
		if String(l.daten.get("id", "")) == "morwen": morwen = l
	if morwen == null:
		print("SICHT FEHLER: Morwen fehlt")
		quit(1)
		return
	var schlecht := 0
	for k in KACHELN:
		if not spiel.karte.begehbar(k): continue
		var blick := "RIGHT" if k.x < 25 else "UP"
		for w in 8:
			spiel.held.setze(k, blick)
			spiel.kamera.gieren_ziel = Kamera.NORD + 45.0 * w
			for i in 3: spiel.kamera.springe()
			for i in 20: await process_frame
			spiel.ui.textfeld.visible = false
			var an: Image = await bild()
			morwen.visible = false
			var aus: Image = await bild()
			morwen.visible = true
			var n := unterschied(an, aus)
			if n < 400: schlecht += 1
			print("SICHT Held %s Kamera %d Grad: Morwen %d Bildpunkte" % [k, 45 * w, n])
			if dir != "": an.save_png("%s/sicht_%d_%d_%d.png" % [dir, k.x, k.y, 45 * w])
	print("SICHT kaum zu sehen in %d Lagen" % schlecht)
	quit()
