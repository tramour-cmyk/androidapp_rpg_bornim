extends SceneTree
# Reiter Held: kein Wort abgeschnitten bei Systemschrift 1,0 / 1,15 / 1,3, deutsch und englisch (Bello 27.12., 16:22; Fund Frankfurt:
# „Wahrnehm…“ bei 1,3). Bei 1,0 stehen die Grundwerte, wo sie standen (Name, Wert, Bonus je ein Drittel der Zeile).
# Aufruf: godot --headless --path godot -s res://tests/worte_held.gd   Maßgeblich ist die Zeile WORTEHELD.

const P := preload("res://tests/worte_pruefer.gd")
var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FALSCH ", was)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	Sprache.lade()
	var sv := P.bild(root)
	var z := Zustand.new()
	z.name = "Falk"
	var hw := BrsHeld.fuer_spiel("Falk", "Mensch", "Wachsoldat", z.neue_uid)
	z.brs = BrsHeld.neu("Mensch", "Wachsoldat").als_daten()
	for sprache in P.SPRACHEN:
		Sprache.setze(sprache)
		for faktor in P.FAKTOREN:
			P.schrift(faktor)
			var wo := "%s, Schrift %.2f" % [sprache, faktor]
			var ebene := CanvasLayer.new()
			sv.add_child(ebene)
			var m := Menue.new(hw, z)
			ebene.add_child(m)
			m.reiter = "held"; m.baue()
			for i in 4: await process_frame
			for f in P.funde(m): pruefe(false, "Reiter Held (%s): %s" % [wo, f])
			if faktor == 1.0:
				# der Wert steht ein Drittel der Zeile rechts vom Namen, wie vor der Behebung
				var b := m.inhalt.find_child("Ausruestung_" + String(BrsHeld.grundwerte()[0]), true, false) as Control
				var zeile := b.get_parent() as Control
				var wert := zeile.get_child(1) as Control
				pruefe(absf(wert.position.x - zeile.size.x / 3.0) <= 2.0, "Reiter Held (%s): Wert bei 1,0 verschoben (%d statt %d)" % [sprache, int(wert.position.x), int(zeile.size.x / 3.0)])
			ebene.queue_free()
			await process_frame
	P.schrift(1.0)
	print("WORTEHELD %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
