extends SceneTree
# K1-131 (Chef 31.12.2026: „Das sieht aus, als würde er das Schwert nicht in der Hand halten“): unterwegs bleibt die Waffe in der Faust,
# auch wenn die Figur atmet (Gebiet.atem_an vor tragen.gd). Je Volk (M, W) und Waffe über zwei Atemzüge im Stehen, in Ruhe und
# angestrengt: die Mitte der Faust darf quer zum Schaft nicht wandern. Gegenprobe „-- --alt“: Atem wieder zuletzt, muss rot sein.
# godot --headless --path godot --fixed-fps 30 -s res://tests/griff_atem_k1_131.gd   (Ende 0 = alles richtig)
const VOELKER := ["HUMAN", "ELF", "DWARF", "HALFLING", "HALF_ORC"]
const WAFFEN := ["longsword", "dagger", "battleaxe", "warhammer", "spear", "quarterstaff", "shortbow", "greataxe"]   # greataxe erst mit K1-038 im Bau
const ERLAUBT := 0.003   # m
const ERLAUBT_STAB := 0.008   # m: der Stab steht am Boden, der kurze Arm des Hügelvolks reicht 0,5 cm nicht nach (Schaft 3,5 cm dick)
var fehler := 0

class Spur:
	var sk: Skeleton3D
	var waffe: Node3D
	var seite := "r"
	var welche := ""   # feste Faust (Tragen.FAUST_DATEIEN), leer: Griffpunkt der Hand
	var orte: Array = []
	func nach() -> void:
		var o := waffe.global_transform.affine_inverse() * (sk.global_transform * faust())
		orte.append(Vector2(o.x, o.z) * waffe.global_transform.basis.get_scale().x)
	func faust() -> Vector3:
		if welche != "": return Tragen.faust_waffe(sk, seite, welche).origin
		return Tragen.faust_rahmen(sk, seite) * (Tragen.GRIFF_PUNKT if seite == "r" else Tragen.BOGEN_PUNKT)
	func weite() -> float:
		var a: Vector2 = orte[0]; var b: Vector2 = orte[0]
		for o in orte: a = a.min(o); b = b.max(o)
		return (b - a).length()

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	if HeldFigur.lade_info().is_empty():
		var kern := OS.get_environment("KERNTEST") == "1"     # nur der Kerntest überspringt ohne Kaufmodelle
		print("GRIFFATEM übersprungen (KERNTEST=1, ohne Kaufmodelle)" if kern else "GRIFFATEM FEHLER held-klassen.json fehlt")
		quit(0 if kern else 1); return
	var spuren: Array = []; var atem: Array = []
	for v in VOELKER:
		for g in ["m", "w"]:
			for w in WAFFEN:
				if not FileAccess.file_exists("res://daten/waffen/%s.bin" % w): continue
				var aus: Dictionary = HeldFigur.vorgabe("Wachsoldat").duplicate(true)
				aus["geschlecht"] = g
				var welt := Node3D.new(); root.add_child(welt)
				var m := HeldFigur.baue({"herkunft": "Wachsoldat", "volk": v, "aussehen": aus, "ausruestung": {"MAIN_HAND": {"base": w}}}, [])
				if m == null: fehler += 1; print("FEHLER keine Figur %s %s" % [v, g]); continue
				welt.add_child(m)
				var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
				var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
				Gebiet.bewegungen(ap, ["Stehen"]); ap.play("Stehen")
				var at = Gebiet.atem_an(m, ap, hash(v + g + w))
				if at == null: fehler += 1; print("FEHLER kein Atem %s %s" % [v, g]); continue
				var t: Tragen = null
				for c in sk.get_children(): if c is Tragen and c.waffe != null: t = c; break
				if t == null: fehler += 1; print("FEHLER keine Waffe %s %s %s" % [v, g, w]); continue
				atem.append(at)
				var s := Spur.new(); s.sk = sk; s.waffe = t.waffe; s.seite = t.seite
				s.welche = {"quarterstaff": "stab", "shortbow": "bogen", "greataxe": ""}.get(w, "einhand")
				if "--alt" in OS.get_cmdline_user_args(): sk.move_child(at, -1)
				spuren.append(["%s %s %s" % [v, g, w], s])
	for i in 10: await process_frame
	for e in spuren: (e[1].sk as Skeleton3D).skeleton_updated.connect(e[1].nach)
	for i in 150: await process_frame
	for a in atem: a.anstrengen(1.0)
	for i in 150: await process_frame
	var schlimm := 0.0
	for e in spuren:
		var w: float = e[1].weite()
		schlimm = maxf(schlimm, w)
		if w > (ERLAUBT_STAB if String(e[0]).ends_with("quarterstaff") else ERLAUBT): fehler += 1; print("FEHLER %s: Hand wandert %.1f cm am Griff" % [e[0], w * 100.0])
	print("GRIFFATEM %d Figuren, größte Wanderung %.2f cm, %d Fehler" % [spuren.size(), schlimm * 100.0, fehler])
	quit(1 if fehler or spuren.is_empty() else 0)
