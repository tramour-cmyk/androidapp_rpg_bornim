# (9) Treffertest im echten Kampf (Tübingen 22.12.; Auftrag Sokrates nach Chef 22.12., 11:00; Projektplan 2.3 (9), Chef 11.12.,
# 08:26/08:28 „Treffertest, der main sperrt“). Anlass, Chef 22.12., 10:20 zu zwei Filmen: „der trifft ihn ja nicht mit der Scheide,
# sondern mit dem Griff“ (Held gegen Grak) und „außer dass die Axt sich völlig verdreht“ (Grak gegen Held); der Kerntest war grün,
# weil die bisherige Messung nur den kleinsten Abstand der ganzen Waffe zum Körper zählt.
#
# Ein Kampf wie im Spiel (kampf/probe.gd, alle auf Auto), Held, Söldner und Gegner als Angreifer. Je Nahangriff wird Bild für Bild
# gemessen; je gezähltem Treffer (Anlass „treffer“ der Ebene, figur.gd waffe_stoppt) am Kontaktbild geprüft:
#   1 luft:     die Waffe ist weiter vom Körper weg, als dem Spiel als knapp berührt gilt
#   2 griff:    Griff, Stiel oder Faust sind näher am Körper als die Klinge (Klinge = was treffen soll: Klinge, Axtkopf, Speerblatt)
#   2b flach:   bei Äxten zeigt die Schneide nicht in Schlagrichtung (auch beim Hieb aus der gehaltenen Lage: Spalte lage)
#   2c dreh:    bei Äxten dreht sich die Waffe im Hieb um ihren eigenen Schaft (die Schneide schlägt um)
#   3           der Körperteil des Ziels wird mitgeschrieben (kein Verstoß)
#   4 tief:     die Waffe geht in irgendeinem Bild des Hiebs zu tief in den Körper. Gewertet wird die wahre Form der Waffe (was im
#               Bild zu sehen ist; Sokrates 22.12., 12:50); daneben steht dieselbe Messung mit den Kapseln, die das Spiel rechnet
# Körper des Ziels: alle Kapseln des Spiels (figur.gd kapseln()) außer Waffenknochen, mit den Dicken aus koerper(). So bleibt die
# Messgrundlage gleich, auch wenn das Spiel Knochen aus koerper() nimmt (1531729b1b: Finger, „leaf“). Zeile TW9_KAPSELN je Ziel.
# Kontaktbild = erstes Bild, in dem das Spiel die Waffe hält (_stopp phase „halt“); hält es nie, das Bild des kleinsten Abstands.
# Grenzwerte und Waffenmaße: tests/treffer_waffe_9.json. Nur Messung, kein Spielcode.
#
# Zeile TW9|Rolle|Figur|Waffe|Hieb|Anlass|Bild|Stelle s|Halt|Abstand|Klinge|Griff|Faust|Teil|Anteil|Körperteil|Kapsel|Schneide|Drehung|
#       tiefste Lücke|deren Bild|deren Phase|Lage|Ziel|Teil an der tiefsten Stelle|tiefste Lücke nach den Kapseln des Spiels|Versatz|Schneide im Schwung|Verstöße
#   Bild zählt wie mess6.gd ab dem Kampfbeginn (Filmbild = Bild + 12); Stelle = Sekunde in der Bewegung; Abstände in m (negativ =
#   darin); Anteil = wo längs der Klinge (0 Beginn, 1 Spitze); Schneide = Kosinus Schneide zu Schlagrichtung (nan = nicht messbar);
#   Drehung = Grad, um die sich die Waffe vom Beginn des Hiebs bis zum Kontaktbild um ihren eigenen Schaft gedreht hat;
#   Schneide im Schwung = derselbe Kosinus im letzten Bild bis zum Kontaktbild, in dem sich die Klinge noch mindestens richtung_min_m
#   je Bild bewegt hat (Gegenprobe: weicht er von „Schneide“ ab, stand die Waffe am Kontaktbild schon fast);
#   Versatz = so weit liegt am Kontaktbild das Ende der Waffe, wie das Spiel sie rechnet (_waffe_kapseln), neben der Spitze im Bild
#   TW9_SPUR=<Figur> gibt dazu jedes Bild ihrer Hiebe aus: TW9_SPUR|Figur|Hieb|Bild|Stelle|Phase|Klinge|Griff|Faust|Schneide|Drehung|
#   Lücke nach den Kapseln des Spiels|deren Körperkapsel|Ziel des Halts|Schlagrichtung im Raum der Waffe (x Schneide, y Schaft, z Blattfläche)
# Schluss: TW9_ENDE|Nahangriffe|gewertet|mit Verstoß|unbekannte Waffen. Exit 0 = kein Verstoß, 1 = Verstoß, 2 = nicht messbar.
# Aufruf (ein Kampf): GEGNER=GRAK SAAT=2 KLASSE=FIGHTER SOELDNER= godot --headless --path godot --fixed-fps 60 -s res://tests/treffer_waffe_9.gd
# Alle Kämpfe mit Auswertung: python tools/sim444/treffer_waffe_9.py <Projektordner godot>
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const HaltMass = preload("res://skripte/halt.gd")
const DATEN := "res://tests/treffer_waffe_9.json"
const KLINGE := "res://regeln/klinge.json"

var d := {}
var luft_m := 0.0
var unbekannt := {}
var gezeigt := {}


func _initialize() -> void:
	_lauf.call_deferred()


func _lies(pfad: String) -> Dictionary:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad)) if FileAccess.file_exists(pfad) else null
	return j if j is Dictionary else {}


func _v(a: Variant) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


func _lauf() -> void:
	d = _lies(DATEN)
	var q: Variant = _lies(String(d.get("luft_aus", [""])[0]))
	for i in range(1, (d.get("luft_aus", []) as Array).size()):
		q = (q as Dictionary).get(d["luft_aus"][i]) if q is Dictionary else null
	if d.is_empty() or not (q is float or q is int):
		print("TW9 nicht messbar: %s oder der Wert luft_aus fehlt" % DATEN)
		quit(2)
		return
	luft_m = float(q)
	print("TW9_WERTE|luft_m %.3f (%s)|tief_m %.3f|schneide sauber %.2f flach %.2f" % [luft_m, "/".join(d["luft_aus"]), float(d["tief_m"]), float(d["schneide_sauber"]), float(d["schneide_flach"])])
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
		f.max_hp = int(d["leben"])
		f.hp = int(d["leben"])
		if kf.shown is Dictionary and (kf.shown as Dictionary).has("hp"):
			kf.shown.hp[f.id] = int(d["leben"])
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	var rec := {}
	var lage_vor := {}
	var n := 0
	var zahl := 0
	var gewertet := 0
	var rot := 0
	while n < int(d["bilder"]) and zahl < int(d["hiebe"]):
		await process_frame
		n += 1
		for id: String in kf.figures:
			var f: Variant = kf.figures[id]
			if not is_instance_valid(f) or f.anim == null:
				continue
			var an := String(f.anim.assigned_animation)
			var z: Variant = f.angriff_ziel
			var s: bool = an != "" and an == f.schlag_name and f.lunging() and z != null and is_instance_valid(z)
			if rec.has(id) and not s:
				var e := _werten(rec[id])
				rec.erase(id)
				zahl += 1
				gewertet += 1 if e[0] else 0
				rot += 1 if e[1] else 0
			# gehaltene Lage (ausholen.gd: Axt oben seit der Ansage, Lauern): gilt für den Hieb, der im nächsten Bild beginnt
			var haelt: bool = f.ausholer != null and (bool(f.ausholer.an) or bool(f.ausholer.fest))
			if not s:
				lage_vor[id] = haelt
				continue
			var w := _waffe(f)
			if w.is_empty():
				continue
			if not rec.has(id):
				rec[id] = {"rolle": "gegner" if f.fighter.monster != null else ("held" if id == "hero" else "soeldner"), "id": id, "waffe": w["name"],
					"an": an, "anlass": "-", "lage": bool(lage_vor.get(id, false)) or haelt, "ziel": String(z.fighter.id), "spur": [], "kontakt": {}, "nah": {},
					"tief": INF, "tief_n": 0, "tief_phase": "-", "tief_teil": "-", "tief_spiel": INF, "schwung": NAN, "dreh": 0.0, "basis": null, "pruefen": bool(w["def"].get("schneide_pruefen", false))}
			var r: Dictionary = rec[id]
			if f._stopp.has("anlass"):
				r["anlass"] = String(f._stopp["anlass"])
			var b := _bild(f, z, w, r, n)
			if OS.get_environment("TW9_SPUR") == id:
				var sp := _luecke(f._waffe_kapseln(), z.koerper())     # zum Vergleich: Waffe und Körper, wie das Spiel sie für den Halt nimmt
				var sz: Array = z.koerper()[sp[2]] if sp[2] >= 0 else []
				print("TW9_SPUR|%s|%s|%d|%.3f|%s|%.3f|%.3f|%.3f|%.2f|%.0f|%.3f|%s|%s|%s" % [id, an, n, b["t"], String(f._stopp.get("phase", "-")), b["klinge"], b["griff"], b["faust"], b["dot"], b["dreh"],
					float(sp[0]), String(sz[3]) if sz.size() > 3 else str(sp[2]), String(f._stopp["ziel"].fighter.id) if f._stopp.has("ziel") and is_instance_valid(f._stopp["ziel"]) else "-",
						"%.2f %.2f %.2f" % [b["weg"].x, b["weg"].y, b["weg"].z]])
			if b["alle"] < r["tief"]:
				r["tief"] = b["alle"]
				r["tief_n"] = n
				r["tief_phase"] = String(f._stopp.get("phase", "-"))
				r["tief_teil"] = String(b["teil"])
			r["tief_spiel"] = minf(float(r["tief_spiel"]), float(b["spiel"]))
			if (r["nah"] as Dictionary).is_empty() or b["alle"] < r["nah"]["alle"]:
				r["nah"] = b
			if (r["kontakt"] as Dictionary).is_empty() and String(f._stopp.get("phase", "")) == "halt":
				b["halt"] = true
				r["kontakt"] = b
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		if m.outcome != "ONGOING":
			break
		kf.go_on()
	for id: String in rec:
		var e := _werten(rec[id])
		zahl += 1
		gewertet += 1 if e[0] else 0
		rot += 1 if e[1] else 0
	print("TW9_ENDE|%d|%d|%d|%s" % [zahl, gewertet, rot, ",".join(unbekannt.keys())])
	quit(2 if not unbekannt.is_empty() else (1 if rot > 0 else 0))


## die Waffe, mit der [f] schlägt: {name, def (Strecken im Raum des Modells), tr (dieser Raum in der Welt), seite}; leer ohne Waffe
func _waffe(f: Variant) -> Dictionary:
	for at: Variant in f.find_children("*", "BoneAttachment3D", true, false):
		var was := String(at.get_meta("was", ""))
		var seite := "_l" if String(at.bone_name).ends_with("_l") else "_r"
		if f.fighter.monster == null:
			if was == "" or was.contains("shield") or at.get_child_count() == 0 or not (at.get_child(0) is Node3D):
				continue
			if not (d["held"] as Dictionary).has(was):
				if not was.contains("bow"):
					_fremd(was)
				continue
			return {"name": was, "def": _held_def(was), "tr": (at.get_child(0) as Node3D).global_transform, "seite": seite}
		for mm: Variant in at.find_children("Waffe", "MeshInstance3D", true, false):
			if not mm.visible:
				continue
			var key := "%s:%s" % [f._gob_art(), f._gob_kit()]
			var def: Dictionary = (d["gegner"] as Dictionary).get(key, {})
			if def.has("wie"):
				def = d["gegner"][def["wie"]]
			if def.is_empty():
				_fremd(key)
				continue
			return {"name": key, "def": def, "tr": mm.global_transform, "seite": seite}
	return {}


func _fremd(key: String) -> void:
	if not unbekannt.has(key):
		unbekannt[key] = true
		print("TW9_UNBEKANNT|%s|keine Maße in %s" % [key, DATEN])


## Waffe eines Helden: Spitze, Schneide und Unterkante aus regeln/halt.json, Halbmesser der Klinge aus regeln/klinge.json
var _held_defs := {}
func _held_def(was: String) -> Dictionary:
	if not _held_defs.has(was):
		var e: Dictionary = d["held"][was]
		var h: Dictionary = HaltMass.gegenstand(was)
		var hm: Dictionary = _lies(KLINGE).get("halbmesser_m", {})
		var kv := float(e["klinge_von_m"])
		var achse: Vector3 = h["achse"]
		var g: Vector3 = h["griff"]
		var griff := [[g - achse * float(h["unten"]), g + achse * kv, float(e["griff_r_m"])]]
		if e.has("quer_m"):
			var qv: Vector3 = (h["vorn"] as Vector3) * float(e["quer_m"])
			griff.append([g + achse * float(e["quer_y_m"]) - qv, g + achse * float(e["quer_y_m"]) + qv, float(e["quer_r_m"])])
		_held_defs[was] = {"griff": griff, "klinge": [[g + achse * kv, h["spitze"], float(hm.get(was, e.get("klinge_r_m", 0.0)))]],
			"schneide": h["vorn"], "zweischneidig": bool(e.get("zweischneidig", false)), "stich": bool(e.get("stich", false)),
			"schneide_pruefen": bool(e.get("schneide_pruefen", false))}
	return _held_defs[was]


## Strecken [liste] aus dem Raum des Modells in die Welt
func _welt(liste: Array, tr: Transform3D) -> Array:
	var sk := absf(tr.basis.get_scale().x)
	var out := []
	for c: Array in liste:
		out.append([tr * (c[0] if c[0] is Vector3 else _v(c[0])), tr * (c[1] if c[1] is Vector3 else _v(c[1])), float(c[2]) * sk])
	return out


## Körper des Ziels als [a, b, r, Name]: koerper() des Spiels ohne Waffenknochen, dazu jede Kapsel aus kapseln(), die dort fehlt
func _koerper(z: Variant) -> Array:
	var out := []
	var da := {}
	var dazu := []
	var ks: Array = z.koerper()
	for i in ks.size():
		var c: Array = ks[i]
		var nm := String(c[3]) if c.size() > 3 else (String(z.MENSCH_KAPSELN[i][1]) if ks.size() == (z.MENSCH_KAPSELN as Array).size() else "?")
		if _hat(nm, d["kein_koerper"]):
			continue
		da[nm] = true
		out.append([c[0], c[1], float(c[2]), nm])
	if z.fighter.monster != null:
		for c: Array in z.kapseln():
			if c.size() > 3 and not da.has(String(c[3])) and not _hat(String(c[3]), d["kein_koerper"]):
				out.append([c[0], c[1], float(c[2]), String(c[3])])
				dazu.append(String(c[3]))
	var id := String(z.fighter.id)
	if not gezeigt.has(id):
		gezeigt[id] = true
		print("TW9_KAPSELN|%s|%s|koerper() %d|gemessen %d|dazu aus kapseln(): %s" % [id, "%s:%s" % [z._gob_art(), z._gob_kit()] if z.fighter.monster != null else "mensch",
			ks.size(), out.size(), ",".join(dazu) if not dazu.is_empty() else "-"])
	return out


## Faust des Angreifers an der Waffe: Unterarm bis Handgelenk und Finger der Seite [seite]
func _faust(f: Variant, seite: String) -> Array:
	var out := []
	var ks: Array = f.kapseln()
	for i in ks.size():
		var c: Array = ks[i]
		var nm := String(c[3]) if c.size() > 3 else (String(f.MENSCH_KAPSELN[i][1]) if ks.size() == (f.MENSCH_KAPSELN as Array).size() else "?")
		if nm.ends_with(seite) and _hat(nm, d["hand_knochen"]):
			out.append([c[0], c[1], float(c[2])])
	return out


func _hat(nm: String, woerter: Array) -> bool:
	for w: String in woerter:
		if nm.to_lower().contains(w):
			return true
	return false


## kleinste Lücke der Strecken [a] zu den Kapseln [b]: [Lücke, Nummer in a, Nummer in b, Punkt auf a]
func _luecke(a: Array, b: Array) -> Array:
	var best := [INF, -1, -1, Vector3.ZERO]
	for i in a.size():
		for j in b.size():
			var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(a[i][0], a[i][1], b[j][0], b[j][1])
			var l: float = pq[0].distance_to(pq[1]) - float(a[i][2]) - float(b[j][2])
			if l < best[0]:
				best = [l, i, j, pq[0]]
	return best


## ein Bild des Hiebs: Lücken von Klinge, Griff und Faust zum Körper des Ziels, Körperteil, Schneide zur Schlagrichtung
func _bild(f: Variant, z: Variant, w: Dictionary, r: Dictionary, n: int) -> Dictionary:
	var def: Dictionary = w["def"]
	var tr: Transform3D = w["tr"]
	var ziel := _koerper(z)
	var kl := _welt(def["klinge"], tr)
	var lk := _luecke(kl, ziel)
	var lg := _luecke(_welt(def["griff"], tr), ziel)
	var lf := _luecke(_faust(f, w["seite"]), ziel)
	var b := {"n": n, "t": float(f.anim.current_animation_position), "halt": false, "klinge": float(lk[0]), "griff": float(lg[0]), "faust": float(lf[0]),
		"alle": minf(float(lk[0]), minf(float(lg[0]), float(lf[0]))), "spiel": INF, "versatz": NAN, "weg": Vector3.ZERO, "kapsel": String(ziel[lk[2]][3]) if lk[2] >= 0 else "-", "anteil": 0.0, "dot": NAN, "dreh": 0.0}
	# dieselbe Messung mit der Waffe, wie das Spiel sie rechnet; Versatz ihres Endes zur Spitze im Bild
	var sw: Array = f._waffe_kapseln()
	if not sw.is_empty():
		b["spiel"] = float(_luecke(sw, ziel)[0])
		var kz: Array = def["klinge"][(def["klinge"] as Array).size() - 1]
		var spitze: Vector3 = tr * (kz[1] if kz[1] is Vector3 else _v(kz[1]))
		var vs := INF
		for c: Array in sw:
			vs = minf(vs, minf((c[0] as Vector3).distance_to(spitze), (c[1] as Vector3).distance_to(spitze)))
		b["versatz"] = vs
	b["teil"] = "klinge" if b["klinge"] <= minf(b["griff"], b["faust"]) else ("griff" if b["griff"] <= b["faust"] else "faust")
	var nahe: Array = [lk, lg, lf][["klinge", "griff", "faust"].find(b["teil"])]
	b["kapsel_nah"] = String(ziel[nahe[2]][3]) if nahe[2] >= 0 else "-"
	# Anteil längs der Klinge: Höhe des nächsten Punkts zwischen dem Beginn der ersten und dem Ende der letzten Klingenstrecke
	var lok: Vector3 = tr.affine_inverse() * (lk[3] as Vector3)
	var k0: Array = def["klinge"][0]
	var y0: float = (k0[0] as Vector3).y if k0[0] is Vector3 else float(k0[0][1])
	var y1 := y0
	for c: Array in def["klinge"]:
		y1 = maxf(y1, (c[1] as Vector3).y if c[1] is Vector3 else float(c[1][1]))
	b["anteil"] = clampf((lok.y - y0) / maxf(y1 - y0, 0.001), 0.0, 1.0)
	# Schlagrichtung: Weg dieses Klingenpunkts über die letzten Bilder
	var spur: Array = r["spur"]
	for i in range(spur.size() - 1, -1, -1):
		var weg: Vector3 = (lk[3] as Vector3) - (spur[i] as Transform3D) * lok
		if weg.length() >= float(d["richtung_min_m"]):
			var sch: Vector3 = (tr.basis * (def["schneide"] if def["schneide"] is Vector3 else _v(def["schneide"]))).normalized()
			var c := sch.dot(weg.normalized())
			b["dot"] = absf(c) if bool(def.get("zweischneidig", false)) else c
			b["weg"] = tr.basis.orthonormalized().inverse() * weg.normalized()
			break
	if not spur.is_empty():
		var weg1: Vector3 = (lk[3] as Vector3) - (spur[spur.size() - 1] as Transform3D) * lok
		if weg1.length() >= float(d["richtung_min_m"]):
			var sch1: Vector3 = (tr.basis * (def["schneide"] if def["schneide"] is Vector3 else _v(def["schneide"]))).normalized()
			var c1 := sch1.dot(weg1.normalized())
			r["schwung"] = absf(c1) if bool(def.get("zweischneidig", false)) else c1
	b["schwung"] = float(r["schwung"])
	# Verdrehung um den Schaft: Anteil der Drehung der Waffe seit dem vorigen Bild um ihre eigene Achse (+Y), aufsummiert seit Beginn
	var jetzt := tr.basis.orthonormalized()
	if r["basis"] != null:
		var q := ((r["basis"] as Basis).inverse() * jetzt).get_rotation_quaternion()
		r["dreh"] += rad_to_deg(wrapf(2.0 * atan2(q.y, q.w), -PI, PI))
	r["basis"] = jetzt
	b["dreh"] = float(r["dreh"])
	spur.append(tr)
	if spur.size() > int(d["richtung_bilder"]):
		spur.pop_front()
	return b


func _teil(kapsel: String) -> String:
	for e: Array in d["koerperteile"]:
		if _hat(kapsel, e[1]):
			return String(e[0])
	return "?"


## Zeile TW9 je Nahangriff; [gewertet, mit Verstoß]
func _werten(r: Dictionary) -> Array:
	var k: Dictionary = r["kontakt"] if not (r["kontakt"] as Dictionary).is_empty() else r["nah"]
	if k.is_empty():
		return [false, false]
	var zaehlt: bool = String(r["anlass"]) in (d["gewertet"] as Array)
	var v := []
	if zaehlt:
		if k["alle"] > luft_m:
			v.append("luft")
		elif k["teil"] != "klinge":
			v.append("griff")
		if bool(r["pruefen"]) and not is_nan(k["dot"]) and k["dot"] < float(d["schneide_flach"]):
			v.append("flach")
		if bool(r["pruefen"]) and absf(k["dreh"]) > float(d["dreh_grad"]):
			v.append("dreh")
		if r["tief"] < -float(d["tief_m"]):
			v.append("tief")
	print("TW9|%s|%s|%s|%s|%s|%d|%.3f|%d|%.3f|%.3f|%.3f|%.3f|%s|%.2f|%s|%s|%.2f|%.0f|%.3f|%d|%s|%d|%s|%s|%.3f|%.3f|%.2f|%s" % [r["rolle"], r["id"], r["waffe"], r["an"], r["anlass"],
		k["n"], k["t"], 1 if k["halt"] else 0, k["alle"], k["klinge"], k["griff"], k["faust"], k["teil"], k["anteil"], _teil(k["kapsel_nah"]), k["kapsel_nah"],
		k["dot"], k["dreh"], r["tief"], r["tief_n"], r["tief_phase"], 1 if r["lage"] else 0, r["ziel"], r["tief_teil"], r["tief_spiel"], k["versatz"], k["schwung"], ",".join(v) if not v.is_empty() else "-"])
	return [zaehlt, not v.is_empty()]
