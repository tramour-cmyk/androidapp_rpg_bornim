extends SceneTree
# Dorfhund R5b: 3 Dorfplaetze aus figuren.json (FigurenKatalog) auf begehbarem TIERBODEN,
# Wegfindung ueber feste Wege zwischen allen 3 Plaetzen und volle Zustandsfolge aller 9 Clips
# (Schlafen, Aufstehen, Strecken, Stehen, Wedeln, Gehen, Hinsetzen, Sitzen, Hinlegen).
# Mit lokalem kauf_hund-braun.bin wird auch das echte Modell samt 9 Clips und Atem geprueft;
# ohne Kaufpaket prueft der Test im Fallback, damit der WSL-Kerntest gruen bleibt.
# Aufruf: im Ordner godot mit -s res://tests/hund_dorf_test.gd

const CLIPS_SOLL := ["Stehen", "Gehen", "Wedeln", "Hinsetzen", "Sitzen", "Hinlegen", "Schlafen", "Strecken", "Aufstehen"]

var fehler := 0


func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok:
		fehler += 1


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var kat: Dictionary = FigurenKatalog.figur("dorftiere", "hund")
	pruefe(not kat.is_empty(), "Katalog dorftiere.hund vorhanden")
	if kat.is_empty():
		print("HUNDDORF %d Fehler" % fehler)
		quit(1)
		return
	var stellen: Array = kat.get("stellen", {}).get("village", [])
	pruefe(stellen.size() == 3, "3 Dorfplaetze in figuren.json: %d" % stellen.size())
	pruefe(bool(kat.get("einzeln", false)) and not bool(kat.get("flieht", true)), "einzeln=true und flieht=false")
	var verh: Dictionary = kat.get("verhalten", {})
	for schluessel in ["schlaf_s", "sitz_s", "wedel_s", "steh_s", "warte_blockiert_s", "schlaf_blick", "wedel_abstand", "dauern"]:
		pruefe(verh.has(schluessel), "figuren.json verhalten.%s vorhanden" % schluessel)

	var k := Karte.lade("village")
	var plaetze: Array[Vector2i] = []
	for p in stellen:
		var t := Vector2i(int(p[0]), int(p[1]))
		plaetze.append(t)
		pruefe(Leute.tierboden(k, t), "Platz %s auf begehbarem TIERBODEN (%s)" % [t, k.zeichen(t)])

	for i in plaetze.size():
		var a := plaetze[i]
		var b := plaetze[(i + 1) % plaetze.size()]
		var w := k.weg(a, b)
		pruefe(w.size() >= 2 and w[0] == a and w[w.size() - 1] == b, "Weg %s -> %s (%d Schritte)" % [a, b, w.size()])

	var welt := Node3D.new()
	root.add_child(welt)
	var held := Node3D.new()
	held.position = k.kachel_pos(plaetze[0] + Vector2i(-10, 0))
	welt.add_child(held)

	Leute.still = false
	var hat_kauf := FileAccess.file_exists("res://daten/dorftiere/kauf_hund-braun.bin")
	var h: Leute = null
	if hat_kauf:
		var hunde := Leute.dorftiere(k, held).filter(func(l): return String(l.daten.get("tier", "")) == "hund")
		pruefe(hunde.size() == 1, "Leute.dorftiere erzeugt genau 1 Hund (%d)" % hunde.size())
		if not hunde.is_empty():
			h = hunde[0]
			welt.add_child(h)
	else:
		print("HUNDDORF ohne Kaufpaket: Fallback-Pruefung mit Katalogdaten")
		h = Leute.new(k, {
			"id": "hund1",
			"x": plaetze[0].x,
			"y": plaetze[0].y,
			"blick": "DOWN",
			"streifen": 2,
			"tier": "hund",
			"fell": "braun",
			"datei": "res://daten/dorftiere/kauf_hund-braun.bin",
			"info": "res://daten/dorftiere/kauf_hund-info.json",
			"tier_runde": stellen,
			"tier_verhalten": kat.get("verhalten", {}),
		}, held)
		welt.add_child(h)

	if h == null:
		pruefe(false, "Dorfhund erstellt")
		print("HUNDDORF %d Fehler" % fehler)
		welt.queue_free()
		quit(1)
		return

	await process_frame
	h.set_process(false)

	if hat_kauf:
		pruefe(h.modell != null, "Hundemodell kauf_hund-braun.bin geladen")
		pruefe(h.anim != null, "AnimationPlayer vorhanden")
		if h.anim != null:
			var fehlend := CLIPS_SOLL.filter(func(c): return not h.anim.has_animation(c))
			pruefe(fehlend.is_empty(), "alle 9 Clips im GLB: %s" % [fehlend])
		pruefe(h.modell != null and h.modell.find_child("Atem", true, false) != null, "Atem-Schicht am Hund")
		pruefe(h.leib <= 0.7, "Hund nutzt tierboden (leib=%.3f <= 0.7)" % h.leib)

	pruefe(h.kachel == plaetze[0] and h.pause == "Schlafen", "startet schlafend an Platz 0 %s (pause=%s)" % [h.kachel, h.pause])

	var besucht := {h.kachel: true}
	var zustaende := {h.pause: true}
	var unzulaessig := []
	var spruenge := 0
	var vorher: Vector3 = h.position
	var dt := 0.1
	var max_schritt: float = maxf(h.gang, 0.5) * Leute.TEMPO * dt + 0.05

	# Erste Phase mit fernem Helden (Stehen), an Platz 1 mit nahem Helden (Wedeln), danach wieder fern
	for schritt in 2800:
		if not zustaende.has("Wedeln") and h.kachel == plaetze[1]:
			held.position = k.kachel_pos(plaetze[1] + Vector2i(1, 0))
		elif zustaende.has("Wedeln"):
			held.position = k.kachel_pos(plaetze[0] + Vector2i(-10, 0))
		h._process(dt)
		zustaende[h.pause] = true
		var pk := k.pos_kachel(h.position)
		if not k.begehbar(pk):
			unzulaessig.append(pk)
		if h.position.distance_to(vorher) > max_schritt:
			spruenge += 1
		vorher = h.position
		if h.pause == "Schlafen" and h.kachel in plaetze:
			besucht[h.kachel] = true

	pruefe(unzulaessig.is_empty(), "betritt nur begehbare Kacheln (Verstoesse: %d)" % unzulaessig.size())
	pruefe(spruenge == 0, "keine Teleport-Spruenge (%d)" % spruenge)
	pruefe(besucht.size() == 3, "alle 3 Dorfplaetze schlafend besucht: %s" % [besucht.keys()])
	var fehlende_zustaende := CLIPS_SOLL.filter(func(c): return not zustaende.has(c))
	pruefe(fehlende_zustaende.is_empty(), "alle 9 Zustaende durchlaufen (fehlend: %s)" % [fehlende_zustaende])

	# Chef 28.12., 14:10 („eckige Bade … die gleiche Frage stellt sich natürlich dann beim Hund“): er geht, wohin er schaut, biegt im
	# Bogen ab und hält nicht an jeder Kachel; Maß ist die Katze (katze_gasthaus_test)
	var grad_max := float(verh.get("laufrichtung_max_grad", 20.0))
	var schraeg := 0.0
	var knick := 0.0
	var richtung := INF
	var halte := 0
	held.position = k.kachel_pos(Vector2i(2, 24))
	var fein := 1.0 / 30.0
	for _i in int(180.0 / fein):
		vorher = h.position
		h._process(fein)
		var gang_m: Vector3 = h.position - vorher
		if Vector2(gang_m.x, gang_m.z).length() < 0.001:
			if richtung != INF: halte += 1
			richtung = INF
			continue
		var r := atan2(gang_m.x, gang_m.z)
		schraeg = maxf(schraeg, absf(rad_to_deg(angle_difference(r, h.rotation.y))))
		if richtung != INF: knick = maxf(knick, absf(rad_to_deg(angle_difference(richtung, r))))
		richtung = r
	pruefe(schraeg <= grad_max, "geht, wohin er schaut: Laufrichtung höchstens %.0f Grad neben dem Blick (%.0f Grad)" % [grad_max, schraeg])
	pruefe(knick <= grad_max, "biegt im Bogen ab: Laufrichtung springt je Bild höchstens %.0f Grad (%.0f Grad)" % [grad_max, knick])
	pruefe(halte <= plaetze.size() * 3, "läuft in einem Zug zum Platz, ohne Halt an jeder Kachel (%d Halte in 180 s)" % halte)

	if h.anim != null:
		var falsch := {}
		for _i in int(90.0 / fein):
			h._process(fein)
			if h.ziel.x < 0 and h.pause != "Gehen" and absf(h.anim.get_playing_speed() - 1.0) > 0.01: falsch[h.pause] = h.anim.get_playing_speed()
		pruefe(falsch.is_empty(), "ruht in seinem eigenen Tempo %s" % falsch)

	print("HUNDDORF %s (%s), %d Fehler" % ["gut" if fehler == 0 else "FALSCH", "mit Kaufmodell" if hat_kauf else "Fallback", fehler])
	welt.queue_free()
	await process_frame
	ModellSpeicher.leeren()
	quit(1 if fehler > 0 else 0)
