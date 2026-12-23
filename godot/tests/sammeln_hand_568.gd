extends SceneTree
# Mainz 23.12. (568 A, Bello 21:50: Zwerg-Korrektur der Sammelbewegung): je Körper (fünf Völker, m und w, wie im Spiel gebaut:
# HeldFigur.baue) die Bewegungen aus daten/sammeln.json Bild für Bild (30 je s) an den Knochen gemessen:
#   Hand: tiefster Punkt der rechten Hand (hand_r, Finger bis zur Spitze) über den ganzen Ablauf, über dem Boden;
#   Füße: tiefster Knochen des Fußes (Knöchel, Ballen, Spitze) gegenüber dem Stehen (Sohle am Boden), über den ganzen Ablauf;
#   Hand am Ding (hand_s): Greifmitte (index_01_r, middle_01_r, pinky_01_r) vor/neben/über dem Fuß der Figur.
# Ausgabe je Körper eine Zeile „HAND568 …“. Prüft (Grenzen in werte.json „sammeln_haltung“): Hand nicht im Boden, Fuß nicht tiefer
# als erlaubt. Dann im Spiel (spiel.tscn, Flüsterwald, Mittag) je Körper vier Mal antippen (Kraut auf der Kachel davor und unter ihm,
# beide Bewegungen): im Moment hand_s ist die Greifmitte waagrecht höchstens hand_am_kraut_m vom Kraut weg (spiel.gd sammel_stand).
# Braucht die Kaufmodelle (Bauserver nach „Held je Klasse“); ohne sie FEHLER. Aufruf mit --fixed-fps 30.
const VOELKER := ["HUMAN", "ELF", "DWARF", "HALFLING", "HALF_ORC"]
var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func f(msg: String) -> void:
	fehler += 1
	print("HAND568 FEHLER ", msg)

func knochen(sk: Skeleton3D, namen: Array) -> Array:
	var aus := []
	for n in namen:
		var b := sk.find_bone(String(n))
		if b >= 0: aus.append(b)
	return aus

func lage(m: Node3D, sk: Skeleton3D, b: int) -> Vector3:
	return m.global_transform.affine_inverse() * (sk.global_transform * sk.get_bone_global_pose(b)).origin

func tief(m: Node3D, sk: Skeleton3D, bs: Array) -> float:
	var y := INF
	for b in bs: y = minf(y, lage(m, sk, b).y)
	return y

func zeige(anim: AnimationPlayer, n: String, t: float) -> void:
	anim.play(n, 0.0)
	anim.seek(t, true)
	anim.pause()   # mit --fixed-fps liefe sie in den zwei Bildern weiter
	await process_frame
	await process_frame

func _lauf() -> void:
	var grenzen: Dictionary = BrsHeld.lade().get("sammeln_haltung", {})
	var liste: Array = load("res://skripte/spiel.gd").sammel_daten().get("arten", {}).get("kraut", {}).get("bewegungen", [])
	var nur := OS.get_environment("VOLK")
	for volk in VOELKER:
		if nur != "" and volk != nur: continue
		for g in ["m", "w"]:
			var mats := []
			var w := {"herkunft": "Jägerkind", "volk": volk, "aussehen": HeldFigur.vorgabe("Jägerkind", g, volk)}
			var m := HeldFigur.baue(w, mats)
			if m == null:
				f("kein Kaufmodell %s %s" % [volk, g]); continue
			root.add_child(m)
			var anim := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
			var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
			var hand := knochen(sk, ["hand_r", "index_01_r", "index_02_r", "index_03_r", "middle_01_r", "middle_02_r", "middle_03_r",
				"ring_01_r", "ring_02_r", "ring_03_r", "pinky_01_r", "pinky_02_r", "pinky_03_r", "thumb_01_r", "thumb_02_r", "thumb_03_r",
				"index_04_leaf_r", "middle_04_leaf_r", "ring_04_leaf_r", "pinky_04_leaf_r", "thumb_04_leaf_r"])
			var greif := knochen(sk, ["index_01_r", "middle_01_r", "pinky_01_r"])
			var fuss := {"l": knochen(sk, ["ball_leaf_l", "ball_l", "foot_l"]), "r": knochen(sk, ["ball_leaf_r", "ball_r", "foot_r"])}
			await zeige(anim, "Stehen", 0.0)
			var steh := {"l": tief(m, sk, fuss["l"]), "r": tief(m, sk, fuss["r"])}
			for bw in liste:
				var n := String(bw["name"])
				if not anim.has_animation(n):
					f("%s %s ohne %s" % [volk, g, n]); continue
				var lang := anim.get_animation(n).length
				var h_min := INF; var h_t := 0.0
				var f_min := INF; var f_t := 0.0; var f_s := ""
				var t := 0.0
				while t <= lang + 0.001:
					await zeige(anim, n, t)
					var hy := tief(m, sk, hand)
					if hy < h_min: h_min = hy; h_t = t
					for s in ["l", "r"]:
						var fy: float = tief(m, sk, fuss[s]) - steh[s]
						if fy < f_min: f_min = fy; f_t = t; f_s = s
					t += 1.0 / 30.0
				await zeige(anim, n, float(bw.get("hand_s", 0.0)))
				var gm := Vector3.ZERO
				for b in greif: gm += lage(m, sk, b)
				gm /= maxf(1.0, greif.size())
				var hs := tief(m, sk, hand)
				print("HAND568 %s %s %s: Hand tiefst %+.1f cm (%.2f s), bei hand_s %+.1f cm; Greifmitte x %+.1f z %+.1f y %+.1f cm; Fuß %s tiefst %+.1f cm unter Stehen (%.2f s); gedämpft %s" % [
					volk, g, n, h_min * 100, h_t, hs * 100, gm.x * 100, gm.z * 100, gm.y * 100, f_s, f_min * 100, f_t,
					anim.get_animation(n).get_meta("sammel_k", "nein")])
				var gr: Dictionary = grenzen.get("pruefung", {})
				if h_min < float(gr.get("hand_ueber_boden_m", 0.0)): f("%s %s %s: Hand %.1f cm im Boden" % [volk, g, n, -h_min * 100])
				if f_min < -float(gr.get("fuss_unter_stehen_m", 0.0)): f("%s %s %s: Fuß %.1f cm unter dem Stehen" % [volk, g, n, -f_min * 100])
			m.queue_free()
			await process_frame
	await im_spiel(grenzen.get("pruefung", {}), liste, nur)
	print("HAND568 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

# ---------------------------------------------------------------- im Spiel: die Hand am Kraut
func kraut_mit(spiel, ohne: Array, d: Vector2i) -> Vector2i:
	var k: Karte = spiel.karte
	for y in k.hoehe:
		for x in range(2, k.breite - 2):
			var t := Vector2i(x, y)
			if t in ohne or not spiel.kraut_da(t) or not k.begehbar(t) or not k.begehbar(t + d) or spiel.kraut_da(t + d): continue
			if not k.ausgang(t + d).is_empty(): continue
			return t
	return Vector2i(-1, -1)

func im_spiel(gr: Dictionary, liste: Array, nur: String) -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	spiel.betrete("forest", Vector2i(12, 25), "LEFT")
	if spiel.herde:
		spiel.herde.aus = true
		for st in spiel.herde.liste.duplicate(): st.visible = false
		spiel.herde.liste.clear()
	for i in 30: await process_frame
	var genutzt := []
	for volk in VOELKER:
		if nur != "" and volk != nur: continue
		for g in ["m", "w"]:
			spiel.held.neu_figur({"herkunft": "Jägerkind", "volk": volk, "aussehen": HeldFigur.vorgabe("Jägerkind", g, volk)})
			spiel.zustand.gepflueckt.clear()   # jeder Körper findet dieselben Kräuter
			spiel.kraeuter_neu()
			genutzt.clear()
			for fall in ["davor", "davor", "darunter", "darunter"]:
				var kr := kraut_mit(spiel, genutzt, Vector2i(1, 0))
				if kr.x < 0:
					f("kein Kraut mehr"); return
				genutzt.append(kr)
				spiel.held.setze(kr + Vector2i(1, 0) if fall == "davor" else kr, "LEFT")
				for i in 10: await process_frame
				var bw: Dictionary = spiel.sammel_wahl(liste, spiel.held.hat_bewegung, spiel.sammel_zug)
				var n := String(bw.get("name", ""))
				var kraut_p: Vector3 = spiel.gebiet.to_global(spiel.gebiet.kraut_lage(kr))   # wo zeige_kraeuter es hinstellt
				spiel.ui.aktion_knopf.pressed.emit()
				var sk := Gebiet.finde(spiel.held.modell, "Skeleton3D") as Skeleton3D
				var greif := knochen(sk, ["index_01_r", "middle_01_r", "pinky_01_r"])
				var gm := Vector3.INF
				for i in 600:
					await process_frame
					var an: AnimationPlayer = spiel.held.anim
					if an.current_animation == n and an.current_animation_position >= float(bw.get("hand_s", 0.0)):
						gm = Vector3.ZERO
						for b in greif: gm += (sk.global_transform * sk.get_bone_global_pose(b)).origin
						gm /= maxf(1.0, greif.size())
						break
				if gm == Vector3.INF:
					f("%s %s %s %s: Bewegung kam nicht (Kraut %s, Held %s bei %s, läuft %s, Weg %s)" % [volk, g, n, fall, kr, spiel.held.kachel, spiel.held.position,
						spiel.held.anim.current_animation, spiel.held.weg]); continue
				var weit := Vector2(gm.x - kraut_p.x, gm.z - kraut_p.z).length()
				print("HAND568 Spiel %s %s %s, Kraut %s: Greifmitte %.1f cm waagrecht vom Kraut, %.1f cm hoch" % [volk, g, n, fall, weit * 100, gm.y * 100])
				if weit > float(gr.get("hand_am_kraut_m", 0.0)): f("%s %s %s %s: Hand %.1f cm neben dem Kraut" % [volk, g, n, fall, weit * 100])
				for i in 120:
					await process_frame
					if not spiel.held.sammelt(): break
	spiel.queue_free()
	await process_frame
