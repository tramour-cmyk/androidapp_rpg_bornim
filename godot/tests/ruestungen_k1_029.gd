extends SceneTree
# K1-029 (Chef Daumen 454514407, 30.12.): die 4 neuen Ruestungen im Kleiderschrank (M+W):
#   chain_shirt    -> KETTE           (neutrales Kettenhemd; Wachsoldat behaelt sein Start-Kettenhemd mit Wappenrock via eigen)
#   chain_mail     -> KETTE_SCHWER    (schwerer Kettenpanzer, auch am Wachsoldaten aus dem Schrank)
#   scale_mail     -> SCHUPPE         (Schuppenpanzer, auch am Wachsoldaten aus dem Schrank)
#   chain_leggings -> KETTENBEINLINGE (Beinlinge aus RANGER_LEGS_F2 + Eigenbau-Kettengeflecht, Statur-Targets erhalten)
#
# Teil A (laeuft immer, auch in logik.txt ohne Kaufmodelle): prueft Katalog-Zuordnung & HeldFigur.kleide()-Logik mit Attrappen.
# Teil B (sperrend, sobald res://daten/schrank_M_KETTE.bin existiert, also immer im CI-Bau): prueft alle 8 Schrankdateien,
# held-klassen.json (schrank + WACHE eigen), echte Skelett-Bindung (< 1 mm Abweichung, 0 fehlende Knochen), Statur-Targets
# auf KETTENBEINLINGE und Leib-Deckung an Mann & Frau (Wachsoldat + Wanderer).
# Aufruf: godot --headless --path godot -s res://tests/ruestungen_k1_029.gd   -> „RUESTUNGEN_K1_029 0 Fehler“, Ende 0/1

const SOLL := {
	"chain_shirt": ["KETTE"],
	"chain_mail": ["KETTE_SCHWER"],
	"scale_mail": ["SCHUPPE"],
	"chain_leggings": ["KETTENBEINLINGE"],
}

var falsch := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)

func attrappe() -> Node3D:
	var m := Node3D.new()
	for n in ["Kleid_CHEST", "Kleid_LEGS", "Leib_RUMPF", "Leib_BECKEN", "Leib_OBERSCHENKEL"]:
		var mi := MeshInstance3D.new()
		mi.name = n
		m.add_child(mi)
	return m

func sichtbar(m: Node3D, n: String) -> bool:
	return (m.get_node(n) as MeshInstance3D).visible

func netze_map(m: Node3D) -> Dictionary:
	var d := {}
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		d[String(mi.name)] = mi
	return d

func pruefe_teil_a() -> void:
	for id in SOLL:
		var ist := HeldFigur.teil_von(String(id))
		pruefe(ist == SOLL[id], "Katalog %s: teil=%s erwartet=%s" % [id, ist, SOLL[id]])

	var alt := HeldFigur.info
	HeldFigur.info = {
		"trachten": {
			"WACHE_M": {
				"geschlecht": "M",
				"eigen": ["chain_shirt", "boots"],
				"teile": {"CHEST": ["Kleid_CHEST"], "LEGS": ["Kleid_LEGS"]},
				"leib": {"Leib_RUMPF": ["CHEST"], "Leib_BECKEN": ["CHEST", "LEGS"], "Leib_OBERSCHENKEL": ["LEGS"]},
			},
			"BAUER_M": {
				"geschlecht": "M",
				"eigen": ["shirt"],
				"teile": {"CHEST": ["Kleid_CHEST"], "LEGS": ["Kleid_LEGS"]},
				"leib": {"Leib_RUMPF": ["CHEST"], "Leib_BECKEN": ["CHEST", "LEGS"], "Leib_OBERSCHENKEL": ["LEGS"]},
			},
		},
		"schrank": {
			"M": {
				"KETTE": {"platz": "CHEST", "netze": [], "leib": ["Leib_RUMPF", "Leib_BECKEN"]},
				"KETTE_SCHWER": {"platz": "CHEST", "netze": [], "leib": ["Leib_RUMPF", "Leib_BECKEN"]},
				"SCHUPPE": {"platz": "CHEST", "netze": [], "leib": ["Leib_RUMPF", "Leib_BECKEN"]},
				"KETTENBEINLINGE": {"platz": "LEGS", "netze": [], "leib": ["Leib_BECKEN", "Leib_OBERSCHENKEL"]},
			}
		},
	}

	# Wachsoldat: Start-chain_shirt behaelt eigenes Brustteil; chain_mail/scale_mail wechseln auf Schrankteil
	var m := attrappe()
	HeldFigur.kleide(m, {"ausruestung": {"CHEST": {"base": "chain_shirt"}}}, "WACHE_M")
	pruefe(sichtbar(m, "Kleid_CHEST") and not sichtbar(m, "Leib_RUMPF"), "Attrappe WACHE chain_shirt: eigenes Brustteil muss bleiben")
	m.free()
	for id in ["chain_mail", "scale_mail"]:
		m = attrappe()
		HeldFigur.kleide(m, {"ausruestung": {"CHEST": {"base": id}}}, "WACHE_M")
		pruefe(not sichtbar(m, "Kleid_CHEST") and not sichtbar(m, "Leib_RUMPF"), "Attrappe WACHE %s: muss auf Schrank wechseln" % id)
		m.free()
	# Wanderer: alle 3 Brustrüstungen + Kettenbeinlinge wechseln auf Schrank
	for id in ["chain_shirt", "chain_mail", "scale_mail"]:
		m = attrappe()
		HeldFigur.kleide(m, {"ausruestung": {"CHEST": {"base": id}}}, "BAUER_M")
		pruefe(not sichtbar(m, "Kleid_CHEST") and not sichtbar(m, "Leib_RUMPF"), "Attrappe BAUER %s: muss auf Schrank wechseln" % id)
		m.free()
	m = attrappe()
	HeldFigur.kleide(m, {"ausruestung": {"LEGS": {"base": "chain_leggings"}}}, "BAUER_M")
	pruefe(not sichtbar(m, "Kleid_LEGS") and not sichtbar(m, "Leib_OBERSCHENKEL"), "Attrappe BAUER chain_leggings: muss auf Schrank wechseln")
	m.free()

	HeldFigur.info = alt

func pruefe_teil_b() -> void:
	var info := HeldFigur.lade_info()
	pruefe(info.has("schrank"), "held-klassen.json ohne schrank")
	for g in ["M", "W"]:
		var sch: Dictionary = info.get("schrank", {}).get(g, {})
		for kenn in ["KETTE", "KETTE_SCHWER", "SCHUPPE", "KETTENBEINLINGE"]:
			var datei := "res://daten/schrank_%s_%s.bin" % [g, kenn]
			pruefe(FileAccess.file_exists(datei), "Fehlt: %s" % datei)
			pruefe(sch.has(kenn), "held-klassen.json schrank.%s.%s fehlt" % [g, kenn])
			if sch.has(kenn):
				pruefe(Array(sch[kenn].get("netze", [])).size() == 2, "schrank.%s.%s netze != 2" % [g, kenn])

	for tr_name in info.get("trachten", {}):
		var tn := String(tr_name)
		if tn in ["WACHE_M", "WACHE_W"] or tn.ends_with("_WACHE_M") or tn.ends_with("_WACHE_W"):
			var eigen: Array = info["trachten"][tn].get("eigen", [])
			pruefe(eigen.has("chain_shirt"), "%s eigen ohne chain_shirt" % tn)
			pruefe(not eigen.has("chain_mail"), "%s eigen enthaelt noch chain_mail" % tn)
			pruefe(not eigen.has("scale_mail"), "%s eigen enthaelt noch scale_mail" % tn)

	var faelle := [
		["Wanderer", "m", {"CHEST": {"base": "chain_shirt"}, "LEGS": {"base": "boots"}}, ["Teil_KETTE_0", "Teil_KETTE_1"], false],
		["Wanderer", "w", {"CHEST": {"base": "chain_shirt"}, "LEGS": {"base": "boots"}}, ["Teil_KETTE_0", "Teil_KETTE_1"], false],
		["Wachsoldat", "m", {"CHEST": {"base": "chain_shirt"}, "LEGS": {"base": "boots"}}, [], true],
		["Wachsoldat", "w", {"CHEST": {"base": "chain_shirt"}, "LEGS": {"base": "boots"}}, [], true],
		["Wachsoldat", "m", {"CHEST": {"base": "chain_mail"}, "LEGS": {"base": "chain_leggings"}}, ["Teil_KETTE_SCHWER_0", "Teil_KETTE_SCHWER_1", "Teil_KETTENBEINLINGE_0", "Teil_KETTENBEINLINGE_1"], false],
		["Wachsoldat", "w", {"CHEST": {"base": "chain_mail"}, "LEGS": {"base": "chain_leggings"}}, ["Teil_KETTE_SCHWER_0", "Teil_KETTE_SCHWER_1", "Teil_KETTENBEINLINGE_0", "Teil_KETTENBEINLINGE_1"], false],
		["Wachsoldat", "m", {"CHEST": {"base": "scale_mail"}, "LEGS": {"base": "boots"}}, ["Teil_SCHUPPE_0", "Teil_SCHUPPE_1"], false],
		["Wachsoldat", "w", {"CHEST": {"base": "scale_mail"}, "LEGS": {"base": "boots"}}, ["Teil_SCHUPPE_0", "Teil_SCHUPPE_1"], false],
	]
	for fall in faelle:
		var h: String = fall[0]
		var g: String = fall[1]
		var aus: Dictionary = fall[2]
		var erw_teile: Array = fall[3]
		var erw_eigen_chest: bool = fall[4]
		var wo := "%s %s %s" % [h, g, String(aus["CHEST"]["base"])]
		var m := HeldFigur.baue({"herkunft": h, "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": aus}, [])
		if m == null:
			pruefe(false, "%s: HeldFigur.baue lieferte null" % wo)
			continue
		var n := netze_map(m)
		var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		if n.has("Kleid_CHEST"):
			pruefe((n["Kleid_CHEST"] as MeshInstance3D).visible == erw_eigen_chest, "%s: Kleid_CHEST visible=%s erwartet=%s" % [wo, (n["Kleid_CHEST"] as MeshInstance3D).visible, erw_eigen_chest])
		for tn in erw_teile:
			pruefe(n.has(tn) and (n[tn] as MeshInstance3D).visible, "%s: %s fehlt/unsichtbar" % [wo, tn])
			if not n.has(tn):
				continue
			var mi := n[tn] as MeshInstance3D
			pruefe(mi.get_parent() == sk and mi.skin != null, "%s: %s nicht am Skeleton3D" % [wo, tn])
			var fehlt_k := 0
			var max_abw := 0.0
			for i in mi.skin.get_bind_count():
				var bi := sk.find_bone(String(mi.skin.get_bind_name(i)))
				if bi < 0:
					fehlt_k += 1
					continue
				var d := (mi.skin.get_bind_pose(i) * sk.get_bone_global_rest(bi)).origin.length()
				max_abw = maxf(max_abw, d)
			pruefe(fehlt_k == 0, "%s: %s %d fehlende Knochen" % [wo, tn, fehlt_k])
			pruefe(max_abw < 0.001, "%s: %s Bind-Abweichung %.4f m" % [wo, tn, max_abw])
			if tn == "Teil_KETTENBEINLINGE_1" and mi.mesh is ArrayMesh:
				var bs := []
				for j in (mi.mesh as ArrayMesh).get_blend_shape_count():
					bs.append(String((mi.mesh as ArrayMesh).get_blend_shape_name(j)))
				pruefe(bs.has("statur_schlank") and bs.has("statur_kraeftig"), "%s: %s ohne statur-Targets (%s)" % [wo, tn, bs])
		for lo in ["Leib_RUMPF", "Leib_BECKEN"]:
			if n.has(lo):
				pruefe(not (n[lo] as MeshInstance3D).visible, "%s: %s noch sichtbar" % [wo, lo])
		m.free()

func _init() -> void:
	Umhang.aus_probe = true
	pruefe_teil_a()
	if FileAccess.file_exists("res://daten/schrank_M_KETTE.bin"):
		pruefe_teil_b()
	print("RUESTUNGEN_K1_029 %d Fehler" % falsch)
	quit(1 if falsch > 0 else 0)
