# 348.12 nachbessern (Chef 28.10., 15:23, Archiv: „warum läuft der dann nicht mit einer Animation, sondern wird wieder über den Platz
# geschoben? … Animation beim Bewegen, beim Ausweichen … Der Axthieb trifft auch nicht … wir brauchen einen Zusammenbruch“): Grak im
# echten Kampfort, ohne Bild, die Regeln angehalten. Geprüft je Bild:
#  - Platzwechsel: solange er sich bewegt, schreitet er (Gehen, nie Rennen; Chef 29.10., 10:55), im Tempo des Wurzelwegs;
#  - Hieb: beim Aufschlag liegt die Axt im Rand des Helden (nicht davor, nicht durch ihn hindurch), auf Körperhöhe;
#  - Ausweichen zu beiden Seiten mit der Bewegung der Quelle und Ortswechsel, danach wieder daheim;
#  - Tod: er bricht zusammen (Becken unten) und bleibt sichtbar liegen, nichts ausgeblendet.
# Nur mit dem Grak aus grak_gestalt.py (UAL=<Pro>) in kampf/daten aussagekräftig; ohne seinen Weg: übersprungen (exit 0).
# Run: godot --headless --path godot -s res://tests/grak_348.gd   (exit code 0 = alles erfüllt)
# Tests sichten (Chef 08.12.): seit 2188.4 greift er mit den Schritten der Ebene an (figur.gd:3711; ohne sie dort, wo er steht, 3721) und weicht am Ort aus (figur.gd:5958, Chef „Ausweichen am Ort gilt“) -> Hieb mit dem Weg aus Ebene.zug, Ausweichen: Bewegung gespielt, am Punkt geblieben
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const GLEIT := 0.12      # so weit darf der Weg am Boden vom Weg der gespielten Schritte abweichen (Anteil)
const RAND_MIN := 0.0     # m: so tief liegt die Axt beim Aufschlag mindestens im Rand des Helden …
const RAND_MAX := 0.3     # … und höchstens (sonst schlägt sie durch den Helden hindurch)

var fehler := 0


func _initialize() -> void:
	_all.call_deferred()


func _gut(ok: bool, text: String) -> void:
	print(("gut " if ok else "FEHLER ") + text)
	if not ok:
		fehler += 1


func _all() -> void:
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "WIZARD"
	p.foe = "GRAK"
	root.add_child(p)
	await process_frame
	p._start()
	for i in 4:
		await process_frame
	var k = p.fight
	var grak = null
	for f in k.figures.values():
		if f.fighter.monster != null and f.fighter.monster.id == "hobgoblin_captain":
			grak = f
	var held = p.fig_of("hero")
	if grak == null or not grak.weg.has("Gehen") or grak.hieb.size() < 4:
		print("übersprungen: Grak ohne Wurzelweg oder Hieb (kampf/daten aus grak_gestalt.py mit UAL=<Pro>)")
		quit(0)
		return
	var halt := func() -> void:     # Regeln anhalten wie probe.gd SCHAU=ort
		k.playing = true
		k.beats_lock.lock()
		k.beats.clear()
		k.beats_lock.unlock()
	for i in 30:
		halt.call()
		await process_frame
	for f in k.figures.values():     # die anderen stehen still daheim
		if f != grak and f != held and f.fighter.side == "FOES":
			f.visible = false
	# ---- Platzwechsel hin und zurück, kurz und weit: immer Gehen (348.12, Chef 29.10., 10:55: „Gang schreitend statt kurzer Sprint“)
	var h0: Vector3 = grak.home
	for ziel in [h0 + k.facing(true) * -0.9, h0, h0 + k.facing(true) * -2.4, h0]:
		# 1250: seit 717.1 A (617fe2b2d) rückt ein Gegner nur in seinem eigenen Zug an den neuen Platz (sonst platz_neu, 0 Bilder
		# unterwegs); der Test bewegt Grak darum wie in seinem Zug
		grak.glide_to(ziel, true)
		var bilder := 0
		var falsch := 0
		var gleit := 0.0
		var strecke := {}     # je Bewegung: Weg (m) und Zeit (ms der Uhr des Kampforts) über die ganze Fahrt, gegen das Tempo des Wurzelwegs
		var vor: Vector3 = grak.position
		var uhr: float = k.clock_ms
		var t0 := Time.get_ticks_msec()
		while grak.tween and grak.tween.is_running() and Time.get_ticks_msec() - t0 < 10000:
			halt.call()
			await process_frame
			var v: Vector3 = grak.position - vor
			var dt: float = k.clock_ms - uhr
			vor = grak.position
			uhr = k.clock_ms
			v.y = 0.0
			if v.length() < 0.002:
				continue
			bilder += 1
			var nm := String(grak.anim.current_animation)
			if nm != "Gehen":
				falsch += 1
				continue
			# 348.12 Lauf 175 (Platzwechsel 0,9 m: 26 % „gleiten“): seit 438 fährt der Rumpf an und bremst (_lauf, RAMPE_S) und die
			# Schritte folgen ihm (_schritt_sync, speed_scale); der Vergleich mit dem vollen Tempo zählte die Rampe als Gleiten. Jetzt
			# Weg am Boden gegen den Weg, den die gespielten Schritte in diesem Bild machen (Tempo des Wurzelwegs mal speed_scale)
			var s: Array = strecke.get(nm, [0.0, 0.0])
			strecke[nm] = [s[0] + v.length(), s[1] + grak._mps(nm) * grak.anim.speed_scale * dt / 1000.0]
		for nm in strecke:
			gleit = maxf(gleit, absf(strecke[nm][0] / maxf(strecke[nm][1], 0.001) - 1.0))
		_gut(bilder > 3 and falsch == 0, "Platzwechsel %.1f m: %d Bilder unterwegs, %d ohne Gehen" % [ziel.distance_to(h0) if ziel != h0 else 0.0, bilder, falsch])
		_gut(gleit < GLEIT or bilder <= 3, "Platzwechsel: Weg am Boden weicht höchstens %.0f %% vom Weg der Schritte ab" % (gleit * 100.0))
		_gut(grak.position.distance_to(ziel) < 0.05, "Platzwechsel: am Ziel (%.2f m daneben)" % grak.position.distance_to(ziel))
	# ---- Hieb aus zwei Entfernungen: Axt beim Aufschlag im Rand des Helden
	for weit in [0.0, 1.5]:
		var start: Vector3 = h0 + k.facing(true) * -weit
		grak.snap_to(start)
		grak._face()
		k.mars.arena_punkte[grak.fighter.id] = k._arena(start)     # die Ebene rechnet vom Punkt der Regeln (Arena.punkt)
		for i in 5:
			halt.call()
			await process_frame
		# wie im Zug (mars.gd _ebene().zug, Meldung „wege“ an kampfort.gd): heranrücken, angreifen, absetzen; das Bild spielt die Schritte
		# reicht ein Zug nicht bis heran, spielt das Bild den Weg ohne Angriff sofort (kampfort.gd:1603-1606), im nächsten Zug weiter
		var eb = k.mars._ebene()
		eb.wege_nehmen()
		var trifft := false
		var wege := {}
		var zuege := 0
		while not trifft and zuege < 3:
			zuege += 1
			trifft = eb.zug(grak.fighter, held.fighter)
			wege = eb.wege_nehmen()
			if trifft or not wege.has(grak.fighter.id):
				break
			grak.ebene_spielen(wege[grak.fighter.id], null)
			var t2 := Time.get_ticks_msec()
			while grak.tween and grak.tween.is_running() and Time.get_ticks_msec() - t2 < 10000:
				halt.call()
				await process_frame
		var mit_angriff: bool = (wege.get(grak.fighter.id, []) as Array).any(func(x: Dictionary) -> bool: return String(x.h) == "angriff")
		_gut(trifft and mit_angriff, "Hieb aus %.1f m weiter: die Ebene gibt einen Weg mit Angriff (%d Schritte, Zug %d)" % [weit, (wege.get(grak.fighter.id, []) as Array).size(), zuege])
		var ms: int = grak.strike(held, {"spell": null, "wege": wege})
		var lands: float = k.clock_ms + ms * 0.42
		var tief := -INF
		var hoch := 0.0
		var anims := {}
		while k.clock_ms < lands + 40.0:
			halt.call()
			await process_frame
			anims[String(grak.anim.current_animation)] = true
			if k.clock_ms >= lands - 25.0:
				var r: Array = _axt_im_rand(grak, held)
				if r[0] > tief:
					tief = r[0]
					hoch = r[1]
		_gut(tief >= RAND_MIN and tief <= RAND_MAX, "Hieb aus %.1f m weiter: Axt beim Aufschlag %.2f m im Rand des Helden, %.2f m hoch (Bewegungen %s)" % [weit, tief, hoch, ", ".join(anims.keys())])
		_gut(hoch > 0.4 and hoch < 1.7, "Hieb: Aufschlag auf Körperhöhe (%.2f m)" % hoch)
		var t0 := Time.get_ticks_msec()
		while grak.tween and grak.tween.is_running() and Time.get_ticks_msec() - t0 < 10000:
			halt.call()
			await process_frame
			anims[String(grak.anim.current_animation)] = true
		_gut(not anims.has("Rennen") and not anims.has("Zurück"), "Hieb: hin und zurück geschritten, kein Lauf (Bewegungen %s)" % ", ".join(anims.keys()))
		for i in 20:
			halt.call()
			await process_frame
		_gut(grak.position.distance_to(grak.home) < 0.05, "Hieb: danach daheim (%.2f m daneben)" % grak.position.distance_to(grak.home))
	# ---- Ausweichen zu beiden Seiten (2188.4: am Ort, er bleibt auf seinem Punkt)
	grak.snap_to(h0)
	grak._face()
	k.mars.arena_punkte[grak.fighter.id] = k._arena(h0)
	for nm in ["Ausweichen", "Ausweichen links"]:
		for i in 5:
			halt.call()
			await process_frame
		grak.dodge(0, nm)
		var weg_max := 0.0
		var gespielt := false
		var t0 := Time.get_ticks_msec()
		await process_frame
		while grak.tween and grak.tween.is_running() and Time.get_ticks_msec() - t0 < 10000:
			halt.call()
			await process_frame
			gespielt = gespielt or String(grak.anim.current_animation) == nm
			weg_max = maxf(weg_max, grak.position.distance_to(h0))
		for i in 20:
			halt.call()
			await process_frame
		_gut(gespielt and weg_max < 0.05, "%s: Bewegung %s, am Punkt geblieben (bis %.2f m davon)" % [nm, "gespielt" if gespielt else "FEHLT", weg_max])
		_gut(grak.position.distance_to(h0) < 0.05, "%s: danach daheim (%.2f m daneben)" % [nm, grak.position.distance_to(h0)])
	# ---- Tod: Zusammenbruch, liegen bleiben
	grak.hurt(0, true)
	var t1 := Time.get_ticks_msec()
	var sk: Skeleton3D = grak._find(grak.model, "Skeleton3D")
	var becken := INF
	while Time.get_ticks_msec() - t1 < 4500:
		halt.call()
		await process_frame
		var pi := sk.find_bone("pelvis")
		becken = (sk.global_transform * sk.get_bone_global_pose(pi)).origin.y
	var weg_param := 0.0
	for m in grak.mats:
		weg_param = maxf(weg_param, float(m.get_shader_parameter("weg")) if m.get_shader_parameter("weg") != null else 0.0)
	_gut(becken < 0.45, "Tod: Becken liegt %.2f m über dem Boden" % becken)
	_gut(grak.visible and weg_param == 0.0, "Tod: bleibt liegen (sichtbar %s, ausgeblendet %.2f)" % [grak.visible, weg_param])
	print("Grak 348.12: %d Fehler" % fehler)
	k.finish()
	quit(1 if fehler > 0 else 0)


## Wie tief (m) die Axt (Netz „Waffe“) am Boden im Rand des Helden liegt (> 0: darin) und in welcher Höhe ihr tiefster Punkt dort liegt
func _axt_im_rand(grak, held) -> Array:
	var best := -INF
	var hoch := 0.0
	var r: float = held.body_r()
	for m in grak.model.find_children("*", "MeshInstance3D", true, false):
		if not String(m.name).begins_with("Waffe") or m.mesh == null:
			continue
		var arr: Array = m.mesh.surface_get_arrays(0)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var sk: Skeleton3D = m.get_node_or_null(m.skeleton) as Skeleton3D
		for i in range(0, vs.size(), 3):
			var w: Vector3 = m.global_transform * vs[i]
			if sk != null and m.skin != null:
				w = _gehaeutet(m, sk, arr, i)
			var d := r - Vector2(w.x - held.position.x, w.z - held.position.z).length()
			if d > best:
				best = d
				hoch = w.y
	return [best, hoch]


## Ecke [i] eines gehäuteten Netzes in der Welt (Knochen und Gewichte aus den Flächendaten)
func _gehaeutet(m: MeshInstance3D, sk: Skeleton3D, arr: Array, i: int) -> Vector3:
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var ws: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var v: Vector3 = arr[Mesh.ARRAY_VERTEX][i]
	var n := ws.size() / maxi(arr[Mesh.ARRAY_VERTEX].size(), 1)
	var out := Vector3.ZERO
	for j in n:
		var w: float = ws[i * n + j]
		if w <= 0.0:
			continue
		var b: int = bones[i * n + j]
		var bi: int = m.skin.get_bind_bone(b)
		if bi < 0:
			bi = sk.find_bone(m.skin.get_bind_name(b))
		var bind: Transform3D = m.skin.get_bind_pose(b)
		out += (sk.global_transform * sk.get_bone_global_pose(bi) * bind * v) * w
	return out
