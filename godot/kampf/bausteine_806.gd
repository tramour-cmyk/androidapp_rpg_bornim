class_name Bausteine806
extends Node
# 806 (Fund t277.7, Chef 11.11., 20:27/20:30: im Kampf 13 Bilder/s mit Nebel, 17 ohne; „sehr hoppelig … kein Top-Spielerlebnis“):
# am Rechner ist der Kampf ohne Zeichnen schnell (Spielablauf im Mittel unter 1 ms je Bild), die Zeit geht also ins Zeichnen; was
# davon wie viel kostet, zeigt nur das Handy. Testmenü Welt „Kampf messen“: der nächste Kampf hält vor dem ersten Zug an und schaltet
# je Baustein eine Weile ab (erst ruhig werden, dann messen): Bildzeit, Zeit der Grafik (GPU) und des Zeichnens auf dem Prozessor,
# danach wieder an. Ist die Bildzeit viel länger als beide, liegt es am Spielablauf (Skripte).
# Ergebnis über dem Kampfort und unter „Gerät zeigen“ (zum Kopieren); daraus der Umbau, nicht aus Vermutung.

const RUHE_S := 1.0
const MESS_S := 2.0

static var naechster := false      # Testmenü: der nächste Kampf misst
static var zeilen: Array = []      # Ergebnis des letzten Messlaufs (Messung.zeilen)

var kf                              # Kampfort
var schritte: Array = []            # [Name, an: Callable, aus: Callable]
var i := -1
var t := 0.0
var summe := {"bild": 0.0, "gpu": 0.0, "cpu": 0.0, "n": 0}
var basis := -1.0
var stand := ""
var takt_vorher := -1               # Richard 11.12. (Chef 13:09): ohne 30er-Grenze messen, danach zurück
var sync_vorher := DisplayServer.VSYNC_ENABLED


func _init(kampfort) -> void:
	kf = kampfort
	name = "Bausteine806"


func _ready() -> void:
	kf.messpause = true           # keine neue Meldung, bis gemessen ist
	stand = "Kampf messen: wartet, bis der Kampfort steht"


## erst, wenn die Blende weg ist und keine Meldung mehr spielt (Figuren stehen, Kamera ruht)
func _beginne() -> void:
	var vp := get_viewport()
	takt_vorher = Engine.max_fps
	sync_vorher = DisplayServer.window_get_vsync_mode()
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
	var sicht := func(knoten: Array, v: bool) -> void:
		for k in knoten:
			if is_instance_valid(k): k.visible = v
	var nebel: Array = kf.find_children("Bodennebel", "", true, false)
	var schacht: Array = kf.find_children("*Lichtschacht*", "", true, false)
	var kegel: Array = kf.find_children("Schachtlicht", "SpotLight3D", true, false)   # Richard 11.12.: Licht C, Kegel in den Schächten
	var kit: Array = kf.kit_gras.duplicate()
	var halme: Array = kf.find_children("*", "MultiMeshInstance3D", true, false).filter(func(m): return not kit.has(m))
	var tusche: Array = kf.cam.get_children().filter(func(c): return c is MeshInstance3D and (c as MeshInstance3D).mesh is QuadMesh and c != kf.get("_kulisse"))     # Prüfer 13.12.: die Kulisse ist keine Tusche
	var wald: Array = []
	if kf.forest: wald = kf.forest.get_children().filter(func(c): return not (c is MultiMeshInstance3D) and not String(c.name).contains("Lichtschacht"))
	var figuren: Array = kf.figures.values()
	var aa := vp.screen_space_aa
	var aufl := vp.scaling_3d_scale
	schritte.append(["alles an", func(): pass, func(): pass])
	if not nebel.is_empty(): schritte.append(["ohne Bodennebel", sicht.bind(nebel, true), sicht.bind(nebel, false)])
	if not schacht.is_empty(): schritte.append(["ohne Lichtschächte", sicht.bind(schacht, true), sicht.bind(schacht, false)])
	if kf.get("_kulisse") != null:     # Richard 11.12.: ferne Bäume als Bild (kampfort.gd _kulisse_backen)
		var kul: Node3D = kf._kulisse
		schritte.append(["ohne ferne Kulisse", func() -> void: kul.visible = true, func() -> void: kul.visible = false])
	if not kegel.is_empty(): schritte.append(["ohne Kegellicht der Schächte", sicht.bind(kegel, true), sicht.bind(kegel, false)])
	if not kit.is_empty(): schritte.append(["ohne Gras des Kits", sicht.bind(kit, true), sicht.bind(kit, false)])
	if not halme.is_empty(): schritte.append(["ohne unser Gras", sicht.bind(halme, true), sicht.bind(halme, false)])
	if not tusche.is_empty(): schritte.append(["ohne Tusche", sicht.bind(tusche, true), sicht.bind(tusche, false)])
	if kf._sun and kf._sun.shadow_enabled:
		schritte.append(["ohne Schatten", func(): kf._sun.shadow_enabled = true, func(): kf._sun.shadow_enabled = false])
	if aa != Viewport.SCREEN_SPACE_AA_DISABLED:
		schritte.append(["ohne Kantenglättung", func(): vp.screen_space_aa = aa, func(): vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED])
	if kf._aufl_vorher > aufl:     # Richard 11.12.: Kampf läuft schon in 75 % (kampfort_licht.json „aufloesung_kampf“, Wald und Höhle), gemessen wird volle Auflösung
		var voll: float = kf._aufl_vorher
		schritte.append(["3D in voller Auflösung", func() -> void: vp.scaling_3d_scale = aufl, func() -> void: vp.scaling_3d_scale = voll])
	else:
		schritte.append(["3D in 75 % Auflösung", func() -> void: vp.scaling_3d_scale = aufl, func() -> void: vp.scaling_3d_scale = aufl * 0.75])
	if kf.get("_kulisse") != null: wald.append(kf._kulisse)     # Prüfer 13.12.: die fernen Bäume als Bild gehören zu den Bäumen
	if not wald.is_empty(): schritte.append(["ohne Bäume und Boden", sicht.bind(wald, true), sicht.bind(wald, false)])
	# Siegmund 14.12.: Bilder von Höhle und Bäumen mit Mipmaps (kampfort.gd mit_mipmaps); hier zum Vergleich ohne wie bis Build 326
	# nur in der Höhle (Chef 19:46: Halle), sonst dauerte die Messung im Wald über die Minute von tests/bausteine_806.gd
	var hoehle: bool = kf.ort == "hoehle"
	var mips: Array = kf.mip_tausch if hoehle else []
	if not mips.is_empty():
		var mip := func(an: bool) -> void:
			for e: Array in mips:
				if is_instance_valid(e[0]): (e[0] as ShaderMaterial).set_shader_parameter("tex", e[2] if an else e[1])
		schritte.append(["Bilder ohne Mipmaps (wie 326)", mip.bind(true), mip.bind(false)])
	var lampen: Array = wald.filter(func(c: Node) -> bool: return c is OmniLight3D) if hoehle else []
	if not lampen.is_empty(): schritte.append(["ohne Lampen der Höhle", sicht.bind(lampen, true), sicht.bind(lampen, false)])
	# 806 (278.19: ohne Schatten −27 ms, ohne Bäume und Boden −42 ms): beide Hebel aufgeteilt
	var baeume: Array = wald.filter(func(c): return not (c is MeshInstance3D and (c as MeshInstance3D).mesh is PlaneMesh))
	var boden: Array = wald.filter(func(c): return c is MeshInstance3D and (c as MeshInstance3D).mesh is PlaneMesh)
	if not baeume.is_empty() and not boden.is_empty():
		schritte.append(["ohne Bäume", sicht.bind(baeume, true), sicht.bind(baeume, false)])
		schritte.append(["ohne Boden", sicht.bind(boden, true), sicht.bind(boden, false)])
	# Richard 11.12. (Build 318: Bäume 40 ms): was am Laub kostet, je Hebel; Shader werden getauscht und danach zurückgesetzt
	var flaechen: Array = []     # [MeshInstance3D, Fläche, ShaderMaterial, Shader, fern]
	for b: Node in baeume:
		for mi: Node in (b as Node).find_children("*", "MeshInstance3D", true, false) + ([b] if b is MeshInstance3D else []):
			for i: int in (mi as MeshInstance3D).mesh.get_surface_count():
				var sm: Material = (mi as MeshInstance3D).get_surface_override_material(i)
				if sm is ShaderMaterial:
					var q: Material = (mi as MeshInstance3D).mesh.surface_get_material(i)
					flaechen.append([mi, i, sm, (sm as ShaderMaterial).shader, q != null and String(q.resource_name).ends_with("_fern")])
	if not flaechen.is_empty():
		var umbau := func(was: String, an: bool) -> void:
			for f: Array in flaechen:
				if not is_instance_valid(f[0]): continue
				if an:
					(f[2] as ShaderMaterial).shader = f[3]
					continue
				if was == "fern" and not f[4]: continue
				var code: String = (f[3] as Shader).code
				if was == "aus": code = code.replace("discard;", "{}")
				if was == "rueck": code = code.replace("cull_disabled", "cull_back")
				if was == "fern": code = code.replace("void fragment()", "void vertex() { VERTEX = vec3(0.0); }\nvoid fragment()") if not code.contains("void vertex()") else code.replace("void vertex() {", "void vertex() { VERTEX = vec3(0.0);")
				var sh := Shader.new()
				sh.code = code
				(f[2] as ShaderMaterial).shader = sh
		schritte.append(["Laub ohne Ausschneiden", umbau.bind("aus", true), umbau.bind("aus", false)])
		schritte.append(["Bäume nur Vorderseiten", umbau.bind("rueck", true), umbau.bind("rueck", false)])
		if flaechen.any(func(f: Array) -> bool: return f[4]): schritte.append(["ohne ferne Bäume", umbau.bind("fern", true), umbau.bind("fern", false)])
	var netze: Array = []
	for b in baeume:
		netze.append_array((b as Node).find_children("*", "MeshInstance3D", true, false).filter(func(m): return (m as MeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF))
	if not netze.is_empty() and kf._sun and kf._sun.shadow_enabled:
		var wirft := func(an: bool) -> void:
			for m in netze:
				if is_instance_valid(m): (m as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if an else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		schritte.append(["Bäume ohne Schlagschatten", wirft.bind(true), wirft.bind(false)])
	if kf._sun and kf._sun.shadow_enabled:
		var weit: float = kf._sun.directional_shadow_max_distance
		var karte: int = kf.schattenkarte()
		schritte.append(["Schattenkarte halb so groß", func(): RenderingServer.directional_shadow_atlas_set_size(karte, true),
			func(): RenderingServer.directional_shadow_atlas_set_size(karte / 2, true)])
		schritte.append(["Schatten nur bis 20 m", func(): kf._sun.directional_shadow_max_distance = weit, func(): kf._sun.directional_shadow_max_distance = 20.0])
	schritte.append(["ohne Figuren", sicht.bind(figuren, true), sicht.bind(figuren, false)])
	if kf.ui: schritte.append(["ohne Kampfschirm", func(): kf.ui.visible = true, func(): kf.ui.visible = false])
	var alle_an: Array = schritte.slice(1).map(func(s): return s[1])
	var alle_aus: Array = schritte.slice(1).map(func(s): return s[2])
	schritte.append(["alles aus", func(): for c in alle_an: c.call(), func(): for c in alle_aus: c.call()])
	zeilen = ["Kampf messen (806, %s, ohne Bildgrenze): Bild / Grafik (GPU) / Zeichnen (CPU) in ms" % Messung.kampf_wo]
	# Richard 11.12. (A56 Build 320: Bild überall 33 ms trotz max_fps 0): was wirklich gilt, Bildschirmtakt und Android-Taktung (Swappy)
	zeilen[0] += "; Takt jetzt: max_fps %d, VSync %d (0 aus, 1 an), Bildschirm %.0f Hz, Swappy an %s, Art %s" % [Engine.max_fps,
		DisplayServer.window_get_vsync_mode(), DisplayServer.screen_get_refresh_rate(),
		str(ProjectSettings.get_setting("display/window/frame_pacing/android/enable_frame_pacing", "–")),
		str(ProjectSettings.get_setting("display/window/frame_pacing/android/swappy_mode", "–"))]
	_weiter()


func _weiter() -> void:
	if i >= 0:
		schritte[i][1].call()     # wieder an
	i += 1
	t = 0.0
	summe = {"bild": 0.0, "gpu": 0.0, "cpu": 0.0, "n": 0}
	if i >= schritte.size():
		zeilen.append("fertig")
		stand = "\n".join(PackedStringArray(zeilen))
		kf.messpause = false
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), false)
		_takt_zurueck()
		set_process(false)
		return
	schritte[i][2].call()         # aus
	stand = "\n".join(PackedStringArray(zeilen)) + "\n… %s" % schritte[i][0]


func _process(dt: float) -> void:
	if i < 0:
		if not kf.verhuellt and not kf.playing:
			_beginne()
		return
	if i >= schritte.size():
		return
	t += dt
	if t < RUHE_S:
		return
	var rid := get_viewport().get_viewport_rid()
	summe.bild += dt * 1000.0
	summe.gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid)
	summe.cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
	summe.n += 1
	if t < RUHE_S + MESS_S:
		return
	var n := maxi(1, int(summe.n))
	var bild: float = summe.bild / n
	if i == 0:
		basis = bild
	var spar := "" if i == 0 or basis <= 0.0 else ("  (%+.0f ms)" % (bild - basis))
	zeilen.append("%s: %.0f / %.0f / %.0f%s  · %.0f Bilder/s" % [schritte[i][0], bild, summe.gpu / n, summe.cpu / n, spar, 1000.0 / maxf(bild, 0.1)])
	_weiter()


func _takt_zurueck() -> void:
	if takt_vorher < 0: return
	Engine.max_fps = takt_vorher
	DisplayServer.window_set_vsync_mode(sync_vorher)
	takt_vorher = -1


func _exit_tree() -> void:
	_takt_zurueck()
	if is_instance_valid(kf): kf.messpause = false
	if i >= 0 and i < schritte.size():     # Kampf vorbei, bevor die Messung durch war: was aus ist, wieder an
		schritte[i][1].call()
		zeilen.append("abgebrochen bei „%s“" % schritte[i][0])
