extends SceneTree
# 4.1/4.5 Ladezeit nach „Weiter“ mit und ohne Ladebild (Chef 08.12., 16:24 über Sokrates: Ladezeit vorher und nachher): legt einen
# Spielstand an (Ort, Kachel, Uhrzeit aus den Argumenten), tippt im Hauptmenü auf „Weiter“ in echter Zeit (ohne Film) und gibt die
# Zeile der Messung aus (Messung.weiter_aufgebaut). Hinter dem Menü steht wie im Spiel keine 3D-Welt (ohne_welt). Mit --bild=<ordner> knipst es die Ladeblende und die Ortsblende danach.
# Im Ordner godot: xvfb-run -a godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
#   -s res://tests/ladebild_messung.gd -- [--karte=village] [--x=23] [--y=7] [--minuten=1380] [--bild=<ordner>]

const PLATZ := 4

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var karte := "village"
	var x := 23
	var y := 7
	var minuten := 23 * 60
	var bild := ""
	for a in OS.get_cmdline_user_args():
		var w := a.get_slice("=", 1)
		if a.begins_with("--karte="): karte = w
		if a.begins_with("--x="): x = int(w)
		if a.begins_with("--y="): y = int(w)
		if a.begins_with("--minuten="): minuten = int(w)
		if a.begins_with("--bild="): bild = w
	var z := Zustand.new()
	z.setze(Geschichte.INTRO_DONE)
	z.minuten = minuten
	var hw := BrsHeld.neu()
	hw.voll()
	Spielstand.platz = PLATZ
	Spielstand.speichere(z, hw, {"karte": karte, "x": x, "y": y, "blick": "DOWN"})
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 20: await process_frame
	ohne_welt(spiel)
	Hauptmenue.vorspann_gezeigt = true
	var ebene := CanvasLayer.new()
	ebene.layer = 50
	root.add_child(ebene)
	var hm := Hauptmenue.new(spiel.ui)
	ebene.add_child(hm)
	for i in 45: await process_frame
	var weiter: Button = null
	for b in hm.find_children("*", "Button", true, false):
		for l in b.find_children("*", "Label", true, false):
			if (l as Label).text.begins_with("WEITER"): weiter = b
	weiter.pressed.emit()
	var w: Dictionary = await hm.fertig
	if bild != "":
		DirAccess.make_dir_recursive_absolute(bild)
		await knips(bild + "/ladeblende.png")
	ebene.queue_free()
	spiel.starte(w)
	for i in 60: await process_frame
	if bild != "": await knips(bild + "/ortsblende.png")
	for i in 120: await process_frame
	print("LADEMESSUNG ", Messung.weiter_zeile)
	Spielstand.loesche(PLATZ)
	quit()

## 4.5 (Fund Schwarz nach „Weiter“, 09.12.): mit Argumenten baut spiel.gd _ready das Dorf hinter dem Menü; im Spiel steht dort keine
## 3D-Welt. Mit ihr dauerte am Rechner jedes Bild etwa 280 ms statt 35 ms und das Schwarz kam an jedem Ort erst nach 1,3–1,8 s.
static func ohne_welt(spiel: Node) -> void:
	for n in ["gebiet", "held", "leute", "herde", "nebel"]:
		var k = spiel.get(n)
		if k != null: k.queue_free(); spiel.set(n, null)

func knips(datei: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(datei)
	print("BILD ", datei)
