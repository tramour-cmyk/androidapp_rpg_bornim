extends SceneTree
# 2097 (Fund Carla 2085, 30.11., 00:37): die Uhr der Orts- und Kampfblende zaehlte das lange erste Bild unter der Blende mit
# (ms += dt), kalt liefen die Worte in einem Bild ab. Ohne Bild: jede Art bekommt ein erstes Bild von 28 000 ms (kalt Dorf, Lavapipe)
# und dann Bilder zu 16 ms. Die Worte (bei(ms)[1] > 0,5) muessen danach mindestens maxf(mind_ms, lesen) stehen; ein ganzer Tipp
# beendet die Blende weiter sofort; der Hinterhalt hat die Worte ab dem ersten Bild. Dazu Zwischensequenz und Vorspann: das lange
# Bild ueberspringt kein Bild und keinen Teil des Vorspanns. Aufruf im Ordner godot: headless, -s res://tests/blendenuhr_2097.gd

const LANG := 28.0
const BILD := 0.016
const TOLERANZ := 50.0           # hoechstens ein gedeckeltes Bild (Bildzeit.DECKEL_MS)

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut  " if ok else "FALSCH ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

## Bilder zu 16 ms nach dem langen Bild, bis die Blende vorbei ist: [ms Worte > 0,5, ms bis vorbei]
func laeuft(b: Control, erstes := LANG) -> Array:
	b.set_process(false)          # die Uhr nur von Hand, wie die Engine sie mit dt ruft
	b._process(erstes)
	var steht := 0.0
	var real := 0.0
	while real < 30000.0:
		if float(b.worte.modulate.a) > 0.5: steht += BILD * 1000.0
		if float(b.modulate.a) <= 0.0: break
		b._process(BILD)
		real += BILD * 1000.0
	return [steht, real]

func zufall() -> RandomNumberGenerator:
	var z := RandomNumberGenerator.new()
	z.seed = 2097                 # dieselben Saetze mit und ohne langes Bild
	return z

func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	root.size = Vector2i(1080, 2340)
	var faelle := [
		["Ortsblende FULL", func(): return Ortsblende.new("FULL", "Flüsterwald", Ortsblende.daten().get("orte", {}).get("forest", [{}])[0].get("text", null))],
		["Ortsblende NAME", func(): return Ortsblende.new("NAME", "Bornim", null)],
		["Kampfblende FIGHT", func(): return Kampfblende.new("NORMAL", {"id": "rat", "name": "Ratte"}, zufall())],
		["Kampfblende FIGHT_SHORT", func(): return Kampfblende.new("NORMAL", {"id": "rat", "name": "Ratte"}, zufall())],
		["Kampfblende AMBUSH", func(): return Kampfblende.new("AMBUSHED", {"id": "wolf", "name": "Wolf", "rudel": true}, zufall())],
		["Kampfblende BOSS", func(): return Kampfblende.new("NORMAL", {"id": "krogg", "name": "Krogg", "boss": true}, zufall())],
	]
	# Soll: so lange wie ohne langes Bild (nur Bilder zu 16 ms), weniger hoechstens ein gedeckeltes Bild. maxf(mind_ms, lesen) steht
	# daneben: die Worte stehen auch ohne langes Bild nur maxf(mind_ms, lesen) + aus_ms/2 - ein_ms/2 ueber 0,5 (Ein- und Ausblenden)
	for ref in [true, false]:
		Kampfblende.gesehen = {}
		Kampfblende.letzter = null
		Kampfblende.letzter_gegner = null
		for f in faelle:
			var b: Control = f[1].call()
			root.add_child(b)
			var soll := maxf(float(b.art["mind_ms"]), float(b.lesen))
			var r := laeuft(b, BILD if ref else LANG)
			if ref: f.append(r[0])
			else:
				pruefe(r[0] >= float(f[2]) - TOLERANZ, "%s (%s): nach dem langen Bild stehen die Worte %d ms, ohne langes Bild %d ms; maxf(mind_ms, lesen) %d ms; Blende %d ms" % [f[0], b.art_name, int(r[0]), int(f[2]), int(soll), int(r[1])])
			b.queue_free()
	# Hinterhalt: die Worte gleich im ersten Bild (ein_ms 0)
	var h := Kampfblende.new("AMBUSHED", {"id": "wolf", "name": "Wolf"}, RandomNumberGenerator.new())
	root.add_child(h)
	h.set_process(false)
	h._process(LANG)
	pruefe(float(h.worte.modulate.a) > 0.99, "Hinterhalt: Worte im ersten Bild voll da (%.2f)" % h.worte.modulate.a)
	h.queue_free()
	# 619: ein ganzer Tipp beendet sie weiter sofort, auch nach dem langen Bild
	for art in ["Ortsblende", "Kampfblende"]:
		var b: Control = Ortsblende.new("FULL", "Flüsterwald", null) if art == "Ortsblende" else Kampfblende.new("NORMAL", {"id": "wolf", "name": "Wolf"}, RandomNumberGenerator.new())
		root.add_child(b)
		b.set_process(false)
		b._process(LANG)
		b._process(BILD)
		b.tippt = true
		var t0: float = b.ms
		b._process(BILD)
		pruefe(b.verlassen >= 0.0 and b.verlassen <= t0 + BILD * 1000.0 + 0.01, "%s: Tipp beendet sie im naechsten Bild (verlassen %.0f, Uhr %.0f)" % [art, b.verlassen, t0])
		b.queue_free()
	# Zwischensequenz: das lange erste Bild ueberspringt kein Bild (die Uhr bleibt im ersten)
	if Zwischenbild.da():
		var z := Zwischenbild.new("intro")
		root.add_child(z)
		z.set_process(false)
		z._process(LANG)
		pruefe(int(z.bild_bei(z.ms)["bild"]) == 0, "Zwischensequenz: nach dem langen Bild noch Bild 1 (Uhr %.0f ms)" % z.ms)
		z.queue_free()
		# Vorspann: das lange Bild ueberspringt Firma und Name nicht
		Hauptmenue.vorspann_gezeigt = false
		var m := Hauptmenue.new(null)
		root.add_child(m)
		m.set_process(false)
		m.vorspann_ms = 0.0
		m._process(LANG)
		pruefe(not m.vorspann.is_empty() and m.vorspann_ms < float(Zwischenbild.daten()["vorspann"]["name_ms"]), "Vorspann: nach dem langen Bild noch vor dem Namen (Uhr %.0f ms)" % m.vorspann_ms)
		m.queue_free()
	print("BLENDENUHR2097 %s" % ("gut" if fehler == 0 else "%d Fehler" % fehler))
	await process_frame
	await process_frame
	ModellSpeicher.leeren()
	for hs in HeldFigur.haare_szenen.values():
		if is_instance_valid(hs): hs.free()
	HeldFigur.haare_szenen.clear()
	if is_instance_valid(HeldFigur.bew_sk):
		HeldFigur.bew_sk.free()
		HeldFigur.bew_sk = null
	quit(1 if fehler > 0 else 0)

