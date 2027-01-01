extends SceneTree
const Mars = preload("res://regeln/mars.gd")
# Rücken-Umhang 552, Hieb im Kampf (Bello 28.12.: „Beim Schwerthieb fliegt das Tuch knapp eine Sekunde seitlich nach vorn über den
# Schwertarm.“ Ziel: „Im Kampf bleibt das Tuch beim Hieb hinter den Schultern und schwingt nur sichtbar mit.“). Gemessen im Spiel
# (spiel.tscn, spiel.kampf_im_wald gegen Grimmzahn, Kampfort und Figur des Spiels), der Held greift einmal an. Je Bild des Hiebs und
# NACH Bilder danach:
#   Saum vor der Schulter: wie weit die Enden der drei Tuchketten (cape_*_04 samt Spitze) waagerecht vor der Schulterlinie liegen
#     (Mitte der Oberarmgelenke, Richtung: wohin die Brust zeigt; cm, negativ: dahinter); mehr als pruefung.saum_vor_schulter_cm (daten/umhang.json) ist ein Fehler.
#   Schwung: Weg des Saums gegen den Brustwirbel (cm); weniger als pruefung.hieb_schwung_cm ist ein Fehler (das Tuch schwingt mit).
# Welchen Hieb die Figur schlägt, würfelt figur.gd frei (randi); bis er beginnt, setzt der Test in jedem Bild dieselbe Saat, so
# schlägt jeder Lauf denselben (HELDEN: Volk, Geschlecht, Herkunft, Waffe, Saat).
# Gegenprobe: derselbe Hieb ohne feder.hieb (Tuch schwingt frei wie vor dem 28.12.) liegt über der Grenze, sonst misst der Test nichts.
# Ursache, gemessen mit HIEB_WO=1 (je Bild eine Zeile): im Hieb dreht der Brustwirbel mit bis zu 660 °/s, das Tuch bleibt im Raum
# stehen; Kapseln, die Sperrebenen am Becken und Steife 0,92/Dämpfung 0,52 (Stand 20.12.) ändern den Wert nicht (27 cm vor der Schulter).
# Erst eine vielfach höhere Steife führt das Tuch mit (4: bis 10 cm davor, 8: 3 cm dahinter, 16: 9 cm dahinter; feder.hieb.steife).
# An der Drehung allein ist der Hieb nicht zu erkennen: im Rennen dreht der Brustwirbel bis 721 °/s und 44° aus seiner mittleren
# Lage (Zwerg), im Hieb 660 °/s und 35°; deshalb gilt die Beruhigung für die Bewegungen aus feder.hieb.bewegungen.
# HIEB_FOLGE=1 misst nach dem Hieb weiter und nennt je Bewegung des Helden den größten Wert (Treffer; mit HIEB_LEBEN=1 der Sturz).
# Zeilen „HIEB552 …“, Ende 0/1. Mit Kaufmodellen (ohne: nur im Kerntest am Rechner kein Fehler).
#   godot --headless --path godot --fixed-fps 30 -s res://tests/umhang_hieb_552.gd [-- --nur=1 --schnitt=dieb]
const HELDEN := [
	["HUMAN", "w", "Zauberlehrling", "longsword", 1], ["HUMAN", "w", "Zauberlehrling", "longsword", 2],
	["HUMAN", "m", "Wachsoldat", "longsword", 1], ["HUMAN", "m", "Wachsoldat", "greatsword", 1], ["HUMAN", "w", "Zauberlehrling", "staff", 1]]
const NACH := 20
var fehler := 0
var _sk: Skeleton3D = null
var _posen: Array = []

func _initialize() -> void: _lauf.call_deferred()

func _nach_update() -> void:
	if _sk == null: return
	_posen.resize(_sk.get_bone_count())
	for b in _sk.get_bone_count(): _posen[b] = _sk.get_bone_global_pose(b)

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("HIEB552 %d Fehler (ohne Kauf)" % (0 if OS.get_environment("KERNTEST") == "1" else 1))
		quit(0 if OS.get_environment("KERNTEST") == "1" else 1)
		return
	var regel: Dictionary = Umhang.daten().get("pruefung", {})
	var grenze := float(regel.get("saum_vor_schulter_cm", 0.0)); var mind := float(regel.get("hieb_schwung_cm", 0.0))
	var nur := -1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = int(a.substr(6))
		if a.begins_with("--schnitt="): Umhang.schnitt_probe = a.substr(10)   # K1-031: derselbe Hieb mit diesem Schnitt
	for nr in HELDEN.size():
		if nur >= 0 and nr != nur: continue
		var h: Array = HELDEN[nr]
		var name := "%s_%s/%s/%s/%d" % [h[0], String(h[1]).to_upper(), h[2], h[3], h[4]]
		var r := await _einer(h, name, true)
		if r.is_empty(): continue
		var ok: bool = float(r["vorn"]) <= grenze and float(r["schwung"]) >= mind
		if not ok: fehler += 1
		print("HIEB552 %s%s %s: Saum vor der Schulter %.1f cm (Bild %d, Grenze %.1f), Schwung %.1f cm (mindestens %.1f), Brustwirbel %.0f °/s" % ["" if ok else "FEHLER ", name, r["hieb"], r["vorn"], r["bild"], grenze, r["schwung"], mind, r["dreh"]])
		if nr == 0 or OS.has_environment("HIEB_VORHER"):   # Gegenprobe: frei schwingend liegt das Tuch vor der Schulter
			var r0 := await _einer(h, name + " frei", false)
			if r0.is_empty(): continue
			var rot: bool = float(r0["vorn"]) > grenze
			if nr == 0 and not rot: fehler += 1
			print("HIEB552 %s%s frei schwingend %s: Saum vor der Schulter %.1f cm (Bild %d), Schwung %.1f cm%s" % ["" if rot or nr > 0 else "FEHLER ", name, r0["hieb"], r0["vorn"], r0["bild"], r0["schwung"], " (Gegenprobe: über der Grenze)" if nr == 0 else ""])
	print("HIEB552 %d Fehler" % fehler)
	quit(1 if fehler else 0)

## ein Kampf, ein Angriff des Helden; beruhigt = false: ohne feder.hieb. {} bei Fehler
func _einer(h: Array, name: String, beruhigt: bool) -> Dictionary:
	var saat := int(h[4])
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("forest", Vector2i(12, 25), "LEFT")
	var b := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(h[0])), String(h[2]))
	b.ausstatten()
	b.ausruestung["CLOAK"] = {"uid": 9001, "base": "cloak", "rarity": "COMMON", "ilvl": 1, "rolls": []}
	b.ausruestung.erase("OFF_HAND")
	b.ausruestung["MAIN_HAND"] = {"uid": 9002, "base": String(h[3]), "rarity": "COMMON", "ilvl": 1, "rolls": []}
	b.name = spiel.zustand.name
	b.leben = b.max_leben(); b.mana = b.max_mana()
	if OS.has_environment("HIEB_LEBEN"): b.leben = int(OS.get_environment("HIEB_LEBEN"))
	spiel.werte = b
	spiel.zustand.aussehen = HeldFigur.vorgabe(String(h[2]), String(h[1]), String(h[0]))
	var w: Dictionary = spiel.figur_wahl()
	w["aussehen"] = spiel.zustand.aussehen
	w["volk"] = h[0]
	spiel.held.neu_figur(w)
	if spiel.herde:   # kein Überfall
		spiel.herde.aus = true
		for st in spiel.herde.liste.duplicate(): st.visible = false
		spiel.herde.liste.clear()
	for i in 30: await process_frame
	spiel.probe_saat = func() -> int: return saat
	spiel.kampf_im_wald(spiel.held.kachel, "GRIMM")
	for i in 600:
		await process_frame
		if spiel.get("kampf") != null and spiel.kampf.is_inside_tree() and spiel.kampf.figures.has("hero"): break
	var kf = spiel.kampf
	var held: Node3D = kf.figures.get("hero") if kf != null else null
	var sk := Gebiet.finde(held, "Skeleton3D") as Skeleton3D if held else null
	var apx := Gebiet.finde(held, "AnimationPlayer") as AnimationPlayer if held else null
	if sk == null or apx == null or not Umhang.traegt(sk):
		fehler += 1
		print("HIEB552 FEHLER %s: kein Kampf oder Held ohne Umhang" % name)
		spiel.queue_free()
		return {}
	while kf.verhuellt: await process_frame
	var fall := sk.get_node("CapeDrape")
	if not beruhigt: fall.hieb = {}
	_sk = sk
	sk.skeleton_updated.connect(_nach_update)
	var s3 := sk.find_bone("spine_03"); var ol := sk.find_bone("upperarm_l"); var orr := sk.find_bone("upperarm_r")
	var r3 := sk.get_bone_global_rest(s3).basis.inverse()
	var enden := []
	for s in Umhang.KETTEN: enden.append(sk.find_bone("cape_%s_04" % s))
	var lang := (sk.get_bone_rest(enden[1]).origin.length())   # die Spitze: so lang wie das Glied davor
	var ruhig: Array = ["Gehen", "P1_IdleCombat", "SS_IdleCombat", "Pro_Sword_Idle", "Kampfstehen", "Angriff_Gehen", "SS_WalkForward", "SS_RunForward", "Rennen", "Stehen", ""]
	var befohlen := -1; var seit := -1; var hieb := ""; var ende := -1
	var vorn := -INF; var vorn_bild := 0; var s_min := Vector3(INF, INF, INF); var s_max := -s_min; var dreh := 0.0
	var alt := Basis.IDENTITY; var hat_alt := false
	var folge := OS.has_environment("HIEB_FOLGE"); var danach := {}; var aus := -1   # HIEB_FOLGE: nach dem Hieb weiter messen (Treffer, Sturz)
	for i in 1500:
		_posen = []
		await process_frame
		if kf.ring_open:
			if seit < 0: seit = i
			elif i - seit >= int(kf.RING_MS * kf.ring_faktor / 1000.0 * 30.0) and not (folge and ende >= 0): kf._answer_ring(Mars.GOOD)
		else: seit = -1
		if kf.mars.outcome != "ONGOING":
			if not folge: break
			if aus < 0: aus = i
			if i - aus > 90: break
		if befohlen < 0:
			if kf.busy or kf.playing or not kf.beats.is_empty() or kf.mars.current().side != "PARTY": continue
			for q in 20: await process_frame
			var ts: Array = kf.mars.targets(kf.mars.current())
			if ts.is_empty(): break
			kf.order(["attack", ts[0].id])
			befohlen = i
			continue
		var jetzt := String(apx.current_animation)
		if hieb == "":
			if i - befohlen > 3 and not ruhig.has(jetzt) and not jetzt.begins_with("Gehen") and not jetzt.begins_with("Rennen"): hieb = jetzt
			else: seed(saat)   # die Wahl des Hiebs würfelt figur.gd frei: bis dahin jedes Bild dieselbe Saat
		if hieb == "" or _posen.is_empty():
			if i - befohlen > 400: break
			continue
		if ende < 0 and jetzt != hieb: ende = i
		if ende >= 0 and i - ende > (700 if folge else NACH): break
		var brust := ((_posen[s3] as Transform3D).basis * r3).orthonormalized()
		var zurueck := brust.inverse()
		var s3o: Vector3 = (_posen[s3] as Transform3D).origin
		var nach_vorn := brust * Vector3.BACK   # der Held blickt nach +Z; waagerecht: wie der Spieler es von oben sieht
		nach_vorn.y = 0.0
		nach_vorn = nach_vorn.normalized()
		var schulter: Vector3 = ((_posen[ol] as Transform3D).origin + (_posen[orr] as Transform3D).origin) * 0.5
		var v := -INF; var mitte := Vector3.ZERO
		for e: int in enden:
			var t: Transform3D = _posen[e]
			for p: Vector3 in [t.origin, t.origin + t.basis.y.normalized() * lang]:
				v = maxf(v, (p - schulter).dot(nach_vorn))
			mitte += (zurueck * (t.origin - s3o)) / float(enden.size())
		if folge and ende >= 0:
			var e: Array = danach.get(jetzt, [-INF, 0])
			danach[jetzt] = [maxf(float(e[0]), v * 100.0), int(e[1]) + 1]
			continue
		if v > vorn: vorn = v; vorn_bild = i - befohlen
		s_min = s_min.min(mitte); s_max = s_max.max(mitte)
		var tempo := 0.0
		if hat_alt:
			tempo = rad_to_deg((alt.inverse() * brust).get_rotation_quaternion().get_angle()) * 30.0
			dreh = maxf(dreh, tempo)
		alt = brust; hat_alt = true
		if OS.has_environment("HIEB_WO"):
			print("  %s Bild %3d %-16s vorn %6.1f cm  Brustwirbel %4.0f °/s  Saum im Brustraum %s  halt %.2f" % [name, i - befohlen, jetzt, v * 100.0, tempo, str((mitte * 100.0).snappedf(1.0)), fall.halt])
	sk.skeleton_updated.disconnect(_nach_update)
	_sk = null
	spiel.queue_free()
	for i in 10: await process_frame
	for k: String in danach: print("HIEB552 %s danach %s: Saum vor der Schulter %.1f cm (%d Bilder)" % [name, k, danach[k][0], danach[k][1]])
	if hieb == "":
		fehler += 1
		print("HIEB552 FEHLER %s: der Held hat nicht zugeschlagen" % name)
		return {}
	return {"hieb": hieb, "vorn": vorn * 100.0, "bild": vorn_bild, "schwung": (s_max - s_min).length() * 100.0, "dreh": dreh}
