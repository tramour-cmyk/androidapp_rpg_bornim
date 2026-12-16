# 438a (Chef 11.12., 08:30: „Würfel und Geometrie der Ebene müssen eins sein“, ein Treffer der Regel endet immer am Körper; „Prüf das
# für alle Beißer- und Angreiferarten aus dem Katalog“): Messwerkzeug, nur Ebene. Je Angreiferart (werte.json arena.form_je_art),
# je Ziel (Held mit Schwert und Schild, Dolch, Bogen, Stab) und je Winkel um das Ziel (0° = wohin es schaut): endet der Vorstoß der
# Ebene (ebene.gd vorstoss) beim Treffer mit der Spitze am Körper des Ziels (Rumpf, Kopf, Schenkel, Glieder; in der Abwehrhaltung,
# die die Ebene nennt)? Zeile TK je Fall, TK-SUMME je Angreifer und Ziel, Exit 1, wenn ein Treffer nicht am Körper endet oder eine
# Paarung keinen gemessenen Treffer hat (NICHT GEMESSEN, Mannheim 16.12.).
# Fehlschläge (im Körper, in Schild oder Waffe, nicht an dem, womit die Regel abwehrt; Zeile TK-DANEBEN) meldet er nur.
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
	var d_faelle := 0
	var d_fehl := 0
	var d_name := {}
	var d_alle := {}
	var ungemessen := []
	var ohne_nah := []
	for art: String in formen:
		if art.begins_with("held:"):
			continue
		for ziel: String in ZIELE:
			var schlecht := []
			var stur := false
			var gem := 0     # Mannheim 16.12. (Leipzig: Wildschwein ohne Angriffsform hieß „alle am Körper“): gemessene Treffer dieser Paarung
			for g: int in WINKEL:
				var e = Ebene.new(1)
				var h = e.neu("held", "PARTY", ziel, Vector2.ZERO, 0.0)
				h.seite = "FOES"     # nur damit _bild_blick den festen Blick nimmt
				var d := Vector2.from_angle(deg_to_rad(float(g)))
				var w = e.neu("b", "FOES", art, d * 4.0, (-d).angle())
				if Ebene.bester(w).is_empty():
					if not art in ohne_nah:
						ohne_nah.append(art)
					continue
				w.p = d * e.angriffsplatz(w, h, false)
				var vor: Dictionary = e.vorstoss(w, h)
				if vor.is_empty():     # wer sich nicht absetzt (Untote, Krogg), stößt nicht vor: der Schlag muss vom Platz aus reichen
					stur = true
					for hn0: String in w.form.get("angriffe", {}):
						vor[hn0] = [0.0, 0.0]
					if e.has_method("wehr_am_platz"):     # die Abwehrbewegung, die die Ebene zum Schlag vom Platz nennt
						vor.merge(e.wehr_am_platz(w, h))
				# Fehlschlag je Abwehrart der Regel (Chef 11.12., 10:56: abgewehrt mit Schild oder Waffe, ausgewichen): die Spitze endet nie
				# im Körper, nie in Schild oder Waffe; nennt die Ebene eine Abwehrbewegung, endet sie an dem, was die Regel nennt
				for ab: String in ["Schild", "Waffe", "Ausweichen"]:
					if stur or (ab == "Schild" and (h.form.get("abwehr", h.form.get("kampf", {})).get("schild", []) as Array).is_empty()):
						continue
					e.abwehr_fest = {"held": ab}
					e.wehr_nr = {}
					var vd: Dictionary = e.vorstoss(w, h)
					for hn2: String in vd:
						var a2: Dictionary = w.form.get("angriffe", {}).get(hn2, {})
						if hn2 in ["*", "wehr", "frei", "seit", "frei_seit", "blick"] or (a2.get("spitze", []) as Array).is_empty():
							continue
						var wn := String((vd.get("wehr", {}) as Dictionary).get(hn2, ["", ""])[1])
						# Teil 2: senkt das Ziel gegen diesen Angreifer die Klinge, gilt die gesenkte Haltung (ebene.gd klinge_tief, gesenkt)
						var tf2: bool = e.has_method("klinge_tief") and e.klinge_tief(w, h)
						var lg: Dictionary = Ebene.gesenkt(h.form["wehr"][wn], tf2) if wn != "" else h.form
						if wn == "" and tf2:
							lg = h.form.duplicate()
							lg["glieder"] = Ebene.gesenkt(h.form.get("kampf", {}), true).get("glieder", h.form.get("glieder", []))
						var halt2: Dictionary = lg if wn != "" else (Ebene.gesenkt(h.form.get("abwehr", h.form.get("kampf", {})), tf2) if tf2 else h.form.get("abwehr", h.form.get("kampf", {})))
						var sp2: Array = Ebene.form_bei(a2["spitze"], w.p + Vector2.from_angle(w.blick) * float(vd[hn2][1]), w.blick)
						var l_leib: float = Ebene.form_luecke(sp2, Ebene.form_bei((lg.get("koerper", []) as Array) + (lg.get("glieder", []) as Array), h.p, 0.0))
						var l_s: float = Ebene.form_luecke(sp2, Ebene.form_bei(halt2.get("schild", []), h.p, 0.0))
						var l_w: float = Ebene.form_luecke(sp2, Ebene.form_bei(halt2.get("waffe", []), h.p, 0.0))
						var faengt := l_s if ab == "Schild" else l_w
						d_faelle += 1
						d_name[ab] = int(d_name.get(ab, 0)) + (1 if wn != "" else 0)
						d_alle[ab] = int(d_alle.get(ab, 0)) + 1
						var falsch := ""
						if l_leib < -fein:
							falsch = "Spitze %.2f m im Körper" % -l_leib
						elif minf(l_s, l_w) < -fein:
							falsch = "Spitze %.2f m in Schild oder Waffe" % -minf(l_s, l_w)
						elif wn != "" and ab != "Ausweichen" and absf(faengt - float(V["biss" if bool(a2.get("biss", false)) else "hieb"]["luft"])) > fein:
							falsch = "Abwehr %s, aber %s %.2f m weg" % [wn, ab, faengt]
						elif wn != "" and ab == "Ausweichen":
							falsch = "Ausweichen mit Abwehrbewegung %s" % wn
						if falsch != "":
							d_fehl += 1
							print("TK-DANEBEN %s > %s %d° %s %s: %s" % [art, ziel, g, hn2, ab, falsch])
				e.abwehr_fest = {}
				var gemessen: Array = vor.keys().filter(func(n: String) -> bool: return not n in ["*", "wehr", "frei", "seit", "frei_seit", "blick"])
				for hn: String in (gemessen if not gemessen.is_empty() else ["*"]):
					var a: Dictionary = w.form.get("angriffe", {}).get(hn, {})
					var biss: bool = bool(a.get("biss", false)) if not a.is_empty() else String(Ebene.bester(w)["name"]) == "Biss"
					var R: Dictionary = V["biss" if biss else "hieb"]
					var lage: Dictionary = h.form
					var nm := String((vor.get("wehr", {}) as Dictionary).get(hn, ["", ""])[0])
					var tf: bool = e.has_method("klinge_tief") and e.klinge_tief(w, h)
					if nm != "":
						lage = Ebene.gesenkt(h.form["wehr"][nm], tf) if tf else h.form["wehr"][nm]
					elif tf:
						lage = h.form.duplicate()
						lage["glieder"] = Ebene.gesenkt(h.form.get("kampf", {}), true).get("glieder", h.form.get("glieder", []))
					var leib: Array = Ebene.form_bei((lage.get("koerper", []) as Array) + (lage.get("glieder", []) as Array), h.p, 0.0)
					var sp_form: Array = a.get("spitze", [])
					if sp_form.is_empty():
						continue     # Bewegung ohne Messung („*“): die Ebene rechnet mit einem Punkt auf mittlerer Höhe, kein Bild dazu
					var sp: Array = Ebene.form_bei(sp_form, w.p + Vector2.from_angle(w.blick) * float(vor[hn][0]) + (vor.get("seit", {}) as Dictionary).get(hn, Vector2.ZERO), float(vor.get("blick", w.blick)))     # „blick“: der Sture zielt (ebene.gd wehr_am_platz)
					var lk: float = Ebene.form_luecke(sp, leib)
					faelle += 1
					gem += 1
					var gut: bool = lk <= -float(R["tief"]) + fein
					if not gut:
						fehl += 1
						fehl0 += 1 if g == 0 else 0
						schlecht.append("%d° %s %.2f m" % [g, hn, lk])
					if laut:
						print("TK %s > %s %d° %s: vor %.2f, Spitze–Körper %.2f%s%s" % [art, ziel, g, hn, vor[hn][0], lk, ", Abwehr " + nm if nm != "" else "", "" if gut else " NICHT AM KÖRPER"])
			# keine Messung ist kein Beleg: eine Paarung ohne einen gemessenen Treffer (keine Angriffsform, keine Nahangriffe) sperrt
			if gem == 0 and art in ohne_nah:     # ohne Nahangriff in den Regeln (Goblin-Späher schießt nur) trifft er nie am Körper
				print("TK-SUMME %s > %s: kein Nahangriff in den Regeln (werte.json arena.angriffe_je_art), nicht gemessen" % [art, ziel])
				continue
			if gem == 0:
				ungemessen.append("%s > %s" % [art, ziel])
				print("TK-SUMME %s > %s: NICHT GEMESSEN (keine Angriffsform mit Spitze in werte.json arena.form_je_art)" % [art, ziel])
				continue
			print("TK-SUMME %s > %s: %s" % [art, ziel, ("ohne Vorstoß, " if stur else "") + ("alle am Körper" if schlecht.is_empty() else "nicht am Körper: " + ", ".join(schlecht))])
	print("TK438A %s: %d Treffer gemessen, %d enden nicht am Körper, davon %d von vorn (0°); %d Paarungen nicht gemessen%s; ohne Nahangriff: %s" % [pfad, faelle, fehl, fehl0, ungemessen.size(), (": " + ", ".join(ungemessen)) if not ungemessen.is_empty() else "", ", ".join(ohne_nah) if not ohne_nah.is_empty() else "keine"])
	print("TK438A Fehlschläge: %d gemessen, %d falsch; mit genannter Abwehrbewegung %s von %s" % [d_faelle, d_fehl, str(d_name), str(d_alle)])
	# Der Fehlschlag-Teil meldet nur (Chef 11.12., 12:06, Karte im Thread: „Fehlschlag-Teil meldet nur“; PROJEKTPLAN 2.3), bis die Ebene
	# das Ausweichen rechnet; der Treffer-Teil sperrt (Chef 11.12., 11:08)
	quit(1 if fehl > 0 or not ungemessen.is_empty() else 0)
