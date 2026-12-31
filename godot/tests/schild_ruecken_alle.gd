extends "res://tests/drehteller_499.gd"
# Xanthippe (Chef 11.12., 08:22, Build 318, Ausrüstung: „schwebt das Schild doch wieder deutlich in der Luft und nicht direkt am
# Rücken“): Rückenschild im Drehteller für jedes Volk, beide Geschlechter, jede Herkunft, beide Schilde. Gemessen in „Stehen“ wie
# gezeichnet: Anlage = kleinste Entfernung einer Schildecke zu Körper oder Kleidung (liegt der Schild irgendwo an?), dazu Spalt an
# Unter- und Oberkante wie drehteller_499. Ausgabe je Fall eine Zeile; SCHILD_ALLE=kurz nur Mensch.

const HERKUENFTE := ["Wachsoldat", "Klosterschüler", "Herumtreiber", "Zauberlehrling", "Wanderer"]
const VOELKER := ["Mensch", "Elf", "Zwerg", "Hügelvolk", "Orkblütiger"]
const SCHILDE := ["round_shield", "shield", "tower_shield"]

func _lauf() -> void:
	Sprache.lade()
	for v in VOELKER:
		for g in ["m", "w"]:
			for k in HERKUENFTE:
				for s in SCHILDE: await fall(v, g, k, s)
	print("SCHILDALLE fertig")
	quit(0)

func fall(v: String, g: String, k: String, s: String) -> void:
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Thora", v, k, z.neue_uid)
	var w := HeldFigur.wahl(hw, z)
	w["aussehen"] = HeldFigur.vorgabe(k, g, HeldFigur.volk_modell(v))
	var aus: Dictionary = (w.get("ausruestung", {}) as Dictionary).duplicate(true)
	aus["OFF_HAND"] = {"base": s, "uid": 999001}
	w["ausruestung"] = aus
	var dt := Drehteller.new(w, 1.6)
	root.add_child(dt)
	for i in 12: await process_frame
	var modell: Node3D = dt.teller.get_child(0) if dt.teller and dt.teller.get_child_count() > 0 else null
	if modell == null: print("%s %s %s %s: kein Held" % [v, g, k, s]); dt.queue_free(); return
	var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
	var rs := sk.find_children("RueckenSchild*", "", false, false)
	if rs.is_empty(): print("%s %s %s %s: kein Rückenschild" % [v, g, k, s]); dt.queue_free(); return
	var ms := modell.global_basis.get_scale().y
	for mi in (rs[0] as Node).find_children("*", "MeshInstance3D", true, false):
		var gt := (mi as MeshInstance3D).global_transform
		var pts: Array[Vector3] = []
		var me := (mi as MeshInstance3D).mesh
		for si in me.get_surface_count():
			for p in me.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]: pts.append(gt * p)
		var y0 := INF; var y1 := -INF
		for p in pts: y0 = minf(y0, p.y); y1 = maxf(y1, p.y)
		var anlage := INF
		for i in range(0, pts.size(), maxi(1, pts.size() / 60)): anlage = minf(anlage, koerper_abstand(modell, pts[i]))
		var band := func(unten: bool) -> float:
			var sel := pts.filter(func(p): return p.y < y0 + 0.05 if unten else p.y > y1 - 0.05)
			var best := INF
			for i in range(0, sel.size(), maxi(1, sel.size() / 8)): best = minf(best, koerper_abstand(modell, sel[i]))
			return best
		print("%s %s %s %s: Anlage %.1f cm, unten %.1f cm, oben %.1f cm (im Teller, Maßstab %.2f)" % [v, g, k, s,
			anlage * 100 / ms, float(band.call(true)) * 100 / ms, float(band.call(false)) * 100 / ms, ms])
	dt.queue_free()
	for i in 2: await process_frame
