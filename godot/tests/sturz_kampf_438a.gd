# 438a (Chef 10.12., 22:18: „weil sich der Held dann ständig selbst mit dem Schwert eigentlich abgestochen hat“): der echte Kampf
# gegen Grimmzahn und seine Wölfe im Autopilot. Sobald ein Held umgestoßen wird, misst der Test Bild für Bild, bis er wieder steht:
#   Durchstich: Kanten von Waffe und Schild gegen die Haut (tests/haut_438a.gd), Boden (E3, Richtwert 2 cm)
#   Springen (nur Bericht, keine Grenze): größte Drehung einer Hand in einem Bild (Grad), größter Weg des Beckens in einem Bild (m)
#   Ablauf: er fällt, bleibt liegen (kein Zucken, keine Wende), steht in seinem Zug auf und endet in der Grundhaltung
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/sturz_kampf_438a.gd [-- --seed=7 --bilder=2700 --stuerze=2 --gegner=GRIMM --laut]
# Saaten (Chef 13.12., 20:01, Form des Prüfers): --saaten=3,7,11 fährt die Kämpfe nacheinander; 7 und 11 prüfen die Bisse (seit dem
# Kampfort aus Antons Schritt 3 fällt der Held dort nicht mehr), 3 ist die Saat mit Sturz; über alle Saaten zusammen muss einer fallen
# Ende 1 bei Durchstich, Sprung über der Grenze, falschem Ablauf, einem Biss mit Schaden ohne Kontakt und Blut oder ohne Wertung bis
# zum Ende, oder wenn in keiner Saat einer fiel.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Haut = preload("res://tests/haut_438a.gd")
const LUFT_M := 0.05     # wie treffen_709
const FENSTER := 75      # Bilder bis zur Wertung, über die der kleinste Abstand zählt (ab der ersten Zeile der Meldung; 80 nahm bei Wolf 1 die Berührung im Stehen vor dem Angriff mit)
const NACH := 60         # so viele Bilder nach der Meldung wird gewertet (35 wertete einen Biss mit Vorstoß in Schritten zweimal: die Meldung steht vor dem Angriff und beim Aufschlag, bis 51 Bilder auseinander, Saat 3; bei 50 kam die Wertung ein Bild vor dem Blut)
var offen := {}
# Ärger 13.12. (Chef 20:01 „1 und 2, ja“ zu Sokrates 19:50, Form des Prüfers): die Meldung steht schon vor dem Anlauf; seit dem
# Kampfort aus Antons Schritt 3 läuft ein Angreifer bis 5,5 m um Figuren herum, die Wertung kam vor dem Biss. Jetzt läuft sie ab der
# letzten Meldung und wartet, solange der Angreifer im Bild noch den Weg der Ebene läuft (gang „anlauf“), höchstens OBERGRENZE Bilder
# nach der ersten Meldung; dann wird gewertet, ein Biss mit Schaden, der nie ankommt, ist rot. Die Anforderung bleibt: Kontakt bis
# LUFT_M und Blut
const OBERGRENZE := 300
var erste := {}
const KOPF := ["Head", "Jaw", "Tongue", "kopf", "Fang", "fang", "Mouth", "mouth"]
var luecken := {}
var schild_l := {}
var blut_bild := {}
var blut_nr := -1.0
var bisse := 0
const BODEN_CM := 2.0          # E3
const HAND_GRAD := 30.0        # --laut druckt jedes Bild, in dem eine Hand weiter dreht (nur Bericht: die gekaufte Bewegung dreht selbst bis 53°)

var fehler := 0
var laut := false
var nah_an := false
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
	var saaten: Array[int] = [7]
	var bilder := 30 * 90
	var genug := 2
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seed="):
			saaten = [int(a.substr(7))]
		elif a.begins_with("--saaten="):
			saaten.clear()
			for x in a.substr(9).split(","):
				saaten.append(int(x))
		elif a.begins_with("--bilder="):
			bilder = int(a.substr(9))
		elif a.begins_with("--gegner="):
			gegner = a.substr(9)
		elif a == "--roh":     # Vergleich: die gekauften Bewegungen ohne Armkorrektur
			load("res://kampf/figur.gd").sturz_roh = true
		elif a == "--nah":
			nah_an = true
		elif a == "--laut":
			laut = true
		elif a.begins_with("--stuerze="):
			genug = int(a.substr(10))
	var alle := 0
	for saat in saaten:
		alle += await _kampf(saat, bilder, genug)
	if alle == 0:
		print("STURZKAMPF FEHLER: in den Saaten %s fiel keiner, nichts gemessen" % str(saaten))
		fehler += 1
	print("STURZKAMPF %d Stürze, %d Fehler, Saaten %s" % [alle, fehler, str(saaten)])
	quit(1 if fehler > 0 else 0)


func _kampf(saat: int, bilder: int, genug: int) -> int:
	offen = {}
	erste = {}
	luecken = {}
	schild_l = {}
	blut_bild = {}
	blut_nr = -1.0
	posen = {}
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
	while n < bilder or (not offen.is_empty() and n < bilder + OBERGRENZE + NACH):     # offene Bisse noch werten
		await process_frame
		n += 1
		# Chef 11.12., 06:16 („Den Helden beißt er nicht … ein zweiter Wolf beißt dann dahin, wo der Held stand“): je Bild der Abstand
		# von Kopf und Kiefer jedes Gegners zum Körper jedes Helden; trifft ein Biss (Meldung mit Schaden), muss er in den Bildern
		# davor den Körper erreicht haben (wie treffen_709: höchstens LUFT_M Luft), auch am Gestürzten
		for gid in kf.figures:
			var g = kf.figures[gid]
			if g.fighter.monster == null or g.down:
				continue
			var kopf: Array = g.kapseln().filter(func(c): return c.size() > 3 and KOPF.any(func(w): return String(c[3]).contains(w)))
			for id in helden:
				var best := INF     # Abstand zum Körper (Chef 11.12., 06:58: „die Wölfe müssen den Helden treffen“): der Schild zählt nicht
				var best_s := INF
				for w in kopf:
					for c in helden[id].f.koerper():
						var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(w[0], w[1], c[0], c[1])
						best = minf(best, pq[0].distance_to(pq[1]) - float(w[2]) - float(c[2]))
					for c in helden[id].f.schild_kapseln():
						var pq2: PackedVector3Array = Geometry3D.get_closest_points_between_segments(w[0], w[1], c[0], c[1])
						best_s = minf(best_s, pq2[0].distance_to(pq2[1]) - float(w[2]) - float(c[2]))
				# Messwerkzeug (--nah): je Bild, in dem die Schnauze näher als 0,4 m ist, Haltung und Blick von Ziel und Beißer im Bild gegen die Ebene
				if nah_an and best < 0.4 and kf.mars.ebene != null:
					var hf = helden[id].f
					var ef = kf.mars.ebene.finde(id)
					var eg = kf.mars.ebene.finde(gid)
					if ef != null and eg != null:
						print("STURZKAMPF   NAH Bild %d %s>%s: Körper %.2f, Schild %.2f | Ziel %s %.2f s, Blick Bild %d° Ebene %d° (Bild der Ebene %d°), Punkt Bild-Ebene %.2f m | Beißer %s %.2f s, Blick Bild %d° Ebene %d°, Punkt Bild-Ebene %.2f m" % [n, gid, id, best, best_s,
							hf.anim.current_animation, hf.anim.current_animation_position, roundi(rad_to_deg(hf.rotation.y)), roundi(rad_to_deg(kf.ebene_yaw(ef.blick))), roundi(rad_to_deg(kf.ebene_yaw(kf.mars.ebene._bild_blick(ef)))),
							hf.position.distance_to(kf.ebene_welt(ef.p)),
							g.anim.current_animation, g.anim.current_animation_position, roundi(rad_to_deg(g.rotation.y)), roundi(rad_to_deg(kf.ebene_yaw(eg.blick))), g.position.distance_to(kf.ebene_welt(eg.p))])
				if not schild_l.has("%s>%s" % [gid, id]):
					schild_l["%s>%s" % [gid, id]] = []
				schild_l["%s>%s" % [gid, id]].append(best_s)
				if schild_l["%s>%s" % [gid, id]].size() > FENSTER:
					schild_l["%s>%s" % [gid, id]].pop_front()
				var key := "%s>%s" % [gid, id]
				if not luecken.has(key):
					luecken[key] = []
				luecken[key].append(best)
				if luecken[key].size() > FENSTER:
					luecken[key].pop_front()
		var bl: Dictionary = kf.ui.bleeding
		if not bl.is_empty() and float(bl.get("t0", -1.0)) != blut_nr:     # t0: der Zähler seed beginnt nach jedem Verblassen neu
			blut_nr = float(bl.get("t0", -1.0))
			blut_bild["%s>%s" % [str(bl.get("by", "")), str(bl.get("on", ""))]] = n
		if not is_same(kf.shown, letzte) and kf.shown != null:
			letzte = kf.shown
			if laut:
				print("STURZKAMPF   Bild %d [%s] %s" % [n, str(kf.shown.get("cue", "")), str(kf.shown.get("text", ""))])
			var key2 := "%s>%s" % [str(kf.shown.get("actor", "")), str(kf.shown.get("target", ""))]
			if laut and kf.figures.has(kf.shown.get("actor", "")) and kf.figures.has(kf.shown.get("target", "")) and luecken.has(key2):
				var fa = kf.figures[kf.shown.actor]
				var fz = kf.figures[kf.shown.target]
				print("STURZKAMPF     %s steht %.2f m vom Ziel (Daheim %.2f m), Schritte der Ebene: %s" % [kf.shown.actor,
					Vector2(fa.position.x - fz.position.x, fa.position.z - fz.position.z).length(),
					Vector2(fa.home.x - fz.position.x, fa.home.z - fz.position.z).length(),
					str((kf.shown.get("wege", {}) as Dictionary).get(kf.shown.actor, [])).left(400)])
				print("STURZKAMPF     Schlag der Ebene: %s" % str(kf.shown.get("schlag", {})).left(300))
				if kf.mars.ebene != null:
					var zl := ""
					for ef in kf.mars.ebene.figuren:
						zl += " %s (%.2f, %.2f) Blick %d°%s" % [ef.id, ef.p.x, ef.p.y, roundi(rad_to_deg(ef.blick)), " fort" if ef.fort else ""]
					print("STURZKAMPF     Figuren der Ebene:%s" % zl)
			if luecken.has(key2) and int(kf.shown.get("damage", 0)) > 0:
				offen[key2] = n + NACH     # die Meldung steht zweimal (vor und beim Aufschlag): die spätere zählt
				if not erste.has(key2):
					erste[key2] = n
		for key3 in offen.keys():
			if n < offen[key3]:
				continue
			var ang = kf.figures.get(key3.get_slice(">", 0))
			if ang != null and String(ang.gang) == "anlauf" and n - int(erste.get(key3, n)) < OBERGRENZE:
				offen[key3] = n + NACH     # NACH Bilder ab der Ankunft
				continue
			offen.erase(key3)
			erste.erase(key3)
			var nah: float = (luecken[key3] as Array).min()
			var ziel = kf.figures[key3.get_slice(">", 1)]
			# Chef 11.12., 06:58 („wenn sie nicht treffen, kann ich nicht bluten“): erreicht die Schnauze den Körper nicht (der Biss endet
			# am Schild), darf kein Blut spritzen; erreicht sie ihn, ist es ein Treffer
			var blut: bool = blut_bild.has(key3) and n - int(blut_bild[key3]) <= FENSTER
			# Teil 2 (Film 24, Tafel 06: der Wolf traf nach der Regel, seine Schnauze blieb 15 cm vor dem Körper, kein Blut; das galt hier
			# als gut): ein Biss mit Schaden muss den Körper erreichen und bluten
			var ok: bool = nah <= LUFT_M and blut
			bisse += 1
			if not ok:
				fehler += 1
			if not ok:
				var reihe: Array = luecken[key3]
				print("STURZKAMPF   Abstand je Bild (letzte %d, Bild %d zuletzt): %s" % [reihe.size(), n, " ".join(reihe.map(func(v): return "%.2f" % v))])
			if laut or not ok or nah > LUFT_M or ziel.liegt_lage != "":
				print("STURZKAMPF %s Biss %s, Bild %d: Schnauze bis %.2f m am Körper (am Schild %.2f m), %s, Ziel %s" % ["gut" if ok else "FEHLER", key3, n, nah,
					(schild_l[key3] as Array).min(), "Blut" if blut else "kein Blut",
					("gestürzt (%s, %s)" % [ziel.liegt_lage, ziel.sturz_stufe]) if ziel.liegt_lage != "" else "steht"])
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
		if stuerze >= genug and offen.is_empty():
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
	# Form des Prüfers (Chef 13.12., 20:01): ein Biss mit Schaden, der bis zum Ende nicht gewertet wurde, ist rot (verfiel vorher stumm)
	for key4 in offen.keys():
		print("STURZKAMPF FEHLER Biss %s: bis Bild %d (Saat %d) nicht gewertet" % [key4, n, saat])
		fehler += 1
	if stuerze == 0:
		print("STURZKAMPF   in %d Bildern (Saat %d) fiel keiner (rot nur, wenn in keiner Saat einer fällt)" % [n, saat])
	print("STURZKAMPF Saat %d: %d Stürze, %d Fehler bis hier, %d Bilder, Ausgang %s" % [saat, stuerze, fehler, n, kf.mars.outcome])
	p.queue_free()
	for i in 4:
		await process_frame
	return stuerze


func _find(n: Node, cls: String) -> Node:
	if n.is_class(cls):
		return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r:
			return r
	return null
