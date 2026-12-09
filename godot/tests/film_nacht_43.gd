extends SceneTree
# 4.3 Nachtstücke (Ulrich 09.12., skripte/dorfeffekte.gd): Film und Bildrate je Stelle nachts, vorher (ohne Nachtstücke) und nachher.
# Stellen: Teich und Lichtung im Tiefen Flüsterwald (Nachtnebel), Steinkreis und Moor (Irrlichter), Morwens und Garricks Feuer (Funken).
# Film (mit Ton), im Ordner godot:
#   xvfb-run -a godot --path . --resolution 540x1170 --write-movie <x.avi> --fixed-fps 30 -s res://tests/film_nacht_43.gd
# Bildrate (ohne --write-movie, echte Zeit): ... -s res://tests/film_nacht_43.gd -- --mess
#   je Stelle Zeilen NACHT43 <stelle> <stand> {fps, eins_ms, zeichen, dreiecke}; Stände ohne, nebel (nur Nachtnebel), alles

const STELLEN := [
	["Tiefer Flüsterwald · Teich", "deep_forest", Vector2i(32, 30), "RIGHT"],
	["Tiefer Flüsterwald · Lichtung", "deep_forest", Vector2i(18, 20), "DOWN"],
	["Tiefer Flüsterwald · Steinkreis", "deep_forest", Vector2i(8, 15), "DOWN"],
	["Tiefer Flüsterwald · Morwens Feuer", "deep_forest", Vector2i(21, 31), "RIGHT"],
	["Flüsterwald · Teich", "forest", Vector2i(6, 14), "LEFT"],
	["Flüsterwald · Garricks Feuer", "forest", Vector2i(12, 10), "UP"],
]

var spiel
var titel: Label

func _initialize() -> void:
	_lauf.call_deferred()

func warte(s: float) -> void:
	for i in int(s * 30.0):
		await process_frame

func nacht() -> void:
	spiel.licht.ziel = 1.0
	spiel.licht.stelle(1.0)
	spiel._nacht(1.0)

func ui_aus() -> void:
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false

func stand(teile: Array) -> void:
	DorfEffekte.nacht_teile = teile
	var g: Gebiet = spiel.gebiet
	if g.effekte:
		g.remove_child(g.effekte)
		g.effekte.free()
		g.effekte = null
	g.effekte_neu()
	nacht()
	if spiel.nebel and spiel.nebel.an: spiel.nebel.dinge_sammeln()

func hin(s: Array) -> void:
	if spiel.karte == null or spiel.karte.id != s[1]:
		spiel.betrete(String(s[1]), s[2], String(s[3]))
		for i in 5: await process_frame
	else:
		spiel.held.setze(s[2], String(s[3]))
	if spiel.herde: spiel.herde.aus = true
	nacht()
	ui_aus()
	spiel.kamera.springe()

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 23 * 60
	var mess := "--mess" in OS.get_cmdline_user_args()
	if not DorfEffekte.da(): print("NACHT43 ohne Pakete")
	if mess:
		for s in STELLEN:
			await hin(s)
			for st in [["ohne", []], ["nebel", ["nebel"]], ["alles", ["nebel", "irrlichter", "feuer"]]]:
				stand(st[1])
				await create_timer(1.5).timeout
				var w: Dictionary = await spiel._bildrate_fenster()
				print("NACHT43 %s | %s | %s" % [s[0], st[0], JSON.stringify(w)])
		print("NACHT43 fertig")
		quit(0)
		return
	var ebene := CanvasLayer.new()
	ebene.layer = 60
	root.add_child(ebene)
	titel = Label.new()
	titel.add_theme_font_size_override("font_size", 26)
	titel.add_theme_color_override("font_color", Color(0.96, 0.93, 0.85))
	titel.add_theme_color_override("font_outline_color", Color.BLACK)
	titel.add_theme_constant_override("outline_size", 8)
	titel.position = Vector2(24, 90)
	ebene.add_child(titel)
	var nur := []   # -- --film --nur=0,4: nur diese Stellen, je 2 s nachher (Nachstellen)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = Array(a.substr(6).split(",")).map(func(x): return int(x))
	for i in STELLEN.size():
		var s: Array = STELLEN[i]
		if not nur.is_empty() and not i in nur: continue
		await hin(s)
		if not nur.is_empty():
			stand(["nebel", "irrlichter", "feuer"])
			titel.text = s[0]
			await warte(2.0)
			continue
		stand([])
		titel.text = "%s, 23 Uhr\nvorher" % s[0]
		await warte(3.0)
		stand(["nebel", "irrlichter", "feuer"])
		titel.text = "%s, 23 Uhr\nnachher" % s[0]
		await warte(5.0)
	print("NACHT43 fertig")
	quit(0)
