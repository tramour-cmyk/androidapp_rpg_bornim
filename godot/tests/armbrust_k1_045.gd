extends SceneTree
# K1-045 (Chef 01.01., 13:00): Armbrust und „Nachtwache“ liegen im Kampf und in der Welt sichtbar in den Händen.
#   Teil A (läuft immer, auch im Kerntest ohne Kaufmodelle): Katalog nennt Netz und Tragart, die Bewegung ist vollständig, die Armbrust
#     geht nie den Weg des Bogens (Hand, Gang, Griff in den Köcher), Werte unverändert
#   Teil B (sperrend im CI mit Kaufmodellen; bei KERNTEST=1 übersprungen), alle Völker, beide Geschlechter:
#     Kampf: rechte Faust am Griff, linke Hand unter dem Schaft in Ruhe, Zielen, Lösen, Rückstoß, Gehen, Rennen, Drehen, Treffer,
#     Ausweichen; Waffe nicht in Kopf und Rumpf, nicht im Boden; im Zielen liegt der Schaft waagerecht nach vorn, die Schiene oben;
#     Feuer (je Volk eine Figur, im Spiel): beim Hocken, Essen und Rühren liegt sie flach neben ihm am Boden, frei von Körper, Kleidung,
#     Umhang und Feuer, danach ist sie wieder in der Hand; beim Trinken (Welt und Kampf) hält sie die linke Hand, nicht im Körper
#     Welt: dasselbe im Stehen, Gehen, Rennen; echter Schuss: der Bolzen fliegt zur Zeit los_s, danach steht er wieder in der Ruhe
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/armbrust_k1_045.gd -> „ARMBRUST_K1_045 n Fehler“; VOLK=Zwerg schränkt ein

const Aufruf = preload("res://kampf/aufruf.gd")
const Figur = preload("res://kampf/figur.gd")
const WAFFE := "light_crossbow"
const EINZEL := "crossbow_nightwatch"
const VOELKER := ["Mensch", "Elf", "Zwerg", "Hügelvolk", "Orkblütiger"]
const HAND_R_M := 0.005      # Griff der Waffe zur Mitte der Faust
const HAND_L_M := 0.02       # Mitte der linken Hand zu ihrem Platz am Schaft
const LUFT_M := -0.005       # so tief darf der Schaft in eine Kapsel von Kopf und Rumpf (wie zweihand_k1.gd)
const KOLBEN_M := -0.03      # der Kolben (hinter dem Griff) liegt im Anschlag an der Schulter an
const STOFF_M := 0.0         # die Mitte des Schafts liegt in der Welt vor der Kleidung
const BODEN_LUFT_M := 0.05   # am Boden so weit weg von Körper, Kleidung und Umhang
const BODEN_M := Vector2(0.0, 0.03)   # tiefste Stelle über dem Boden
const FEUER_M := 0.55        # so weit weg von der Mitte der Feuerstelle
const TRINK_LUFT_M := 0.0    # beim Trinken: Ecken von Rumpf, Beinen und Umhang zur Oberfläche von Schaft und Bogen
const ZIEL_GRAD := 8.0       # Zielen: Schaft gegen vorn

var falsch := 0


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)


func _initialize() -> void:
	_lauf.call_deferred()


func _stueck(einzel: bool) -> Dictionary:
	return Beute.einzel(EINZEL, 9802, 3) if einzel else {"uid": 9801, "base": WAFFE, "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": null}


func _teil_a() -> void:
	for id: String in [WAFFE, EINZEL]:
		pruefe(str(Katalog.eintrag(id).get("netz", "")) == "eigenbau_waffe.py " + WAFFE, id + ": kein Netz im Katalog")
	pruefe(String(_stueck(true).get("base", "")) == WAFFE, "Nachtwache ist keine Armbrust")
	pruefe(Tragen.art_von(WAFFE) == "armbrust", "Tragart „%s“ statt armbrust" % Tragen.art_von(WAFFE))
	pruefe(Tragen.gang_von(WAFFE, false) == "", "Gang „%s“: die Armbrust geht im Gang des Bogens" % Tragen.gang_von(WAFFE, false))
	pruefe(Tragen.gang_von("longbow", false) == "bogen" and Tragen.gang_von("shortbow", false) == "bogen", "Bogen: Gang verändert")
	var sw: Dictionary = BrsHeld.lade()["arena"]["schussweite_je"]
	pruefe(float(sw[WAFFE]) == 18.0 and float(sw[EINZEL]) == 18.0, "Schussweite verändert")
	pruefe(Halt.feld().has(WAFFE), "halt.json: Maße fehlen")
	pruefe((Halt.gegenstand(WAFFE).get("vorn", Vector3.ZERO) as Vector3).is_equal_approx(Vector3.RIGHT), "halt.json: +X zeigt nicht zu den Knöcheln")
	var f: Variant = Figur.new()
	pruefe(f.has_method("_armbrust"), "figur.gd kennt die Armbrust nicht")
	f.free()
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://regeln/armbrust_schuss.json")) if FileAccess.file_exists("res://regeln/armbrust_schuss.json") else null
	pruefe(d is Dictionary and (d["knochen"] as Dictionary).size() == 65, "Schussbewegung fehlt")


## Abstände im Skelettraum nach allen Schichten: [Griff rechts, Hand links, tiefste Stelle in Kopf und Rumpf, Name, Schaft, oben]
func _miss(sk: Skeleton3D, W: Transform3D, kapseln: Array) -> Dictionary:
	var T := Tragen.faust_waffe(sk, "r", "einhand")
	var hl: Array = Tragen.armbrust_regel()["hand_l"]["mitte"]
	var l := (sk.get_bone_global_pose(sk.find_bone("index_01_l")).origin + sk.get_bone_global_pose(sk.find_bone("pinky_01_l")).origin) * 0.5
	var lw := W.affine_inverse() * l
	var ms := W.basis.get_scale().y
	var aus := {"r": T.origin.distance_to(W.origin), "l": Vector2(lw.x - float(hl[0]), lw.z - float(hl[2])).length() * ms, "l_y": lw.y, "tief": INF, "wo": "", "kolben": INF,
		"schaft": W.basis.y.normalized(), "oben": -W.basis.z.normalized(), "unten_y": INF}
	for c: Array in kapseln:
		var a: Vector3 = c[0]
		var b: Vector3 = c[1]
		for p: Vector3 in PUNKTE:
			var q := W * p
			var t := Geometry3D.get_closest_point_to_segment(q, a, b).distance_to(q) - float(c[2])
			if p.y < 0.0:
				aus["kolben"] = minf(float(aus["kolben"]), t)
			elif t < float(aus["tief"]):
				aus["tief"] = t
				aus["wo"] = c[3]
	return aus

## Kolben, Schaft, Bogen der Armbrust (Modellraum)
const PUNKTE: Array[Vector3] = [Vector3(0, -0.16, 0), Vector3(0, -0.08, 0), Vector3(0, 0.1, 0), Vector3(0, 0.2, 0), Vector3(0, 0.3, 0), Vector3(0, 0.4, 0), Vector3(0, 0.5, 0),
	Vector3(0, 0.62, 0), Vector3(0.36, 0.34, 0), Vector3(-0.36, 0.34, 0), Vector3(0.2, 0.45, 0), Vector3(-0.2, 0.45, 0)]


func _urteil(wer: String, e: Dictionary) -> void:
	for k: Array in [["r", HAND_R_M], ["l", HAND_L_M]]:
		pruefe(float(e[k[0]]) <= float(k[1]), "%s: Hand %s %.3f m neben dem Griff" % [wer, k[0], e[k[0]]])
	pruefe(float(e["tief"]) >= LUFT_M, "%s: Armbrust %.3f m in %s" % [wer, -float(e["tief"]), e["wo"]])
	pruefe(float(e["kolben"]) >= (KOLBEN_M if wer.contains("Armbrust_") else LUFT_M), "%s: Kolben %.3f m im Körper" % [wer, -float(e["kolben"])])
	if OS.get_environment("MESS") != "":
		print("MESS %s r=%.3f l=%.3f (y %.2f) Luft %.3f Kolben %.3f %s Schaft %s" % [wer, e["r"], e["l"], e["l_y"], e["tief"], e["kolben"], e["wo"], e["schaft"]])


## eine Bewegung an einer Stelle, gemessen in dem Bild, das der Spieler sähe
func _stelle(held: Node, sk: Skeleton3D, nm: String, t: float, bilder := 5) -> Dictionary:
	if not held.anim.has_animation(nm):
		return {}
	held.anim.play(nm, 0.0)
	held.anim.speed_scale = 0.0
	held.anim.seek(t, true)
	for _i in bilder:
		await process_frame
	var aus := {}
	var fn := func() -> void:
		if aus.is_empty():
			var at := held.model.find_child("Waffe", true, false) as Node3D
			if at != null:
				var W: Transform3D = sk.get_bone_global_pose(sk.find_bone("hand_r")) * at.transform
				aus.merge(_miss(sk, W, _koerper(sk)))
				aus["vorn"] = (held.global_transform.basis.orthonormalized().inverse() * sk.global_transform.basis.orthonormalized() * (aus["schaft"] as Vector3)).normalized()
				aus["hoch"] = (held.global_transform.basis.orthonormalized().inverse() * sk.global_transform.basis.orthonormalized() * (aus["oben"] as Vector3)).normalized()
	sk.skeleton_updated.connect(fn)
	for _i in 2:
		await process_frame
	sk.skeleton_updated.disconnect(fn)
	held.anim.speed_scale = 1.0
	return aus


func _kampf(volk: String, g: String, einzel: bool) -> void:
	var wer := "%s %s" % [volk, g]
	var h := BrsHeld.fuer_spiel("Probe", volk, "Wachsoldat")
	h.stufe = 3
	h.ablegen("OFF_HAND")
	h.anlegen(_stueck(einzel))
	h.voll()
	var a := Aufruf.new()
	root.add_child(a)
	var lage := {"aussehen": HeldFigur.vorgabe("Wachsoldat", g, String(HeldFigur.VOLK_MODELL.get(volk, "HUMAN"))), "platz": "lichtung", "blende": false, "eroeffnung": "HERO_FIRST"}
	a.starte("GOBLINS", h, null, "wald", "tag", 0, -1, -1, 7, Callable(), lage)
	for _f in 8:
		await process_frame
	var n := 0
	while a.kampf != null and (a.kampf.verhuellt or a.kampf.busy) and n < 150:
		await process_frame
		n += 1
	var held: Node = a.kampf.figures.get("hero") if a.kampf else null
	if held == null or held.model == null:
		pruefe(false, wer + ": Held fehlt im Kampf")
		a.queue_free()
		return
	var sk := held.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var w := held.model.find_child("Waffe", true, false) as Node3D
	pruefe(w != null, wer + ": die Hand im Kampf ist leer")
	_koecher(sk, wer)
	if w == null:
		a.queue_free()
		return
	pruefe(String((w.get_parent() as BoneAttachment3D).bone_name) == "hand_r", wer + ": Armbrust nicht in der rechten Hand")
	pruefe(String(held.anim.current_animation) == "Armbrust_ruhe", "%s: Ruhe im Kampf ist %s" % [wer, held.anim.current_animation])
	for s: Array in [["Armbrust_ruhe", 0.0], ["Armbrust_Schuss", 0.15], ["Armbrust_Schuss", 0.5], ["Armbrust_Schuss", 0.72], ["Armbrust_Schuss", 0.8], ["Armbrust_Schuss", 1.1], ["Gehen", 0.2], ["Gehen", 0.6],
			["Rennen", 0.2], ["Rennen", 0.45], ["Drehen_L", 0.25], ["Drehen_R", 0.25], ["Treffer", 0.1], ["Treffer", 0.25], ["Ausweichen", 0.2], ["Ausweichen", 0.4]]:
		var e: Dictionary = await _stelle(held, sk, s[0], s[1])
		if e.is_empty():
			print("HINWEIS %s: %s fehlt" % [wer, s[0]])
			continue
		_urteil("%s %s %.2f" % [wer, s[0], s[1]], e)
		if s[0] == "Armbrust_Schuss" and s[1] == 0.5:
			pruefe(rad_to_deg((e["vorn"] as Vector3).angle_to(Vector3.BACK)) <= ZIEL_GRAD, "%s: Schaft zeigt beim Zielen nach %s" % [wer, e["vorn"]])
			pruefe((e["hoch"] as Vector3).y >= 0.97, "%s: Schiene beim Zielen nicht oben (%s)" % [wer, e["hoch"]])
	# echter Schuss
	held._idle(0.0)
	for _i in 5:
		await process_frame
	var feind: Node = null
	for o: Node in a.kampf.figures.values():
		if o.fighter.side == "FOES":
			feind = o
			break
	var vor := 0
	var los: float = held.strike(feind, {"spell": null, "hit": true})
	pruefe(held.schuss != null, wer + ": kein sichtbarer Schuss")
	if held.schuss != null:
		pruefe(is_equal_approx(held.schuss.LOS, 0.7) and los >= 690.0, "%s: Bolzen löst bei %s ms" % [wer, los])
		while held.schuss != null and held.schuss.t < 0.1 and vor < 240:     # erst dreht er sich zum Gegner
			await process_frame
			vor += 1
		pruefe(held.schuss != null and held.schuss.hand_welt(sk, "arm_r") != null and held.schuss.pfeil_lang() > 0.15, wer + ": kein Platz für den Bolzen (Schuss %s, t %s, %s)" % [held.schuss, held.schuss.t if held.schuss != null else 0.0, held.anim.current_animation])
		pruefe(String(held.anim.current_animation) == "Armbrust_Schuss", "%s: schießt mit %s" % [wer, held.anim.current_animation])
		while held.schuss != null and vor < 400:
			await process_frame
			vor += 1
		for _i in 10:
			await process_frame
		pruefe(String(held.anim.current_animation) == "Armbrust_ruhe", "%s: nach dem Schuss %s" % [wer, held.anim.current_animation])
	held.trinke("potion")
	var rumpf := _stoff(held.model, sk, RUMPF, true)
	var frei := INF
	for nr in 3:
		for _i in 15: await process_frame
		_trinkt("%s Trinken Kampf %d" % [wer, nr], await _lage(sk, w, rumpf))
		frei = minf(frei, sk.get_bone_global_pose(sk.find_bone("hand_r")).origin.distance_to(sk.get_bone_global_pose(sk.find_bone("Head")).origin))
	pruefe(frei < 0.35, "%s Trinken Kampf: die rechte Hand kommt nur bis %.2f m an den Kopf" % [wer, frei])
	a.queue_free()
	for _f in 3:
		await process_frame


## Chef 02.01., 12:30: auch zur Armbrust gehört der Köcher, mit Bolzen statt Pfeilen; ohne Bolzen ist er leer
func _koecher(sk: Skeleton3D, wer: String) -> void:
	var k := sk.get_node_or_null("HeldKoecher")
	pruefe(k != null, wer + ": kein Köcher an der Armbrust")
	if k == null: return
	var bo := k.find_child("Koecher_Bolzen", true, false) as Node3D
	var pf := k.find_child("Koecher_Pfeile", true, false) as Node3D
	pruefe(bo != null and bo.visible and not pf.visible, wer + ": im Köcher sind nicht Bolzen statt Pfeile")
	HeldFigur.setze_koecher_voll(sk, false)
	pruefe(bo != null and not bo.visible and not pf.visible, wer + ": der leere Köcher zeigt noch Bolzen oder Pfeile")
	HeldFigur.setze_koecher_voll(sk, true)


func _welt(volk: String, g: String, einzel: bool) -> void:
	var wer := "%s %s Welt" % [volk, g]
	var v_id := String(HeldFigur.VOLK_MODELL.get(volk, "HUMAN"))
	var m := HeldFigur.baue({"herkunft": "Wachsoldat", "volk": v_id, "aussehen": HeldFigur.vorgabe("Wachsoldat", g, v_id), "ausruestung": _angezogen(volk, einzel)}, [])
	root.add_child(m)
	await process_frame
	var sk := m.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var t: Tragen = null
	for c in sk.get_children():
		if c is Tragen: t = c
	pruefe(t != null and t.waffe != null and t.art == "armbrust", wer + ": die Hand in der Welt ist leer")
	_koecher(sk, wer)
	if t == null or t.art != "armbrust":
		m.queue_free()
		return
	var ap := m.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var stoff := _stoff(m, sk)
	for s: Array in [["Stehen", 0.3], ["Gehen", 0.1], ["Gehen", 0.4], ["Gehen", 0.7], ["Rennen", 0.1], ["Rennen", 0.3], ["Rennen", 0.5]]:
		ap.play(s[0])
		ap.seek(s[1], true)
		ap.speed_scale = 0.0
		var aus := {}
		var fn := func() -> void:
			if aus.is_empty():
				var W := sk.global_transform.affine_inverse() * t.waffe.global_transform
				aus.merge(_miss(sk, W, _koerper(sk)))
				aus["stoff"] = _im_stoff(sk, W, stoff, (sk.global_basis.inverse() * m.global_basis.z).normalized())
		sk.skeleton_updated.connect(fn)
		for _i in 3:
			await process_frame
		sk.skeleton_updated.disconnect(fn)
		_urteil("%s %s %.1f" % [wer, s[0], s[1]], aus)
		if OS.get_environment("STOFF") != "": print("STOFF %s %s %.1f: %.3f" % [wer, s[0], s[1], aus.get("stoff", -1.0)])
		pruefe(float(aus.get("stoff", 1.0)) < STOFF_M, "%s %s %.1f: Schaft %.1f cm unter der Kleidung" % [wer, s[0], s[1], float(aus.get("stoff", 1.0)) * 100.0])
	if (g == "w") == (VOELKER.find(volk) % 2 == 1): await _menue("%s %s Hauptmenü" % [volk, g], m, sk, ap, _angezogen(volk, einzel))
	m.queue_free()


## Hauptmenü: dieselbe Haltung wie in der Welt, auch wenn die Haltung des Menüs die Hände dreht (HandSenken)
func _menue(wer: String, m: Node3D, sk: Skeleton3D, ap: AnimationPlayer, aus: Dictionary) -> void:
	for c: Node in sk.get_children():
		if c is Tragen: c.free()
	sk.add_child(HauptmenueHelden.HandSenken.new())
	HauptmenueHelden.waffen_in_die_hand(m, sk, ap, aus, "Stehen", "r")
	var t: Tragen = null
	for c: Node in sk.get_children():
		if c is Tragen: t = c
	pruefe(t != null and t.waffe != null, wer + ": die Hand ist leer")
	if t != null and t.waffe != null:
		ap.play("Stehen")
		ap.seek(0.3, true)
		ap.speed_scale = 0.0
		var e := {}
		var fn := func() -> void:
			if e.is_empty(): e.merge(_miss(sk, sk.global_transform.affine_inverse() * t.waffe.global_transform, _koerper(sk)))
		sk.skeleton_updated.connect(fn)
		for _i in 3: await process_frame
		sk.skeleton_updated.disconnect(fn)
		_urteil(wer, e)


func _angezogen(volk: String, einzel: bool) -> Dictionary:
	var h := BrsHeld.fuer_spiel("Probe", volk, "Wachsoldat")
	h.ablegen("OFF_HAND")
	h.anlegen(_stueck(einzel))
	return h.ausruestung


## Ecken von Rumpf und Kleidung, die vor allem an Becken und Wirbeln hängen: [Ort, [Knochen, Bindung, Gewicht] ...]
func _stoff(m: Node3D, sk: Skeleton3D, an := ["pelvis", "spine_01", "spine_02", "spine_03"], umhang := false) -> Array:
	var aus := []
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if not mi.visible or mi.skin == null or (String(mi.name).begins_with("Cape") and not umhang): continue
		var bind := []
		for i in mi.skin.get_bind_count():
			var bi := mi.skin.get_bind_bone(i)
			bind.append(bi if bi >= 0 else sk.find_bone(mi.skin.get_bind_name(i)))
		for f in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(f)
			if arr[Mesh.ARRAY_BONES] == null: continue
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var k: int = (arr[Mesh.ARRAY_BONES] as PackedInt32Array).size() / maxi(1, vs.size())
			for i in range(0, vs.size(), maxi(1, vs.size() / 1000) if umhang else 1):     # _luft misst mit Abstand, dafür reichen etwa 1000 Ecken je Netz
				var l := []
				var rumpf := 0.0
				for j in k:
					var w: float = arr[Mesh.ARRAY_WEIGHTS][i * k + j]
					if w <= 0.01: continue
					var b: int = arr[Mesh.ARRAY_BONES][i * k + j]
					l.append([bind[b], mi.skin.get_bind_pose(b), w])
					if an.is_empty() or String(mi.name).begins_with("Cape") or sk.get_bone_name(bind[b]) in an: rumpf += w
				if rumpf > 0.6: aus.append([vs[i], l])
	return aus


## wie tief der Schaft (Kolben bis Bogen) hinter der Vorderseite der Kleidung liegt, in m; negativ: davor
func _im_stoff(sk: Skeleton3D, W: Transform3D, stoff: Array, vorn: Vector3) -> float:
	var orte := []
	for i in 13: orte.append(W * Vector3(0, -0.2 + 0.05 * i, 0))
	var tief := -1.0
	for e: Array in stoff:
		var v := Vector3.ZERO
		for g: Array in e[1]: v += (sk.get_bone_global_pose(g[0]) * (g[1] as Transform3D) * (e[0] as Vector3)) * float(g[2])
		for o: Vector3 in orte:
			var d := v - o
			var a := d.dot(vorn)
			if (d - vorn * a).length() < 0.03: tief = maxf(tief, a)
	return tief


## kleinster Abstand der Ecken [stoff] zur Oberfläche von Schaft und Bogen, in m (Welt); negativ: darin
func _luft(sk: Skeleton3D, W: Transform3D, stoff: Array) -> float:
	var lage := {}
	var g := W.basis.get_scale().y
	var teile := [[Vector3(0, -0.16, 0), Vector3(0, 0.62, 0), 0.025], [Vector3(0, 0.45, 0), Vector3(0.36, 0.34, 0), 0.012], [Vector3(0, 0.45, 0), Vector3(-0.36, 0.34, 0), 0.012]]
	var aus := INF
	for e: Array in stoff:
		var v := Vector3.ZERO
		for k: Array in e[1]:
			if not lage.has(k[0]): lage[k[0]] = sk.global_transform * sk.get_bone_global_pose(k[0])
			v += ((lage[k[0]] as Transform3D) * ((k[1] as Transform3D) * (e[0] as Vector3))) * float(k[2])
		for t: Array in teile:
			aus = minf(aus, Geometry3D.get_closest_point_to_segment(v, W * (t[0] as Vector3), W * (t[1] as Vector3)).distance_to(v) - float(t[2]) * g)
	return aus


## Lage der Waffe im fertigen Bild, gegen die Ecken [stoff]
func _lage(sk: Skeleton3D, w: Node3D, stoff: Array) -> Dictionary:
	var aus := {}
	var fn := func() -> void:
		if aus.is_empty():
			aus["luft"] = _luft(sk, w.global_transform, stoff)
			aus["W"] = w.global_transform
			aus["rechts"] = Tragen.faust_waffe(sk, "r", "einhand").origin.distance_to(sk.global_transform.affine_inverse() * w.global_position)
			aus["hand"] = (sk.global_transform * ((sk.get_bone_global_pose(sk.find_bone("index_01_l")).origin + sk.get_bone_global_pose(sk.find_bone("pinky_01_l")).origin) * 0.5)).distance_to(w.global_position)
	sk.skeleton_updated.connect(fn)
	for _i in 3: await process_frame
	sk.skeleton_updated.disconnect(fn)
	return aus


func _am_boden(wer: String, held: Node3D, e: Dictionary, feuer: Vector3) -> void:
	var W: Transform3D = e["W"]
	var k: Array = Halt.feld()[WAFFE]["kasten"]
	var tief := INF
	var nah := INF
	for i in 8:
		var q := W * Vector3(k[0 if i & 1 else 3], k[1 if i & 2 else 4], k[2 if i & 4 else 5])
		tief = minf(tief, q.y - held.global_position.y)
	for q: Vector3 in PUNKTE: nah = minf(nah, Vector2((W * q).x - feuer.x, (W * q).z - feuer.z).length())
	if OS.get_environment("MESS") != "": print("MESS %s Luft %.3f Boden %.3f Feuer %.3f" % [wer, e["luft"], tief, nah])
	pruefe(float(e["luft"]) >= BODEN_LUFT_M, "%s: Armbrust %.1f cm neben Körper, Kleidung und Umhang" % [wer, float(e["luft"]) * 100.0])
	pruefe(tief >= BODEN_M.x and tief <= BODEN_M.y, "%s: Armbrust %.1f cm über dem Boden" % [wer, tief * 100.0])
	pruefe(nah >= FEUER_M, "%s: Armbrust %.2f m neben der Feuerstelle" % [wer, nah])


func _trinkt(wer: String, e: Dictionary) -> void:
	if OS.get_environment("MESS") != "": print("MESS %s Luft %.3f Hand %.3f" % [wer, e["luft"], e["hand"]])
	pruefe(float(e["luft"]) >= TRINK_LUFT_M, "%s: Armbrust %.1f cm in Körper, Kleidung oder Umhang" % [wer, -float(e["luft"]) * 100.0])
	pruefe(float(e["hand"]) <= 0.08, "%s: Armbrust %.2f m neben der linken Hand" % [wer, e["hand"]])

const RUMPF := ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "Head", "thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r"]


## am Feuer im Wald, am Kessel stehend und beim Trinken, mit Umhang
func _feuer(spiel: Node, volk: String, g: String, einzel: bool) -> void:
	var v_id := String(HeldFigur.VOLK_MODELL.get(volk, "HUMAN"))
	var h: Node3D = spiel.held
	h.neu_figur({"herkunft": "Wachsoldat", "volk": v_id, "aussehen": HeldFigur.vorgabe("Wachsoldat", g, v_id), "ausruestung": _angezogen(volk, einzel)})
	h.setze(Vector2i(10, 9), "RIGHT")
	for _i in 15: await process_frame
	var sk := Gebiet.finde(h.modell, "Skeleton3D") as Skeleton3D
	var t: Tragen = null
	for c in sk.get_children():
		if c is Tragen and c.art == "armbrust": t = c
	pruefe(t != null, "%s %s Feuer: keine Armbrust in der Hand" % [volk, g])
	if t == null: return
	var alles := _stoff(h.modell, sk, [], true)
	pruefe(h.modell.find_children("Cape*", "MeshInstance3D", true, false).any(func(c: Node) -> bool: return c.visible), "%s %s Feuer: kein Umhang" % [volk, g])
	var ort: Vector3 = spiel.feuer_ort()
	pruefe(ort != Vector3.INF, "keine Feuerstelle neben dem Helden")
	for was: String in ["Hocke", "Essen", "Rühren"]:
		match was:
			"Hocke": h.hocke(ort, spiel._brat_ort(ort))
			"Essen": h.iss()
			_: h.ruehre(ort + Vector3.UP * float(Leute.ruhe_daten()["arme"]["ruehren_hoch_m"]))
		for _i in 75 if was == "Hocke" else 30: await process_frame
		_am_boden("%s %s %s" % [volk, g, was], h, await _lage(sk, t.waffe, alles), ort)
		if was == "Essen":
			for _i in 120: await process_frame
		else:
			h.steh_auf() if was == "Hocke" else h.ruehre_aus()
			for _i in 75: await process_frame
		pruefe(float((await _lage(sk, t.waffe, []))["rechts"]) <= HAND_R_M, "%s %s %s: danach nicht in der Hand" % [volk, g, was])
	var rumpf := _stoff(h.modell, sk, RUMPF, true)
	h.trinke("potion")
	for n in 3:
		for _i in 15: await process_frame
		_trinkt("%s %s Trinken Welt %d" % [volk, g, n], await _lage(sk, t.waffe, rumpf))
	for _i in 90: await process_frame
	pruefe(float((await _lage(sk, t.waffe, []))["rechts"]) <= HAND_R_M, "%s %s Trinken Welt: danach nicht in der Hand" % [volk, g])


## Kopf, Rumpf und Beine als Kapseln im Skelettraum, Dicke nach Kopfhöhe und Schulterbreite des Körpers (figur.gd MENSCH_KAPSELN hat
## für alle Völker dieselbe Dicke)
func _koerper(sk: Skeleton3D) -> Array:
	var breit := sk.get_bone_global_rest(sk.find_bone("upperarm_l")).origin.distance_to(sk.get_bone_global_rest(sk.find_bone("upperarm_r")).origin) / 0.36
	var k := (sk.get_bone_global_rest(sk.find_bone("Head")).origin.y / 1.6 + breit) * 0.5
	var aus := []
	for c: Array in [["pelvis", "spine_02", 0.13], ["spine_02", "spine_03", 0.13], ["spine_03", "neck_01", 0.1], ["thigh_l", "calf_l", 0.07], ["thigh_r", "calf_r", 0.07],
			["calf_l", "foot_l", 0.05], ["calf_r", "foot_r", 0.05]]:
		aus.append([sk.get_bone_global_pose(sk.find_bone(c[0])).origin, sk.get_bone_global_pose(sk.find_bone(c[1])).origin, float(c[2]) * k, c[0]])
	var kopf := sk.get_bone_global_pose(sk.find_bone("Head"))
	var mitte := kopf * (Vector3(0, 0.1 * k, 0))
	aus.append([mitte, mitte, 0.1 * k, "Head"])
	return aus


func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	_teil_a()
	if OS.get_environment("KERNTEST") == "1":
		print("ARMBRUST_K1_045 Teil B übersprungen (KERNTEST=1)")
	elif not FileAccess.file_exists("res://daten/held.bin") or not FileAccess.file_exists("res://daten/kampf-bewegungen.bin"):
		pruefe(false, "Kaufmodelle fehlen (held.bin / kampf-bewegungen.bin)")
	elif falsch == 0 or OS.get_environment("TEILB") != "":
		var spiel: Node = load("res://spiel.tscn").instantiate()
		root.add_child(spiel)
		for _f in 5: await process_frame
		spiel.betrete("forest", Vector2i(10, 9), "RIGHT")
		for _f in 5: await process_frame
		if spiel.herde: spiel.herde.aus = true
		for n in VOELKER.size():
			if OS.get_environment("VOLK") in ["", VOELKER[n]]: await _feuer(spiel, VOELKER[n], "w" if n % 2 else "m", n % 2 == 1)
		spiel.queue_free()
		var i := 0
		for v: String in VOELKER:
			for g: String in ["m", "w"]:
				i += 1
				if OS.get_environment("VOLK") != "" and OS.get_environment("VOLK") != v:
					continue
				var vorher := root.get_children()
				await _kampf(v, g, i % 2 == 0)
				for c in root.get_children():     # der Kampf lässt einen Knoten an der Wurzel zurück, er kostet den nächsten Zeit
					if c not in vorher: c.queue_free()
				await _welt(v, g, i % 2 == 1)
	print("ARMBRUST_K1_045 %d Fehler" % falsch)
	quit(1 if falsch > 0 else 0)
