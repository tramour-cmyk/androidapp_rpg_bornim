extends SceneTree
# 1270.7 (1270.5 A, Nr. 2 und 3): ohne Bild. Prüft über alle Fälle
#  1. jede Stelle im Spielcode, die ein Bild liest oder ein glTF baut, ist eingeordnet (3D, 2D roh, Daten, Probe); eine neue Stelle
#     ohne Einordnung ist rot
#  2. jeder 3D-Ladeweg liefert ein komprimiertes Bild (ASTC/ETC2), wenn der Bauschritt (Bildlager.packe) gelaufen ist; meldet je Weg
#     das Format (vorher roh = rot)
#  3. discard-Stoffe fern: nach dem Aufbau einer Probekarte (Zellen wie 1484a) verwirft fern nur noch die Blattkarte (Stoff mit
#     schnitt > 0 und ihr Zwilling, 1270.7 A Chef 29.11., 14:37: fern deckend ohne Ausschnitt = Fehler, ferne Äste hell und dick), mit
#     Schablone; was nah verwirft, hat eine Schablone (Godot mobile zeichnet Stoffe mit Schablone nach allen ohne: „nach dem Deckenden“)
#  4. Kampfort: Blattkarten (schnitt > 0) nach Kampfort._toon_all zählen; jede schneidet aus, mit Schablone
# Aufruf: im Ordner godot mit -s res://tests/bilder_laub_1270_7.gd -> „BILDLAUB n Fehler“

func _initialize() -> void: _lauf.call_deferred()

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if ist != soll: fehler += 1; print("FEHLER %s: %s statt %s" % [was, ist, soll])
	else: print("gut %s" % was)

const MUSTER := "load_png_from_buffer|load_jpg_from_buffer|load_webp_from_buffer|GLTFDocument\\.new\\(\\)|ImageTexture\\.create_from_image"
# Datei:Funktion -> Art. 3D: Bild auf einem 3D-Stoff aus einer Datei (muss gepackt kommen); 2D: Oberfläche (bleibt roh);
# Bau: nur im Bauschritt (Editor); Daten: im Code erzeugt oder nur für den Prozessor (Maske, Felder, Füllfarbe; exakt, nie gepackt); Probe: Prüfszene, nicht im Spiel
const EINORDNUNG := {
	"skripte/gebiet.gd:bild": "3D", "skripte/gebiet.gd:lade_glb": "3D", "skripte/gebiet.gd:mip": "3D",
	"skripte/modellspeicher.gd:lade_neu": "3D", "skripte/bildlager.gd:png": "3D",   # png: Gebiet.bild, Kampfort._picture
	"skripte/bildlager.gd:packe": "Bau",
	"skripte/hauptmenue.gd:bild": "2D", "skripte/hauptmenue.gd:logo": "2D", "skripte/kartenreiter.gd:bild": "2D",
	"skripte/kartenreiter.gd:nebelblatt": "2D", "skripte/zwischenbild.gd:_lade": "2D", "skripte/zwischenbild.gd:_dunkel": "2D",
	"skripte/gebiet.gd:maske_bild": "Daten", "kampf/kampfort.gd:_grass": "Daten", "kampf/kampfort.gd:_plain": "Daten",
	"kampf/figur.gd:_toon": "Daten", "skripte/heldfigur.gd:_leder": "Daten", "skripte/gebiet.gd:punkt_mat": "Daten",
	"skripte/nebel.gd:_ready": "Daten", "skripte/hauptmenue_helden.gd:schwert_stuetzen": "Daten",
	"skripte/figurenprobe.gd:menue": "Probe",
}
const GEPACKT := [Image.FORMAT_ASTC_4x4, Image.FORMAT_ETC2_RGB8, Image.FORMAT_ETC2_RGBA8]

func stellen() -> Dictionary:
	var re := RegEx.new(); re.compile(MUSTER)
	var fn := RegEx.new(); fn.compile("^(static )?func ([A-Za-z0-9_]+)")
	var aus := {}
	for ordner in ["skripte", "kampf"]:
		for f in DirAccess.get_files_at("res://" + ordner):
			if not f.ends_with(".gd"): continue
			var name := "%s/%s" % [ordner, f]
			var akt := ""
			for z in FileAccess.get_file_as_string("res://" + name).split("\n"):
				var m := fn.search(z)
				if m: akt = m.get_string(2)
				if re.search(z) and not z.strip_edges().begins_with("#"): aus["%s:%s" % [name, akt]] = true
	return aus

static func verwirft(m: Material) -> bool:
	var sm := m as ShaderMaterial
	if sm == null or sm.shader == null: return false
	return sm.shader.code.contains("discard") and not sm.shader.code.contains("#define DECKEND")

static func schnitt_von(m: ShaderMaterial) -> float:
	if m == null: return 0.0
	var v = m.get_shader_parameter("schnitt")
	return float(v) if v != null else 0.0

## Blattkarte: Stoff mit schnitt > 0 oder Zwilling eines solchen (Gebiet.zwilling: Durchsicht -> deckender Zwilling)
static func blattkarte(m: ShaderMaterial, zwilling: Dictionary) -> bool:
	if schnitt_von(m) > 0.0: return true
	var orig = zwilling.find_key(m)
	return orig != null and schnitt_von(orig) > 0.0

func bildlager():
	return load("res://skripte/bildlager.gd") if ResourceLoader.exists("res://skripte/bildlager.gd") else null

func probebild(alpha: bool) -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8 if alpha else Image.FORMAT_RGB8)
	for y in 8:
		for x in 8: img.fill_rect(Rect2i(x * 8, y * 8, 8, 8), Color(0.1 * x, 0.1 * y, 0.5, 1.0 if alpha == false or (x + y) % 2 else 0.0))
	return img

func format_von(t: Texture2D) -> String:
	if t == null: return "fehlt"
	var f := (t as ImageTexture).get_format() if t is ImageTexture else (t.get_image().get_format() if t.get_image() else -1)
	return ("gepackt " if f in GEPACKT else "roh ") + str(f)

func _lauf() -> void:
	var bl = bildlager()
	# 1. Einordnung
	var da := stellen()
	var n3 := 0
	for k in da:
		if not EINORDNUNG.has(k): fehler += 1; print("FEHLER Ladeweg ohne Einordnung: %s (in EINORDNUNG eintragen und, wenn 3D, über Bildlager)" % k)
		elif EINORDNUNG[k] == "3D": n3 += 1
	for k in EINORDNUNG:
		if not da.has(k): fehler += 1; print("FEHLER eingeordnet, aber nicht mehr da: %s" % k)
	print("BILDLAUB Ladewege: %d Stellen, davon 3D %d" % [da.size(), n3])
	# 2. je 3D-Ladeweg das Format, nach dem Bauschritt
	var png := "res://daten/probe_1270_7.bild"
	DirAccess.make_dir_recursive_absolute("res://kampf/daten")
	var kpng := "res://kampf/daten/probe_1270_7.bild"
	for p in [png, kpng]:
		var f := FileAccess.open(p, FileAccess.WRITE); f.store_buffer(probebild(false).save_png_to_buffer()); f.close()
	# glTF mit einem Bild (Blattkarte mit Deckkraft)
	var mi := MeshInstance3D.new()
	mi.name = "Probe"
	mi.mesh = BoxMesh.new()
	var sm := StandardMaterial3D.new()
	sm.resource_name = "laub_probe"
	sm.albedo_texture = ImageTexture.create_from_image(probebild(true))
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mi.mesh.surface_set_material(0, sm)
	var wurzel := Node3D.new()
	wurzel.add_child(mi)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_scene(wurzel, st)
	var glb := "res://daten/probe_1270_7.bin"
	var f2 := FileAccess.open(glb, FileAccess.WRITE); f2.store_buffer(doc.generate_buffer(st)); f2.close()
	wurzel.free()
	if bl:
		for p in [png, kpng, glb]: bl.packe(p)
	else: print("BILDLAUB ohne Bildlager (Bauschritt fehlt): alles roh")
	Gebiet.texcache.erase("probe_1270_7")
	pruefe("Gebiet.bild (.bild, Boden und Halme)", format_von(Gebiet.bild("probe_1270_7")).begins_with("gepackt"), true)
	print("  Format: ", format_von(Gebiet.bild("probe_1270_7")))
	var kf = load("res://kampf/kampfort.gd").new()
	var kt: Texture2D = kf._picture("probe_1270_7", Color.WHITE)
	pruefe("Kampfort._picture (.bild, Kampfort-Boden)", format_von(kt).begins_with("gepackt"), true)
	print("  Format: ", format_von(kt))
	kf.free()
	for weg in ["Gebiet.lade_glb", "ModellSpeicher.lade_neu"]:
		var n: Node3D = Gebiet.lade_glb(glb) if weg == "Gebiet.lade_glb" else ModellSpeicher.lade_neu(glb)
		var m: MeshInstance3D = n.find_children("*", "MeshInstance3D", true, false)[0]
		var t := (m.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture
		pruefe("%s (glTF-Bild)" % weg, format_von(t).begins_with("gepackt"), true)
		print("  Format: ", format_von(t))
		if weg == "Gebiet.lade_glb":
			Gebiet.male(n)
			var tm: Texture2D = (m.get_surface_override_material(0) as ShaderMaterial).get_shader_parameter("tex")
			pruefe("Gebiet.mip behält das gepackte Bild (auf dem Stoff)", format_von(tm).begins_with("gepackt"), true)
		n.free()
	for p in [png, kpng, glb]:
		DirAccess.remove_absolute(p)
		if bl: DirAccess.remove_absolute(p + bl.ENDUNG)
	# 3. discard-Stoffe fern auf einer Probekarte (Wald, Zellen wie 1484a)
	var g := Gebiet.new(Karte.lade("forest"))
	g.info = {}
	var netz := Node3D.new()
	var stoffe := ["rinde_eiche", "laub_eiche", "laub_kiefer", "laub_busch", "fels"]
	var am := ArrayMesh.new()
	for s in stoffe:
		var arr := BoxMesh.new().get_mesh_arrays()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var q := StandardMaterial3D.new()
		q.resource_name = s
		if s == "laub_kiefer":
			q.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			q.alpha_scissor_threshold = 0.5
		am.surface_set_material(am.get_surface_count() - 1, q)
	for zn in ["Wald_Netz_Z0_0", "Wald_Netz_Z1_0"]:
		var z := MeshInstance3D.new()
		z.name = zn
		z.mesh = am
		netz.add_child(z)
	var frei := MeshInstance3D.new()   # ohne Zelle (Haus, Fels)
	frei.name = "Fels_Netz"
	var fm := ArrayMesh.new()
	fm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, BoxMesh.new().get_mesh_arrays())
	var fq := StandardMaterial3D.new(); fq.resource_name = "fels"
	fm.surface_set_material(0, fq)
	frei.mesh = fm
	netz.add_child(frei)
	root.add_child(netz)
	Gebiet.male(netz, g)
	g.baue_gruppen(netz)
	g.baue_zellen(netz)
	if g.has_method("deckend_fern"): g.deckend_fern(netz)
	var fern := 0
	var gesamt := 0
	var karten := 0
	var karten_deckend := 0
	var karten_ohne := 0
	for z in netz.get_children():
		var mz := z as MeshInstance3D
		for i in mz.mesh.get_surface_count():
			var m := mz.get_surface_override_material(i) as ShaderMaterial
			gesamt += 1
			var name: String = stoffe[i] if mz.mesh == am else "fels"
			if blattkarte(m, g.zwilling):
				karten += 1
				if not verwirft(m) or schnitt_von(m) <= 0.0: karten_deckend += 1; print("  Blattkarte fern deckend ohne Ausschnitt: %s %s" % [mz.name, name])
				elif not m.shader.code.contains("stencil_mode"): karten_ohne += 1; print("  Blattkarte fern ohne Schablone: %s %s" % [mz.name, name])
			elif verwirft(m): fern += 1; print("  fern verwirft: %s %s" % [mz.name, name])
	print("BILDLAUB discard-Stoffe fern ausser Blattkarten: %d von %d; Blattkarten Welt (Probekarte Wald) fern %d" % [fern, gesamt, karten])
	pruefe("fern verwirft kein Stoff ausser den Blattkarten", fern, 0)
	pruefe("Blattkarten fern da (Probekarte)", karten > 0, true)
	pruefe("Blattkarte fern deckend ohne Ausschnitt", karten_deckend, 0)
	pruefe("Blattkarte fern schneidet mit Schablone (nach dem Deckenden)", karten_ohne, 0)
	# nah: Durchsicht wie bisher, aber jeder verwerfende Stoff mit Schablone (nach dem Deckenden gezeichnet)
	for z in g.zellen: g.zelle_setzen(z, true)
	var nah_ohne := 0
	var nah := 0
	for z in netz.get_children():
		var mz := z as MeshInstance3D
		for i in mz.mesh.get_surface_count():
			var m := mz.get_surface_override_material(i)
			if verwirft(m):
				nah += 1
				if not (m as ShaderMaterial).shader.code.contains("stencil_mode"): nah_ohne += 1; print("  nah verwirft ohne Schablone: %s %d" % [mz.name, i])
	print("BILDLAUB discard-Stoffe nah: %d, davon ohne Schablone %d" % [nah, nah_ohne])
	pruefe("nah verwirft nur mit Schablone (nach dem Deckenden)", nah_ohne, 0)
	pruefe("nah bleibt die Durchsicht (Laub, Rinde verwerfen)", nah > 0, true)
	netz.free()
	g.free()
	# 4. Kampfort: Blattkarten nach _toon_all (eine Probe mit glTF MASK)
	var kw := Node3D.new()
	var kmi := MeshInstance3D.new()
	kmi.mesh = BoxMesh.new()
	var kq := StandardMaterial3D.new()
	kq.resource_name = "laub_probe"
	kq.albedo_texture = ImageTexture.create_from_image(probebild(true))
	kq.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	kq.alpha_scissor_threshold = 0.5
	kmi.mesh.surface_set_material(0, kq)
	kw.add_child(kmi)
	var ko = load("res://kampf/kampfort.gd").new()
	ko._toon_all(kw)
	var kk := 0
	var kk_falsch := 0
	for i in kmi.mesh.get_surface_count():
		var m := kmi.get_surface_override_material(i) as ShaderMaterial
		if schnitt_von(m) > 0.0:
			kk += 1
			if not verwirft(m) or not m.shader.code.contains("stencil_mode"): kk_falsch += 1
	print("BILDLAUB Blattkarten Kampfort (schnitt > 0 nach _toon_all): %d" % kk)
	pruefe("Kampfort: Blattkarte schneidet mit Schablone", kk_falsch, 0)
	ko.free()
	kw.free()
	print("BILDLAUB %d Fehler" % fehler)
	quit(1 if fehler else 0)
