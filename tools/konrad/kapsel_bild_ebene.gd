# Konrad 14.12., Messwerkzeug nur am Rechner (nicht in godot.yml, Chef 14.12., 17:19): je Bild Kapsel im Bild gegen Kapsel der Ebene für Wolfspaare,
# dazu die Wege der Meldungen. Aufruf: nach godot/tests/ kopieren, dann VON=590 BIS=720 [KLASSE=CLERIC] godot --headless --path godot --fixed-fps 30 -s res://tests/kapsel_bild_ebene.gd
extends SceneTree
const Probe = preload("res://kampf/probe.gd")
const Arena = preload("res://regeln/arena.gd")
const Ebene = preload("res://regeln/ebene.gd")
var _letzt := ""
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	await process_frame
	var k := OS.get_environment("KLASSE") if OS.get_environment("KLASSE") != "" else "CLERIC"
	seed(7)
	var p = Probe.new()
	p.hero_cls = k
	p.merc_cls = "FIGHTER" if k != "FIGHTER" else "CLERIC"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf = p.fight
	kf.mars.find("merc").auto = true
	kf.mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var n := 0
	var von := int(OS.get_environment("VON"))
	var bis := int(OS.get_environment("BIS"))
	while n < bis:
		await process_frame
		n += 1
		if n >= von and kf.shown is Dictionary and kf.shown.get("wege", {}) is Dictionary and str(kf.shown) != _letzt:
			_letzt = str(kf.shown)
			var ebx = kf.mars._ebene()
			for wid in kf.shown.get("wege", {}):
				var ef = ebx.finde(str(wid))
				for st in kf.shown.wege[wid]:
					var txt := "W %d %s %s p %s b %.0f" % [n, wid, st.h, st.p, rad_to_deg(float(st.get("b", 0.0)))]
					if ef != null:
						for g in ebx.figuren:
							if g != ef and g.seite == ef.seite:
								txt += " | gegen %s %.3f" % [g.id, Arena.kapsel_abstand(Ebene.kapsel_bei(ef, st.p, float(st.get("b", 0.0))), Ebene.kapsel(g))]
					print(txt)
		if n >= von:
			var eb = kf.mars._ebene()
			var figs: Array = kf.figures.values()
			for a in figs:
				for b in figs:
					if a.fighter.monster == null or b.fighter.monster == null or str(a.fighter.id) >= str(b.fighter.id) or a.down or b.down:
						continue
					var bild: float = Arena.kapsel_abstand(a.umriss_kapsel(), b.umriss_kapsel())
					var ea = eb.finde(str(a.fighter.id)) if eb else null
					var eb2 = eb.finde(str(b.fighter.id)) if eb else null
					var reg := INF
					var dpa := -1.0
					var dba := 0.0
					var extra := ""
					if ea != null and eb2 != null:
						reg = Arena.kapsel_abstand(Ebene.kapsel(ea), Ebene.kapsel(eb2))
						var wa: Vector3 = kf.ebene_welt(ea.p)
						var wb: Vector3 = kf.ebene_welt(eb2.p)
						dpa = Vector2(wa.x - a.position.x, wa.z - a.position.z).length()
						dba = rad_to_deg(wrapf(kf.ebene_yaw(ea.blick) - a.rotation.y, -PI, PI))
						var dpb := Vector2(wb.x - b.position.x, wb.z - b.position.z).length()
						var dbb := rad_to_deg(wrapf(kf.ebene_yaw(eb2.blick) - b.rotation.y, -PI, PI))
						var vor_e := Arena.kapsel_abstand(Ebene.kapsel_bei(eb2, eb2.p + Vector2.from_angle(eb2.blick) * dpb, eb2.blick), Ebene.kapsel(ea))
						extra = " | B p-diff %.2f blick-diff %.0f | Ebene-Kapsel B um p-diff vorgeschoben gegen A %.3f" % [dpb, dbb, vor_e]
					if bild < 0.0:
						print("D %d %s-%s bild %.3f ebene %.3f | %s p-diff %.2f blick-diff %.0f anim %s gang %s | %s anim %s gang %s" % [n, a.fighter.id, b.fighter.id, bild, reg, a.fighter.id, dpa, dba, a.anim.current_animation, a.gang, b.fighter.id, b.anim.current_animation, b.gang] + extra)
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
	quit(0)
