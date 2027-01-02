extends SceneTree
# K1-033: Gürteltasche und Trinkflasche am Helden (skripte/guertel.gd, figuren/guertel/guertel.bin).
# Teil A (immer, auch ohne Kaufmodelle): an einem Kasten mit Becken und Schenkeln liegen beide Teile an (weder darin noch davor), rechts die
#   Tasche, links die Flasche; mit Dolch in der Nebenhand ohne Flasche, ohne Kennzeichen „guertel“ nichts, zweimal gerufen nur einmal da.
# Teil B (mit Kaufmodellen; ohne nur bei KERNTEST=1 übersprungen): fünf Trachten am Menschen, dazu Zwerg, Orkblütiger, Hügelvolk und
#   zwei Frauen: beide Teile liegen an der Kleidung an und stecken nicht darin; in den Ruhen, im Gehen und Schleichen geht keine Hand hindurch.
# Teil C (mit Kaufmodellen): auf der Karte (HeldFigur.wahl) und im Kampf trägt der Held beides einmal, auch nach Waffen- und Rüstungswechsel,
#   Ziehen, Sturz und Tod; Dolch links: ohne Flasche; Söldner und Dorfleute nichts; die Teile färben sich mit der Figur (mats).
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/guertel_k1_033.gd -> „GUERTEL_K1_033 0 Fehler“
const FIGUREN := [["Wachsoldat", "HUMAN", "m"], ["Jägerkind", "HUMAN", "m"], ["Schmiedelehrling", "HUMAN", "m"], ["Klosterschüler", "HUMAN", "m"],
	["Zauberlehrling", "HUMAN", "m"], ["Wachsoldat", "DWARF", "m"], ["Schmiedelehrling", "HALF_ORC", "m"], ["Wachsoldat", "HALFLING", "m"], ["Jägerkind", "HUMAN", "w"], ["Jägerkind", "DWARF", "w"],
	["Klosterschüler", "DWARF", "m"], ["Jägerkind", "HALFLING", "m"], ["Klosterschüler", "HALFLING", "m"]]   # die knappsten von 60 (fünf Völker, Mann und Frau, sechs Herkünfte; 02.01.)
const Aufruf = preload("res://kampf/aufruf.gd")
const LUFT := 0.012    # m, so weit darf die nächste Stelle des Teils höchstens von der Kleidung weg sein
const HAND := 0.01     # m, so weit bleibt jeder Hand- und Fingerknochen im Stehen und Gehen vom Kasten um das Teil weg (halbe Fingerdicke)
var falsch := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	falsch += 1
	print("FEHLER ", was)

func _teile(sk: Skeleton3D) -> Dictionary:
	var aus := {}
	var ort := sk.get_node_or_null(Guertel.KNOTEN)
	if ort:
		for x in ort.get_children(): aus[String(x.name)] = x
	return aus

func _ecken(x: MeshInstance3D) -> PackedVector3Array: return x.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]

func _mitte(x: MeshInstance3D) -> Vector3: return x.mesh.get_aabb().get_center()

## Kasten 30 x 50 x 20 cm um das Becken, mit Haut
func _kasten() -> Node3D:
	var m := Node3D.new()
	var sk := Skeleton3D.new()
	m.add_child(sk)
	for n in ["pelvis", "thigh_l", "thigh_r"]: sk.add_bone(n)
	sk.set_bone_rest(0, Transform3D(Basis.IDENTITY, Vector3(0, 0.95, 0)))
	for i in [1, 2]:
		sk.set_bone_parent(i, 0)
		sk.set_bone_rest(i, Transform3D(Basis.IDENTITY, Vector3(0.1 if i == 1 else -0.1, -0.05, 0)))
	sk.reset_bone_poses()
	var q := BoxMesh.new()
	q.size = Vector3(0.3, 0.5, 0.2)
	var arr := q.get_mesh_arrays()
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var bo := PackedInt32Array(); var we := PackedFloat32Array()
	for i in vs.size():
		vs[i] += Vector3(0, 0.95, 0)
		bo.append_array([0, 0, 0, 0]); we.append_array([1.0, 0.0, 0.0, 0.0])
	arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_BONES] = bo; arr[Mesh.ARRAY_WEIGHTS] = we
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var x := MeshInstance3D.new()
	x.mesh = me
	x.skin = Skin.new()
	x.skin.add_bind(0, sk.get_bone_global_rest(0).affine_inverse())
	sk.add_child(x)
	return m

func teil_a() -> void:
	pruefe(FileAccess.file_exists(Guertel.DATEI), "guertel.bin fehlt")
	var m := _kasten()
	root.add_child(m)
	var sk := m.get_child(0) as Skeleton3D
	Guertel.an(m, sk, {})
	pruefe(_teile(sk).is_empty(), "ohne Kennzeichen (Söldner, Dorfleute) darf nichts am Gürtel hängen")
	for i in 2:
		Guertel.an(m, sk, {"guertel": true, "ausruestung": {"MAIN_HAND": {"base": "dagger"}}})
		await process_frame
	var t := _teile(sk)
	pruefe(t.size() == 2 and t.has("Tasche") and t.has("Flasche"), "Tasche und Flasche erwartet, da: %s" % [t.keys()])
	pruefe(sk.find_children(Guertel.KNOTEN + "*", "", false, false).size() == 1, "zweimal gerufen: nur ein Gürtel")
	for n: String in t:
		var nah := INF
		for v in _ecken(t[n]):
			var d := (v - Vector3(0, 0.95, 0)).abs() - Vector3(0.15, 0.25, 0.1)   # Abstand zum Kasten, innen negativ
			nah = minf(nah, d.max(Vector3.ZERO).length() + minf(maxf(d.x, maxf(d.y, d.z)), 0.0))
		pruefe(nah > -0.02 and nah < LUFT, "%s am Kasten: nächste Stelle %.1f cm" % [n, nah * 100.0])
		pruefe((_mitte(t[n]).x > 0.0) == (n == "Flasche") and _mitte(t[n]).z > 0.0, "%s auf der falschen Seite: %s" % [n, _mitte(t[n])])
	Guertel.an(m, sk, {"guertel": true, "kleid": {"OFF_HAND": {"base": "dagger"}}})
	await process_frame
	pruefe(_teile(sk).keys() == ["Tasche"], "mit Dolch links nur die Tasche, da: %s" % [_teile(sk).keys()])
	Guertel.an(m, sk, {"guertel": true, "ausruestung": {"OFF_HAND": {"base": "round_shield"}}})
	pruefe(_teile(sk).size() == 2, "mit Schild bleiben beide Teile")
	m.free()

func teil_b() -> void:
	for f: Array in FIGUREN:
		var b := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(f[1])), f[0])
		b.ausstatten()
		b.ausruestung.erase("OFF_HAND")
		var w := {"herkunft": f[0], "volk": f[1], "aussehen": HeldFigur.vorgabe(f[0], f[2], f[1]), "ausruestung": b.ausruestung, "guertel": true}
		var m := HeldFigur.baue(w, [])
		pruefe(m != null, "keine Figur: %s" % [f])
		if m == null: continue
		root.add_child(m)
		var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		Guertel.an(m, sk, {})
		var hoch := sk.get_bone_global_rest(sk.find_bone("pelvis")).origin.y
		var haut := Guertel._haut(m, sk, Vector2(hoch - 0.15, hoch + 0.2))
		Guertel.an(m, sk, w)
		var t := _teile(sk)
		var soll := ["Flasche"] if f[0] == "Zauberlehrling" else ["Tasche", "Flasche"]   # die Magierrobe hat ihr eigenes Täschchen
		pruefe(t.keys() == soll, "%s: %s erwartet, da %s" % [f, soll, t.keys()])
		for n: String in t:
			var nah := INF
			for v in _ecken(t[n]):
				for i in range(0, haut.size(), 3): nah = minf(nah, v.distance_to(Geometry3D.get_closest_point_to_segment(v, haut[i], haut[i + 1])))
			pruefe(nah < LUFT, "%s: %s schwebt %.1f cm vor der Kleidung" % [f, n, nah * 100.0])
			# Strahl von außen zur Mitte des Teils: davor darf keine Kleidung liegen
			var mi := _mitte(t[n])
			var becken := sk.get_bone_global_rest(sk.find_bone("pelvis")).origin
			var hinaus := Vector3(mi.x - becken.x, 0, mi.z - becken.z).normalized()
			for i in range(0, haut.size(), 3):
				if Geometry3D.ray_intersects_triangle(mi, hinaus, haut[i], haut[i + 1], haut[i + 2]) != null:
					pruefe(false, "%s: %s steckt in der Kleidung" % [f, n])
					break
		var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
		var gang := String(m.get_meta("gang", ""))
		Gebiet.umsehen_an(ap)
		Gebiet.ruhe_bewegungen_an(ap, [Gebiet.GEWICHT])
		for bew: String in Gebiet.RUHE_HELD + ["Gehen" + ("_" + gang if gang != "" else ""), HeldFigur.SCHLEICH_GANG, Held.SCHLEICH_STAND[0]]:
			if not ap.has_animation(bew):
				pruefe(false, "%s: Bewegung %s fehlt" % [f, bew])
				continue
			ap.play(bew)
			ap.speed_scale = 0.0   # gemessen wird genau das gesuchte Bild, unabhängig vom Takt
			var nah := INF
			for i in 12:
				ap.seek(ap.get_animation(bew).length * i / 12.0, true)
				await process_frame
				await process_frame
				for n: String in t:
					var arr: Array = (t[n] as MeshInstance3D).mesh.surface_get_arrays(0)
					var lage := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)   # Mittel der beiden Knochen, wie die Haut
					for j in 2:
						var k: int = arr[Mesh.ARRAY_BONES][j]
						var g := sk.get_bone_global_pose(k) * sk.get_bone_global_rest(k).affine_inverse()
						var a := float(arr[Mesh.ARRAY_WEIGHTS][j])
						lage = Transform3D(Basis(lage.basis.x + g.basis.x * a, lage.basis.y + g.basis.y * a, lage.basis.z + g.basis.z * a), lage.origin + g.origin * a)
					# Kasten in den Achsen des Teils: es ist um „vorn“ Grad um die Hüfte gedreht
					var gerade := Basis(Vector3.UP, (1.0 if n == "Flasche" else -1.0) * deg_to_rad(Guertel.vorn(Guertel._vorlage.find_child(n, true, false).get_meta("extras"), m)))
					var eck := Transform3D(gerade, Vector3.ZERO) * _ecken(t[n])
					var kasten := AABB(eck[0], Vector3.ZERO)
					for v in eck: kasten = kasten.expand(v)
					for k in sk.get_bone_count():
						var bn := sk.get_bone_name(k)
						if not Guertel.ARM.any(func(s: String) -> bool: return s != "arm" and bn.contains(s)): continue
						var p := gerade * (lage.affine_inverse() * sk.get_bone_global_pose(k).origin)
						nah = minf(nah, p.distance_to(p.clamp(kasten.position, kasten.end)))
			print("GUERTEL %s %s %s %s: nächster Handknochen %.1f cm vor einem Teil" % [f[0], f[1], f[2], bew, nah * 100.0])
			pruefe(nah > HAND, "%s %s: eine Hand geht durch ein Teil (%.1f cm)" % [f, bew, nah * 100.0])
		m.free()

func _stueck(b: String) -> Dictionary: return {"uid": 9100, "base": b, "rarity": "COMMON", "ilvl": 1, "rolls": []}

func _einmal(m: Node, soll: Array, wo: String) -> void:
	var da := m.find_children(Guertel.KNOTEN + "*", "", true, false).filter(func(x: Node) -> bool: return not x.is_queued_for_deletion())
	var t: Array = da[0].get_children().map(func(x: Node) -> String: return String(x.name)) if da.size() == 1 else []
	pruefe(da.size() == (1 if soll.size() > 0 else 0) and t == soll, "%s: %s erwartet, da %d mal %s" % [wo, soll, da.size(), t])

func teil_c() -> void:
	var beide := ["Tasche", "Flasche"]
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
	var held := Held.new(Karte.lade("village"))
	root.add_child(held)
	for s: Array in [["longsword", "round_shield", "", beide], ["longsword", "dagger", "", ["Tasche"]], ["shortbow", "", "robe", ["Flasche"]], ["greatsword", "", "chain_shirt", beide]]:
		h.ausruestung["MAIN_HAND"] = _stueck(s[0])
		h.ausruestung.erase("OFF_HAND")
		if s[1] != "": h.ausruestung["OFF_HAND"] = _stueck(s[1])
		if s[2] != "": h.ausruestung["CHEST"] = _stueck(s[2])
		held.neu_figur(HeldFigur.wahl(h, null))
		_einmal(held.modell, s[3], "Karte %s" % [s])
		var x := held.modell.find_child("Flasche", true, false) as MeshInstance3D
		if x: pruefe(held.mats.has(x.get_active_material(0)), "Karte: die Flasche färbt sich nicht mit der Figur")
	held.free()
	var p := HeldFigur.person("garrick", [])
	if p:
		_einmal(p, [], "Garrick")
		p.free()
	for dolch in [false, true]:
		var a := Aufruf.new()
		root.add_child(a)
		var b: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
		b.zweite = _stueck("shortbow")
		if dolch: b.ausruestung["OFF_HAND"] = _stueck("dagger")
		var lage := {"eroeffnung": "HERO_FIRST", "blende": false, "kampfort": "wald:lichtung", "aussehen": {"geschlecht": "m"}}
		pruefe(a.starte("GOBLINS", b, b, "wald", "tag", 0, -1, -1, 1, Callable(), lage), "Probekampf startete nicht")
		if a.kampf == null: continue
		for i in 20: await process_frame
		var fig: Variant = a.kampf.figures["hero"]
		var soll: Array = ["Tasche"] if dolch else beide
		_einmal(fig, soll, "Kampf")
		for f: Variant in a.kampf.figures.values():
			if f != fig: _einmal(f, [], "Kampf %s" % f.fighter.id)
		var z: bool = fig.gezogen
		for an: bool in [not z, z]:
			fig.waffe_ziehen(an)
			await process_frame
			_einmal(fig, soll, "Kampf, Waffe gezogen=%s" % an)
		fig.hurt(0, false, true)
		for i in 30: await process_frame
		_einmal(fig, soll, "Kampf, Treffer")
		fig.die()
		for i in 60: await process_frame
		_einmal(fig, soll, "Kampf, Tod")
		a.queue_free()
		await process_frame

func _lauf() -> void:
	await teil_a()
	if HeldFigur.da():
		await teil_b()
		await teil_c()
	elif OS.get_environment("KERNTEST") == "1":
		print("GUERTEL_K1_033 Teil B übersprungen (KERNTEST=1, ohne Kaufmodelle)")
	else:
		pruefe(false, "Kaufmodelle fehlen (nur bei KERNTEST=1 überspringbar)")
	print("GUERTEL_K1_033 %d Fehler" % falsch)
	quit(1 if falsch > 0 else 0)
