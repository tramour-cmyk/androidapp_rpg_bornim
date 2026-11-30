# 1570 (Chef 12.11.: „Jeder, dem ich eine Ausrüstung Umhang gebe, kann Umhang tragen“; 18.11.: „ich bin auch für die Systemlösung“;
# Neins 861 „links … riesen Beule“, 1676 „rechte Armseite … überdeckt … bekleckst“): jeder Held je Herkunft M/W mit angelegtem
# Umhang, auf den Netzen des Spiels (HeldFigur.baue wie Welt und Kampf), drei Prüfungen je Bild:
#  BEULE (2126): Umhangecken zwischen Hüfte und Achsel, die seitlich weiter als BEULE_MARGE über die Körperbreite hinausragen. Körperbreite
#    je Seite: Rumpf und Oberarm in derselben Höhe im selben Bild oder, wenn größer, ihre Breite in „Stehen“ (Schulter und hängender
#    Oberarm: dort hängt der breite Umhang, den der Chef am 30.11., 07:42 behalten will). Die Regel von 1570 (nur Rumpf und Oberarm im
#    selben Bild) verlangt einen schmalen Umhang: an main steht der breite schon im Stand 15-20 cm über dem Rumpf in Hüfthöhe; ihr Wert
#    steht weiter in der Zeile („über Rumpf allein“). Ein gehobener Arm zählt nicht mit, eine Flanke, die ihm folgt, ist eine Beule.
#  UNTERARM: sichtbare Ecken von Unterarm und Hand (Gewicht lowerarm/hand/Finger), deren Strahl zur Spielkamera zuerst den Umhang trifft
#    (Welt: Blick 30 Grad von oben, von vorn, schräg vorn und von der Seite des Arms; Kampf: Spielkamera 25 Grad von hinten, nur die Beule und das
#    Durchstechen zählen dort, hinten deckt der Umhang den Arm zu Recht).
#  DURCH: wie durchstich_1631 (Grundlage), nur Paare mit dem Umhang (Körper und Kleidung durch den Umhang oder Umhang durch sie).
# Welt: Gehen mit Zweihänder (Gehen_axt) und ohne (Gehen); Kampf: Kampfbewegungen wie kampf/figur.gd _kaufheld (SS_IdleCombat, Hieb, Abwehr: Handaxt und
# Schild). Rot (Ende 1), wenn eine Zahl über ihrer Grenze liegt: BEULE 0, UNTERARM GRENZE_ARM; DURCH nicht über dem Wert an main
# (umhang_1570.json, gemessen am Stand vor 1570 mit den Kaufmodellen des Bauservers, Spielraum wie durchstich_1631 spielraum).
# 2126: Raster 5 Völker x M/W x 3 Staturen x 5 Herkünfte, dazu Rennen, Ruhe_Trinken, Ruhe_Greifen und die Leute mit Umhang; je Volk Zeile SUMME1570.
# Run: godot --headless --path godot -s res://tests/umhang_1570.gd [-- --nur=<Herkunft> --volk=<Volk> --g=m|w --statur=<Statur> --teil=<k>/<n>]   (ohne Kaufdateien „ohne Kauf“, 0)
extends SceneTree

const BILDER := 6
const ZELLE := 0.04
const WEIT := 0.08
const DURCH_WEIT := 0.03
const DURCH_MIN := 0.005
const RAND_WEIT := 0.03
const BEULE_MARGE := 0.05     # m über die Körperbreite (Stofflage, Falte)
const GRENZE_ARM := 0         # Ecken von Unterarm/Hand unter dem Umhang (Welt, Blick von vorn bis seitlich)
const MAIN_DURCH := "res://tests/umhang_1570.json"   # je „Herkunft G Ort Bewegung“: durch am Stand vor 1570
const UMHANG_FORM := ["umhang_weicht_", "umhang_bein_"]   # skripte/umhang_hang.gd FORM, FORM_BEIN (2126): Namensanfang
const AUSSER := ["Eye", "Brow", "Hair", "Haar", "Bart", "Beard", "Lash", "Teeth", "Tongue"]
const HERKUENFTE := ["Wachsoldat", "Zauberlehrling", "Jägerkind", "Klosterschüler", "Wanderer"]
const VOELKER := ["Mensch", "Elf", "Zwerg", "Hügelvolk", "Orkblütiger"]   # wie voelker_431.gd
# mit Zweihänder (tragen.gd GANG_ZWEI), ohne Waffe (1676: Schankraum, Waffe abgelegt), Rennen, Trinken und Greifen (2126)
const WELT := ["Gehen_axt", "Gehen", "Rennen", "Ruhe_Trinken", "Ruhe_Greifen"]
const KAMPF := ["SS_IdleCombat", "Hieb", "Abwehr"]
const RUMPF := ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "neck_02", "clavicle_l", "clavicle_r", "upperarm_l", "upperarm_r", "thigh_l", "thigh_r"]
const FINGER := ["thumb", "index", "middle", "ring", "pinky"]

var fehler := 0
var _posen: Array = []
var _warte := false
var netz_lage := PackedInt32Array()
var zeilen := []
var main_durch := {}
var mess_durch := {}   # dieser Lauf, Zeile MAIN1570 (an main gemessen: Inhalt von umhang_1570.json)
var ablage := ""
var summe := {}        # je Volk: Fälle, Beule, Unterarm, Durchstechen über main

func _initialize() -> void:
	_lauf.call_deferred()

static func ist_umhang(n: String) -> bool:
	return n.begins_with("Kleid_CLOAK") or n.begins_with("Teil_UMHANG")

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("UMHANG1570 ohne Kauf, 0 Fehler")
		quit(0)
		return
	if FileAccess.file_exists(MAIN_DURCH):
		var j = JSON.parse_string(FileAccess.get_file_as_string(MAIN_DURCH))
		if j is Dictionary: main_durch = j
	var nur := ""; var nur_volk := ""; var nur_g := ""; var nur_statur := ""; var teil := 0; var teile := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = a.substr(6)
		if a.begins_with("--volk="): nur_volk = a.substr(7)
		if a.begins_with("--g="): nur_g = a.substr(4)
		if a.begins_with("--statur="): nur_statur = a.substr(9)
		if a.begins_with("--ablage="): ablage = a.substr(9)   # Ecken je Bild als Rohdaten (Ursachensuche)
		# 2126 Vergleich: Umhang wie main (ohne skripte/umhang_hang.gd); am Stand main ohne Wirkung
		if a == "--alt" and ResourceLoader.exists("res://skripte/umhang_hang.gd"): load("res://skripte/umhang_hang.gd").set("aus", true)
		if a.begins_with("--teil="): teil = int(a.substr(7).get_slice("/", 0)); teile = maxi(1, int(a.substr(7).get_slice("/", 1)))
	var t0 := Time.get_ticks_msec()
	var nr := -1
	# 2126: ganzes Raster, 5 Völker x M/W x 3 Staturen x 5 Herkünfte (Volk und Statur wie voelker_431.gd)
	for v in VOELKER:
		if nur_volk != "" and not v.begins_with(nur_volk): continue
		var vm := HeldFigur.volk_modell(v)
		for h in HERKUENFTE:
			if nur != "" and not h.begins_with(nur): continue
			for g in ["m", "w"]:
				if nur_g != "" and g != nur_g: continue
				if not HeldFigur.da(h, g): continue
				for st in HeldFigur.STATUREN:
					if nur_statur != "" and st != nur_statur: continue
					nr += 1
					if nr % teile != teil: continue
					var hw := BrsHeld.fuer_spiel("Test", v, h)
					var aus_sehen := HeldFigur.vorgabe(h, g, vm)
					aus_sehen["statur"] = st
					var kopf := "%s %s %s %s" % [v, h, g.to_upper(), st]
					# Welt: Zweihänder, keine Nebenhand
					var aus := hw.ausruestung.duplicate()
					aus["CLOAK"] = {"base": "cloak"}; aus["MAIN_HAND"] = {"base": "greatsword"}; aus.erase("OFF_HAND")
					var m := HeldFigur.baue({"herkunft": h, "volk": vm, "aussehen": aus_sehen, "ausruestung": aus}, [])
					if m != null: await _figur(kopf + " Welt", v, m, WELT, false)
					# Kampf: wie _kaufheld (ohne Ausrüstung unterwegs), Handaxt und Schild halten die Kampfbewegungen
					var ak := hw.ausruestung.duplicate(); ak["CLOAK"] = {"base": "cloak"}
					var mk := HeldFigur.baue({"herkunft": h, "volk": vm, "aussehen": aus_sehen, "ausruestung": {}, "kleid": ak}, [])
					if mk != null:
						_kampf_bewegungen(mk)
						await _figur(kopf + " Kampf", v, mk, KAMPF, true)
	# Leute mit Umhang (Kaufkörper, 475): ihre Ruhebewegungen
	if nur == "" and nur_g == "" and nur_statur == "" and (nur_volk == "" or nur_volk == "Leute"):
		var d := DirAccess.open("res://daten")
		for f in (d.get_files() if d else PackedStringArray()):
			if not (f.begins_with("held_L_") and f.ends_with(".bin")): continue
			nr += 1
			if nr % teile != teil: continue
			var id := f.trim_prefix("held_L_").get_slice("_", 0)
			var m := HeldFigur.person(id, [])
			if m == null: continue
			var ruhe := []
			for r in HeldFigur.ruhe_von(id):
				if r not in ruhe: ruhe.append(r)
			await _figur("L_" + id, "Leute", m, ruhe, false, true)
	for z in zeilen: print(z)
	print("MAIN1570 " + JSON.stringify(mess_durch))
	for v in summe:
		var s: Dictionary = summe[v]
		print("SUMME1570 %s: %d Fälle, Beule %d, Unterarm %d, Durchstechen über main %d, durch gesamt %d (main %d)" % [v, s["n"], s["beule"], s["arm"], s["ueber"], s["durch"], s["main"]])
	print("UMHANG1570 %d s" % ((Time.get_ticks_msec() - t0) / 1000))
	print("UMHANG1570 %d Fehler" % fehler)
	quit(1 if fehler else 0)

# Kampfbewegungen auf die Figur wie kampf/figur.gd _kaufheld
func _kampf_bewegungen(m: Node3D) -> void:
	var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var sc := Gebiet.lade_glb("res://daten/kampf-bewegungen.bin")
	if sc == null or ap == null or sk == null: return
	var ap0 := Gebiet.finde(sc, "AnimationPlayer") as AnimationPlayer
	var f := sk.get_bone_rest(sk.find_bone("pelvis")).origin.length() / HeldFigur.bew_becken
	var pfad := str(HeldFigur._pfad(m, sk))
	var lib := ap.get_animation_library("")
	for n in KAMPF:
		if not ap0.has_animation(n): continue
		var an := ap0.get_animation(n).duplicate(true) as Animation
		for t in range(an.get_track_count() - 1, -1, -1):
			var bn := String(an.track_get_path(t)).get_slice(":", 1)
			an.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
			var ty := an.track_get_type(t)
			if ty == Animation.TYPE_SCALE_3D or (ty == Animation.TYPE_POSITION_3D and bn not in ["pelvis", "root"]) or sk.find_bone(bn) < 0:
				an.remove_track(t)
			elif ty == Animation.TYPE_POSITION_3D:
				for i in an.track_get_key_count(t): an.track_set_key_value(t, i, an.track_get_key_value(t, i) * f)
		if lib.has_animation(n): lib.remove_animation(n)
		lib.add_animation(n, an)
	sc.free()

# ---- eine Figur ------------------------------------------------------------------------------------------------------------------

func _figur(name: String, volk: String, m: Node3D, bewegungen: Array, kampf: bool, still := false) -> void:
	root.add_child(m)
	await process_frame
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if sk == null or ap == null:
		m.queue_free()
		return
	var netz := _sammle(sk)
	if netz.is_empty() or not (netz["umhang"] as Dictionary).values().has(true):
		if not still:
			print("FEHLER %s: kein Umhang sichtbar" % name)
			fehler += 1
		m.queue_free()
		return
	if not summe.has(volk): summe[volk] = {"n": 0, "beule": 0, "arm": 0, "ueber": 0, "durch": 0, "main": 0}
	var sm: Dictionary = summe[volk]
	netz_lage = netz["lage"]
	var um: Dictionary = netz["umhang"]   # Lage -> ist Umhang
	var rest := []
	for i in sk.get_bone_count(): rest.append(sk.get_bone_global_rest(i))
	var lage0 := _ruhelage(netz, rest)
	var V0: PackedVector3Array = lage0[0]
	var N0: PackedVector3Array = lage0[1]
	var gitter0 := _gitter(V0, netz["tri"])
	var deckt := {}
	for i in V0.size():
		var h := _strahl(V0, netz, gitter0, V0[i] + N0[i] * 0.001, N0[i], WEIT, netz["lage"][i], false)
		if h[0] >= 0 and (um.get(h[1], false) or um.get(netz["lage"][i], false)): deckt[i] = h[1]
	sk.skeleton_updated.connect(_nach_update.bind(sk))
	var haltung: Node = null
	for c in sk.get_children():
		if c is HeldFigur.Haltung: haltung = c
	ap.speed_scale = 0.0
	# 2126: Körperbreite in „Stehen“ (Bild 0), Bezug der Beule
	var ref_breit := [0.0, 0.0]
	if ap.has_animation("Stehen"):
		ap.play("Stehen", 0.0)
		ap.seek(0.0, true)
		if haltung:
			haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
		_posen = []
		_warte = true
		await process_frame
		await process_frame
		if not _posen.is_empty():
			_dyn(netz)
			ref_breit = _schulter(netz, _haut(netz, _posen)[0], _posen, sk)
	for bew in bewegungen:
		if not ap.has_animation(bew):
			print("FEHLER %s: Bewegung %s fehlt" % [name, bew])
			fehler += 1
			continue
		var an := ap.get_animation(bew)
		var beule := 0; var beule_cm := 0.0; var beule_wo := ""; var rumpf_cm := 0.0
		var arm := {"l": 0, "r": 0}; var durch := 0; var wo_d := {}
		for b in BILDER:
			ap.play(bew, 0.0)
			ap.seek(an.length * float(b) / float(BILDER), true)
			if haltung:
				haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
			_posen = []
			_warte = true
			await process_frame
			await process_frame
			if _posen.is_empty(): continue
			_dyn(netz)
			var lage := _haut(netz, _posen)
			var V: PackedVector3Array = lage[0]
			var N: PackedVector3Array = lage[1]
			if ablage != "": _ablegen("%s %s %d" % [name, bew, b], V, netz)
			var gitter := _gitter(V, netz["tri"])
			# BEULE
			var bl := _beule(netz, V, _posen, sk, ref_breit)
			rumpf_cm = maxf(rumpf_cm, float(bl[3]) * 100.0)
			if int(bl[0]) > beule or (beule == 0 and float(bl[1]) * 100.0 > beule_cm): beule = int(bl[0]); beule_cm = float(bl[1]) * 100.0; beule_wo = String(bl[2]) + " Bild %d" % b
			# UNTERARM (nur Welt)
			if not kampf:
				for s in ["l", "r"]:
					arm[s] = maxi(arm[s], _arm_bedeckt(netz, V, N, gitter, s))
			# DURCH
			var rand := _rand_gitter(V, netz["rand"])
			var n := 0
			for i in deckt:
				var l: int = deckt[i]
				var h := _strahl(V, netz, gitter, V[i] - N[i] * 0.001, -N[i], DURCH_WEIT, l, true)
				if h[0] < 0 or h[2] < DURCH_MIN: continue
				if _nah_rand(rand, V, h[3], l): continue
				n += 1
				var wk := "%s>%s %.1f" % [netz["lname"][netz["lage"][i]], netz["lname"][l], V[i].y]
				wo_d[wk] = wo_d.get(wk, 0) + 1
			durch = maxi(durch, n)
		var z := "UMHANG1570 %s %s: Beule %d Ecken (bis %.1f cm, %s; über Rumpf allein %.1f cm), Unterarm unter Umhang links %d rechts %d, durch %d" % [name, bew, beule, beule_cm, beule_wo, rumpf_cm, arm["l"], arm["r"], durch]
		var oben := wo_d.keys()
		oben.sort_custom(func(x, y): return wo_d[x] > wo_d[y])
		z += "  " + ", ".join(oben.slice(0, 4).map(func(x): return "%s: %d" % [x, wo_d[x]]))
		zeilen.append(z)
		print(z)
		mess_durch["%s %s" % [name, bew]] = durch
		sm["n"] += 1; sm["durch"] += durch
		if beule > 0: sm["beule"] += 1
		if arm["l"] > GRENZE_ARM or arm["r"] > GRENZE_ARM: sm["arm"] += 1
		if beule > 0:
			print("FEHLER %s %s: Flanke %.1f cm über Körperbreite (%d Ecken)" % [name, bew, beule_cm, beule])
			fehler += 1
		if arm["l"] > GRENZE_ARM or arm["r"] > GRENZE_ARM:
			print("FEHLER %s %s: Umhang über dem Unterarm (links %d, rechts %d Ecken)" % [name, bew, arm["l"], arm["r"]])
			fehler += 1
		var gd := int(main_durch.get("%s %s" % [name, bew], 0))
		sm["main"] += gd
		if durch > gd + maxi(2, ceili(gd * 0.02)): sm["ueber"] += 1
		if durch > gd + maxi(2, ceili(gd * 0.02)):
			print("FEHLER %s %s: %d Ecken stechen durch (Umhang), an main %d" % [name, bew, durch, gd])
			fehler += 1
	sk.skeleton_updated.disconnect(_nach_update)
	m.queue_free()
	await process_frame

# Ursachensuche: Ecken (x, y, z als float32), Art je Ecke und Dreiecke eines Bildes in <ablage>/<Name>.v/.a/.t
func _ablegen(name: String, V: PackedVector3Array, netz: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ablage)
	var f := FileAccess.open(ablage.path_join(name.replace(" ", "_") + ".v"), FileAccess.WRITE)
	f.store_buffer(V.to_byte_array())
	f = FileAccess.open(ablage.path_join(name.replace(" ", "_") + ".a"), FileAccess.WRITE)
	f.store_buffer(netz["art"])
	f = FileAccess.open(ablage.path_join(name.replace(" ", "_") + ".t"), FileAccess.WRITE)
	f.store_buffer((netz["tri"] as PackedInt32Array).to_byte_array())

func _nach_update(sk: Skeleton3D) -> void:
	if not _warte: return
	_warte = false
	_posen = []
	for i in sk.get_bone_count(): _posen.append(sk.get_bone_global_pose(i))

# Körperbreite in „Stehen“ [links, rechts, beide gleich]: größter Abstand von Rumpf und Oberarm (Art 1, ab dem Becken aufwärts) von der Mitte,
# quer zur Schulterlinie; dort hängt ein breiter Umhang
func _schulter(netz: Dictionary, V: PackedVector3Array, posen: Array, sk: Skeleton3D) -> Array:
	var bp := sk.find_bone("pelvis"); var bl := sk.find_bone("upperarm_l"); var br := sk.find_bone("upperarm_r")
	if bp < 0 or bl < 0 or br < 0: return [0.0, 0.0]
	var quer := ((posen[bl] as Transform3D).origin - (posen[br] as Transform3D).origin)
	quer.y = 0.0
	quer = quer.normalized()
	var mitte := ((posen[bl] as Transform3D).origin + (posen[br] as Transform3D).origin) * 0.5
	var y0 := (posen[bp] as Transform3D).origin.y
	var art: PackedByteArray = netz["art"]
	var r := [0.0, 0.0]
	for i in V.size():
		if art[i] != 1 or V[i].y < y0: continue
		var x := (V[i] - mitte).dot(quer)
		if x > 0: r[0] = maxf(r[0], x)
		else: r[1] = maxf(r[1], -x)
	# beide Seiten gleich (die breitere): der Körper ist gleich gebaut, nur die Arme hängen in „Stehen“ ungleich
	var b: float = maxf(r[0], r[1])
	return [b, b]

# Beule (2126): Umhangecken zwischen Hüfte und Achsel, seitlich weiter als BEULE_MARGE über der Körperbreite. Körperbreite je Seite: die
# größere aus Rumpf und Oberarm in derselben Höhe in diesem Bild und der Breite in „Stehen“ (ref, _schulter). Gemessen quer zur
# Schulterlinie und quer zur Hüftlinie, es zählt der kleinere Überstand (dreht der Rumpf gegen das Becken, ragt die gerade hängende
# Bahn nur in einem der beiden Rahmen scheinbar hinaus; ein Flügel am gehobenen Arm in beiden)
# -> [Ecken über BEULE_MARGE, größter Überstand, Ort, größter Überstand über Rumpf und Oberarm allein (Regel 1570)]
func _beule(netz: Dictionary, V: PackedVector3Array, posen: Array, sk: Skeleton3D, ref: Array) -> Array:
	var bp := sk.find_bone("pelvis"); var bl := sk.find_bone("upperarm_l"); var br := sk.find_bone("upperarm_r")
	var tl := sk.find_bone("thigh_l"); var tr := sk.find_bone("thigh_r")
	if bp < 0 or bl < 0 or br < 0: return [0, 0.0, "", 0.0]
	var pv: Transform3D = posen[bp]
	var paare := [[bl, br]]
	if tl >= 0 and tr >= 0: paare.append([tl, tr])
	var rahmen := []   # [Mitte, quer]
	for pa in paare:
		var q := ((posen[pa[0]] as Transform3D).origin - (posen[pa[1]] as Transform3D).origin)
		q.y = 0.0
		rahmen.append([((posen[pa[0]] as Transform3D).origin + (posen[pa[1]] as Transform3D).origin) * 0.5, q.normalized()])
	var y0 := pv.origin.y
	var y1 := minf((posen[bl] as Transform3D).origin.y, (posen[br] as Transform3D).origin.y) - 0.08   # unter der Achsel
	if y1 <= y0: return [0, 0.0, "", 0.0]
	var bahnen := 8
	var breit := []   # je Rahmen und Bahn [links, rechts] Körper
	for f in rahmen.size():
		var bf := []
		for k in bahnen: bf.append([0.0, 0.0])
		breit.append(bf)
	var art: PackedByteArray = netz["art"]   # 1 Rumpf/Oberarm, 2 Umhang, 3 Unterarm/Hand l, 4 r
	for i in V.size():
		if art[i] != 1: continue
		var p := V[i]
		if p.y < y0 or p.y > y1: continue
		var k := clampi(int((p.y - y0) / (y1 - y0) * bahnen), 0, bahnen - 1)
		for f in rahmen.size():
			var x := (p - (rahmen[f][0] as Vector3)).dot(rahmen[f][1] as Vector3)
			if x > 0: breit[f][k][0] = maxf(breit[f][k][0], x)
			else: breit[f][k][1] = maxf(breit[f][k][1], -x)
	var n := 0; var best := 0.0; var wo := ""; var best_rumpf := 0.0
	for i in V.size():
		if art[i] != 2: continue
		var p := V[i]
		if p.y < y0 or p.y > y1: continue
		var k := clampi(int((p.y - y0) / (y1 - y0) * bahnen), 0, bahnen - 1)
		var ueber := INF; var links := true
		for f in rahmen.size():
			var x := (p - (rahmen[f][0] as Vector3)).dot(rahmen[f][1] as Vector3)
			var sd := 0 if x > 0 else 1
			var u_: float = absf(x) - maxf(float(breit[f][k][sd]), float(ref[sd]))
			if f == 0:
				links = x > 0
				best_rumpf = maxf(best_rumpf, absf(x) - float(breit[f][k][sd]))
			ueber = minf(ueber, u_)
		if ueber > best: best = ueber; wo = "%s %.2f m" % ["links" if links else "rechts", p.y]
		if ueber > BEULE_MARGE: n += 1
	return [n, best, wo, best_rumpf]

# Unterarm: sichtbare Ecken (Normale zur Kamera) von Unterarm/Hand der Seite s, deren Strahl zur Kamera zuerst den Umhang trifft;
# Blick der Spielkamera der Welt (30 Grad von oben) von vorn, schräg vorn und von der Seite dieses Arms (von der anderen Seite und von
# hinten deckt der Umhang den Arm zu Recht); größte Zahl
func _arm_bedeckt(netz: Dictionary, V: PackedVector3Array, N: PackedVector3Array, g: Dictionary, s: String) -> int:
	var art: PackedByteArray = netz["art"]
	var soll := 3 if s == "l" else 4
	var best := 0
	var vz := 1.0 if s == "l" else -1.0   # linke Seite +X
	for gier in [0.0, 45.0 * vz, 90.0 * vz]:
		# zur Kamera: Figur blickt nach +Z; Kamera vorn oben, um gier um die Hochachse gedreht
		var zur := Vector3(0, sin(deg_to_rad(30.0)), cos(deg_to_rad(30.0))).rotated(Vector3.UP, deg_to_rad(gier))
		var n := 0
		for i in V.size():
			if art[i] != soll or N[i].dot(zur) < 0.2: continue
			var h := _strahl_jede(V, netz, g, V[i] + N[i] * 0.002, zur, 0.6, netz["lage"][i])
			if h >= 0 and (netz["umhang"] as Dictionary).get(h, false): n += 1
		best = maxi(best, n)
	return best

# erster Treffer einer anderen Lage (gleich welche Seite) -> Lage oder -1
func _strahl_jede(V: PackedVector3Array, netz: Dictionary, g: Dictionary, von: Vector3, dir: Vector3, weit: float, l: int) -> int:
	var tri: PackedInt32Array = netz["tri"]; var lage: PackedInt32Array = netz["lage"]
	var bis := von + dir * weit
	var best := INF; var bl := -1
	var schritte := int(ceil(weit / (ZELLE * 0.5)))
	var gesehen := {}
	var zellen := {}
	for k in schritte + 1:
		zellen[_zelle(von + dir * (weit * float(k) / float(schritte)))] = true
	for z in zellen:
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					var c := (z as Vector3i) + Vector3i(dx, dy, dz)
					if not g.has(c): continue
					for t in g[c]:
						if gesehen.has(t): continue
						gesehen[t] = true
						var lt := lage[tri[t]]
						if lt == l: continue
						var hit = Geometry3D.segment_intersects_triangle(von, bis, V[tri[t]], V[tri[t + 1]], V[tri[t + 2]])
						if hit == null: continue
						var d := von.distance_to(hit)
						if d < best: best = d; bl = lt
	return bl

# ---- wie durchstich_1631 ---------------------------------------------------------------------------------------------------------

func _sammle(sk: Skeleton3D) -> Dictionary:
	var V := PackedVector3Array(); var N := PackedVector3Array()
	var tri := PackedInt32Array(); var lage := PackedInt32Array()
	var art := PackedByteArray()
	var teile := []
	var lname := []
	var umhang := {}
	var rand := PackedInt32Array()
	var dyn := []
	var ruhe := []
	var knochen := {}
	for i in sk.get_bone_count(): knochen[i] = sk.get_bone_name(i)
	for me_ in sk.find_children("*", "MeshInstance3D", true, false):
		var me := me_ as MeshInstance3D
		if me.skin == null or me.mesh == null or not me.is_visible_in_tree(): continue
		var nm := String(me.name)
		if AUSSER.any(func(x): return x in nm): continue
		var bb := PackedInt32Array(); var bp := []
		for k in me.skin.get_bind_count():
			var bn := me.skin.get_bind_name(k)
			bb.append(sk.find_bone(bn) if bn != "" else me.skin.get_bind_bone(k))
			bp.append(me.skin.get_bind_pose(k))
		for s in me.mesh.get_surface_count():
			var a := me.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ns = a[Mesh.ARRAY_NORMAL]
			var bs = a[Mesh.ARRAY_BONES]; var ws = a[Mesh.ARRAY_WEIGHTS]; var ix = a[Mesh.ARRAY_INDEX]
			if vs.is_empty() or bs == null or ws == null or ns == null: continue
			if ix == null:
				ix = PackedInt32Array(range(vs.size()))
			var formen := me.mesh.surface_get_blend_shape_arrays(s)
			var dyn_hier := []
			if not formen.is_empty():
				vs = vs.duplicate(); ns = (ns as PackedVector3Array).duplicate()
				var basis_v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var basis_n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
				for fi in formen.size():
					var fv: PackedVector3Array = formen[fi][Mesh.ARRAY_VERTEX]
					# 2126: die Korrekturformen des Umhangs (skripte/umhang_hang.gd FORM) setzt das Spiel je Bild; hier merken, _dyn setzt sie je Bild
					if UMHANG_FORM.any(func(x): return String((me.mesh as ArrayMesh).get_blend_shape_name(fi)).begins_with(x)):
						var dl := PackedVector3Array(); dl.resize(vs.size())
						for i in vs.size(): dl[i] = fv[i] - basis_v[i]
						dyn_hier.append([fi, dl])
						continue
					var w := me.get_blend_shape_value(fi)
					if absf(w) < 0.001: continue
					var fn = formen[fi][Mesh.ARRAY_NORMAL]
					for i in vs.size():
						vs[i] += (fv[i] - basis_v[i]) * w
						if fn is PackedVector3Array and not (fn as PackedVector3Array).is_empty(): ns[i] += (fn[i] - basis_n[i]) * w
			var b0 := V.size()
			V.append_array(vs); N.append_array(ns)
			if not dyn_hier.is_empty(): dyn.append([me, b0, dyn_hier])
			# 2126: Ruhebezug (was deckt was, Kantenlängen) eines umgehängten Umhangs ist das Netz vor dem Umhängen (Meta umhang_alt,
			# skripte/umhang_hang.gd): gleiche Ecken und Dreiecke, Bezug damit derselbe wie an main; je Bild zählt das gezeichnete Netz
			if me.has_meta("umhang_alt") and "--ruhe-neu" not in OS.get_cmdline_user_args():
				var am := me.get_meta("umhang_alt") as ArrayMesh
				if am != null and s < am.get_surface_count():
					var aa := am.surface_get_arrays(s)
					var avs: PackedVector3Array = (aa[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
					var ans: PackedVector3Array = (aa[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
					if avs.size() == vs.size() and aa[Mesh.ARRAY_BONES] != null:
						var af := am.surface_get_blend_shape_arrays(s)
						var av0: PackedVector3Array = aa[Mesh.ARRAY_VERTEX]; var an0: PackedVector3Array = aa[Mesh.ARRAY_NORMAL]
						for fi in af.size():
							var fj := me.find_blend_shape_by_name(am.get_blend_shape_name(fi))
							var w := me.get_blend_shape_value(fj) if fj >= 0 else 0.0
							if absf(w) < 0.001: continue
							var fv: PackedVector3Array = af[fi][Mesh.ARRAY_VERTEX]
							var fn = af[fi][Mesh.ARRAY_NORMAL]
							for i in avs.size():
								avs[i] += (fv[i] - av0[i]) * w
								if fn is PackedVector3Array and not (fn as PackedVector3Array).is_empty(): ans[i] += (fn[i] - an0[i]) * w
						ruhe.append([b0, avs, ans, aa[Mesh.ARRAY_BONES], aa[Mesh.ARRAY_WEIGHTS], int(aa[Mesh.ARRAY_BONES].size() / avs.size()), bb, bp])
			var nb := int(bs.size() / vs.size())
			var cloak := ist_umhang(nm)
			# Art je Ecke: Umhang; sonst Unterarm/Hand je Seite, Rumpf/Oberarm (größtes Gewicht)
			for i in vs.size():
				if cloak: art.append(2); continue
				var w_arm := {"l": 0.0, "r": 0.0}; var w_rumpf := 0.0; var w_sum := 0.0
				for k in nb:
					var w: float = ws[i * nb + k]
					if w <= 0.0: continue
					var bi: int = bb[bs[i * nb + k]]
					var bn := String(knochen.get(bi, ""))
					w_sum += w
					for sd in ["l", "r"]:
						if bn.ends_with("_" + sd) and (bn.begins_with("lowerarm") or bn.begins_with("hand") or FINGER.any(func(f): return bn.begins_with(f))):
							w_arm[sd] += w
					if bn in RUMPF: w_rumpf += w
				if w_arm["l"] > 0.5 * w_sum: art.append(3)
				elif w_arm["r"] > 0.5 * w_sum: art.append(4)
				elif w_rumpf > 0.5 * w_sum: art.append(1)
				else: art.append(0)
			var schweiss := {}
			var wid := PackedInt32Array(); wid.resize(vs.size())
			for i in vs.size():
				var key := Vector3i((vs[i] * 10000.0).round())
				if not schweiss.has(key): schweiss[key] = schweiss.size()
				wid[i] = schweiss[key]
			var eltern := PackedInt32Array(range(schweiss.size()))
			for t in range(0, ix.size(), 3):
				var r0 := _wurzel(eltern, wid[ix[t]])
				for q in [1, 2]:
					var r1 := _wurzel(eltern, wid[ix[t + q]])
					if r1 != r0: eltern[r1] = r0
			var stueck := {}
			for i in vs.size():
				var r := _wurzel(eltern, wid[i])
				if not stueck.has(r):
					stueck[r] = lname.size()
					umhang[lname.size()] = cloak
					lname.append("%s#%d" % [nm, stueck.size() - 1])
				lage.append(stueck[r])
			for t in ix.size(): tri.append(b0 + ix[t])
			var kanten := {}
			for t in range(0, ix.size(), 3):
				for q in 3:
					var x := wid[ix[t + q]]; var y := wid[ix[t + (q + 1) % 3]]
					var k := Vector2i(mini(x, y), maxi(x, y))
					kanten[k] = kanten.get(k, 0) + 1
			var am_rand := {}
			for k in kanten:
				if kanten[k] == 1: am_rand[k.x] = true; am_rand[k.y] = true
			for i in vs.size():
				if am_rand.has(wid[i]): rand.append(b0 + i)
			teile.append([b0, vs.size(), bs, ws, nb, bb, bp])
	if V.is_empty(): return {}
	return {"ruhe": ruhe, "dyn": dyn, "V_basis": V.duplicate(), "V": V, "N": N, "tri": tri, "lage": lage, "teile": teile, "lname": lname, "rand": rand, "art": art, "umhang": umhang}

# 2126: Ecken der Netze mit Korrekturform des Umhangs zum Wert dieses Bildes (gemessen wird, was das Spiel zeichnet)
func _dyn(netz: Dictionary) -> void:
	if (netz["dyn"] as Array).is_empty(): return
	var V: PackedVector3Array = netz["V"]; var B: PackedVector3Array = netz["V_basis"]
	for dn in netz["dyn"]:
		var me := dn[0] as MeshInstance3D; var b0: int = dn[1]
		var n := (dn[2][0][1] as PackedVector3Array).size()
		for i in n: V[b0 + i] = B[b0 + i]
		for f in dn[2]:
			var w := me.get_blend_shape_value(int(f[0]))
			if absf(w) < 0.0005: continue
			var dl: PackedVector3Array = f[1]
			for i in n: V[b0 + i] += dl[i] * w
	netz["V"] = V

func _wurzel(e: PackedInt32Array, i: int) -> int:
	while e[i] != i:
		e[i] = e[e[i]]
		i = e[i]
	return i

func _haut(netz: Dictionary, posen: Array) -> Array:
	var V0: PackedVector3Array = netz["V"]; var N0: PackedVector3Array = netz["N"]
	var V := PackedVector3Array(); V.resize(V0.size())
	var N := PackedVector3Array(); N.resize(V0.size())
	for tl in netz["teile"]:
		var b0: int = tl[0]; var anz: int = tl[1]; var bs = tl[2]; var ws = tl[3]; var n: int = tl[4]
		var bb: PackedInt32Array = tl[5]; var bp: Array = tl[6]
		var M := []
		for k in bb.size(): M.append((posen[bb[k]] as Transform3D) * (bp[k] as Transform3D) if bb[k] >= 0 else Transform3D.IDENTITY)
		for i in anz:
			var p := Vector3.ZERO; var q := Vector3.ZERO
			var v := V0[b0 + i]; var nn := N0[b0 + i]
			for k in n:
				var w: float = ws[i * n + k]
				if w <= 0.0: continue
				var t: Transform3D = M[bs[i * n + k]]
				p += (t * v) * w
				q += (t.basis * nn) * w
			V[b0 + i] = p
			N[b0 + i] = q.normalized()
	return [V, N]

# 2126: Ruhelage; Netze mit Ruhebezug (umgehängter Umhang) aus dem Netz vor dem Umhängen
func _ruhelage(netz: Dictionary, rest: Array) -> Array:
	var l := _haut(netz, rest)
	var V: PackedVector3Array = l[0]; var N: PackedVector3Array = l[1]
	for r in netz["ruhe"]:
		var b0: int = r[0]; var vs: PackedVector3Array = r[1]; var ns: PackedVector3Array = r[2]
		var bs = r[3]; var ws = r[4]; var n: int = r[5]; var bb: PackedInt32Array = r[6]; var bp: Array = r[7]
		var M := []
		for k in bb.size(): M.append((rest[bb[k]] as Transform3D) * (bp[k] as Transform3D) if bb[k] >= 0 else Transform3D.IDENTITY)
		for i in vs.size():
			var p := Vector3.ZERO; var q := Vector3.ZERO
			for k in n:
				var w: float = ws[i * n + k]
				if w <= 0.0: continue
				var t: Transform3D = M[bs[i * n + k]]
				p += (t * vs[i]) * w
				q += (t.basis * ns[i]) * w
			V[b0 + i] = p
			N[b0 + i] = q.normalized()
	return [V, N]

func _zelle(p: Vector3) -> Vector3i:
	return Vector3i(floori(p.x / ZELLE), floori(p.y / ZELLE), floori(p.z / ZELLE))

func _gitter(V: PackedVector3Array, tri: PackedInt32Array) -> Dictionary:
	var g := {}
	for t in range(0, tri.size(), 3):
		var a := V[tri[t]]; var b := V[tri[t + 1]]; var c := V[tri[t + 2]]
		var lo := _zelle(Vector3(minf(a.x, minf(b.x, c.x)), minf(a.y, minf(b.y, c.y)), minf(a.z, minf(b.z, c.z))))
		var hi := _zelle(Vector3(maxf(a.x, maxf(b.x, c.x)), maxf(a.y, maxf(b.y, c.y)), maxf(a.z, maxf(b.z, c.z))))
		if (hi - lo).length_squared() > 75: continue
		for x in range(lo.x, hi.x + 1):
			for y in range(lo.y, hi.y + 1):
				for z in range(lo.z, hi.z + 1):
					var k := Vector3i(x, y, z)
					if g.has(k): g[k].append(t)
					else: g[k] = [t]
	return g

func _strahl(V: PackedVector3Array, netz: Dictionary, g: Dictionary, von: Vector3, dir: Vector3, weit: float, l: int, nur: bool) -> Array:
	var tri: PackedInt32Array = netz["tri"]; var lage: PackedInt32Array = netz["lage"]
	var bis := von + dir * weit
	var lo := _zelle(Vector3(minf(von.x, bis.x), minf(von.y, bis.y), minf(von.z, bis.z)))
	var hi := _zelle(Vector3(maxf(von.x, bis.x), maxf(von.y, bis.y), maxf(von.z, bis.z)))
	var best := [-1, -1, INF, Vector3.ZERO]
	var gesehen := {}
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			for z in range(lo.z, hi.z + 1):
				var k := Vector3i(x, y, z)
				if not g.has(k): continue
				for t in g[k]:
					if gesehen.has(t): continue
					gesehen[t] = true
					var lt := lage[tri[t]]
					if nur:
						if lt != l: continue
					elif lt == l: continue
					var a := V[tri[t]]; var b := V[tri[t + 1]]; var c := V[tri[t + 2]]
					var hit = Geometry3D.segment_intersects_triangle(von, bis, a, b, c)
					if hit == null: continue
					var d := von.distance_to(hit)
					if d >= best[2]: continue
					var fn := (b - a).cross(c - a)
					if nur:
						if fn.dot(-dir) <= 0.0: continue
					best = [t, lt, d, hit, fn]
	if not nur and best[0] >= 0 and (best[4] as Vector3).dot(dir) <= 0.0: return [-1, -1, INF, Vector3.ZERO]
	return best

func _rand_gitter(V: PackedVector3Array, rand: PackedInt32Array) -> Dictionary:
	var g := {}
	for i in rand:
		var k := _zelle(V[i])
		if g.has(k): g[k].append(i)
		else: g[k] = [i]
	return g

func _nah_rand(g: Dictionary, V: PackedVector3Array, p: Vector3, l: int) -> bool:
	var c := _zelle(p)
	var r := int(ceil(RAND_WEIT / ZELLE))
	for x in range(c.x - r, c.x + r + 1):
		for y in range(c.y - r, c.y + r + 1):
			for z in range(c.z - r, c.z + r + 1):
				var k := Vector3i(x, y, z)
				if not g.has(k): continue
				for i in g[k]:
					if netz_lage[i] == l and V[i].distance_to(p) < RAND_WEIT: return true
	return false

