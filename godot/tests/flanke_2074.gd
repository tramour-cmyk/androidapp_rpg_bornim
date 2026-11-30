extends SceneTree
# 2074 (Chef 18.11., 21:47: „… ein riesiges Krebsgeschwür an der Seite“; Chef 29.11., 12:11: Beule auf dem Foto noch da; Bild 1535:
# Loch über dem Gürtel am hängenden Arm bei Bram, Schlitz bei Garrick). Misst am gezeichneten Netz der Leute mit Kaufkleid, je Ruhe-
# bewegung und Zeitpunkt (wie durchstich_1631: Bewegung steht, Haltung sofort am Sollwert):
# BEULE (Figur-Profil: „Bei gehobenem Arm beult die Flanke nicht über Körperbreite aus“): Kleid im Rumpfband (Ruhelage zwischen Hüfte +
#   8 cm und Oberarmgelenk - OBEN, nicht weiter seitlich als das Oberarmgelenk; ohne Stücke, die unter 0,6 m reichen: Umhang, Hose, Robe);
#   auf der Seite der gehobenen Hand (mindestens 25 cm höher als die andere) je 4-cm-Scheibe seitlicher Abstand zur Rumpfmitte (spine_02,
#   Achse Oberschenkel rechts -> links), Kleid minus Haut des Rumpfs in derselben Scheibe; größter Wert in cm.
# LOCH (Bild 1535: Loch über dem Gürtel am hängenden Arm): Rasterblick 1 cm wie die Spielkamera (35 Grad von oben, von vorn und 40 Grad
#   schräg), nur Flanke am hängenden Arm im Rumpfband bis ACHSEL unter dem Oberarmgelenk: Zellen, in denen man die Innenseite des Kleids
#   oder die Haut des Rumpfs sieht, in cm².
# Rot (Ende 1), wenn in einer Pose von FAELLE die Beule über BEULE_CM oder das Loch über LOCH_CM2 liegt.
# Run: godot --headless --path godot -s res://tests/flanke_2074.gd [-- --alle]   (--alle: jede Person mit Kaufkleid, nur gemessen;
#   ohne Kaufdateien „ohne Kauf“, 0)

const BILDER := 8
const BEULE_CM := 3.0   # Kittel über der Haut: Stoffdicke und Abstand, an Brams Taille ohne Armheben 2,5 cm (Ruhelage)
const LOCH_CM2 := 1
const HAND_HOCH := 0.25
const ACHSEL := 0.20   # Lochband endet 20 cm unter dem Oberarmgelenk (Achsel faltet sich beim Armheben ohnehin)
const OBEN := 0.15     # Beulenband endet 15 cm unter dem Oberarmgelenk (darüber die Achsel: dort geht der Stoff mit dem Arm wie echter Stoff)
const FAELLE := {"garrick": ["Ruhe_Trinken", "Ruhe_Greifen"], "bram": ["Ruhe_Trinken", "Ruhe_Greifen"]}
const LEIB := ["Body", "Regular", "Superhero", "Leib"]   # Haut des Rumpfs (Kaufkörper)
const KOERPER := ["Body", "Regular", "Superhero", "Head", "Hand", "Eye", "Brow", "Hair", "Haar", "Bart", "Beard", "Lash", "Teeth", "Tongue", "Leib", "Kopf"]

var fehler := 0
var _posen: Array = []
var _warte := false
var _dbg_t: Array = []


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("FLANKE2074 ohne Kauf, 0 Fehler")
		quit(0)
		return
	var alle := "--alle" in OS.get_cmdline_user_args()
	var ids: Array = FAELLE.keys()
	if alle:
		ids = []
		var d := DirAccess.open("res://daten")
		for f in d.get_files():
			if f.begins_with("held_L_") and f.ends_with(".bin"):
				var id := f.trim_prefix("held_L_").get_slice("_", 0)
				if id not in ids: ids.append(id)
	for id in ids:
		var m := HeldFigur.person(id, [])
		if m == null:
			print("FLANKE2074 %s fehlt" % id)
			if id in FAELLE: fehler += 1
			continue
		var ruhe: Array = []
		for r in HeldFigur.ruhe_von(id):
			if r not in ruhe: ruhe.append(r)
		await _figur(id, m, ruhe)
	print("FLANKE2074 %d Fehler" % fehler)
	quit(1 if fehler else 0)


func _figur(id: String, m: Node3D, ruhe: Array) -> void:
	root.add_child(m)
	await process_frame
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if sk == null or ap == null:
		m.queue_free(); return
	var netz := _sammle(sk)
	var rest := []
	for i in sk.get_bone_count(): rest.append(sk.get_bone_global_rest(i))
	var lage0 := _haut(netz, rest)
	var V0: PackedVector3Array = lage0[0]

	var b := {}
	for n in ["pelvis", "spine_02", "spine_03", "upperarm_l", "upperarm_r", "hand_l", "hand_r", "thigh_l", "thigh_r"]:
		b[n] = sk.find_bone(n)
		if b[n] < 0:
			print("FLANKE2074 %s ohne Knochen %s" % [id, n]); m.queue_free(); return
	var r_pel: Transform3D = rest[b["pelvis"]]; var r_al: Transform3D = rest[b["upperarm_l"]]; var r_ar: Transform3D = rest[b["upperarm_r"]]
	var y_lo := r_pel.origin.y + 0.08
	var y_hi := minf(r_al.origin.y, r_ar.origin.y) - OBEN
	var y_loch := minf(r_al.origin.y, r_ar.origin.y) - ACHSEL
	var x_mid := (r_al.origin.x + r_ar.origin.x) * 0.5
	var x_max := absf(r_al.origin.x - r_ar.origin.x) * 0.5
	var band := PackedInt32Array(); var haut_band := PackedInt32Array()
	for i in V0.size():
		if V0[i].y > y_lo and V0[i].y < y_hi and absf(V0[i].x - x_mid) < x_max:
			if netz["kleid"][i] and not netz["lang"][i]: band.append(i)
			elif netz["haut"][i]: haut_band.append(i)
	sk.skeleton_updated.connect(_nach_update.bind(sk))
	var haltung: Node = null
	for c in sk.get_children():
		if c is HeldFigur.Haltung: haltung = c
	ap.speed_scale = 0.0
	# Dreiecke für die Sicht: Kleid im Rumpfband (Ruhelage), Haut im Rumpfband, alles andere verdeckt nur
	var T: PackedInt32Array = netz["tri"]
	var art := PackedByteArray()   # 0 verdeckt nur, 1 Kleid im Rumpf, 2 Haut im Rumpf
	for t in range(0, T.size(), 3):
		var im_rumpf := true
		for q in 3:
			var p := V0[T[t + q]]
			im_rumpf = im_rumpf and p.y > y_lo and p.y < y_loch and absf(p.x - x_mid) < x_max
		art.append(0 if not im_rumpf else (1 if netz["kleid"][T[t]] else 2))
	for bew in ruhe:
		if not ap.has_animation(bew): continue
		var an := ap.get_animation(bew)
		var beule := -99.0; var beule_bild := -1; var gehoben := ""; var beule_y := 0.0; var beule_netz := ""
		var loch := 0; var loch_bild := -1; var loch_wo := ""; var dbg_best: Array = []
		for k in BILDER:
			var pose := await _pose(ap, haltung, bew, an.length * float(k) / float(BILDER))
			if pose.is_empty(): continue
			var lage := _haut(netz, pose)
			var V: PackedVector3Array = lage[0]; var NN: PackedVector3Array = lage[1]
			# Beule
			var hl: Transform3D = pose[b["hand_l"]]; var hr: Transform3D = pose[b["hand_r"]]
			var dh := hl.origin.y - hr.origin.y
			if absf(dh) >= HAND_HOCH and band.size() > 0:
				# je Scheibe (4 cm, Ruhelage) auf der Seite der gehobenen Hand: Kleid seitlich gegen Haut des Rumpfs (spine_02, Achse der
				# Oberschenkel); die Haut bewegt sich mit dem Rumpf, das Kleid soll ihr anliegen
				var c: Vector3 = (pose[b["spine_02"]] as Transform3D).origin
				var x := ((pose[b["thigh_l"]] as Transform3D).origin - (pose[b["thigh_r"]] as Transform3D).origin)
				x.y = 0.0; x = x.normalized()
				var sg := 1.0 if dh > 0 else -1.0
				var kl := {}; var ha := {}; var kl_i := {}
				for i in band:
					var sc := int(floor(V0[i].y / 0.04)); var w := (V[i] - c).dot(x) * sg
					if w > kl.get(sc, -1.0):
						kl[sc] = w; kl_i[sc] = i
				for i in haut_band:
					if (V0[i].x - x_mid) * sg < 0.10: continue   # nur Haut an der Flanke (in der Mitte bleibt unter dem Kleid oft nur ein Rest)
					var sc := int(floor(V0[i].y / 0.04)); var w := (V[i] - c).dot(x) * sg
					ha[sc] = maxf(ha.get(sc, -1.0), w)
				for sc in kl:
					if not ha.has(sc): continue
					var d: float = (kl[sc] - ha[sc]) * 100.0
					if d > beule:
						beule = d; beule_bild = k; gehoben = "links" if dh > 0 else "rechts"; beule_y = sc * 0.04 + 0.02; beule_netz = "%s, %s" % [netz["name"][kl_i[sc]], _knochen(netz, sk, kl_i[sc])]
			# Loch: Blick wie die Spielkamera (von vorn oben, auch schräg von links und rechts) auf den Rumpf
			var n := 0; var wo := ""; var dreh_liste: Array
			var quer := (pose[b["thigh_l"]] as Transform3D).origin - (pose[b["thigh_r"]] as Transform3D).origin
			quer.y = 0.0
			var vorn := quer.normalized().cross(Vector3.UP)
			if absf(dh) < HAND_HOCH: dreh_liste = []
			else: dreh_liste = [-40.0, 0.0, 40.0]
			var mitte_r: Vector3 = (pose[b["spine_02"]] as Transform3D).origin
			var haengt := -quer.normalized() * signf(dh)   # Seite des hängenden Arms
			for dreh in dreh_liste:
				var blick := -(vorn.rotated(Vector3.UP, deg_to_rad(dreh)) * cos(deg_to_rad(35.0)) + Vector3.UP * sin(deg_to_rad(35.0))).normalized()
				_dbg_t = []
				var r := _sicht(V, NN, T, art, blick, mitte_r, haengt)
				if OS.has_environment("FLANKE_K") and k == int(OS.get_environment("FLANKE_K")) and int(dreh) == int(OS.get_environment("FLANKE_DREH")):
					var f := FileAccess.open(OS.get_environment("FLANKE_DUMP") + "/%s_%s.json" % [id, bew], FileAccess.WRITE)
					var vv := []; var nn := []
					for q in V: vv.append([q.x, q.y, q.z])
					for q in NN: nn.append([q.x, q.y, q.z])
					f.store_string(JSON.stringify({"V": vv, "N": nn, "T": Array(T), "art": Array(art), "blick": [blick.x, blick.y, blick.z], "rm": [mitte_r.x, mitte_r.y, mitte_r.z], "seite": [haengt.x, haengt.y, haengt.z], "innen": _dbg_t, "kleid": netz["kleid"], "arm": _armanteil(netz, sk), "V0": Array(V0).map(func(q): return [q.x, q.y, q.z])}))
					f.close()
				if r[0] > n:
					n = r[0]; wo = "Blick %+.0f Grad: %s" % [dreh, r[1]]
					if r[0] > loch:
						dbg_best = _dbg_t.duplicate()
						if OS.has_environment("FLANKE_DUMP") and not OS.has_environment("FLANKE_K"):
							var f := FileAccess.open(OS.get_environment("FLANKE_DUMP") + "/%s_%s.json" % [id, bew], FileAccess.WRITE)
							var vv := []; var nn := []
							for q in V: vv.append([q.x, q.y, q.z])
							for q in NN: nn.append([q.x, q.y, q.z])
							f.store_string(JSON.stringify({"V": vv, "N": nn, "T": Array(T), "art": Array(art), "blick": [blick.x, blick.y, blick.z], "rm": [mitte_r.x, mitte_r.y, mitte_r.z], "seite": [haengt.x, haengt.y, haengt.z], "innen": _dbg_t, "kleid": netz["kleid"], "V0": Array(V0).map(func(q): return [q.x, q.y, q.z])}))
							f.close()
			if n > loch:
				loch = n; loch_bild = k; loch_wo = wo
		for bt in dbg_best:
			var ii: int = T[bt]
			print("DBG2074 %s %s %s rest %s knochen %s" % [id, bew, netz["name"][ii], V0[ii], _knochen(netz, sk, ii)])
		var pruefen: bool = id in FAELLE and bew in FAELLE[id]
		var tb := ("Beule %.1f cm über der Haut (gehoben %s, Zeitpunkt %d, Ruhehöhe %.2f m, %s)" % [beule, gehoben, beule_bild, beule_y, beule_netz]) if beule_bild >= 0 else "Beule – (keine Hand gehoben)"
		print("FLANKE2074 %s %s: %s; Loch %d cm² (Zeitpunkt %d; %s)%s" % [id, bew, tb, loch, loch_bild, loch_wo, "" if pruefen else " [nur gemessen]"])
		if not pruefen: continue
		if beule > BEULE_CM:
			print("FEHLER %s %s: Flanke unter dem gehobenen Arm %.1f cm seitlich über der Haut des Rumpfs (Grenze %.1f)" % [id, bew, beule, BEULE_CM]); fehler += 1
		if loch > LOCH_CM2:
			print("FEHLER %s %s: durch das Kleid sichtbar: %d cm² Innenseite oder Haut am Rumpf" % [id, bew, loch]); fehler += 1
	sk.skeleton_updated.disconnect(_nach_update)
	m.queue_free()
	await process_frame


# Rasterblick (1 cm) entlang blick: je Zelle das vorderste Dreieck; zählt Zellen auf der Flanke am hängenden Arm (über 5 cm seitlich der
# Rumpfmitte), deren vorderstes Dreieck die Innenseite des Kleids (Rückseite, Normale vom Betrachter weg) oder Haut im Rumpfband ist
func _sicht(V: PackedVector3Array, N: PackedVector3Array, T: PackedInt32Array, art: PackedByteArray, blick: Vector3, rm: Vector3, seite: Vector3) -> Array:
	var u := blick.cross(Vector3.UP).normalized(); var v := u.cross(blick).normalized()
	var zellen := {}
	for t in range(0, T.size(), 3):
		var a := V[T[t]]; var b := V[T[t + 1]]; var c := V[T[t + 2]]
		var lo := Vector2(minf(a.dot(u), minf(b.dot(u), c.dot(u))), minf(a.dot(v), minf(b.dot(v), c.dot(v))))
		var hi := Vector2(maxf(a.dot(u), maxf(b.dot(u), c.dot(u))), maxf(a.dot(v), maxf(b.dot(v), c.dot(v))))
		for zx in range(floori(lo.x * 100.0), floori(hi.x * 100.0) + 1):
			for zy in range(floori(lo.y * 100.0), floori(hi.y * 100.0) + 1):
				var k := Vector2i(zx, zy)
				if not zellen.has(k): zellen[k] = PackedInt32Array()
				zellen[k].append(t)
	var n := 0; var innen := 0; var haut := 0; var hoch := 0.0
	for k in zellen:
		var mitte: Vector3 = u * ((k.x + 0.5) / 100.0) + v * ((k.y + 0.5) / 100.0) - blick * 10.0
		var best := 1e9; var bt := -1
		for t in zellen[k]:
			var d := _strahl(mitte, blick, V[T[t]], V[T[t + 1]], V[T[t + 2]])
			if d > 0.0 and d < best: best = d; bt = t
		if bt < 0 or art[bt / 3] == 0: continue
		if (mitte + blick * best - rm).dot(seite) < 0.05: continue   # nur die Flanke am hängenden Arm
		if art[bt / 3] == 2:
			n += 1; haut += 1; hoch = (mitte + blick * best).y
		elif (N[T[bt]] + N[T[bt + 1]] + N[T[bt + 2]]).dot(blick) > 0.0:
			n += 1; innen += 1; hoch = (mitte + blick * best).y
			if OS.has_environment("FLANKE_DBG"): _dbg_t.append(bt)
	return [n, "Innenseite %d, Haut %d, zuletzt y %.2f" % [innen, haut, hoch]]


# Möller-Trumbore: Abstand längs d bis zum Dreieck, -1 ohne Treffer
func _strahl(o: Vector3, d: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var e1 := b - a; var e2 := c - a
	var p := d.cross(e2); var det := e1.dot(p)
	if absf(det) < 1e-12: return -1.0
	var f := 1.0 / det; var s := o - a
	var uu := f * s.dot(p)
	if uu < 0.0 or uu > 1.0: return -1.0
	var q := s.cross(e1); var vv := f * d.dot(q)
	if vv < 0.0 or uu + vv > 1.0: return -1.0
	return f * e2.dot(q)


func _pose(ap: AnimationPlayer, haltung: Node, bew: String, t: float) -> Array:
	ap.play(bew, 0.0)
	ap.seek(t, true)
	if haltung:
		haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
	_posen = []
	_warte = true
	await process_frame
	await process_frame
	return _posen


# stärkster Knochen einer Ecke (Name)
func _knochen(netz: Dictionary, sk: Skeleton3D, i: int) -> String:
	for tl in netz["teile"]:
		var b0: int = tl[0]
		if i < b0 or i >= b0 + int(tl[1]): continue
		var n: int = tl[4]; var bs = tl[2]; var ws = tl[3]; var bb: PackedInt32Array = tl[5]
		var best := 0; var bw := -1.0
		for k in n:
			if ws[(i - b0) * n + k] > bw: bw = ws[(i - b0) * n + k]; best = bs[(i - b0) * n + k]
		return "%s %.2f" % [sk.get_bone_name(bb[best]) if bb[best] >= 0 else "?", bw]
	return "?"


func _armanteil(netz: Dictionary, sk: Skeleton3D) -> Array:
	var r := []
	for tl in netz["teile"]:
		var n: int = tl[4]; var bs = tl[2]; var ws = tl[3]; var bb: PackedInt32Array = tl[5]
		for i in int(tl[1]):
			var a := 0.0
			for k in n:
				var bi: int = bb[bs[i * n + k]]
				if bi >= 0 and String(sk.get_bone_name(bi)).begins_with("upperarm"): a += ws[i * n + k]
			r.append(a)
	return r


func _wurzel(e: PackedInt32Array, i: int) -> int:
	while e[i] != i:
		e[i] = e[e[i]]; i = e[i]
	return i


func _vereine(e: PackedInt32Array, a: int, b: int) -> void:
	var ra := _wurzel(e, a); var rb := _wurzel(e, b)
	if ra != rb: e[ra] = rb


func _nach_update(sk: Skeleton3D) -> void:
	if not _warte: return
	_warte = false
	_posen = []
	for i in sk.get_bone_count(): _posen.append(sk.get_bone_global_pose(i))


# Ecken aller sichtbaren gebundenen Netze; kleid: nicht Körper, Kopf, Haar
func _sammle(sk: Skeleton3D) -> Dictionary:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var kleid := []; var name := []; var teile := []; var haut := []; var lang := []
	var tri := PackedInt32Array(); var netze := []
	for me_ in sk.find_children("*", "MeshInstance3D", true, false):
		var me := me_ as MeshInstance3D
		if me.skin == null or me.mesh == null or not me.is_visible_in_tree(): continue
		var nm := String(me.name)
		var ist_kleid := not KOERPER.any(func(x): return x in nm)
		netze.append(nm + ("" if ist_kleid else "(Haut)"))
		var bb := PackedInt32Array(); var bp := []
		for k in me.skin.get_bind_count():
			var bn := me.skin.get_bind_name(k)
			bb.append(sk.find_bone(bn) if bn != "" else me.skin.get_bind_bone(k))
			bp.append(me.skin.get_bind_pose(k))
		for s in me.mesh.get_surface_count():
			var a := me.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bs = a[Mesh.ARRAY_BONES]; var ws = a[Mesh.ARRAY_WEIGHTS]; var ns = a[Mesh.ARRAY_NORMAL]; var ix = a[Mesh.ARRAY_INDEX]
			if vs.is_empty() or bs == null or ws == null or ns == null: continue
			if ix == null: ix = PackedInt32Array(range(vs.size()))
			var formen := me.mesh.surface_get_blend_shape_arrays(s)
			if not formen.is_empty():
				vs = vs.duplicate()
				var basis: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				for fi in formen.size():
					var w := me.get_blend_shape_value(fi)
					if absf(w) < 0.001: continue
					var fv: PackedVector3Array = formen[fi][Mesh.ARRAY_VERTEX]
					for i in vs.size(): vs[i] += (fv[i] - basis[i]) * w
			var b0 := V.size()
			V.append_array(vs); N.append_array(ns)
			for t in ix.size(): tri.append(b0 + ix[t])
			# Stücke (Ecken an gleicher Stelle verschweißt, dann zusammenhängend); lang = reicht unter 0,6 m (Umhang, Hose, Robe)
			var eltern := PackedInt32Array(range(vs.size()))
			var ort := {}
			for i in vs.size():
				var key := Vector3i((vs[i] * 10000.0).round())
				if ort.has(key): _vereine(eltern, i, ort[key])
				else: ort[key] = i
			for t in range(0, ix.size(), 3):
				_vereine(eltern, ix[t], ix[t + 1]); _vereine(eltern, ix[t], ix[t + 2])
			var tief := {}
			for i in vs.size():
				var r := _wurzel(eltern, i)
				tief[r] = minf(tief.get(r, 99.0), vs[i].y)
			for i in vs.size():
				kleid.append(ist_kleid); name.append(nm); haut.append(LEIB.any(func(x): return x in nm))
				lang.append(tief[_wurzel(eltern, i)] < 0.6)
			teile.append([b0, vs.size(), bs, ws, (bs as PackedInt32Array).size() / vs.size(), bb, bp])
	return {"netze": netze, "V": V, "N": N, "tri": tri, "kleid": kleid, "name": name, "haut": haut, "lang": lang, "teile": teile}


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
			for k in n:
				var w: float = ws[i * n + k]
				if w <= 0.0: continue
				var t: Transform3D = M[bs[i * n + k]]
				p += (t * V0[b0 + i]) * w
				q += (t.basis * N0[b0 + i]) * w
			V[b0 + i] = p; N[b0 + i] = q
	return [V, N]
