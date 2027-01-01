extends SceneTree
# Vergleichstest „mit Speicher gegen frisch“ + Schicht-Whitelist für _mit_schichten() in figur.gd.
# Prüft während des Kampfs jeden Cache-Treffer gegen eine frische Schichtauswertung (Abweichung > 1 mm
# -> CACHE_DIFF -> rot) und alle SkeletonModifier3D-Kinder gegen die bekannte Liste (unbekannte Schicht
# -> FEHLER UNBEKANNTE_SCHICHT -> rot). Die zwei Schichten des Umhangs (umhang.gd: CapeDrape, CapeSpring) stehen nicht auf der Liste:
# _mit_schichten() rechnet die Feder gar nicht mit. Sie gelten nur, wenn dieser Lauf an jedem Gerüst selbst nachweist, dass sie
# ausschließlich Umhangknochen (cape_…) ändern: Lage aller übrigen Knochen vor und nach der Schicht, in jedem Durchlauf, auf den
# Wert gleich; sonst FEHLER SCHICHT_BEWEGT_KOERPER, ohne eine einzige Messung FEHLER SCHICHT_UNGEMESSEN -> rot.
# GEGENPROBE=1: statt CapeDrape läuft eine Schicht, die den rechten Oberarm dreht; der Lauf ist nur grün, wenn der Test sie meldet. Ohne gebaute Gerüste (leeres Repo ohne Modelle): übersprungen (exit 0).
# Aufruf: BILDER=1200 KLASSE=FIGHTER SOELDNER=FIGHTER GEGNER=GOBLINS SAAT=1 godot --headless --path godot --fixed-fps 60 -s res://tests/schichten_cache_vergleich.gd

const Probe = preload("res://kampf/probe.gd")
const Figur = preload("res://kampf/figur.gd")
const Leute = preload("res://skripte/leute.gd")
const HeldFigur = preload("res://skripte/heldfigur.gd")
const Figurenprobe = preload("res://skripte/figurenprobe.gd")
const Umhang = preload("res://skripte/umhang.gd")

const BEKANNTE_SCHICHTEN_PFADE: Array[String] = [
	"res://kampf/atem.gd",
	"res://kampf/atem_tier.gd",
	"res://kampf/ausholen.gd",
	"res://kampf/faustgriff.gd",
	"res://kampf/feste_faust.gd",
	"res://kampf/klinge_tief.gd",
	"res://kampf/kopfdreh.gd",
	"res://kampf/pfotenhalt.gd",
	"res://kampf/schuss.gd",
	"res://kampf/stoss_hoehe.gd",
	"res://kampf/trittfest.gd",
	"res://kampf/zwei_stuetzhand.gd",
]

var _umhang: Dictionary = {}   # "Figur|Gerüst|Schicht" -> [Durchläufe gemessen, Durchläufe mit geändertem Körperknochen, erster Knochen]


## Gegenprobe: gibt sich als Fall des Umhangs aus und dreht einen Körperknochen
class FalscherFall extends Umhang.Fall:
	func _process_modification() -> void:
		var sk: Skeleton3D = get_skeleton()
		var b: int = sk.find_bone("upperarm_r")
		sk.set_bone_pose_rotation(b, sk.get_bone_pose_rotation(b) * Quaternion(Vector3.RIGHT, 0.1))


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, vorgabe: String) -> String:
	var v: String = OS.get_environment(n)
	return v if v != "" else vorgabe


func _schicht_bekannt(c: SkeletonModifier3D) -> bool:
	if c is Figur.ArmHold or c is Figur.SchildFaust or c is Leute.KopfDreher or c is HeldFigur.Haltung or c is Figurenprobe.KopfHeben:
		return true
	var sc: Script = c.get_script() as Script
	if sc == null:
		return false
	return BEKANNTE_SCHICHTEN_PFADE.has(sc.resource_path)


func _ist_umhang(c: SkeletonModifier3D) -> bool:
	return (c.name == "CapeDrape" and c is Umhang.Fall) or (c.name == "CapeSpring" and c is SpringBoneSimulator3D and c.get_script() == null)


func _koerper_lagen(sk: Skeleton3D) -> Dictionary:
	var r: Dictionary = {}
	for b: int in sk.get_bone_count():
		var n: String = sk.get_bone_name(b)
		if not n.begins_with("cape_"):
			r[n] = [sk.get_bone_pose(b), sk.get_bone_global_pose(b)]
	return r


## Hört an jeder Schicht jedes Gerüsts mit Umhang mit, auch an später angehängten: der Stand nach der vorigen Schicht ist der Stand vor
## der nächsten
func _umhang_beobachten(kf: Variant) -> void:
	for id: String in kf.figures:
		var f: Variant = kf.figures[id]
		if not is_instance_valid(f) or f.model == null:
			continue
		var sk: Skeleton3D = f._find(f.model, "Skeleton3D") as Skeleton3D
		if sk == null or sk.has_meta("umhang_beobachtet") or not (sk.has_node("CapeDrape") or sk.has_node("CapeSpring")):
			continue
		sk.set_meta("umhang_beobachtet", true)
		if OS.get_environment("GEGENPROBE") == "1" and sk.has_node("CapeDrape"):
			sk.get_node("CapeDrape").free()
			var falsch: FalscherFall = FalscherFall.new()
			falsch.name = "CapeDrape"
			sk.add_child(falsch)
			sk.move_child(falsch, sk.get_node("CapeSpring").get_index())
		var stand: Dictionary = {}
		for c: Node in sk.get_children():
			_mithoeren(id, sk, c, stand)
		sk.child_entered_tree.connect(func(c: Node) -> void: _mithoeren(id, sk, c, stand))


func _mithoeren(id: String, sk: Skeleton3D, c: Node, stand: Dictionary) -> void:
	var sm: SkeletonModifier3D = c as SkeletonModifier3D
	if sm == null:
		return
	var k: String = "%s|%d|%s" % [id, sk.get_instance_id(), sm.name]
	var umhang: bool = _ist_umhang(sm)
	if umhang:
		_umhang[k] = [0, 0, ""]
	sm.modification_processed.connect(func() -> void:
		var jetzt: Dictionary = _koerper_lagen(sk)
		if umhang and stand.has("lagen"):
			var e: Array = _umhang[k]
			e[0] += 1
			for n: String in jetzt:
				if jetzt[n] != stand["lagen"][n]:
					e[1] += 1
					if e[2] == "":
						e[2] = n
					break
		stand["lagen"] = jetzt)


func _umhang_urteil() -> int:
	var fehler: int = 0
	for k: String in _umhang:
		var e: Array = _umhang[k]
		var t: PackedStringArray = k.split("|")
		if int(e[0]) == 0:
			print("FEHLER SCHICHT_UNGEMESSEN|%s|%s" % [t[0], t[2]])
			fehler += 1
		elif int(e[1]) > 0:
			print("FEHLER SCHICHT_BEWEGT_KOERPER|%s|%s|%s|%d von %d Durchläufen" % [t[0], t[2], e[2], e[1], e[0]])
			fehler += 1
		else:
			print("CACHE_VERGLEICH_UMHANG|%s|%s|Durchläufe=%d|Körperknochen unverändert" % [t[0], t[2], e[0]])
	return fehler


func _pruefe_schichten(kf: Variant, gemeldet: Dictionary) -> Vector2i:
	var skelette: int = 0
	var fehler: int = 0
	for id: String in kf.figures:
		var f: Variant = kf.figures[id]
		if not is_instance_valid(f) or f.model == null:
			continue
		var sk: Skeleton3D = f._find(f.model, "Skeleton3D") as Skeleton3D
		if sk == null:
			continue
		skelette += 1
		for ch: Node in sk.get_children():
			if not (ch is SkeletonModifier3D):
				continue
			var sm: SkeletonModifier3D = ch as SkeletonModifier3D
			if _schicht_bekannt(sm) or _umhang.has("%s|%d|%s" % [id, sk.get_instance_id(), sm.name]):
				continue
			var sc: Script = sm.get_script() as Script
			var pfad: String = sc.resource_path if sc != null else "(ohne Skript)"
			var k: String = "%s|%s|%s" % [id, sm.name, pfad]
			if not gemeldet.has(k):
				gemeldet[k] = true
				print("FEHLER UNBEKANNTE_SCHICHT|%s|%s|%s" % [id, sm.name, pfad])
				fehler += 1
	return Vector2i(skelette, fehler)


func _lauf() -> void:
	var max_bilder: int = int(OS.get_environment("BILDER"))
	if max_bilder <= 0:
		print("FEHLER BILDER-Umgebungsvariable fehlt oder <= 0")
		quit(1)
		return

	Figur.cache_pruefen = true
	Figur.cache_pruef_treffer = 0
	Figur.cache_pruef_neu = 0
	Figur.cache_pruef_ueber_1mm = 0
	Figur.cache_pruef_ueber_2cm = 0
	Figur.cache_pruef_max_m = 0.0

	var p: Node = Probe.new()
	p.set("hero_cls", _env("KLASSE", "FIGHTER"))
	var sld: String = OS.get_environment("SOELDNER")
	p.set("ohne_soeldner", sld == "")
	p.set("merc_cls", sld if sld != "" else "FIGHTER")
	p.set("foe", _env("GEGNER", "GRAK"))
	root.add_child(p)
	await process_frame
	p.call("_start", int(_env("SAAT", "1")))
	for i: int in 12:
		await process_frame

	var kf: Variant = p.get("fight")
	var m: Variant = kf.mars
	for f: Variant in m.all:
		if f.side == "PARTY":
			f.auto = true
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()

	var unbekannt: int = 0
	var max_skelette: int = 0
	var gemeldet: Dictionary = {}
	_umhang_beobachten(kf)
	var r0: Vector2i = _pruefe_schichten(kf, gemeldet)
	max_skelette = maxi(max_skelette, r0.x)
	unbekannt += r0.y

	var n: int = 0
	var zuege: int = 0
	while n < max_bilder:
		await process_frame
		n += 1
		_umhang_beobachten(kf)
		if n % 60 == 0:
			var ri: Vector2i = _pruefe_schichten(kf, gemeldet)
			max_skelette = maxi(max_skelette, ri.x)
			unbekannt += ri.y
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		if m.outcome != "ONGOING":
			break
		kf.go_on()
		zuege += 1
	var re: Vector2i = _pruefe_schichten(kf, gemeldet)
	max_skelette = maxi(max_skelette, re.x)
	unbekannt += re.y

	if max_skelette == 0:
		print("CACHE_VERGLEICH|übersprungen (keine Gerüste)|bilder=%d|zuege=%d|ausgang=%s" % [n, zuege, str(m.outcome)])
		quit(0)
		return

	var umhang_fehler: int = _umhang_urteil()
	if OS.get_environment("GEGENPROBE") == "1":
		var bewegt: bool = _umhang.values().any(func(e: Array) -> bool: return int(e[1]) > 0)
		print("CACHE_VERGLEICH_GEGENPROBE|%s" % ("rot gemeldet wie verlangt" if bewegt else "FEHLER nicht gemeldet"))
		quit(0 if bewegt else 1)
		return

	var ok: bool = umhang_fehler == 0 and Figur.cache_pruef_treffer > 0 and Figur.cache_pruef_ueber_1mm == 0 and Figur.cache_pruef_ueber_2cm == 0 and unbekannt == 0
	print("CACHE_VERGLEICH|treffer=%d|neu=%d|ueber_1mm=%d|ueber_2cm=%d|unbekannt=%d|max_m=%.7f|bilder=%d|zuege=%d|ausgang=%s" % [
		Figur.cache_pruef_treffer, Figur.cache_pruef_neu, Figur.cache_pruef_ueber_1mm,
		Figur.cache_pruef_ueber_2cm, unbekannt, Figur.cache_pruef_max_m, n, zuege, str(m.outcome)])
	quit(0 if ok else 1)
