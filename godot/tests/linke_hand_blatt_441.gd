extends SceneTree
# 4.4.1 Bogen und Schild links: Rohbilder für das Blatt je Waffe. Unterwegs (HeldFigur, Stehen und Gehen) und im Kampf (Probe, Held und
# Söldner, Stehen und eine Kampfbewegung): Figur ganz von vorn und hinten, die linke Hand nah von vorn, außen und oben; andere Figuren und
# Kampfanzeige aus. Die Hand nach allen Schichten gelesen (skeleton_updated, R235); Spielskript angehalten (R236).
# xvfb-run godot --path godot --rendering-driver vulkan --rendering-method mobile -s res://tests/linke_hand_blatt_441.gd
#   WAFFE=shortbow HERKUNFT=Jägerkind KLASSE=ROGUE AUS=<ordner>
const Probe = preload("res://kampf/probe.gd")
var aus := OS.get_environment("AUS")
var waffe := OS.get_environment("WAFFE")
var cam: Camera3D
var figur: Node3D = null   # die abgebildete Figur (bleibt sichtbar)
# 06.12.: mit Schild kämpft die Figur mit dem gekauften Satz „Sword & Shield“ (figur.gd _ss); Bilder und Messung mit dessen Bewegungen
const SS_ALLE := ["SS_IdleCombat", "SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3", "SS_ParryLow", "SS_ParryHigh1", "SS_ParryLeft",
	"SS_ParryRight", "SS_BlockMedium1", "SS_GetHitLightFront"]
var weg := []   # andere Figuren: vor jedem Bild aus (die Kampfanzeige blendet sie wieder ein)

func _initialize() -> void: _lauf.call_deferred()

func _hand(sk: Skeleton3D) -> Vector3:
	var h := [Vector3.ZERO]
	var f := func(): h[0] = sk.global_transform * ((sk.get_bone_global_pose(sk.find_bone("hand_l")).origin + sk.get_bone_global_pose(sk.find_bone("middle_01_l")).origin) * 0.5)
	sk.skeleton_updated.connect(f)
	await process_frame
	await process_frame
	sk.skeleton_updated.disconnect(f)
	return h[0]

func _knochen(sk: Skeleton3D, n: String) -> Vector3:
	var h := [Vector3.ZERO]
	var f := func(): h[0] = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n)).origin
	sk.skeleton_updated.connect(f)
	await process_frame
	await process_frame
	sk.skeleton_updated.disconnect(f)
	return h[0]

func _bild(name: String, ziel: Vector3, von: Vector3, fov: float) -> void:
	cam.fov = fov
	cam.global_position = ziel + von
	cam.look_at(ziel, Vector3.UP if absf(von.normalized().y) < 0.9 else Vector3.FORWARD)
	# Chef 06.12.: Bäume, Büsche und Gras zwischen Kamera und Figur weg (verdeckten die Ansicht von hinten); nur für dieses Bild
	var verdeckt := []
	for g in root.find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		if not gi.is_visible_in_tree() or (figur != null and figur.is_ancestor_of(gi)): continue
		var bx := gi.global_transform * gi.get_aabb()
		if bx.size.length() > 30.0: continue   # Boden
		if bx.intersects_segment(cam.global_position, ziel.lerp(cam.global_position, 0.15)): gi.visible = false; verdeckt.append(gi)
	for i in 3:
		for o in weg:
			if is_instance_valid(o):
				o.visible = false
				if o.get("model") != null: o.model.visible = false
		await process_frame
	await RenderingServer.frame_post_draw
	if OS.get_environment("PRUEF") != "":
		for k in root.find_children("*", "Skeleton3D", true, false):
			print("SK ", k.get_path(), " sichtbar ", (k as Node3D).is_visible_in_tree(), " ab ", cam.global_position.distance_to((k as Node3D).global_position))
	var p := aus.path_join(name + ".png")
	root.get_texture().get_image().save_png(p)
	print("BILD ", p)
	for gi in verdeckt: gi.visible = true

func _serie(tag: String, m: Node3D, sk: Skeleton3D) -> void:
	figur = m
	var b := m.global_basis.orthonormalized()
	var vorn := (b * Vector3.BACK).normalized(); var links := (b * Vector3.RIGHT).normalized()
	var mitte := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("pelvis")).origin if sk.find_bone("pelvis") >= 0 else m.global_position + Vector3.UP * 0.9
	mitte.y = m.global_position.y + 0.9
	await _bild(tag + "_vorn", mitte, vorn * 3.2 + Vector3.UP * 0.2, 40.0)
	await _bild(tag + "_hinten", mitte, -vorn * 3.2 + Vector3.UP * 0.2, 40.0)
	var h: Vector3 = await _hand(sk)
	if waffe.contains("shield"):   # die Hand liegt hinter dem Brett: von oben, unten und von innen (zwischen Schild und Körper)
		var innen := mitte - h; innen.y = 0; innen = innen.normalized()
		await _bild(tag + "_hand_vorn", h, Vector3.UP * 0.5 + innen * 0.12, 30.0)
		await _bild(tag + "_hand_aussen", h, Vector3.DOWN * 0.5 + innen * 0.12, 30.0)
		await _bild(tag + "_hand_hinten", h, innen * 0.16 + vorn * 0.12 + Vector3.UP * 0.05, 60.0)
		# Chef 06.12.: wo Ärmel (Ellbogen) und Schlüsselbein im Brett stecken, von oben
		await _bild(tag + "_ellbogen", await _knochen(sk, "lowerarm_l"), Vector3.UP * 0.6 - innen * 0.1, 40.0)
		await _bild(tag + "_schulter", await _knochen(sk, "upperarm_l"), Vector3.UP * 0.6 + vorn * 0.25, 40.0)
		return
	await _bild(tag + "_hand_vorn", h, vorn * 0.55, 30.0)
	await _bild(tag + "_hand_aussen", h, links * 0.55, 30.0)
	await _bild(tag + "_hand_hinten", h, -vorn * 0.55 + Vector3.UP * 0.1, 30.0)

func _lauf() -> void:
	root.size = Vector2i(720, 720)
	DirAccess.make_dir_recursive_absolute(aus)
	var schild := waffe.contains("shield")
	var herkunft := OS.get_environment("HERKUNFT")
	if OS.get_environment("SEHNE") != "": Tragen.bogen_sehne = float(OS.get_environment("SEHNE"))
	# unterwegs
	var welt := Node3D.new(); root.add_child(welt)
	var licht := DirectionalLight3D.new(); welt.add_child(licht); licht.rotation_degrees = Vector3(-40, 30, 0)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.35, 0.33, 0.3)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.6, 0.6, 0.6)
	welt.add_child(env)
	cam = Camera3D.new(); welt.add_child(cam); cam.current = true
	var bh := BrsHeld.neu("Mensch", herkunft)   # Kleidung wie im Hauptmenü (hauptmenue_helden.gd wahl)
	bh.ausstatten()
	var aus_r: Dictionary = bh.ausruestung.duplicate(true)
	if schild: aus_r["OFF_HAND"] = {"base": waffe}
	else: aus_r["MAIN_HAND"] = {"base": waffe}
	var m := HeldFigur.baue({"herkunft": herkunft, "volk": "HUMAN", "aussehen": HeldFigur.vorgabe(herkunft), "ausruestung": aus_r}, [])
	if m == null:
		print("FEHLER ohne Held"); quit(1); return
	welt.add_child(m)
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
	if schild:   # unterwegs trägt der Held den Schild auf dem Rücken (417a); am Arm nur im Hauptmenü (Schildarm)
		HauptmenueHelden.waffen_in_die_hand(m, sk, ap, aus_r, "Stehen")
	for bew in ([] if OS.get_environment("MESSEN") != "" else (["Stehen"] if schild else ["Stehen", "Gehen"])):
		ap.play(bew); await process_frame
		ap.seek(ap.get_animation(bew).length * 0.3, true); ap.pause()
		print("BEWEGUNG ", ap.assigned_animation)
		await _serie(("menue_" if schild else "unterwegs_") + bew.to_lower(), m, sk)
	welt.queue_free()
	await process_frame
	# Kampf
	for wer in ["hero", "merc"]:
		var p = Probe.new()
		p.hero_cls = OS.get_environment("KLASSE"); p.merc_cls = OS.get_environment("KLASSE"); p.foe = "WOLVES"
		root.add_child(p)
		await process_frame
		if waffe == "longbow":   # die Probe ROGUE trägt den Kurzbogen; für das Blatt Held und Söldner mit Langbogen
			for t in ["hero", "merc"]: p.tables.probe[p.hero_cls][t].hero.main.id = "longbow"
		if schild:   # die Probe FIGHTER trägt den Rundschild; für das Blatt Held und Söldner mit [waffe]
			for t in ["hero", "merc"]: p.tables.probe[p.hero_cls][t].hero.schild = waffe
		p._start(1)
		for i in 6: await process_frame
		var fig = p.fight.figures.get(wer)
		if fig.fighter.hero.get("main") != null: print("WAFFE ", wer, " ", fig.fighter.hero.main.id, " schild ", fig.fighter.hero.get("schild", ""))
		p.fight.ui.visible = false
		for id in p.fight.figures:
			if id != wer:   # andere Figuren weit weg (die Kampfanzeige blendet sie sonst wieder ein)
				weg.append(p.fight.figures[id])
		fig.set_process(false); fig.set_physics_process(false)
		cam = Camera3D.new(); p.fight.add_child(cam); cam.current = true
		var fsk := fig._find(fig.model, "Skeleton3D") as Skeleton3D
		for k in p.fight.find_children("*", "Skeleton3D", true, false):
			if k != fsk: weg.append(k)
		if OS.get_environment("VERGLEICH") != "":   # Schild: alte Lage (_hold) gegen die feste Faust
			var sf = fsk.get_node_or_null("SchildFesteFaust")
			if sf != null:
				await process_frame; await process_frame
				var a0: Transform3D = sf.alt; var a1: Transform3D = sf.waffe.transform
				print("VERGLEICH %s: Vorderseite %.0f°, oben %.0f°, Ursprung %.1f cm" % [wer, rad_to_deg(a0.basis.z.angle_to(a1.basis.z)), rad_to_deg(a0.basis.y.angle_to(a1.basis.y)), a0.origin.distance_to(a1.origin) * 100])
		var kampfbew := ""
		for n in ["Hieb", "Schuss", "Abwehr"]:
			if fig.anim.has_animation(n): kampfbew = n; break
		if OS.get_environment("MESSEN") != "":   # Abstand der Waffe zum Körper samt Kleidung, ohne die tragende Hand (TragProbe), je Bewegung
			var ff = fsk.get_node_or_null("FesteFaust")
			var wn: Node3D = ff.waffe if ff != null and not schild else null
			if schild:   # Schild: das Brett zum Körper, ohne die linke Hand (hält den Griff)
				for at in fsk.find_children("*", "BoneAttachment3D", true, false):
					if at.has_meta("was") and String(at.get_meta("was")) == waffe and at.get_child_count() > 0: wn = at.get_child(0)
			if wn == null: print("FEHLER keine Waffe"); continue
			var pkt := TragProbe.proben(wn); var netze := TragProbe.netze_von(fig.model); var ohne := TragProbe.hand_knochen(fsk, "l" if schild else ff.seite)
			var posen: Array[Transform3D] = []
			var merk := func():
				posen.resize(fsk.get_bone_count())
				for i in fsk.get_bone_count(): posen[i] = fsk.get_bone_global_pose(i)
			fsk.skeleton_updated.connect(merk)
			var sw = ff if schild else null   # Schild: dazu das eigene Schwert gegen den Schild
			var spkt := TragProbe.proben(sw.waffe) if sw != null else PackedVector3Array()
			var sdr := PackedVector3Array()   # Dreiecke des Schilds im Raum des Schilds
			if schild:
				for mi in wn.find_children("*", "MeshInstance3D", true, false):
					var t := Transform3D.IDENTITY; var x: Node = mi
					while x != wn: t = (x as Node3D).transform * t; x = x.get_parent()
					var me := (mi as MeshInstance3D).mesh
					for su in me.get_surface_count():
						var ar := me.surface_get_arrays(su)
						var V: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
						var I: PackedInt32Array = ar[Mesh.ARRAY_INDEX] if ar[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(V.size()))
						for j in I.size(): sdr.append(t * V[I[j]])
			for bew in (SS_ALLE if fig._ss() else ["Stehen", kampfbew, "Ausholen", "Abwehr", "Treffer"]):
				if bew == "" or not fig.anim.has_animation(bew): continue
				var tief := {}; var mn := 9.0; var smn := 9.0
				for st in 8:
					fig.anim.play(bew); fig.anim.seek(fig.anim.get_animation(bew).length * st / 8.0, true); fig.anim.pause()
					await process_frame; await process_frame
					var r := TragProbe.abstand(netze, fsk, ohne, wn, pkt, posen)
					mn = minf(mn, float(r["min"]))
					for t in r["teile"]: tief[t] = minf(float(tief.get(t, 9.0)), float(r["teile"][t]))
					if not spkt.is_empty():
						var wi: Transform3D = wn.global_transform.affine_inverse() * (sw.waffe as Node3D).global_transform
						var box := AABB(sdr[0], Vector3.ZERO)
						for q in sdr: box = box.expand(q)
						box = box.grow(0.05)
						for q0 in spkt:
							var q: Vector3 = wi * q0
							if not box.has_point(q): continue
							for j in range(0, sdr.size() - 2, 3):
								smn = minf(smn, q.distance_to(TragProbe._naechst(q, sdr[j], sdr[j + 1], sdr[j + 2])) * wn.global_basis.get_scale().x)
				var ks := tief.keys(); ks.sort_custom(func(a, b): return tief[a] < tief[b])
				var sp := PackedStringArray()
				for t in ks.slice(0, 4): sp.append("%s %.1f" % [t, tief[t] * 100.0])
				print("MESS %s %s sehne %s: tiefster Punkt %.1f cm; %s" % [wer, bew, "Daten" if is_nan(Tragen.bogen_sehne) else str(Tragen.bogen_sehne), mn * 100.0, ", ".join(sp)])
				if not spkt.is_empty(): print("SCHWERT %s %s: kleinster Abstand zum Schild %.1f cm" % [wer, bew, smn * 100.0])
			fsk.skeleton_updated.disconnect(merk)
			p.fight.queue_free(); p.queue_free(); weg.clear(); await process_frame
			continue
		for bew in (["SS_IdleCombat", "SS_SwordAttack1", "SS_ParryLow"] if fig._ss() else ["Stehen", kampfbew]):
			if bew == "" or not fig.anim.has_animation(bew): continue
			fig.anim.play(bew); await process_frame
			fig.anim.seek(fig.anim.get_animation(bew).length * 0.45, true); fig.anim.pause()
			print("BEWEGUNG ", wer, " ", fig.anim.assigned_animation)
			await _serie("kampf_%s_%s" % [wer, bew.to_lower()], fig.model, fsk)
		p.fight.queue_free()   # der Kampfort hängt nicht unter der Probe
		p.queue_free()
		weg.clear()
		await process_frame
	quit(0)
