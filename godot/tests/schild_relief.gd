# Bretterschild der Goblins und Kobolde (roher Schild aus Brettern, Eigenbau): „Schild“ in den fertigen Modellen trägt das Holzbild und
# bekommt im Spiel dessen Relief (daten/relief.json, daten/relief/bretterschild_holz.bild). Liest die fertigen Modelle, ohne sie rot.
# Run: godot --headless --path godot -s res://tests/schild_relief.gd   (Exit 0 = gut)
extends SceneTree

const Figur = preload("res://kampf/figur.gd")
const MODELLE := ["goblin-leder", "kobold-schild"]
const BILD := "bretterschild_holz"

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	for modell in MODELLE: _modell(modell)
	print("SCHILDRELIEF %d Modelle, %d Fehler" % [MODELLE.size(), fehler])
	quit(1 if fehler > 0 else 0)


func _falsch(text: String) -> void:
	fehler += 1
	print("FEHLER Schild: ", text)


func _modell(modell: String) -> void:
	var b := Figur.lade_bin("res://kampf/daten/%s.bin" % modell)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if b.is_empty() or doc.append_from_buffer(b, "", st) != OK:
		_falsch("Modell %s fehlt" % modell)
		return
	var sz := doc.generate_scene(st)
	var schilde := sz.find_children("Schild*", "MeshInstance3D", true, false)
	if schilde.size() != 1: _falsch("%s: %d Netze „Schild“ statt eines" % [modell, schilde.size()])
	for s in schilde:
		var stoff := (s as MeshInstance3D).mesh.surface_get_material(0) as BaseMaterial3D
		var tex: Texture2D = stoff.albedo_texture if stoff else null
		var n := String(tex.resource_name) if tex else "ohne Bild"
		var m := ShaderMaterial.new()
		m.shader = load("res://kampf/toon.gdshader")
		Relief.setze(m, tex)
		var t = m.get_shader_parameter("relief_tiefe")
		var tiefe := float(t) if t != null and m.get_shader_parameter("relief") != null else 0.0
		print("SCHILD %s: Bild %s, Relief %.1f" % [modell, n, tiefe])
		if not n.begins_with(BILD): _falsch("%s trägt %s statt %s" % [modell, n, BILD])
		if tiefe <= 0.0: _falsch("%s ohne Relief" % modell)
	sz.free()
