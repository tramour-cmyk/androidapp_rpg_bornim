extends SceneTree
# 966 (DESIGN-BRS.md 8 „Kochen“; Chef 28.12., 18:46: Braten „willentlich auslösen … nicht die automatisch geschieht“): die Rast lässt rohes
# Fleisch roh; „Braten (Kochen)“ steht nur mit rohem Fleisch im Rastfeld am Feuer; ein Ring für alle Stücke: im Fenster gelingt es,
# daneben verkohlt ein Stück; Übung einmal je Mahlzeit; über dem Rang des Rezepts ohne Ring, höchstens ein Zehntel; Essen im
# selben Feld. Texte 972. Ohne Bild. Aufruf im Ordner godot: -s res://tests/braten_966.gd -> „BRATEN966 n Fehler“

var fehler := 0

func pruefe(was: String, ist: Variant, soll: Variant) -> void:
	if ist != soll:
		fehler += 1
		print("FEHLER ", was, ": ", ist, " statt ", soll)

func _initialize() -> void: _lauf.call_deferred()

func neu(kochen: int, fleisch: int) -> Array:
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	z.brs = {"fertigkeiten": {"Kochen": kochen}}
	hw.geuebt = z.fertigkeiten_stand()["werte"]
	z.dazu("raw_meat", fleisch)
	return [z, hw]

func ids(f: Node) -> Array:
	return f.find_children("*", "PanelContainer", true, false).filter(func(p: Node) -> bool: return p.has_meta("id")).map(func(p: Node) -> String: return String(p.get_meta("id")))

func band_breite(ring: float, fenster: float) -> float:
	var r := Bratring.new()
	root.add_child(r)
	r.set_process(false)
	r.lauf(ring, fenster, Vector3.INF)
	var b: Vector2 = r.band_radien()
	r.free()
	return b.y - b.x

## K1-140: was im gezeichneten Band liegt, gilt als Treffer, was daneben liegt nicht; hinein (Kochen, Schmieden) und hinaus (Brauen)
func band_ist_toleranz() -> void:
	for fall: Array in [[900.0, 100.0], [700.0, 95.0], [2004.0, 316.0]]:
		for hinaus: bool in [false, true]:
			var falsch := []
			var treffer := 0
			for ms in range(0, int(fall[0] + fall[1]), 7):
				var r := Bratring.new()
				root.add_child(r)
				r.set_process(false)
				var aus := []
				r.getippt.connect(func(g: bool) -> void: aus.append(g))
				r.lauf(fall[0], fall[1], Vector3.INF)
				r.starte(fall[0], fall[1], Vector3.INF, hinaus)
				r.t_ms = ms
				var b: Vector2 = r.band_radien()
				var im_band: bool = r.radius(r.t_ms) >= b.x and r.radius(r.t_ms) <= b.y
				r.tippe()
				treffer += 1 if aus[0] else 0
				if aus[0] != im_band: falsch.append(ms)
				if not r.band: falsch.append("kein Band")
				r.free()
			pruefe("Band = Toleranz, %s hinaus %s" % [fall, hinaus], [falsch, treffer > 0], [[], true])
	# die Schlösser bleiben, wie sie sind (ohne Band): sie nennen die Richtung selbst
	var s := Bratring.new()
	root.add_child(s)
	s.lauf(1000.0, 150.0, Vector3.INF, false)
	pruefe("Schloss ohne Band", [s.band, s.nach_aussen], [false, false])
	s.lauf(1000.0, 150.0, Vector3.INF, true)
	pruefe("Schloss hinaus ohne Band", [s.band, s.nach_aussen], [false, true])
	s.free()

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	var w := Rast.braten_werte()
	var hier := {"karte": "forest", "x": 10, "y": 12, "blick": "UP"}
	# die Rast brät nichts
	var n := neu(0, 3)
	var z: Zustand = n[0]
	var hw: BrsHeld = n[1]
	for art: String in ["kurz", "lang"]: Rast.rasten(z, hw, art, "feuer", hier)
	pruefe("Rast laesst roh", [z.anzahl("raw_meat"), z.anzahl("roast_meat")], [3, 0])
	# gelungen: alle Stücke, Übung einmal
	pruefe("gut Text", Rast.braten(z, hw, true), "Außen knusprig, innen saftig: Gebratenes Fleisch ×3.")
	pruefe("gut Stuecke", [z.anzahl("raw_meat"), z.anzahl("roast_meat")], [0, 3])
	pruefe("Uebung einmal je Mahlzeit", float(z.fert["uebung"]["Kochen"]), float(w["uebung"]))
	pruefe("ohne Fleisch nichts", [Rast.braten(z, hw, true), z.anzahl("roast_meat")], ["", 3])
	z.dazu("raw_meat", 1)
	pruefe("einzeln ohne Anzahl", Rast.braten(z, hw, true).split("\n")[0].ends_with(": Gebratenes Fleisch."), true)
	# daneben: ein Stück weg, der Rest roh, keine Übung
	n = neu(0, 3); z = n[0]; hw = n[1]
	pruefe("verkohlt Text", Rast.braten(z, hw, false), "Zu lange. Das Fleisch ist schwarz und hart wie Rinde.")
	pruefe("verkohlt Stuecke", [z.anzahl("raw_meat"), z.anzahl("roast_meat")], [3 - int(w["verlust"]), 0])
	pruefe("verkohlt ohne Uebung", (z.fert["uebung"] as Dictionary).has("Kochen"), false)
	pruefe("Wortlaut wechselt", Rast.braten(z, hw, false) != "Zu lange. Das Fleisch ist schwarz und hart wie Rinde.", true)
	z.dazu("raw_meat", 1)
	pruefe("zu frueh sagt nicht „Zu lange“", Rast.braten(z, hw, false, true), "Die Flamme schlägt hoch, und das Stück verkohlt.")
	# Rang: Anfänger mit Ring, Geselle ohne und mit einem Zehntel
	pruefe("Anfaenger mit Ring", [Rast.braet_leicht(neu(0, 1)[1]), Rast.braet_leicht(neu(24, 1)[1])], [false, false])
	n = neu(25, 2); z = n[0]; hw = n[1]
	pruefe("Geselle ohne Ring", Rast.braet_leicht(hw), true)
	pruefe("leicht Text", Rast.braten(z, hw, true), "Das kannst du im Schlaf: Gebratenes Fleisch ×2.")
	pruefe("leicht Uebung", snappedf(float(z.fert["uebung"]["Kochen"]), 0.001), snappedf(float(w["uebung"]) * 0.1, 0.001))
	pruefe("Fenster waechst", Rast.braten_fenster(neu(24, 1)[1]) > Rast.braten_fenster(neu(0, 1)[1]), true)
	# Chef 29.12., 15:36: schlecht heißt schneller Ring, gut heißt langsamer; 16:00: 1,5 s „immer noch zu langsam“, darum 1 s, bei Kochen 24 etwa 2 s
	var ringe := [0, 1, 10, 24].map(func(k: int) -> float: return Rast.braten_ring(neu(k, 1)[1]))
	pruefe("Ring wird mit Kochen langsamer %s" % [ringe], ringe[0] < ringe[1] and ringe[1] < ringe[2] and ringe[2] < ringe[3], true)
	pruefe("Ring bei Kochen 0 hoechstens 1 s %s" % [ringe], ringe[0] <= 1000.0, true)
	pruefe("Ring bei Kochen 24 etwa 2 s %s" % [ringe], absf(ringe[3] - 2000.0) <= 100.0, true)
	# K1-140 (Chef 01.01., 👍 454514483): am Anfang knackig, nie leichter als vorher, mit Kochen wird das Band sichtbar breiter; Mass ist das
	# leichte Schloss (1,0 s und 150 ms bei Können 10)
	var fe := [0, 10, 24].map(func(k: int) -> float: return Rast.braten_fenster(neu(k, 1)[1]))
	pruefe("Fenster bei Kochen 0 enger als am leichten Schloss bei 10 %s" % [fe], fe[0] < 150.0, true)
	pruefe("Fenster bei 0, 10, 24 enger als vor K1-140 %s" % [fe], fe[0] < 260.0 and fe[1] < 360.0 and fe[2] < 500.0, true)
	var breit := [0, 10, 24].map(func(k: int) -> float: return band_breite(Rast.braten_ring(neu(k, 1)[1]), Rast.braten_fenster(neu(k, 1)[1])))
	pruefe("Band wird mit Kochen breiter %s" % [breit], breit[0] < breit[1] and breit[1] < breit[2], true)
	band_ist_toleranz()
	pruefe("Spiel nimmt Ring und Fenster nach Kochen", FileAccess.get_file_as_string("res://skripte/spiel.gd").contains("bratring.lauf(Rast.braten_ring(held_werte()), Rast.braten_fenster(held_werte()), "), true)
	var brate := FileAccess.get_file_as_string("res://skripte/spiel.gd").get_slice("func brate()", 1)
	var satz_da := brate.find("bratring.satz.visible = not leicht")
	pruefe("Satz steht schon beim Hinhocken", satz_da >= 0 and satz_da < brate.find("held.hocke("), true)
	# der Ring: im Fenster gut, zu früh, zu spät, gar nicht
	for fall: Array in [[1000.0, true], [850.0, true], [500.0, false], [-1.0, false]]:
		var r := Bratring.new()
		root.add_child(r)
		r.set_process(false)
		var aus := []
		r.getippt.connect(func(g: bool) -> void: aus.append(g))
		r.lauf(1000.0, 200.0, Vector3.INF)
		while r.laeuft:
			r._process(0.05)
			if float(fall[0]) >= 0.0 and r.t_ms >= float(fall[0]) - 0.1: r.tippe()
		r.tippe()   # ein zweiter Tipp zählt nicht
		pruefe("Ring bei %s" % fall[0], aus, [fall[1]])
		r.queue_free()
	# eine Fassung des Satzes unter dem Ring: der im Kampf (kampf_ui.gd) muss Wort für Wort derselbe sein
	pruefe("Ringsatz wie im Kampf", FileAccess.get_file_as_string("res://kampf/kampf_ui.gd").contains('t("%s", "%s")' % [Bratring.SATZ["de"], Bratring.SATZ["en"]]), true)
	# das Rastfeld
	var spiel: Node = load("res://skripte/spiel.gd").new()
	spiel.ui = Steuerung.new()
	root.add_child(spiel.ui)
	await process_frame
	spiel.werte = BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", spiel.zustand.neue_uid)
	spiel.rast_ort = "feuer"
	spiel.zeige_rast()
	pruefe("Feld ohne Fleisch", ids(spiel.rast_feld), ["kurz", "lang", ""])
	spiel.zustand.dazu("raw_meat", 2)
	spiel.zeige_rast()
	pruefe("Feld mit rohem Fleisch", ids(spiel.rast_feld), ["kurz", "lang", "braten", ""])
	spiel.zustand.dazu("roast_meat", 1)
	spiel.zeige_rast()
	pruefe("Feld mit Braten", ids(spiel.rast_feld), ["kurz", "lang", "braten", "essen", ""])
	spiel.rast_ort = "schenke"
	spiel.zeige_rast()
	pruefe("in der Schenke kein Braten", "braten" in ids(spiel.rast_feld) or "essen" in ids(spiel.rast_feld), false)
	spiel.rast_feld_zu()
	await process_frame
	spiel.free()
	print("BRATEN966 %d Fehler" % fehler)
	quit(1 if fehler else 0)
