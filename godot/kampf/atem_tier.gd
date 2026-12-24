# 453 r2 (Chef 01.11., 13:0x, Archiv 453: „wichtig ist nur, dass die Wölfe nicht im Gleichtakt Dinge tun und atmen kann man nicht
# aussetzen, d.h. Stillstand für mehrere Sekunden geht eigentlich nicht, entweder Animation mit Bewegung oder Atmen“): der Wolf atmet
# als eigene Schicht unter jeder Bewegung (Stehen, Hocke, Gesten, Gehen, Sprung, Biss), wie die Helden (atem.gd, 453.1): je Wolf eigener
# Takt (± TAKT_STREU) und Versatz, nach Biss, Treffer, Ausweichen schneller und tiefer, dann abklingend.
# Der Brustkorb weitet sich: die Rückenknochen über Brust und Flanke (Spine_02, Spine_03 der Quelle) werden quer zum Rumpf breiter und
# heben sich; Spine_04 behält seine Lage, damit Schultern, Vorderläufe, Hals und Kopf (und damit die Pfoten) nicht mitgehen.
extends "res://kampf/atem.gd"

## Ruhe: ein Atemzug in Sekunden (wachsam im Kampf, 25 je Minute)
const TIER_RUHE_S := 2.4
## bei voller Einatmung in Ruhe: Flanke breiter (Anteil), Bauch tiefer (Anteil), Rücken höher (Meter)
## 453 r3 (Prüfer Film r3, 01.11., 23:2x: Rücken im Film 0,3–0,5 px): kein Bildfehler, die Schicht kommt im Bild an (atem_render_453:
## Rücken bis 3,7 px, wie gerechnet), aber zu klein: Rücken 15 mm auf 37 cm Länge, 1,7–2,4 px aus der Kampfkamera (11–15 m), der Bauch
## ging nicht mit (−0,5 mm: Heben und Weiten hoben sich auf). Jetzt Rücken 22 mm, Bauch −18 mm (atem_ruecken_453), Pfoten und Kopf
## wie bisher still (atem_netz_453); vorher BAUCH 0,05, HEBEN 0,014
const BREITER := 0.09
const TIEFER_BAUCH := 0.12
const HEBEN_M := 0.010
## [Knochen, Anteil]: Spine_02 über der Flanke voll, Spine_03 über der Brust etwas weniger
const RIPPEN := [["Wolf_Spine_02SHJnt", 1.0], ["Wolf_Spine_03SHJnt", 0.8]]
const HALTEN := "Wolf_Spine_04SHJnt"
const VON := "Wolf_Spine_01SHJnt"

var _rippen := []
var _halten := -1
## 1166 (453a B, Chef 02.11.: „gilt für alle Vierbeiner“): Knochen dieses Gerüsts, [[Name, Anteil] …], Halten, Von; beim Wolf die
## Konstanten oben, sonst aus den Rückenknochen gesucht (knochen_fuer)
var rippen_def: Array = RIPPEN
var halten_name: String = HALTEN
var von_name: String = VON
## 1166: Größe gegen den Wolf (Rücken heben in Metern; die Ratte hebt nicht 22 mm), beim Wolf 1; unter 0: beim ersten Bild aus der
## Länge des Rückens (Von bis Halten) gegen die des Wolfs (WOLF_RUECKEN_M)
var groesse := 1.0
const WOLF_RUECKEN_M := 0.37     # 453 r3: Rücken des Kaufwolfs, 37 cm
## 453 r3 (gemessen tests/atem_netz_453.gd): Spine_04 und alles darunter (Schultern, Vorderläufe, Hals, Kopf) der Reihe nach von oben
## zurück auf die Pose vor dem Atem. Nur Spine_04 genügte nicht: die Weitung quer zum Rumpf liegt nicht genau in den Achsen der
## Knochen, set_bone_pose zerlegt sie in Drehung und Maßstab und verliert die Scherung; der Rest ging bis in die Vorderpfoten (5 mm je
## Atemzug) und den Kopf (1 mm).
var _kinder := PackedInt32Array()
var _von := -1


static func passt(sk: Skeleton3D) -> bool:
	return not knochen_fuer(sk).is_empty()


## 1166: [Rippen [[Name, Anteil] …], Halten, Von] oder [] (kein Rücken erkennbar). Wolf wie 453 r3; sonst die Kette der Knochen mit
## „spine“, „chest“, „back“ oder „ruecken“ im Namen, vom Becken zum Hals: die vorderste trägt Schultern und Hals (Halten), die davor
## weiten sich (die hinterste davon halb), Von ist der erste der Kette oder sein Elternknochen
static func knochen_fuer(sk: Skeleton3D) -> Array:
	if sk == null:
		return []
	if sk.find_bone(RIPPEN[0][0]) >= 0 and sk.find_bone(HALTEN) >= 0 and sk.find_bone(VON) >= 0:
		return [RIPPEN, HALTEN, VON]
	var d := aus_daten(sk)
	if not d.is_empty():
		return [d["rippen"], String(d["halten"]), String(d["von"])]
	var kette := []
	for b in sk.get_bone_count():
		var n := sk.get_bone_name(b).to_lower()
		if n.contains("spine") or n.contains("chest") or n.contains("ruecken") or (n.contains("back") and not n.contains("backpack")):
			kette.append(b)
	# nach der Tiefe im Baum (Becken zuerst); nur die Knochen einer Kette (jeder Kind des vorigen oder darunter)
	var tiefe := func(b: int) -> int:
		var t := 0
		var e := sk.get_bone_parent(b)
		while e >= 0:
			t += 1
			e = sk.get_bone_parent(e)
		return t
	kette.sort_custom(func(a, b2): return tiefe.call(a) < tiefe.call(b2))
	var reihe := []
	for b in kette:
		if reihe.is_empty():
			reihe.append(b)
			continue
		var e := sk.get_bone_parent(b)
		while e >= 0 and e != reihe[reihe.size() - 1]:
			e = sk.get_bone_parent(e)
		if e >= 0:
			reihe.append(b)
	if reihe.size() < 2:
		return []
	var halten: int = reihe[reihe.size() - 1]
	var weiten: Array = reihe.slice(0, reihe.size() - 1)
	var von: int = reihe[0]
	if weiten.size() == 1 and sk.get_bone_parent(reihe[0]) >= 0:
		von = sk.get_bone_parent(reihe[0])
	elif weiten.size() > 1:
		weiten = weiten.slice(1)     # der erste der Kette bleibt Achse (wie Spine_01 beim Wolf)
	var r := []
	for i in weiten.size():
		r.append([sk.get_bone_name(weiten[i]), 1.0 if i == weiten.size() - 1 or weiten.size() == 1 else 0.8])
	return [r, sk.get_bone_name(halten), sk.get_bone_name(von)]


## Dietrich 14.12.: Gerüste, deren Rücken nicht am Namen zu erkennen ist (Frosch: Bone002 …), stehen in daten/atem_tiere.json; ein
## Eintrag passt, wenn die Zahl der Knochen stimmt und alle genannten Knochen da sind. {} ohne passenden Eintrag
const DATEN := "res://daten/atem_tiere.json"
static var _daten: Dictionary = {}
static var _gelesen := false

static func aus_daten(sk: Skeleton3D) -> Dictionary:
	if not _gelesen:
		_gelesen = true
		var f := FileAccess.open(DATEN, FileAccess.READ)
		if f == null:
			push_error("atem_tier: %s fehlt" % DATEN)
		else:
			var j: Variant = JSON.parse_string(f.get_as_text())
			if j is Dictionary and j.get("tiere") is Dictionary:
				_daten = j["tiere"]
			else:
				push_error("atem_tier: %s kaputt" % DATEN)
	for t: String in _daten:
		var e: Dictionary = _daten[t]
		if int(e.get("knochen_zahl", -1)) != sk.get_bone_count():
			continue
		var namen: Array[String] = [String(e.get("halten", "")), String(e.get("von", ""))]
		for r: Array in e.get("rippen", []):
			namen.append(String(r[0]))
		for n: String in e.get("still", []):
			namen.append(n)
		var alle := true
		for n: String in namen:
			if sk.find_bone(n) < 0:
				alle = false
				break
		if alle and not e.get("rippen", []).is_empty():
			return e
	return {}


## Dietrich 14.12. (Test atem_dorftiere_1167): Kopf und Füße aus daten/atem_tiere.json, wo die Namen sie nicht verraten; sonst []
static func still_fuer(sk: Skeleton3D) -> Array:
	return Array(aus_daten(sk).get("still", [])) if sk else []


## Tiere atmen nach Anstrengung wie vor 453.2: kein Halten, Abklingen mit ABKLINGEN_S (453.2 gilt nur für Held und Leute unterwegs)
func _init() -> void:
	halten_ohne_kampf_s = 0.0
	abklingen_ohne_kampf_s = ABKLINGEN_S


func knochen_setzen(sk: Skeleton3D) -> void:
	var k := knochen_fuer(sk)
	if k.is_empty():
		return
	rippen_def = k[0]
	halten_name = k[1]
	von_name = k[2]


func eigen(seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	takt = TIER_RUHE_S * (1.0 + rng.randf_range(-TAKT_STREU, TAKT_STREU))
	phase = rng.randf()


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	schritt(maxf(delta, 0.0))
	if _rippen.is_empty():
		for r in rippen_def:
			_rippen.append(sk.find_bone(r[0]))
		_halten = sk.find_bone(halten_name)
		_von = sk.find_bone(von_name)
		if _halten >= 0:
			var offen := [_halten]
			while not offen.is_empty():
				var k: int = offen.pop_front()
				_kinder.append(k)
				offen.append_array(Array(sk.get_bone_children(k)))
	if _halten < 0 or _von < 0:
		return
	tiefe = welle(phase) * (1.0 + TIEFER * anstrengung)
	if tiefe < 0.0005:
		return
	# Achsen im Raum des Skeletts: oben aus der Welt, längs den Rücken entlang (folgt Ducken und Biss), quer daraus
	var oben: Vector3 = (sk.global_basis.inverse() * Vector3.UP).normalized()
	var laengs: Vector3 = sk.get_bone_global_pose(_halten).origin - sk.get_bone_global_pose(_von).origin
	if laengs.length() < 1e-6:
		return
	laengs = laengs.normalized()
	var quer := laengs.cross(oben).normalized()
	oben = quer.cross(laengs).normalized()
	var m_je_einheit: float = sk.global_basis.get_scale().y
	if groesse < 0.0:
		var lang_m: float = (sk.get_bone_global_pose(_halten).origin - sk.get_bone_global_pose(_von).origin).length() * m_je_einheit
		groesse = clampf(lang_m / WOLF_RUECKEN_M, 0.15, 2.0)
		if OS.get_environment("SCHAU_1166") != "":
			print("1166 Atem Größe %.2f (Rücken %.2f m)" % [groesse, lang_m])
	var heben: Vector3 = oben * (HEBEN_M * groesse * tiefe / maxf(m_je_einheit, 1e-6))
	var halten := sk.get_bone_global_pose(_halten)
	var kinder := []
	for k in _kinder:
		kinder.append(sk.get_bone_global_pose(k))
	var achsen := Basis(quer, oben, laengs)
	var vorher := []     # erst alle lesen: nach dem Setzen enthielte der Kindknochen die Weitung des Elternknochens schon
	for b in _rippen:
		vorher.append(sk.get_bone_global_pose(b) if b >= 0 else Transform3D())
	for i in rippen_def.size():
		var b: int = _rippen[i]
		if b < 0:
			continue
		var a: float = float(rippen_def[i][1]) * tiefe
		var weit := achsen * Basis.from_scale(Vector3(1.0 + BREITER * a, 1.0 + TIEFER_BAUCH * a, 1.0)) * achsen.inverse()
		var g: Transform3D = vorher[i]
		g.basis = weit * g.basis
		g.origin += heben * float(rippen_def[i][1])
		sk.set_bone_global_pose(b, g)
	for i in _kinder.size():
		sk.set_bone_global_pose(_kinder[i], kinder[i])
