extends SceneTree
# Aussetzer beim ersten Netz und beim ersten Zauber (Chef 27.12. und 29.12., Testbuild 334 und 335): unter der Kampfblende bereitet
# kampf/vorbereiten.gd genau das vor, was dieser Kampf braucht: das Netz nur mit einer Riesenspinne, Zauber nur, wenn Held oder Gefährte
# sie gelernt hat. Geprüft: der Plan je Kampf; alles liegt unsichtbar und ruht; jeder Shader des echten Netzes und der echten Zauber ist
# dabei, das Netz mit gebauten Flächen in jedem Teil (ohne Fläche baut Godot keine Pipeline); fertig, bevor die Blende geht, und die
# Blende geht so früh wie ohne; der Körper des Gefährten bleibt, wie er ist; ohne Blende geschieht nichts. Die Bildzeiten selbst misst
# nur ein Lauf mit Vulkan. Aufruf im Ordner godot mit --fixed-fps 30 -s res://tests/vorbereiten_335.gd
const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const NetzFx = preload("res://kampf/netz_fx.gd")
const BILD_MS := 1000.0 / 30.0

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER VORBEREITEN " + was)

func _lauf() -> void:
	var ohne: Array[String] = []
	await _kampf("Spinne ohne Zauber", "SPINNE", ohne, ["NETZ"])
	await _kampf("Wölfe ohne Zauber", "WOLVES", ohne, [])
	await _kampf("Wölfe mit Magier", "WOLVES", ["Z_FUNKEN", "Z_ARKAN", "Z_STRAHLEN", "Z_FAECHER", "Z_BANN"], ["FIRE_BOLT", "MISSILES", "RAYS", "BURNING_HANDS", "WARD", "BLESS"])
	await _kampf("Wölfe mit Wurfmessern", "WOLVES", ohne, ["MESSER"], true, "Jägerkind")
	await _kampf("Spinne ohne Blende", "SPINNE", ohne, [], false)
	print("VORBEREITEN %d Fehler" % fehler)
	quit(mini(fehler, 1))

func _shader(wurzel: Node) -> Dictionary:
	var out := {}
	for n: Node in wurzel.find_children("*", "GeometryInstance3D", true, false):
		var mats: Array = [(n as GeometryInstance3D).material_override, (n as GeometryInstance3D).material_overlay]
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			for i: int in (n as MeshInstance3D).mesh.get_surface_count(): mats.append((n as MeshInstance3D).mesh.surface_get_material(i))
		for m: Variant in mats:
			if m is ShaderMaterial and (m as ShaderMaterial).shader != null: out[(m as ShaderMaterial).shader.resource_path] = true
	return out

func _kampf(name: String, gegner: String, zauber: Array[String], soll: Array[String], blende := true, herkunft := "Wachsoldat") -> void:
	var h: BrsHeld = Testmodus.probeheld(herkunft, 3)
	var s: Variant = Testmodus.probeheld("Wachsoldat", 3) if not zauber.is_empty() else null
	var a := Aufruf.new()
	root.add_child(a)
	a.starte(gegner, h, s, "wald", "tag", 2, -1, -1, 7, Callable(), {"blende": blende, "flaggen": {Mars.GESEHEN_RING: true}})
	var kf: Node3D = a.kampf
	kf.messpause = true
	for f: Variant in kf.mars.all:
		if f.side == "PARTY":
			f.zauber = zauber.duplicate() if String(f.id) == "merc" else []
	var bilder := 0
	var fertig_nach := -1
	var kb: Kampfblende = null
	for i: int in 600:
		await process_frame
		if kf.is_inside_tree() and kb == null and kf.verhuellt:
			for c: Node in kf.find_children("*", "Control", true, false):
				if c is Kampfblende: kb = c
		if kf.is_inside_tree() and not kf.verhuellt: break
		if kf.is_inside_tree():
			bilder += 1
			OS.delay_msec(10)     # Szenen laden nebenher in echter Zeit, die Bilder laufen hier schneller
		if fertig_nach < 0 and kf.ui != null and kf.ui.get("vorbereiten") != null and kf.ui.vorbereiten.fertig(): fertig_nach = bilder
	for i: int in 3: await process_frame
	var v: Variant = kf.ui.get("vorbereiten")
	if not blende:
		pruefe(v == null, name + ": ohne Blende wird vorbereitet")
	elif v == null:
		pruefe(false, name + ": nichts wird unter der Blende vorbereitet")
	else:
		var plan: Array = v.plan.filter(func(x: String) -> bool: return x != "TAFEL")
		pruefe(plan.size() == soll.size() and soll.all(func(x: String) -> bool: return x in plan), "%s: Plan %s, soll %s" % [name, plan, soll])
		pruefe(fertig_nach >= 0, name + ": nicht fertig, als die Blende ging")
		var frist: float = maxf(float(kb.art["mind_ms"]), kb.lesen) + float(kb.art["aus_ms"]) * 2.0 / 3.0     # kampfblende.gd bei: dann weicht das Schwarz
		pruefe(absf(bilder * BILD_MS - frist) <= 4.0 * BILD_MS, "%s: Blende geht nach %.0f ms, soll %.0f" % [name, bilder * BILD_MS, frist])
		pruefe(not v.is_visible_in_tree() and not v.can_process(), name + ": Vorbereitetes ist sichtbar oder läuft")
		var da := _shader(v)
		if "NETZ" in soll: _netz(kf, v, da, name)
		if "MESSER" in soll:     # Chef 31.12., 12:04: „ruckelt beim ersten Werfen“
			var teile: Array = v.find_children("*", "MeshInstance3D", true, false)
			for teil: String in ["MesserSpur", "MesserFunken"]:
				pruefe(teile.any(func(n: Node) -> bool: return teil in [String(n.name), String(n.get_parent().name)]), name + ": fehlt " + teil)
			pruefe(teile.size() >= 3 and teile.all(func(n: Node) -> bool: return n.mesh != null and n.mesh.get_surface_count() > 0), name + ": Teil des Wurfs ohne Fläche")
		for z: String in zauber: _zauber(kf, da, z, name)
		if s != null:
			for n: Node in kf.figures["merc"].find_children("*", "MeshInstance3D", true, false):
				var ov: Material = (n as MeshInstance3D).material_overlay
				pruefe(not (ov is ShaderMaterial and (ov as ShaderMaterial).shader.resource_path.contains("bann")), name + ": der Körper des Gefährten trägt den Bannschild")
	print("VORBEREITEN %s: Plan %s, fertig nach %d von %d Bildern" % [name, str(v.plan) if v != null else "keiner", fertig_nach, bilder])
	kf.queue_free()
	a.queue_free()
	for i: int in 3: await process_frame

func _netz(kf: Node3D, v: Node, da: Dictionary, name: String) -> void:
	var probe: Node = null
	for n: Node in v.get_children():
		if n is NetzFx: probe = n
	if probe == null:
		pruefe(false, name + ": kein Netz vorbereitet")
		return
	for n: Node in probe.find_children("*", "MeshInstance3D", true, false):
		pruefe((n as MeshInstance3D).mesh.get_surface_count() > 0, "%s: Teil des Netzes ohne Fläche (%s)" % [name, n.get_parent().name])
	var spinne: String = kf.mars.all.filter(func(x: Variant) -> bool: return x.side == "FOES")[0].id
	var echt := NetzFx.spawn_wurf(kf, kf.figures[spinne], kf.figures["hero"], false, 0.0, false, spinne, "hero")
	pruefe(is_instance_valid(probe) and not probe.is_queued_for_deletion(), name + ": der echte Wurf räumt das Vorbereitete weg")
	var braucht := _shader(echt)
	pruefe(braucht.size() == 3, "%s: das Netz hat %d Shader, erwartet 3" % [name, braucht.size()])
	for sh: String in braucht: pruefe(da.has(sh), "%s: Shader fehlt: %s" % [name, sh])
	echt.free()

func _zauber(kf: Node3D, da: Dictionary, z: String, name: String) -> void:
	var braucht: Array[Shader] = []
	if z == "Z_BANN": braucht = WirkungsVfx.shader_fuer("WARD")
	elif kf.figures["merc"].kann_zauber_cast(String(Mars.ZAUBER_FX[z])):     # nur mit den Kaufbewegungen, sonst gemalt
		braucht = VfxZauber.shader_fuer(VfxZauber.Kind.RAYS if z == "Z_STRAHLEN" else VfxZauber.Kind.BURNING_HANDS)
	elif z in ["Z_STRAHLEN", "Z_FAECHER"]: braucht = [load("res://kampf/tafel.gdshader")]
	for sh: Shader in braucht:
		if z == "Z_BANN" and sh.resource_path.contains("haut") and not kf.figures["merc"].kauf: continue     # die Haut liegt auf dem Kaufkörper
		pruefe(da.has(sh.resource_path), "%s: %s ohne %s" % [name, z, sh.resource_path])
