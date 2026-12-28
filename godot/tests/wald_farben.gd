extends SceneTree
## Stuttgart (28.12.): doppelte Abdunklung im Wald (Lichtung und fünf Kampforte), wie hoehle_farben_507.gd für die Höhle.
## toon.gdshader rechnet Albedo = Bild mal Eckfarbe. Malt das Bild den Stoff schon, darf die Eckfarbe nur tönen; trägt sie die
## ganze Farbe noch einmal, wird der Stoff fast schwarz (liegender Stamm 0,2 %, Felsen unter 1 % hell). Je Ort und Stoff das
## Mittel der Eckfarbe (nah und fern zusammen); FALSCH unter der Grenze. Vorher: Stamm 0,33, Steine
## 0,23 bis 0,30, Laub 0,15 bis 0,16; seither 0,76, 0,50 bis 0,54 und 0,19 bis 0,20.
## Liest nur die Netze: WALD_GLB=<Ordner mit kampfort-wald[-ort].glb>, sonst res://kampf/daten/kampfort-wald[-ort].bin.
## Fehlt ein Ort, ist das ein Fehler; nur im Kerntest ohne Modelle (KERNTEST) wird er übersprungen.
const GRENZE := {"laub": 0.17, "feldstein": 0.4, "rinde": 0.5}
func _init() -> void:
	var fehler := 0
	var gelesen := 0
	var d := OS.get_environment("WALD_GLB")
	for o: String in ["", "-waldrand", "-teich", "-baum", "-felsen", "-steinkreis"]:
		var p := d + "/kampfort-wald%s.glb" % o if d != "" else "res://kampf/daten/kampfort-wald%s.bin" % o
		if not FileAccess.file_exists(p):
			if OS.get_environment("KERNTEST") == "":
				print("FALSCH: %s fehlt" % p)
				fehler += 1
			continue
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_buffer(FileAccess.get_file_as_bytes(p), "", st) != OK:
			print("FALSCH: %s nicht lesbar" % p)
			fehler += 1
			continue
		gelesen += 1
		var summe := {}     # Stoff (rinde je Netzteil: nur der nahe liegende Stamm trug die ganze Farbe) -> [Summe hell, Ecken]
		var n := doc.generate_scene(st)
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(i)
				var stoff: String = mat.resource_name if mat else ""
				var grund := stoff.trim_suffix("_fern")
				if not GRENZE.has(grund):
					continue
				var c: PackedColorArray = mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]
				var s: Array = summe.get_or_add(stoff if grund == "rinde" else grund, [0.0, 0])
				for f in c:
					s[0] += (f.r + f.g + f.b) / 3.0
				s[1] += c.size()
		n.free()
		for stoff: String in summe:
			var hell: float = summe[stoff][0] / maxf(summe[stoff][1], 1.0)
			var g: float = GRENZE[stoff.trim_suffix("_fern")]
			print("WALDFARBEN %s %s: Eckfarbe %.3f (mindestens %.2f)" % ["lichtung" if o == "" else o.trim_prefix("-"), stoff, hell, g])
			if hell < g:
				print("FALSCH: Wald %s, %s doppelt abgedunkelt: Eckfarbe %.3f unter %.2f" % ["lichtung" if o == "" else o.trim_prefix("-"), stoff, hell, g])
				fehler += 1
	print("WALDFARBEN %d Fehler, %d Orte" % [fehler, gelesen])
	quit(1 if fehler else 0)
