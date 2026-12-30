class_name Begleiter
extends Streuner
# Rudel auf der Karte (Chef 28.12.: „schöner wäre schon, wenn es drin wäre … wenn die hintereinander herlaufen, dass die nicht wieder
# ineinander kollidieren und halbwegs natürlich trotzdem sich noch bewegen“): ein Begleiter eines Streuners. Nur sichtbar: er zählt
# auf keiner Kachel, jagt nicht und greift nie an. Läuft aber der Held in ihn hinein, beginnt der Kampf mit seinem Rudel wie beim
# Anführer (herde.gd _gefolge; nicht in der Schonzeit nach Kampf und Flucht, nicht bei Grimmzahns Leibwache). Der Anführer jagt genau
# wie ohne ihn, beim Streifen bremst er vor ihm und wartet auf Nachzügler (herde.gd _zuegle). Vorbild Packs.kt und MapFollow.kt
# (17d5d605c3^): ein Platz schräg hinter dem Anführer, einer je Seite, er geht im eigenen Takt dorthin, bei Wendungen im Bogen.
# Neu: Leib als Kapsel, freie Bewegung in Metern; er schaut voraus (Anführer nach seinem Gang) und weicht aus, reiht sich an Engstellen
# auf der Spur des Anführers ein und macht ihm Platz. Kein Schritt und keine Drehung, die den Abstand unter „luft“ verkleinert.
# Werte: regeln/rudel.json. Ruhegesten, Hinsetzen, Tritte beim Wenden wie Streuner; umsehen im Stand, ohne den Leib zu drehen (_ruhe).

static var _werte := {}
static func werte() -> Dictionary:
	if _werte.is_empty(): _werte = JSON.parse_string(FileAccess.get_file_as_string("res://regeln/rudel.json"))
	return _werte

static func an() -> bool: return bool(werte()["an"])

## Leib und Platz einer Art (rudel.json „koerper“)
static func leib(monster: String) -> Dictionary:
	var k: Dictionary = werte()["koerper"]
	return k.get(monster, k["sonst"])

## Die ganze Kampfgruppe eines Monsters der Karte (aufruf.gd gegner), der Anführer zuerst; zahl: Begleiter, -1 würfelt wie im Kampf
static func gruppe(monster: String, zahl := -1) -> Array:
	if not GRUPPE.has(monster): return []
	var monsters := {}
	for m in Tabellen.lade().monsters: monsters[m.id] = m
	return AufrufS.gegner(String(GRUPPE[monster]), monsters, Wuerfel.new(null), zahl)

var herde: Herde
var anfuehrer: Streuner
var platz_nr := 0                 # 0 und 1: Seite und Reihenfolge
var reihe := 0                    # der wievielte der Gruppe (Aussehen)
var wach := false
var ort := Vector2.ZERO           # m
var tempo := 0.0                  # m/s, zuletzt wirklich gegangen
var vorn := 0.0
var hinten := 0.0
var breit := 0.3
var masse := {}                   # Platz (zurueck, seite)
var unterwegs := false
var weicht := false               # macht Platz: geht auch quer zum Blick
var richtung := Vector2.ZERO
var soll := 0.0
var los_ms := 0
var denk_ms := 0
var ruhe_ms := 0
var seite_vor := 0.0
var kurs := Vector2.ZERO          # wohin er zuletzt wirklich ging
var kurs_bis := 0                 # vorher kehrt er nicht wieder um
var kopf_bis := 0                 # so lange schaut er mit dem Kopf zur Seite
var streu := Vector2.ZERO
var weg_ms := 0
var weg_pkt: Array[Vector2i] = []
var rennt := false
var nah: Array[Leib] = []         # wem er gerade ausweichen muss (je Entscheidung neu)
var ruhig := false                # steht und niemand ist nahe: rechnet bis zur nächsten Entscheidung nicht
var platz := Vector2.ZERO         # zuletzt gewählter Platz
var hof := Vector2.INF            # Ausweichplatz neben dem Weg des Anführers
var hof_ms := 0
var hof_seit := false             # nur ein Stück dorthin: vorwärts oder rückwärts, ohne umzudrehen
var sinn := 1.0                   # 1 vorwärts, -1 rückwärts: er geht immer längs seines Leibs, nie quer
var fort_ort := Vector2.ZERO      # wie weit er kam: wer nicht vorankommt, bleibt, wo er ist
var fort_ms := 0
var genug := Vector2.INF          # dieser Platz war nicht zu erreichen
var genug_bis := 0                # danach versucht er es noch einmal
var fern_ab := 0                  # seit wann er weit von seinem Platz ist
var sicht_bis := 0                # so lange bleibt er nach dem letzten Blick auf ihn zu sehen
var raus_vor := false             # Leibwache, zwischen Grimmzahn und Wand: nach vorn oder nach hinten heraus, bis raus_bis
var raus_bis := 0
var wache_steht := false          # Leibwache eines Monsters der Geschichte: steht neben ihm, weicht auch dem Helden

## Ein Körper, dem ein Begleiter ausweicht: Kapsel von a nach b; „spaeter“: Enden je „voraus_ms“, herde.gd rechnet sie bei Bedarf
class Leib extends RefCounted:
	var wer: Node3D
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var mitte := Vector2.ZERO
	var halb := 0.0               # halbe Länge der Achse
	var breit := 0.0
	var extra := 0.0
	var schiebt := true           # wer ihm so nahe kommt, dem macht er Platz (nicht dem Helden)
	var spaeter: Array[PackedVector2Array] = []
	var stand_ms := -1
	func setze(p: Vector2, yaw: float, vorn: float, hinten: float) -> void:
		var d := Vector2(sin(yaw), cos(yaw))
		a = p - d * hinten
		b = p + d * vorn
		mitte = (a + b) * 0.5
		halb = (vorn + hinten) * 0.5

static func neu(s: Streuner, i: int, h: Herde) -> Begleiter:
	var b := Begleiter.new()
	b.anfuehrer = s
	b.herde = h
	b.karte = s.karte
	b.reihe = i
	b.platz_nr = i
	b.kachel = s.kachel
	b.blick = s.blick
	var f = b._kaempfer()
	b.art = String(f.monster["id"]) if f != null else s.art
	var gr := float(f.monster.get("scale", 1.0)) if f != null else 1.0
	b.masse = leib(b.art)
	b.vorn = float(b.masse["vorn"]) * gr
	b.hinten = float(b.masse["hinten"]) * gr
	b.breit = float(b.masse["breit"]) * gr
	return b

## im Aussehen wie im Kampf: Wölfe nach ihrer Nummer, Goblins und Kobolde die drei Ausrüstungen, ohne die des Anführers doppelt
func _kaempfer():
	var fs := gruppe(anfuehrer.art, anfuehrer.begleiter)
	if fs.size() <= reihe + 1: return null
	var f = fs[reihe + 1]
	if AufrufS.Mars.koerper_of(f.monster) in Figur.ZWEI: f.nr = anfuehrer.nr + reihe + 1
	else: f.nr = reihe + (1 if anfuehrer.art == "dire_wolf" else 2)     # aufruf.gd starte: die Leibwache zählt ab 1
	return f

func _ready() -> void:
	super()
	name = "Begleiter_" + art
	schlafe()

# ---------------------------------------------------------------- Figur nach und nach (herde.gd _baue_weiter)
const FERTIG := 3
var bau := 0                      # 0 nichts, 1 Modell gelesen, 2 Kopie bereit, FERTIG
var _pfad_modell := ""
var _wer = null

func _baue() -> void: pass        # beim Betreten noch ohne Figur

func _modell() -> String:
	if _wer == null:
		_wer = _kaempfer()
		if _wer != null:
			var f = Figur.new()
			f.fighter = _wer
			_pfad_modell = f._model_path()
			f.free()
	return _pfad_modell

## sein Modell hat in diesem Spiel noch niemand gelesen
func kalt() -> bool: return bau == 0 and _modell() != "" and not ModellSpeicher.hat(_modell(), false)

func baue_stueck(verdeckt: bool) -> void:
	match bau:
		0:
			if _modell() != "": ModellSpeicher.vorlage(_modell(), false)
			bau = 1
		1:
			if _modell() == "" or ModellSpeicher.vorrat(_modell(), false, 1000000 if verdeckt else int(werte()["bau_us"])): bau = 2
		2:
			super._baue()
			bau = FERTIG

func baue_fertig() -> void:
	while bau < FERTIG: baue_stueck(true)

func schlafe() -> void:
	wach = false
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED

func wache(jetzt: int) -> void:
	if wach: return
	wach = true
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	gedreht = anfuehrer.gedreht
	blick = Gang.RICHTUNGEN[Gang.richtung_nr(gedreht)]
	unterwegs = false
	weicht = false
	tempo = 0.0
	soll = 0.0
	sitzt = false
	weg_pkt.clear()
	geste_ab = jetzt + herde.zufall_rudel.randi_range(int(werte()["wach_geste_ms"][0]), int(werte()["wach_geste_ms"][1]))
	ort = _freier_ort()
	_stelle_hin()

func _stelle_hin() -> void:
	position = Vector3(ort.x, 0.0, ort.y)
	rotation.y = gedreht
	kachel = karte.pos_kachel(position)
	von = kachel

static func achse(yaw: float) -> Vector2: return Vector2(sin(yaw), cos(yaw))

# ---------------------------------------------------------------- Abstände
## Luft zwischen dem Leib an p mit Blick yaw und einem anderen von a nach b mit Breite r: unter 0 stecken sie ineinander
func luft_zu(p: Vector2, yaw: float, a: Vector2, b: Vector2, r: float) -> float:
	var d := achse(yaw)
	var grob := (p + d * (vorn - hinten) * 0.5).distance_to((a + b) * 0.5) - (vorn + hinten + a.distance_to(b)) * 0.5 - breit - r
	if grob > float(werte()["luft_grob"]): return grob      # sicher weit genug, untere Schranke
	var q := Geometry2D.get_closest_points_between_segments(p - d * hinten, p + d * vorn, a, b)
	return q[0].distance_to(q[1]) - breit - r

## Luft zu Wänden, Bäumen, Wasser, Schutzort: ab 0 gut (Mitte und Enden des Leibs)
func wand(p: Vector2, yaw: float) -> float:
	var w := werte()
	var d := achse(yaw)
	var l := herde.wandluft(p) - float(w["wand_mitte"])
	if vorn > breit: l = minf(l, minf(herde.wandluft(p + d * vorn), herde.wandluft(p - d * hinten)) - float(w["wand_spitze"]))
	return l

## kleinste Luft zu allen in der Nähe, k: Stufe der Vorausschau (0 jetzt, dann „voraus_ms“)
func luft(p: Vector2, yaw: float, k := 0, ohne: Node3D = null) -> float:
	var l := INF
	for o in nah:
		if o.wer == ohne: continue
		if k == 0: l = minf(l, luft_zu(p, yaw, o.a, o.b, o.breit) - o.extra)
		else:
			var e := herde.spaeter(o)[k - 1]
			l = minf(l, luft_zu(p, yaw, e[0], e[1], o.breit) - o.extra)
	return l

func _strecke_frei(a: Vector2, b: Vector2) -> bool:
	var n := maxi(1, ceili(a.distance_to(b) / float(werte()["strecke_schritt"])))
	for i in range(1, n + 1):
		if herde.wandluft(a.lerp(b, float(i) / n)) < float(werte()["wand_mitte"]) - float(werte()["toleranz"]): return false
	return true

## für den ersten Platz nach dem Aufwachen (ungesehen): der eigene Platz, sonst rings um den Anführer, was frei ist
func _freier_ort() -> Vector2:
	nah = herde.leiber_um(self)
	var mitte := Vector2(anfuehrer.position.x, anfuehrer.position.z)
	var best := mitte
	var bl := -INF
	var proben: Array[Vector2] = [_platz()]
	var n := int(werte()["wach_richtungen"])
	for ring: float in werte()["wach_ringe"]:
		for i in n: proben.append(mitte + achse(gedreht + PI + i * TAU / n) * ring)
	for p: Vector2 in proben:
		if not _strecke_frei(mitte, p) and herde.wandluft(p) < float(werte()["wand_mitte"]): continue
		var l := minf(wand(p, gedreht) + float(werte()["luft"]), luft(p, gedreht))
		if l >= float(werte()["luft"]): return p
		if l > bl: bl = l; best = p
	return best

# ---------------------------------------------------------------- Platz
func _platz() -> Vector2:
	var w := werte()
	var m := Vector2(anfuehrer.position.x, anfuehrer.position.z)
	var f := achse(anfuehrer.lauf_yaw)
	var s := Vector2(f.y, -f.x) * (-1.0 if platz_nr % 2 == 0 else 1.0)
	var zurueck := float(masse["zurueck"]) + float(w["versatz"]) * platz_nr
	var seite := float(masse["seite"])
	if wache_steht:
		zurueck = float(w["wache_zurueck"])
		seite = float(w["wache_seite"])
	if anfuehrer.flieht: zurueck = 0.0      # neben ihm her, nicht zwischen ihn und den Helden
	for k: float in w["platz_enger"]:
		var p := m - f * zurueck + s * seite * k + streu * k
		if herde.wandluft(p) >= float(w["wand_mitte"]) and _strecke_frei(m, p): return p
	# Engstelle: hintereinander auf der Spur des Anführers
	var rest := absf(zurueck) + platz_nr * (vorn + hinten + 2.0 * breit)
	var vor := m
	for i in range(anfuehrer.spur.size() - 1, -1, -1):
		var q: Vector2 = anfuehrer.spur[i]
		var d := vor.distance_to(q)
		if d >= rest: return vor.lerp(q, rest / maxf(d, 0.001))
		rest -= d
		vor = q
	return vor if vor != m else ort

# ---------------------------------------------------------------- je Bild (herde.gd)
func geh(jetzt: int, dt: float, held_pos: Vector3) -> void:
	var w := werte()
	jagt = anfuehrer.jagt
	if wache_steht and _geh_raus(jetzt, dt, held_pos): return
	if jetzt >= denk_ms:
		denk_ms = jetzt + int(w["entscheid_ms"])
		nah = herde.leiber_um(self)
		_entscheide(jetzt)
		_halte_kurs(jetzt)
		ruhig = not unterwegs and tempo <= 0.0 and luft(ort, gedreht) > float(w["luft_ruhig"])
	# Tempo weich, im Gehen dreht er mit, weite Wenden erst fast auf der Stelle
	var ziel := atan2(float(blick.x), float(blick.y))
	if unterwegs: ziel = _yaw_zu(richtung) if richtung != Vector2.ZERO and (wache_steht or soll > 0.0) else gedreht     # wartet er, dreht er sich nicht
	var rest := absf(angle_difference(gedreht, ziel))
	var ging := 0.0
	if not ruhig or rest > DREH_TRITT or tritt_dreht:
		ging = _bewege(jetzt, dt, ziel, rest)
		_stelle_hin()
	var steht_still := not unterwegs or soll <= 0.0 and tempo <= 0.0      # auch wer unterwegs wartet
	if not steht_still and kopf_bis > 0: _kopf(0.0)
	if steht_still and not stand: _kopf_bald(jetzt)
	stand = steht_still
	if steht_still and jetzt >= ruhe_ms:
		ruhe_ms = jetzt + int(w["ruhe_takt_ms"])
		_ruhe(jetzt)
	_bild(jetzt, ging, held_pos)

## der Blick, mit dem er in Richtung r geht: weicht er nur aus, vorwärts oder rückwärts, je nachdem, was näher liegt (nie über 90 Grad
## zu drehen); sonst das Gesicht voran
func _yaw_zu(r: Vector2) -> float:
	var yaw := atan2(r.x, r.y)
	if not weicht: return yaw
	if absf(angle_difference(gedreht, yaw)) > PI / 2.0 + float(werte()["rueck_treu"]) * sinn: yaw += PI
	return _schraeg(yaw)

## leicht schräg geht er, ohne sich ganz dorthin zu drehen
func _schraeg(yaw: float) -> float:
	var d := angle_difference(gedreht, yaw)
	return gedreht + signf(d) * maxf(0.0, absf(d) - float(werte()["schraeg"]))

## wohin er mit Blick yaw tritt: längs seines Leibs, beim Ausweichen bis „schraeg“ daneben
func _schritt_yaw(yaw: float) -> Vector2:
	var a := achse(yaw) * sinn
	if not weicht or richtung == Vector2.ZERO: return a
	var s := float(werte()["schraeg"])
	return a.rotated(clampf(a.angle_to(richtung), -s, s))

## ein Bild weiter; Ergebnis: wie schnell er dabei wirklich war (m/s), unter 0 rückwärts
func _bewege(jetzt: int, dt: float, ziel: float, rest: float) -> float:
	var w := werte()
	var alt := ort
	var v_soll := soll if unterwegs else 0.0
	var s_soll := 1.0 if richtung == Vector2.ZERO or achse(ziel).dot(richtung) >= 0.0 else -1.0
	if v_soll > 0.0 and s_soll != sinn:      # erst anhalten, dann in die andere Richtung
		if tempo > 0.0: v_soll = 0.0
		else: sinn = s_soll
	v_soll *= clampf(1.0 - (rest - float(w["dreh_voll"])) / (DREH_FREI * float(w["dreh_halt"])), 0.0, 1.0)
	tempo = move_toward(tempo, v_soll, float(w["beschleunigen" if v_soll > tempo else "bremsen"]) * dt)
	# drehen: auf der Stelle nur mit Tritten (2199)
	var steht := tempo < float(w["gehen_ab"])
	tritt_dreht = steht and (rest > DREH_TRITT or (tritt_dreht and rest > 0.001))
	if not steht or tritt_dreht:
		var neu_yaw := Leute.drehe(gedreht, ziel, float(w["drehen_jagd" if jagt or weicht else "drehen"]) * dt)
		if _darf(ort, neu_yaw): gedreht = neu_yaw
		elif unterwegs:      # stößt beim Wenden an: ein Stück dorthin, wo er dafür Platz hat
			# nur, wenn er dort mehr Platz hat als hier, sonst springt er zwischen zwei gleich engen Flecken hin und her (30.12.: 588-mal in 78 s)
			var bl := minf(wand(ort, neu_yaw), luft(ort, neu_yaw) - float(w["luft"]))
			var bp := ort
			var n := int(w["wende_richtungen"])
			for i in n:
				var p := ort + achse(i * TAU / n) * float(w["tempo_ruhe"]) * dt
				var l := minf(wand(p, neu_yaw), luft(p, neu_yaw) - float(w["luft"]))
				if l > bl and _darf(p, gedreht): bl = l; bp = p
			if bp == ort: tritt_dreht = false
			if tempo < float(w["tempo_ruhe"]): tempo = 0.0      # erst wenden, dann gehen (wer läuft, bremst von selbst), sonst schiebt ihn jeder Schritt wieder an die Wand
			ort = bp
		else:
			tritt_dreht = false
			blick = Gang.RICHTUNGEN[Gang.richtung_nr(gedreht)]      # kein Platz dafür: schaut weiter, wohin er schaut
	if tempo > 0.0:
		var p := ort + _schritt_yaw(gedreht) * tempo * dt
		if _darf(p, gedreht): ort = p
		else:
			tempo = 0.0
			denk_ms = mini(denk_ms, jetzt + int(w["stoss_denk_ms"]))
	_schiebe(dt)
	if wache_steht: _zuegle_schub(alt, dt)
	var ds := ort - alt
	return ds.length() * (-1.0 if ds.dot(achse(gedreht)) < 0.0 else 1.0) / maxf(dt, 0.0001)

## Die Leibwache kommt nie schneller vom Fleck, als ihre Beine mitgehen, und läuft an, statt zu springen (30.12.: bis 0,2 m in einem
## Bild rückwärts); drängen Held und Grimmzahn sie abwechselnd, hebt sich das auf und sie steht, statt zu pendeln
var schub := Vector2.ZERO      # m/s, zuletzt
func _zuegle_schub(alt: Vector2, dt: float) -> void:
	var w := werte()
	var will := (ort - alt) / dt
	var hoechst := float(w["wache_weichen"])
	will = will.limit_length(hoechst)
	schub = schub.move_toward(will, float(w["wache_anlauf" if will.length() > schub.length() else "wache_halt"]) * dt)
	var p := alt + schub * dt
	if _enger(alt, p):      # der Schwung trägt ihn an die Wand oder in Grimmzahn: nur so, wie er wollte, sonst bleibt er stehen
		schub = will.limit_length(minf(hoechst, schub.length()))
		p = alt + schub * dt
		if _enger(alt, p):
			schub = Vector2.ZERO
			p = alt
	ort = p

## Grimmzahn wartet mit dem Drehen, weil dieser Wolf ihm im Weg steht (herde.gd _dreh_frei): Klemmt der an der Wand, kommt er mit den
## kleinen Schritten oben nicht frei (30.12.: Grimmzahn drehte dann durch ihn hindurch). Er sucht den kürzesten Weg aus dem Kreis, den
## Grimmzahn beim Drehen streift, Schritt für Schritt mit Wenden, auch rückwärts und längs der Wand, und geht ihn in gewöhnlichem Tempo
var im_weg_ms := 0      # so lange wartet Grimmzahn schon auf ihn
var raus_weg: Array[Vector3] = []      # Ort (x, y) und Blick (z)
var _such_offen: Array[Array] = []     # [Schätzung, Nummer], sortiert
var _such_lage: Array[Vector3] = []
var _such_von: PackedInt32Array = []
var _such_kosten: PackedFloat32Array = []
var _such_da := {}
var _such_grenze := Vector3.ZERO
var _such_ab := 0      # vorher sucht er nicht neu
var raus_ms := 0       # zuletzt vorangekommen

## true: er sucht noch oder geht hinaus, alles andere ruht
func _geh_raus(jetzt: int, dt: float, held_pos: Vector3) -> bool:
	var w := werte()
	if raus_weg.is_empty() and (im_weg_ms < int(w["raus_ab_ms"]) or jetzt < _such_ab):
		_such_offen.clear()
		return false
	nah = herde.leiber_um(self)
	var alt := ort
	if raus_weg.is_empty():
		_such_raus(jetzt)
	else:
		var z := raus_weg[0]
		var hin := Vector2(z.x, z.y) - ort
		var dreh := angle_difference(gedreht, z.z)
		var t := maxf(hin.length() / float(w["tempo_ruhe"]), absf(dreh) / float(w["drehen"]))
		var k := minf(1.0, dt / maxf(t, 0.0001))
		if _raus_frei(ort + hin * k, gedreht + dreh * k, _such_grenze - Vector3.ONE * float(w["toleranz"])):
			ort += hin * k
			gedreht += dreh * k
			raus_ms = jetzt
			if k >= 1.0: raus_weg.pop_front()
		elif jetzt - raus_ms > int(w["eng_ms"]):      # jemand trat dazwischen: neu suchen
			raus_weg.clear()
		schub = (ort - alt) / maxf(dt, 0.0001)
		if raus_weg.is_empty():
			_steh(jetzt)
			denk_ms = 0
	tempo = 0.0
	tritt_dreht = not raus_weg.is_empty() and jetzt - raus_ms < int(w["nach_ms"])
	_stelle_hin()
	var ds := ort - alt
	_bild(jetzt, ds.length() * (-1.0 if ds.dot(achse(gedreht)) < 0.0 else 1.0) / maxf(dt, 0.0001), held_pos)
	return true

## so nah darf er Wand, Leibern und dem Helden dabei höchstens kommen (steht der schon in ihm, zählt er nicht): an der Wand um raus_wand enger als sonst, und steht er schon enger, nicht noch enger
func _raus_grenze() -> Vector3:
	var h: Node3D = herde.spiel.held
	return Vector3(minf(-float(werte()["raus_wand"]), wand(ort, gedreht)), minf(float(werte()["wache_eng"]), luft(ort, gedreht, 0, h)), 0.0 if luft(ort, gedreht) >= 0.0 else -INF)

func _raus_frei(p: Vector2, yaw: float, g: Vector3) -> bool:
	return wand(p, yaw) >= g.x and luft(p, yaw, 0, herde.spiel.held) >= g.y and luft(p, yaw) >= g.z

## was ihm bei dieser Lage noch bis aus dem Kreis fehlt (m)
func _raus_rest(p: Vector2, yaw: float) -> float:
	var k := leib(anfuehrer.art)
	var m := Vector2(anfuehrer.position.x, anfuehrer.position.z)
	return maxf(0.0, float(werte()["luft"]) - luft_zu(p, yaw, m, m, float(k["vorn"]) + float(k["breit"])))

## je Bild ein Stück weiter, damit nichts ruckelt
func _such_raus(jetzt: int) -> void:
	var w := werte()
	if _such_offen.is_empty():
		_such_lage = [Vector3(ort.x, ort.y, gedreht)]
		_such_von = [-1]
		_such_kosten = [0.0]
		_such_da = {Vector3i.ZERO: 0}
		_such_offen = [[_raus_rest(ort, gedreht), 0]]
		_such_grenze = _raus_grenze()
	var grenze := _such_grenze
	var weit := float(w["raus_schritt"])
	var dreh := TAU / float(w["raus_richtungen"])
	for i in int(w["raus_je_bild"]):
		if _such_offen.is_empty() or _such_lage.size() > int(w["raus_hoechst"]):      # kein Weg hinaus: er bleibt, und Grimmzahn auch
			_such_offen.clear()
			_such_ab = jetzt + int(w["aufgeben_ms"])
			return
		var nr: int = _such_offen.pop_front()[1]
		var l := _such_lage[nr]
		var p := Vector2(l.x, l.y)
		if _raus_rest(p, l.z) <= 0.0:
			raus_weg.clear()
			while _such_von[nr] >= 0:
				raus_weg.push_front(_such_lage[nr])
				nr = _such_von[nr]
			raus_ms = jetzt
			_such_offen.clear()
			return
		for sinn_: float in [0.0, 1.0, -1.0]:
			for d: float in [0.0, dreh, -dreh]:
				for s: float in [0.0, float(w["schraeg"]), -float(w["schraeg"])]:
					if sinn_ == 0.0 and (d == 0.0 or s != 0.0) or d != 0.0 and s != 0.0: continue
					var q := p + achse(l.z + d * 0.5 + s) * sinn_ * weit
					var o := Vector3i(roundi((q.x - ort.x) / weit), roundi((q.y - ort.y) / weit), posmod(roundi((l.z + d - gedreht) / dreh), int(w["raus_richtungen"])))
					var kosten := _such_kosten[nr] + absf(sinn_) * weit + absf(d) * float(w["hof_dreh"])
					if _such_da.has(o) and _such_kosten[_such_da[o]] <= kosten + 0.0001: continue
					if not _raus_frei(q, l.z + d, grenze) or not _raus_frei((p + q) * 0.5, l.z + d * 0.5, grenze): continue
					_such_da[o] = _such_lage.size()
					var e := [kosten + _raus_rest(q, l.z + d), _such_lage.size()]
					_such_offen.insert(_such_offen.bsearch(e), e)
					_such_lage.append(Vector3(q.x, q.y, l.z + d))
					_such_von.append(nr)
					_such_kosten.append(kosten)

## steckt er bei p tiefer in der Wand, in Grimmzahn oder im anderen Wolf als bei a (der Held zählt nicht: er läuft selbst in sie hinein)
func _enger(a: Vector2, p: Vector2) -> bool:
	if wand(p, gedreht) < minf(0.0, wand(a, gedreht)): return true
	return luft(p, gedreht, 0, herde.spiel.held) < minf(float(werte()["wache_eng"]), luft(a, gedreht, 0, herde.spiel.held))

## ein Schritt oder eine Drehung ist erlaubt, wenn danach genug Luft ist oder es wenigstens nicht enger wird
func _darf(p: Vector2, yaw: float) -> bool:
	var wn := wand(p, yaw)
	if wn < 0.0 and wn < wand(ort, gedreht) - 0.0001: return false
	var l := luft(p, yaw)
	if l < float(werte()["luft"]) and l < luft(ort, gedreht): return false
	if not wache_steht: return true
	var held: Node3D = herde.spiel.held      # dem Helden weicht die Leibwache nicht in Grimmzahn hinein aus
	return luft(p, yaw, 0, held) >= minf(float(werte()["luft"]), luft(ort, gedreht, 0, held))

## wer ihm zu nahe kommt (der Anführer dreht oder kehrt um), dem macht er Platz: vom nächsten Punkt weg, sonst seitlich daran vorbei
func _schiebe(dt: float) -> void:
	# die Leibwache macht zuerst Grimmzahn Platz, dann dem Helden, aber nie in Grimmzahn hinein
	if _schiebe_weg(dt, herde.spiel.held if wache_steht else null) or not wache_steht: return
	_schiebe_weg(dt, null)

## ohne: wer dabei nicht zählt; false: niemand ist ihm zu nahe
func _schiebe_weg(dt: float, ohne: Node3D) -> bool:
	var noetig := float(werte()["luft"])
	var l := INF
	var n := Vector2.ZERO
	var d := achse(gedreht)
	var bei := 0.0      # wo an seinem Leib (m vor der Mitte) der andere ihm am nächsten ist
	for o in nah:
		if not o.schiebt and not wache_steht or o.wer == ohne: continue
		var q := Geometry2D.get_closest_points_between_segments(ort - d * hinten, ort + d * vorn, o.a, o.b)
		var a := q[0].distance_to(q[1]) - breit - o.breit
		if a < l:
			l = a
			n = (q[0] - q[1]) if q[0].distance_to(q[1]) > 0.01 else (ort - o.mitte)
			bei = (q[0] - ort).dot(d)
	if l >= noetig or n == Vector2.ZERO: return false
	n = n.normalized()
	denk_ms = 0
	var s := minf(float(werte()["wache_weichen" if wache_steht else "weichen"]) * dt, noetig - l + float(werte()["toleranz"]))
	var wo := wand(ort, gedreht)
	var lo := luft(ort, gedreht, 0, ohne)
	# zwischen Grimmzahn und der Wand: gleich längs des eigenen Leibs heraus, zum näheren Ende hin, sonst schwenkt der durch ihn hindurch
	if wache_steht and ohne != null and wand(ort + n * s, gedreht) < minf(0.0, wo):
		tempo = 0.0
		if herde.jetzt >= raus_bis: raus_vor = vorn - bei >= bei + hinten
		raus_bis = herde.jetzt + int(werte()["eng_ms"])      # bei der Richtung bleibt er, sonst rückt er davor nur hin und her
		var e := d if raus_vor else -d
		var schritt := float(werte()["wache_weichen"]) * dt
		var dreh := float(werte()["drehen_jagd"]) * dt
		var best := -INF
		var bp := ort
		var by := gedreht
		for a: float in werte()["wache_raus"]:
			for y: float in [0.0, dreh, -dreh]:
				var p := ort + e.rotated(a) * schritt
				if wand(p, gedreht + y) < minf(0.0, wo): continue
				var lp := luft(p, gedreht + y, 0, ohne)
				if lp > best and lp >= minf(lo, 0.0): best = lp; bp = p; by = gedreht + y      # nie selbst in ihn hinein
		if best > -INF:
			ort = bp
			gedreht = by
			return true
	for a: float in werte()["winkel_schieben"]:
		var p := ort + n.rotated(a) * s
		var wn := wand(p, gedreht)
		if (wn >= 0.0 or wn >= wo) and luft(p, gedreht, 0, ohne) >= lo - 0.0001 and (ohne != null or not wache_steht or _darf(p, gedreht)):
			ort = p
			return true
	return true

## Wie nahe kommt ihm der Weg, den ein Anführer noch vor sich hat: [Luft zum Weg, Strecke bis dahin]
func weg_vor(wer: Streuner, p: Vector2, yaw: float) -> Array:
	var l := INF
	var bei := 0.0
	var s := 0.0
	var k := leib(wer.art)
	var lp := wer.pfad
	if wer.wendet:      # dreht erst auf der Stelle: der ganze Kreis seiner Länge zählt
		l = luft_zu(p, yaw, lp[0], lp[0], float(k["vorn"]) + float(k["breit"]))
		bei = float(werte()["warte_ab"])
	for i in range(1, lp.size()):
		# das letzte Stück reicht bis zu seiner Nase
		var bis := lp[i] + ((lp[i] - lp[i - 1]).normalized() * float(k["vorn"]) if i == lp.size() - 1 else Vector2.ZERO)
		var a := luft_zu(p, yaw, lp[i - 1], bis, float(k["breit"]))
		if a < l - float(werte()["toleranz"]):
			l = a
			bei = s + maxf(0.0, (p - lp[i - 1]).dot((lp[i] - lp[i - 1]).normalized()))
		s += lp[i - 1].distance_to(lp[i])
	return [l, bei]

## die Anführer in der Nähe, die gerade gehen oder gleich losgehen
func _gehende() -> Array[Streuner]:
	var r: Array[Streuner] = []
	for o in nah:
		if o.wer is Streuner and not o.wer is Begleiter and (o.wer as Streuner).pfad.size() > 1: r.append(o.wer)
	return r

func _entscheide(jetzt: int) -> void:
	var w := werte()
	var fuehrt := anfuehrer.lauf_v.length()
	weicht = false
	# kommen ihm der eigene Anführer und noch ein anderer zugleich entgegen, endet der Gang des eigenen auf der nächsten Kachel
	if anfuehrer.gang != null and not jagt:
		var eng_um := _gehende().filter(func(s: Streuner) -> bool:
			var v := weg_vor(s, ort, gedreht)
			return float(v[0]) < float(w["luft_plan"]) and float(v[1]) < float(w["zange_ab"]))
		if eng_um.size() > 1 and anfuehrer in eng_um: anfuehrer.gang.kuerze(jetzt)
	# ein Anführer kommt noch vorbei: aus seinem Weg gehen, dort warten, dann (beim eigenen) hinterher
	for wer in _gehende():
		var v := weg_vor(wer, ort, gedreht)
		if float(v[0]) < float(w["luft_weg"]) and float(v[1]) > breit:
			if hof == Vector2.INF or jetzt >= hof_ms:
				hof_ms = jetzt + int(w["weg_neu_ms"])
				if hof == Vector2.INF or not _hof_gut(hof, gedreht if ort.distance_to(hof) < float(w["hof_da"]) else _hof_yaw(hof - ort, hof_seit), _gehende()): hof = _hof()     # er bleibt bei dem Fleck, solange der taugt
			if hof != Vector2.INF:
				unterwegs = true
				sitzt = false
				weicht = hof_seit or float(v[1]) < float(w["hof_quer"])      # keine Zeit mehr, sich erst zu drehen
				var rest := ort.distance_to(hof)
				if rest < float(w["mitte_ab"]): soll = 0.0      # ist da und wartet
				elif not _steuere((hof - ort) / rest, minf(maxf(float(w["tempo_ruhe"]), wer.lauf_v.length()), rest * float(w["zug"]) + float(w["tempo_min"]))):
					if wer.gang != null or wache_steht: _weiche()
					else: soll = 0.0      # er plant erst: ein Gefährte steht noch davor, also warten
				return
		elif wer == anfuehrer and float(v[0]) < float(w["warte_weg"]) and (float(v[1]) > float(w["warte_ab"]) or wache_steht) and not wer.flieht:
			hof = Vector2.INF
			soll = 0.0
			return
	hof = Vector2.INF
	if anfuehrer.stoss_ms > int(w["stoss_ab_ms"]) and luft(ort, gedreht) < float(w["luft_plan"]):      # er hält vor ihm: heraus, wohin am meisten Platz ist
		_weiche()
		return
	platz = _platz()
	var d := platz - ort
	var eng := INF
	for k in range(1, (w["voraus_ms"] as Array).size() + 1): eng = minf(eng, luft(ort, gedreht, k))
	if eng < float(w["luft"]) and eng < luft(ort, gedreht) - float(w["toleranz"]) * 0.5 and fuehrt + soll < float(w["tempo_min"]) or eng < 0.0 and not unterwegs:
		_weiche()
		return
	if wache_steht and not jagt and luft(platz, gedreht) < float(w["luft"]):      # auf seinem Platz ist gerade Grimmzahn (er wendet sich dem Helden zu) oder der Held: er bleibt, wo er steht
		if unterwegs: _steh(jetzt)
		return
	# Jagd: liegt sein Platz vom Helden weg, läuft er nicht erst dorthin: gleich neben dem Anführer her, etwas langsamer, bis der vorbei ist
	var hp: Vector3 = herde.spiel.held.position
	if (jagt or anfuehrer.alarm_bis > jetzt) and not anfuehrer.flieht and d.length() < float(w["jagd_halt"]) and d.dot(Vector2(hp.x, hp.z) - ort) < 0.0:
		los_ms = 0
		sitzt = false
		unterwegs = fuehrt >= float(w["tempo_min"]) and _steuere(anfuehrer.lauf_v.normalized(), fuehrt * float(w["jagd_neben"]))
		if not unterwegs: soll = 0.0
		return
	if not unterwegs:
		if d.length() < float(w["los_ab"]) or fuehrt < float(w["tempo_min"]) and jetzt < genug_bis and genug.distance_to(platz) < float(w["los_ab"]) and (wache_steht or d.length() < float(w["weit_ab"])):
			los_ms = 0
			return
		if los_ms == 0:      # jeder geht in seinem eigenen Augenblick los; in der Jagd gleich
			var z: Array = w["warte_ms"]
			los_ms = jetzt + (int(z[0]) if jagt else herde.zufall_rudel.randi_range(int(z[0]), int(z[1])))
			if sitzt: los_ms += int(w["aufsteh_ms"])
			sitzt = false
		if jetzt < los_ms: return
		unterwegs = true
		los_ms = 0
		fort_ms = jetzt
		fort_ort = ort
	elif d.length() < float(w["an_ab"]) and fuehrt < float(w["tempo_min"]):
		_steh(jetzt)
		return
	# kommt er bei stehendem Anführer nicht voran (andere stehen dort), bleibt er, wo er ist
	if fort_ort.distance_to(ort) > float(w["fort_ab"]):
		fort_ms = jetzt
		fort_ort = ort
	elif fuehrt < float(w["tempo_min"]) and jetzt - fort_ms > int(w["aufgeben_ms"]) * (1.0 if wache_steht or d.length() < float(w["weit_ab"]) else float(w["aufgeben_weit"])):
		genug = platz
		genug_bis = jetzt + (0 if _wache_nah() else int(w["genug_ms"]))
		_steh(jetzt)
		return
	var raus := jetzt >= kurs_bis or anfuehrer.flieht or luft(ort, gedreht) < float(w["luft"])     # sonst trippelt er vor einem Wartenden hin und her
	# er will, kommt aber nicht vom Fleck: im engen Gang fehlt ihm der Platz zum Wenden
	if raus and jetzt - fort_ms > int(w["eng_ms"]) and tempo < float(w["tempo_min"]) and _in_die_mitte(): return
	# Wunsch: mit dem Anführer mit, dazu der Zug zum Platz; ist der Weg verstellt, um das Hindernis herum
	var hoechst := maxf(float(w["tempo_ruhe" if d.length() < float(w["weit_ab"]) else "tempo_weit"]), fuehrt * remap(clampf(d.length(), float(w["los_ab"]), float(w["weit_ab"])), float(w["los_ab"]), float(w["weit_ab"]), float(w["aufholen"]), float(w["aufholen_weit"])))
	var wunsch := anfuehrer.lauf_v + d * float(w["zug"])
	var bis := INF
	if not _strecke_frei(ort, platz):
		var um := _wegpunkt(platz, jetzt) - ort
		if weg_pkt.size() < 2 and um.length() < float(w["los_ab"]) and not wache_steht:      # dorthin führt kein Weg: er bleibt, statt um die Mitte seiner Kachel zu kreisen
			genug = platz
			genug_bis = jetzt + int(w["genug_ms"])
			_steh(jetzt)
			return
		bis = maxf(0.0, um.length() - vorn)
		wunsch = um.normalized() * hoechst
	var v := clampf(wunsch.length(), 0.0, hoechst)
	if v < float(w["tempo_min"]):
		if fuehrt >= float(w["tempo_min"]):
			soll = v
			return
		v = float(w["tempo_min"])
	if not _steuere(wunsch.normalized(), v, bis):
		soll = 0.0
		if raus and jetzt - fort_ms > int(w["eng_ms"]) and not _in_die_mitte(): _weiche()      # eingeklemmt zwischen Wand und Gefährten: rückwärts oder seitlich heraus

## Ruhe (Chef 29.12.: „ab gewissen Stellen ist dann so ein wildes Gedrehe“): Die Entscheidung fällt alle „entscheid_ms“ neu und kippte
## zwischen zwei fast gleich guten Richtungen. Wer eben deutlich umgeschwenkt ist, bleibt bis „kurs_ms“ dabei: Will er vorher wieder
## zurück, wartet er so lange im Stand. Die Leibwache nicht, solange ihr Anführer sie beim Drehen treffen kann (_wache_nah): Er dreht sich jederzeit nach dem Helden, sie muss gleich fort. Rückt ihm jemand auf den Leib, schiebt ihn _schiebe trotzdem weg
func _halte_kurs(jetzt: int) -> void:
	if jagt or _wache_nah() or not unterwegs or soll <= 0.0 or richtung == Vector2.ZERO: return
	if absf(kurs.angle_to(richtung)) > float(werte()["kurs_ab"]):
		if jetzt < kurs_bis and (hof == Vector2.INF or anfuehrer.gang == null) and not weicht and not anfuehrer.flieht:     # wer einem Gehenden Platz macht oder flieht, wartet nicht
			soll = 0.0
			richtung = achse(gedreht)
			return
		kurs_bis = jetzt + int(werte()["kurs_ms" if platz.distance_to(ort) < float(werte()["weit_ab"]) else "kurs_weit_ms"])
	kurs = richtung

## Leibwache, die Grimmzahn im Drehen treffen könnte; weiter weg (der Held drängte sie ab) sucht sie ihren Weg so ruhig wie jeder andere
func _wache_nah() -> bool:
	if not wache_steht: return false
	var k := leib(anfuehrer.art)
	return ort.distance_to(Vector2(anfuehrer.position.x, anfuehrer.position.z)) < float(k["vorn"]) + float(k["breit"]) + vorn + breit + float(werte()["luft"])

func _probe(e: Vector2, yaw: float) -> Vector2:
	var a := achse(yaw)
	if not weicht: return a
	if a.dot(e) < 0.0: a = -a
	return a.rotated(clampf(a.angle_to(e), -float(werte()["schraeg"]), float(werte()["schraeg"])))

## in Richtung r mit Tempo v, um alles herum, was in den nächsten Augenblicken im Weg ist; false: nirgends Platz. bis: so weit geht es
## geradeaus (Nase am Wegpunkt), was dahinter an Baum und Wand kommt, zählt nicht: dort biegt er ab
func _steuere(r: Vector2, v: float, bis := INF) -> bool:
	var w := werte()
	var zeiten: Array = w["voraus_ms"]
	var best := Vector2.ZERO
	var bw := INF
	var wo := wand(ort, gedreht)
	var treu := float(w["kurs_treu"]) if herde.jetzt < kurs_bis else 0.0
	var lo: Array[float] = []
	for k in zeiten.size(): lo.append(luft(ort, gedreht, k + 1))
	var umweg := INF if jagt or _wache_nah() else float(w["umweg_hof" if hof != Vector2.INF else "umweg"])     # vom Ziel weg führt kein Umweg: dann wartet er
	for a: float in w["winkel"]:
		if absf(a) > umweg: continue
		var kosten := absf(a) + (float(w["seite_treu"]) if seite_vor * a < 0.0 else 0.0)
		if kosten >= bw: continue
		var e := r.rotated(a)
		kosten += treu * absf(kurs.angle_to(e))
		if kosten >= bw: continue
		var yaw := _yaw_zu(e)
		# der erste Schritt und das erste Stück Drehung müssen gehen, dann die nächsten Augenblicke
		var gut := _darf(ort + _probe(e, Leute.drehe(gedreht, yaw, float(w["probe_dreh"][0]))) * float(w["probe_schritt"]), Leute.drehe(gedreht, yaw, float(w["probe_dreh"][1])))
		if not gut: continue
		for k in zeiten.size():
			var q := ort + e * v * float(zeiten[k]) / 1000.0
			var wn := wand(ort + e * minf(v * float(zeiten[k]) / 1000.0, bis), yaw)
			if wn < 0.0 and wn < wo: gut = false; break
			var l := luft(q, yaw, k + 1)
			if l < float(w["luft_plan"]) and l < lo[k] + float(w["toleranz"]): gut = false; break
		if gut:
			bw = kosten
			best = e
			seite_vor = signf(a)
	if best == Vector2.ZERO: return false
	richtung = best
	soll = v
	return true

## in einem engen Gang kann er nur in der Mitte seiner Kachel wenden: quer dorthin, wenn niemand sonst im Weg ist
func _in_die_mitte() -> bool:
	var w := werte()
	var m := (Vector2(kachel) + Vector2(0.5, 0.5)) * Karte.TS - ort
	if m.length() < float(w["mitte_ab"]) or luft(ort, gedreht) < float(w["luft_plan"]): return false
	var vor := weicht
	weicht = true
	if absf(angle_difference(gedreht, _yaw_zu(m))) > float(w["mitte_dreh"]):      # quer kommt er nicht hin, und dafür erst wenden hilft ihm nicht
		weicht = vor
		return false
	unterwegs = true
	sitzt = false
	richtung = m.normalized()
	soll = minf(float(w["tempo_ruhe"]), m.length() * float(w["zug"]) + float(w["tempo_min"]))
	return true

func _hof_gut(p: Vector2, yaw: float, gehende: Array[Streuner]) -> bool:
	var w := werte()
	if wand(p, yaw) < 0.0 or not _strecke_frei(ort, p) or luft(p, yaw) < float(w["luft"]): return false
	return not gehende.any(func(s: Streuner) -> bool: return float(weg_vor(s, p, yaw)[0]) < float(w["luft_weg"]) + float(w["hof_rand"]))

func _hof_yaw(e: Vector2, seit: bool) -> float:
	var yaw := atan2(e.x, e.y)
	if not seit: return yaw
	return _schraeg(yaw + PI if absf(angle_difference(gedreht, yaw)) > PI / 2.0 else yaw)

## der nächste freie Fleck neben dem Weg des Anführers, INF: keiner
func _hof() -> Vector2:
	var w := werte()
	var gehende := _gehende()
	var best := Vector2.INF
	var bw := INF
	var n := int(w["hof_richtungen"])
	for r: float in w["hof_ringe"]:
		if r >= bw: break
		for i in n:
			var e := achse(gedreht + i * TAU / n)
			var p := ort + e * r
			# ein Stück vorwärts oder rückwärts, ohne umzudrehen, sonst dorthin gewandt
			for seit: bool in [true, false]:
				if seit and r > float(w["hof_nah"]): continue
				var yaw := _hof_yaw(e, seit)
				var kosten := r + float(w["hof_dreh"]) * absf(angle_difference(gedreht, yaw))
				if kosten >= bw or not _hof_gut(p, yaw, gehende): continue
				bw = kosten
				best = p
				hof_seit = seit
	return best

## Platz machen: die Richtung mit der meisten Luft in den nächsten Augenblicken, auch quer
func _weiche() -> void:
	var w := werte()
	var zeiten: Array = w["voraus_ms"]
	var bl := -INF
	var n := int(w["hof_richtungen"])
	weicht = true
	for i in n:
		var e := achse(gedreht + i * TAU / n)
		var yaw := _yaw_zu(e)
		var l := INF
		for k in zeiten.size():
			var q := ort + e * float(w["tempo_ruhe"]) * float(zeiten[k]) / 1000.0
			var wn := wand(q, yaw)
			l = minf(l, luft(q, yaw, k + 1) if wn >= 0.0 else -1.0 + wn)
		l -= float(w["weiche_dreh"]) * absf(angle_difference(gedreht, yaw))     # lieber geradeaus oder zurück als gewendet
		if l > bl: bl = l; richtung = e
	unterwegs = true
	sitzt = false
	soll = float(w["tempo_ruhe"])

func _steh(jetzt: int) -> void:
	unterwegs = false
	soll = 0.0
	seite_vor = 0.0
	weg_pkt.clear()
	blick = Gang.RICHTUNGEN[Gang.richtung_nr(gedreht)]      # umsehen kommt später (verweile)
	geste_ab = jetzt + herde.zufall_rudel.randi_range(int(werte()["geste_ms"][0]), int(werte()["geste_ms"][1]))
	_kopf_bald(jetzt)

## Der Weg dorthin bleibt derselbe, solange er nicht deutlich länger ist als ein neuer: Vorher zählten die Gefährten als Umweg mit, und
## rückte einer ein Stück, kehrte er auf halber Strecke um (Goblin im Film vom 29.12., eine ganze Runde in 3 s). Ihnen weicht _steuere aus
func _wegpunkt(p: Vector2, jetzt: int) -> Vector2:
	var z := karte.pos_kachel(Vector3(p.x, 0.0, p.y))
	var i0 := weg_pkt.find(kachel)
	if i0 > 0: weg_pkt = weg_pkt.slice(i0)
	if i0 < 0 or (wache_steht or weg_pkt[-1] != z) and jetzt >= weg_ms:
		weg_ms = jetzt + int(werte()["weg_neu_ms"])
		var um: Array[Leib] = []
		if wache_steht: um = nah     # die Leibwache steht oft hinter einem anderen: außen herum
		var neu_ := herde.weg_rudel(kachel, z, um)
		if i0 >= 0 and not wache_steht and maxi(absi(weg_pkt[-1].x - z.x), absi(weg_pkt[-1].y - z.y)) == 1 and weg_pkt.size() < neu_.size() + 1 and not weg_pkt.has(z) and neu_.has(z): weg_pkt.append(z)
		else: weg_pkt = neu_
	for i in range(mini(weg_pkt.size() - 1, int(werte()["weg_voraus"])), 0, -1):
		var q := karte.kachel_pos(weg_pkt[i])
		if _strecke_frei(ort, Vector2(q.x, q.z)): return Vector2(q.x, q.z)
	var e := karte.kachel_pos(kachel)
	return Vector2(e.x, e.z)

## kann er sich auf der Stelle um etwa w (rad, auf die nächste der acht Richtungen) drehen, ohne irgendwo anzustoßen
func _wendet_frei(w: float) -> bool:
	var r := Gang.RICHTUNGEN[Gang.richtung_nr(gedreht + w)]
	var ganz := angle_difference(gedreht, atan2(float(r.x), float(r.y)))      # genau wie geh: bei einer halben Wende sonst andersherum
	var n := ceili(absf(ganz) / float(werte()["wache_dreh_probe"]))
	for i in range(1, n + 1):
		if not _darf(ort, gedreht + ganz * i / n): return false
	return true

func _ruhe(jetzt: int) -> void:
	if kopf_bis > 0 and (jetzt >= kopf_bis or jagt or anfuehrer.alarm_bis > jetzt):
		_kopf(0.0)
		_kopf_bald(jetzt)
	if anfuehrer.alarm_bis > jetzt or jagt:      # der Anführer hat den Helden bemerkt: sie schauen mit hin
		sitzt = false
		var h: Vector3 = herde.spiel.held.position - position
		var hin := angle_difference(gedreht, atan2(h.x, h.z))
		# geht er um sie herum, folgt ihm erst der Kopf, dann der Leib; steht dem eine Wand im Weg, bleibt es beim Kopf, sonst zittert der
		# Leib davor hin und her (30.12.: bis 11,9 von 43 s)
		if wache_steht and not jagt and (absf(hin) < deg_to_rad(float(werte()["wache_blick"])) or not _wendet_frei(hin)):
			_kopf(hin)
			kopf_bis = jetzt + 2 * int(werte()["ruhe_takt_ms"])
			return
		blick = Gang.RICHTUNGEN[Gang.richtung_nr(atan2(h.x, h.z))]
		return
	verweilen_bis = maxi(anfuehrer.verweilen_bis, jetzt + int(werte()["verweilen_ms"]))
	var vor: Vector2i = Gang.RICHTUNGEN[Gang.richtung_nr(gedreht)]
	blick = vor
	if figur != null and figur.anim != null and _gesten().is_empty():      # nur der Kopf: keine Geste, also auch kein Abstand zu denen der anderen
		if jetzt < geste_ab or kopf_bis > 0 or tritt_dreht: return
		blick = Gang.RICHTUNGEN[posmod(Gang.richtung_nr(gedreht) + [-2, -1, 1, 2][herde.zufall_rudel.randi_range(0, 3)], 8)]
	else: verweile(jetzt, herde.zufall_rudel)
	if blick != vor:      # er sieht sich um, aber der Leib bleibt stehen: mit einer eigenen Ruhebewegung, ohne eine nur mit dem Kopf
		var w := angle_difference(atan2(float(vor.x), float(vor.y)), atan2(float(blick.x), float(blick.y)))
		blick = vor
		var eigene := _gesten()
		if not eigene.is_empty():
			var g := "UmsehenL" if w > 0.0 else "UmsehenR"
			if not g in eigene: g = eigene[herde.zufall_rudel.randi_range(0, eigene.size() - 1)]
			geste_vor = g
			geste_zuletzt_ms = jetzt
			figur._play(g, GESTE_BLENDE)
			figur.anim.set_blend_time(g, _grund(), GESTE_BLENDE)
			figur.anim.queue(_grund())
			return
		_kopf(w)
		kopf_bis = jetzt + herde.zufall_rudel.randi_range(int(werte()["kopf_ms"][0]), int(werte()["kopf_ms"][1]))

## wer keine eigene Ruhebewegung hat (Goblin, Kobold), sieht sich bald wieder um
var stand := false
func _kopf_bald(jetzt: int) -> void:
	if figur == null or figur.anim == null or not _gesten().is_empty(): return
	geste_ab = jetzt + herde.zufall_rudel.randi_range(int(werte()["kopf_pause_ms"][0]), int(werte()["kopf_pause_ms"][1]))

## der Kopf dreht um w (rad), der Leib steht; Zweibeiner mit Hals und Kopf wie die Leute und die Gefährten (figur.gd _kopf_blick)
func _kopf(w: float) -> void:
	kopf_bis = 0
	if figur == null: return
	if AufrufS.Mars.koerper_of(figur.fighter.monster) in Figur.ZWEI: figur._kopf_blick(NAN if w == 0.0 else gedreht + w)
	elif figur.neck != null: figur.neck.want = clampf(rad_to_deg(w), -float(werte()["kopf_grad"]), float(werte()["kopf_grad"]))

## Je Bild (spiel.gd): Er folgt frei und pendelt am Rand der Sicht oft über die Kachelgrenze; ein eben Gesehener bleibt kurz stehen
func zeige(in_sicht: bool, jetzt: int) -> void:
	if not wach: sicht_bis = 0
	elif in_sicht: sicht_bis = jetzt + int(werte()["sicht_halten_ms"])
	visible = wach and (in_sicht or jetzt < sicht_bis)

const GANGARTEN := ["Gehen", "Rennen", "Zurück"]
var geht_bis := 0

## Bewegung zum Bild: Gehen oder Rennen im Takt des Tempos, Tritte beim Wenden, sonst Stehen, Sitzen, Ruhegesten
func _bild(jetzt: int, v: float, held_pos: Vector3) -> void:
	if figur == null or figur.anim == null: return
	var sicht := is_visible_in_tree()
	figur.process_mode = Node.PROCESS_MODE_INHERIT if sicht else Node.PROCESS_MODE_DISABLED      # ungesehen läuft nur der Weg weiter
	if not sicht: return
	if figur.kampfort is Stub: figur.kampfort.hoerer = held_pos
	_ruhelaut(jetzt)
	if not figur.weg.has("Gehen"): return
	var w := werte()
	var a: String = figur.anim.current_animation
	# die Beine zum Weg: so schnell, wie er wirklich vorankommt, und in seine Richtung; wer nicht vorankommt, steht (kurz nach_ms lang
	# hält er den Schritt, sonst flackert es zwischen Gehen und Stehen)
	var geht := absf(v) >= float(w["gehen_ab"])
	if geht: geht_bis = jetzt + int(w["nach_ms"])
	if geht and atem != null: atem.anstrengen(1.0)
	if geht or tritt_dreht or jetzt < geht_bis and a in GANGARTEN:
		var g: float = figur._mps("Gehen")
		rennt = figur.weg.has("Rennen") and v > g * float(w["rennen_bis" if rennt else "rennen_ab"])
		var nm := "Rennen" if rennt else "Gehen"
		if v < 0.0 and figur.weg.has("Zurück"): nm = "Zurück"
		elif not geht and a in GANGARTEN: nm = a
		if a != nm:
			figur._play(nm, float(w["blende_s"]))
			if not a in GANGARTEN: figur.anim.seek(herde.zufall_rudel.randf() * figur.anim.current_animation_length)   # C3: nicht im Gleichschritt
		var takt := minf(absf(v) / maxf(figur._mps(nm), 0.05), float(w["takt_hoechst"]))
		if tritt_dreht: takt = maxf(takt, TRITT_TEMPO)
		figur.anim.speed_scale = -takt if v < 0.0 and nm != "Zurück" else takt
		return
	rennt = false
	var gr := _grund()
	var ruht: bool = a in RUHE_KARTE.get(art, []) + SITZ_KARTE.get(art, []) + ["Lefzen", "Scharren", "ScharrenR"] + Figur.RUHE_GESTEN
	if a != gr and not ruht: figur._play(gr, GESTE_BLENDE if gr == "Hocke" or a == "Hocke" else float(w["blende_s"]))
	figur.anim.speed_scale = 1.0
