extends SceneTree
# Stoß in der Ebene (Chef 30.12.: „Wir berechnen in der Ebene und stellen es 3D dar“; 29.12.: die Spitze dringt sichtbar ein), im
# echten Kampfort mit gebauten Modellen: der Held mit einer Stoßwaffe, Automatik, gegen jeden Gegner der Liste. Gemessen wird am
# Bild, nicht an der Ebene: je Stoß des Helden, den die Regel als Treffer wertet (figur.gd waffe_stoppt „treffer“), muss die Spitze
# im Körper des Ziels stecken (seine Körperkapseln, figur.gd koerper) und der Schaft draußen bleiben. Ein gewerteter Treffer ohne
# Berührung (Stoß in die Luft) ist ein Fehler. Dazu gemessen und gemeldet, mit HAUT=1 auch als Fehler gezählt: wie weit die Spitze
# unter der Haut des Netzes steckt, das der Spieler sieht (tests/haut_438a.gd). Die Kapseln sind eine Hülle; bei dünnen und hohlen
# Körpern (Hundertfüßer, Skelett, Stand 30.12.) steckt die Spitze in der Hülle, aber nicht unter der Haut. Dazu: die Figur springt nie (Weg je Bild als Tempo, Grenze unten), und das Ergebnis
# hängt nicht an der Bildrate (derselbe Lauf mit --fixed-fps 20, 30, 60 muss je Gegner dieselben Stöße bestehen).
# Braucht gebaute Modelle (godot/daten/figuren, waffen), darum nicht in logik.txt.
# Aufruf im Ordner godot: --headless --fixed-fps 30 --path . -s res://tests/stich_ebene_kampf.gd
#   Umgebung: GEGNER (Liste mit Komma, Vorgabe alle acht), WAFFE (spear), SCHILD (1 = mit), STOESSE (Treffer je Gegner, 3), SAAT (7),
#   GRUPPE (1 = die ganze Begegnung; Vorgabe: nur ihr erster Gegner, damit jeder Gegner sicher gemessen wird)
#   AUS (Ordner): dazu Bilder (dann ohne --headless, mit --rendering-driver vulkan --rendering-method mobile): je Gegner die
#   Grundhaltung und je Treffer das Bild, in dem gemessen wird, von der Seite und nah an der Spitze
#   -> je Gegner „STICHKAMPF <Gegner>: n Treffer, k ohne Spitze im Körper, s mit Schaft im Körper, Tempo höchstens v m/s“, am Ende
#   „STICHKAMPF gesamt: n Treffer, f Fehler“

const Mars = preload("res://regeln/mars.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Figur = preload("res://kampf/figur.gd")
const Haut = preload("res://tests/haut_438a.gd")

const ALLE := "GOBLINS,KOBOLDS,WOLVES,SPINNE,CENTIPEDES,RATTE,KROGG,SKELETT"
const LEBEN := 4000     # niemand fällt, ehe gemessen ist
const BILDER_HOECHSTENS := 6000     # je Gegner
const TEMPO_GRENZE := 7.0     # m/s: schneller bewegt sich die Figur in keinem Bild (Rennen 4,3, Ausfall im Stoß gut 5); 0,3 m in einem Bild bei 30 Bildern/s wären 9

const NAH_M := 1.3     # Abstand der Kamera im Nahbild der Spitze
const FERN_M := [2.2, 1.1, 1.2]     # Bild von der Seite: Abstand mindestens, je Meter zwischen Held und Ziel, dazu
const KAMERA_HOCH_M := 0.35

var kf: Variant
var kamera: Camera3D
var _netze := {}     # Gerüst (Kennung) -> [Gerüst, Haut in Ruhe (haut_438a.gd sammle)]
var _posen := {}     # Gerüst (Kennung) -> Knochen im Raum des Gerüsts, wie das letzte Bild sie zeigt


func _initialize() -> void:
	_lauf.call_deferred()


func _umgebung(name: String, sonst: String) -> String:
	return OS.get_environment(name) if OS.get_environment(name) != "" else sonst


func _kampf(gegner: String, waffe: String, schild: bool, saat: int) -> void:
	var tab: Dictionary = Tabellen.lade()
	var skills := {}
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	var monsters := {}
	for m: Dictionary in tab.monsters:
		monsters[m.id] = m
	seed(saat)
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": waffe, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	if not schild:
		hw.ausruestung.erase("OFF_HAND")
	var b: Dictionary = Aufruf.blatt(hw, null)
	var hero := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), b, LEBEN, null, skills)
	hero.hero = hero.hero.duplicate()
	hero.hero["kleid"] = hw.ausruestung
	var foes: Array = Aufruf.gegner(gegner, monsters, load("res://regeln/wuerfel.gd").new(saat + 1))
	if _umgebung("GRUPPE", "0") != "1":
		foes = foes.slice(0, 1)
	kf = Kampfort.new()
	kf.setup([hero], foes, tab, {}, func(_o: Variant) -> void: pass, saat, {})
	kf.mars.kerbe = true
	for f: Mars.Fighter in kf.mars.all:
		f.max_hp = LEBEN
		f.hp = LEBEN
	root.add_child(kf)


## [Tiefe der Spitze im Körper (m, > 0 drin; sonst minus ihr Abstand), Abstand des Schafts zum Körper (m, < 0 drin)] im Bild
func _messen(held: Variant, ziel: Variant) -> Array:
	var leib: Array = ziel.koerper()
	var ganz: Array = held._waffe_kapseln(false)
	if leib.is_empty() or ganz.is_empty():
		return [-INF, INF]
	var ab := float(Figur._klinge_ab(held._waffe_id()))
	var griff: Vector3 = ganz[0][0]
	var spitze: Vector3 = ganz[0][1]
	var wurzel := griff.lerp(spitze, ab)
	var tief := -INF
	var schaft := INF
	for k: Array in leib:
		tief = maxf(tief, float(k[2]) - Geometry3D.get_closest_point_to_segment(spitze, k[0], k[1]).distance_to(spitze))
		var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(griff, wurzel, k[0], k[1])
		schaft = minf(schaft, pq[0].distance_to(pq[1]) - float(k[2]))
	return [tief, schaft]


## Bild in den Ordner AUS: von der Seite auf die Mitte zwischen Held und Ziel; [nah]: schräg von vorn auf die Spitze der Waffe
func _bild(name: String, held: Variant, ziel: Variant, nah := false) -> void:
	if kamera == null:
		kamera = Camera3D.new()
		kamera.fov = 40.0
		root.add_child(kamera)
	var a: Vector3 = held.global_position
	var z: Vector3 = ziel.global_position if ziel != null else a + held.global_basis.z
	var mitte := 0.5 * (a + z) + Vector3.UP * 0.9
	var quer := (z - a).cross(Vector3.UP).normalized()
	kamera.global_position = mitte + quer * maxf(float(FERN_M[0]), float(FERN_M[1]) * a.distance_to(z) + float(FERN_M[2])) + Vector3.UP * KAMERA_HOCH_M
	if nah:
		mitte = held._waffe_kapseln(false)[0][1]
		kamera.global_position = mitte + (quer + (a - z).normalized()).normalized() * NAH_M + Vector3.UP * KAMERA_HOCH_M
	kamera.look_at(mitte)
	kamera.make_current()
	kf.ui.visible = false
	var modus: Node.ProcessMode = kf.process_mode     # das Bild zeigt den Augenblick der Messung: der Kampf steht, bis es gemalt ist
	kf.process_mode = Node.PROCESS_MODE_DISABLED
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [_umgebung("AUS", ""), name])
	kf.process_mode = modus
	kf.ui.visible = true
	kf.cam.make_current()


func _merk(sk: Skeleton3D) -> void:
	var posen := []
	for i in sk.get_bone_count():
		posen.append(sk.get_bone_global_pose(i))
	_posen[sk.get_instance_id()] = posen


## die Haut von [ziel] wird ab jetzt mitgeführt (Posen je Bild)
func _haut_an(ziel: Node) -> void:
	for sk_: Node in ziel.find_children("*", "Skeleton3D", true, false):
		var sk := sk_ as Skeleton3D
		if _netze.has(sk.get_instance_id()):
			continue
		_netze[sk.get_instance_id()] = [sk, Haut.sammle(sk)]
		sk.skeleton_updated.connect(_merk.bind(sk))
		_merk(sk)


## gegen das Netz, das der Spieler sieht (nicht gegen Kapseln): [wie weit die Spitze unter der Haut von [ziel] steckt (m; -1: die
## Waffe geht nicht durch die Haut), geht auch der Schaft durch die Haut?]
func _haut_messen(held: Variant, ziel: Node) -> Array:
	var ganz: Array = held._waffe_kapseln(false)
	if ganz.is_empty():
		return [-1.0, false]
	var griff: Vector3 = ganz[0][0]
	var spitze: Vector3 = ganz[0][1]
	var ab := float(Figur._klinge_ab(held._waffe_id()))
	var erster := INF     # Anteil der Linie Griff–Spitze, an dem sie zuerst durch die Haut geht
	for sk_: Node in ziel.find_children("*", "Skeleton3D", true, false):
		var e: Array = _netze.get(sk_.get_instance_id(), [])
		if e.is_empty() or not _posen.has(sk_.get_instance_id()):
			continue
		var sk := e[0] as Skeleton3D
		var V: PackedVector3Array = Haut.haut(e[1], _posen[sk.get_instance_id()])
		var tri: PackedInt32Array = e[1]["tri"]
		var inv := sk.global_transform.affine_inverse()
		var g := inv * griff
		var s := inv * spitze
		var lo := Vector3(minf(g.x, s.x), minf(g.y, s.y), minf(g.z, s.z))
		var hi := Vector3(maxf(g.x, s.x), maxf(g.y, s.y), maxf(g.z, s.z))
		for k in range(0, tri.size(), 3):
			var a := V[tri[k]]
			var b := V[tri[k + 1]]
			var c := V[tri[k + 2]]
			if maxf(a.x, maxf(b.x, c.x)) < lo.x or minf(a.x, minf(b.x, c.x)) > hi.x or maxf(a.y, maxf(b.y, c.y)) < lo.y \
					or minf(a.y, minf(b.y, c.y)) > hi.y or maxf(a.z, maxf(b.z, c.z)) < lo.z or minf(a.z, minf(b.z, c.z)) > hi.z:
				continue
			var pt: Variant = Geometry3D.segment_intersects_triangle(g, s, a, b, c)
			if pt != null:
				erster = minf(erster, (pt as Vector3).distance_to(g) / maxf(g.distance_to(s), 0.001))
	if erster == INF:
		return [-1.0, false]
	return [(1.0 - erster) * griff.distance_to(spitze), erster < ab]


func _lauf() -> void:
	Sprache.setze("de")
	var soll := int(_umgebung("STOESSE", "3"))
	var gesamt := 0
	var fehler := 0
	for gegner: String in _umgebung("GEGNER", ALLE).split(","):
		_kampf(gegner, _umgebung("WAFFE", "spear"), _umgebung("SCHILD", "0") == "1", int(_umgebung("SAAT", "7")))
		for i in 30:
			await process_frame
		var held: Variant = kf.figures["hero"]
		if _umgebung("AUS", "") != "":
			await _bild("%s_ruhe" % gegner, held, null)
		var treffer := 0
		var ohne := 0
		var ohne_haut := 0     # gewertete Treffer, bei denen die Spitze nicht durch die Haut geht (oder der Schaft mit)
		var haut := []     # Messung des laufenden Stoßes am Netz
		var mit_schaft := 0
		var andere := 0     # Stöße, die die Regel nicht als Treffer wertet (ausgewichen, Schild, Parade, Rüstung)
		var tempo := 0.0
		var alt_p: Vector3 = held.global_position
		var stopp := {}     # der Stoß, der gerade läuft
		var tief := -INF
		var schaft := INF
		var bild := 0
		var zeilen := []
		while treffer < soll and bild < BILDER_HOECHSTENS and kf.mars.outcome == "ONGOING":
			await process_frame
			bild += 1
			if not kf.busy and not kf.playing and kf.beats.is_empty():
				var cur: Variant = kf.mars.current()
				if cur != null and cur.id == "hero":
					kf.order(kf.mars._auto_order(cur))
				else:
					kf.go_on()
			var p: Vector3 = held.global_position
			tempo = maxf(tempo, Vector2(p.x - alt_p.x, p.z - alt_p.z).length() / maxf(root.get_process_delta_time(), 0.001))
			alt_p = p
			var st: Dictionary = held._stopp
			if not is_same(st, stopp):     # ein Stoß ist zu Ende (oder ein neuer beginnt): der alte wird gewertet
				if not stopp.is_empty():
					if String(stopp["anlass"]) == "treffer":
						treffer += 1
						ohne += int(tief <= 0.0)
						mit_schaft += int(schaft < 0.0)
						var haut_gut: bool = not haut.is_empty() and float(haut[0]) > 0.0 and not bool(haut[1])
						ohne_haut += int(not haut_gut)
						zeilen.append("  %s %s: Spitze %.3f m im Körper, %s unter der Haut, Schaft %.3f m davor%s, Neigung %.1f°, Tiefe der Ebene %.2f m%s" % [gegner, held.schlag_name, tief,
								"nicht gemessen" if haut.is_empty() else ("%.3f m" % float(haut[0])), schaft, " und unter der Haut" if not haut.is_empty() and bool(haut[1]) else "",
								float(held.stoss_hoehe.neig_grad) if held.stoss_hoehe != null else 0.0, float(held._stoss_tiefe), "   FEHLER" if tief <= 0.0 or schaft < 0.0 or (not haut_gut and _umgebung("HAUT", "0") == "1") else ""])
					else:
						andere += 1
				stopp = st
				tief = -INF
				schaft = INF
				haut = []
				if not st.is_empty() and is_instance_valid(st["ziel"]):
					_haut_an(st["ziel"])
			if not st.is_empty() and is_instance_valid(st["ziel"]):
				var m := _messen(held, st["ziel"])
				if String(st.get("phase", "")) != "suche":     # die Waffe hält (oder geht zurück): das Bild, das der Spieler als Treffer sieht
					tief = maxf(tief, float(m[0]))
					if haut.is_empty() and String(st["anlass"]) == "treffer":     # das erste Bild, in dem die Waffe hält
						haut = _haut_messen(held, st["ziel"])
						if _umgebung("AUS", "") != "":
							await _bild("%s_treffer%d" % [gegner, treffer + 1], held, st["ziel"])
							await _bild("%s_treffer%d_nah" % [gegner, treffer + 1], held, st["ziel"], true)
				schaft = minf(schaft, float(m[1]))
		for z: String in zeilen:
			print(z)
		var zu_schnell := tempo > TEMPO_GRENZE
		print("STICHKAMPF %s: %d Treffer, %d ohne Spitze im Körper, %d mit Schaft im Körper, %d nicht durch die Haut, %d andere Stöße, Tempo höchstens %.1f m/s%s, Ende %s nach %d Bildern" % [gegner, treffer, ohne, mit_schaft, ohne_haut, andere, tempo, " (Sprung)" if zu_schnell else "", kf.mars.outcome, bild])
		gesamt += treffer
		fehler += ohne + mit_schaft + int(zu_schnell) + int(treffer < 1) + (ohne_haut if _umgebung("HAUT", "0") == "1" else 0)
		_netze.clear()
		_posen.clear()
		kf.queue_free()     # kampfort.gd _exit_tree beendet den Faden der Regeln
		for i in 5:
			await process_frame
	print("STICHKAMPF gesamt: %d Treffer, %d Fehler" % [gesamt, fehler])
	quit(1 if fehler else 0)
