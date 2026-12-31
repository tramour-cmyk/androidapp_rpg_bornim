# K1-093 (Wiederherstellung des Wolfsprungs nach 760 fuer den Ebene-Kampf):
# Der Kaufwolf und Grimmzahn (kaufwolf.py) besitzen keinen eigenen Sprungbiss in der Quelle (Sprung = Biss auf der Stelle).
# Hier entsteht einmalig je Figur die Bewegung „Sprungbiss“ aus dem vorhandenen Satz:
#   Hocke (Ducken) -> gestreckte Galopp-Phase aus „Rennen“ (bzw. „Sprung“/„Gehen“) -> „Biss“ so zeitgesteuert,
#   dass die Schnauze exakt im Aufkommen (t_land = duck_s + flug_s) zuschnappt und die Bewegung sauber auslaeuft.
# Alle Zahlen liegen in res://daten/wolf_sprung.json.
extends RefCounted

const DATEN_PFAD := "res://daten/wolf_sprung.json"
const PFOTEN := ["vpfoteL", "vpfoteR", "hpfoteL", "hpfoteR"]
static var _daten_cache: Dictionary = {}


static func daten() -> Dictionary:
	if _daten_cache.is_empty() and FileAccess.file_exists(DATEN_PFAD):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEN_PFAD))
		if j is Dictionary:
			_daten_cache = j as Dictionary
	return _daten_cache


static func duck_s() -> float:
	return float(daten().get("duck_s", 0.28))


static func flug_s() -> float:
	return float(daten().get("flug_s", 0.52))


static func bauen(lib: AnimationLibrary, sk: Skeleton3D, biss_t: float, tempo_biss: float, fps: float, skala: float) -> Dictionary:
	var d: Dictionary = daten()
	if d.is_empty() or lib == null or not lib.has_animation("Biss"):
		return {}
	var biss := lib.get_animation("Biss")
	var lauf := lib.get_animation("Rennen") if lib.has_animation("Rennen") else (lib.get_animation("Sprung") if lib.has_animation("Sprung") else (lib.get_animation("Gehen") if lib.has_animation("Gehen") else biss))
	var hocke := lib.get_animation("Hocke") if lib.has_animation("Hocke") else biss
	var tb := maxf(tempo_biss, 0.1)
	biss_t = clampf(biss_t, 0.0, biss.length)
	var t_ab := float(d["duck_s"])
	var t_flug := float(d["flug_s"])
	var t_land := t_ab + t_flug
	var laenge := t_land + (biss.length - biss_t) / tb
	var t_str := _gestreckt(lauf, sk)
	var spur := {}
	var quellen := [biss, lauf, hocke]
	for q in quellen.size():
		var a: Animation = quellen[q]
		for t in a.get_track_count():
			var ty := a.track_get_type(t)
			if ty != Animation.TYPE_ROTATION_3D and ty != Animation.TYPE_POSITION_3D and ty != Animation.TYPE_SCALE_3D:
				continue
			var key := "%s|%d" % [a.track_get_path(t), ty]
			if not spur.has(key):
				spur[key] = [a.track_get_path(t), ty, -1, -1, -1]
			spur[key][2 + q] = t
	var an := Animation.new()
	an.length = laenge
	an.loop_mode = Animation.LOOP_NONE
	var anim_fps := float(d.get("fps", 30.0))
	var ab_vor := float(d["ab_vor_s"])
	var ab_nach := float(d["ab_nach_s"])
	var biss_vor := float(d["biss_vor_s"])
	var biss_da := float(d["biss_da_s"])
	var n := int(ceil(laenge * anim_fps))
	for key: String in spur:
		var e: Array = spur[key]
		var ty: int = e[1]
		var ti := an.add_track(ty)
		an.track_set_path(ti, e[0])
		an.track_set_interpolation_type(ti, Animation.INTERPOLATION_LINEAR)
		for i in n + 1:
			var t := minf(i / anim_fps, laenge)
			var sb := clampf(biss_t - (t_land - t) * tb, 0.0, biss.length)
			var w_str := smoothstep(t_ab - ab_vor, t_ab + ab_nach, t)
			var w_biss := smoothstep(t_land - biss_vor, t_land - biss_da, t)
			var vb: Variant = _wert(biss, e[2], ty, sb)
			var vh: Variant = _wert(hocke, e[4], ty, 0.0)
			var vs: Variant = _wert(lauf, e[3], ty, t_str)
			if vb == null:
				vb = vs if vs != null else vh
			if vh == null:
				vh = vb
			if vs == null:
				vs = vb
			var v: Variant = _misch(_misch(vh, vs, w_str, ty), vb, w_biss, ty)
			match ty:
				Animation.TYPE_ROTATION_3D: an.rotation_track_insert_key(ti, t, v)
				Animation.TYPE_POSITION_3D: an.position_track_insert_key(ti, t, v)
				Animation.TYPE_SCALE_3D: an.scale_track_insert_key(ti, t, v)
	if lib.has_animation("Sprungbiss"):
		lib.remove_animation("Sprungbiss")
	lib.add_animation("Sprungbiss", an)
	var satz_m := float(d["satz_soll_m"])
	var w := []
	for i in int(round(laenge * fps)) + 1:
		var s := clampf((i / fps - t_ab) / t_flug, 0.0, 1.0)
		w.append([0.0, satz_m / maxf(skala, 0.01) * s])
	return {"weg": w, "biss_t": t_land, "laenge": laenge, "duck_s": t_ab, "flug_s": t_flug}


static func flug(t: float) -> float:
	var d := daten()
	return clampf((t - float(d["duck_s"])) / maxf(float(d["flug_s"]), 0.01), 0.0, 1.0)


static func zurueck(t: float) -> float:
	var d := daten()
	return smoothstep(0.0, maxf(float(d["duck_s"]) * 0.85, 0.01), t)


static func hoehe(t: float, weite: float, skala := 1.0) -> float:
	var s := flug(t)
	return _scheitel(weite, skala) * 4.0 * s * (1.0 - s)


static func neigung(t: float, weite: float, skala := 1.0) -> float:
	var d := daten()
	var s := flug(t)
	if s <= 0.0 or s >= 1.0 or weite < 0.05:
		return 0.0
	var rand := smoothstep(0.0, float(d["rand_an_s"]), s) * (1.0 - smoothstep(float(d["rand_aus_s"]), 1.0, s))
	return -atan2(_scheitel(weite, skala) * 4.0 * (1.0 - 2.0 * s), weite) * float(d["neigung"]) * rand


static func _scheitel(weite: float, skala: float) -> float:
	var d := daten()
	var bezug := maxf(float(d["bezug_weite_m"]) * maxf(skala, 0.1), 0.1)
	return float(d["hoch_m"]) * maxf(skala, 0.1) * sqrt(clampf(weite / bezug, float(d["k_min"]), float(d["k_max"])))


static func _wert(a: Animation, spur: int, ty: int, t: float) -> Variant:
	if spur < 0:
		return null
	match ty:
		Animation.TYPE_ROTATION_3D: return a.rotation_track_interpolate(spur, t)
		Animation.TYPE_POSITION_3D: return a.position_track_interpolate(spur, t)
		Animation.TYPE_SCALE_3D: return a.scale_track_interpolate(spur, t)
	return null


static func _misch(a: Variant, b: Variant, w: float, ty: int) -> Variant:
	if ty == Animation.TYPE_ROTATION_3D:
		return (a as Quaternion).slerp(b, w)
	return (a as Vector3).lerp(b, w)


static func _gestreckt(lauf: Animation, sk: Skeleton3D) -> float:
	if sk == null:
		return lauf.length * 0.25
	var pf := []
	for nm: String in PFOTEN:
		pf.append(sk.find_bone(nm))
	if pf.has(-1):
		return lauf.length * 0.25
	var dreh := {}
	var ort := {}
	for t in lauf.get_track_count():
		var p := lauf.track_get_path(t)
		if p.get_subname_count() < 1:
			continue
		var b := sk.find_bone(String(p.get_subname(0)))
		if b < 0:
			continue
		if lauf.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			dreh[b] = t
		elif lauf.track_get_type(t) == Animation.TYPE_POSITION_3D:
			ort[b] = t
	var best_t := 0.0
	var best := -INF
	var schritte := maxi(8, int(lauf.length * 30.0))
	for i in schritte:
		var t := lauf.length * i / schritte
		var g := {}
		var o := []
		for b: int in pf:
			o.append(_global(sk, b, t, lauf, dreh, ort, g).origin)
		var d: float = ((o[0] + o[1]) * 0.5).distance_to((o[2] + o[3]) * 0.5)
		if d > best:
			best = d
			best_t = t
	return best_t


static func _global(sk: Skeleton3D, b: int, t: float, a: Animation, dreh: Dictionary, ort: Dictionary, g: Dictionary) -> Transform3D:
	if g.has(b):
		return g[b]
	var r := sk.get_bone_rest(b)
	var q: Quaternion = a.rotation_track_interpolate(dreh[b], t) if dreh.has(b) else r.basis.get_rotation_quaternion()
	var p: Vector3 = a.position_track_interpolate(ort[b], t) if ort.has(b) else r.origin
	var x := Transform3D(Basis(q).scaled(r.basis.get_scale()), p)
	var e := sk.get_bone_parent(b)
	if e >= 0:
		x = _global(sk, e, t, a, dreh, ort, g) * x
	g[b] = x
	return x
