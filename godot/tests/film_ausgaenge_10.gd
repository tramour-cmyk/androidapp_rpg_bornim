# (10) Film zur Vorlage (kein Test, in keinem Lauf; Offenbach 17.12., Chef 17:31 „192 Ja.“): alle Ausgänge sichtbar.
# Wie film_parade_2b.gd, aber die Kamera folgt jedem Angriff mit dem Helden (Held greift an oder wird angegriffen), seitlich auf die
# Linie Angreifer–Ziel, und unten im Bild steht die Zeile des Kampfberichts. Druckt je Angriff „FILM10 <s> …“ mit Ausgang, damit
# man die Abschnitte nachher schneiden kann. Alle unsterblich.
# Aufruf: GEGNER=KOBOLDS xvfb-run godot --path godot --rendering-method mobile --resolution 1080x2340
#   --write-movie <datei>.avi --fixed-fps 30 -s res://tests/film_ausgaenge_10.gd   (SEKUNDEN=…, SAAT=…, TREFFER=…, KLASSE=…)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")


const Figur = preload("res://kampf/figur.gd")


## MESS=1 (Offenbach 17.12., Fehleranalyse): alles, was an einem Knochen hängt und kein Schild/Bogen ist, als Strecke [a, b, r] im Raum
## (auch Stab und „waffe-im-modell“, die klingen_kapseln auslässt); schild=true: nur Schilde
static func waffen(fg: Node, schild := false) -> Array:
	var out: Array = []
	var sk: Variant = fg._find(fg.model, "Skeleton3D") if fg.model else null
	if sk == null:
		return out
	for at: Variant in fg.find_children("*", "BoneAttachment3D", true, false):
		var was := String(at.get_meta("was", ""))
		if was.contains("bow"):
			continue
		for mm: Variant in at.find_children("*", "MeshInstance3D", true, false):
			var nm := String(mm.name)     # Skelett: Schwert, Speer, Schild hängen ohne Marke an der Hand (kaufskelett.py)
			if was == "" and not (nm.begins_with("SM_Sword") or nm.begins_with("SPEER") or nm.begins_with("SM_Shield")):
				continue
			if (was.contains("shield") or nm.begins_with("SM_Shield")) != schild:
				continue
			if not mm.is_visible_in_tree():
				continue
			var k: Variant = Figur._strecke(sk, [at.bone_idx, at.global_transform.affine_inverse() * mm.global_transform, mm.get_aabb()], Transform3D.IDENTITY, schild)
			if schild:
				out.append_array(k)
			else:
				out.append(k)
	# Skelett: Schwert, Speer, Schild sind gehäutete Teile des Modells (kaufskelett.py), starr an einem Knochen: der Knochen mit dem
	# größten Gewicht, Lage über seine Bindung
	for mm: Variant in fg.model.find_children("*", "MeshInstance3D", true, false):
		var nm := String(mm.name)
		if not (nm.begins_with("SM_Sword") or nm.begins_with("SPEER") or nm.begins_with("SM_Shield")) or nm.begins_with("SM_Shield") != schild:
			continue
		if mm.skin == null or not mm.is_visible_in_tree():
			continue
		var ar: Array = mm.mesh.surface_get_arrays(0)
		var bo: PackedInt32Array = ar[Mesh.ARRAY_BONES]
		var we: PackedFloat32Array = ar[Mesh.ARRAY_WEIGHTS]
		var zahl := {}
		for i in bo.size():
			if we[i] > 0.5:
				zahl[bo[i]] = int(zahl.get(bo[i], 0)) + 1
		var bind := -1
		for b: Variant in zahl:
			if bind < 0 or zahl[b] > zahl[bind]:
				bind = b
		if bind < 0:
			continue
		var bi: int = mm.skin.get_bind_bone(bind)
		if bi < 0:
			bi = sk.find_bone(mm.skin.get_bind_name(bind))
		var k2: Variant = Figur._strecke(sk, [bi, mm.skin.get_bind_pose(bind), mm.get_aabb()], Transform3D.IDENTITY, schild)
		if schild:
			out.append_array(k2)
		else:
			out.append(k2)
	return out


static func luecke(a: Array, b: Array) -> float:
	var l := INF
	for w in a:
		for c in b:
			var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(w[0], w[1], c[0], c[1])
			l = minf(l, pq[0].distance_to(pq[1]) - float(w[2]) - float(c[2]))
	return l


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var p: Variant = Probe.new()
	p.hero_cls = OS.get_environment("KLASSE") if OS.get_environment("KLASSE") != "" else "FIGHTER"
	p.merc_cls = "ROGUE"
	p.ohne_soeldner = true
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "KOBOLDS"
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else 7)
	for i in 12:
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		print("FILM10 FEHLER: kein Kampf")
		quit(1)
		return
	var m: Variant = kf.mars
	for f: Variant in m.all:
		if f.side != "PARTY":
			print("FILM10 %s art %s pariert %s" % [f.id, m.art_of(f.monster), m.gegner_pariert(f.id)])
	if not Signatur.wache(kf, self, "Film Ausgänge 10"):
		quit(1)
		return
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	for f: Variant in m.all:
		if f.side == "PARTY":
			f.auto = true
		f.max_hp = 999
		f.hp = 999
		# Offenbach 18.12. (Chef 07:36: der erste Treffer Kroggs ohne Zucken): auch der gezeigte Stand, sonst ist der erste Schaden
		# gegen die alten Leben (37) kein Schaden, und das Bild spielt kein Treffen (kampfort.gd _play_say: e.hp < vorher)
		if kf.shown is Dictionary and (kf.shown as Dictionary).has("hp"):
			kf.shown.hp[f.id] = 999
	if OS.get_environment("TREFFER") != "":
		var h: Variant = m.find("hero")
		for k: String in h.b.fert:
			if k not in ["Ausweichen", "Schild"]:
				h.b.fert[k] = float(OS.get_environment("TREFFER"))
	if OS.get_environment("SCHILD") != "":     # Quakenbrück 18.12.: gestellt, damit Fernangriffe öfter am Schild enden (größerer Abwehrbereich)
		m.find("hero").b.fert["Schild"] = float(OS.get_environment("SCHILD"))
	var sek := float(OS.get_environment("SEKUNDEN")) if OS.get_environment("SEKUNDEN") != "" else 60.0
	var n := 0
	var alt: Callable = m.listener
	var uhr := [0]
	var paar := ["", ""]
	var cam := Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_WIDTH     # Hochformat: Breite fest, damit Angreifer und Ziel nebeneinander passen
	cam.fov = float(OS.get_environment("FOV") if OS.get_environment("FOV") != "" else "60")
	kf.add_child(cam)
	var schicht := CanvasLayer.new()
	schicht.layer = 100
	kf.add_child(schicht)
	var zeile := Label.new()
	zeile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	zeile.position = Vector2(40, 1560)
	zeile.size = Vector2(1000, 300)
	zeile.add_theme_font_size_override("font_size", 46)
	zeile.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	zeile.add_theme_color_override("font_outline_color", Color.BLACK)
	zeile.add_theme_constant_override("outline_size", 12)
	schicht.add_child(zeile)
	# ZWEI=1 (Chef 17.12., 20:47: jeder Schlag genau von der Seite auf Hüfthöhe und genau von oben): oben die Seite, unten die
	# Draufsicht, beide ohne Fluchtpunkt (orthogonal), Angreifer links, Ziel rechts
	var zwei := OS.get_environment("ZWEI") != ""
	var kams: Array = []
	if zwei:
		for i in 2:
			var vp := SubViewport.new()
			vp.size = Vector2i(1080, 760 if i == 0 else 1300)
			vp.world_3d = root.get_world_3d()
			vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			var kc := Camera3D.new()
			kc.projection = Camera3D.PROJECTION_ORTHOGONAL
			kc.keep_aspect = Camera3D.KEEP_WIDTH
			kc.far = 200.0
			vp.add_child(kc)
			kf.add_child(vp)
			var tr := TextureRect.new()
			tr.texture = vp.get_texture()
			tr.position = Vector2(0, 0 if i == 0 else 768)
			tr.size = Vector2(vp.size)
			schicht.add_child(tr)
			var ue := Label.new()
			ue.text = "%d  %s" % [i + 1, "Seite, Hüfthöhe" if i == 0 else "von oben"]
			ue.position = Vector2(30, (0 if i == 0 else 768) + 20)
			ue.add_theme_font_size_override("font_size", 44)
			ue.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
			ue.add_theme_color_override("font_outline_color", Color.BLACK)
			ue.add_theme_constant_override("outline_size", 12)
			schicht.add_child(ue)
			kams.append(kc)
		var trenn := ColorRect.new()
		trenn.color = Color.BLACK
		trenn.position = Vector2(0, 760)
		trenn.size = Vector2(1080, 8)
		schicht.add_child(trenn)
		zeile.position = Vector2(30, 2090)
		zeile.size = Vector2(1020, 240)
		zeile.add_theme_font_size_override("font_size", 36)
		schicht.move_child(zeile, schicht.get_child_count() - 1)
	var bild_paar := [""]
	var bild_zeiger := [0]
	var spiegel := []     # jede Meldung in der Reihenfolge, in der kampfort.gd sie als Schlag (beat) anstellt
	var gezeigt := [0]
	var seite := [0.0]
	var mess := [""]
	var mw: Array = ["", []]
	var paar_alt := [""]
	var zeile_spiel := [""]
	m.listener = func(e: Dictionary) -> void:
		spiegel.append(e)     # die Regel läuft in einem eigenen Faden und rechnet voraus: Kamera und Zeile erst, wenn das Bild den Schlag spielt
		if alt.is_valid():
			alt.call(e)
	while n < int(sek * 30.0):
		await process_frame
		n += 1
		uhr[0] = n
		# Offenbach 18.12. (Chef 07:36: die Zeile kam beim Ausholen, nicht mit dem Treffer): im Film zwei Ansichten steht die Zeile, die das
		# Spiel selbst gerade zeigt (kampf_ui.gd log_line), zu ihrer Zeit
		if kf.ui != null and not (kf.ui.lines as Array).is_empty() and zeile_spiel[0] != String(kf.ui.lines.back()):
			zeile_spiel[0] = String(kf.ui.lines.back())
			if zwei and OS.get_environment("KITS") == "":
				zeile.text = "Kampfbericht: " + zeile_spiel[0]
			print("ZEILE F%d %.2f %s" % [Engine.get_process_frames(), n / 30.0, zeile_spiel[0]])
		var gespielt: int = spiegel.size() - kf.beats.size()     # so viele Schläge hat das Bild schon vom Stapel genommen
		while gezeigt[0] < gespielt and gezeigt[0] < spiegel.size():
			var e: Dictionary = spiegel[gezeigt[0]]
			gezeigt[0] += 1
			var a := str(e.get("actor", ""))
			var t := str(e.get("target", ""))
			if (a == "hero" or t == "hero") and e.has("roll") and e.get("roll") is Array and t != "" and a != "":
				if not zwei:
					paar[0] = a
					paar[1] = t
				var aus := "Treffer"
				if e.has("fehl"):
					aus = str(e.get("fehl"))
				elif e.get("ruestung", false):
					aus = "RUESTUNG"
				elif e.get("streif", false):
					aus = "STREIF"
				elif not bool(e.get("roll")[4]):
					aus = "?"
				print("FILM10 %.2f %s -> %s: %s | %s" % [n / 30.0, a, t, aus, str(e.get("text", ""))])
				if not zwei:
					zeile.text = "Kampfbericht: " + str(e.get("text", ""))
				if mess[0] != "":
					print(mess[0])
				mess[0] = ""
				mw[0] = "%.2f %s -> %s: %s" % [n / 30.0, a, t, aus]
				mw[1] = [INF, 0.0, INF, 0.0, INF, 0.0]
		if OS.get_environment("EBMESS") != "" and kf.figures.has("hero"):     # Ebene gegen Bild: Spitze und Körper (Offenbach 17.12., Sokrates 23:06)
			var eb: Variant = m._ebene()
			var hf2: Variant = kf.figures["hero"]
			for id: Variant in kf.figures:
				var g: Variant = kf.figures[id]
				if id == "hero" or g.anim == null or not String(g.anim.current_animation).begins_with("Hieb"):
					continue
				var ef: Variant = eb.finde(String(id))
				var et: Variant = eb.finde("hero")
				if ef == null or et == null:
					continue
				var ang: Dictionary = (ef.form.get("angriffe", {}) as Dictionary).get(String(g.anim.current_animation), {})
				if ang.is_empty():
					continue
				var welt := func(cs: Array) -> Array:
					var o := []
					for c: Array in cs:
						var p0: Vector3 = c[0]
						var p1: Vector3 = c[1]
						var w0: Vector3 = kf.to_global(kf.ebene_welt(Vector2(p0.x, p0.y))) + Vector3.UP * p0.z
						var w1: Vector3 = kf.to_global(kf.ebene_welt(Vector2(p1.x, p1.y))) + Vector3.UP * p1.z
						o.append([w0, w1, float(c[2])])
					return o
				var fb: float = (et.p - ef.p).angle()
				var spE: Array = welt.call(eb.form_bei(ang["spitze"], ef.p, fb))
				var kampf: Dictionary = et.form.get("kampf", {})
				var leibE: Array = welt.call(eb.form_bei((et.form.get("koerper", []) as Array) + (kampf.get("glieder", et.form.get("glieder", [])) as Array), et.p, eb._bild_blick(et)))
				var wB := waffen(g)
				var kB: Array = hf2.koerper()
				var vorE := -INF
				var vorB := -INF
				var fw: Vector3 = (hf2.global_position - g.global_position) * Vector3(1, 0, 1)
				fw = fw.normalized()
				for c: Array in spE:
					vorE = maxf(vorE, maxf((c[0] - g.global_position).dot(fw), (c[1] - g.global_position).dot(fw)))
				var spB := Vector3.ZERO
				var qw: Vector3 = fw.cross(Vector3.UP)
				for c: Array in wB:
					for q: Vector3 in [c[0], c[1]]:
						var d3: Vector3 = q - g.global_position
						if d3.dot(fw) > vorB:
							vorB = d3.dot(fw)
							spB = Vector3(d3.dot(fw), d3.dot(qw), d3.y)
				var vornE := INF
				var vornB := INF
				for c: Array in leibE:
					vornE = minf(vornE, minf((c[0] - g.global_position).dot(fw), (c[1] - g.global_position).dot(fw)) - float(c[2]))
				for c: Array in kB:
					vornB = minf(vornB, minf((c[0] - g.global_position).dot(fw), (c[1] - g.global_position).dot(fw)) - float(c[2]))
				print("EBMESS F%d %.2f %s %s %.2f | Punkt Ebene-Bild %.2f / Held %.2f | Ebene Spitze->Ebene Körper %.2f | Bild Waffe->Bild Körper %.2f | Ebene Spitze->Bild Körper %.2f | Bild Waffe->Ebene Körper %.2f | Spitze vor Angreifer: Ebene(Bahn) %.2f Bild(jetzt) %.2f | Körper des Helden vorn: Ebene %.2f Bild %.2f | Bildspitze vor/seit/hoch %s" % [Engine.get_process_frames(), n / 30.0, id, g.anim.current_animation, g.anim.current_animation_position,
						(kf.to_global(kf.ebene_welt(ef.p)) * Vector3(1, 0, 1)).distance_to(g.global_position * Vector3(1, 0, 1)), (kf.to_global(kf.ebene_welt(et.p)) * Vector3(1, 0, 1)).distance_to(hf2.global_position * Vector3(1, 0, 1)),
						eb.form_luecke(spE, leibE), luecke(wB, kB), luecke(spE, kB), luecke(wB, leibE), vorE, vorB, vornE, vornB, spB])
		if OS.get_environment("SPITZE") != "":     # Geschoss: wo der Körper des Bolzens steht, gegen die Stabspitze des Werfers
			for pj: Variant in kf.get_children():
				var bd := pj.get_node_or_null("Body") as Node3D if pj is Node3D else null
				if bd == null or not pj.has_method("launch"):
					continue
				var nx := ""
				for mm: Variant in bd.find_children("*", "MeshInstance3D", true, false):
					if mm.is_visible_in_tree():
						var bb: AABB = mm.global_transform * mm.get_aabb()
						nx += " %s[%s..%s]" % [mm.name, bb.position, bb.end]
				var sp := ""
				for id: Variant in kf.figures:
					var g: Variant = kf.figures[id]
					if g.anim and String(g.anim.current_animation).begins_with("Zauber"):
						sp += " %s %s %.2f cp %s" % [id, g.anim.current_animation, g.anim.current_animation_position, g.cast_point()]
				print("BOLZEN %.2f body %s muzzle %s |%s |%s" % [n / 30.0, bd.global_position, (pj.get_node_or_null("Muzzle") as Node3D).global_position if pj.get_node_or_null("Muzzle") else null, sp, nx])
		if OS.get_environment("SPITZE") != "":     # Schamane: cast_point gegen die Enden des Stabnetzes, je Bild im Zauber
			for id: Variant in kf.figures:
				var g: Variant = kf.figures[id]
				if g.anim == null or not String(g.anim.current_animation).begins_with("Zauber"):
					continue
				var st := g.model.find_child("Waffe", true, false) as Node3D
				var cp: Variant = g.cast_point()
				var ends := []
				for mm: Variant in ([st] if st is MeshInstance3D else []) + (st.find_children("*", "MeshInstance3D", true, false) if st else []):
					var bb: AABB = mm.get_aabb()
					var ax := 0 if bb.size.x >= maxf(bb.size.y, bb.size.z) else (1 if bb.size.y >= bb.size.z else 2)
					var c := bb.get_center()
					var e0 := c
					var e1 := c
					e0[ax] = bb.position[ax]
					e1[ax] = bb.position[ax] + bb.size[ax]
					ends.append([mm.name, ax, mm.global_transform * e0, mm.global_transform * e1])
				print("SPITZE %.2f %s %s %.2f cp %s meta %s | %s" % [n / 30.0, id, g.anim.current_animation, g.anim.current_animation_position, cp, st.get_meta("stab", "-") if st else "-", ends])
		if OS.get_environment("ALLE") != "" and kf.figures.has("hero"):     # je Bild: was jede Figur spielt und wie nah ihre Waffe dem Helden kommt
			var hf: Variant = kf.figures["hero"]
			var zl := "ALLE %.2f hero %s" % [n / 30.0, hf.anim.current_animation if hf.anim else ""]
			for id: Variant in kf.figures:
				if id == "hero":
					continue
				var g: Variant = kf.figures[id]
				var ap: Dictionary = m.arena_punkte
				var ed := (ap.get(String(id), Vector2.INF) as Vector2).distance_to(ap.get("hero", Vector2.ZERO)) if ap.has(String(id)) else INF
				zl += " | %s %s %.2f m (Ebene %.2f): seine Waffe->Held %.2f Schild %.2f; Heldwaffe->ihn %.2f seine Waffe %.2f" % [id, g.anim.current_animation if g.anim else "", Vector2(g.global_position.x - hf.global_position.x, g.global_position.z - hf.global_position.z).length(), ed, luecke(waffen(g), hf.koerper()), luecke(waffen(g), waffen(hf, true)), luecke(waffen(hf), g.koerper()), luecke(waffen(hf), waffen(g))]
			print(zl)
		if OS.get_environment("MESS") != "" and mw[0] != "" and kf.figures.has(paar[0]) and kf.figures.has(paar[1]):
			var fa: Variant = kf.figures[paar[0]]
			var ft: Variant = kf.figures[paar[1]]
			var wa := waffen(fa)
			var r: Array = mw[1]
			var ls := [luecke(wa, ft.koerper()), luecke(wa, waffen(ft)), luecke(wa, waffen(ft, true))]
			if n / 30.0 - float(mw[0].split(" ")[0]) > float(OS.get_environment("FENSTER") if OS.get_environment("FENSTER") != "" else "2.5"):
				ls = [INF, INF, INF]     # nur der Schlag selbst: ab Beginn des Schlags im Bild höchstens FENSTER s
			else:
				var dd := Vector2(fa.global_position.x - ft.global_position.x, fa.global_position.z - ft.global_position.z).length()
				var kk: Array = fa.klingen_kapseln() + fa.stab_kapseln()
				print("SERIE %.2f %s | %.2f %.2f %.2f | Abstand %.2f | eigene Kapsel %.2f | %s" % [n / 30.0, paar[0] + ">" + paar[1], ls[0], ls[1], ls[2], dd, luecke(kk, ft.koerper()) if not kk.is_empty() else INF, fa.anim.current_animation if fa.anim else ""])
			for i in 3:
				if ls[i] < r[i * 2]:
					r[i * 2] = ls[i]
					r[i * 2 + 1] = n / 30.0
			mess[0] = "MESS10 %s | Waffe %d Strecken | Körper %.2f m bei %.2f s | Waffe %.2f m bei %.2f s | Schild %.2f m bei %.2f s" % [mw[0], wa.size(), r[0], r[1], r[2], r[3], r[4], r[5]]
		if zwei:     # das Paar aus dem Bild (die Meldungen liegen bis über 1 s vor dem Bild): wer gerade angreift, und sein Ziel
			for id: Variant in kf.figures:
				var g: Variant = kf.figures[id]
				var ca: String = g.anim.current_animation if g.anim else ""
				if g.angriff_ziel != null and is_instance_valid(g.angriff_ziel) and RegEx.create_from_string("^(Hieb|Prankenhieb|SS_SwordAttack|Stab_|Angriff|Zauber|Biss|Sprungbiss)").search(ca) != null:
					var zid := ""
					for j: Variant in kf.figures:
						if kf.figures[j] == g.angriff_ziel:
							zid = String(j)
					# Schleswig 18.12. (Chef 12:33: Goblin-Klinge vor dem Schlag als Film): KITS=kappe,helm folgt nur Schlägen dieser Goblins gegen den Helden
					var kits_nur := OS.get_environment("KITS")
					if kits_nur != "" and not (zid == "hero" and g.has_method("_gob_kit") and String(g._gob_kit()) in kits_nur.split(",")):
						zid = ""
					if zid != "" and (String(id) == "hero" or zid == "hero") and bild_paar[0] != String(id) + ">" + zid:
						bild_paar[0] = String(id) + ">" + zid
						if kits_nur != "":
							zeile.text = "Goblin mit %s greift den Helden an" % {"kappe": "Kappe", "helm": "Helm"}.get(String(g._gob_kit()), String(g._gob_kit()))
							print("KIT %.2f %s %s %s" % [n / 30.0, id, g._gob_kit(), ca])
						paar[0] = String(id)
						paar[1] = zid
						seite[0] = 0.0
						for k in range(bild_zeiger[0], spiegel.size()):
							var ek: Dictionary = spiegel[k]
							if str(ek.get("actor", "")) == String(id) and str(ek.get("target", "")) == zid and ek.get("roll") is Array:
								if not zwei:
									zeile.text = "Kampfbericht: " + str(ek.get("text", ""))
								print("BILD %.2f %s -> %s | %s" % [n / 30.0, id, zid, str(ek.get("text", ""))])
								bild_zeiger[0] = k + 1
								break
				elif ca == "" or RegEx.create_from_string("^(Stehen|Idle|SS_Idle)").search(ca) != null:
					if bild_paar[0].begins_with(String(id) + ">"):
						bild_paar[0] = ""
		if zwei and kf.figures.has(paar[0]) and kf.figures.has(paar[1]):
			var za: Vector3 = kf.figures[paar[0]].global_position
			var zt: Vector3 = kf.figures[paar[1]].global_position
			var zl2 := zt - za
			zl2.y = 0.0
			if zl2.length() > 0.01:
				var rx := zl2.normalized()
				var zm := (za + zt) * 0.5
				var breit := zl2.length() + float(OS.get_environment("RAND") if OS.get_environment("RAND") != "" else "2.4")
				if OS.get_environment("NAH") != "":     # nah am Angreifer: Bildmitte NAH m vor ihm zum Ziel, BREIT m breit
					zm = za + rx * float(OS.get_environment("NAH"))
					breit = float(OS.get_environment("BREIT") if OS.get_environment("BREIT") != "" else "2.4")
				var huefte := float(OS.get_environment("HUEFTE") if OS.get_environment("HUEFTE") != "" else "0.9")
				# Seite: Blick quer zur Linie, Angreifer links (rechts im Bild = rx), Bildmitte auf Hüfthöhe etwas über dem Boden
				# die Seite, auf der weniger dritte Figuren zwischen Kamera und Linie stehen
				var vorn := rx.cross(Vector3.UP)
				var zahl := [0, 0]
				for id: Variant in kf.figures:
					if id == paar[0] or id == paar[1] or kf.figures[id].down:
						continue
					var d3: Vector3 = kf.figures[id].global_position - zm
					if absf(d3.dot(rx)) < breit * 0.5:
						zahl[0 if d3.dot(vorn) > 0.0 else 1] += 1
				var sx := rx if zahl[0] <= zahl[1] else -rx
				var k0: Camera3D = kams[0]
				k0.size = breit
				k0.global_transform = Transform3D(Basis(sx, Vector3.UP, sx.cross(Vector3.UP)), zm + sx.cross(Vector3.UP) * 6.0 + Vector3.UP * maxf(huefte, breit * 760.0 / 1080.0 * 0.5 - float(OS.get_environment("UNTER") if OS.get_environment("UNTER") != "" else "0.05")))     # Blick waagrecht (orthogonal), der Boden am unteren Rand (Sokrates 17.12., 21:40: kein Schwarz unter der Erde)
				k0.near = 4.5     # Gras und Dinge vor der Linie schneidet die Kamera weg (die Linie liegt 6 m vor ihr)
				var k1: Camera3D = kams[1]
				k1.size = breit
				k1.global_transform = Transform3D(Basis(rx, Vector3.UP.cross(rx), Vector3.UP), zm + Vector3.UP * 12.0)
				k1.near = 9.0     # Baumkronen über 3 m weg
			kf.ui.visible = false
		elif kf.figures.has(paar[0]) and kf.figures.has(paar[1]):     # seitlich auf die Linie Angreifer–Ziel, Hüfthöhe
			var hg: Vector3 = kf.figures[paar[0]].global_position
			var tg: Vector3 = kf.figures[paar[1]].global_position
			var dl := tg - hg
			dl.y = 0.0
			if dl.length() > 0.01:
				var mitte := (hg + tg) * 0.5
				var abst := float(OS.get_environment("ABST") if OS.get_environment("ABST") != "" else "3.5")
				var quer := Vector3(-dl.z, 0.0, dl.x).normalized()
				if seite[0] == 0.0 or paar_alt[0] != paar[0] + paar[1]:     # die Seite, auf der keine dritte Figur vor der Linse steht (je Angriff einmal)
					paar_alt[0] = paar[0] + paar[1]
					var frei := [INF, INF]
					for i in 2:
						var c := mitte + quer * abst * (1.0 if i == 0 else -1.0)
						for id: Variant in kf.figures:
							if id == paar[0] or id == paar[1]:
								continue
							var fp: Vector3 = kf.figures[id].global_position
							fp.y = 0.0
							var pt := Geometry3D.get_closest_point_to_segment(fp, Vector3(c.x, 0, c.z), Vector3(mitte.x, 0, mitte.z))
							frei[i] = minf(frei[i], fp.distance_to(pt))
					seite[0] = 1.0 if frei[0] >= frei[1] else -1.0
				cam.global_position = mitte + quer * seite[0] * abst + Vector3.UP * float(OS.get_environment("KH") if OS.get_environment("KH") != "" else "1.6")
				cam.look_at(mitte + Vector3.UP * float(OS.get_environment("BH") if OS.get_environment("BH") != "" else "0.7"))
				cam.make_current()
			kf.ui.visible = false     # die Oberfläche deckt sonst die untere Hälfte, in der die Figuren stehen
		if m.outcome != "ONGOING":
			break
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		kf.go_on()
	if mess[0] != "":
		print(mess[0])
	print("FILM10 fertig nach %.1f s" % (n / 30.0))
	quit(0)
