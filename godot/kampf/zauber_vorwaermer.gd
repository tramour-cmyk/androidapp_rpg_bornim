extends Node
# Weg B (Bello 28.12., 08:19): Zauber-Vorwaermen im Gebiets-Ladebild statt in der Kampfblende.
# - 0 Wartezeit in kampfblende.gd (kein warte_auf), Tippen im Kampf bleibt sofort frei.
# - Je Bild nur EIN kleines Vorwaerm-Stueck (einzelnes GPUParticles3D / MeshInstance3D / Licht-Stufe),
#   damit die Ladeglut waehrend des Vorwaermens fluessig weiteratmet.
# - Kein Vorwaermen, wenn die Gruppe keinen Zauber kennt (+0,00 s, 0 Schritte, kein SubViewport).
# - Arkanpfeil (MISSILES R2) bleibt im Kampf unveraendert mit allen 3 OmniLight3D; beim Vorwaermen werden
#   Light3D von den Partikel-Kopien getrennt (Intel-Arc-140T-Crashschutz) und getrennt in Stufen 1/2/3
#   gegen statische MeshInstance3D vorgewaermt (Weg (a)).
# - Alle Konstanten stammen aus res://daten/zauber_vorwaermer.json.

const Mars = preload("res://regeln/mars.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const Figur = preload("res://kampf/figur.gd")
const KampfUi = preload("res://kampf/kampf_ui.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Signatur = preload("res://kampf/signatur.gd")
const Tafel = preload("res://kampf/tafel.gd")
const VfxZauberSkript = preload("res://kampf/vfx_zauber.gd")

const CFG_PFAD := "res://daten/zauber_vorwaermer.json"

static var _cfg_cache: Dictionary = {}
static var _gewaermt: Dictionary = {}
static var letzte_schritte: int = 0
static var letzte_ms: float = 0.0
static var letztes_max_ms: float = 0.0
static var letzter_plan: String = ""
static var _laeuft: bool = false

var _world: Node3D = null
var _cam: Camera3D = null
var _prev_cam: Camera3D = null
var _saved_envs: Array = []
var _saved_suns: Array = []
var _saved_svs: Array = []
var _saved_svcs: Array = []
var _ink_mats: Array[ShaderMaterial] = []
var _schatten_vorher: int = -1
var _knoten: Array[Node] = []
var _overlays: Array[Node] = []
var _szenen_offen: Dictionary = {}
var _tafel: RefCounted = null
var _cfg: Dictionary = {}
var _basis_pos: Vector3 = Vector3.ZERO
var _vp_size: Vector2 = Vector2.ZERO


static func daten() -> Dictionary:
	if _cfg_cache.is_empty() and FileAccess.file_exists(CFG_PFAD):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PFAD))
		if j is Dictionary:
			_cfg_cache = j
	return _cfg_cache


static func reset_cache() -> void:
	_gewaermt.clear()
	letzte_schritte = 0
	letzte_ms = 0.0
	letztes_max_ms = 0.0
	letzter_plan = ""


static func _cache_key(k: String) -> String:
	return "%s|%d" % [k, Grafik.aktiv]


static func _farbe(a: Array) -> Color:
	return Color(float(a[0]), float(a[1]), float(a[2]))


static func _vec3(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


static func zauber_aus_blatt(blatt: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var w_zauber: Dictionary = BrsKampf.w().get("zauber", {})
	var r_v: Variant = blatt.get("ruestung", "keine")
	var r_art: String = String((r_v as Dictionary).get("art", "keine")) if r_v is Dictionary else String(r_v)
	var metall: bool = r_art in Mars.METALL_RUESTUNG
	var bekannt: Array = blatt.get("zauber", blatt.get("faehigkeiten", []))
	var fert: Dictionary = blatt.get("fert", {})
	for id_v: Variant in Mars.ZAUBER:
		var zid: String = String(id_v)
		var zname: String = String(Mars.ZAUBER[zid])
		var z: Dictionary = w_zauber.get(zname, {})
		if z.is_empty():
			continue
		if metall and String(z.get("schule", "")) in Mars.METALL_SPERRT:
			continue
		var kennt: bool = zname in bekannt or (z.has("ab") and int(fert.get(String(z.get("schule", "")), 0)) >= int(z["ab"]))
		if kennt:
			out.append(zid)
	return out


static func zauber_aus_held(hw: Variant, soeldner: Variant = null, geuebt: Dictionary = {}) -> Array[String]:
	var gesehen: Dictionary = {}
	var out: Array[String] = []
	var quellen: Array = [hw, soeldner]
	for i: int in quellen.size():
		var q: Variant = quellen[i]
		if q == null:
			continue
		var liste: Array[String] = []
		if q is BrsHeld:
			var h: BrsHeld = q as BrsHeld
			var g: Dictionary = geuebt if (i == 0 and not geuebt.is_empty()) else h.geuebt
			liste = zauber_aus_blatt(h.kampfblatt(h.stufe, h.getragen(), g))
		elif q is Dictionary:
			var d: Dictionary = q as Dictionary
			if d.has("zauber") and d["zauber"] is Array:
				for z_v: Variant in d["zauber"]:
					liste.append(String(z_v))
			elif d.has("brs") and d["brs"] is Dictionary:
				liste = zauber_aus_blatt(d["brs"] as Dictionary)
		elif q is Object and "zauber" in q:
			for z_v2: Variant in q.get("zauber"):
				liste.append(String(z_v2))
		for zid: String in liste:
			if not gesehen.has(zid):
				gesehen[zid] = true
				out.append(zid)
	out.sort()
	return out


static func _arkan_pfade(cfg: Dictionary) -> Array[String]:
	var p_proj: String = KampfUi.arkan_pfad()
	var out: Array[String] = []
	if p_proj != "" and ResourceLoader.exists(p_proj):
		out.append(p_proj)
	var base_dir: String = p_proj.get_base_dir()
	for fn_v: Variant in cfg.get("arkan_dateien", []):
		var pf: String = base_dir.path_join(String(fn_v))
		if pf != "" and ResourceLoader.exists(pf):
			out.append(pf)
	return out


static func _licht_frei(n: Node) -> void:
	# Nur auf versteckten Vorwaerm-Kopien vor add_child: meidet Intel-Arc-140T-Crash 0xC0000005 bei Light3D+GPUParticles3D.
	for l_vw: Node in n.find_children("*", "Light3D", true, false):
		l_vw.free()


static func _sichtbare_teile(root_n: Node) -> Array[Node]:
	var teile: Array[Node] = []
	for ch: Node in root_n.find_children("*", "Node", true, false):
		if ch is GPUParticles3D or ch is MeshInstance3D:
			teile.append(ch)
	return teile


static func _plan_bauen(zauber_ids: Array[String], cfg: Dictionary, nur_ungewaermt: bool) -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	if zauber_ids.is_empty():
		return plan
	var fx_arten: Dictionary = {}
	var wirkungen: Dictionary = {}
	var tafel_liste: Array = cfg.get("zauber_mit_tafel", [])
	var ward_liste: Array = cfg.get("zauber_mit_ward", [])
	var vfx_liste: Array = cfg.get("zauber_mit_vfx", [])
	var r1_liste: Array = cfg.get("zauber_mit_r1", [])
	var omni_liste: Array = cfg.get("zauber_mit_omni", [])
	for zid: String in zauber_ids:
		var fx_k: String = String(Mars.ZAUBER_FX.get(zid, ""))
		if fx_k != "":
			fx_arten[fx_k] = true
		if zid in ward_liste:
			wirkungen["WARD"] = true

	var brauch_tafel: bool = false
	for fk: String in fx_arten:
		if fk in tafel_liste:
			brauch_tafel = true
		elif fk in r1_liste:
			var r1n: String = TrefferFx.fuer_zauber(fk)
			if not (r1n != "" and String(TrefferFx.eintrag(r1n).get("art", "")) == "geschoss" and TrefferFx.szene(r1n) != null and TrefferFx.aktiv()):
				brauch_tafel = true
		elif fk == "MISSILES" and KampfUi.arkan_r2() == null:
			brauch_tafel = true
		elif fk in vfx_liste and not (not Figur.zauber_cast_daten(fk).is_empty() and OS.get_environment("FX_AUS") == ""):
			brauch_tafel = true

	if brauch_tafel and (not nur_ungewaermt or not _gewaermt.has(_cache_key("TAFEL"))):
		plan.append({"typ": "TAFEL", "cache": "TAFEL"})
	if wirkungen.has("WARD") and (not nur_ungewaermt or not _gewaermt.has(_cache_key("WARD"))):
		plan.append({"typ": "WARD_HAUT"})
		plan.append({"typ": "WARD_SCHLEIER", "cache": "WARD"})

	if fx_arten.has("MISSILES") and KampfUi.arkan_r2() != null and (not nur_ungewaermt or not _gewaermt.has(_cache_key("MISSILES_R2"))):
		var p_liste: Array[String] = _arkan_pfade(cfg)
		var arkan_steps: Array[Dictionary] = []
		for pf_idx: int in p_liste.size():
			var pf: String = p_liste[pf_idx]
			var sc_res: Resource = load(pf)
			if not (sc_res is PackedScene):
				continue
			var probe_n: Node = (sc_res as PackedScene).instantiate()
			var teil_count: int = _sichtbare_teile(probe_n).size()
			probe_n.free()
			var skey: String = pf.get_file().get_basename()
			for ti: int in teil_count:
				arkan_steps.append({"typ": "R2_PIECE", "pfad": pf, "skey": skey, "teil_idx": ti})
			arkan_steps.append({"typ": "R2_CLOSE", "skey": skey})
			arkan_steps.append({"typ": "PAUSE"})
		for cnt_v: Variant in cfg.get("arkan_licht_stufen", []):
			var cnt_l: int = int(cnt_v)
			for pf_m: String in p_liste:
				arkan_steps.append({"typ": "M_LICHT", "cnt": cnt_l, "pfad": pf_m})
			arkan_steps.append({"typ": "PAUSE"})
		if not arkan_steps.is_empty():
			arkan_steps[arkan_steps.size() - 1]["cache"] = "MISSILES_R2"
			plan.append_array(arkan_steps)

	var hatte_licht: bool = false
	for kind_v_any: Variant in vfx_liste:
		var kind_v: String = String(kind_v_any)
		if fx_arten.has(kind_v) and not Figur.zauber_cast_daten(kind_v).is_empty() and OS.get_environment("FX_AUS") == "":
			hatte_licht = true
			var ck_v: String = "VFX_" + kind_v
			if not nur_ungewaermt or not _gewaermt.has(_cache_key(ck_v)):
				plan.append({"typ": ck_v, "cache": ck_v})

	if TrefferFx.aktiv():
		for kind_f_any: Variant in r1_liste:
			var kind_f: String = String(kind_f_any)
			if fx_arten.has(kind_f):
				var r1f: String = TrefferFx.fuer_zauber(kind_f)
				var ck_r: String = "R1_" + kind_f
				if r1f != "" and TrefferFx.szene(r1f) != null and (not nur_ungewaermt or not _gewaermt.has(_cache_key(ck_r))):
					var teile_r1: Array = cfg.get("r1_teile", [])
					for ri: int in teile_r1.size():
						var st_r: Dictionary = {"typ": "R1_PIECE", "r1": r1f, "skey": ck_r, "teil": String(teile_r1[ri])}
						if ri == teile_r1.size() - 1:
							st_r["cache"] = ck_r
						plan.append(st_r)
					plan.append({"typ": "R1_CLOSE", "skey": ck_r})

	var brauch_licht: bool = false
	for ok_v: Variant in omni_liste:
		if fx_arten.has(String(ok_v)):
			brauch_licht = true
	if brauch_licht and not hatte_licht and (not nur_ungewaermt or not _gewaermt.has(_cache_key("OMNI2"))):
		plan.append({"typ": "OMNI2", "cache": "OMNI2"})

	return plan


static func plan_string(plan: Array[Dictionary]) -> String:
	var namen: PackedStringArray = []
	for s: Dictionary in plan:
		var t: String = String(s["typ"])
		if t == "R2_PIECE":
			namen.append("%s#%d" % [String(s["skey"]), int(s["teil_idx"])])
		elif t == "M_LICHT":
			namen.append("M_L%d:%s" % [int(s["cnt"]), String(s["pfad"]).get_file().get_basename()])
		elif t == "R1_PIECE":
			namen.append("%s:%s" % [String(s["skey"]), String(s["teil"])])
		elif t != "R2_CLOSE" and t != "R1_CLOSE":
			namen.append(t)
	return ",".join(namen)


static func waerme_spielstand(eltern: Node, platz: int, nur_ungewaermt: bool = true) -> void:
	if platz <= 0 or eltern == null or not is_instance_valid(eltern):
		letzte_schritte = 0
		letzte_ms = 0.0
		letztes_max_ms = 0.0
		letzter_plan = ""
		return
	var stand: Dictionary = Spielstand.lade(platz)
	if stand.is_empty() or not (stand.get("held") is Dictionary):
		letzte_schritte = 0
		letzte_ms = 0.0
		letztes_max_ms = 0.0
		letzter_plan = ""
		return
	var hw: BrsHeld = BrsHeld.aus_spiel_daten(stand["held"] as Dictionary)
	var zd: Variant = stand.get("zustand", {})
	var geuebt: Dictionary = {}
	if zd is Dictionary:
		var fert_v: Variant = (zd as Dictionary).get("fert", {})
		if fert_v is Dictionary:
			geuebt = (fert_v as Dictionary).get("werte", {})
	await waerme_held(eltern, hw, null, geuebt, nur_ungewaermt)


static func waerme_held(eltern: Node, hw: Variant, soeldner: Variant = null, geuebt: Dictionary = {}, nur_ungewaermt: bool = true) -> void:
	var zids: Array[String] = zauber_aus_held(hw, soeldner, geuebt)
	await waerme_zauber_liste(eltern, zids, nur_ungewaermt)


static func waerme_zauber_liste(eltern: Node, zauber_ids: Array[String], nur_ungewaermt: bool = true) -> void:
	if _laeuft or eltern == null or not is_instance_valid(eltern) or not eltern.is_inside_tree():
		return
	Grafik.lade()
	var cfg: Dictionary = daten()
	if cfg.is_empty():
		return
	var plan: Array[Dictionary] = _plan_bauen(zauber_ids, cfg, nur_ungewaermt)
	if plan.is_empty():
		letzte_schritte = 0
		letzte_ms = 0.0
		letztes_max_ms = 0.0
		letzter_plan = ""
		return
	var inst := new()
	inst._cfg = cfg
	inst.name = "ZauberVorwaermer"
	_laeuft = true
	eltern.add_child(inst)
	await inst._ausfuehren(eltern, plan)
	if is_instance_valid(inst):
		inst._aufraeumen()
		inst.queue_free()
	_laeuft = false


func _setup_welt(root_vp: Viewport) -> void:
	_schatten_vorher = Grafik.sonne_px()
	RenderingServer.directional_shadow_atlas_set_size(Kampfort.schattenkarte(), true)
	_vp_size = root_vp.get_visible_rect().size
	_basis_pos = Vector3(0.0, float(_cfg["welt_versatz_y_m"]), 0.0)
	_prev_cam = root_vp.get_camera_3d()
	_saved_svcs.clear()
	for n_svc: Node in root_vp.find_children("*", "SubViewportContainer", true, false):
		var svc_old: SubViewportContainer = n_svc as SubViewportContainer
		if svc_old != null and svc_old.visible:
			_saved_svcs.append(svc_old)
			svc_old.visible = false
	_saved_svs.clear()
	for n_sv: Node in root_vp.find_children("*", "SubViewport", true, false):
		var sv_old: SubViewport = n_sv as SubViewport
		if sv_old != null and sv_old.render_target_update_mode != SubViewport.UPDATE_DISABLED:
			_saved_svs.append([sv_old, sv_old.render_target_update_mode])
			sv_old.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_saved_envs.clear()
	for n_env: Node in root_vp.find_children("*", "WorldEnvironment", true, false):
		var we_old: WorldEnvironment = n_env as WorldEnvironment
		if we_old != null and we_old.get_viewport() == root_vp and we_old.environment != null:
			_saved_envs.append([we_old, we_old.environment])
			we_old.environment = null
	_saved_suns.clear()
	for n_light: Node in root_vp.find_children("*", "Light3D", true, false):
		var l_old: Light3D = n_light as Light3D
		if l_old != null and l_old.get_viewport() == root_vp and l_old.visible:
			_saved_suns.append(l_old)
			l_old.visible = false

	_world = Node3D.new()
	_world.name = "VorwaermWelt"
	root_vp.add_child(_world)
	_world.global_position = _basis_pos

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = _farbe(_cfg["env_hintergrund"] as Array)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = _farbe(_cfg["env_umgebung"] as Array)
	env.ambient_light_energy = float(_cfg["env_umgebung_staerke"])
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_saturation = float(_cfg["env_saettigung"])
	env.adjustment_contrast = float(_cfg["env_kontrast"])
	Licht.setze_gluehen(env)
	env.fog_enabled = true
	env.fog_light_color = _farbe(_cfg["env_dunst"] as Array)
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = float(_cfg["env_dunst_ab_m"])
	env.fog_depth_end = float(_cfg["env_dunst_bis_m"])
	env.fog_depth_curve = float(_cfg["env_dunst_kurve"])
	env.fog_density = float(_cfg["env_dunst_dichte"])
	var we := WorldEnvironment.new()
	we.environment = env
	_world.add_child(we)

	var sun := DirectionalLight3D.new()
	Signatur.sonne_wie_kampf(sun, Kampfort.tusche() == "licht")
	_world.add_child(sun)

	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_FRUSTUM
	_cam.size = float(_cfg["cam_size"])
	_cam.near = float(_cfg["cam_near_m"])
	_cam.far = float(_cfg["cam_far_m"])
	_world.add_child(_cam)
	_cam.global_position = _basis_pos + _vec3(_cfg["cam_pos"] as Array)
	_cam.look_at(_basis_pos + _vec3(_cfg["cam_ziel"] as Array), Vector3.UP)
	_cam.make_current()
	_ink_mats.clear()
	if Kampfort.tusche() == "licht":
		_ink_mats.append_array(Signatur.tusche_licht(_cam))
		Signatur.nachfuehren(_ink_mats, _cam, sun, _basis_pos + Vector3(0.0, float(_cfg["anker_y_m"]), 0.0), _vp_size)


func _temp_aufraeumen() -> void:
	if _tafel != null:
		var tn: Variant = _tafel.get("node")
		if tn is Node and is_instance_valid(tn):
			(tn as Node).queue_free()
		_tafel = null
	for ov: Node in _overlays:
		if is_instance_valid(ov):
			ov.call("cleanup_overlays")
			ov.queue_free()
	_overlays.clear()
	for n: Node in _knoten:
		if is_instance_valid(n):
			n.queue_free()
	_knoten.clear()


func _szenen_aufraeumen() -> void:
	for k: Variant in _szenen_offen.keys():
		var e: Variant = _szenen_offen[k]
		if e is Dictionary:
			var n: Variant = (e as Dictionary).get("node", null)
			if n is Node and is_instance_valid(n):
				(n as Node).queue_free()
	_szenen_offen.clear()


func _aufraeumen() -> void:
	_temp_aufraeumen()
	_szenen_aufraeumen()
	_ink_mats.clear()
	if _world != null and is_instance_valid(_world):
		_world.queue_free()
		_world = null
	_cam = null
	for pair: Variant in _saved_envs:
		var arr: Array = pair as Array
		var we_old: Variant = arr[0]
		if is_instance_valid(we_old) and we_old is WorldEnvironment:
			(we_old as WorldEnvironment).environment = arr[1] as Environment
	_saved_envs.clear()
	for l_v: Variant in _saved_suns:
		if is_instance_valid(l_v) and l_v is Light3D:
			(l_v as Light3D).visible = true
	_saved_suns.clear()
	for sv_pair: Variant in _saved_svs:
		var sa: Array = sv_pair as Array
		if is_instance_valid(sa[0]) and sa[0] is SubViewport:
			(sa[0] as SubViewport).render_target_update_mode = int(sa[1]) as SubViewport.UpdateMode
	_saved_svs.clear()
	for svc_v: Variant in _saved_svcs:
		if is_instance_valid(svc_v) and svc_v is SubViewportContainer:
			(svc_v as SubViewportContainer).visible = true
	_saved_svcs.clear()
	if _prev_cam != null and is_instance_valid(_prev_cam):
		_prev_cam.make_current()
	_prev_cam = null
	if _schatten_vorher > 0:
		RenderingServer.directional_shadow_atlas_set_size(_schatten_vorher, true)
		_schatten_vorher = -1


func _exit_tree() -> void:
	_aufraeumen()
	_laeuft = false


func _ward_dummy(anker: Vector3) -> Node3D:
	var fig := Node3D.new()
	var sk := Skeleton3D.new()
	sk.add_bone("root")
	fig.add_child(sk)
	var skin := Skin.new()
	skin.add_bind(0, Transform3D.IDENTITY)
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = float(_cfg["ward_dummy_radius_m"])
	cm.height = float(_cfg["ward_dummy_hoehe_m"])
	mi.mesh = cm
	mi.skin = skin
	var mat := ShaderMaterial.new()
	mat.shader = load("res://kampf/toon.gdshader")
	mi.material_override = mat
	sk.add_child(mi)
	_world.add_child(fig)
	fig.global_position = anker
	return fig


func _r2_instanz(skey: String, pfad: String) -> Dictionary:
	if _szenen_offen.has(skey):
		return _szenen_offen[skey] as Dictionary
	var sc_res: Resource = load(pfad)
	if not (sc_res is PackedScene):
		return {}
	var inst: Node = (sc_res as PackedScene).instantiate()
	for kv: Array in [["fly_on_ready", false], ["autoplay", false], ["auto_free", false], ["collision_mask", 0], ["impact_on_expire", false]]:
		if kv[0] in inst:
			inst.set(kv[0], kv[1])
	_licht_frei(inst)
	var teile: Array[Node] = _sichtbare_teile(inst)
	for ch: Node in teile:
		if ch is Node3D:
			(ch as Node3D).visible = false
		if ch is GPUParticles3D:
			(ch as GPUParticles3D).emitting = false
	_world.add_child(inst)
	inst.set_process(false)
	var anker := _basis_pos + Vector3(0.0, float(_cfg["anker_y_m"]), 0.0)
	if inst is Node3D:
		(inst as Node3D).global_position = anker
	var entry: Dictionary = {"node": inst, "teile": teile, "basis": anker}
	_szenen_offen[skey] = entry
	return entry


func _schritt_spawn(step: Dictionary) -> Dictionary:
	var typ: String = String(step["typ"])
	var anker := _basis_pos + Vector3(0.0, float(_cfg["anker_y_m"]), 0.0)
	var strahl_l: float = float(_cfg["strahl_laenge_m"])
	var extra_frames: int = 0
	var trail_node: Node = null
	var trail_parent: Node3D = null
	var trail_basis: Vector3 = anker
	match typ:
		"PAUSE":
			pass
		"TAFEL":
			_tafel = Tafel.new(_world, _cam)
			_tafel.call("begin", _vp_size)
			_tafel.set("depth", float(_cfg["tafel_tiefe_m"]))
			var mitte: Vector2 = _vp_size * float(_cfg["tafel_mitte_faktor"])
			var mid_v: float = float(_cfg["tafel_mid"])
			for _i: int in int(_cfg["tafel_ecken"]):
				_tafel.call("_v", mitte, Color(0.0, 0.0, 0.0, 0.0), Vector2.ZERO, 0.0, mid_v)
			_tafel.call("end")
		"WARD_HAUT":
			var fig_h := _ward_dummy(_basis_pos)
			_knoten.append(fig_h)
			var wcfg: Dictionary = WirkungsVfx.zustand_regel("WARD")
			var sh_map: Dictionary = wcfg.get("shader", {}) as Dictionary
			var sh_h: Shader = load(String(sh_map.get("haut", ""))) as Shader
			if sh_h != null:
				var om := ShaderMaterial.new()
				om.shader = sh_h
				om.set_shader_parameter("fade", 0.0)
				for mi_n: Node in fig_h.find_children("*", "MeshInstance3D", true, false):
					(mi_n as MeshInstance3D).material_overlay = om
		"WARD_SCHLEIER":
			var fig := _ward_dummy(_basis_pos)
			_knoten.append(fig)
			var vfx_w := WirkungsVfx.new()
			fig.add_child(vfx_w)
			vfx_w.setup("WARD", float(_cfg["ward_dummy_hoehe_m"]), float(_cfg["ward_dummy_radius_m"]),
				float(_cfg["ward_dummy_laenge_m"]), false, int(_cfg["ward_dummy_seed"]), 0.0,
				float(_cfg["ward_dummy_entfernung_m"]), fig, _cam, int(_cfg["ward_dummy_blut"]))
			vfx_w.set_process(false)
			vfx_w.fade = 0.0
			vfx_w._apply_fade()
			_overlays.append(vfx_w)
		"R2_PIECE":
			var entry: Dictionary = _r2_instanz(String(step["skey"]), String(step["pfad"]))
			if not entry.is_empty():
				var teile: Array = entry["teile"]
				var idx: int = int(step["teil_idx"])
				for ti: int in teile.size():
					var tn: Node = teile[ti]
					if not is_instance_valid(tn):
						continue
					var an: bool = (ti == idx)
					if tn is Node3D:
						(tn as Node3D).visible = an
					if tn is GPUParticles3D:
						(tn as GPUParticles3D).emitting = an
					elif tn is MeshInstance3D and "spiral_radius" in tn and "emitting" in tn:
						tn.set("emitting", an)
						tn.set_process(an)
						if an:
							trail_node = tn
							trail_parent = entry["node"] as Node3D
							trail_basis = entry["basis"] as Vector3
							extra_frames = maxi(int(_cfg["trail_frames"]) - 1, 0)
		"R2_CLOSE":
			var sk_r2: String = String(step["skey"])
			if _szenen_offen.has(sk_r2):
				var nd_r2: Node = (_szenen_offen[sk_r2] as Dictionary)["node"] as Node
				if is_instance_valid(nd_r2):
					nd_r2.queue_free()
				_szenen_offen.erase(sk_r2)
		"M_LICHT":
			var cnt_l: int = int(step["cnt"])
			var ab_m: float = float(_cfg["arkan_licht_abstand_m"])
			for li_m: int in cnt_l:
				var olm := OmniLight3D.new()
				olm.omni_range = float(_cfg["arkan_licht_reichweite_m"])
				olm.light_energy = float(_cfg["arkan_licht_energie"])
				olm.shadow_enabled = false
				_world.add_child(olm)
				olm.global_position = anker + Vector3(float(li_m) * ab_m, 0.0, 0.0)
				_knoten.append(olm)
			var sc_m: Resource = load(String(step["pfad"]))
			if sc_m is PackedScene:
				var nd_m: Node = (sc_m as PackedScene).instantiate()
				for gp_v: Node in nd_m.find_children("*", "GPUParticles3D", true, false):
					var gpm: GPUParticles3D = gp_v as GPUParticles3D
					if gpm.draw_pass_1 != null:
						var mi_g := MeshInstance3D.new()
						mi_g.mesh = gpm.draw_pass_1
						mi_g.material_override = gpm.material_override
						_world.add_child(mi_g)
						mi_g.global_position = anker
						_knoten.append(mi_g)
				for m_ex: Node in nd_m.find_children("*", "MeshInstance3D", true, false):
					var mex: MeshInstance3D = m_ex as MeshInstance3D
					var mi_e := MeshInstance3D.new()
					mi_e.mesh = mex.mesh if (mex.mesh != null and not (mex.mesh is ImmediateMesh)) else QuadMesh.new()
					mi_e.material_override = mex.material_override
					_world.add_child(mi_e)
					mi_e.global_position = anker
					_knoten.append(mi_e)
				nd_m.free()
		"VFX_RAYS", "VFX_BURNING_HANDS":
			var kind_s: String = "RAYS" if typ == "VFX_RAYS" else "BURNING_HANDS"
			var zd: Dictionary = Figur.zauber_cast_daten(kind_s)
			var dauer_s: float = float(zd.get("dauer_s", float(_cfg["vfx_dauer_standard_s"])))
			var arrive_s: float = float(zd.get("arrive_share", float(_cfg["vfx_ankunft_standard"])))
			var flame_e: float = float(zd.get("flame_end", float(_cfg["vfx_flamme_ende_standard"]))) if kind_s == "BURNING_HANDS" else 0.0
			var vz: Node3D = VfxZauberSkript.new()
			var vk: int = VfxZauberSkript.Kind.RAYS if kind_s == "RAYS" else VfxZauberSkript.Kind.BURNING_HANDS
			_world.add_child(vz)
			var anker_lokal := Vector3(0.0, float(_cfg["anker_y_m"]), 0.0)
			vz.call("setup", vk, anker_lokal, anker_lokal + Vector3(strahl_l, 0.0, 0.0), 1, dauer_s, arrive_s, flame_e, 0.0)
			vz.call("set_progress", float(_cfg["vfx_fortschritt"]))
			vz.call("orient_billboards", _cam)
			_knoten.append(vz)
		"OMNI2":
			var col_o: Color = _farbe(_cfg["omni_farbe"] as Array)
			var ab_o: float = float(_cfg["omni_abstand_m"])
			for li: int in int(_cfg["omni_anzahl"]):
				var ol := OmniLight3D.new()
				ol.light_color = col_o
				ol.omni_range = float(_cfg["omni_reichweite_m"])
				ol.light_energy = float(_cfg["omni_energie"])
				ol.shadow_enabled = false
				_world.add_child(ol)
				ol.global_position = anker + Vector3(float(li) * ab_o, 0.0, 0.0)
				_knoten.append(ol)
		"R1_PIECE":
			var sk_r1: String = String(step["skey"])
			var pf_r1: Node3D = null
			if _szenen_offen.has(sk_r1):
				pf_r1 = (_szenen_offen[sk_r1] as Dictionary)["node"] as Node3D
			else:
				pf_r1 = TrefferFx.projektil(String(step["r1"]))
				if pf_r1 != null:
					_licht_frei(pf_r1)
					_world.add_child(pf_r1)
					pf_r1.global_position = anker
					if pf_r1.has_method("launch"):
						var r1_lokal := Vector3(0.0, float(_cfg["anker_y_m"]), 0.0)
						pf_r1.call("launch", r1_lokal, r1_lokal + Vector3(strahl_l, 0.0, 0.0))
					_szenen_offen[sk_r1] = {"node": pf_r1}
			if pf_r1 != null:
				var pn: Node = pf_r1.get_node_or_null(String(step["teil"]))
				if pn != null:
					if pn.has_method("play"):
						pn.call("play")
					for p_n: Node in pn.find_children("*", "GPUParticles3D", true, false):
						var gp_r: GPUParticles3D = p_n as GPUParticles3D
						gp_r.visible = true
						gp_r.emitting = true
		"R1_CLOSE":
			var sk_c: String = String(step["skey"])
			if _szenen_offen.has(sk_c):
				var nd_c: Node = (_szenen_offen[sk_c] as Dictionary)["node"] as Node
				if is_instance_valid(nd_c):
					nd_c.queue_free()
				_szenen_offen.erase(sk_c)
	return {"extra": extra_frames, "trail": trail_node, "parent": trail_parent, "basis": trail_basis}


func _ausfuehren(eltern: Node, plan: Array[Dictionary]) -> void:
	var tree: SceneTree = eltern.get_tree()
	_setup_welt(tree.root)
	var t0_us: int = Time.get_ticks_usec()
	var t_prev_us: int = t0_us
	var max_frame_ms: float = 0.0
	var schritte: int = 0
	var versatz_m: float = float(_cfg["trail_versatz_m"])
	var trail_dt: float = float(_cfg["trail_dt_s"])
	var pause_f: int = maxi(int(_cfg["pause_frames"]), 1)
	var log_schritte: bool = OS.get_environment("VW_LOG") != ""
	var z_step_prev: Dictionary = {}
	if log_schritte:
		z_step_prev = {
			"S": int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE)),
			"P": int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)),
		}
	letzter_plan = plan_string(plan)
	# Tusche-Quad vor dem ersten Vorwaerm-Stueck einmal getrennt zeichnen, damit es nicht auf TAFEL#0 aufaddiert.
	await tree.process_frame
	t_prev_us = Time.get_ticks_usec()
	if log_schritte:
		var s_init: int = int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE))
		var p_init: int = int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION))
		print("VW_STEP INIT_INK#0 sub=0 dt=%.2f ms S+%d P+%d cam=%s" % [
			float(t_prev_us - t0_us) / 1000.0,
			s_init - int(z_step_prev["S"]), p_init - int(z_step_prev["P"]), str(_cam != null and _cam.is_current())
		])
		z_step_prev["S"] = s_init
		z_step_prev["P"] = p_init
		if float(t_prev_us - t0_us) / 1000.0 > max_frame_ms:
			max_frame_ms = float(t_prev_us - t0_us) / 1000.0
	else:
		var init_ms: float = float(t_prev_us - t0_us) / 1000.0
		if init_ms > max_frame_ms:
			max_frame_ms = init_ms
	schritte += 1

	for step: Dictionary in plan:
		if not is_instance_valid(eltern) or not eltern.is_inside_tree() or not is_inside_tree():
			return
		if log_schritte:
			print("VW_BEGIN %s#%d" % [String(step["typ"]), int(step.get("teil_idx", step.get("cnt", 0)))])
		var info: Dictionary = _schritt_spawn(step)
		var extra: int = int(info["extra"])
		var trail_n: Variant = info["trail"]
		var parent_n: Variant = info["parent"]
		var basis_v: Vector3 = info["basis"] as Vector3
		var frames_hier: int = pause_f + extra
		for sub_i: int in frames_hier:
			await tree.process_frame
			var t_now_us: int = Time.get_ticks_usec()
			var dt_ms: float = float(t_now_us - t_prev_us) / 1000.0
			t_prev_us = t_now_us
			if dt_ms > max_frame_ms:
				max_frame_ms = dt_ms
			schritte += 1
			if log_schritte:
				var s_now: int = int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE))
				var p_now: int = int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION))
				print("VW_STEP %s#%d sub=%d dt=%.2f ms S+%d P+%d cam=%s" % [
					String(step["typ"]), int(step.get("teil_idx", step.get("cnt", 0))), sub_i, dt_ms,
					s_now - int(z_step_prev["S"]), p_now - int(z_step_prev["P"]), str(_cam != null and _cam.is_current())
				])
				z_step_prev["S"] = s_now
				z_step_prev["P"] = p_now
			if not is_instance_valid(eltern) or not eltern.is_inside_tree() or not is_inside_tree():
				return
			if trail_n is Node and is_instance_valid(trail_n) and parent_n is Node3D and is_instance_valid(parent_n) and sub_i < extra:
				(parent_n as Node3D).global_position = basis_v + Vector3(versatz_m * float(sub_i + 1), 0.0, 0.0)
				(trail_n as Node).call("_process", trail_dt)
		_temp_aufraeumen()
		if step.has("cache"):
			_gewaermt[_cache_key(String(step["cache"]))] = true

	letzte_schritte = schritte
	letzte_ms = float(Time.get_ticks_usec() - t0_us) / 1000.0
	letztes_max_ms = max_frame_ms
