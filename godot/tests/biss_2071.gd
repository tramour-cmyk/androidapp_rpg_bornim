# 2071 (Systemfrage zu wolf_mess_438 „Wolf im Körper, Schild oder Klinge“, Sokrates 29.11., 09:52): beißt ein Tier in die Klinge in
# der Hand eines Menschen? Alle Probekämpfe wie wege_15894 (jede Art Kapitel 1, gemischte Gruppen), Held und Söldner mit Klinge
# (FIGHTER Langschwert, ROGUE Dolch), Autopilot, 40 s Spielzeit. Je Bild jedes Tier im Biss (Bewegung Biss, Sprungbiss, Bisskette,
# Hauer): seine Kapseln (figur.kapseln) gegen den Kasten jeder Klinge (figur.traegt, ohne Schild, Bogen, Stab), gemessen wie
# wolf_mess_438 (KOERPER_M); dazu Kopf, Kiefer, Zunge gegen den Körper (KOPF_TIEF, wie wolf_mess_438 „Kopf im Getroffenen“).
# Exit 0 = kein Tier tiefer als KOERPER_M in einer Klinge; Kopf tiefer als KOPF_TIEF im Körper nur Auskunft (AUSKUNFT). Aufruf: godot --headless --path godot
# --fixed-fps 30 -s res://tests/biss_2071.gd   (BISS=WOLVES,RATS nur diese)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const KAEMPFE := ["RATS", "WOLVES", "RUDEL", "GRIMM", "SPIDER", "SCOUT", "GOBLINS", "KOBOLDS", "SHAMANS", "BOARS", "CENTIPEDES",
	"LEECHES", "SLUGS", "BATS", "SKELETONS", "WIEDERGAENGER3", "GRABHUNDE", "KROGG", "GRAK"]
const BISSE := ["Biss", "Sprungbiss", "Bisskette", "Hauer"]
const KOERPER_M := 0.03     # wie wolf_mess_438
## Kopf im Getroffenen (wolf_mess_438 KOPF_M −0,03 = Kiefer 0,04 − BISS_TIEF): Kopf, Kiefer, Zunge eines Beißers (Kapsel) höchstens
## so tief im Körper eines Menschen (figur.kapseln, wie das Ziel in _bite_plan)
const KOPF_TIEF := 0.01
const BISS_TEILE := ["head", "jaw", "tongue", "kopf", "fang", "mouth", "maul", "schnauze", "beak"]
const SPIEL_S := 40.0
const ZEIT := 3.0
const RECHNEN_MAX_MS := 60000     # so lange dürfen die Regeln am Stück rechnen, wie dreh_2065 (_takt_warten); länger ist ein FEHLER
## Chef 04.12. (Lauf 47347345086: der linke Flügel der Fledermaus streifte im Anflug 2 Bilder, 0,07 s, durch das Langschwert; „für
## 0,07 Sekunden … ein Flügelschlag … das passt“): Flügelteile an der Klinge bis so viele Bilder nur Auskunft, länger FEHLER;
## Kopf, Kiefer und Körper in der Klinge bleiben FEHLER
const FLUEGEL_TEILE := ["finger", "daumen", "thumb", "wing", "fluegel", "flügel"]
const FLUEGEL_BILDER := 2
## Chef 11.12., 10:53 (👍 auf Telegram, Nachricht 5640, zur Frage „2 Bilder lang steckt die Klinge des Helden in Grimmzahns Kiefer.
## Dulden wie beim Fledermausflügel (👍) oder umbauen (👎)?“ mit Tafel 438a-klinge-im-beisser-2x2.png): seit 438a endet der Biss, der
## trifft, am Körper (Chef 08:26); zuckt oder fällt der Getroffene oder wehrt er einen anderen ab, streift seine Klinge den Kopf des
## Beißers. Bis so viele Bilder in Folge nur Auskunft, länger FEHLER
const KLINGE_BILDER := 2
const KEINE_KLINGE := ["shield", "bow", "staff", "quarterstaff"]

var fehler := 0
var leer_max := 0      # längster Leerlauf am Stück in ms, zum Vergleich mit RECHNEN_MAX_MS (Auskunft)
var arten := {}      # Art der Beißer -> Bilder im Biss gegen einen Menschen mit Klinge


func _initialize() -> void:
	Engine.time_scale = ZEIT
	_lauf.call_deferred()


func _lauf() -> void:
	var nur := OS.get_environment("BISS")
	var n := 0
	for k in KAEMPFE:
		if nur != "" and not k in nur.split(","):
			continue
		n += 1
		await _kampf(k)
	print("BISS2071 %d Kämpfe, Beißer %s, %s; längster Leerlauf %.1f s" % [n, arten, "0 Fehler" if fehler == 0 else "%d FEHLER" % fehler, leer_max / 1000.0])
	quit(1 if fehler > 0 else 0)


func _klinge(was: String) -> bool:
	if was == "":
		return false
	for k in KEINE_KLINGE:
		if was.contains(k):
			return false
	return true


## Leerlauf: das Bild hat alles gezeigt, und nur der Hintergrundfaden der Regeln rechnet (kampfort.worker, echte Zeit). Solche Bilder
## zählen nicht als Spielzeit, sonst prüft der Test auf einem schnellen Rechner weniger Kampf. beats nur unter der Sperre lesen
func _leerlauf(kf: Variant) -> bool:
	kf.beats_lock.lock()
	var leer: bool = kf.beats.is_empty()
	kf.beats_lock.unlock()
	return leer and kf.busy and not kf.playing and not kf.ring_open and kf.worker != null and kf.worker.is_alive()


func _kampf(foe: String) -> void:
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "ROGUE"
	p.foe = foe
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 6:
		await process_frame
	var kf = p.fight
	if kf == null:
		fehler += 1
		print("FEHLER 2071 %s: kein Kampfort" % foe)
		return
	for i in 15:
		await process_frame
	var mars = kf.mars
	for f in mars.fighters():
		if f.side == "PARTY":
			f.auto = true
	mars.set_autopilot(true)
	if not kf.busy:
		kf.go_on()
	var befund := {}     # Tier→Mensch Klinge -> [Bilder, tiefste, erstes Bild]
	var bild := 0     # jedes Bild (Marken, Bilder in Folge)
	var spiel := 0     # Bilder ohne Leerlauf, bis SPIEL_S
	var leer_ab := -1
	var bilder := int(SPIEL_S * 30.0 / ZEIT)
	while spiel < bilder and mars.outcome == "ONGOING":
		await process_frame
		bild += 1
		if _leerlauf(kf):
			if leer_ab < 0:
				leer_ab = Time.get_ticks_msec()
			var leer_ms := Time.get_ticks_msec() - leer_ab
			leer_max = maxi(leer_max, leer_ms)
			if leer_ms > RECHNEN_MAX_MS:
				fehler += 1
				print("FEHLER 2071 %s: die Regeln rechnen länger als %d s" % [foe, RECHNEN_MAX_MS / 1000])
				break
		else:
			leer_ab = -1
			spiel += 1
		for f in mars.fighters():
			if f.side == "PARTY" and f.hp > 0:
				f.hp = maxi(f.hp, f.max_hp)
		if not mars.autopilot:
			mars.set_autopilot(true)
			if not kf.busy:
				kf.go_on()
		for a in kf.figures.values():
			if a.fighter.monster == null or not a.visible or a.down or a.anim == null:
				continue
			if not String(a.anim.current_animation) in BISSE:
				continue
			var wk: Array = a.kapseln()
			for b in kf.figures.values():
				if b.fighter.monster != null or not b.visible or b.down:
					continue
				var kt := -INF
				for c in wk:
					var nm := String(c[3]).to_lower() if c.size() > 3 else ""
					if not BISS_TEILE.any(func(x): return nm.contains(x)):
						continue
					for m in b.kapseln():
						var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(c[0], c[1], m[0], m[1])
						kt = maxf(kt, float(c[2]) + float(m[2]) - pq[0].distance_to(pq[1]))
				if kt > KOPF_TIEF:
					var kk := "%s/%s→%s Kopf im Körper" % [foe, a.fighter.id, b.fighter.id]
					var ke: Array = befund.get(kk, [0, -INF, bild])
					befund[kk] = [ke[0] + 1, maxf(ke[1], kt), ke[2]]
				var hat := false
				for g in b.traegt():
					if not _klinge(String(g[2])):
						continue
					hat = true
					var inv: Transform3D = (g[0] as Transform3D).affine_inverse()
					var box: AABB = g[1]
					var sc: float = absf((g[0] as Transform3D).basis.get_scale().x)
					var tief := -INF
					var tief_fluegel := -INF     # Chef 04.12.: Flügel streift die Klinge kurz (Fledermaus im Anflug), hingenommen bis FLUEGEL_BILDER
					for c in wk:
						var fluegel := FLUEGEL_TEILE.any(func(w: String) -> bool: return String(c[3] if c.size() > 3 else "").to_lower().contains(w))
						for j in 5:
							var q: Vector3 = inv * (c[0] as Vector3).lerp(c[1], j / 4.0)
							var dx := maxf(box.position.x - q.x, q.x - box.end.x)
							var dy := maxf(box.position.y - q.y, q.y - box.end.y)
							var dz := maxf(box.position.z - q.z, q.z - box.end.z)
							var t: float = c[2] - (maxf(dx, maxf(dy, dz)) if dx <= 0 and dy <= 0 and dz <= 0 else Vector3(maxf(dx, 0), maxf(dy, 0), maxf(dz, 0)).length()) * sc
							if fluegel:
								tief_fluegel = maxf(tief_fluegel, t)
							else:
								tief = maxf(tief, t)
					if tief_fluegel > KOERPER_M:
						var fk := "%s/%s→%s Flügel streift Klinge %s" % [foe, a.fighter.id, b.fighter.id, g[2]]
						var fe: Array = befund.get(fk, [0, -INF, bild])
						befund[fk] = [fe[0] + 1, maxf(fe[1], tief_fluegel), fe[2]]
					if tief > KOERPER_M:
						var key := "%s/%s→%s Biss in Klinge %s" % [foe, a.fighter.id, b.fighter.id, g[2]]
						var e: Array = befund.get(key, [0, -INF, bild, -9, 0, 0])
						var folge: int = (int(e[4]) + 1) if int(e[3]) == bild - 1 else 1     # Bilder in Folge
						befund[key] = [e[0] + 1, maxf(e[1], tief), e[2], bild, folge, maxi(int(e[5]), folge)]
				if hat:
					var art := "%s:%s" % [foe, String(a.fighter.monster.get("id", "?"))]
					arten[art] = int(arten.get(art, 0)) + 1
	for key in befund:
		var e: Array = befund[key]
		# Kopf im Körper nur Auskunft (2071: andere Ursachen als die Klinge, Rückmeldung)
		var nur_auskunft: bool = String(key).ends_with("Kopf im Körper") or (String(key).contains("Flügel streift Klinge") and int(e[0]) <= FLUEGEL_BILDER) \
				or (String(key).contains("Biss in Klinge") and int(e[5]) <= KLINGE_BILDER)
		print("%s 2071 %s: ab Bild %d, %d Bilder%s, tiefste %.3f m" % ["AUSKUNFT" if nur_auskunft else "FEHLER", key, e[2], e[0],
			(", längste Folge %d" % int(e[5])) if e.size() > 5 else "", e[1]])
		if not nur_auskunft:
			fehler += 1
	print("BISS2071 %s: %.1f s, %s, %d Befunde" % [foe, spiel * ZEIT / 30.0, mars.outcome, befund.size()])
	if is_instance_valid(kf):
		kf.queue_free()
	p.queue_free()
	await process_frame
