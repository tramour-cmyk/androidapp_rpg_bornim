extends RefCounted
## 348.7, Rest aus 249: Zauber und Pfeile im Kampfort wie im alten MARS (BattleFx.kt, BattleFxLayer und drawFx). 348.7a (Chef
## 27.10., 09:38): die Bahnen laufen im Raum, gemalt wird als Tafel in der Tiefe des Bahnpunkts (ci = tafel.gd), so verdecken
## Figuren, was hinter ihnen fliegt; Maße weiter in Bildpunkten. Nur, was MARS wirft: Funkenpfeil, Arkanpfeil, Glutstrahlen, Glutkugel, Gleißstrahl,
## Heilung, Beistand, Flammenfächer und der Pfeil. Maß wie alt: u = Höhe des Getroffenen / 40 (ein Wolf steht rund 40 Einheiten hoch).

const WurfmesserFx = preload("res://kampf/wurfmesser_fx.gd")
## Was fliegt, geht beim Fehlschlag am Ziel vorbei (BattleFx.kt FLYING)
const FLYING := ["ARROW", "THROWING_KNIFE", "FIRE_BOLT", "MISSILES", "RAYS", "FIREBALL", "SACRED_FLAME", "WEB", "BOMB_FIRE", "BOMB_HOLY", "BOMB_SMOKE"]
## 935 (Chef 11.11., 20:34: „kein Wurf … Keine Parabel, die geworfen wurde“): Brandflasche und
## Weihwasser fliegen wie alt (BattleFx.kt flask) als Flasche, die sich überschlägt, im hohen Bogen und zerschellen am Ziel;
## Scheitel bei FLASK_RISE der Weite über der Geraden (bei 6 m etwa 2 m), Flug die erste Hälfte der Dauer (BattleScreen flight 0,5)
const FLASK_RISE := 0.32
const FLASK_FLUG := 0.5
const BOMBS := ["BOMB_FIRE", "BOMB_HOLY", "BOMB_SMOKE"]
## 1222 (Chef 13.11., 20:39, t284.4b: Rauchbündel „ohne sichtbare Wirkung“): Morwens Rauchbündel fliegt wie die Flasche im Bogen
## (ein Kräuterbündel, verschnürt, das sich überschlägt und einen Faden Rauch hinter sich herzieht), landet wie alt (BattleFx.kt
## smokeBundle) vor Kroggs Füßen, und graugrüner Rauch quillt ihm bis über die Augen; anders als alt hängt er dort, bis sein erster
## Schlag ins Leere geht (Zeile [1232.rauch.krogg]), statt nach 1,8 s verweht zu sein
const SMOKE_FLUG_MS := 375.0     # Flug wie die Flasche (750 × 0,5)
const SMOKE_MS := 5600.0     # hängt, bis Kroggs erster Schlag kommt (Film am Rechner: Zeile nach etwa 4 s)
const SMOKE_HELL := Color("b4b89e")     # graugrün wie alt (BattleFx.kt smokeBundle)
const SMOKE_GRAU := Color("858a78")
const LEINEN := Color("5e6a3a")          # Kräuterbündel, olivgrün wie alt
const LEINEN_DUNKEL := Color("8a6a3a")   # Schnur
const GLASS := Color("dde6ea")
const STEAM := Color("e8ecee")
## 494 Netz der Riesenspinne (MarsTips.kt: „Das Netz fliegt langsam“): grauweiße Fäden, matt (Gold bleibt einziger Glanz)
const WEB_SILK := Color("d8d4c8")

const WHITE := Color(1, 1, 1)
const STEEL := Color("cfe4ff")
const FIRE := Color("ff9a2e")
const FIRE_HOT := Color("ffe27a")
const FIRE_DARK := Color("d83a1a")
const HOLY := Color("fff2a8")
const SMOKE := Color("2e2a28")
const HEAL_LIGHT := Color("ffe2a0")
const GOLD_LIGHT := Color("ffe6a8")
## Helfer Runde 2 (Gleißstrahl: weiße Splitter „wie Eis“): heiliges Licht warmweiß statt reinweiß
const WARM_WHITE := Color("fff4d6")
const DUST := Color("8a7458")
const HOLY_FIRE := Color("ffc24a")
const HOLY_GOLD := Color("ffdd7a")
const NONE := Color(0, 0, 0, 0)

## Chef 21.10., 14:46: wie hoch ein Pfeil im Flug steigt, im Verhältnis zur Weite
const ARROW_RISE := 0.12

var ci     # tafel.gd
var rnd := RandomNumberGenerator.new()
## Der Effekt schlägt in den Boden statt ins Ziel (Fehlschuss, draw_fx exact)
var on_floor := false
## 348.7a: Raum je Effekt (kampf_ui.gd setzt es): Kamera; Tiefe (m vor der Kamera) von Start, Bahnende, Einschlag und
## Fehlschuss am Boden; Meter je Bildpunkt am Ziel (Bögen in Bildpunkten wie alt). 348.7b (Chef 27.10., 19:36 „D“): die Bahn
## läuft gerade von Hand oder Stabspitze aufs Ziel, auch über Köpfe und Ansagen hinweg; nur das Magische Geschoss fächert in
## Bögen auf wie alt, der Pfeil steigt leicht
static var cam: Camera3D
static var d_from := 10.0
static var d_to := 10.0
static var d_hit := 10.0
static var d_miss := 10.0
static var m_px := 0.01
## 935: Höhe der fliegenden Flasche (m) im letzten Bild; FLASK_HOEHE_U: vom Korken (-13,5) bis zum Bauch (9,5) in Einheiten u
static var flasche_m := 0.0
const FLASK_HOEHE_U := 23.0
const FLASK_M := 0.22     # 935: Höhe der Flasche (m), wie ein Krug in der Hand des Helden
## Fehlschuss: Bodenpunkt am Schirm, den kampf_ui.gd frei von Figuren wählt (INF: wie bisher neben dem Ziel)
static var miss_at := Vector2.INF
## 601.1: das Ziel am Schirm ist die Stelle am Rumpf (kampf_ui._aim_point mit Gerüst): Geschosse treffen genau dort, ohne Streuung
static var ziel_genau := false
## 348.7a Runde 3, Probe BAHN_PRUEF: jeder Bahnpunkt im Raum (kampf_ui.gd prüft, ob er in einer Figur steckt oder hinter ihr liegt)
static var bahn: Array = []
static var pruef := OS.get_environment("BAHN_PRUEF") != ""


## Wie lange ein Effekt spielt (BattleFx.kt baseFxDuration), in ms
static func duration(kind: String) -> float:
	match kind:
		"FIREBALL", "SACRED_FLAME", "BURNING_HANDS":
			return 900.0
		"MISSILES", "FIRE_BOLT", "ARROW", "HEAL", "BLESS", "BOMB_FIRE", "BOMB_HOLY":     # 935: wie alt 750
			return 750.0
		"THROWING_KNIFE":
			return WurfmesserFx.flug_dauer_ms()
		"WEB":     # 494: langsamer als der Pfeil, bleibt kurz am Ziel kleben
			return 1100.0
		"BOMB_SMOKE":     # 1222: die Wolke bleibt hängen
			return SMOKE_MS
	return 520.0


## Wann er am Ziel ankommt (fxArrives), in ms ab dem Loslassen
static func arrives(kind: String) -> float:
	var share := 0.3
	match kind:
		"ARROW":
			share = 0.6
		"THROWING_KNIFE":
			share = 1.0
		"WEB":
			share = 0.55
		"BOMB_FIRE", "BOMB_HOLY":
			share = FLASK_FLUG
		"BOMB_SMOKE":
			share = SMOKE_FLUG_MS / SMOKE_MS
		"FIREBALL", "FIRE_BOLT", "MISSILES":
			share = 0.42
		"RAYS", "BURNING_HANDS":
			share = 0.22
	return duration(kind) * share


func _rf() -> float:
	return rnd.randf()


static func _a(c: Color, a: float) -> Color:
	return Color(c, clampf(a, 0.0, 1.0))


## Bahnpunkt bei t im Raum: von a (Tiefe d_from) nach b (d_to), um bend Bildpunkte quer zur Bahn am Schirm gebogen und, für
## den Pfeil, um rise der Weite gestiegen; setzt die Tiefe des Pinsels auf diesen Punkt
func _arc(a: Vector2, b: Vector2, t: float, bend: float, rise := 0.0, level := false) -> Vector2:
	var a3: Vector3 = ci.world_at(a, d_from)
	var b3: Vector3 = ci.world_at(b, d_to)
	var d := b - a
	var ln := maxf(d.length(), 1.0)
	var across := cam.global_transform.basis * Vector3(-d.y / ln, d.x / ln * -1.0, 0.0)
	var flat := Vector3(b3.x - a3.x, 0.0, b3.z - a3.z)
	if level and flat.length() > 0.01:     # 348.7b: waagerecht quer zur Bahn, so fächern die Geschosse um den Vordermann herum
		across = Vector3(-flat.z, 0.0, flat.x).normalized()
	var up := 4.0 * a3.distance_to(b3) * rise * t * (1.0 - t)
	var q := a3.lerp(b3, t) + across * sin(t * PI) * bend * m_px + Vector3.UP * up
	ci.depth = -(cam.global_transform.affine_inverse() * q).z
	if pruef:
		bahn.append(q)
	return cam.unproject_position(q)


## Einschlag: der Pinsel malt in der Tiefe vor dem Getroffenen (oder am Boden des Fehlschusses)
func _at_hit() -> void:
	ci.depth = d_hit


static func _fade(p: float) -> float:
	return p / 0.15 if p < 0.15 else ((1.0 - p) / 0.4 if p > 0.6 else 1.0)


func _square(c: Color, at: Vector2, s: float, alpha := 1.0) -> void:
	if alpha <= 0.0:
		return
	# Funken rund mit Schein (Helfer Lauf 126: „Pixelquadrate“)
	ci.draw_circle(at, s, _a(c, c.a * alpha * 0.25))
	ci.draw_circle(at, s * 0.45, _a(c, c.a * alpha))


## Weicher Kreis (radialGradient): Farben von der Mitte nach außen, gleich verteilt; sy staucht ihn zur Ellipse
func _glow(at: Vector2, r: float, cols: Array, sy := 1.0) -> void:
	if r <= 0.5:
		return
	if cols.size() == 2 and (cols[1] as Color).a <= 0.003:     # eine Tafel, den Verlauf rechnet tafel.gdshader
		ci.soft_disc(at, r, cols[0], sy)
		return
	var first: Color = cols[0]
	if cols.size() == 3 and (cols[2] as Color).a <= 0.003 and first.a > 0.003 and (cols[1] as Color).is_equal_approx(Color(first, (cols[1] as Color).a)):
		ci.soft_disc(at, r, first, sy, (cols[1] as Color).a / first.a)
		return
	var n := 20 if r > 20.0 else 14
	var rings := cols.size() - 1
	for i in rings:
		var r0 := r * i / rings
		var r1 := r * (i + 1) / rings
		var c0: Color = cols[i]
		var c1: Color = cols[i + 1]
		if c0.a <= 0.003 and c1.a <= 0.003:
			continue
		for k in n:
			var a0 := TAU * k / n
			var a1 := TAU * (k + 1) / n
			var p00 := at + Vector2(cos(a0) * r0, sin(a0) * r0 * sy)
			var p01 := at + Vector2(cos(a1) * r0, sin(a1) * r0 * sy)
			var p10 := at + Vector2(cos(a0) * r1, sin(a0) * r1 * sy)
			var p11 := at + Vector2(cos(a1) * r1, sin(a1) * r1 * sy)
			if i == 0:
				ci.draw_polygon(PackedVector2Array([at, p10, p11]), PackedColorArray([c0, c1, c1]))
			else:
				ci.draw_polygon(PackedVector2Array([p00, p10, p11, p01]), PackedColorArray([c0, c1, c1, c0]))


## Fläche mit senkrechtem Verlauf (verticalGradient): Farben von y0 bis y1 gleich verteilt, je Eckpunkt nach seiner Höhe
func _vgrad(pts: PackedVector2Array, y0: float, y1: float, cols: Array) -> void:
	var cs := PackedColorArray()
	for q in pts:
		var f := clampf((q.y - y0) / maxf(y1 - y0, 0.001), 0.0, 1.0) * (cols.size() - 1)
		var i := mini(int(f), cols.size() - 2)
		cs.append((cols[i] as Color).lerp(cols[i + 1], f - i))
	ci.draw_polygon(pts, cs)


## Eine Flammenzunge auf base, h hoch, um lean geneigt: weich am Grund, hell im Leib (tongue)
func _tongue(base: Vector2, h: float, w: float, lean: float, c: Color, a: float, cols := []) -> void:
	if h <= 0.5 or a <= 0.01:
		return
	var pts := PackedVector2Array()
	var l0 := Vector2(base.x - w / 2, base.y)
	var lc := Vector2(base.x - w * 0.6, base.y - h * 0.45)
	var tip := Vector2(base.x + lean, base.y - h)
	var rc := Vector2(base.x + w * 0.6, base.y - h * 0.45)
	var r0 := Vector2(base.x + w / 2, base.y)
	for i in 7:
		var t := i / 6.0
		pts.append(l0.lerp(lc, t).lerp(lc.lerp(tip, t), t))
	for i in range(1, 7):
		var t := i / 6.0
		pts.append(tip.lerp(rc, t).lerp(rc.lerp(r0, t), t))
	# am Grund weich auslaufen (Helfer Lauf 126: harte waagrechte Unterkante wie eine abgeschnittene Karte)
	var cs: Array = cols if not cols.is_empty() else [_a(c, 0.0), _a(c, a), _a(c, a * 0.5)]
	cs = cs + [_a(cs[cs.size() - 1], 0.0)]
	_vgrad(pts, base.y - h, base.y, cs)


func _smoke(at: Vector2, t: float, u: float, n: int, rise: float, a: float) -> void:
	if t <= 0.0 or t >= 1.0:
		return
	for i in n:
		var d := _rf()
		var side := (_rf() - 0.5) * 16 * u
		var c := Vector2(at.x + side + sin(t * 4.0 + i) * 3 * u, at.y - rise * u * t * (0.5 + d))
		_glow(c, (4 + 7 * t + 3 * d) * u, [_a(SMOKE, a * (1 - t)), _a(SMOKE, 0.0)])


func _clinging_fire(at: Vector2, t: float, u: float, size := 1.0) -> void:
	if t <= 0.0 or t >= 1.0:
		return
	var f := t / 0.15 if t < 0.15 else (1 - t) / 0.85
	_glow(at, 26 * u * size, [_a(FIRE, 0.4 * f), _a(FIRE_DARK, 0.14 * f), NONE])
	# Zungen leben (Helfer Runde 2: Flammen am Wolf „wie Aufkleber“, standen still auf festem Platz): jede wächst, steigt,
	# löst sich und vergeht, dann wächst an anderer Stelle eine neue; durchscheinend, so liegt der Körper darunter
	for i in 8:
		var off := _rf()
		var rate := 2.4 + _rf() * 1.8
		var cyc := t * rate + off
		var ph := fmod(cyc, 1.0)
		var r := RandomNumberGenerator.new()
		r.seed = int(cyc) * 7919 + i * 131 + rnd.seed
		# eng am Körper (Prüfer Runde 3: Zungen schwebten frei über dem Wolf)
		var bx := at.x + (r.randf() - 0.5) * 14 * u * size + sin(ph * 3.0 + i) * 1.2 * u
		var by := at.y + (r.randf() - 0.3) * 8 * u * size - ph * 4 * u * size
		var life := sin(ph * PI)
		var h := (8 + r.randf() * 12) * u * size * f * life
		# schmal mit der Höhe (Prüfer Runde 3: kleine Zungen lagen als waagrechte Striche)
		if h < 2.5 * u:
			continue
		var w := minf(6 * u * size, h * 0.55)
		var lean := sin(t * 23.0 + i) * 2.5 * u + (r.randf() - 0.5) * 3 * u * ph
		var a := 1.0 - ph * 0.6
		_tongue(Vector2(bx, by), h, w, lean, FIRE_DARK, 0.55 * a)
		_tongue(Vector2(bx, by), h * 0.75, w * 0.66, lean, FIRE, 0.7 * a)
		_tongue(Vector2(bx, by), h * 0.4, w * 0.4, lean * 0.5, FIRE_HOT, 0.8 * a)
	_smoke(Vector2(at.x, at.y - 8 * u), t, u, 4, 40.0, 0.45)
	for i in 6:
		var e := clampf(t * (0.7 + _rf() * 0.6), 0.0, 1.0)
		_square(FIRE_HOT if i % 2 == 0 else FIRE, Vector2(at.x + (_rf() - 0.5) * 26 * u + sin(e * 9.0 + i) * 3 * u, at.y - e * 46 * u), 1.8 * u, (1 - e) * f)


func _burst(at: Vector2, t: float, u: float, cols: Array, n := 10, reach := 18.0, soft := false) -> void:
	if t <= 0.0 or t >= 1.0:
		return
	for i in n:
		var a := _rf() * TAU
		var d := ((0.15 + sqrt(_rf()) * 1.05) if soft else (0.4 + _rf() * 0.8)) * reach * u * t
		var c: Color = cols[i % cols.size()]
		if soft:
			_glow(at + Vector2(cos(a) * d, sin(a) * d), u * (2.2 - 1.2 * t), [_a(c, 0.8 * (1.0 - t)), _a(c, 0.0)])
		else:
			_square(c, at + Vector2(cos(a) * d, sin(a) * d), u * (2.5 - 1.5 * t), 1.0 - t)


## Gleißstrahl: Licht wie eine Flamme fällt von oben auf den Gegner, unten lecken weißgoldene Zungen um die Füße
func _sacred_flame(p: float, x: float, ground: float, u: float) -> void:
	var f := _fade(p)
	var down := minf(p / 0.3, 1.0)
	var front := ground * (1.0 - (1.0 - down) * (1.0 - down))
	var sway := sin(p * 9.0) * 1.5 * u
	if front < 2.0 * u:
		return
	# 348.7a Runde 5 (Prüfer r4: die Säule deckt 70 % des Ziels): äußere Bahnen lichter (0,28 und 0,6); Runde 6 (r5: 74 %):
	# schmaler, der helle Kern nur noch ein Strich
	for col in [[34.0, 20.0, HOLY, 0.14], [16.0, 9.0, HOLY, 0.3], [5.0, 3.0, WARM_WHITE, 0.6]]:
		var wt: float = col[0] * u
		var wl: float = col[1] * u
		var c: Color = col[2]
		var a: float = col[3]
		var pts := PackedVector2Array()
		for i in 7:
			var t := i / 6.0
			pts.append(Vector2(x - wt / 2, 0).lerp(Vector2(x + sway - wl / 2, front), t))
		for i in 7:
			var t := 1.0 - i / 6.0
			pts.append(Vector2(x + wt / 2, 0).lerp(Vector2(x + sway + wl / 2, front), t))
		_vgrad(pts, 0.0, front + 6 * u, [_a(c, 0.0), _a(c, a * 0.5 * f), _a(c, a * f), _a(c, 0.0)])
	if down < 1.0:
		return
	var burn := clampf((p - 0.28) / 0.2, 0.0, 1.0) * f
	_glow(Vector2(x, ground), 40 * u, [_a(HOLY, 0.55 * burn), _a(HOLY, 0.18 * burn), NONE], 0.25)
	for i in 11:
		var bx := x + (i - 5) * 4.2 * u + (_rf() - 0.5) * 3 * u
		var edge := 1.0 - absf(i - 5) / 6.0
		# Runde 6 (Prüfer r5: Zungen bis über den Rücken, 74 % des Ziels bedeckt): niedriger, außen höher als in der Mitte
		var h := (10 + 14 * (1.0 - edge) + _rf() * 8) * u * burn * (0.75 + 0.25 * sin(p * 38.0 + i * 1.9))
		var w := (6 + 4 * edge) * u
		var lean := sin(p * 21.0 + i) * 3 * u + (i - 5) * 0.8 * u
		var b := Vector2(bx, ground + 2 * u)
		# Zungen blassgolden, an der Spitze verglühend, breiter und niedriger (Prüfer Runde 3: cremefarbene Zacken „wie Eiskristalle“;
		# Runde 3c: Orange am Grund „eher Bernstein“, jetzt nur ein Hauch Gold unten)
		_tongue(b, h * 0.8, w * 1.3, lean, HOLY_GOLD, 0.7 * burn, [_a(HOLY_FIRE, 0.0), _a(HOLY_GOLD, 0.65 * burn), _a(HOLY, 0.45 * burn)])
		_tongue(b, h * 0.45, w * 0.8, lean, HOLY, 0.75 * burn, [_a(HOLY, 0.0), _a(HOLY, 0.75 * burn), _a(HOLY, 0.45 * burn)])
	# Glut steigt weich auf, blassgolden (Helfer Runde 2: weiße Splitter „wie Eis“; Prüfer Runde 3: Glut fehlte; 3c: ohne Orange)
	for i in 9:
		var t := clampf((p - 0.3) / 0.7 * (0.6 + _rf() * 0.6) + _rf() * 0.2, 0.0, 1.0)
		var ex := x + (_rf() - 0.5) * 40 * u + sin(t * 8.0 + i) * 3 * u
		var gc: Color = [HOLY_GOLD, HOLY, HOLY_GOLD][i % 3]
		_glow(Vector2(ex, ground - t * 60 * u), 2.6 * u, [_a(gc, 0.9 * (1 - t) * f), _a(gc, 0.0)])


## Feuerpfeil: ein zischender Funke, weißglühend an der Spitze, mit Flammenschweif und dunklem Rauch; zerplatzt am Gegner
func _fire_bolt(p: float, from: Vector2, to: Vector2, u: float) -> void:
	var travel := 0.42
	_rf()     # 348.7b: gerade (der Zufall der alten Biegung bleibt gezogen, so bleiben Funken und Einschlag wie bisher)
	var bend := 0.0
	var t := minf(p / travel, 1.0)
	for k in range(1, 10):
		var tt := t - k * 0.06
		if tt <= 0.0:
			continue
		var age := clampf((p - tt * travel) / 0.5, 0.0, 1.0)
		var c := _arc(from, to, tt, bend) + Vector2(0, -age * 8 * u)
		_glow(c, (5 + 9 * age) * u, [_a(SMOKE, 0.5 * (1 - age)), _a(SMOKE, 0.0)])
	if p < travel:
		var back := _arc(from, to, maxf(t - 0.05, 0.0), bend)
		var head := _arc(from, to, t, bend)
		var dh: float = ci.depth
		var dir := (head - back).normalized() if head.distance_to(back) > 0.01 else Vector2.RIGHT
		for k in range(11, -1, -1):
			var d := k * 3.6 * u
			var wob := sin(p * 60.0 + k * 1.7) * 1.2 * u
			var c := Vector2(head.x - dir.x * d - dir.y * wob, head.y - dir.y * d + dir.x * wob)
			var col := FIRE_HOT if k == 0 else (FIRE if k < 4 else FIRE_DARK)
			ci.draw_circle(c, (8.0 - k * 0.6) * u, _a(col, 1.0 - k * 0.075))
		_glow(head, 24 * u, [_a(FIRE, 0.4), NONE])
		ci.draw_circle(head, 3.2 * u, _a(WHITE, 0.9))
		ci.depth = dh
		for i in 5:
			var st := maxf(t - _rf() * 0.3, 0.0)
			var sp := _arc(from, to, st, bend) + Vector2((_rf() - 0.5) * 8 * u, (t - st) * 30 * u)
			_square(FIRE_HOT, sp, 1.6 * u, 1.0 - (t - st) * 3.0)
	else:
		_at_hit()
		var s := (p - travel) / (1 - travel)
		var flash := clampf(1 - s / 0.3, 0.0, 1.0)
		if flash > 0.0:
			_glow(to, 24 * u, [_a(WHITE, 0.8 * flash), _a(FIRE_HOT, 0.5 * flash), _a(FIRE, 0.2 * flash), NONE])
		_burst(to, s / 0.5, u, [FIRE_HOT, FIRE, FIRE_DARK], 10, 20.0)
		_clinging_fire(to, s, u, 1.35)


## Arkanpfeil: drei schmale Splitter in den Farben aus werte.json fx „arkan“ (K1-139: Gold, Glutorange), jeder auf eigener Bahn, nacheinander
func _force_dart(sd: int, p: float, i: int, from: Vector2, to0: Vector2, u: float) -> void:
	var fa: Array = TrefferFx.eintrag("arkan")["farben"]
	var kern := Color(float(fa[0][0]), float(fa[0][1]), float(fa[0][2]))
	var mitte := Color(float(fa[1][0]), float(fa[1][1]), float(fa[1][2]))
	var r := RandomNumberGenerator.new()
	r.seed = sd + i * 977
	var to := Vector2(to0.x + (r.randf() - 0.5) * 16 * u, to0.y + (r.randf() - 0.5) * 20 * u)
	var delay := i * 0.13
	var travel := 0.42
	var t := clampf((p - delay) / travel, 0.0, 1.0)
	# 348.7b (Chef 27.10., 19:36: „schön auffächern“ wie alt): jeder in eigenem Bogen, 40–90 u zur Seite, abwechselnd
	var bend: float = (1.0 if i % 2 == 0 else -1.0) * (40.0 + r.randf() * 50.0) * u
	if t > 0.0 and t < 1.0:
		var prev := _arc(from, to, maxf(t - 0.22, 0.0), bend, 0.0, true)
		for k in range(1, 9):
			var pt := _arc(from, to, maxf(t - 0.22 + k * 0.0275, 0.0), bend, 0.0, true)
			ci.draw_line(prev, pt, _a(mitte, 0.06 * k), (0.6 + 0.35 * k) * u, true)
			prev = pt
		var back := _arc(from, to, maxf(t - 0.07, 0.0), bend, 0.0, true)
		var head := _arc(from, to, t, bend, 0.0, true)
		_glow(head, 12 * u, [_a(mitte, 0.4), NONE])
		ci.draw_line(back, head, mitte, 3.2 * u, true)
		ci.draw_line(back.lerp(head, 0.4), head, kern, 1.4 * u, true)
	var s := (p - delay - travel) / 0.32
	if s > 0.0 and s < 1.0:
		_at_hit()
		_glow(to, 14 * u, [_a(kern, 0.85 * (1 - s)), _a(mitte, 0.4 * (1 - s)), NONE])
		for k in 6:
			var a := k * PI / 3 + r.randf() * 0.5
			var ln := (6 + 12 * s) * u
			ci.draw_line(to + Vector2(cos(a), sin(a)) * ln * 0.4, to + Vector2(cos(a), sin(a)) * ln, _a(kern, 1 - s), 1.2 * u, true)


## Glutstrahlen: ein Feuerstrahl, flackernd in der eigenen Hitze, außen dunkelrot, im Kern weißgelb; das Ziel glimmt
func _scorching_ray(p: float, from0: Vector2, to: Vector2, u: float) -> void:
	var from := Vector2(from0.x, from0.y + (_rf() - 0.5) * 4 * u)
	var reach := minf(p / 0.22, 1.0)
	var life := 1.0 if p < 0.5 else (1 - p) / 0.5
	var dv := to - from
	var ln := maxf(dv.length(), 1.0)
	var nrm := Vector2(-dv.y / ln, dv.x / ln)
	# im flachen Bogen über die, die am Schirm im Weg stehen (Prüfer Runde 4: Strahl lief durch die Heldin vorn)
	for band in [[11.0, FIRE_DARK, 0.25, 2.5, 0.0], [6.0, FIRE, 0.65, 1.6, 1.3], [2.4, FIRE_HOT, 0.95, 0.8, 2.1], [1.0, Color("ffe8c0"), 0.18, 4.0, 4.0]]:
		var prev := from
		for k in range(1, 15):
			var f := k / 14.0 * reach
			var w: float = sin(f * 19.0 + p * 70.0 + float(band[4])) * float(band[3]) * u * sin(f * PI)
			var pt := _arc(from, to, f, 0.0) + nrm * w
			ci.draw_line(prev, pt, _a(band[1], band[2] * life), band[0] * u * (0.6 + 0.4 * f), true)
			prev = pt
	if reach >= 1.0:
		_at_hit()
		var s := (p - 0.22) / 0.78
		var flash := clampf(1 - s / 0.25, 0.0, 1.0)
		if flash > 0.0:
			_glow(to, 18 * u, [_a(FIRE_HOT, 0.7 * flash), _a(FIRE, 0.25 * flash), NONE])
		_clinging_fire(to, s, u, 0.7)


## Glutkugel: eine wälzende Masse, am Rand dunkel, innen weißglühend; am Ziel ein Blitz, Flammenballen, der Boden brennt
func _fireball(p: float, from: Vector2, to: Vector2, ground: float, u: float) -> void:
	var ohne := OS.get_environment("FB_OHNE")     # Probe: Teile weglassen (spur, blitz, boden, dunkel, funken), Ursachensuche
	var travel := 0.42
	_rf()     # 348.7b: gerade zum Zielpunkt, dort die Explosion
	var bend := 0.0
	var t := minf(p / travel, 1.0)
	for k in range(1, 11):
		var tt := t - k * 0.055
		if tt <= 0.0 or ohne == "spur":
			continue
		var age := clampf((p - tt * travel) / 0.55, 0.0, 1.0)
		var c := _arc(from, to, tt, bend) + Vector2(0, -age * 12 * u)
		_glow(c, (8 + 12 * age) * u, [_a(SMOKE, 0.55 * (1 - age)), _a(SMOKE, 0.0)])
	if p < travel:
		var head := _arc(from, to, t, bend)
		# Runde 6 (Prüfer r5: bei 350 ms deckt der ankommende Ball Wolf 1 zu 83 %): Schein 22 statt 34 u
		_glow(head, 22 * u, [_a(FIRE, 0.45), _a(FIRE_DARK, 0.15), NONE])
		for k in 16:
			var a := _rf() * TAU + p * (8.0 + k)
			var d := (4 + _rf() * 10) * u
			var col := FIRE_DARK if k < 7 else (FIRE if k < 13 else FIRE_HOT)
			_glow(head + Vector2(cos(a), sin(a)) * d, (6.5 + _rf() * 6.0) * u, [col, _a(col, 0.0)])
		_glow(head, 6 * u, [_a(WHITE, 0.85), _a(FIRE_HOT, 0.0)])
		for i in 6:
			var st := maxf(t - _rf() * 0.25, 0.0)
			var sp := _arc(from, to, st, bend) + Vector2((_rf() - 0.5) * 12 * u, (t - st) * 40 * u)
			# weich statt Kern mit Hof (Prüfer Runde 4b: Punktringe „wie Augen“ am fliegenden Ball)
			var sc := FIRE_HOT if i % 2 == 0 else FIRE
			_glow(sp, 1.8 * u, [_a(sc, clampf(1.0 - (t - st) * 3.0, 0.0, 1.0)), _a(sc, 0.0)])
		return
	_at_hit()
	var s := (p - travel) / (1 - travel)
	var flash := clampf(1 - s / 0.18, 0.0, 1.0)
	if flash > 0.0 and ohne != "blitz":
		# Runde 4 (Prüfer r3: Glutkugel überstrahlt Wolf 1): Blitz 52 statt 70 u, der Getroffene bleibt darin sichtbar
		# Runde 7 (Prüfer r6: 350 ms 96 % von Wolf 1 getönt; Weglassprobe: der Blitz, ohne ihn 8 %): 36 u, Kern halb so hell
		_glow(to, 36 * u, [_a(WHITE, 0.35 * flash), _a(FIRE_HOT, 0.3 * flash), _a(FIRE, 0.12 * flash), NONE])
	if ohne != "boden":
		_clinging_fire(Vector2(to.x, ground), s, u, 1.9)
	var ausw := 1.0 - (1.0 - s) * (1.0 - s)
	for k in 30:
		var a := _rf() * TAU
		# Runde 6 (Prüfer r5: die Wolke deckt Wolf 1 bei 500 ms zu 76 %): ein Ring, dicht am Rand, die Mitte bleibt frei
		var d := (26 + sqrt(_rf()) * 30) * u * ausw
		var c := to + Vector2(cos(a) * d, sin(a) * d * 0.75 - s * 18 * u)
		var rad := (9 + _rf() * 9) * u * (0.45 + 0.75 * ausw)
		var heat := clampf(1.0 - s * (1.0 + _rf() * 0.7) + (1.0 - d / (56 * u)) * 0.25, 0.0, 1.0)
		# ohne Rauchballen (Helfer Lauf 126 und Runde 2: zwei dunkle runde Flecken „wie Augen“); Rauch steigt in _smoke darüber auf
		var col := FIRE_HOT if heat > 0.7 else (FIRE if heat > 0.4 else FIRE_DARK)
		# 348.7a Runde 5 (Prüfer r4: die Wolke deckt 60 % von Wolf 1): lichter, der Getroffene bleibt darin erkennbar
		var a0 := (1 - s * 0.7) * (0.75 if heat > 0.15 else 0.3)
		if ohne == "ballen" or (ohne == "dunkel" and col == FIRE_DARK):
			continue
		_glow(c, rad, [_a(col, a0), _a(col, a0 * 0.4), _a(col, 0.0)])
	# kein Rauch und keine dunkelroten Funken (Weglassprobe Runde 4c: der Rauch war der dunkle Doppelfleck „wie Augen“, die
	# Funken die roten Punkte und, alle im gleichen Abstand, der Zielscheiben-Ring); Funken füllen die Fläche
	if ohne != "funken":
		_burst(to, s, u, [FIRE_HOT, FIRE], 16, 50.0, true)


## Flammenfächer (348.7b, Chef 27.10., 19:49): ein Fächer aus Flammen bricht aus den Händen, im Raum ein Kegel zum Ziel, schießt
## in 0,2 s nach vorn, lodert bis BH_FLAME und erlischt von den Händen her; das Ziel brennt nach. Jeder Ballen in der Tiefe seines
## Punkts, so verdecken Figuren davor, was hinter ihnen brennt. Prüfer r1 (kein Kegel zu sehen; gemessen 725 Bildpunkte auf der
## Linie, ein Feuerpfeil 1870): am Ziel 6 m breit verstreut; jetzt am Ziel höchstens 1,2 m breit, mehr und größere Ballen. Probe r2a:
## mit 70 Ballen 14 000 Bildpunkte Feuer, doppelt so viel wie die Explosion der Glutkugel (7 400; nie heller als alt): 50, kleiner
const BH_FLAME := 0.6     # Anteil der Dauer, so lange steht der Kegel (der Wirkende bleibt so lange am Seitenplatz)

func _burning_hands(p: float, from: Vector2, to: Vector2, u: float) -> void:
	var a3: Vector3 = ci.world_at(from, d_from)
	var b3: Vector3 = ci.world_at(to, d_to)
	var ab := b3 - a3
	var reach := ab.length()
	if reach < 0.05:
		return
	var flat := Vector3(ab.x, 0.0, ab.z)
	var side := Vector3(-flat.z, 0.0, flat.x).normalized() if flat.length() > 0.01 else Vector3.RIGHT
	var front := minf(p / 0.22, 1.0)
	# erlischt von den Händen her: bis back ist er aus
	var back := clampf((p - BH_FLAME * 0.6) / (BH_FLAME * 0.4), 0.0, 1.0)
	var half := minf(0.3 * reach, 1.2)
	var inv := cam.global_transform.affine_inverse()
	# Ballen dunkel am Rand, weißgelb nahe den Händen; jeder zieht mit dem Strom vom Wirkenden weg
	for i in 50:
		var lat := (_rf() - 0.5) * 2.0
		var up := (_rf() - 0.5) * 2.0
		var t0 := _rf()
		var t := t0 + fmod(p * (1.4 + _rf()), 0.25)
		# Prüfer r2 (die ersten zwei Bilder flog ein Feuerklumpen, erst dann stand der Kegel): solange er nach vorn schießt, stehen
		# die Ballen an ihrem Platz im Kegel und die Front gibt sie frei; vorher drängten sich alle 50 bis zur Front
		if front < 1.0 and t > front:
			continue
		t = minf(t, 1.0)
		if t <= 0.02 or t < back:
			continue
		var q := a3 + ab * t + side * (lat * half * t) + Vector3.UP * (up * half * 0.45 * t + t * 0.1)
		ci.depth = -(inv * q).z
		var sq: Vector2 = cam.unproject_position(q)
		var edge := absf(lat)
		var col := FIRE_HOT if t < 0.35 and edge < 0.6 else (FIRE if edge < 0.8 else FIRE_DARK)
		var a := (0.75 - 0.3 * edge) * (1.0 - t * 0.3) * clampf((t - back) / 0.15, 0.0, 1.0)
		_glow(sq, (5.0 + 13.0 * t) * u, [_a(col, a), _a(col, a * 0.4), _a(col, 0.0)])
	# Glut an den Händen, solange es aus ihnen brennt
	var hand := 1.0 - clampf(back * 4.0, 0.0, 1.0)
	if hand > 0.0:
		ci.depth = d_from
		_glow(from, 10 * u, [_a(FIRE_HOT, 0.85 * hand), _a(FIRE, 0.3 * hand), NONE])
	for i in 10:
		var e := clampf(p * (0.8 + _rf() * 0.6), 0.0, 1.0)
		var q := a3 + ab * maxf(_rf() * front, back) + side * ((_rf() - 0.5) * half) + Vector3.UP * (e * 0.6)
		ci.depth = -(inv * q).z
		_square(FIRE_HOT if i % 2 == 0 else FIRE, cam.unproject_position(q), 1.6 * u, (1.0 - e) * (1.0 - back))
	if front >= 1.0:
		_at_hit()
		_clinging_fire(to, (p - 0.22) / 0.78, u, 0.9)


## Heilung: warmes Licht sammelt sich im Körper, Funken von ringsum, ein Schein schwillt in der Brust und vergeht. Helfer
## Runde 2 (Heilung ohne erkennbaren Wirkenden): erst leuchtet es am Wirkenden, von dort zieht das Licht zum Ziel; er selbst
## bleibt dem Feind zugewandt (Prüfer Runde 3: „Ausholen“ klappte den Schild heraus, Drehen zeigte den Wölfen den Rücken)
func _mending(p: float, src: Vector2, chest: Vector2, u: float, c: Color, core: Color) -> void:
	var f := _fade(p)
	# am Wirkenden deutlich (Prüfer Runde 3: „leuchtet kaum“), das Licht zieht fast gerade hinüber (zog im weiten Bogen ans Bildende)
	var hand := sin(clampf(p / 0.5, 0.0, 1.0) * PI)
	ci.depth = d_from
	_glow(src, 22 * u, [_a(core, 0.7 * hand), _a(c, 0.3 * hand), NONE])     # Runde 3b: 30 machte das Bild heller als alt
	if src.distance_to(chest) > 8 * u:
		for i in 10:
			var t := clampf((p - 0.05 - i * 0.025) / 0.35, 0.0, 1.0)
			if t <= 0.0 or t >= 1.0:
				continue
			var q := _arc(src, chest, t, (i % 3 - 1) * 4 * u)
			_glow(q, 4.2 * u, [_a(core, 0.9 * sin(t * PI)), _a(c, 0.0)])
	var swell := sin(clampf(p, 0.0, 1.0) * PI)
	_at_hit()
	# Runde 4 (Prüfer r3: Heilung übernebelt Bertram): der hohe Schein reichte 60 u, anderthalb Körperhöhen; jetzt Brust bis Kopf
	_glow(chest, 28 * u, [_a(core, 0.32 * swell), _a(c, 0.18 * swell), NONE])
	_glow(chest, 22 * u, [_a(c, 0.16 * swell), NONE], 40.0 / 22.0)
	for i in 24:
		var a := _rf() * TAU
		var d0 := (12 + _rf() * 10) * u     # Prüfer Runde 3b, 4: Lichtwolke trieb bis an die Wölfe
		var t := clampf((p - _rf() * 0.35) / 0.6, 0.0, 1.0)
		if t <= 0.0 or t >= 1.0:
			continue
		var d := d0 * (1 - t * t)
		_glow(Vector2(chest.x + cos(a) * d * 0.7, chest.y + sin(a) * d - t * 6 * u), 4.6 * u, [_a(core, 0.95 * f), _a(c, 0.0)])


## Segen: weiches goldenes Licht fällt von oben auf den Helden, Staub darin, kurz glüht das Sonnenzeichen an der Brust
func _blessing(p: float, chest: Vector2, ground: float, u: float) -> void:
	var f := _fade(p)
	var down := minf(p / 0.3, 1.0)
	var front := ground * (1.0 - (1.0 - down) * (1.0 - down))
	var x := chest.x
	if front < 2.0 * u:
		return
	# drei Kegel ineinander, so laufen die Ränder weich aus (Helfer Runde 2: harte gerade Kanten, teilte den Wolf)
	for wk in [1.0, 0.72, 0.45]:
		var pts := PackedVector2Array()
		for i in 7:
			pts.append(Vector2(x - 14 * u * wk, 0).lerp(Vector2(x - 32 * u * wk, front), i / 6.0))
		for i in 7:
			pts.append(Vector2(x + 14 * u * wk, 0).lerp(Vector2(x + 32 * u * wk, front), 1.0 - i / 6.0))
		_vgrad(pts, 0.0, front + 8 * u, [_a(GOLD_LIGHT, 0.0), _a(GOLD_LIGHT, 0.06 * f), _a(GOLD_LIGHT, 0.11 * f), _a(GOLD_LIGHT, 0.0)])
	for i in 14:
		var t := fmod(p * (0.7 + _rf() * 0.5) + _rf() * 0.3, 1.0)
		var dx := (_rf() - 0.5) * 44 * u + sin(t * 6.0 + i) * 3 * u
		_square(GOLD_LIGHT, Vector2(x + dx * (0.5 + 0.5 * t), front * (0.2 + 0.8 * t)), 1.6 * u, f * 0.8 * sin(t * PI))
	var zeichen := clampf((p - 0.3) / 0.25, 0.0, 1.0) * (1.0 - clampf((p - 0.65) / 0.35, 0.0, 1.0))
	# nur ein Schein in der Brust (Helfer Runde 2: das gezeichnete Sonnenzeichen wirkte wie ein Bedien-Symbol)
	if zeichen > 0.0:
		var c := Vector2(x, chest.y + 4 * u)
		_glow(c, 10 * u, [_a(GOLD_LIGHT, 0.55 * zeichen), NONE])     # klein (Prüfer Runde 3: 18 als Schleier über der Figur)
	# am Ziel (Prüfer Runde 3b: „kaum sichtbar“): das Licht sammelt sich als Schein um die Füße, er schwillt und vergeht
	var pool := sin(clampf((p - 0.25) / 0.7, 0.0, 1.0) * PI)
	if pool > 0.0:
		# eng um die Füße, golden (Prüfer Runde 4: grau wie Bodennebel, nahm den Schatten; 4b: Ring las sich als Schmierfleck bis
		# zum Nachbarn)
		_glow(Vector2(x, ground), 16 * u, [_a(HOLY_GOLD, 0.3 * pool), _a(HOLY_GOLD, 0.22 * pool), NONE], 0.32)


## Pfeil (Rückläufer t55, t64): dünner dunkler Schaft, kleine Spitze, graubraune Federn, im Bogen geworfen, die Spitze voran
func _arrow(p: float, from: Vector2, hit: Vector2, u: float) -> void:
	var t := minf(p / 0.6, 1.0)
	if p >= 0.6:
		_arrow_lands(p, from, hit, u)
		return
	var fly := func(x: float) -> Vector2:
		return _arc(from, hit, clampf(x, 0.0, 1.0), 0.0, ARROW_RISE)
	var back: Vector2 = fly.call(t - 0.02)
	var head: Vector2 = fly.call(t)
	var dh: float = ci.depth
	var d := (head - back).normalized() if head.distance_to(back) > 0.001 else Vector2.RIGHT
	var n := Vector2(-d.y, d.x)
	var tail := head - d * (15 * u)
	for k in 4:
		ci.draw_line(fly.call(t - 0.06 * (k + 1)), tail if k == 0 else fly.call(t - 0.06 * k), Color(1, 1, 1, 0.3 - 0.06 * k), 1.2 * u, true)     # Spur kräftiger: Pfeil „praktisch unsichtbar“ (Helfer Lauf 126)
	ci.depth = dh
	# Schaft hell und kräftiger (Helfer Runde 2: 3 px brauner Strich auf braunem Weg)
	ci.draw_line(tail, head - d * (2.5 * u), Color("b89a70"), 1.3 * u, true)
	var b := head - d * (3.5 * u)
	ci.draw_colored_polygon(PackedVector2Array([head, b + n * 1.5 * u, b - n * 1.5 * u]), Color("c8ccd0"))
	for side in [1.0, -1.0]:
		ci.draw_line(tail + d * (2.5 * u), tail - d * (0.5 * u) + n * (side * 1.4 * u), Color("a08c6c", 0.75), 0.8 * u, true)


## 494 Netzwurf der Riesenspinne: ein Knäuel Fäden fliegt im flachen Bogen und spannt sich im Flug auf (acht Speichen, zwei Ringe),
## trifft es, legt es sich über das Ziel und vergeht; daneben fällt es zu Boden
func _web(p: float, from: Vector2, hit: Vector2, u: float) -> void:
	var flug := 0.55
	var at: Vector2
	var r: float
	var a := 0.85
	if p < flug:
		var t := p / flug
		at = _arc(from, hit, t, 0.0, ARROW_RISE * 1.5)
		r = lerpf(2.5, 11.0, t) * u
		for k in 3:     # Faden zur Spinne zurück, dünn
			ci.draw_line(_arc(from, hit, maxf(0.0, t - 0.08 * (k + 1)), 0.0, ARROW_RISE * 1.5), _arc(from, hit, maxf(0.0, t - 0.08 * k), 0.0, ARROW_RISE * 1.5),
				_a(WEB_SILK, 0.35 - 0.1 * k), 0.6 * u, true)
	else:
		_at_hit()
		var s := (p - flug) / (1.0 - flug)
		at = hit + (Vector2(0, 6 * u * s) if on_floor else Vector2.ZERO)
		r = (11.0 + 3.0 * minf(s * 3.0, 1.0)) * u
		a = 0.85 * (1.0 - clampf((s - 0.6) / 0.4, 0.0, 1.0))
	var dreh := rnd.randf() * TAU
	var spitzen := PackedVector2Array()
	for i in 8:
		var w := dreh + TAU * i / 8.0
		var rr := r * (0.85 + 0.3 * rnd.randf())
		var q := at + Vector2(cos(w), sin(w) * 0.7) * rr
		spitzen.append(q)
		ci.draw_line(at, q, _a(WEB_SILK, a), 0.7 * u, true)
	for ring in [0.45, 0.8]:
		for i in 8:
			ci.draw_line(at.lerp(spitzen[i], ring), at.lerp(spitzen[(i + 1) % 8], ring), _a(WEB_SILK, a * 0.8), 0.5 * u, true)


## 935 Wurfmittel wie alt (BattleFx.kt flask): eine Flasche (Glas, Flüssigkeit, Korken, bei der Brandflasche ein brennender Lappen
## im Hals) überschlägt sich im hohen Bogen und zerschellt: Scherben, Spritzer, die fallen; Feuer bleibt brennend am Ziel hängen,
## Weihwasser zischt als Dampf auf
func _flask(p: float, from: Vector2, to: Vector2, u: float, holy: bool) -> void:
	var liquid := Color("9cc8e8") if holy else Color("ff8a2a")
	if p < FLASK_FLUG:
		var t := p / FLASK_FLUG
		var pos := _arc(from, to, t, 0.0, FLASK_RISE)
		var w := deg_to_rad(p * 760.0)
		# 935 (Chef 12.11., 08:07: „es wird ja so groß wie ein Ölfass. Es ist riesig“; wurf_935 vorher 0,66–0,77 m): u wächst mit der
		# Bildhöhe des Ziels (kampf_ui _draw_spells: tall / 40), die Flasche war so 0,6 der Höhe des Wolfs. Jetzt in echter Größe
		# FLASK_M, an jedem Punkt der Bahn in ihrer Tiefe (Tafel: Bildpunkte je Meter dort)
		var uf := u
		if ci != null and ci.has_method("world_at"):
			var px_m: float = (ci.world_at(pos + Vector2(0, 1), ci.depth) - ci.world_at(pos, ci.depth)).length()
			if px_m > 0.0:
				uf = FLASK_M / (FLASK_HOEHE_U * px_m)
			flasche_m = FLASK_HOEHE_U * uf * px_m
		var at := func(v: Vector2) -> Vector2: return pos + (v * uf).rotated(w)
		var oval := func(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
			var pts := PackedVector2Array()
			for i in 14:
				var a := TAU * i / 14.0
				pts.append(at.call(c + Vector2(cos(a) * rx, sin(a) * ry)))
			return pts
		var eck := func(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
			return PackedVector2Array([at.call(Vector2(x0, y0)), at.call(Vector2(x1, y0)), at.call(Vector2(x1, y1)), at.call(Vector2(x0, y1))])
		ci.draw_colored_polygon(eck.call(-2.2, -11.0, 2.2, -4.0), _a(GLASS, 0.7))          # Hals
		ci.draw_colored_polygon(oval.call(Vector2(0, 2.5), 7.0, 7.0), _a(GLASS, 0.55))      # Bauch
		ci.draw_colored_polygon(oval.call(Vector2(0, 4.5), 5.5, 4.0), _a(liquid, 0.9))      # Flüssigkeit
		ci.draw_colored_polygon(oval.call(Vector2(-3.0, -1.0), 1.5, 2.0), _a(WHITE, 0.6))   # Glanz
		ci.draw_colored_polygon(eck.call(-2.6, -13.5, 2.6, -10.5), Color("6a4a2a"))         # Korken
		if not holy:     # der brennende Lappen im Hals; die Flamme steht nach oben, wie die Flasche auch liegt
			var hals: Vector2 = at.call(Vector2(0, -13.0))
			_tongue(hals, 7 * uf, 3.5 * uf, sin(p * 50.0) * 1.5 * uf, FIRE, 0.9)
			_tongue(hals, 4 * uf, 2 * uf, 0.0, FIRE_HOT, 0.9)
		return
	_at_hit()
	var s := (p - FLASK_FLUG) / (1.0 - FLASK_FLUG)
	for i in 9:     # Scherben
		var a := _rf() * TAU
		var d := (10 + _rf() * 22) * u * s
		var q := Vector2(to.x + cos(a) * d, to.y + sin(a) * d * 0.7 + s * s * 18 * u)
		ci.draw_line(q, q + Vector2(cos(a + 1.0), sin(a + 1.0)) * 2.5 * u, _a(Color("e8f0f4"), 1.0 - s), 1.0 * u, true)
	for i in 14:     # Spritzer, nach oben geschleudert, dann fallend
		var a := PI + _rf() * PI
		var d := (12 + _rf() * 20) * u * s
		_square(liquid, Vector2(to.x + cos(a) * d, to.y + sin(a) * d * 0.8 + s * s * 26 * u), (2.6 - s) * u, (1.0 - s) * 0.9)
	var flash := clampf(1.0 - s / 0.25, 0.0, 1.0)
	if holy:
		if flash > 0.0:
			_glow(to, 20 * u, [_a(WHITE, 0.6 * flash), _a(liquid, 0.25 * flash), NONE])
		for i in 6:     # zischt als Dampf auf
			var tt := clampf(s * (0.7 + _rf() * 0.5), 0.0, 1.0)
			_glow(Vector2(to.x + (_rf() - 0.5) * 24 * u + sin(tt * 5.0 + i) * 3 * u, to.y - tt * 34 * u), (4 + 7 * tt) * u, [_a(STEAM, 0.4 * (1 - tt)), _a(STEAM, 0.0)])
	else:
		if flash > 0.0:
			_glow(to, 26 * u, [_a(FIRE_HOT, 0.8 * flash), _a(FIRE, 0.35 * flash), NONE])
		_clinging_fire(to, s, u, 1.5)


## 1222: Morwens Rauchbündel (siehe SMOKE_FLUG_MS). Ist der gekaufte Rauch da (kampf_ui.gd RAUCH_R7), malt hier nur der Flug;
## sonst quillt die eigene Wolke: dichte graue Ballen, die an Kopf und Augen hängen, sich langsam weiten und zuletzt vergehen
static var nur_flug := false

func _smoke_bundle(p: float, from: Vector2, to: Vector2, u: float, ground: float) -> void:
	var flug := SMOKE_FLUG_MS / SMOKE_MS
	var feet := Vector2(to.x + (_rf() - 0.5) * 10 * u, ground - 4 * u)
	if p < flug:
		var t := p / flug
		var pos := _arc(from, feet, t, 0.0, FLASK_RISE)
		var uf := u
		if ci != null and ci.has_method("world_at"):     # echte Größe wie die Flasche (935), das Bündel ist eine Faust groß
			var px_m: float = (ci.world_at(pos + Vector2(0, 1), ci.depth) - ci.world_at(pos, ci.depth)).length()
			if px_m > 0.0:
				uf = FLASK_M / (FLASK_HOEHE_U * px_m)
		var w := deg_to_rad(t * 540.0)
		var at := func(v: Vector2) -> Vector2: return pos + (v * uf).rotated(w)
		var oval := func(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
			var pts := PackedVector2Array()
			for i in 14:
				var a := TAU * i / 14.0
				pts.append(at.call(c + Vector2(cos(a) * rx, sin(a) * ry)))
			return pts
		ci.draw_colored_polygon(oval.call(Vector2.ZERO, 9.0, 6.0), LEINEN)                       # Bündel (alt 12 × 8)
		ci.draw_colored_polygon(oval.call(Vector2(-1.0, -1.0), 4.5, 3.0), Color("7e8a4e"))        # Licht auf den Kräutern
		ci.draw_line(at.call(Vector2(0, -6.5)), at.call(Vector2(0, 6.5)), LEINEN_DUNKEL, 1.4 * uf, true)     # Schnur
		for i in 5:     # ein Faden Rauch glimmt heraus und bleibt hinter ihm
			var q := _arc(from, feet, maxf(0.0, t - 0.05 * (i + 1)), 0.0, FLASK_RISE)
			_glow(q, (2.0 + 1.2 * i) * uf, [_a(SMOKE_HELL, 0.35 * (1.0 - i / 5.0)), _a(SMOKE_HELL, 0.0)])
		return
	_at_hit()
	if nur_flug:
		return
	var s := (p - flug) / (1.0 - flug)
	var height := (ground - to.y) * 1.9     # vom Boden bis an den Kopf (to ist etwa die Brust), wie alt
	var augen := Vector2(to.x, ground - (ground - to.y) * 1.4)     # Augenhöhe (to: 0,55 der Kopfhöhe)
	var weg := 1.0 - clampf((s - 0.88) / 0.12, 0.0, 1.0)     # zuletzt verweht er
	for i in 22:     # quillt auf wie alt: Ballen steigen von den Füßen und breiten sich aus
		var born := _rf() * 0.12
		var side := (_rf() - 0.5) * 36 * u
		var hoch := 0.55 + 0.5 * _rf()
		var tt := clampf((s - born) / 0.25, 0.0, 1.0)
		if tt <= 0.0:
			continue
		var c := Vector2(feet.x + side * (0.5 + 1.2 * tt) + sin(s * 6.0 + i) * 3 * u, feet.y - height * tt * hoch)
		if tt >= 1.0:     # danach hängt er um Kopf und Augen, statt weiterzusteigen
			c = c.lerp(augen + Vector2(side * 0.9, (hoch - 0.8) * 16 * u), clampf((s - born - 0.25) / 0.2, 0.0, 1.0))
		var rad := (12 + 26 * minf(tt, 0.6)) * u
		var a := 0.75 * minf(tt / 0.12, 1.0) * (1.0 - 0.45 * minf(tt, 1.0)) * weg
		var tone := SMOKE_HELL if i % 3 == 0 else SMOKE_GRAU
		_glow(c, rad, [_a(tone, a), _a(tone, a * 0.45), NONE])


## Einschlag (Helfer Runde 2: Pfeil ohne Einschlag): er steckt kurz, wo er traf, ein Ruck Splitter und Staub, dann vergeht er
func _arrow_lands(p: float, from: Vector2, hit: Vector2, u: float) -> void:
	var s := (p - 0.6) / 0.4
	var d := (hit - _arc(from, hit, 0.97, 0.0, ARROW_RISE)).normalized()
	_at_hit()
	if on_floor:
		d = (d + Vector2(0, 1.4)).normalized()     # im Boden steil (Prüfer Runde 3: lag fast waagerecht)
	var a := 1.0 - clampf((s - 0.75) / 0.25, 0.0, 1.0)
	# Spitze im Körper oder Boden: nur der hintere Schaft mit Federn (Prüfer Runde 3: heller Stab quer übers Gesicht, „aufgelegt“)
	var stuck := hit - d * (2 * u)
	var tail := hit - d * (10 * u)
	ci.draw_line(tail, stuck, _a(Color("7a6040"), a), 1.1 * u, true)
	for side in [1.0, -1.0]:
		ci.draw_line(tail + d * (2.5 * u), tail - d * (0.5 * u) + Vector2(-d.y, d.x) * (side * 1.6 * u), _a(Color("a08c6c"), 0.85 * a), 0.9 * u, true)
	var flash := clampf(1.0 - s / 0.2, 0.0, 1.0)
	if flash > 0.0:
		_glow(hit, 7 * u, [_a(WARM_WHITE, 0.5 * flash), NONE])
	_burst(hit, s / 0.3, u * 0.6, [DUST, Color("6a5a44")], 8, 14.0)     # Runde 3b: helle Scheiben „wie Flecken“


## Wo der Effekt kind am Schirm einschlägt (setzt den Zufall auf sd, wie draw_fx); auch für die Messung einschlag_6011
func treff_bild(kind: String, sd: int, target: Vector2, u: float, exact := false) -> Vector2:
	rnd.seed = sd
	var hit := Vector2(target.x + (_rf() - 0.5) * 14 * u, target.y + (_rf() - 0.5) * 14 * u)
	if exact or (ziel_genau and kind in FLYING):
		hit = target
	elif kind == "ARROW":
		hit.y += 9 * u     # Prüfer Runde 3b: steckte im Auge; Hals und Brust
	return hit


## Ein Effekt bei p (0..1) von source nach target; ground: Boden unter dem Ziel (drawFx)
func draw_fx(kind: String, sd: int, p: float, source: Vector2, target: Vector2, u: float, ground: float, exact := false) -> void:
	on_floor = exact
	_at_hit()
	var hit := treff_bild(kind, sd, target, u, exact)
	match kind:
		"ARROW":
			_arrow(p, source, hit, u)
		"THROWING_KNIFE":
			pass     # 3D-Wurfmesserflug uebernimmt kampfort.gd + wurfmesser_fx.gd
		"WEB":
			_web(p, source, hit, u)
		"FIRE_BOLT":
			_fire_bolt(p, source, hit, u)
		"BOMB_FIRE", "BOMB_HOLY":
			_flask(p, source, hit, u, kind == "BOMB_HOLY")
		"BOMB_SMOKE":
			_smoke_bundle(p, source, hit, u, ground)
		"FIREBALL":
			_fireball(p, source, hit, ground, u)
		"MISSILES":
			var base := rnd.randi()
			for i in 3:
				_force_dart(base, p, i, source, hit, u)
		"RAYS":
			_scorching_ray(p, source, hit, u)
		"SACRED_FLAME":
			_sacred_flame(p, hit.x, ground, u)
		"BURNING_HANDS":
			_burning_hands(p, source, hit, u)
		"HEAL":
			_mending(p, source, target, u, HEAL_LIGHT, WARM_WHITE)     # Prüfer Runde 4: weiß, hellstes Bild
		"BLESS":
			_blessing(p, target, ground, u)


## Wie BattleFxLayer: trifft er nicht, fliegt er seitlich am Ziel vorbei (wide); eine Flamme von oben schlägt dort ein, wo
## der Gegner eben stand, während er beiseite springt (on_spot)
func draw(kind: String, sd: int, p: float, source: Vector2, target: Vector2, u: float, ground: float, missed: bool) -> void:
	if not missed:
		draw_fx(kind, sd, p, source, target, u, ground)
		return
	d_to = d_miss     # schlägt am Boden des Fehlschusses ein
	d_hit = d_miss
	if kind == "SACRED_FLAME":
		var away := -1.0 if sd % 2 == 0 else 1.0
		if miss_at != Vector2.INF:     # Prüfer Runde 4d: leckte am Nachbarwolf; der freieste Fleck neben dem Ziel
			draw_fx(kind, sd, p, source, Vector2(miss_at.x, miss_at.y - (ground - target.y)), u, miss_at.y)
			return
		draw_fx(kind, sd, p, source, Vector2(target.x + away * 30 * u, target.y), u, ground)
		return
	if not (kind in FLYING):
		return
	var dv := target - source
	var ln := maxf(dv.length(), 1.0)
	var side := 1.0 if sd % 2 == 0 else -1.0
	# zur Bildmitte hin, wo der Kampfplatz frei ist (Prüfer Runde 3b: der Fehlschuss steckte im Busch am Rand)
	var mid: float = ci.get_viewport_rect().size.x * 0.5
	if signf(-dv.y / ln * side) != signf(mid - target.x) and absf(mid - target.x) > 20 * u:
		side = -side
	# Helfer Runde 2 (Feuerpfeil daneben brannte in der Luft): was vorbeifliegt, schlägt neben dem Ziel in den Boden; seitlich
	# statt dahinter (Prüfer Runde 3: dahinter lag es unter Ansage und Lebensbalken)
	# Prüfer Runde 4, 4b (an der Buschkante; dann an der Schulter des Wolfs, „wie ein Treffer“): auf dem freien Platz zwischen
	# den Parteien, gut vor dem Ziel und etwas seitlich
	var by := source.lerp(target, 0.6) + Vector2(-dv.y / ln, dv.x / ln) * side * 18 * u
	var floor_y := by.y + (ground - target.y)     # Boden unter dem Punkt, Brusthöhe wie am Ziel
	if miss_at != Vector2.INF:     # Prüfer Runde 4d: lag auf dem Wolf vor dem Ziel
		floor_y = miss_at.y
		by = Vector2(miss_at.x, floor_y - (ground - target.y))
	if kind != "MISSILES":
		by.y = floor_y - 2 * u
	draw_fx(kind, sd, p, source, by, u * 0.8, floor_y, kind != "MISSILES")
