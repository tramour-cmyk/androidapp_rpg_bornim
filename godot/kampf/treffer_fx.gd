class_name TrefferFx
extends RefCounted
# 623.2 (623 E; 623.8 A, Chef 09.11., 22:23: Szene 2 Wolfskampf): die Effekte im Kampf stehen als Feld `fx` in werte.json (je
# Effekt Pfad und Dämpfung, dazu wer ihn wann zeigt: Anlass, Waffengruppe, Zauber, Zustand, Monster; Zuordnung LISTE-EFFEKTE.md),
# nicht verstreut im Code. Szene 2: Klingenspur beim Hieb (R3 steel_slash), Blut am Getroffenen (R4 blood_hit), kritischer Treffer
# (R7 critical_hit), Parade mit dem Schild (R7 parry_block), Luftzug beim Ausweichen (R3 dash_wind), Staub beim Aufprall des
# Sprungs (R7 dust_impact). Farben gedämpft (kein Leuchtbunt, Gold nur wo Licht ist), ohne die Punktlichter der Pakete (am Handy
# je Licht teuer), alles nur ab Grafikstufe Mittel (698, Grafik.kits), außer den Geschossen der Zauber: die fliegen auf jeder Stufe
# (K1-137). Die Pakete liegen nur im Bau (godot.yml, Lizenz: nie ins
# Repo); fehlt eines, zeigt der Kampf wie bisher nichts dafür.

const SPUR_SKRIPT := "res://addons/reeboo_trails/trail_3d.gd"

## Schalter (Testmenü, Vergleich alt gegen neu im Film: FX_AUS=1)
static var an := true
static var _szenen := {}       # Name -> PackedScene oder false
static var _stile := {}        # Name -> TrailStyle (gedämpft) oder false
static var _r2 := {}           # Name -> PackedScene (gefärbt, samt Mündung und Einschlag) oder false
static var _gedaempft := {}    # "<Name>|<Ressource-ID>" -> gedämpfte Kopie (je Effekt einmal, dann geteilt)
## für Tests und Meldungen: je Name, wie oft gezeigt
static var gezeigt := {}


static func tabelle() -> Dictionary:
	return Brs.lade().get("fx", {})


static func eintrag(name: String) -> Dictionary:
	return (tabelle().get("effekte", {}) as Dictionary).get(name, {})


## Name des Effekts für [anlass] (treffer, kritisch, parade, ausweichen), "" ohne
static func fuer_anlass(anlass: String) -> String:
	return String((tabelle().get("anlass", {}) as Dictionary).get(anlass, ""))


## Name des Effekts der Waffe [id] (fx.waffe), sonst ihrer Waffengruppe [gruppe], für [anlass] (hieb, treffer, geschoss), "" ohne
static func fuer_waffe(gruppe: String, anlass: String, id := "") -> String:
	var n := String(((tabelle().get("waffengruppe", {}) as Dictionary).get(gruppe, {}) as Dictionary).get(anlass, ""))
	var eigen: Variant = (tabelle().get("waffe", {}) as Dictionary).get(id)
	if eigen is Dictionary:
		n = String((eigen as Dictionary).get(anlass, n))
	return _wahl(n, gruppe + "/" + anlass) if n != "" else n     # Ignaz 15.12.: Abwechslung je Waffengruppe (Stumpfe Waffen/treffer)


static func fuer_monster(id: String, anlass: String) -> String:
	return String(((tabelle().get("monster", {}) as Dictionary).get(id, {}) as Dictionary).get(anlass, ""))


static func fuer_zauber(art: String) -> String:
	return String((tabelle().get("zauber", {}) as Dictionary).get(art, ""))


static func fuer_zustand(st: String) -> String:
	return String((tabelle().get("zustand", {}) as Dictionary).get(st, ""))


## die Pfade des Effekts [name] (einer oder mehrere, der erste vorhandene gilt)
static func pfade(name: String) -> Array:
	var p: Variant = eintrag(name).get("pfad", [])
	return p if p is Array else [p]


static func pfad(name: String) -> String:
	var p := pfade(name)
	return String(p[0]) if not p.is_empty() else ""


## Effekte im Spiel: Schalter an und Grafikstufe ab Mittel (698: Niedrig ohne Kits)
static func aktiv() -> bool:
	return an and OS.get_environment("FX_AUS") == "" and Grafik.kits()


## fliegende Zauber (Art „geschoss“) auf jeder Grafikstufe, auch Niedrig (K1-137, Chef 01.01.: „es kann ja nicht sein, dass wir auf
## niedrig gar nichts mehr sehen, wenn ein Magier einen Angriff macht“); gespart wird dort nur am Beiwerk
static func geschoss_aktiv() -> bool:
	return an and OS.get_environment("FX_AUS") == ""


## Abwechslung (Ignaz 15.12., fx.alternativen): mit der Wahrscheinlichkeit „anteil“ ein Ersatz aus „mit“ statt [name]; sonst [name]
static func _wahl(name: String, schluessel := "") -> String:
	var a: Dictionary = (tabelle().get("alternativen", {}) as Dictionary).get(name if schluessel == "" else schluessel, {})
	var mit: Array = a.get("mit", [])
	if mit.is_empty() or randf() >= float(a.get("anteil", 0.5)):
		return name
	return String(mit[randi() % mit.size()])


## die Szene des Effekts [name] wie geliefert, null ohne Paket (einmal geladen)
static func szene(name: String) -> PackedScene:
	if not _szenen.has(name):
		_szenen[name] = false
		for p: Variant in pfade(name):
			if ResourceLoader.exists(String(p)):
				var r: Resource = load(String(p))
				if r is PackedScene:
					_szenen[name] = r
					break
	return _szenen[name] if _szenen[name] is PackedScene else null


## der Stil der Spur [name] (R3), gedämpft nach farbe und energie, null ohne Paket
static func stil(name: String) -> Variant:
	if not _stile.has(name):
		_stile[name] = false
		var e := eintrag(name)
		var p := pfad(name)
		if p != "" and ResourceLoader.exists(p) and ResourceLoader.exists(SPUR_SKRIPT):
			var st: Variant = load(p)
			if st != null:
				st = st.duplicate(true)
				var f: Array = e.get("farbe", [])
				if f.size() == 4:
					var c := Color(float(f[0]), float(f[1]), float(f[2]), float(f[3]))
					if "color_ramp" in st and st.color_ramp is Gradient:
						var g := st.color_ramp as Gradient
						for i in g.get_point_count():
							g.set_color(i, Color(c.r, c.g, c.b, g.get_color(i).a * c.a))
					if "core_color" in st:
						st.core_color = c
				if e.has("energie") and "energy" in st:
					st.energy = float(e.energie)
				if e.has("shader") and "shader_params" in st:     # z. B. body_alpha der Klingenspur (Fläche hinter der Kante)
					var sp: Dictionary = (st.shader_params as Dictionary).duplicate()
					sp.merge(e.shader, true)
					st.shader_params = sp
				_stile[name] = st
	return _stile[name] if not (_stile[name] is bool) else null


## zeigt den Effekt [name] einmal bei [at] (lokal in [eltern]), [hoehe] = Körperhöhe des Betroffenen (m), [blick] = Richtung,
## in die er zeigt (weg vom Schlagenden); gibt den Knoten zurück, null ohne Paket oder aus
static func zeige(name: String, eltern: Node3D, at: Vector3, hoehe := 1.8, blick := Vector3.ZERO) -> Node3D:
	if name == "" or eltern == null or not aktiv():
		return null
	name = _wahl(name)
	var sz: PackedScene = szene(name)
	if sz == null:
		return null
	var e := eintrag(name)
	var fx: Node = (sz as PackedScene).instantiate()
	daempfe(name, fx, e)
	eltern.add_child(fx)
	if not fx is Node3D:
		fx.queue_free()
		return null
	var n := fx as Node3D
	n.position = at
	if blick.length() > 0.01:
		var z := -blick.normalized()
		var x := Vector3.UP.cross(z)
		if x.length() > 0.01:
			n.basis = Basis(x.normalized(), z.cross(x.normalized()), z)
	n.scale = Vector3.ONE * float(e.get("groesse", 1.0)) * clampf(hoehe / 1.8, 0.5, 2.0)
	# 322.9 (Chef 14.12., 17:07: „wir hatten ja verschiedene Blutstufen im Menü … das sollte dann schon noch irgendwo Berücksichtigung
	# finden“): ein Effekt mit „blut“ richtet sich nach der Blutstufe (Menü System „Blut“): Größe und Zahl der Tropfen je Stufe aus
	# fx.blut_stufe (Aus zeigen die Aufrufer gar nicht)
	if bool(e.get("blut", false)):
		var bs: Array = tabelle().get("blut_stufe", [])
		var stufe: int = Bedienung.blut_stufe()
		if stufe >= 0 and stufe < bs.size() and bs[stufe] is Dictionary:
			n.scale *= float(bs[stufe].get("groesse", 1.0))
			for p in fx.find_children("*", "GPUParticles3D", true, false):
				(p as GPUParticles3D).amount = maxi(1, roundi((p as GPUParticles3D).amount * float(bs[stufe].get("anzahl", 1.0))))
	n.position -= n.basis.y.normalized() * float(e.get("mitte_y", 0.0)) * n.scale.y     # 438a: der Effekt sitzt im Paket um so viel über seinem Ursprung (Funken der Parade 1,2); so steht seine Mitte an [at]
	if fx.has_method("play"):
		fx.call("play")
	gezeigt[name] = int(gezeigt.get(name, 0)) + 1
	var w: WeakRef = weakref(fx)     # das Paket gibt seine Effekte selbst frei (auto_free); sonst nach dauer_ms (Standard 3 s)
	eltern.get_tree().create_timer(float(e.get("dauer_ms", 3000)) / 1000.0).timeout.connect(func() -> void: if w.get_ref() != null: w.get_ref().queue_free())
	return n


## Ignaz 15.12. (Vorauswahl 51 Feuerball, 41 Feuerbolzen): ein Geschoss aus dem Combat Mega (R1, ein Knoten mit Mündung, Körper und
## Einschlag), gedämpft nach der Tabelle (Farben, Stärke, Größe, ohne Punktlichter); der Aufrufer ruft launch(von, nach). null ohne Paket
static func projektil(name: String) -> Node3D:
	if name == "" or not geschoss_aktiv():
		return null
	var sz: PackedScene = szene(name)
	if sz == null:
		return null
	var e := eintrag(name)
	var fx: Node = (sz as PackedScene).instantiate()
	if not fx is Node3D or not "effect_scale" in fx:
		fx.queue_free()
		return null
	fx.set("autostart", false)     # sonst fliegt es beim Eintritt in den Baum los (play)
	daempfe(name, fx, e)
	fx.set("effect_scale", float(e.get("groesse", 1.0)))
	gezeigt[name] = int(gezeigt.get(name, 0)) + 1
	return fx as Node3D


## K1-139: ein Geschoss aus R2 (Körper, dazu Mündung „cast_scene“ und Einschlag „impact_scene“ als eigene Szenen), alle drei einmal nach
## der Tabelle gefärbt und wieder verpackt: jeder Wurf und vorbereiten.gd nehmen dieselbe Fassung. null ohne Paket
static func szene_r2(name: String) -> PackedScene:
	if not _r2.has(name):
		_r2[name] = _r2_packen(name, szene(name))
	return _r2[name] if _r2[name] is PackedScene else null


static func _r2_packen(name: String, sz: PackedScene) -> Variant:
	if sz == null:
		return false
	var e := eintrag(name)
	var fx: Node = sz.instantiate()
	for teil: String in ["cast_scene", "impact_scene"]:
		if teil in fx and fx.get(teil) is PackedScene:
			fx.set(teil, _r2_packen(name, fx.get(teil)))
	daempfe(name, fx, e)
	if e.has("farben"):
		_faerbe(name, fx, e)
	if e.has("rauchspur"):
		_rauchspur(fx, e["rauchspur"])
	var neu := PackedScene.new()
	var gut: bool = neu.pack(fx) == OK
	fx.free()
	return neu if gut else sz


static func _farbe(a: Array) -> Color:
	return Color(float(a[0]), float(a[1]), float(a[2]), float(a[3]) if a.size() > 3 else 1.0)


## K1-139: nur die Farben des Pakets ersetzen, Form, Größe, Bewegung und Dauer bleiben: „farben“ = Kern, Mitte, Rand. Verläufe laufen
## von Kern über Mitte nach Rand (die Deckung bleibt), die Schader nehmen Kern und Mitte, Lichter die Mitte. „teile“ nennt für einzelne
## Knoten, „<Szene>/<Knoten>“, eigene Farben und Schaderwerte
static func _faerbe(name: String, fx: Node, e: Dictionary) -> void:
	for n: Node in fx.find_children("*", "", true, false):
		var schl := "%s/%s" % [fx.name, n.name]
		var T: Dictionary = (e.get("teile", {}) as Dictionary).get(schl, {})
		var f: Array = (T.get("farben", e["farben"]) as Array).map(func(a: Array) -> Color: return _farbe(a))
		var verlauf := func(r: Resource) -> void:
			var g := r as Gradient
			for i in g.get_point_count():
				var t := 2.0 * g.get_offset(i)
				var c: Color = f[0].lerp(f[1], t) if t < 1.0 else f[1].lerp(f[2], t - 1.0)
				g.set_color(i, Color(c.r, c.g, c.b, g.get_color(i).a))
		if n is Light3D:
			(n as Light3D).light_color = f[1]
		if "color_ramp" in n and n.get("color_ramp") is Gradient:
			n.set("color_ramp", _kopie("%s|%s" % [name, schl], n.get("color_ramp"), verlauf))
		if n is GPUParticles3D and (n as GPUParticles3D).process_material is ParticleProcessMaterial:
			var gp := n as GPUParticles3D
			gp.process_material = _kopie("%s|%s" % [name, schl], gp.process_material, func(r: Resource) -> void:
				var gt := (r as ParticleProcessMaterial).color_ramp as GradientTexture1D
				if gt != null and gt.gradient != null:
					gt = gt.duplicate() as GradientTexture1D
					gt.gradient = gt.gradient.duplicate() as Gradient
					verlauf.call(gt.gradient)
					(r as ParticleProcessMaterial).color_ramp = gt)
		if n is GeometryInstance3D and (n as GeometryInstance3D).material_override is ShaderMaterial:
			var gi := n as GeometryInstance3D
			gi.material_override = _kopie("%s|%s" % [name, schl], gi.material_override, func(r: Resource) -> void:
				var sm := r as ShaderMaterial
				for kv: Array in [["core_color", f[0]], ["color", f[1]]]:
					if sm.get_shader_parameter(kv[0]) is Color:
						sm.set_shader_parameter(kv[0], kv[1])
				for k: String in T.get("schader", {}):
					sm.set_shader_parameter(k, T["schader"][k]))


## K1-139: ein zusammenhängendes Rauchband hinter dem Geschoss, nach dem Band „vorlage“ des Pakets gebaut (Mündung und Einschlag haben
## keins und bleiben ohne); es liegt unter dem Leuchten, damit es nichts verdeckt
static func _rauchspur(fx: Node, R: Dictionary) -> void:
	var alt := fx.get_node_or_null(String(R["vorlage"])) as MeshInstance3D
	if alt == null or not ResourceLoader.exists(String(R["schader_pfad"])):
		return
	var b := alt.duplicate() as MeshInstance3D
	b.name = "Rauchspur"
	b.set("width", float(R["breite_m"]))
	b.set("lifetime", float(R["dauer_s"]))
	b.set("max_points", int(R["punkte"]))
	var bv: Array = R["breite_verlauf"]     # vom Kopf zum Ende, gleichmäßig verteilte Stützen
	var kurve := Curve.new()
	for i in bv.size():
		kurve.add_point(Vector2(float(i) / (bv.size() - 1), float(bv[i])))
	b.set("width_curve", kurve)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(R["stellen"])
	g.colors = PackedColorArray((R["farben"] as Array).map(func(a: Array) -> Color: return _farbe(a)))
	b.set("color_ramp", g)
	var m := alt.material_override.duplicate() as ShaderMaterial
	m.shader = load(String(R["schader_pfad"]))
	m.render_priority = int(R["rang"])
	for k: String in R["schader"]:
		m.set_shader_parameter(k, R["schader"][k])
	b.material_override = m
	fx.add_child(b)
	b.owner = fx


## hängt die Spur [name] (R3) an [an_knoten]: als Klinge zwischen [base] und [tip] (lokal), sonst als Band hinter dem Knoten;
## sie zeichnet ab [ab_s] für [dauer_s] und läuft dann aus. Die Spur selbst liegt in [welt] (Kampfort) und folgt dem Knoten über
## ein RemoteTransform3D: ihr Netz liegt in Weltlage und darf nicht in den Umriss der Figur oder ihrer Waffe zählen (Kamera,
## Lebensbalken, Abstände). null ohne Paket oder aus
static func spur(name: String, welt: Node3D, an_knoten: Node3D, ab_s: float, dauer_s: float, base := Vector3.INF, tip := Vector3.INF) -> Node3D:
	if name == "" or an_knoten == null or welt == null or not aktiv():
		return null
	var st: Variant = stil(name)
	if st == null:
		return null
	var tr: Variant = load(SPUR_SKRIPT).new()
	tr.style = st
	tr.emitting = false
	var e := eintrag(name)
	if "width_scale" in tr:
		tr.width_scale = float(e.get("breite", 1.0))
	if base != Vector3.INF and tip != Vector3.INF:
		tr.mode = 1     # Trail3D.Mode.BLADE
		tr.blade_base = base
		tr.blade_tip = tip
	welt.add_child(tr)
	tr.global_transform = an_knoten.global_transform
	var folge := RemoteTransform3D.new()
	folge.name = "Spur623"
	an_knoten.add_child(folge)
	folge.remote_path = folge.get_path_to(tr)
	gezeigt[name] = int(gezeigt.get(name, 0)) + 1
	var baum := an_knoten.get_tree()
	var w: WeakRef = weakref(tr)
	var wf: WeakRef = weakref(folge)
	baum.create_timer(maxf(ab_s, 0.0)).timeout.connect(func() -> void:
		if w.get_ref() != null:
			w.get_ref().clear()
			w.get_ref().emitting = true)
	baum.create_timer(maxf(ab_s, 0.0) + dauer_s).timeout.connect(func() -> void:
		if w.get_ref() != null:
			w.get_ref().emitting = false
		if wf.get_ref() != null:
			wf.get_ref().queue_free())
	baum.create_timer(maxf(ab_s, 0.0) + dauer_s + 1.5).timeout.connect(func() -> void: if w.get_ref() != null: w.get_ref().queue_free())
	return tr


## Klinge der Waffe [waffe] (lokal): vom Griff zur Spitze längs der längsten Achse ihrer Netze, die Spitze am weitesten vom
## Ursprung (der Griff sitzt am Ursprung der Waffe); [] ohne Netz
static func klinge(waffe: Node3D) -> Array:
	var box := AABB()
	var erst := true
	var inv := waffe.global_transform.affine_inverse()
	var netze := waffe.find_children("*", "MeshInstance3D", true, false)
	if waffe is MeshInstance3D:     # Graks Axt ist selbst das Netz (K1-024)
		netze.append(waffe)
	for m in netze:
		if (m as MeshInstance3D).top_level:     # eine Spur von vorhin
			continue
		var bb: AABB = (m as MeshInstance3D).get_aabb()
		for i in 8:
			var q: Vector3 = inv * ((m as MeshInstance3D).global_transform * bb.get_endpoint(i))
			if erst:
				box = AABB(q, Vector3.ZERO)
				erst = false
			else:
				box = box.expand(q)
	if erst:
		return []
	var ax := box.get_longest_axis_index()
	var lo := box.position[ax]
	var hi := box.end[ax]
	var mitte := box.get_center()
	var a := mitte
	var b := mitte
	# die Spitze ist das Ende fern vom Griff (Ursprung); die Spur deckt die oberen zwei Drittel der Waffe
	var spitze := hi if absf(hi) >= absf(lo) else lo
	var griff := lo if spitze == hi else hi
	a[ax] = lerpf(griff, spitze, 0.35)
	b[ax] = spitze
	return [a, b]


## gedämpft nach der Tabelle: Lichter und Knoten weg, Farben Richtung ton, Leuchten herunter (je Ressource einmal, dann geteilt)
static func daempfe(name: String, fx: Node, e: Dictionary) -> void:
	# Ignaz 15.12.: Effekte des Combat Mega (R1) haben eigene Farben und Stärke statt Teilchen-Material (fx.effekte „kampf“)
	if "color_core" in fx and "intensity" in fx:
		var k: Dictionary = e.get("kampf", {})
		var fa: Array = k.get("farben", [])
		if fa.size() == 3:
			fx.color_core = Color(float(fa[0][0]), float(fa[0][1]), float(fa[0][2]))
			fx.color_main = Color(float(fa[1][0]), float(fa[1][1]), float(fa[1][2]))
			fx.color_edge = Color(float(fa[2][0]), float(fa[2][1]), float(fa[2][2]))
		fx.intensity = float(k.get("staerke", 1.0))
	# K1-137: die Punktlichter eines Pakets leuchten nur, wo der Eintrag sie will und die Grafikstufe die gekauften Effekte zeigt;
	# auf Niedrig fliegt das Geschoss ohne sie
	var lichter: bool = bool(e.get("lichter", true)) and Grafik.kits()
	var weg: Array = e.get("weg", [])
	for n in fx.find_children("*", "", true, false):
		if (n is Light3D and not lichter) or String(n.name) in weg:
			n.get_parent().remove_child(n)
			n.free()
	# 438a Teil 2 (Sokrates 13.12., 08:30: das Blut des Bisses „wie eine flache, glatte rote Fläche … nicht wie Spritzer“): je Teil des
	# Effekts (Name des Knotens) Zahl, Dauer, Tempo, Streuung, Größe der Teilchen und Maße des Vierecks aus den Daten (fx.effekte „teile“)
	var teile: Dictionary = e.get("teile", {})
	for p in fx.find_children("*", "GPUParticles3D", true, false):
		var T: Dictionary = teile.get(String(p.name), {})
		if T.is_empty():
			continue
		var gp := p as GPUParticles3D
		if T.has("anzahl"):
			gp.amount = int(T["anzahl"])
		if T.has("dauer_s"):
			gp.lifetime = float(T["dauer_s"])
		if T.has("ballung"):     # 1 = alle Teilchen im selben Augenblick, kleiner = über die Dauer gestaffelt
			gp.explosiveness = float(T["ballung"])
		if T.has("masse") and gp.draw_pass_1 is QuadMesh:
			gp.draw_pass_1 = _kopie(name + "|netz", gp.draw_pass_1, func(r: Resource) -> void:
				(r as QuadMesh).size = Vector2(float(T["masse"][0]), float(T["masse"][1])))
		if gp.process_material is ParticleProcessMaterial:
			gp.process_material = _kopie(name + "|teil", gp.process_material, func(r: Resource) -> void:
				var pm := r as ParticleProcessMaterial
				if T.has("tempo"):
					pm.initial_velocity_min = float(T["tempo"][0])
					pm.initial_velocity_max = float(T["tempo"][1])
				if T.has("streuung_grad"):
					pm.spread = float(T["streuung_grad"])
				if T.has("groesse"):
					pm.scale_min = float(T["groesse"][0])
					pm.scale_max = float(T["groesse"][1])
				if T.has("kugel_m"):     # die Teilchen beginnen in einer Kugel dieses Halbmessers statt in einem Punkt
					pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
					pm.emission_sphere_radius = float(T["kugel_m"])
				if T.has("fall"):
					pm.gravity = Vector3(0.0, -float(T["fall"]), 0.0))
	# (5a, Sokrates 14.12., 15:45: Staub „weich, dunkel, kein flaches Scheibchen“): Werte der Teilchen-Schader (Deckung alpha_scale,
	# Weichheit softness, Kante erosion_edge …) aus den Daten (fx.effekte „schader“), für jeden Teil des Effekts
	var sch: Dictionary = e.get("schader", {})
	if not sch.is_empty():
		for p in fx.find_children("*", "GPUParticles3D", true, false):
			var gp := p as GPUParticles3D
			if gp.material_override is ShaderMaterial:
				gp.material_override = _kopie(name + "|schader", gp.material_override, func(r: Resource) -> void:
					for k: String in sch:
						(r as ShaderMaterial).set_shader_parameter(k, sch[k]))
	var glanz := float(e.get("glanz", 1.0))
	var grau := float(e.get("grau", 0.0))
	var hell := float(e.get("hell", 1.0))
	if glanz == 1.0 and grau == 0.0 and hell == 1.0:
		return
	var t: Array = e.get("ton", [0.6, 0.55, 0.48])
	var ton := Color(float(t[0]), float(t[1]), float(t[2]))
	for p in fx.find_children("*", "GPUParticles3D", true, false):
		var gp := p as GPUParticles3D
		if gp.process_material is ParticleProcessMaterial:
			gp.process_material = _kopie(name, gp.process_material, func(r: Resource) -> void:
				var pm := r as ParticleProcessMaterial
				pm.color = _ton(pm.color, ton, grau, hell)
				if pm.color_ramp is GradientTexture1D and (pm.color_ramp as GradientTexture1D).gradient != null:
					var gt := (pm.color_ramp as GradientTexture1D).duplicate() as GradientTexture1D
					var g := gt.gradient.duplicate() as Gradient
					for i in g.get_point_count():
						g.set_color(i, _ton(g.get_color(i), ton, grau, hell))
					gt.gradient = g
					pm.color_ramp = gt)
		if gp.material_override != null:
			gp.material_override = _kopie(name, gp.material_override, func(r: Resource) -> void: _mat_daempfen(r, ton, grau, hell, glanz))


static func _kopie(name: String, r: Resource, aendern: Callable) -> Resource:
	var key := "%s|%d" % [name, r.get_instance_id()]
	if not _gedaempft.has(key):
		var k := r.duplicate()
		aendern.call(k)
		_gedaempft[key] = k
	return _gedaempft[key]


static func _mat_daempfen(m: Resource, ton: Color, grau: float, hell: float, glanz: float) -> void:
	if m is ShaderMaterial:
		var sm := m as ShaderMaterial
		var en: Variant = sm.get_shader_parameter("emission_energy")
		if en != null:
			sm.set_shader_parameter("emission_energy", float(en) * glanz)
		for nm: String in ["color", "core_color", "edge_color", "glint_color"]:
			var c: Variant = sm.get_shader_parameter(nm)
			if c is Color:
				sm.set_shader_parameter(nm, _ton(c, ton, grau, hell))
	elif m is StandardMaterial3D:
		var st := m as StandardMaterial3D
		st.albedo_color = _ton(st.albedo_color, ton, grau, hell)
		st.emission_energy_multiplier *= glanz


## Farbe [c] um [grau] Richtung [ton] (bei gleicher Helligkeit), mal [hell]; Deckung bleibt
static func _ton(c: Color, ton: Color, grau: float, hell: float) -> Color:
	var l := c.r * 0.299 + c.g * 0.587 + c.b * 0.114
	var tl := maxf(ton.r * 0.299 + ton.g * 0.587 + ton.b * 0.114, 0.001)
	var z := Color(ton.r * l / tl, ton.g * l / tl, ton.b * l / tl)
	var m := c.lerp(z, grau)
	return Color(m.r * hell, m.g * hell, m.b * hell, c.a)
