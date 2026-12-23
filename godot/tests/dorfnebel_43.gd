extends SceneTree
# 4.3 Nebel am Markt (Chef 22.12. über Sokrates, Nachtauftrag 2: „Nebel im Dorf nur abdunkeln statt schwarz“): im Dorf ist nie
# Gesehenes im Nebelbild so dunkel wie gesehen (Nebel.GESEHEN), nicht schwarz (1,0); im Wald und in der Höhle bleibt es schwarz.
# Ohne Bild. Braucht godot/daten wie im Bau. Massgeblich ist die Zeile DORFNEBEL43.

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

## Wert im Nebelbild mitten in der am weitesten vom Helden entfernten nie gesehenen Kachel (dort ohne weiche Kante)
func nie_gesehen_wert(spiel, nd: Nebel) -> Array:
	var h: Vector2i = spiel.held.kachel
	var best := Vector2i(-1, -1)
	var bd := -1
	for y in nd.hoehe:
		for x in nd.breite:
			var d := absi(x - h.x) + absi(y - h.y)
			if nd.nebel(x, y) == 0 and d > bd: bd = d; best = Vector2i(x, y)
	if best.x < 0: return [best, -1.0]
	return [best, nd.bild.get_pixel(best.x * Nebel.SUB + 1, best.y * Nebel.SUB + 1).r]

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	for ort in [["village", Vector2i(17, 14), true], ["forest", Vector2i(9, 30), false], ["cave", Vector2i(11, 15), false]]:
		spiel.betrete(ort[0], ort[1], "UP")
		for i in 5: await process_frame
		var nd: Nebel = spiel.nebel
		nd.vergiss()
		nd.neu = true
		for i in 5: await process_frame
		var w: Array = nie_gesehen_wert(spiel, nd)
		var soll: float = Nebel.GESEHEN if ort[2] else 1.0
		pruefe(w[0].x >= 0 and absf(float(w[1]) - soll) < 0.02, "%s: nie gesehen %s im Nebelbild %.2f, soll %.2f (%s)" % [ort[0], w[0], w[1], soll, "abgedunkelt" if ort[2] else "schwarz"])
	print("DORFNEBEL43 %d Fehler" % fehler)
	quit()
