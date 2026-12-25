extends SceneTree
# Feste Saat für Kämpfe im ganzen Spiel (Bello 25.12.; ergebnisse/faktoren/wiederholbarkeit.md, vorschlag-feste-saat.md): das Spiel
# würfelt jeden Kampf frei (spiel.gd gibt aufruf.starte die Saat -1, wuerfel.gd randomize). Ein Test kann über spiel.probe_saat die
# Saat des nächsten Kampfs setzen; ohne Test bleibt alles wie es war.
#  1. Ohne gesetzte Saat: zwei Kämpfe haben verschiedene Würfelsaaten (das Spiel würfelt frei wie zuvor).
#  2. Mit gesetzter Saat: der Kampf würfelt mit genau dieser Saat, und zwei Kämpfe mit gleicher Saat verlaufen gleich
#     (Ausgang, Runden, Leben des Helden, Stand der Würfel am Ende).
# Alle Kämpfe laufen im selben Spiel (Wolf auf der Karte, Autopilot); vor jedem steht der Held wieder mit vollem Leben da.
# Gegenprobe: FESTE_SAAT_GEGENPROBE=1 setzt die Saat in 2. nicht; der Test muss rot sein.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/feste_saat.gd   (Ende 0 = alles richtig)

const SAAT := 4711
const BILDER_JE_S := 30.0
const BILDER_HOECHSTENS := 20000

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(was: String, gut: bool, wie := "") -> void:
	if not gut: fehler += 1; print("FALSCH %s %s" % [was, wie])
	else: print("ok %s %s" % [was, wie])

var spiel: Variant

## ein Kampf bis zum Ende; [saat] < 0: nicht gesetzt. -> {saat, ausgang, runden, leben, stand}
func _kampf(saat: int) -> Dictionary:
	spiel.probe_saat = (func() -> int: return saat) if saat >= 0 else Callable()
	var hw: BrsHeld = spiel.held_werte()
	hw.stufe = 20
	hw.leben = hw.max_leben()
	spiel._kampf_auf_karte("wolf", "NORMAL", null)
	var n := 0
	while (spiel.kampf == null or spiel.kampf.mars == null) and n < BILDER_HOECHSTENS:
		await process_frame
		n += 1
	var k: Variant = spiel.kampf
	if k == null or k.mars == null:
		pruefe("Kampf kommt", false)
		return {}
	k.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / BILDER_JE_S)
	var e := {"saat": int(k.mars.dice.rng.seed)}
	k.mars.set_autopilot(true)
	if not k.busy: k.go_on()
	while n < BILDER_HOECHSTENS:
		await process_frame
		n += 1
		if k.mars.outcome != "ONGOING" and not k.busy and not k.playing and k.beats.is_empty(): break
		if not k.busy and not k.playing and k.beats.is_empty() and k.mars.outcome == "ONGOING":
			k.mars.set_autopilot(true)
			if k.mars.pilot_next(): k.go_on()
			else:
				var ts: Array = k.mars.targets(k.mars.current())
				k.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	e["ausgang"] = String(k.mars.outcome)
	e["runden"] = int(k.mars.gk.runde) if k.mars.gk != null else 0
	e["leben"] = int(k.mars.lead().hp)
	e["stand"] = int(k.mars.dice.rng.state)
	k.finish()
	while spiel.kampf != null and n < BILDER_HOECHSTENS:
		await process_frame
		n += 1
	for i in 30: await process_frame
	return e

func _lauf() -> void:
	Engine.time_scale = 30.0
	Sprache.setze("de")
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var gegen := OS.get_environment("FESTE_SAAT_GEGENPROBE") == "1"
	var a: Dictionary = await _kampf(-1)
	var b: Dictionary = await _kampf(-1)
	if a.is_empty() or b.is_empty(): quit(1); return
	pruefe("ohne Saat würfelt das Spiel frei", a.saat != b.saat, "Würfelsaaten %d und %d" % [a.saat, b.saat])
	var c: Dictionary = await _kampf(-1 if gegen else SAAT)
	var d: Dictionary = await _kampf(-1 if gegen else SAAT)
	if c.is_empty() or d.is_empty(): quit(1); return
	pruefe("gesetzte Saat erreicht die Würfel", c.saat == SAAT and d.saat == SAAT, "%d und %d, gesetzt %d" % [c.saat, d.saat, SAAT])
	pruefe("gleiche Saat, gleicher Kampf", c == d, "%s | %s" % [c, d])
	print("FESTESAAT %d Fehler" % fehler)
	quit(1 if fehler else 0)
