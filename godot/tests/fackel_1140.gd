extends SceneTree
# 1140 (Chef 13.11., 14:26: Fackel ausgerüstet, im Menü nicht am Helden): eine Fackel für Welt, Ausrüstung und Kampfort (fackel.gd).
# Ohne Bild. Prüft: Fackel.an baut Stiel, Pechkopf, Flamme (5 Tropfen und Schein) und Licht an die Faust; richte() stellt den Stiel
# zu zwei Dritteln auf und das Licht 25 cm vor die Flamme in Blickrichtung; HeldFigur zeigt die Fackel nur mit „fackel_zeigen“ und
# einer Fackel in der Nebenhand (nicht mit Schild, nicht in der Welt, die ihre eigene baut).
# Aufruf: im Ordner godot mit -s res://tests/fackel_1140.gd -> „FACKEL1140 n Fehler“

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	var koerper := Node3D.new()
	root.add_child(koerper)
	koerper.rotation.y = 0.7
	var sk := Skeleton3D.new()
	koerper.add_child(sk)
	var bi := sk.add_bone("foL-wrL")
	sk.set_bone_rest(bi, Transform3D(Basis(Vector3.FORWARD, 1.2), Vector3(0.2, 1.0, 0.1)))
	sk.reset_bone_poses()
	var f := Fackel.an(sk, "foL-wrL", Vector3(-0.0187, 0.187, 0.0072), Vector3(-0.358, 0.0, -0.934), koerper)
	pruefe(f.get_parent() is BoneAttachment3D and (f.get_parent() as BoneAttachment3D).bone_name == "foL-wrL", "Fackel nicht an der Faust")
	pruefe(f.name == "Fackel", "Knoten heißt %s" % f.name)
	pruefe(f.flamme != null and f.flamme.get_child_count() == 6, "Flamme ohne 5 Tropfen und Schein")
	# die durchsichtige Wand vor dem Helden schreibt Tiefe: die Flamme muss vor ihr gezeichnet sein, sonst fehlt sie; nach Gras und Wasser (0)
	if Gebiet.toon == null: Gebiet.toon = load("res://shader/toon.gdshader")
	var wand := ShaderMaterial.new()
	Gebiet.kette(wand, Gebiet.durch_shaders(0, "cull_disabled"))
	var tiefe := wand.next_pass as ShaderMaterial
	pruefe(tiefe != null and tiefe.shader.code.contains("depth_draw_always"), "erster Durchgang der Wand schreibt keine Tiefe")
	for k: MeshInstance3D in f.flamme.get_children():
		var rang := k.material_override.render_priority
		pruefe(rang < tiefe.render_priority, "%s nach der durchsichtigen Wand gezeichnet (Rang %d)" % [k.name, rang])
		pruefe(rang > 0 or (rang == 0 and k.sorting_offset > 100.0), "%s vor Gras und Wasser gezeichnet" % k.name)
		var nach := k.material_override.next_pass as ShaderMaterial
		pruefe(nach != null and nach.render_priority > (tiefe.next_pass as ShaderMaterial).render_priority and nach.shader.code.contains("compare_equal, 3;"), "%s: Laub dicht hinter der Flamme übermalt sie" % k.name)
	# nur in der Hand dunkelt eine gleich geformte Lage hinter jedem Tropfen den Hintergrund ab; Wand, Lager und Garrick (teile) ohne
	for k in 5:
		var lage := f.flamme.get_child(k) as MeshInstance3D
		var d := lage.get_child(0) as MeshInstance3D if lage.get_child_count() == 1 else null
		pruefe(d != null and d.mesh == lage.mesh, "Tropfen %d ohne deckende Lage" % k)
		if d == null: continue
		var hinten := d.material_override as ShaderMaterial
		var vorn := lage.material_override as ShaderMaterial
		pruefe(float(hinten.get_shader_parameter("deckung")) > 0.0 and hinten.render_priority == vorn.render_priority and d.sorting_offset > 100.0 and d.sorting_offset < lage.sorting_offset - 100.0, "Tropfen %d: Lage deckt nicht oder liegt vor der Flamme" % k)
		var hinten2 := hinten.next_pass as ShaderMaterial
		var vorn2 := vorn.next_pass as ShaderMaterial
		pruefe(hinten2 != null and hinten2.shader.code.contains("compare_equal, 3;") and hinten2.render_priority < vorn2.render_priority and hinten2.render_priority > (tiefe.next_pass as ShaderMaterial).render_priority, "Tropfen %d: Lage fehlt hinter der durchsichtigen Wand" % k)
		pruefe(hinten.get_shader_parameter("saat") == vorn.get_shader_parameter("saat") and hinten.get_shader_parameter("hoehe") == vorn.get_shader_parameter("hoehe"), "Tropfen %d: Lage züngelt anders als die Flamme" % k)
	pruefe(f.flamme.get_child(5).get_child_count() == 0, "Schein deckt")
	var andere := Fackel.new()
	Fackel.teile(andere)
	for k in andere.flamme.get_children(): pruefe(k.get_child_count() == 0, "Fackel außerhalb der Hand deckt")
	andere.free()
	pruefe(f.licht != null and f.licht.is_in_group("tuschelicht") and float(f.licht.get_meta("reich", 0.0)) == 4.0, "Licht ohne Tusche nach der Fackel")
	await process_frame
	f.richte()
	pruefe(f.global_basis.y.normalized().y > 0.6, "Stiel nicht aufgerichtet (y %.2f)" % f.global_basis.y.normalized().y)
	var blick := koerper.global_basis.z.normalized()
	pruefe(f.licht.global_position.distance_to(f.flamme.global_position + blick * Fackel.VOR) < 0.001, "Licht nicht vor der Flamme")
	var fl_y := f.flamme.global_basis.y.normalized()
	pruefe(fl_y.y > 0.9, "Flamme nicht aufrecht (y %.2f)" % fl_y.y)
	# Menü: eigener Takt
	f.selbst = true
	var z0 := f.zeit
	await process_frame
	await process_frame
	pruefe(f.zeit > z0, "Fackel im Menü flackert nicht (Zeit steht)")
	# HeldFigur: nur mit fackel_zeigen und Fackel in der Nebenhand
	var fackel := {"uid": 1, "base": "torch", "rarity": "COMMON", "ilvl": 1, "rolls": []}
	var schild := {"uid": 2, "base": "shield", "rarity": "COMMON", "ilvl": 1, "rolls": []}
	pruefe(HeldFigur.fackel_in_hand({"fackel_zeigen": true, "ausruestung": {"OFF_HAND": fackel}}), "Ausrüstung mit Fackel: keine Fackel")
	pruefe(not HeldFigur.fackel_in_hand({"ausruestung": {"OFF_HAND": fackel}}), "Welt (ohne fackel_zeigen): doppelte Fackel")
	pruefe(not HeldFigur.fackel_in_hand({"fackel_zeigen": true, "ausruestung": {"OFF_HAND": schild}}), "Schild als Fackel")
	pruefe(not HeldFigur.fackel_in_hand({"fackel_zeigen": true, "ausruestung": {}}), "Fackel ohne Nebenhand")
	print("FACKEL1140 %d Fehler" % fehler)
	quit(1 if fehler else 0)
