extends SceneTree
# Landkarte: Ortsnamen im Rahmen (Chef 27.12., Bild vom Handy: „Tiefer Flüsterwald“ läuft rechts in den Kartenrahmen, das „d“ sitzt
# auf der Rahmenlinie). Der Name steht mittig auf schrift_x (daten/kartenblatt.json land.orte); kartenreiter.gd hält ihn nur vier dp
# vom Bildrand, die innere Rahmenlinie liegt weiter innen.
# Ohne Bildschirm: das echte Menü, Reiter Karte, Landkarte; für jeden Ort, deutsch und englisch, bei zwei Schirmverhältnissen:
# der Name, mittig auf schrift_x gesetzt, liegt ganz zwischen den inneren Rahmenlinien (ohne dass die Klemme im Code greifen muss)
# und über dem unteren, unter dem oberen Rahmen.
# Nicht geprüft: ob ein Name ein Kartenzeichen verdeckt (am Bild geprüft, C:\Bornim\ergebnisse\landkarte_name), das Handy.
# Bei großer Schrift des Handys (Faktor 1,3) wird nur gemeldet (Zeile „MELDET“): dort hilft nur die Klemme in kartenreiter.gd.
# Zeile „LANDKARTENAME n Fehler, …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless -s res://tests/landkarte_name.gd

const SCHIRME := [Vector2i(1080, 2340), Vector2i(1080, 1920)]
const SCHRIFTEN := [1.0, 1.3]
const RAHMEN_BILDPUNKTE := 20.0   # die innere Rahmenlinie liegt 19 Bildpunkte vom Rand des Kartenbilds (gemessen an daten/land-00.bild, 600 breit)
var fehler := 0
var faelle := 0
var meldet := 0


func _initialize() -> void: _lauf.call_deferred()


func _lauf() -> void:
	var sprache0: String = Sprache.lang
	var sp0 := Stil.SP
	var hw := BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	var z := Zustand.new()
	var land: Dictionary = Kartenreiter.blatt().get("land", {})
	for w in land.get("wild", []): z.setze("besucht:" + String(w))   # jeder Ort bekannt: sein Name steht da, kein „?“
	for schirm in SCHIRME:
		DisplayServer.window_set_size(schirm)
		root.size = schirm
		for faktor in SCHRIFTEN:
			Stil.schriftfaktor = faktor
			Stil.SP = sp0 * float(faktor)
			var m := Menue.new(hw, z)
			m.ort = {"karte": "land"}     # kein Blatt mit dieser Kennung: der Reiter zeigt die Landkarte
			m.reiter = "karte"
			root.add_child(m)
			for i in 4: await process_frame
			var reiter: Kartenreiter = null
			for c in m.find_children("*", "", true, false):
				if c is Kartenreiter: reiter = c
			if reiter == null or not reiter.uebersicht or reiter.flaeche == null or reiter.flaeche.tex == null:
				print("FEHLER Landkarte nicht aufgebaut (Reiter %s)" % reiter); fehler += 1
				m.queue_free(); await process_frame
				continue
			var fl = reiter.flaeche
			var innen: float = RAHMEN_BILDPUNKTE / fl.fein
			var links: float = fl.an(innen, 0).x
			var rechts: float = fl.an(float(land["breite"]) - innen, 0).x
			var oben: float = fl.an(0, innen).y
			var unten: float = fl.an(0, float(land["hoehe"]) - innen).y
			var f := Kartenreiter.hand()
			var gr := int(round(16 * Stil.SP))
			for sp in land.get("orte", []):
				for l in ["de", "en"]:
					Sprache.lang = l
					var t: String = Sprache.t(sp["name"])
					var g := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr)
					var x0: float = fl.an(float(sp["schrift_x"]), 0).x - g.x / 2
					var y0: float = fl.an(0, float(sp["schrift_y"])).y
					faelle += 1
					if x0 >= links and x0 + g.x <= rechts and y0 >= oben and y0 + g.y <= unten: continue
					var was := "„%s“ (%s), Schirm %d×%d, Schrift %.1f: Name %.0f–%.0f, Rahmen innen %.0f–%.0f" % [t, l, schirm.x, schirm.y, faktor, x0, x0 + g.x, links, rechts]
					if is_equal_approx(faktor, 1.0):
						print("FEHLER ", was); fehler += 1
					else:
						print("MELDET ", was); meldet += 1
			m.queue_free()
			await process_frame
	Sprache.lang = sprache0
	Stil.schriftfaktor = 1.0
	Stil.SP = sp0
	print("LANDKARTENAME %d Fehler, %d Fälle, %d meldend" % [fehler, faelle, meldet])
	quit(1 if fehler > 0 else 0)
