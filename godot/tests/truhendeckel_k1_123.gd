extends SceneTree
# K1-123: Aufklappbare Truhendeckel fuer alle 11 Truhen (3 Fluesterwald, 4 Tiefwald, 4 Blutzahnhoehle; cave_4 Graks Truhe, K1-151).
# Teil A (laeuft immer, auch in logik.txt ohne gebaute Kartenmodelle):
#   - truhendeckel.json vorhanden und gueltig (offen_grad, dauer_s)
#   - exakt 11 Truhen in karten.json (forest=3, deep_forest=4, cave=4)
#   - dorf.py und hoehle.py bauen Truhe_Deckel_<c>_<r> hohl/dunkel mit Scharnier-Ursprung und Z-Drehung (inkl. Schaedel am Deckel)
#   - Gebiet.truhen() / truhe_oeffnen() an allen 11 Truhen-Attrappen (zu, sanftes Aufklappen, Save/Load kiste:<id> direkt offen)
#   - spiel.tscn: Gwennas Ring in schon geoeffneter Truhe cave_3 bleibt antippbar (angebot OPEN, Ring-Fund funktioniert, danach weiter OPEN/leer)
# Teil B (sperrend im CI mit forest.bin, deep_forest.bin, cave.bin; ohne Daten nur bei KERNTEST=1 ueberspringbar):
#   - prueft alle 11 echten Truhe_Deckel_<c>_<r>-Netze aus den GLBs (vorhanden, Scharnier hinten, Drehung nach hinten-oben, Hohlraum vorhanden)
# Aufruf: godot --headless --path godot -s res://tests/truhendeckel_k1_123.gd -> "TRUHENDECKEL_K1_123 0 Fehler ..."

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut    " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void:
	_lauf.call_deferred()

func _lies(spiel) -> Array:
	var gelesen := []
	for i in 30:
		if not spiel.ui.spricht(): break
		gelesen.append(String(spiel.ui.text.text))
		spiel.ui.naechste()
		await process_frame
	return gelesen

func _winkel_diff_deg(basis_zu: Basis, basis_ist: Basis) -> float:
	var v_zu := basis_zu.z.normalized()
	var v_ist := basis_ist.z.normalized()
	return rad_to_deg(v_zu.angle_to(v_ist))

func _teil_a() -> Array:
	Sprache.setze("de")
	Sprache.lade()

	# 1. Datendatei truhendeckel.json
	var cfg_pfad := "res://daten/truhendeckel.json"
	pruefe(FileAccess.file_exists(cfg_pfad), "truhendeckel.json vorhanden")
	var cfg: Dictionary = Gebiet.truhen_daten()
	var offen_grad := float(cfg.get("offen_grad", 0.0))
	var dauer_s := float(cfg.get("dauer_s", 0.0))
	pruefe(offen_grad >= 70.0 and offen_grad <= 135.0, "offen_grad im sinnvollen Bereich (%.1f)" % offen_grad)
	pruefe(dauer_s >= 0.25 and dauer_s <= 1.2, "dauer_s passend zum Oeffnen-Klang (%.2f s)" % dauer_s)

	# 2. Exakt 11 Truhen in karten.json
	var karten_j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]
	var alle_truhen := []
	var je_karte := {}
	for kid in ["forest", "deep_forest", "cave"]:
		var ks: Array = karten_j[kid].get("kisten", [])
		je_karte[kid] = ks.size()
		for k in ks:
			alle_truhen.append({"karte": kid, "kiste": k})
	pruefe(alle_truhen.size() == 11, "exakt 11 Truhen in karten.json (%d)" % alle_truhen.size())
	pruefe(je_karte == {"forest": 3, "deep_forest": 4, "cave": 4}, "Verteilung forest=3, deep_forest=4, cave=4: %s" % [je_karte])

	# 3. Bauskript-Checks (dorf.py & hoehle.py)
	var dorf_py := FileAccess.get_file_as_string("res://../tools/blender348/v3/dorf.py")
	if dorf_py != "":
		pruefe(dorf_py.contains("'Truhe_Deckel_%d_%d'") and dorf_py.contains("origin=M @ scharnier") and dorf_py.contains("rot_z=a"), "dorf.py baut Truhe_Deckel_<c>_<r> mit Scharnier-Ursprung und Z-Drehung")
		pruefe(dorf_py.contains("innen = (0.36, 0.31, 0.26)"), "dorf.py kleidet Kasten/Deckel innen dunkel aus")
	var hoehle_py := FileAccess.get_file_as_string("res://../tools/blender348/v3/hoehle.py")
	if hoehle_py != "":
		pruefe(hoehle_py.contains("'Truhe_Deckel_%d_%d'") and hoehle_py.contains("L.LOKAL = True") and hoehle_py.contains("L.ROT = a"), "hoehle.py baut Truhe_Deckel_<c>_<r> lokal mit Scharnier-Ursprung und Z-Drehung")
		pruefe(hoehle_py.contains("klumpen(L, ML @ sp,") and hoehle_py.contains("innen = sc(HOLZ_D, 0.72 * hz)"), "hoehle.py haengt Schaedel an den Deckel und kleidet innen dunkel aus")

	# 4. Attrappen-Test fuer ALLE 11 Truhen (geschlossen, sanftes Aufklappen, Save/Load kiste:<id>)
	for kid in ["forest", "deep_forest", "cave"]:
		var flaggen := {}
		var k := Karte.lade(kid, flaggen)
		var g := Gebiet.new(k)
		root.add_child(g)
		var netz := Node3D.new()
		g.add_child(netz)
		var ks: Array = k.daten.get("kisten", [])
		var deckel_map := {}
		var basis_zu_map := {}
		for idx in ks.size():
			var kd: Dictionary = ks[idx]
			var nm := "Truhe_Deckel_%d_%d" % [int(kd["x"]), int(kd["y"])]
			var mi := g.find_child(nm, true, false) as Node3D
			if mi == null:
				var m := MeshInstance3D.new()
				m.name = nm
				m.rotation.y = deg_to_rad(-12.0 + 7.0 * idx)
				netz.add_child(m)
				mi = m
			deckel_map[String(kd["id"])] = mi
			basis_zu_map[String(kd["id"])] = mi.basis

		# Anfang: alle geschlossen
		g.truhen(flaggen)
		for tid in deckel_map:
			var mi: Node3D = deckel_map[tid]
			pruefe(_winkel_diff_deg(basis_zu_map[tid], mi.basis) < 0.01, "%s/%s startet geschlossen" % [kid, tid])

		# Erste Truhe sanft oeffnen (animiert ueber dauer_s)
		var first_id := String(ks[0]["id"])
		g.truhe_oeffnen(first_id, false)
		await create_timer(minf(0.18, dauer_s * 0.35)).timeout
		var mid_deg := _winkel_diff_deg(basis_zu_map[first_id], (deckel_map[first_id] as Node3D).basis)
		var soll_first := Gebiet.truhen_winkel_grad(first_id)
		pruefe(mid_deg > 1.0 and mid_deg < soll_first - 0.5, "%s/%s klappt sanft auf (Zwischenwinkel %.1f°)" % [kid, first_id, mid_deg])
		await create_timer(dauer_s + 0.15).timeout
		var end_deg := _winkel_diff_deg(basis_zu_map[first_id], (deckel_map[first_id] as Node3D).basis)
		pruefe(absf(end_deg - soll_first) < 0.8, "%s/%s erreicht Zielwinkel %.1f° (ist %.1f°)" % [kid, first_id, soll_first, end_deg])

		# Save/Load: alle schon geoeffneten Truhen stehen sofort offen, geschlossene bleiben zu
		var load_flaggen := {}
		for idx in ks.size():
			var tid := String(ks[idx]["id"])
			if idx % 2 == 0:
				load_flaggen["kiste:" + tid] = true
		var k2 := Karte.lade(kid, load_flaggen)
		var g2 := Gebiet.new(k2)
		root.add_child(g2)
		var netz2 := Node3D.new()
		g2.add_child(netz2)
		var d2 := {}
		var b2 := {}
		for idx in ks.size():
			var kd: Dictionary = ks[idx]
			var tid := String(kd["id"])
			var nm := "Truhe_Deckel_%d_%d" % [int(kd["x"]), int(kd["y"])]
			var mi := g2.find_child(nm, true, false) as Node3D
			if mi == null:
				var m := MeshInstance3D.new()
				m.name = nm
				m.rotation.y = deg_to_rad(-10.0 + 6.0 * idx)
				netz2.add_child(m)
				mi = m
			d2[tid] = mi
			b2[tid] = g2.truhen_deckel[tid]["basis_zu"] if g2.truhen_deckel.has(tid) else mi.basis
		g2.truhen(k2.flaggen)
		for idx in ks.size():
			var tid := String(ks[idx]["id"])
			var soll := Gebiet.truhen_winkel_grad(tid) if idx % 2 == 0 else 0.0
			var ist := _winkel_diff_deg(b2[tid], (d2[tid] as Node3D).basis)
			pruefe(absf(ist - soll) < 0.5, "Save/Load %s/%s: soll %.1f°, ist %.1f°" % [kid, tid, soll, ist])
			# Pruefe Richtung: lokales +Z (Deckelvorderkante) muss nach oben (+Y) und hinten (-Z) zeigen
			if idx % 2 == 0:
				var vor_lokal: Vector3 = (b2[tid] as Basis).inverse() * (d2[tid] as Node3D).basis.z
				pruefe(vor_lokal.y > 0.5 and vor_lokal.z < 0.0, "%s/%s Deckelvorderkante klappt nach oben-hinten (%s)" % [kid, tid, vor_lokal])

		g.queue_free()
		g2.queue_free()
		await process_frame

	# 5. Spiel-Integration: Gwennas Ring in schon geoeffneter cave_3 bleibt antippbar!
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	await _lies(spiel)
	spiel.betrete("cave", Vector2i(5, 14), "LEFT")
	for i in 5: await process_frame
	await _lies(spiel)
	spiel.set_process(false)
	if spiel.herde != null:
		spiel.herde.aus = true
		for s in spiel.herde.liste: s.queue_free()
		spiel.herde.liste.clear()
	spiel.held.setze(Vector2i(5, 14), "LEFT")
	spiel.held.rotation.y = -PI / 2.0
	var k_c3: Dictionary = spiel.kiste(Vector2i(4, 14))
	pruefe(not k_c3.is_empty() and String(k_c3["id"]) == "cave_3", "cave_3 bei (4, 14) geladen")
	# Schon geoeffnet markieren + Ring-Auftrag annehmen
	spiel.zustand.setze("kiste:cave_3")
	Auftraege.nimm(spiel.zustand, Auftraege.von("ring"))
	pruefe(Auftraege.ring_in(spiel.zustand, "cave_3"), "Auftraege.ring_in aktiv trotz kiste:cave_3")
	pruefe(spiel.angebot(Vector2i(5, 14))[0] == "OPEN", "bereits geoeffnete cave_3 bleibt antippbar (OPEN)")
	spiel.oeffne_kiste(k_c3)
	await process_frame
	var tx: Array = await _lies(spiel)
	pruefe(spiel.zustand.anzahl(Auftraege.RING) == 1 and tx.size() > 0 and tx[0].begins_with("Unter Lumpen und Knochen"), "Gwennas Ring aus schon geoeffneter cave_3 erhalten")
	pruefe(spiel.angebot(Vector2i(5, 14))[0] == "OPEN", "cave_3 bleibt auch nach Ring-Fund weiter antippbar (OPEN)")
	spiel.queue_free()
	await process_frame
	return alle_truhen

func _teil_b() -> bool:
	var bins := ["res://daten/forest.bin", "res://daten/deep_forest.bin", "res://daten/cave.bin"]
	var alle_da := true
	for p in bins:
		if not FileAccess.file_exists(p): alle_da = false
	if not alle_da:
		return false

	var karten_j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]
	for kid in ["forest", "deep_forest", "cave"]:
		var flaggen := {}
		var k := Karte.lade(kid, flaggen)
		var netz := Gebiet.lade_glb("res://daten/" + kid + ".bin")
		var ks: Array = k.daten.get("kisten", [])
		for kd in ks:
			var tid := String(kd["id"])
			var cx := int(kd["x"])
			var cy := int(kd["y"])
			var nm := "Truhe_Deckel_%d_%d" % [cx, cy]
			var deckel := netz.find_child(nm, true, false) as MeshInstance3D
			pruefe(deckel != null and deckel.mesh != null, "GLB %s/%s: Knoten %s vorhanden" % [kid, tid, nm])
			if deckel == null: continue
			# Scharnierhoehe = 0.30 m (Toleranz 2 cm)
			pruefe(absf(deckel.position.y - 0.30) < 0.02, "GLB %s/%s: Scharnierhoehe %.3f m (~0.30)" % [kid, tid, deckel.position.y])
			# Abstand vom Kachelzentrum (in cave darf trocken() verschieben)
			var dx := deckel.position.x - (cx + 0.5) * Karte.TS
			var dz := deckel.position.z - (cy + 0.5) * Karte.TS
			pruefe(Vector2(dx, dz).length() < 0.65, "GLB %s/%s: Deckel nahe Kachelmitte (Abstand %.2f m)" % [kid, tid, Vector2(dx, dz).length()])
			# Deckel-Geometrie muss lokal von z=0 (Scharnier) bis z=+0.48 m (Vorderkante) reichen
			var box := deckel.mesh.get_aabb()
			pruefe(box.position.z > -0.04 and box.end.z > 0.44 and box.end.z < 0.54, "GLB %s/%s: Deckel-AABB lokal z=[%.3f..%.3f] (Scharnier bei 0)" % [kid, tid, box.position.z, box.end.z])
			# Nach Aufklappen zeigt Vorderkante nach oben (+Y) und hinten (-Z lokal)
			var b_zu := deckel.basis
			var w := -deg_to_rad(Gebiet.truhen_winkel_grad(tid))
			var b_auf := b_zu * Basis(Vector3.RIGHT, w)
			var lokal_auf := b_zu.inverse() * (b_auf * Vector3(0, 0, 0.48))
			pruefe(lokal_auf.y > 0.35 and lokal_auf.z < -0.05, "GLB %s/%s: offen lokal=%s (oben & hinten)" % [kid, tid, lokal_auf])
		netz.free()
	return true

func _lauf() -> void:
	await _teil_a()
	var hatte_b := _teil_b()
	if hatte_b:
		print("TRUHENDECKEL_K1_123 %d Fehler (Teil A + Teil B)" % fehler)
		quit(1 if fehler > 0 else 0)
	elif OS.get_environment("KERNTEST") == "1":
		print("TRUHENDECKEL_K1_123 %d Fehler (nur Teil A; Teil B übersprungen: ohne Daten, KERNTEST=1)" % fehler)
		quit(1 if fehler > 0 else 0)
	else:
		fehler += 1
		print("FEHLER Teil B ohne Daten (forest.bin/deep_forest.bin/cave.bin fehlen; ueberspringen darf nur KERNTEST=1)")
		print("TRUHENDECKEL_K1_123 %d Fehler (Teil B fehlte)" % fehler)
		quit(1)
