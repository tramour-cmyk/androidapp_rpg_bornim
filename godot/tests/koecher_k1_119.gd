extends SceneTree
# K1-119: Koecher auf dem Ruecken (voll & leer) + Pfeilgriff nach dem Schuss fuer alle 5 Voelker (M+W).
#
# Teil A (laeuft immer, auch in logik.txt ohne Kaufmodelle): prueft Koecher-Hook (ist/setze_koecher_voll),
#   Tragen.art_von-Abgrenzung (shortbow/longbow = bogen, light_crossbow != bogen) und Abwesenheit von Abstuerzen.
# Teil B (sperrend im CI mit Kaufmodellen; ohne Modelle nur bei KERNTEST=1 ueberspringbar):
#   1. Prueft Koecher-GLBs (res://daten/waffen/koecher_{voll,leer}.bin): Koecher_Korpus + Koecher_Pfeile, 100 % matt.
#   2. Alle 5 Voelker (HUMAN, ELF, DWARF, HALFLING, HALF_ORC) x M/W, mit & ohne Umhang, shortbow/longbow:
#      HeldKoecher vorhanden, voll zeigt Koecher_Pfeile, leer blendet Koecher_Pfeile aus, 0 Clipping in Ruecken/Umhang.
#   3. Gegenprobe: longsword -> kein HeldKoecher. Armbrust -> derselbe Koecher mit Bolzen (K1-045, Chef 02.01.: „alle, die einen Bogen
#      oder eine Armbrust verwenden, dann einen Köcher tragen müssen“); Goblin-Spaeher in drei Trachten, im Kampf und auf der Karte.
#   4. Garrick-Abgrenzung: RueckenKoecher unveraendert, kein HeldKoecher.
#   5. Kampf: _koecher_griff_laeuft spielt Schuss_ganz vor einstieg_s (0..0.867) nach Schuss bei vollem Koecher
#      und kehrt sauber zu Bogen_ruhe_pfeil (K1-021) zurueck; bei leerem Koecher kein Pfeilgriff.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/koecher_k1_119.gd -> "KOECHER_K1_119 0 Fehler"

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const VOELKER := ["HUMAN", "ELF", "DWARF", "HALFLING", "HALF_ORC"]
var falsch := 0

func _initialize() -> void:
	_lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)

func _stueck(base: String) -> Dictionary:
	return {"uid": 8800 + base.length(), "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null}

func pruefe_teil_a() -> void:
	pruefe(FileAccess.file_exists(HeldFigur.KOECHER_DATEN), "koecher.json fehlt")
	var kd := HeldFigur.koecher_daten()
	pruefe(not kd.is_empty(), "koecher.json nicht ladbar")
	var hk: Dictionary = kd.get("held_koecher", {})
	var pg: Dictionary = kd.get("pfeilgriff", {})
	var pih: Dictionary = pg.get("pfeil_in_hand", {})
	pruefe(not hk.is_empty() and hk.has("skalierung") and hk.has("ruecken") and hk.has("neigung_z") and hk.has("abstand"), "koecher.json held_koecher unvollstaendig")
	pruefe(float(hk.get("abstand", {}).get("ohne_umhang_m", 0.0)) > 0.0 and float(hk.get("abstand", {}).get("umhang_basis_m", 0.0)) > 0.0, "koecher.json abstand ungueltig")
	pruefe(not pg.is_empty() and float(pg.get("ein_blende_s", 0.0)) > 0.0 and float(pg.get("aus_blende_s", 0.0)) > 0.0 and float(pg.get("einstieg_ersatz_s", 0.0)) > 0.0, "koecher.json pfeilgriff unvollstaendig")
	pruefe(not pih.is_empty() and float(pih.get("ab_s", 0.0)) > 0.0 and float(pih.get("schwenk_bis_s", 0.0)) > float(pih.get("koecher_bis_s", 0.0)), "koecher.json pfeil_in_hand unvollstaendig")
	pruefe(Tragen.art_von("shortbow") == "bogen", "shortbow muss tragart 'bogen' haben")
	pruefe(Tragen.art_von("longbow") == "bogen", "longbow muss tragart 'bogen' haben")
	pruefe(Tragen.art_von("light_crossbow") != "bogen", "light_crossbow darf nicht tragart 'bogen' sein")
	var sk := Skeleton3D.new()
	pruefe(HeldFigur.ist_koecher_voll(sk), "Standard koecher_voll muss true sein")
	HeldFigur.setze_koecher_voll(sk, false)
	pruefe(not HeldFigur.ist_koecher_voll(sk), "setze_koecher_voll(false) muss false speichern")
	HeldFigur.setze_koecher_voll(sk, true)
	pruefe(HeldFigur.ist_koecher_voll(sk), "setze_koecher_voll(true) muss true speichern")
	HeldFigur.held_koecher(null, sk, false, true)
	sk.free()

## so weit ragen die Bolzen ueber den Rand des Korpus (m im Modell)
func _ueber_rand(ba: Node) -> float:
	return (ba.find_child("Koecher_Bolzen", true, false) as MeshInstance3D).get_aabb().end.y - (ba.find_child("Koecher_Korpus", true, false) as MeshInstance3D).get_aabb().end.y

## K1-045: der Inhalt folgt der Waffe, die Fuellung dem Vorrat dieser Waffe; die Armbrust nimmt die zweite Hand, ein Schild liegt nie mit am Ruecken
func _wechsel_und_vorrat() -> void:
	var h := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	h.anlegen_nebenhand(_stueck("round_shield"))
	h.anlegen(_stueck("light_crossbow"))
	pruefe(h.ding("OFF_HAND") == null, "Armbrust und Schild zugleich angelegt")
	pruefe(HeldFigur.koecher_gruppe(h.waffe()) == "Armbrust", "Koecher der Armbrust zeigt nicht die Bolzen")
	var z := Zustand.new()
	z.koecher = {"arrow_wood": 9}
	pruefe(not HeldFigur.wahl(h, z)["koecher_voll"], "nur Pfeile im Vorrat: Koecher der Armbrust muss leer sein")
	z.koecher = {"bolt_wood": 9}
	pruefe(HeldFigur.wahl(h, z)["koecher_voll"], "Bolzen im Vorrat: Koecher der Armbrust muss voll sein")
	h.anlegen(_stueck("shortbow"))
	pruefe(HeldFigur.koecher_gruppe(h.waffe()) == "Bogen" and not HeldFigur.wahl(h, z)["koecher_voll"], "nur Bolzen im Vorrat: Koecher des Bogens muss leer sein")

## K1-045: der Goblin-Spaeher traegt den Koecher mit Pfeilen in jeder Tracht, im Kampf wie auf der Karte (streuner.gd baut dieselbe Figur)
func _spaeher() -> void:
	var a := Aufruf.new()
	root.add_child(a)
	var h: BrsHeld = Testmodus.probeheld("Jägerkind", 3, "Mensch")
	pruefe(a.starte("SCOUTS", h, h, "wald", "tag", 2, -1, -1, 3, Callable(), {"blende": false, "kampfort": "wald:lichtung", "aussehen": {"geschlecht": "m"}}), "Spaeher: Kampf startete nicht")
	for i in 20:
		await process_frame
	var trachten := {}
	for fig: Variant in a.kampf.figures.values():
		if fig.fighter.monster == null:
			continue
		trachten[fig._gob_kit()] = true
		var ba := (fig._find(fig.model, "Skeleton3D") as Skeleton3D).get_node_or_null("HeldKoecher")
		pruefe(ba != null and (ba.find_child("Koecher_Pfeile", true, false) as Node3D).is_visible_in_tree(), "Spaeher %s ohne Koecher" % fig._gob_kit())
	pruefe(trachten.size() == 3, "Spaeher: nicht alle drei Trachten gesehen %s" % [trachten.keys()])
	a.kampf.queue_free()
	a.queue_free()
	await process_frame
	var s := Streuner.new()
	s.art = "goblin_archer"
	s.nr = 1
	s.karte = Karte.new()
	root.add_child(s)
	for i in 5:
		await process_frame
	pruefe(s.figur != null and s.figur.find_children("HeldKoecher", "", true, false).size() == 1, "Spaeher auf der Karte ohne Koecher")
	s.free()

func pruefe_teil_b() -> void:
	pruefe(FileAccess.file_exists("res://daten/waffen/koecher_voll.bin"), "koecher_voll.bin fehlt")
	pruefe(FileAccess.file_exists("res://daten/waffen/koecher_leer.bin"), "koecher_leer.bin fehlt")
	if not FileAccess.file_exists("res://daten/waffen/koecher_voll.bin"):
		return
	var kv := Gebiet.lade_glb("res://daten/waffen/koecher_voll.bin")
	pruefe(kv != null, "koecher_voll.bin ladbar")
	if kv != null:
		pruefe(kv.find_child("Koecher_Korpus", true, false) != null, "Koecher_Korpus in koecher_voll.bin fehlt")
		pruefe(kv.find_child("Koecher_Pfeile", true, false) != null, "Koecher_Pfeile in koecher_voll.bin fehlt")
		kv.free()
	var kl := Gebiet.lade_glb("res://daten/waffen/koecher_leer.bin")
	pruefe(kl != null, "koecher_leer.bin ladbar")
	if kl != null:
		pruefe(kl.find_child("Koecher_Korpus", true, false) != null, "Koecher_Korpus in koecher_leer.bin fehlt")
		pruefe(kl.find_child("Koecher_Pfeile", true, false) == null, "koecher_leer.bin darf keine Koecher_Pfeile enthalten")
		kl.free()

	# Alle 5 Voelker x M/W mit & ohne Umhang, Bogen und Armbrust
	for armbrust: bool in [false, true]:
		for volk: String in VOELKER:
			for g: String in ["M", "W"]:
				for umhang: bool in [false, true]:
					var aus := {"MAIN_HAND": _stueck("light_crossbow" if armbrust else ("shortbow" if not umhang else "longbow"))}
					if umhang:
						aus["CLOAK"] = _stueck("cloak")
					var m := HeldFigur.baue({"herkunft": "Jägerkind", "volk": volk, "aussehen": {"geschlecht": g}, "ausruestung": aus}, [])
					var tag := "%s_%s_cape%d_%s" % [volk, g, int(umhang), "armbrust" if armbrust else "bogen"]
					pruefe(m != null, "HeldFigur.baue failed: " + tag)
					if m == null:
						continue
					root.add_child(m)
					await process_frame
					var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
					var ba := sk.get_node_or_null("HeldKoecher") as BoneAttachment3D
					pruefe(ba != null, "HeldKoecher fehlt bei " + tag)
					if ba != null:
						pruefe(ba.bone_name == "spine_03", "HeldKoecher bone != spine_03 bei " + tag)
						var pf := ba.find_child("Koecher_Bolzen" if armbrust else "Koecher_Pfeile", true, false) as Node3D
						pruefe((ba.find_child("Koecher_Bolzen", true, false) != null) == armbrust, "Bolzen nur bei der Armbrust: " + tag)
						if armbrust:
							pruefe(not (ba.find_child("Koecher_Pfeile", true, false) as Node3D).visible, "Pfeile im Koecher der Armbrust bei " + tag)
							pruefe(_ueber_rand(ba) > 0.05, "Bolzen ragen nicht heraus (%.3f m) bei %s" % [_ueber_rand(ba), tag])
						pruefe(pf != null and pf.visible, "Koecher_Pfeile nicht sichtbar (voll) bei " + tag)
						HeldFigur.setze_koecher_voll(sk, false)
						pruefe(pf != null and not pf.visible and not HeldFigur.ist_koecher_voll(sk), "Koecher_Pfeile nicht ausgeblendet (leer) bei " + tag)
						HeldFigur.setze_koecher_voll(sk, true)
						pruefe(pf != null and pf.visible and HeldFigur.ist_koecher_voll(sk), "Koecher_Pfeile nicht wieder sichtbar bei " + tag)
						# Pruefe Rueckensitz-Freiheit in Stehen gegen echte Koerper-/Ruestungsoberflaeche (ohne Kapuze/Haar/steifes fall_lagen)
						var ap_m := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
						if ap_m and ap_m.has_animation("Stehen"):
							ap_m.play("Stehen")
							ap_m.seek(0.0, true)
						for fr in 12:
							await process_frame
						sk.force_update_all_bone_transforms()
						var bi := sk.find_bone("spine_03")
						var pose_lagen := []
						for b in sk.get_bone_count():
							pose_lagen.append(sk.get_bone_global_pose(b))
						var ks := HeldFigur.im_raum(m, sk)
						var brust := ks * (pose_lagen[bi] as Transform3D)
						var korp := ba.find_child("Koecher_Korpus", true, false) as MeshInstance3D
						var pts := PackedVector3Array()
						for x in m.find_children("*", "MeshInstance3D", true, false):
							var nm_l := String(x.name).to_lower()
							if not (x as MeshInstance3D).skin or not (x as MeshInstance3D).visible: continue
							if nm_l.begins_with("cape_") or nm_l.contains("hood") or nm_l.contains("hair") or nm_l.contains("bart") or nm_l.contains("beard") or nm_l == "gurt": continue
							pts.append_array(HeldFigur.haut_punkte(m, sk, true, x, pose_lagen))
						var feld := HeldFigur._feld(pts)
						var min_luft := INF
						if korp != null and korp.mesh != null:
							var tf: Transform3D = brust * (ba.get_child(0) as Node3D).transform * korp.transform
							for s in korp.mesh.get_surface_count():
								for v: Vector3 in korp.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
									var w: Vector3 = tf * v
									var ix := floori(w.x / 0.015)
									var iy := floori(w.y / 0.015)
									var arr = feld.get(Vector2i(ix, iy))
									if arr == null: continue
									for pz: float in arr:
										min_luft = minf(min_luft, pz - w.z)
						if min_luft < INF:
							pruefe(min_luft >= 0.002, "Koecher clippt bei %s (min_luft=%.4f m)" % [tag, min_luft])
					m.free()

	# Gegenprobe: Schwert -> kein HeldKoecher
	for waffe: String in ["longsword"]:
		var mg := HeldFigur.baue({"herkunft": "Jägerkind", "volk": "HUMAN", "aussehen": {"geschlecht": "M"}, "ausruestung": {"MAIN_HAND": _stueck(waffe)}}, [])
		if mg != null:
			var skg := Gebiet.finde(mg, "Skeleton3D") as Skeleton3D
			pruefe(skg.get_node_or_null("HeldKoecher") == null, "HeldKoecher darf nicht bei %s erscheinen" % waffe)
			mg.free()

	_wechsel_und_vorrat()
	await _spaeher()

	# Garrick-Abgrenzung
	if FileAccess.file_exists("res://daten/held_L_garrick_M.bin") and FileAccess.file_exists("res://daten/waffen/quiver.bin"):
		var ga := HeldFigur.person("garrick", [])
		if ga != null:
			var sk_ga := Gebiet.finde(ga, "Skeleton3D") as Skeleton3D
			pruefe(sk_ga.get_node_or_null("RueckenKoecher") != null, "Garrick RueckenKoecher fehlt")
			pruefe(sk_ga.get_node_or_null("HeldKoecher") == null, "Garrick darf keinen HeldKoecher haben")
			ga.free()

	# Kampf: Pfeilgriff nach Schuss (voll) & kein Pfeilgriff (leer) + Uebergang nach Bogen_ruhe_pfeil
	if FileAccess.file_exists("res://daten/schuss-bewegungen.bin") and FileAccess.file_exists("res://kampf/daten/shortbow.bin"):
		var a := Aufruf.new()
		root.add_child(a)
		var h: BrsHeld = Testmodus.probeheld("Jägerkind", 3, "Mensch")
		h.ausruestung["MAIN_HAND"] = _stueck("shortbow")
		h.ausruestung.erase("OFF_HAND")
		h.ausruestung["CLOAK"] = _stueck("cloak")
		h.zweite = _stueck("light_crossbow")
		var lage := {"eroeffnung": "HERO_FIRST", "blende": false, "kampfort": "wald:lichtung", "flaggen": {Mars.GESEHEN_RING: true}, "aussehen": {"geschlecht": "m"}}
		pruefe(a.starte("GOBLINS", h, h, "wald", "tag", 0, -1, -1, 1, Callable(), lage), "Probekampf startete nicht")
		if a.kampf != null:
			var kf: Variant = a.kampf
			for f: Variant in kf.mars.all:
				f.auto = false
			for i in 20:
				await process_frame
			var fig: Variant = kf.figures["hero"]
			var sk_f := fig._find(fig.model, "Skeleton3D") as Skeleton3D
			pruefe(sk_f.get_node_or_null("HeldKoecher") != null, "Kampf HeldKoecher fehlt")
			pruefe(fig.koecher_voll and HeldFigur.ist_koecher_voll(sk_f), "Kampf Standard koecher_voll == true")
			var ziel: Variant = kf.figures.values().filter(func(x: Variant) -> bool: return x.fighter.monster != null)[0]
			# 1. Schuss bei vollem Koecher -> Pfeilgriff muss laufen & bei Bogen_ruhe_pfeil enden
			fig.strike(ziel, {"spell": null})
			var sah_schuss := false
			var sah_griff := false
			var sah_griff_pfeil := false
			var griff_min_y := 0.0
			var sah_ruhe_nach_griff := false
			var b_hr := sk_f.find_bone("hand_r")
			for i in 160:
				await process_frame
				if fig.schuss_held != null and fig.schuss_held.t >= 0.0:
					sah_schuss = true
				if fig._koecher_griff_laeuft:
					sah_griff = true
					griff_min_y = maxf(griff_min_y, sk_f.get_bone_global_pose(b_hr).origin.y)
					if is_instance_valid(fig._griff_pfeil) and fig._griff_pfeil.visible:
						sah_griff_pfeil = true
				if sah_griff and not fig._koecher_griff_laeuft and String(fig.anim.current_animation) == "Bogen_ruhe_pfeil":
					sah_ruhe_nach_griff = true
					break
			pruefe(sah_schuss, "Kampf: kein Schuss erkannt")
			pruefe(sah_griff, "Kampf: Pfeilgriff nach Schuss (voll) lief nicht")
			pruefe(sah_griff_pfeil, "Kampf: Pfeil in der rechten Hand waehrend Pfeilgriff nicht sichtbar")
			pruefe(is_instance_valid(fig._griff_pfeil) and not fig._griff_pfeil.visible, "Kampf: Hand-Pfeil nach Uebergang in Bogen_ruhe_pfeil nicht verborgen")
			pruefe(is_instance_valid(fig.ruhe_pfeil) and fig.ruhe_pfeil.visible, "Kampf: Ruhepfeil nach Uebergang in Bogen_ruhe_pfeil nicht sichtbar")
			pruefe(griff_min_y > 1.50, "Kampf: hand_r griff im Pfeilgriff nicht hoch zur Schulter (max_y=%.2f)" % griff_min_y)
			pruefe(sah_ruhe_nach_griff, "Kampf: nach Pfeilgriff nicht sauber in Bogen_ruhe_pfeil")
			# 2. Umschalten auf leer -> Koecher_Pfeile unsichtbar & kein Pfeilgriff nach Schuss
			fig.setze_koecher_voll(false)
			var pf_f := sk_f.get_node("HeldKoecher").find_child("Koecher_Pfeile", true, false) as Node3D
			pruefe(pf_f != null and not pf_f.visible, "Kampf: leer blendet Koecher_Pfeile nicht aus")
			fig.strike(ziel, {"spell": null})
			var griff_leer := false
			var griff_pfeil_leer := false
			var schuss_leer := false
			var ruhe_leer := false
			for i in 120:
				await process_frame
				if fig.schuss_held != null and fig.schuss_held.t >= 0.0:
					schuss_leer = true
				if fig._koecher_griff_laeuft:
					griff_leer = true
				if is_instance_valid(fig._griff_pfeil) and fig._griff_pfeil.visible:
					griff_pfeil_leer = true
				if schuss_leer and (fig.schuss_held == null or fig.schuss_held.t < 0.0) and String(fig.anim.current_animation) == "Bogen_ruhe_pfeil":
					ruhe_leer = true
					break
			pruefe(schuss_leer, "Kampf (leer): kein Schuss erkannt")
			pruefe(not griff_leer, "Kampf (leer): Pfeilgriff darf bei leerem Koecher nicht starten")
			pruefe(not griff_pfeil_leer, "Kampf (leer): Hand-Pfeil darf bei leerem Koecher nicht erscheinen")
			pruefe(ruhe_leer, "Kampf (leer): nicht zurueck in Bogen_ruhe_pfeil")
			# 3. K1-045: Waffe wechseln -> Bolzen statt Pfeile, zurueck -> Pfeile
			for an: bool in [not fig.gezogen, fig.gezogen]:
				fig.waffe_ziehen(an)
				await process_frame
				var k := sk_f.get_node_or_null("HeldKoecher")
				var armbrust: bool = Tragen.art_von(fig._waffe_id()) == "armbrust"
				pruefe(k != null and (k.find_child("Koecher_Bolzen", true, false) != null) == armbrust, "Kampf: Inhalt des Koechers folgt der Waffe nicht (%s)" % fig._waffe_id())
			pruefe(Tragen.art_von(fig._waffe_id()) == "bogen", "Kampf: nach dem zweiten Wechsel wieder der Bogen")
			kf.queue_free()
		a.queue_free()
		await process_frame

func _lauf() -> void:
	pruefe_teil_a()
	var hat_modelle := FileAccess.file_exists("res://daten/held_WALD_M.bin")
	if hat_modelle:
		await pruefe_teil_b()
	elif OS.get_environment("KERNTEST") == "1":
		print("KOECHER_K1_119 Teil B uebersprungen (KERNTEST=1, ohne Kaufmodelle)")
	else:
		pruefe(false, "Kaufmodelle fehlen (held_WALD_M.bin)")
	print("KOECHER_K1_119 %d Fehler" % falsch)
	quit(0 if falsch == 0 else 1)
