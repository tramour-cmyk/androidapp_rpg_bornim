extends SceneTree
# K1-075 (Chef 31.12.2026: „Vor allem brauchen wir auch ein Ambossgeräusch und am besten 3 verschiedene.“): anvil_1–3 sind da
# (tools/klang/amboss.py), beginnen mit dem Anschlag, und der Held flickt damit am Amboss vor Borins Schmiede: je guter Schlag einer, nie derselbe
# zweimal hintereinander, draussen ohne Raumfassung. Braucht daten/klang/liste.json.
# Aufruf im Ordner godot: --headless --path . --fixed-fps 30 -s res://tests/ambossklang.gd -> „AMBOSSKLANG n Fehler“

const HORCHER := """extends "res://klang/klang.gd"
var dateien: Array = []   # Pfade, die in einen Spieler kamen, der Reihe nach
func effekt(id: String, pegel := 0.8, tempo := 1.0, nr := -1) -> void:
	var vorher := _naechster
	super.effekt(id, pegel, tempo, nr)
	if _naechster != vorher: dateien.append(_effekte[vorher].stream.resource_path)
"""
const SCHLAEGE := ["anvil_1", "anvil_2", "anvil_3"]
const VORLAUF_MS := 5.0   # so spät darf der Anschlag in der Datei höchstens kommen
const RUNDEN := 4         # je drei Schläge (Zustand 0)

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

## ms bis zum ersten Ausschlag über einem Viertel der Spitze
func anschlag_ms(s: AudioStream) -> float:
	var pb := s.instantiate_playback()
	pb.start()
	var x := pb.mix_audio(1.0, int(AudioServer.get_mix_rate() * 0.3))
	var spitze := 0.0
	for v in x: spitze = maxf(spitze, absf(v.x))
	if spitze <= 0.0: return INF
	for i in x.size():
		if absf(x[i].x) > spitze * 0.25: return i * 1000.0 / AudioServer.get_mix_rate()
	return INF

func _lauf() -> void:
	var echt := root.get_node_or_null("Klang")
	if echt: root.remove_child(echt); echt.queue_free()
	var s := GDScript.new(); s.source_code = HORCHER; s.reload()
	var kl = s.new(); kl.name = "Klang"; root.add_child(kl)
	for ordner: String in ["sfx/"]:
		for n: String in SCHLAEGE:
			var a: AudioStream = kl._strom(ordner + n)
			pruefe(a != null, "%s%s fehlt" % [ordner, n])
			if a == null: continue
			var ms := anschlag_ms(a)
			print("%s%s: Anschlag nach %.1f ms, %.2f s" % [ordner, n, ms, a.get_length()])
			pruefe(ms <= VORLAUF_MS, "%s%s: Anschlag erst nach %.1f ms" % [ordner, n, ms])
	var ab: AudioStream = kl._strom("sfx/anvil_daneben_1")
	pruefe(ab != null and anschlag_ms(ab) <= VORLAUF_MS, "Fehlschlag anvil_daneben_1 fehlt oder kommt zu spaet")
	var gespielt := await am_amboss(kl)
	print("am Amboss: ", gespielt.map(func(p: String) -> String: return p.get_file().get_basename()))
	pruefe(gespielt.size() == RUNDEN * 3, "%d Ambossschläge statt %d" % [gespielt.size(), RUNDEN * 3])
	for n: String in SCHLAEGE:
		pruefe(gespielt.any(func(p: String) -> bool: return p.get_file().begins_with(n)), n + " kommt nie dran")
	for i in range(1, gespielt.size()):
		pruefe(gespielt[i] != gespielt[i - 1], "zweimal hintereinander: " + gespielt[i])
	pruefe(gespielt.all(func(p: String) -> bool: return p.contains("/sfx/")), "draussen in einer Raumfassung")
	pruefe(not kl.dateien.any(func(p: String) -> bool: return p.get_file().begins_with("block")), "am Amboss klingt noch der Kampf (block)")
	print("AMBOSSKLANG %d Fehler" % fehler)
	quit(1 if fehler else 0)

## der Held flickt draussen [RUNDEN] mal, jeder Ring sitzt; was dabei an Ambossschlägen lief
func am_amboss(kl) -> Array:
	var spiel: Node = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Schmiedelehrling", spiel.zustand.neue_uid)
	spiel.werte = hw
	spiel.zustand.brs = hw.als_daten()
	spiel.betrete("village", Vector2i(32, 15), "UP")
	for i in 60: await process_frame   # die Blende geht auf: solange sie steht, schweigen die Effekte
	for runde in RUNDEN:
		var g := {"uid": 1, "base": "dagger", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 0.0}
		spiel.flicke_am_amboss(g)
		var bilder := 0
		while spiel.bratring != null and bilder < 3000:
			bilder += 1
			if spiel.bratring.laeuft:
				spiel.bratring.t_ms = spiel.bratring.ring_ms
				spiel.bratring.tippe()
			await process_frame
		spiel.ui.schliesse_text()
	var gut: Array = kl.dateien.filter(func(p: String) -> bool: return p.get_file().begins_with("anvil_"))
	# ein Fehlschlag: nur der stumpfe Abpraller (Chef 31.12.: Daumen 454514458), nicht der Holzton vom Lagerfeuer
	kl.dateien.clear()
	spiel.flicke_am_amboss({"uid": 1, "base": "dagger", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 0.0})
	for i in 3000:
		if spiel.bratring == null: break
		if spiel.bratring.laeuft: spiel.bratring.tippe()
		await process_frame
	var daneben: Array = kl.dateien.map(func(p: String) -> String: return p.get_file().get_basename()).filter(func(n: String) -> bool: return n.begins_with("anvil") or n.begins_with("ring_daneben"))
	pruefe(daneben == ["anvil_daneben_1"], "Fehlschlag klingt nach %s" % [daneben])
	return gut
