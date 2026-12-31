extends SceneTree
# K1-006 Hörprobe aus dem laufenden Spiel, je 12 s: --teil=fackel: der Held geht abends auf die Fackel am Schlagbaum zu und bleibt
# stehen; --teil=regen: er geht bei Regen durch die Tür in die Schenke. Mit --solo klingt nur die neue Schleife (zum Messen).
# Zeile „DORFKLANGFILM …“ je Sekunde: Ort, Kachel, Pegel der Schleifen. Nur mit Fenster, Kaufdaten und --write-movie, im Ordner godot:
#   godot --rendering-method mobile --path . --resolution 540x1170 --fixed-fps 30 --write-movie <x.avi> \
#     -s res://probe/film_dorfklang_k1_006.gd -- --teil=fackel
var spiel: Node
var klang: Node

func warte(s: float) -> void:
	for i in int(s * 30.0): await process_frame

func _initialize() -> void: _lauf.call_deferred()

func _solo() -> void:     # die Schleifen „fackel“ und „regen“ auf einen eigenen Bus, alles andere stumm
	for s in ["fackel", "regen"]:
		if klang._schleifen.has(s): klang._schleifen[s].p.bus = "Solo"

func _lauf() -> void:
	var args := OS.get_cmdline_user_args()
	var regen := "--teil=regen" in args
	var solo := "--solo" in args
	klang = root.get_node("Klang")
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await warte(0.5)
	spiel.zustand.minuten = 21 * 60 if not regen else 17 * 60
	spiel.zustand.setze(Geschichte.INTRO_DONE)     # nicht das erste Betreten der Schenke mit Erzähltext
	spiel.betrete("village", Vector2i(6, 8) if regen else Vector2i(17, 9), "UP")
	var nacht := 1.0 if not regen else 0.0
	spiel.licht.ziel = nacht
	spiel.licht.stelle(nacht)
	spiel._nacht(nacht)
	if regen:
		Wetter.art = Wetter.Art.REGEN
		Wetter.stand = float(Wetter.daten()["stufen"]["REGEN"])
	for n in ["mess", "oben", "leiste"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	spiel.ui.sage([])
	if solo:
		var e := AudioServer.get_bus_index("Effekte")
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Solo")
		AudioServer.set_bus_volume_db(AudioServer.bus_count - 1, AudioServer.get_bus_volume_db(e))
		process_frame.connect(_solo)
		AudioServer.set_bus_mute(e, true)
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Musik"), true)
	await warte(3.0)          # Vorlauf, wird abgeschnitten: Blende und Schleifen sind da
	print("DORFKLANGFILM Beginn bei Bild %d" % Engine.get_process_frames())
	for i in 12 * 30:
		if i == 30:
			spiel.held.geh_zu(spiel.karte.kachel_pos(Vector2i(6, 6) if regen else Vector2i(16, 3)))
		if i == 105 and regen: spiel._aktion()     # Knopf „Eintreten“ vor der Tür
		if i % 30 == 0:
			var z := {}
			for s in klang._schleifen: z[s] = snappedf(klang._schleifen[s].v, 0.001)
			print("DORFKLANGFILM %d s %s %s %s Bus Effekte %.1f dB, Fackeln %s" % [i / 30, spiel.karte.id, spiel.held.kachel, z, AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Effekte")), DorfEffekte.brennende()])
		await process_frame
	print("DORFKLANGFILM fertig")
	quit(0)
