extends SceneTree
# Prueft alle fertig:true-NPCs aus leute.json / leute-kauf.json nach dem Einbau der normierten Stufe-4-GLBs:
# (a) HeldFigur.person() != null, (b) keine doppelten haare.bin-Anhaenge, (c) toenung neutral (kein Doppeltoenen),
# (d) Relief-Treffer & Textur-Sharing greifen, (e) reale Hoehen mit m.scale stimmen (borin/pim nicht doppelt skaliert),
# (f) Stehen/Gehen sowie Aldrics quarterstaff-Handhalterung vorhanden sind.
# Ohne Kaufdaten / fertig:true-Eintraege: sauber uebersprungen (exit 0).
# Aufruf: godot --headless --path godot -s res://tests/npc_stufe4_einbau.gd

var fehler: int = 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)


func _rohe_haut_hoehe(m: Node3D, sk: Skeleton3D) -> Vector2:
	var lo: float = INF
	var hi: float = -INF
	var ks: Transform3D = HeldFigur.im_raum(m, sk)
	for mi_n: Node in m.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = mi_n as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null:
			continue
		var xf: Transform3D = HeldFigur.im_raum(m, mi)
		for s: int in mi.mesh.get_surface_count():
			var arr: Array = mi.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bo: Variant = arr[Mesh.ARRAY_BONES]
			var we: Variant = arr[Mesh.ARRAY_WEIGHTS]
			if mi.skin != null and bo != null and we != null and not vs.is_empty():
				var nn: int = int(bo.size() / vs.size())
				for i: int in vs.size():
					var w: Vector3 = Vector3.ZERO
					for j: int in nn:
						var gg: float = float(we[i * nn + j])
						if gg <= 0.0:
							continue
						var bind: int = int(bo[i * nn + j])
						var bone: int = mi.skin.get_bind_bone(bind)
						if bone < 0:
							bone = sk.find_bone(mi.skin.get_bind_name(bind))
						if bone >= 0:
							w += (ks * sk.get_bone_global_rest(bone) * mi.skin.get_bind_pose(bind) * vs[i]) * gg
					lo = minf(lo, w.y)
					hi = maxf(hi, w.y)
			else:
				for v: Vector3 in vs:
					var p: Vector3 = xf * v
					lo = minf(lo, p.y)
					hi = maxf(hi, p.y)
	return Vector2(lo, hi)


func _lauf() -> void:
	if not FileAccess.file_exists(HeldFigur.LEUTE_KAUF) or not FileAccess.file_exists("res://daten/bewegungen.bin"):
		print("NPC_STUFE4_EINBAU übersprungen (keine Kaufdaten)")
		quit(0)
		return
	var lk_raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(HeldFigur.LEUTE_KAUF))
	var ll_raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(HeldFigur.LEUTE_LISTE)) if FileAccess.file_exists(HeldFigur.LEUTE_LISTE) else {}
	if not (lk_raw is Dictionary) or not (ll_raw is Dictionary):
		print("NPC_STUFE4_EINBAU übersprungen (JSON nicht lesbar)")
		quit(0)
		return
	var trachten: Dictionary = (lk_raw as Dictionary).get("trachten", {})
	var leute: Dictionary = ll_raw as Dictionary
	var fertig_ids: Array[String] = []
	var alle_ids: Array[String] = []
	for k: Variant in leute.keys():
		var id: String = String(k)
		if id.begins_with("_"):
			continue
		alle_ids.append(id)
		var p: Dictionary = leute[id]
		var mo: String = "L_%s_%s" % [id, "W" if String(p.get("sex", "m")) == "w" else "M"]
		if bool((trachten.get(mo, {}) as Dictionary).get("fertig", false)):
			fertig_ids.append(id)
	fertig_ids.sort()
	if fertig_ids.is_empty():
		print("NPC_STUFE4_EINBAU übersprungen (keine fertig:true-NPCs)")
		quit(0)
		return

	_pruefe(fertig_ids.size() == alle_ids.size(), "nur %d/%d NPCs haben fertig:true" % [fertig_ids.size(), alle_ids.size()])
	var relief_da: bool = DirAccess.dir_exists_absolute("res://daten/relief")
	var alle_mats: Array[ShaderMaterial] = []
	var tex_refs: int = 0
	var tex_rids: Dictionary = {}
	var relief_treffer_gesamt: int = 0

	for id: String in fertig_ids:
		var mats: Array = []
		var m: Node3D = HeldFigur.person(id, mats)
		_pruefe(m != null, "%s: HeldFigur.person() == null" % id)
		if m == null:
			continue
		root.add_child(m)
		var sk: Skeleton3D = Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		var ap: AnimationPlayer = Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
		_pruefe(sk != null, "%s: kein Skeleton3D" % id)
		_pruefe(ap != null, "%s: kein AnimationPlayer" % id)
		if sk == null:
			m.queue_free()
			continue

		# (b) keine doppelten haare.bin-Anhaenge
		var haar_anhaenge: Array[String] = []
		for ch: Node in m.find_children("Haar_*", "BoneAttachment3D", true, false):
			haar_anhaenge.append(String(ch.name))
		_pruefe(haar_anhaenge.is_empty(), "%s: doppelte haare.bin-Anhaenge %s" % [id, str(haar_anhaenge)])

		# (c) toenung neutral & (d) Relief + Textur-Sharing
		var relief_npc: int = 0
		for mat_v: Variant in mats:
			var sm: ShaderMaterial = mat_v as ShaderMaterial
			if sm == null:
				continue
			alle_mats.append(sm)
			var tn: Variant = sm.get_shader_parameter("toenung")
			var th: Variant = sm.get_shader_parameter("toen_hell")
			var tn_ok: bool = tn == null or (tn is Vector3 and (tn as Vector3).distance_to(Vector3.ONE) < 0.001)
			var th_ok: bool = th == null or absf(float(th)) < 0.001
			_pruefe(tn_ok and th_ok, "%s: toenung nicht neutral (toenung=%s, toen_hell=%s)" % [id, str(tn), str(th)])
			var tex: Texture2D = sm.get_shader_parameter("tex") as Texture2D
			if tex != null:
				tex_refs += 1
				tex_rids[tex.get_rid().get_id()] = true
			var rel: Variant = sm.get_shader_parameter("relief")
			var r_tiefe: Variant = sm.get_shader_parameter("relief_tiefe")
			if rel != null and float(r_tiefe) > 0.0:
				relief_npc += 1
				relief_treffer_gesamt += 1
		if relief_da:
			_pruefe(relief_npc > 0, "%s: kein Relief-Treffer" % id)

		# (f) Stehen/Gehen sowie Aldrics quarterstaff-Handhalterung
		if ap != null:
			_pruefe(ap.has_animation("Stehen") and ap.has_animation("Gehen"), "%s: Stehen/Gehen fehlt" % id)
			if ap.has_animation("Stehen"):
				ap.play("Stehen")
				ap.seek(0.0, true)
		await process_frame
		if id == "aldric":
			var f_r: Dictionary = HeldFigur.faust(sk, "r")
			var hl: Dictionary = Halt.halterung(sk, "faust_r")
			var qs: Dictionary = Halt.gegenstand("quarterstaff")
			_pruefe(not f_r.is_empty() and String(f_r.get("knochen", "")) == "hand_r", "aldric: HeldFigur.faust(sk, r) fehlt")
			_pruefe(not hl.is_empty() and String(hl.get("knochen", "")) == "hand_r", "aldric: Halt.halterung(sk, faust_r) fehlt")
			_pruefe(not qs.is_empty() and float(qs.get("laenge", 0.0)) + float(qs.get("unten", 0.0)) > 1.5, "aldric: Halt.gegenstand(quarterstaff) fehlt")
			_pruefe(Tragen.art_von("quarterstaff") == "stab", "aldric: Tragen.art_von(quarterstaff) != stab")

		# (e) reale Hoehen mit m.scale (borin/pim nicht doppelt skaliert)
		var pd: Dictionary = leute[id]
		var ka: Dictionary = pd.get("kauf", {})
		var gr: float = float(ka.get("groesse", pd.get("groesse", 1.0)))
		_pruefe(m.scale.distance_to(Vector3.ONE * gr) < 0.001, "%s: m.scale=%s != %.2f" % [id, str(m.scale), gr])
		var haltung: HeldFigur.Haltung = sk.get_node_or_null("Haltung") as HeldFigur.Haltung
		_pruefe(haltung != null, "%s: Haltung fehlt" % id)
		if haltung != null:
			_pruefe(absf(haltung.kopf_gross - 1.0) < 0.001, "%s: Haltung.kopf_gross=%.2f != 1.0" % [id, haltung.kopf_gross])
		var hb: int = sk.find_bone("Head")
		if hb >= 0:
			var hs: Vector3 = sk.get_bone_pose_scale(hb)
			_pruefe(hs.distance_to(Vector3.ONE) < 0.001, "%s: Head-Knochen doppelt skaliert %s" % [id, str(hs)])
		var yh: Vector2 = _rohe_haut_hoehe(m, sk)
		var roh_h: float = yh.y - yh.x
		var real_h: float = roh_h * m.scale.y
		_pruefe(roh_h >= 1.70 and roh_h <= 2.05, "%s: Rohhoehe %.4f m ausserhalb [1.70, 2.05]" % [id, roh_h])
		if id in ["borin", "pim"]:
			_pruefe(real_h >= 1.32 and real_h <= 1.48, "%s: reale Hoehe %.4f m ausserhalb [1.32, 1.48]" % [id, real_h])
		else:
			_pruefe(real_h >= 1.68 and real_h <= 2.05, "%s: reale Hoehe %.4f m ausserhalb [1.68, 2.05]" % [id, real_h])

		m.queue_free()

	if relief_da:
		_pruefe(relief_treffer_gesamt >= 50, "zu wenig Relief-Treffer gesamt: %d" % relief_treffer_gesamt)
	_pruefe(tex_refs > 0 and tex_rids.size() < tex_refs, "kein Textur-Sharing (unique=%d, refs=%d)" % [tex_rids.size(), tex_refs])
	print("NPC_STUFE4_EINBAU %d NPCs | relief=%d | tex=%d/%d | %d Fehler" % [
		fertig_ids.size(), relief_treffer_gesamt, tex_rids.size(), tex_refs, fehler
	])
	alle_mats.clear()
	quit(1 if fehler > 0 else 0)
