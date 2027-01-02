extends Node3D
## Aussetzer beim ersten Netz und beim ersten Zauber (Chef 27.12. und 29.12., Testbuild 334 und 335: „beim ersten Mal Aussetzer. Das
## muss vorgeladen werden“): der erste Wurf stand, weil Godot seine Shader erst da übersetzte und den Treiber die Pipelines bauen
## ließ. Unter der Kampfblende baut kampf_ui.gd darum einmal, was genau dieser Kampf braucht: das Netz, wenn eine Riesenspinne
## mitkämpft, und die gelernten Zauber von Held und Gefährten, je Bild ein Schritt. Alles hängt unsichtbar unter diesem Knoten und wird
## nie gezeichnet: so baut Godot die Pipelines nebenher in seinen Arbeitsfäden, und die Blende wartet nicht. Der Knoten bleibt bis
## zum Ende des Kampfs, damit Shader und Pipelines geladen bleiben. Test: tests/vorbereiten_335.gd.

const Mars = preload("res://regeln/mars.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const Tafel = preload("res://kampf/tafel.gd")
const Figur = preload("res://kampf/figur.gd")
const NetzFx = preload("res://kampf/netz_fx.gd")
const WurfmesserFx = preload("res://kampf/wurfmesser_fx.gd")
const VfxZauberSkript = preload("res://kampf/vfx_zauber.gd")

var ui: Node
var k: Node3D
## was vorbereitet wird („NETZ“ und die Namen aus Mars.ZAUBER_FX, dazu „WARD“), für den Test
var plan: Array[String] = []
var _schritte: Array[Callable] = []
var _halten: Array[Resource] = []


func _init(p_ui: Node, p_kampfort: Node3D) -> void:
	name = "Vorbereiten"
	ui = p_ui
	k = p_kampfort
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED     # nichts darin läuft: weder Flug noch Schweif noch Teilchen


func fertig() -> bool:
	return _schritte.is_empty()


## ein Schritt je Bild; ein Schritt, der false gibt, wartet noch (Datei lädt nebenher) und kommt im nächsten Bild wieder
func schritt() -> void:
	if not _schritte.is_empty() and bool(_schritte[0].call()):
		_schritte.pop_front()


func planen() -> void:
	var gruppe: Array = k.mars.fighters().filter(func(f: Object) -> bool: return f.side == "PARTY" and k.figures.has(f.id))
	var feinde: Array = k.mars.fighters().filter(func(f: Object) -> bool: return f.side == "FOES" and k.figures.has(f.id))
	if gruppe.is_empty() or feinde.is_empty():
		return
	for f: Object in feinde:
		if not plan.has("NETZ") and Mars.hat_merkmal(f.monster, "netz"):
			plan.append("NETZ")
			_shader([NetzFx.SH_GEWEBE, NetzFx.SH_FADEN, NetzFx.SH_STAUB])
			var spinne: Node3D = k.figures[f.id]
			var ziel: Node3D = k.figures[gruppe[0].id]
			_dann(func() -> void: NetzFx.vorbereiten(k, self, spinne, ziel))
	# K1-149: Beschwörungskreis vorladen und vorwärmen, wenn ein Gegner Hilfe rufen kann (z. B. Grak)
	var fx_ruf: String = TrefferFx.fuer_anlass("herbeirufen")
	var pfad_ruf: String = TrefferFx.pfad(fx_ruf) if fx_ruf != "" else ""
	if fx_ruf != "" and pfad_ruf != "" and TrefferFx.aktiv() and ResourceLoader.exists(pfad_ruf) and feinde.any(func(f: Object) -> bool: return _kann_rufen(f.monster)):
		plan.append("HERBEIRUFEN")
		_szene(pfad_ruf, func(sz: PackedScene) -> void:
			if not TrefferFx._szenen.has(fx_ruf):
				TrefferFx._szenen[fx_ruf] = sz
			var fx: Node = sz.instantiate()
			if "autoplay" in fx:
				fx.set("autoplay", false)
			if "auto_free" in fx:
				fx.set("auto_free", false)
			TrefferFx.daempfe(fx_ruf, fx, TrefferFx.eintrag(fx_ruf))
			add_child(fx))
	# Chef 31.12., 12:04 (Testbuild 336: „ruckelt beim ersten Werfen“): Messer, Spur und Funken des Wurfs
	for f: Object in gruppe:
		if not plan.has("MESSER") and [f.weapon(), f.spare()].any(func(w: Variant) -> bool: return w is Dictionary and w.has("wuerfe")):
			plan.append("MESSER")
			_dann(func() -> void:
				var fx: Node3D = WurfmesserFx.new()
				add_child(fx)
				fx.vorbereiten())
	for f: Object in gruppe:
		for z: String in f.zauber:
			_zauber(z, k.figures[f.id], k.figures[feinde[0].id])


static func _kann_rufen(m: Variant) -> bool:
	if m == null:
		return false
	var id: String = Mars.art_of(m)
	var T: Dictionary = BrsKampf.w().get("absichten", {}).get("je_art", {})
	var e: Variant = T.get(id, T.get("_sonst", []))
	for _i: int in 4:
		if e is String:
			e = T.get(e, T.get("_sonst", []))
	if e is Array:
		for x: Variant in e:
			if x is Array and not (x as Array).is_empty() and String((x as Array)[0]) == "call":
				return true
	return false


func _dann(was: Callable) -> void:
	_schritte.append(func() -> bool:
		was.call()
		return true)


## je Shader ein Bild: das Übersetzen hält das Bild kurz an, mehrere auf einmal wären ein langer Halt
func _shader(liste: Array) -> void:
	for sh: Shader in liste:
		_dann(func() -> void:
			var m := ShaderMaterial.new()
			m.shader = sh
			m.get_rid()
			_halten.append(m))


## die Szene [pfad] lädt nebenher; ist sie da, bekommt [dann] sie
func _szene(pfad: String, dann: Callable) -> void:
	if not ResourceLoader.exists(pfad):
		return
	_dann(func() -> void: ResourceLoader.load_threaded_request(pfad))
	_schritte.append(func() -> bool:
		if ResourceLoader.load_threaded_get_status(pfad) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
		var sz: Resource = ResourceLoader.load_threaded_get(pfad)
		if sz is PackedScene:
			_halten.append(sz)
			dann.call(sz)
		return true)


## derselbe Weg wie kampf_ui.gd cast: eigener 3D-Effekt, Arkanpfeil (R2), Geschoss (R1), sonst gemalt als Tafel
func _zauber(z: String, by: Node3D, on: Node3D) -> void:
	if z in ["Z_HAUT", "Z_BANN"] and not plan.has("WARD"):
		plan.append("WARD")
		_schutz(by)
	var kind := String(Mars.ZAUBER_FX.get(z, ""))
	if kind == "" or plan.has(kind):
		return
	plan.append(kind)
	var zd: Dictionary = Figur.zauber_cast_daten(kind)
	if not zd.is_empty() and by.kann_zauber_cast(kind):
		var strahlen: bool = kind == "RAYS"
		_shader(VfxZauberSkript.shader_fuer(VfxZauberSkript.Kind.RAYS if strahlen else VfxZauberSkript.Kind.BURNING_HANDS))
		_dann(func() -> void:
			var fx: VfxZauber = VfxZauberSkript.new()
			add_child(fx)
			fx.setup(VfxZauberSkript.Kind.RAYS if strahlen else VfxZauberSkript.Kind.BURNING_HANDS, by.head(), on.head(), 0,
				float(zd["dauer_s"]), float(zd["arrive_share"]), float(zd.get("flame_end", 0.0)), by.position.y))
		return
	if kind == "MISSILES" and ui.arkan_pfad() != "" and ResourceLoader.exists(ui.arkan_pfad()):
		_szene(ui.arkan_pfad(), func(_sz: PackedScene) -> void:
			var p: Node = ui.arkan_r2().instantiate()     # K1-139: die gefärbte Fassung, wie im Kampf
			for teil: String in ["cast_scene", "impact_scene"]:
				var t: Variant = p.get(teil)
				if t is PackedScene:
					_dann(func() -> void: _still((t as PackedScene).instantiate()))
			_still(p))
		return
	var r1: String = TrefferFx.fuer_zauber(kind) if kind != "MISSILES" else ""
	if r1 != "" and String(TrefferFx.eintrag(r1).get("art", "")) == "geschoss" and ResourceLoader.exists(TrefferFx.pfad(r1)):
		_szene(TrefferFx.pfad(r1), func(_sz: PackedScene) -> void:
			var p: Node3D = TrefferFx.projektil(r1)
			if p != null:
				add_child(p))
		return
	if not plan.has("TAFEL"):
		plan.append("TAFEL")
		_dann(func() -> void:
			var t := Tafel.new(self, k.cam)
			t.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN]), Color.WHITE)
			t.end())


## ein Effekt aus R2, der nicht von selbst losspielt
func _still(n: Node) -> void:
	for schalter: String in ["autoplay", "fly_on_ready"]:
		if schalter in n:
			n.set(schalter, false)
	add_child(n)


## Bannschild und Arkanhaut (WirkungsVfx „WARD“): Schleier und Staub, dazu die Haut auf unsichtbaren Zweitstücken des Körpers
func _schutz(by: Node3D) -> void:
	_shader(WirkungsVfx.shader_fuer("WARD"))
	_dann(func() -> void:
		var koerper := Node3D.new()
		add_child(koerper)
		for n: Node in by.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh == null or mi.skin == null or mi.get_node_or_null(mi.skeleton) == null:
				continue
			var m := MeshInstance3D.new()
			m.mesh = mi.mesh
			m.skin = mi.skin
			koerper.add_child(m)
			m.skeleton = m.get_path_to(mi.get_node(mi.skeleton))
		var box: AABB = ui._koerper_kasten(by)
		var fx := WirkungsVfx.new()
		add_child(fx)
		fx.setup("WARD", box.size.y, box.size.x, box.size.z, false, 0, box.get_center().z, -1.0, koerper, k.cam, k.blood_level()))
