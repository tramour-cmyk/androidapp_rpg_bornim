# 2188.2 (DESIGN-GEGNER.md 11a Schritt 2, Regelseite docs/entwurf/2188-regelseite.md, Chef 02.12., 13:14): die Ebene rechnet allein.
# Je Figur Punkt (x, y in m, Ursprung Mitte, x zum Gegner), Blick (Winkel), Form (Kapsel aus kapsel_je_art, sonst Kreis), Höhe und
# Angriffe; Rand als Vieleck, Hindernisse als Formen (sperrt Weg, sperrt Schuss, gibt Deckung, Höhe). Jede Handlung geht Schritt für
# Schritt und prüft nach jedem Schritt Formen, Hindernisse und Rand; nach jedem Schritt ruft sie [bei_schritt] (Wachschuss: true
# unterbricht). Zufall nur aus dem Seed der Ebene. Alle Zahlen aus werte.json „arena“ (arena.gd w()), keine im Code. 3D liest ab (2188.5).
# Jede Handlung schreibt Zeilen „EBENE …“ in [protokoll] (Tafel tools/ebene_tafel_2188.py, Test tests/ebene_2188.gd).
extends RefCounted

const Arena = preload("res://regeln/arena.gd")
const Brs = preload("res://regeln/brs.gd")
const GLEICH := 0.001     # Rechengenauigkeit, keine Spielzahl
const SUCHE_GRAD := 10.0     # Suchschritt um das Ziel und beim Ausweichen, Rechengenauigkeit
const AUSWEICH_GRAD := [0.0, 20.0, -20.0, 40.0, -40.0, 60.0, -60.0, 80.0, -80.0]
## 2188.4 (Chef 02.12., 12:00, „3D spielt nur ab“): diese Handlungen sind Schritte, die das Bild abspielt (wege)
const WEG_HANDLUNGEN := ["heranruecken", "ausweichen", "absetzen", "seitschritt", "einlauf"]


class Figur:
	var id: String
	var seite: String     # PARTY, FOES
	var modell: String     # Schlüssel wie kapsel_je_art
	var p := Vector2.ZERO
	var blick := 0.0     # Winkel in der Ebene (rad), 0 = +x
	var k := {}     # r, laenge, achse, vorn
	var hoehe := 1.75
	var angriffe: Array = []     # arena.gd angriffe_von
	var fern := -1.0     # Schussweite, -1 keine
	var tempo := "normal"
	var setzt_ab := true
	var fort := false
	var groesse := 1.0     # monster scale (Jungwolf 0,55), für Weiten je Größe (ausweichen_m)


var figuren: Array = []
var hindernisse: Array = []     # {"p": Vector2, "r": float} oder {"vieleck": PackedVector2Array}, dazu weg, schuss, deckung, hoehe
var rand := PackedVector2Array()
var rng := RandomNumberGenerator.new()
var protokoll: Array = []
var fall := ""
var bei_schritt := Callable()     # (Figur, Vector2) -> bool: true unterbricht (Wachschuss)


func _init(seed_ := 1) -> void:
	rng.seed = seed_
	var rm: Array = Arena.w()["rand_m"]
	var bx := float(rm[0]) / 2.0
	var by := float(rm[1]) / 2.0
	rand = PackedVector2Array([Vector2(-bx, -by), Vector2(bx, -by), Vector2(bx, by), Vector2(-bx, by)])


static func W() -> Dictionary:
	return Arena.w()


## Figur aus dem Modell [key] (kapsel_je_art; Kit ohne eigene Form wie kit_wie; Art mit Kits ohne Kit: arena.gd kapsel_von)
func neu(id: String, seite: String, key: String, p: Vector2, blick := INF) -> Figur:
	var A := W()
	var f := Figur.new()
	f.id = id
	f.seite = seite
	f.modell = key
	var form_key := String(A.get("kit_wie", {}).get(key, key))
	f.k = Arena.kapsel_von(form_key)
	if f.k.is_empty():
		f.k = {"r": float(A["umriss_mensch"]), "laenge": 0.0, "achse": "kreis", "vorn": float(A["umriss_mensch"])}
	if key.begins_with("held:") or key.begins_with("soeldner:"):
		f.hoehe = float(A["hoehe_volk"]["Mensch"])
	else:
		f.hoehe = float(A["hoehe_je_art"].get(form_key, A["hoehe_je_art"].get(_erstes_kit(A["hoehe_je_art"], form_key), 1.0)))
	f.angriffe = Arena.angriffe_von(key)
	var fk: Variant = A["fern_je_art"].get(key, A["fern_je_art"].get(key.split(":")[0], null))
	f.fern = -1.0 if fk == null else float(A["schussweite_je"][fk])
	var art := key.split(":")[0]
	if not key.begins_with("held:") and not key.begins_with("soeldner:"):
		f.tempo = String(Brs.lade()["kerbe"]["tempo_gegner"].get(art, "normal"))
		f.setzt_ab = not art in _stur_arten()
	f.p = p
	f.blick = blick if blick != INF else (0.0 if seite == "PARTY" else PI)
	figuren.append(f)
	return f


static func _erstes_kit(t: Dictionary, key: String) -> String:
	var ks := t.keys().filter(func(x: String) -> bool: return x.begins_with(key + ":"))
	ks.sort()
	return "" if ks.is_empty() else String(ks[0])


## Arten, die sich nicht absetzen (arena.gd STUR über werte.json kennungen)
static func _stur_arten() -> Array:
	var out := []
	for id: String in Arena.STUR:
		out.append(String(Brs.kennung(id).get("art", "")))
	return out


## Startaufstellung (Vorschlag start_je_platz): schneidet die Form von [f] am Startpunkt eine andere, rückt sie in Stufen von 0,1 m
## von der Mitte weg (Gegner nach +x, Gruppe nach −x), bis sie frei ist; gibt die Verschiebung in m zurück
func aufstellen(f: Figur) -> float:
	var weg := 0.0
	var sg := 1.0 if f.seite == "FOES" else -1.0
	while not frei_fuer(f, kapsel(f)) and weg < 3.0:
		f.p.x += sg * 0.1
		weg += 0.1
	return weg


func finde(id: String) -> Figur:
	for f: Figur in figuren:
		if f.id == id:
			return f
	return null


# --------------------------------------------------------------------------------------------------------------- Formen

## Kapsel [p, q, r] der Figur [f] an [p] mit Blick [b]: Vorderkante in Blickrichtung (Regelseite 2)
static func kapsel_bei(f: Figur, p: Vector2, b: float) -> Array:
	var u := Vector2.from_angle(b)
	var r := float(f.k["r"])
	var c := p + u * (float(f.k["vorn"]) - r)
	var l := float(f.k["laenge"])
	match String(f.k["achse"]):
		"laengs":
			return [c, c - u * l, r]
		"quer":
			var v := u.orthogonal()
			return [c + v * l / 2.0, c - v * l / 2.0, r]
	return [c, c, r]


static func kapsel(f: Figur) -> Array:
	return kapsel_bei(f, f.p, f.blick)


func _hindernis_abstand(k: Array, h: Dictionary) -> float:
	if h.has("vieleck"):
		var v: PackedVector2Array = h["vieleck"]
		if Geometry2D.is_point_in_polygon(k[0], v):
			return -1.0
		var m := INF
		for i in v.size():
			m = minf(m, Arena.strecke_strecke(k[0], k[1], v[i], v[(i + 1) % v.size()]))
		return m - float(k[2])
	return Arena.kapsel_abstand(k, [h["p"], h["p"], float(h["r"])])


## ist die Kapsel [k] von [f] frei von anderen Figuren und Hindernissen, die den Weg sperren? [ohne]: Figuren, die nicht zählen
func frei_fuer(f: Figur, k: Array, ohne := []) -> bool:
	for x: Figur in figuren:
		if x == f or x.fort or x in ohne:
			continue
		if Arena.kapsel_abstand(k, kapsel(x)) < -GLEICH:
			return false
		if schild_an and _schild_sperrt(f, k, x):
			return false
	for h: Dictionary in hindernisse:
		if bool(h.get("weg", true)) and _hindernis_abstand(k, h) < -GLEICH:
			return false
	return true


## 2188.4 (Sokrates 04.12., 09:41 zu Ü69 (3); wolf_mess_438 mit Kaufmodellen: Wolf in Ruhe, Knurren, Gehen bis 0,52 m im Helden): der
## Umriss eines Helden mit Schild und Waffe (warte_kapsel) sperrt Feinde in jedem Zustand außer dem Biss selbst (biss_ziel: der
## Angreifer darf in die Umrisse, Gegenstück zum Laufen in die Lücke beim Angriff); gilt in beiden Richtungen (auch ein Held geht nicht so nah an einen Feind). Wer schon
## darin steht, darf nicht tiefer, aber hinaus (Absetzen nach dem Biss). Reichweiten bleiben ab Körper (trifft)
var schild_an := true     # nur für die Gegenprobe (tests/schild_2188.gd)
var biss_ziel: Figur = null     # beim Biss: sein Ziel; der Beißende (biss_von) darf dann in jeden Helden-Umriss, Körper sperren weiter
var biss_von: Figur = null
func _schild_sperrt(f: Figur, k: Array, x: Figur) -> bool:
	if (f.seite == "PARTY") == (x.seite == "PARTY") or (biss_ziel != null and f == biss_von):
		return false
	var neu: float
	var jetzt: float
	if f.seite == "PARTY":
		var r := float(W()["warteabstand"]["vorn"])
		neu = Arena.kapsel_abstand([k[0], k[0], r], kapsel(x))
		jetzt = Arena.kapsel_abstand(warte_kapsel(f), kapsel(x))
	else:
		var wk := warte_kapsel(x)
		neu = Arena.kapsel_abstand(k, wk)
		jetzt = Arena.kapsel_abstand(kapsel(f), wk)
	return neu < -GLEICH and neu < jetzt - GLEICH


## liegt die Kapsel [k] ganz im Rand?
func im_rand(k: Array) -> bool:
	for q: Vector2 in [k[0], k[1]]:
		if not Geometry2D.is_point_in_polygon(q, rand):
			return false
		for i in rand.size():
			var a := rand[i]
			var b := rand[(i + 1) % rand.size()]
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)) < float(k[2]) - GLEICH:
				return false
	return true


## Stellung [p], [b] erlaubt: frei und (außer auf der Flucht) im Rand; der Übergang von der jetzigen Stellung in Zwischenstufen frei
## (durch Feinde kein Weg, Verbündete nie ineinander)
func stellung_frei(f: Figur, p: Vector2, b: float, flucht := false) -> bool:
	for i in range(1, 5):
		var t := float(i) / 4.0
		var k := kapsel_bei(f, f.p.lerp(p, t), lerp_angle(f.blick, b, t))
		if not frei_fuer(f, k):
			return false
		if not flucht and not im_rand(k):
			return false
	return true


# --------------------------------------------------------------------------------------------------------------- Angriff

## Regelseite 3: trifft der Angriff [a] von [f] (an seiner Stellung) das Ziel [t]? Linie: gerade nach vorn ab der Vorderkante bis zur
## Reichweite, das erste Ziel auf der Linie; Bogen von–bis: Strahlen um die Blickrichtung, Halbmesser Vorderkante + Reichweite
## (Anfang und Ende entscheiden nur den Zeitpunkt, mehrere Ziele regeln die Flächenangriffe später)
func trifft(f: Figur, a: Dictionary, t: Figur) -> bool:
	var u := Vector2.from_angle(f.blick)
	var kt := kapsel(t)
	var vorn := f.p + u * float(f.k["vorn"])
	if String(a["form"]) == "linie":
		var ende := vorn + u * float(a["reichweite"])
		if Arena.strecke_strecke(vorn, ende, kt[0], kt[1]) > float(kt[2]) + GLEICH:
			return false
		var bis_t := _treffpunkt_abstand(vorn, ende, kt)
		for x: Figur in figuren:     # das erste Ziel auf der Linie
			if x != f and x != t and not x.fort:
				var kx := kapsel(x)
				if Arena.strecke_strecke(vorn, ende, kx[0], kx[1]) <= float(kx[2]) and _treffpunkt_abstand(vorn, ende, kx) < bis_t - GLEICH:
					return false
		return true
	var halb := float(f.k["vorn"]) + float(a["reichweite"])
	var g := float(a["von"])
	while g <= float(a["bis"]) + GLEICH:
		var e := f.p + u.rotated(deg_to_rad(g)) * halb
		if Arena.strecke_strecke(f.p, e, kt[0], kt[1]) <= float(kt[2]) + GLEICH:
			return true
		g += 5.0
	return false


## wie weit entlang [a]→[b] die Kapsel [k] zuerst berührt wird (Halbierung)
static func _treffpunkt_abstand(a: Vector2, b: Vector2, k: Array) -> float:
	var lo := 0.0
	var hi := 1.0
	for i in 14:
		var m := 0.5 * (lo + hi)
		if Arena.strecke_strecke(a, a.lerp(b, m), k[0], k[1]) <= float(k[2]):
			hi = m
		else:
			lo = m
	return hi * a.distance_to(b)


## der Angriff mit der größten Reichweite; {} ohne Nahangriff
static func bester(f: Figur) -> Dictionary:
	var best := {}
	for a: Dictionary in f.angriffe:
		if best.is_empty() or float(a["reichweite"]) > float(best["reichweite"]):
			best = a
	return best


## Lücke von der Vorderkante in Blickrichtung zur Form von [t] (für die Prüfung „Treffer mit Lücke ≤ Reichweite“)
func luecke_vorn(f: Figur, t: Figur) -> float:
	var vorn := f.p + Vector2.from_angle(f.blick) * float(f.k["vorn"])
	return Arena.punkt_kapsel(vorn, kapsel(t)) - float(kapsel(t)[2])


# --------------------------------------------------------------------------------------------------------------- Schritte

func _log(handlung: String, f: Figur, zusatz := "") -> void:
	var t := "EBENE fall=%s handlung=%s figur=%s modell=%s seite=%s x=%.2f y=%.2f blick=%d r=%.2f laenge=%.2f achse=%s vorn=%.2f reich=%.2f form=%s von=%d bis=%d" % [
		fall, handlung, f.id, f.modell.replace(" ", "_"), f.seite, f.p.x, f.p.y, roundi(rad_to_deg(f.blick)), float(f.k["r"]), float(f.k["laenge"]),
		f.k["achse"], float(f.k["vorn"]), float(bester(f).get("reichweite", -1.0)), bester(f).get("form", "-"), int(bester(f).get("von", 0)),
		int(bester(f).get("bis", 0))]
	protokoll.append(t + ("" if zusatz == "" else " " + zusatz))
	if fall == "kampf" and handlung in WEG_HANDLUNGEN:
		_schritt_merken(f, handlung)


## alle Figuren und Hindernisse als Startzeilen
func log_start() -> void:
	for f: Figur in figuren:
		_log("start", f)
	for h: Dictionary in hindernisse:
		protokoll.append("EBENE fall=%s hindernis x=%.2f y=%.2f r=%.2f weg=%s schuss=%s hoehe=%.2f" % [fall, h["p"].x, h["p"].y, float(h["r"]),
			h.get("weg", true), h.get("schuss", true), float(h.get("hoehe", 2.0))])


## Drehen (Vorschlag werte.json drehen): Kosten in Schritten je angefangene 90°; eine Kapsel prüft jede Zwischenstellung (Anstoßen).
## Gibt die Kosten zurück, -1: stößt an (oder ragt außer auf der Flucht über den Rand), Blick bleibt
func drehen(f: Figur, b: float, flucht := false) -> int:
	var D: Dictionary = W()["drehen"]
	var d := absf(angle_difference(f.blick, b))
	if d < deg_to_rad(1.0):
		f.blick = b
		return 0
	var lang := float(f.k["laenge"]) > GLEICH
	if lang:
		var n := ceili(rad_to_deg(d) / float(D["pruef_grad"]))
		for i in range(1, n + 1):
			var k := kapsel_bei(f, f.p, lerp_angle(f.blick, b, float(i) / n))
			if not frei_fuer(f, k) or (not flucht and not im_rand(k)):
				return -1
	f.blick = b
	return ceili(rad_to_deg(d) / 90.0 - GLEICH) * int(D["schritte_je_90"]["kapsel" if lang else "kreis"])


## ein Schritt (höchstens schritt_m) von [f] Richtung [ziel]; Blick [blick_nach] (Callable(Vector2) -> float, Punkt -> Blick);
## ist der gerade Schritt versperrt, weicht er aus (Ausweichen statt Warten, Seite aus dem Seed); gibt "" (kein freier Schritt),
## [handlung] oder "ausweichen" zurück. [geh_blick] (Heranrücken, Sokrates 03.12., 09:08 zu 2188.4): der Weg um das Hindernis geht mit
## dem Blick in Gehrichtung, sobald er mehr als Arena.QUER_GRAD neben dem Blick zum Ziel läge (kein Querlauf, F2), führt er vom Ziel weg, rückwärts (nie der Rücken zum Feind, F7); der gerade Schritt
## danach ist der Anlauf mit [blick_nach]
func schritt(f: Figur, ziel: Vector2, handlung: String, blick_nach: Callable, flucht := false, geh_blick := false) -> String:
	var s := float(W()["schritt_m"])
	var d := ziel - f.p
	if d.length() < GLEICH:
		return ""
	var len := minf(s, d.length())
	var seite := 1.0 if rng.randf() < 0.5 else -1.0
	for g: float in AUSWEICH_GRAD:
		var q := f.p + d.normalized().rotated(deg_to_rad(g * seite)) * len
		if q.distance_to(ziel) >= d.length() - GLEICH:
			continue
		var b: float = blick_nach.call(q)
		var vor := (q - f.p).angle()
		var quer := absf(angle_difference(vor, b))
		var zum_frei := true     # der Punkt muss auch mit Blick zum Ziel frei sein (dort dreht er zurück; kein Umweg, den nur der Gehblick erlaubt)
		if geh_blick and g != 0.0 and quer > deg_to_rad(Arena.QUER_GRAD) and quer < PI - deg_to_rad(Arena.QUER_GRAD):
			zum_frei = stellung_frei(f, q, b, flucht)
			b = vor if quer <= PI * 0.5 else vor + PI
		if zum_frei and stellung_frei(f, q, b, flucht):
			f.p = q
			f.blick = b
			var h := handlung if g == 0.0 else "ausweichen"
			_log(h, f)
			return h
	return ""


# --------------------------------------------------------------------------------------------------------------- Handlungen

## Platz finden (Regelseite 5): der nächste Punkt am Ziel [t], von dem [f] mit [a] trifft und an dem seine Form keine andere schneidet;
## gesucht von der Richtung, aus der er kommt, abwechselnd links und rechts. INF-Vektor: kein Platz
func platz_finden(f: Figur, t: Figur, a: Dictionary) -> Vector2:
	var d0 := (f.p - t.p).normalized() if f.p.distance_to(t.p) > GLEICH else Vector2.RIGHT
	var n := int(180.0 / SUCHE_GRAD)
	var alt_p := f.p
	var alt_b := f.blick
	for i in n + 1:
		for sg: float in ([1.0] if i == 0 or i == n else [1.0, -1.0]):
			var d := d0.rotated(deg_to_rad(SUCHE_GRAD * i * sg))
			# nächster Abstand ohne Überschneiden mit dem Ziel, dann halbe Reichweite hinein (Halbierung)
			var lo := 0.0
			var hi := 8.0
			for j in 16:
				var m := 0.5 * (lo + hi)
				var k := kapsel_bei(f, t.p + d * m, (-d).angle())
				if Arena.kapsel_abstand(k, kapsel(t)) < 0.0:
					lo = m
				else:
					hi = m
			var p := t.p + d * (hi + float(a["reichweite"]) * 0.5)
			f.p = p
			f.blick = (-d).angle()
			var ok := trifft(f, a, t) and frei_fuer(f, kapsel(f)) and im_rand(kapsel(f))
			f.p = alt_p
			f.blick = alt_b
			if ok:
				return p
	return Vector2.INF


## 2188.4 (Sokrates 04.12., 07:44 zu Ü65): die Form, an die sich Wartende stellen: beim Helden mit Schild und Waffe (warteabstand
## vorn, werte.json, als Kreis), sonst seine Form
func warte_kapsel(t: Figur) -> Array:
	if t.seite != "PARTY":
		return kapsel(t)
	# Kreis mit dem Maß nach vorn: der Held dreht im Bild Schild und Klinge zum Angreifer, nicht zum Blick der Ebene (wolf_mess_438:
	# mit der Kapsel längs zum Blick standen Wartende weiter 0,37 m im Schild)
	var r := float(W()["warteabstand"]["vorn"])
	return [t.p, t.p, r]


## 2188.4: der Warteplatz von [f] am Ziel [t]: der nächste freie Punkt, an dem seine Form die Warteform des Ziels (warte_kapsel)
## berührt, Blick zum Ziel; gesucht wie platz_finden. INF-Vektor: keiner
func warteplatz(f: Figur, t: Figur) -> Vector2:
	var d0 := (f.p - t.p).normalized() if f.p.distance_to(t.p) > GLEICH else Vector2.RIGHT
	var n := int(180.0 / SUCHE_GRAD)
	var alt_p := f.p
	var alt_b := f.blick
	var wk := warte_kapsel(t)
	for i in n + 1:
		for sg: float in ([1.0] if i == 0 or i == n else [1.0, -1.0]):
			var d := d0.rotated(deg_to_rad(SUCHE_GRAD * i * sg))
			var lo := 0.0
			var hi := 8.0
			for j in 16:
				var m := 0.5 * (lo + hi)
				if Arena.kapsel_abstand(kapsel_bei(f, t.p + d * m, (-d).angle()), wk) < 0.0:
					lo = m
				else:
					hi = m
			f.p = t.p + d * hi
			f.blick = (-d).angle()
			var ok := frei_fuer(f, kapsel(f)) and im_rand(kapsel(f))
			var p := f.p
			f.p = alt_p
			f.blick = alt_b
			if ok:
				return p
	return Vector2.INF


## Heranrücken (Regelseite 5): kürzester freier Weg zum Platz am Ziel, Schritt für Schritt, bis der Angriff trifft; höchstens [weg]
## Schritte (Drehen zieht ab). Gibt die Zahl der Schritte zurück
func heranruecken(f: Figur, t: Figur, weg: int) -> int:
	var a := bester(f)
	if a.is_empty():
		return 0
	var zum := func(q: Vector2) -> float: return (t.p - q).angle()
	var rest := weg
	var k := drehen(f, zum.call(f.p))
	rest -= maxi(k, 0)
	var platz := platz_finden(f, t, a)
	var ziel := t.p if platz == Vector2.INF else platz
	# 2188.4 (Sokrates 04.12., 09:41): der Umriss des Helden hält Feinde an (_schild_sperrt), außer beim Angriff: trifft er in diesem
	# Zug sein Ziel und steht danach kein Feind in einem Helden-Umriss (der Gegner setzt ab, der Held bleibt), darf er durch die Umrisse
	# (biss_von); sonst bleibt er davor (stünde er wartend darin). Erst rechnen, zurücknehmen, dann gehen
	if schild_an:
		var st := [f.p, f.blick, rng.state, protokoll.size(), (wege[f.id] as Array).size() if wege.has(f.id) else -1, bei_schritt]
		bei_schritt = Callable()
		biss_ziel = t
		biss_von = f
		_ruecken(f, t, a, ziel, zum, rest)
		var ja := trifft(f, a, t)
		if ja and f.seite == "PARTY":     # ein Held bleibt stehen: danach steht kein Feind in seinem Umriss
			biss_ziel = null
			ja = not _held_umringt(f)
		elif ja and f.setzt_ab:     # und kommt nach dem Biss wieder hinaus (absetzen)
			biss_ziel = null
			absetzen(f, t)
			ja = not _im_schild(f)
		f.p = st[0]
		f.blick = st[1]
		rng.state = st[2]
		protokoll.resize(st[3])
		if int(st[4]) >= 0:
			(wege[f.id] as Array).resize(st[4])
		else:
			wege.erase(f.id)
		bei_schritt = st[5]
		biss_ziel = t if ja else null
	var n := _ruecken(f, t, a, ziel, zum, rest)
	biss_ziel = null
	return n


var _unterbrochen := false
func _ruecken(f: Figur, t: Figur, a: Dictionary, ziel: Vector2, zum: Callable, rest: int) -> int:
	var n := 0
	_unterbrochen = false
	while rest > 0:
		# nach dem Weg um ein Hindernis (Blick in Gehrichtung) dreht er zum Ziel (Umriss geprüft wie drehen); von dort geht der Anlauf
		# geradewegs (Sokrates 03.12., 09:08 zu 2188.4). Die Wende gehört zum Gehen um das Hindernis und kostet keinen Schritt (vorher
		# ging er den Umweg quer mit Blick zum Ziel, ebenso ohne Kosten)
		if absf(angle_difference(f.blick, zum.call(f.p))) > deg_to_rad(1.0) and drehen(f, zum.call(f.p)) > 0 and fall == "kampf":
			_schritt_merken(f, "drehen")
		if trifft(f, a, t) or rest <= 0:
			break
		var h := schritt(f, ziel, "heranruecken", zum, false, true)
		if h == "":
			_log("wartet", f)
			break
		n += 1
		rest -= 1
		if bei_schritt.is_valid() and bool(bei_schritt.call(f, f.p)):
			_log("unterbrochen", f)
			_unterbrochen = true
			break
	return n


## Angriff (Regelseite 3): zum Ziel drehen, trifft nach der Regel oder nicht; Zeile mit Lücke und Reichweite
func angriff(f: Figur, t: Figur) -> bool:
	var a := bester(f)
	if a.is_empty():
		return false
	drehen(f, (t.p - f.p).angle())
	var ja := trifft(f, a, t)
	_log("angriff", f, "ziel=%s angriff=%s treffer=%s luecke=%.2f" % [t.id, String(a["name"]).replace(" ", "_"), "ja" if ja else "nein", luecke_vorn(f, t)])
	return ja


## Absetzen (Regelseite 5): absetzen_schritte rückwärts vom Feind [von] weg, sonst schräg rückwärts (Arena.SCHRAEG_GRAD), Blick zum
## Feind, nie den Rücken; Untote und Krogg nie
func absetzen(f: Figur, von: Figur, schritte := -1) -> int:
	if not f.setzt_ab:
		_log("bleibt", f)
		return 0
	if schritte < 0:
		schritte = int(W()["absetzen_schritte"])
	var s := float(W()["schritt_m"])
	var zum := func(q: Vector2) -> float: return (von.p - q).angle()
	var n := 0
	# 2188.4 (Sokrates 04.12., 09:41): nach dem Biss steht er im Umriss des Helden (_schild_sperrt); er setzt ab, bis er draußen
	# steht, höchstens SCHILD_MEHR Schritte mehr, auch mit halbem Schritt, wenn der ganze versperrt ist
	var i := 0
	while i < schritte or (schild_an and i < schritte + SCHILD_MEHR and _im_schild(f)):
		i += 1
		var weg := (f.p - von.p).normalized()
		var ok := false
		for l: float in [s, s * 0.5]:
			for g: float in [0.0, Arena.SCHRAEG_GRAD, -Arena.SCHRAEG_GRAD]:
				var q := f.p + weg.rotated(deg_to_rad(g)) * l
				var b: float = zum.call(q)
				if stellung_frei(f, q, b):
					f.p = q
					f.blick = b
					_log("absetzen", f)
					ok = true
					break
			if ok:
				break
		if not ok:
			break
		n += 1
	return n


const SCHILD_MEHR := 2     # Rechengrenze: so viele Schritte mehr setzt einer ab, um aus dem Umriss eines Helden zu kommen
## steht ein Feind im Umriss des Helden [h]?
func _held_umringt(h: Figur) -> bool:
	for g: Figur in figuren:
		if g.seite != h.seite and not g.fort and Arena.kapsel_abstand(kapsel(g), warte_kapsel(h)) < -GLEICH:
			return true
	return false


## steht [f] im Umriss eines Helden (warte_kapsel)?
func _im_schild(f: Figur) -> bool:
	for h: Figur in figuren:
		if h.seite == "PARTY" and h.seite != f.seite and not h.fort and Arena.kapsel_abstand(kapsel(f), warte_kapsel(h)) < -GLEICH:
			return true
	return false


## Ausweichen beim Fehlschlag (2188.4-Ü17, Sokrates 03.12., 12:42 zu Frage Jana 12:40 (a); Regelseite 2188): wen ein Angriff von [von]
## verfehlt, der weicht ausweichen_m × Größe aus, rückwärts vom Angreifer weg, sonst schräg rückwärts (Arena.SCHRAEG_GRAD, wie Absetzen), nie
## näher an ihn, Blick zum Angreifer, in gleichen Schritten bis schritt_m; ist ein Schritt versperrt, endet er dort. Helden, Untote und
## Krogg weichen am Ort aus (0). Danach bleibt er dort (703 A, Chef 08.11., 21:36). Gibt die Zahl der Schritte
func weicht_aus(f: Figur, von: Figur) -> int:
	var weit := float(W().get("ausweichen_m", 0.0)) * f.groesse
	if not f.setzt_ab or f.seite == "PARTY" or weit < GLEICH:
		_log("weicht_am_ort", f)
		return 0
	var n_soll := ceili(weit / float(W()["schritt_m"]) - GLEICH)
	var s := weit / n_soll
	var zum := func(q: Vector2) -> float: return (von.p - q).angle()
	var weg := (f.p - von.p).normalized()
	var seite := 1.0 if rng.randf() < 0.5 else -1.0
	var n := 0
	for g: float in [0.0, Arena.SCHRAEG_GRAD * seite, -Arena.SCHRAEG_GRAD * seite]:
		var r := weg.rotated(deg_to_rad(g))
		var q := f.p + r * s
		if q.distance_to(von.p) < f.p.distance_to(von.p) - GLEICH or not stellung_frei(f, q, zum.call(q)):
			continue
		for i in n_soll:
			q = f.p + r * s
			if q.distance_to(von.p) < f.p.distance_to(von.p) - GLEICH or not stellung_frei(f, q, zum.call(q)):
				break
			f.p = q
			f.blick = zum.call(q)
			_log("weicht_aus", f)
			_schritt_merken(f, "weicht_aus")
			n += 1
		break
	if n == 0:
		_log("weicht_am_ort", f)
	return n


## Flucht (Regelseite 5): auf kürzestem freiem Weg zum Rand ohne Schrittgrenze, Blick in Wegrichtung; am Rand fort. Unterwegs
## [bei_schritt] (Wachschuss). Gibt true, wenn fort
func flucht(f: Figur) -> bool:
	var ziele := []
	for i in rand.size():
		var q := Geometry2D.get_closest_point_to_segment(f.p, rand[i], rand[(i + 1) % rand.size()])
		ziele.append(q + (q - f.p).normalized() * float(f.k["r"]))
	ziele.sort_custom(func(a: Vector2, b: Vector2) -> bool: return f.p.distance_to(a) < f.p.distance_to(b))
	var vorwaerts := func(q: Vector2) -> float: return (q - f.p).angle() if q.distance_to(f.p) > GLEICH else f.blick
	for z: Vector2 in ziele:
		var zz: Vector2 = z
		var weg_blick := func(q: Vector2) -> float: return (zz - q).angle()
		drehen(f, weg_blick.call(f.p), true)
		for i in 200:
			if not Geometry2D.is_point_in_polygon(f.p, rand) or not im_rand(kapsel(f)):
				f.fort = true
				_log("fort", f)
				return true
			if schritt(f, zz, "flucht", weg_blick, true) == "":
				break
			if bei_schritt.is_valid() and bool(bei_schritt.call(f, f.p)):
				_log("unterbrochen", f)
				return false
	return false


## Schussbahn mit Höhe (Regelseite 6): Strecke vom Schützen zum Ziel; jede Form darauf sperrt, außer sie ist mindestens schuss_ueber_m
## kleiner als der Schütze (dann geht der Schuss darüber); Hindernisse mit „sperrt Schuss“ ebenso nach Höhe. Gibt die sperrende
## Figur-Kennung oder Hindernis „hindernis“ zurück, "" frei
func bahn(f: Figur, t: Figur, von := Vector2.INF) -> String:
	var a := f.p if von == Vector2.INF else von
	var ueber := float(W()["schuss_ueber_m"])
	for x: Figur in figuren:
		if x == f or x == t or x.fort:
			continue
		var kx := kapsel(x)
		if Arena.strecke_strecke(a, t.p, kx[0], kx[1]) <= float(kx[2]) and x.hoehe > f.hoehe - ueber + GLEICH:
			return x.id
	for h: Dictionary in hindernisse:
		if bool(h.get("schuss", true)) and float(h.get("hoehe", 2.0)) > f.hoehe - ueber + GLEICH:
			if Arena.strecke_strecke(a, t.p, h["p"], h["p"]) <= float(h["r"]):
				return "hindernis"
	return ""


## Schuss: in Schussweite (ab dem eigenen Punkt bis zur Form des Ziels) und freie Bahn; sonst ein Seitschritt (Seite aus dem Seed),
## sonst ein anderes Ziel in Schussweite mit freier Bahn. Gibt das getroffene Ziel oder null
func schuss(f: Figur, t: Figur) -> Figur:
	if f.fern < 0.0:
		return null
	var in_weite := func(x: Figur) -> bool: return Arena.punkt_kapsel(f.p, kapsel(x)) - float(kapsel(x)[2]) <= f.fern + GLEICH
	if in_weite.call(t):
		var sperrt := bahn(f, t)
		if sperrt == "":
			drehen(f, (t.p - f.p).angle())
			_log("schuss", f, "ziel=%s ueber=%s" % [t.id, _ueberschossen(f, t)])
			return t
		var s := float(W()["schritt_m"])
		var quer := (t.p - f.p).normalized().orthogonal()
		var sg := 1.0 if rng.randf() < 0.5 else -1.0
		for z: float in [sg, -sg]:
			var q := f.p + quer * z * s
			var b := (t.p - q).angle()
			if stellung_frei(f, q, b) and bahn(f, t, q) == "":
				f.p = q
				f.blick = b
				_log("seitschritt", f, "sperrt=%s" % sperrt)
				_log("schuss", f, "ziel=%s ueber=%s" % [t.id, _ueberschossen(f, t)])
				return t
	for x: Figur in figuren:
		if x != t and x.seite != f.seite and not x.fort and in_weite.call(x) and bahn(f, x) == "":
			drehen(f, (x.p - f.p).angle())
			_log("schuss", f, "ziel=%s anderes_ziel=ja statt=%s ueber=%s" % [x.id, t.id, _ueberschossen(f, x)])
			return x
	_log("kein_schuss", f, "ziel=%s" % t.id)
	return null


## wer zwischen [f] und [t] steht und überschossen wird (kleiner als der Schütze − schuss_ueber_m)
func _ueberschossen(f: Figur, t: Figur) -> String:
	var ids := []
	for x: Figur in figuren:
		if x != f and x != t and not x.fort:
			var kx := kapsel(x)
			if Arena.strecke_strecke(f.p, t.p, kx[0], kx[1]) <= float(kx[2]):
				ids.append(x.id)
	return "-" if ids.is_empty() else ",".join(ids)


# --------------------------------------------------------------------------------------------------------------- MARS

## 2188.2 (d): die Ebene im Kampf. Figuren aus den Stehenden von [mars] (Punkt Arena.punkt, Modell Arena.modell), Blick aus dem
## letzten Stand; nach jeder Handlung die Punkte in mars.arena_punkte (nur die Ebene schreibt sie, 2188.5)
var mars: RefCounted = null
var blicke := {}


## Seed der Ebene aus dem Würfel des Kampfs (Regelseite 7: ein Seed je Kampf), ohne Würfel 1
static func fuer(m: RefCounted) -> RefCounted:
	var sd := 1
	var d = m.get("dice")
	if d != null and d.get("rng") is RandomNumberGenerator:
		sd = int(d.rng.seed)
	var e = load("res://regeln/ebene.gd").new(sd)
	e.mars = m
	return e


func _sync() -> void:
	for f: Figur in figuren:
		blicke[f.id] = f.blick
	figuren.clear()
	for x in mars.all:
		if not x.standing():
			continue
		var key := Arena.modell(x)
		if key == "":
			key = "held:FIGHTER:longsword" if x.monster == null else ""
		var f := neu(x.id, x.side, key, Arena.punkt(mars, x), float(blicke.get(x.id, INF)))
		if x.monster == null and key.ends_with(":longsword") and x.main_weapon() == null:
			f.angriffe = [W()["angriffsarten"]["Faust"].merged({"name": "Faust"})]
		f.tempo = Arena.tempo(mars, x)
		# 2188.4 (wege_15894 hinten, RUDEL cub1 1,69 m statt 1,30): der Jungwolf ist halb so groß wie der Wolf (monster scale 0,55,
		# 399.2a, kampfort.foe_scale); seine Form ist die des Wolfs in seiner Größe, sonst wartet er um die Länge eines Wolfs zu weit
		var sk := float(x.monster.get("scale", 1.0)) if x.monster != null else 1.0
		if sk != 1.0:
			f.k = f.k.duplicate()
			for n in ["r", "laenge", "vorn"]:
				f.k[n] = float(f.k[n]) * sk
			f.groesse = sk
			f.hoehe *= sk     # Sokrates 03.12., 09:49 (2188.4-Ü8 (1)): Form je Figur ganz, auch die Höhe


## 2188.4: Schrittfolge je Figur seit der letzten Meldung: [Punkt, Blick, Handlung]; „angriff“ markiert den Punkt, von dem der
## Nahangriff geht (Ende des Heranrückens)
var wege := {}


func _schritt_merken(f: Figur, handlung: String) -> void:
	if not wege.has(f.id):
		wege[f.id] = []
	wege[f.id].append([f.p, f.blick, handlung])


## 2188.4: die Schritte seit der letzten Meldung (mars._say) abgeben und vergessen
func wege_nehmen() -> Dictionary:
	var w := wege
	wege = {}
	return w


func _zurueck() -> void:
	if mitdrehen_an:
		mitdrehen()
	for f: Figur in figuren:
		mars.arena_punkte[f.id] = f.p
		blicke[f.id] = f.blick


## 2188.4 (Sokrates 04.12., 06:46 in Vertretung, 2188.4 A; Frage Erna 03.12., 23:54 (b)): nach jedem Weg drehen sich wartende Gegner mit
## (F7: nie den Rücken außer auf der Flucht; Entscheid 03.12., 12:35: Rücken nie über 90° zum nächsten Helden, ruecken_max_grad). Wer mehr als das neben
## dem nächsten Helden blickt, dreht im Stand (drehen, mit Anstoßen) zu seinem Ziel (Regelseite 2188: „Ein Gegner schaut zu seinem
## Ziel“; Ziel der Ansage, mars.arena_ziel); bliebe er auch so darüber neben dem nächsten Helden, zu diesem. Schritt „drehen“.
var mitdrehen_an := true     # nur für die Gegenprobe (tests/mitdrehen_2188.gd)


func mitdrehen() -> void:
	var helden := figuren.filter(func(h: Figur) -> bool: return h.seite == "PARTY" and not h.fort)
	if helden.is_empty():
		return
	var grenze := deg_to_rad(float(W()["ruecken_max_grad"]))
	for f: Figur in figuren:
		if f.seite != "FOES" or f.fort:
			continue
		var h: Figur = helden[0]
		for x: Figur in helden:
			if x.p.distance_to(f.p) < h.p.distance_to(f.p):
				h = x
		var zum_held := (h.p - f.p).angle()
		if absf(angle_difference(f.blick, zum_held)) <= grenze + GLEICH:
			continue
		var b := zum_held
		var t: Figur = finde(String(mars.arena_ziel.get(f.id, ""))) if mars != null else null
		if t != null and t.seite != f.seite and not t.fort and t.p.distance_to(f.p) > GLEICH:
			var zum_ziel := (t.p - f.p).angle()
			if absf(angle_difference(zum_ziel, zum_held)) <= grenze:
				b = zum_ziel
		if drehen(f, b) >= 0:
			_log("drehen", f)


## im Zug von [x] gegen [ziel]: Fernkampf die Schussbahn, sonst Heranrücken (Weg Arena.weg_schritte)
func zug(x: RefCounted, ziel: RefCounted) -> void:
	if x == null or ziel == null:
		return
	_sync()
	var f := finde(x.id)
	var t := finde(ziel.id)
	if f == null or t == null:
		return
	fall = "kampf"
	if x.ranged() and f.fern >= 0.0:
		schuss(f, t)
	else:
		heranruecken(f, t, Arena.weg_schritte(f.tempo, Arena.kerben(mars, x), Arena.gebunden(x)))
		_schritt_merken(f, "angriff")     # 2188.4: von hier geht der Nahangriff (das Bild läuft nicht weiter vor)
	_zurueck()


## 2188.5 (b): nach dem Nahangriff von [x] auf [von] absetzen (absetzen_schritte); Fernkampf nicht
func setze_ab(x: RefCounted, von: RefCounted) -> void:
	if x == null or von == null:
		return
	_sync()
	var f := finde(x.id)
	var t := finde(von.id)
	if f == null or t == null or (x.ranged() and f.fern >= 0.0):
		return
	fall = "kampf"
	absetzen(f, t)
	_zurueck()


## 2188.5 (Sokrates 08:03 zu Frage 2188.5, A; DESIGN-GEGNER.md 4, Chef 26.11., 10:29 „die anderen stellen sich um den Helden“): nach
## jedem Angriff rücken die Wartenden der Seite [seite] (außer [x], der eben angriff) (jeder im Rudel, Arena.rolle_jetzt „rudel“) an ihren Platz am Ziel (platz_finden, ohne
## Angriff, ohne Schrittgrenze), wer schon trifft, bleibt; wer am nächsten steht, zuerst
func rudel(seite: String, x: RefCounted = null) -> void:
	var wer := []
	for y in mars.all:
		if y == x or y.side != seite or not y.standing() or y.monster == null or y.ranged():
			continue
		# 2188.4-Ü61 (dreh_1072 GRIMM wolf2 104°): das Ziel mit Trägheit wie MARS (mars.gd, arena_ziel), sonst stellt sich der Wartende
		# an einen anderen als den, den er danach ansagt, und steht mit dem Rücken zu ihm
		var z: Variant = Arena.ziel(mars, y, String(mars.arena_ziel.get(y.id, "")))
		if z == null:
			var fe: Array = mars.feinde(y)
			z = fe[0] if not fe.is_empty() else null
		if z != null and Arena.rolle_jetzt(mars, y, z) == "rudel":
			wer.append([y, z])
	if wer.is_empty():
		return
	_sync()
	wer.sort_custom(func(a: Array, b: Array) -> bool: return Arena.punkt(mars, a[0]).distance_to(Arena.punkt(mars, a[1])) < Arena.punkt(mars, b[0]).distance_to(Arena.punkt(mars, b[1])))
	fall = "kampf"
	for yz: Array in wer:
		var f := finde(yz[0].id)
		var t := finde(yz[1].id)
		if f == null or t == null or bester(f).is_empty():
			continue
		# 2188.4 (Sokrates 04.12., 07:44): der Wartende stellt sich an den Warteplatz (warteplatz, Form des Helden mit Schild und Waffe),
		# nicht an den Angriffsplatz; wer schon dort steht, bleibt
		var platz := warteplatz(f, t)
		if platz == Vector2.INF or f.p.distance_to(platz) < float(W()["schritt_m"]) * 0.5 and Arena.kapsel_abstand(kapsel(f), warte_kapsel(t)) > -GLEICH:
			continue
		_log("rudel", f, "ziel=%s" % t.id)
		var zum := func(q: Vector2) -> float: return (t.p - q).angle()
		for i in 99:     # bis an den Platz am Ziel (nicht nur bis „trifft“: dort wartet er, DESIGN-GEGNER.md 4)
			if f.p.distance_to(platz) < GLEICH or schritt(f, platz, "heranruecken", zum, false, true) == "":
				break
	_zurueck()


## 2188.4-Ü17: der Angriff von [von] auf [x] ging fehl, [x] weicht aus (weicht_aus); gibt seine Schritte [Punkt, Blick, Handlung]
func weiche(x: RefCounted, von: RefCounted) -> Array:
	if x == null or von == null:
		return []
	# 2188.4-Ü21: wer am Ort ausweicht (Partei, Untote, Krogg), lässt die Ebene unberührt (_sync war Nebenwirkung, ablesen_2188 GRAK)
	if x.side == "PARTY" or x.monster == null or not Arena.setzt_ab(String(x.monster.get("id", ""))):
		return []
	_sync()
	var f := finde(x.id)
	var t := finde(von.id)
	if f == null or t == null:
		return []
	fall = "kampf"
	var alt: Array = wege.get(f.id, [])
	wege.erase(f.id)
	var n := weicht_aus(f, t)
	var w: Array = wege.get(f.id, [])
	if alt.is_empty():
		wege.erase(f.id)
	else:
		wege[f.id] = alt
	# 2188.4-Ü21 (ablesen_2188 GRAK: Kämpfe länger als vor Ü17, Grak wählte ab dem 6. Fehlwurf andere Ziele): nur der Ausweichende
	# bekommt seinen Punkt; _zurueck schrieb jeden Punkt fest, auch bei Ausweichen am Ort, und änderte so die Plätze danach
	if n > 0:
		mars.arena_punkte[f.id] = f.p
		blicke[f.id] = f.blick
	return w


## 2188.4-Ü30 (Sokrates 03.12., 15:00 zu Frage Ute 14:58, (a)): der Gerufene (Hilfe rufen) erscheint [hinten_m] hinter seinem Punkt
## (wie bisher im Bild, vom Feind weg) und geht Schritt für Schritt zum Punkt, mit Ausweichen, Blick in Gehrichtung; erster Schritt
## „erscheint“ (dort steht er, das Bild setzt ihn hin). Ist der Weg versperrt, bleibt er, wo er steht, und das ist sein Punkt
func einlauf(x: RefCounted, hinten_m := 3.0) -> void:
	if x == null:
		return
	_sync()
	var f := finde(x.id)
	if f == null:
		return
	fall = "kampf"
	var ziel := f.p
	f.p = ziel + Vector2(hinten_m if f.seite == "FOES" else -hinten_m, 0.0)
	f.blick = (ziel - f.p).angle()
	_log("erscheint", f)
	_schritt_merken(f, "erscheint")
	var zum := func(_q: Vector2) -> float: return (ziel - f.p).angle()
	for i in 99:
		if f.p.distance_to(ziel) < GLEICH or schritt(f, ziel, "einlauf", zum, not im_rand(kapsel(f)), true) == "":
			break
	_zurueck()


## Flucht von [x] bis zum Rand
func fliehe(x: RefCounted) -> void:
	_sync()
	var f := finde(x.id)
	if f != null:
		fall = "kampf"
		flucht(f)
		_zurueck()
