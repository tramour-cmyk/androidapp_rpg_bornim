# 2179 (Chef 02.12., 07:15, Fund t304.1: „der Held selbst orientiert sich nicht zum Gegner, wenn er abwehren will oder darauf wartet,
# dass er angegriffen wird … hat sich wieder nach vorne orientiert, wo kein Gegner war“; 07:18: „der hat eine Drehbewegung, dafür
# haben wir eine Animation, eine eigene. Also jetzt bitte nicht wieder Lego-Figuren auf der Stelle drehen“): Held und Gefährten stehen
# in Ruhe (warten, abwehren, nach dem eigenen Angriff) mit dem Rumpf zum nächsten lebenden Feind wie die Gegner seit 2065, und der
# Rumpf dreht nie in einem Bild.
# Gemessen je Figur der Partei: (a) Ruhe = RUHE_S lang weder Weg noch Drehung noch eigene Bewegung (nur Grundhaltung); dann einmal je
# Ruhe und je neuem nächsten Feind (der alte fiel) der Winkel Rumpf zum nächsten lebenden Feind (Rand wie figur.gegner_ruhe), Fehler über BLICK_MAX; „nach Angriff“, wenn die Figur
# davor angegriffen hat. (b) jedes Bild: Drehung des Rumpfs gegen das Bild davor, Fehler über SPRUNG_MAX (nicht, solange sie fällt).
# (c) 2179-Ü45 (Chef 21:33: „Da ist jetzt aber die Drehung auf der Stelle. Dafür haben wir doch die kleinen Drehschritte“): eine
# Wende (Drehen_L/R, Drehen180_L/R), die in die Grundhaltung zurückgeht, läuft bis zum Ende ihres Drehteils (Kurve bei WENDE_GANZ
# des Endwinkels); bricht sie vorher ab, dreht der Rumpf ohne die Schritte, Fehler.
# (d) 2179-Ü50 (Chef 21:37: „grundsätzlich muss es so sein. Drehen mit Schritten“): in der Grundhaltung (kein Weg, keine eigene
# Bewegung) dreht der Rumpf nie, auch nicht um kleine Winkel; jedes Bild mit Drehung über STEH_DREH_MAX ist ein Fehler.
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/blick_2179.gd (SEED=7; GEGNER=WOLVES,GRAK … sonst alle
# Probekämpfe Kapitel 1; KLASSE, SOELDNER; BLICK_LOG=1 jede Ruhe). Exit = Zahl der Fehler.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const FPS := 30.0
const BLICK_MAX := 30.0      # Auftrag 2179 (6): höchstens 30° nach Ende der Drehung (wie dreh_2065 DREH_MAX)
const SPRUNG_MAX := 20.0     # Auftrag 2179 (1): kein Bild mit mehr als 20° Drehung auf einmal
const WENDE_GANZ := 0.95     # (c): so weit muss die Kurve der Wende gelaufen sein
const STEH_DREH_MAX := 0.05  # (d) Grad je Bild in der Grundhaltung ohne Weg
const RUHE_S := 1.5          # so lange ruht die Figur, bevor gemessen wird (Ende der Drehung)
const SPIEL_S := 90.0
const GRUND := ["SS_IdleCombat", "Kampfstehen", "Stehen", "Pro_Sword_Idle", "Bogen_ruhe_pfeil"]
const KAEMPFE := ["WOLVES", "RUDEL", "GRAK", "SPIDER", "SCOUT", "RATS", "BATS", "GRIMM", "GOBLINS", "SCOUTS", "SHAMANS", "KOBOLDS",
	"BOARS", "CENTIPEDES", "KROGG", "LEECHES", "SLUGS", "SKELETONS", "WIEDERGAENGER3", "GRABHUNDE"]

var fehler := 0
var ruhen := 0
var spruenge := 0
var wende_bilder := 0     # Bilder in der Drehbewegung (Drehen_L/R, Drehen180_L/R)
var wenden := 0
var wenden_ab := 0       # (c) vor dem Ende des Drehteils abgebrochen
var steh_dreh := 0       # (d) Bilder mit Drehung in der Grundhaltung ohne Weg
var log_an := OS.get_environment("BLICK_LOG") != ""


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, d: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else d


func _lauf() -> void:
	var s := int(_env("SEED", "7"))
	var arten: Array = Array(_env("GEGNER", ",".join(KAEMPFE)).split(","))
	for g in arten:
		await _kampf(g, s)
	print("BLICK2179: %d Fehler, %d Ruhen gemessen (höchstens %.0f° zum nächsten Feind), %d Bilder mit Drehung über %.0f°, %d Bilder in der Drehbewegung, %d Wenden, %d vor Ende des Drehteils abgebrochen, %d Bilder Drehung ohne Schritte, in %d Probekämpfen" % [fehler, ruhen, BLICK_MAX, spruenge, SPRUNG_MAX, wende_bilder, wenden, wenden_ab, steh_dreh, arten.size()])
	quit(fehler)


## 2.3 (Chef 10.12., 06:06 über Sokrates: „E-Mail 1 ja“; Grenzen unverändert): mit der Ebene ist der nächste Feind der, den die Ebene
## wählt: gemessen vom Punkt der Figur zur Form der Ebene im Stand der gezeigten Meldung (ebene.gd _naechster_am_rand). Vorher an der
## Bildform (Kasten um das Modell samt Waffe); standen zwei Feinde fast gleich nah, wählten Bild und Ebene verschieden (GRIMM: Ebene
## Wolf 0,62 m, Grimm 0,63 m; Bild Wolf 0,83 m, Grimm 0,50 m). Der Winkel wird weiter im Bild gemessen
func _feind(kf, f):
	var best = null
	var rand := INF
	var sh: Variant = kf.shown
	var eb: Variant = kf.mars._ebene() if kf.mars._ebene_an() else null
	var mit: bool = eb != null and sh is Dictionary and sh.has("punkte") and sh.has("blicke") and sh.punkte.has(f.fighter.id)
	if mit and sh.has("angreifer_von") and (sh["angreifer_von"] as Dictionary).has(f.fighter.id):
		var aid: String = String((sh["angreifer_von"] as Dictionary)[f.fighter.id])
		var ao = kf.figures.get(aid)
		if ao != null and ao.fighter.side != f.fighter.side and ao.visible and not ao.down and ao.dead_at < 0 and (not sh.has("hp") or int(sh.hp.get(aid, 1)) > 0):
			return ao
	for o in kf.figures.values():
		if o.fighter.side != f.fighter.side and o.visible and not o.down and o.dead_at < 0:
			# Chef 10.12., 09:15 („Ja, zu eins auf jeden Fall ja … Ich drehe mich erst um, wenn der andere verschwunden ist. Ja, Bullshit.“):
			# der Held darf sich zum nächsten Gegner drehen, während der besiegte noch zusammenbricht. Wer nach der gezeigten Meldung
			# kein Leben mehr hat, zählt darum nicht mehr als nächster Feind, auch wenn er im Bild noch fällt
			if sh is Dictionary and sh.has("hp") and int(sh.hp.get(o.fighter.id, 1)) <= 0:
				continue
			var r: float = o.clearance(f.position)
			if mit:
				var oid: String = o.fighter.id
				var key := Arena.modell(o.fighter)
				if not sh.punkte.has(oid) or not sh.blicke.has(oid) or key == "":
					continue     # nach den Regeln dieser Meldung gefallen oder fort
				var pm: Vector2 = sh.punkte[f.fighter.id]
				r = Arena.kapsel_abstand([pm, pm, 0.0], eb.kapsel(eb.neu(oid, o.fighter.side, key, sh.punkte[oid], float(sh.blicke[oid]), [])))
			if r < rand:
				rand = r
				best = o
	return best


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
	var partei: Array = []
	for id in kf.figures:
		if kf.figures[id].fighter.side != "FOES":
			partei.append(id)
	var st := {}     # id -> {yaw, pos, ruhe (Bilder), gemessen, angriff}
	for id in partei:
		var f = kf.figures[id]
		st[id] = {"yaw": f.rotation.y, "pos": f.position, "ruhe": 0, "gemessen": false, "angriff": false, "ziel": null, "wn": "", "wpos": 0.0, "an_vor": ""}
	var n := 0
	while n < int(FPS * SPIEL_S) and kf.mars.outcome == "ONGOING":
		await process_frame
		n += 1
		if kf.ring_open:
			kf._answer_ring(Mars.GOOD)
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING" and kf.mars.pilot_next():
			kf.go_on()
		for id in partei:
			var f = kf.figures[id]
			var z: Dictionary = st[id]
			var dw := rad_to_deg(absf(wrapf(f.rotation.y - z.yaw, -PI, PI)))
			var weg: float = Vector2(f.position.x - z.pos.x, f.position.z - z.pos.z).length()
			z.yaw = f.rotation.y
			z.pos = f.position
			if f.down or f.dead_at >= 0 or not f.visible:
				z.ruhe = 0
				continue
			var an := String(f.anim.current_animation) if f.anim != null else ""
			if an.begins_with("Drehen"):
				wende_bilder += 1
			if z.wn != "" and an != z.wn:     # (c) Wende zu Ende: bis zum Ende ihres Drehteils gelaufen?
				if an in GRUND and not (f.tween and f.tween.is_running()) and f._wende_kurve is Dictionary and f._wende_kurve.has(z.wn):
					var k: PackedFloat32Array = f._wende_kurve[z.wn]
					var i := 0
					while i < k.size() - 1 and absf(k[i]) < WENDE_GANZ * absf(k[k.size() - 1]):
						i += 1
					var t_ende: float = i / 30.0     # Kurve je 1/30 s (Leute.kurve)
					wenden += 1
					if z.wpos < t_ende - 0.05:
						wenden_ab += 1
						fehler += 1
						print("FEHLER 2179 Wende: %s %s Bild %d: %s bei %.2f s abgebrochen, Drehteil bis %.2f s (Drehung ohne Schritte; wende=%s blick_soll=%s)" % [g, id, n, z.wn, z.wpos, t_ende, f.wende, f.blick_soll])
				z.wn = ""
			if an.begins_with("Drehen"):
				z.wn = an
				z.wpos = f.anim.current_animation_position
			if dw > STEH_DREH_MAX and weg < 0.002 and an in GRUND and z.an_vor in GRUND and not (f.tween and f.tween.is_running()):
				steh_dreh += 1
				fehler += 1
				if steh_dreh <= 20 or log_an:
					print("FEHLER 2179 ohne Schritte: %s %s Bild %d: Rumpf %.1f° in %s" % [g, id, n, dw, an])
			z.an_vor = an
			if dw > SPRUNG_MAX:
				spruenge += 1
				fehler += 1
				print("FEHLER 2179 Sprung: %s %s Bild %d: Rumpf %.0f° in einem Bild (%s)" % [g, id, n, dw, f.anim.current_animation if f.anim else "?"])
			var ruht: bool = dw < 0.05 and weg < 0.002 and not (f.tween and f.tween.is_running()) and f.anim != null \
					and String(f.anim.current_animation) in GRUND
			if not ruht:
				if z.ruhe > 0 or f.anim == null or not (String(f.anim.current_animation) in GRUND):
					z.gemessen = false
				if f.anim != null and not (String(f.anim.current_animation) in GRUND) and weg >= 0.002:
					z.angriff = true     # auf dem Weg (zum Angriff oder zurück)
				z.ruhe = 0
				continue
			var ziel = _feind(kf, f)
			if ziel == null:
				continue
			if not is_same(ziel, z.ziel):     # neuer nächster Feind (der alte fiel, ein anderer kam näher): neu ausrichten, neu messen
				z.ziel = ziel
				z.ruhe = 0
				z.gemessen = false
			z.ruhe += 1
			if z.ruhe < int(FPS * RUHE_S) or z.gemessen:
				continue
			z.gemessen = true
			ruhen += 1
			var vor := Vector3(sin(f.rotation.y), 0.0, cos(f.rotation.y))
			var zu := Vector3(ziel.position.x - f.position.x, 0.0, ziel.position.z - f.position.z)
			var grad := rad_to_deg(absf(vor.signed_angle_to(zu, Vector3.UP)))
			var zeile := "%s %s Bild %d%s: Rumpf %.0f° neben %s (nächster Feind, Rand %.2f m)" % [g, id, n, ", nach Angriff" if z.angriff else "", grad, ziel.fighter.id, ziel.clearance(f.position)]
			z.angriff = false
			if grad > BLICK_MAX:
				fehler += 1
				print("FEHLER 2179 Blick: " + zeile)
			elif log_an:
				print("  " + zeile)
	if is_instance_valid(kf):
		kf.queue_free()
	p.queue_free()
	await process_frame
