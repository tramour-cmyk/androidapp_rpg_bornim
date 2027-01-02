extends SceneTree
# K1-043/K1-044: Foliant und Heiligensymbol liegen in der linken Hand, im Kampf, beim Zaubern, in der Welt und im Menü (dieselbe Figur
# aus HeldFigur.baue), alle Völker, beide Geschlechter.
#   Teil A (immer): Katalog nennt Netz und Tragart, halt.json die Maße, die Zauberkugel bleibt in der festen Faust ohne Abspreizen
#   Teil B (mit Kaufmodellen; bei KERNTEST=1 übersprungen): Gegenstand sichtbar an hand_l, kein Schild daneben; die Hand liegt an
#     (Foliant: Fingerspitzen vor dem einen, Daumen vor dem anderen Deckel; Symbol: Griff in der Faust); die Strecke durch die Mitte
#     des Gegenstands trifft in Ruhe, Zauber, Stehen, Gehen, Rennen weder Kleidung noch Umhang; mit gezogenem Zweihänder ist er weg,
#     nach dem Zurückwechseln wieder da, mit gezogenem Dolch (Mensch, Mann) bleibt er
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/fokus_k1_043.gd -> „FOKUS_K1_043 n Fehler“; VOLK=Zwerg schränkt ein

const Aufruf = preload("res://kampf/aufruf.gd")
const BuchHand = preload("res://kampf/buch_hand.gd")
const FOKI := ["tome", "holy_symbol"]
const VOELKER := ["Mensch", "Elf", "Zwerg", "Hügelvolk", "Orkblütiger"]
const ANLIEGEN := 0.25      # Fingerknochen höchstens so weit vor dem Deckel, in Handlängen
const KAMPF := [["P1_IdleCombat", 0.1], ["P1_IdleCombat", 0.6], ["Wiz_Cast02", 2.3], ["Wiz_Cast02", 2.9667], ["Wiz_Cast05", 2.275]]
const WELT := [["Stehen", 0.3], ["Gehen", 0.1], ["Gehen", 0.4], ["Gehen", 0.7], ["Rennen", 0.1], ["Rennen", 0.4]]

var falsch := 0
var gemessen := 0
var soll := 0


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)


func _initialize() -> void: _lauf.call_deferred()


func _w(n: int) -> void:
	for i in n: await process_frame


func _stueck(uid: int, base: String) -> Dictionary:
	return {"uid": uid, "base": base, "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": null}


func _teil_a() -> void:
	for id: String in FOKI:
		pruefe(str(Katalog.eintrag(id).get("netz", "")) == "eigenbau_waffe.py " + id, id + ": kein Netz im Katalog")
		pruefe(Halt.feld().has(id), id + ": Maße fehlen in halt.json")
		var h := BuchHand.halter(id)
		pruefe((h is BuchHand) == (id == "tome"), id + ": falsche Hand")
		pruefe(h.abspreiz > 0.0, id + ": Arm nicht abgespreizt")
		h.free()
	var k := BuchHand.halter("orb")
	pruefe(not k is BuchHand and k.abspreiz == 0.0, "Zauberkugel: Halter verändert")
	k.free()


func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	_teil_a()
	if OS.get_environment("KERNTEST") == "1":
		print("FOKUS_K1_043 Teil B übersprungen (KERNTEST=1)")
	elif not FileAccess.file_exists("res://daten/held.bin") or not FileAccess.file_exists("res://daten/kampf-bewegungen.bin"):
		pruefe(false, "Kaufmodelle fehlen (held.bin / kampf-bewegungen.bin)")
	else:
		for volk: String in VOELKER:
			if not OS.get_environment("VOLK") in ["", volk]: continue
			for g: String in ["m", "w"]:
				for fokus: String in FOKI:
					soll += KAMPF.size() + WELT.size()
					await _figur(volk, g, fokus)
		pruefe(gemessen == soll and soll > 0, "nur %d von %d Haltungen gemessen" % [gemessen, soll])
	print("FOKUS_K1_043 %d Fehler" % falsch)
	quit(1 if falsch else 0)


func _figur(volk: String, g: String, fokus: String) -> void:
	var her := "Wachsoldat"     # mit Umhang
	var v_id := String(HeldFigur.VOLK_MODELL[volk])
	var wer := "%s %s %s" % [fokus, volk, g]
	var h := BrsHeld.fuer_spiel("Probe", volk, her)
	h.stufe = 3
	h.ablegen("OFF_HAND")
	h.ablegen("MAIN_HAND")
	h.anlegen(_stueck(9800, "longsword"))
	h.anlegen(_stueck(9801, fokus))
	h.voll()
	for zweite: String in (["greatsword", "dagger"] if volk == "Mensch" and g == "m" else ["greatsword"]):     # der Dolch einmal je Fokus
		var vorher := root.get_children()
		var a := Aufruf.new()
		root.add_child(a)
		h.zweite = _stueck(9802, zweite)
		a.starte("GOBLINS", h, null, "wald", "tag", 0, -1, -1, 7, Callable(), {"aussehen": HeldFigur.vorgabe(her, g, v_id),
			"platz": "lichtung", "blende": false, "eroeffnung": "HERO_FIRST"})
		await _w(8)
		var n := 0
		while (a.kampf.verhuellt or a.kampf.busy) and n < 150:
			await process_frame
			n += 1
		var held: Variant = a.kampf.figures["hero"]
		if zweite == "greatsword": await _reihe(wer + " Kampf", held.model, held.anim, fokus, KAMPF)
		held.waffe_ziehen(true)
		await _w(3)
		pruefe((_halter(held.model, fokus) == null) == (zweite == "greatsword"), "%s: %s gezogen, Fokus falsch" % [wer, zweite])
		held.waffe_ziehen(false)
		await _w(3)
		pruefe(_halter(held.model, fokus) != null, "%s: nach %s nicht wieder in der Hand" % [wer, zweite])
		for c in root.get_children():     # der Kampf lässt einen Knoten an der Wurzel zurück, er kostet den nächsten Zeit
			if c not in vorher: c.queue_free()
		await _w(3)
	var m := HeldFigur.baue({"herkunft": her, "volk": v_id, "aussehen": HeldFigur.vorgabe(her, g, v_id), "ausruestung": h.ausruestung}, [])
	root.add_child(m)
	await _w(2)
	await _reihe(wer + " Welt", m, m.find_children("*", "AnimationPlayer", true, false)[0], fokus, WELT)
	m.queue_free()
	await _w(2)


## Gegenstand [fokus] an der Figur [m], sichtbar; sonst null
func _halter(m: Node3D, fokus: String) -> Node3D:
	for x in m.find_children("*", "BoneAttachment3D", true, false):
		if x.has_meta("was") and String(x.get_meta("was")) == fokus and not x.is_queued_for_deletion() and x.is_visible_in_tree(): return x
	return null


func _reihe(wer: String, m: Node3D, ap: AnimationPlayer, fokus: String, haltungen: Array) -> void:
	var sk := m.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var at := _halter(m, fokus)
	pruefe(at != null and String((at as BoneAttachment3D).bone_name) == "hand_l", wer + ": nicht in der linken Hand")
	if at == null: return
	for x in m.find_children("*", "BoneAttachment3D", true, false):
		pruefe(not (x.has_meta("was") and "shield" in String(x.get_meta("was"))), wer + ": Schild neben dem Fokus")
	for s: Array in haltungen:
		if not ap.has_animation(s[0]):
			pruefe(false, "%s: Bewegung %s fehlt" % [wer, s[0]])
			continue
		ap.play(s[0], 0.0)
		ap.speed_scale = 0.0
		ap.seek(s[1], true)
		await _w(6)
		var liste := []
		var fn := func() -> void:
			if liste.is_empty(): liste.append_array([_stoff(m, sk, fokus, at.get_child(0)), _hand(sk, fokus, at.get_child(0))])
		sk.skeleton_updated.connect(fn)
		await _w(2)
		sk.skeleton_updated.disconnect(fn)
		pruefe(liste.size() == 2, "%s %s: nicht gemessen" % [wer, s[0]])
		if liste.size() != 2: continue
		gemessen += 1
		pruefe(liste[0] == "", "%s %s %.2f: steckt in %s" % [wer, s[0], s[1], liste[0]])
		pruefe(liste[1] == "", "%s %s %.2f: %s" % [wer, s[0], s[1], liste[1]])
	ap.speed_scale = 1.0


## liegt die Hand an? Fehlertext oder „“
func _hand(sk: Skeleton3D, fokus: String, w: Node3D) -> String:
	var inv := (sk.global_transform.affine_inverse() * w.global_transform).affine_inverse()
	var ms := 1.0 / inv.basis.get_scale().x
	var lh := Tragen.faust_rahmen(sk, "l").basis.x.length() / ms
	var o := func(n: String) -> Vector3: return inv * sk.get_bone_global_pose(sk.find_bone(n + "_l")).origin
	if fokus != "tome":     # Griff: die Mittelglieder rund um die Achse
		for f: String in ["index_02", "middle_02", "ring_02"]:
			var p: Vector3 = o.call(f)
			if Vector2(p.x, p.z).length() > lh * 0.5: return "%s nicht am Griff" % f
		return ""
	var k: AABB = Halt.gegenstand(fokus)["kasten"]
	for f: String in ["index", "middle", "ring", "pinky"]:
		var p: Vector3 = o.call(f + "_04_leaf")
		if p.z > k.position.z * 0.8 or p.z < k.position.z - lh * ANLIEGEN: return "%s liegt nicht auf dem Deckel (%.3f)" % [f, p.z]
		if p.x < 0.0 or p.x > k.end.x or p.y < k.position.y or p.y > k.end.y: return "%s neben dem Deckel" % f
	var d: Vector3 = o.call("thumb_04_leaf")
	if d.z < 0.0 or d.z > k.end.z + lh * ANLIEGEN: return "Daumen nicht auf dem anderen Deckel (%.3f)" % d.z
	return ""


## Kleidung, Körper oder Umhang im Gegenstand (ohne die haltende Hand): Name des Netzes oder „“
func _stoff(m: Node3D, sk: Skeleton3D, fokus: String, w: Node3D) -> String:
	var inv := w.global_transform.affine_inverse()
	var k: AABB = Halt.gegenstand(fokus)["kasten"]
	var c := k.get_center()
	var strecken := [[Vector3(c.x, k.position.y, 0), Vector3(c.x, k.end.y, 0)]]
	if fokus == "tome":
		for y: float in [k.position.y, 0.0, k.end.y]: strecken.append([Vector3(k.position.x, y, 0), Vector3(k.end.x, y, 0)])
		strecken.append([Vector3(k.end.x, k.position.y, 0), Vector3(k.end.x, k.end.y, 0)])
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree() or mi.skin == null or mi.mesh == null: continue
		var lagen := []
		var hand := []
		for i in mi.skin.get_bind_count():
			var b := mi.skin.get_bind_bone(i)
			if b < 0: b = sk.find_bone(mi.skin.get_bind_name(i))
			lagen.append(inv * sk.global_transform * sk.get_bone_global_pose(b) * mi.skin.get_bind_pose(i))
			var nm := sk.get_bone_name(b)
			hand.append(nm.ends_with("_l") and nm.get_slice("_", 0) in ["hand", "index", "middle", "ring", "pinky", "thumb"])
		for f in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(f)
			if a[Mesh.ARRAY_BONES] == null: continue
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var je: int = a[Mesh.ARRAY_BONES].size() / v.size()
			var o := PackedVector3Array()
			var greift := PackedByteArray()
			o.resize(v.size())
			greift.resize(v.size())
			for i in v.size():
				var p := Vector3.ZERO
				for j in je:
					var g: float = a[Mesh.ARRAY_WEIGHTS][i * je + j]
					if g <= 0.0: continue
					var b: int = a[Mesh.ARRAY_BONES][i * je + j]
					p += (lagen[b] * v[i]) * g
					if hand[b] and g > 0.3: greift[i] = 1
				o[i] = p
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			for i in range(0, ix.size(), 3):
				if greift[ix[i]] or greift[ix[i + 1]] or greift[ix[i + 2]]: continue
				if not AABB(o[ix[i]], Vector3.ZERO).expand(o[ix[i + 1]]).expand(o[ix[i + 2]]).intersects(k): continue
				for s: Array in strecken:
					if Geometry3D.segment_intersects_triangle(s[0], s[1], o[ix[i]], o[ix[i + 1]], o[ix[i + 2]]) != null: return String(mi.name)
	return ""
