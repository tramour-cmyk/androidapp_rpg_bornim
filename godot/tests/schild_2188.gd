# 2188.4 (Sokrates 04.12., 09:41 zu Ü69 (3)): der Umriss des Helden mit Schild und Waffe (werte.json warteabstand, Ebene warte_kapsel)
# sperrt Gegner in jedem Zustand außer dem Biss selbst: Ruhe, Knurren, Gehen, Warten. Reichweite bleibt ab Körper; beim Angriff darf
# der Angreifer in den Umriss seines Ziels, danach setzt er ab. Anlass wolf_mess_438 mit Kaufmodellen: Wolf in Ruhe bis 0,52 m im Helden.
# Durchlauf wie ebene_2188 (jede Gegnerart mit Kits × 20 Seeds, Gruppe wechselt): nach jeder Handlung eines Gegners (Heranrücken,
# Angriff samt Absetzen, Flucht) darf er keinen Helden-Umriss tiefer schneiden als vor seiner Handlung, und wer absetzt oder nicht
# angriff, steht danach außerhalb jedes Helden-Umrisses. Gezählt, nicht gewertet: wer nicht absetzt (Untote, Krogg) und nach dem
# Angriff im Umriss steht; Gegner, die ein Held mit seinem Zug in seinen Umriss bringt.
# Gegenprobe: SCHILD_GEGENPROBE=1 schaltet die Sperrform in der Ebene ab (schild_an), der Test muss rot sein.
# Run: godot --headless --path godot -s res://tests/schild_2188.gd   (Exit 0 = gut)
extends "res://tests/ebene_2188.gd"

const LUFT := 0.01     # Rechengenauigkeit (m)

var verstoss := 0
var rest_bleibt := 0
var rest_held := 0
var faelle := 0


func _initialize() -> void:
	var kaempfe := 0
	for art: String in _arten():
		for sd in range(1, SEEDS + 1):
			_schild_kampf(art, sd)
			kaempfe += 1
	print("  gezählt: nach dem Angriff ohne Absetzen im Umriss %d, vom Heldenzug in den Umriss gebracht %d" % [rest_bleibt, rest_held])
	print("SCHILD2188 %d Kämpfe, %d Gegnerhandlungen, %d Verstöße" % [kaempfe, faelle, verstoss])
	quit(mini(verstoss, 255))


func _tiefe(e: Ebene, g: Ebene.Figur) -> float:
	var m := 0.0
	for h: Ebene.Figur in e.figuren:
		if h.seite == "PARTY" and not h.fort:
			m = minf(m, Arena.kapsel_abstand(Ebene.kapsel(g), e.warte_kapsel(h)))
	return m


func _pruef(e: Ebene, g: Ebene.Figur, vor: float, muss_frei: bool, was: String, art: String, sd: int) -> void:
	faelle += 1
	if g.fort:
		return
	var nach := _tiefe(e, g)
	var falsch := nach < vor - LUFT or (muss_frei and nach < -LUFT)
	if falsch:
		verstoss += 1
		if verstoss <= 12:
			print("FALSCH %s Seed %d: %s nach %s %.2f m im Helden-Umriss (vorher %.2f)" % [art, sd, g.id, was, -nach, -vor])


func _schild_kampf(art: String, sd: int) -> void:
	var e := Ebene.new(sd)
	e.fall = "durchlauf"
	if OS.get_environment("SCHILD_GEGENPROBE") == "1":
		e.schild_an = false
	var S: Dictionary = Arena.w()["start_je_platz"]
	var P := func(k: String) -> Vector2: return Vector2(float(S[k][0]), float(S[k][1]))
	var gk := _gruppe(sd)
	var gp := ["PARTY:vorn:0", "PARTY:vorn:1", "PARTY:hinten:allein"]
	for i in 3:
		e.neu(["held", "gefaehrte", "hinten"][i], "PARTY", gk[i], P.call(gp[i]))
	var mit := {"Krogg": "Goblin", "Grak": "Goblin", "Grimmzahn": "Wolf"}
	var arten := [art, mit[art], mit[art]] if mit.has(art) else [art, art, art]
	var plaetze := ["FOES:vorn:0", "FOES:vorn:1", "FOES:hinten:allein"]
	for i in 3:
		var f := e.neu("g%d" % i, "FOES", arten[i], P.call(plaetze[i]))
		if f.tempo == "langsam":
			f.p.x -= float(S["langsam_vor_m"][arten[i].split(":")[0]][plaetze[i].trim_prefix("FOES:")])
		e.aufstellen(f)
	var flieht := "g%d" % (1 + sd % 2)
	for runde in RUNDEN:
		var reihe := e.figuren.duplicate()
		for i in range(reihe.size() - 1, 0, -1):
			var j := e.rng.randi_range(0, i)
			var t = reihe[i]
			reihe[i] = reihe[j]
			reihe[j] = t
		for f: Ebene.Figur in reihe:
			if f.fort:
				continue
			var gegner := f.seite != "PARTY"
			var vor := _tiefe(e, f) if gegner else 0.0
			if runde == 3 and f.id == flieht:
				e.flucht(f)
				if gegner:
					_pruef(e, f, vor, false, "Flucht", art, sd)
				continue
			var feinde := e.figuren.filter(func(x: Ebene.Figur) -> bool: return x.seite != f.seite and not x.fort)
			if feinde.is_empty():
				continue
			feinde.sort_custom(func(a: Ebene.Figur, b: Ebene.Figur) -> bool: return f.p.distance_to(a.p) < f.p.distance_to(b.p))
			var t: Ebene.Figur = feinde[0]
			var vor_g := {}
			if not gegner:
				for g: Ebene.Figur in e.figuren:
					if g.seite != "PARTY" and not g.fort:
						vor_g[g] = _tiefe(e, g)
			if f.fern >= 0.0 and Ebene.bester(f).is_empty():
				e.schuss(f, t)
				if gegner:
					_pruef(e, f, vor, vor >= -LUFT, "Schuss", art, sd)
				continue
			e.heranruecken(f, t, Arena.weg_schritte(f.tempo))
			var griff := not Ebene.bester(f).is_empty() and e.angriff(f, t)
			if gegner:
				if griff:
					e.absetzen(f, t)
				if griff and not f.setzt_ab:
					if _tiefe(e, f) < -LUFT:
						rest_bleibt += 1
					faelle += 1
				else:
					_pruef(e, f, vor, vor >= -LUFT or griff, "Angriff/Absetzen" if griff else "Heranrücken", art, sd)
			else:
				for g: Ebene.Figur in vor_g:
					if _tiefe(e, g) < float(vor_g[g]) - LUFT:
						rest_held += 1
