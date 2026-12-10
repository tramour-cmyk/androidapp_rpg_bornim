# 438a (Chef 10.12., 22:18: „weil sich der Held dann ständig selbst mit dem Schwert eigentlich abgestochen hat“): der echte Kampf
# gegen Grimmzahn und seine Wölfe im Autopilot. Sobald ein Held umgestoßen wird, misst der Test Bild für Bild, bis er wieder steht:
#   Durchstich: Kanten von Waffe und Schild gegen die Haut (tests/haut_438a.gd), Boden (E3, Richtwert 2 cm)
#   Springen (nur Bericht, keine Grenze): größte Drehung einer Hand in einem Bild (Grad), größter Weg des Beckens in einem Bild (m)
#   Ablauf: er fällt, bleibt liegen (kein Zucken, keine Wende), steht in seinem Zug auf und endet in der Grundhaltung
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/sturz_kampf_438a.gd [-- --seed=7 --bilder=2700 --stuerze=2 --gegner=GRIMM --laut]
# Ende 1 bei Durchstich, Sprung über der Grenze, falschem Ablauf oder wenn im Lauf keiner fiel.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Haut = preload("res://tests/haut_438a.gd")
const BODEN_CM := 2.0          # E3
const HAND_GRAD := 30.0        # --laut druckt jedes Bild, in dem eine Hand weiter dreht (nur Bericht: die gekaufte Bewegung dreht selbst bis 53°)

var fehler := 0
var laut := false
var gegner := "GRIMM"     # Grimmzahn reißt um (werte.json merkmale umreissen), dazu das Anspringen der Wölfe
var posen := {}     # Kennung → Posen des Bilds


func _initialize() -> void:
	_run.call_deferred()


func _merk(sk: Skeleton3D, id: String) -> void:
	var p := []
	for i in sk.get_bone_count():
		p.append(sk.get_bone_global_pose(i))
	posen[id] = p


func _run() -> void:
	var saat := 7
	var bilder := 30 * 90
	var genug := 2
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seed="):
			saat = int(a.substr(7))
		elif a.begins_with("--bilder="):
			bilder = int(a.substr(9))
		elif a.begins_with("--gegner="):
			gegner = a.substr(9)
		elif a == "--roh":     # Vergleich: die gekauften Bewegungen ohne Armkorrektur
			load("res://kampf/figur.gd").sturz_roh = true
		elif a == "--laut":
			laut = true
		elif a.begins_with("--stuerze="):
			genug = int(a.substr(10))
	seed(saat)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = gegner
	root.add_child(p)
	await process_frame
	p._start(saat)
	for i in 4:
		await process_frame
	var kf = p.fight
	kf.mars.find("merc").auto = true
	kf.mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var helden := {}     # Kennung → {f, sk, netz, waffen, …}
	for id in kf.figures:
		var f = kf.figures[id]
		if f.fighter.monster != null or not f.kauf:
			continue
		var sk := _find(f.model, "Skeleton3D") as Skeleton3D
		sk.skeleton_updated.connect(_merk.bind(sk, String(id)))
		helden[id] = {"f": f, "sk": sk, "netz": Haut.sammle(sk), "waffen": Haut.waffen(f, sk), "lag": false, "ab": 0, "durch": 0, "teile": {},
			"tief": 0.0, "hand": 0.0, "hand_wo": "", "becken": 0.0, "becken_wo": "", "vor": null, "bew": {}, "nach": 0, "lage": ""}
	var stuerze := 0
	var n := 0
	var letzte = null
	while n < bilder:
		await process_frame
		n += 1
		if laut and not is_same(kf.shown, letzte) and kf.shown != null:
			letzte = kf.shown
			print("STURZKAMPF   Bild %d [%s] %s" % [n, str(kf.shown.get("cue", "")), str(kf.shown.get("text", ""))])
		for id in helden:
			var h: Dictionary = helden[id]
			var f = h.f
			var liegt: bool = f.liegt_lage != ""
			if liegt and not h.lag:
				h.merge({"lag": true, "ab": n, "durch": 0, "teile": {}, "tief": 0.0, "hand": 0.0, "hand_wo": "", "becken": 0.0, "becken_wo": "",
					"vor": null, "bew": {}, "nach": 0, "lage": f.liegt_lage, "weit": 0.0}, true)
				print("STURZKAMPF %s fällt, Bild %d, Lage %s, Meldung: %s" % [id, n, f.liegt_lage, str(kf.shown.get("text", ""))])
			if not h.lag:
				continue
			if not liegt:
				h.nach += 1     # den Übergang in die Grundhaltung mitmessen (figur.gd _idle: 0,2 s)
			var nm := String(f.anim.assigned_animation)     # auch nach dem Ende der Bewegung (liegt im letzten Bild)
			h.bew[nm] = int(h.bew.get(nm, 0)) + 1
			if liegt and not (nm.begins_with("Sturz_") or nm.begins_with("Auf_")) and not f.down:
				print("STURZKAMPF FEHLER %s: liegt, spielt aber %s (Bild %d)" % [id, nm, n])
				fehler += 1
			if posen.has(id):
				var r := Haut.bild(h.netz, h.waffen, posen[id], h.sk, f.global_position.y)
				if r.n > 0:
					h.durch += 1
					if laut:
						print("STURZKAMPF   Durchstich Bild %d, %s %.2f s: %s" % [n, nm, f.anim.current_animation_position, r.teile])
					for key in r.teile:
						h.teile[key] = maxi(int(h.teile.get(key, 0)), r.teile[key])
				h.tief = maxf(h.tief, r.tief)
				var jetzt := {}
				for bn in ["hand_r", "hand_l", "pelvis"]:
					jetzt[bn] = h.sk.global_transform * (posen[id][h.sk.find_bone(bn)] as Transform3D)
				if h.vor != null:
					for bn in ["hand_r", "hand_l"]:
						var g := rad_to_deg((h.vor[bn].basis.get_rotation_quaternion() as Quaternion).angle_to(jetzt[bn].basis.get_rotation_quaternion()))
						if laut and g > HAND_GRAD:
							print("STURZKAMPF   Hand Bild %d, %s %s %.2f s: %.1f°" % [n, bn, nm, f.anim.current_animation_position, g])
						if g > h.hand:
							h.hand = g
							h.hand_wo = "%s, %s %.2f s" % [bn, nm, f.anim.current_animation_position]
					var w: float = (h.vor.pelvis.origin - jetzt.pelvis.origin).length()
					if w > h.becken:
						h.becken = w
						h.becken_wo = "%s %.2f s" % [nm, f.anim.current_animation_position]
				var ab: Vector3 = jetzt.pelvis.origin - f.global_position
				h["weit"] = maxf(float(h.get("weit", 0.0)), Vector2(ab.x, ab.z).length())
				h.vor = jetzt
			if h.nach >= 11 or f.down or (not liegt and nm != "SS_IdleCombat" and not nm.begins_with("Auf_")):
				h.lag = false
				stuerze += 1
				var gut: bool = h.durch == 0 and h.tief <= BODEN_CM \
						and (f.down or nm in ["SS_IdleCombat"] or not nm.begins_with("Auf_"))
				if not gut:
					fehler += 1
				print("STURZKAMPF %s %s Lage %s: %.1f s vom Fall bis zum Stand, %d Bilder mit Durchstich %s, Boden %.1f cm, Hand dreht bis %.1f° je Bild (%s), Becken bis %.3f m je Bild (%s), Becken bis %.2f m neben seinem Punkt der Ebene, Bewegungen %s, danach %s%s" % [
					"gut" if gut else "FEHLER", id, h.lage, (n - h.ab) / 30.0, h.durch, h.teile, h.tief, h.hand, h.hand_wo, h.becken, h.becken_wo,
					float(h.get("weit", 0.0)), h.bew, nm, " (gefallen)" if f.down else ""])
		if stuerze >= genug:
			break
		if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
			break
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
			else:
				var c = kf.mars.current()
				var ts: Array = kf.mars.targets(c)
				kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	if stuerze == 0:
		print("STURZKAMPF FEHLER: in %d Bildern (Saat %d) fiel keiner, nichts gemessen" % [n, saat])
		fehler += 1
	print("STURZKAMPF %d Stürze, %d Fehler, %d Bilder, Ausgang %s" % [stuerze, fehler, n, kf.mars.outcome])
	quit(1 if fehler > 0 else 0)


func _find(n: Node, cls: String) -> Node:
	if n.is_class(cls):
		return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r:
			return r
	return null
