extends SceneTree
# Treffertest (9), Zusatz: prüft figur.gd _mit_schichten (Stand 4f7c57381a) unabhängig vom Spiel. Kein Test der Liste, nicht scharf.
#   godot --headless --path godot --fixed-fps 60 -s res://tests/treffer_waffe_9_schichten.gd   (KLASSE, SOELDNER, GEGNER, SAAT wie treffer_waffe_9.gd)
#
# 1. Bildlage: Am Signal skeleton_updated jedes Skeletts (Godot meldet es nach allen Schichten, bevor es die Knochen zurückstellt;
#    daraus liest auch BoneAttachment3D die Lage der Waffe) wird die Lage aller Knochen gemerkt. Das ist die Haltung, die gezeichnet
#    wird. Dagegen wird kapseln() des Spiels gehalten (Zeile TW9S_LAGE: Abstand je Figur und Bild, größter Wert über alle Kapseln)
#    und zum Vergleich die Haltung ohne Schichten („roh“).
# 2. Nebenwirkung: vor und nach einem Aufruf von kapseln(), _waffe_kapseln() und klingen_kapseln() im selben Bild werden Knochenlagen,
#    Lage der Waffenknoten und die Variablen aller Schichten verglichen (Zeile TW9S_NEBEN). Mit TW9S_OHNE=1 ruft das Skript selbst
#    nichts auf und zählt nur.
# 3. Takt: je Figur und Bild, wie oft das Skelett sich meldet und wie oft und mit wie viel Zeit die Schichten laufen (Zeile TW9S_TAKT).
#    Ein Zähler hängt dafür als Schicht am Skelett; er ändert nichts.
# 4. Ausgang: der Kampf läuft mit den echten Lebenspunkten bis zum Ende (Zeile TW9S_ENDE: Ausgang, Züge, Bilder, Leben).

const Probe = preload("res://kampf/probe.gd")
const DATEN := "res://tests/treffer_waffe_9_schichten.json"

class Schreiber extends SkeletonModifier3D:
	var lage: Array = []
	var da := false
	var meldungen := 0     # skeleton_updated seit dem letzten Bild
	var rufe := 0          # Aufrufe der Schichten mit Zeit
	var rufe0 := 0         # Aufrufe ohne Zeit (delta 0, aus _mit_schichten)
	var zeit := 0.0
	func _process_modification_with_delta(delta: float) -> void:
		if delta > 0.0:
			rufe += 1
			zeit += delta
		else:
			rufe0 += 1
	func gemeldet() -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		lage.resize(sk.get_bone_count())
		for i in lage.size():
			lage[i] = sk.get_bone_global_pose(i)
		da = true
		meldungen += 1

var d := {}
var lage := {}      # Rolle -> {"spiel": [..], "roh": [..]}
var neben := {"n": 0, "knochen_m": 0.0, "knochen_grad": 0.0, "knoten_m": 0.0, "knoten_grad": 0.0, "var": {}}
var takt := {}     # "Meldungen/Rufe mit Zeit/Rufe ohne Zeit" -> Anzahl Figur-Bilder
var zeit_max := 0.0
var zuege := 0
var ruhe := 0
var ungleich := 0


func _initialize() -> void:
	_lauf()


func _lauf() -> void:
	var fa := FileAccess.open(DATEN, FileAccess.READ)
	d = JSON.parse_string(fa.get_as_text()) if fa else {}
	if d.is_empty():
		print("TW9S nicht messbar: %s fehlt" % DATEN)
		quit(2)
		return
	var p: Variant = Probe.new()
	p.hero_cls = OS.get_environment("KLASSE") if OS.get_environment("KLASSE") != "" else "FIGHTER"
	p.ohne_soeldner = OS.get_environment("SOELDNER") == ""
	p.merc_cls = OS.get_environment("SOELDNER") if OS.get_environment("SOELDNER") != "" else "FIGHTER"
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "GRAK"
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else 1)
	for i in 12:
		await process_frame
	var kf: Variant = p.fight
	var m: Variant = kf.mars
	for f: Variant in m.all:
		if f.side == "PARTY":
			f.auto = true
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	var n := 0
	while n < int(d["bilder"]):
		await process_frame
		n += 1
		for id: String in kf.figures:
			var f: Variant = kf.figures[id]
			if is_instance_valid(f) and f.model != null:
				_figur(f, id)
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		if m.outcome != "ONGOING":
			break
		kf.go_on()
		zuege += 1
	for rolle: String in lage:
		for art: String in ["spiel", "roh"]:
			var w: Array = lage[rolle][art]
			w.sort()
			print("TW9S_LAGE|%s|%s|n %d|Median %.4f|95 %% %.4f|größter %.4f|über %.3f m: %d|über %.3f m: %d" % [rolle, art, w.size(), _q(w, 0.5), _q(w, 0.95), w[-1] if not w.is_empty() else 0.0,
				float(d["klein_m"]), _ueber(w, float(d["klein_m"])), float(d["gross_m"]), _ueber(w, float(d["gross_m"]))])
	print("TW9S_NEBEN|Aufrufe %d|Knochen %.6f m, Drehung %.6f|Waffenknoten %.6f m, Drehung %.6f|Variablen der Schichten geändert: %s" % [neben["n"], neben["knochen_m"], neben["knochen_grad"],
		neben["knoten_m"], neben["knoten_grad"], str(neben["var"]) if not (neben["var"] as Dictionary).is_empty() else "keine"])
	var tz: Array = takt.keys()
	tz.sort()
	var tt: Array = []
	for k: String in tz:
		tt.append("%s: %d" % [k, takt[k]])
	print("TW9S_TAKT|Meldungen/Schichtläufe mit Zeit/ohne Zeit je Figur und Bild -> Anzahl|%s|größte Zeit je Bild %.4f s" % [", ".join(tt), zeit_max])
	var leben: Array = []
	for f: Variant in m.all:
		leben.append("%s %d" % [f.id, int(f.hp)])
	print("TW9S_ENDE|%s|Züge %d|Bilder %d|%s|Ruhehaltung übersprungen %d|Kapselzahl ungleich %d" % [m.outcome, zuege, n, ", ".join(leben), ruhe, ungleich])
	quit(0)


## Unterschied zweier Drehungen als größter Unterschied ihrer vier Zahlen (0 = gleich; der Winkel wäre bei fast gleichen ungenau)
func _dreh(a: Quaternion, b: Quaternion) -> float:
	if a.dot(b) < 0.0:
		b = -b
	return maxf(maxf(absf(a.x - b.x), absf(a.y - b.y)), maxf(absf(a.z - b.z), absf(a.w - b.w)))


func _q(w: Array, q: float) -> float:
	return float(w[mini(w.size() - 1, int(w.size() * q))]) if not w.is_empty() else 0.0


func _ueber(w: Array, g: float) -> int:
	var z := 0
	for x: float in w:
		z += 1 if x > g else 0
	return z


func _figur(f: Variant, id: String) -> void:
	var sk := f._find(f.model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return
	var s := sk.get_node_or_null("TW9Schreiber") as Schreiber
	if s == null:
		s = Schreiber.new()
		s.name = "TW9Schreiber"
		sk.add_child(s)
		sk.skeleton_updated.connect(s.gemeldet)
		return
	var tk := "%d/%d/%d" % [s.meldungen, s.rufe, s.rufe0]
	takt[tk] = int(takt.get(tk, 0)) + 1
	zeit_max = maxf(zeit_max, s.zeit)
	s.meldungen = 0
	s.rufe = 0
	s.rufe0 = 0
	s.zeit = 0.0
	if not s.da or s.lage.size() != sk.get_bone_count() or OS.get_environment("TW9S_OHNE") != "":
		return
	# 2. Nebenwirkung
	var vor := _stand(sk)
	var zv := _zustand(sk)
	var ks: Array = f.kapseln()
	f._waffe_kapseln()
	if f.has_method("klingen_kapseln"):
		f.klingen_kapseln()
	var nach := _stand(sk)
	var zn := _zustand(sk)
	neben["n"] += 1
	for i in (vor[0] as Array).size():
		neben["knochen_m"] = maxf(neben["knochen_m"], (vor[0][i][0] as Vector3).distance_to(nach[0][i][0]))
		neben["knochen_grad"] = maxf(neben["knochen_grad"], _dreh(vor[0][i][1], nach[0][i][1]))
		neben["knochen_m"] = maxf(neben["knochen_m"], (vor[0][i][2] as Vector3).distance_to(nach[0][i][2]))
	for i in mini((vor[1] as Array).size(), (nach[1] as Array).size()):
		var a: Transform3D = vor[1][i]
		var b: Transform3D = nach[1][i]
		neben["knoten_m"] = maxf(neben["knoten_m"], a.origin.distance_to(b.origin))
		neben["knoten_grad"] = maxf(neben["knoten_grad"], _dreh(a.basis.get_rotation_quaternion(), b.basis.get_rotation_quaternion()))
	for k: String in zv:
		if zn.get(k) != zv[k]:
			neben["var"][k] = int(neben["var"].get(k, 0)) + 1
	# 1. Bildlage
	if f._ruhe_messen:
		ruhe += 1
		return
	var g := sk.global_transform
	var soll: Array = []      # [a, b] aus der Haltung im Bild
	var roh: Array = []       # dasselbe aus der Haltung ohne Schichten
	if f.fighter.monster == null:
		for c: Array in f.MENSCH_KAPSELN:
			var i0 := sk.find_bone(c[0])
			var i1 := sk.find_bone(c[1])
			if i0 < 0 or i1 < 0:
				continue
			if c[0] == c[1]:     # Kopfkugel: das Spiel setzt sie fest über den Knochen; der Knochen selbst steckt schon in Hals-Kopf
				soll.append([])
				roh.append([])
			else:
				soll.append([g * (s.lage[i0] as Transform3D).origin, g * (s.lage[i1] as Transform3D).origin])
				roh.append([g * sk.get_bone_global_pose(i0).origin, g * sk.get_bone_global_pose(i1).origin])
	else:
		for i in sk.get_bone_count():
			var pa := sk.get_bone_parent(i)
			if pa < 0:
				continue
			soll.append([g * (s.lage[pa] as Transform3D).origin, g * (s.lage[i] as Transform3D).origin])
			roh.append([g * sk.get_bone_global_pose(pa).origin, g * sk.get_bone_global_pose(i).origin])
	if soll.size() != ks.size():
		ungleich += 1
		return
	var ab := 0.0
	var ab_roh := 0.0
	for i in soll.size():
		if (soll[i] as Array).is_empty():
			continue
		ab = maxf(ab, maxf((soll[i][0] as Vector3).distance_to(ks[i][0]), (soll[i][1] as Vector3).distance_to(ks[i][1])))
		ab_roh = maxf(ab_roh, maxf((soll[i][0] as Vector3).distance_to(roh[i][0]), (soll[i][1] as Vector3).distance_to(roh[i][1])))
	var rolle: String = "gegner" if f.fighter.monster != null else ("held" if id == "hero" else "soeldner")
	if not lage.has(rolle):
		lage[rolle] = {"spiel": [], "roh": []}
	lage[rolle]["spiel"].append(ab)
	lage[rolle]["roh"].append(ab_roh)


## Lage der Knochen (Ort, Drehung, Größe je Knochen) und der Knoten an den Knochen (Halter und Waffe darunter)
func _stand(sk: Skeleton3D) -> Array:
	var kn: Array = []
	for b in sk.get_bone_count():
		kn.append([sk.get_bone_pose_position(b), sk.get_bone_pose_rotation(b), sk.get_bone_pose_scale(b)])
	var kt: Array = []
	for at: Node in sk.find_children("*", "BoneAttachment3D", true, false):
		kt.append((at as Node3D).global_transform)
		for c: Node in at.get_children():
			if c is Node3D:
				kt.append((c as Node3D).global_transform)
	return [kn, kt]


## Variablen aller Schichten am Skelett als Text (ohne den Schreiber, ohne Verweise auf Objekte)
func _zustand(sk: Skeleton3D) -> Dictionary:
	var out := {}
	for c: Node in sk.get_children():
		if not (c is SkeletonModifier3D) or c is Schreiber or c.get_script() == null:
			continue
		for pr: Dictionary in c.get_property_list():
			if int(pr["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
				continue
			var w: Variant = c.get(pr["name"])
			if typeof(w) in [TYPE_OBJECT, TYPE_CALLABLE, TYPE_SIGNAL, TYPE_NIL, TYPE_ARRAY, TYPE_DICTIONARY]:
				if typeof(w) == TYPE_ARRAY and (w as Array).size() < 64 and not _mit_objekt(w):
					out["%s.%s" % [(c.get_script() as Script).resource_path.get_file(), pr["name"]]] = var_to_str(w)
				continue
			out["%s.%s" % [(c.get_script() as Script).resource_path.get_file(), pr["name"]]] = var_to_str(w)
	return out


func _mit_objekt(a: Array) -> bool:
	for x: Variant in a:
		if typeof(x) in [TYPE_OBJECT, TYPE_CALLABLE, TYPE_DICTIONARY] or (typeof(x) == TYPE_ARRAY and _mit_objekt(x)):
			return true
	return false
