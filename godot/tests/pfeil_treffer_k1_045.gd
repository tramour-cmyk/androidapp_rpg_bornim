# K1-045 (Chef 02.01.: Spitze steckt im Körper, Blut genau dort; docs/regeln/2188-regelseite.md Abschnitt 3): echte Kämpfe mit Kurzbogen und
# Armbrust, je Treffer am gezeichneten Netz der Endpose gemessen: im Bild des Einschlags und STECKT_BILDER später steckt die Spitze im
# Körper, der Schaft geht durch keinen Schild, das Blut kommt am Eintritt, höchstens ein Bild nach dem Einschlag, und bleibt BLUT_BILDER lang daran (der Körper springt in die Trefferbewegung). Ein Fehlschuss endet wie
# bisher am Schild oder daneben (bogenschuss_332, pfeil_601). Ziele: Gegner und der Held (Goblin-Späher schießt).
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/pfeil_treffer_k1_045.gd   (Exit 0 = gut); MESS=1 zeigt jeden Treffer,
# NUR=<Name> nur ein Ziel;
# ohne Blut bliebe ein Treffer, den die Rüstung ganz abfängt (Regel 22, nur Funken): die Saaten des Helden haben Wunden
extends SceneTree

const Aufruf = preload("res://kampf/aufruf.gd")
const Figur = preload("res://kampf/figur.gd")
const TrefferFx = preload("res://kampf/treffer_fx.gd")
const ABGANG_GRAD := 3.0     # Bolzen gegen die Schiene im ersten Bild des Flugs
const TIEF_M := 0.01
const BLUT_M := 0.05
const BLUT_BILDER := 5     # 0,15 s bei 30 Bildern je s
const STECKT_BILDER := 10
const TREFFER := 2
const BILDER := 420
## Name, Gegnergruppe, Waffe des Helden, Volk des Helden, Ziel ist der Held, Saat
const FAELLE := [["Goblin", "GOBLINS", "light_crossbow", "Mensch", false, 11], ["Goblin", "GOBLINS", "shortbow", "Mensch", false, 2],
	["Kobold", "KOBOLDS", "light_crossbow", "Mensch", false, 12], ["Kobold", "KOBOLDS", "shortbow", "Mensch", false, 4],
	["Wolf", "WOLVES", "light_crossbow", "Mensch", false, 4], ["Wolf", "WOLVES", "shortbow", "Mensch", false, 1],
	["Ratte", "RATS", "light_crossbow", "Mensch", false, 2],
	["Spinne", "SPINNE", "shortbow", "Mensch", false, 3], ["Spinne", "SPINNE", "light_crossbow", "Mensch", false, 4], ["Fledermaus", "FLEDERMAUS", "light_crossbow", "Mensch", false, 1],
	["Held", "SCOUTS", "longsword", "Mensch", true, 3], ["Orkblütiger", "SCOUTS", "shortbow", "Orkblütiger", true, 3]]

## Tödliche Schüsse: der Sturz wird jedes zweite Mal gespiegelt (596), noch im Bild des Einschlags. So oft, bis beide Seiten da waren
const STURZ := [["Ratte", "RATS", "shortbow", "Mensch", false, 24], ["Ratte", "RATS", "shortbow", "Mensch", false, 22], ["Wolf", "WOLVES", "light_crossbow", "Mensch", false, 4],
	["Wolf", "WOLVES", "shortbow", "Mensch", false, 1], ["Spinne", "SPINNE", "shortbow", "Mensch", false, 3]]
const STURZ_MAX := 20

var falsch := 0
var seiten := {}     # gespiegelt gestürzt ja/nein -> wie oft gemessen


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER " + was)


## Dreiecke (Welt) der gehäuteten Netze von [fig] mit den Posen [posen] (Skelettraum)
static func dreiecke(fig: Node3D, posen: Array) -> PackedVector3Array:
	var aus := PackedVector3Array()
	for mi: MeshInstance3D in fig.model.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree() or mi.skin == null or mi.mesh == null or String(mi.name).begins_with("Cape"):
			continue
		var sk := mi.get_node(mi.skeleton) as Skeleton3D
		var M: Array[Transform3D] = []
		for i in mi.skin.get_bind_count():
			var b := mi.skin.get_bind_bone(i)
			if b < 0:
				b = sk.find_bone(mi.skin.get_bind_name(i))
			M.append(sk.global_transform * (posen[b] as Transform3D) * mi.skin.get_bind_pose(i))
		for f in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(f)
			if a[Mesh.ARRAY_BONES] == null:
				continue
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bn: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var gw: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var k: int = bn.size() / v.size()
			var o := PackedVector3Array()
			o.resize(v.size())
			for i in v.size():
				var s := Vector3.ZERO
				for j in k:
					var w: float = gw[i * k + j]
					if w > 0.0:
						s += (M[bn[i * k + j]] * v[i]) * w
				o[i] = s
			if a[Mesh.ARRAY_INDEX] == null:
				aus.append_array(o)
			else:
				for i: int in a[Mesh.ARRAY_INDEX]:
					aus.append(o[i])
	return aus


static func starr(n: Node) -> PackedVector3Array:
	var aus := PackedVector3Array()
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		for p: Vector3 in mi.mesh.get_faces():
			aus.append(mi.global_transform * p)
	return aus


## alle Schnitte der Geraden durch [spitze] in Richtung [r] ab [ab] m davor: Abstand zur Spitze (unter 0 davor), geordnet
static func schnitte(d: PackedVector3Array, spitze: Vector3, r: Vector3, ab: float) -> Array:
	var aus := []
	var o := spitze - r * ab
	for i in range(0, d.size() - 2, 3):
		var p: Variant = Geometry3D.ray_intersects_triangle(o, r, d[i], d[i + 1], d[i + 2])
		if p != null:
			aus.append(o.distance_to(p) - ab)
	aus.sort()
	return aus


func _messen(wer: String, p: Variant, posen: Array, spaeter: bool) -> float:
	var r: Vector3 = -p.global_basis.z.normalized()
	var lang: float = p.lang
	var spitze: Vector3 = p.global_position + r * lang
	var d := dreiecke(p.on, posen)
	var s := schnitte(d, spitze, r, lang * 1.5)
	var tief: float = -float(s[0]) if not s.is_empty() else -INF
	var seiten := 0     # so viele der sechs Seiten der Spitze deckt das Netz (am Hals und an der Kapuze ist es offen)
	for w: Vector3 in [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		if not schnitte(d, spitze, w, 0.0).is_empty():
			seiten += 1
	var hinten: bool = seiten >= 4
	var schild := INF
	for n: Node in p.on.model.find_children("Schild", "", true, false):
		if (n as Node3D).is_visible_in_tree():
			for x: float in schnitte(starr(n), spitze, r, lang):
				if x < 0.0:
					schild = minf(schild, x)
	pruefe(tief <= lang, "%s: der ganze Schaft steckt im Körper" % wer)
	var text := "%s%s: Spitze %.0f cm im Körper%s" % [wer, " +%d Bilder" % STECKT_BILDER if spaeter else "", tief * 100.0, "" if hinten else ", nur an %d Seiten umgeben" % seiten]
	pruefe(tief >= TIEF_M and hinten, text)
	pruefe(schild == INF, "%s: der Schaft geht durch den Schild" % wer)
	if OS.get_environment("MESS") != "":
		print("MESS " + text + (", durch den Schild" if schild < INF else ""))
	return tief


## Netze für den Einschlag: ohne Bogen und Armbrust keines; wer erst im Kampf auftaucht, bringt seines beim Aufstellen mit
func _aufstellen(waffe: String, spaeter: bool) -> void:
	var h := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	if waffe != "longsword":
		h.ablegen("OFF_HAND")
		h.anlegen({"uid": 9801, "base": waffe, "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": null})
	h.voll()
	var vorher := root.get_children()
	var a := Aufruf.new()
	root.add_child(a)
	a.starte("WOLVES", h, null, "wald", "tag", 2, -1, -1, 4, Callable(), {"aussehen": HeldFigur.vorgabe("Wachsoldat", "m", "HUMAN"), "platz": "lichtung", "blende": false, "eroeffnung": "NORMAL"})
	for _i in 3:
		await process_frame
	var kf: Variant = a.kampf
	if not spaeter:
		pruefe(kf.fern_netze.is_empty(), "ohne Fernwaffe %d Netze gelesen" % kf.fern_netze.size())
	else:
		kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
		kf.ui.tip_schliessen()
		for m: Variant in kf.mars.all:
			if m.side == "PARTY":
				m.auto = true
		for id: Variant in kf.figures.keys():     # alle Gegner fehlen noch, die nächste Meldung stellt sie auf wie Gerufene
			if kf.figures[id].fighter.side == "FOES":
				kf.figures[id].queue_free()
				kf.figures.erase(id)
		kf.fern_netze.clear()
		var da := false
		for _i in 240:
			await process_frame
			da = kf.figures.values().any(func(x: Variant) -> bool: return x.fighter.side == "FOES")
			if da:
				break
			if not (kf.busy or kf.playing or not kf.beats.is_empty() or kf.verhuellt):
				kf.go_on()
		pruefe(da and not kf.fern_netze.is_empty(), "später aufgestellt: %s" % ("sein Netz ist nicht gelesen" if da else "kein Gegner kam"))
	a.queue_free()
	for c in root.get_children():
		if c not in vorher:
			c.queue_free()
	for _i in 3:
		await process_frame


func _fall(f: Array, toedlich := false) -> void:
	var wer := "%s %s" % [f[0], "vom Späher" if f[4] else f[2]]
	var h := BrsHeld.fuer_spiel("Probe", f[3], "Wachsoldat")
	h.stufe = 3
	if f[2] != "longsword":
		h.ablegen("OFF_HAND")
		h.anlegen({"uid": 9801, "base": f[2], "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": null})
	h.voll()
	var vorher := root.get_children()
	var a := Aufruf.new()
	root.add_child(a)
	a.starte(f[1], h, null, "wald", "tag", 2, -1, -1, f[5], Callable(), {"aussehen": HeldFigur.vorgabe("Wachsoldat", "m", String(HeldFigur.VOLK_MODELL.get(f[3], "HUMAN"))), "platz": "lichtung", "blende": false, "eroeffnung": "NORMAL"})
	for _i in 3:
		await process_frame
	var kf: Variant = a.kampf
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	for m: Variant in kf.mars.all:
		if m.side == "PARTY":
			m.auto = true
		elif toedlich:
			m.hp = 1
	var gelesen: int = kf.fern_netze.size()     # beim Aufstellen, vor dem ersten Zug
	pruefe(gelesen > 0, wer + ": die Netze sind vor Kampfbeginn nicht gelesen")
	var posen := {}
	for g: Variant in kf.figures.values():
		var sk := g.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		sk.skeleton_updated.connect(func() -> void:
			var l := []
			for i in sk.get_bone_count():
				l.append(sk.get_bone_global_pose(i))
			posen[g] = l)
	var held: Variant = kf.figures["hero"]
	var gesehen := []
	var offen: Array = []     # [Pfeil, Bild des Einschlags, Blutzähler vorher, Blut gekommen]
	var treffer := 0
	for n in BILDER:
		await process_frame
		if not is_instance_valid(kf):
			break
		for p: Variant in kf.ui.pfeile:
			if is_instance_valid(p) and not p.missed and p.deckung == Vector3.INF and p not in gesehen and p.phase == "flug" and (p.on == held) == bool(f[4]):
				gesehen.append(p)
				if OS.get_environment("MESS") != "":
					var t0 := Time.get_ticks_usec()
					for _k in 40:
						p._in_koerper()
					var voll := (Time.get_ticks_usec() - t0) / 40000.0
					t0 = Time.get_ticks_usec()
					for _k in 40:
						p._mitlaufen()
					var mit := (Time.get_ticks_usec() - t0) / 40000.0
					var marken: int = Figur._waffen_stopp_regel()["fern"]["voll_ab"].size()
					print("MESS %s: teuerstes Flugbild %.2f ms, sonst %.3f ms, je Schuss %.1f ms (bei 60 Bildern je s)" % [wer, voll, mit, voll * (1 + marken) + mit * (p.flug_s * 60.0 - marken)])
				if p.bolzen:     # er verlässt die Schiene in ihrer Richtung und fällt dann; liegt das Ziel höher, gerade hin
					var w0 := p.by.model.find_child("Waffe", true, false) as Node3D
					var los: Vector3 = p._bahn(0.01) - p._bahn(0.0)
					var hoeher: float = rad_to_deg(asin(los.normalized().y) - asin(w0.global_basis.y.normalized().y))
					if OS.get_environment("MESS") != "":
						print("MESS %s: Abgang %.1f Grad über der Schiene, am Ende %.1f Grad fallend" % [wer, hoeher, -rad_to_deg(asin(p.richt.normalized().y))])
					pruefe(absf(hoeher) <= ABGANG_GRAD or p.hub == 0.0, "%s: der Bolzen verlässt die Schiene %.1f Grad schräg" % [wer, hoeher])
				offen.append([p, -1, int(kf.ui.bleeding.get("seed", 0)), -1])
		for o: Array in offen.duplicate():
			var p: Variant = o[0]
			if not is_instance_valid(p):
				offen.erase(o)
				continue
			if o[3] < 0 and int(kf.ui.bleeding.get("seed", 0)) != o[2]:
				o[3] = n
			if o[1] < 0 and p.phase == "steckt":
				o[1] = n
				treffer += 1
				pruefe(p.voll_n == (Figur._waffen_stopp_regel()["fern"]["voll_ab"] as Array).size(), "%s: beim Einschlag ist die Haut nicht voll gerechnet" % wer)
				var r: Vector3 = -p.global_basis.z.normalized()
				o.append(p.global_position + r * (float(p.lang) - maxf(_messen("%s %d" % [wer, treffer], p, posen[p.on], false), 0.0)))     # Eintritt am Netz
				o.append(p.global_transform.affine_inverse() * (o[4] as Vector3))     # derselbe am Pfeil, der mit dem Knochen geht
				o.append([])     # Abstand des Bluts zum Eintritt je Bild, in cm
			if o[1] >= 0 and n == o[1] + 1:
				if p.on.dead_at >= 0:
					seiten[p.on.gespiegelt] = int(seiten.get(p.on.gespiegelt, 0)) + 1
					if OS.get_environment("MESS") != "":
						print("MESS %s %d: Sturz %s, Effekt %s" % [f[0], f[5], "gespiegelt" if p.on.gespiegelt else "gerade", p.einstich.slice(1).map(func(x: Variant) -> String: return "%.0f cm" % ((x as Node3D).global_position.distance_to(p.global_transform * (o[5] as Vector3)) * 100.0) if is_instance_valid(x) else "fort")])
				pruefe(o[3] >= 0 and absi(o[3] - o[1]) <= 1, "%s %d: Blut %s" % [wer, treffer, "fehlt" if o[3] < 0 else "%d Bilder nach dem Einschlag" % (o[3] - o[1])])
				if o[3] >= 0:
					var ort: Vector3 = kf.ui.bleeding.get("ort", Vector3.INF)
					var weg: float = INF if ort == Vector3.INF else kf.to_global(ort).distance_to(p.global_transform * (o[5] as Vector3))
					pruefe(weg <= BLUT_M, "%s %d: Blut %.0f cm vom Eintritt" % [wer, treffer, weg * 100.0])
					if OS.get_environment("MESS") != "":
						print("MESS %s %d: Blut %.0f cm vom Eintritt, %d Bilder danach" % [wer, treffer, weg * 100.0, o[3] - o[1]])
			if o[1] >= 0 and n > o[1] and n <= o[1] + BLUT_BILDER and o[3] >= 0:     # Blutstoß im Bild (bleeding) und sein Effekt
				var mitte := float(TrefferFx.eintrag(TrefferFx.fuer_anlass("treffer")).get("mitte_y", 0.0))     # so weit über seinem Ursprung sitzt der Effekt
				var ein: Vector3 = p.global_transform * (o[5] as Vector3)
				var ab: float = kf.to_global(kf.ui.bleeding.get("ort", Vector3.INF)).distance_to(ein)
				for x: Variant in p.einstich.slice(1):
					if is_instance_valid(x) and String(x.scene_file_path) == TrefferFx.pfad(TrefferFx.fuer_anlass("treffer")):
						ab = maxf(ab, ((x as Node3D).global_position + (x as Node3D).global_basis.y * mitte).distance_to(ein))
						# ein Tropfen in Weltlage bliebe zurück, wenn die Quelle geht
						pruefe((x.get_node("Droplets") as GPUParticles3D).local_coords, "%s %d: die Tropfen gehen nicht mit" % [wer, treffer])
				o[6].append(roundi(ab * 100.0))
				pruefe(ab <= BLUT_M, "%s %d: Blut %.0f cm vom Eintritt, %d Bilder nach dem Einschlag" % [wer, treffer, ab * 100.0, n - o[1]])
				if n == o[1] + BLUT_BILDER and OS.get_environment("MESS") != "":
					print("MESS %s %d: Blut je Bild %s cm vom Eintritt" % [wer, treffer, o[6]])
			if o[1] >= 0 and n == o[1] + STECKT_BILDER:
				_messen("%s %d" % [wer, treffer], p, posen[p.on], true)
				offen.erase(o)
		if treffer >= TREFFER and offen.is_empty():
			break
		if not (kf.busy or kf.playing or not kf.beats.is_empty() or kf.verhuellt):
			kf.go_on()
	pruefe(treffer > 0, wer + ": kein Treffer, nichts gemessen")
	if is_instance_valid(kf):
		pruefe(kf.fern_netze.size() == gelesen, "%s: %d Netze erst im Kampf gelesen" % [wer, kf.fern_netze.size() - gelesen])
	a.queue_free()
	for c in root.get_children():
		if c not in vorher:
			c.queue_free()
	for _i in 3:
		await process_frame


## Ziel oder Kampf verschwindet, während der Pfeil fliegt: er vergeht, nichts greift ins Leere. [was]: ziel, kampfort, gefallen
func _weg_im_flug(was: String) -> void:
	var h := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	h.stufe = 3
	h.ablegen("OFF_HAND")
	h.anlegen({"uid": 9801, "base": "light_crossbow", "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": null})
	h.voll()
	var vorher := root.get_children()
	var a := Aufruf.new()
	root.add_child(a)
	a.starte("WOLVES", h, null, "wald", "tag", 2, -1, -1, 4, Callable(), {"aussehen": HeldFigur.vorgabe("Wachsoldat", "m", "HUMAN"), "platz": "lichtung", "blende": false, "eroeffnung": "NORMAL"})
	for _i in 3:
		await process_frame
	var kf: Variant = a.kampf
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	for m: Variant in kf.mars.all:
		if m.side == "PARTY":
			m.auto = true
	var p: Variant = null
	for _i in 240:
		await process_frame
		for x: Variant in kf.ui.pfeile:
			if is_instance_valid(x) and x.phase == "flug" and not x.stelle.is_empty():
				p = x
		if p != null:
			break
		if not (kf.busy or kf.playing or not kf.beats.is_empty() or kf.verhuellt):
			kf.go_on()
	pruefe(p != null, was + ": kein Pfeil im Flug")
	if p != null:
		for _i in 3:
			await process_frame
		var alt := fehler.zahl
		match was:
			"ziel":     # im Spiel bleibt jede Figur bis zum Ende des Kampfs; darum steht hier der Kampf, nur der Pfeil läuft
				kf.process_mode = Node.PROCESS_MODE_DISABLED
				p.process_mode = Node.PROCESS_MODE_ALWAYS
				p.on.free()
			"kampfort":
				kf.get_parent().remove_child(kf)
				kf.queue_free()
			"gefallen":
				p.on.die()
		var steckte := false
		for _i in 40:
			await process_frame
			steckte = steckte or is_instance_valid(p) and p.phase == "steckt"
		pruefe(steckte if was == "gefallen" else not is_instance_valid(p), "%s: der Pfeil %s" % [was, "steckt nicht" if was == "gefallen" else "ist noch da"])
		pruefe(fehler.zahl == alt, "%s: %d Skriptfehler" % [was, fehler.zahl - alt])
	a.queue_free()
	for c in root.get_children():
		if c not in vorher:
			c.queue_free()
	for _i in 3:
		await process_frame


class Fehlerzaehler extends Logger:
	var zahl := 0
	func _log_error(_f: String, _d: String, _z: int, _c: String, _r: String, _n: bool, art: int, _b: Array[ScriptBacktrace]) -> void:
		if art == ERROR_TYPE_SCRIPT:
			zahl += 1


var fehler := Fehlerzaehler.new()


func _lauf() -> void:
	OS.add_logger(fehler)
	Sprache.setze("de")
	Sprache.lade()
	if OS.get_environment("KERNTEST") == "1":     # Kerntest ohne gebaute Kaufmodelle (tools/godot/logik.py)
		print("PFEIL_TREFFER_K1_045 übersprungen (KERNTEST=1)")
		print("PFEIL_TREFFER_K1_045 0 Fehler")
		quit(0)
		return
	if not FileAccess.file_exists("res://daten/held.bin") or not FileAccess.file_exists("res://daten/kampf-bewegungen.bin"):
		pruefe(false, "Kaufmodelle fehlen (held.bin / kampf-bewegungen.bin)")
		print("PFEIL_TREFFER_K1_045 %d Fehler" % falsch)
		quit(1)
		return
	for f: Array in FAELLE:
		if OS.get_environment("NUR") in ["", f[0]]:
			await _fall(f)
	for k in STURZ_MAX:
		if OS.get_environment("NUR") == "" and (k < STURZ.size() or seiten.size() < 2):
			await _fall(STURZ[k % STURZ.size()], true)
	pruefe(OS.get_environment("NUR") != "" or seiten.size() == 2, "nur eine Seite des Sturzes gesehen: %s" % seiten)
	if OS.get_environment("NUR") == "":
		await _aufstellen("longsword", false)
		await _aufstellen("light_crossbow", true)
		for was: String in ["ziel", "kampfort", "gefallen"]:
			await _weg_im_flug(was)
	pruefe(fehler.zahl == 0, "%d Skriptfehler" % fehler.zahl)
	OS.remove_logger(fehler)
	print("PFEIL_TREFFER_K1_045 %d Fehler" % falsch)
	quit(1 if falsch > 0 else 0)
