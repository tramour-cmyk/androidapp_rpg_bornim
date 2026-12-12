extends SceneTree
# W3/W4 Wetter und Spuren (Quelle 10.12., skripte/wetter.gd): Film, Standbilder und Zeichenlast.
# Film (mit Ton), im Ordner godot:
#   xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 --write-movie <x.avi> \
#     --fixed-fps 30 -s res://tests/film_wetter.gd -- --film=<1|2>
#   1: Regen am Tag im Dorf (setzt weich ein), Ringe am Teich im Wald, Gewitter nachts im Dorf
#   2: Spuren: der Held geht nach dem Regen über Weg und Gras, dann auf Pflaster; eine Blutlache, wo ein Gegner fiel (nachgestellt:
#      Wetter.blut an der Stelle, wie herde.gd nach dem Sieg)
# Standbilder: ... -s res://tests/film_wetter.gd -- --wetterbilder=<ordner> (nicht --bilder=, das startet spiel.gd-Dorfbilder)
# Zeichenlast (ohne --write-movie): ... -- --mess   Zeilen WETTER <stelle> <stand> {fps, eins_ms, zeichen, dreiecke}

const STELLEN := {
	"markt": ["Dorf · Markt", "village", Vector2i(19, 13), "DOWN"],
	"weg": ["Dorf · Weg", "village", Vector2i(7, 8), "RIGHT"],
	"teich": ["Flüsterwald · Teich", "forest", Vector2i(6, 14), "LEFT"],
	"brunnen": ["Dorf · Brunnen", "village", Vector2i(14, 12), "DOWN"],
}

var spiel
var titel: Label

func _initialize() -> void:
	_lauf.call_deferred()

func warte(s: float) -> void:
	for i in int(s * 30.0):
		await process_frame

func tageszeit(nacht: bool) -> void:
	spiel.zustand.minuten = 23 * 60 if nacht else 12 * 60
	var k := 1.0 if nacht else 0.0
	spiel.licht.ziel = k
	spiel.licht.stelle(k)
	spiel._nacht(k)

func ui_aus() -> void:
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false

func hin(s: Array, nacht: bool) -> void:
	if spiel.karte == null or spiel.karte.id != s[1]:
		spiel.betrete(String(s[1]), s[2], String(s[3]))
		for i in 5: await process_frame
	else:
		spiel.held.setze(s[2], String(s[3]))
	if spiel.herde: spiel.herde.aus = true
	tageszeit(nacht)
	ui_aus()
	spiel.kamera.springe()

func wetter(art: Wetter.Art, sofort: bool) -> void:
	Wetter.art = art
	if sofort:
		Wetter.stand = float(Wetter.daten()["stufen"].get(Wetter.Art.keys()[art], 0.0))
		spiel.wetter.spuren.settle(Wetter.stand)
	spiel.wetter._licht_stand = -1.0

func geh(r: Vector3, s: float) -> void:
	spiel.held.richtung = r
	await warte(s)
	spiel.held.richtung = Vector3.ZERO

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var args := OS.get_cmdline_user_args()
	Testmodus.alles_sichtbar = true   # Sichtlinie aus (Testmodus): der ganze Ort im Bild, nicht nur das schon Erkundete
	if not Wetter.da(): print("WETTER ohne Paket R8")
	var ebene := CanvasLayer.new()
	ebene.layer = 60
	root.add_child(ebene)
	titel = Label.new()
	titel.add_theme_font_size_override("font_size", 34)
	titel.add_theme_color_override("font_color", Color(0.96, 0.93, 0.85))
	titel.add_theme_color_override("font_outline_color", Color.BLACK)
	titel.add_theme_constant_override("outline_size", 8)
	titel.position = Vector2(24, 90)
	ebene.add_child(titel)
	for a in args:
		if a == "--mess": await mess(); quit(0); return
		if a.begins_with("--wetterbilder="): await bilder(a.substr(15)); quit(0); return
		if a == "--film=2": await film_spuren(); quit(0); return
		if a == "--blitzprobe": await blitzprobe(); quit(0); return
		if a == "--film=3": await film_gewitter_nebel(); quit(0); return
	await film_wetter()
	quit(0)

func film_wetter() -> void:
	await hin(STELLEN["markt"], false)
	wetter(Wetter.Art.AUS, true)
	titel.text = "Dorf, Mittag\nRegen setzt ein"
	await warte(0.8)
	wetter(Wetter.Art.REGEN, false)
	Wetter.stand = 0.35   # der langsame Anfang (40 s, daten/wetter.json) im Film verkürzt
	await warte(4.2)
	await hin(STELLEN["teich"], false)
	wetter(Wetter.Art.REGEN, true)
	titel.text = "Flüsterwald, Teich\nRinge auf dem Wasser"
	await warte(3.5)
	await hin(STELLEN["brunnen"], true)
	wetter(Wetter.Art.GEWITTER, true)
	spiel.wetter.blitz_in = 0.8
	titel.text = "Dorf, 23 Uhr\nGewitter"
	await warte(3.2)
	spiel.wetter.blitz_in = 0.2   # der zweite Blitz früher als im Spiel (dort 12 bis 30 s)
	await warte(3.6)
	print("WETTER Film 1 fertig")

## Chef 10.12., 21:15 („Blitz und Donner fehlt mir gänzlich“): wie am Handy mit Nebel; je Lage aus t316 200 Suchen nach einem Blitzort
func blitzprobe() -> void:
	Testmodus.alles_sichtbar = false
	var g: Dictionary = Wetter.daten()["gewitter"]
	for s in [["Markt Mittag", STELLEN["markt"], false], ["Brunnen Nacht", STELLEN["brunnen"], true], ["Weg Mittag", STELLEN["weg"], false], ["Teich Mittag", STELLEN["teich"], false]]:
		await hin(s[1], s[2])
		for i in 10: await process_frame
		var ja := 0
		for i in 200:
			if spiel.wetter.blitz_suchen(g) != null: ja += 1
		print("BLITZPROBE ", s[0], ": ", ja, " von 200 Suchen fanden einen Ort")

## Chef 10.12., 21:23: drei Fassungen des Gewitters nachts im Dorf mit Nebel wie am Handy (316.3), je ein Blitz mit Donner
func film_gewitter_nebel() -> void:
	Testmodus.alles_sichtbar = false
	await hin(STELLEN["brunnen"], true)
	wetter(Wetter.Art.REGEN, true)
	titel.text = "Regen, 23 Uhr, Nebel an\n(zum Vergleich)"
	await warte(3.0)
	wetter(Wetter.Art.GEWITTER, true)
	spiel.wetter.blitz_in = 100.0
	for v in [["A", "nur Wetterleuchten, kein Strahl"], ["B", "Wetterleuchten und ferner Strahl"], ["C", "Einschlag hinter dem Helden"]]:
		Wetter.variante_test = v[0]
		titel.text = "Gewitter, 23 Uhr, Nebel an\n%s: %s" % v
		await warte(0.8)
		spiel.wetter.blitz_in = 0.01
		await warte(5.4)
		spiel.wetter.blitz_in = 100.0
	print("WETTER Film 3 fertig")

func film_spuren() -> void:
	await hin(STELLEN["weg"], false)
	wetter(Wetter.Art.REGEN, true)
	spiel.kamera.zoom = Kamera.NAH * 1.3
	spiel.kamera.springe()
	titel.text = "Dorf, nach dem Regen\nSpuren im nassen Weg"
	wetter(Wetter.Art.AUS, false)
	Wetter.stand = 0.25
	await geh(Vector3(1, 0, 0), 3.0)
	await geh(Vector3(0, 0, 1), 1.2)
	titel.text = "Zurück vom Kampf: Blut, wo der Gegner fiel\n(läuft aus, wie im Spiel nach dem Sieg)"
	var p: Vector3 = spiel.held.global_position + Vector3(0.9, 0, -0.6)
	spiel.wetter.blut(p, 7)
	await warte(7.0)
	print("WETTER Film 2 fertig")

func bild(dir: String, name_: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir.path_join(name_ + ".png"))
	print("WETTER Bild ", name_)

func bilder(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	await hin(STELLEN["markt"], false)
	wetter(Wetter.Art.AUS, true); await warte(1.0); await bild(dir, "markt_tag_klar")
	wetter(Wetter.Art.REGEN, true); await warte(1.5); await bild(dir, "markt_tag_regen")
	await hin(STELLEN["teich"], false)
	await warte(1.5); await bild(dir, "teich_tag_regen")
	await hin(STELLEN["brunnen"], true)
	wetter(Wetter.Art.REGEN, true); await warte(1.5); await bild(dir, "brunnen_nacht_regen")
	wetter(Wetter.Art.GEWITTER, true)
	spiel.wetter.blitz_in = 0.1
	for i in 3: await process_frame
	for i in 6:
		await process_frame
		await bild(dir, "brunnen_nacht_blitz_%d" % i)
	print("WETTER Blitz ", spiel.wetter.blitz.get("age") if spiel.wetter.blitz else "kein", " Licht ", spiel.wetter.blitz.get("omni").light_energy if spiel.wetter.blitz else 0, " Stand ", Wetter.stand, " in ", spiel.wetter.blitz_in)
	await hin(STELLEN["weg"], false)
	wetter(Wetter.Art.AUS, true)
	spiel.wetter.spuren.settle(1.0)
	spiel.kamera.zoom = Kamera.NAH * 1.3
	spiel.kamera.springe()
	await geh(Vector3(1, 0, 0), 3.0)
	await geh(Vector3(0, 0, 1), 1.2)
	spiel.wetter.blut(spiel.held.global_position + Vector3(0.9, 0, -0.6), 7)
	spiel.wetter._marken_uhr = 0.0
	await warte(0.5)
	print("WETTER Spuren ", spiel.wetter.spuren.marks.size(), " nass ", spiel.wetter.spuren.wet, " gezeichnet ", spiel.wetter.marken.multimesh.instance_count if spiel.wetter.marken else 0)
	await bild(dir, "spuren_weg")

func mess() -> void:
	for k in ["markt", "teich"]:
		await hin(STELLEN[k], false)
		for st in [["klar", Wetter.Art.AUS], ["regen", Wetter.Art.REGEN]]:
			wetter(st[1], true)
			await create_timer(1.5).timeout
			var w: Dictionary = await spiel._bildrate_fenster()
			print("WETTER %s | %s | %s" % [k, st[0], JSON.stringify(w)])
	print("WETTER fertig")
