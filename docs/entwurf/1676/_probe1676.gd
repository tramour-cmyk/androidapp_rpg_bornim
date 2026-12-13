# 1676 (Chef 18.11., 15:56 t299.4: „auf der rechten Armseite, wenn der Umhang dran ist, überdeckt er … Auf der linken ist es nicht so“;
# 16:50 Bild 1621 Gehen mit Zweihänder): Unterarmteil aus umhang_1570.gd (129b1341d). Jeder Held je Tracht M/W mit angelegtem Umhang,
# auf den Netzen des Spiels (HeldFigur.baue wie die Welt), Gehen (Ausrüstung der Tracht) und Gehen mit Zweihänder (Gehen_axt):
#  UNTERARM: sichtbare Ecken von Unterarm und Hand (Gewicht lowerarm/hand/Finger), deren Strahl zur Spielkamera zuerst den Umhang trifft
#    (Blick 30 Grad von oben, von vorn, schräg vorn und von der Seite des Arms), links und rechts getrennt gezählt (größte Zahl der Bilder).
#  BREITE: größte Breite des Umhangs quer zum Körper (Achse Hüftgelenk links-rechts, waagerecht) je Fall über alle Bilder, in cm (gegen main).
# Rot (Ende 1), wenn links oder rechts eine Ecke unter dem Umhang liegt (Zählung wie umhang_1570 daneben ausgegeben, siehe _arm_bedeckt).
# Run: godot --headless --path godot -s res://tests/unterarm_1676.gd [-- --nur=<Tracht>]   (ohne Kaufdateien „ohne Kauf“, 0)
extends SceneTree

const BILDER := 6
const ZELLE := 0.04
const GRENZE_ARM := 0
const AUSSER := ["Eye", "Brow", "Hair", "Haar", "Bart", "Beard", "Lash", "Teeth", "Tongue"]
const HERKUENFTE := ["Wachsoldat", "Zauberlehrling", "Jägerkind", "Klosterschüler", "Wanderer"]
const RUMPF := ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "neck_02", "clavicle_l", "clavicle_r", "upperarm_l", "upperarm_r"]
const FINGER := ["thumb", "index", "middle", "ring", "pinky"]

var fehler := 0
var faelle := 0
var _posen: Array = []
var _warte := false
var zeilen := []

func _initialize() -> void:
	_lauf.call_deferred()

static func ist_umhang(n: String) -> bool:
	return n.begins_with("Kleid_CLOAK") or n.begins_with("Teil_UMHANG")

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("UNTERARM1676 ohne Kauf, 0 Fehler")
		quit(0)
		return
	var nur := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = a.substr(6)
	var t0 := Time.get_ticks_msec()
	var summe := {"l": 0, "r": 0, "la": 0, "ra": 0}
	for h in HERKUENFTE:
		if nur != "" and not h.begins_with(nur): continue
		for g in ["m", "w"]:
			if not HeldFigur.da(h, g): continue
			var hw := BrsHeld.fuer_spiel("Test", "Mensch", h)
			# Gehen: Ausrüstung der Tracht mit Umhang
			var aus := hw.ausruestung.duplicate()
			aus["CLOAK"] = {"base": "cloak"}
			var m := HeldFigur.baue({"herkunft": h, "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": aus}, [])
			if m != null: await _figur("%s %s" % [h, g.to_upper()], m, "Gehen", summe)
			# Gehen mit Zweihänder, keine Nebenhand (wie umhang_1570)
			var az := hw.ausruestung.duplicate()
			az["CLOAK"] = {"base": "cloak"}; az["MAIN_HAND"] = {"base": "greatsword"}; az.erase("OFF_HAND")
			var mz := HeldFigur.baue({"herkunft": h, "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": az}, [])
			if mz != null: await _figur("%s %s" % [h, g.to_upper()], mz, "Gehen_axt", summe)
	for z in zeilen: print(z)
	print("UNTERARM1676 %d Fälle, Ecken unter Umhang links %d rechts %d (wie umhang_1570 links %d rechts %d), %d s" % [faelle, summe["l"], summe["r"], summe["la"], summe["ra"], (Time.get_ticks_msec() - t0) / 1000])
	print("UNTERARM1676 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _figur(name: String, m: Node3D, bew: String, summe: Dictionary) -> void:
	root.add_child(m)
	await process_frame
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if sk == null or ap == null:
		m.queue_free()
		return
	var netz := _sammle(sk)
	if netz.is_empty() or not (netz["umhang"] as Dictionary).values().has(true):
		print("FEHLER %s %s: kein Umhang sichtbar" % [name, bew])
		fehler += 1
		m.queue_free()
		return
	if not ap.has_animation(bew):
		print("FEHLER %s: Bewegung %s fehlt" % [name, bew])
		fehler += 1
		m.queue_free()
		return
	sk.skeleton_updated.connect(_nach_update.bind(sk))
	var haltung: Node = null
	for c in sk.get_children():
		if c is HeldFigur.Haltung: haltung = c
	ap.speed_scale = 0.0
	var an := ap.get_animation(bew)
	var arm := {"l": 0, "r": 0}; var arm_bild := {"l": -1, "r": -1}; var arm_alt := {"l": 0, "r": 0}
	var breit := 0.0
	for b in BILDER:
		ap.play(bew, 0.0)
		ap.seek(an.length * float(b) / float(BILDER), true)
		if haltung:
			haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
		_posen = []
		_warte = true
		await process_frame
		await process_frame
		if _posen.is_empty(): continue
		var lage := _haut(netz, _posen)
		var V: PackedVector3Array = lage[0]
		var N: PackedVector3Array = lage[1]
		var gitter := _gitter(V, netz["tri"])
		var dump := OS.get_environment("DUMP")
		if dump != "" and (name + " " + bew).replace(" ", "_") == OS.get_environment("FALL"):
			var f := FileAccess.open("%s_b%d.bin" % [dump, b], FileAccess.WRITE)
			f.store_32(V.size()); f.store_32((netz["tri"] as PackedInt32Array).size())
			f.store_buffer(V.to_byte_array()); f.store_buffer((netz["tri"] as PackedInt32Array).to_byte_array())
			f.store_buffer(netz["art"]); f.store_buffer(N.to_byte_array())
			f.store_buffer((netz["lage"] as PackedInt32Array).to_byte_array())
			f.close()
		for s in ["l", "r"]:
			var nn := _arm_bedeckt(netz, V, N, gitter, s)
			if nn[0] > arm[s]: arm[s] = nn[0]; arm_bild[s] = b
			arm_alt[s] = maxi(arm_alt[s], nn[1])
		breit = maxf(breit, _breite(netz, V, _posen, sk))
	faelle += 1
	summe["l"] += arm["l"]; summe["r"] += arm["r"]; summe["la"] += arm_alt["l"]; summe["ra"] += arm_alt["r"]
	var z := "UNTERARM1676 %s %s: Unterarm unter Umhang links %d rechts %d (Bild %d/%d; wie umhang_1570 links %d rechts %d), Umhang breit %.1f cm" % [name, bew, arm["l"], arm["r"], arm_bild["l"], arm_bild["r"], arm_alt["l"], arm_alt["r"], breit * 100.0]
	zeilen.append(z)
	print(z)
	if arm["l"] > GRENZE_ARM or arm["r"] > GRENZE_ARM:
		print("FEHLER %s %s: Umhang über dem Unterarm (links %d, rechts %d Ecken)" % [name, bew, arm["l"], arm["r"]])
		fehler += 1
	sk.skeleton_updated.disconnect(_nach_update)
	m.queue_free()
	await process_frame

# größte Breite des Umhangs quer zum Körper (von hinten): Achse Hüftgelenk links-rechts, waagerecht
func _breite(netz: Dictionary, V: PackedVector3Array, posen: Array, sk: Skeleton3D) -> float:
	var bl := sk.find_bone("thigh_l"); var br := sk.find_bone("thigh_r")
	if bl < 0 or br < 0: return 0.0
	var quer := ((posen[bl] as Transform3D).origin - (posen[br] as Transform3D).origin)
	quer.y = 0.0
	quer = quer.normalized()
	var art: PackedByteArray = netz["art"]
	var lo := INF; var hi := -INF
	for i in V.size():
		if art[i] != 2: continue
		var x := V[i].dot(quer)
		lo = minf(lo, x); hi = maxf(hi, x)
	return hi - lo if hi > lo else 0.0

func _nach_update(sk: Skeleton3D) -> void:
	if not _warte: return
	_warte = false
	_posen = []
	for i in sk.get_bone_count(): _posen.append(sk.get_bone_global_pose(i))

# Unterarm: sichtbare Ecken (Normale zur Kamera) von Unterarm/Hand der Seite s, deren Strahl zur Kamera zuerst den Umhang trifft;
# Blick der Spielkamera der Welt (30 Grad von oben) von vorn, schräg vorn und von der Seite dieses Arms (von der anderen Seite und von
# hinten deckt der Umhang den Arm zu Recht); größte Zahl -> [gezählt, wie umhang_1570]
# 1676: umhang_1570 übersprang die ganze eigene Lage (Körper samt Schulter und Oberarm ist ein Netzstück mit dem Unterarm); dann zählte
# ein Unterarm, den von der Seite die eigene Schulter verdeckt (Zweihänder vor der Brust, Strahl 18-58 cm durch Schulter und Oberarm),
# als „unter dem Umhang“. Jetzt sperrt der eigene Körper, nur Unterarm und Hand dieser Seite nicht (gezählt wird, was man sieht)
func _arm_bedeckt(netz: Dictionary, V: PackedVector3Array, N: PackedVector3Array, g: Dictionary, s: String) -> Array:
	var art: PackedByteArray = netz["art"]
	var soll := 3 if s == "l" else 4
	var best := 0; var best_alt := 0
	var vz := 1.0 if s == "l" else -1.0   # linke Seite +X
	for gier in [0.0, 45.0 * vz, 90.0 * vz]:
		# zur Kamera: Figur blickt nach +Z; Kamera vorn oben, um gier um die Hochachse gedreht
		var zur := Vector3(0, sin(deg_to_rad(30.0)), cos(deg_to_rad(30.0))).rotated(Vector3.UP, deg_to_rad(gier))
		var n := 0; var n_alt := 0
		for i in V.size():
			if art[i] != soll or N[i].dot(zur) < 0.2: continue
			var h: Array = _strahl_jede(V, netz, g, V[i] + N[i] * 0.002, zur, 0.6, netz["lage"][i], soll)
			if h[0] >= 0 and (netz["umhang"] as Dictionary).get(h[0], false): n += 1
			if h[1] >= 0 and (netz["umhang"] as Dictionary).get(h[1], false): n_alt += 1
		best = maxi(best, n); best_alt = maxi(best_alt, n_alt)
	return [best, best_alt]

# erster Treffer außer Unterarm/Hand dieser Seite (art soll) -> [Lage oder -1, wie umhang_1570: erster Treffer einer anderen Lage]
func _strahl_jede(V: PackedVector3Array, netz: Dictionary, g: Dictionary, von: Vector3, dir: Vector3, weit: float, l: int, soll: int) -> Array:
	var tri: PackedInt32Array = netz["tri"]; var lage: PackedInt32Array = netz["lage"]; var art: PackedByteArray = netz["art"]
	var bis := von + dir * weit
	var best := INF; var bl := -1
	var best_alt := INF; var bl_alt := -1
	var schritte := int(ceil(weit / (ZELLE * 0.5)))
	var gesehen := {}
	var zellen := {}
	for k in schritte + 1:
		zellen[_zelle(von + dir * (weit * float(k) / float(schritte)))] = true
	for z in zellen:
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					var c := (z as Vector3i) + Vector3i(dx, dy, dz)
					if not g.has(c): continue
					for t in g[c]:
						if gesehen.has(t): continue
						gesehen[t] = true
						var lt := lage[tri[t]]
						var eigen := lt == l and (art[tri[t]] == soll or art[tri[t + 1]] == soll or art[tri[t + 2]] == soll)
						if eigen: continue
						var hit = Geometry3D.segment_intersects_triangle(von, bis, V[tri[t]], V[tri[t + 1]], V[tri[t + 2]])
						if hit == null: continue
						var d := von.distance_to(hit)
						if d < best: best = d; bl = lt
						if lt != l and d < best_alt: best_alt = d; bl_alt = lt
	return [bl, bl_alt]

func _sammle(sk: Skeleton3D) -> Dictionary:
	var V := PackedVector3Array(); var N := PackedVector3Array()
	var tri := PackedInt32Array(); var lage := PackedInt32Array()
	var art := PackedByteArray()
	var teile := []
	var lname := []
	var umhang := {}
	var rand := PackedInt32Array()
	var knochen := {}
	for i in sk.get_bone_count(): knochen[i] = sk.get_bone_name(i)
	for me_ in sk.find_children("*", "MeshInstance3D", true, false):
		var me := me_ as MeshInstance3D
		if me.skin == null or me.mesh == null or not me.is_visible_in_tree(): continue
		var nm := String(me.name)
		if AUSSER.any(func(x): return x in nm): continue
		var bb := PackedInt32Array(); var bp := []
		for k in me.skin.get_bind_count():
			var bn := me.skin.get_bind_name(k)
			bb.append(sk.find_bone(bn) if bn != "" else me.skin.get_bind_bone(k))
			bp.append(me.skin.get_bind_pose(k))
		for s in me.mesh.get_surface_count():
			var a := me.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ns = a[Mesh.ARRAY_NORMAL]
			var bs = a[Mesh.ARRAY_BONES]; var ws = a[Mesh.ARRAY_WEIGHTS]; var ix = a[Mesh.ARRAY_INDEX]
			if vs.is_empty() or bs == null or ws == null or ns == null: continue
			if ix == null:
				ix = PackedInt32Array(range(vs.size()))
			var formen := me.mesh.surface_get_blend_shape_arrays(s)
			if not formen.is_empty():
				vs = vs.duplicate(); ns = (ns as PackedVector3Array).duplicate()
				var basis_v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var basis_n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
				for fi in formen.size():
					var w := me.get_blend_shape_value(fi)
					if absf(w) < 0.001: continue
					var fv: PackedVector3Array = formen[fi][Mesh.ARRAY_VERTEX]
					var fn = formen[fi][Mesh.ARRAY_NORMAL]
					for i in vs.size():
						vs[i] += (fv[i] - basis_v[i]) * w
						if fn is PackedVector3Array and not (fn as PackedVector3Array).is_empty(): ns[i] += (fn[i] - basis_n[i]) * w
			if ist_umhang(nm) and OS.get_environment("VERSUCH") != "": vs = _versuch(vs)
			var b0 := V.size()
			V.append_array(vs); N.append_array(ns)
			var nb := int(bs.size() / vs.size())
			if ist_umhang(nm) and OS.get_environment("VERSUCH2") != "": var r2: Array = _versuch2(vs, PackedInt32Array(bs), ws, nb, bb, sk); bs = r2[0]; ws = r2[1]
			var cloak := ist_umhang(nm)
			# Art je Ecke: Umhang; sonst Unterarm/Hand je Seite, Rumpf/Oberarm (größtes Gewicht)
			for i in vs.size():
				if cloak: art.append(2); continue
				var w_arm := {"l": 0.0, "r": 0.0}; var w_rumpf := 0.0; var w_sum := 0.0
				for k in nb:
					var w: float = ws[i * nb + k]
					if w <= 0.0: continue
					var bi: int = bb[bs[i * nb + k]]
					var bn := String(knochen.get(bi, ""))
					w_sum += w
					for sd in ["l", "r"]:
						if bn.ends_with("_" + sd) and (bn.begins_with("lowerarm") or bn.begins_with("hand") or FINGER.any(func(f): return bn.begins_with(f))):
							w_arm[sd] += w
					if bn in RUMPF: w_rumpf += w
				if w_arm["l"] > 0.5 * w_sum: art.append(3)
				elif w_arm["r"] > 0.5 * w_sum: art.append(4)
				elif w_rumpf > 0.5 * w_sum: art.append(1)
				else: art.append(0)
			var schweiss := {}
			var wid := PackedInt32Array(); wid.resize(vs.size())
			for i in vs.size():
				var key := Vector3i((vs[i] * 10000.0).round())
				if not schweiss.has(key): schweiss[key] = schweiss.size()
				wid[i] = schweiss[key]
			var eltern := PackedInt32Array(range(schweiss.size()))
			for t in range(0, ix.size(), 3):
				var r0 := _wurzel(eltern, wid[ix[t]])
				for q in [1, 2]:
					var r1 := _wurzel(eltern, wid[ix[t + q]])
					if r1 != r0: eltern[r1] = r0
			var stueck := {}
			for i in vs.size():
				var r := _wurzel(eltern, wid[i])
				if not stueck.has(r):
					stueck[r] = lname.size()
					umhang[lname.size()] = cloak
					lname.append("%s#%d" % [nm, stueck.size() - 1])
				lage.append(stueck[r])
			for t in ix.size(): tri.append(b0 + ix[t])
			var kanten := {}
			for t in range(0, ix.size(), 3):
				for q in 3:
					var x := wid[ix[t + q]]; var y := wid[ix[t + (q + 1) % 3]]
					var k := Vector2i(mini(x, y), maxi(x, y))
					kanten[k] = kanten.get(k, 0) + 1
			var am_rand := {}
			for k in kanten:
				if kanten[k] == 1: am_rand[k.x] = true; am_rand[k.y] = true
			for i in vs.size():
				if am_rand.has(wid[i]): rand.append(b0 + i)
			teile.append([b0, vs.size(), bs, ws, nb, bb, bp])
	if V.is_empty(): return {}
	return {"V": V, "N": N, "tri": tri, "lage": lage, "teile": teile, "lname": lname, "rand": rand, "art": art, "umhang": umhang}

func _wurzel(e: PackedInt32Array, i: int) -> int:
	while e[i] != i:
		e[i] = e[e[i]]
		i = e[i]
	return i

func _haut(netz: Dictionary, posen: Array) -> Array:
	var V0: PackedVector3Array = netz["V"]; var N0: PackedVector3Array = netz["N"]
	var V := PackedVector3Array(); V.resize(V0.size())
	var N := PackedVector3Array(); N.resize(V0.size())
	for tl in netz["teile"]:
		var b0: int = tl[0]; var anz: int = tl[1]; var bs = tl[2]; var ws = tl[3]; var n: int = tl[4]
		var bb: PackedInt32Array = tl[5]; var bp: Array = tl[6]
		var M := []
		for k in bb.size(): M.append((posen[bb[k]] as Transform3D) * (bp[k] as Transform3D) if bb[k] >= 0 else Transform3D.IDENTITY)
		for i in anz:
			var p := Vector3.ZERO; var q := Vector3.ZERO
			var v := V0[b0 + i]; var nn := N0[b0 + i]
			for k in n:
				var w: float = ws[i * n + k]
				if w <= 0.0: continue
				var t: Transform3D = M[bs[i * n + k]]
				p += (t * v) * w
				q += (t.basis * nn) * w
			V[b0 + i] = p
			N[b0 + i] = q.normalized()
	return [V, N]

func _zelle(p: Vector3) -> Vector3i:
	return Vector3i(floori(p.x / ZELLE), floori(p.y / ZELLE), floori(p.z / ZELLE))

func _gitter(V: PackedVector3Array, tri: PackedInt32Array) -> Dictionary:
	var g := {}
	for t in range(0, tri.size(), 3):
		var a := V[tri[t]]; var b := V[tri[t + 1]]; var c := V[tri[t + 2]]
		var lo := _zelle(Vector3(minf(a.x, minf(b.x, c.x)), minf(a.y, minf(b.y, c.y)), minf(a.z, minf(b.z, c.z))))
		var hi := _zelle(Vector3(maxf(a.x, maxf(b.x, c.x)), maxf(a.y, maxf(b.y, c.y)), maxf(a.z, maxf(b.z, c.z))))
		if (hi - lo).length_squared() > 75: continue
		for x in range(lo.x, hi.x + 1):
			for y in range(lo.y, hi.y + 1):
				for z in range(lo.z, hi.z + 1):
					var k := Vector3i(x, y, z)
					if g.has(k): g[k].append(t)
					else: g[k] = [t]
	return g

static func _st(x: float, a: float, b: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func _versuch(vs: PackedVector3Array) -> PackedVector3Array:
	var p := OS.get_environment("VERSUCH").split_floats(",")
	var o := vs.duplicate()
	for i in o.size():
		var v := o[i]
		var s := _st(absf(v.x), p[0], p[1]) * _st(v.y, p[2], p[3]) * (1.0 - _st(v.y, p[4], p[5]))
		if s <= 0.0: continue
		var zn := p[6] + p[7] * v.z
		if zn < v.z: o[i].z = lerpf(v.z, zn, s)
	return o

func _versuch2(vs: PackedVector3Array, bs, ws, nb: int, bb: PackedInt32Array, sk: Skeleton3D):
	var p := OS.get_environment("VERSUCH2").split_floats(",")   # y voll, y aus, x0, x1
	var w2: PackedFloat32Array = PackedFloat32Array(ws)
	var ziel := -1
	for k in bb.size():
		if bb[k] == sk.find_bone("spine_03"): ziel = k
	if ziel < 0:
		print("VERSUCH2 kein spine_03 im Skin"); return [bs, ws]
	var n := 0
	for i in vs.size():
		var f := (1.0 - _st(vs[i].y, p[0], p[1])) * _st(absf(vs[i].x), p[2], p[3])
		if f <= 0.0: continue
		var weg := 0.0; var slot_z := -1; var slot_frei := -1
		for k in nb:
			var bn := sk.get_bone_name(bb[bs[i * nb + k]])
			if w2[i * nb + k] > 0.0 and bn.begins_with("clavicle"):
				weg += w2[i * nb + k] * f; w2[i * nb + k] *= (1.0 - f)
			if bs[i * nb + k] == ziel and w2[i * nb + k] > 0.0: slot_z = k
			if w2[i * nb + k] <= 0.0 and slot_frei < 0: slot_frei = k
		if weg <= 0.0: continue
		if slot_z < 0 and slot_frei >= 0:
			slot_z = slot_frei; bs[i * nb + slot_z] = ziel; w2[i * nb + slot_z] = 0.0
		if slot_z < 0: continue
		w2[i * nb + slot_z] += weg; n += 1
	print("VERSUCH2 ", n, " Ecken Schlüsselbein -> spine_03")
	return [bs, w2]
