# 438a (Film 19, Tafel 07: der Schild liegt beim Treffer des Wolfs flach vor dem Helden): Messwerkzeug, nur Ebene. Je Beißer und Winkel:
# an welchen Abwehrbewegungen des Helden (werte.json form „wehr“) kommt der Treffer an den Körper, und wie steil steht ihr Schild
# (90° = aufrecht, 0° = waagerecht)? Zeile WW je Fall; WW-WAHL nennt, was die Ebene heute wählt.
# Run: godot --headless --path godot -s res://tests/wehr_wahl_438a.gd [-- --art=Wolf,Grimmzahn --ziel=held:FIGHTER:longsword]
extends SceneTree

const WINKEL := [0, -30, 30, -60, 60, -90, 90, 180]


func _initialize() -> void:
	var arten := ["Wolf", "Grimmzahn"]
	var ziel := "held:FIGHTER:longsword"
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--art="):
			arten = Array(a.trim_prefix("--art=").split(","))
		if a.begins_with("--ziel="):
			ziel = a.trim_prefix("--ziel=")
	var Ebene: GDScript = load("res://regeln/ebene.gd")
	var V: Dictionary = Ebene.W()["vorstoss"]
	for art: String in arten:
		for g: int in WINKEL:
			var e = Ebene.new(1)
			var h = e.neu("held", "PARTY", ziel, Vector2.ZERO, 0.0)
			h.seite = "FOES"
			var d := Vector2.from_angle(deg_to_rad(float(g)))
			var w = e.neu("b", "FOES", art, d * 4.0, (-d).angle())
			w.p = d * e.angriffsplatz(w, h, false)
			var kt: Array = Ebene.kapsel_bei(h, h.p, 0.0)
			var wehr: Dictionary = h.form.get("wehr", {})
			for hn: String in w.form.get("angriffe", {}):
				var a: Dictionary = w.form["angriffe"][hn]
				var biss := bool(a.get("biss", false))
				var R: Dictionary = V["biss" if biss else "hieb"]
				var gut := []
				var zu := []
				for nm: String in wehr:
					var wl: Dictionary = wehr[nm]
					var leib: Array = Ebene.form_bei((wl.get("koerper", []) as Array) + (wl.get("glieder", []) as Array), h.p, 0.0)
					var best := INF
					for sm: float in [0.0] + (V.get("seit_m", []) as Array):
						var r: Array = e._stoss(w, w.blick, a, biss, R, leib, wl, h, kt, 0.0, false, float(V["max_m"]), float(V["suche_m"]), false, sm)
						best = minf(best, float(r[1]))
					var txt := "%s %d°" % [nm.trim_prefix("SS_"), roundi(Ebene.schild_neigung(wl))]
					if best <= -float(R["tief"]) + float(V["suche_m"]) + 0.001:
						gut.append(txt)
					else:
						zu.append(txt)
				print("WW %s %d° %s: am Körper bei [%s]; nicht bei [%s]" % [art, g, hn, ", ".join(gut), ", ".join(zu)])
			var vor: Dictionary = e.vorstoss(w, h)
			print("WW-WAHL %s %d°: %s" % [art, g, str(vor.get("wehr", {}))])
	quit(0)
