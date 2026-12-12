# Dora 13.12. (Probe Umhang mit Armschlitzen, sokrates/dora-auftrag.md; kein Test, Ende immer 0): wo stechen Ärmel und Arm durch den
# Umhang? Misst wie passform_mess.gd (alle Bewegungen, Bilder je Bewegung) und zählt je Ecke des Umhangs, wie oft ein Dreieck an ihr
# getroffen wird, und je Ecke darunter (Ärmel, Kleid, Arm), wie oft sie durchsticht. Ausgabe JSON (--aus=Pfad) mit Ruhelage der Ecken
# (Godot-Achsen, Raum des Skeletts) und Zahl; daraus schneidet der Bau die Schlitze (tools/blender348/v3/umhang_schlitz.py).
# Run: godot --headless --path godot -s res://tests/schlitz_mess.gd -- --volk=HUMAN --g=m --statur=normal --herkunft=Wanderer
#   --stuecke=hood,chain_mail,cloak --aus=/pfad/schlitz.json
extends "res://tests/passform_mess.gd"

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("SCHLITZ ohne Kauf")
		quit(0)
		return
	var volk := _arg("volk", "HUMAN"); var g := _arg("g", "m"); var st := _arg("statur", "normal")
	var herkunft := _arg("herkunft", "Wanderer")
	var stuecke := _arg("stuecke", "hood,chain_mail,cloak").split(",")
	bilder = int(_arg("bilder", "8"))
	var platz := {"hood": "HEAD", "chain_mail": "CHEST", "cloak": "CLOAK", "shield": "OFF_HAND"}
	var hw := BrsHeld.fuer_spiel("Test", String(HeldFigur.VOLK_MODELL.find_key(volk)), herkunft)
	var aus: Dictionary = hw.ausruestung.duplicate()
	for s in stuecke:
		if s == "": continue
		aus[String(platz.get(s, "MAIN_HAND"))] = {"base": s}
	var m := HeldFigur.baue({"herkunft": herkunft, "volk": volk, "aussehen": {"geschlecht": g, "statur": st}, "ausruestung": aus}, [])
	root.add_child(m)
	await process_frame
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	var netz := _sammle(sk)
	netz_lage = netz["lage"]
	var rest := []
	for i in sk.get_bone_count(): rest.append(sk.get_bone_global_rest(i))
	var l0 := _haut(netz, rest)
	var V0: PackedVector3Array = l0[0]; var N0: PackedVector3Array = l0[1]
	var gitter0 := _gitter(V0, netz["tri"])
	var umhang := {}
	for li in netz["lname"].size():
		var ln := String(netz["lname"][li]).to_upper()
		if "CLOAK" in ln or "UMHANG" in ln: umhang[li] = true
	var deckt := {}
	for i in V0.size():
		if umhang.has(netz["lage"][i]): continue
		var h := _strahl(V0, netz, gitter0, V0[i] + N0[i] * 0.001, N0[i], WEIT, netz["lage"][i], false)
		if h[0] >= 0 and umhang.has(h[1]): deckt[i] = h[1]
	print("SCHLITZ %s %s %s %s: %d Ecken, %d unter dem Umhang" % [volk, g, st, herkunft, V0.size(), deckt.size()])
	sk.skeleton_updated.connect(_nach_update.bind(sk))
	var haltung: Node = null
	for c in sk.get_children():
		if c is HeldFigur.Haltung: haltung = c
	ap.speed_scale = 0.0
	var tri: PackedInt32Array = netz["tri"]
	var treff := {}   # Ecke des Umhangs -> Zahl
	var stich := {}   # Ecke darunter -> Zahl
	var n_bilder := 0
	var bew := []
	for b in ap.get_animation_list():
		if b != "RESET": bew.append(String(b))
	bew.sort()
	for bn in bew:
		var an := ap.get_animation(bn)
		for b in bilder:
			ap.play(bn, 0.0)
			ap.seek(an.length * float(b) / float(bilder), true)
			if haltung:
				haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
			_posen = []
			_warte = true
			await process_frame
			await process_frame
			if _posen.is_empty(): continue
			n_bilder += 1
			var lage := _haut(netz, _posen)
			var V: PackedVector3Array = lage[0]; var N: PackedVector3Array = lage[1]
			var gitter := _gitter(V, tri)
			var rand := _rand_gitter(V, netz["rand"])
			for i in deckt:
				var l: int = deckt[i]
				var h := _strahl(V, netz, gitter, V[i] - N[i] * 0.001, -N[i], TIEF_WEIT, l, true)
				if h[0] < 0 or h[2] < DURCH_MIN or _nah_rand(rand, V, h[3], l): continue
				stich[i] = int(stich.get(i, 0)) + 1
				for q in 3:
					var c: int = tri[int(h[0]) + q]
					treff[c] = int(treff.get(c, 0)) + 1
	var j := {"volk": volk, "g": g, "statur": st, "herkunft": herkunft, "bilder": n_bilder, "umhang": [], "darunter": []}
	for c in treff: j["umhang"].append([snappedf(V0[c].x, 0.0001), snappedf(V0[c].y, 0.0001), snappedf(V0[c].z, 0.0001), treff[c], String(netz["lname"][netz["lage"][c]])])
	for i in stich: j["darunter"].append([snappedf(V0[i].x, 0.0001), snappedf(V0[i].y, 0.0001), snappedf(V0[i].z, 0.0001), stich[i], String(netz["lname"][netz["lage"][i]])])
	var p := _arg("aus", "user://schlitz.json")
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(JSON.stringify(j))
	f.close()
	print("SCHLITZ fertig: %d Bilder, %d Umhangecken getroffen, %d Ecken stechen durch -> %s" % [n_bilder, treff.size(), stich.size(), p])
	quit(0)
