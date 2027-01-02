extends SceneTree
# K1-148 (Chef 02.01., 15:49: „wenn er gefallen ist, liegt keine Blutlache in der Höhle“): nach dem Sieg über Grak, Krogg und Grimmzahn
# (Kampf aus der Geschichte, spiel.gd _szenenkampf) liegt die Lache, wo der Gegner auf der Karte stand; keine, wenn einer von beiden
# flieht oder der Held fällt. Der Kampf selbst ist ersetzt (ENDE), alles danach ist das Spiel. Maßgeblich: Zeile K1_148_LACHE.

const BOSSE := [["cave", "grak", "hobgoblin_captain", Geschichte.GRAK_DEFEATED, Vector2i(10, 5)],
	["cave", "krogg", "bugbear", Geschichte.KROGG_DEFEATED, Vector2i(16, 11)],
	["deep_forest", "grimfang", "dire_wolf", Geschichte.GRIMFANG_DEFEATED, Vector2i(22, 6)]]
const ERSATZ := """extends "res://skripte/spiel.gd"
var ende_probe := ""
func kampf_im_wald(_z: Vector2i, _g := "RUDEL", _p: Array = [], _e := "", _n := 0, _s := false, _b := -1) -> String:
	await get_tree().process_frame
	return ende_probe
"""
var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func lachen(spiel) -> Array:
	return spiel.wetter.spuren.marks.filter(func(m) -> bool: return m.kind == Wetter.Spuren.BLOOD)

# Anteil der Lache (Kreis 30 cm) über den Bodennetzen der Höhle (hoehle.py Grund_*), der Boden ist dort bis 3 cm uneben; 0 ohne Boden
func frei_ueber_boden(spiel, mitte: Vector3) -> float:
	var da := 0; var frei := 0
	for g: MeshInstance3D in spiel.gebiet.find_children("Grund_*", "MeshInstance3D", true, false):
		var bb := g.global_transform * g.get_aabb()
		if not bb.grow(0.5).has_point(mitte): continue
		var netz := g.mesh.generate_triangle_mesh()
		var inv := g.global_transform.affine_inverse()
		for x in range(-6, 7):
			for z in range(-6, 7):
				if x * x + z * z > 36: continue
				var p := mitte + Vector3(x * 0.05, 0.3, z * 0.05)
				var t := netz.intersect_segment(inv * p, inv * (p + Vector3.DOWN * 0.6))
				if t.is_empty(): continue
				da += 1
				if (g.global_transform * (t["position"] as Vector3)).y < mitte.y: frei += 1
	return float(frei) / da if da else 0.0

func _lauf() -> void:
	if not BOSSE.all(func(b: Array) -> bool: return Streuner.da(String(b[2]))):
		print("K1_148_LACHE ohne Daten (Modelle der Hauptgegner), 0 Fehler")
		quit(0); return
	var spiel = load("res://spiel.tscn").instantiate()
	var s := GDScript.new()
	s.source_code = ERSATZ
	pruefe(s.reload() == OK, "Ersatz für den Kampf")
	spiel.set_script(s)
	root.add_child(spiel)
	for i in 5: await process_frame
	Bedienung.lade()
	var blut_vorher := Bedienung.blut
	Bedienung.blut = 1
	for b: Array in BOSSE:
		for ende: String in ["LOST", "FLED", "ENEMY_FLED", "WON"]:
			spiel.zustand.flaggen.erase(b[3])
			spiel.betrete(String(b[0]), b[4], "UP")
			if spiel.herde: spiel.herde.aus = true
			for i in 5: await process_frame
			var l: Leute = null
			for x in spiel.leute.get_children():
				if x is Leute and not x.is_queued_for_deletion() and String(x.daten.get("id", "")) == String(b[1]): l = x
			if l == null or not l.visible: pruefe(false, "%s steht auf der Karte" % b[1]); continue
			var ort := l.global_position
			spiel.wetter.spuren.marks.clear()
			spiel.ende_probe = ende
			await spiel._szenenkampf(String(b[2]), String(b[3]))
			for i in 5: await process_frame
			var da := lachen(spiel)
			if ende != "WON":
				pruefe(da.is_empty(), "%s %s: keine Lache" % [b[1], ende]); continue
			pruefe(not l.visible and da.size() == 1, "%s besiegt: fort, eine Lache (%d)" % [b[1], da.size()])
			if da.size() != 1: continue
			var m = da[0]
			var weg := Vector2(float(m.x) * Karte.TS - ort.x, float(m.y) * Karte.TS - ort.z).length()
			pruefe(m.map == b[0] and weg < 0.01, "%s: Lache, wo er stand (%.2f m daneben)" % [b[1], weg])
			var bl: MultiMeshInstance3D = spiel.wetter.blutlachen
			var mitte := ort + Vector3.UP * (spiel.wetter._ueber_boden(true, Wetter.daten()["spuren"]) as float)
			pruefe(bl != null and bl.visible and bl.multimesh.instance_count == 1 and is_equal_approx(float(spiel.wetter._hoehe[m]), ort.y), "%s: gezeichnet, auf seinem Boden" % b[1])
			if spiel.karte.id == "cave":
				var frei := frei_ueber_boden(spiel, mitte)
				pruefe(frei > 0.7, "%s: die Lache liegt über dem unebenen Höhlenboden (%.0f %% frei)" % [b[1], frei * 100.0])
	# „Blut: Aus“ (Bedienung.blut 0, menue.gd): auch die liegende Lache verschwindet; Dezent und Deutlich zeigen sie wieder
	for stufe: int in [0, 1, 2]:
		Bedienung.blut = stufe
		spiel.wetter._marken_zeichnen(Time.get_ticks_msec())
		var mi: MultiMeshInstance3D = spiel.wetter.blutlachen
		pruefe(mi != null and mi.visible == (stufe > 0), "Blut-Einstellung %d: liegende Lache %s" % [stufe, "zu sehen" if stufe > 0 else "fort"])
	Bedienung.blut = blut_vorher
	print("K1_148_LACHE %s, %d Fehler" % ["gut" if fehler == 0 else "FALSCH", fehler])
	spiel.queue_free()
	await process_frame
	quit(1 if fehler else 0)
