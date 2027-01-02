class_name Feuerhaende
extends SkeletonModifier3D
# 11.12. (Chef 07:34 zu Garrick: „Eindüsen am Feuer, Erstocher dem Feuer … Hast du das mit der Kotlin-Version … abgeglichen?“; alt
# MapFolk.kt idleRig WARM, PEER, squatRig STOKE): Arme ueber der laufenden Bewegung, weil kein Kaufpaket das hat (Bildpruefer 11.12.:
# Spell_Double „zeigt ins Leere“, Fixing_Kneeling „kein Stochern“). Wie abwehr.gd: Ober- und Unterarm in Richtungen gedreht, weich
# hinein und hinaus (alt IDLE_EASE_MS 450). Posen:
#   waermen:  beide Haende nah beieinander vor der Brust zum Feuer, reiben aneinander vorbei (alt WARM: rh/lh bei Hoehe 64, vor 19)
#   spaehen:  die rechte Hand flach vor der Stirn, Ellbogen hoch und aussen; der Kopf schwenkt darunter (alt PEER)
#   stochern: der rechte Arm stoesst einen Stock in die Glut vor ihm, kurz und wiederholt (alt STOKE, Stock wie dort)
#   trinken:  ueber Ruhe_Trinken ein Becher in der rechten Hand, der Kopf neigt sich zurueck, wenn die Hand am Mund ist
#   trinken_sitz: W12 (Release-Plan Block A; Chef 23.12., 11:17: Borin soll eine Trinkbewegung bekommen): ueber Sitzen hebt die
#             rechte Hand den Becher an den Mund, der Kopf neigt sich zurueck, dann sinkt die Hand wieder
#   wischen:  W12 (alt PlaceSound: Rowena wischt): ueber Ruhe_Tresen fuehrt die rechte Hand einen Lappen ueber den Tresen vor ihr
#   zuenden:  28.12.: ueber Ruhe_Greifen fuehrt die linke Hand an den Kopf der Wandfackel (feuer), bei jedem Volk (held.gd zuende)
#   braten:   966: der Held haelt am Lagerfeuer ein Stueck Fleisch am Stock in die Glut neben dem Kessel (held.gd hocke, brate)
#   ruehren:  K1-051: die Hand hoch vor dem Kessel, der Stock steil hinein, sein Ende kreist im Sud (spiel.gd braue_am_kessel)
#   schmieden: K1-075: der Hammer erhoben vor dem Amboss (brat_ort: seine Bahn), hiebe() schlaegt einmal zu (spiel.gd flicke_am_amboss)
#   essen:    Chef 28.12., 21:08: der Held fuehrt das gebratene Fleisch zum Mund (held.gd iss), ueber Stehen und Hocken wie trinken_sitz
#             ueber Sitzen. Consume der UAL2 am Bild verworfen: linke Hand leer vors Kinn, eine Sekunde, nur im Stehen
# 11.12. Bildpruefer: Richtungen allein zeigten „ins Leere“ und „Hand an der Nase“; jetzt Zielpunkte mit Ellbogen (zwei Knochen).
# Zahlen in daten/ruhe.json „arme“.

var pose := ""                 # gewuenscht jetzt ("" keine)
var aufrichten_grad := 0.0     # 11.12. (Sokrates 11:12: „liegt fast seitlich am Boden statt zu hocken“): Rumpf in der Hocke aufrichten
var _auf := 0.0
var _nah := 0.0   # trinken: Kopf zurueck, geglaettet (Bildpruefer: Kopf sprang am Ende in 3 Bildern nach vorn)
var koerper: Node3D            # Leute-Knoten: Blickrichtung rotation.y
var feuer := Vector3.INF       # Welt: die Feuerstelle (leute.gd: eine Kachel in Blickrichtung der Karte), INF: vor ihm
var rechts_voll := false       # die rechte Hand hält ein Ding (Aldrics Stab): „ruf_hand“ hebt die linke
var _zeige := ""               # die Pose, die gerade ein- oder ausblendet
var w := 0.0
var t := 0.0
var stock: MeshInstance3D
var stock_glut: MeshInstance3D
var becher: MeshInstance3D
var lappen: MeshInstance3D
# 966 (Bello 28.12., 19:49: „ein sichtbares Stück an der Spitze, vor dem Ring roh, nach gutem Tipp gebräunt, sonst schwarz“)
const FLEISCH := "res://daten/dinge/bratfleisch.bin"   # gekauft (bratfleisch.py); fehlt es, bleibt der leere Stock
var brat_ort := Vector3.INF    # Welt: hier liegt das Fleisch in der Glut
var fleisch: Node3D
var fleisch_stoff: StandardMaterial3D
var fleisch_dreh := 0.0        # um den Stock (wenden)
# 966: was die Haende halten, solange er hockt: Waffe der Rechten an die linke Huefte wie beim Trinken, der Bogen auf den Ruecken
# (sonst lag er am Boden in den Steinen). Je Eintrag: ding, von (Welt, in der Hand), anker (Node3D am Ruecken oder null)
var abgelegt: Array[Dictionary] = []
var ablegen := false
var ablage_flach := true       # Klinge fast waagerecht (Hocke), sonst wie beim Trinken
var bissen: Node3D             # Essen: das Fleisch in der rechten Hand (dieselbe Form wie am Stock, braun)
var ess_t := 0.0               # Sekunden seit Beginn des Essens
var _ab_w := 0.0
# Chef 25.12. (Testbuild 333, ueber Bello: „sitzt vor einem Krug … plötzlich manifestiert sich ein kleiner Krug in seiner Hand …
# senkt er den Arm ab und verschwindet der Krug“): wer am Tisch sitzt, trinkt aus dem Krug, der vor ihm steht. raum.py baut ihn als
# eigenes Netz Klein_Krug_<id>; trinken_sitz beugt ihn vor, die Hand greift den Krug auf dem Tisch, hebt ihn an den Mund und stellt
# ihn wieder hin. Nichts erscheint, nichts verschwindet. Fehlt das Netz (alter Raumbau), bleibt der Becher aus der Hand
var krug_name := ""            # leute.gd setze_sitzen
var krug: MeshInstance3D
var _krug_ruhe := Transform3D()   # Welt: so steht er auf dem Tisch
var _krug_mitte := Vector3.ZERO   # Welt: seine Mitte auf dem Tisch
var _krug_r := 0.0                # m: sein Halbmesser (ohne Henkel)
var _b := {}
var _fehlt := false   # Modell ohne Armknochen (Tiere): nie wieder suchen (Pruefer 11.12.)
# Samuel 14.12. (Chef 19:30: „Unter Kotlin hatten wir eine Trinkbewegung von allen Tränken“): der Held trinkt jeden Trank sichtbar.
# gefaess „flasche“ statt Becher (Trank aus der Tasche); Pose „trinken_hand“ zur Kaufbewegung Drink (Ruhe_Trinken): die Flasche
# fest in der rechten Hand, die Waffe der rechten Hand derweil an der linken Hüfte (guertel). Zahlen in daten/trinken.json.
var gefaess := "becher"
var trank_farbe := Color()     # Glas der Flasche (trinken.json farben je Trank)
var zug_t := 0.0               # trinken_hand: Sekunden seit Beginn
var guertel: Node3D = null     # die Waffe der rechten Hand: kommt beim Trinken an den Guertel und danach zurueck (held.gd trinke)
var guertel_art := ""          # ihre Tragart (Tragen.art_von)
var _guertel_von := Transform3D()

static var _trinken := {}
static func trinken_daten() -> Dictionary:
	if _trinken.is_empty() and FileAccess.file_exists("res://daten/trinken.json"):
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://daten/trinken.json"))
		if j is Dictionary: _trinken = j
	return _trinken

static func tz(k: String, sonst: float) -> float:
	return float(trinken_daten().get(k, sonst))

func _zahl(k: String, sonst: float) -> float:
	return float(Leute.ruhe_daten().get("arme", {}).get(k, sonst))

func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or koerper == null or _fehlt: return
	t += maxf(delta, 0.0)
	var ein := float(Leute.ruhe_daten().get("arme", {}).get("blende_s_je", {}).get(pose if pose != "" else _zeige, _zahl("blende_s", 0.45)))
	if pose != "" and (pose == _zeige or w <= 0.0):
		_zeige = pose
		w = move_toward(w, 1.0, delta / ein)
	else:
		w = move_toward(w, 0.0, delta / ein)
	var gross := smoothstep(0.2, 1.0, w)   # Stock und Becher wachsen mit der Pose aus der Hand und schwinden mit ihr (Bildpruefer: „plötzlich da“)
	if stock: stock.visible = _zeige in ["stochern", "braten", "ruehren"] and gross > 0.02
	if hammer: hammer.visible = _zeige == "schmieden" and gross > 0.02
	if fleisch: fleisch.visible = _zeige == "braten"
	if bissen: bissen.visible = _zeige == "essen" and gross > 0.02
	if pose == "essen": ess_t += maxf(delta, 0.0)
	# der Becher waechst beim Greifen aus der Hand, beim Wegstecken bleibt er gross, bis die Hand am Guertel ist (Sokrates 11:12)
	var becher_k := gross if pose in ["trinken", "trinken_sitz"] else (1.0 if w > _zahl("becher_weg_w", 0.15) else 0.0)
	if _zeige == "trinken_hand":   # die Flasche kommt am Guertel in die Hand und verschwindet dort wieder
		zug_t += maxf(delta, 0.0)
		becher_k = smoothstep(tz("links_greif_s", 0.3), tz("links_greif_s", 0.3) + 0.15, zug_t) * (1.0 - smoothstep(tz("links_weg_s", 2.8), tz("links_weg_s", 2.8) + 0.15, zug_t))
	if becher: becher.visible = _zeige in ["trinken", "trinken_hand", "trinken_sitz"] and becher_k > 0.02
	if lappen: lappen.visible = _zeige == "wischen" and gross > 0.02
	if _b.is_empty():
		for n in ["upperarm_r", "lowerarm_r", "hand_r", "upperarm_l", "lowerarm_l", "hand_l", "Head", "spine_02", "spine_03", "pelvis"]:
			_b[n] = sk.find_bone(n)
			if _b[n] < 0: _b.clear(); _fehlt = true; return
		_b["middle_01_r"] = sk.find_bone("middle_01_r")   # darf fehlen
		_b["middle_01_l"] = sk.find_bone("middle_01_l")
	if pose == "schmieden": _masse_nehmen(sk)
	_auf = move_toward(_auf, aufrichten_grad, delta * _zahl("aufrichten_grad_je_s", 40.0))
	if absf(_auf) > 0.01: _aufrichten(sk, _auf)
	if not abgelegt.is_empty(): _lege_ab(sk, delta)
	if w <= 0.001 or _zeige == "": return
	var inv := sk.global_basis.inverse()
	var oben: Vector3 = (inv * Vector3.UP).normalized()
	var r := koerper.global_rotation.y
	var vorn: Vector3 = (inv * Vector3(sin(r), 0.0, cos(r))).normalized()
	var quer := vorn.cross(oben).normalized()   # rechte Seite der Figur (wie abwehr.gd)
	var zum_feuer := vorn   # waermen und stochern zielen auf die Feuerstelle, auch wenn er etwas schraeg steht
	if feuer != Vector3.INF:
		var f: Vector3 = inv * (feuer - koerper.global_position)
		f = f - oben * f.dot(oben)
		if f.length() > 0.05 and f.normalized().dot(vorn) > _zahl("feuer_vorn_dot", 0.2): zum_feuer = f.normalized()
	var fquer := zum_feuer.cross(oben).normalized()
	var e := smoothstep(0.0, 1.0, w)
	var m := (sk.get_bone_global_pose(_b["lowerarm_r"]).origin - sk.get_bone_global_pose(_b["upperarm_r"]).origin).length() / _zahl("oberarm_m", 0.28)   # Einheiten je Meter
	match _zeige:
		"waermen":
			var reib := sin(t * TAU / _zahl("reiben_s", 0.9)) * _zahl("reiben_m", 0.04) * m
			var kopf := sk.get_bone_global_pose(_b["Head"]).origin
			for s: float in [1.0, -1.0]:
				var seite := "r" if s > 0.0 else "l"
				var hin := (vorn + zum_feuer).normalized()   # vor die Brust, zur Feuerseite gedreht (ein Arm nicht quer ueber die Brust)
				var ziel := kopf + (oben * -_zahl("waermen_tief_m", 0.42) + hin * _zahl("waermen_vor_m", 0.36) + fquer * s * _zahl("waermen_quer_m", 0.07)) * m
				ziel += (fquer * 1.0 + oben * s) * reib
				_greife(sk, seite, ziel, -oben + fquer * s * 0.8, e)
				_flach(sk, seite, e)
		"spaehen":
			var hk := sk.get_bone_global_pose(_b["Head"])
			var kv := vorn   # die Hand bleibt ueber den Augen, der Kopf sieht sich darunter um (alt PEER; dem Kopfknochen zu folgen sprang)
			var kq := kv.cross(oben).normalized()
			var ziel := hk.origin + (oben * _zahl("spaeh_hoch_m", 0.17) + kv * _zahl("spaeh_vor_m", 0.12) + kq * _zahl("spaeh_quer_m", 0.08)) * m
			_greife(sk, "r", ziel, kq + oben * 0.5, e, (kq * _zahl("spaeh_bogen_m", 0.25) - kv * _zahl("spaeh_bogen_zurueck_m", 0.15)) * m)   # Ellbogen hoch und aussen
			if _b["middle_01_r"] >= 0:   # die Finger quer ueber die Stirn, wie ein Schirm
				_richte(sk, _b["hand_r"], _b["middle_01_r"], -kq + kv * 0.3, e)
			_flach(sk, "r", e)
			# der Kopf schaut unter der Hand langsam von Seite zu Seite (alt PEER headTurn -28 bis 30)
			var hg := sk.get_bone_global_pose(_b["Head"])
			hg.basis = Basis(oben, deg_to_rad(_zahl("spaeh_kopf_grad", 28.0)) * sin(t * TAU / _zahl("spaeh_schwenk_s", 4.0)) * e) * hg.basis
			sk.set_bone_global_pose(_b["Head"], hg)
		"ruf_hand":
			# W6 Geste bei Neuem (alt MapFolk.kt Normalfall „Hand“): die offene Hand neben dem Kopf gehoben, Ellbogen aussen
			var rk := sk.get_bone_global_pose(_b["Head"]).origin
			var rs := "l" if rechts_voll else "r"
			var rq := quer * (-1.0 if rechts_voll else 1.0)
			var rz := rk + (oben * _zahl("ruf_hoch_m", 0.1) + vorn * _zahl("ruf_vor_m", 0.15) + rq * _zahl("ruf_quer_m", 0.3)) * m
			_greife(sk, rs, rz, rq - oben * _zahl("ruf_ellbogen_tief", 0.6), e)
			if _b["middle_01_" + rs] >= 0: _richte(sk, _b["hand_" + rs], _b["middle_01_" + rs], oben, e)
			_flach(sk, rs, e)
		"trinken":
			var hand := sk.get_bone_global_pose(_b["hand_r"]).origin
			var kopf := sk.get_bone_global_pose(_b["Head"]).origin
			var soll_nah := clampf((_zahl("trinken_nah_m", 0.40) - (hand - kopf).length() / m) / _zahl("trinken_nah_spanne_m", 0.12), 0.0, 1.0) * e
			_nah = move_toward(_nah, soll_nah, delta / _zahl("trinken_kopf_s", 0.6))
			var nah := _nah
			var hg := sk.get_bone_global_pose(_b["Head"])
			hg.basis = Basis(quer, deg_to_rad(_zahl("trinken_kopf_grad", 18.0)) * nah) * hg.basis
			sk.set_bone_global_pose(_b["Head"], hg)
			_becher(sk, (kopf - hand).normalized(), nah, becher_k)
		"trinken_sitz":
			if krug == null and krug_name != "":
				krug = koerper.get_tree().root.find_child(krug_name, true, false) as MeshInstance3D
				krug_name = ""   # nur einmal suchen
				if krug:
					_krug_ruhe = krug.global_transform
					_krug_mitte = krug.global_transform * krug.get_aabb().get_center()
					_krug_r = minf(krug.get_aabb().size.x, krug.get_aabb().size.z) * 0.5
			var heben := 1.0   # Anteil des Wegs vom Tisch zum Mund
			if krug:   # erst vorbeugen und greifen, dann heben; zurueck in derselben Folge rueckwaerts
				var an := _zahl("sitz_krug_greif_anteil", 0.4)
				heben = smoothstep(an, 1.0, w)
				e = smoothstep(0.0, an, w)
				_beugen(sk, quer, _zahl("sitz_krug_beuge_grad", 25.0) * e * (1.0 - heben))
			var kopf := sk.get_bone_global_pose(_b["Head"]).origin
			var ziel := kopf + (oben * -_zahl("sitz_trinken_tief_m", 0.1) + vorn * _zahl("sitz_trinken_vor_m", 0.2) + quer * _zahl("sitz_trinken_quer_m", 0.03)) * m
			var ort := ziel   # Mitte des Krugs (Raum des Skeletts)
			if krug:
				var welt := 1.0 / sk.global_basis.get_scale().x   # der Krug ist so gross wie im Raum, nicht wie die Figur
				ort = (sk.global_transform.affine_inverse() * _krug_mitte).lerp(kopf + (oben * -_zahl("sitz_krug_mund_tief_m", 0.1) + vorn * _zahl("sitz_krug_mund_vor_m", 0.2)) * welt, heben)
				# das Handgelenk neben dem Krug und um griff_laengs hinter seiner Mitte: auf dem Tisch zum Koerper hin, am Mund darunter
				ziel = ort + (quer * (_krug_r + _zahl("sitz_krug_griff_quer_m", 0.02)) + vorn.lerp(oben, heben).normalized() * _zahl("sitz_krug_griff_laengs_m", -0.06)) * welt
			_greife(sk, "r", ziel, -oben + quer * _zahl("sitz_trinken_ellbogen_quer", 0.8), e)
			var hand := sk.get_bone_global_pose(_b["hand_r"]).origin
			var soll_nah := clampf((_zahl("trinken_nah_m", 0.40) - (hand - kopf).length() / m) / _zahl("trinken_nah_spanne_m", 0.12), 0.0, 1.0) * e * heben
			_nah = move_toward(_nah, soll_nah, delta / _zahl("trinken_kopf_s", 0.6))
			var hg := sk.get_bone_global_pose(_b["Head"])
			hg.basis = Basis(quer, deg_to_rad(_zahl("trinken_kopf_grad", 18.0)) * _nah) * hg.basis
			sk.set_bone_global_pose(_b["Head"], hg)
			if krug:   # die Oeffnung neigt sich zum Mund, auf dem Tisch steht er gerade; die Finger schliessen sich um ihn
				var y: Vector3 = Vector3.UP.lerp((sk.global_basis * (kopf - ort)).normalized(), _nah * heben * _zahl("sitz_krug_kipp", 0.8)).normalized()
				_faust(sk, ort, (sk.global_basis.inverse() * y).normalized(), e, _krug_r / sk.global_basis.get_scale().x, INF)
				krug.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, y)), sk.global_transform * ort) * Transform3D(Basis(), -_krug_mitte) * _krug_ruhe
			else:
				_becher(sk, (kopf - hand).normalized(), _nah, becher_k)
		"wischen":
			var ph := t * TAU / _zahl("wisch_s", 1.4)
			var ziel := sk.get_bone_global_pose(_b["pelvis"]).origin + (oben * _zahl("wisch_hoch_m", 0.05) + vorn * (_zahl("wisch_vor_m", 0.42) + cos(ph) * _zahl("wisch_tiefe_m", 0.04))
				+ quer * (_zahl("wisch_quer_m", 0.12) + sin(ph) * _zahl("wisch_weite_m", 0.16))) * m
			_greife(sk, "r", ziel, -oben * _zahl("wisch_ellbogen_ab", 0.4) + quer, e)
			_flach(sk, "r", e)
			_lappen(sk, gross)
		"trinken_hand":
			# Chef 14.12., 22:09 („liegt nicht am Mund an … Handhaltung … wenn der Kopf nach hinten geht, muss die Flasche mit dem Arm
			# mitgehen“): die gekaufte Bewegung Drink (Ruhe_Trinken) fuehrt Hand und Kopf; die Flasche sitzt fest in der rechten Hand
			# (trinken.json griff_mitte/griff_mund im Raum des Handknochens)
			if guertel != null and is_instance_valid(guertel): _an_guertel(sk)
			if becher == null:
				becher = _flasche()
				koerper.add_child(becher)
			# Chef 15.12., 06:15 („Die Hand geht um die Flasche. Tut sie nicht.“): die Flasche liegt quer in der Faust (Mitte vor dem
			# Handteller, Hals zur Daumenseite an die Lippen), die vier Finger schliessen sich um den Bauch (_faust)
			var mi: Array = trinken_daten().get("griff_mitte", [])
			var mu: Array = trinken_daten().get("griff_mund", [])
			if mi.size() == 3 and mu.size() == 3:
				var hp := sk.get_bone_global_pose(_b["hand_r"])
				var c := hp * Vector3(mi[0], mi[1], mi[2])
				var ax := (hp * Vector3(mu[0], mu[1], mu[2]) - c).normalized()
				_faust(sk, c, ax, becher_k)
				var y := sk.global_basis * ax
				var x := y.cross(sk.global_basis * (hp.basis * Vector3.RIGHT)).normalized()
				var g := Transform3D(Basis(x, y.normalized(), x.cross(y.normalized())), sk.global_transform * c)
				g.basis = g.basis * Basis.from_scale(Vector3.ONE * maxf(becher_k, 0.01) * sk.global_basis.get_scale().x)
				becher.global_transform = g
			var korken := becher.find_child("Korken", true, false) as Node3D
			if korken: korken.visible = not (zug_t > tz("korken_weg_s", 0.45) and zug_t < tz("korken_drauf_s", 2.2))
		"stochern":
			var stoss := maxf(0.0, sin(t * TAU / _zahl("stoss_s", 1.1)))
			var feuer_w: Vector3 = (feuer if feuer != Vector3.INF else koerper.global_position + Vector3(sin(r), 0.0, cos(r)) * _zahl("feuer_m", 1.1)) + Vector3.UP * 0.05
			var schulter := sk.get_bone_global_pose(_b["upperarm_r"]).origin
			var zu := (sk.global_transform.affine_inverse() * feuer_w - schulter).normalized()
			var ober := (zu * _zahl("stoch_ober_zu", 0.6) - oben * _zahl("stoch_ober_ab", 0.5) + quer * _zahl("stoch_ober_quer", 0.2)).normalized()
			var unter := (zu + oben * (_zahl("stoch_unter_hoch", 0.25) - _zahl("stoch_unter_stoss", 0.3) * stoss)).normalized()
			_richte(sk, _b["upperarm_r"], _b["lowerarm_r"], ober, e)
			_richte(sk, _b["lowerarm_r"], _b["hand_r"], unter, e)
			_stock(sk, unter)
		"zuenden" when feuer.is_finite():   # INF: die eigene Flamme führt fackelarm.gd
			var kopf: Vector3 = sk.global_transform.affine_inverse() * feuer
			var ab := sk.get_bone_global_pose(_b["upperarm_l"]).origin - kopf
			_greife(sk, "l", kopf + ab.normalized() * _zahl("zuenden_hand_m", 0.1) / sk.global_basis.get_scale().x, -oben - quer * _zahl("zuenden_ellbogen_quer", 0.4), e)
		"braten":
			# die Hand auf der Linie vom Fleisch zur Schulter, so weit weg, wie der Stock reicht und der Arm noch gebeugt ist
			var ort: Vector3 = sk.global_transform.affine_inverse() * brat_ort
			var schulter := sk.get_bone_global_pose(_b["upperarm_r"]).origin - oben * _zahl("braten_hand_tief_m", 0.2) * m
			var welt := 1.0 / sk.global_basis.get_scale().x   # der Stock ist so lang wie bei jedem Volk
			var weg := minf((_zahl("stock_m", 0.85) - _zahl("stock_griff_m", 0.08)) * welt, maxf((ort - schulter).length() - _zahl("braten_arm_m", 0.32) * m, 0.2 * welt))
			var ziel := ort + (schulter - ort).normalized() * weg
			_greife(sk, "r", ziel, -oben + quer * _zahl("braten_ellbogen_quer", 0.5), e)
			_richte(sk, _b["hand_r"], _b["middle_01_r"], ort - ziel, e)
			var hin := ort - sk.get_bone_global_pose(_b["hand_r"]).origin
			_stock(sk, hin.normalized(), _zahl("stock_m", 0.85) - _zahl("braten_spitze_m", 0.14) - hin.length() / welt)
			_fleisch(gross)
		"ruehren":
			# die Hand steht hoch vor dem Kessel (brat_ort: Mitte im Kessel, unter dem Rand), der Stock geht steil hinein; sein Ende
			# kreist innen
			var wi := t * TAU / _zahl("ruehren_runde_s", 1.6)
			var her := (koerper.global_position - brat_ort) * Vector3(1, 0, 1)
			var inv_t := sk.global_transform.affine_inverse()
			var griff: Vector3 = inv_t * (brat_ort + her.normalized() * _zahl("ruehren_hand_her_m", 0.3) + Vector3.UP * _zahl("ruehren_hand_hoch_m", 0.57))
			var topf: Vector3 = inv_t * (brat_ort + Vector3(cos(wi), 0.0, sin(wi)) * _zahl("ruehren_kreis_m", 0.07))
			_greife(sk, "r", griff, -oben + quer * _zahl("braten_ellbogen_quer", 0.5), e)
			_richte(sk, _b["hand_r"], _b["middle_01_r"], topf - griff, e)
			var rein := topf - sk.get_bone_global_pose(_b["hand_r"]).origin
			_stock(sk, rein.normalized(), _zahl("stock_m", 0.85) - rein.length() * sk.global_basis.get_scale().x)
		"schmieden":
			# hub 1: der Hammer ueber der Schulter, 0: die Bahn getroffen; die Faust fasst das Ende des Stiels
			var hub := _hub()
			var her := -Vector3(sin(r), 0.0, cos(r))   # von der Bahn zu ihm; er steht nicht mittig davor (amboss_platz)
			var stiel := _zahl("hammer_stiel_m", 0.34)
			_neigung = move_toward(_neigung, neigung_grad, delta * _zahl("aufrichten_grad_je_s", 40.0))
			var hin := (-her).rotated(her.cross(Vector3.UP).normalized(), deg_to_rad(_neigung))   # der Stiel faellt zum Kopf hin ab
			var tief := brat_ort + Vector3.UP * _zahl("hammer_kopf_m", 0.12) * 0.5 - hin * stiel
			var hoch := tief + (Vector3.UP * _zahl("schmieden_hub_m", 0.42) + her * _zahl("schmieden_hub_her_m", 0.08) + her.cross(Vector3.UP) * -_zahl("schmieden_hub_quer_m", 0.18)) * m * sk.global_basis.get_scale().x
			var achse := hin.slerp((Vector3.UP * _zahl("schmieden_auf", 1.0) + her * _zahl("schmieden_zurueck", 0.1)).normalized(), hub).normalized()
			var inv_t := sk.global_transform.affine_inverse()
			var soll: Vector3 = inv_t * tief.lerp(hoch, hub)
			var ax: Vector3 = (sk.global_basis.inverse() * achse).normalized()
			var mi: Array = trinken_daten()["griff_mitte"]
			var mu: Array = trinken_daten()["griff_mund"]
			var hk := (sk.get_bone_global_pose(_b["middle_01_r"]).origin - sk.get_bone_global_pose(_b["hand_r"]).origin).length() / _zahl("essen_hand_m", 0.113)
			var faust := Vector3(mi[0], mi[1], mi[2]) * hk
			var daumen := (Vector3(mu[0], mu[1], mu[2]) - Vector3(mi[0], mi[1], mi[2])).normalized()
			# mehrmals wie beim Essen: die Faustmitte haengt an der Drehung der Hand
			var ziel := soll
			for i in int(_zahl("essen_schritte", 5.0)):
				_greife(sk, "r", ziel, -oben + quer * _zahl("schmieden_ellbogen_quer", 0.5), e if i == 0 else 1.0)
				var hp := sk.get_bone_global_pose(_b["hand_r"])
				hp.basis = Basis(Quaternion.IDENTITY.slerp(Quaternion((hp.basis * daumen).normalized(), ax), e)) * hp.basis
				sk.set_bone_global_pose(_b["hand_r"], hp)
				ziel = hp.origin + (soll - hp * faust) * e
			var c := sk.get_bone_global_pose(_b["hand_r"]) * faust
			_faust(sk, c, ax, e, _zahl("hammer_stiel_r_m", 0.014) / sk.global_basis.get_scale().x, INF)
			_hammer(sk.global_transform * c, achse, gross)
		"essen":
			# das obere Ende des Fleischs geht zum Mund, die Faust haelt das untere; dazwischen kaut er, das Fleisch vor der Brust
			var bi := _bisse()
			var hg := sk.get_bone_global_pose(_b["Head"])
			hg.basis = Basis(quer, -deg_to_rad(_zahl("essen_kopf_grad", 8.0)) * bi.x * e) * hg.basis   # der Kopf kommt entgegen
			sk.set_bone_global_pose(_b["Head"], hg)
			var mund := _mund(sk, m)
			var kv := mund.basis * Vector3(0, 0, 1)
			var ko := mund.basis * Vector3(0, 1, 0)
			var hoch := (ko * _zahl("essen_achse_hoch", 0.75) - kv * _zahl("essen_achse_hin", 0.55) - quer * _zahl("essen_achse_quer", 0.3)).normalized()   # Achse, oben am Mund
			var hk := (sk.get_bone_global_pose(_b["middle_01_r"]).origin - sk.get_bone_global_pose(_b["hand_r"]).origin).length() / _zahl("essen_hand_m", 0.113)   # Zwerg: kurzer Arm, grosse Hand
			var masse := _zahl("essen_fleisch_k", 0.67) * hk
			var rest := 1.0 - bi.y * _zahl("essen_biss_anteil", 0.15)
			var lang := _zahl("essen_fleisch_m", 0.25) * masse
			var spitze := mund.origin + (kv * _zahl("essen_vor_m", 0.1) - ko * _zahl("essen_tief_m", 0.2) + quer * _zahl("essen_quer_m", 0.06)) * m * (1.0 - bi.x)
			var griff := spitze - hoch * lang * (rest - _zahl("essen_griff_anteil", 0.25))
			var mi: Array = trinken_daten()["griff_mitte"]
			var faust := Vector3(mi[0], mi[1], mi[2]) * hk
			# mehrmals: die Lage der Faustmitte haengt an der Drehung der Hand, die erst nach dem Greifen steht
			var ziel := griff
			for i in int(_zahl("essen_schritte", 5.0)):
				_greife(sk, "r", ziel, -oben + quer * _zahl("essen_ellbogen_quer", 0.6), e if i == 0 else 1.0)
				var hp := sk.get_bone_global_pose(_b["hand_r"])
				ziel = hp.origin + (griff - hp * faust) * e
			var c := sk.get_bone_global_pose(_b["hand_r"]) * faust
			_faust(sk, c, hoch, e, _zahl("essen_griff_r_m", 0.027) * hk, INF)
			if bissen:
				var y := (sk.global_basis * hoch).normalized()
				var x := y.cross(sk.global_basis * quer).normalized()
				var k := masse * sk.global_basis.get_scale().x * maxf(gross, 0.01)
				var laenge := _zahl("essen_fleisch_m", 0.25)
				bissen.global_transform = Transform3D(Basis(x, y, x.cross(y)) * Basis.from_scale(Vector3(k, k * rest, k)),
					sk.global_transform * c + y * laenge * k * (rest * 0.5 - _zahl("essen_griff_anteil", 0.25)))

## 966: das Fleisch nahe der Spitze des Stocks, der Stock geht der Laenge nach hindurch
func _fleisch(k: float) -> void:
	if fleisch == null: return
	var lang := _zahl("stock_m", 0.85)
	fleisch.transform = Transform3D(Basis(Vector3.UP, fleisch_dreh), Vector3(0.0, lang * 0.5 - _zahl("braten_spitze_m", 0.14), 0.0))
	fleisch.visible = k > 0.02

## 966: ein rohes Stueck an den Stock (vor dem Hinhocken)
func fleisch_roh() -> void:
	if fleisch == null and FileAccess.file_exists(FLEISCH):
		fleisch_stoff = Licht.matt(StandardMaterial3D.new())
		fleisch = _fleisch_bauen(fleisch_stoff)
		if fleisch:
			if stock == null: _stock_bauen()
			stock.add_child(fleisch)
	fleisch_dreh = 0.0
	if fleisch_stoff: fleisch_stoff.albedo_color = _fleisch_farbe("roh")

func _fleisch_bauen(stoff: StandardMaterial3D) -> Node3D:
	var f := ModellSpeicher.kopie(FLEISCH)
	if f:
		for n in f.find_children("*", "MeshInstance3D", true, false) + ([f] if f is MeshInstance3D else []):
			(n as MeshInstance3D).material_override = stoff
	return f

## Essen: gebratenes Fleisch in die Rechte, von vorn
func beginne_essen() -> void:
	if bissen == null and FileAccess.file_exists(FLEISCH):
		var stoff := Licht.matt(StandardMaterial3D.new())
		stoff.albedo_color = _fleisch_farbe("braun")
		bissen = _fleisch_bauen(stoff)
		if bissen:
			bissen.visible = false
			bissen.top_level = true
			koerper.add_child(bissen)
	ess_t = 0.0
	pose = "essen"

## wie nah das Fleisch am Mund ist (0 vor der Brust, 1 am Mund) und wie viele Bissen schon ab sind (ruhe.json essen_bisse_s)
func _bisse() -> Vector2:
	var nah := 0.0
	var ab := 0.0
	for b: float in Leute.ruhe_daten()["arme"]["essen_bisse_s"]:
		nah = maxf(nah, 1.0 - smoothstep(_zahl("essen_am_mund_s", 0.1), _zahl("essen_heben_s", 0.4), absf(ess_t - b)))
		ab += smoothstep(b, b + _zahl("essen_am_mund_s", 0.1), ess_t)
	return Vector2(nah, ab)

## Mund im Raum des Skeletts: am Kopfknochen, mit ihm gedreht (Hocke, Haltung der Voelker)
func _mund(sk: Skeleton3D, m: float) -> Transform3D:
	var kp := sk.get_bone_global_pose(_b["Head"])
	var dreh := (kp.basis * sk.get_bone_global_rest(_b["Head"]).basis.inverse()).orthonormalized()
	return Transform3D(dreh, kp.origin + dreh * Vector3(0.0, _zahl("essen_mund_hoch_m", 0.035), _zahl("essen_mund_vor_m", 0.11)) * m)

func _fleisch_farbe(art: String) -> Color:
	return Color(String((Leute.ruhe_daten()["arme"]["fleisch_farben"] as Dictionary)[art]))

## 966: gewendet, dabei wird es braun (gut) oder schwarz
func fleisch_fertig(gut: bool) -> void:
	if fleisch == null: return
	var s := _zahl("fleisch_wenden_s", 0.45)
	var tw := create_tween().set_parallel()
	tw.tween_property(fleisch_stoff, "albedo_color", _fleisch_farbe("braun" if gut else "schwarz"), s)
	tw.tween_property(self, "fleisch_dreh", PI, s).set_trans(Tween.TRANS_SINE)

## 966: abgelegte Waffen in guertel_s aus der Hand an ihren Platz und zurueck
func _lege_ab(sk: Skeleton3D, delta: float) -> void:
	_ab_w = move_toward(_ab_w, 1.0 if ablegen else 0.0, delta / tz("guertel_s", 0.35))
	var hin := smoothstep(0.0, 1.0, _ab_w)
	for a in abgelegt:
		var von: Transform3D = a["von"]
		var anker := a["anker"] as Node3D
		var am := anker.global_transform if anker else am_boden(a["ding"], a["boden"]) if a["boden"] != 0.0 else (_huefte(sk, _zahl("braten_huefte_ab", 0.3), _zahl("braten_huefte_hinten", 1.0)) if ablage_flach else _huefte(sk))   # flacher: in der Hocke stach die Klinge in den Boden
		am.basis = am.basis.orthonormalized().scaled(von.basis.get_scale())
		(a["ding"] as Node3D).global_transform = von.interpolate_with(am, hin)

## K1-045: die Armbrust steckte an der Huefte in Umhang und Guertel. Sie liegt flach neben ihm am Boden ([seite] 1 rechts, -1 links), der Schaft nach vorn, die
## Schiene oben (waffen_stopp.json armbrust „boden“), Welt
func am_boden(ding: Node3D, seite: float) -> Transform3D:
	var r: Dictionary = Tragen.armbrust_regel()["boden"]
	var k: Array = Halt.feld()[String(r["masse"])]["kasten"]   # x, y, z von, x, y, z bis
	var gross := ding.global_basis.get_scale().y
	var vorn := Basis(Vector3.UP, koerper.global_rotation.y) * Vector3.BACK
	var b := Basis(vorn.cross(Vector3.DOWN), vorn, Vector3.DOWN)
	return Transform3D(b, koerper.global_position + vorn.cross(Vector3.UP) * seite * (float(r["neben_m"]) + float(k[3]) * gross)
		+ vorn * (float(r["vor_m"]) - (float(k[1]) + float(k[4])) * 0.5 * gross) + Vector3.UP * (float(k[5]) * gross + float(r["hoch_m"])))

## die linke Huefte, Klinge nach unten hinten (trinken.json guertel_*), Welt
func _huefte(sk: Skeleton3D, ab := tz("guertel_ab", 0.9), hinten := tz("guertel_hinten", 0.4)) -> Transform3D:
	var inv := sk.global_basis.inverse()
	var oben := (inv * Vector3.UP).normalized()
	var r := koerper.global_rotation.y
	var vorn := (inv * Vector3(sin(r), 0.0, cos(r))).normalized()
	var m := (sk.get_bone_global_pose(_b["lowerarm_r"]).origin - sk.get_bone_global_pose(_b["upperarm_r"]).origin).length() / _zahl("oberarm_m", 0.28)
	var y := (-oben * ab - vorn * hinten).normalized()
	var z := vorn.cross(y).normalized()
	var quer := vorn.cross(oben).normalized()
	return sk.global_transform * Transform3D(Basis(y.cross(z).normalized(), y, z), sk.get_bone_global_pose(_b["pelvis"]).origin
		+ (-quer * tz("guertel_quer_m", 0.17) + vorn * tz("guertel_vor_m", 0.04) + oben * tz("guertel_hoch_m", 0.05)) * m)

## der Stock in der rechten Faust, laengs des Unterarms weiter in die Glut (alt STOKE: weapon-Richtung vom Unterarm hinab)
func _stock(sk: Skeleton3D, unter: Vector3, griff_m := _zahl("stock_griff_m", 0.08)) -> void:
	if stock == null: _stock_bauen()
	stock_glut.visible = _zeige == "stochern"
	var hand := sk.global_transform * sk.get_bone_global_pose(_b["hand_r"])
	var y: Vector3 = (sk.global_basis * unter).normalized()
	var x := y.cross(Vector3.UP).normalized() if absf(y.y) < 0.95 else Vector3.RIGHT
	var l := _zahl("stock_m", 0.85)
	var k := smoothstep(0.2, 1.0, w)
	stock.global_transform = Transform3D(Basis(x, y, x.cross(y)).scaled(Vector3.ONE * maxf(k, 0.01)), hand.origin + y * (l * 0.5 - griff_m) * k)

func _stock_bauen() -> void:
	stock = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = _zahl("stock_r_oben_m", 0.012); cm.bottom_radius = _zahl("stock_r_unten_m", 0.016); cm.height = _zahl("stock_m", 0.85)
	cm.radial_segments = 6
	stock.mesh = cm
	var mt := Licht.matt(StandardMaterial3D.new())
	mt.albedo_color = Color(String(Leute.ruhe_daten().get("arme", {}).get("stock_farbe", "4a3826")))
	stock.material_override = mt
	stock.top_level = true
	koerper.add_child(stock)
	stock_glut = MeshInstance3D.new()   # glimmendes Ende: nur Feuer glaenzt (Signatur)
	var gm := SphereMesh.new()
	gm.radius = _zahl("glut_r_m", 0.02); gm.height = _zahl("glut_r_m", 0.02) * 2.0; gm.radial_segments = 6; gm.rings = 3
	stock_glut.mesh = gm
	var glm := StandardMaterial3D.new()
	glm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glm.albedo_color = Color(String(Leute.ruhe_daten().get("arme", {}).get("glut_farbe", "ff7a2a")))
	stock_glut.material_override = glm
	stock_glut.position = Vector3(0.0, cm.height * 0.5, 0.0)
	stock.add_child(stock_glut)

## K1-075: ein Schlag auf den Amboss; der Hammer faellt, bleibt kurz liegen und geht wieder hoch. Sekunden, bis er trifft
var hammer: Node3D = null
var _hieb_t := -1.0
func hiebe() -> float:
	_hieb_t = t
	return _zahl("schmieden_fall_s", 0.12)

## K1-075: wo er vor der Mitte des Ambosses [bahn] (Welt) steht: x so weit nach links, dass der Hammer vor der rechten Schulter faellt und
## nicht vor dem Gesicht, y so weit zurueck, dass sein Arm die Bahn erreicht. Aus Schulter und Armlaenge der Figur gerechnet, fuer jedes
## Volk gleich: von allen Haltungen, die treffen, die mit wenig Beugung und flachem Stiel; setzt aufrichten_grad und neigung_grad
func amboss_platz(bahn: Vector3) -> Vector2:
	var nah := _zahl("schmieden_nah_m", 0.5)
	if _masse.is_empty(): return Vector2(0.0, nah)
	var stiel := _zahl("hammer_stiel_m", 0.34)
	var beugen := _zahl("schmieden_beugen_grad", 40.0)
	var neigen := _zahl("schmieden_neigung_grad", 26.0)
	var best := INF
	var platz := Vector2(0.0, nah)
	for b in range(0, int(beugen) + 1, 2):
		var s := _schulter(float(b))
		for g in range(0, int(neigen) + 1, 2):
			var griff := bahn.y - koerper.global_position.y + _zahl("hammer_kopf_m", 0.12) * 0.5 + stiel * sin(deg_to_rad(g))
			var frei := pow(_masse["arm"], 2.0) - pow(s.y - griff - clampf(s.y - griff, 0.0, _masse["hand"]), 2.0)   # von oben kommt die Hand noch dazu
			var weit := s.z + sqrt(maxf(0.0, frei)) + stiel * cos(deg_to_rad(g))
			var preis := pow(b / beugen, 2.0) + pow(g / neigen, 2.0) + maxf(0.0, nah - weit) * 1000.0   # reicht er nirgends, die Haltung, bei der am wenigsten fehlt
			if preis >= best: continue
			best = preis
			platz = Vector2(s.x, clampf(weit, nah, _zahl("schmieden_weit_m", 0.64)))
			aufrichten_grad = -float(b)
			neigung_grad = float(g)
	return platz

var neigung_grad := 0.0
var _neigung := 0.0
var _masse := {}   # Rueckenknochen und Schulter vor dem Beugen (x rechts, y hoch, z vorn, Meter ab Fuss); „arm“ fast gestreckt, „hand“ vom Gelenk zur Faust
func _masse_nehmen(sk: Skeleton3D) -> void:
	var zu := Transform3D(Basis(Vector3.UP, koerper.global_rotation.y + PI), koerper.global_position).affine_inverse() * sk.global_transform
	for n: String in ["spine_02", "spine_03", "upperarm_r", "lowerarm_r", "hand_r", "middle_01_r"]:
		var p: Vector3 = zu * sk.get_bone_global_pose(_b[n]).origin
		_masse[n] = Vector3(p.x, p.y, -p.z)
	_masse["arm"] = ((_masse["upperarm_r"] as Vector3).distance_to(_masse["lowerarm_r"]) + (_masse["lowerarm_r"] as Vector3).distance_to(_masse["hand_r"])) * _zahl("schmieden_arm_anteil", 0.95)
	_masse["hand"] = (_masse["hand_r"] as Vector3).distance_to(_masse["middle_01_r"]) * _zahl("schmieden_hand_anteil", 0.6)

## die rechte Schulter, um grad vorgebeugt (wie _aufrichten: je Rueckenknochen die Haelfte)
func _schulter(grad: float) -> Vector3:
	var beuge := Basis(Vector3.RIGHT, deg_to_rad(grad) * 0.5)
	var o3: Vector3 = _masse["spine_02"] + beuge * (_masse["spine_03"] - _masse["spine_02"])
	return o3 + beuge * beuge * (_masse["upperarm_r"] - _masse["spine_03"])

func _hub() -> float:
	if _hieb_t < 0.0: return 1.0
	var s := t - _hieb_t
	var fall := _zahl("schmieden_fall_s", 0.12)
	if s < fall: return 1.0 - pow(s / fall, 2.0)
	return smoothstep(0.0, 1.0, (s - fall - _zahl("schmieden_liegt_s", 0.25)) / _zahl("schmieden_heben_s", 0.4))

## [griff] Faustmitte, [achse] vom Griff zum Kopf (Welt); der Kopf steht quer zum Stiel, seine Bahn nach unten
func _hammer(griff: Vector3, achse: Vector3, k: float) -> void:
	if hammer == null: _hammer_bauen()
	var kopf := (Vector3.UP - achse * achse.y)
	if kopf.length() < 0.2: kopf = koerper.global_basis.z - achse * achse.dot(koerper.global_basis.z)
	kopf = kopf.normalized()
	hammer.global_transform = Transform3D(Basis(achse.cross(kopf), achse, achse.cross(kopf).cross(achse)).orthonormalized().scaled(Vector3.ONE * maxf(k, 0.01)), griff)

func _hammer_bauen() -> void:
	hammer = Node3D.new()
	hammer.top_level = true
	koerper.add_child(hammer)
	var a: Dictionary = Leute.ruhe_daten()["arme"]
	var stiel := _zahl("hammer_stiel_m", 0.34)
	var hinten := _zahl("hammer_ende_m", 0.07)
	var cm := CylinderMesh.new()
	cm.top_radius = _zahl("hammer_stiel_r_m", 0.014); cm.bottom_radius = cm.top_radius; cm.height = stiel + hinten
	cm.radial_segments = 8
	var bm := BoxMesh.new()
	var kd := _zahl("hammer_kopf_dick_m", 0.055)
	bm.size = Vector3(kd, kd, _zahl("hammer_kopf_m", 0.12))
	for x: Array in [[cm, (stiel - hinten) * 0.5, "stock_farbe"], [bm, stiel, "hammer_farbe"]]:
		var mi := MeshInstance3D.new()
		mi.mesh = x[0]
		mi.position.y = x[1]
		var mt := Licht.matt(StandardMaterial3D.new())
		mt.albedo_color = Color(String(a[x[2]]))
		mi.material_override = mt
		hammer.add_child(mi)

## W12: ein Lappen flach unter der rechten Hand (Groesse, Farbe in daten/ruhe.json „arme“), waechst mit der Pose aus der Hand
func _lappen(sk: Skeleton3D, k: float) -> void:
	if lappen == null:
		lappen = MeshInstance3D.new()
		var bm := BoxMesh.new()
		var gr: Array = Leute.ruhe_daten().get("arme", {}).get("lappen_m", [0.2, 0.012, 0.16])
		bm.size = Vector3(float(gr[0]), float(gr[1]), float(gr[2]))
		lappen.mesh = bm
		var mt := Licht.matt(StandardMaterial3D.new())
		mt.albedo_color = Color(String(Leute.ruhe_daten().get("arme", {}).get("lappen_farbe", "8a8270")))
		lappen.material_override = mt
		lappen.top_level = true
		koerper.add_child(lappen)
	var hand := sk.global_transform * sk.get_bone_global_pose(_b["hand_r"])
	var mb: int = _b.get("middle_01_r", -1)
	var vor: Vector3 = (sk.global_basis * (sk.get_bone_global_pose(mb).origin - sk.get_bone_global_pose(_b["hand_r"]).origin)) if mb >= 0 else Vector3.ZERO
	lappen.global_transform = Transform3D(Basis(Vector3.UP, koerper.global_rotation.y).scaled(Vector3.ONE * maxf(k, 0.01)), hand.origin + vor * 0.5 - Vector3.UP * _zahl("lappen_unter_m", 0.03))

## Hand der Seite zum Punkt ziel (Raum des Skeletts), Ellbogen zur Seite pol: Ober- und Unterarm als zwei Knochen. Mit Anteil a
## wandert das Ziel von der Hand der Kaufbewegung zum Punkt und der Ellbogen von seiner Lage zu pol (Bildpruefer 11.12.: gedrehte
## Knochen einzeln ueberblendet rissen den Arm erst senkrecht hoch)
func _greife(sk: Skeleton3D, seite: String, ziel: Vector3, pol: Vector3, a: float, bogen := Vector3.ZERO) -> void:
	var ob: int = _b["upperarm_" + seite]
	var ub: int = _b["lowerarm_" + seite]
	var hb: int = _b["hand_" + seite]
	var s0 := sk.get_bone_global_pose(ob).origin
	var e0 := sk.get_bone_global_pose(ub).origin
	var h0 := sk.get_bone_global_pose(hb).origin
	var la := (e0 - s0).length()
	var lb := (h0 - e0).length()
	var z := h0.lerp(ziel, a) + bogen * sin(a * PI)   # auf dem Weg aussen herum, nicht vor dem Gesicht hoch
	var d := z - s0
	var l := clampf(d.length(), 0.01, (la + lb) * 0.999)
	var dn := d.normalized()
	var p0 := (e0 - s0) - dn * (e0 - s0).dot(dn)
	var p1 := pol - dn * pol.dot(dn)
	var p := p0.normalized().lerp(p1.normalized(), a) if p0.length() > 1e-4 and p1.length() > 1e-4 else p1
	if p.length() < 1e-4: p = pol.cross(dn)
	var ca := clampf((la * la + l * l - lb * lb) / (2.0 * la * l), -1.0, 1.0)
	var ell := s0 + (dn * ca + p.normalized() * sqrt(1.0 - ca * ca)) * la
	_richte(sk, ob, ub, ell - s0, 1.0)
	_richte(sk, ub, hb, z - sk.get_bone_global_pose(ub).origin, 1.0)

## ein Becher in der rechten Hand (Ruhe_Trinken), die Oeffnung zum Mund, je naeher die Hand dem Kopf ist
func _becher(sk: Skeleton3D, zum_mund: Vector3, nah: float, k: float, seite := "r") -> void:
	if becher == null and gefaess == "flasche":
		becher = _flasche()
		koerper.add_child(becher)
	if becher == null:
		becher = MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = _zahl("becher_r", 0.045); cm.bottom_radius = _zahl("becher_r", 0.045) * _zahl("becher_unten_anteil", 0.85); cm.height = _zahl("becher_h", 0.13)
		cm.radial_segments = 8
		becher.mesh = cm
		var mt := Licht.matt(StandardMaterial3D.new())
		mt.albedo_color = Color(String(Leute.ruhe_daten().get("arme", {}).get("becher_farbe", "5a4630")))
		becher.material_override = mt
		becher.top_level = true
		koerper.add_child(becher)
	var hand := sk.global_transform * sk.get_bone_global_pose(_b["hand_" + seite])
	var y: Vector3 = Vector3.UP.lerp((sk.global_basis * zum_mund).normalized(), nah * 0.8).normalized()
	var hoch := _zahl("becher_hoch_m", 0.05)
	if gefaess == "flasche":   # der Hals zum Mund, am Mund kippt der Boden hoch (alt flaskTilt bis 150 Grad)
		var zm := (sk.global_basis * zum_mund).normalized()
		var achse := Vector3.UP.cross(zm)
		y = Vector3.UP.rotated(achse.normalized(), deg_to_rad(tz("kipp_grad", 120.0)) * nah) if achse.length() > 1e-4 else Vector3.UP
		hoch = tz("flasche_hoch_m", 0.0)
		var korken := becher.find_child("Korken", true, false) as Node3D
		if korken:   # alt cork: gezogen vor dem Trinken (vor der Brust), wieder drauf, wenn sie weggesteckt wird
			korken.visible = not nah > 0.02
	var x := y.cross(Vector3.FORWARD).normalized() if absf(y.z) < 0.95 else Vector3.RIGHT
	var mb: int = _b.get("middle_01_" + seite, -1)
	var vor: Vector3 = (sk.global_basis * (sk.get_bone_global_pose(mb).origin - sk.get_bone_global_pose(_b["hand_" + seite]).origin)) if mb >= 0 else Vector3.ZERO
	becher.global_transform = Transform3D(Basis(x, y, x.cross(y)).scaled(Vector3.ONE * maxf(k, 0.01)), hand.origin + vor * 0.5 + Vector3.UP * hoch)

## Samuel 14.12. (Fackel links, Waffe rechts: keine Hand frei): die Waffe von der Hand an die linke Hüfte, Klinge nach unten hinten,
## am Ende wieder zurück in die Hand (trinken.json guertel_*)
func _an_guertel(sk: Skeleton3D) -> void:
	if zug_t <= 0.0001 or _guertel_von == Transform3D(): _guertel_von = guertel.global_transform
	var hin := smoothstep(0.0, tz("guertel_s", 0.35), zug_t) * (1.0 - smoothstep(tz("dauer_s", 3.0) / tz("tempo", 1.0) - tz("guertel_s", 0.35), tz("dauer_s", 3.0) / tz("tempo", 1.0), zug_t))
	var am := _huefte(sk)
	if guertel_art == "armbrust":   # K1-045: zu sperrig fuer den Guertel, die linke Hand nimmt sie am Griff
		am = sk.global_transform * Tragen.faust_waffe(sk, "l")
		_faust_links(sk, hin)
	am.basis = am.basis.orthonormalized().scaled(_guertel_von.basis.get_scale())
	guertel.global_transform = _guertel_von.interpolate_with(am, hin)

## Samuel 14.12.: eine kleine Trankflasche (Bauch, Hals, Korken), mattes dunkles Glas in der Farbe des Tranks (Signatur: nur Gold,
## Feuer, Magie glaenzen)
func _flasche() -> MeshInstance3D:
	var f := MeshInstance3D.new()
	var bauch := SphereMesh.new()
	bauch.radius = tz("bauch_r_m", 0.038); bauch.height = tz("bauch_h_m", 0.085); bauch.radial_segments = 10; bauch.rings = 6
	f.mesh = bauch
	var glas := Licht.matt(StandardMaterial3D.new())
	var ton := trank_farbe if trank_farbe != Color() else Color(String(trinken_daten().get("glas_farbe", "8a1418")))
	glas.albedo_color = ton.darkened(tz("glas_dunkel", 0.45))
	glas.emission_enabled = true   # der Trank leuchtet schwach von innen (Magie, wie die Dingbilder tools/dinge/dingbilder.py)
	glas.emission = ton
	glas.emission_energy_multiplier = tz("leucht", 0.35)
	f.material_override = glas
	var hals := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = tz("hals_r_m", 0.011); hm.bottom_radius = tz("hals_r_m", 0.011) * 1.3; hm.height = tz("hals_h_m", 0.045); hm.radial_segments = 8
	hals.mesh = hm
	hals.material_override = glas
	hals.position = Vector3(0.0, bauch.height * 0.5 + hm.height * 0.4, 0.0)
	f.add_child(hals)
	var korken := MeshInstance3D.new()
	var km := CylinderMesh.new()
	km.top_radius = tz("hals_r_m", 0.011) * 1.1; km.bottom_radius = tz("hals_r_m", 0.011); km.height = tz("korken_h_m", 0.018); km.radial_segments = 6
	korken.mesh = km
	var km_mat := Licht.matt(StandardMaterial3D.new())
	km_mat.albedo_color = Color(String(trinken_daten().get("korken_farbe", "6b4a2e")))
	korken.material_override = km_mat
	korken.position = Vector3(0.0, hm.height * 0.5 + km.height * 0.5, 0.0)
	korken.name = "Korken"
	hals.add_child(korken)
	f.top_level = true
	return f

## die vier Finger der rechten Hand um den Flaschenbauch (Mitte c, Achse ax, Raum des Skeletts): Glied fuer Glied auf den Kreis
## um die Achse (Bauchhalbmesser an der Stelle plus Fingerdicke), in Richtung Handteller gekruemmt; Anteil a
func _faust(sk: Skeleton3D, c: Vector3, ax: Vector3, a: float, r0 := tz("bauch_r_m", 0.035), h0 := tz("bauch_h_m", 0.1) * 0.5) -> void:
	if a <= 0.001: return
	var dick := tz("finger_dick_m", 0.009)
	for f in ["index", "middle", "ring", "pinky"]:
		for g in ["01", "02", "03"]:
			var i := sk.find_bone("%s_%s_r" % [f, g])
			if i < 0: break
			var p := sk.get_bone_global_pose(i).origin
			var k := sk.find_bone("%s_%s_r" % [f, "%02d" % (int(g) + 1)])
			var jetzt: Vector3 = (sk.get_bone_global_pose(k).origin - p) if k >= 0 else sk.get_bone_global_pose(i).basis.y
			var l := jetzt.length() if k >= 0 else tz("finger_spitze_m", 0.022)
			var d := p - c
			var auf := d.dot(ax)
			var ra := d - ax * auf
			if ra.length() < 1e-4: break
			var rr := r0 * sqrt(maxf(0.0, 1.0 - pow(clampf(auf / h0, -1.0, 1.0), 2.0))) + dick
			var mitte := c + ax * auf
			var ziel := p + jetzt.normalized() * l
			for w_grad in range(0, 181, 2):   # erster Punkt auf dem Kreis eine Glied-Laenge weiter, in Kruemmrichtung
				var q := mitte + Basis(ax, deg_to_rad(float(w_grad))) * ra.normalized() * rr
				if (q - p).length() >= l and (q - p).dot(jetzt) > 0.0:
					ziel = q; break
			var soll := (ziel - p).normalized()
			var gp := sk.get_bone_global_pose(i)
			var qd := Quaternion.IDENTITY.slerp(Quaternion(jetzt.normalized(), soll), a)
			gp.basis = Basis(qd) * gp.basis
			sk.set_bone_global_pose(i, gp)

## die Finger der Seite gestreckt (Ruhelage des Geruests), die Hand flach statt Faust (Sokrates 11:12 zum Spaehen)
func _flach(sk: Skeleton3D, seite: String, a: float) -> void:
	for f in ["index", "middle", "ring", "pinky"]:
		for g in ["01", "02", "03"]:
			var i := sk.find_bone("%s_%s_%s" % [f, g, seite])
			if i < 0: continue
			sk.set_bone_pose_rotation(i, sk.get_bone_pose_rotation(i).slerp(sk.get_bone_rest(i).basis.get_rotation_quaternion(), a))

## Rumpf um grad (Grad) nach hinten aufrichten, auf zwei Wirbel verteilt
func _aufrichten(sk: Skeleton3D, grad: float) -> void:
	var inv := sk.global_basis.inverse()
	var r := koerper.global_rotation.y
	var quer: Vector3 = (inv * Vector3(sin(r), 0.0, cos(r))).normalized().cross((inv * Vector3.UP).normalized()).normalized()
	for n in ["spine_02", "spine_03"]:
		var g := sk.get_bone_global_pose(_b[n])
		g.basis = Basis(quer, deg_to_rad(grad) * 0.5) * g.basis
		sk.set_bone_global_pose(_b[n], g)

## Welt: Mitte des Krugs vom Tisch, wo er gerade ist (INF: kein Krug im Raum oder noch nicht getrunken)
func krug_ort() -> Vector3:
	return krug.global_transform * krug.get_aabb().get_center() if krug else Vector3.INF

## Rumpf um grad nach vorn beugen (trinken_sitz: zum Krug auf dem Tisch), aus dem untersten Rueckenknochen
func _beugen(sk: Skeleton3D, quer: Vector3, grad: float) -> void:
	if not _b.has("spine_01"): _b["spine_01"] = sk.find_bone("spine_01")
	var b: int = _b["spine_01"] if _b["spine_01"] >= 0 else _b["spine_02"]
	var g := sk.get_bone_global_pose(b)
	g.basis = Basis(quer, -deg_to_rad(grad)) * g.basis
	sk.set_bone_global_pose(b, g)

## Knochen b so drehen, dass er zum Kind k hin in Richtung d zeigt, mit Anteil a (wie abwehr.gd)
func _richte(sk: Skeleton3D, b: int, k: int, d: Vector3, a: float) -> void:
	var g := sk.get_bone_global_pose(b)
	var jetzt := sk.get_bone_global_pose(k).origin - g.origin
	if jetzt.length() < 1e-4 or d.length() < 1e-4: return
	var q := Quaternion.IDENTITY.slerp(Quaternion(jetzt.normalized(), d.normalized()), a)
	g.basis = Basis(q) * g.basis
	sk.set_bone_global_pose(b, g)

## die linke Hand schliesst sich mit Anteil [e] um den Griff
func _faust_links(sk: Skeleton3D, e: float) -> void:
	var war := {}
	for g: Dictionary in Tragen.faust_daten(Tragen.faust_wahl(sk, "l", "einhand")).get("glieder", []):
		var i := sk.find_bone(String(g["knochen"]) + "_l")
		if i >= 0: war[i] = sk.get_bone_pose_rotation(i)
	if not Tragen.faust_feste(sk, "l"): return
	for i: int in war: sk.set_bone_pose_rotation(i, (war[i] as Quaternion).slerp(sk.get_bone_pose_rotation(i), e))
