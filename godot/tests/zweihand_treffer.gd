extends SceneTree
# Zweihandwaffen treffen im Bild dort, wo die Ebene den Treffer rechnet (Chef 31.12., 13:21: „treffen die denn überhaupt die Gegner …?
# … trifft das Skelett überhaupt nicht.“; 13:29: „die Visualisierung folgt der Berechnung der Ebene.“; docs/regeln/2188-regelseite.md
# „Treffer am Körper“). Echter Kampf am Kampfort, je Treffer des Helden (hurt_at des Ziels springt, wie treffen_709.gd):
#   1. sichtbarer Kontakt: Klinge oder Axtblatt berührt den Körper, kleinste Lücke im Fenster ±FENSTER Bilder um den Aufschlag
#      höchstens GRENZE_M (Fenster wie treffen_709.gd). Gemessen am sichtbaren Netz der Waffe (Kanten ab waffen_stopp.json
#      klinge_ab bis klinge_bis) und der sichtbaren Haut des Ziels, nicht an den Kapseln, mit denen das Bild den Halt sucht
#   2. Treffpunkt der Ebene: die Stelle, an der die Klinge im Bild am Körper ist, liegt höchstens PUNKT_M neben der Stelle, an der die
#      Ebene sie dort hat (werte.json form_je_art „spitze“ am Ende des Vorstoßes)
# Teil A (läuft immer, auch mit KERNTEST=1 ohne Kaufmodelle): je Zweihandwaffe (Gegenstandskatalog grip_l_lokal) steht der gemessene Halbmesser
# der Klinge in regeln/klinge.json wie beim Langschwert; ohne ihn zählt die ganze Breite samt Parierstange als Klinge
# Grenzen (Bello 31.12.): kein Treffer über GRENZE_M zum sichtbaren Netz; Mitte und größte Lücke je Gegner nicht über denen des Langschwerts
# (VERGLEICH, im selben Lauf gemessen, auf ganze cm); sieben Paare dürfen bis ANGENOMMEN; Zielwert LUFT_M wird je Waffe und Gegner nur gemeldet
# Umgebung zum Eingrenzen: WAFFE, GEGNER, VOLK (Mensch:m,…), SAAT, RUNDEN; TREFF_LOG=1 druckt jeden Treffer
# Aufruf im Ordner godot: --headless --path . --fixed-fps 30 -s res://tests/zweihand_treffer.gd -> "ZWEIHAND_TREFFER <n> Treffer, 0 Fehler"

const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")
const Figur = preload("res://kampf/figur.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Mars = preload("res://regeln/mars.gd")
const Tabellen = preload("res://regeln/tabellen.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const ZweiStuetzhand = preload("res://kampf/zwei_stuetzhand.gd")

const Haut = preload("res://tests/haut_438a.gd")

const NETZ_AB_M := 0.35      # erst so nah an den Kapseln wird die Haut des Ziels gerechnet (Rechenzeit)
const LUFT_M := 0.05         # Zielwert wie treffen_709.gd, nur gemeldet
const GRENZE_M := 0.1
const VERGLEICH := "longsword"
## Vom Chef angenommener Stand (Film 👍 454514479, als Grenze 👍 454514482, 01.01.): [Mitte, größte] der Lücken in ganzen cm, wo er über dem
## Langschwert liegt. Hellebarde: 👍 454514494, 01.01. Nur diese sieben Paare; schlechter darf keines werden, neue Waffen gehören nicht hierher
const ANGENOMMEN := {"greataxe gegen RATTE": [0, 2], "greataxe gegen SKELETT": [9, 11], "greataxe gegen WOLVES": [0, 1],
	"greatsword gegen RATTE": [3, 8], "maul gegen RATTE": [0, 1],
	"halberd gegen RATTE": [2, 3], "halberd gegen WOLVES": [0, 1]}
const FENSTER := 3           # Bilder, wie treffen_709.gd
const PUNKT_M := 0.65       # Maß des Langschwerts: 159 Treffer (Mensch m, Zwerg m, Orkblütige w), höchstens 0,64 m (gemessen 31.12.)
const DICK_M := 0.08         # Axtblatt am Netz 0,071 m, Klinge 0,041 m; der alte Rückfall (halbe Parierstange) hatte 0,17 und 0,20 m
const GEGNER := "GOBLINS,SKELETT,RATTE,WOLVES"
const VOELKER := "Mensch:m"     # am Bauserver unter 120 s; ganz: VOLK=Mensch:m,Zwerg:m,Orkblütiger:w SAAT=3,5,9 (gleiche Grenzen)
const SAATEN := "3"
const RUNDEN := 4
const MIN_TREFFER := 2       # je Volk, Waffe und Gegner; weniger heißt: nichts gemessen

var falsch := 0
var treffer := 0
var bilanz := {}     # Waffe|Gegner -> [Treffer, mit Luft, größte Lücke, tiefste, größter Abstand zum Treffpunkt der Ebene, alle Lücken]


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)


func _env(n: String, d: String) -> PackedStringArray:
	return (OS.get_environment(n) if OS.get_environment(n) != "" else d).split(",")


func _lauf() -> void:
	var waffen: Array = ZweiStuetzhand.lade_regeln().keys()
	waffen.sort()
	pruefe("greatsword" in waffen and "greataxe" in waffen and "maul" in waffen and "halberd" in waffen, "greatsword, greataxe, maul oder halberd fehlt unter den Zweihandwaffen (Gegenstandskatalog grip_l_lokal)")
	var hm: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://regeln/klinge.json")) as Dictionary).get("halbmesser_m", {})
	for w: String in waffen:
		pruefe(hm.has(w) and float(hm.get(w, 0.0)) <= DICK_M, "%s: regeln/klinge.json halbmesser_m fehlt oder über %.2f m (%s)" % [w, DICK_M, hm.get(w, "–")])
	if OS.get_environment("KERNTEST") == "1":
		print("ZWEIHAND_TREFFER Teil B übersprungen (KERNTEST=1)")
	elif not (FileAccess.file_exists("res://daten/held.bin") and FileAccess.file_exists("res://daten/kampf-bewegungen.bin")):
		pruefe(false, "Kaufmodelle fehlen (held.bin / kampf-bewegungen.bin); überspringen darf nur der Kerntest (KERNTEST=1)")
	else:
		for v: String in _env("VOLK", VOELKER):
			for w: String in _env("WAFFE", ",".join(PackedStringArray([VERGLEICH] + waffen))):
				for g: String in _env("GEGNER", GEGNER):
					var vorher := treffer
					for s: String in _env("SAAT", SAATEN):
						await _kampf(w, g, v.get_slice(":", 0), v.get_slice(":", 1), int(s))
					pruefe(treffer - vorher >= MIN_TREFFER, "%s %s gegen %s: nur %d Treffer gemessen" % [v, w, g, treffer - vorher])
		for k: String in bilanz:
			var b: Array = bilanz[k]
			print("BILANZ %s: %d Treffer, %d mit Luft über dem Zielwert von %.0f cm, größte Lücke %.2f m, tiefste %.2f m, zum Treffpunkt der Ebene höchstens %.2f m" % [k, b[0], b[1], LUFT_M * 100.0, b[2], b[3], b[4]])
			var bezug := "%s gegen %s" % [VERGLEICH, k.get_slice(" gegen ", 1)]
			if k == bezug or not bilanz.has(bezug):
				continue
			var hier := _cm(b[5])
			var dort := _cm(bilanz[bezug][5])
			var ja: Array = ANGENOMMEN.get(k, [0, 0])
			pruefe(hier[0] <= maxi(dort[0], ja[0]) and hier[1] <= maxi(dort[1], ja[1]), "%s: Lücke Mitte/größte %d/%d cm, Langschwert %d/%d cm, angenommen %d/%d cm" % [k, hier[0], hier[1], dort[0], dort[1], ja[0], ja[1]])
	print("ZWEIHAND_TREFFER %d Treffer, %d Fehler" % [treffer, falsch])
	quit(1 if falsch > 0 else 0)


## [Mitte, größte] der Lücken in ganzen cm
static func _cm(l: Array) -> Array:
	var x := l.duplicate()
	x.sort()
	return [roundi(float(x[x.size() / 2]) * 100.0), roundi(float(x[-1]) * 100.0)]


func _kampf(waffe: String, gegner: String, volk: String, geschlecht: String, saat: int) -> void:
	var tab: Dictionary = Tabellen.lade()
	var skills := {}
	for s: Dictionary in tab["skills"]:
		skills[s["id"]] = s
	var monsters := {}
	for mo: Dictionary in tab["monsters"]:
		monsters[mo["id"]] = mo
	seed(saat)
	var hw := BrsHeld.fuer_spiel("Probe", volk, "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": waffe, "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	hw.ausruestung.erase("OFF_HAND")
	var hero := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), Aufruf.blatt(hw, null), 4000, null, skills)
	hero.hero = hero.hero.duplicate()
	hero.hero["look"] = HeldFigur.vorgabe("Wachsoldat", geschlecht, String(HeldFigur.VOLK_MODELL.get(volk, "HUMAN")))
	hero.hero["kleid"] = hw.ausruestung
	var foes: Array = Aufruf.gegner(gegner, monsters, Wuerfel.new(saat + 3))
	var kf: Variant = Kampfort.new()
	kf.setup([hero], foes.slice(0, 1), tab, {}, func(_o: Variant) -> void: pass, saat, {})
	for f: Variant in kf.mars.all:
		f.max_hp = 4000
		f.hp = 4000
	root.add_child(kf)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)     # der Abwehrring zählt Bilder, nicht echte Zeit
	for _i in 20:
		await process_frame
	var held: Variant = kf.figures["hero"]
	var ziel: Variant = null
	for f: Variant in kf.mars.all:
		if f.side == "FOES":
			ziel = kf.figures[f.id]
	var fid: String = ziel.fighter.id
	for r in int(_env("RUNDEN", str(RUNDEN))[0]):
		for _w in 600:
			if not kf.busy and not kf.playing and kf.beats.is_empty():
				var c: Variant = kf.mars.current()
				if c != null and c.id == "hero":
					break
				kf.go_on()
			await _bild(kf)
		if kf.mars.outcome != "ONGOING":
			break
		kf.order(["attack", fid])
		var ring := []     # [Bild, Lücke, Stelle]
		var auf := []      # [Bild, Bewegung, Zeit in der Bewegung, Entfernung, Stelle der Ebene] je Aufschlag
		var hurt: float = ziel.hurt_at
		var hp0: int = kf.mars.find(fid).hp
		var n := 0
		while n < 400:
			await _bild(kf)
			n += 1
			if n > 5 and not kf.busy and not kf.playing and kf.beats.is_empty():
				break
			if not held.lunging():
				hurt = ziel.hurt_at
				continue
			var kap := naechste(held, ziel)
			var haut := haut_luecke(held, ziel) if float(kap[0]) < NETZ_AB_M else kap
			ring.append([n, haut[0], haut[1], kap[0], haut[2] if haut.size() > 2 else []])
			if ziel.hurt_at >= 0.0 and ziel.hurt_at != hurt:
				hurt = ziel.hurt_at
				auf.append([n, String(held.schlag_name), held.anim.current_animation_position, Vector2(held.position.x - ziel.position.x, held.position.z - ziel.position.z).length(), ebene_stelle(held, ziel)])
		if kf.mars.find(fid).hp >= hp0:     # abgewehrt oder daneben: kein Treffer
			continue
		for a: Array in auf:
			var klein := INF
			var kapsel := INF
			var beim := INF
			var eng := INF
			var wo := Vector3.INF
			for x: Array in ring:
				eng = minf(eng, x[1])
				if x[0] == a[0]:
					beim = x[1]
				if absi(int(x[0]) - int(a[0])) <= FENSTER and float(x[1]) < klein:
					klein = x[1]
					kapsel = x[3]
					wo = x[2]
			var neben: float = Vector2(wo.x - a[4].x, wo.z - a[4].z).length() if wo != Vector3.INF else INF     # in der Ebene (Draufsicht)
			# liegt die Klinge an, berührt sie den Körper meist an mehreren Stellen; es zählt die, die dem Treffpunkt der Ebene am nächsten ist
			for x: Array in ring:
				if absi(int(x[0]) - int(a[0])) <= FENSTER and float(x[1]) <= klein:
					for q: Vector3 in x[4]:
						var dq := Vector2(q.x - a[4].x, q.z - a[4].z).length()
						if dq < neben:
							neben = dq
							wo = q
			treffer += 1
			var k := "%s gegen %s" % [waffe, gegner]
			var b: Array = bilanz.get(k, [0, 0, -INF, INF, 0.0, []])
			b[0] += 1
			b[1] += int(klein > LUFT_M)
			b[2] = maxf(b[2], klein)
			b[3] = minf(b[3], klein)
			b[4] = maxf(b[4], neben)
			b[5].append(klein)
			bilanz[k] = b
			var txt := "%s %s %s gegen %s, Saat %d, Runde %d: %s bei %.2f s, Lücke beim Aufschlag %.2f m, im Fenster %.2f m, im ganzen Hieb %.2f m, Entfernung %.2f m, neben dem Treffpunkt der Ebene %.2f m, zu den Kapseln %.2f m" \
					% [volk, geschlecht, waffe, gegner, saat, r, a[1], a[2], beim, klein, eng, a[3], neben, kapsel]
			pruefe((klein <= GRENZE_M or roundi(klein * 100.0) <= int(ANGENOMMEN.get(k, [0, 0])[1])) and neben <= PUNKT_M, txt)
			if OS.get_environment("TREFF_LOG") == "1":
				print("TREFFER ", txt, " Bild ", wo - ziel.position, " Ebene ", (a[4] as Vector3) - ziel.position)
	kf.queue_free()
	for _j in 5:
		await process_frame


## ein Bild, gleichlaufend: die Regeln rechnen in einem eigenen Faden (kampfort.worker). Das Bild steht, bis er fertig ist oder auf den Ring
## wartet; sonst liefe es je nach Last des Rechners verschieden viele Bilder weiter und derselbe Hieb träfe bis 27 cm anders (wie blut_treffer_34)
const RECHNEN_MAX_MS := 20000
const FPS := 30.0     # wie --fixed-fps im Aufruf
func _bild(kf: Variant) -> void:
	var bis := Time.get_ticks_msec() + RECHNEN_MAX_MS
	while kf.busy and not kf.ring_open and kf.worker != null and kf.worker.is_alive() and Time.get_ticks_msec() < bis:
		kf.beats_lock.lock()
		var fragt: bool = kf.beats.any(func(b: Dictionary) -> bool: return b.has("ring"))
		kf.beats_lock.unlock()
		if fragt:
			break
		OS.delay_msec(1)
	await process_frame


## Stelle (Welt), an der die Ebene die Klinge am Körper hat: gemessene Waffenlinie beim Aufschlag (form_je_art angriffe „spitze“, gegen
## niedrige Ziele „tief“) ab klinge_ab, am Ende des Vorstoßes (figur.gd _stoss_ziel), dort am nächsten Körperteil des Ziels
static func ebene_stelle(a: Variant, b: Variant) -> Vector3:
	var an: Dictionary = (Arena.form_figur(a.fighter).get("angriffe", {}) as Dictionary).get(String(a.schlag_name), {})
	var ab := Figur._klinge_ab(a._waffe_id())
	var ort: Vector3 = a._stoss_ziel if a._stoss_ziel != Vector3.INF else a.position
	var tr := Transform3D(Basis(Vector3.UP, a.rotation.y - deg_to_rad(float(an.get("winkel", 0.0)))), ort)     # die Form gilt mit eingedrehtem Schlag
	var best := INF
	var stelle := Vector3.INF
	for q: Dictionary in [an, an.get("tief", {})]:
		for c: Array in q.get("spitze", []):
			var p0: Vector3 = tr * Vector3(c[1], c[2], c[0])
			var p1: Vector3 = tr * Vector3(c[4], c[5], c[3])
			for k: Array in b.koerper():
				var pq := Geometry3D.get_closest_points_between_segments(p0.lerp(p1, ab), p1, k[0], k[1])
				var d := pq[0].distance_to(pq[1]) - float(k[2])
				if d < best:
					best = d
					stelle = pq[0]
	return stelle


## Kanten des sichtbaren Netzes der Waffe ab der wirksamen Klinge, im Raum des Netzes, je Netz einmal gelesen
static var _kanten := {}
static func kanten(mm: MeshInstance3D, ab: float, stiel := false, bis := 1.0) -> PackedVector3Array:
	var key := "%s|%.3f|%s|%.3f" % [mm.mesh.get_rid(), ab, stiel, bis]
	if _kanten.has(key):
		return _kanten[key]
	var aus := PackedVector3Array()
	var box := mm.get_aabb()
	var ax := box.get_longest_axis_index()
	var ende := box.end[ax] * bis     # der Spieß vor dem Blatt zählt nicht (waffen_stopp.json klinge_bis)
	var von := ende * ab
	var da := {}
	for si in mm.mesh.get_surface_count():
		var arr := mm.mesh.surface_get_arrays(si)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: Variant = arr[Mesh.ARRAY_INDEX]
		var n: int = idx.size() if idx != null else v.size()
		for i in range(0, n - 2, 3):
			for j in 3:
				var a: Vector3 = v[idx[i + j]] if idx != null else v[i + j]
				var b: Vector3 = v[idx[i + (j + 1) % 3]] if idx != null else v[i + (j + 1) % 3]
				if stiel:     # nur das Stück zwischen Hand und wirksamer Klinge
					var lang := b[ax] - a[ax]
					if (a[ax] <= 0.0 and b[ax] <= 0.0) or (a[ax] >= von and b[ax] >= von) or absf(lang) < 0.001:
						continue
					var a0 := a
					a = a0.lerp(b, clampf((clampf(a0[ax], 0.0, von) - a0[ax]) / lang, 0.0, 1.0))
					b = a0.lerp(b, clampf((clampf(b[ax], 0.0, von) - a0[ax]) / lang, 0.0, 1.0))
				elif a[ax] < von and b[ax] < von:
					continue
				elif a[ax] < von:     # nur das Stück ab der wirksamen Klinge
					a = b.lerp(a, (b[ax] - von) / (b[ax] - a[ax]))
				elif b[ax] < von:
					b = a.lerp(b, (a[ax] - von) / (a[ax] - b[ax]))
				if bis < 1.0 and not stiel:
					if a[ax] > ende and b[ax] > ende:
						continue
					if a[ax] > ende:
						a = b.lerp(a, (ende - b[ax]) / (a[ax] - b[ax]))
					elif b[ax] > ende:
						b = a.lerp(b, (ende - a[ax]) / (b[ax] - a[ax]))
				var ka := a.snapped(Vector3.ONE * 0.002)
				var kb := b.snapped(Vector3.ONE * 0.002)
				if da.has([ka, kb]) or da.has([kb, ka]):
					continue
				da[[ka, kb]] = true
				aus.append(a)
				aus.append(b)
	_kanten[key] = aus
	return aus


## [kleinster Abstand (m) des sichtbaren Netzes der Waffe von [a] zu den Körperkapseln von [b] (< 0: darin), Stelle an der Waffe]
static func naechste(a: Variant, b: Variant) -> Array:
	var best := INF
	var stelle := Vector3.INF
	var leib: Array = b.koerper()
	var ab := Figur._klinge_ab(a._waffe_id())
	var bis := Figur._klinge_bis(a._waffe_id())
	for at: Variant in a.find_children("*", "BoneAttachment3D", true, false):
		if a.klinge_halt(at).is_empty():
			continue
		for mm: Variant in at.find_children("*", "MeshInstance3D", true, false):
			if mm.mesh == null or not mm.is_visible_in_tree():
				continue
			var tr: Transform3D = mm.global_transform
			var welt: PackedVector3Array = tr * kanten(mm, ab, false, bis)
			var box: AABB = tr * (mm.get_aabb() as AABB)
			for c: Array in leib:
				var kbox := AABB(c[0], Vector3.ZERO).expand(c[1]).grow(float(c[2]) + minf(maxf(best, 0.0), 0.6))
				if not kbox.intersects(box):     # weiter weg als das Beste bisher (oder als 0,6 m)
					continue
				for i in range(0, welt.size(), 2):
					var pq := Geometry3D.get_closest_points_between_segments(welt[i], welt[i + 1], c[0], c[1])
					var d := pq[0].distance_to(pq[1]) - float(c[2])
					if d < best:
						best = d
						stelle = pq[0]
	return [best, stelle]


## [kleinster Abstand (m) des sichtbaren Netzes der Waffe von [a] ab der wirksamen Klinge zur sichtbaren Haut von [b], 0 wenn die Waffe
## eine Fläche schneidet; Stelle an der Waffe]. Die Kapseln des Skeletts ragen am Rumpf 0,09 bis 0,14 m vor seine Knochen (31.12.)
static var _haut := {}
static func haut_luecke(a: Variant, b: Variant, stiel := false) -> Array:
	var sk := b._find(b.model, "Skeleton3D") as Skeleton3D
	if not _haut.has(b.get_instance_id()):
		_haut[b.get_instance_id()] = Haut.sammle(sk)
	var netz: Dictionary = _haut[b.get_instance_id()]
	# die Haut, wie sie zu sehen ist: mit Kopfdrehung und den übrigen Schichten (figur.gd _mit_schichten). Ohne sie lag der Kopf des
	# Wolfs bis 0,26 m neben dem sichtbaren (gemessen 01.01.)
	var posen: Array = b._mit_schichten(func() -> Array: return range(sk.get_bone_count()).map(func(i: int) -> Transform3D: return sk.get_bone_global_pose(i)))
	var ecken: PackedVector3Array = sk.global_transform * Haut.haut(netz, posen)
	var tri: PackedInt32Array = netz["tri"]
	var best := INF
	var stelle := Vector3.INF
	var kontakte: Array[Vector3] = []     # alle Stellen, an denen die Waffe durch die Haut geht
	var ab := Figur._klinge_ab(a._waffe_id())
	var bis := Figur._klinge_bis(a._waffe_id())
	for at: Variant in a.find_children("*", "BoneAttachment3D", true, false):
		if a.klinge_halt(at).is_empty():
			continue
		for mm: Variant in at.find_children("*", "MeshInstance3D", true, false):
			if mm.mesh == null or not mm.is_visible_in_tree():
				continue
			var welt: PackedVector3Array = mm.global_transform * kanten(mm, ab, stiel, bis)
			if welt.is_empty():
				continue
			var box := AABB(welt[0], Vector3.ZERO)
			for p: Vector3 in welt:
				box = box.expand(p)
			box = box.grow(NETZ_AB_M)
			for k in range(0, tri.size(), 3):
				var p0 := ecken[tri[k]]
				var p1 := ecken[tri[k + 1]]
				var p2 := ecken[tri[k + 2]]
				if not box.has_point(p0):
					continue
				var mitte := (p0 + p1 + p2) / 3.0
				var weit := maxf(mitte.distance_to(p0), maxf(mitte.distance_to(p1), mitte.distance_to(p2)))
				for i in range(0, welt.size(), 2):
					var q := Geometry3D.get_closest_point_to_segment(mitte, welt[i], welt[i + 1])
					if q.distance_to(mitte) - weit >= best:
						continue
					var schnitt: Variant = Geometry3D.segment_intersects_triangle(welt[i], welt[i + 1], p0, p1, p2)
					if schnitt != null:
						best = 0.0
						stelle = schnitt
						kontakte.append(schnitt)
						continue
					for e: Array in [[p0, p1], [p1, p2], [p2, p0]]:
						var pq := Geometry3D.get_closest_points_between_segments(welt[i], welt[i + 1], e[0], e[1])
						var d := pq[0].distance_to(pq[1])
						if d < best:
							best = d
							stelle = pq[0]
	return [best, stelle, kontakte]
