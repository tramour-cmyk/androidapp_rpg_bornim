## Headless-Zustandspruefung fuer NetzFx v3: Shader (100 % matt PBR), Timing, Entfaltung,
## Fesselung (fighter.held / Kerbe), Loesen (Zug, Sieg, Tod), Fehlschuss-Aufraeumen, Zielring-Abstand & Hoehlen-Daempfung.
extends SceneTree

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const NetzFx = preload("res://kampf/netz_fx.gd")

var fehler := 0
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fehler += 1
		print("FEHLER " + msg)
	else:
		print("gut    " + msg)

func _check_shaders() -> void:
	for p: String in [
		"res://shader/vfx_netz_gewebe.gdshader",
		"res://shader/vfx_netz_faden.gdshader",
		"res://shader/vfx_netz_staub.gdshader",
	]:
		var s: String = FileAccess.get_file_as_string(p)
		var code_lines := PackedStringArray()
		for ln: String in s.split("\n"):
			if not ln.strip_edges().begins_with("//"):
				code_lines.append(ln)
		var code: String = "\n".join(code_lines)
		_ok(s != "", "Shader lesbar: " + p)
		_ok(not code.contains("EMISSION"), "0 EMISSION: " + p)
		_ok(not code.contains("unshaded"), "0 unshaded: " + p)
		_ok(not code.contains("fog_disabled"), "0 fog_disabled: " + p)
		_ok(code.contains("ROUGHNESS = 1.0") and code.contains("METALLIC = 0.0") and code.contains("SPECULAR = 0.0"), "100% matt PBR: " + p)

func _run() -> void:
	_check_shaders()
	_ok(is_equal_approx(NetzFx.arrives_ms(), 605.0), "arrives_ms() == 605.0 (ist %.1f)" % NetzFx.arrives_ms())
	var reg: Dictionary = NetzFx.regel()
	var z: Dictionary = reg["zeit"] as Dictionary
	var bk: Dictionary = reg["bodenklatsch"] as Dictionary
	var flug_s: float = float(z["flug_s"])
	var fade_h: float = float(z["fade_hit_s"])
	var hold_m: float = float(z["hold_miss_s"])
	var fade_m: float = float(z["fade_miss_s"])
	var splat_outer: float = float(bk["r_aussen_m"]) * float(bk["skala_peak"])
	var ring_r: float = float(bk["fehlschuss_zielring_r_m"])
	_ok(splat_outer < ring_r, "Bodenklatsch kleiner als Zielring (r=%.3f < ring=%.3f)" % [splat_outer, ring_r])

	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
	h.name = "Alrik"
	Mars.held_unsterblich = false
	Mars.test_kerbe = true
	var a := Aufruf.new()
	root.add_child(a)
	var lage := {"eroeffnung": "NORMAL", "blende": false, "kampfort": "wald:lichtung", "flaggen": {Mars.GESEHEN_RING: true}}
	_ok(a.starte("SPINNE", h, null, "wald", "tag", 2, -1, -1, 7, Callable(), lage), "Aufruf.starte wald:lichtung")
	var kf: Node3D = a.kampf
	var sp: Variant = null
	for x: Variant in kf.mars.all:
		if x.side == "FOES":
			sp = x
			break
	for i: int in 10:
		await process_frame
	var hf: Node3D = kf.figures["hero"]
	var sf: Node3D = kf.figures[sp.id]
	var orig_hp: int = int(hf.fighter.hp)

	# 1) Entfaltung eng -> breit & 0 OmniLight3D & Wald-Daempfung unveraendert
	var fx: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	_ok(fx != null, "spawn_wurf erzeugt Node")
	_ok(fx.find_children("*", "OmniLight3D", true, false).is_empty(), "0 OmniLight3D im NetzFx")
	_ok(is_equal_approx(float(fx._mat_proj.get_shader_parameter("albedo_mul")), 1.0), "Wald Flug albedo_mul == 1.0")
	_ok(is_equal_approx(float(fx._mat_wrap.get_shader_parameter("albedo_mul")), 1.0), "Wald Fessel albedo_mul == 1.0")
	_ok(is_equal_approx(float(fx._mat_tether.get_shader_parameter("albedo_mul")), 1.0), "Wald Zugfaden albedo_mul == 1.0")
	_ok(float(fx._mat_splat.get_shader_parameter("albedo_mul")) < 0.70, "Wald Bodenklatsch gedaempft")
	fx.call("set_preview_time", 0.05)
	var sx_start: float = fx._proj_root.scale.x
	fx.call("set_preview_time", 0.48)
	var sx_mid: float = fx._proj_root.scale.x
	_ok(sx_start < 0.08 and sx_mid > sx_start * 5.0, "Entfaltung eng->breit (start=%.3f, mid=%.3f)" % [sx_start, sx_mid])

	# 2) fighter.held bleibt ueber 25 s voll sichtbar und blendet erst nach Loesen sauber aus
	hf.fighter.held = true
	fx.call("set_preview_time", 0.90)
	fx.call("set_preview_time", 25.0)
	var fade_held: float = float(fx._mat_wrap.get_shader_parameter("fade"))
	_ok(fx._wrap_root.visible and fade_held > 0.99, "fighter.held=true bei 25 s voll sichtbar (fade=%.2f)" % fade_held)
	hf.fighter.held = false
	var done_rel0: bool = bool(fx.call("_update_state", 25.0 + flug_s))
	var done_rel_mid: bool = bool(fx.call("_update_state", 25.0 + flug_s + fade_h * 0.5))
	var fade_rel_mid: float = float(fx._mat_wrap.get_shader_parameter("fade"))
	var done_rel_end: bool = bool(fx.call("_update_state", 25.0 + flug_s + fade_h + 0.05))
	_ok(not done_rel0 and not done_rel_mid and fade_rel_mid > 0.1 and fade_rel_mid < 0.9, "sanftes Ausblenden ab Loesen (mid_fade=%.2f)" % fade_rel_mid)
	_ok(done_rel_end, "sauber beendet nach fade_hit_s")
	fx.free()

	# 3) Kerbe-Bindung bleibt ueber 25 s voll sichtbar & loese_kerbe() (beim Zug) loest sie
	var fx_k: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", true)
	fx_k.call("set_preview_time", 0.90)
	fx_k.call("set_preview_time", 25.0)
	_ok(fx_k._wrap_root.visible and float(fx_k._mat_wrap.get_shader_parameter("fade")) > 0.99, "Kerbe-Bindung bei 25 s voll sichtbar")
	NetzFx.loese_kerbe(kf)
	var done_k0: bool = bool(fx_k.call("_update_state", 25.0 + flug_s))
	var done_k1: bool = bool(fx_k.call("_update_state", 25.0 + flug_s + fade_h + 0.05))
	_ok(not done_k0 and done_k1, "loese_kerbe() startet sanftes Ausblenden und endet sauber")
	fx_k.free()

	# 4) Kampfende (WON) loest Fesselung trotz fighter.held=true
	hf.fighter.held = true
	var fx_e: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	fx_e.call("set_preview_time", 5.0)
	kf.mars.outcome = "WON"
	var done_e0: bool = bool(fx_e.call("_update_state", 5.0 + flug_s))
	var done_e1: bool = bool(fx_e.call("_update_state", 5.0 + flug_s + fade_h + 0.05))
	_ok(not done_e0 and done_e1, "Kampfende (WON) loest Fesselung trotz fighter.held=true")
	kf.mars.outcome = "ONGOING"
	hf.fighter.held = false
	fx_e.free()

	# 5) Tod (down=true und hp=0) loest Fesselung trotz fighter.held=true
	hf.fighter.held = true
	var fx_d: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	fx_d.call("set_preview_time", 5.0)
	hf.down = true
	var done_d0: bool = bool(fx_d.call("_update_state", 5.0 + flug_s))
	var done_d1: bool = bool(fx_d.call("_update_state", 5.0 + flug_s + fade_h + 0.05))
	_ok(not done_d0 and done_d1, "Tod (down=true) loest Fesselung trotz fighter.held=true")
	hf.down = false
	fx_d.free()

	hf.fighter.held = true
	var fx_hp: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	fx_hp.call("set_preview_time", 5.0)
	hf.fighter.hp = 0
	var done_hp0: bool = bool(fx_hp.call("_update_state", 5.0 + flug_s))
	var done_hp1: bool = bool(fx_hp.call("_update_state", 5.0 + flug_s + fade_h + 0.05))
	_ok(not done_hp0 and done_hp1, "Tod (hp=0) loest Fesselung trotz fighter.held=true")
	hf.fighter.hp = orig_hp
	hf.fighter.held = false
	fx_hp.free()

	# 6) Fehlschuss: Zielring frei, sanftes Ausblenden, raeumt sich nach hold_miss_s + fade_miss_s weg
	var fx_m: Node3D = NetzFx.spawn_wurf(kf, sf, hf, true, 0.0, false, String(sp.id), "hero", false)
	fx_m.call("set_preview_time", flug_s + 0.5)
	var miss_dist: float = Vector2(fx_m._aim_pos.x - hf.global_position.x, fx_m._aim_pos.z - hf.global_position.z).length()
	_ok(miss_dist >= ring_r + splat_outer - 0.01, "Fehlschuss ueberlappt Zielring nicht (dist=%.2f >= %.2f)" % [miss_dist, ring_r + splat_outer])
	_ok(fx_m._splat_root.visible and not fx_m._wrap_root.visible, "Fehlschuss zeigt Bodenklatsch statt Fesselung")
	var done_m_hold: bool = bool(fx_m.call("_update_state", flug_s + hold_m * 0.5))
	var fade_m_hold: float = float(fx_m._mat_splat.get_shader_parameter("fade"))
	var done_m_mid: bool = bool(fx_m.call("_update_state", flug_s + hold_m + fade_m * 0.5))
	var fade_m_mid: float = float(fx_m._mat_splat.get_shader_parameter("fade"))
	var done_m_end: bool = bool(fx_m.call("_update_state", flug_s + hold_m + fade_m + 0.05))
	_ok(not done_m_hold and fade_m_hold > 0.99, "Fehlschuss waehrend hold_miss_s sichtbar (fade=%.2f)" % fade_m_hold)
	_ok(not done_m_mid and fade_m_mid > 0.1 and fade_m_mid < 0.9, "Fehlschuss blendet sanft aus (mid_fade=%.2f)" % fade_m_mid)
	_ok(done_m_end, "Fehlschuss raeumt sich nach hold_miss_s + fade_miss_s sauber weg")
	fx_m.free()

	# 7) Hoehlen-Daempfung gegen grellen Fackelschein (Flug & Bodenklatsch deutlich dunkler als Wald)
	kf.ort = "hoehle"
	var fx_h: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	var mul_h_proj: float = float(fx_h._mat_proj.get_shader_parameter("albedo_mul"))
	var mul_h_splat: float = float(fx_h._mat_splat.get_shader_parameter("albedo_mul"))
	var mul_h_wrap: float = float(fx_h._mat_wrap.get_shader_parameter("albedo_mul"))
	var mul_h_tether: float = float(fx_h._mat_tether.get_shader_parameter("albedo_mul"))
	_ok(mul_h_proj < 0.50 and mul_h_splat < 0.30 and mul_h_wrap < 0.70 and mul_h_tether < 0.60, "Hoehlen-Daempfung aktiv (proj=%.2f splat=%.2f wrap=%.2f tether=%.2f)" % [mul_h_proj, mul_h_splat, mul_h_wrap, mul_h_tether])
	fx_h.free()
	kf.ort = "wald"

	kf.queue_free()
	a.queue_free()
	print("NETZ_FX_ZUSTAND %d Checks, %d Fehler" % [checks, fehler])
	quit(1 if fehler > 0 else 0)
