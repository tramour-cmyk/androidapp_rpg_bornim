# Rücken-Umhang 552 (Chef 19.12.: „Den Umhang werden wir definitiv … vor Veröffentlichung auf jeden Fall nehmen.“; skripte/umhang.gd,
# daten/umhang.json, figuren/umhang_<Tracht>.bin). Nach der Messung der Vorarbeit (probe_umhang, mess_umhang_552.gd), aber am Helden
# des Spiels (HeldFigur.baue mit Startausrüstung und Umhang) und in echter Bewegung: die Figur läuft mit dem Tempo des Spiels durch den
# Raum, das Tuch schwingt frei (kein angehaltenes Bild).
# Teil 1 (immer, ohne Kaufmodelle): Dateien und Maße aller 50 Trachten des Helden; die Datei bringt nur spine_03 und die Umhangknochen; ein
#   Umhang im Platz CLOAK zeigt nie mehr das alte Teil der Tracht, kleide meldet „umhang“; ohne Umhang und mit ruhendem Platz nichts;
#   Umhang.an hängt Netze, Knochen, Fall und Schwingen an ein Gerüst.
# Teil 2 (mit Kaufmodellen: Wachsoldat an allen zehn Körpern, die vier anderen Herkünfte am Menschen, der Zauberlehrling im Hieb auch am Elfen; --trachten: alle 50): Stehen, Gehen, Rennen, Hieb und Rennen mit Rückenschild. Je Bild gezählt:
#   K2U Ecken von Körper und Kleidung, die in Ruhe unter dem Tuch liegen und nun dahinter herausstehen (mm),
#   U2K Ecken der Tuch-Innenseite im Körper (mm), UMH_SCH Tuch hinter dem Schildbrett, KRP_SCH Körper hinter dem Schildbrett.
#   Grenzen in tests/umhang_552.json (Sperrklinke: je Körper und Bewegung höchstens der gespeicherte Wert, fehlt er: 0 Ecken).
#   Dazu: das Tuch schwingt (Saum bewegt sich im Rennen gegen den Rumpf), fällt nie nach vorn über den Bauch, bleibt über dem Boden;
#   ohne Umhang hat der Held kein Stück davon und der Schild hängt wie bisher am mittleren Wirbel.
#   Schleichen (Bello 29.12.), geduckt stehend und gehend, Wachsoldat und Zauberlehrling an allen zehn Körpern, mit und ohne Schild: das
#   Tuch steht nicht ab („Fall“: Winkel Tuchmitte-Saum gegen das Lot), bleibt über dem Boden, der Schild liegt darauf („Schildspalt“);
#   Grenzen daten/umhang.json pruefung.schleichen_*. Gegenprobe am Menschen: ohne fall.schleichen steht es im Gehen weiter ab.
#   Dazu (Chef 30.12.: „wie ein Brett“) der Abstand zum oberen Rücken, höchstens der desselben Körpers im Stehen, und der Knick
#   zwischen zwei Gliedern; nach dem Aufstehen hängt alles wie vorher, der Schild sitzt genau an seinem alten Platz.
# Schnitte (K1-031, daten/umhang.json „schnitte“): Teil 1 prüft Dateien, Knochenketten, Länge und die Wahl über den Gegenstand; Teil 2 misst jeden
#   Schnitt am Wachsoldaten (SCHNITT_AUCH), mit --schnitt=reise alles für diesen Schnitt. Es gelten dieselben Grenzen wie für den
#   heutigen Umhang am selben Körper.
#   OFFEN (31.12., mit --schnitt= über alle Körper): dieb 43, reise 19, soeldner 7, asche 0 Fehler. 66 davon sind „schleichen_ab_grad“: das
#   Maß nimmt an, dass das Tuch ab der halben Länge frei hängt; ein kurzes liegt dort noch auf dem gebeugten Rücken. Der heutige Umhang
#   liegt, bis zur selben Länge gemessen, in allen 66 Fällen ebenso über der Grenze. Die Grenze entscheidet Bello, hier ist nichts gelockert.
# godot --headless --path godot --fixed-fps 30 -s res://tests/umhang_552.gd [-- --nur=HUMAN_M --bew=Schleichen --trachten --schnitt=reise --schreiben]
#   -> „UMHANG552 0 Fehler“, Ende 0/1; ohne Kaufmodelle „UMHANG552 0 Fehler (ohne Kauf, nur Teil 1)“
extends SceneTree

const ZELLE := 0.04
const TOL := 0.002
const VOELKER := [["HUMAN", "Mensch"], ["ELF", "Elf"], ["DWARF", "Zwerg"], ["HALFLING", "Hügelvolk"], ["HALF_ORC", "Orkblütiger"]]
const GRENZEN := "res://tests/umhang_552.json"
const SCHLEICH_STAND := "Stehen_Schleichen"
# Herkunft: Volk: was dort ohne --trachten auch läuft (Namensanfang der Messung). Hieb (Bello 29.12.): der weite Ärmel der Robe berührt
# im Hieb die Tuchkante bei Elf und Elfe, der Bauserver prüfte den Zauberlehrling nur am Menschen. Schleichen (Bello 29.12.): alle fünf
# Völker in Robe und Rüstung (die Rüstung trägt der Wachsoldat ohnehin an allen zehn Körpern)
const AUCH := {"Zauberlehrling": {"ELF": ["Hieb", "Schleichen"], "DWARF": ["Schleichen"], "HALFLING": ["Schleichen"], "HALF_ORC": ["Schleichen"]}}
# Schnitte ohne --schnitt: nur der Wachsoldat (Mensch, Mann) in diesen Messungen
const SCHNITT_AUCH := ["Rennen", "Hieb", "Schleichen"]
const KEIN_KOERPER := ["Hauer", "Icosphere", "Leib_HAND", "Leib_FUSS"]
const KEIN_TEIL := ["eye", "brow", "hair", "haar", "bart", "beard", "regular", "zopf"]

var fehler := 0
var grenzen := {}
var werte := {}
var _posen: Array = []
var _warte := false
var _sk: Skeleton3D = null

func _initialize() -> void:
	_lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

# ---------------------------------------------------------------------------------------------------------------- Teil 1
func teil1() -> void:
	var d := Umhang.daten()
	pruefe(d.has("feder") and d.has("fall") and d.has("schild") and d.has("stoff"), "daten/umhang.json unvollständig")
	pruefe(FileAccess.file_exists("res://daten/%s.bild" % String(d.get("stoff", {}).get("bild", ""))), "Bild des Stoffs fehlt")
	# je Tracht des Helden ein Umhang (fünf Trachten, fünf Völker, zwei Geschlechter): Maße und Datei gehören zusammen
	var trachten: Array = d.get("masse", {}).keys()
	pruefe(trachten.size() == VOELKER.size() * 5 * 2, "Maße für %d Trachten, erwartet %d" % [trachten.size(), VOELKER.size() * 5 * 2])
	for k in HeldFigur.lade_info().get("trachten", {}):
		pruefe(trachten.has(k), "%s: Tracht des Helden ohne Umhang" % k)
	for k in trachten:
		var p := Umhang.datei(String(k))
		pruefe(FileAccess.file_exists(p), "%s: Datei fehlt" % k)
		if not FileAccess.file_exists(p): continue
		var sz := Gebiet.lade_glb(p)
		var sk := Gebiet.finde(sz, "Skeleton3D") as Skeleton3D
		pruefe(sk != null and sk.get_bone_count() == 13, "%s: erwartet spine_03 und 12 Umhangknochen" % k)
		if sk:
			for b in sk.get_bone_count():
				var bn := sk.get_bone_name(b)
				pruefe(bn == "spine_03" or bn.begins_with("cape_"), "%s: fremder Knochen %s in der Datei" % [k, bn])
		for n in Umhang.NETZE:
			var mi := sz.find_child(String(n), true, false) as MeshInstance3D
			pruefe(mi != null and mi.skin != null, "%s: Netz %s fehlt" % [k, n])
		sz.free()
	# kleide: Umhang im Platz -> altes Teil der Tracht bleibt weg, Kleidung darunter bleibt, „umhang“ gemeldet
	Beute.plaetze_aus_probe = []
	var alt := HeldFigur.info
	HeldFigur.info = {"trachten": {"WACHE_M": {"geschlecht": "M", "eigen": ["leather"], "teile": {"CLOAK": ["Kleid_CLOAK"], "CHEST": ["Brust"]},
		"unter": {"Brust_unter_CLOAK": ["CHEST", "CLOAK"]}, "leib": {"Leib_BRUST": ["CHEST"]}}}, "schrank": {"M": {}}}
	_teil1_schnitte(d, trachten)
	for b in ["cloak", "cloak_protection", "cloak_thessa", "mantle"]:
		var m := _attrappe()
		var kl := HeldFigur.kleide(m, {"ausruestung": {"CLOAK": {"base": b}, "CHEST": {"base": "leather"}}}, "WACHE_M")
		pruefe(bool(kl.get("umhang", false)), "%s angelegt: kleide meldet keinen Umhang" % b)
		pruefe(String(kl.get("schnitt", "-")) == "" and String(kl.get("stoff", "-")) == "", "%s angelegt: nicht mehr der heutige Umhang (%s, %s)" % [b, kl.get("schnitt"), kl.get("stoff")])
		pruefe(not (m.get_node("Kleid_CLOAK") as MeshInstance3D).visible, "%s angelegt: altes Umhangteil der Tracht zu sehen" % b)
		pruefe((m.get_node("Brust_unter_CLOAK") as MeshInstance3D).visible and (m.get_node("Brust") as MeshInstance3D).visible, "%s angelegt: Kleidung unter dem alten Umhang fehlt" % b)
		m.free()
	var m0 := _attrappe()
	var kl0 := HeldFigur.kleide(m0, {"ausruestung": {"CHEST": {"base": "leather"}}}, "WACHE_M")
	pruefe(not kl0.has("umhang") and not (m0.get_node("Kleid_CLOAK") as MeshInstance3D).visible, "ohne Umhang: Umhang gemeldet oder zu sehen")
	m0.free()
	Beute.plaetze_aus_probe = ["CLOAK"]   # Platz ruht (Rückweg über daten/held.json plaetze_aus): kein Umhang am Helden
	var m1 := _attrappe()
	pruefe(not HeldFigur.kleide(m1, {"ausruestung": {"CLOAK": {"base": "cloak"}}}, "WACHE_M").has("umhang"), "Platz ruht: Umhang trotzdem gemeldet")
	m1.free()
	Beute.plaetze_aus_probe = []
	# Umhang.an an einem Gerüst: Netze, Knochen, Fall, Schwingen; Schildebene kommt und geht
	var sk := Skeleton3D.new()
	var vor := -1
	for bn in ["root", "pelvis", "spine_01", "spine_02", "spine_03"]:
		var i := sk.add_bone(bn)
		if vor >= 0: sk.set_bone_parent(i, vor)
		sk.set_bone_rest(i, Transform3D(Basis(), Vector3(0, 0.3 if vor >= 0 else 0.0, 0)))
		vor = i
	var mm := Node3D.new()
	mm.add_child(sk)
	pruefe(not Umhang.traegt(sk), "Gerüst ohne Umhang gilt als mit")
	pruefe(Umhang.an(mm, sk, "WACHE_M"), "Umhang.an scheitert am Gerüst")
	pruefe(Umhang.traegt(sk) and sk.has_node("CapeDrape"), "Fall oder Schwingen fehlt")
	for n in Umhang.NETZE: pruefe(sk.has_node(String(n)), "Netz %s nicht am Skelett" % n)
	for s in Umhang.KETTEN:
		for i in range(1, 5): pruefe(sk.find_bone("cape_%s_0%d" % [s, i]) >= 0, "Knochen cape_%s_0%d fehlt" % [s, i])
	var sp := sk.get_node_or_null("CapeSpring") as SpringBoneSimulator3D
	pruefe(sp != null and sp.setting_count == 3, "drei Ketten erwartet")
	if sp:
		pruefe(is_equal_approx(sp.get_stiffness(0), float(d["feder"]["steife"])) and is_equal_approx(sp.get_drag(0), float(d["feder"]["daempfung"])), "Steife und Dämpfung nicht aus daten/umhang.json")
		Umhang.schild_ebene(sk, "spine_03", Transform3D.IDENTITY, Transform3D(Basis(), Vector3(0, 1, -0.2)))
		pruefe(sp.has_node("ShieldPlane"), "Schildebene fehlt")
		Umhang.schild_weg(sk)
		pruefe(not sp.has_node("ShieldPlane"), "Schildebene bleibt nach dem Ablegen")
	mm.free()
	HeldFigur.info = alt
	Beute.plaetze_aus_probe = null
	# Grenze für die Tiefe: nur Einträge, die u2k_mm nennen; gleiche Eckenzahl, aber tiefer, ist ein Fehler
	var tief := {"ecken": [0, 6, 0], "u2k_mm": 25.0}
	pruefe(_ueber("x", tief, [0, 6, 0], 19.6).is_empty(), "Tiefe unter der Grenze gilt als Fehler")
	pruefe(_ueber("x", tief, [0, 6, 0], 25.1).size() == 1, "Gegenprobe: gleiche Eckenzahl, tiefer als die Grenze, bleibt grün")
	pruefe(_ueber("x", tief, [0, 9, 0], 19.6).size() == 1, "Gegenprobe: mehr Ecken als die Grenze bleibt grün")
	pruefe(_ueber("x", [0, 6, 0], [0, 6, 0], 99.0).is_empty() and _ueber("x", [0, 0, 0], [0, 1, 0], 1.0).size() == 1, "Einträge ohne u2k_mm zählen nicht wie bisher nur die Ecken")

## je Schnitt Netze aller Trachten; der Gegenstand (cape_schnitt, cape_textur) bestimmt Netz und Stoff
func _teil1_schnitte(d: Dictionary, trachten: Array) -> void:
	var sch: Dictionary = d.get("schnitte", {})
	pruefe(sch.size() == 4, "vier Schnitte erwartet, %d da" % sch.size())
	var probe := "probe_k1_031"
	for s: String in sch:
		var bild := String(sch[s].get("bild", ""))
		pruefe(FileAccess.file_exists("res://daten/%s.bild" % bild), "%s: Bild %s des Stoffs fehlt" % [s, bild])
		for k: String in trachten:
			pruefe(FileAccess.file_exists(Umhang.datei(k, s)), "%s %s: Datei fehlt" % [s, k])
		var sz := Gebiet.lade_glb(Umhang.datei("WACHE_M", s))
		var alt := Gebiet.lade_glb(Umhang.datei("WACHE_M"))
		if sz and alt:
			# gleiche Ketten wie der heutige Umhang (er schwingt wie angenommen), nur die Länge des Tuchs folgt dem Schnitt
			var a := Gebiet.finde(sz, "Skeleton3D") as Skeleton3D; var b := Gebiet.finde(alt, "Skeleton3D") as Skeleton3D
			pruefe(a.get_bone_count() == b.get_bone_count() and range(b.get_bone_count()).all(func(i: int) -> bool: return a.get_bone_name(i) == b.get_bone_name(i) and a.get_bone_rest(i) == b.get_bone_rest(i)), "%s: andere Knochenketten als der heutige Umhang" % s)
			var la := (sz.find_child("Cape_Ruecken", true, false) as MeshInstance3D).mesh.get_aabb().size.y
			var lb := (alt.find_child("Cape_Ruecken", true, false) as MeshInstance3D).mesh.get_aabb().size.y
			pruefe(absf(la / lb - float(sch[s]["lang"])) < 0.08, "%s: Tuch %.2f so lang wie heute, Schnitt %.2f" % [s, la / lb, float(sch[s]["lang"])])
		else: pruefe(false, "%s: Netz nicht lesbar" % s)
		if sz: sz.free()
		if alt: alt.free()
		Katalog.lade()[probe] = {"id": probe, "cape_schnitt": s}
		Katalog.lade()[probe + "_einzel"] = {"id": probe + "_einzel", "grundform": probe, "cape_textur": "umhang-wolle"}
		pruefe(Umhang.wahl(probe) == [s, bild], "%s: Gegenstand trägt %s" % [s, Umhang.wahl(probe)])
		var m := _attrappe()
		var kl := HeldFigur.kleide(m, {"ausruestung": {"CLOAK": {"base": probe}}}, "WACHE_M")
		pruefe(kl.get("schnitt", "") == s and kl.get("stoff", "") == bild, "%s angelegt: kleide meldet %s" % [s, kl])
		m.free()
		pruefe(Umhang.wahl(probe + "_einzel") == [s, "umhang-wolle"], "%s: Einzelstück trägt %s" % [s, Umhang.wahl(probe + "_einzel")])
	Katalog.lade()[probe] = {"id": probe, "cape_schnitt": "gibt_es_nicht"}
	pruefe(Umhang.wahl(probe) == ["", ""] and Umhang.wahl("cloak") == ["", ""], "unbekannter Schnitt oder cloak: nicht der heutige Umhang")
	Katalog.lade().erase(probe); Katalog.lade().erase(probe + "_einzel")

func _attrappe() -> Node3D:
	var m := Node3D.new()
	for n in ["Kleid_CLOAK", "Brust", "Brust_unter_CLOAK", "Leib_BRUST"]:
		var mi := MeshInstance3D.new()
		mi.name = n
		m.add_child(mi)
	return m

# ---------------------------------------------------------------------------------------------------------------- Teil 2
func _nach_update() -> void:
	if not _warte or _sk == null: return
	_posen.resize(_sk.get_bone_count())
	for b in _sk.get_bone_count(): _posen[b] = _sk.get_bone_global_pose(b)
	_warte = false

func _sammle(m: Node3D, pruef: Callable) -> Dictionary:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var tris := PackedInt32Array()
	var bones := PackedInt32Array(); var weights := PackedFloat32Array(); var tag := PackedStringArray()
	var skins := []; var v_skin := PackedInt32Array(); var v_k := PackedInt32Array(); var v_off := PackedInt32Array()
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var x := mi as MeshInstance3D
		if not x.visible or x.skin == null or not pruef.call(String(x.name)): continue
		var si := skins.size()
		skins.append(x.skin)
		for s in x.mesh.get_surface_count():
			var arr := x.mesh.surface_get_arrays(s)
			var sv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if arr[Mesh.ARRAY_BONES] == null or sv.is_empty(): continue
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(sv.size()))
			var sb: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var k := sb.size() / sv.size()
			var base := vs.size()
			vs.append_array(sv)
			ns.append_array(arr[Mesh.ARRAY_NORMAL])
			for ii in idx: tris.append(base + ii)
			var bo := bones.size()
			bones.append_array(sb)
			weights.append_array(arr[Mesh.ARRAY_WEIGHTS])
			for i in sv.size():
				tag.append(String(x.name)); v_skin.append(si); v_k.append(k); v_off.append(bo + i * k)
	return {"vs": vs, "ns": ns, "tris": tris, "bones": bones, "weights": weights, "tag": tag, "skins": skins, "v_skin": v_skin, "v_k": v_k, "v_off": v_off}

func _haut(d: Dictionary, sk: Skeleton3D, posen: Array) -> Array:
	var vs: PackedVector3Array = d["vs"]; var ns: PackedVector3Array = d["ns"]
	var bones: PackedInt32Array = d["bones"]; var weights: PackedFloat32Array = d["weights"]
	var v_skin: PackedInt32Array = d["v_skin"]; var v_k: PackedInt32Array = d["v_k"]; var v_off: PackedInt32Array = d["v_off"]
	var je := []
	for skin: Skin in d["skins"]:
		var arr := []
		arr.resize(skin.get_bind_count())
		for i in skin.get_bind_count():
			var bi := skin.get_bind_bone(i)
			if bi < 0: bi = sk.find_bone(skin.get_bind_name(i))
			arr[i] = (posen[bi] * skin.get_bind_pose(i)) if bi >= 0 else Transform3D.IDENTITY
		je.append(arr)
	var ov := PackedVector3Array(); var on := PackedVector3Array()
	ov.resize(vs.size()); on.resize(vs.size())
	for i in vs.size():
		var sc: Array = je[v_skin[i]]
		var p := Vector3.ZERO; var n := Vector3.ZERO
		for j in v_k[i]:
			var w := weights[v_off[i] + j]
			if w <= 0.001: continue
			var t: Transform3D = sc[bones[v_off[i] + j]]
			p += (t * vs[i]) * w
			n += (t.basis * ns[i]) * w
		ov[i] = p; on[i] = n.normalized()
	return [ov, on]

func _gitter(V: PackedVector3Array, tris: PackedInt32Array) -> Dictionary:
	var g := {}
	for t in range(0, tris.size(), 3):
		var a := V[tris[t]]; var b := V[tris[t + 1]]; var c := V[tris[t + 2]]
		var lo := a.min(b).min(c); var hi := a.max(b).max(c)
		for ix in range(floori(lo.x / ZELLE), floori(hi.x / ZELLE) + 1):
			for iy in range(floori(lo.y / ZELLE), floori(hi.y / ZELLE) + 1):
				for iz in range(floori(lo.z / ZELLE), floori(hi.z / ZELLE) + 1):
					var key := Vector3i(ix, iy, iz)
					if not g.has(key): g[key] = PackedInt32Array()
					g[key].append(t)
	return g

## Abstand bis zum nächsten Dreieck entlang dir (höchstens weit), -1 ohne Treffer
func _strahl(V: PackedVector3Array, tris: PackedInt32Array, g: Dictionary, von: Vector3, dir: Vector3, weit: float) -> float:
	var d := dir.normalized()
	var bis := von + d * weit
	var lo := von.min(bis); var hi := von.max(bis)
	var best := INF
	var gesehen := {}
	for ix in range(floori(lo.x / ZELLE), floori(hi.x / ZELLE) + 1):
		for iy in range(floori(lo.y / ZELLE), floori(hi.y / ZELLE) + 1):
			for iz in range(floori(lo.z / ZELLE), floori(hi.z / ZELLE) + 1):
				var eimer = g.get(Vector3i(ix, iy, iz))
				if eimer == null: continue
				for t in eimer:
					if gesehen.has(t): continue
					gesehen[t] = true
					var hit = Geometry3D.ray_intersects_triangle(von, d, V[tris[t]], V[tris[t + 1]], V[tris[t + 2]])
					if hit == null: continue
					var dist := von.distance_to(hit as Vector3)
					if dist <= weit and dist < best: best = dist
	return best if best < INF else -1.0

func _ist_koerper(n: String) -> bool:
	if n in KEIN_KOERPER or n.begins_with("Cape_"): return false
	var nl := n.to_lower()
	for k in KEIN_TEIL:
		if nl.contains(k): return false
	return true

func _ist_tuch(n: String) -> bool: return n == "Cape_Ruecken" or n == "Cape_Kragen"

func _schild_netz(sk: Skeleton3D, posen: Array) -> Dictionary:
	var ba := sk.get_node_or_null("RueckenSchild") as BoneAttachment3D
	if ba == null or ba.get_child_count() == 0: return {}
	var d := ba.get_child(0) as Node3D
	var lage: Transform3D = posen[sk.find_bone(ba.bone_name)] * d.transform
	var sv := PackedVector3Array(); var st := PackedInt32Array()
	var r := 0.0
	for mi in d.find_children("*", "MeshInstance3D", true, false) + ([d] if d is MeshInstance3D else []):
		var x := mi as MeshInstance3D
		var xt := lage * HeldFigur.im_raum(d, x)
		for s in x.mesh.get_surface_count():
			var arr := x.mesh.surface_get_arrays(s)
			var xvs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(xvs.size()))
			var b0 := sv.size()
			for v in xvs:
				sv.append(xt * v)
				var l: Vector3 = HeldFigur.im_raum(d, x) * v
				r = maxf(r, Vector2(l.x, l.y).length())
			for ii in idx: st.append(b0 + ii)
	return {"vs": sv, "tris": st, "g": _gitter(sv, st), "lage": lage, "r": r}

## eine Bewegung: die Figur läuft mit tempo (m/s) nach vorn, bilder Proben über einen Umlauf nach dem Einschwingen
func _miss(m: Node3D, sk: Skeleton3D, ap: AnimationPlayer, bew: String, tempo: float, tuch: Dictionary, koerper: Dictionary, deckt: Array, innen: Array, saum: Array, schild: bool) -> Dictionary:
	var an := ap.get_animation(bew)
	var s3 := sk.find_bone("spine_03")
	var pe := sk.find_bone("pelvis")
	ap.speed_scale = 1.0
	var dt := 1.0 / 30.0
	var vorlauf := 30
	if an.loop_mode == Animation.LOOP_NONE:   # Hieb: aus dem Stand, wie im Kampf (das Tuch hängt ruhig, dann der Schlag)
		ap.play("Stehen", 0.0)
		for i in vorlauf: await process_frame
		vorlauf = 0
	ap.play(bew, 0.15)
	var bilder := 8
	var schritt := maxi(1, int(an.length / dt / bilder))
	var r := {"k2u": 0, "k2u_mm": 0.0, "u2k": 0, "u2k_mm": 0.0, "us": 0, "us_mm": 0.0, "ks_mm": 0.0, "boden_cm": 999.0, "vorn_cm": -999.0, "wo": {}, "ab_grad": 0.0, "spalt_mm": 0.0, "ruecken_mm": 0.0, "knick_grad": 0.0}
	var ruecken: Array = koerper.get("ruecken", [])
	var saum_min := INF; var saum_max := -INF
	var n := 0
	for f in vorlauf + schritt * bilder:
		m.position.z += tempo * dt
		_posen = []
		_warte = true
		await process_frame
		if f < vorlauf or (f - vorlauf) % schritt != 0 or _posen.is_empty(): continue
		n += 1
		var ce := _haut(tuch, sk, _posen); var be := _haut(koerper, sk, _posen)
		var Vc: PackedVector3Array = ce[0]; var Vb: PackedVector3Array = be[0]
		var gc := _gitter(Vc, tuch["tris"]); var gb := _gitter(Vb, koerper["tris"])
		var s3t: Transform3D = _posen[s3]
		var hinten := (s3t.basis * sk.get_bone_global_rest(s3).basis.inverse() * Vector3.FORWARD).normalized()
		for p in Vc: r["boden_cm"] = minf(r["boden_cm"], p.y * 100.0)
		# Saum gegen den Rumpf: schwingt er, fällt er nach vorn
		var bz: Transform3D = _posen[pe]
		var sz := 0.0
		for j in saum:
			var rel: Vector3 = Vc[j] - bz.origin
			sz += rel.z
			r["vorn_cm"] = maxf(r["vorn_cm"], rel.z * 100.0)
		sz /= maxi(1, saum.size())
		# Fall: Winkel der Linie Tuchmitte-Saum gegen das Lot
		var po := Vector3.ZERO; var ps := Vector3.ZERO
		for j in (tuch.get("oben", []) as Array): po += Vc[j]
		for j in saum: ps += Vc[j]
		if not saum.is_empty() and not (tuch.get("oben", []) as Array).is_empty():
			var linie := (ps / saum.size() - po / (tuch["oben"] as Array).size()).normalized()
			r["ab_grad"] = maxf(r["ab_grad"], rad_to_deg(acos(clampf(-linie.y, -1.0, 1.0))))
		saum_min = minf(saum_min, sz); saum_max = maxf(saum_max, sz)
		# Abstand zum Rücken: von der Haut am oberen Rücken (so lang wie das oberste Glied) senkrecht zu ihr hinaus bis zum Tuch, der Wert, den 95 von 100
		# Ecken einhalten (ohne einzelne Falten); Knick: größter Winkel zwischen zwei Gliedern der mittleren Kette
		var ab := PackedFloat32Array()
		for i: int in ruecken:
			var w := _strahl(Vc, tuch["tris"], gc, Vb[i], (be[1] as PackedVector3Array)[i], 0.5)
			if w >= 0.0: ab.append(w * 1000.0)
		ab.sort()
		if ab.size() < ruecken.size() / 2: r["ruecken_mm"] = 999.0   # über dem halben Rücken liegt kein Tuch mehr
		elif not ab.is_empty(): r["ruecken_mm"] = maxf(r["ruecken_mm"], ab[int((ab.size() - 1) * 0.95)])
		for q in range(2, 5):
			var y0 := (_posen[sk.find_bone("cape_m_0%d" % (q - 1))] as Transform3D).basis.y
			r["knick_grad"] = maxf(r["knick_grad"], rad_to_deg(y0.angle_to((_posen[sk.find_bone("cape_m_0%d" % q)] as Transform3D).basis.y)))
		var c := 0
		for i in deckt:
			if _strahl(Vc, tuch["tris"], gc, Vb[i], hinten, 0.25) >= 0.0: continue
			var vor := _strahl(Vc, tuch["tris"], gc, Vb[i], -hinten, 0.20)
			if vor > TOL:
				c += 1
				r["k2u_mm"] = maxf(r["k2u_mm"], vor * 1000.0)
				var tg := String(koerper["tag"][i])
				r["wo"][tg] = int(r["wo"].get(tg, 0)) + 1
				if OS.has_environment("UMHANG_WO"): print("  K2U %s Bild %d %s Ruhe %s %.1f mm" % [bew, f, tg, str((koerper["vs"][i] as Vector3).snappedf(0.02)), vor * 1000.0])
		r["k2u"] = maxi(r["k2u"], c)
		c = 0
		for j in innen:
			var hb := _strahl(Vb, koerper["tris"], gb, Vc[j], hinten, 0.14)
			if hb > TOL and _strahl(Vb, koerper["tris"], gb, Vc[j], -hinten, 0.35) > 0.0:
				c += 1
				r["u2k_mm"] = maxf(r["u2k_mm"], hb * 1000.0)
				if OS.has_environment("UMHANG_WO"): print("  U2K %s Bild %d %s Ruhe %s %.1f mm" % [bew, f, String(tuch["tag"][j]), str((tuch["vs"][j] as Vector3).snappedf(0.01)), hb * 1000.0])
		r["u2k"] = maxi(r["u2k"], c)
		if schild:
			var sn := _schild_netz(sk, _posen)
			if sn.is_empty(): continue
			var lage: Transform3D = sn["lage"]
			var inv := lage.affine_inverse()
			var aussen := lage.basis.z.normalized()
			c = 0
			for q in Vc:
				var ql := inv * q
				if Vector2(ql.x, ql.y).length() > float(sn["r"]): continue
				var vor := _strahl(sn["vs"], sn["tris"], sn["g"], q, -aussen, 0.12)
				if vor > TOL and _strahl(sn["vs"], sn["tris"], sn["g"], q, aussen, 0.12) < 0.0:
					c += 1
					r["us_mm"] = maxf(r["us_mm"], vor * 1000.0)
					if OS.has_environment("UMHANG_WO"): print("  UMH_SCH %s Bild %d Schildraum %s %.1f mm" % [bew, f, str(ql.snappedf(0.01)), vor * 1000.0])
			r["us"] = maxi(r["us"], c)
			# Spalt: so weit liegt das Tuch unter dem Brett (nächste Ecke im Umriss des Bretts); 999: kein Tuch darunter
			var nah := 0.999
			for q in Vc:
				var ql := inv * q
				if Vector2(ql.x, ql.y).length() > float(sn["r"]): continue
				var bis := _strahl(sn["vs"], sn["tris"], sn["g"], q, aussen, 0.5)
				if bis >= 0.0: nah = minf(nah, bis)
			r["spalt_mm"] = maxf(r["spalt_mm"], nah * 1000.0)
			for p in Vb:
				var pl := inv * p
				if Vector2(pl.x, pl.y).length() > float(sn["r"]): continue
				var vor := _strahl(sn["vs"], sn["tris"], sn["g"], p, -aussen, 0.15)
				if vor > TOL and _strahl(sn["vs"], sn["tris"], sn["g"], p, aussen, 0.15) < 0.0: r["ks_mm"] = maxf(r["ks_mm"], vor * 1000.0)
	r["schwung_cm"] = (saum_max - saum_min) * 100.0 if n > 1 else 0.0
	return r

func _held(volk: Array, g: String, herkunft: String, mit_umhang: bool, mit_waffen: bool) -> Node3D:
	var hw := BrsHeld.fuer_spiel("Test", String(volk[1]), herkunft)
	var aus: Dictionary = hw.ausruestung.duplicate()
	if not mit_waffen:
		aus.erase("MAIN_HAND"); aus.erase("OFF_HAND")
	else:
		aus["MAIN_HAND"] = {"base": "longsword"}; aus["OFF_HAND"] = {"base": "round_shield"}
	if mit_umhang: aus["CLOAK"] = {"base": "cloak"}
	else: aus.erase("CLOAK")
	return HeldFigur.baue({"herkunft": herkunft, "volk": String(volk[0]), "aussehen": {"geschlecht": g.to_lower()}, "ausruestung": aus}, [])

func _hieb_dazu(m: Node3D, sk: Skeleton3D, ap: AnimationPlayer) -> void:
	var sc := Gebiet.lade_glb("res://daten/kampf-bewegungen.bin")
	var ap0 := Gebiet.finde(sc, "AnimationPlayer") as AnimationPlayer
	var sk0 := Gebiet.finde(sc, "Skeleton3D") as Skeleton3D
	if ap0 == null or sk0 == null or not ap0.has_animation("Hieb"):
		if sc: sc.free()
		return
	var f := sk.get_bone_rest(sk.find_bone("pelvis")).origin.length() / maxf(0.01, sk0.get_bone_rest(sk0.find_bone("pelvis")).origin.length())
	var an := ap0.get_animation("Hieb").duplicate(true) as Animation
	var pfad := str(HeldFigur._pfad(m, sk))
	for t in range(an.get_track_count() - 1, -1, -1):
		var bn := String(an.track_get_path(t)).get_slice(":", 1)
		an.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
		var ty := an.track_get_type(t)
		if ty == Animation.TYPE_SCALE_3D or (ty == Animation.TYPE_POSITION_3D and bn not in ["pelvis", "root"]) or sk.find_bone(bn) < 0: an.remove_track(t)
		elif ty == Animation.TYPE_POSITION_3D:
			for i in an.track_get_key_count(t): an.track_set_key_value(t, i, an.track_get_key_value(t, i) * f)
	an.loop_mode = Animation.LOOP_NONE
	ap.get_animation_library("").add_animation("Hieb", an)
	sc.free()

# Eintrag der Grenzen: [K2U, U2K, UMH_SCH(, Schild mm)] oder {"ecken": [...], "u2k_mm": Tiefe}. Nur wer u2k_mm nennt, hat neben der
# Zahl der Ecken auch eine Grenze für die Tiefe, mit der das Tuch im Körper liegt (Bello 29.12.: die Tiefe wurde bloß gedruckt)
func _ecken(e: Variant) -> Array:
	return (e as Dictionary).get("ecken", [0, 0, 0]) if e is Dictionary else e

func _ueber(name: String, e: Variant, w: Array, u2k_mm: float) -> Array:
	var gr := _ecken(e)
	var m := []
	for i in 3:
		# Spielraum über einer Grenze größer 0 wie durchstich_1631 (Rechenrauschen zwischen Rechner und Bauserver); Grenze 0 bleibt 0
		var frei := maxi(2, ceili(int(gr[i]) * 0.02)) if int(gr[i]) > 0 else 0
		if w[i] > int(gr[i]) + frei: m.append("%s: %s %d Ecken, Grenze %d + %d" % [name, ["K2U", "U2K", "UMH_SCH"][i], w[i], int(gr[i]), frei])
	if e is Dictionary and (e as Dictionary).has("u2k_mm") and u2k_mm > float(e["u2k_mm"]):
		m.append("%s: U2K %.1f mm tief, Grenze %.1f mm" % [name, u2k_mm, float(e["u2k_mm"])])
	return m

func _zeile(k: String, bew: String, r: Dictionary) -> void:
	_zeile_alt(k, bew, r)
	print("%-22s %-16s Fall %5.1f Grad  Schildspalt %5.1f mm  Abstand zum Rücken %5.1f mm  Knick %4.1f Grad" % [_mit_schnitt(k), bew, r["ab_grad"], r["spalt_mm"], r["ruecken_mm"], r["knick_grad"]])

func _mit_schnitt(k: String) -> String: return k if Umhang.schnitt_probe == "" else k + " " + Umhang.schnitt_probe

func _zeile_alt(k: String, bew: String, r: Dictionary) -> void:
	var name := "%s|%s" % [k, bew]
	var w := [int(r["k2u"]), int(r["u2k"]), int(r["us"])]
	werte[name] = w
	print("%-22s %-16s K2U %4d / %5.1f mm  U2K %4d / %5.1f mm  UMH_SCH %4d / %5.1f mm  KRP_SCH %5.1f mm  Boden %5.1f cm  Schwung %5.1f cm  %s" % [
		_mit_schnitt(k), bew, r["k2u"], r["k2u_mm"], r["u2k"], r["u2k_mm"], r["us"], r["us_mm"], r["ks_mm"], r["boden_cm"], r["schwung_cm"], str(r["wo"]) if not r["wo"].is_empty() else ""])
	var gr := _ecken(grenzen.get(name, [0, 0, 0]))
	for m in _ueber(name, grenzen.get(name, [0, 0, 0]), w, float(r["u2k_mm"])): pruefe(false, m)
	pruefe(float(r["ks_mm"]) <= float(gr[3]) if gr.size() > 3 else float(r["ks_mm"]) <= TOL * 1000.0, "%s: Körper %.1f mm hinter dem Schildbrett" % [name, r["ks_mm"]])
	werte[name].append(snappedf(float(r["ks_mm"]), 0.1))
	pruefe(float(r["boden_cm"]) > 0.0, "%s: Tuch im Boden (%.1f cm)" % [name, r["boden_cm"]])
	pruefe(float(r["vorn_cm"]) < 0.0, "%s: Saum vor dem Becken (%.1f cm), Tuch nach vorn gefallen" % [name, r["vorn_cm"]])

func _koerper(volk: Array, g: String, herkunft: String, nur_das: Array = []) -> void:
	var k := "%s_%s" % [volk[0], g]
	if herkunft != "Wachsoldat": k += "/" + herkunft
	# ohne Umhang: nichts davon am Helden, Schild wie bisher am mittleren Wirbel
	var m0 := _held(volk, g, herkunft, false, true)
	if m0 == null:
		pruefe(false, "%s: Held nicht gebaut" % k)
		return
	var sk0 := Gebiet.finde(m0, "Skeleton3D") as Skeleton3D
	var ohne_knochen := sk0.get_bone_count()
	pruefe(not Umhang.traegt(sk0) and not sk0.has_node("CapeDrape") and sk0.find_bone("cape_m_01") < 0 and not sk0.has_node("Cape_Ruecken"), "%s ohne Umhang: Teile des Umhangs am Helden" % k)
	var rs0 := sk0.get_node_or_null("RueckenSchild") as BoneAttachment3D
	pruefe(rs0 != null and rs0.bone_name == "spine_02", "%s ohne Umhang: Rückenschild nicht am mittleren Wirbel" % k)
	var schild_ohne: Transform3D = (rs0.get_child(0) as Node3D).transform if rs0 and rs0.get_child_count() > 0 else Transform3D.IDENTITY
	m0.free()
	for waffen in ([false, true] if nur_das.is_empty() or "Schleichen" in nur_das else [false]):
		var m := _held(volk, g, herkunft, true, waffen)
		var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
		pruefe(Umhang.traegt(sk) and sk.get_bone_count() == ohne_knochen + 12, "%s mit Umhang: Umhang fehlt" % k)
		for n in ["Kleid_CLOAK", "Teil_UMHANG"]:
			var a := m.find_child(n, true, false) as MeshInstance3D
			pruefe(a == null or not a.visible, "%s mit Umhang: alter Umhang %s zu sehen" % [k, n])
		if not Umhang.traegt(sk):
			m.free()
			continue
		if waffen:
			var rs := sk.get_node_or_null("RueckenSchild") as BoneAttachment3D
			pruefe(rs != null and rs.bone_name == String(Umhang.daten()["schild"]["knochen"]) and sk.has_node("CapeSpring/ShieldPlane"), "%s mit Umhang: Schild nicht am Brustwirbel mit Sperrebene" % k)
			pruefe(schild_ohne != Transform3D.IDENTITY, "%s: Schild ohne Umhang nicht gefunden" % k)
		var schild_auf := ((sk.get_node("RueckenSchild") as Node3D).get_child(0) as Node3D).transform if waffen else Transform3D.IDENTITY
		HeldFigur.schleich_spuren(ap, sk)   # wie im Spiel (held.gd): sonst bliebe er nach dem Schleichen gebeugt
		root.add_child(m)
		_sk = sk
		sk.skeleton_updated.connect(_nach_update)
		await process_frame
		var tuch := _sammle(m, _ist_tuch); var koerper := _sammle(m, _ist_koerper)
		var ruhe := []
		for i in sk.get_bone_count(): ruhe.append(sk.get_bone_global_rest(i))
		var c0 := _haut(tuch, sk, ruhe); var b0 := _haut(koerper, sk, ruhe)
		var g0 := _gitter(c0[0], tuch["tris"])
		var deckt := []
		for i in (b0[0] as PackedVector3Array).size():
			if _strahl(c0[0], tuch["tris"], g0, b0[0][i], Vector3.FORWARD, 0.16) >= 0.0: deckt.append(i)
		var hoch: float = ruhe[sk.find_bone("cape_m_01")].origin.y; var tiefer: float = ruhe[sk.find_bone("cape_m_02")].origin.y
		koerper["ruecken"] = deckt.filter(func(i: int) -> bool:
			var p: Vector3 = b0[0][i]
			return p.y > tiefer and p.y < hoch and b0[1][i].z < -0.5 and absf(p.x) < absf(ruhe[sk.find_bone("cape_l_02")].origin.x) * 0.7)
		pruefe((koerper["ruecken"] as Array).size() > 10, "%s: Rücken unter dem Tuch nicht gefunden (%d Ecken)" % [k, koerper["ruecken"].size()])
		var innen := []; var saum := []
		var ymin := INF; var ymax := -INF
		for p in (c0[0] as PackedVector3Array):
			ymin = minf(ymin, p.y); ymax = maxf(ymax, p.y)
		var oben := []   # die Mitte der Tuchlänge: von dort bis zum Saum hängt das Tuch frei
		for j in (c0[0] as PackedVector3Array).size():
			if absf(c0[0][j].y - (ymin + ymax) * 0.5) < 0.03: oben.append(j)
		tuch["oben"] = oben
		for j in (c0[1] as PackedVector3Array).size():
			if c0[1][j].z > 0.3: innen.append(j)
			if c0[0][j].y < ymin + 0.03: saum.append(j)
		var gang := String(m.get_meta("gang", ""))
		var liste := []
		if not waffen:
			_hieb_dazu(m, sk, ap)
			liste = [["Stehen", "Stehen", 0.0], ["Gehen", "Gehen", HeldFigur.TAKT_GEHEN], ["Rennen", "Rennen", HeldFigur.TAKT_RENNEN]]
			if ap.has_animation("Hieb"): liste.append(["Hieb", "Hieb", 0.0])
			else: pruefe(false, "%s: Hieb fehlt (kampf-bewegungen.bin)" % k)
		else:
			var rn := "Rennen_" + gang if gang != "" and ap.has_animation("Rennen_" + gang) else "Rennen"
			var gn := "Gehen_" + gang if gang != "" and ap.has_animation("Gehen_" + gang) else "Gehen"
			liste = [["Stehen+Schild", "Stehen", 0.0], ["Gehen+Schild", gn, HeldFigur.TAKT_GEHEN], ["Rennen+Schild", rn, HeldFigur.TAKT_RENNEN]]
		# geduckt (Schleichen, schleich-bewegungen.bin): zuletzt, danach wird die Figur verworfen
		var mit := "+Schild" if waffen else ""
		var aufrecht := -1.0   # Abstand zum Rücken im Stehen, das Maß für geduckt
		var geduckt := {}   # Bewegung -> Messung, für die Gegenprobe
		if ap.has_animation(SCHLEICH_STAND) and ap.has_animation(HeldFigur.SCHLEICH_GANG):
			liste.append(["Schleichen stehen" + mit, SCHLEICH_STAND, 0.0])
			liste.append(["Schleichen gehen" + mit, HeldFigur.SCHLEICH_GANG, float(ap.get_animation(HeldFigur.SCHLEICH_GANG).get_meta("m_je_s", 0.0))])
		else: pruefe(false, "%s: geduckte Bewegungen fehlen (schleich-bewegungen.bin)" % k)
		if not nur_das.is_empty(): liste = liste.filter(func(e: Array) -> bool: return nur_das.any(func(t: Variant) -> bool: return String(e[0]).begins_with(String(t))))
		if not liste.any(func(e: Array) -> bool: return String(e[1]) == "Stehen") and liste.any(func(e: Array) -> bool: return String(e[0]).begins_with("Schleichen")):
			aufrecht = float((await _miss(m, sk, ap, "Stehen", 0.0, tuch, koerper, deckt, innen, saum, false))["ruecken_mm"])
			print("%-22s %-16s Abstand zum Rücken %5.1f mm" % [k, "aufrecht", aufrecht])
		for e in liste:
			var r := await _miss(m, sk, ap, String(e[1]), float(e[2]), tuch, koerper, deckt, innen, saum, waffen)
			_zeile(k, String(e[0]), r)
			if String(e[1]) == "Stehen": aufrecht = float(r["ruecken_mm"])
			if String(e[0]) == "Rennen": pruefe(float(r["schwung_cm"]) > 1.0, "%s: das Tuch schwingt im Rennen nicht (%.1f cm)" % [k, r["schwung_cm"]])
			# die Beruhigung im Hieb (feder.hieb) greift nur dort: im Stehen, Gehen und Rennen schwingt das Tuch ganz frei
			var halt := float(sk.get_node("CapeDrape").halt)
			pruefe((halt > 0.0) == (String(e[0]) == "Hieb"), "%s %s: Beruhigung des Hiebs %.2f" % [k, e[0], halt])
			# der Fall für das Schleichen (fall.schleichen) greift nur in seinen Bewegungen; geduckt steht das Tuch nicht ab, bleibt über dem
			# Boden, der Schild liegt darauf
			var duck := float(sk.get_node("CapeDrape").duck)
			var sl: Dictionary = (Umhang.daten()["fall"] as Dictionary).get("schleichen", {})
			var faellt: bool = (sl.get("bewegungen", []) as Array).any(func(t: Variant) -> bool: return String(e[1]).contains(String(t)))
			pruefe((duck > 0.0) == faellt, "%s %s: Fall des Schleichens %.2f" % [k, e[0], duck])
			if String(e[0]).begins_with("Schleichen"):
				var pr: Dictionary = Umhang.daten()["pruefung"]
				pruefe(float(r["ab_grad"]) <= float(pr["schleichen_ab_grad"]), "%s %s: Tuch steht %.1f Grad vom Lot ab, Grenze %.1f" % [k, e[0], r["ab_grad"], float(pr["schleichen_ab_grad"])])
				pruefe(float(r["boden_cm"]) >= float(pr["schleichen_boden_cm"]), "%s %s: Saum %.1f cm über dem Boden, Grenze %.1f" % [k, e[0], r["boden_cm"], float(pr["schleichen_boden_cm"])])
				if waffen: pruefe(float(r["spalt_mm"]) <= float(pr["schleichen_schild_spalt_mm"]), "%s %s: Schild %.0f mm über dem Tuch, Grenze %.0f" % [k, e[0], r["spalt_mm"], float(pr["schleichen_schild_spalt_mm"])])
				var weit := aufrecht * float(pr["schleichen_ruecken_anteil"])   # Maß ist derselbe Körper im Stehen: Kapuze, Zopf und Taille stellen das Tuch verschieden weit ab
				pruefe(aufrecht > 0.0 and float(r["ruecken_mm"]) <= weit, "%s %s: Tuch %.0f mm vom oberen Rücken weg, Grenze %.0f" % [k, e[0], r["ruecken_mm"], weit])
				pruefe(float(r["knick_grad"]) <= float(pr["schleichen_knick_grad"]), "%s %s: Tuch knickt um %.0f Grad, Grenze %.0f" % [k, e[0], r["knick_grad"], float(pr["schleichen_knick_grad"])])
				geduckt[String(e[1])] = r
		# Gegenprobe: ohne fall.schleichen (Stand vor dem 30.12.) liegt das Tuch geduckt nicht am Rücken an, im Gehen steht es weiter ab
		if k == "HUMAN_M" and not waffen and geduckt.size() == 2:
			var fall := sk.get_node("CapeDrape")
			ap.play("Stehen", 0.0)
			while fall.duck > 0.0: await process_frame   # erst ausblenden, sonst bliebe die weiche Feder
			var fw: Dictionary = (fall.werte as Dictionary).duplicate()
			fw.erase("schleichen")
			fall.werte = fw
			var pr: Dictionary = Umhang.daten()["pruefung"]
			for bew: String in geduckt:
				var rg := await _miss(m, sk, ap, bew, float(ap.get_animation(bew).get_meta("m_je_s", 0.0)) if bew == HeldFigur.SCHLEICH_GANG else 0.0, tuch, koerper, deckt, innen, saum, false)
				print("%-22s %-16s Fall %5.1f Grad  Abstand zum Rücken %5.1f mm  Knick %4.1f Grad (Gegenprobe ohne fall.schleichen)" % [k, bew, rg["ab_grad"], rg["ruecken_mm"], rg["knick_grad"]])
				pruefe(float(rg["ruecken_mm"]) > aufrecht * float(pr["schleichen_ruecken_anteil"]), "%s %s Gegenprobe: ohne fall.schleichen liegt das Tuch auch an (%.0f mm)" % [k, bew, rg["ruecken_mm"]])
				if bew == HeldFigur.SCHLEICH_GANG: pruefe(float(rg["ab_grad"]) - float(geduckt[bew]["ab_grad"]) >= float(pr["schleichen_gewinn_grad"]), "%s Gegenprobe: ohne fall.schleichen steht das Tuch nicht weiter ab (%.1f statt %.1f Grad)" % [k, rg["ab_grad"], geduckt[bew]["ab_grad"]])
		# danach steht er wieder auf: das Tuch hängt wie zuvor, der Schild sitzt genau an seinem alten Platz
		if geduckt.size() == 2:
			var brett := (sk.get_node("RueckenSchild") as Node3D).get_child(0) as Node3D if waffen else null
			pruefe(brett == null or not brett.transform.is_equal_approx(schild_auf), "%s: der Schild geht geduckt nicht mit" % k)
			var ra := await _miss(m, sk, ap, "Stehen", 0.0, tuch, koerper, deckt, innen, saum, waffen)
			pruefe(absf(float(ra["ruecken_mm"]) - aufrecht) < 2.0 and float(sk.get_node("CapeDrape").duck) == 0.0, "%s nach dem Schleichen: Tuch %.1f mm vom oberen Rücken, vorher %.1f" % [k, ra["ruecken_mm"], aufrecht])
			pruefe(brett == null or brett.transform.is_equal_approx(schild_auf), "%s nach dem Schleichen: Schild nicht am alten Platz" % k)
		sk.skeleton_updated.disconnect(_nach_update)
		_sk = null
		m.queue_free()
		await process_frame

## K1-058: TEIL=i/n rechnet nur jeden n-ten Körper (godot.yml hat je Teil eine Zeile; am Stück lag der Test an seiner Zeitgrenze und
## schlug zufällig an). Ohne TEIL und im Kerntest, der nur die erste Zeile je Test nimmt, läuft alles
func _teil() -> Array:
	var z := OS.get_environment("TEIL").split("/")
	return [int(z[0]) - 1, int(z[1])] if z.size() == 2 and OS.get_environment("KERNTEST") != "1" else [0, 1]


func _lauf() -> void:
	var teil := _teil()
	var nr := -1
	var gemessen := 0
	teil1()
	if not HauptmenueHelden.da() or not FileAccess.file_exists("res://daten/kampf-bewegungen.bin"):
		# nur im Kerntest am Rechner darf die Messung fehlen (logik.py KERNTEST); am Bauserver nach dem Bau ist das Fehlen ein Fehler
		pruefe(OS.get_environment("KERNTEST") == "1", "gebaute Helden oder kampf-bewegungen.bin fehlen: Teil 2 (Messung an zehn Körpern) lief nicht")
		print("UMHANG552 %d Fehler (ohne Kauf, nur Teil 1)" % fehler)
		quit(1 if fehler else 0)
		return
	if FileAccess.file_exists(GRENZEN):
		var j = JSON.parse_string(FileAccess.get_file_as_string(GRENZEN))
		if j is Dictionary: grenzen = j
	Beute.plaetze_aus_probe = []
	var nur := ""; var bew_nur := []   # --bew=Schleichen: am Rechner nur die Messungen, deren Name so beginnt
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--nur="): nur = a.substr(6)
		if a.begins_with("--bew="): bew_nur = [a.substr(6)]
		if a.begins_with("--schnitt="): Umhang.schnitt_probe = a.substr(10)
	pruefe(Umhang.schnitt_probe == "" or Umhang.daten()["schnitte"].has(Umhang.schnitt_probe), "Schnitt %s unbekannt" % Umhang.schnitt_probe)
	var t0 := Time.get_ticks_msec()
	# Wachsoldat an allen Völkern, die übrigen Herkünfte am Menschen (jede Tracht einmal je Geschlecht); --trachten: alles (50 Körper)
	for hk in ["Wachsoldat", "Zauberlehrling", "Jägerkind", "Klosterschüler", "Wanderer"]:
		for v in VOELKER:
			# dazu nur einzelne Messungen, wo sie auf dem Bauserver sonst ungeprüft blieben (AUCH)
			var nur_das: Array = [] if "--trachten" in args or hk == "Wachsoldat" or v[0] == "HUMAN" else (AUCH.get(hk, {}) as Dictionary).get(v[0], [])
			if hk != "Wachsoldat" and v[0] != "HUMAN" and not "--trachten" in args and nur_das.is_empty(): continue
			for g in ["M", "W"]:
				if nur != "" and not ("%s_%s" % [v[0], g]).begins_with(nur): continue
				nr += 1
				if nr % int(teil[1]) != int(teil[0]): continue
				gemessen += 1
				await _koerper(v, g, hk, nur_das if bew_nur.is_empty() else bew_nur)
	print("WERTE552 " + JSON.stringify(werte))
	if Umhang.schnitt_probe == "" and nur == "" and bew_nur.is_empty():   # nach WERTE552: die Grenzen gehören dem heutigen Umhang
		var heute := werte.duplicate()
		for s: String in Umhang.daten()["schnitte"]:
			nr += 1
			if nr % int(teil[1]) != int(teil[0]): continue
			gemessen += 1
			Umhang.schnitt_probe = s
			await _koerper(VOELKER[0], "M", "Wachsoldat", SCHNITT_AUCH)
		Umhang.schnitt_probe = ""
		werte = heute
	pruefe(gemessen > 0, "Teil %s: nichts gemessen" % OS.get_environment("TEIL"))
	if "--schreiben" in args and Umhang.schnitt_probe == "" and int(teil[1]) == 1:
		var f := FileAccess.open(GRENZEN, FileAccess.WRITE)
		# nur was über 0 liegt (Rest an Robe, Kapuze und Schulterstück), nur die drei Zählwerte; alles andere bleibt bei Grenze 0
		var rest := {}
		for n in werte:
			var w: Array = (werte[n] as Array).slice(0, 3)
			var alt_e: Variant = grenzen.get(n)
			if alt_e is Dictionary and (alt_e as Dictionary).has("u2k_mm"): rest[n] = {"ecken": w, "u2k_mm": alt_e["u2k_mm"]}
			elif w.max() > 0: rest[n] = w
		f.store_string(JSON.stringify(rest, "\t", true) + "\n")
		print("UMHANG552 Grenzen geschrieben")
	print("UMHANG552 %d s, %d Körper (Teil %d von %d)" % [(Time.get_ticks_msec() - t0) / 1000, gemessen, int(teil[0]) + 1, int(teil[1])])
	print("UMHANG552 %d Fehler" % fehler)
	quit(1 if fehler else 0)
