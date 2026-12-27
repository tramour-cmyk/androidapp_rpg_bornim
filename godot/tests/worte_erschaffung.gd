extends SceneTree
# Erschaffung: kein Wort abgeschnitten oder mitten im Wort umbrochen bei Systemschrift 1,0 / 1,15 / 1,3, deutsch und englisch
# (Bello 27.12., 16:22; Fund Frankfurt: „SCHULTERLAN / G“ schon bei 1,0, bei 1,3 dazu „HÜGELVOL / K“, „SCHNURRB / ART“,
# „KLOSTERSCHÜLE / R“ …, im Kopf „Wahrnehm…“). Jedes Volk, beide Geschlechter, jede Herkunft.
# Bei 1,0 bleibt die Seite, wie sie war: dieselben Spaltenzahlen, und nur „Schulterlang“ bekommt die kleinere Schrift.
# Aufruf: godot --headless --path godot -s res://tests/worte_erschaffung.gd   Maßgeblich ist die Zeile WORTEERSCHAFFUNG.

const P := preload("res://tests/worte_pruefer.gd")
var fehler := 0
var gemeldet := {}

func pruefe(ok: bool, was: String) -> void:
	if ok or gemeldet.has(was): return
	gemeldet[was] = true
	fehler += 1
	print("FALSCH ", was)

func _initialize() -> void: _lauf.call_deferred()

## Spalten je Raster und die Wahlfelder mit anderer Schrift als 14 sp
func stand(e: ErschaffungBrs) -> Array:
	var spalten: Array = []
	for g in e.inhalt.find_children("*", "GridContainer", true, false): spalten.append((g as GridContainer).columns)
	var klein: Array = []
	var normal := int(round(14 * Stil.SP))
	for g in e.inhalt.find_children("*", "GridContainer", true, false):
		for l in g.find_children("Text", "Label", true, false):
			if (l as Label).get_theme_font_size("font_size") != normal: klein.append((l as Label).text)
	return [spalten, klein]

func _lauf() -> void:
	Sprache.lade()
	var sv := P.bild(root)
	for sprache in P.SPRACHEN:
		Sprache.setze(sprache)
		for faktor in P.FAKTOREN:
			P.schrift(faktor)
			var wo := "%s, Schrift %.2f" % [sprache, faktor]
			var e := ErschaffungBrs.new()
			sv.add_child(e)
			for i in 4: await process_frame
			var faelle: Array = []
			for v in BrsHeld.voelker():
				for g in HeldFigur.GESCHLECHTER: faelle.append([v, g, ""])
			for h in BrsHeld.herkuenfte(): faelle.append(["", "", h])
			for f in faelle:
				if f[0] != "":
					e.volk_waehlen(String(f[0])); e.geschlecht_waehlen(String(f[1]))
				else: e.herkunft_waehlen(String(f[2]))
				if f[0] != "" and not HeldFigur.da(e.b.herkunft, String(f[1])): e.aussehen_wahl()   # ohne Modelle (Rechner ohne Kaufteile) fehlt der Abschnitt: hier eigens
				for i in 3: await process_frame
				for fund in P.funde(e): pruefe(false, "Erschaffung (%s): %s" % [wo, fund])
				if faktor == 1.0:
					var s := stand(e)
					pruefe((s[0] as Array).all(func(n): return int(n) in [2, 3]), "Erschaffung (%s): Spalten %s bei 1,0 geändert" % [wo, s[0]])
					if sprache == "de":
						for t in s[1]: pruefe(String(t) == "SCHULTERLANG", "Erschaffung (%s): „%s“ bei 1,0 mit anderer Schrift" % [wo, t])
			e.queue_free()
			await process_frame
	P.schrift(1.0)
	print("WORTEERSCHAFFUNG %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
