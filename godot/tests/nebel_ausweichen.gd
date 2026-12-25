extends SceneTree
# Fund Offenbach (W3, 25.12.): Leute im Nebel wichen einander nicht aus. frei_fuer_mich und steht_dort (skripte/leute.gd) fragten
# visible; das hieß bei 390 „da und nicht im Haus“, seit 505 setzt spiel.gd es auch nach der Sicht des Helden (Nebel). Zwei Leute
# außer Sicht standen so auf derselben Kachel. Jetzt zählt, wer da und nicht im Haus ist.
# Prüft im Dorf, Held weit weg, Sichtlinie an: zwei Bewohner stehen im Nebel (nicht zu sehen). Die Kachel des einen ist für den
# anderen nicht frei, auch nicht, wenn jener erst dorthin geht; steht_dort meldet ihn. Ohne ihn ist die Kachel frei (die Prüfung
# misst ihn, nicht den Boden). Wer nach der Geschichte fort ist (da) oder im Haus (drinnen), ist weiter nicht im Weg. In Sicht
# (Sichtlinie aus) gilt dasselbe. Danach laufen alle eine Weile: nie stehen zwei auf derselben Kachel.
# Gegenprobe (am Rechner): mit l.visible statt „l.da and not l.drinnen“ in beiden Funktionen wird der Test rot.
# Ausgabe „NEBELAUSWEICHEN n Fehler“, Ende 1 bei Fehlern.
#   ~/godot/godot --headless --path . -s res://tests/nebel_ausweichen.gd

const SCHNELL := 8.0                   # die Uhr des Tests läuft so viel schneller
const LAUF_S := 60.0                   # so lange (Testuhr) laufen alle
const HELD := Vector2i(2, 2)           # Dorf, Nordwestecke: weit weg von den Bewohnern
const WEIT := 8                        # Kacheln: so weit vom Helden steht, wer für die Probe taugt
var spiel
var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok: fehler += 1
	print(("ok      " if ok else "FEHLER  ") + was)

func _initialize() -> void:
	_lauf.call_deferred()

func alle() -> Array:
	return spiel.leute.get_children().filter(func(l): return l is Leute and not l.is_queued_for_deletion())

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	Testmodus.alles_sichtbar = false
	spiel.betrete("village", HELD, "RIGHT")
	for i in 20: await process_frame
	var h: Vector2i = spiel.held_kachel() if spiel.has_method("held_kachel") else HELD
	# zwei Bewohner (keine Tiere: für die gilt zusätzlich der Tierboden) außer Sicht, weit weg vom Helden
	var im_nebel := alle().filter(func(l): return not l.daten.has("tier") and l.da and not l.drinnen and not l.visible and absi(l.kachel.x - h.x) + absi(l.kachel.y - h.y) >= WEIT)
	pruefe(im_nebel.size() >= 2, "Dorf, Held bei %s: Bewohner im Nebel (da, nicht im Haus, nicht zu sehen): %d" % [h, im_nebel.size()])
	if im_nebel.size() < 2:
		print("NEBELAUSWEICHEN %d Fehler" % fehler)
		quit(1)
		return
	var a: Leute = im_nebel[0]
	var b: Leute = im_nebel[1]
	for l in alle(): l.set_process(false)   # alle stehen: die Probe stellt die Lage selbst
	var t: Vector2i = b.kachel
	var b_ziel: Vector2i = b.ziel
	b.ziel = Vector2i(-1, -1)
	print("NEBELAUSWEICHEN %s fragt nach der Kachel %s von %s" % [a.daten.get("id", "?"), t, b.daten.get("id", "?")])
	# 1. Grundlage: ohne b ist die Kachel für a frei
	b.kachel = Vector2i(-9, -9)
	pruefe(a.frei_fuer_mich(t) and not a.steht_dort(t), "ohne den anderen ist die Kachel frei")
	b.kachel = t
	# 2. im Nebel: b steht dort
	pruefe(not b.visible and not a.visible, "beide sind nicht zu sehen (Nebel)")
	pruefe(not a.frei_fuer_mich(t), "Nebel: die Kachel, auf der ein anderer steht, ist nicht frei")
	pruefe(a.steht_dort(t), "Nebel: steht_dort meldet den anderen")
	# 3. im Nebel: b geht erst dorthin
	b.kachel = Vector2i(-9, -9)
	b.ziel = t
	pruefe(not a.frei_fuer_mich(t), "Nebel: die Kachel, zu der ein anderer geht, ist nicht frei")
	pruefe(not a.steht_dort(t), "Nebel: wer erst dorthin geht, steht dort nicht")
	b.kachel = t
	b.ziel = Vector2i(-1, -1)
	# 4. wer fort ist oder im Haus, ist nicht im Weg (390)
	b.da = false
	pruefe(a.frei_fuer_mich(t) and not a.steht_dort(t), "wer nach der Geschichte fort ist (da), ist nicht im Weg")
	b.da = true
	b.drinnen = true
	pruefe(a.frei_fuer_mich(t) and not a.steht_dort(t), "wer im Haus ist (drinnen), ist nicht im Weg")
	b.drinnen = false
	# 5. in Sicht gilt dasselbe
	Testmodus.alles_sichtbar = true
	for i in 3: await process_frame
	pruefe(b.visible and not a.frei_fuer_mich(t) and a.steht_dort(t), "Sichtlinie aus (zu sehen): die Kachel ist ebenso nicht frei")
	Testmodus.alles_sichtbar = false
	b.ziel = b_ziel
	for l in alle(): l.set_process(true)
	for i in 3: await process_frame

	# 6. alle laufen im Nebel: nie stehen zwei auf derselben Kachel
	Engine.time_scale = SCHNELL
	var doppelt := {}
	var ungesehen := 0
	var ab := Time.get_ticks_msec()
	while (Time.get_ticks_msec() - ab) * 0.001 * SCHNELL < LAUF_S:
		await process_frame
		var auf := {}
		for l in alle():
			if not l.da or l.drinnen or l.ziel.x >= 0: continue
			if not l.visible: ungesehen += 1
			if auf.has(l.kachel): doppelt["%s und %s auf %s" % [auf[l.kachel].daten.get("id", "?"), l.daten.get("id", "?"), l.kachel]] = true
			auf[l.kachel] = l
	Engine.time_scale = 1.0
	pruefe(ungesehen > 0, "Lauf %d s: Leute standen dabei im Nebel" % int(LAUF_S))
	pruefe(doppelt.is_empty(), "Lauf %d s: nie stehen zwei auf derselben Kachel: %s" % [int(LAUF_S), doppelt.keys().slice(0, 4)])
	print("NEBELAUSWEICHEN %d Fehler" % fehler)
	quit(1 if fehler else 0)
