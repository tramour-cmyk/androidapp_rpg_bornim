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


class Figur:
	var id: String
	var seite: String     # PARTY, FOES
	var modell: String     # Schlüssel wie kapsel_je_art
	var p := Vector2.ZERO
	var blick := 0.0     # Winkel in der Ebene (rad), 0 = +x
	var k := {}     # r, laenge, achse, vorn
	var hoehe := 1.75
	var angriffe: Array = []     # arena.gd angriffe_von
	var name := ""              # 2188.3: Name im Spiel (MARS Fighter.name), für den Film
	var fern := -1.0     # Schussweite, -1 keine
	var tempo := "normal"
	var setzt_ab := true
	var fort := false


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


## Startaufstellung (Vorschlag start_je_platz): schneidet die Form von [f] am Startpunkt eine andere oder ragt sie über den Rand,
## sucht die Ebene den nächsten freien Punkt im Rand in Ringen von 0,1 m, zuerst von der Mitte weg (Gegner nach +x, Gruppe nach −x),
## dann zur Seite (2188.3 b: Grimmzahn und seine Wölfe kamen mit der Verschiebung nur nach +x nicht frei); gibt die Verschiebung in m
func aufstellen(f: Figur) -> float:
	if frei_fuer(f, kapsel(f)) and im_rand(kapsel(f)):
		return 0.0
	var start := f.p
	var aussen := Vector2(1.0 if f.seite == "FOES" else -1.0, 0.0)
	var winkel := [0.0]
	for i in range(1, 9):
		winkel.append(22.5 * i)
		winkel.append(-22.5 * i)
	for ring in range(1, 41):
		for w: float in winkel:
			f.p = start + aussen.rotated(deg_to_rad(w)) * 0.1 * ring
			if frei_fuer(f, kapsel(f)) and im_rand(kapsel(f)):
				return start.distance_to(f.p)
	f.p = start
	return -1.0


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
	for h: Dictionary in hindernisse:
		if bool(h.get("weg", true)) and _hindernis_abstand(k, h) < -GLEICH:
			return false
	return true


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
	var t := "EBENE fall=%s handlung=%s figur=%s name=%s modell=%s seite=%s x=%.2f y=%.2f blick=%d r=%.2f laenge=%.2f achse=%s vorn=%.2f reich=%.2f form=%s von=%d bis=%d" % [
		fall, handlung, f.id, (f.id if f.name == "" else f.name).replace(" ", "_"), f.modell.replace(" ", "_"), f.seite, f.p.x, f.p.y, roundi(rad_to_deg(f.blick)), float(f.k["r"]), float(f.k["laenge"]),
		f.k["achse"], float(f.k["vorn"]), float(bester(f).get("reichweite", -1.0)), bester(f).get("form", "-"), int(bester(f).get("von", 0)),
		int(bester(f).get("bis", 0))]
	protokoll.append(t + ("" if zusatz == "" else " " + zusatz))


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
## [handlung] oder "ausweichen" zurück
func schritt(f: Figur, ziel: Vector2, handlung: String, blick_nach: Callable, flucht := false) -> String:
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
		if stellung_frei(f, q, b, flucht):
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
	var n := 0
	while rest > 0 and not trifft(f, a, t):
		var h := schritt(f, ziel, "heranruecken" if platz != Vector2.INF else "heranruecken", zum)
		if h == "":
			_log("wartet", f)
			break
		n += 1
		rest -= 1
		if bei_schritt.is_valid() and bool(bei_schritt.call(f, f.p)):
			_log("unterbrochen", f)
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
	for i in schritte:
		var weg := (f.p - von.p).normalized()
		var ok := false
		for g: float in [0.0, Arena.SCHRAEG_GRAD, -Arena.SCHRAEG_GRAD]:
			var q := f.p + weg.rotated(deg_to_rad(g)) * s
			var b: float = zum.call(q)
			if stellung_frei(f, q, b):
				f.p = q
				f.blick = b
				_log("absetzen", f)
				ok = true
				break
		if not ok:
			break
		n += 1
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
## letzten Stand; nach jeder Handlung die Punkte in mars.arena_punkte (bis 2188.5 schreibt kampfort.gd sie aus dem Bild nach)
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
		f.name = x.name(mars.lang)
	# 2188.3 (b): eine Figur ohne eigenen Punkt steht auf ihrem Startpunkt (Arena.start_punkt, ohne Prüfung); die Ebene stellt sie
	# frei wie der Test 2188.2 (aufstellen, in 0,1-m-Stufen nach außen) und merkt den Punkt in mars.arena_punkte
	for f: Figur in figuren:
		if not mars.arena_punkte.has(f.id):
			aufstellen(f)
			mars.arena_punkte[f.id] = f.p


func _zurueck() -> void:
	for f: Figur in figuren:
		mars.arena_punkte[f.id] = f.p
		blicke[f.id] = f.blick


var gestartet := false     # 2188.3: beim ersten Zug Startzeilen aller Figuren (Film aus den EBENE-Zeilen)


func _start_zeilen() -> void:
	if not gestartet:
		gestartet = true
		fall = "kampf"
		log_start()


## im Zug von [x] gegen [ziel]: Fernkampf die Schussbahn, sonst Heranrücken (Weg Arena.weg_schritte); danach eine Zeile „lage“: trifft
## der Nahangriff nach der Ebene (2188.3: der Film markiert MARS-Treffer ohne Ebene-Treffer)
func zug(x: RefCounted, ziel: RefCounted) -> void:
	if x == null or ziel == null:
		return
	_sync()
	_start_zeilen()
	var f := finde(x.id)
	var t := finde(ziel.id)
	if f == null or t == null:
		return
	fall = "kampf"
	if x.ranged() and f.fern >= 0.0:
		schuss(f, t)
	else:
		heranruecken(f, t, Arena.weg_schritte(f.tempo, Arena.kerben(mars, x), Arena.gebunden(x)))
		var a := bester(f)
		if not a.is_empty():
			_log("lage", f, "ziel=%s treffer=%s luecke=%.2f" % [t.id, "ja" if trifft(f, a, t) else "nein", luecke_vorn(f, t)])
	_zurueck()


## 2188.3 (Nein Fritz 02:36): zu jedem Angriff des MARS ein Urteil der Ebene. Steht als letzte Zeile schon ein Urteil von [x] über
## [ziel] (lage, schuss, kein_schuss aus zug), nichts; sonst eine Zeile „lage“ an der jetzigen Stellung, ohne Bewegung: Fernkämpfer
## in Schussweite mit freier Bahn, sonst der Nahangriff (trifft); ohne Nahangriff treffer=nein grund=kein_nahangriff
func lage_angriff(x: RefCounted, ziel: RefCounted) -> void:
	if x == null or ziel == null or _urteil_da(x.id, ziel.id):
		return
	_sync()
	_start_zeilen()
	var f := finde(x.id)
	var t := finde(ziel.id)
	if f == null or t == null:
		return
	fall = "kampf"
	if x.ranged() and f.fern >= 0.0:
		var ja := _in_weite(f, t, f.fern) and bahn(f, t) == ""
		_log("lage", f, "ziel=%s treffer=%s art=schuss" % [t.id, "ja" if ja else "nein"])
		return
	var a := bester(f)
	if a.is_empty():
		_log("lage", f, "ziel=%s treffer=nein grund=kein_nahangriff luecke=%.2f" % [t.id, luecke_vorn(f, t)])
		return
	_log("lage", f, "ziel=%s treffer=%s luecke=%.2f" % [t.id, "ja" if trifft(f, a, t) else "nein", luecke_vorn(f, t)])


## 2188.3: Zauber [name] von [x] auf [ziel]: Schussweite aus werte.json schussweite_je[name] (Regelseite 3: Zauber wie Bogen) und
## freie Bahn; ohne Eintrag treffer=nein grund=keine_schussweite (die Ebene kennt den Zauber nicht). Ohne Bewegung
func zauber_lage(x: RefCounted, ziel: RefCounted, name: String) -> void:
	if x == null or ziel == null:
		return
	_sync()
	_start_zeilen()
	var f := finde(x.id)
	var t := finde(ziel.id)
	if f == null or t == null:
		return
	fall = "kampf"
	var n := name.replace(" ", "_")
	var weite: Variant = W()["schussweite_je"].get(name, null)
	if weite == null:
		_log("lage", f, "ziel=%s treffer=nein grund=keine_schussweite angriff=%s" % [t.id, n])
		return
	var ja := _in_weite(f, t, float(weite)) and bahn(f, t) == ""
	_log("lage", f, "ziel=%s treffer=%s angriff=%s art=zauber" % [t.id, "ja" if ja else "nein", n])


func _in_weite(f: Figur, t: Figur, weite: float) -> bool:
	return Arena.punkt_kapsel(f.p, kapsel(t)) - float(kapsel(t)[2]) <= weite + GLEICH


## letzte Zeile ein Urteil von [fid] über [tid]?
func _urteil_da(fid: String, tid: String) -> bool:
	if protokoll.is_empty():
		return false
	var z: String = protokoll[-1]
	if not z.contains(" figur=%s " % fid):
		return false
	for h: String in ["lage", "schuss", "kein_schuss"]:
		if z.contains(" handlung=%s " % h) and (z.contains(" ziel=%s " % tid) or z.ends_with(" ziel=%s" % tid) or z.contains(" statt=%s " % tid)):
			return true
	return false


## Flucht von [x] bis zum Rand
func fliehe(x: RefCounted) -> void:
	_sync()
	_start_zeilen()
	var f := finde(x.id)
	if f != null:
		fall = "kampf"
		flucht(f)
		_zurueck()
