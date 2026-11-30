extends SceneTree
# 2091 (Frage Kampf 1627, Sokrates 29.11., 20:17 „A“): getroffen zuckten Goblin, Späher, Schamane und Kobold nicht zurück, sie
# zitterten nur (figur.gd hurt fand kein „Treffer“). Jedes der 12 Modelle (4 Arten je 3 Kits, goblin.py) hat „Treffer“ aus dem
# Helden-Treffer (v3/kampf.py getroffen): mindestens 0,45 s lang; im Ruck (0,08 s) das Becken um den Weg des Helden im Verhältnis
# der Körperhöhe zurück (goblin.py H_GOB zu v3/held3.py H); kein Fuß gleitet am Boden, der linke bleibt stehen; Anfang und Ende wie
# Bild 0 der Lauer („Stehen“, ohne Sprung); im Kampfort bleibt die Waffe in der Hand und geht nicht durch den eigenen Körper (E3,
# Weg der Waffe wie figur.gd _hieb_bahn). Ohne Bild, Sekunden.
# Aufruf: im Ordner godot mit -s res://tests/treffer_2091.gd   (Exit 0 = gut; ohne gebaute Modelle FALSCH); TREFFER_LOG=1 je Bild

const Figur = preload("res://kampf/figur.gd")
const Probe = preload("res://kampf/probe.gd")
const DATEN := "res://kampf/daten"
const KITS := {"goblin": ["leder", "kappe", "helm"], "goblin_archer": ["kapuze", "kappe", "fell"],
	"goblin_shaman": ["robe", "fell", "beides"], "kobold": ["kappe", "schild", "fell"]}
const GRUPPE := {"goblin": "GOBLINS", "goblin_archer": "SCOUTS", "goblin_shaman": "SHAMANS", "kobold": "KOBOLDS"}
const H_HELD := 1.75            # v3/held3.py H = 175 cm
const BECKEN_HELD := 0.16       # v3/kampf.py getroffen: becken((-0.03, 0.16, -0.05))
const BECKEN_SPIEL := 0.15      # Anteil Abweichung vom Weg im Verhältnis
const GLEIT_M := 0.005          # so weit darf ein Fuß am Boden je Bild wandern
const BODEN_M := 0.01           # Fuß am Boden: Ballen höchstens so hoch über seinem tiefsten Stand
const STAND_M := 0.01           # der linke Fuß bleibt stehen
const LAUER_M := 0.01           # Anfang und Ende gegen Bild 0 der Lauer (jeder Knochen)
const KOERPER_M := 0.0
var log_an := OS.get_environment("TREFFER_LOG") != ""
var f := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var n := 0
	for a in KITS:
		for k in KITS[a]:
			n += _modell(a, k)
	if n < 12:
		print("TREFFER2091 FALSCH nur %d von 12 Modellen geprüft (gebaut?)" % n)
		f += 1
	var gesehen := {}
	for a in KITS:
		await _kampf(a, gesehen)
	if gesehen.size() < 12:
		print("TREFFER2091 FALSCH im Kampfort nur %d von 12 Modellen (%s)" % [gesehen.size(), ", ".join(gesehen.keys())])
		f += 1
	print("TREFFER2091 %s (%d Modelle, %d im Kampfort)" % ["gut" if f == 0 else "%d Fehler" % f, n, gesehen.size()])
	quit(1 if f > 0 else 0)


func _modell(a: String, k: String) -> int:
	var nm := "%s-%s.bin" % [a, k]
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var b := Figur.lade_bin("%s/%s" % [DATEN, nm])
	if b.is_empty() or doc.append_from_buffer(b, "", st) != OK:
		print("TREFFER2091 FALSCH %s: fehlt" % nm)
		f += 1
		return 0
	var sz := doc.generate_scene(st, 30.0, false, false) as Node3D
	root.add_child(sz)
	var ap := _find(sz, "AnimationPlayer") as AnimationPlayer
	var sk := _find(sz, "Skeleton3D") as Skeleton3D
	if ap == null or sk == null or not ap.has_animation("Treffer") or not ap.has_animation("Stehen"):
		print("TREFFER2091 FALSCH %s: ohne Treffer (Bewegungen %s)" % [nm, ap.get_animation_list() if ap else []])
		f += 1
		sz.queue_free()
		return 1
	var l := ap.get_animation("Treffer").length
	var h := 0.80 if a == "kobold" else 1.08     # goblin.py H_GOB
	var soll := BECKEN_HELD * h / H_HELD
	var bild: Array = []     # je Bild: {Knochen: Weltlage}
	var t := 0.0
	while t <= l + 0.001:
		bild.append(_lage(ap, sk, "Treffer", minf(t, l)))
		t += 1.0 / 30.0
	var lauer: Dictionary = _lage(ap, sk, "Stehen", 0.0)
	var zur := _zurueck(bild[0], _lage(ap, sk, "Treffer", 0.08))     # im Ruck (v3/kampf.py Zeitfolge 0,08 s)
	var gleit := 0.0
	var stand := 0.0
	var tief := {}
	for s in ["L", "R"]:
		tief[s] = INF
		for bl in bild:
			tief[s] = minf(tief[s], (bl["ball%s-toe%s" % [s, s]] as Vector3).y)
	for j in range(1, bild.size()):
		for s in ["L", "R"]:
			var q0: Vector3 = bild[j - 1]["ball%s-toe%s" % [s, s]]
			var q1: Vector3 = bild[j]["ball%s-toe%s" % [s, s]]
			var k0: Vector3 = bild[j - 1]["ankle%s-ball%s" % [s, s]]
			var k1: Vector3 = bild[j]["ankle%s-ball%s" % [s, s]]
			if maxf(q0.y, q1.y) <= tief[s] + BODEN_M:
				gleit = maxf(gleit, maxf(Vector2(q1.x - q0.x, q1.z - q0.z).length(), Vector2(k1.x - k0.x, k1.z - k0.z).length()))
		var l0: Vector3 = bild[0]["ballL-toeL"]
		var lj: Vector3 = bild[j]["ballL-toeL"]
		stand = maxf(stand, l0.distance_to(lj))
	var anfang := _abstand(bild[0], lauer)
	var ende := _abstand(bild[bild.size() - 1], lauer)
	var sprung := 0.0
	for j in range(1, bild.size()):
		sprung = maxf(sprung, _abstand(bild[j - 1], bild[j]))
	if log_an:
		for j in bild.size():
			var pj: Vector3 = bild[j]["pelvis-waist"]
			print("  %s %.3f s: Becken (%.3f, %.3f, %.3f), Ballen L %.3f R %.3f hoch" % [nm, j / 30.0, pj.x, pj.y, pj.z,
				(bild[j]["ballL-toeL"] as Vector3).y, (bild[j]["ballR-toeR"] as Vector3).y])
	var gut: bool = l >= 0.45 and absf(zur - soll) <= BECKEN_SPIEL * soll and gleit <= GLEIT_M and stand <= STAND_M \
		and anfang <= LAUER_M and ende <= LAUER_M
	print("TREFFER2091 %s %s: Treffer %.2f s, Becken im Ruck %.3f m zurück (Soll %.3f), Fuß am Boden je Bild bis %.3f m, linker Fuß %.3f m, Anfang %.3f m und Ende %.3f m von der Lauer, größter Schritt je Bild %.3f m" % [
		"ok" if gut else "FALSCH", nm, l, zur, soll, gleit, stand, anfang, ende, sprung])
	if not gut:
		f += 1
	sz.queue_free()
	return 1


## Weltlage aller Knochen in [an] bei [t] s
func _lage(ap: AnimationPlayer, sk: Skeleton3D, an: String, t: float) -> Dictionary:
	ap.play(an, 0.0)
	ap.seek(t, true)
	sk.force_update_all_bone_transforms()
	var d := {}
	for i in sk.get_bone_count():
		d[sk.get_bone_name(i)] = sk.global_transform * sk.get_bone_global_pose(i).origin
	return d


## Weg des Beckens nach hinten im Raum des Modells (Blender −Y vorn wird im glTF +Z vorn; zurück ist −Z)
func _zurueck(a: Dictionary, b: Dictionary) -> float:
	return -((b["pelvis-waist"] as Vector3) - (a["pelvis-waist"] as Vector3)).z


func _abstand(a: Dictionary, b: Dictionary) -> float:
	var m := 0.0
	for k in a:
		if b.has(k):
			m = maxf(m, (a[k] as Vector3).distance_to(b[k]))
	return m


## im Kampfort: Waffe in der Hand und nicht durch den eigenen Körper im ganzen Treffer
func _kampf(a: String, gesehen: Dictionary) -> void:
	for lauf in 3:
		var p = Probe.new()
		p.hero_cls = "FIGHTER"
		p.merc_cls = "CLERIC"
		p.foe = GRUPPE[a]
		root.add_child(p)
		await process_frame
		p._start(5)
		for i in 6:
			await process_frame
		var kf = p.fight
		if kf != null:
			var feinde := []
			for id in kf.figures:
				if kf.figures[id].fighter.monster != null:
					feinde.append(kf.figures[id])
			for fe in feinde:
				var nm := String(fe._model_path()).get_file()
				if nm.begins_with(a + "-") and not gesehen.has(nm):
					gesehen[nm] = true
					_waffe(nm, fe)
		p.queue_free()
		await process_frame


func _waffe(nm: String, fig) -> void:
	if fig.anim == null or not fig.anim.has_animation("Treffer"):
		print("TREFFER2091 FALSCH %s im Kampfort: ohne Treffer" % nm)
		f += 1
		return
	var bahn: Array = fig._hieb_bahn("Treffer")
	var sk := fig._find(fig.model, "Skeleton3D") as Skeleton3D
	var inv := Transform3D(Basis(Vector3.UP, fig.rotation.y), fig.global_position).affine_inverse()
	var ohne := 0
	var koerper := INF
	var k0 := INF
	fig.anim.play("Treffer", 0.0)
	for b in bahn:
		if (b[1] as Array).is_empty():
			ohne += 1
		# Körper ohne die Arme (Schulter bis Handgelenk): die Hand hält die Waffe, der Unterarm liegt an ihr
		fig.anim.seek(float(b[0]), true)
		sk.force_update_all_bone_transforms()
		var kb := INF
		for c in fig.koerper():
			var kn := String(c[3]) if c.size() > 3 else ""
			var erst := kn.get_slice("-", 0).left(2)
			if erst in ["sh", "up", "el", "fo", "wr"] or kn.contains("-sh"):
				continue
			for w in b[1]:
				var pq := Geometry3D.get_closest_points_between_segments(w[0], w[1], inv * (c[0] as Vector3), inv * (c[1] as Vector3))
				kb = minf(kb, pq[0].distance_to(pq[1]) - float(w[2]) - float(c[2]))
		koerper = minf(koerper, kb)
		if float(b[0]) == 0.0:
			k0 = kb
		if log_an and not (b[1] as Array).is_empty():
			var w0: Array = b[1][0]
			print("  %s %.3f s: Griff (%.2f, %.2f, %.2f), zum Körper %.3f m" % [nm, b[0], w0[0].x, w0[0].y, w0[0].z, kb])
	var gut: bool = not bahn.is_empty() and ohne == 0 and koerper >= KOERPER_M
	print("TREFFER2091 %s %s im Kampfort: Waffe in %d von %d Bildern an der Hand, zum eigenen Körper ohne Arme %.3f m (Lauer %.3f m)" % [
		"ok" if gut else "FALSCH", nm, bahn.size() - ohne, bahn.size(), koerper, k0])
	if not gut:
		f += 1


func _find(n: Node, cls: String) -> Node:
	if n.is_class(cls):
		return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r:
			return r
	return null
