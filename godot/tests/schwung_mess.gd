# (10) Chef 20.12., 17:11 („Ja, beides“: Hiebe, die keinen Kumpel treffen): misst den ganzen Schwung jedes Waffenhiebs, nicht nur das Bild
# des Aufschlags (mass_2188.gd), je Ausrüstung (Kit) der Gegner und je Waffe des Helden. Nur Messung, kein Spielcode.
# Zeile SCHWUNG <Modell[:Kit]> <JSON>, je Hieb: bahn [[t, Kapsel …] …] (Kapsel wie form_je_art), Bilder im Abstand von höchstens BAHN_M Weg der
# Waffe, dazu s (Länge der Bewegung); bei Gegnern mit Kit auch die Schlagform (t, winkel, spitze, leib) von Hieb, Hieb2 und Hieb3
# Zeile ARME <Modell[:Kit]> <JSON>: Arme und Hände des Gegners im Stehen (form_je_art „koerper“ kennt sie nicht), je Seite Oberarm,
# Unterarm und Hand samt Fingern als Kapsel, die alle gemessenen Augenblicke umschließt
# Eintragen: tools/sim444/schwung_eintragen.py. Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/schwung_mess.gd (mit Kaufmodellen)
# WAFFE=<Kennung>: nur der Held mit dieser Waffe (tools/sim444/waffe_messen.py). Ende mit Fehlercode, wenn etwas nicht gemessen ist
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Arena = preload("res://regeln/arena.gd")
const Mass = preload("res://tests/mass_2188.gd")
const KAEMPFE := ["GOBLINS", "KOBOLDS", "SKELETONS", "WIEDERGAENGER3", "SHAMANS", "KROGG", "GRAK"]
const PAARE := [["FIGHTER", "CLERIC"], ["ROGUE", "WIZARD"], ["WIZARD", "ROGUE"], ["FIGHTER", "CLERIC", "greatsword"], ["FIGHTER", "CLERIC", "greataxe"], ["FIGHTER", "CLERIC", "maul"], ["FIGHTER", "CLERIC", "halberd"]]
const HIEBE := ["Hieb", "Hieb2", "Hieb3", "Stich"]
const BAHN_M := 0.1
const BILD_S := 1.0 / 480.0     # so dicht, dass auch die schnellste Klinge nicht weiter als etwa BAHN_M springt
const WEIT_ANTEIL := 0.9     # Aufschlag wie mass_2188 (P1_): das erste Höchstmaß der Weite ab diesem Anteil
const LEIB_AB := 0.075       # wie mass_2188 KOERPER_AB
const BODEN_M := -0.03       # wie hieb_844: die Waffe bleibt über dem Boden
const ARME := ["upperarm", "lowerarm", "hand"]
const ARME_BILDER := 8       # Augenblicke im Stehen
const KOERPER_M := 0.0       # wie hieb_844: und geht nicht durch den eigenen Körper
var gesehen := {}
var nicht_gemessen := 0
var nur_waffe := OS.get_environment("WAFFE")


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var liste: Array = KAEMPFE if OS.get_environment("GEGNER") == "" else OS.get_environment("GEGNER").split(",")
	var paare: Array = PAARE if nur_waffe == "" else [[Mass.held_mit(PAARE, nur_waffe), "CLERIC", nur_waffe]]
	for i in paare.size():
		for k: String in (liste if i == 0 and nur_waffe == "" else [liste[0]]):
			var p: Variant = Probe.new()
			p.hero_cls = paare[i][0]
			p.merc_cls = paare[i][1]
			p.foe = k
			root.add_child(p)
			await process_frame
			if paare[i].size() > 2:
				var h := BrsHeld.fuer_spiel("Probe", "Mensch", String(load("res://regeln/brs_kampf.gd").KLASSE_HERKUNFT[paare[i][0]]))
				var b2: Dictionary = preload("res://kampf/aufruf.gd").blatt(h, {"uid": -9, "base": paare[i][2], "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null})
				var bl: Dictionary = p.tables.probe[paare[i][0]].hero.hero.duplicate()
				bl["main"] = b2["second"]
				p.tables.probe[paare[i][0]].hero.hero = bl
			p._start(7)
			for j in 21:
				await process_frame
			if p.fight == null:
				_fehlt("Kampf %s" % k)
			else:
				for o: Variant in p.fight.figures.values():
					if nur_waffe == "" or o.fighter.id == "hero":
						_figur(o)
				p.fight.queue_free()
			if paare[i].size() > 2 and not gesehen.has("held:%s:%s" % [paare[i][0], paare[i][2]]):
				_fehlt("held:%s:%s: nicht im Kampf, gesehen %s" % [paare[i][0], paare[i][2], gesehen.keys()])
			p.queue_free()
			for j in 3:
				await process_frame
	print("SCHWUNGMESS %d Figuren, %d nicht gemessen" % [gesehen.size(), nicht_gemessen])
	quit(1 if nicht_gemessen > 0 else 0)


func _fehlt(was: String) -> void:
	nicht_gemessen += 1
	print("FEHLT ", was)


func _lok(ks: Array, inv: Transform3D) -> Array:
	var out := []
	for c: Array in ks:
		var a: Vector3 = inv * (c[0] as Vector3)
		var b: Vector3 = inv * (c[1] as Vector3)
		out.append([a.z, a.x, a.y, b.z, b.x, b.y, float(c[2])].map(func(x: float) -> float: return snappedf(x, 0.01)))
	return out


func _figur(o: Variant) -> void:
	var gegner: bool = o.fighter.monster != null
	var key := Arena.modell(o.fighter)
	if key == "" or o.anim == null:
		return
	if gegner and o._gob_kit() != "":
		key += ":" + String(o._gob_kit())
	if gesehen.has(key) or (not gegner and not ("held:%s:" % String(o.fighter.hero.get("cls", ""))) in key):
		return
	gesehen[key] = true
	var sk := o._find(o.model, "Skeleton3D") as Skeleton3D
	var form: Dictionary = Arena.form_von(Arena.modell(o.fighter))
	var namen: Array = HIEBE if gegner else (form.get("angriffe", {}) as Dictionary).keys()
	if not gegner and namen.is_empty():
		_fehlt("%s: kein Hieb in form_je_art" % key)
	var aus := {}
	for hn: String in namen:
		if not gegner and not o.anim.has_animation(hn):
			_fehlt("%s %s: Bewegung fehlt" % [key, hn])
		if not o.anim.has_animation(hn) or (gegner and hn != "Hieb" and not _sauber(o, key, hn)):
			continue
		var bilder := []     # [t, Waffe in Welt, Leib in Welt]
		var l: float = o.anim.get_animation(hn).length
		o.anim.play(hn, 0.0)
		for i in int(l / BILD_S) + 1:
			o.anim.seek(i * BILD_S, true)
			sk.force_update_all_bone_transforms()
			bilder.append([i * BILD_S, waffen(o), _leib(o)])
		if (bilder[0][1] as Array).is_empty():
			if gegner or o._bogen_haltung():     # Skelett und Wiedergänger haben keine benannte Waffe, der Bogen schlägt nicht
				print("OHNE WAFFE %s %s" % [key, hn])
			else:
				_fehlt("%s %s: ohne Waffe" % [key, hn])
			continue
		var grad := 0.0
		var auf := 0.0
		var e := {}
		var welt := Transform3D(Basis(Vector3.UP, o.rotation.y), o.global_position)
		if gegner:
			var best := _aufschlag(bilder, welt.affine_inverse())
			if hn == "Hieb" and o.hieb.size() >= 4:     # gemessen beim Bau des Modells (<art>-info.json): Weite, Aufschlag, Winkel, Höhe
				grad = float(o.hieb[2])
				best = clampi(roundi(float(o.hieb[1]) / BILD_S), 0, bilder.size() - 1)
			else:
				var sp := _vorderste(_lok((bilder[best][1] as Array).slice(0, 1), welt.affine_inverse()))
				grad = -rad_to_deg(atan2(sp.y, sp.x))
			var inv := Transform3D(Basis(Vector3.UP, o.rotation.y - deg_to_rad(grad)), o.global_position).affine_inverse()
			auf = float(bilder[best][0])
			e = {"t": snappedf(auf, 0.01), "winkel": snappedf(grad, 0.1), "biss": false, "spitze": _lok((bilder[best][1] as Array).slice(0, 1), inv), "leib": _lok(bilder[best][2], inv)}
			if hn == "Hieb" and o.hieb.size() >= 4:     # wie mass_2188: der gemessene Punkt des Aufschlags kommt dazu
				var s: float = absf(o.model.global_transform.basis.get_scale().x)
				var v := [float(o.hieb[0]) * s, 0.0, float(o.hieb[3]) * s].map(func(x: float) -> float: return snappedf(x, 0.01))
				(e["spitze"] as Array).append(v + v + [0.0])
		else:     # der Held dreht sich erst im Schlag (figur.gd _ebene_angriff „winkel“)
			grad = float((form["angriffe"][hn] as Dictionary).get("winkel", 0.0))
			auf = float(form["angriffe"][hn]["t"])
		var bahn := []
		var alt := []
		for b: Array in bilder:
			var g := grad
			if not gegner and grad != 0.0:
				g *= sin(0.5 * PI * b[0] / auf) if b[0] < auf else 0.5 + 0.5 * cos(PI * (b[0] - auf) / maxf(l - auf, 0.1))
			var inv2 := Transform3D(Basis(Vector3.UP, o.rotation.y - deg_to_rad(g)), o.global_position).affine_inverse() if gegner \
					else Transform3D(Basis(Vector3.UP, deg_to_rad(g)), Vector3.ZERO) * welt.affine_inverse()
			var w := _lok(b[1], inv2)
			if alt.is_empty() or _weg(alt, w) >= BAHN_M:
				bahn.append([snappedf(b[0], 0.001)] + w)
				alt = w
		e["bahn"] = bahn
		e["s"] = snappedf(l, 0.01)
		aus[hn] = e
		print("HIEB %s %s t %.2f winkel %.1f bilder %d laenge %.2f" % [key, hn, auf, grad, bahn.size(), l])
	if gegner and not aus.is_empty():
		_arme(o, key, sk)
	if not aus.is_empty():
		print("SCHWUNG %s %s" % [key, JSON.stringify(aus)])


func _arme(o: Variant, key: String, sk: Skeleton3D) -> void:
	var teile := {}
	o.anim.play("Stehen", 0.0)
	for i in ARME_BILDER:
		o.anim.seek(o.anim.get_animation("Stehen").length * i / ARME_BILDER, true)
		sk.force_update_all_bone_transforms()
		var inv := Transform3D(Basis(Vector3.UP, o.rotation.y), o.global_position).affine_inverse()
		for c: Array in o.koerper():
			var nm := String(c[3]).to_lower() if c.size() > 3 else ""
			for a: String in ARME:
				if nm.begins_with(a):
					var k := "%s_%s" % [a, "l" if nm.ends_with("_l") else "r"]
					if not teile.has(k):
						teile[k] = []
					teile[k].append([inv * (c[0] as Vector3), inv * (c[1] as Vector3), float(c[2]), nm == k])
	var aus := []
	for k: String in teile:
		var gelenk: Array = teile[k].filter(func(c: Array) -> bool: return bool(c[3]))
		var von: Vector3 = gelenk.reduce(func(m: Vector3, c: Array) -> Vector3: return m + c[0], Vector3.ZERO) / gelenk.size()     # die Achse: vom Gelenk zum fernsten Ende
		var bis: Vector3 = von
		for c: Array in teile[k]:
			if von.distance_to(c[1]) > von.distance_to(bis):
				bis = c[1]
		var r := 0.0
		for c: Array in teile[k]:
			for p: Vector3 in [c[0], c[1]]:
				r = maxf(r, p.distance_to(Geometry3D.get_closest_point_to_segment(p, von, bis)) + float(c[2]))
		aus.append([von.z, von.x, von.y, bis.z, bis.x, bis.y, r].map(func(x: float) -> float: return snappedf(x, 0.01)))
	print("ARME %s %s" % [key, JSON.stringify(aus)])


## ein weiterer Hieb eines Gegners zählt nur, wenn er dieselbe Prüfung besteht wie „Hieb“ (tests/hieb_844.gd)
func _sauber(o: Variant, key: String, hn: String) -> bool:
	var boden := INF
	var koerper := INF
	for b: Array in o._hieb_bahn(hn):
		for w: Array in b[1]:
			boden = minf(boden, minf((w[0] as Vector3).y, (w[1] as Vector3).y) - float(w[2]))
			for c: Array in b[2]:
				var pq := Geometry3D.get_closest_points_between_segments(w[0], w[1], c[0], c[1])
				koerper = minf(koerper, pq[0].distance_to(pq[1]) - float(w[2]) - float(c[2]))
	var gut := boden >= BODEN_M and koerper >= KOERPER_M
	if not gut:
		print("AUS %s %s: tiefste Stelle %.2f m, zum eigenen Körper %.2f m" % [key, hn, boden, koerper])
	return gut


## alles, womit er schlägt: die Waffe (figur.gd _waffe_kapseln) und die zweite in der linken Hand (Netz „Nebenhand“, Goblin mit Helm).
## Zweihandwaffen ohne Spitze (waffen_stopp.json ohne_stich) wie die Form (figur.gd _hieb_bahn): zuerst die Linie vom Griff im Stiel, aus
## der ebene.gd die Griffbahn liest, dann Blatt oder Kopf am Netz
static func waffen(o: Variant) -> Array:
	if o.fighter.monster == null and o._zweihand_schwert() and o._waffe_id() in (o._waffen_stopp_regel().get("ohne_stich", []) as Array):
		return _griff_linie(o) + o._waffe_kapseln(true)
	var out: Array = o._waffe_kapseln()
	if o.fighter.monster != null and not out.is_empty():
		for at: Variant in o.model.find_children("*", "BoneAttachment3D", true, false):
			for mm: Variant in at.find_children("Nebenhand*", "MeshInstance3D", true, false):
				if mm.visible:
					out.append(o._strecke(at.get_parent(), [at.bone_idx, at.global_transform.affine_inverse() * mm.global_transform, mm.get_aabb()], Transform3D.IDENTITY))
	return out


static func _griff_linie(o: Variant) -> Array:
	var sk := o._find(o.model, "Skeleton3D") as Skeleton3D
	return o._mit_schichten(func() -> Array:
		var out := []
		for at: Variant in o.find_children("*", "BoneAttachment3D", true, false):
			var hm: Dictionary = o.klinge_halt(at)
			if hm.is_empty():
				continue
			hm = hm.duplicate()
			hm["spitze"] = (hm["griff"] as Vector3) + ((hm["spitze"] as Vector3) - (hm["griff"] as Vector3)).project(hm["achse"]) * o._klinge_bis(o._waffe_id())
			out.append(o._strecke(sk, [at.bone_idx, at.global_transform.affine_inverse() * (at.get_child(0) as Node3D).global_transform, hm], Transform3D.IDENTITY))
		return out
	, "schwung_griff")


## der eigene Körper mit Schild wie figur.gd _hieb_bahn: ohne die Arme
func _leib(o: Variant) -> Array:
	var s: float = absf(o.model.global_transform.basis.get_scale().x)
	return o.koerper().filter(func(c: Array) -> bool:
		var nm := String(c[3]).to_lower() if c.size() > 3 else ""
		return float(c[2]) >= LEIB_AB * s and not (nm.contains("arm") or nm.contains("hand"))) + o.schild_kapseln()


static func _weg(a: Array, b: Array) -> float:
	var m := 0.0
	for i in a.size():
		m = maxf(m, Vector3(a[i][0] - b[i][0], a[i][1] - b[i][1], a[i][2] - b[i][2]).length())
		m = maxf(m, Vector3(a[i][3] - b[i][3], a[i][4] - b[i][4], a[i][5] - b[i][5]).length())
	return m


## vorderster Punkt der Waffe (vor, seit)
static func _vorderste(w: Array) -> Vector2:
	var p := Vector2(-INF, 0.0)
	for c: Array in w:
		for q: Vector2 in [Vector2(c[0], c[1]), Vector2(c[3], c[4])]:
			if q.x > p.x:
				p = q
	return p


func _aufschlag(bilder: Array, inv: Transform3D) -> int:
	var z: Array = bilder.map(func(b: Array) -> float: return _vorderste(_lok((b[1] as Array).slice(0, 1), inv)).x)
	var weit: float = z.max()
	for i in range(1, z.size() - 1):
		if z[i] >= WEIT_ANTEIL * weit and z[i] >= z[i - 1] and z[i] > z[i + 1]:
			return i
	return z.find(weit)
