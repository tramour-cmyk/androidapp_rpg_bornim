class_name HoehlenEffekte
extends RefCounted
# 4.3 Blutzahnhoehle (Chef 08.12., 20:1x: „weitere Effekte … was Sinn macht … Vergleich“): aus den gekauften Paketen Funken ueber dem
# Lagerfeuer (R7 campfire, nur „Embers“), Staub im Feuerschein (R7 dust_motes ohne Schacht und Licht), duenner kalter Bodennebel (R8 mist
# ueber KampfEffekte.nebel). Flamme und Rauch bleiben eigen (LISTE-QUELLEN R7). Zahlen in daten/hoehle_fels.json „effekte“; fehlt ein
# Paket oder ist die Grafikstufe Niedrig, bleibt die Hoehle ohne.

const FEUER := "res://addons/reeboo_vfx/effects/campfire.tscn"
const STAUB := "res://addons/reeboo_vfx/effects/dust_motes.tscn"

static func baue(g: Node3D, info: Dictionary, daten: Dictionary) -> void:
	if not Grafik.kits(): return
	var e: Dictionary = daten.get("effekte", {})
	for l in info["lichter"]:
		if l["art"] != "kamin": continue
		var at := Gebiet.gpos(l["pos"])
		if e.get("funken", {}).get("an", false): teil(g, FEUER, at, e["funken"])
		if e.get("staub", {}).get("an", false): teil(g, STAUB, at, e["staub"])
	var n: Dictionary = e.get("nebel", {})
	if n.get("an", false):
		var mi := KampfEffekte.nebel(g, float(n["hoch"]), float(n["dichte"]))
		if mi:
			var c: Array = n["farbe"]
			(mi.material_override as ShaderMaterial).set_shader_parameter("color", Color(c[0], c[1], c[2], 1.0))
			mi.name = "Hoehlennebel"

## nur die genannten Lagen des Effekts, ohne seine Lichter (am Handy je Licht teuer)
static func teil(g: Node3D, pfad: String, at: Vector3, d: Dictionary) -> void:
	var lagen: Array = d["lagen"]
	if not ResourceLoader.exists(pfad): return
	var fx := (load(pfad) as PackedScene).instantiate() as Node3D
	for c in fx.get_children():
		if not lagen.has(String(c.name)):
			fx.remove_child(c)
			c.free()   # gleich weg (KampfEffekte.staub: VFXEffect merkt sich seine Lichter)
	for c in fx.get_children():
		var p := c as GPUParticles3D
		p.amount_ratio = float(d.get("menge", 1.0))
		if d.has("energie") and p.material_override is ShaderMaterial:
			var m := (p.material_override as ShaderMaterial).duplicate() as ShaderMaterial
			m.set_shader_parameter("emission_energy", float(d["energie"]))
			p.material_override = m
	var h: Array = d.get("versatz", [0, 0, 0])
	fx.position = at + Vector3(h[0], h[1], h[2])
	fx.scale = Vector3.ONE * float(d.get("gross", 1.0))
	fx.name = "Hoehle_" + pfad.get_file().get_basename()
	g.add_child(fx)
