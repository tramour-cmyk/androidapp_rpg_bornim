extends SceneTree
# 4.3 Marktplatz (Chef 07.12., 12:2x: Platz und Saetze abgenommen): jeder Stand hat drei eigene Saetze (STORY-VARIANTEN-K1.md
# [504.markt.obst|tuch|kraeuter]); beide Kacheln eines Stands sind ansehbar und geben dieselbe Marke, beim ersten Mal Wortlaut 1,
# danach nie derselbe zweimal hintereinander, in 12 Blicken alle drei. Ohne Bild.
# Aufruf im Ordner godot: --headless -s res://tests/markt_saetze_43.gd -> „MARKT43 n Fehler“

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	spiel.betrete("village", Vector2i(17, 13), "UP")
	for i in 5: await process_frame
	var fehler := 0
	var staende: Dictionary = spiel.karte.daten["staende"]
	var gesehen_alle := {}
	for art in staende:
		if art == "_": continue
		for p in staende[art]:
			var t := Vector2i(int(p[0]), int(p[1]))
			if spiel.karte.zeichen(t) != "m" or not spiel.ansehbar(t):
				print("FEHLER %s %s: kein ansehbarer Stand" % [art, str(t)]); fehler += 1
		var marke: String = "504.markt." + String(art)
		spiel.zustand.varianten.erase(marke)
		var t0 := Vector2i(int(staende[art][0][0]), int(staende[art][0][1]))
		var erst := String(Geschichte.ansehen("m", t0, spiel.zustand, false, false)["de"])
		var vorher := ""
		var saetze := {}
		for n in 12:
			var t := Vector2i(int(staende[art][n % 2][0]), int(staende[art][n % 2][1]))
			var z: Array = spiel.variiere([{"text": Geschichte.ansehen("m", t, spiel.zustand, false, false)}])
			var de := String(z[0]["text"]["de"])
			if n == 0 and de != erst: print("FEHLER %s: zuerst nicht Wortlaut 1: %s" % [art, de]); fehler += 1
			if de == vorher: print("FEHLER %s: zweimal hintereinander: %s" % [art, de]); fehler += 1
			vorher = de
			saetze[de] = true
		if saetze.size() != 3: print("FEHLER %s: %d statt 3 Saetze" % [art, saetze.size()]); fehler += 1
		for de in saetze:
			if gesehen_alle.has(de): print("FEHLER %s: Satz auch an anderem Stand: %s" % [art, de]); fehler += 1
			gesehen_alle[de] = true
		print("gut %s: %s" % [art, " | ".join(saetze.keys())])
	print("MARKT43 %d Fehler" % fehler)
	quit(1 if fehler else 0)
