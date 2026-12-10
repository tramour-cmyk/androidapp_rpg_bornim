# 438a (Chef 02.11., 14:49: „sowohl er als auch der Kleriker sind in der Lage, mit ihren Waffen beim Aufstehen sich durch das rechte
# Bein zu stechen“; 10.12., 22:18: „weil sich der Held dann ständig selbst mit dem Schwert eigentlich abgestochen hat“):
# misst je Held im Kampfort und je Sturz- und Aufstehbewegung Bild für Bild, ob Waffe oder Schild durch den eigenen Körper oder die
# Kleidung gehen (DESIGN-KAMPF E3). Genau, ohne Näherung: die Kanten des Waffennetzes als Strecken gegen die Dreiecke der Haut in
# der Pose des Bilds (Haut wie durchstich_1631 von Hand gerechnet). Die haltende Hand zählt nicht (Griff liegt in der Faust), beim
# Schild auch der Unterarm nicht (er ist dort angeschnallt). Dazu: wie tief Waffe und Schild im Boden stecken.
# Ausgabe je Bewegung: schlimmstes Bild, Zahl der Bilder mit Durchstich, getroffene Körperteile. Ende 1 bei einem Durchstich.
# Aufruf: godot --headless --path godot -s res://tests/sturz_frei_438a.gd [-- --klassen=FIGHTER,CLERIC --nur=<Bewegung> --alle]
#   --alle: jedes Bild mit Durchstich drucken (Zeit, Teil, Strecken)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Haut = preload("res://tests/haut_438a.gd")
const BODEN_CM := 2.0     # E3: Richtwert 2 cm

var _posen := []

func _merk(sk: Skeleton3D) -> void:
	_posen = []
	for i in sk.get_bone_count():
		_posen.append(sk.get_bone_global_pose(i))

var fehler := 0
var alle := false
var nur := ""
var bew := []     # --bew=: diese Bewegungen statt Sturz_* und Auf_* (Vergleich mit dem, was im Kampf schon läuft)
var schritt := 1.0 / 30.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var klassen := ["FIGHTER", "CLERIC"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--klassen="):
			klassen = Array(a.substr(10).split(","))
		elif a.begins_with("--nur="):
			nur = a.substr(6)
		elif a == "--alle":
			alle = true
		elif a.begins_with("--bew="):
			bew = Array(a.substr(6).split(","))
		elif a.begins_with("--schritt="):
			schritt = float(a.substr(10))
	for i in range(0, klassen.size(), 2):
		await _kampf(klassen[i], klassen[i + 1] if i + 1 < klassen.size() else "CLERIC")
	print("STURZFREI %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


func _kampf(held: String, soeldner: String) -> void:
	var p = Probe.new()
	p.hero_cls = held
	p.merc_cls = soeldner
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf = p.fight
	var bis := Time.get_ticks_msec() + 15000
	while kf.playing and Time.get_ticks_msec() < bis:
		await process_frame
	kf.playing = true
	for id in kf.figures:
		kf.figures[id].set_process(false)
	for id in kf.figures:
		var f = kf.figures[id]
		if f.fighter.monster != null:
			continue
		if not f.kauf:
			print("STURZFREI ohne Kauf (%s)" % id)
			continue
		await _figur(f, held if id != "merc" else soeldner)
	p.queue_free()
	await process_frame


func _figur(f: Node, klasse: String) -> void:
	var sk := _find(f.model, "Skeleton3D") as Skeleton3D
	var anim: AnimationPlayer = f.anim
	var netz := Haut.sammle(sk)
	var waffen := Haut.waffen(f, sk)
	if not sk.skeleton_updated.is_connected(_merk):
		sk.skeleton_updated.connect(_merk.bind(sk))
	var namen := []
	for n in anim.get_animation_list():
		if (bew.is_empty() and (String(n).begins_with("Sturz") or String(n).begins_with("Auf_"))) or String(n) in bew:
			namen.append(String(n))
	namen.sort()
	print("STURZFREI %s (%s): %d Ecken, %d Dreiecke, trägt %s; Bewegungen %s" % [f.fighter.id, klasse, netz.V.size(), netz.tri.size() / 3,
		", ".join(waffen.map(func(w): return "%s (%d Kanten)" % [w[0], w[2].size() / 2])), ", ".join(namen)])
	if namen.is_empty():
		print("STURZFREI FEHLER %s: keine Sturzbewegung" % f.fighter.id)
		fehler += 1
	var boden: float = f.global_position.y
	for n in namen:
		if nur != "" and n != nur:
			continue
		var lang := anim.get_animation(n).length
		anim.play(n, 0.0)
		var t := 0.0
		var bilder := 0
		var mit := 0
		var schlimm := 0
		var schlimm_t := 0.0
		var teile := {}
		var tief := 0.0
		var tief_t := 0.0
		var tief_was := ""
		while t <= lang + 0.001:
			anim.speed_scale = 0.0     # die Pose des Bilds gehört genau zu dieser Zeit
			anim.seek(t, true)
			await process_frame     # Anhänger, feste Faust und Schildhalt folgen der Pose wie im Spiel
			var posen := _posen     # mit Atem, fester Faust und Schildhalt, wie das Bild sie zeigt
			var V := Haut.haut(netz, posen)
			var zu_sk: Transform3D = sk.global_transform.affine_inverse()
			var hier := 0
			var hier_t := {}
			for w in waffen:
				var at: BoneAttachment3D = w[1]
				var rel: Transform3D = zu_sk * at.global_transform
				var S := PackedVector3Array()
				S.resize(w[2].size())
				var kasten := AABB()
				for i in w[2].size():
					S[i] = rel * w[2][i]
					if i == 0:
						kasten = AABB(S[i], Vector3.ZERO)
					else:
						kasten = kasten.expand(S[i])
					var y: float = (sk.global_transform * S[i]).y - boden
					if -y * 100.0 > tief:
						tief = -y * 100.0
						tief_t = t
						tief_was = w[0]
				kasten = kasten.grow(0.01)
				var tri: PackedInt32Array = netz.tri
				for k in range(0, tri.size(), 3):
					var a := V[tri[k]]
					var b := V[tri[k + 1]]
					var c := V[tri[k + 2]]
					if not (kasten.has_point(a) or kasten.has_point(b) or kasten.has_point(c)):
						continue
					var kn: String = netz.knochen[tri[k]]
					if kn.ends_with(w[4]) and (w[3] as Array).any(func(x): return kn.begins_with(x)):
						continue
					for i in range(0, S.size(), 2):
						if Geometry3D.segment_intersects_triangle(S[i], S[i + 1], a, b, c) != null:
							hier += 1
							var key := "%s durch %s/%s" % [w[0], netz.name[tri[k]], kn]
							hier_t[key] = int(hier_t.get(key, 0)) + 1
			bilder += 1
			if hier > 0:
				mit += 1
				for key in hier_t:
					teile[key] = maxi(int(teile.get(key, 0)), hier_t[key])
				if alle:
					print("  %s %.2f s: %s" % [n, t, hier_t])
			if hier > schlimm:
				schlimm = hier
				schlimm_t = t
			t += schritt
		var gut := mit == 0 and tief <= BODEN_CM
		if not gut:
			fehler += 1
		print("STURZFREI %s %s %s: %.2f s, %d von %d Bildern mit Durchstich, schlimmstes %.2f s (%d Kanten), Boden %.1f cm (%s, %.2f s) %s" % [
			"gut" if gut else "FEHLER", f.fighter.id, n, lang, mit, bilder, schlimm_t, schlimm, tief, tief_was, tief_t, teile])


func _find(n: Node, cls: String) -> Node:
	if n.is_class(cls):
		return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r:
			return r
	return null
