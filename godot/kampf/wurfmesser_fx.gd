# Wurfmesser-3D-Flugbild (Chef 28.12., 15:46; Bello 15:47/22:55).
# Nutzt die abgenommenen Eigenbau-Modelle (throwing_knife.bin / throwing_knife_magpies.bin),
# die von eigenbau_waffe.py nach res://kampf/daten/ gelegt werden. Alle Zahlen stammen aus
# res://regeln/wurf_held.json. Nur Bild: keine Regel-, Treffer- oder Schadensrechnung.
# 100 % matt (kein EMISSION/unshaded/fog_disabled), kompatibel mit Forward Mobile & tusche_licht.
extends Node3D

const ModellSpeicher = preload("res://skripte/modellspeicher.gd")
const REGEL := "res://regeln/wurf_held.json"
const MESSER_STD := "throwing_knife"
const MESSER_ELSTERN := "throwing_knife_magpies"
## Testausgabe im Spiel standardmäßig aus (nur über Schalter oder WURFMESSER_DBG=1)
static var debug_log := false
static var _regel: Dictionary = {}

var _modell: Node3D = null
var _spur_mi: MeshInstance3D = null
var _spur_im: ImmediateMesh = null
var _spur_mat: StandardMaterial3D = null
var _spur_verlauf: Array[Dictionary] = []
var _spur_alter := 0.0
var _spur_nachkling := -1.0
var _funken: Array[Dictionary] = []
var _funken_parent: Node3D = null

var _aktiv := false
var _phase := "" # "flug", "steckt", "abprall", "fertig"
var _t := 0.0
var _flug_s := 0.0
var _bogen_m := 0.0
var _start := Vector3.ZERO
var _ziel := Vector3.ZERO
var _ziel_fig: Node3D = null
var _abwehr_node: Node3D = null
var _raum: Node3D = null
var _ziel_sk: Skeleton3D = null
var _ziel_bone_idx := -1
var _ziel_grip_offset_lokal := Vector3.ZERO
var _ziel_basis_lokal := Basis.IDENTITY
var _ziel_tot_off_lokal := Vector3.ZERO
var _ziel_tot_basis_lokal := Basis.IDENTITY
var _ziel_hat_bindung := false
var _dir := Vector3.FORWARD
var _umdrehungen := 0.0
var _ist_treffer := false
var _ist_elstern := false
var _ist_abprall := false
var _ist_boden := false
var _abprall_start := Vector3.ZERO
var _abprall_vel := Vector3.ZERO
var _abprall_basis := Basis.IDENTITY
var _abprall_auf_boden := false
var _abprall_boden_t := 0.0
var _abprall_liege_basis := Basis.IDENTITY
var _end_basis := Basis.IDENTITY
var _st_dir := Vector3.FORWARD
var _spitze_y := 0.0
var _flug_end_grip := Vector3.ZERO
var _end_grip := Vector3.ZERO
var _steckt_s := 0.0
var _fade_s := 0.0
var _t_tot := 0.0
var _skala := 1.0
var _cfg: Dictionary = {}
var _basis_mats: Array[StandardMaterial3D] = []
var _ziel_tot := false


static func lade_regel() -> Dictionary:
	if _regel.is_empty() and FileAccess.file_exists(REGEL):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGEL))
		if j is Dictionary:
			_regel = j
	return _regel


static func flug_daten() -> Dictionary:
	return lade_regel().get("flug", {}) as Dictionary


static func flug_dauer_ms() -> float:
	var d := flug_daten()
	if not d.has("dauer_ms"):
		push_error("wurf_held.json flug.dauer_ms fehlt")
		return 0.0
	return float(d["dauer_ms"])


func _f(key: String) -> float:
	if not _cfg.has(key):
		push_error("wurf_held.json flug.%s fehlt" % key)
		return 0.0
	return float(_cfg[key])


func _s(key: String) -> String:
	if not _cfg.has(key):
		push_error("wurf_held.json flug.%s fehlt" % key)
		return ""
	return String(_cfg[key])


## Berechnet den exakten Einschlagpunkt an der Ziel-Oberfläche (Brust über treffpunkt_fern bzw.
## Schild-Vorderseite in Wurfrichtung). Gemeinsame Quelle für kampfort.gd und Prüf-/Film-Skripte.
static func berechne_ziel(raum: Node3D, start_p: Vector3, tf: Node3D, art: String, deckung_p: Vector3, abwehr_node: Node3D) -> Vector3:
	var cfg := flug_daten()
	if art == "deckung":
		return deckung_p
	if art == "abwehr" and abwehr_node != null and is_instance_valid(abwehr_node):
		var sc: Vector3 = raum.to_local(abwehr_node.global_position)
		var zum_werfer := Vector3(start_p.x - sc.x, 0.0, start_p.z - sc.z)
		var off := float(cfg.get("abwehr_flaeche_m", 0.0))
		if zum_werfer.length() > 0.01:
			return sc + zum_werfer.normalized() * off
		return sc
	if art == "treffer" and tf != null and is_instance_valid(tf):
		var tk_map: Dictionary = cfg.get("treff_knochen_je_art", {}) as Dictionary
		if not tk_map.is_empty():
			for art_k: String in _ziel_art_keys(tf):
				if tk_map.has(art_k):
					var tk: Dictionary = tk_map[art_k] as Dictionary
					var bp: Variant = _knochen_pos_von_name(tf, String(tk.get("knochen", "")))
					if bp is Vector3:
						var b_loc: Vector3 = raum.to_local(bp as Vector3)
						var zum_t := Vector3(start_p.x - b_loc.x, 0.0, start_p.z - b_loc.z)
						var dir_t := zum_t.normalized() if zum_t.length() > 0.01 else Vector3.FORWARD
						return b_loc + dir_t * float(tk.get("vor_m", 0.0)) + Vector3.UP * float(tk.get("hoch_m", 0.0))
	if art == "treffer" and tf != null and is_instance_valid(tf) and tf.has_method("treffpunkt_fern"):
		# Horizontal auf Brusthöhe messen (nicht schräg von der erhobenen Wurfhand, sonst landet es am Kinn/Hals!)
		var hoehe_t := maxf(0.5, float((tf.call("head") as Vector3).y) - tf.position.y) if tf.has_method("head") else 1.2
		var brust_y := tf.position.y + hoehe_t * float(cfg.get("treff_hoehe_anteil", 0.64))
		var von_w := raum.to_global(Vector3(start_p.x, brust_y, start_p.z))
		var tp: Vector3 = tf.call("treffpunkt_fern", von_w)
		if tp != Vector3.INF:
			return raum.to_local(tp)
	var hoehe := maxf(0.5, float((tf.call("head") as Vector3).y) - tf.position.y) if (tf != null and is_instance_valid(tf) and tf.has_method("head")) else 1.2
	var base_p: Vector3 = (tf.position if (tf != null and is_instance_valid(tf)) else Vector3.ZERO) + Vector3.UP * (hoehe * float(cfg.get("treff_hoehe_anteil", 0.64)))
	if art == "treffer":
		var zum_w := Vector3(start_p.x - base_p.x, 0.0, start_p.z - base_p.z)
		if zum_w.length() > 0.01:
			return base_p + zum_w.normalized() * float(cfg.get("treff_radius_m", 0.0))
	return base_p


func _baue_messer_basis(achse_y: Vector3) -> Basis:
	var a := achse_y.normalized()
	var rechts := a.cross(Vector3.UP)
	if rechts.length() < 0.001:
		rechts = Vector3.RIGHT
	rechts = rechts.normalized()
	var hoch := rechts.cross(a).normalized()
	# Rechtshändige Basis (det = +1!): +X = hoch, +Y = Spitze voraus, +Z = -rechts
	return Basis(hoch, a, -rechts)


static func _knochen_pos_von_name(fig: Node3D, bnm: String) -> Variant:
	if fig == null or not is_instance_valid(fig) or bnm == "":
		return null
	var model_v: Variant = fig.get("model")
	var such: Node = model_v as Node if model_v is Node else fig
	var sks: Array[Node] = such.find_children("*", "Skeleton3D", true, false)
	if sks.is_empty():
		return null
	var sk := sks[0] as Skeleton3D
	if sk == null:
		return null
	var bi := sk.find_bone(bnm)
	if bi < 0:
		return null
	return (sk.global_transform * sk.get_bone_global_pose(bi)).origin


static func _ziel_art_keys(fig: Node3D) -> Array[String]:
	var keys: Array[String] = []
	if fig == null or not is_instance_valid(fig):
		return keys
	if fig.has_method("_mein_ersatz"):
		var e := String(fig.call("_mein_ersatz"))
		if e != "":
			keys.append(e)
	var fi: Variant = fig.get("fighter")
	if fi != null:
		var mo: Variant = fi.get("monster")
		if mo != null:
			var mid := String(mo.get("id", ""))
			if mid != "" and mid not in keys:
				keys.append(mid)
			var mk := String(mo.get("koerper", ""))
			if mk != "" and mk not in keys:
				keys.append(mk)
	return keys


static func steckt_tiefe_fuer(fig: Node3D) -> float:
	var cfg := flug_daten()
	var def_t := float(cfg.get("steckt_tiefe_m", 0.0))
	var je_art: Dictionary = cfg.get("steckt_tiefe_je_art", {}) as Dictionary
	for k: String in _ziel_art_keys(fig):
		if je_art.has(k):
			return float(je_art[k])
	return def_t


func _finde_rumpf_knochen(fig: Node3D) -> void:
	_ziel_sk = null
	_ziel_bone_idx = -1
	if fig == null or not is_instance_valid(fig):
		return
	var cfg := _cfg if not _cfg.is_empty() else flug_daten()
	var knochen_liste: Array = cfg.get("rumpf_knochen", []) as Array
	var teile_liste: Array = cfg.get("rumpf_knochen_teile", []) as Array
	var model_v: Variant = fig.get("model")
	var such: Node = model_v as Node if model_v is Node else fig
	var sks: Array[Node] = such.find_children("*", "Skeleton3D", true, false)
	if sks.is_empty():
		return
	var sk := sks[0] as Skeleton3D
	if sk == null:
		return
	for bnm_v: Variant in knochen_liste:
		var bi := sk.find_bone(String(bnm_v))
		if bi >= 0:
			_ziel_sk = sk
			_ziel_bone_idx = bi
			return
	for i: int in sk.get_bone_count():
		var nl := sk.get_bone_name(i).to_lower()
		for teil_v: Variant in teile_liste:
			if nl.contains(String(teil_v).to_lower()):
				_ziel_sk = sk
				_ziel_bone_idx = i
				return


func _ziel_anker_xf() -> Transform3D:
	if _ziel_sk != null and is_instance_valid(_ziel_sk) and _ziel_bone_idx >= 0:
		return _ziel_sk.global_transform * _ziel_sk.get_bone_global_pose(_ziel_bone_idx)
	return _ziel_fig.global_transform


func _ziel_anker_pos() -> Vector3:
	return _ziel_anker_xf().origin


func get_tip_world() -> Vector3:
	if _modell == null:
		return global_position
	return global_position + _modell.global_basis.y.normalized() * (_spitze_y * _skala)


func _setze_ziel_punkte(ziel_pos: Vector3) -> void:
	_ziel = ziel_pos
	var min_dist := _f("min_dist_m")
	var flat := Vector3(_ziel.x - _start.x, 0.0, _ziel.z - _start.z)
	var dist := maxf(min_dist, flat.length())
	_dir = flat.normalized() if flat.length() > 0.01 else Vector3.FORWARD
	var side := Vector3(-_dir.z, 0.0, _dir.x).normalized()

	if _ist_boden:
		var weite := _f("fehl_weite_m")
		var seite := _f("fehl_seite_m") * _seite_sign
		_ziel = _ziel + _dir * weite + side * seite
		_ziel.y = _f("fehl_boden_y")
		dist = maxf(min_dist, (_ziel - _start).length())

	_bogen_m = dist * _f("bogen_anteil")
	if _ist_boden:
		_bogen_m *= _f("fehl_bogen_faktor")

	var u_min := maxf(1.0, roundf(_f("umdrehungen_min")))
	var u_max := maxf(u_min, roundf(_f("umdrehungen_max")))
	var u_je_m := _f("umdrehungen_je_m")
	# Immer ganze Umdrehungen -> schlägt nahtlos mit der Spitze (+Y) voraus ein (kein 180°-Sprung)
	_umdrehungen = clampf(roundf(dist * u_je_m), u_min, u_max)

	# Spitze (+Y) soll exakt an der Oberfläche (_ziel) ankommen, nicht der Griff!
	# Beim Abprall am Schild 0 m Eindringtiefe; beim Stecken sinkt die Klinge erst ab Einschlag leicht vorwärts ein.
	_spitze_y = _f("spitze_y_elstern_m" if _ist_elstern else "spitze_y_m")
	var ng := deg_to_rad(_f("boden_steckt_grad" if _ist_boden else "steckt_neig_grad"))
	_st_dir = (_dir * cos(ng) + Vector3.DOWN * sin(ng)).normalized()
	_end_basis = _baue_messer_basis(_st_dir).scaled(Vector3.ONE * _skala)
	var einsink := 0.0 if _ist_abprall else (_f("boden_steckt_tiefe_m") if _ist_boden else (steckt_tiefe_fuer(_ziel_fig) if _ist_treffer else _f("steckt_tiefe_m")))
	_flug_end_grip = _ziel - _st_dir * (_spitze_y * _skala)
	_end_grip = _ziel - _st_dir * (_spitze_y * _skala - einsink)


var _seite_sign := 1.0


## Startet ein fliegendes Wurfmesser im Raum des Kampforts.
## [treffer_art]: "treffer" | "abwehr" | "deckung" | "fehl"
func starten(
	start_pos: Vector3,
	ziel_pos: Vector3,
	modell_id: String,
	treffer_art: String,
	ziel_fig: Node3D = null,
	seite_sign := 1.0,
	abwehr_node: Node3D = null
) -> void:
	_cfg = flug_daten()
	_ist_elstern = (modell_id == MESSER_ELSTERN)
	_skala = _f("skala")
	_steckt_s = _f("steckt_s")
	_fade_s = _f("fade_s")
	_flug_s = maxf(_f("min_flug_s"), flug_dauer_ms() / 1000.0)
	_start = start_pos
	_ziel_fig = ziel_fig
	_abwehr_node = abwehr_node
	_raum = get_parent() as Node3D
	_seite_sign = seite_sign
	_ziel_hat_bindung = false
	_ist_treffer = (treffer_art == "treffer")
	_ist_abprall = (treffer_art == "abwehr")
	_ist_boden = (treffer_art == "fehl")
	_abprall_auf_boden = false
	_abprall_boden_t = 0.0
	_t_tot = 0.0

	_setze_ziel_punkte(ziel_pos)

	_baue_modell(modell_id)
	_baue_spur()
	global_position = _start
	_setze_flug_pose(0.0, _start)
	_spur_verlauf.clear()
	_spur_alter = 0.0
	_spur_nachkling = -1.0
	_spur_verlauf.append({"p": _start, "t": 0.0})
	_phase = "flug"
	_t = 0.0
	_aktiv = true
	set_process(true)


## für kampf/vorbereiten.gd: Messer, Spur und Funken einmal bauen, jedes mit Fläche (ohne Fläche baut Godot keine Pipeline)
func vorbereiten() -> void:
	starten(Vector3.UP, Vector3.UP + Vector3.FORWARD, MESSER_STD, "deckung")
	_aktualisiere_spur(Vector3.UP + Vector3.FORWARD * 0.5)
	_spawne_funken(Vector3.UP, Vector3.BACK)


func _baue_modell(modell_id: String) -> void:
	if _modell != null:
		_modell.queue_free()
		_modell = null
	_basis_mats.clear()

	var pfad := "res://kampf/daten/%s.bin" % modell_id
	if not FileAccess.file_exists(pfad):
		pfad = "res://kampf/daten/%s.bin" % MESSER_STD
	if FileAccess.file_exists(pfad):
		var kopie: Node3D = ModellSpeicher.kopie(pfad)
		if kopie != null:
			_modell = kopie
	if _modell == null:
		_modell = _fallback_mesh()
	_modell.scale = Vector3.ONE * _skala
	add_child(_modell)

	# Materialien für sanftes Ausblenden merken (100 % matt wie das Originalmodell)
	for mi: Node in _modell.find_children("*", "MeshInstance3D", true, false):
		var mesh_inst := mi as MeshInstance3D
		if mesh_inst == null or mesh_inst.mesh == null:
			continue
		for s in mesh_inst.mesh.get_surface_count():
			var mat := mesh_inst.get_active_material(s)
			if mat is StandardMaterial3D:
				var dup := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				dup.metallic = 0.0
				dup.metallic_specular = 0.0
				dup.roughness = maxf(dup.roughness, _f("matt_roughness_min"))
				mesh_inst.set_surface_override_material(s, dup)
				_basis_mats.append(dup)


func _fallback_mesh() -> Node3D:
	var n := Node3D.new()
	n.name = "MesserFallback"
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	var gr_arr: Array = _cfg.get("fallback_groesse_m", []) as Array
	if gr_arr.size() >= 3:
		box.size = Vector3(float(gr_arr[0]), float(gr_arr[1]), float(gr_arr[2]))
	else:
		push_error("wurf_held.json flug.fallback_groesse_m fehlt")
	mi.mesh = box
	mi.position = Vector3(0.0, _f("fallback_offset_y_m"), 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(_s("fallback_farbe_elstern" if _ist_elstern else "fallback_farbe"))
	mat.metallic = 0.0
	mat.metallic_specular = 0.0
	mat.roughness = _f("fallback_roughness")
	mi.material_override = mat
	n.add_child(mi)
	_basis_mats.append(mat)
	return n


func _baue_spur() -> void:
	_spur_im = ImmediateMesh.new()
	_spur_mi = MeshInstance3D.new()
	_spur_mi.name = "MesserSpur"
	_spur_mi.mesh = _spur_im
	_spur_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_spur_mi.top_level = true
	_spur_mat = StandardMaterial3D.new()
	# Keine Doppelmultiplikation mit vertex_color: Farbe & Deckkraft stehen ausschliesslich in surface_set_color()!
	_spur_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	_spur_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spur_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_spur_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	_spur_mat.vertex_color_use_as_albedo = true
	_spur_mat.emission_enabled = false
	_spur_mat.roughness = 1.0
	_spur_mat.metallic = 0.0
	_spur_mat.metallic_specular = 0.0
	_spur_mat.no_depth_test = false
	_spur_mi.material_override = _spur_mat
	add_child(_spur_mi)


func _bahn_punkt(u: float) -> Vector3:
	# Interpoliert den Griff bis _flug_end_grip, damit die Spitze bei u=1.0 exakt an _ziel ankommt (0 Durchfahren!).
	var p := _start.lerp(_flug_end_grip, u)
	p.y += 4.0 * _bogen_m * u * (1.0 - u)
	return p


## Richtet das Messer (+Y = Spitze, +X = Schneide, +Z = flache Seite) in der vertikalen Wurfebene aus.
func _setze_flug_pose(u: float, _pos: Vector3) -> void:
	var du := _f("tangente_du")
	var u0 := clampf(u - du, 0.0, 1.0)
	var u1 := clampf(u + du, 0.0, 1.0)
	var tang := (_bahn_punkt(u1) - _bahn_punkt(u0))
	if tang.length() < 0.0001:
		tang = _dir
	tang = tang.normalized()
	var ab := _f("einschlag_ausricht_ab")
	var blend := smoothstep(ab, 1.0, u)
	var achse := tang.lerp(_st_dir, blend)
	achse = achse.normalized() if achse.length() > 0.0001 else _st_dir
	var basis_grund := _baue_messer_basis(achse)
	# Vorwärts-Salto: positiver Winkel um lokale +Z-Achse kippt +Y (Spitze) über vorn nach -X (unten)
	var dreh_rad := TAU * _umdrehungen * u
	# Endwinkel glatt auf 0 mod TAU (Spitze exakt in _st_dir, kein Winkelsprung am Einschlag)
	var spin := Basis(Vector3.BACK, dreh_rad)
	_modell.basis = (basis_grund * spin).scaled(Vector3.ONE * _skala)


func _zeichne_spur(fade_faktor: float) -> void:
	if _spur_im == null:
		return
	_spur_im.clear_surfaces()
	var n := _spur_verlauf.size()
	if n < 2 or fade_faktor <= 0.001:
		return
	var breite_max := _f("spur_breite_m")
	var breite_min := _f("spur_breite_min_anteil")
	var kopf_ab := _f("spur_kopf_ab")
	var kopf_b := _f("spur_kopf_breite_anteil")
	var kopf_a := _f("spur_kopf_alpha_anteil")
	var alpha_max := _f("spur_alpha") * fade_faktor
	var alpha_basis := _f("spur_alpha_basis")
	var hex := _s("spur_farbe_elstern" if _ist_elstern else "spur_farbe")
	var base_c := Color(hex)
	_spur_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
	var t_alt: float = float(_spur_verlauf[0]["t"])
	var t_neu: float = float(_spur_verlauf[n - 1]["t"])
	var span := maxf(0.001, t_neu - t_alt)
	for i in n:
		var p: Vector3 = _spur_verlauf[i]["p"] as Vector3
		var ti: float = float(_spur_verlauf[i]["t"])
		var frac := clampf((ti - t_alt) / span, 0.0, 1.0)
		var p_prev: Vector3 = _spur_verlauf[maxi(i - 1, 0)]["p"] as Vector3
		var p_next: Vector3 = _spur_verlauf[mini(i + 1, n - 1)]["p"] as Vector3
		var q: Vector3 = p_next - p_prev
		var qn := q.normalized() if q.length() > 0.0001 else _dir
		var up_v := Vector3.ZERO
		var to_cam := Vector3.UP
		if cam != null:
			to_cam = (cam.global_position - p).normalized()
			up_v = qn.cross(to_cam)
		if up_v.length() < 0.01:
			up_v = Vector3.UP - qn * qn.dot(Vector3.UP)
		if up_v.length() < 0.01:
			up_v = Vector3.RIGHT
		else:
			up_v = up_v.normalized()
		var nrm := qn.cross(up_v).normalized()
		if nrm.dot(to_cam) < 0.0:
			nrm = -nrm
		var kopf_t := smoothstep(kopf_ab, 1.0, frac)
		var w := breite_max * maxf(breite_min, frac) * lerpf(1.0, kopf_b, kopf_t) * 0.5
		var a_val := alpha_max * (alpha_basis + (1.0 - alpha_basis) * frac * frac) * lerpf(1.0, kopf_a, kopf_t)
		var c := Color(base_c, a_val)
		_spur_im.surface_set_normal(nrm)
		_spur_im.surface_set_color(c)
		_spur_im.surface_add_vertex(p + up_v * w)
		_spur_im.surface_set_normal(nrm)
		_spur_im.surface_set_color(c)
		_spur_im.surface_add_vertex(p - up_v * w)
	_spur_im.surface_end()


func _aktualisiere_spur(neu_pos: Vector3) -> void:
	if _spur_im == null:
		return
	var max_p := maxi(2, int(_f("spur_punkte")))
	var max_alter := maxf(0.02, _f("spur_dauer_s"))
	_spur_verlauf.append({"p": neu_pos, "t": _spur_alter})
	while _spur_verlauf.size() > 2 and (_spur_alter - float(_spur_verlauf[0]["t"])) > max_alter:
		_spur_verlauf.pop_front()
	while _spur_verlauf.size() > max_p:
		_spur_verlauf.pop_front()
	_zeichne_spur(1.0)


func _update_spur_nachkling(delta: float) -> void:
	if _spur_nachkling < 0.0:
		return
	var nk_s := _f("spur_nachkling_s")
	if nk_s <= 0.001:
		_leere_spur()
		return
	_spur_nachkling += delta
	if _spur_nachkling >= nk_s:
		_leere_spur()
		return
	var f := 1.0 - (_spur_nachkling / nk_s)
	_zeichne_spur(f)


func _leere_spur() -> void:
	_spur_nachkling = -1.0
	_spur_verlauf.clear()
	if _spur_im != null:
		_spur_im.clear_surfaces()


func _spawne_funken(pos: Vector3, normal_dir: Vector3) -> void:
	var n := int(_f("funken_anzahl"))
	if n <= 0 or get_parent() == null:
		return
	_funken_parent = Node3D.new()
	_funken_parent.name = "MesserFunken"
	add_child(_funken_parent)
	_funken_parent.top_level = true
	_funken_parent.global_position = pos
	var hex := _s("funken_farbe_elstern" if _ist_elstern else "funken_farbe")
	var base_c := Color(hex)
	var dauer := _f("funken_dauer_s")
	var fg := _f("funken_groesse_m")
	var f_rough := _f("funken_roughness")
	var fn_min := _f("funken_normal_min")
	var fn_max := _f("funken_normal_max")
	var sxz := _f("funken_streu_xz")
	var vy_min := _f("funken_vy_min")
	var vy_max := _f("funken_vy_max")
	var fd_min := _f("funken_dauer_min_faktor")
	var fd_max := _f("funken_dauer_max_faktor")
	var rng := RandomNumberGenerator.new()
	rng.seed = int(pos.x * 1000.0 + pos.z * 733.0) + 17
	for i in n:
		var mi := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(fg, fg, fg)
		mi.mesh = sm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = base_c
		mat.metallic = 0.0
		mat.metallic_specular = 0.0
		mat.roughness = f_rough
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mi.material_override = mat
		_funken_parent.add_child(mi)
		var v := normal_dir * rng.randf_range(fn_min, fn_max) + Vector3(
			rng.randf_range(-sxz, sxz),
			rng.randf_range(vy_min, vy_max),
			rng.randf_range(-sxz, sxz)
		)
		_funken.append({"node": mi, "mat": mat, "vel": v, "t": 0.0, "max_t": dauer * rng.randf_range(fd_min, fd_max)})


func _update_funken(delta: float) -> void:
	if _funken.is_empty():
		return
	var g_f := _f("funken_schwerkraft")
	var a_f := _f("funken_alpha")
	var sk_min := _f("funken_skala_min")
	var rest: Array[Dictionary] = []
	for f in _funken:
		var nt := float(f["t"]) + delta
		var mt := float(f["max_t"])
		var nd := f["node"] as Node3D
		if nt >= mt or not is_instance_valid(nd):
			if is_instance_valid(nd):
				nd.queue_free()
			continue
		var v: Vector3 = f["vel"]
		v.y -= g_f * delta
		nd.position += v * delta
		var a := 1.0 - nt / mt
		(f["mat"] as StandardMaterial3D).albedo_color.a = a * a_f
		nd.scale = Vector3.ONE * maxf(sk_min, a)
		f["t"] = nt
		f["vel"] = v
		rest.append(f)
	_funken = rest


func _aufprall() -> void:
	if _f("spur_nachkling_s") > 0.001 and _spur_verlauf.size() >= 2:
		_spur_verlauf.append({"p": _flug_end_grip, "t": _spur_alter})
		_spur_nachkling = 0.0
	else:
		_leere_spur()
	if _ist_abprall:
		_spawne_funken(_ziel, -_dir)
		_phase = "abprall"
		_t = 0.0
		# Spitze steht exakt auf der Schild-Vorderseite (_ziel), 0 mm Eindringtiefe, kein Sprung!
		global_position = _flug_end_grip
		_abprall_start = _flug_end_grip
		_modell.basis = _end_basis
		var side := Vector3(-_dir.z, 0.0, _dir.x).normalized()
		_abprall_vel = -_dir * _f("abprall_weite_m") + side * _f("abprall_seite_m") + Vector3.UP * (_f("abprall_hoehe_m") * _f("abprall_vy_faktor"))
		_abprall_basis = _end_basis.orthonormalized()
		return

	_spawne_funken(_ziel, -_dir * _f("funken_normal_zurueck") + Vector3.UP * _f("funken_normal_hoch"))
	# Messer steckt schräg mit der Spitze (+Y) voraus im Ziel / in der Deckung / im Boden (kein Rückwärtssprung!)
	_modell.basis = _end_basis
	global_position = _end_grip

	_ziel_hat_bindung = false
	_ziel_sk = null
	_ziel_bone_idx = -1
	if _ist_treffer and _ziel_fig != null and is_instance_valid(_ziel_fig):
		_finde_rumpf_knochen(_ziel_fig)
		# Dem Rumpfknochen nur im Ort folgen, nicht in seiner Drehung (beim Treffer-Zucken dreht sich spine_03 stark quer).
		# Die Richtung zum Werfer bleibt erhalten; dreht sich die ganze Figur (_ziel_fig.global_basis), dreht das Messer mit.
		var fig_b0 := _ziel_fig.global_basis.orthonormalized()
		if absf(fig_b0.determinant()) > 0.0001:
			var anker_p := _ziel_anker_pos()
			var fig_inv := fig_b0.inverse()
			_ziel_grip_offset_lokal = fig_inv * (global_position - anker_p)
			_ziel_basis_lokal = fig_inv * _modell.global_basis
			_ziel_hat_bindung = true
	_ziel_tot = false
	_phase = "steckt"
	_t = 0.0
	if debug_log or OS.get_environment("WURFMESSER_DBG") != "":
		print("WURFMESSER_IMPACT art=%s model=%s pos=%s" % [("fehl" if _ist_boden else ("treffer" if _ist_treffer else "deckung")), ("elstern" if _ist_elstern else "std"), str(global_position)])


func _setze_alpha(a: float) -> void:
	var cl := clampf(a, 0.0, 1.0)
	var schwelle := _f("fade_alpha_schwelle")
	for mat in _basis_mats:
		if cl < schwelle:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = cl


func _process(delta: float) -> void:
	if not _aktiv:
		return
	_update_funken(delta)
	_update_spur_nachkling(delta)
	_t += delta
	_spur_alter += delta
	match _phase:
		"flug":
			if _ist_abprall and _abwehr_node != null and is_instance_valid(_abwehr_node) and _raum != null and is_instance_valid(_raum):
				# Schild-/Waffenort live in der Haltung beim Aufprall nachführen (nicht eingefroren beim Loslassen).
				var ziel_live: Vector3 = berechne_ziel(_raum, _start, _ziel_fig, "abwehr", Vector3.INF, _abwehr_node)
				_setze_ziel_punkte(ziel_live)
			var u := clampf(_t / _flug_s, 0.0, 1.0)
			var p := _bahn_punkt(u)
			global_position = p
			_setze_flug_pose(u, p)
			_aktualisiere_spur(p)
			if u >= 1.0:
				_aufprall()
		"abprall":
			var ab_y := _f("abprall_boden_y")
			if not _abprall_auf_boden:
				_abprall_vel.y -= _f("abprall_schwerkraft") * delta
				global_position += _abprall_vel * delta
				if global_position.y <= ab_y or _t >= _f("abprall_max_luft_s"):
					global_position.y = ab_y
					_abprall_auf_boden = true
					_abprall_boden_t = 0.0
					var damp := _f("abprall_boden_daempfung")
					_abprall_vel = Vector3(_abprall_vel.x * damp, 0.0, _abprall_vel.z * damp)
					# Flach am Boden ablegen (Spitze waagerecht, Klingenfläche auf der Erde)
					var flach_dir := Vector3(_abprall_vel.x, 0.0, _abprall_vel.z)
					if flach_dir.length() < 0.01:
						flach_dir = -_dir
					flach_dir = flach_dir.normalized()
					var flach_side := flach_dir.cross(Vector3.UP).normalized()
					_abprall_liege_basis = Basis(flach_side, flach_dir, Vector3.UP).scaled(Vector3.ONE * _skala)
					_modell.basis = _abprall_liege_basis
				else:
					var spin := Basis(Vector3.BACK, deg_to_rad(_f("abprall_dreh_s")) * _t)
					_modell.basis = (_abprall_basis * spin).scaled(Vector3.ONE * _skala)
			else:
				_abprall_boden_t += delta
				var reib := maxf(0.0, 1.0 - _f("abprall_boden_reibung") * delta)
				_abprall_vel = Vector3(_abprall_vel.x * reib, 0.0, _abprall_vel.z * reib)
				global_position += _abprall_vel * delta
				global_position.y = ab_y
				_modell.basis = _abprall_liege_basis
				var liege_s := _f("abprall_boden_liege_s")
				var fade_s := maxf(_f("fade_min_s"), _f("abprall_fade_s"))
				if _abprall_boden_t > liege_s:
					var ft_ab := (_abprall_boden_t - liege_s) / fade_s
					_setze_alpha(1.0 - ft_ab)
					if ft_ab >= 1.0:
						_beenden()
		"steckt":
			var warte_s := _steckt_s
			var ausblend_s := maxf(_f("fade_min_s"), _fade_s)
			if _ist_treffer and _ziel_fig != null and is_instance_valid(_ziel_fig):
				if not _ziel_fig.visible:
					_beenden()
					return
				var down_val: Variant = _ziel_fig.get("down")
				var dead_val: Variant = _ziel_fig.get("dead_at")
				var tot_jetzt: bool = (bool(down_val) if down_val != null else false) or (int(dead_val) >= 0 if dead_val != null else false)
				if tot_jetzt and not _ziel_tot:
					_ziel_tot = true
					_t_tot = 0.0
					# Ab Todeseintritt volle Bindung (Ort + Drehung) an Ankerknochen bzw. Körper, damit es mitfällt!
					var xf0 := _ziel_anker_xf()
					var b0 := xf0.basis.orthonormalized()
					if absf(b0.determinant()) > 0.0001:
						var inv0 := b0.inverse()
						_ziel_tot_off_lokal = inv0 * (global_position - xf0.origin)
						_ziel_tot_basis_lokal = inv0 * _modell.global_basis
						_ziel_hat_bindung = true
				if _ziel_tot:
					_t_tot += delta
					if _ziel_hat_bindung:
						var xf_now := _ziel_anker_xf()
						var b_now := xf_now.basis.orthonormalized()
						global_position = xf_now.origin + b_now * _ziel_tot_off_lokal
						_modell.global_basis = b_now * _ziel_tot_basis_lokal
					var sterb_s := _f("tot_min_steckt_s")
					if _ziel_fig.has_method("sterbe_ms"):
						sterb_s = maxf(sterb_s, float(_ziel_fig.call("sterbe_ms")) / 1000.0)
					warte_s = maxf(_steckt_s, sterb_s)
					ausblend_s = maxf(_f("fade_min_s"), _f("tot_fade_s"))
				elif _ziel_hat_bindung:
					var fig_b := _ziel_fig.global_basis.orthonormalized()
					global_position = _ziel_anker_pos() + fig_b * _ziel_grip_offset_lokal
					_modell.global_basis = fig_b * _ziel_basis_lokal
			if _t > warte_s:
				var ft := (_t - warte_s) / ausblend_s
				_setze_alpha(1.0 - ft)
				if ft >= 1.0:
					_beenden()
		_:
			_beenden()


func _beenden() -> void:
	_aktiv = false
	set_process(false)
	queue_free()


func get_phase() -> String:
	return _phase
