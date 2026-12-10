# 2.3 Vorstoß B (Chef 10.12., 06:09): stimmt die Körperform der Ebene (werte.json arena.form_je_art) mit dem Modell im Bild überein?
# Probekämpfe mit Kaufmodellen; je Figur zu Kampfbeginn in der Grundhaltung: jede Kapsel des Körpers der Ebene (ebene.gd form_bei am
# Punkt und Blick der Ebene) gegen die Kapsel des Bilds (figur.gd koerper(), in die Ebene gerechnet über kampfort._arena). Zeilen
# „FORM2188 …“; Fehler, wenn ein Kapselende weiter als GRENZE_M neben dem Bild liegt (Seite vertauscht, falscher Schlüssel, alte
# Messung). Ohne Messung für eine Figur: Auskunft.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/form_2188.gd   (GEGNER=WOLVES,RATS …)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Ebene = preload("res://regeln/ebene.gd")
const GRENZE_M := 0.15     # Atmen und Wiegen der Grundhaltung, Rundung der Messung auf cm
const KAEMPFE := ["WOLVES", "RATS", "GRIMM", "GOBLINS", "KOBOLDS", "SKELETONS", "GRAK"]
var fehler := 0
var gemessen := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var liste: Array = KAEMPFE if OS.get_environment("GEGNER") == "" else Array(OS.get_environment("GEGNER").split(","))
	for g: String in liste:
		var p = Probe.new()
		p.foe = g
		root.add_child(p)
		await process_frame
		p._start(7)
		for i in 25:
			await process_frame
		var kf = p.fight
		if kf == null or not kf.mars._ebene_an():
			print("FORM2188 %s: kein Kampf mit Ebene" % g)
			fehler += 1
		else:
			var eb: Variant = kf.mars._ebene()
			for id in kf.figures:
				var o = kf.figures[id]
				var ef: Variant = eb.finde(String(id))
				if ef == null or ef.form.is_empty():
					print("FORM2188 %s %s: ohne Messung (Auskunft)" % [g, id])
					continue
				if o.tween != null and o.tween.is_running():
					continue
				var s: float = absf(o.model.global_transform.basis.get_scale().x) if o.fighter.monster != null else 1.0
				var bild: Array = o.koerper().filter(func(c): return float(c[2]) >= 0.075 * s)
				var p_bild: Vector2 = kf._arena(o.position)
				var b_bild: float = (kf._arena(o.position + Vector3(sin(o.rotation.y), 0.0, cos(o.rotation.y))) - p_bild).angle()
				var soll: Array = Ebene.form_bei(ef.form["koerper"], p_bild, b_bild)
				var weit := 0.0
				if soll.size() != bild.size():
					print("FEHLER FORM2188 %s %s (%s): %d Kapseln in der Ebene, %d im Bild" % [g, id, ef.modell, soll.size(), bild.size()])
					fehler += 1
					continue
				for i in soll.size():
					for j in 2:
						var w: Vector3 = bild[i][j]
						var a: Vector2 = kf._arena(w)
						weit = maxf(weit, Vector3(a.x, a.y, w.y - o.position.y).distance_to(soll[i][j]))
				gemessen += 1
				var gut := weit <= GRENZE_M
				if not gut:
					fehler += 1
				print("%sFORM2188 %s %s (%s): größte Abweichung %.2f m" % ["" if gut else "FEHLER ", g, id, ef.modell, weit])
		p.queue_free()
		for i in 3:
			await process_frame
	print("FORM2188 %d Figuren gemessen, %d Fehler" % [gemessen, fehler])
	quit(1 if fehler > 0 or gemessen == 0 else 0)
