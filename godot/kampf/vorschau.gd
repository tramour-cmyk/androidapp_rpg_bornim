extends RefCounted
## (6) Raum und Flucht Schritt 4 (PROJEKTPLAN 2.3 (6), Reihe (e) Schritt 4; Auftrag Fassung 10): Vorschau bei jedem Tipp, Bestätigen
## und Draufsicht. Chef 09.12., 14:15: erst Kosten sehen, dann bestätigen, eigener Knopf; Chef 13.12., 22:06: „verschiedene
## Möglichkeiten ausprobieren und sehen, was es kostet“; 22:09: „Ja zu deiner Nummer 2 zur Vorschau bei jedem Tipp.“
## Jeder Tipp (Gegner, Platz, Flucht, Handlung der Knopfzeile) stellt eine Vorschau: Kosten in Kerben, Rest, Chance, Weg der Geisterfigur. Ausgelöst wird nur
## mit „Bestätigen“ oder einem zweiten Tipp aufs selbe Ziel; reichen die Kerben nicht, ist beides gesperrt. Die Rechnung ist
## kerbe.gd rechnung (dieselbe wie bei der Ausführung). Die Draufsicht zeigt die Ebene von oben, gedreht wie das Bild (die Achse zum
## Gegner zeigt dorthin, wohin sie im Bild zeigt). Nur mit Kerben an.

const Kerbe = preload("res://regeln/kerbe.gd")
const Ebene = preload("res://regeln/ebene.gd")

const NACHT := Color(0.020, 0.028, 0.045, 0.97)     # kaltes Blauschwarz (Signatur), die Draufsicht deckt das Bild
const FLAECHE := Color(0.060, 0.078, 0.105)        # die Kampffläche, etwas heller als die Nacht, ohne Quelle nicht hell
const WAND := Color(0.20, 0.22, 0.26)
const AUSGANG := Color(0.47, 0.52, 0.58, 0.8)
const HINDERNIS := Color(0.19, 0.20, 0.22)
const TUSCHE := Color(0, 0, 0, 0.9)
const GOLD := Color("#D9BC82")          # kampf_ui BRIGHT: Held, Plan
const GOLD_MATT := Color("#948A78")     # kampf_ui DIM
const ROT := Color("#B0413A")           # Gegner rot (DESIGN-STIL Oberfläche)
## Umriss der Geisterfigur, von vorn, in Anteilen der Körperhöhe (Fuß in der Mitte bei 0, Scheitel bei 1): Kopf, Schultern, Arme, Beine
const UMRISS := [Vector2(0.03, 0.0), Vector2(0.05, 0.25), Vector2(0.06, 0.47), Vector2(0.09, 0.5), Vector2(0.11, 0.62), Vector2(0.12, 0.78),
	Vector2(0.09, 0.82), Vector2(0.045, 0.84), Vector2(0.05, 0.9), Vector2(0.04, 0.96), Vector2(0.0, 0.985), Vector2(-0.04, 0.96),
	Vector2(-0.05, 0.9), Vector2(-0.045, 0.84), Vector2(-0.09, 0.82), Vector2(-0.12, 0.78), Vector2(-0.11, 0.62), Vector2(-0.09, 0.5),
	Vector2(-0.06, 0.47), Vector2(-0.05, 0.25), Vector2(-0.03, 0.0), Vector2(-0.005, 0.0), Vector2(0.0, 0.42), Vector2(0.005, 0.0)]

var ui: Variant
var kb: Variant     # kerbbild.gd
var plan := {}     # stehende Vorschau: Plan wie kerbe.gd held_zug; leer: keine
var marke := ""    # Ziel des Tipps: Kennung des Gegners, „platz“ oder „flucht“ (zweiter Tipp aufs selbe Ziel löst aus)
var r := {}        # kerbe.gd rechnung zu [plan]
var karte := false
var karte_rect := Rect2()
var weg_rect := Rect2()     # Knopf ✗ „Vorschau weg“
var kosten_rect := Rect2()     # das zuletzt gezeichnete Kostenschild (für Tests)
var _ex := Vector2.UP
var _ey := Vector2.RIGHT
var _mitte := Vector2.ZERO
var _s := 1.0
var _c := Vector2.ZERO
var _reich := {}     # Zug -> [[Punkt, Felder], …]: Reichweite in der Draufsicht (Raster, nur Anzeige)
const RASTER_M := 0.35     # Rasterweite der Reichweitenanzeige (Rechengenauigkeit, keine Spielzahl)


func _init(kampf_ui: Variant, kerbbild: Variant) -> void:
	ui = kampf_ui
	kb = kerbbild


func _m() -> Variant:
	return ui.kampfort.mars


func leeren() -> void:
	plan = {}
	marke = ""
	r = {}


func steht() -> bool:
	return not plan.is_empty()


func reicht() -> bool:
	return steht() and bool(r.get("reicht", false))


## stellt die Vorschau für [p] (Ziel [mk]); der Plan nimmt Vertiefen, Haltung und Zurück aus dem Daumenmenü (kerbbild.plan)
func setzen(f: Variant, p: Dictionary, mk: String) -> void:
	plan = p
	marke = mk
	neu_rechnen(f)
	ui.refresh()


## nach jeder Änderung am Daumen: die Vorschau übernimmt umgeschichtete Kerben (Auftrag: Daumenmenü)
func neu_rechnen(f: Variant) -> void:
	if plan.is_empty() or f == null:
		return
	if plan.has("order"):
		r = _handlung_r(f, plan["order"])
		return
	var p: Dictionary = plan.duplicate()
	if p.get("tun", "") != Kerbe.FLIEHEN:
		var dm: Dictionary = kb.plan(f, String(p.get("ziel", "")), String(p.get("tun", Kerbe.WAFFE)))
		for key: Variant in ["vertiefen", "haltung", "zurueck"]:
			if dm.has(key):
				p[key] = dm[key]
		if p.has("hin"):
			p.erase("zurueck")     # zum Geisterplatz geht der Weg, nicht das Zurückweichen
	plan = p
	r = _rechnung(f, plan)


## Auslösen: nur mit stehender Vorschau, deren Kerben reichen. true, wenn ausgelöst
func bestaetigen(f: Variant) -> bool:
	if not reicht() or f == null:
		return false
	var p := plan.duplicate()
	if String(p.get("haltung", Kerbe.AUTO)) == Kerbe.AUTO and r.has("haltung"):     # der gezeigte Haltungsvorschlag gilt (nicht neu am Ziel)
		p["haltung"] = String(r["haltung"])
	leeren()
	kb.offen = false
	if p.has("order"):     # Handlung der Knopfzeile: der Befehl wie bisher
		ui.kampfort.order(p["order"])
	elif p.get("tun", "") == Kerbe.FLIEHEN:
		ui.kampfort.order(["flee"])
	else:
		ui.kampfort.order(["KERBE", p])
	return true


## der Knopf „Bestätigen“ (Auftrag F10): steht eine Vorschau, löst er sie aus (nur wenn die Kerben reichen); ohne Vorschau stellt er die
## des einen Ziels aus [reach] und löst nicht aus; bei mehreren Zielen gibt er „liste“ zurück (die Zielliste öffnet kampf_ui), sonst ""
func knopf(f: Variant, reach: Array) -> String:
	if steht():
		bestaetigen(f)
	elif reach.size() == 1:
		setzen(f, kb.plan(f, reach[0].id), reach[0].id)
	elif reach.size() > 1:
		return "liste"
	return ""


## ein Tipp auf das Ziel [mk] mit dem Plan [p]: steht schon dessen Vorschau, löst er aus (zweiter Tipp), sonst stellt er sie
func tipp(f: Variant, p: Dictionary, mk: String) -> bool:
	if steht() and marke == mk and mk != "flucht" and (mk != "platz" or _gleicher_platz(p)):     # Auftrag: der zweite Tipp löst nur bei Gegner oder Platz aus
		if reicht():
			bestaetigen(f)
		return true
	setzen(f, p, mk)
	return true


## (6) eine Handlung der Knopfzeile (Reaktion, Decken, Können, Tasche, Wechsel; Auftrag: „ob auf Gegner, Platz oder Handlung“) als
## Vorschau mit ihrem Namen [name]; [o] ist der Befehl wie bisher. Ausgelöst wird nur mit „Bestätigen“
func handlung(f: Variant, o: Array, name: String) -> void:
	var g: Variant = _m().by_id(String(o[2])) if String(o[0]) in ["use", "throw"] and o.size() > 2 else null
	# Chef 31.12., 11:55 („ich wähle einen Zauber … dann muss ich ja ein Ziel wählen dafür“): geht die Handlung auf einen Gegner, ist er
	# das Ziel der Vorschau (roter Ring); der Tipp auf das Ziel löst aus, auch auf Gefährten oder ihn selbst (ziel_id, kerbbild.gd tippen)
	var mk := String(g.id) if g != null and g.side == "FOES" else "h:" + var_to_str(o)
	plan = {"order": o, "name": name}
	marke = mk
	r = _handlung_r(f, o)
	ui.refresh()


## das Ziel der stehenden Handlung (Zauber, Kampfhandlung, Wurf), Gegner, Gefährte oder er selbst; "": keine
func ziel_id() -> String:
	var o: Array = plan.get("order", [])
	return String(o[2]) if o.size() > 2 and String(o[0]) in ["use", "throw"] else ""


func zielt() -> bool:
	return ziel_id() != ""


## Rechnung zu einer Handlung: Trank, Tausch und Waffe gehen vorweg, der Zug geht weiter (kerbe.gd trank_vorweg, tausch_vorweg,
## waffe_vorweg); alles andere ist ein Plan wie bei der Ausführung (kerbe.gd plan_aus, rechnung)
func _handlung_r(f: Variant, o: Array) -> Dictionary:
	var m: Variant = _m()
	var gk: Variant = m.gk
	match String(o[0]):
		"drink":
			return {"vorweg": gk._i("trank"), "reicht": gk.kann_trinken(f), "weiter": true}
		"swap":
			return {"vorweg": 0, "reicht": gk.kann_tauschen(f), "weiter": true}
		"draw":
			return {"vorweg": 0, "reicht": m.can_draw(f), "weiter": true}
	var p: Dictionary = o[1] if String(o[0]) == "KERBE" else gk.plan_aus(f, o)
	return _rechnung(f, p)


## die Rechnung des Zugs, dazu die Aussicht je Ziel vom Platz nach dem Weg (kerbe.gd aussicht), wenn der Plan angreift
func _rechnung(f: Variant, p: Dictionary) -> Dictionary:
	var gk: Variant = _m().gk
	var tun := String(p.get("tun", Kerbe.WAFFE))
	var x: Dictionary = gk.rechnung(f, p)
	var ziel: Variant = _m().by_id(String(p.get("ziel", "")))
	if ziel != null and (int(x["tun"]) > 0 or (tun == Kerbe.WURF and not bool(x.get("flucht", false)))):
		var weg: PackedVector2Array = x["pfad"]
		x["aussicht"] = gk.aussicht(f, ziel, tun, weg[weg.size() - 1] if weg.size() > 0 else Vector2.INF)
	return x


## die Prozente eines Ziels: ein Wurf „62 %“, mehrere gleiche „3 × 62 %“, verschiedene „92 · 62 %“
static func prozente(chancen: Array) -> String:
	if chancen.size() > 1 and chancen.all(func(c: int) -> bool: return c == int(chancen[0])):
		return "%d × %d %%" % [chancen.size(), int(chancen[0])]
	return " · ".join(chancen.map(func(c: int) -> String: return str(c))) + " %"


func _gleicher_platz(p: Dictionary) -> bool:
	return plan.get("hin") is Vector2 and p.get("hin") is Vector2 and (plan["hin"] as Vector2).distance_to(p["hin"]) <= _tipp_m()


## so weit (in m der Ebene) darf ein zweiter Tipp neben dem Geisterplatz liegen: das 24-dp-Fenster des Tipps (kerbbild.gd losgelassen)
func _tipp_m() -> float:
	if karte and _s > 0.0:
		return kb.TIPP_DP * ui.dp / _s
	var k: Variant = ui.kampfort
	if not k.has_method("screen_of"):     # ohne Bild (Kerntest): die Rechengenauigkeit des Rasters
		return RASTER_M
	var a: Vector2 = k.screen_of(k.ebene_welt(plan["hin"]))
	var b: Vector2 = k.screen_of(k.ebene_welt(plan["hin"] + Vector2(1, 0)))
	return kb.TIPP_DP * ui.dp / maxf(a.distance_to(b), 1.0)


# ---------------------------------------------------------------- Umrechnung Bild ↔ Ebene

## liegt [p] (Bildpunkt) in der Kampffläche? Dann ihr Punkt in der Ebene, sonst Vector2.INF
func ebene_von(p: Vector2) -> Vector2:
	var m: Variant = _m()
	var e: Variant = m._ebene() if m._ebene_an() else null
	var q := Vector2.INF
	if karte:
		var d := p - _c
		var det := _ex.x * _ey.y - _ex.y * _ey.x
		if absf(det) < 0.0001 or _s <= 0.0:
			return Vector2.INF
		q = _mitte + Vector2((d.x * _ey.y - d.y * _ey.x) / det, (_ex.x * d.y - _ex.y * d.x) / det) / _s
	else:     # 322.6 (Chef 14.12., 14:16): die Kampfkamera hat eine verschobene Projektion, ihr Strahl (project_ray_normal) trifft
		# nicht den Boden unter dem Finger; darum umgekehrt über dieselbe Abbildung wie bild_von (Newton auf screen_of)
		q = _boden_unter(p, Vector2.ZERO if e == null or e.rand.is_empty() else _mitte_von(e.rand))
	if e == null or e.rand.size() < 3 or not Geometry2D.is_point_in_polygon(q, e.rand):
		return Vector2.INF
	return q


## der Punkt der Ebene, der im Bild bei [p] liegt (normale Sicht): Newton-Schritte von [start] auf bild_von; INF, wenn er nicht
## auf den Bildpunkt kommt (etwa über dem Horizont)
func _boden_unter(p: Vector2, start: Vector2) -> Vector2:
	var q := start
	var d := 0.01     # m, Schrittweite der Ableitung (Rechengenauigkeit, keine Spielzahl)
	for i in 24:
		var b := bild_von(q)
		var fehl := b - p
		if fehl.length() < 0.5:
			return q
		var ja := (bild_von(q + Vector2(d, 0.0)) - b) / d
		var jb := (bild_von(q + Vector2(0.0, d)) - b) / d
		var det := ja.x * jb.y - jb.x * ja.y
		if absf(det) < 0.000001:
			return Vector2.INF
		var schritt := Vector2(jb.y * fehl.x - jb.x * fehl.y, ja.x * fehl.y - ja.y * fehl.x) / det
		for k in 8:     # gedämpft: ein Schritt, der den Fehler größer macht, wird halbiert (sonst springt Newton am Bildrand weg)
			if bild_von(q - schritt).distance_to(p) < fehl.length():
				break
			schritt *= 0.5
		q -= schritt
	return q if bild_von(q).distance_to(p) < 0.5 else Vector2.INF


func _mitte_von(rand: PackedVector2Array) -> Vector2:
	var s := Vector2.ZERO
	for x: Vector2 in rand:
		s += x
	return s / float(rand.size())


func bild_von(q: Vector2) -> Vector2:
	if karte:
		var d := (q - _mitte) * _s
		return _c + _ex * d.x + _ey * d.y
	var k: Variant = ui.kampfort
	return k.screen_of(k.ebene_welt(q))


## Achsen der Draufsicht wie im Bild: +x der Ebene zeigt dorthin, wohin es im Bild zeigt; Maß so, dass der Rand in [rect] passt
func _achsen(rect: Rect2, rand: PackedVector2Array) -> void:
	var k: Variant = ui.kampfort
	var o: Vector2 = k.screen_of(k.ebene_welt(Vector2.ZERO))
	_ex = (k.screen_of(k.ebene_welt(Vector2(1, 0))) - o).normalized()
	if _ex.length() < 0.5:
		_ex = Vector2.UP
	var ey: Vector2 = k.screen_of(k.ebene_welt(Vector2(0, 1))) - o
	_ey = _ex.orthogonal()
	if _ey.dot(ey) < 0.0:
		_ey = -_ey
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var mlo := Vector2(INF, INF)
	var mhi := Vector2(-INF, -INF)
	for q in rand:
		mlo = mlo.min(q)
		mhi = mhi.max(q)
	_mitte = (mlo + mhi) * 0.5
	for q in rand:
		var d := q - _mitte
		var b := _ex * d.x + _ey * d.y
		lo = lo.min(b)
		hi = hi.max(b)
	var groesse := hi - lo
	_s = minf(rect.size.x / maxf(groesse.x, 0.01), rect.size.y / maxf(groesse.y, 0.01))
	_c = rect.get_center() - (lo + hi) * 0.5 * _s


# ---------------------------------------------------------------- Zeichnen

## im Bild (normale Sicht): Geisterfigur am Boden, Weg, Kosten am Geist; in der Draufsicht dasselbe auf der Karte
func zeichnen(sr: Rect2, f: Variant) -> void:
	weg_rect = Rect2()
	if f == null:
		return
	var m: Variant = _m()
	var e: Variant = m._ebene() if m._ebene_an() else null
	if karte and e != null and e.rand.size() >= 3:
		_karte(sr, f, e)
	if steht():
		_geist(f)     # Chef 14.12., 18:17: Abbrechen und Bestätigen nur unten in der Leiste, das ✗ oben entfällt


func _karte(sr: Rect2, f: Variant, e: Variant) -> void:
	var o: CanvasItem = ui.overlay
	var dp: float = ui.dp
	o.draw_rect(sr, NACHT)
	karte_rect = Rect2(Vector2(sr.position.x + 10 * dp, maxf(sr.position.y, ui.oben_frei()) + 6 * dp),
		Vector2(sr.size.x - 20 * dp, sr.end.y - maxf(sr.position.y, ui.oben_frei()) - 16 * dp))
	_achsen(karte_rect, e.rand)
	var rand := PackedVector2Array()
	for q: Variant in e.rand:
		rand.append(bild_von(q))
	o.draw_colored_polygon(rand, FLAECHE)
	_reichweite(f, e)
	for h: Dictionary in e.hindernisse:
		var v := PackedVector2Array()
		if h.has("vieleck"):
			for q: Variant in h["vieleck"]:
				v.append(bild_von(q))
		else:
			for i in 20:
				v.append(bild_von(h["p"] + Vector2.from_angle(TAU * i / 20.0) * float(h["r"])))
		o.draw_colored_polygon(v, HINDERNIS)
		var z := v.duplicate()
		z.append(v[0])
		o.draw_polyline(z, TUSCHE, 2.6 * dp, true)     # Tuschelinie, Schattenseite kräftig
		o.draw_polyline(z, WAND, 1.0 * dp, true)
	for i: Variant in e.rand.size():
		var a: Vector2 = rand[i]
		var b: Vector2 = rand[(i + 1) % rand.size()]
		if e.ist_ausgang(i) and e.ort != "":
			_gestrichelt(a, b, AUSGANG, 1.4 * dp, 6 * dp)
		elif e.ist_ausgang(i):
			o.draw_line(a, b, Color(AUSGANG, 0.45), 1.0 * dp, true)
		else:
			o.draw_line(a, b, TUSCHE, 4.0 * dp, true)
			o.draw_line(a, b, WAND, 1.6 * dp, true)
	var ziele: Array = r.get("ziele", []) if steht() and (plan.has("hin") or bool(r.get("flucht", false))) else []     # (5a): bei der Flucht wer frei schlägt
	for x: Variant in m_all():
		if not x.standing():
			continue
		var q: Vector2 = _punkt(x)
		var fe: Variant = e.finde(x.id)
		var rad: float = (float(fe.k["r"]) if fe != null else 0.35) * _s
		var c := bild_von(q)
		var farbe := ROT if x.side == "FOES" else (GOLD if x == f else GOLD_MATT)
		o.draw_circle(c, rad, Color(0.03, 0.035, 0.045))
		o.draw_arc(c, rad, 0, TAU, 32, TUSCHE, 4.0 * dp, true)
		var dick := 2.6 if (x == f or x.id in ziele or marke == x.id) else 1.6
		o.draw_arc(c, rad, 0, TAU, 32, farbe, dick * dp, true)
		if fe != null:     # Blick: eine kurze Spitze am Rand des Kreises
			var u := (bild_von(q + Vector2.from_angle(fe.blick)) - c).normalized()
			o.draw_colored_polygon(PackedVector2Array([c + u * (rad + 7 * dp), c + u * rad + u.orthogonal() * 4 * dp, c + u * rad - u.orthogonal() * 4 * dp]), farbe)
		var nm: String = x.name(ui.lang)
		var fs: int = ui.sp(11)
		var w: float = ui.font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		o.draw_string_outline(ui.font, c + Vector2(-w * 0.5, rad + fs + 2 * dp), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(4 * dp), TUSCHE)
		o.draw_string(ui.font, c + Vector2(-w * 0.5, rad + fs + 2 * dp), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, farbe)


func m_all() -> Array:
	return _m().all


func _punkt(x: Variant) -> Vector2:
	var p: Variant = _m().arena_punkte.get(x.id, null)
	return p if p != null else load("res://regeln/arena.gd").punkt(_m(), x)


## Reichweite (Auftrag Handy: „Reichweite anzeigen“): Punkte des Rasters, die der Held mit seinen freien Feldern (hell) oder mit
## Kerben (matt) erreicht; Abstand auf dem Raster um Hindernisse und Figuren, nur Anzeige (die Kosten am Geist rechnet kerbe.gd)
func _reichweite(f: Variant, e: Variant) -> void:
	var key := "%s:%d" % [f.id, int(_m().gk.runde)]
	if not _reich.has(key):
		_reich = {key: _reich_rechnen(f, e)}
	var o: CanvasItem = ui.overlay
	var dp: float = ui.dp
	var frei := int(f.gl.get("frei", 0))
	for z: Array in _reich[key]:
		var c := bild_von(z[0])
		if int(z[1]) <= frei:
			o.draw_circle(c, 1.6 * dp, Color(GOLD, 0.42))
		else:
			o.draw_circle(c, 1.2 * dp, Color(GOLD_MATT, 0.28))


func _reich_rechnen(f: Variant, e: Variant) -> Array:
	var fe: Variant = e.finde(f.id)
	if fe == null:
		return []
	var feld_m := float(load("res://regeln/arena.gd").w()["kerbe_weg_schritte"]) * float(Ebene.W()["schritt_m"])
	var max_felder := int(f.gl.get("frei", 0)) + int(f.gl.kerben) / maxi(1, Kerbe._i("schritt"))
	var grenze := feld_m * max_felder
	var sperren: Array = e.sperren(fe)
	var r0: float = e.breite(fe)
	var start: Vector2 = fe.p
	var dist := {Vector2i.ZERO: 0.0}
	var offen := [Vector2i.ZERO]
	var aus := []
	var nachbarn := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
	while not offen.is_empty():
		var best := 0
		for i in offen.size():
			if dist[offen[i]] < dist[offen[best]]:
				best = i
		var z: Vector2i = offen[best]
		offen.remove_at(best)
		var p := start + Vector2(z) * RASTER_M
		for n: Vector2i in nachbarn:
			var zn: Vector2i = z + n
			var dn: float = dist[z] + Vector2(n).length() * RASTER_M
			if dn > grenze or (dist.has(zn) and dist[zn] <= dn):
				continue
			var q := start + Vector2(zn) * RASTER_M
			if not Geometry2D.is_point_in_polygon(q, e.rand) or not load("res://regeln/weg.gd").frei(p, q, r0, sperren, e.waende(false), true, true):
				continue
			dist[zn] = dn
			offen.append(zn)
	for z: Vector2i in dist:
		if z != Vector2i.ZERO:
			aus.append([start + Vector2(z) * RASTER_M, ceili(dist[z] / feld_m - 0.001)])
	return aus


func _gestrichelt(a: Vector2, b: Vector2, c: Color, w: float, stueck: float) -> void:
	var l := a.distance_to(b)
	var n := maxi(1, int(l / stueck))
	for i in range(0, n, 2):
		ui.overlay.draw_line(a.lerp(b, float(i) / n), a.lerp(b, minf(1.0, float(i + 1) / n)), c, w, true)


## Geisterfigur, Weg und Kosten (Kerben wie am Fuß: geschlagen = Weg und Lösen, hell umrissen = Tun, mit Zeichen = Haltung)
func _geist(f: Variant) -> void:
	var o: CanvasItem = ui.overlay
	var dp: float = ui.dp
	var k: Variant = ui.kampfort
	var anker := Vector2.INF
	var ziel_fig: Variant = k.figures.get(marke) if marke != "" and k.figures.has(marke) else null
	if ziel_fig != null:     # das Ziel des Tipps markiert: roter Ring am Boden, Beine und Körper davor verdecken ihn wie beim Zugring (Chef 28.12.); in der Draufsicht der dicke Ring am Kreis
		if not karte:
			var rr: float = 0.75 if load("res://kampf/figur.gd").vier(ziel_fig.fighter) else 0.55
			ui._ground_ring(ziel_fig.position, rr, Color(ROT, 0.95), 4.5 * dp, Color(ROT, 0.12))
		else:
			o.draw_arc(bild_von(_punkt(ziel_fig.fighter)), 22 * dp, 0, TAU, 40, Color(ROT, 0.9), 2.2 * dp, true)
	var weg_pfad: PackedVector2Array = r.get("pfad", PackedVector2Array())
	if plan.get("hin") is Vector2 or weg_pfad.size() >= 2:
		var pfad: PackedVector2Array = weg_pfad
		var pts := PackedVector2Array()
		for q in pfad:
			pts.append(bild_von(q))
		for i in range(1, pts.size()):
			o.draw_line(pts[i - 1], pts[i], TUSCHE, 4.0 * dp, true)
			_gestrichelt(pts[i - 1], pts[i], Color(GOLD, 0.9), 2.0 * dp, 7 * dp)
		# 322.6: reicht der Weg nicht bis zum Platz, steht der Geist, wo er hinkommt (kerbe.gd rechnung „gekuerzt“)
		var hin: Vector2 = plan["hin"] if plan.get("hin") is Vector2 and not bool(r.get("gekuerzt", false)) else pfad[pfad.size() - 1]
		var c := bild_von(hin)
		var rad: float
		if karte:
			var fe: Variant = _m()._ebene().finde(f.id)
			rad = (float(fe.k["r"]) if fe != null else 0.35) * _s
			o.draw_circle(c, rad, Color(GOLD, 0.16))
			o.draw_arc(c, rad, 0, TAU, 32, Color(GOLD, 0.85), 2.0 * dp, true)
		else:
			var fig: Variant = k.figures.get(f.id)
			rad = 0.55
			var w: Vector3 = k.ebene_welt(hin)
			ui._ground_ring(Vector3(w.x, fig.position.y if fig != null else w.y, w.z), rad, Color(GOLD, 0.85), 2.4 * dp, Color(GOLD, 0.14))
			if fig != null:     # die Geisterfigur: durchscheinender Umriss eines Menschen in Heldengröße, Tuschelinie (Sokrates 13.12., 23:12)
				var h: float = ui._tall(fig)
				var umriss := PackedVector2Array()
				for q: Vector2 in UMRISS:
					umriss.append(c + Vector2(q.x, -q.y) * h)
				o.draw_colored_polygon(umriss, Color(GOLD, 0.14))
				var z := umriss.duplicate()
				z.append(umriss[0])
				o.draw_polyline(z, Color(TUSCHE, 0.75), 3.2 * dp, true)
				o.draw_polyline(z, Color(GOLD, 0.8), 1.3 * dp, true)
			rad = 24 * dp
		if karte:     # in der Draufsicht unter dem Geist, damit es das Ziel nicht verdeckt
			_kosten(f, c + Vector2(0, rad + 8 * dp), true)
			return
		anker = c + Vector2(0, -(ui._tall(k.figures.get(f.id)) if k.figures.get(f.id) != null else 30 * dp) - 10 * dp)
	elif marke != "" and marke != "flucht" and k.figures.has(marke):
		var fig: Variant = k.figures[marke]
		if not karte:     # im Bild unter dem roten Ring des Ziels (322.6: sonst verdeckt das Schild die Markierung); über dem Kopf steht seine Ansage
			var vorn: Vector2 = k.screen_of(fig.position + Vector3(0.0, 0.0, 0.75 if load("res://kampf/figur.gd").vier(fig.fighter) else 0.55))
			_kosten(f, Vector2(ui._foot(fig).x, maxf(ui._foot(fig).y, vorn.y)) + Vector2(0, 8 * dp), true)
			return
		var unter := -INF     # 322.6: in der Draufsicht unter der Fläche, damit das Schild keine Nachbarn und Namen verdeckt
		for q: Vector2 in _m()._ebene().rand if _m()._ebene_an() else PackedVector2Array():
			unter = maxf(unter, bild_von(q).y)
		if unter > -INF:
			_kosten(f, Vector2(bild_von(_punkt(fig.fighter)).x, unter + 8 * dp), true)
			return
		anker = bild_von(_punkt(fig.fighter)) - Vector2(0, 26 * dp)
	else:
		var fig: Variant = k.figures.get(f.id)
		if fig != null:
			anker = (bild_von(_punkt(f)) - Vector2(0, 26 * dp)) if karte else k.screen_of(fig.head()) - Vector2(0, 14 * dp)
	if anker != Vector2.INF:
		_kosten(f, anker)


## das Kostenschild über dem Geist: je Kerbe des Zugs ein Platz wie am Kerbholz; reicht es nicht, ist das Schild matt mit
## „reicht nicht“; Flucht: Chance in Prozent und das Zeichen des Nachsetzens; Sackgasse: „nur per Durchbruch“
func _kosten(f: Variant, anker: Vector2, unten := false) -> void:
	var o: CanvasItem = ui.overlay
	var dp: float = ui.dp
	# Chef 15.12., 09:45 („1 Nur unten“): die Kerben des Zugs stehen nur unten im Kerbholz; das Schild am Ziel zeigt nur noch, was
	# dort zählt (Name, Chance mit Deckung, „reicht nicht“, Durchbruch)
	var marken: Array = []
	var zeilen: Array = []
	if String(plan.get("name", "")) != "":
		zeilen.append([String(plan["name"]), GOLD])
	if bool(r.get("flucht", false)) or bool(r.get("durchbruch", false)):     # (5a) auch beim Befreien
		zeilen.append(["%d %%" % int(r.get("chance", 0)), GOLD])
	else:     # (7) Teil A (Chef 15.12., 07:23/07:24): Trefferchance mit Deckung; senkt Deckung sie, steht ihr Zeichen daneben
		var je: Array = r.get("aussicht", [])     # Bello 28.12.: bei jedem Angriff; trifft er mehrere, je Ziel eine Zeile mit Namen
		for a: Dictionary in je:
			var wer: String = _m().by_id(a["id"]).name(_m().lang) + "  " if je.size() > 1 else ""
			zeilen.append([wer + prozente(a["chancen"]), GOLD, bool(a["deckung"])])
	if not ui.dice_on and not karte:     # freier Schirm: am Ziel nur, warum es nicht geht
		zeilen.clear()
	if not reicht():
		zeilen.append([kb.text("vorschau.reicht_nicht"), GOLD_MATT])
	if (ui.dice_on or karte) and (bool(r.get("sackgasse", false)) or bool(r.get("durchbruch", false))):     # (5a) auch beim Befreien durch Feinde
		zeilen.append([kb.text("vorschau.durchbruch"), GOLD])
	zeilen = zeilen.filter(func(z: Array) -> bool: return String(z[0]) != "")
	var fs: int = ui.sp(12)
	var breit := maxf(marken.size() * 16.0 * dp, 40 * dp)
	for z: Array in zeilen:
		breit = maxf(breit, ui.font.get_string_size(String(z[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + (fs * 1.5 if z.size() > 2 and z[2] else 0.0))
	var luft := 14.0 * dp if r.has("aussicht") and not zeilen.is_empty() else 0.0     # Chef 15.12., 09:05: die Chance klar unter den Kerben, nicht hinein
	if zeilen.is_empty():
		kosten_rect = Rect2()
		return
	var kopf := 4.0 * dp     # ohne Kerben-Reihe oben
	luft = 0.0
	var hoch := kopf + luft + zeilen.size() * fs * 1.25
	var box := Rect2(anker - Vector2(breit * 0.5 + 8 * dp, 0.0 if unten else hoch), Vector2(breit + 16 * dp, hoch))
	var vr: Rect2 = o.get_viewport_rect()
	box.position.x = clampf(box.position.x, 4 * dp, vr.size.x - box.size.x - 4 * dp)
	var unten_frei: float = vr.size.y - float(ui.panel_height()) - 4 * dp     # 322.6 (Prüfer): nie unter den Kasten oder die Schalter
	if ui.karte_rect.has_area() and box.end.x > ui.karte_rect.position.x - 4 * dp:
		unten_frei = minf(unten_frei, ui.karte_rect.position.y - 4 * dp)
	box.position.y = maxf(minf(box.position.y, unten_frei - box.size.y), ui.oben_frei())
	if not karte:     # die Draufsicht liegt über Ansagen und Balken
		var feld := Rect2(4 * dp, ui.oben_frei(), vr.size.x - 8 * dp, vr.size.y - float(ui.panel_height()) - 4 * dp - ui.oben_frei())
		var sperren := belegt()
		var nah: Vector2 = _freier_platz(box, feld, sperren)
		var ohne_figur: Vector2 = _freier_platz(box, feld, sperren + _figuren())     # auch keine Figur verdeckt, wenn das höchstens eine Schildbreite weiter weg ist
		if ohne_figur != Vector2.INF and ohne_figur.distance_to(box.position) <= nah.distance_to(box.position) + box.size.x:
			box.position = ohne_figur
		elif nah != Vector2.INF:     # alles belegt: der eigene Platz bleibt
			box.position = nah
	kosten_rect = box
	o.draw_rect(box, Color(0, 0, 0, 0.8))
	o.draw_rect(box, Color(GOLD if reicht() else GOLD_MATT, 0.75), false, 1.2 * dp)
	var x0 := box.get_center().x - (marken.size() - 1) * 8.0 * dp
	for i in marken.size():
		var e: Array = marken[i]
		kb._kerbe_zeichnen(o, dp, [Vector2(x0 + i * 16 * dp, box.position.y + 9 * dp), e[0], e[1], false, -1.0, e[0] == Kerbe.M_TIEF, -1.0, -1.0])
	var y := box.position.y + kopf + luft
	if luft > 0.0:
		o.draw_line(Vector2(box.position.x + 6 * dp, y - 4 * dp), Vector2(box.end.x - 6 * dp, y - 4 * dp), Color(GOLD, 0.45), 1.0 * dp)
	for z: Array in zeilen:
		var w: float = ui.font.get_string_size(String(z[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var zeichen: bool = z.size() > 2 and z[2]
		var x := box.get_center().x - (w + (fs * 1.5 if zeichen else 0.0)) * 0.5
		y += fs * 1.25
		o.draw_string(ui.font, Vector2(x, y - fs * 0.3), String(z[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, z[1])
		if zeichen:
			_deckung_zeichen(Vector2(x + w + fs * 0.95, y - fs * 0.3), fs * 0.55, z[1])


## was das Kostenschild nicht verdecken darf: Ansagen, Lebensbalken, Zeichen und Namen der Figuren, Urteil und Schalter
func belegt() -> Array:
	var dp: float = ui.dp
	var aus: Array = ui.sign_rects + ui.urteil_rects() + ui.name_rects.values()
	for id: Variant in ui.balken_of:
		aus.append(Rect2(ui.balken_of[id], Vector2(44 * dp, 4 * dp)))     # Maße wie kampf_ui.gd _draw_overlay
	for z: Array in ui.status_rects:
		aus.append(z[0])
	aus.append_array([ui.karte_rect, ui.tempo_rect, ui.dice_rect, ui.hilfe_rect, ui.win_rect, ui.lose_rect])
	return aus.filter(func(q: Rect2) -> bool: return q.has_area())


## die stehenden Figuren am Schirm, Maße wie kampf_ui.gd _status_clash
func _figuren() -> Array:
	var k: Variant = ui.kampfort
	var aus := []
	for id: Variant in k.figures:
		var fig: Variant = k.figures[id]
		if fig.visible and k.shown.hp.get(id, fig.fighter.hp) > 0:
			var fuss: Vector2 = ui._foot(fig)
			var hoch: float = ui._tall(fig)
			var halb: float = hoch * (0.8 if load("res://kampf/figur.gd").vier(fig.fighter) else 0.45)
			aus.append(Rect2(fuss.x - halb, fuss.y - hoch, halb * 2.0, hoch))
	return aus


## der Platz für [box] in [feld], frei von [belegtes] und dem eigenen am nächsten (Bello 28.12.: Schild und Ansage lagen übereinander):
## er stößt an etwas Belegtes; Vector2.INF, wenn alles belegt ist
func _freier_platz(box: Rect2, feld: Rect2, belegtes: Array) -> Vector2:
	var luft: float = 3.0 * ui.dp
	var sperren: Array = belegtes.map(func(q: Rect2) -> Rect2: return q.grow(luft))
	var frei := func(p: Vector2) -> bool: return not sperren.any(func(q: Rect2) -> bool: return q.intersects(Rect2(p, box.size)))
	if frei.call(box.position):
		return box.position
	var xs: Array = [box.position.x]
	var ys: Array = [box.position.y]
	for q: Rect2 in sperren:
		xs.append_array([q.position.x - box.size.x, q.end.x])
		ys.append_array([q.position.y - box.size.y, q.end.y])
	var bester := Vector2.INF
	var weit := INF
	for x: float in xs:
		for y: float in ys:
			var p := Vector2(x, y)
			var d := p.distance_squared_to(box.position)
			if d < weit and x >= feld.position.x and y >= feld.position.y and x + box.size.x <= feld.end.x + 0.5 and y + box.size.y <= feld.end.y + 0.5 and frei.call(p):
				bester = p
				weit = d
	return bester


## das Deckungszeichen (Chef 15.12., 09:28 „ich wähle Nummer 3, die Mauer“): ein Mauerstück, drei Lagen Steine im Verband, Fuß bei
## [c], halbe Breite [r]
func _deckung_zeichen(c: Vector2, r: float, col: Color) -> void:
	var o: CanvasItem = ui.overlay
	var m0 := c + Vector2(-r * 1.1, -r * 1.35)
	var gr := Vector2(r * 2.2, r * 1.35)
	o.draw_rect(Rect2(m0, gr).grow(1.2 * ui.dp), TUSCHE)
	o.draw_rect(Rect2(m0, gr), col)
	for i: int in [1, 2]:
		o.draw_line(m0 + Vector2(0, gr.y * i / 3.0), m0 + Vector2(gr.x, gr.y * i / 3.0), TUSCHE, 1.2 * ui.dp)
	for fuge: Array in [[0, 0.5], [1, 0.25], [1, 0.75], [2, 0.5]]:
		var fx: float = m0.x + gr.x * float(fuge[1])
		o.draw_line(Vector2(fx, m0.y + gr.y * int(fuge[0]) / 3.0), Vector2(fx, m0.y + gr.y * (int(fuge[0]) + 1) / 3.0), TUSCHE, 1.2 * ui.dp)


## die Kerben des Zugs nach der Rechnung: [[Art, Zeichen], …] (Lösen und Weg geschlagen, freie Felder hohl, Tun, Vertiefen, Haltung)
func marken_plan(f: Variant) -> Array:
	var aus := []
	if r.is_empty():
		return aus
	var n := int(f.gl.kerben)
	if bool(r.get("flucht", false)):
		for i in n:
			aus.append([Kerbe.M_GESCHLAGEN, ""])
		return aus
	if bool(r.get("weiter", false)):     # vorweg (Trank, Tausch, Waffe): der Rest bleibt frei, der Zug geht weiter
		for i in n:
			aus.append([Kerbe.M_GESCHLAGEN if i < int(r.get("vorweg", 0)) else Kerbe.M_FREI, ""])
		return aus
	for i in int(r.get("loesen", 0)) + int(r.get("weg_kerben", 0)):
		aus.append([Kerbe.M_GESCHLAGEN, ""])
	for i in int(r.get("tun", 0)):
		aus.append([Kerbe.M_TUN, ""])
	for i in int(r.get("vertiefen", 0)):
		aus.append([Kerbe.M_TIEF, ""])
	for i in int(r.get("halt", 0)):
		aus.append([Kerbe.M_HALT, String(r.get("haltung", ""))])
	while aus.size() > n:
		aus.pop_back()
	return aus


## Knopf ✗ „Vorschau weg“: oben rechts in der Szene, mit Abstand zum Bestätigen-Knopf unten
func _knopf_weg(sr: Rect2) -> void:
	var o: CanvasItem = ui.overlay
	var dp: float = ui.dp
	var c := Vector2(sr.end.x - 30 * dp, maxf(sr.position.y, ui.oben_frei()) + 30 * dp)
	o.draw_circle(c, 18 * dp, Color(0, 0, 0, 0.78))
	o.draw_arc(c, 18 * dp, 0, TAU, 40, GOLD_MATT, 1.4 * dp, true)
	var d := 6.5 * dp
	o.draw_line(c + Vector2(-d, -d), c + Vector2(d, d), GOLD, 2.0 * dp, true)
	o.draw_line(c + Vector2(-d, d), c + Vector2(d, -d), GOLD, 2.0 * dp, true)
	weg_rect = Rect2(c - Vector2(24, 24) * dp, Vector2(48, 48) * dp)
