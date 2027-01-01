class_name Umhang
## Rücken-Umhang des Helden (Chef 19.12.: „Den Umhang werden wir definitiv … vor Veröffentlichung auf jeden Fall nehmen.“; Vorarbeit
## Gemini 552, Einbau Bello 28.12.). Ersetzt den alten Umhang der Tracht (Kleid_CLOAK, Schrankteil UMHANG: lag über Armen und Beinen
## und stach durch, PROJEKTPLAN „Umhang“): ein Tuch nur am Rücken, oben fest am Brustwirbel (spine_03), darunter drei Knochenketten
## cape_{l,m,r}_01..04, die ein SpringBoneSimulator3D schwingen lässt (Gehen, Rennen, Halt, Hieb, Sturz; Welt und Kampf, beide über
## HeldFigur.baue). Netze je Tracht des Helden: figuren/umhang_<Tracht>.bin (tools/blender348/v3/umhang_552.py, Eigenbau), Maße und alle
## Zahlen: daten/umhang.json. Ohne Umhang im Platz CLOAK wird nichts davon angelegt.

const DATEN := "res://daten/umhang.json"
const NETZE := ["Cape_Ruecken", "Cape_Kragen", "Cape_Spange_L", "Cape_Spange_R"]
const KETTEN := ["l", "m", "r"]
static var _daten: Dictionary = {}
static var _szenen := {}   # Pfad -> Node3D (einmal je Spielstart gelesen, bleibt außerhalb des Baums)
static var _farben := {}   # "r,g,b" -> ImageTexture


static func daten() -> Dictionary:
	if _daten.is_empty() and FileAccess.file_exists(DATEN):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEN))
		if j is Dictionary: _daten = j
	return _daten


## Netz je Tracht des Helden (held-klassen.json trachten.<modell>): Robe, Kapuze und Kutte tragen anders auf als das Kettenhemd
## [schnitt]: Schnitt aus daten/umhang.json „schnitte“ (K1-031; gleiche Knochenketten, gleiche Maße); leer: der heutige Umhang
static func datei(modell: String, schnitt := "") -> String:
	return "res://figuren/umhang_%s%s.bin" % [schnitt + "_" if schnitt != "" else "", modell]


## Tests und Filme: dieser Schnitt für jeden Umhang, auch wenn der Gegenstand keinen nennt; im Spiel nie gesetzt
static var schnitt_probe := ""

## Schnitt und Stoff, die der Gegenstand [base] nennt (Katalog: cape_schnitt, cape_textur; Einzelstücke sonst über ihre Grundform):
## [Schnitt, Bild]. Ohne Angabe oder mit unbekanntem Schnitt ["", ""]: der heutige Umhang mit dem Bild aus „stoff“
static func wahl(base: String) -> Array:
	var e := Katalog.eintrag(base)
	e = Katalog.eintrag(String(e.get("grundform", ""))).merged(e, true)
	var s := schnitt_probe if schnitt_probe != "" else String(e.get("cape_schnitt", ""))
	var sch: Dictionary = daten().get("schnitte", {})
	if not sch.has(s): s = ""
	var bild := String(e.get("cape_textur", ""))
	return [s, bild if bild != "" else String((sch.get(s, {}) as Dictionary).get("bild", ""))]


## Tests des alten Wegs (Umhangteil der Tracht, Schrankteil UMHANG: gilt weiter für einen Körper ohne Rücken-Umhang) schalten den
## Rücken-Umhang hier ab (kleid_431, kleid_stufe2_431, umhang_1569); im Spiel nie gesetzt
static var aus_probe := false

## gibt es Netz und Maße für diesen Körper (sonst der alte Weg: Umhangteil der Tracht oder Schrankteil, kleide)
static func da(modell: String) -> bool:
	return not aus_probe and daten().get("masse", {}).has(modell) and FileAccess.file_exists(datei(modell))


## trägt die Figur den Umhang (an() hat ihn angelegt)
static func traegt(sk: Skeleton3D) -> bool:
	return sk != null and sk.has_node("CapeSpring")


## Umhang ans Skelett: Knochen, Netze, Fall (Ruhe) und Schwingen. Nach Haltung und KopfHeben, vor Gebiet.male (die Netze werden wie
## die Figur gezeichnet, danach faerbe). false: Datei oder Maße fehlen
static func an(m: Node3D, sk: Skeleton3D, modell: String, schnitt := "") -> bool:
	if sk == null or not da(modell) or sk.find_bone("spine_03") < 0: return false
	var p := datei(modell, schnitt)
	if not _szenen.has(p): _szenen[p] = Gebiet.lade_glb(p)
	var sz: Node3D = _szenen[p]
	var csk := Gebiet.finde(sz, "Skeleton3D") as Skeleton3D if sz else null
	if csk == null: return false
	for b in csk.get_bone_count():   # die Datei bringt nur spine_03 (Wurzel) und cape_*
		var bn := csk.get_bone_name(b)
		if sk.find_bone(bn) >= 0 or csk.get_bone_parent(b) < 0: continue
		var v := sk.find_bone(csk.get_bone_name(csk.get_bone_parent(b)))
		if v < 0: return false
		var i := sk.add_bone(bn)
		sk.set_bone_parent(i, v)
		sk.set_bone_rest(i, csk.get_bone_rest(b))
		sk.reset_bone_pose(i)
	for n in NETZE:
		var q := sz.find_child(String(n), true, false) as MeshInstance3D
		if q == null or q.skin == null: continue
		var skin := Skin.new()
		for i in q.skin.get_bind_count():
			var bn := String(q.skin.get_bind_name(i))
			if bn == "": bn = csk.get_bone_name(q.skin.get_bind_bone(i))
			skin.add_named_bind(bn, q.skin.get_bind_pose(i))
		var mi := MeshInstance3D.new()
		mi.name = String(n)
		mi.mesh = q.mesh
		mi.skin = skin
		sk.add_child(mi)
		mi.skeleton = NodePath("..")
		if schnitt != "" and n == "Cape_Ruecken": mi.set_meta("sitz", _heutiges(modell))
	var ma: Dictionary = daten()["masse"][modell]
	var fall := Fall.new()
	fall.name = "CapeDrape"
	fall.werte = daten().get("fall", {})
	fall.hieb = (daten().get("feder", {}) as Dictionary).get("hieb", {})
	fall.steife = float((daten().get("feder", {}) as Dictionary).get("steife", 1.0))
	fall.schwere = float((daten().get("feder", {}) as Dictionary).get("schwere", 0.0))
	fall.gs = float(ma.get("gs", 1.0))
	# ein Schnitt, der länger ist als der heutige Umhang, reicht unter die Ketten hinaus: um so viel weicht er der Ferse früher aus
	fall.ueberhang = maxf(0.0, float((daten().get("schnitte", {}).get(schnitt, {}) as Dictionary).get("lang", 1.0)) - 1.0) * (float(ma.get("z_top", 0.0)) - float(ma.get("z_bottom", 0.0)))
	fall.radius = float((daten().get("feder", {}) as Dictionary).get("radius", 0.01)) * float(ma.get("gs", 1.0))
	sk.add_child(fall)
	sk.add_child(_feder(sk, ma, daten().get("feder", {})))
	# die Bewegung soll fertig sein, bevor das Tuch rechnet: was später ans Skelett kommt (Tragen, Abwehr, Kampf), steht davor
	sk.child_entered_tree.connect(func(_c: Node) -> void: _ans_ende.call_deferred(sk))
	return true


static func _ans_ende(sk: Skeleton3D) -> void:
	if not is_instance_valid(sk): return
	for n in ["CapeDrape", "CapeSpring"]:
		var c := sk.get_node_or_null(n)
		if c: sk.move_child(c, -1)


## Schwingen: drei Ketten cape_*_02..04 (01 hängt fest am Brustwirbel), Kapseln an Becken, Rumpf, Beinen und Oberarmen, Sperrebene
## hinter dem Becken (das Tuch kippt nie nach vorn über den Bauch) und über dem Boden. Größen nach dem Körper (masse), Faktoren f
static func _feder(sk: Skeleton3D, ma: Dictionary, f: Dictionary) -> SpringBoneSimulator3D:
	var ts := float(ma.get("torso_s", 1.0))
	var ws := float(ma.get("w_s", 1.0))
	var gs := float(ma.get("gs", 1.0))
	var bz: Dictionary = f.get("bezug", {})
	var tief_s := maxf(ws, float(ma.get("max_hip_d", 0.0)) / float(bz.get("max_hip_d", 1.0)))
	var mass := {"tief": tief_s, "breit": ws, "rumpf": maxf(ws, tief_s * float(f.get("rumpf_tief", 1.0)))}
	var sp := SpringBoneSimulator3D.new()
	sp.name = "CapeSpring"
	for k: Array in f.get("kapseln", []):   # [Knochen, Radius, Maß des Radius, Höhe, Versatz y, Versatz x in Hüftbreiten]
		if sk.find_bone(String(k[0])) < 0: continue
		var c := SpringBoneCollisionCapsule3D.new()
		c.bone_name = String(k[0])
		c.radius = float(k[1]) * float(mass[String(k[2])])
		c.height = float(k[3]) * ts
		c.position_offset = Vector3(float(k[5]) * float(ma.get("hip_half_w", 0.0)), float(k[4]) * ts, 0.0)
		sp.add_child(c)
	var be := sk.find_bone("pelvis")
	if be >= 0:
		var r := sk.get_bone_global_rest(be)
		var eb := ebene(sk, "pelvis", r, Vector3(0, r.origin.y, -float(ma.get("max_hip_d", 0.0)) + float(f.get("becken_ebene", 0.0)) * gs), Vector3.FORWARD)
		eb.name = "BeckenPlane"
		eb.set_meta("lage", eb.position_offset)
		sp.add_child(eb)
		# Robe (Lösung 5b von Gemini, Bello 28.12.): der Glockensaum stellt im Stand weiter nach hinten aus als die Hüfte. Zweite
		# Sperrfläche nur für Körper mit gemessener Rocktiefe (masse.rock_d, tools/blender348/v3/umhang_rock.sh): hinter allen
		# Ecken des Rocks im Stand, schräg vom Becken hinunter zum Saum
		if ma.has("rock_d"):
			var rd: Array = ma["rock_d"]   # [Tiefe auf Beckenhöhe, Tiefe auf Saumhöhe]
			var n := Vector3(0, float(rd[1]) - float(rd[0]), float(ma.get("z_bottom", 0.0)) - r.origin.y).normalized()
			var er := ebene(sk, "pelvis", r, Vector3(0, r.origin.y, -float(rd[0])) + n * float((f.get("rock", {}) as Dictionary).get("luft", 0.0)) * gs, n)
			er.name = "RockPlane"
			er.set_meta("lage", [er.position_offset, er.rotation_offset, eb.position_offset, eb.rotation_offset])   # stehend, geduckt (Fall._beruhige)
			sp.add_child(er)
	var wu := sk.find_bone("root")
	if wu >= 0: sp.add_child(ebene(sk, "root", sk.get_bone_global_rest(wu), Vector3(0, float(f.get("boden", 0.0)), 0), Vector3.UP))
	sp.setting_count = KETTEN.size()
	for i in KETTEN.size():
		sp.set_root_bone_name(i, "cape_%s_02" % KETTEN[i])
		sp.set_end_bone_name(i, "cape_%s_04" % KETTEN[i])
		sp.set_extend_end_bone(i, true)
		sp.set_end_bone_length(i, float(ma.get("seg_len", 0.16)) * float(f.get("ende", 1.0)))
		sp.set_stiffness(i, float(f.get("steife", 1.0)))
		sp.set_drag(i, float(f.get("daempfung", 0.5)))
		sp.set_gravity(i, float(f.get("schwere", 0.0)) * gs)
		sp.set_gravity_direction(i, Vector3.DOWN)
		sp.set_radius(i, float(f.get("radius", 0.01)) * gs)
		sp.set_enable_all_child_collisions(i, true)
	return sp


## Lagen der Knochen (HeldFigur.haltung_lagen, Raum des Skeletts) mit dem Fall des Tuchs: dort hängt es steif am Brustwirbel, im Bild
## fällt es (Fall). Der Rückenschild wird an das Tuch gelegt, wie der Spieler es sieht
## [anlage]: Grad, um die sich das oberste Glied unter dem Schild an den Rücken legt (schild_werte)
static func fall_lagen(sk: Skeleton3D, lagen: Array, anlage := 0.0) -> void:
	var b3 := sk.find_bone("spine_03")
	if b3 < 0 or lagen.size() != sk.get_bone_count(): return
	var d := Fall.grad((lagen[b3] as Transform3D).basis, sk.get_bone_global_rest(b3).basis, daten().get("fall", {}))
	for s in KETTEN:
		for i in range(1, 5):
			var b := sk.find_bone("cape_%s_0%d" % [s, i])
			if b < 0: break
			var l := sk.get_bone_rest(b)
			if i < 3: l.basis = Basis(l.basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, deg_to_rad(-anlage if i == 1 else d + anlage)))
			lagen[b] = (lagen[sk.get_bone_parent(b)] as Transform3D) * l


## Sperrebene am Knochen: durch [punkt], frei ist die Seite von [normal] (beides im Raum des Skeletts, Lage [lage] des Knochens)
static func ebene(sk: Skeleton3D, knochen: String, lage: Transform3D, punkt: Vector3, normal: Vector3) -> SpringBoneCollisionPlane3D:
	var e := SpringBoneCollisionPlane3D.new()
	e.bone_name = knochen
	var y := normal.normalized()
	var ref := Vector3.RIGHT if absf(y.dot(Vector3.RIGHT)) < 0.9 else Vector3.UP
	var z := ref.cross(y).normalized()
	var l := lage.affine_inverse() * Transform3D(Basis(y.cross(z).normalized(), y, z), punkt)   # die Ebene drückt nach ihrem +Y
	e.position_offset = l.origin
	e.rotation_offset = l.basis.get_rotation_quaternion()
	return e


## Werte des Rückenschilds auf dem Umhang (daten/umhang.json „schild“, darüber „schild.voelker“: das Volk, darüber die Tracht)
static func schild_werte(volk: String, tracht: String) -> Dictionary:
	var s: Dictionary = daten().get("schild", {})
	var v: Dictionary = s.get("voelker", {})
	return s.merged(v.get(volk, {}), true).merged(v.get(tracht, {}), true)


## Rückenschild auf dem Umhang (Bello 24.12., 14:17, nur mit Umhang; ohne bleibt der abgenommene Sitz): Knochen und Luft aus
## daten/umhang.json „schild“; dazu eine Sperrebene knapp vor dem Brett, damit das Tuch zwischen Rücken und Schild bleibt.
## [t]: Lage des Schilds, [anker]: Lage des Knochens, beide im Raum des Skeletts; [werte]: schild_werte
static func schild_ebene(sk: Skeleton3D, knochen: String, anker: Transform3D, t: Transform3D, werte := {}) -> void:
	var sp := sk.get_node_or_null("CapeSpring")
	if sp == null: return
	schild_weg(sk)
	var e := ebene(sk, knochen, anker, t * Vector3(0, 0, -float(daten().get("schild", {}).get("ebene_vor", 0.0))), -t.basis.z)
	e.name = "ShieldPlane"
	e.set_meta("lage", Transform3D(Basis(e.rotation_offset), e.position_offset))
	sp.add_child(e)
	var fall := sk.get_node_or_null("CapeDrape") as Fall
	if fall:
		fall.anlage = float(werte.get("anlage", 0.0))
		fall.anlage_geduckt = float(werte.get("anlage_geduckt", 1.0))


## Das Tuch des heutigen Umhangs: danach sitzt der Rückenschild bei jedem Schnitt (fuer_schild)
static func _heutiges(modell: String) -> Mesh:
	var p := datei(modell)
	if not _szenen.has(p): _szenen[p] = Gebiet.lade_glb(p)
	return (_szenen[p].find_child("Cape_Ruecken", true, false) as MeshInstance3D).mesh


## Solange der Rückenschild angelegt wird (HeldFigur.bewaffne, [an]), gilt für einen Schnitt das Tuch des heutigen Umhangs: unter
## einem kurzen Saum rutschte das Brett sonst an den Körper und drückte die Ketten, die für alle Schnitte dieselben sind
static func fuer_schild(sk: Skeleton3D, an_: bool) -> void:
	var t := sk.get_node_or_null("Cape_Ruecken") as MeshInstance3D
	if t == null or not t.has_meta("sitz") or an_ == t.has_meta("eigen"): return
	if an_:
		t.set_meta("eigen", t.mesh)
		t.mesh = t.get_meta("sitz")
	else:
		t.mesh = t.get_meta("eigen")
		t.remove_meta("eigen")


static func schild_weg(sk: Skeleton3D) -> void:
	var alt := sk.get_node_or_null("CapeSpring/ShieldPlane")
	if alt: alt.free()
	var fall := sk.get_node_or_null("CapeDrape") as Fall
	if fall == null or fall.anlage == 0.0: return
	fall.anlage = 0.0
	for s in KETTEN: sk.reset_bone_pose(sk.find_bone("cape_%s_01" % s))


## nach Gebiet.male: Wolle matt (nur Gold, Feuer, Magie glänzen), Kragen abgesetzt, Spangen dunkle Bronze (daten/umhang.json „stoff“)
## [stoff]: Bild des Schnitts oder Gegenstands (wahl); leer: das des heutigen Umhangs
static func faerbe(sk: Skeleton3D, stoff := "") -> void:
	var st: Dictionary = daten().get("stoff", {})
	for n in NETZE:
		var mi := sk.get_node_or_null(String(n)) as MeshInstance3D
		if mi == null: continue
		for i in mi.mesh.get_surface_count():
			var sm := mi.get_surface_override_material(i) as ShaderMaterial
			if sm == null: continue
			if String(n).begins_with("Cape_Spange"): sm.set_shader_parameter("tex", _farbe(st.get("spange", [1, 1, 1])))
			else: sm.set_shader_parameter("tex", Gebiet.bild(stoff if stoff != "" else String(st.get("bild", "weiss"))))
			if n == "Cape_Kragen":
				var k: Array = st.get("kragen", [1, 1, 1])
				sm.set_shader_parameter("toenung", Vector3(float(k[0]), float(k[1]), float(k[2])))


static func _farbe(c: Array) -> ImageTexture:
	var k := str(c)
	if not _farben.has(k):
		var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
		img.fill(Color(float(c[0]), float(c[1]), float(c[2])))
		_farben[k] = ImageTexture.create_from_image(img)
	return _farben[k]


## Fall in Ruhe: der Brustwirbel neigt sich im Stehen und Gehen vor; ohne Ausgleich stünde das Tuch als Bogen nach hinten ab. Das
## zweite Glied jeder Kette dreht um die Vorneigung zurück (bis „hoechstens“ Grad), solange der Rumpf aufrecht ist („aufrecht“ Grad
## von–bis: bei Sturz und tiefer Beuge nicht). Geduckt gilt ein eigener Ausgleich (fall.schleichen, siehe _ducke und _beruhige).
## Läuft vor CapeSpring, das von dieser Lage aus schwingt
class Fall extends SkeletonModifier3D:
	var werte: Dictionary = {}
	var hieb: Dictionary = {}      # feder.hieb: im Hieb folgt das Tuch dem Rücken
	var spieler: AnimationPlayer = null
	var halt := 0.0                # so weit ist die Feder gerade auf die Steife im Hieb gestellt (0: gar nicht)
	var steife := 0.0              # feder.steife
	var schwere := 0.0             # feder.schwere
	var gs := 1.0                  # masse.gs
	var radius := 0.0              # Radius der Tuchglieder (feder.radius mal Körpergröße)
	var _bild := -1
	var _name := ""
	var _im_hieb := false
	var ueberhang := 0.0           # so weit reicht der Schnitt unter die Ketten hinaus (m; der heutige Umhang: 0)
	var duck := 0.0                # so weit gilt gerade der Fall für das geduckte Schleichen (fall.schleichen; 0: gar nicht)
	var _geduckt := false
	var anlage := 0.0              # unter dem Rückenschild: so viele Grad liegt das oberste Glied näher am Rücken (schild.voelker)
	var anlage_geduckt := 1.0      # dieser Teil davon gilt geduckt (dort liegt das oberste Glied schon an, _ducke)
	func _process_modification() -> void:
		var sk := get_skeleton()
		if sk == null: return
		var b3 := sk.find_bone("spine_03")
		if b3 < 0: return
		_beruhige(sk)
		var d := grad(sk.get_bone_global_pose(b3).basis, sk.get_bone_global_rest(b3).basis, werte)
		var g := grad_geduckt(sk.get_bone_global_pose(b3).basis, sk.get_bone_global_rest(b3).basis, werte.get("schleichen", {})) if duck > 0.0 else 0.0
		var an := anlage * lerpf(1.0, anlage_geduckt, duck)
		for s: String in Umhang.KETTEN:
			var i := sk.find_bone("cape_%s_02" % s)
			if i < 0: continue
			var dreh := d
			if duck > 0.0:
				var a := _ducke(sk, i, an)
				dreh = lerpf(d, g - a, duck)
				if s == "m": _schild(sk, i, a * duck, anlage - an)
			elif anlage > 0.0: _lege_oben(sk, sk.get_bone_parent(i), -an)
			sk.set_bone_pose_rotation(i, sk.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, deg_to_rad(dreh + an)))   # an: das Tuch darunter fällt wie ohne Schild

	## Geduckt ist der Rücken rund: das oberste Glied hängt starr am Brustwirbel und stünde wie ein Brett über dem unteren Rücken. Es
	## dreht darum dorthin, wo sein Ende läge, wenn es mit dem Wirbel darunter ginge (fall.schleichen.ruecken), um „oben“ dieses Wegs.
	## [i]: das zweite Glied der Kette. Rückgabe: Grad, um die das oberste Glied (bei duck 1) schon zurückgedreht ist (negativ)
	func _ducke(sk: Skeleton3D, i: int, an: float) -> float:
		var sl: Dictionary = werte.get("schleichen", {})
		var o := sk.get_bone_parent(i)
		var w := sk.find_bone(String(sl.get("ruecken", "")))
		if w < 0: return 0.0
		var ziel := sk.get_bone_global_pose(w) * sk.get_bone_global_rest(w).affine_inverse() * sk.get_bone_global_rest(i).origin
		var hier := (sk.get_bone_global_pose(sk.get_bone_parent(o)) * sk.get_bone_rest(o)).affine_inverse() * ziel
		var a := clampf(rad_to_deg(atan2(hier.z, hier.y)) * float(sl.get("oben", 0.0)), -float(sl.get("oben_hoechstens", 0.0)), 0.0)
		_lege_oben(sk, o, a * duck - an)
		return a

	func _lege_oben(sk: Skeleton3D, o: int, grad_: float) -> void:
		sk.set_bone_pose_rotation(o, sk.get_bone_rest(o).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, deg_to_rad(grad_)))

	## Der Rückenschild geht geduckt mit dem obersten Glied mit (samt seiner Sperrebene), sonst schwebte er über dem anliegenden Tuch.
	## [i]: das zweite Glied der mittleren Kette, [a]: Grad; 0 stellt ihn genau zurück. [v]: Grad, um die das oberste Glied geduckt
	## weniger angelegt ist als im Stehen (anlage_geduckt); so weit gehen Schild und Ebene gleich zurück
	func _schild(sk: Skeleton3D, i: int, a: float, v := 0.0) -> void:
		var eb := sk.get_node_or_null("CapeSpring/ShieldPlane") as SpringBoneCollisionPlane3D
		var ba := sk.get_node_or_null("RueckenSchild")
		if eb == null or ba == null or ba.get_child_count() == 0: return
		var brett := ba.get_child(0) as Node3D
		if not brett.has_meta("lage"): brett.set_meta("lage", brett.transform)
		var o := sk.get_bone_rest(sk.get_bone_parent(i))
		var um := func(w: float) -> Transform3D: return o * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(w)), Vector3.ZERO) * o.affine_inverse() if w != 0.0 else Transform3D.IDENTITY
		brett.transform = um.call(a + v) * (brett.get_meta("lage") as Transform3D)
		# die Ebene dreht etwas weniger weit (schild_ebene): sonst drückte sie das Tuch in den Rücken
		var l: Transform3D = um.call(a * float((werte.get("schleichen", {}) as Dictionary).get("schild_ebene", 1.0)) + v) * (eb.get_meta("lage") as Transform3D)
		eb.position_offset = l.origin
		eb.rotation_offset = l.basis.get_rotation_quaternion()

	## Hieb (Bello 28.12.: „Beim Schwerthieb fliegt das Tuch … seitlich nach vorn über den Schwertarm“; Ziel: es „bleibt … hinter den
	## Schultern und schwingt nur sichtbar mit“). Im Hieb dreht der Brustwirbel in wenigen Bildern um eine Viertelwendung, das frei
	## schwingende Tuch bleibt dabei im Raum stehen und liegt dann vor der Schulter. Solange eine Bewegung aus feder.hieb.bewegungen
	## läuft (Namensteile; Stehen, Gehen und Rennen gehören nicht dazu, dort bleibt halt genau 0 und nichts wird angefasst), zieht
	## die Feder das Tuch stärker in seine Lage am Rücken (feder.hieb.steife statt feder.steife): es wird mitgeführt, schwingt um
	## den Rest weiter, alle Sperren gelten wie immer. Weil es dabei dichter am Körper bleibt, halten die Glieder mehr Abstand zu
	## den Sperren (feder.hieb.radius_mal). An der Drehung des Brustwirbels allein ist der Hieb nicht zu erkennen: im
	## Rennen dreht er so schnell und so weit wie im Hieb (tests/umhang_hieb_552.gd, Kopf)
	func _beruhige(sk: Skeleton3D) -> void:
		var sl: Dictionary = werte.get("schleichen", {})
		if hieb.is_empty() and sl.is_empty(): return
		var bild := Engine.get_process_frames()
		if bild == _bild: return   # das Gerüst rechnet in manchen Bildern mehrfach (Lagen für die Ebene), die Uhr läuft einmal je Bild
		_bild = bild
		if not is_instance_valid(spieler):   # der Kampf gibt der Figur einen eigenen Spieler: der nächste über dem Gerüst
			spieler = null
			var n := sk.get_parent()
			for i in int(hieb.get("spieler_stufen", 0)):
				if n == null or spieler != null: break
				spieler = Gebiet.finde(n, "AnimationPlayer") as AnimationPlayer
				n = n.get_parent()
		var nm := String(spieler.current_animation) if spieler else ""
		if nm != _name:
			_name = nm
			_im_hieb = (hieb.get("bewegungen", []) as Array).any(func(t: Variant) -> bool: return nm.contains(String(t)))
			_geduckt = (sl.get("bewegungen", []) as Array).any(func(t: Variant) -> bool: return nm.contains(String(t)))
		# Schleichen (Chef 30.12.: geduckt stand der Umhang „wie ein Brett“ ab): der Ausgleich oben endet bei „aufrecht“, der Brustwirbel
		# neigt sich geduckt aber um 62 bis 74 Grad. Nur solange eine Bewegung aus fall.schleichen.bewegungen läuft (geduckt gehen,
		# stehen, trinken), liegt das Tuch oben am Rücken an (_ducke), dreht nach grad_geduckt zurück und hängt an einer weicheren,
		# schwereren Feder; sonst bleibt duck genau 0 und nichts wird angefasst
		var neu_duck := move_toward(duck, 1.0 if _geduckt else 0.0, get_process_delta_time() / maxf(0.01, float(sl.get("an_s" if _geduckt else "aus_s", 0.1))))
		var neu := move_toward(halt, 1.0 if _im_hieb else 0.0, get_process_delta_time() / maxf(0.01, float(hieb.get("an_s" if _im_hieb else "aus_s", 0.1))))
		if neu == halt and neu_duck == duck: return
		halt = neu
		duck = neu_duck
		var sp := sk.get_node_or_null("CapeSpring") as SpringBoneSimulator3D
		if sp == null: return
		for i in sp.get_setting_count():
			sp.set_stiffness(i, lerpf(lerpf(steife, float(sl.get("steife", steife)), duck), float(hieb.get("steife", steife)), halt))
			sp.set_gravity(i, lerpf(schwere, float(sl.get("schwere", schwere)), duck) * gs)
			sp.set_radius(i, radius * lerpf(lerpf(1.0, float(sl.get("radius_mal", 1.0)), duck), float(hieb.get("radius_mal", 1.0)), halt))
		# der Rock einer Robe steht nur aufrecht als Glocke nach hinten; geduckt fällt er am Gesäß herab, dort gilt die Ebene am Becken.
		# Sie rückt geduckt etwas nach hinten (becken_luft): sonst stach die Gürteltasche des Jägerkinds durch das Tuch
		var er := sp.get_node_or_null("RockPlane") as SpringBoneCollisionPlane3D
		var eb := sp.get_node_or_null("BeckenPlane") as SpringBoneCollisionPlane3D
		if eb: eb.position_offset = (eb.get_meta("lage") as Vector3) + Basis(eb.rotation_offset).y * float(sl.get("becken_luft", 0.0)) * gs * duck
		if er:
			var l: Array = er.get_meta("lage")
			var u := duck * (1.0 - float(sl.get("rock", 1.0)))
			er.position_offset = (l[0] as Vector3).lerp(l[2], u)
			er.rotation_offset = (l[1] as Quaternion).slerp(l[3], u)
		_fersen(sp, float((sl.get("ferse", [0.0, 0.0]) as Array)[0]), (float((sl.get("ferse", [0.0, 0.0]) as Array)[1]) * gs + ueberhang) * duck)
		if duck <= 0.0: _schild(sk, sk.find_bone("cape_m_02"), 0.0)

	## Beim geduckten Schritt hebt sich die hintere Ferse bis an den Saum: dort weicht das Tuch einer Kugel aus. Nur geduckt; bei 0 ist
	## sie weg, aufrecht schwingt das Tuch wie ohne sie. [lage]: Mitte auf dem Weg vom Knie (0) zum Fuß (1), [r]: Radius
	func _fersen(sp: SpringBoneSimulator3D, lage: float, r: float) -> void:
		for k: String in ["calf_l", "calf_r"]:
			var c := sp.get_node_or_null("Ferse_" + k) as SpringBoneCollisionSphere3D
			if r <= 0.0:
				if c:
					sp.remove_child(c)
					c.queue_free()
				continue
			if c == null:
				c = SpringBoneCollisionSphere3D.new()
				c.name = "Ferse_" + k
				c.bone_name = k
				c.position_offset = sp.get_skeleton().get_bone_rest(sp.get_skeleton().find_bone(k.replace("calf", "foot"))).origin * lage
				sp.add_child(c)
			c.radius = r

	## Wie grad, für das geduckte Schleichen: ohne das Ausblenden bei tiefer Beuge, eigener Anteil und eigene Obergrenze
	static func grad_geduckt(lage: Basis, ruhe: Basis, w: Dictionary) -> float:
		var hinten := (lage * ruhe.inverse() * Vector3.FORWARD).normalized()
		return -clampf(rad_to_deg(asin(clampf(hinten.y, -1.0, 1.0))) * float(w.get("anteil", 0.0)), 0.0, float(w.get("hoechstens", 0.0)))

	## Grad, um die das zweite Glied zurückdreht (negativ), aus Lage und Ruhelage des Brustwirbels
	static func grad(lage: Basis, ruhe: Basis, w: Dictionary) -> float:
		var hinten := (lage * ruhe.inverse() * Vector3.FORWARD).normalized()
		var neig := rad_to_deg(asin(clampf(hinten.y, -1.0, 1.0)))
		var auf: Array = w.get("aufrecht", [29.0, 36.0])
		return -clampf(neig * float(w.get("anteil", 0.0)), 0.0, float(w.get("hoechstens", 0.0))) * (1.0 - smoothstep(float(auf[0]), float(auf[1]), neig))
