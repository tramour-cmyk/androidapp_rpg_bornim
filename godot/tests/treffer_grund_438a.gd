# 438a: Messwerkzeug zu treffer_koerper_438a, nur Ebene. Für einen Fall (Art, Ziel, Winkel): wie weit käme die Spitze ungehindert,
# und was nimmt den Vorstoß zurück (ebene.gd _stoss, diag)? Zeile TG je Fall und Angriffsbewegung.
# Run: godot --headless --path godot -s res://tests/treffer_grund_438a.gd -- --fall="Riesenratte|held:FIGHTER:longsword|0" [--fall=…]
extends SceneTree


func _initialize() -> void:
	var Ebene: GDScript = load("res://regeln/ebene.gd")
	var V: Dictionary = Ebene.W()["vorstoss"]
	for arg: String in OS.get_cmdline_user_args():
		if not arg.begins_with("--fall="):
			continue
		var teil := arg.trim_prefix("--fall=").split("|")
		var e = Ebene.new(1)
		var h = e.neu("held", "PARTY", teil[1], Vector2.ZERO, 0.0)
		h.seite = "FOES"
		var d := Vector2.from_angle(deg_to_rad(float(teil[2])))
		var w = e.neu("b", "FOES", teil[0], d * 4.0, (-d).angle())
		w.p = d * e.angriffsplatz(w, h, false)
		var kt: Array = Ebene.kapsel_bei(h, h.p, 0.0)
		var lagen := {"": h.form}
		for nm: String in h.form.get("wehr", {}):
			lagen[nm] = h.form["wehr"][nm]
		var stur: bool = not e._stoesst(w)
		for hn: String in w.form.get("angriffe", {}):
			var a: Dictionary = w.form["angriffe"][hn]
			var biss := bool(a.get("biss", false))
			var R: Dictionary = V["biss" if biss else "hieb"]
			for nm: String in lagen:
				var tf: bool = e.klinge_tief(w, h) and not OS.get_cmdline_user_args().has("--ohne_tief")     # gesenkte Klinge wie die Ebene
				var lg: Dictionary = Ebene.gesenkt(lagen[nm], tf) if nm != "" else lagen[nm]
				if nm == "" and tf:
					lg = h.form.duplicate()
					lg["glieder"] = Ebene.gesenkt(h.form.get("kampf", {}), true).get("glieder", h.form.get("glieder", []))
				var halt: Dictionary = lg if nm != "" else Ebene.gesenkt(h.form.get("abwehr", h.form.get("kampf", {})), tf)
				var leib: Array = Ebene.form_bei((lg.get("koerper", []) as Array) + (lg.get("glieder", []) as Array), h.p, 0.0)
				e.diag_an = true
				e.diag = []
				var r: Array = e._stoss(w, w.blick, a, biss, R, leib, halt, h, kt, 0.0, false, 0.0 if stur else float(V["max_m"]), float(V["suche_m"]))
				e.diag_an = false
				var grund := {}
				for z: Array in e.diag:
					for k: String in z[1]:
						if z[1][k]:
							grund[k] = "%s bis %.2f m" % [String(grund.get(k, "ab %.2f" % z[0])).split(" bis")[0], z[0]]
				if nm != "" and not OS.get_cmdline_user_args().has("--alle"):
					continue
				if OS.get_cmdline_user_args().has("--raster"):     # Lücke Spitze–Körper je Weite (auch rückwärts) und seitlichem Versatz, ohne Hindernisse
					var u := Vector2.from_angle(w.blick)
					for wi: int in range(-5, 6):
						var zeile := "TG-RASTER %s %s° %s Weite %+.1f:" % [teil[0], teil[2], hn, wi * 0.1]
						for si: int in range(-3, 4):
							zeile += " %.2f" % Ebene.form_luecke(Ebene.form_bei(a["spitze"], w.p + u * (wi * 0.1) + u.orthogonal() * (si * 0.1), w.blick), leib)
						print(zeile, "  (seitlich -0.3 … +0.3)")
				print("TG %s > %s %s° %s%s, Abwehr %s: Platz %.2f m vom Ziel, Weite %.2f, Spitze–Körper %.2f; zurückgenommen wegen %s" % [teil[0], teil[1], teil[2], hn,
						" (stur)" if stur else "", nm if nm != "" else "Haltung", w.p.length(), r[0], r[1], str(grund) if not grund.is_empty() else "nichts (weiter reicht die Spitze nicht)"])
	quit(0)
