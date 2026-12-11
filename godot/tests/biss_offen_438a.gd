# 438a Schritt 2 (Chef 11.12., 08:26: Treffer sichtbar am Schild vorbei, Fehlbiss sichtbar vom Schild abgewehrt): Suchwerkzeug.
# Welche Bewegung des Helden mit Schwert und Schild lässt in welchem Bild einen Biss von vorn an den Körper? Je Bewegung und Bild
# (0,05 s) Körper, Schild und Waffe messen (wie mass_2188 _formj) und mit ebene.gd vorstoss prüfen, wie nah Wolf und Grimmzahn
# aus 0°, ±30° kommen. Zeile OFFEN <Bewegung> <t> | je Beißer und Winkel Lücke Spitze–Körper nach dem Vorstoß.
# Run: godot --headless --path godot --fixed-fps 30 -s res://tests/biss_offen_438a.gd [-- --nur=SS_Parry]
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Ebene = preload("res://regeln/ebene.gd")
const HELD := "held:FIGHTER:longsword"
const KOERPER_AB := 0.075
const WINKEL := [0, -30, 30]


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var nur := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--nur="):
			nur = a.trim_prefix("--nur=")
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for j in 21:
		await process_frame
	var o = null
	for f in p.fight.figures.values():
		if f.fighter.monster == null and f._ss():
			o = f
			break
	if o == null:
		print("OFFEN kein Held mit Schild")
		quit(1)
		return
	var namen: Array = Array(o.anim.get_animation_list()).filter(func(n: String) -> bool: return nur == "" or n.contains(nur))
	namen.sort()
	print("OFFEN Bewegungen: %s" % str(namen))
	var sk = o._find(o.model, "Skeleton3D")
	var inv: Transform3D = Transform3D(Basis(Vector3.UP, o.rotation.y), o.global_position).affine_inverse()
	var lok := func(ks: Array) -> Array:
		var out := []
		for c in ks:
			var a: Vector3 = inv * (c[0] as Vector3)
			var b: Vector3 = inv * (c[1] as Vector3)
			out.append([a.z, a.x, a.y, b.z, b.x, b.y, float(c[2])])
		return out
	for nm: String in namen:
		var l: float = o.anim.get_animation(nm).length
		var t := 0.0
		while t <= l + 0.001:
			o.anim.play(nm, 0.0)
			o.anim.seek(t, true)
			if sk:
				sk.force_update_all_bone_transforms()
			var koerper: Array = lok.call(o.koerper().filter(func(c): return float(c[2]) >= KOERPER_AB))
			var schild: Array = lok.call(o.schild_kapseln())
			var waffe: Array = lok.call(o.klingen_kapseln() + o.stab_kapseln())
			var text := ""
			var gut := 0
			for art: String in ["Wolf", "Grimmzahn"]:
				for g: int in WINKEL:
					var e := Ebene.new(1)
					var h := e.neu("held", "PARTY", HELD, Vector2.ZERO, 0.0)
					h.seite = "FOES"
					h.form = h.form.duplicate(true)
					h.form["koerper"] = koerper
					h.form["abwehr"] = {"schild": schild, "waffe": waffe}
					var d := Vector2.from_angle(deg_to_rad(float(g)))
					var w := e.neu("b", "FOES", art, d * 4.0, (-d).angle())
					w.p = d * e.angriffsplatz(w, h, false)
					var vor: Dictionary = e.vorstoss(w, h)
					var weit := float(vor.get("Biss", [0.0])[0])
					var a: Dictionary = w.form["angriffe"]["Biss"]
					var sp := Ebene.form_bei(a["spitze"], w.p + Vector2.from_angle(w.blick) * weit, w.blick)
					var lk := Ebene.form_luecke(sp, Ebene.form_bei(koerper, h.p, 0.0))
					text += " %s%+d %.2f" % [art.left(1), g, lk]
					if lk <= 0.0:
						gut += 1
			print("OFFEN %s %.2f |%s | %d" % [nm, t, text, gut])
			t += 0.05
	quit(0)
