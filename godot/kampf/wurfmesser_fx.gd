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
static var _regel: Dictionary = {}

var _modell: Node3D = null
var _spur_mi: MeshInstance3D = null
var _spur_im: ImmediateMesh = null
var _spur_mat: StandardMaterial3D = null
var _spur_verlauf: Array[Vector3] = []
var _funken: Array[Dictionary] = []
var _funken_parent: Node3D = null

var _aktiv := false
var _phase := "" # "flug", "steckt", "abprall", "fertig"
var _t := 0.0
var _flug_s := 0.42
var _bogen_m := 0.35
var _start := Vector3.ZERO
var _ziel := Vector3.ZERO
var _ziel_fig: Node3D = null
var _ziel_offset := Vector3.ZERO
var _dir := Vector3.FORWARD
var _umdrehungen := 2.0
var _ist_treffer := false
var _ist_elstern := false
var _ist_abprall := false
var _ist_boden := false
var _abprall_start := Vector3.ZERO
var _abprall_vel := Vector3.ZERO
var _abprall_basis := Basis.IDENTITY
var _end_basis := Basis.IDENTITY
var _steckt_s := 2.4
var _fade_s := 0.45
var _skala := 1.15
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
	return float(flug_daten().get("dauer_ms", 420.0))


## Startet ein fliegendes Wurfmesser im Raum des Kampforts.
## [treffer_art]: "treffer" | "abwehr" | "deckung" | "fehl"
func starten(
	start_pos: Vector3,
	ziel_pos: Vector3,
	modell_id: String,
	treffer_art: String,
	ziel_fig: Node3D = null,
	seite_sign := 1.0
) -> void:
	_cfg = flug_daten()
	_ist_elstern = (modell_id == MESSER_ELSTERN)
	_skala = float(_cfg.get("skala", 1.15))
	_steckt_s = float(_cfg.get("steckt_s", 2.4))
	_fade_s = float(_cfg.get("fade_s", 0.45))
	_flug_s = maxf(0.08, float(_cfg.get("dauer_ms", 420.0)) / 1000.0)
	_start = start_pos
	_ziel = ziel_pos
	_ziel_fig = ziel_fig
	_ist_treffer = (treffer_art == "treffer")
	_ist_abprall = (treffer_art == "abwehr")
	_ist_boden = (treffer_art == "fehl")

	var flat := Vector3(_ziel.x - _start.x, 0.0, _ziel.z - _start.z)
	var dist := maxf(0.4, flat.length())
	_dir = flat.normalized() if flat.length() > 0.01 else Vector3.FORWARD
	var side := Vector3(-_dir.z, 0.0, _dir.x).normalized()

	if _ist_boden:
		var weite := float(_cfg.get("fehl_weite_m", 1.35))
		var seite := float(_cfg.get("fehl_seite_m", 0.58)) * seite_sign
		_ziel = _ziel + _dir * weite + side * seite
		_ziel.y = float(_cfg.get("fehl_boden_y", 0.02))
		dist = maxf(0.4, (_ziel - _start).length())

	_bogen_m = dist * float(_cfg.get("bogen_anteil", 0.09))
	if _ist_boden:
		_bogen_m *= 0.85

	var u_min := maxf(1.0, roundf(float(_cfg.get("umdrehungen_min", 2.0))))
	var u_max := maxf(u_min, roundf(float(_cfg.get("umdrehungen_max", 4.0))))
	var u_je_m := float(_cfg.get("umdrehungen_je_m", 0.9))
	# Immer ganze Umdrehungen -> schlägt nahtlos mit der Spitze (+Y) voraus ein (kein 180°-Sprung)
	_umdrehungen = clampf(roundf(dist * u_je_m), u_min, u_max)

	_baue_modell(modell_id)
	_baue_spur()
	global_position = _start
	_setze_flug_pose(0.0, _start)
	_spur_verlauf.clear()
	_spur_verlauf.append(_start)
	_phase = "flug"
	_t = 0.0
	_aktiv = true
	set_process(true)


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
				dup.roughness = maxf(dup.roughness, 0.92)
				mesh_inst.set_surface_override_material(s, dup)
				_basis_mats.append(dup)


func _fallback_mesh() -> Node3D:
	var n := Node3D.new()
	n.name = "MesserFallback"
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.036, 0.34, 0.012)
	mi.mesh = box
	mi.position = Vector3(0.0, 0.08, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("cfd4dc") if _ist_elstern else Color("5c6066")
	mat.metallic = 0.0
	mat.metallic_specular = 0.0
	mat.roughness = 0.94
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
	var hex := String(_cfg.get("spur_farbe_elstern", "e2e6ee")) if _ist_elstern else String(_cfg.get("spur_farbe", "c8c2b8"))
	_spur_mat.albedo_color = Color(Color(hex), float(_cfg.get("spur_alpha", 0.34)))
	_spur_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spur_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_spur_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	_spur_mat.vertex_color_use_as_albedo = true
	_spur_mat.roughness = 1.0
	_spur_mat.metallic = 0.0
	_spur_mat.metallic_specular = 0.0
	_spur_mat.no_depth_test = false
	_spur_mi.material_override = _spur_mat
	add_child(_spur_mi)


func _bahn_punkt(u: float) -> Vector3:
	var p := _start.lerp(_ziel, u)
	p.y += 4.0 * _bogen_m * u * (1.0 - u)
	return p


## Richtet das Messer (+Y = Spitze, +X = Schneide, +Z = flache Seite) in der vertikalen Wurfebene aus.
func _setze_flug_pose(u: float, _pos: Vector3) -> void:
	var u0 := clampf(u - 0.03, 0.0, 1.0)
	var u1 := clampf(u + 0.03, 0.0, 1.0)
	var tang := (_bahn_punkt(u1) - _bahn_punkt(u0))
	if tang.length() < 0.0001:
		tang = _dir
	tang = tang.normalized()
	var rechts := tang.cross(Vector3.UP)
	if rechts.length() < 0.001:
		rechts = Vector3.RIGHT
	rechts = rechts.normalized()
	var hoch := rechts.cross(tang).normalized()
	# Rechtshändige Basis (det = +1, keine invertierte Rückseiten-Ausblendung!):
	# +X = hoch, +Y = tang (Spitze voraus), +Z = -rechts (links, flache Seite)
	var basis_grund := Basis(hoch, tang, -rechts)
	# Vorwärts-Salto: positiver Winkel um lokale +Z-Achse kippt +Y (Spitze) über vorn nach -X (unten)
	var dreh_rad := TAU * _umdrehungen * u
	# Endwinkel glatt auf 0 mod TAU (Spitze voraus in tang)
	var spin := Basis(Vector3.BACK, dreh_rad)
	_modell.basis = (basis_grund * spin).scaled(Vector3.ONE * _skala)


func _aktualisiere_spur(neu_pos: Vector3) -> void:
	if _spur_im == null:
		return
	var max_p := maxi(2, int(_cfg.get("spur_punkte", 7)))
	_spur_verlauf.append(neu_pos)
	while _spur_verlauf.size() > max_p:
		_spur_verlauf.pop_front()
	_spur_im.clear_surfaces()
	if _spur_verlauf.size() < 2:
		return
	var breite_max := float(_cfg.get("spur_breite_m", 0.022))
	var alpha_max := float(_cfg.get("spur_alpha", 0.34))
	var hex := String(_cfg.get("spur_farbe_elstern", "e2e6ee")) if _ist_elstern else String(_cfg.get("spur_farbe", "c8c2b8"))
	var base_c := Color(hex)
	_spur_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
	var n := _spur_verlauf.size()
	for i in n:
		var frac := float(i) / float(n - 1)
		var p := _spur_verlauf[i]
		var q: Vector3 = _spur_verlauf[mini(i + 1, n - 1)] - _spur_verlauf[maxi(i - 1, 0)]
		var qn := q.normalized() if q.length() > 0.0001 else _dir
		var up_v := Vector3.ZERO
		if cam != null:
			var to_cam := (cam.global_position - p).normalized()
			up_v = qn.cross(to_cam)
		if up_v.length() < 0.01:
			up_v = Vector3.UP - qn * qn.dot(Vector3.UP)
		if up_v.length() < 0.01:
			up_v = Vector3.RIGHT
		else:
			up_v = up_v.normalized()
		var nrm := qn.cross(up_v).normalized()
		var w := breite_max * maxf(0.18, frac) * 0.5
		var c := Color(base_c, alpha_max * (0.20 + 0.80 * frac * frac))
		_spur_im.surface_set_normal(nrm)
		_spur_im.surface_set_color(c)
		_spur_im.surface_add_vertex(p + up_v * w)
		_spur_im.surface_set_normal(nrm)
		_spur_im.surface_set_color(c)
		_spur_im.surface_add_vertex(p - up_v * w)
	_spur_im.surface_end()


func _leere_spur() -> void:
	if _spur_im != null:
		_spur_im.clear_surfaces()


func _spawne_funken(pos: Vector3, normal_dir: Vector3) -> void:
	var n := int(_cfg.get("funken_anzahl", 5))
	if n <= 0 or get_parent() == null:
		return
	_funken_parent = Node3D.new()
	_funken_parent.name = "MesserFunken"
	add_child(_funken_parent)
	_funken_parent.top_level = true
	_funken_parent.global_position = pos
	var hex := String(_cfg.get("funken_farbe_elstern", "dfe4ee")) if _ist_elstern else String(_cfg.get("funken_farbe", "c4b59e"))
	var base_c := Color(hex)
	var dauer := float(_cfg.get("funken_dauer_s", 0.28))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(pos.x * 1000.0 + pos.z * 733.0) + 17
	for i in n:
		var mi := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.028, 0.028, 0.028)
		mi.mesh = sm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = base_c
		mat.metallic = 0.0
		mat.metallic_specular = 0.0
		mat.roughness = 0.95
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mi.material_override = mat
		_funken_parent.add_child(mi)
		var v := normal_dir * rng.randf_range(0.6, 1.45) + Vector3(
			rng.randf_range(-0.65, 0.65),
			rng.randf_range(0.45, 1.25),
			rng.randf_range(-0.65, 0.65)
		)
		_funken.append({"node": mi, "mat": mat, "vel": v, "t": 0.0, "max_t": dauer * rng.randf_range(0.75, 1.15)})


func _update_funken(delta: float) -> void:
	if _funken.is_empty():
		return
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
		v.y -= 4.8 * delta
		nd.position += v * delta
		var a := 1.0 - nt / mt
		(f["mat"] as StandardMaterial3D).albedo_color.a = a * 0.85
		nd.scale = Vector3.ONE * maxf(0.25, a)
		f["t"] = nt
		f["vel"] = v
		rest.append(f)
	_funken = rest


func _aufprall() -> void:
	_leere_spur()
	var tiefe := float(_cfg.get("steckt_tiefe_m", 0.13))
	if _ist_abprall:
		_spawne_funken(_ziel, -_dir)
		_phase = "abprall"
		_t = 0.0
		_abprall_start = _ziel
		var side := Vector3(-_dir.z, 0.0, _dir.x).normalized()
		_abprall_vel = -_dir * float(_cfg.get("abprall_weite_m", 0.85)) + side * float(_cfg.get("abprall_seite_m", 0.38)) + Vector3.UP * (float(_cfg.get("abprall_hoehe_m", 0.55)) * 2.2)
		_abprall_basis = _modell.basis.orthonormalized()
		return

	_spawne_funken(_ziel, -_dir * 0.8 + Vector3.UP * 0.4)
	# Messer steckt schräg mit der Spitze (+Y) voraus im Ziel / in der Deckung / im Boden
	var st_dir := _dir
	if _ist_boden:
		var bg := deg_to_rad(float(_cfg.get("boden_steckt_grad", 52.0)))
		st_dir = (_dir * cos(bg) + Vector3.DOWN * sin(bg)).normalized()
	else:
		var ng := deg_to_rad(float(_cfg.get("steckt_neig_grad", 14.0)))
		st_dir = (_dir * cos(ng) + Vector3.DOWN * sin(ng)).normalized()
	var rechts := st_dir.cross(Vector3.UP)
	if rechts.length() < 0.001:
		rechts = Vector3.RIGHT
	rechts = rechts.normalized()
	var hoch := rechts.cross(st_dir).normalized()
	# Rechtshändige Basis (det = +1!) -> äußere Normalen & Flächen korrekt beleuchtet
	_end_basis = Basis(hoch, st_dir, -rechts).scaled(Vector3.ONE * _skala)
	_modell.basis = _end_basis
	var spitze_y := float(_cfg.get("spitze_y_m", 0.305))
	global_position = _ziel - st_dir * (spitze_y * _skala - tiefe)

	if _ist_treffer and _ziel_fig != null and is_instance_valid(_ziel_fig):
		_ziel_offset = global_position - _ziel_fig.global_position
	_ziel_tot = false
	_phase = "steckt"
	_t = 0.0
	print("WURFMESSER_IMPACT art=%s model=%s pos=%s" % [("fehl" if _ist_boden else ("treffer" if _ist_treffer else "deckung")), ("elstern" if _ist_elstern else "std"), str(global_position)])


func _setze_alpha(a: float) -> void:
	var cl := clampf(a, 0.0, 1.0)
	for mat in _basis_mats:
		if cl < 0.99:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = cl


func _process(delta: float) -> void:
	if not _aktiv:
		return
	_update_funken(delta)
	_t += delta
	match _phase:
		"flug":
			var u := clampf(_t / _flug_s, 0.0, 1.0)
			var p := _bahn_punkt(u)
			global_position = p
			_setze_flug_pose(u, p)
			_aktualisiere_spur(p)
			if u >= 1.0:
				_aufprall()
		"abprall":
			var d := maxf(0.1, float(_cfg.get("abprall_dauer_s", 0.48)))
			var u := clampf(_t / d, 0.0, 1.0)
			_abprall_vel.y -= 5.8 * delta
			global_position += _abprall_vel * delta
			if global_position.y < 0.03:
				global_position.y = 0.03
				_abprall_vel = Vector3(_abprall_vel.x * 0.4, 0.0, _abprall_vel.z * 0.4)
			var spin := Basis(Vector3.BACK, deg_to_rad(float(_cfg.get("abprall_dreh_s", 540.0))) * _t)
			_modell.basis = (_abprall_basis * spin).scaled(Vector3.ONE * _skala)
			if u > 0.7:
				_setze_alpha(1.0 - (u - 0.7) / 0.3)
			if u >= 1.0:
				_beenden()
		"steckt":
			if _ist_treffer and _ziel_fig != null and is_instance_valid(_ziel_fig):
				var tot_jetzt: bool = bool(_ziel_fig.get("down")) or int(_ziel_fig.get("dead_at")) >= 0
				if tot_jetzt and not _ziel_tot:
					_ziel_tot = true
					_t = maxf(_t, _steckt_s)
				if not _ziel_tot:
					global_position = _ziel_fig.global_position + _ziel_offset
			if _t > _steckt_s:
				var ft := (_t - _steckt_s) / maxf(0.05, _fade_s)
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
