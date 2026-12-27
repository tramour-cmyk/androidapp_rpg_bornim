# 2199 (Chef 02.12., 21:37: „grundsätzlich muss es so sein. Drehen mit Schritten. Wir haben eine Animation dafür.“; 21:33: „Leute,
# wir sind keine Playmobil-Figuren.“): jede stehende Figur dreht nur mit Schritten (Drehbewegung Drehen_L/R, Drehen180_L/R, Tritte
# der Pfoten, Tritt mit Gehen auf der Stelle), auch um kleine Winkel unter Leute.WENDE_AB. Kleiner Rest unter der Schwelle: der Rumpf
# bleibt stehen (Lyra, Epic: im Stehen hebt der Root Yaw Offset die Drehung ganz auf, bis die Drehbewegung einsetzt).
# Gezählt wird jedes Bild, in dem eine stehende Figur (Weg im Bild unter STEH_M) den Rumpf um mehr als DREH_MIN dreht, ohne dass eine
# Drehbewegung oder ein Tritt läuft. Hat die Figur weder Drehbewegung noch Tritte (Art ohne Mittel), zählt das Bild nicht als Fehler,
# sondern unter „ohne Mittel“ je Art (Frage an die Leitung, Auftrag 2199 Beachte).
# Teil Dorf: village, Leute, Streuner, Held je DORF_S; dazu wendet sich jede stehende Person einmal um 15° und um 5° (Zuwenden), der
# Held spricht die nächste Person an (spiel.sprich) und tritt an eine Nachbarkachel (_aktion).
# Teil Kampf: je Probekampf Kapitel 1 (KAEMPFE wie blick_2179) alle Figuren beider Seiten, SPIEL_S auf Automatik.
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/drehschritt_2199.gd (SEED=7; GEGNER=WOLVES,GRAK … nur diese; dazu 2199-Ü43: jede Drehung in Ruhe mit Tritten dauert mindestens MINDEST_S, Zeile RUHEDREH2199;
# TEIL=dorf|kampf; SPIEL_S=Sekunden je Kampf; DREH_LOG=1 jedes Bild; kurze Fassung für logik.txt: drehschritt_kurz_2199). Exit = Fehlerbilder plus zu schnelle Ruhedrehungen (höchstens 255).
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const FPS := 30.0
const DREH_MIN := 0.1        # Grad je Bild: darunter zählt es nicht als Drehung (Rechenrauschen)
const STEH_M := 0.002        # m je Bild: darunter steht die Figur
const SPIEL_S := 60.0
const ZUWENDEN_S := 4.5      # 2199-Ü43: nach SPIEL_S dreimal jeder stehende Gegner mit Pfotenhalt um 15° verdreht, je 1,5 s
const MINDEST_S := 0.4       # 2199-Ü43 (Sokrates 16:30; wie figur.gd PARTEI_WENDE_MIN_S): eine Drehung in Ruhe mit Tritten dauert mindestens so lange
const DORF_S := 20.0
const KAEMPFE := ["WOLVES", "RUDEL", "GRAK", "SPIDER", "SCOUT", "RATS", "BATS", "GRIMM", "GOBLINS", "SCOUTS", "SHAMANS", "KOBOLDS",
	"BOARS", "CENTIPEDES", "KROGG", "LEECHES", "SLUGS", "SKELETONS", "WIEDERGAENGER3", "GRABHUNDE"]

var fehler := 0
var bilder := 0              # gezählte Drehbilder stehender Figuren (mit und ohne Schritte)
var mit_schritt := 0
var ohne_mittel := {}        # Art -> Bilder
var fehler_je := {}          # Art -> Bilder
var arten := {}              # geprüfte Arten (Name -> Figuren)
var log_an := OS.get_environment("DREH_LOG") != ""
var ruhe_zu_schnell := 0     # 2199-Ü43: Drehungen in Ruhe mit Tritten (figur.gd _face_sanft), kürzer als Figur.PARTEI_WENDE_MIN_S
var ruhe_drehungen := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _lauf() -> void:
	var teil := _env("TEIL", "")
	if teil in ["", "dorf"]:
		await _dorf()
	if teil in ["", "kampf"]:
		var s := int(_env("SEED", "7"))
		for g in Array(_env("GEGNER", ",".join(KAEMPFE)).split(",")):
			await _kampf(g, s)
	for a in fehler_je:
		print("  Fehler %s: %d Bilder" % [a, fehler_je[a]])
	for a in ohne_mittel:
		print("  ohne Mittel (weder Drehbewegung noch Tritte) %s: %d Bilder" % [a, ohne_mittel[a]])
	print("RUHEDREH2199: %d Drehungen in Ruhe mit Tritten zu Ende, %d kürzer als %.2f s" % [ruhe_drehungen, ruhe_zu_schnell, MINDEST_S])
	print("DREHSCHRITT2199: %d Fehler (Bilder Drehung ohne Schritte), %d Drehbilder stehender Figuren, %d mit Schritten, %d ohne Mittel, %d Arten geprüft: %s" % [
		fehler, bilder, mit_schritt, ohne_mittel.values().reduce(func(a, b): return a + b, 0), arten.size(), ", ".join(arten.keys())])
	quit(mini(fehler + ruhe_zu_schnell, 255))


## ein Bild einer Figur werten; z: {yaw, pos}
func _bild(z: Dictionary, yaw: float, pos: Vector3, art: String, schritt: bool, mittel: bool, wo: String) -> void:
	if not z.has("yaw"):
		z.yaw = yaw
		z.pos = pos
		return
	var dw := rad_to_deg(absf(angle_difference(z.yaw, yaw)))
	var weg := Vector2(pos.x - z.pos.x, pos.z - z.pos.z).length()
	z.yaw = yaw
	z.pos = pos
	if weg >= STEH_M or dw <= DREH_MIN:
		return
	bilder += 1
	if schritt:
		mit_schritt += 1
		return
	if not mittel:
		ohne_mittel[art] = int(ohne_mittel.get(art, 0)) + 1
		return
	fehler += 1
	fehler_je[art] = int(fehler_je.get(art, 0)) + 1
	if fehler_je[art] <= 5 or log_an:
		print("FEHLER 2199 ohne Schritte: %s %s: Rumpf %.2f° im Stehen" % [art, wo, dw])


func _leute_schritt(l: Leute) -> bool:
	return l.wende != "" or (l.anim != null and String(l.anim.current_animation).begins_with("Drehen"))


func _streuner_schritt(s) -> bool:
	var f = s.figur
	if f == null or f.anim == null:
		return false
	return String(f.anim.current_animation) == "Gehen" or (f.halt != null and (f.halt.drehen or f.halt.wirkt))


func _streuner_mittel(s) -> bool:
	return s.figur != null and s.figur.weg.has("Gehen")


func _dorf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("village", Vector2i(11, 7), "DOWN")
	for i in 10: await process_frame
	var st := {}
	var held = spiel.held
	var n := 0
	var anstoss := {int(FPS * 6): "15", int(FPS * 10): "5", int(FPS * 13): "sprich", int(FPS * 16): "aktion"}
	while n < int(FPS * DORF_S):
		await process_frame
		n += 1
		if anstoss.has(n):
			var was: String = anstoss[n]
			if was in ["15", "5"]:
				for l in spiel.leute_liste():
					if l.ziel.x < 0 and l.wende == "":
						l.blick = l.rotation.y + deg_to_rad(float(was))
			elif was == "sprich":
				var best = null
				for l in spiel.leute_liste():
					if best == null or l.position.distance_to(held.position) < best.position.distance_to(held.position):
						best = l
				if best:
					spiel.sprich(best)
			else:
				spiel._aktion()
		for l in spiel.leute_liste():
			var id := "leute:" + String(l.daten.get("id", "?"))
			arten["Dorfleute"] = true
			if not st.has(id): st[id] = {}
			_bild(st[id], l.rotation.y, l.global_position, "Dorfleute", _leute_schritt(l), not l.wende_kurve.is_empty(), "%s Bild %d (%s)" % [id, n, l.anim.current_animation if l.anim else "-"])
		for s in root.find_children("*", "Node3D", true, false):
			if s is Streuner and s.visible:
				var art := "Streuner " + String(s.art)
				arten[art] = true
				var id := "streuner:%d" % s.get_instance_id()
				if not st.has(id): st[id] = {}
				_bild(st[id], s.rotation.y, s.global_position, art, _streuner_schritt(s), _streuner_mittel(s), "%s Bild %d" % [id, n])
		if held:
			arten["Held Karte"] = true
			if not st.has("held"): st["held"] = {}
			var an := String(held.anim.current_animation) if held.anim else ""
			var mittel: bool = held.anim != null and held.anim.has_animation("Drehen_L")
			_bild(st["held"], held.rotation.y, held.global_position, "Held Karte", an.begins_with("Drehen"), mittel, "held Bild %d (%s)" % [n, an])
	spiel.queue_free()
	await process_frame


func _kampf(g: String, s: int) -> void:
	seed(s)
	var p = Probe.new()
	p.hero_cls = _env("KLASSE", "FIGHTER")
	p.merc_cls = _env("SOELDNER", "CLERIC")
	root.add_child(p)
	await process_frame
	p.foe = g
	p._start(s)
	for i in 4:
		await process_frame
	var kf = p.fight
	kf.mars.find("merc").auto = true
	kf.mars.find("hero").auto = true
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	while kf.verhuellt:
		await process_frame
	var st := {}
	var rd := {}
	var n := 0
	var spiel_n := int(FPS * float(_env("SPIEL_S", str(SPIEL_S))))
	while n < spiel_n + int(FPS * ZUWENDEN_S) and kf.mars.outcome == "ONGOING":
		await process_frame
		n += 1
		# 2199-Ü43: danach dreimal jeder stehende Gegner mit Pfotenhalt um 15° aus seiner Blickrichtung gesetzt (ein Sprung des Tests,
		# nicht gewertet); er wendet sich in Ruhe zurück (_face_sanft mit Tritten), das wird gewertet
		if n >= spiel_n and (n - spiel_n) % int(FPS * ZUWENDEN_S / 3.0) == 0:
			for id in kf.figures:
				var f = kf.figures[id]
				if f.fighter.monster == null or f.down or f.dead_at >= 0 or f.halt == null or f.flieht or (f.tween and f.tween.is_running()):
					continue
				f.rotation.y += deg_to_rad(15.0 if (n - spiel_n) % int(FPS * ZUWENDEN_S / 1.5) == 0 else -15.0)
				if st.has(id): st[id].clear()
		if kf.ring_open:
			kf._answer_ring(Mars.GOOD)
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING" and kf.mars.pilot_next():
			kf.go_on()
		for id in kf.figures:
			var f = kf.figures[id]
			if not st.has(id): st[id] = {}
			if f.down or f.dead_at >= 0 or not f.visible or f.flieht:
				st[id].clear()     # fällt, liegt, flieht: nicht werten, danach neu anfangen
				continue
			var art: String = ("Partei " + String(id)) if f.fighter.monster == null else (g + ":" + f.art())
			arten[art] = true
			var an := String(f.anim.current_animation) if f.anim else ""
			var schritt: bool = an.begins_with("Drehen") or (f.halt != null and (f.halt.drehen or f.halt.wirkt))
			var mittel: bool = f.halt != null or f._wende_da()
			_bild(st[id], f.rotation.y, f.position, art, schritt, mittel, "%s Bild %d (%s, gang %s, Tween %s)" % [id, n, an, f.gang, f.tween != null and f.tween.is_running()])
			_ruhe_dreh(rd, id, f, art, n)
	if is_instance_valid(kf):
		kf.queue_free()
	p.queue_free()
	await process_frame


## 2199-Ü43 (Sokrates 16:30, Quelle 1040.1: Bewegung höchstens doppelt schnell; Film Wolf 16:25: 17° in 0,07 s, die Tritte unsichtbar):
## jede Drehung in Ruhe mit Tritten (figur.gd _face_sanft, ruhe_dreh), die zu Ende läuft, dauert mindestens MINDEST_S; abgebrochene
## (ein anderer Auftrag übernimmt, _nur_dreh) zählen nicht
func _ruhe_dreh(rd: Dictionary, id, f, art: String, n: int) -> void:
	var laeuft: bool = f.get("ruhe_dreh") == true and f._nur_dreh()
	# Lauf 47347345086 (Chef 04.12.: Test berichtigen): die Messung beginnt erst nach der Blende; eine Drehung, die da schon lief
	# (Beginn in Bild 0, Dauer 0,40 s richtig), sah er nur zum Teil und zählte sie zu kurz. Gewertet wird nur, wessen Anfang er sah
	var erstes: bool = not rd.has("_gesehen_" + str(id))
	rd["_gesehen_" + str(id)] = true
	if laeuft and not rd.has(id):
		rd[id] = {"ab": n, "yaw": f.rotation.y, "ziel": f.dreh_ziel, "mitten": erstes}
	elif not laeuft and rd.has(id):
		var e: Dictionary = rd[id]
		rd.erase(id)
		if e.get("mitten", false):
			return     # Anfang nicht gesehen
		# 438a Teil 2 (13.12., RATS wolf2 Bild 177: die Ratte begann eine Ruhedrehung um 8,9°, ein Bild später übernahm ihr Anlauf und
		# drehte mit 8° je Bild weiter; in genau diesem Bild stand sie 0,1° neben dem alten Ziel und galt als fertig): läuft die
		# Drehung zu Ende, setzt figur.gd ruhe_dreh zurück; steht es noch, hat ein anderer Auftrag übernommen = abgebrochen
		if f.get("ruhe_dreh") == true:
			return
		if absf(rad_to_deg(angle_difference(f.rotation.y, e.ziel))) > 1.0:
			return     # abgebrochen
		var grad := rad_to_deg(absf(angle_difference(e.yaw, f.rotation.y)))
		if grad < 1.0:
			return
		ruhe_drehungen += 1
		var dauer := (n - int(e.ab)) / FPS
		if dauer < MINDEST_S - 1.5 / FPS:
			ruhe_zu_schnell += 1
			print("FEHLER 2199 Ruhedrehung zu schnell: %s %s Bild %d: %.0f° in %.2f s (mindestens %.2f s)" % [art, id, n, grad, dauer, MINDEST_S])
