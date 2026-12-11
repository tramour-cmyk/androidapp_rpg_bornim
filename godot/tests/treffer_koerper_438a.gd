# 438a (Chef 11.12., 08:30: „Würfel und Geometrie der Ebene müssen eins sein“, ein Treffer der Regel endet immer am Körper; „Prüf das
# für alle Beißer- und Angreiferarten aus dem Katalog“): Messwerkzeug, nur Ebene. Je Angreiferart (werte.json arena.form_je_art),
# je Ziel (Held mit Schwert und Schild, Dolch, Bogen, Stab) und je Winkel um das Ziel (0° = wohin es schaut): endet der Vorstoß der
# Ebene (ebene.gd vorstoss) beim Treffer mit der Spitze am Körper des Ziels (Rumpf, Kopf, Schenkel, Glieder; in der Abwehrhaltung,
# die die Ebene nennt)? Zeile TK je Fall, TK-SUMME je Angreifer und Ziel, Exit 1, wenn ein Treffer nicht am Körper endet.
# Run: godot --headless --path godot -s res://tests/treffer_koerper_438a.gd [-- --ebene=<Pfad zu einer anderen ebene.gd> --laut]
extends SceneTree

const ZIELE := ["held:FIGHTER:longsword", "held:ROGUE:dagger", "held:ROGUE:shortbow", "held:WIZARD:quarterstaff"]
const WINKEL := [0, -30, 30, -60, 60, -90, 90, 180]


func _initialize() -> void:
	var pfad := "res://regeln/ebene.gd"
	var laut := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ebene="):
			pfad = a.trim_prefix("--ebene=")
		laut = laut or a == "--laut"
	var Ebene: GDScript = load(pfad)
	var V: Dictionary = Ebene.W()["vorstoss"]
	var formen: Dictionary = Ebene.W()["form_je_art"]
	var fein := float(V["suche_m"]) + 0.011
	var faelle := 0
	var fehl := 0
	var fehl0 := 0
	for art: String in formen:
		if art.begins_with("held:"):
			continue
		for ziel: String in ZIELE:
			var schlecht := []
			var stur := false
			for g: int in WINKEL:
				var e = Ebene.new(1)
				var h = e.neu("held", "PARTY", ziel, Vector2.ZERO, 0.0)
				h.seite = "FOES"     # nur damit _bild_blick den festen Blick nimmt
				var d := Vector2.from_angle(deg_to_rad(float(g)))
				var w = e.neu("b", "FOES", art, d * 4.0, (-d).angle())
				if Ebene.bester(w).is_empty():
					continue
				w.p = d * e.angriffsplatz(w, h, false)
				var vor: Dictionary = e.vorstoss(w, h)
				if vor.is_empty():     # wer sich nicht absetzt (Untote, Krogg), stößt nicht vor: der Schlag muss vom Platz aus reichen
					stur = true
					for hn0: String in w.form.get("angriffe", {}):
						vor[hn0] = [0.0, 0.0]
				var gemessen: Array = vor.keys().filter(func(n: String) -> bool: return n != "*" and n != "wehr")
				for hn: String in (gemessen if not gemessen.is_empty() else ["*"]):
					var a: Dictionary = w.form.get("angriffe", {}).get(hn, {})
					var biss: bool = bool(a.get("biss", false)) if not a.is_empty() else String(Ebene.bester(w)["name"]) == "Biss"
					var R: Dictionary = V["biss" if biss else "hieb"]
					var lage: Dictionary = h.form
					var nm := String((vor.get("wehr", {}) as Dictionary).get(hn, ["", ""])[0])
					if nm != "":
						lage = h.form["wehr"][nm]
					var leib: Array = Ebene.form_bei((lage.get("koerper", []) as Array) + (lage.get("glieder", []) as Array), h.p, 0.0)
					var sp_form: Array = a.get("spitze", [])
					if sp_form.is_empty():
						continue     # Bewegung ohne Messung („*“): die Ebene rechnet mit einem Punkt auf mittlerer Höhe, kein Bild dazu
					var sp: Array = Ebene.form_bei(sp_form, w.p + Vector2.from_angle(w.blick) * float(vor[hn][0]), w.blick)
					var lk: float = Ebene.form_luecke(sp, leib)
					faelle += 1
					var gut: bool = lk <= -float(R["tief"]) + fein
					if not gut:
						fehl += 1
						fehl0 += 1 if g == 0 else 0
						schlecht.append("%d° %s %.2f m" % [g, hn, lk])
					if laut:
						print("TK %s > %s %d° %s: vor %.2f, Spitze–Körper %.2f%s%s" % [art, ziel, g, hn, vor[hn][0], lk, ", Abwehr " + nm if nm != "" else "", "" if gut else " NICHT AM KÖRPER"])
			print("TK-SUMME %s > %s: %s" % [art, ziel, ("ohne Vorstoß, " if stur else "") + ("alle am Körper" if schlecht.is_empty() else "nicht am Körper: " + ", ".join(schlecht))])
	print("TK438A %s: %d Treffer gemessen, %d enden nicht am Körper, davon %d von vorn (0°)" % [pfad, faelle, fehl, fehl0])
	quit(1 if fehl > 0 else 0)
