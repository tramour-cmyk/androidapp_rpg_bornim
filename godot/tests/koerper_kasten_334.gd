# Testbuild 334 (Split-Zweig ohne Spinne-Gift):
# 1. _koerper_kasten() nutzt fig.koerper()-Knochenkapseln im Figurlokalraum (statt verzerrter Mesh-Bind-AABBs),
#    klemmt y >= 0 (Mindesthöhe 0.05) und fällt ohne koerper() auf sichtbare MeshInstance3D ohne Bodenschatten zurück.
# 2. _paket_an() für BLEED beachtet kampfort.blood_level() <= 0 (blockt Spawn, unterdrückt 2D-Rückfall über true,
#    und entfernt laufenden Effekt bei Umstellung auf Blut=Aus über _paket_aus()), sowie Unterklemme 0.3 für kleine Monster.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/koerper_kasten_334.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Bedienung = preload("res://skripte/bedienung.gd")

var fehler := 0


class KapselFig extends Node3D:
	var fighter: Variant = null
	var kapseln_welt: Array = []

	func koerper() -> Array:
		return kapseln_welt


func _initialize() -> void:
	_run.call_deferred()


func _pruefe(ok: bool, msg: String) -> void:
	if ok:
		print("gut  ", msg)
	else:
		print("FEHLER KOERPER334 ", msg)
		fehler += 1


func _box_mesh(size: Vector3, pos := Vector3.ZERO, name_str := "Mesh") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name_str
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	return mi


func _run() -> void:
	seed(7)
	var p := Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7) # einziger Start (probe.gd:65 liegt nur in _still() fuer --bild=)
	for i in range(4):
		await process_frame
	var kf: Variant = p.fight
	if kf == null:
		_pruefe(false, "Probe.fight nicht gestartet")
		p.queue_free()
		print("KOERPER334 %d Fehler" % fehler)
		quit(fehler)
		return
	while kf.verhuellt:
		await process_frame
	var n := 0
	while (kf.busy or kf.playing or not kf.beats.is_empty()) and n < 1800:
		await process_frame
		n += 1
	var ui: Variant = kf.ui

	# 1) _koerper_kasten(): Knochenkapseln im Figurlokalraum schlagen irreführendes Mesh
	var fig_kap := KapselFig.new()
	fig_kap.position = Vector3(3.0, 0.0, -2.0)
	fig_kap.rotation = Vector3(0.0, PI * 0.5, 0.0)
	root.add_child(fig_kap)
	fig_kap.add_child(_box_mesh(Vector3(10.0, 10.0, 10.0), Vector3(0.0, 5.0, 0.0), "RiesenMesh"))
	var a_lok := Vector3(-0.2, 0.10, -0.3)
	var b_lok := Vector3(0.2, 0.30, 0.4)
	var r_kap := 0.10
	fig_kap.kapseln_welt = [[fig_kap.global_transform * a_lok, fig_kap.global_transform * b_lok, r_kap]]
	var box_kap: AABB = ui._koerper_kasten(fig_kap)
	_pruefe(is_equal_approx(box_kap.position.x, -0.3) and is_equal_approx(box_kap.size.x, 0.6),
		"_koerper_kasten x aus Kapseln statt RiesenMesh (%.3f..%.3f)" % [box_kap.position.x, box_kap.end.x])
	_pruefe(is_equal_approx(box_kap.position.y, 0.0) and is_equal_approx(box_kap.size.y, 0.4),
		"_koerper_kasten y auf 0 geklemmt bis 0.40 (%.3f..%.3f)" % [box_kap.position.y, box_kap.end.y])
	_pruefe(is_equal_approx(box_kap.position.z, -0.4) and is_equal_approx(box_kap.size.z, 0.9),
		"_koerper_kasten z über fig-Transform lokalisiert (%.3f..%.3f)" % [box_kap.position.z, box_kap.end.z])

	# 1b) _koerper_kasten(): Unterbodenkapsel klemmt y >= 0 und Mindesthöhe 0.05
	fig_kap.kapseln_welt = [[fig_kap.global_transform * Vector3(0.0, -0.5, 0.0), fig_kap.global_transform * Vector3(0.0, -0.1, 0.0), 0.05]]
	var box_u: AABB = ui._koerper_kasten(fig_kap)
	_pruefe(box_u.position.y >= 0.0 and is_equal_approx(box_u.size.y, 0.05),
		"_koerper_kasten Unterboden-Klemmung y0=%.3f sy=%.3f" % [box_u.position.y, box_u.size.y])

	# 1c) _koerper_kasten(): Rückfall auf sichtbares Mesh ohne koerper(), Bodenschatten ignoriert
	var fig_mesh := Node3D.new()
	fig_mesh.position = Vector3(-1.5, 0.0, 1.0)
	root.add_child(fig_mesh)
	fig_mesh.add_child(_box_mesh(Vector3(0.8, 1.2, 0.6), Vector3(0.0, 0.6, 0.0), "Koerper"))
	fig_mesh.add_child(_box_mesh(Vector3(5.0, 0.1, 5.0), Vector3(0.0, 0.0, 0.0), "Bodenschatten"))
	var box_fb: AABB = ui._koerper_kasten(fig_mesh)
	_pruefe(is_equal_approx(box_fb.size.x, 0.8) and is_equal_approx(box_fb.size.y, 1.2) and is_equal_approx(box_fb.size.z, 0.6),
		"_koerper_kasten Mesh-Rückfall ohne Bodenschatten (%.2f, %.2f, %.2f)" % [box_fb.size.x, box_fb.size.y, box_fb.size.z])

	# 2) blood_level() == 0 Guard und Unterklemme 0.3 in _paket_an() ohne Kaufpaket
	var wolf := ""
	for f in kf.mars.fighters():
		if f.side == "FOES" and f.standing() and kf.figures.has(f.id):
			wolf = String(f.id)
			break
	if wolf == "":
		_pruefe(false, "kein stehender Wolf im Probekampf")
	else:
		# Zuerst laden, sonst ueberschreibt Bedienung.blut_stufe() -> lade() das Test-Setzen mit user://bedienung.cfg
		Bedienung.lade()
		var blut_alt: int = Bedienung.blut
		var hatte_sz: bool = ui._paket_szene.has("BLEED")
		var sz_alt: Variant = ui._paket_szene.get("BLEED", null)
		var dummy_node := Node3D.new()
		var dummy_ps := PackedScene.new()
		dummy_ps.pack(dummy_node)
		dummy_node.free()
		ui._paket_szene["BLEED"] = dummy_ps
		var fig_w: Variant = kf.figures[wolf]
		var w_key: String = wolf + "|BLEED"

		Bedienung.blut = 0
		var aktiv_0 := {}
		var h0: bool = ui._paket_an(wolf, "BLEED", fig_w, aktiv_0)
		_pruefe(h0 and not aktiv_0.has(w_key) and not ui._paket_fx.has(w_key),
			"blood_level()==0 blockt BLEED-Spawn und unterdrückt 2D-Rückfall")

		Bedienung.blut = 1
		var aktiv_1 := {}
		var h1: bool = ui._paket_an(wolf, "BLEED", fig_w, aktiv_1)
		_pruefe(h1 and aktiv_1.has(w_key) and ui._paket_fx.has(w_key) and is_instance_valid(ui._paket_fx[w_key]),
			"blood_level()==1 startet BLEED-Effekt")

		Bedienung.blut = 0
		var aktiv_2 := {}
		var h2: bool = ui._paket_an(wolf, "BLEED", fig_w, aktiv_2)
		ui._paket_aus(aktiv_2)
		_pruefe(h2 and not aktiv_2.has(w_key) and not ui._paket_fx.has(w_key),
			"Umstellen auf blood_level()==0 entfernt laufenden BLEED-Effekt")

		# Unterklemme 0.3 bei kleinem Monster (Egel/Spinne-Größe: gr / 1.8 < 0.3)
		Bedienung.blut = 1
		fig_kap.fighter = kf.mars.find(wolf)
		fig_kap.kapseln_welt = [[fig_kap.global_transform * Vector3(0.0, 0.08, -0.05), fig_kap.global_transform * Vector3(0.0, 0.12, 0.05), 0.05]]
		var aktiv_m := {}
		var hm: bool = ui._paket_an("mini_tier", "BLEED", fig_kap, aktiv_m)
		var fx_m: Variant = ui._paket_fx.get("mini_tier|BLEED", null)
		_pruefe(hm and fx_m is Node3D and (fx_m as Node3D).scale.is_equal_approx(Vector3.ONE * 0.3),
			"_paket_an Monster-Unterklemme 0.3 bei kleinem Körper (scale=%s)" % [str((fx_m as Node3D).scale) if fx_m is Node3D else "null"])
		ui._paket_aus({})
		await process_frame
		if hatte_sz:
			ui._paket_szene["BLEED"] = sz_alt
		else:
			ui._paket_szene.erase("BLEED")
		Bedienung.blut = blut_alt

	fig_kap.queue_free()
	fig_mesh.queue_free()
	p.queue_free()
	print("KOERPER334 %d Fehler" % fehler)
	quit(fehler)
