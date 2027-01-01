extends SceneTree
# K1-045 (Chef 01.01., 13:00): Armbrust und „Nachtwache“ liegen im Kampf und in der Welt sichtbar in den Händen.
#   Teil A (läuft immer, auch im Kerntest ohne Kaufmodelle): Katalog nennt Netz und Tragart, die Bewegung ist vollständig, die Armbrust
#     geht nie den Weg des Bogens (Hand, Gang, Köcher), Werte unverändert
#   Teil B (sperrend im CI mit Kaufmodellen; bei KERNTEST=1 übersprungen), alle Völker, beide Geschlechter:
#     Kampf: rechte Faust am Griff, linke Hand unter dem Schaft in Ruhe, Zielen, Lösen, Rückstoß, Gehen, Rennen, Drehen, Treffer,
#     Ausweichen; Waffe nicht in Kopf und Rumpf, nicht im Boden; im Zielen liegt der Schaft waagerecht nach vorn, die Schiene oben;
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
	pruefe(sk.get_node_or_null("HeldKoecher") == null, wer + ": Köcher mit Pfeilen an der Armbrust")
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
	a.queue_free()
	for _f in 3:
		await process_frame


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
	pruefe(sk.get_node_or_null("HeldKoecher") == null, wer + ": Köcher an der Armbrust")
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
	m.queue_free()


func _angezogen(volk: String, einzel: bool) -> Dictionary:
	var h := BrsHeld.fuer_spiel("Probe", volk, "Wachsoldat")
	h.ablegen("OFF_HAND")
	h.anlegen(_stueck(einzel))
	return h.ausruestung


## Ecken von Rumpf und Kleidung, die vor allem an Becken und Wirbeln hängen: [Ort, [Knochen, Bindung, Gewicht] ...]
func _stoff(m: Node3D, sk: Skeleton3D) -> Array:
	var aus := []
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if not mi.visible or mi.skin == null or String(mi.name).begins_with("Cape"): continue
		var bind := []
		for i in mi.skin.get_bind_count():
			var bi := mi.skin.get_bind_bone(i)
			bind.append(bi if bi >= 0 else sk.find_bone(mi.skin.get_bind_name(i)))
		for f in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(f)
			if arr[Mesh.ARRAY_BONES] == null: continue
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var k: int = (arr[Mesh.ARRAY_BONES] as PackedInt32Array).size() / maxi(1, vs.size())
			for i in vs.size():
				var l := []
				var rumpf := 0.0
				for j in k:
					var w: float = arr[Mesh.ARRAY_WEIGHTS][i * k + j]
					if w <= 0.01: continue
					var b: int = arr[Mesh.ARRAY_BONES][i * k + j]
					l.append([bind[b], mi.skin.get_bind_pose(b), w])
					if sk.get_bone_name(bind[b]) in ["pelvis", "spine_01", "spine_02", "spine_03"]: rumpf += w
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
		var i := 0
		for v: String in VOELKER:
			for g: String in ["m", "w"]:
				i += 1
				if OS.get_environment("VOLK") != "" and OS.get_environment("VOLK") != v:
					continue
				await _kampf(v, g, i % 2 == 0)
				await _welt(v, g, i % 2 == 1)
	print("ARMBRUST_K1_045 %d Fehler" % falsch)
	quit(1 if falsch > 0 else 0)
