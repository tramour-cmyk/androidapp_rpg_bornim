extends SceneTree
# K1-032 (Chef Daumen 454514413, 30.12.): die angenommene Lederkappe im Kleiderschrank (M+W):
#   leather_cap -> LEATHER_CAP (Eigenbau-Lederkappe, 65 Knochen, 100 % matt)
#   hood        -> RANGER_HOOD (unveraendert)
#
# Teil A (laeuft immer, auch in logik.txt ohne Kaufmodelle): prueft Katalog-Zuordnung & HeldFigur.kleide()-Logik mit Attrappen.
# Teil B (sperrend im CI mit schrank_M/W_LEATHER_CAP.bin; ohne Modelle nur bei KERNTEST=1 ueberspringbar):
#   prueft beide Schrankdateien, held-klassen.json (LEATHER_CAP + unveraendertes RANGER_HOOD + WALD eigen ohne leather_cap),
#   echte Skelett-Bindung (< 1 mm Abweichung, 0 fehlende Knochen) an allen 5 Voelkern (M+W) sowie hood am Jaegerkind.
# Aufruf: godot --headless --path godot -s res://tests/lederkappe_k1_032.gd -> "LEDERKAPPE_K1_032 0 Fehler", Ende 0/1

const SOLL := {
	"leather_cap": ["LEATHER_CAP"],
	"hood": ["RANGER_HOOD"],
}

var falsch := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)

func attrappe() -> Node3D:
	var m := Node3D.new()
	for n in ["Male_Ranger_Head_Hood", "Kleid_CHEST", "Kleid_LEGS", "Leib_RUMPF"]:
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
			"WALD_M": {
				"geschlecht": "M",
				"eigen": ["hood", "leather", "gloves", "boots"],
				"teile": {"HEAD": ["Male_Ranger_Head_Hood"], "CHEST": ["Kleid_CHEST"], "LEGS": ["Kleid_LEGS"]},
				"leib": {"Leib_RUMPF": ["CHEST"]},
			},
			"WACHE_M": {
				"geschlecht": "M",
				"eigen": ["chain_shirt", "boots"],
				"teile": {"CHEST": ["Kleid_CHEST"], "LEGS": ["Kleid_LEGS"]},
				"leib": {"Leib_RUMPF": ["CHEST"]},
			},
		},
		"schrank": {
			"M": {
				"RANGER_HOOD": {"platz": "HEAD", "netze": [], "leib": []},
				"LEATHER_CAP": {"platz": "HEAD", "netze": [], "leib": []},
			}
		},
	}

	var m := attrappe()
	HeldFigur.kleide(m, {"ausruestung": {"HEAD": {"base": "hood"}}}, "WALD_M")
	pruefe(sichtbar(m, "Male_Ranger_Head_Hood"), "Attrappe WALD hood: eigene Kapuze muss bleiben")
	m.free()

	m = attrappe()
	HeldFigur.kleide(m, {"ausruestung": {"HEAD": {"base": "leather_cap"}}}, "WALD_M")
	pruefe(not sichtbar(m, "Male_Ranger_Head_Hood"), "Attrappe WALD leather_cap: muss auf Schrank LEATHER_CAP wechseln")
	m.free()

	HeldFigur.info = alt

func pruefe_teil_b() -> void:
	var info := HeldFigur.lade_info()
	pruefe(info.has("schrank"), "held-klassen.json ohne schrank")
	for g in ["M", "W"]:
		var sch: Dictionary = info.get("schrank", {}).get(g, {})
		for kenn in ["LEATHER_CAP", "RANGER_HOOD"]:
			var datei := "res://daten/schrank_%s_%s.bin" % [g, kenn]
			pruefe(FileAccess.file_exists(datei), "Fehlt: %s" % datei)
			pruefe(sch.has(kenn), "held-klassen.json schrank.%s.%s fehlt" % [g, kenn])
			if sch.has(kenn):
				pruefe(String(sch[kenn].get("platz", "")) == "HEAD", "schrank.%s.%s platz != HEAD" % [g, kenn])
				pruefe(Array(sch[kenn].get("netze", [])) == ["Teil_%s" % kenn], "schrank.%s.%s netze falsch" % [g, kenn])

	for tr_name in info.get("trachten", {}):
		var tn := String(tr_name)
		if tn in ["WALD_M", "WALD_W"] or tn.ends_with("_WALD_M") or tn.ends_with("_WALD_W"):
			var eigen: Array = info["trachten"][tn].get("eigen", [])
			pruefe(eigen.has("hood"), "%s eigen ohne hood" % tn)
			pruefe(not eigen.has("leather_cap"), "%s eigen enthaelt noch leather_cap" % tn)

	var voelker := ["HUMAN", "DWARF", "ELF", "HALFLING", "HALF_ORC"]
	for volk in voelker:
		for g in ["m", "w"]:
			var wo := "Wachsoldat %s %s leather_cap" % [volk, g]
			var m := HeldFigur.baue({"herkunft": "Wachsoldat", "volk": volk, "aussehen": {"geschlecht": g}, "ausruestung": {"HEAD": {"base": "leather_cap"}, "CHEST": {"base": "chain_shirt"}, "LEGS": {"base": "boots"}}}, [])
			if m == null:
				pruefe(false, "%s: HeldFigur.baue lieferte null" % wo)
				continue
			var n := netze_map(m)
			var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
			pruefe(n.has("Teil_LEATHER_CAP") and (n["Teil_LEATHER_CAP"] as MeshInstance3D).visible, "%s: Teil_LEATHER_CAP fehlt/unsichtbar" % wo)
			pruefe(not n.has("Teil_RANGER_HOOD"), "%s: Teil_RANGER_HOOD unerwartet vorhanden" % wo)
			if n.has("Teil_LEATHER_CAP"):
				var mi := n["Teil_LEATHER_CAP"] as MeshInstance3D
				pruefe(mi.get_parent() == sk and mi.skin != null, "%s: Teil_LEATHER_CAP nicht am Skeleton3D" % wo)
				var modell := String(m.get_meta("tracht", ""))
				var ist_volk: bool = String(volk) != "HUMAN"
				var fehlt_k := 0
				var max_abw := 0.0
				for i in mi.skin.get_bind_count():
					var bn := String(mi.skin.get_bind_name(i))
					var bi := sk.find_bone(bn)
					if bi < 0:
						fehlt_k += 1
						continue
					var t_pose: Transform3D = sk.get_bone_global_rest(bi) * mi.skin.get_bind_pose(i)
					if ist_volk:
						t_pose = HeldFigur.volk_G(modell, bn).affine_inverse() * t_pose
					var d: float = t_pose.origin.length()
					max_abw = maxf(max_abw, d)
				pruefe(fehlt_k == 0, "%s: %d fehlende Knochen" % [wo, fehlt_k])
				pruefe(max_abw < 0.001, "%s: Bind-Abweichung %.4f m" % [wo, max_abw])
			m.free()

	for g in ["m", "w"]:
		var mh := HeldFigur.baue({"herkunft": "Jägerkind", "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": {"HEAD": {"base": "hood"}, "CHEST": {"base": "leather"}, "LEGS": {"base": "boots"}}}, [])
		var nh := netze_map(mh)
		var hood_n := "Male_Ranger_Head_Hood" if g == "m" else "Female_Ranger_Head_Hood"
		pruefe(nh.has(hood_n) and (nh[hood_n] as MeshInstance3D).visible, "Jaegerkind %s hood: %s nicht sichtbar" % [g, hood_n])
		pruefe(not nh.has("Teil_LEATHER_CAP"), "Jaegerkind %s hood: Teil_LEATHER_CAP unerwartet da" % g)
		mh.free()

		var mc := HeldFigur.baue({"herkunft": "Jägerkind", "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": {"HEAD": {"base": "leather_cap"}, "CHEST": {"base": "leather"}, "LEGS": {"base": "boots"}}}, [])
		var nc := netze_map(mc)
		pruefe(nc.has("Teil_LEATHER_CAP") and (nc["Teil_LEATHER_CAP"] as MeshInstance3D).visible, "Jaegerkind %s leather_cap: Teil_LEATHER_CAP fehlt" % g)
		pruefe((not nc.has(hood_n)) or not (nc[hood_n] as MeshInstance3D).visible, "Jaegerkind %s leather_cap: %s noch sichtbar" % [g, hood_n])
		mc.free()

func _init() -> void:
	Umhang.aus_probe = true
	pruefe_teil_a()
	var hat_modelle := FileAccess.file_exists("res://daten/schrank_M_LEATHER_CAP.bin") and FileAccess.file_exists("res://daten/schrank_W_LEATHER_CAP.bin")
	if hat_modelle:
		pruefe_teil_b()
		print("LEDERKAPPE_K1_032 %d Fehler" % falsch)
		quit(1 if falsch > 0 else 0)
	elif OS.get_environment("KERNTEST") == "1":
		print("LEDERKAPPE_K1_032 %d Fehler (nur Teil A; Teil B übersprungen: ohne Modelle, KERNTEST=1)" % falsch)
		quit(1 if falsch > 0 else 0)
	else:
		falsch += 1
		print("FEHLER schrank_M/W_LEATHER_CAP.bin fehlt (nur bei KERNTEST=1 überspringbar)")
		print("LEDERKAPPE_K1_032 %d Fehler" % falsch)
		quit(1)
