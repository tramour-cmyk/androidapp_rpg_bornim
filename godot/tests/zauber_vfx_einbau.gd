# Auftrag 22 (Chef 24.12., 11:49): Einbau-Pruefung fuer Glutstrahlen (RAYS v3) & Flammenfaecher (BURNING_HANDS).
# 1. Immer (ohne Kaufmodelle): prueft regeln/zauber_cast.json, Aufbau/Fortschritt/Reset/Schattenlichter von VfxZauber sowie
#    sauberen 2D-Rueckfall ohne zauber-bewegungen.bin.
# 2. Mit Kaufmodellen + zauber-bewegungen.bin: prueft im echten Probe-Kampf (--fixed-fps 30):
#    - Startzeit (0 VFX vor t_hold_s, Aktivierung innerhalb +/-1 Bild um t_hold_s),
#    - Handansatz (< 0,03 m an hand_welt("hand_r" / "hand_l")),
#    - Hold-Stillstand (< 0,02 m Drift waehrend dauer_s) & Rueckkehr in Ruhe,
#    - alle 4 Tempostufen (langsam 1,35 / normal 1,0 / schnell 0,7 / super schnell 0,25) halten Hand und Strahl zusammen,
#    - beide Geschlechter, alle 5 Voelker (HUMAN, ELF, DWARF, HALFLING, HALF_ORC) und Kleriker (Handansatz an hand_r/hand_l).
# Ohne Kaufmodelle / zauber-bewegungen.bin: Teil 2 uebersprungen, Exit 0.
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/zauber_vfx_einbau.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Figur = preload("res://kampf/figur.gd")
const VfxZauberSkript = preload("res://kampf/vfx_zauber.gd")

const FPS := 30.0
const ANSATZ_MAX_M := 0.03
const KLANG_BILDER := 2        # K1-137: so viele Bilder darf der Klang höchstens neben dem Abflug beginnen
const START_MAX_M := 0.05      # K1-137: Startort zur Spitze oder Hand (wie arkan_993)
const HAND_VOR_MIN := 0.25     # K1-137: so viele Körperhöhen ist die wirkende Hand beim Loslassen vor der Mitte; beim Ausholen höchstens 0,1
const HOLD_DRIFT_MAX_M := 0.02

var fehler := 0


## hört statt des Autoloads Klang mit, rechnet aber wie das Spiel (wie tests/netz_klang.gd)
class Zeuge extends "res://klang/klang.gd":
	var gehoert: Array = []     # [Klang, Bild]
	func effekt(id: String, _pegel := 0.8, _tempo := 1.0, _nr := -1) -> void:
		gehoert.append([id, Engine.get_process_frames()])

var zeuge: Zeuge


func _initialize() -> void:
	_lauf.call_deferred()


func _gut(ok: bool, text: String) -> void:
	print(("gut " if ok else "FEHLER ") + text)
	if not ok:
		fehler += 1


func _sicher_quit(code: int) -> void:
	Engine.time_scale = 1.0
	Bedienung.tempo = 1
	quit(code)


func _hat_andere_kaufmodelle() -> bool:
	if OS.get_environment("KAUF") != "":
		return true
	var d := DirAccess.open("res://daten")
	if d == null:
		return false
	for fn: String in d.get_files():
		if not fn.ends_with(".bin") or fn == "zauber-bewegungen.bin":
			continue
		if fn.begins_with("held_") or fn in ["kampf-bewegungen.bin", "bewegungen.bin", "stab-bewegungen.bin", "sturz-bewegungen.bin", "schuss-bewegungen.bin", "haare.bin", "haare_w.bin"]:
			return true
	return false


func _pruefe_modul() -> void:
	var reg: Dictionary = Figur.zauber_cast_regel()
	_gut(not reg.is_empty(), "zauber_cast.json geladen")
	var vreg: Dictionary = VfxZauberSkript.regel()
	_gut(not vreg.is_empty(), "vfx_zauber.json geladen")
	var bh_reg: Dictionary = vreg.get("burning_hands", {}) as Dictionary
	var bh_sh: Dictionary = bh_reg.get("shader", {}) as Dictionary
	var bh_keys_ok := true
	for req_k: String in ["farbe_kern", "farbe_mantel", "farbe_saum", "kern_breite", "kern_deckung", "saum_ab", "staerke", "deckung"]:
		if not bh_sh.has(req_k):
			bh_keys_ok = false
	_gut(bh_keys_ok, "burning_hands.shader Schluessel in vfx_zauber.json vollstaendig")
	var fan_code: String = (VfxZauberSkript.SH_FAN as Shader).code
	var fan_rm := ""
	for fan_ln: String in fan_code.split("\n"):
		var tr: String = fan_ln.strip_edges()
		if tr.begins_with("render_mode "):
			fan_rm = tr
			break
	_gut(fan_rm.contains("blend_premul_alpha") and not fan_rm.contains("blend_add"), "vfx_flammenfaecher.gdshader render_mode nutzt blend_premul_alpha (kein blend_add)")
	for kind: String in ["RAYS", "BURNING_HANDS"]:
		var zd: Dictionary = Figur.zauber_cast_daten(kind)
		_gut(not zd.is_empty() and Figur.zauber_cast_pruefe_eintrag(kind, zd), "%s Schluessel in zauber_cast.json vollstaendig" % kind)

	# Pflichtschluessel-Schutz: fehlender Wert darf keinen stillen Ersatzwert liefern
	var probe_unvollstaendig: Dictionary = Figur.zauber_cast_daten("RAYS").duplicate(true)
	probe_unvollstaendig.erase("dauer_s")
	_gut(not Figur.zauber_cast_pruefe_eintrag("RAYS_PROBE", probe_unvollstaendig, false), "Fehlender Pflichtschluessel 'dauer_s' wird abgewiesen (kein Ersatzwert)")

	var cam := Camera3D.new()
	root.add_child(cam)
	cam.global_position = Vector3(0.0, 1.5, 5.0)
	cam.look_at(Vector3.ZERO, Vector3.UP)

	var vfx: Node3D = VfxZauberSkript.new()
	root.add_child(vfx)
	for spec: Array in [[VfxZauberSkript.Kind.RAYS, "RAYS"], [VfxZauberSkript.Kind.BURNING_HANDS, "BURNING_HANDS"]]:
		var vk: int = int(spec[0])
		var nm: String = str(spec[1])
		var zd: Dictionary = Figur.zauber_cast_daten(nm)
		var dur: float = float(zd["dauer_s"])
		var arr_s: float = float(zd["arrive_share"])
		var fl_end: float = float(zd["flame_end"]) if nm == "BURNING_HANDS" else 0.0
		vfx.setup(vk, Vector3(-1.5, 1.15, 0.0), Vector3(1.5, 0.65, 0.0), 42, dur, arr_s, fl_end, 0.0)
		_gut(vfx.draw_call_estimate == 5, "%s draw_call_estimate == 5 (%d)" % [nm, vfx.draw_call_estimate])
		if nm == "BURNING_HANDS":
			var m_main: ShaderMaterial = vfx._mat_main
			var dk_soll: float = float(bh_sh["deckung"])
			var dk_ist: float = float(m_main.get_shader_parameter("deckung")) if m_main != null else -1.0
			var km_arr: Array = bh_sh["farbe_mantel"] as Array
			var km_soll := Vector3(float(km_arr[0]), float(km_arr[1]), float(km_arr[2]))
			var km_ist: Variant = m_main.get_shader_parameter("farbe_mantel") if m_main != null else null
			_gut(m_main != null and absf(dk_ist - dk_soll) < 0.001 and km_ist is Vector3 and (km_ist as Vector3).distance_to(km_soll) < 0.001, "BURNING_HANDS Shader-Parameter aus vfx_zauber.json gesetzt (deckung=%.2f)" % dk_ist)
		var shadow_lights := 0
		var shadow_meshes := 0
		for c: Node in vfx.get_children():
			if c is OmniLight3D and (c as OmniLight3D).shadow_enabled:
				shadow_lights += 1
			if c is GeometryInstance3D and (c as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				shadow_meshes += 1
		_gut(shadow_lights == 0 and shadow_meshes == 0, "%s 0 Schattenlichter / 0 Schattenmeshes" % nm)
		for pv: float in [0.0, 0.35, 1.0]:
			vfx.set_progress(pv)
			vfx.orient_billboards(cam)
		vfx.set_progress(0.35)
		_gut(vfx.get_active_lights().size() >= 1, "%s aktive OmniLights bei p=0.35" % nm)
	vfx.queue_free()
	cam.queue_free()


func _pruefe_alle_figuren() -> void:
	var pruef_faelle: Array[Array] = []
	for volk: String in ["HUMAN", "ELF", "DWARF", "HALFLING", "HALF_ORC"]:
		for g: String in ["m", "w"]:
			pruef_faelle.append(["Zauberlehrling", volk, g])
	pruef_faelle.append(["Klosterschüler", "HUMAN", "m"])
	pruef_faelle.append(["Klosterschüler", "DWARF", "w"])
	pruef_faelle.append(["Klosterschüler", "HALF_ORC", "m"])

	var bew_sc: Node3D = Gebiet.lade_glb(Figur.ZAUBER_BEW)
	var ap0: AnimationPlayer = bew_sc.find_child("AnimationPlayer", true, false) as AnimationPlayer if bew_sc else null
	if ap0 == null:
		_gut(false, "zauber-bewegungen.bin ohne AnimationPlayer")
		return

	var an_c2: Animation = ap0.get_animation("Wiz_Cast02") if ap0.has_animation("Wiz_Cast02") else null
	var an_c5: Animation = ap0.get_animation("Wiz_Cast05") if ap0.has_animation("Wiz_Cast05") else null
	_gut(an_c2 != null and an_c5 != null, "zauber-bewegungen.bin enthaelt Wiz_Cast02 & Wiz_Cast05")

	var rd: Dictionary = Figur.zauber_cast_daten("RAYS")
	var bd: Dictionary = Figur.zauber_cast_daten("BURNING_HANDS")
	var t_hold_2: float = float(rd["t_hold_s"])
	var t_hold_5: float = float(bd["t_hold_s"])

	var ok_alle := true
	var fehler_text := ""
	for fall: Array in pruef_faelle:
		var hk: String = str(fall[0])
		var volk: String = str(fall[1])
		var g: String = str(fall[2])
		if not HeldFigur.da(hk, g):
			continue
		var m: Node3D = HeldFigur.baue({"herkunft": hk, "volk": volk, "aussehen": {"geschlecht": g}, "ausruestung": {}}, [])
		if m == null:
			ok_alle = false
			fehler_text = "HeldFigur.baue fehlgeschlagen: %s %s %s" % [hk, volk, g]
			break
		root.add_child(m)
		var sk: Skeleton3D = Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		var ap: AnimationPlayer = m.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if sk == null or ap == null:
			ok_alle = false
			fehler_text = "Skeleton/AnimationPlayer fehlt: %s %s %s" % [hk, volk, g]
			m.queue_free()
			break
		var f: float = sk.get_bone_rest(sk.find_bone("pelvis")).origin.length() / HeldFigur.bew_becken
		var pfad: String = str(HeldFigur._pfad(m, sk))
		var lib: AnimationLibrary = ap.get_animation_library("")
		for spec: Array in [["Wiz_Cast02", an_c2, "hand_r", t_hold_2], ["Wiz_Cast05", an_c5, "hand_l", t_hold_5]]:
			var cname: String = str(spec[0])
			var src_an: Animation = spec[1] as Animation
			var bone_nm: String = str(spec[2])
			var th: float = float(spec[3])
			var an: Animation = src_an.duplicate(true) as Animation
			for t: int in range(an.get_track_count() - 1, -1, -1):
				var bn: String = String(an.track_get_path(t)).get_slice(":", 1)
				an.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
				var ty: Animation.TrackType = an.track_get_type(t)
				if ty == Animation.TYPE_SCALE_3D or (ty == Animation.TYPE_POSITION_3D and bn not in ["pelvis", "root"]) or sk.find_bone(bn) < 0:
					an.remove_track(t)
				elif ty == Animation.TYPE_POSITION_3D:
					for i: int in an.track_get_key_count(t):
						an.track_set_key_value(t, i, an.track_get_key_value(t, i) * f)
			if lib.has_animation(cname):
				lib.remove_animation(cname)
			lib.add_animation(cname, an)
			ap.play(cname, 0.0)
			ap.seek(th, true)
			ap.pause()
			sk.force_update_all_bone_transforms()
			var bi: int = sk.find_bone(bone_nm)
			var pel_i: int = sk.find_bone("pelvis")
			if bi < 0 or pel_i < 0:
				ok_alle = false
				fehler_text = "Knochen fehlt (%s): %s %s %s" % [bone_nm, hk, volk, g]
				break
			var hp: Vector3 = sk.global_transform * sk.get_bone_global_pose(bi).origin
			var pp: Vector3 = sk.global_transform * sk.get_bone_global_pose(pel_i).origin
			if hp.y < 0.3 or hp.y > 2.4 or hp.z - pp.z < 0.12:
				ok_alle = false
				fehler_text = "Handlage unplausibel %s %s %s %s: hand=%s pelvis=%s" % [hk, volk, g, bone_nm, hp, pp]
				break
		m.queue_free()
		if not ok_alle:
			break
	bew_sc.free()
	_gut(ok_alle, "Alle 5 Voelker x 2 Geschlechter + Kleriker (Handknochen bei Hold)" if ok_alle else fehler_text)


func _messe_zauber_im_kampf(kf: Node, caster: Node3D, target: Node3D, kind: String, tempo_stufe: int) -> Dictionary:
	var faktor: float = [1.35, 1.0, 0.7, 0.25][tempo_stufe]
	Bedienung.tempo = tempo_stufe
	kf.tempo = faktor
	Engine.time_scale = 1.0 / faktor
	await process_frame

	var ui: Node = kf.ui
	var zd: Dictionary = Figur.zauber_cast_daten(kind)
	var knochen: String = String(zd["knochen"])
	var t_start: float = float(zd["t_start_s"])
	var t_hold: float = float(zd["t_hold_s"])
	var t_end: float = float(zd["t_end_s"])
	var dauer_s: float = float(zd["dauer_s"])
	var pre_ms: float = maxf(t_hold - t_start, 0.0) * 1000.0
	var total_game_ms: float = (maxf(t_hold - t_start, 0.0) + dauer_s + maxf(t_end - t_hold, 0.0)) * 1000.0

	var vfx_vorher: int = ui._vfx_zauber.size()
	var spell_vorher: int = ui.spells.size()
	var clk0: float = kf.clock_ms
	var los_ms: int = caster.strike(target, {"spell": kind, "roll": null})
	var step_ms: float = ui.cast(kind, caster.fighter.id, target.fighter.id, false, false, float(los_ms))
	var soll_start_clk: float = float(los_ms) + step_ms

	var frames := 0
	var vfx_start_clk := -1.0
	var vfx_end_clk := -1.0
	var vfx_start_frame := -1
	var vfx_end_frame := -1
	var ansatz_m := INF
	var hold_hand0 := Vector3.INF
	var hold_drift := 0.0
	var vor_hold_vfx := false
	var vfx_node: Node3D = null

	var max_frames: int = int(ceil((total_game_ms * faktor / 1000.0) * FPS)) + 30
	while frames < max_frames:
		await process_frame
		frames += 1
		var el_clk: float = kf.clock_ms - clk0
		if vfx_node == null and ui._vfx_zauber.size() > vfx_vorher:
			var rec: Dictionary = ui._vfx_zauber[vfx_vorher]
			vfx_node = rec.get("node") as Node3D
			vfx_start_clk = float(rec.get("t0", kf.clock_ms)) - clk0
			vfx_start_frame = frames
			var hw: Variant = caster.hand_welt(knochen)
			if hw != null and vfx_node != null:
				ansatz_m = (vfx_node.from_pos as Vector3).distance_to(hw as Vector3)
				hold_hand0 = hw as Vector3
		elif vfx_node == null and el_clk < soll_start_clk - (1000.0 / FPS) / faktor * 1.5:
			if ui._vfx_zauber.size() > vfx_vorher:
				vor_hold_vfx = true

		if vfx_node != null and is_instance_valid(vfx_node):
			var hw2: Variant = caster.hand_welt(knochen)
			if hw2 != null and hold_hand0 != Vector3.INF:
				hold_drift = maxf(hold_drift, (hw2 as Vector3).distance_to(hold_hand0))
		elif vfx_start_frame >= 0 and vfx_end_frame < 0:
			vfx_end_frame = frames
			vfx_end_clk = el_clk

		if el_clk >= total_game_ms + 120.0 and not is_instance_valid(vfx_node) and String(caster.anim.current_animation) in ["Kampfstehen", "SS_IdleCombat", "P1_IdleCombat", "Stehen"]:
			break

	var idle_ok: bool = String(caster.anim.current_animation) in ["Kampfstehen", "SS_IdleCombat", "P1_IdleCombat", "Stehen"]
	var real_start_ms: float = float(vfx_start_frame) * (1000.0 / FPS)
	var real_vfx_dur_ms: float = float(vfx_end_frame - vfx_start_frame) * (1000.0 / FPS)
	var real_total_ms: float = float(frames) * (1000.0 / FPS)

	Engine.time_scale = 1.0
	Bedienung.tempo = 1
	kf.tempo = 1.0

	return {
		"faktor": faktor,
		"los_ms": los_ms,
		"spell_2d_neu": ui.spells.size() - spell_vorher,
		"vor_hold_vfx": vor_hold_vfx,
		"vfx_started": vfx_start_frame >= 0,
		"vfx_start_clk": vfx_start_clk,
		"vfx_end_clk": vfx_end_clk,
		"pre_ms": pre_ms,
		"soll_start_clk": soll_start_clk,
		"dauer_ms": dauer_s * 1000.0,
		"ansatz_m": ansatz_m,
		"hold_drift": hold_drift,
		"idle_ok": idle_ok,
		"real_start_ms": real_start_ms,
		"real_vfx_dur_ms": real_vfx_dur_ms,
		"real_total_ms": real_total_ms,
	}


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	_pruefe_modul()

	var p := Probe.new()
	p.hero_cls = "CLERIC"
	p.merc_cls = "WIZARD"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i: int in 4:
		await process_frame
	var kf: Node = p.fight
	if kf == null:
		_gut(false, "Probe-Kampf nicht gestartet")
		p.queue_free()
		_sicher_quit(1)
		return
	kf.messpause = true

	var wizard: Node3D = kf.figures.get("merc")
	var cleric: Node3D = kf.figures.get("hero")
	var wolf: Node3D = kf.figures.get("wolf1")
	if wizard == null or cleric == null or wolf == null:
		_gut(false, "Probe-Kampffiguren fehlen")
		_sicher_quit(1)
		return

	var hat_kauf: bool = wizard.kauf or _hat_andere_kaufmodelle()
	var hat_zauber_bew: bool = FileAccess.file_exists(Figur.ZAUBER_BEW)
	if hat_kauf and not hat_zauber_bew:
		_gut(false, "Kaufmodelle vorhanden, aber %s fehlt!" % Figur.ZAUBER_BEW)
		p.queue_free()
		_sicher_quit(1)
		return
	if hat_kauf and not wizard.kauf:
		_gut(false, "Kaufmodelle unvollstaendig (wizard.kauf == false trotz anderer Kauf-.bin)")
		p.queue_free()
		_sicher_quit(1)
		return
	if not hat_kauf:
		if hat_zauber_bew:
			_gut(false, "%s vorhanden ohne Kaufmodelle" % Figur.ZAUBER_BEW)
			p.queue_free()
			_sicher_quit(1)
			return
		# ohne Kaufmodelle sauberer 2D-Rueckfall und sauber ueberspringen
		_gut(not wizard.kann_zauber_cast("RAYS") and not wizard.kann_zauber_cast("BURNING_HANDS"), "2D-Rueckfall ohne Kaufmodelle aktiv")
		var sp0: int = kf.ui.spells.size()
		var los_alt: int = wizard.strike(wolf, {"spell": "RAYS", "roll": null})
		kf.ui.cast("RAYS", "merc", "wolf1", false, false, float(los_alt))
		_gut(los_alt == 700 and kf.ui.spells.size() == sp0 + 1 and kf.ui._vfx_zauber.is_empty(), "2D-Rueckfall RAYS malt Tafel (busy=700ms)")
		print("übersprungen: keine Kaufmodelle (2D-Rueckfall aktiv)")
		p.queue_free()
		_sicher_quit(1 if fehler else 0)
		return

	_pruefe_alle_figuren()

	# Normalgeschwindigkeit: RAYS & BURNING_HANDS genau pruefen (inkl. Kleriker fuer BURNING_HANDS!)
	var frame_tol_ms: float = (1000.0 / FPS) * 1.5
	for case_spec: Array in [[wizard, "WIZARD", "RAYS"], [wizard, "WIZARD", "BURNING_HANDS"], [cleric, "CLERIC", "BURNING_HANDS"]]:
		var caster: Node3D = case_spec[0] as Node3D
		var cname: String = str(case_spec[1])
		var kind: String = str(case_spec[2])
		var m: Dictionary = await _messe_zauber_im_kampf(kf, caster, wolf, kind, 1)
		_gut(int(m["spell_2d_neu"]) == 0, "%s %s ohne 2D-Fallback-Zeichnung" % [cname, kind])
		_gut(not bool(m["vor_hold_vfx"]) and bool(m["vfx_started"]), "%s %s kein VFX vor Hold, startet beim Hold" % [cname, kind])
		_gut(absf(float(m["vfx_start_clk"]) - float(m["soll_start_clk"])) <= frame_tol_ms, "%s %s Startzeit %.1f ms (Soll %.1f ms)" % [cname, kind, float(m["vfx_start_clk"]), float(m["soll_start_clk"])])
		_gut(float(m["ansatz_m"]) < ANSATZ_MAX_M, "%s %s Handansatz %.4f m (< %.2f m)" % [cname, kind, float(m["ansatz_m"]), ANSATZ_MAX_M])
		_gut(float(m["hold_drift"]) < HOLD_DRIFT_MAX_M, "%s %s Hold-Stillstand %.4f m (< %.2f m)" % [cname, kind, float(m["hold_drift"]), HOLD_DRIFT_MAX_M])
		_gut(bool(m["idle_ok"]), "%s %s kehrt in Ruhehaltung zurueck (%s)" % [cname, kind, String(caster.anim.current_animation)])

	# Alle 4 Tempostufen (0=langsam 1.35, 1=normal 1.0, 2=schnell 0.7, 3=super schnell 0.25)
	for kind: String in ["RAYS", "BURNING_HANDS"]:
		for stufe: int in [0, 1, 2, 3]:
			var mt: Dictionary = await _messe_zauber_im_kampf(kf, wizard, wolf, kind, stufe)
			var f_t: float = float(mt["faktor"])
			var soll_start_real: float = float(mt["soll_start_clk"]) * f_t
			var soll_vfx_real: float = float(mt["dauer_ms"]) * f_t
			var tol_real: float = (1000.0 / FPS) * 2.2
			var ok_tempo: bool = bool(mt["vfx_started"]) \
				and absf(float(mt["real_start_ms"]) - soll_start_real) <= tol_real \
				and absf(float(mt["real_vfx_dur_ms"]) - soll_vfx_real) <= tol_real \
				and float(mt["ansatz_m"]) < ANSATZ_MAX_M \
				and float(mt["hold_drift"]) < HOLD_DRIFT_MAX_M
			_gut(ok_tempo, "Tempo %d (x%.2f) %s: Start %.0f ms (Soll %.0f), VFX %.0f ms (Soll %.0f), Ansatz %.4f m, Drift %.4f m" % [
				stufe, f_t, kind, float(mt["real_start_ms"]), soll_start_real, float(mt["real_vfx_dur_ms"]), soll_vfx_real, float(mt["ansatz_m"]), float(mt["hold_drift"])
			])

	p.queue_free()
	var autoload: Node = root.get_node_or_null("Klang")
	if autoload != null:
		root.remove_child(autoload)
		autoload.queue_free()
	zeuge = Zeuge.new()
	zeuge.name = "Klang"
	root.add_child(zeuge)
	for volk: String in ["Mensch", "Zwerg", "Hügelvolk"]:
		for waffe: String in ["quarterstaff", "staff", "wand", "dagger"]:
			await _pruefe_startort(volk, waffe)

	print("ZAUBERVFX %d Fehler" % fehler)
	_sicher_quit(1 if fehler else 0)


## K1-137 (Chef 01.01., 20:35: „wo entstehen die Zauber? … Also nicht im Nirgendwo“): jeder fliegende Zauber ohne eigenen Eintrag über
## den echten Weg (Meldung der Regeln -> kampfort.gd -> kampf_ui.gd). Im Augenblick des Loslassens beginnt er an der Stabspitze oder
## der wirkenden Hand (zauber_cast.json „startort“), Hand und Spitze zeigen nach vorn zum Ziel
func _pruefe_startort(volk: String, waffe: String) -> void:
	var st: Dictionary = Figur.zauber_cast_regel().get("standard", {})
	var h: BrsHeld = Testmodus.probeheld("Zauberlehrling", 3, volk)
	h.anlegen({"uid": 900, "base": waffe, "rarity": "COMMON", "ilvl": 1, "rolls": []})
	var a: Node = preload("res://kampf/aufruf.gd").new()
	root.add_child(a)
	a.starte("SPINNE", h, null, "wald", "tag", 2, -1, -1, 7, Callable(), {"blende": false})
	var kf: Variant = a.kampf
	kf.messpause = true
	for i: int in 40:
		await process_frame
	var f: Variant = kf.figures["hero"]
	var on: Variant = kf.figures[kf.mars.fighters().filter(func(x: Variant) -> bool: return x.side == "FOES")[0].id]
	var an_spitze: bool = String(st.get("startort", "spitze")) == "spitze" and waffe != "dagger"
	# jeder Zauber einmal am Menschen mit jeder Waffe; bei den anderen Völkern genügt einer, Bewegung und Startort sind dieselben
	for art: String in (["FIRE_BOLT", "MISSILES", "FIREBALL", "SACRED_FLAME"] if volk == "Mensch" else ["FIRE_BOLT"]):
		for i: int in 150:     # der vorige Zauber ist zu Ende, er steht wieder
			await process_frame
			if String(f.anim.current_animation) in ["Kampfstehen", "SS_IdleCombat", "P1_IdleCombat", "Stehen"]:
				break
		_gut(f.zauber_los_ms < 0, "Startort %s %s %s: kein Warten mehr vom vorigen Zauber (%d ms)" % [volk, waffe, art, f.zauber_los_ms])
		var da := {}
		for n: Node in kf.get_children():
			da[n.get_instance_id()] = true
		var fluege: int = kf.ui.arkan_fluege.size()
		kf.ui.spells.clear()
		kf.mars.casting = art
		kf.beats.clear()
		kf.mars._say(art, "hero", on.fighter.id, 0, null)
		kf.mars.casting = null
		zeuge.gehoert.clear()
		kf._play_say(kf.beats.pop_back().say)
		var von := Vector3.INF
		var vor: Array = []     # Hand und Spitze im Bild davor und danach: losgelassen wird dazwischen
		var jetzt: Array = [f.hand_welt(String(st.get("knochen", "hand_r"))), f.cast_point()]
		var ms := 0
		for i: int in 120:
			vor = jetzt
			await process_frame
			ms = roundi(i * 1000.0 / FPS)
			jetzt = [f.hand_welt(String(st.get("knochen", "hand_r"))), f.cast_point()]
			if kf.ui.arkan_fluege.size() > fluege:
				von = kf.ui.arkan_fluege[fluege][1]
			for n: Node in kf.get_children():
				if not da.has(n.get_instance_id()) and n.has_node("Muzzle"):
					von = (n.get_node("Muzzle") as Node3D).global_position
			for s: Dictionary in kf.ui.spells:
				if s.has("from"):
					von = s["from"]
			if von != Vector3.INF:
				break
		if von == Vector3.INF:
			_gut(false, "Startort %s %s %s: nichts losgeflogen" % [volk, waffe, art])
			continue
		var ab_bild: int = Engine.get_process_frames()
		var ziel: Vector3 = ((on.position - f.position) * Vector3(1, 0, 1)).normalized()
		var gross: float = f.hand_welt("Head").y - f.position.y     # am Knochen: Figur.head() ist für alle Völker gleich hoch
		var hand_vor: float = (jetzt[0] - f.position).dot(ziel) / gross
		var spitze_vor: float = (jetzt[1] - jetzt[0]).dot(ziel)
		var k: int = 1 if an_spitze else 0
		var weit: float = Geometry3D.get_closest_point_to_segment(von, vor[k], jetzt[k]).distance_to(von)
		# der Gleißstrahl fällt von oben auf das Ziel: bei ihm zählt nur die Haltung
		_gut((art == "SACRED_FLAME" or weit <= START_MAX_M) and hand_vor >= HAND_VOR_MIN and (waffe == "dagger" or spitze_vor > 0.0),
			"Startort %s %s %s: nach %d ms, %.3f m neben %s, Hand %.2f Körperhöhen vor, Spitze %.2f m vor der Hand" % [
			volk, waffe, art, ms, weit, "Stabspitze" if an_spitze else "Hand", hand_vor, spitze_vor])
		for i: int in KLANG_BILDER + 1:
			await process_frame
		var klang: String = zeuge._fx_klang(art)
		var wann: Array = zeuge.gehoert.filter(func(x: Array) -> bool: return x[0] == klang).map(func(x: Array) -> int: return int(x[1]) - ab_bild)
		_gut(wann.size() == 1 and absi(wann[0]) <= KLANG_BILDER, "Klang %s %s %s: %s einmal beim Abflug, Bilder daneben %s" % [volk, waffe, art, klang, wann])
	a.queue_free()
	for i: int in 5:
		await process_frame
