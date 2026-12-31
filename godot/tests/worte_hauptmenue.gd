extends SceneTree
# Hauptmenü: kein Knopf abgeschnitten bei Systemschrift 1,0 / 1,15 / 1,3, deutsch und englisch (Bello 27.12., 16:22; Fund Frankfurt:
# „SPIELSTÄND“, „EINSTELLUN“, „ÜBER DAS SP“ bei 1,3). Bei 1,0 bleiben die Reihen 280 dp breit, zwei Knöpfe nebeneinander.
# K1-048 (Chef zu Build 334): dazu der Knopf „Spiel beenden“, ohne und mit Spielstand: genau einer, ohne Rahmen, mindestens 48 dp hoch,
# öffnet die eine Rückfrage (auch doppelt getippt), die Zurück-Taste nimmt sie wieder weg; bei Schrift 1,0 passt das Menü ohne Rollen.
# Aufruf: godot --headless --path godot -s res://tests/worte_hauptmenue.gd   Maßgeblich ist die Zeile WORTEHAUPTMENUE.

const P := preload("res://tests/worte_pruefer.gd")
const PLATZ := 4   # hier liegt der Spielstand des Tests, nur wenn der Rechner keinen hat; danach wieder weg
var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FALSCH ", was)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	Sprache.lade()
	Hauptmenue.vorspann_gezeigt = true
	var sv := P.bild(root)
	await beenden(sv)
	var breit := P.BILD.x - 48 * AktionsKnopf.DP   # Inhaltsbreite des Hauptmenüs (Rand 24 dp)
	for sprache in P.SPRACHEN:
		Sprache.setze(sprache)
		for faktor in P.FAKTOREN:
			P.schrift(faktor)
			var wo := "%s, Schrift %.2f" % [sprache, faktor]
			# das Hauptmenü, wie es ist (mit oder ohne Spielstand auf diesem Rechner)
			var hm := Hauptmenue.new(null)
			sv.add_child(hm)
			for i in 6: await process_frame
			for f in P.funde(hm.box): pruefe(false, "Hauptmenü (%s): %s" % [wo, f])
			hm.queue_free()
			await process_frame
			# die Reihe „Neues Spiel“ / „Spielstände“ steht nur mit Spielstand: hier eigens, ohne einen Spielstand zu schreiben
			var feld := VBoxContainer.new()
			feld.custom_minimum_size.x = breit
			sv.add_child(feld)
			var paar: Array = [Stil.knopf(Sprache.u("newGame"), func(): pass), Stil.knopf("Spielstände" if sprache == "de" else "Saved games", func(): pass)]
			var reihe: Control = Hauptmenue.knopfreihe(paar)
			feld.add_child(reihe)
			for i in 4: await process_frame
			for f in P.funde(feld): pruefe(false, "Reihe „Spielstände“ (%s): %s" % [wo, f])
			if faktor == 1.0:
				var a := paar[0] as Button
				var b := paar[1] as Button
				pruefe(is_equal_approx(a.global_position.y, b.global_position.y), "Reihe (%s) bei 1,0 nicht einzeilig" % sprache)
				pruefe(absf(b.get_global_rect().end.x - a.global_position.x - 280 * AktionsKnopf.DP) <= 2.0, "Reihe (%s) bei 1,0 nicht 280 dp breit: %d" % [sprache, int(b.get_global_rect().end.x - a.global_position.x)])
			feld.queue_free()
			await process_frame
	P.schrift(1.0)
	print("WORTEHAUPTMENUE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

## „Spiel beenden“ ohne und mit Spielstand, in jeder Sprache und Schriftgröße
func beenden(sv: SubViewport) -> void:
	var eigener := not Spielstand.gibt_es()   # einen fremden Spielstand auf diesem Rechner nie anfassen
	for mit in [false, true]:
		if mit and eigener:
			Spielstand.platz = PLATZ
			Spielstand.speichere(Zustand.new(), BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat"), {"karte": "village", "x": 6, "y": 6, "blick": "UP"})
		if not mit and not eigener:
			print("HINWEIS ohne Spielstand nicht geprüft: auf diesem Rechner liegt einer")
			continue
		for sprache in P.SPRACHEN:
			Sprache.setze(sprache)
			for faktor in P.FAKTOREN:
				P.schrift(faktor)
				for test in [false, true]:     # Chef 31.12., 11:06: auch mit Testmodus passt alles auf den Schirm
					Testmodus.an = test
					await _beenden_einmal(sv, "%s, Schrift %.2f, %s Spielstand%s" % [sprache, faktor, "mit" if mit else "ohne", ", Testmodus" if test else ""], sprache, faktor)
				Testmodus.an = false
	if eigener: Spielstand.loesche(PLATZ)

func _beenden_einmal(sv: SubViewport, wo: String, sprache: String, faktor: float) -> void:
	var hm := Hauptmenue.new(null)
	sv.add_child(hm)
	for i in 6: await process_frame
	for f in P.funde(hm.box): pruefe(false, "Hauptmenü (%s): %s" % [wo, f])
	var wort := "SPIEL BEENDEN" if sprache == "de" else "QUIT GAME"
	var da := hm.box.find_children("*", "Button", true, false).filter(func(b): return (b as Button).text == wort)
	pruefe(da.size() == 1, "%d Knöpfe „%s“ statt 1 (%s)" % [da.size(), wort, wo])
	print("HOEHE %s: Menü %d von %d" % [wo, int(hm.box.size.y), P.BILD.y])
	pruefe(hm.box.size.y <= P.BILD.y, "Menü höher als der Schirm (%s)" % wo)
	if da.size() == 1:
		var b := da[0] as Button
		pruefe(b.size.y >= 48 * AktionsKnopf.DP - 1.0, "Tippfläche nur %d hoch (%s)" % [int(b.size.y), wo])
		pruefe(b.get_theme_stylebox("normal") is StyleBoxEmpty, "Knopf mit Rahmen, so laut wie die anderen (%s)" % wo)
		pruefe(not is_instance_valid(hm.beenden_frage), "Rückfrage schon vor dem Tippen (%s)" % wo)
		b.pressed.emit()
		var erste := hm.beenden_frage
		b.pressed.emit()   # doppelt getippt
		await process_frame
		pruefe(is_instance_valid(erste) and erste.is_visible_in_tree(), "keine Rückfrage (%s)" % wo)
		pruefe(hm.beenden_frage == erste, "zweite Rückfrage bei doppeltem Tippen (%s)" % wo)
		pruefe(Zurueck.taste(self), "Zurück-Taste ohne Wirkung (%s)" % wo)
		await process_frame
		await process_frame
		pruefe(not is_instance_valid(erste), "Rückfrage bleibt nach Zurück stehen (%s)" % wo)
	hm.queue_free()
	await process_frame
