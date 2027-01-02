extends RefCounted
## 930.6 (DESIGN-GLUT.md 3–5, Bauplan 10 Stufe 1; Chef 14.11., 20:19 „930 A, let's go.“): Regelkern des Kerbensystems hinter dem
## Schalter Mars.kerbe (werte.json „kerbe“ „an“; aus: der alte Kampf bis zur Abnahme). Rechnet wie tools/sim444/glut2.py (930.5),
## Gegenprobe tests/kerbe_rechnung_930.gd (Sieg und Runden je Fall ±3), je Regelnummer ein Kerntest in tests/kerbe_930.gd. Alle
## Zahlen aus werte.json „kerbe“, keine im Code.
## 2152 (Chef 30.11., 22:26, Votum A Schritt 3; DESIGN-GEGNER.md 1): jeder steht als Punkt in der Arena (mars.arena_punkte, arena.gd);
## Abstand (Regel 4: NAH 0, FERN 1, WEIT 2) nur abgeleitet aus arena.abstand (ab()), kein Zähler. Wege gehen in Metern, ein Feld = feld_m()
## (Sokrates 01.12., 03:10); Gegenschlag, Wachschuss und Lauern lösen im Weg an der Grenze der Reichweite bzw. Schussweite aus, das
## Wegstück wird dort geteilt (Sokrates 01.12., 03:45; spur hält Stücke und Stellen der Antworten).
## Der Zustand jedes Kämpfers steht in Fighter.gl.
## 930.7 (Stufe 2): für jeden der Gruppe die Kerben für das Bild (marken, bild()), der Vorschlag für das Daumenmenü und die
## Vorschau der Schlagfolge (vorschau()); gezeichnet in kampf/kerbbild.gd.
## Noch nicht hier (Bauplan 10): Bild der Ansage, Mittel der Langsamen (Regel 18), Texte
## (Stufe 3, 5: Ereignisse ohne Spieltext tragen nur ihr Stichwort „cue“, KERBE_…). Ein Ring kommt über react wie im alten Kampf;
## die Absicht trägt „wehr“ (true: langsamer Ring, Fenster mal „wehr_ring_faktor“).

const Brs = preload("res://regeln/brs.gd")
const Arena = preload("res://regeln/arena.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const X = preload("res://regeln/mars_texte.gd")
const Weg = preload("res://regeln/weg.gd")

const NAH := 0
const FERN := 1
const WEIT := 2
const GEGENSCHLAG := "gegenschlag"
const WACHSCHUSS := "wachschuss"
const WEHR := "wehr"
## Haltung nach dem Vorschlag der Bedienung (7.1), gewählt nach dem Tun
const AUTO := "auto"
## Tun ohne Handlung: die ganze Kerbe geht in die Haltung
const WARTEN := "warten"
const WAFFE := "waffe"
const FLIEHEN := "fliehen"
## Wurf aus der Tasche (Alchemistenfeuer, Weihwasser) als Tun (Regel 10, Tun: „Schlag, Schuss, Wurf …“)
const WURF := "wurf"
## Ringausgang wie im alten Kampf (Mars.NONE, GOOD, PERFECT) -> Anteil des Schadens
const ANTEIL := {"NONE": 1.0, "GOOD": 0.5, "PERFECT": 0.0}
## 930.7 (DESIGN-GLUT.md 8): Zustand eines Platzes im Bild (1266): frei, fürs Tun, vertieft, Haltung, geschlagen
const M_FREI := "frei"
const M_TUN := "tun"
const M_TIEF := "tief"
const M_HALT := "halt"
const M_GESCHLAGEN := "geschlagen"


static func w() -> Dictionary:
	return Brs.lade().get("kerbe", {})


static func an() -> bool:
	return bool(w().get("an", false))


static func _i(key: String) -> int:
	return int(w()[key])


static func _f(key: String) -> float:
	return float(w()[key])


# ---------------------------------------------------------------- Regeln als Rechnung (je Regel ein Kerntest)

## Regel 1, 12: Kerben zu Beginn des eigenen Zugs; [minus] aus Umreißen und Netz (stapeln, nie unter „mindestens“), [gold] +1
static func zug_kerben(minus: int, gold := false) -> int:
	return maxi(_i("mindestens"), _i("held") - maxi(0, minus)) + (1 if gold else 0)


## Regel 15: Kerben eines Gegners je Zug
static func gegner_kerben(boss: bool) -> int:
	return _i("boss") if boss else _i("gegner")


## Regel 2: Tempo des Helden aus Gewandtheit und Rüstung (Last noch nicht)
static func tempo_held(b: Dictionary) -> String:
	var t: Dictionary = w()["held_tempo"]
	var i := 1
	var schwer: bool = String(b.get("ruestung", "keine")) in t["stufe_weniger"]
	if int(b.get("werte", {}).get("gewandtheit", 0)) >= int(t["schnell_ab_gewandtheit"]) and not schwer:
		i = 2
	if schwer:
		i -= 1
	return ["langsam", "normal", "schnell"][maxi(0, i)]


static func tempo_gegner(art: String) -> String:
	return String(w()["tempo_gegner"].get(art, "normal"))


## Regel 2: freie Felder je Zug
static func frei(tempo: String) -> int:
	return int(w()["frei"].get(tempo, 1))


## Regel 6: Kerben eines Tuns (Name wie in werte.json „zauber“, „handlungen“); schwere 2
static func tun_kosten(name: String) -> int:
	return _i("tun_schwer") if name in w()["schwer"] else _i("tun")


## Regel 7: Schadensfaktor bei [n] vertiefter Kerben
static func vertiefen_faktor(n: int) -> float:
	return 1.0 + _f("vertiefen") * maxi(0, n)


## Regel 7: Anteil des Schadens einer Antwort (Gegenschlag, Wachschuss) bei Waffenfertigkeit [fert]
static func antwort_faktor(fert: float) -> float:
	return 1.0 if fert >= _f("antwort_voll_ab") else _f("antwort_anteil")


## Abschnitt 5: Lesewert = Wahrnehmung + Spähen/teiler; [1]: Spähen ab Geselle
static func lesewert(b: Dictionary) -> Array:
	var L: Dictionary = w()["lesen"]
	var sp := float(b.get("fert", {}).get("Spähen", 0))
	return [float(b.get("werte", {}).get("wahrnehmung", 0)) + sp / float(L["spaehen_teiler"]), sp >= float(L["geselle"])]


## Abschnitt 5: Lesestufe 0–3 des Helden [b] gegen die Art [art]; Bosse mindestens „mindestens_boss“
static func lesestufe(b: Dictionary, art: String, boss: bool) -> int:
	var L: Dictionary = w()["lesen"]
	var lw := lesewert(b)
	var gw := float(L["gegenwert"].get(art, L["gegenwert_sonst"]))
	var st := int(L["basis"]) + int(floor((float(lw[0]) - gw) / float(L["teiler"]))) + (int(L["geselle_plus"]) if lw[1] else 0)
	st = clampi(st, 0, 3)
	return maxi(int(L["mindestens_boss"]), st) if boss else st


# ---------------------------------------------------------------- Kampf

## der Kampf (mars.gd, Schalter kerbe an); schwach gehalten, weil der Kampf diesen Kern hält (sonst bliebe beides im Speicher)
var _m: WeakRef
var m: Variant:
	get:
		return _m.get_ref()
var react := Callable()
var runde := 0
## Ringe in diesem Gegnerzug (Regel 9)
var ringe := 0
## gezählt wie glut2.py (Rechnung): Züge, Antworten, Wehr, verstrichene Kerben, vertieft, Goldkerbe, gekappte Ringe, Täuschungen, Netz, Prankenhieb
var zaehler := {"zuege": 0, "gegenschlag": 0, "wachschuss": 0, "wehr": 0, "verstrichen": 0, "vertieft": 0, "gold": 0,
	"ringe_gekappt": 0, "getaeuscht": 0, "netz": 0, "prankenhieb": 0, "offen": 0, "getaumelt": 0, "netz_verbrannt": 0}
## höchstens so viele Runden, dann verloren (werte.json „lauf“ „max_runden“, wie die Rechnung)
var max_runden: int
## wer in dieser Runde noch am Zug ist (Gruppe)
var _wartet: Array = []
## 2152: Wegstücke {art "weg", wer, von, nach} und Antworten {art gegenschlag | wachschuss | lauern, wer, gegen, held, gegner} in der
## Reihenfolge des Kampfs, Punkte in Metern der Arena (für Kerntest und Bild)
var spur: Array = []


func _init(kampf: Variant) -> void:
	_m = weakref(kampf)
	max_runden = int(Brs.lade()["lauf"]["max_runden"])


func gruppe() -> Array:
	return m.all.filter(func(f: Variant) -> bool: return f.side == "PARTY" and f.standing())


func gegner() -> Array:
	return m.all.filter(func(f: Variant) -> bool: return f.side == "FOES" and f.standing())


func _held() -> Variant:
	var g := gruppe()
	return g[0] if not g.is_empty() else null


static func _hat_netz(g: Variant) -> bool:
	return g != null and g.monster != null and bool(Brs.kennung(String(g.monster.id)).get("netz", false))


## Art eines Gegners nach werte.json (Kennung -> Art); Begleiter nach ihrem Körper (Jungwolf, Leibwache: Wolf)
static func art_von(f: Variant) -> String:
	if f.monster == null:
		return ""
	if f.monster.has("rudel"):
		return String(Brs.lade()["merkmale"]["rudel"].get(String(f.monster.rudel), {}).get("koerper", ""))
	return String(Brs.kennung(String(f.monster.id)).get("art", ""))


# ---------------------------------------------------------------- Arena (2152)

## Ein Feld in Metern (Sokrates 01.12., 03:10): Lücke vom Stellplatz bis nah, Held allein gegen einen Vierbeiner vorn allein (arena.gd
## punkt, umriss, reichweite_mensch); aus der Geometrie, keine freie Zahl
static func feld_m() -> float:
	var A := Arena.w()
	var held := Vector2(-Arena.FRONT_M - Arena.NEAR_M, Arena.ALONE_HERO_B)
	var feind := Vector2(Arena.FRONT_M, 0.0)
	return held.distance_to(feind) - float(A.get("umriss_mensch", 0.3)) - float(A.get("umriss_vierbeiner", 0.45)) - float(A.get("reichweite_mensch", 0.75))


## 2188.4 Sichtung (Chef 07.12., 17:42): ein Feld in Schritten der Ebene (kerbe_weg_schritte × schritt_m) für Lösen und Wachschussweite
static func feld_ebene_m() -> float:
	var A := Arena.w()
	return float(A.get("kerbe_weg_schritte", 3)) * float(A.get("schritt_m", 0.7))


## 2188.2: Lücke zweier zueinander gewandter Kapseln = Abstand der Punkte minus beide Vorderkanten (arena.gd luecke_kapsel)
static func vv(a: RefCounted, b: RefCounted) -> float:
	return float(Arena.kapsel_figur(a)["vorn"]) + float(Arena.kapsel_figur(b)["vorn"])


## Lücke, ab der [a] und [b] nah sind (DESIGN-GEGNER.md 1: eigene Reichweite oder die des anderen)
static func nah_m(a: RefCounted, b: RefCounted) -> float:
	return maxf(maxf(0.0, Arena.reichweite(a)), maxf(0.0, Arena.reichweite(b)))


## Schussweite zwischen [a] und [b] (Reichweite des Wachschusses): nah + schuss_felder Felder (werte.json „kerbe“ „_arena“)
static func schuss_m(a: RefCounted, b: RefCounted) -> float:
	return nah_m(a, b) + float(w().get("schuss_felder", 2)) * feld_ebene_m()


func _luecke_bei(pa: Vector2, a: RefCounted, pb: Vector2, b: RefCounted) -> float:
	return pa.distance_to(pb) - vv(a, b)


## Übergang für Kerbe bis 2170 (c): alte Abstandslogik mit Schussweite; Lücke und Reichweite aus arena.gd (2188.2)
## Abschnitt 1: nah, wer die eigene Reichweite erreicht oder in der des anderen steht; fern bis zur Schussweite; weit darüber.
## [schussweite] < 0: aus werte.json (null: keiner ist weit)
static func abstand_alt(mars: RefCounted, f: RefCounted, t: RefCounted, schussweite := -1.0) -> String:
	var l := Arena.luecke(mars, f, t)
	if l <= nah_m(f, t) + Arena.GLEICH:
		return "nah"
	var s: Variant = schussweite if schussweite >= 0.0 else Arena.w().get("schussweite", null)
	return "weit" if s != null and l > float(s) else "fern"


## 2188.4 Sichtung (Abschnitt 1 DESIGN-GEGNER: gemessen aus Sicht dessen, der am Zug ist): erreicht der Held [f] sein Ziel [t]? Mit der
## Ebene sein bester Nahangriff zu [t] gedreht (vorher ab(t, f): ob [t] ihn erreicht; mit kürzerer Reichweite des Ziels schlug er nie)
func _held_nah(f: RefCounted, t: RefCounted) -> bool:
	if m._ebene_an():
		return m._ebene().nah(f, t)
	return ab(t, f) == NAH


## Regel 4: Abstand von [g] zu [f] (ohne: der Held) nur aus der Arena: NAH, FERN bis ein Feld über nah, WEIT darüber (Sokrates 03:10)
func ab(g: RefCounted, f: RefCounted = null) -> int:
	if f == null:
		f = _held()
	if f == null or g == null:
		return FERN
	var wort := abstand_alt(m, g, f, nah_m(g, f) + feld_m() + Arena.GLEICH)     # fern ist ein Feld, weit das zweite (Regel 4)
	if m._ebene_an():     # 2188.4 (C): nah ist, wen die Ebene erreicht (zu ihm gedreht, bester Nahangriff)
		if m._ebene().nah(g, f):
			return NAH
		if wort == "nah":
			wort = "fern"
	match wort:
		"nah":
			return NAH
		"weit":
			return WEIT
	return FERN


## Stellt [g] in die Stufe [stufe] (Felder über nah) zu [f] (ohne: der Held), in der Richtung seines Punkts; überdeckt er einen schon
## Gestellten, sucht er den Platz in derselben Lücke seitlich (Schritt Arena.RUDEL_SUCHE_GRAD)
func stelle(g: RefCounted, stufe: int, f: RefCounted = null) -> void:
	if f == null:
		f = _held()
	if f == null:
		return
	var pf := Arena.punkt(m, f)
	var d := Arena.punkt(m, g) - pf
	if d.length() < Arena.GLEICH:
		d = Vector2(1.0 if g.side == "FOES" else -1.0, 0.0)
	var r := vv(f, g) + nah_m(f, g) + float(stufe) * feld_m()
	# Offenbach 18.12. (Regel 198, Chef 17.12., 22:09; 18.12., 08:43): nah ist, wen der Schlag der Ebene erreicht; ein Sturer schlägt vom
	# Platz, darum steht er „nah“ an seinem Angriffsplatz, wenn der näher liegt (der Wiedergänger stand 0,12 m dahinter und war fern)
	if stufe == NAH and m._ebene_an():
		var E: Variant = m._ebene()
		E._sync()
		var ef: Variant = E.finde(g.id)
		var tf: Variant = E.finde(f.id)
		if ef != null and tf != null:
			var ap: float = E.angriffsplatz(ef, tf, false)
			if ap < r:
				r = ap
	var andere: Array = m.all.filter(func(x: RefCounted) -> bool: return x != g and x != f and x.standing() and m.arena_punkte.has(x.id))
	var grad := 0.0
	while grad <= 180.0:
		for s: float in ([1.0] if grad == 0.0 else [1.0, -1.0]):
			var p := pf + d.normalized().rotated(deg_to_rad(grad * s)) * r
			if andere.all(func(x: RefCounted) -> bool: return _luecke_bei(p, g, Arena.punkt(m, x), x) > 0.0):
				m.punkte_setzen({g.id: p})
				return
		grad += Arena.RUDEL_SUCHE_GRAD
	m.punkte_setzen({g.id: pf + d.normalized() * r})


## Ein Stück Weg: [x] geht auf [ziel] zu, höchstens ein Feld, nie näher als nah; der neue Punkt (ohne ihn zu setzen). Nie in einen
## anderen hinein (DESIGN-GEGNER.md 5): liegt das Ende in einem Umriss, sucht er in derselben Lücke zum Ziel seitlich einen Platz, der
## im Feld liegt (Schritt Arena.RUDEL_SUCHE_GRAD, so stellt sich ein Rudel um den Helden), sonst bleibt er davor stehen
func _stueck_ziel(x: RefCounted, ziel: RefCounted) -> Vector2:
	if m._ebene_an():     # 2188.4 (C, Chef 06.12.): ein Feld sind kerbe_weg_schritte Schritte der Ebene (um andere herum, nie weiter weg)
		return m._ebene().feld(x, ziel, int(Arena.w()["kerbe_weg_schritte"]))
	var px := Arena.punkt(m, x)
	var pz := Arena.punkt(m, ziel)
	var F := feld_m()
	var rest := Arena.luecke(m, x, ziel) - nah_m(x, ziel)
	var nach := px + (pz - px).normalized() * clampf(rest, 0.0, F)
	var andere: Array = m.all.filter(func(o: RefCounted) -> bool: return o != x and o != ziel and o.standing())
	var frei := func(p: Vector2) -> bool:
		return andere.all(func(o: RefCounted) -> bool: return _luecke_bei(p, x, Arena.punkt(m, o), o) >= 0.0)
	if frei.call(nach):
		return nach
	var d := nach - pz
	var grad := Arena.RUDEL_SUCHE_GRAD
	while grad <= 180.0:
		for sg: float in [1.0, -1.0]:
			var p := pz + d.rotated(deg_to_rad(grad * sg))
			if p.distance_to(px) <= F + Arena.GLEICH and frei.call(p):
				return p
		grad += Arena.RUDEL_SUCHE_GRAD
	var t := clampf(rest, 0.0, F)
	while t > 0.0 and not frei.call(px + (pz - px).normalized() * t):
		t -= Arena.GLEICH * 50.0
	return px + (pz - px).normalized() * maxf(t, 0.0)


func _gehe(x: RefCounted, nach: Vector2) -> void:
	spur.append({"art": "weg", "wer": x.id, "von": Arena.punkt(m, x), "nach": nach})
	m.punkte_setzen({x.id: nach})


## Teil eines Stücks: [x] geht bis [nach]; ein Rest unter der Rechengenauigkeit ist kein eigenes Wegstück
func _teil(x: RefCounted, nach: Vector2) -> void:
	if m._ebene_an():     # 2.3 (Chef 09.12., 17:56): der Punkt eines Teilstücks ist ein Schritt der Ebene, nie ein Punkt dazwischen
		nach = m._ebene().teil(x, nach)
	if Arena.punkt(m, x).distance_to(nach) > Arena.GLEICH:
		_gehe(x, nach)
	else:
		m.punkte_setzen({x.id: nach})


## 2152 Antwort an der Grenze (Sokrates 01.12., 03:45): Anteil (0 bis 1) des Stücks [von] → [nach] von [x], an dem die Lücke zu [o]
## (Punkt [po]) zuerst höchstens [grenze] ist (Grenze der Reichweite bzw. Schussweite); dort wird das Stück geteilt. -1: nie
func _grenze_t(von: Vector2, nach: Vector2, x: RefCounted, po: Vector2, o: RefCounted, grenze: float) -> float:
	if m._ebene_an() and grenze == nah_m(x, o):     # 2188.4 (C): die Grenze der Reichweite ist, wo die Ebene [o] [x] erreicht
		return _grenze_ebene(von, nach, x, o)
	var r := vv(x, o) + grenze
	if von.distance_to(po) <= r + Arena.GLEICH:
		return 0.0
	var innen := nach.distance_to(po) <= r + Arena.GLEICH
	var d := nach - von
	var a := d.dot(d)
	var v := von - po
	var b := 2.0 * v.dot(d)
	var disk := b * b - 4.0 * a * (v.dot(v) - r * r)
	if a > 0.0 and disk >= 0.0:
		var t := (-b - sqrt(disk)) / (2.0 * a)
		if t >= 0.0 and t <= 1.0:
			return t
	return 1.0 if innen else -1.0


## [x] setzt sich von [von] ab, bis die Lücke nah + ein Feld ist (fern), nie näher heran
func _auf_fern(x: RefCounted, von: RefCounted) -> void:
	if x.gegriffen_von != "":     # 870.5 Griff wie alt (Mars._leap_forward): kommt nicht vom Fleck
		return
	var px := Arena.punkt(m, x)
	var pv := Arena.punkt(m, von)
	var d := px - pv
	if d.length() < Arena.GLEICH:
		d = Vector2(1.0 if x.side == "FOES" else -1.0, 0.0)
	var r := maxf(px.distance_to(pv), vv(x, von) + nah_m(x, von) + feld_m())
	var ziel := pv + d.normalized() * r
	if m._ebene_an():     # 2.3 (Chef 09.12., 17:56): die Ebene geht die Schritte (frei, im Rand), das Bild spielt sie
		_gehe(x, m._ebene().loesen(x, von, r))
		return
	if m._ebene_an():     # nie über den Rand (brs_kampf_478: die Fledermaus löste sich nach draußen, x 8,5 bei Rand 7, keiner erreichte sie mehr)
		var E: Variant = m._ebene()
		E._sync()
		var ef: Variant = E.finde(x.id)
		if ef != null and not E.im_rand(E.kapsel_bei(ef, ziel, ef.blick)):
			var lo := 0.0
			var hi := 1.0
			for i in 20:     # so weit wie möglich auf der Linie, am Rand halt
				var mitte := (lo + hi) * 0.5
				if E.im_rand(E.kapsel_bei(ef, px.lerp(ziel, mitte), ef.blick)):
					lo = mitte
				else:
					hi = mitte
			ziel = px.lerp(ziel, lo)
	_gehe(x, ziel)


func _antwort(art: String, wer: RefCounted, gegen: RefCounted, held: RefCounted, g: RefCounted) -> void:
	spur.append({"art": art, "wer": wer.id, "gegen": gegen.id, "held": Arena.punkt(m, held), "gegner": Arena.punkt(m, g)})


func _einrichten() -> void:
	var held = _held()
	var foes: Array = m.all.filter(func(f): return f.side == "FOES")
	var leit = foes[0] if not foes.is_empty() else null
	var ueb_leit: bool = leit != null and bool(leit.b.get("ueberfall", false))
	var start := NAH if ueb_leit or m.opening == "AMBUSHED" else FERN
	for f: RefCounted in m.all:     # 2152: jeder bekommt seinen Punkt (Stellplatz), die Gegner stehen danach in ihrer Stufe (stelle)
		m.punkte_setzen({f.id: Arena.punkt(m, f)})
	for f in m.all:
		if f.side == "PARTY":
			f.gl = {"kerben": 0, "frei": 0, "bereit": 0, "haltung": "", "minus": 0, "gold_da": int(f.b.get("stufe", 1)) >= _i("gold_ab_stufe"),
				"gold_jetzt": false, "liegt": false, "betaeubt": 0, "marken": [], "gold_marke": false, "haltung_plan": ""}
			continue
		var art := _gl_gegner(f)
		var stufe := start
		if art == "Goblin-Späher" and start > NAH and bool(w()["plan"].get("spaeher_weit", true)):
			stufe = WEIT     # bleibt weit
		if f.standing() and not m._ebene_an():     # 2188.4 (C): mit der Ebene gilt die Startaufstellung der Arena (6,3 m, Überfall 4 m)
			stelle(f, stufe)
	m.intents.clear()


## Stand eines Gegners im Kerbensystem; gibt seine Art
func _gl_gegner(f: RefCounted) -> String:
	var held: Variant = _held()
	var herr: Variant = m.find(f.follows) if f.follows != "" else null
	var art := art_von(f)
	var boss: bool = herr == null and bool(f.b.get("boss", false))
	f.gl = {"art": art, "herr": herr, "boss": boss, "kerben": gegner_kerben(boss), "lauert": 0, "kerben_bereit": 0,
		"lauerte": false, "gereizt": false, "offen": false, "kraft": false, "plan": {}, "taeuscht": false, "erster": true, "tempo": tempo_gegner(art),
		"chance": float(f.b.get("chance", 1.0)), "anfuehrer": herr == null,
		"ueb": herr == null and bool(f.b.get("ueberfall", false)), "umr": herr == null and bool(f.b.get("umreissen", false)),
		"stufe_lesen": lesestufe(held.b, art, boss) if held != null else 2}
	return art


## Ein Gegner, der im Kampf dazukommt (der abgespaltene Schleim, Mars._gegenwirkung): Punkt und Stand; er plant mit der nächsten Runde
func aufnehmen(f: RefCounted) -> void:
	if not m.arena_punkte.has(f.id):
		m.punkte_setzen({f.id: Arena.punkt(m, f)})
	_gl_gegner(f)
	var held: Variant = _held()     # 986 (2) wie alt: auch der Neue sagt im Bericht an (einfacher Schlag, bis er mit der Runde plant)
	f.gl.plan = {"gross": false, "art": "schlag", "zeigt_gross": false, "ziel": held.id if held != null else ""}
	m.intents[f.id] = [_absicht(f.gl.plan, false, String(f.monster.id)), [f.gl.plan.ziel]]
	m._say_announce(f)


## Beginn des Kampfs (Mars.start im Kerbensystem): Überfall zuerst (Regel 4, werte.json „merkmale“ „ueberfall“), dann Runde 1
func beginnen(r: Callable) -> void:
	react = r
	_einrichten()
	m._eroeffnung_zeilen()     # wie alt (Mars._opening): Leben zu Beginn, Zeilen „außer Atem“, „gut gestärkt“
	if m.winded and m.lead() != null:     # Atemlos (Chef 08.12., 22:50 „1A“): der Held beginnt mit weniger Kerben
		m.lead().gl.minus += _i("atemlos_minus")
	m._smoke_bundle()
	var foes: Array = m.all.filter(func(f): return f.side == "FOES")
	# Gegner zuerst: Merkmal Überfall (Regel 4) oder Hinterhalt wie im alten Kampf (Mars.start, AMBUSHED)
	if not foes.is_empty() and ((foes[0].gl.ueb and bool(m._ueberfall().get("gegner_zuerst", false))) or m.opening == "AMBUSHED"):
		planen()
		gegner_zug()
	_neue_runde()


func _neue_runde() -> void:
	while m.outcome == "ONGOING":
		if runde >= max_runden:
			m.outcome = "LOST"
			return
		runde += 1
		planen()
		_wartet = gruppe()
		if _naechster():
			return
		gegner_zug()


## Der nächste der Gruppe beginnt seinen Zug; false, wenn keiner mehr wählen muss (dann ist der Gegner dran)
func _naechster() -> bool:
	while not _wartet.is_empty() and m.outcome == "ONGOING":
		var f = _wartet[0]
		if not f.standing():
			_wartet.pop_front()
			continue
		if zug_beginnen(f):
			m.turn = m.order.find(f)
			return true
		_wartet.pop_front()
	return false


## Regel 1, 7, 12: Zugbeginn: Haltung verstreicht (ihre Kerben zählen als verstrichen), Kerben neu, Goldkerbe dazu. false: der Zug fällt aus (betäubt)
func zug_beginnen(f) -> bool:
	zaehler.verstrichen += int(f.gl.bereit)
	if int(f.gl.bereit) > 0:
		_marke(f, M_HALT, M_GESCHLAGEN, 99)     # 930.7: die ungeschlagene Haltung verstreicht (Bild: kerbbild.gd beim Stichwort)
		m._say("", f.id, null, 0, null, false, false, "KERBE_VERSTREICHT")
	f.gl.bereit = 0
	f.gl.haltung = ""
	f.gl.haltung_plan = ""
	f.gl.trank_genommen = false
	m._traenke_zaehlen(f)     # 2.3c: Steinhaut, Berserkertrank zählen die eigenen Züge
	f.gl.gewechselt = false
	f.moved = false     # 1275: Tausch je Zug neu (der alte Kampf setzte das in _advance)
	zaehler.zuege += 1
	if _zustaende(f):     # Regeln des alten Kampfs (docs/entwurf/kerben-regeln.md 1–3): Gift, Brand, Blutung, Betäubung zu Zugbeginn
		_marke(f, "", M_GESCHLAGEN, 99)
		return false
	if int(f.gl.betaeubt) > 0:
		f.gl.betaeubt -= 1
		_marke(f, "", M_GESCHLAGEN, 99)
		m._say(m.fmt(m.ST_STUNNED, m.lang, [f.name(m.lang)]), f.id)
		return false
	f.gl.aufgestanden = bool(f.gl.get("am_boden", false))
	if f.gl.aufgestanden:     # 702 C wie alt (Mars._skip_to_choice): er steht auf und handelt gleich, nur ohne Platzwechsel
		f.gl.am_boden = false
		m._say(m.fmt(m.pick("MSG702_AUF" if m.sturz_zwischentext else "MSG702_RISES"), m.lang, [f.name(m.lang)]), f.id, null, 0, null, false, false, "RISES")
	f.gl.kerben = zug_kerben(int(f.gl.minus), bool(f.gl.gold_jetzt))
	f.gl.marken = []
	for i in int(f.gl.kerben):
		f.gl.marken.append(M_FREI)
	f.gl.gold_marke = bool(f.gl.gold_jetzt)
	if f.gl.gold_jetzt:
		f.gl.gold_jetzt = false
		m._say("", f.id, null, 0, null, false, false, "KERBE_GOLD")
	f.gl.minus = 0
	f.gl.frei = frei(tempo_held(f.b))
	return true


## Zustände wie im alten Kampf (Mars._skip_to_choice, _tick): zu Beginn des eigenen Zugs schaden Gift, Brand und Blutung, jeder
## Zustand zählt herunter, Betäubung kostet den Zug. true: der Zug fällt aus (betäubt, gefallen oder Kampf aus)
func _zustaende(f: RefCounted) -> bool:
	if not m.statuses or (f.status.is_empty() and f.stun_guard <= 0):
		return false
	return m._tick(f) or not f.standing() or m.outcome != "ONGOING"


## 930.7: die ersten [n] Kerben der Art [von] ("" jede, die nicht schon Asche ist) werden [zu]
func _marke(f, von: String, zu: String, n: int) -> void:
	var mk: Array = f.gl.get("marken", [])
	for i in mk.size():
		if n <= 0:
			return
		if (von == "" and mk[i] != M_GESCHLAGEN) or mk[i] == von:
			mk[i] = zu
			n -= 1


## 930.7: was der Kampfort von der Kerben zeigt, für jeden der Gruppe (mars.gd _say legt es jeder Meldung bei): Kerben [m],
## Art der Haltung [h], die vierte ist die Goldkerbe [f]
func bild() -> Dictionary:
	var out := {}
	for x in m.all:
		if x.side == "PARTY" and not (x.gl as Dictionary).is_empty():
			var h := String(x.gl.haltung) if String(x.gl.haltung) != "" else String(x.gl.get("haltung_plan", ""))
			out[x.id] = {"m": (x.gl.get("marken", []) as Array).duplicate(), "h": h, "f": bool(x.gl.get("gold_marke", false))}
	return out


## 930.7 (DESIGN-GLUT.md 7.3): Vorschau vor dem Bestätigen: wer in dieser Runde nacheinander zuschlägt, wenn [f] nach [p] spielt
## (Kennungen in Schlagfolge, ohne Würfel): erst der Held, dann je Gegner seine Antwort davor (Gegenschlag gegen jeden, der nah
## heran- oder zuschlägt; Wachschuss gegen jeden, der aus fern vorrückt), dann der Gegner; wer lauert, heilt oder Kraft gibt, schlägt nicht
func vorschau(f, p: Dictionary) -> Array:
	var out := []
	var tun := String(p.get("tun", WAFFE))
	var t = m.by_id(String(p.get("ziel", ""))) if p.has("ziel") else null
	if tun != WARTEN and tun != FLIEHEN and t != null and t.standing():
		out.append(f.id)
	var h := String(p.get("haltung", AUTO))
	h = haltung_mit(f, h, wuerfe_fuer(tun))
	var k := maxi(0, int(f.gl.kerben) - (0 if tun == WARTEN else _i("tun")) - maxi(0, int(p.get("vertiefen", 0))))
	for g in gegner():
		var gp: Dictionary = g.gl.plan if not (g.gl.plan as Dictionary).is_empty() else {"art": "schlag"}
		if String(gp.get("art", "")) in ["lauern", "heilen", "kraft", "rufen", "sammeln"]:
			continue
		var nahkampf: bool = String(g.b.get("art", "nah")) == "nah"
		var ab := ab(g, f)
		if g == t and tun != WARTEN and not (m.ZAUBER.has(tun) or _waffe(f).art == "fern"):
			ab = NAH     # der Held geht zu ihm
		if k > 0 and nahkampf and ((h == GEGENSCHLAG) or (h == WACHSCHUSS and ab > NAH)):
			out.append(f.id)
			k -= 1
		out.append(g.id)
	return out


## wie viele Wurfwaffen [tun] wirft (nur gefragt, wenn eine in der Hand ist)
func wuerfe_fuer(tun: String) -> int:
	return int(m._hw(tun).get("wuerfe", 2)) if tun == "H_ZWEI" else (1 if tun == WAFFE else 0)


## 930.7 (DESIGN-GLUT.md 7.2): Rest nach dem Tun, den das Daumenmenü verteilt (Vertiefen oder Haltung)
func rest_nach_tun(f) -> int:
	return maxi(0, int(f.gl.kerben) - _i("tun"))


## (6) Raum und Flucht Schritt 4 (Chef 09.12., 14:15; 13.12., 22:06/22:09): die gemeinsame Rechnung für Vorschau und Ausführung, ohne
## Wirkung. Was der Plan [p] von [f] kostet: Lösen (Regel 3), Weg zum Geisterplatz „hin“ in Feldern (je Feld kerbe_weg_schritte
## Schritte; erst die freien Felder, dann je Feld eine Kerbe, Regel 2, R1) oder Zurückweichen, Tun, Vertiefen, Rest in der Haltung;
## Ziele vom Geisterplatz, Sackgasse von dort (R3), bei der Flucht die Chance der Probe und wer nachsetzt (Regel 13).
## „reicht“ false: die Kerben reichen nicht (Bestätigen gesperrt)
func rechnung(f: Variant, p: Dictionary) -> Dictionary:
	var kerbe := int(f.gl.kerben)
	if p.has("pfeil"):     # K1-135: der Pfeilwechsel geht vorweg wie ein Trank, der Zug geht weiter
		return {"vorweg": _i("pfeil_wechseln"), "reicht": kann_pfeil_wechseln(f, String(p["pfeil"])), "weiter": true, "tun": 0}
	if p.has("nebenhand"):     # K1-165: ebenso der Griff in die Nebenhand; dazu, was er am Schutz ändert
		var g: Variant = f.beutelstueck(int(p["nebenhand"]))
		return {"vorweg": _i("nebenhand"), "reicht": nebenhand_grund(f, g) == "", "weiter": true, "tun": 0, "nehmen": g, "ablegen": f.nebenhand(), "schutz": m.nebenhand_schutz(f, g)}
	var wechsel := _i("pfeil_wechseln") if p.has("pfeil_vor") else 0     # K1-138: erst der Pfeilwechsel, dann Weg und Schuss (held_zug)
	kerbe = maxi(0, kerbe - wechsel)
	var frei_ := int(f.gl.frei)
	var tun := String(p.get("tun", WAFFE))
	var h := String(p.get("haltung", AUTO))
	if h == AUTO:
		h = vorschlag_haltung(f)
	var r := {"wechsel": mini(wechsel, int(f.gl.kerben)), "loesen": 0, "felder": 0, "frei": 0, "weg_kerben": 0, "pfad": PackedVector2Array(), "tun": 0, "vertiefen": 0,
		"halt": 0, "haltung": h, "reicht": true, "ziele": [], "sackgasse": false, "nachsetzen": [], "kein_weg": false}
	if wechsel > 0 and not kann_pfeil_wechseln(f, String(p["pfeil_vor"])):
		r["reicht"] = false
	var nahe := gegner().filter(func(g: RefCounted) -> bool: return g.standing() and ab(g, f) == NAH)
	var schnelle := nahe.filter(func(g: RefCounted) -> bool: return String(g.gl.get("tempo", "")) == "schnell")
	if tun == FLIEHEN:     # Regel 13: alle Kerben, die Probe; ein schneller naher Gegner setzt nach (außer der Kampf ist aus)
		r["flucht"] = true
		# (5a): dieselbe Rechnung wie die Ausführung (mars.gd flucht_vorschau): Fluchtprobe oder Durchbruch, Sperrer, Freischläger
		var fv: Dictionary = m.flucht_vorschau(f)
		r["chance"] = int(fv["chance"])
		r["sperrer"] = fv.get("sperrer", [])
		r["freischlag"] = (fv.get("schlaeger", []) as Array).map(func(s0: Dictionary) -> String: return String(s0["id"]))
		# Nachsetzen gilt, wenn die Flucht misslingt; wer dann schon als Sperrer frei geschlagen hat, setzt nicht noch nach
		var schon: Array = r["sperrer"] if bool(fv.get("moeglich", true)) and bool(Arena.w().get("durchbruch", {}).get("freischlag_beim_scheitern", true)) else []
		r["nachsetzen"] = schnelle.map(func(g: RefCounted) -> String: return g.id).filter(func(id: String) -> bool: return not id in schon)
		r["sackgasse"] = m._ebene_an() and not bool(fv.get("frei", true)) and bool(fv.get("moeglich", true))     # ohne Platz: kein Durchbruch, nur 0 %
		r["ziele"] = r["freischlag"].duplicate()     # in der Draufsicht hervorgehoben: wer frei schlägt (Sperrer zuerst)
		r["halt"] = 0
		return r
	var hin: Variant = p.get("hin")
	var zurueck_ := int(p.get("zurueck", 0))
	var bewegt: bool = (hin is Vector2 and (hin as Vector2).distance_to(Arena.punkt(m, f)) > Arena.GLEICH) or zurueck_ > 0
	if (bewegt or bool(p.get("loesen", false))) and not nahe.is_empty():
		if kerbe >= _i("loesen"):
			kerbe -= _i("loesen")
			r["loesen"] = _i("loesen")
			if h != WEHR:
				r["nachsetzen"] = schnelle.map(func(g: RefCounted) -> String: return g.id)
		elif bewegt:
			r["reicht"] = false
	var je := int(Arena.w()["kerbe_weg_schritte"])
	if hin is Vector2 and m._ebene_an():
		var pfad: PackedVector2Array = m._ebene().pfad(f, hin)
		var weit_weg: bool = (hin as Vector2).distance_to(Arena.punkt(m, f)) > Arena.GLEICH
		var steckt := pfad.is_empty()
		if not steckt and weit_weg:
			# Build 329 (Chef 15.12., 10:09 „ich kann da nicht hinter die Wölfe klicken, dass ich da irgendwie einen Durchbruch kriegen
			# kann“): der Weg der Wegsuche führte durch die Wölfe, an denen er steht; gegangen kam er keinen Schritt weit, und Befreien
			# galt nur ohne jeden Weg. Kommt er den Weg ohne Kerbengrenze nicht ans Ziel, zählt er als versperrt
			var alle := ceili(float(m._ebene().pfad_schritte(pfad)) / float(je) - Arena.GLEICH)
			var gp0: Array = m._ebene().geh_probe(f, pfad, alle, je)
			steckt = gp0[0] != Vector2.INF and (gp0[0] as Vector2).distance_to(pfad[pfad.size() - 1]) > Arena.GLEICH
		if steckt and weit_weg:
			# (5a) Befreien (Chef 14.12., 14:20): führt der Weg nur durch Feinde, bricht er durch, nach der Rechnung der Flucht
			var bv: Dictionary = m.befreien_vorschau(f, hin)
			if bool(bv["moeglich"]) and not bool(bv["frei"]):
				pfad = bv["pfad"]
				r["durchbruch"] = true
				r["chance"] = int(bv["chance"])
				r["sperrer"] = bv["sperrer"]
				r["freischlag"] = (bv["schlaeger"] as Array).map(func(s0: Dictionary) -> String: return String(s0["id"]))
				r["stoss"] = bv["stoss"]
				# wer vorher sicher frei schlägt (die Sperrer, auch beim Scheitern), setzt nicht noch nach (Chef 14.12., 13:54 „Einmal
				# zuschlagen“); wie bei der Flucht
				r["vorab"] = r["sperrer"] if bool(Arena.w().get("durchbruch", {}).get("freischlag_beim_scheitern", true)) else []
				r["nachsetzen"] = (r["nachsetzen"] as Array).filter(func(id: String) -> bool: return not id in r["vorab"])
		r["pfad"] = pfad
		if pfad.is_empty():
			r["kein_weg"] = true
			r["reicht"] = false
		else:
			var felder := ceili(float(m._ebene().pfad_schritte(pfad)) / float(je) - Arena.GLEICH)
			# 322.6 (Chef 14.12., 15:44 „laufen, soweit ich kann“; 15:49 „ich klicke dahin, dass dann meine Figur auch dahin läuft“):
			# reichen Kerben und freier Weg nicht bis zum Platz, geht er so weit sie reichen (wie beim Tipp auf einen Gegner); der
			# Durchbruch geht ganz oder gar nicht
			var leistbar := frei_ + kerbe / maxi(1, _i("schritt"))
			if felder > leistbar and not bool(r.get("durchbruch", false)):
				pfad = _pfad_bis(pfad, leistbar * je)
				r["pfad"] = pfad
				r["gekuerzt"] = true
				felder = leistbar
			if not bool(r.get("durchbruch", false)):
				# Chef 14.12., 15:49 („der läuft ja nur 2/3“): die Vorschau geht den Weg wie der Zug (ebene.gd geh_probe); hält ihn
				# unterwegs etwas an (eine Stellung, die nicht frei ist), zeigt sie, wo er wirklich steht, und zählt nur die Felder bis dahin
				var gp: Array = m._ebene().geh_probe(f, pfad, felder, je)
				if gp[0] != Vector2.INF and (gp[0] as Vector2).distance_to(pfad[pfad.size() - 1]) > Arena.GLEICH:
					pfad = _pfad_bis(pfad, int(gp[2]))
					r["pfad"] = pfad
					r["gekuerzt"] = true
					felder = int(gp[1])
			r["felder"] = felder
			r["frei"] = mini(frei_, felder)
			r["weg_kerben"] = (felder - r["frei"]) * _i("schritt")
			if int(r["weg_kerben"]) > kerbe:
				r["reicht"] = false
			kerbe = maxi(0, kerbe - int(r["weg_kerben"]))
			var ende: Vector2 = pfad[pfad.size() - 1] if pfad.size() > 0 else Arena.punkt(m, f)
			var fern: bool = m.ZAUBER.has(tun) or _waffe(f).art == "fern"     # wie held_zug: ohne Heranrücken trifft, wer fern wirkt
			for g: RefCounted in gegner():
				var st: Array = (r.get("stoss", {}) as Dictionary).get(g.id, [Vector2.INF])     # (5a) beiseitegedrückt: von dort
				if g.standing() and (fern or m._ebene().nah(f, g, ende, st[0])):
					r["ziele"].append(g.id)
			r["sackgasse"] = m._ebene().sackgasse_von(f, ende)
	elif zurueck_ > 0:     # R1 über das Daumenmenü: Felder über die freien hinaus kosten je eine Kerbe
		r["felder"] = zurueck_
		r["frei"] = mini(frei_, zurueck_)
		r["weg_kerben"] = maxi(0, zurueck_ - frei_) * _i("schritt")
		kerbe = maxi(0, kerbe - int(r["weg_kerben"]))
	var ziel_id := String(p.get("ziel", ""))
	var alle_kerben := false
	var t_ziel: Variant = m.by_id(ziel_id) if ziel_id != "" else null
	if tun != WARTEN and tun != WURF and t_ziel != null and not tun in OHNE_ZIEL and not hin is Vector2 and zurueck_ < 1 and not (m.ZAUBER.has(tun) or _waffe(f).art == "fern") \
			and m._ebene_an() and not m._ebene().nah(f, t_ziel):     # Heranrücken wie held_zug (Regel 2): freie Felder, dann je Feld ein Schritt bis auf eine Kerbe
		# Stoß (Chef 29.12.: „zu nah heißt kein Stoß, erst zurückweichen oder die Waffe wechseln“): kein Heranrücken, kein Tun
		if m._ebene().zu_nah(f, t_ziel) > 0.0:
			r["reicht"] = false
			r["zu_nah"] = true
			r["heran"] = false
			r["halt"] = kerbe
			return r
		var hr: Array = m._ebene().heran_felder(f, t_ziel, je, frei_ + ceili(float(maxi(0, kerbe - 1)) / float(maxi(1, _i("schritt")))))
		# Chef 14.12., 15:44 („wenn ich … laufen will, soweit ich kann, dann will ich doch laufen, soweit ich kann und nicht, dass das
		# Gerät dann aufhört zu laufen und mir irgendeine Kerbe reserviert“): kommt er nicht heran, läuft er mit allen Kerben
		if not bool(hr[1]):
			hr = m._ebene().heran_felder(f, t_ziel, je, frei_ + kerbe / maxi(1, _i("schritt")))
			alle_kerben = bool(hr[1])     # heran nur mit allen Kerben: er läuft hin, ohne Tun (wie held_zug)
		r["felder"] = int(hr[0])
		r["pfad"] = hr[2]
		r["frei"] = mini(frei_, int(hr[0]))
		r["weg_kerben"] = (int(hr[0]) - int(r["frei"])) * _i("schritt")
		kerbe -= int(r["weg_kerben"])
		if not bool(hr[1]):     # nicht heran: der Rest geht in die gewählte Haltung (held_zug; 322.6, Chef 14.12., 20:10: „nicht irgendwas
			# für irgendwelche komischen Wehren … zurückgehalten“), das Kerbholz zeigt ihn
			r["halt"] = kerbe
			r["heran"] = false
			return r
	if tun != WARTEN and ziel_id != "":
		var kosten := _i("kraft_schoepfen") if tun == "H_KRAFT" else tun_kosten(String(m.ZAUBER.get(tun, m.HANDLUNG.get(tun, ""))))
		var erreicht: bool = not hin is Vector2 or ziel_id in r["ziele"]
		if (hin is Vector2 or alle_kerben) and (not erreicht or kerbe < kosten):     # 322.6/15:44: er geht hin, so weit er kann; ohne Tun, der Rest in die Haltung
			r["ohne_tun"] = true
		elif not erreicht or kerbe < kosten:
			r["reicht"] = false
		else:
			r["tun"] = kosten
			kerbe -= kosten
			r["haltung"] = haltung_mit(f, h, wuerfe_fuer(tun))
			if (tun == WAFFE or tun == "Z_FUNKEN") and t_ziel != null:     # (7) Teil A: Trefferchance mit Deckung, vom Platz nach dem Weg
				var weg: PackedVector2Array = r["pfad"]
				r["treffer"] = treffer_vorschau(f, t_ziel, tun, weg[weg.size() - 1] if weg.size() > 0 else Vector2.INF)
			if tun == WAFFE or tun == "Z_FUNKEN":
				r["vertiefen"] = mini(maxi(0, int(p.get("vertiefen", 0))), kerbe)
				kerbe -= int(r["vertiefen"])
	r["halt"] = kerbe
	return r


## Mars.act im Kerbensystem: [plan] des Zugs von [f] (vorschlag), dann weiter bis zur nächsten Wahl der Gruppe
func handeln(f, plan: Dictionary) -> void:
	var angesagt: Array = m.flucht_offen.keys()     # 1589.2: Fluchten, die schon vor diesem Zug angesagt waren
	m._haltungen_enden(f)     # wie alt (Mars._perform): Beistand zählt, Auf Abstand, Schildwall und Griff enden am eigenen Zug
	if String(plan.get("tun", "")) == WURF:
		_wurf(f, plan)
	else:
		held_zug(f, plan)
	for k: String in angesagt:     # ein Zug der Gruppe nach der Ansage (Mars._next_turn); danach ist der Fliehende fort (gegner_zug)
		if m.flucht_offen.has(k):
			m.flucht_offen[k][1].erase(f.id)
	if not _wartet.is_empty() and _wartet[0] == f:
		_wartet.pop_front()
	if m.outcome != "ONGOING":
		return
	if _naechster():
		return
	gegner_zug()
	_neue_runde()


# ---------------------------------------------------------------- Ansage (Regel 15–17, 20, Abschnitt 5)

func planen() -> void:
	var P: Dictionary = w()["plan"]
	var T: Dictionary = w()["taeuschen"]
	var held = _held()
	for g in gegner():
		g.gl.taeuscht = false
		# 1589.2 (DESIGN-GEGNER.md 6) auch mit Kerben (Chef 08.12., 16:24 R4; ring_597 Kobold: „Flucht“ angesagt, dann großer Schlag):
		# wer flieht, sagt es an wie Mars.announce, die Ansage bleibt bis zu seinem Zug (gegner_zug)
		if m.arena_an and (m._flieht(g) or m._flucht_ansagen(g)):
			g.gl.plan = {}
			continue
		var p := {"gross": false, "art": "schlag"}
		var z: Variant = _ziel_waehlen(g)     # Chef 08.12., 22:50 „3A“: Ziel wie alt aus der Arena, auch Gefährten
		var gl := int(g.gl.kerben)
		var art: String = g.gl.art
		if art == "Goblin-Schamane":
			var verl := gegner().filter(func(x): return x != g and x.hp < float(P["schamane_heilen_unter"]) * x.max_hp)
			if not verl.is_empty() and m.dice.randf() < float(P["schamane_heilen"]):
				p.art = "heilen"
			elif gegner().any(func(x): return x != g) and m.dice.randf() < float(P["schamane_kraft"]):
				p.art = "kraft"
				p.gross = true
			else:
				p.art = "stab"
		elif _hat_netz(g) and ab(g, z) > NAH and _netz_lohnt(g, z):
			p.art = "netz"
			p.gross = true
		elif art == "Kobold" and ab(g, z) > NAH and not g.gl.gereizt and aktion_fern(z) == "":
			# 322.5 (Chef 15.12., 10:19 „Dann sollen sie mal lauern, aber ich hoffe, die lauern nicht, wenn ich Fernkämpfer bin und sie
			# einfach abschlachte, dass sie dann schon kommen“): jeden Zug, solange das Ziel zu ihm hin muss; nicht gegen Schützen und
			# Zauberer, nicht mehr, sobald ein Schuss oder Zauber einen der Gruppe traf (gereizt, held_schlag)
			p.art = "lauern"
		elif art == "Riesenfledermaus":
			p.art = "sturz"
		elif art == "Grak" and gl >= _i("gross_kosten") and _grak_waehlt(g, p):
			pass     # Hilfe rufen oder Kraft sammeln (Chef 08.12., 22:50 „5 Rat“)
		elif String(g.b.get("art", "nah")) != "nah":
			p.gross = gl >= _i("gross_kosten") and g.gl.anfuehrer and m.dice.randf() < float(P["gross_fern"])
			p.art = "anlegen" if p.gross else "schuss"
		else:
			p.gross = g.gl.anfuehrer and gl >= _i("gross_kosten") and (g.gl.boss or m.dice.randf() < float(P["gross_nah"])) \
					and m.dice.randf() < float(P["gross_nah_halb"])
			if p.gross and art == "Krogg" and gl >= int(P["prankenhieb_kosten"]) and m.dice.randf() < float(P["prankenhieb"]):
				p.art = "prankenhieb"
		var Ms = m.get_script()
		# Anspringen (Chef 08.12., 22:50 „4A“; DESIGN-AKTIONSPUNKTE 340): der große Schlag von Wolf und Grimmzahn heißt Anspringen und reißt um
		p.springt = art in (w().get("anspringen_arten", []) as Array) and String(p.art) == "schlag"
		if p.springt and Ms.test_gegnerzug == "pounce" and gl >= _i("gross_kosten"):     # 1020.2 C wie alt (Mars._pick_intent)
			Ms.test_gegnerzug = ""
			Ms.test_erzwungen.append("pounce")
			p.gross = true
		if Ms.test_gegnerzug == "heavy" and Ms.art_of(g.monster) == Ms.GRAK:     # 1020.2 C, 949: der Probekampf erzwingt Graks großen Schlag auch mit Kerben
			Ms.test_gegnerzug = ""
			Ms.test_erzwungen.append("heavy")
			p.art = "schlag"
			p.gross = true
		if Ms.test_gegnerzug == "paw" and Ms.art_of(g.monster) == Ms.KROGG and gl >= int(P["prankenhieb_kosten"]):     # 1603 wie alt (Mars._pick_intent)
			Ms.test_gegnerzug = ""
			Ms.test_erzwungen.append("paw")
			p.art = "prankenhieb"
			p.gross = true
		p.zeigt_gross = p.gross
		if art in T["arten"] and g.gl.anfuehrer and p.art in ["schlag", "schuss", "anlegen"] and m.dice.randf() < float(T["anteil"]):
			g.gl.taeuscht = true
			p.zeigt_gross = not p.gross
		p.ziel = z.id if z != null else (held.id if held != null else "")
		g.gl.plan = p
		g.gl.verlust_seit_ansage = 0     # Regel 19 Taumeln (1352a A): Verlust seit dieser Ansage
		m.intents[g.id] = [_absicht(p, bool(g.gl.kraft), String(g.monster.id)), [p.ziel]]     # Bild der alten Ansage, bis Stufe 3 sie nach der Lesestufe zeichnet


## Riesenspinne (Chef 29.12.: „es macht keinen Sinn, nur Netze zu werfen, wenn ich vorstehe, ohne anzugreifen … Weil wenn sie mich nicht
## näher ranziehen kann, was bringt das Ganze?“): sie wirft das Netz auf [z] nicht, wenn er sie schon erreicht (weiter zieht es nicht)
## oder ihr letztes Netz ihn nicht näher brachte, er seitdem noch am selben Punkt steht und sie seitdem nicht gebissen hat (gl.netz_leer:
## Name und Punkt); dann geht sie heran, notfalls um ihn herum (_sucht_herum), und beißt. Kam sie auch so nicht näher (gl.heran_fest:
## beide Punkte), wirft sie, bis einer der beiden anders steht
func _netz_lohnt(g: RefCounted, z: RefCounted) -> bool:
	if not spinne_biss or g.gl.get("heran_fest", []) == [Arena.punkt(m, g), Arena.punkt(m, z)]:
		return true
	return ab(z, g) > NAH and g.gl.get("netz_leer", []) != [String(z.id), Arena.punkt(m, z)]


## Ziel eines Gegners (Chef 08.12., 22:50 „3A“) wie im alten Kampf (Mars.announce): die Arena wählt nach der Denkweise
## (DESIGN-GEGNER.md 2, 3), sonst einer der Erreichbaren; steht nur der Held, ist er es ohne Würfel
func _ziel_waehlen(g: RefCounted) -> Variant:
	var z: Variant = Arena.ziel(m, g, String(m.arena_ziel.get(g.id, ""))) if m.arena_an else null
	if z == null:
		var r: Array = m.targets(g).filter(func(x: RefCounted) -> bool: return x.side == "PARTY" and x.standing())
		if not r.is_empty():
			z = r[0] if r.size() == 1 else m.dice.pick(r)
	if z == null:
		z = _held()
	if z != null:
		m.arena_ziel[g.id] = z.id
	return z


## das angesagte Ziel von [g], solange es steht; sonst der Held
func _ziel_von(g: RefCounted) -> Variant:
	var t: Variant = m.find(String((g.gl.get("plan", {}) as Dictionary).get("ziel", "")))
	return t if t != null and t.side == "PARTY" and t.standing() else _held()


## Graks Züge neben dem Schlag (Chef 08.12., 22:50 „5 Rat“; DESIGN-AKTIONSPUNKTE 356): Hilfe rufen (einmal, solange ein Platz frei
## ist) und Kraft sammeln (unter halbem Leben), im Los wie im alten Kampf (werte.json „absichten“ je_art, Bedingungen Mars._absicht_gilt)
## gegen den Schlag. true: [p] ist einer der beiden. Gewürfelt wird nur, wenn einer zur Wahl steht
func _grak_waehlt(g: RefCounted, p: Dictionary) -> bool:
	var e: Variant = BrsKampf.w().get("absichten", {}).get("je_art", {}).get(String(g.monster.id), [])
	if not (e is Array):
		return false
	var lose := {"call": 0, "gather": 0}
	var alle := 0
	for x: Array in e:
		var name := String(x[0])
		if name == "heavy":
			alle += int(x[1])
		elif lose.has(name) and m._absicht_gilt(g, String(x[2])) and not (name == "call" and bool(g.gl.get("gerufen", false))):
			lose[name] += int(x[1])
			alle += int(x[1])
	if int(lose.call) + int(lose.gather) == 0:
		return false
	var z: float = m.dice.randf() * alle
	if z < int(lose.call):
		p.art = "rufen"
	elif z < int(lose.call) + int(lose.gather):
		p.art = "sammeln"
	else:
		return false
	return true


## Die Ansage im Bild des alten Kampfs (kampf_ui.gd _draw_intents), nach dem, was sie zeigt; nie brechbar über Schaden wie im
## alten Kampf (Brechen ist Regel 19)
## [kraft]: der Schamane gab ihm Kraft, sein Schlag wird groß mit Ring, die Ansage zeigt ihn (R3, Chef 08.12., 16:24: „jeder Angriff
## sichtbar“)
func _absicht(p: Dictionary, kraft := false, g_art := "") -> Dictionary:
	var a: Dictionary
	match "kraft_erhalten" if kraft else String(p.art):
		"kraft_erhalten":
			a = m.I_HEAVY
		"netz":
			a = m.I_WEB
		"lauern":     # Chef 15.12., 10:17: Kobolde knurren nicht; der Wolf knurrt (Jungwolf, mars.gd), der Kobold lauert
			a = m.I_LURK
		"heilen", "kraft", "sammeln":
			a = m.I_GATHER
		"rufen":
			a = m.I_CALL
		"sturz":
			a = m.I_BITE
		"prankenhieb":     # wie alt (Mars._pick_intent): das Bild spielt daran Kroggs Pranke (figur.gd 3737, aufschlag_2024)
			a = m.I_PAW
		"anlegen", "schuss":     # Jena 16.12. (Chef 10:45 „130 ja“): der Schütze sagt „Anlegen“ oder „Schuss“ an, nicht „Schwerer Hieb“ oder „Hieb“
			a = (m.I_AIM if p.zeigt_gross else m.I_SHOT).duplicate()
			if p.zeigt_gross:     # der große Schuss kommt mit Ring (Regel 16), wie das Anspringen unten
				a.ring = true
				a.strong = true
		_:
			a = (m.I_POUNCE if bool(p.get("springt", false)) else m.I_HEAVY) if p.zeigt_gross else m.I_SLASH
			if not p.zeigt_gross:     # einfacher Angriff je Art aus werte.json „absichten“ „grund_je_art“ (Wolf: Biss), sonst „Hieb“
				var gn = m.get("I_" + String(BrsKampf.w().get("absichten", {}).get("grund_je_art", {}).get(String(g_art), "")).to_upper())
				if gn != null:
					a = gn
	a = a.duplicate()
	if bool(p.get("springt", false)) and p.zeigt_gross:     # der Sprung kommt mit Ring wie jeder große Schlag (Regel 16)
		a.ring = true
		a.strong = true
	if not kraft and String(p.art) in ["heilen", "kraft"]:     # der Schamane heilt oder stärkt einen anderen: eigener Tipp (marstips.gd), Name und Bild bleiben
		a.tipp = {"heilen": "segen", "kraft": "kraft"}[String(p.art)]
	a.breakable = false
	a.break_any = false
	a.kerbe = p.duplicate()
	return a


## Abschnitt 5: (groß, Art) so, wie [held] die Ansage von [g] sieht; Art null auf Stufe 0; 1366 (1288b A Regel 1): die Größe erst ab
## „groesse_ab“, darunter zeigt auch ein großer Schlag nur „!“
func gesehen(g) -> Array:
	var p: Dictionary = g.gl.plan if not (g.gl.plan as Dictionary).is_empty() else {"gross": false, "art": "schlag", "zeigt_gross": false}
	var st := int(g.gl.stufe_lesen)
	var gross: bool = (p.gross if st >= 3 else p.zeigt_gross) and st >= int(w()["lesen"]["groesse_ab"])
	return [gross, p.art if st >= 1 else null]


## Lesestufe dieser Ansage (Bild, Stufe 3)
func stufe_der_ansage(g) -> int:
	return int(g.gl.stufe_lesen)


# ---------------------------------------------------------------- Vorschlag (Bedienung 7.1, Autopilot)

## Tun aus der Ferne: Funkenpfeil, solange Mana reicht, sonst die Fernwaffe; "" ohne
func aktion_fern(f) -> String:
	var z: Dictionary = BrsKampf.w()["zauber"]["Funkenpfeil"]
	if "Z_FUNKEN" in f.zauber and f.sp >= int(z["kosten"]):
		return "Z_FUNKEN"
	return WAFFE if _waffe(f).art == "fern" and f.wuerfe() != 0 else ""


func _waffe(f) -> Dictionary:
	var W := BrsKampf.w()
	var wf: Variant = f.weapon()
	var zweite: bool = f.zweite()     # wie alt (Mars._brs_waffe): die gezogene Zweitwaffe mit ihrer eigenen Gruppe
	var gr := BrsKampf.waffe_held(f.b, wf if wf != null else f.hero.main, zweite)
	var wd: Dictionary = W["waffen"].get(gr, W["waffen"]["Faustkampf"]).duplicate()
	wd.gruppe = gr
	wd.zweite = zweite
	return wd


## 7.1: Haltung, die die Bedienung vorschlägt: gegen einen gesehenen großen Schlag (nicht Prankenhieb, nicht Kraft sammeln) oder
## gesammelte Kraft Wehr; gegen einen Schützen aus fern oder weit Wehr (930.5); sonst mit Fernkampf Wachschuss (Wehr, wenn alle nah
## sind), mit Nahkampf Gegenschlag
func vorschlag_haltung(f) -> String:
	for g in gegner():
		var s := gesehen(g)
		if (s[0] and s[1] != "prankenhieb" and s[1] != "kraft") or g.gl.kraft:
			return WEHR
	if gegner().any(func(g: RefCounted) -> bool: return String(g.b.get("art", "nah")) == "fern" and ab(g, f) > NAH):
		return WEHR
	if aktion_fern(f) != "":
		return WACHSCHUSS if gegner().any(func(g: RefCounted) -> bool: return ab(g, f) > NAH) else WEHR
	return GEGENSCHLAG


## Ziel des Vorschlags: nah zuerst (Anführer, dann wer am wenigsten Leben hat), sonst der Schamane (mit Fernkampf), sonst der nächste
func vorschlag_ziel(f):
	var l := gegner().filter(func(g): return g.angreifbar())
	if l.is_empty():
		return null
	var nah := l.filter(func(g: RefCounted) -> bool: return ab(g, f) == NAH)
	if not nah.is_empty():
		var bn = nah[0]
		for g in nah:
			if _vor(g.gl.herr != null, g.hp, bn.gl.herr != null, bn.hp):
				bn = g
		return bn
	var sch := l.filter(func(g): return g.gl.art == "Goblin-Schamane")
	if not sch.is_empty() and aktion_fern(f) != "":
		return sch[0]
	var best = l[0]
	for g in l:
		if ab(g, f) < ab(best, f) or (ab(g, f) == ab(best, f) and g.gl.herr == null and best.gl.herr != null):
			best = g
	return best


## Reihenfolge wie Python min(key=(Begleiter, Leben)): zuerst Anführer, dann weniger Leben; bei Gleichstand der erste
static func _vor(a_begl: bool, a_hp: int, b_begl: bool, b_hp: int) -> bool:
	if a_begl != b_begl:
		return not a_begl
	return a_hp < b_hp


static var spinne_biss := true     # nur Gegenprobe des Tests tests/spinne_biss.gd: aus wirft die Spinne wie zuvor aus fern immer Netze
## nur für die Gegenprobe des Kerntests tests/vorschlag_wirkung.gd: aus gibt den Vorschlag ohne Blick auf die Wirkung (im Spiel immer an)
static var vorschlag_wirkung := true


## Der Zug, den die Bedienung vorschlägt (ein Tipp auf den Gegner, 7.1) und den der Autopilot spielt; [politik] „N“: alle übrige
## Kerben ins Tun (Rechnung). Plan: {tun, ziel, loesen, vertiefen, haltung}. Bello 25.12. (Grimmzahn Lage 1 und 2): bewirkt der
## Zug nach der eigenen Rechnung nichts (kein Schritt beim Heranrücken oder Trefferchance 0), weicht er aus (_ausweichen); sonst
## bleibt er, wie vorschlag_roh ihn nennt
func vorschlag(f, politik := "S") -> Dictionary:
	var p := vorschlag_roh(f, politik)
	if not vorschlag_wirkung or not wirkungslos(f, p):
		return p
	var q := _ausweichen(f, p)
	return p if q.is_empty() else q


## ob der Plan [p] nach der Rechnung nichts bewirkt: ein Angriff mit Trefferchance 0 (volle Deckung) oder ein Heranrücken, das
## keinen Schritt geht. Züge ohne Gegner als Ziel (Warten, Zauber auf sich) und zu wenig Kerben zählen nicht dazu
func wirkungslos(f: Variant, p: Dictionary) -> bool:
	var t: Variant = m.by_id(String(p.get("ziel", "")))
	if t == null or t.side == f.side or not m._ebene_an():
		return false
	var r := rechnung(f, p)
	if r.has("treffer"):
		return int((r["treffer"] as Dictionary)["chance"]) <= 0
	if int(r["tun"]) > 0:     # übrige Zauber rechnet der alte Kampf: wirkungslos nur bei voller Deckung, vom Platz nach dem Weg
		var nach: PackedVector2Array = r["pfad"]
		var von: Vector2 = nach[nach.size() - 1] if nach.size() > 0 else Vector2.INF
		return m.ZAUBER.has(String(p.get("tun", WAFFE))) and bool((m._ebene().treffer_lage(f, t, von)[1] as Dictionary).get("voll", false))
	if r.get("heran", true) == false or bool(r.get("ohne_tun", false)):
		var weg: PackedVector2Array = r["pfad"]
		return weg.is_empty() or weg[weg.size() - 1].distance_to(weg[0]) <= Arena.GLEICH
	return false


## ob [c] ein Zauber ist, der einem Gegner aus der Ferne schadet: nach den Daten (werte.json „zauber“ mit „schaden“) und dem Ziel
## des Zaubers (Mars.ZAUBER_ZIEL), nicht nach Namen
func fernzauber(c: String) -> bool:
	return m.ZAUBER_ZIEL.get(c, "") == "FOE" and (BrsKampf.w()["zauber"].get(String(m.ZAUBER.get(c, "")), {}) as Dictionary).has("schaden")


## Ausweg aus dem wirkungslosen Plan [p], in dieser Reihenfolge: ein wirksamer Zauber (gegen Wölfe kein Feuer wie 705a B), ein
## Platz, von dem der Zug mit Trefferchance über 0 trifft, der Durchbruch; {} ohne Ausweg. Die Plätze liegen in
## ausweich_richtungen Richtungen (werte.json „kerbe“ „vorschlag“) um den Helden, so weit freie Felder und Kerben reichen
func _ausweichen(f: Variant, p: Dictionary) -> Dictionary:
	var nl := int(p.get("vertiefen", 0))
	var t: Variant = m.by_id(String(p["ziel"]))
	var ziele: Array = [t] + gegner().filter(func(g: RefCounted) -> bool: return g.angreifbar() and g != t)
	var scheu: bool = f.hp * 2 >= f.max_hp and gegner().any(func(g: RefCounted) -> bool: return g.monster != null and m.art_of(g.monster) == m.WOLF)
	for c: String in f.zauber:
		if not fernzauber(c) or m.blocked(f, c) != null or (scheu and m._feuer(c)):
			continue
		for g: RefCounted in ziele:
			var q := {"tun": c, "ziel": g.id, "vertiefen": nl, "haltung": AUTO}
			if int(rechnung(f, q)["tun"]) > 0 and not wirkungslos(f, q):
				return q
	var tun := String(p.get("tun", WAFFE))
	var von: Vector2 = Arena.punkt(m, f)
	# Stoß (Chef 29.12.: „erst zurückweichen oder die Waffe wechseln“): zu nah weicht er gerade so weit zurück, dass der Stoß ankommt
	# (Rechnung wie jedes Gehen: Lösen, freie Felder, Kerben); geht das nicht, nimmt er die zweite Waffe, sonst weicht er ohne Stoß
	# zurück, so weit er kommt; geht auch das nicht, bleibt der Plan
	var zn: float = m._ebene().zu_nah(f, t) if tun == WAFFE else 0.0
	if zn > 0.0:
		var weg := (von - Arena.punkt(m, t)).normalized()
		var q := {"tun": tun, "ziel": t.id, "hin": von + weg * zn, "vertiefen": nl, "haltung": AUTO}
		var r := rechnung(f, q)
		if not bool(r["kein_weg"]) and bool(r["reicht"]) and int(r["tun"]) > 0:
			return q
		if kann_wechseln(f):
			return {"tun": WARTEN, "wechsel": true, "haltung": AUTO}
		if not bool(r["kein_weg"]) and (r["pfad"] as PackedVector2Array).size() > 1:
			return {"tun": WARTEN, "hin": q["hin"], "haltung": AUTO}
		return {}
	var n := int(w()["vorschlag"]["ausweich_richtungen"])
	var weit := int(f.gl.frei) + int(f.gl.kerben) / maxi(1, _i("schritt"))
	var platz := {}
	var platz_chance := 0
	var ohne_chance: bool = m.ZAUBER.has(tun) and tun != "Z_FUNKEN"     # Zauber ohne eigene Trefferrechnung (rechnung): der nächste Platz ohne volle Deckung
	var durch := {}
	var durch_chance := 0
	for k: int in range(1, weit + 1):     # nah zuerst: bei gleicher Chance gewinnt der kürzere Weg
		for i: int in n:
			var hin := von + Vector2.from_angle(TAU * float(i) / float(n)) * float(k) * feld_ebene_m()
			var q := {"tun": tun, "ziel": t.id, "hin": hin, "vertiefen": nl, "haltung": AUTO}
			var r := rechnung(f, q)
			if bool(r["kein_weg"]):
				continue
			if bool(r.get("durchbruch", false)):
				if int(r["chance"]) > durch_chance:
					durch_chance = int(r["chance"])
					durch = {"tun": WARTEN, "hin": hin, "haltung": AUTO}
			elif ohne_chance:
				if platz.is_empty() and bool(r["reicht"]) and int(r["tun"]) > 0 and not wirkungslos(f, q):
					platz = q
			elif bool(r["reicht"]) and r.has("treffer") and int((r["treffer"] as Dictionary)["chance"]) > platz_chance:
				platz_chance = int((r["treffer"] as Dictionary)["chance"])
				platz = q
	return platz if not platz.is_empty() else durch


## der Vorschlag ohne Blick auf die Wirkung (Stand vor Bello 25.12.; ihn nennt vorschlag in allen Fällen, in denen der Zug wirkt)
func vorschlag_roh(f, politik := "S") -> Dictionary:
	var z: Dictionary = BrsKampf.w()["zauber"]
	var t = vorschlag_ziel(f)
	var nl := 99 if politik == "N" else 0
	# Regeln des Autopiloten (Mars._auto_order; Chef 08.12., 17:1x): Kraft schöpfen in Not (870.5), 705a B gegen Wölfe kein Feuer,
	# solange der Held über halbem Leben ist, dann ein anderer Zauber auf den Anführer
	if "H_KRAFT" in m.moves(f) and m.blocked(f, "H_KRAFT") == null and f.hp < f.max_hp * float(m._hw("H_KRAFT").get("unter", 0.5)):
		return {"tun": "H_KRAFT", "ziel": f.id, "haltung": AUTO}
	if "Z_BANN" in f.zauber and runde == 1 and m.blocked(f, "Z_BANN") == null:     # Sperre wie die Bedienung: Mana, einmal je Kampf
		return {"tun": "Z_BANN", "ziel": f.id, "haltung": AUTO}
	if "Z_WUND" in f.zauber and f.hp < f.max_hp * float(z["Wundsegen"]["heilen_unter"]) and m.blocked(f, "Z_WUND") == null:     # dazu 1292 A: die Segen je Kampf
		return {"tun": "Z_WUND", "ziel": f.id, "haltung": AUTO}
	if t == null:
		return {"tun": WARTEN, "haltung": AUTO}
	var fa := aktion_fern(f)
	var scheu: bool = f.hp * 2 >= f.max_hp and gegner().any(func(g): return g.monster != null and m.art_of(g.monster) == m.WOLF)
	if scheu and fa != "" and fa != WAFFE and m._feuer(fa):     # 705a B
		fa = WAFFE if _waffe(f).art == "fern" else ""
		for c in ["Z_ARKAN", "Z_GLEISS"]:
			if c in m.moves(f) and m.blocked(f, c) == null:
				fa = c
				break
		var lw = m._anfuehrer(gegner().filter(func(g): return g.angreifbar()))
		if fa != "" and lw != null:
			t = lw
	if fa != "":
		var nahe := gegner().filter(func(g: RefCounted) -> bool: return ab(g, f) == NAH)
		var loesen: bool = not nahe.is_empty() and nahe.all(func(g): return g.gl.tempo == "langsam") and int(f.gl.kerben) >= 2 and int(f.gl.frei) >= 1
		return {"tun": fa, "ziel": t.id, "loesen": loesen, "vertiefen": nl, "haltung": AUTO}
	return {"tun": WAFFE, "ziel": t.id, "vertiefen": nl, "haltung": AUTO}


## Ein Befehl der Knopfzeile des alten Kampfs als Plan, bis Stufe 2 die Bedienung baut (7.5: Angriff, Können, Tasche bleiben, Abwehr
## wird Wehr, Flucht bleibt): der Rest geht in die vorgeschlagene Haltung
func plan_aus(f, o: Array) -> Dictionary:
	match String(o[0]):
		"attack":
			return {"tun": WAFFE, "ziel": String(o[1]), "haltung": AUTO}
		"use":
			var t = o[2] if o.size() > 2 and o[2] != null else f.id
			return {"tun": String(o[1]), "ziel": String(t), "haltung": AUTO}
		"drink":
			return {"tun": WARTEN, "trank": String(o[1]), "trank_ziel": String(o[2]), "haltung": AUTO}
		"throw":     # Kerben an (Chef 08.12., 16:24 R4): der Wurf war unbekannt und wurde zum Waffenhieb
			return {"tun": WURF, "ding": String(o[1]), "ziel": String(o[2]), "haltung": AUTO}
		"flee":
			return {"tun": FLIEHEN}
		"guard", "wait":
			return {"tun": WARTEN, "haltung": WEHR}
		"swap":
			return {"tun": WARTEN, "tausch": o[1], "haltung": AUTO}
		"arrow":     # K1-135: nur für die Vorschau (rechnung), ausgeführt wird er vorweg (pfeil_vorweg)
			return {"tun": WARTEN, "pfeil": String(o[1])}
		"nebenhand":     # K1-165: nur für die Vorschau, ausgeführt wird er vorweg (nebenhand_vorweg)
			return {"tun": WARTEN, "nebenhand": int(o[1])}
		"draw":     # 1275: über mars.act geht der Wechsel vorweg (waffe_vorweg); hier nur, falls ein Plan ihn trägt
			waffe_vorweg(f)
			return {"tun": WARTEN, "haltung": AUTO}
	return vorschlag(f)


## Wurf als Tun wie im alten Kampf (Mars._throw: Verbrauch, trifft immer, Wirkung nach Alchemie, Feuer setzt in Brand); kostet das
## Tun, der Rest geht in die Haltung
func _wurf(f, p: Dictionary) -> void:
	var kerbe := int(f.gl.kerben)
	var t = m.by_id(String(p.get("ziel", "")))
	var ding := String(p.get("ding", ""))
	var kosten := _i("tun")
	if t == null or not t.standing() or kerbe < kosten or int(m.potions.get(ding, 0)) <= 0 or not (t in m.throw_targets(ding)):
		_setze_haltung(f, kerbe, String(p.get("haltung", AUTO)))
		return
	_marke(f, M_FREI, M_TUN, kosten)
	m._throw(f, ding, t)
	if m.outcome == "ONGOING":
		_setze_haltung(f, kerbe - kosten, String(p.get("haltung", AUTO)))


## 1266 (Befund Sokrates 15.11.: Trank über die Tasche beendete den Zug, gegen Regel 10 „Trank, Schlag und eine Haltung gehen in
## einem Zug“): der Trank aus der Tasche wirkt sofort, kostet seine Kerbe, und der Zug geht weiter (Tun und Haltung bleiben wählbar);
## einer je Zug. Alt: Battle.kt useItem (576–595) kostete den ganzen Zug. false: kein Trank möglich
func kann_trinken(f) -> bool:
	return not bool(f.gl.get("trank_genommen", false)) and int(f.gl.kerben) >= _i("trank")


func trank_vorweg(f, item: String, ziel) -> bool:
	if not kann_trinken(f):
		return false
	f.gl.kerben = int(f.gl.kerben) - _i("trank")
	f.gl.trank_genommen = true
	_marke(f, M_FREI, M_GESCHLAGEN, _i("trank"))
	m._drink(f, item, ziel if ziel != null else f)
	return true


## 1275 (Fremdprüfung Homer 15.11., 10:58, Regel 5: „Platztausch in der eigenen Reihe kostet den freien Schritt“): der Tausch über die
## Knopfzeile beendete den Zug (plan_aus „swap“ → warten). Jetzt sofort, kostet den freien Schritt (frei 0), danach Weg, Tun und
## Haltung wie sonst; [mit_waffe] wechselt dabei die Waffe (Regel 10). Alt: Skirmish.kt 519, Tausch und Wechsel setzten nur moved, der Zug ging weiter
func kann_tauschen(f: RefCounted) -> bool:
	return int(f.gl.get("frei", 0)) > 0 and not bool(f.gl.get("aufgestanden", false))     # 702 C: nach dem Aufstehen kein Platzwechsel


func tausch_vorweg(f: RefCounted, to: Vector2i, mit_waffe := false) -> bool:
	if not kann_tauschen(f) or to == f.place:
		return false
	f.gl.frei = 0
	var w := mit_waffe and kann_wechseln(f)
	f.moved = false     # _perform prüft wie im alten Kampf, dass noch nicht getauscht ist; der freie Schritt zählt hier
	m.haltung_bleibt = true
	m._perform(f, ["swap", to, w])
	m.haltung_bleibt = false
	f.moved = true
	if w:
		f.gl.gewechselt = true
	return true


## 1275 (Regel 10: „Kleines frei: Waffe wechseln … einmal je Zug“): plan_aus kannte „draw“ nicht, der Wechsel spielte den Vorschlag,
## also einen Angriff. Jetzt frei, einmal je Zug, der Zug geht weiter
func kann_wechseln(f: RefCounted) -> bool:
	return not bool(f.gl.get("gewechselt", false)) and f.kann_ziehen()


func waffe_vorweg(f: RefCounted) -> bool:
	if not kann_wechseln(f):
		return false
	f.gl.gewechselt = true
	m._draw(f)
	return true


## K1-135 (Chef 01.01.: „im Köcher was austauschen … Pfeil wechseln kostet eine Kerbe“): kein Waffenwechsel, darum so oft, wie Kerben da
## sind. Nicht für die Art, die schon eingelegt ist, und nicht für eine, die im Köcher fehlt. Das Nachlegen einer leeren Art bleibt
## frei (mars.gd verbrauche)
func kann_pfeil_wechseln(f: RefCounted, id: String) -> bool:
	return int(f.gl.kerben) >= _i("pfeil_wechseln") and id in f.pfeilarten() and id != f.pfeilart()


func pfeil_vorweg(f: RefCounted, id: String) -> bool:
	if not kann_pfeil_wechseln(f, id):
		return false
	f.gl.kerben = int(f.gl.kerben) - _i("pfeil_wechseln")
	_marke(f, M_FREI, M_GESCHLAGEN, _i("pfeil_wechseln"))
	f.pfeil = id
	m._say("", f.id, null, 0, null, false, false, "KERBE_PFEIL")
	return true


## K1-165 (Chef 02.01.: „Oder hole ich mir die aus der Tasche? Die dürfte ich auch nur nehmen können, wenn ich keinen Zweihänder habe.“):
## warum [f] das Stück [g] aus seinem Beutel jetzt nicht in die Nebenhand nehmen kann; "": er kann. Maß für die freie Hand ist
## schild_in_hand (alle Bögen und Armbrüste sind zweihändig, so auch figur.gd fackel_frei). So oft, wie Kerben da sind
func nebenhand_grund(f: RefCounted, g: Variant) -> String:
	if f.traeger == null or g == null:
		return "fehlt"
	if not f.schild_in_hand():
		return "haende"
	if not f.traeger.kann_tragen(g):
		return "stufe"
	if Abnutzung.defekt(g):
		return "defekt"
	return "" if int(f.gl.kerben) >= _i("nebenhand") else "kerbe"


func nebenhand_vorweg(f: RefCounted, uid: int) -> bool:
	var g: Variant = f.beutelstueck(uid)
	if nebenhand_grund(f, g) != "":
		return false
	f.gl.kerben = int(f.gl.kerben) - _i("nebenhand")
	_marke(f, M_FREI, M_GESCHLAGEN, _i("nebenhand"))
	m.nebenhand_nehmen(f, g)
	return true


## Was der Held in seinem Zug als Haltung wählen kann (Regel 7: Gegenschlag mit Nahkampfwaffe, Wachschuss mit Fernwaffe oder
## Angriffszauber mit Mana, Wehr immer)
func haltungen(f) -> Array:
	var out := []
	if aktion_fern(f) == "":
		out.append(GEGENSCHLAG)
	else:
		out.append(WACHSCHUSS)
	out.append(WEHR)
	return out


## bringt der Wachschuss etwas? Er wartet auf Gegner, die vorrücken: stehen alle schon nah, fällt kein Schuss
func wacht_lohnt(f) -> bool:
	return aktion_fern(f) != "" and gegner().any(func(g: RefCounted) -> bool: return ab(g, f) > NAH)


# ---------------------------------------------------------------- Zug des Helden (Regel 1–14)

## Haltung [h] (AUTO: der Vorschlag), wie sie nach [werfe] weiteren Würfen gilt: ist die letzte Wurfwaffe fort, gibt es bis zum
## nächsten eigenen Zug nichts zu werfen und nichts zu schlagen (mars.gd leere_ablegen), die Kerben warten in der Wehr
func haltung_mit(f, h: String, werfe := 0) -> String:
	if h == AUTO:
		h = vorschlag_haltung(f)
	if f.wuerfe() >= 0 and f.wuerfe() <= werfe and aktion_fern(f) in ["", WAFFE]:
		return WEHR
	return h


func _setze_haltung(f, rest: int, h: String) -> void:
	f.gl.bereit = maxi(0, rest)
	f.gl.haltung = haltung_mit(f, h)
	var mk: Array = f.gl.get("marken", [])     # 930.7: was nicht in der Haltung wartet, ist verbraucht
	var n := int(f.gl.bereit)
	for i in range(mk.size() - 1, -1, -1):
		if mk[i] == M_GESCHLAGEN:
			continue
		mk[i] = M_HALT if n > 0 else M_GESCHLAGEN
		n -= 1
	if f.gl.bereit > 0 and f.gl.haltung != "":
		m._say("", f.id, null, 0, null, false, false, "KERBE_HALTUNG_" + String(f.gl.haltung).to_upper())


## Ein Zug nach [p]: {tun: waffe | Z_… | H_… | warten | fliehen, ziel, loesen, trank, vertiefen, haltung, pfeil_vor: Pfeilart, die vorher eingelegt wird}
func held_zug(f, p: Dictionary) -> void:
	if p.has("pfeil_vor"):     # K1-138: Wechsel und Schuss in einem Plan
		pfeil_vorweg(f, String(p["pfeil_vor"]))
	var kerbe := int(f.gl.kerben)
	var frei_ := int(f.gl.frei)
	var tun := String(p.get("tun", WAFFE))
	var h := String(p.get("haltung", AUTO))
	if tun == FLIEHEN:     # Regel 13: alle Kerben, Probe wie heute, nie vor einem Boss; ein schneller naher Gegner setzt nach
		assert(m.can_flee(f))
		f.gl.kerben = 0
		_marke(f, "", M_GESCHLAGEN, 99)
		m._flee(f)
		if m.outcome == "ONGOING" and f.standing():     # (5a): wer in der Flucht schon frei geschlagen hat, setzt nicht noch nach
			_setzt_nach(f, false, gegner().filter(func(x: RefCounted) -> bool: return ab(x, f) == NAH and not m.freigeschlagen.has(x.id)), true)
		return
	if bool(p.get("loesen", false)) and kerbe >= _i("loesen"):     # Regel 3 (1275, Homer 16.11., 00:17: „kostet 1“, auch mit der letzten Kerbe)
		kerbe -= _i("loesen")
		_marke(f, M_FREI, M_GESCHLAGEN, _i("loesen"))
		var nahe := gegner().filter(func(g: RefCounted) -> bool: return ab(g, f) == NAH)
		if not nahe.is_empty():     # 2152: ein Feld weg von den Nahen (von ihrer Mitte), in Metern der Arena
			var mitte := Vector2.ZERO
			for g: RefCounted in nahe:
				mitte += Arena.punkt(m, g)
			mitte /= float(nahe.size())
			var pf := Arena.punkt(m, f)
			var d := pf - mitte
			if d.length() < Arena.GLEICH:
				d = Vector2(-1.0 if f.side == "PARTY" else 1.0, 0.0)
			if m._ebene_an():     # 2.3 (Chef 09.12., 17:56): die Ebene geht das Feld (weg vom nächsten Feind, R1), das Bild spielt es
				m._ebene().zurueck(f, int(Arena.w()["kerbe_weg_schritte"]))
				_gehe(f, Arena.punkt(m, f))
			else:
				_gehe(f, pf + d.normalized() * feld_ebene_m())
		m._say("", f.id, null, 0, null, false, false, "KERBE_LOESEN")
		# 1275 (Regel 3: „außer die Haltung ist Wehr“): auch die vorgeschlagene Wehr (AUTO) schützt, nicht nur die ausdrücklich gewählte
		_setzt_nach(f, (vorschlag_haltung(f) if h == AUTO else h) == WEHR, nahe)
		if m.outcome != "ONGOING":
			return     # kein neuer freier Schritt; ein noch nicht genutzter bleibt
	if p.has("tausch") and frei_ > 0:     # Regel 5: Platztausch in der eigenen Reihe kostet den freien Schritt
		var to: Vector2i = p.tausch
		for x in m.all:
			if x.side == f.side and x.place == to and x != f:
				x.place = f.place
				break
		f.place = to
		frei_ = 0
		f.gl.frei = 0
		m._say(m.fmt(m.pick("MSG72_SWAPS"), m.lang, [f.name(m.lang)]), f.id)
	if String(p.get("trank", "")) != "" and kerbe >= _i("trank") and not bool(f.gl.get("trank_genommen", false)):     # Regel 10: Trank kostet 1, ist kein Tun
		kerbe -= _i("trank")
		_marke(f, M_FREI, M_GESCHLAGEN, _i("trank"))
		m._drink(f, String(p.trank), m.by_id(String(p.get("trank_ziel", f.id))))
	if int(p.get("zurueck", 0)) > 0 and m._ebene_an():     # Raum und Flucht R1 (Chef 08.12., 10:20): vor dem Tun zurückweichen
		var r := _zurueckweichen(f, int(p.zurueck), kerbe, frei_, h)
		if r.is_empty():
			return
		kerbe = int(r[0])
		frei_ = int(r[1])
	if p.get("hin") is Vector2 and m._ebene_an():     # (6) freies Gehen zum Geisterplatz (Draufsicht), Rechnung wie die Vorschau
		var r := _gehen(f, p, kerbe, frei_, h)
		if r.is_empty():
			return
		kerbe = int(r[0])
		frei_ = int(r[1])
		if tun != WARTEN and not String(p.get("ziel", "")) in rechnung_ziele:     # vom Platz aus nicht erreichbar: nur die Haltung
			_setze_haltung(f, kerbe, h)
			return
	if tun == WARTEN:
		_setze_haltung(f, kerbe, h)
		# 2188.4 (Chef 07.12., Testbuild 306: „Haltung“ gewählt, keine Zeile): der ganze Zug in Wehr sagt es mit den drei Wortlauten
		# von „wartet“ (mars_texte MSG72_WAITS), Gegenschlag und Wachschuss mit je drei eigenen (Chef 07.12.)
		var tk := {WEHR: "MSG72_WAITS", GEGENSCHLAG: "KERBE_HALT_GEGENSCHLAG", WACHSCHUSS: "KERBE_HALT_WACHSCHUSS"}
		if tk.has(String(f.gl.haltung)) and int(f.gl.bereit) > 0:
			m._say(m.fmt(m.pick(String(tk[String(f.gl.haltung)])), m.lang, [f.name(m.lang)]), f.id)
		return
	if tun in OHNE_ZIEL:     # Regel 11, Zauber und Handlungen ohne Ziel
		var name := String(m.HANDLUNG.get(tun, m.ZAUBER.get(tun, tun)))
		var kk := (_i("kraft_schoepfen") if tun == "H_KRAFT" else tun_kosten(name))
		if kerbe < kk or m.blocked(f, tun) != null:     # zu wenig Kerben oder gesperrt wie in der Bedienung (kampf_ui.gd): nichts wirken, der Zug geht in die Haltung
			_setze_haltung(f, kerbe, h)
			return
		kerbe -= kk
		_marke(f, M_FREI, M_TUN, kk)
		m._use_skill(f, tun, m.by_id(String(p.get("ziel", f.id))))
		_setze_haltung(f, kerbe, h)
		return
	var t = m.by_id(String(p.get("ziel", "")))
	if t == null or not t.standing():
		_setze_haltung(f, kerbe, h)
		return
	var fern: bool = m.ZAUBER.has(tun) or _waffe(f).art == "fern"
	var gegangen_zug := false
	if not fern and m._ebene_an() and m._ebene().zu_nah(f, t) > 0.0:     # Stoß (Chef 29.12.): zu nah heißt kein Stoß, der Zug geht in die Haltung
		_setze_haltung(f, kerbe, h)
		return
	if not fern and not _held_nah(f, t):
		var von_zug: Vector2 = Arena.punkt(m, f)
		while not _held_nah(f, t) and frei_ > 0:     # Regel 2: freier Schritt, je Stück ein Feld in Metern
			frei_ -= 1
			if not _held_stueck(f, t):
				return
		# Chef 14.12., 15:44 („laufen, soweit ich kann … nicht … irgendeine Kerbe reserviert“): eine Kerbe bleibt fürs Tun nur, wenn er
		# damit herankommt (dieselbe Rechnung wie die Vorschau); sonst läuft er mit allen
		var rest := 1
		if m._ebene_an() and not bool(m._ebene().heran_felder(f, t, int(Arena.w()["kerbe_weg_schritte"]), frei_ + ceili(float(maxi(0, kerbe - 1)) / float(maxi(1, _i("schritt")))))[1]):
			rest = 0
		while not _held_nah(f, t) and kerbe > rest and kerbe >= _i("schritt"):
			kerbe -= _i("schritt")
			_marke(f, M_FREI, M_GESCHLAGEN, _i("schritt"))
			if not _held_stueck(f, t):
				return
		f.gl.frei = frei_
		# punkte_2147 (Konrad 14.12.): seit er mit allen Kerben läuft, folgte dem Weg oft keine Zeile mehr (kein Tun, Rest 0 ohne Haltung);
		# das Bild ging die Stücke dann nie, Arena.punkt stand schon am Ziel. Dann meldet sich der Weg selbst wie in _gehen (nur dann:
		# folgt eine Zeile, spielt sie den Weg, eine Zeile mehr stört dort die Wende, drehschritt_kurz_2199)
		gegangen_zug = Arena.punkt(m, f).distance_to(von_zug) > Arena.GLEICH
		if not _held_nah(f, t):     # nicht heran: der Rest geht in die gewählte Haltung (322.6, Chef 14.12., 20:10), wie die Vorschau
			if gegangen_zug and kerbe <= 0:
				m._say("", f.id, null, 0, null, false, false, "KERBE_GEHEN")
			_setze_haltung(f, kerbe, h)
			return
	var kosten := tun_kosten(String(m.ZAUBER.get(tun, m.HANDLUNG.get(tun, ""))))
	if kerbe < kosten:     # zu wenig Kerben für dieses Tun: der Rest geht in die Haltung
		if gegangen_zug and kerbe <= 0:
			m._say("", f.id, null, 0, null, false, false, "KERBE_GEHEN")
		_setze_haltung(f, kerbe, h)
		return
	if tun != WAFFE and tun != "Z_FUNKEN" and m.blocked(f, tun) != null:     # gesperrt wie in der Bedienung: der Rest geht in die Haltung
		if gegangen_zug and kerbe <= 0:
			m._say("", f.id, null, 0, null, false, false, "KERBE_GEHEN")
		_setze_haltung(f, kerbe, h)
		return
	_marke(f, M_FREI, M_TUN, kosten)
	if tun != WAFFE and tun != "Z_FUNKEN":     # übrige Zauber und Kampfhandlungen rechnet der alte Kampf (Stufe 1: ohne Vertiefen)
		m._use_skill(f, tun, t)
		if m.outcome == "ONGOING":
			_setze_haltung(f, kerbe - kosten, h)
		return
	var nd := mini(maxi(0, int(p.get("vertiefen", 0))), kerbe - kosten)     # Regel 7: Vertiefen
	_marke(f, M_FREI, M_TIEF, nd)
	if kerbe - kosten - nd > 0:     # 930.7: im Bild liegt der Rest schon während des Schlags in der geplanten Haltung
		f.gl.haltung_plan = haltung_mit(f, h, 1 if tun == WAFFE else 0)
		_marke(f, M_FREI, M_HALT, kerbe - kosten - nd)
	if nd > 0:
		zaehler.vertieft += nd
		m._say("", f.id, t.id, 0, null, false, false, "KERBE_VERTIEFEN")
	held_schlag(f, t, tun, 0.0, vertiefen_faktor(nd))
	if m.outcome != "ONGOING":
		return
	_setze_haltung(f, kerbe - kosten - nd, h)


## Raum und Flucht R1 (docs/regeln/raum-flucht.md, Chef 08.12., 10:20, Frage 1 A): [f] weicht [felder] Felder zurück, je Feld
## kerbe_weg_schritte Schritte der Ebene, erst die freien (Regel 2), dann je Feld eine Kerbe (wie überall, damit auch ein Langsamer
## zurückweichen kann). Aus nah zuerst Lösen (Regel 3: kostet 1, ein schneller naher Gegner setzt nach, außer in Wehr); Lösen gibt
## keinen Weg. Ein Feld, das am Rand oder an anderen endet, kostet nur, wenn ein Schritt davon ging. Gibt [Kerben, freie Felder]
## danach; leer, wenn der Held fiel oder der Kampf aus ist
func _zurueckweichen(f, felder: int, kerbe: int, frei_: int, h: String) -> Array:
	var nahe := gegner().filter(func(g: RefCounted) -> bool: return ab(g, f) == NAH)
	if not nahe.is_empty():
		if kerbe < _i("loesen"):
			return [kerbe, frei_]
		kerbe -= _i("loesen")
		_marke(f, M_FREI, M_GESCHLAGEN, _i("loesen"))
		m._say("", f.id, null, 0, null, false, false, "KERBE_LOESEN")
		_setzt_nach(f, (vorschlag_haltung(f) if h == AUTO else h) == WEHR, nahe)
		if not f.standing() or m.outcome != "ONGOING":
			return []
	var je := int(Arena.w()["kerbe_weg_schritte"])
	for i in felder:
		if frei_ <= 0 and kerbe < _i("schritt"):
			break
		var n: int = m._ebene().zurueck(f, je)
		if n > 0:
			if frei_ > 0:
				frei_ -= 1
			else:
				kerbe -= _i("schritt")
				_marke(f, M_FREI, M_GESCHLAGEN, _i("schritt"))
		if n < je:
			break
	f.gl.frei = frei_
	m._say("", f.id, null, 0, null, false, false, "KERBE_ZURUECK")
	if not f.standing() or m.outcome != "ONGOING":
		return []
	return [kerbe, frei_]


## (6) Gehen zum Geisterplatz [p].hin: Lösen aus der Nähe wie _zurueckweichen (Regel 3), dann Feld für Feld den Weg der Rechnung,
## erst die freien Felder, dann je Feld eine Kerbe; nie mehr, als die Rechnung zeigt. Gibt [Kerben, freie Felder]; leer, wenn der
## Held fiel, der Kampf aus ist oder die Kerben nicht reichen (dann geschieht nichts, das Bedienfeld sperrt so einen Plan)
var rechnung_ziele: Array = []
const OHNE_ZIEL := ["H_KRAFT", "H_FINTE", "H_RUHIG", "H_SCHILDWALL", "Z_BANN", "Z_WUND", "Z_HAUT", "Z_BEISTAND"]     # Regel 11: ohne Heranrücken, ohne erreichbares Ziel
func _gehen(f: Variant, p: Dictionary, kerbe: int, frei_: int, h: String) -> Array:
	var r := rechnung(f, p)
	rechnung_ziele = r["ziele"]
	if not bool(r["reicht"]):     # das Bedienfeld bestätigt so einen Plan nicht; hier sicherheitshalber: nichts geschieht
		rechnung_ziele = []
		return [kerbe, frei_]
	if int(r["loesen"]) > 0:
		kerbe -= int(r["loesen"])
		_marke(f, M_FREI, M_GESCHLAGEN, int(r["loesen"]))
		m._say("", f.id, null, 0, null, false, false, "KERBE_LOESEN")
		var frei_schlaeger: Array = r.get("vorab", [])     # (5a) einmal zuschlagen: wer als Sperrer frei schlägt, setzt nicht nach
		_setzt_nach(f, h == WEHR or (h == AUTO and vorschlag_haltung(f) == WEHR), gegner().filter(func(g: RefCounted) -> bool: return ab(g, f) == NAH and not g.id in frei_schlaeger), bool(r.get("durchbruch", false)))
		if not f.standing() or m.outcome != "ONGOING":
			return []
	var je := int(Arena.w()["kerbe_weg_schritte"])
	var pfad: PackedVector2Array = r["pfad"]
	if bool(r.get("durchbruch", false)):     # (5a) Befreien: der Weg kostet wie Gehen, auch wenn der Durchbruch misslingt (er hat es versucht)
		var felder := int(r["felder"])
		var frei_weg := mini(frei_, felder)
		frei_ -= frei_weg
		kerbe -= (felder - frei_weg) * _i("schritt")
		_marke(f, M_FREI, M_GESCHLAGEN, (felder - frei_weg) * _i("schritt"))
		f.gl.frei = frei_
		var da: bool = m.befreien(f, pfad[pfad.size() - 1])
		m._say("", f.id, null, 0, null, false, false, "KERBE_GEHEN")
		if not f.standing() or m.outcome != "ONGOING":
			return []
		if not da:     # misslungen: er steht, wo er stand; zugeschlagen wird nur, was von hier ohne Heranrücken geht
			var fern0: bool = m.ZAUBER.has(String(p.get("tun", ""))) or _waffe(f).art == "fern"
			rechnung_ziele = rechnung_ziele.filter(func(id: String) -> bool:
				var g = m.by_id(id)
				return g != null and g.standing() and (fern0 or m._ebene().nah(f, g)))
		return [kerbe, frei_]
	var gegangen := 0
	# 322.5 (Chef 14.12., 20:10 „wenn ich einfach auf einen Gegner zulaufe, muss ich mich doch nicht wundern, wenn der zuschlägt“; 20:14
	# „322.5, ja“): wer frei in die Reichweite eines Lauernden geht, läuft in seinen Schlag wie beim Heranrücken (Regel 17,
	# _held_stueck), ohne eigene Warnung in der Vorschau; der Lauernde hält dafür sichtbar die Waffe oben (kampfort.gd)
	var lauernde := gegner().filter(func(g: RefCounted) -> bool: return int(g.gl.lauert) > 0 and int(g.gl.kerben_bereit) > 0 and ab(g, f) > NAH)
	for i in int(r["felder"]):
		if frei_ <= 0 and kerbe < _i("schritt"):
			break
		var n := 0
		while n < je:     # Schritt für Schritt, damit der Lauernde an der Grenze seiner Reichweite schlägt
			var s1: int = m._ebene().gehe(f, _pfad_ab(pfad, gegangen + n), 1, false)
			if s1 < 1:
				break
			n += 1
			if not _lauernde_schlagen(f, lauernde):
				f.gl.frei = frei_
				return []
		gegangen += n
		if n > 0:
			if frei_ > 0:
				frei_ -= 1
			else:
				kerbe -= _i("schritt")
				_marke(f, M_FREI, M_GESCHLAGEN, _i("schritt"))
		if n < je:
			break
	m._ebene().zuwenden_jetzt()     # erst am Ende des Wegs drehen sich die Gegner zu (die Vorschau rechnet den Weg mit ihnen, wie sie stehen)
	f.gl.frei = frei_
	m._say("", f.id, null, 0, null, false, false, "KERBE_GEHEN")
	if not f.standing() or m.outcome != "ONGOING":
		return []
	if pfad.size() > 0 and Arena.punkt(m, f).distance_to(pfad[pfad.size() - 1]) > Arena.GLEICH:     # Weg verstellt (etwa beim Nachsetzen):
		var fern: bool = m.ZAUBER.has(String(p.get("tun", ""))) or _waffe(f).art == "fern"     # zugeschlagen wird nur, was von hier ohne Heranrücken geht
		rechnung_ziele = rechnung_ziele.filter(func(id: String) -> bool:
			var g = m.by_id(id)
			return g != null and g.standing() and (fern or m._ebene().nah(f, g)))
	return [kerbe, frei_]


## 322.5 (Chef 15.12., 10:21 „60 passt.“): Zeile zum Lauern von [g] (KERBE_LAUERT) oder zu seinem Schlag aus dem Lauern auf [ziel]
## (KERBE_LAUERN, [schlag]); je drei Fassungen, zufällig; das Bild hebt bzw. führt die Waffe (kampfort._lauern_zeigen)
func _lauer_sagen(g: RefCounted, ziel: RefCounted, schlag: bool) -> void:
	var wo: Array = (X.KERBE_LAUER_WORT.get(String(g.gl.art), X.KERBE_LAUER_WORT["Kobold"]) as Array)[m.lang]
	var t: String = m.fmt(m.pick("KERBE_LAUERN_SCHLAG" if schlag else "KERBE_LAUERT"), m.lang, [g.name(m.lang), ziel.name(m.lang), wo[0], wo[1], wo[2]])
	if schlag:
		m._say(t, g.id, ziel.id, 0, null, true, false, "KERBE_LAUERN")
	else:
		m._say(t, g.id, null, 0, null, false, false, "KERBE_LAUERT")


## 322.5: jeder Lauernde aus [lauernde], in dessen Reichweite [f] eben kam, schlägt einmal (Regel 17); das Bild geht vorher den Weg
## bis hierher. false: der Held fiel oder der Kampf ist aus
func _lauernde_schlagen(f: RefCounted, lauernde: Array) -> bool:
	for g: RefCounted in lauernde.duplicate():
		if not g.standing() or int(g.gl.kerben_bereit) < 1 or ab(g, f) != NAH:
			continue
		lauernde.erase(g)
		m._say("", f.id, null, 0, null, false, false, "KERBE_GEHEN")
		g.gl.kerben_bereit -= 1
		_antwort("lauern", g, f, f, g)
		_lauer_sagen(g, f, true)
		auf_held(g, f)
		if not f.standing() or m.outcome != "ONGOING":
			return false
	return true


## (322.6) der Anfang des Wegs [pfad] bis [n] Schritte (je schritt_m auf dem Weg)
static func _pfad_bis(pfad: PackedVector2Array, n: int) -> PackedVector2Array:
	var weit := float(n) * float(Arena.w()["schritt_m"])
	var aus := PackedVector2Array([pfad[0]])
	for i in range(1, pfad.size()):
		var l := pfad[i - 1].distance_to(pfad[i])
		if weit <= l + Arena.GLEICH:
			aus.append(pfad[i - 1].lerp(pfad[i], clampf(weit / maxf(l, Arena.GLEICH), 0.0, 1.0)))
			return aus
		weit -= l
		aus.append(pfad[i])
	return aus


## der Rest des Wegs [pfad] nach [n] Schritten (je schritt_m auf dem Weg): erster Punkt ist die Stelle nach diesen Schritten
static func _pfad_ab(pfad: PackedVector2Array, n: int) -> PackedVector2Array:
	var weit := float(n) * float(Arena.w()["schritt_m"])
	var aus := PackedVector2Array()
	var a := pfad[0]
	var i := 1
	while i < pfad.size():
		var l := a.distance_to(pfad[i])
		if weit < l - Arena.GLEICH:
			aus.append(a.lerp(pfad[i], weit / l))
			break
		weit -= l
		a = pfad[i]
		i += 1
	if aus.is_empty():
		aus.append(pfad[pfad.size() - 1])
		return aus
	aus.append_array(pfad.slice(i))
	return aus


## 2152 Regel 2, 17: ein Stück des Wegs von [f] zu [t]; vor dem Stück, das ihn in die Reichweite eines Lauernden bringt, schlägt
## dieser (wer heranrückt, läuft in den Schlag; auch neben dem Weg). false: der Held fiel oder der Kampf ist aus
func _held_stueck(f: RefCounted, t: RefCounted) -> bool:
	var von := Arena.punkt(m, f)
	var nach := _stueck_ziel(f, t)
	var halt := []     # [Anteil, Lauernder]: an der Grenze seiner Reichweite (Sokrates 01.12., 03:45), der Reihe nach im Weg
	for g: RefCounted in gegner():
		if int(g.gl.lauert) > 0 and int(g.gl.kerben_bereit) > 0 and ab(g, f) > NAH:
			var tg := _grenze_t(von, nach, f, Arena.punkt(m, g), g, nah_m(f, g))
			if tg >= 0.0:
				halt.append([tg, g])
	halt.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for e: Array in halt:
		var g: RefCounted = e[1]
		_teil(f, von.lerp(nach, e[0]))
		g.gl.kerben_bereit -= 1
		_antwort("lauern", g, f, f, g)
		_lauer_sagen(g, f, true)
		auf_held(g, f)
		if not f.standing() or m.outcome != "ONGOING":
			return false
	_teil(f, nach)
	return true


## 2188.4 (C): Anteil des Stücks [von] → [nach] von [x], an dem [o] ihn in der Ebene zuerst erreicht (Halbierung); -1: nie
func _grenze_ebene(von: Vector2, nach: Vector2, x: RefCounted, o: RefCounted) -> float:
	var E: RefCounted = m._ebene()
	if E.nah(o, x, Vector2.INF, von):
		return 0.0
	if not E.nah(o, x, Vector2.INF, nach):
		return -1.0
	var lo := 0.0
	var hi := 1.0
	for i in 12:
		var mi := 0.5 * (lo + hi)
		if E.nah(o, x, Vector2.INF, von.lerp(nach, mi)):
			hi = mi
		else:
			lo = mi
	return hi


## Regel 3, 13: ein schneller naher Gegner setzt nach (Schlag mit Ring), außer die Haltung ist Wehr
func _setzt_nach(f, wehr: bool, von := [], von_fest := false) -> void:
	if wehr:
		return
	for g: RefCounted in (von if not von.is_empty() or von_fest else gegner().filter(func(x: RefCounted) -> bool: return ab(x, f) == NAH)):
		if g.standing() and g.gl.tempo == "schnell" and m.outcome == "ONGOING":
			auf_held(g, f, 1.0, true)


## Fertigkeit und Zuschläge auf die Trefferchance von [f] gegen [t] mit [tun], ohne Wirkung und ohne Größe und Deckung:
## [Fertigkeit, Punkte]; dieselbe Rechnung für den Schlag (held_schlag) und die Vorschau (treffer_vorschau)
func treff_bonus(f: RefCounted, t: RefCounted, tun: String, antwort := false) -> Array:
	var W := BrsKampf.w()
	var fert_name := ""
	var bonus := 0.0
	if tun == "Z_FUNKEN":
		fert_name = String(W["zauber"]["Funkenpfeil"]["schule"])
		bonus += m._beistand(f)
	else:
		var wd := _waffe(f)
		fert_name = String(wd.gruppe)
		bonus += f.naechster + m._beistand(f)     # 870.5 wie alt: Finte, Ruhige Hand, Beistand
		if String(wd.get("art", "nah")) == "fern":
			bonus += float(W["kampf"]["fernkampf_treffer_je_wahrnehmung"]) * float(f.b.werte.get("wahrnehmung", 0))
	if f.gl.liegt:     # Umreißen: nächster Angriff mit Ungunst
		bonus += float(W["merkmale"]["umreissen"]["naechster_angriff_treffer"])
	if not antwort and t.gl.art == "Riesenfledermaus":
		bonus += _f("ungunst")     # flattert
	if not antwort and t.gl.offen:
		bonus -= _f("ungunst")     # nach dem Prankenhieb offen
	bonus += _zustand_treffer(f, tun == "Z_FUNKEN")
	return [fert_name, bonus]


## (7) Teil A (Chef 15.12., 07:23 „dann interessiert mich tendenziell die Trefferchance mehr“): die Trefferchance von [f] gegen
## [t] vor dem Angriff, Größe und Deckung eingerechnet, als stünde er auf [von]: {"chance": Prozent, "deckung": senkt Deckung sie?}
func treffer_vorschau(f: RefCounted, t: RefCounted, tun: String, von := Vector2.INF) -> Dictionary:
	var tb := treff_bonus(f, t, tun)
	var lage: Array = m._ebene().treffer_lage(f, t, von) if m._ebene_an() else [0.0, {}]
	var d: Dictionary = lage[1]
	var chance := Brs.trefferchance(float(f.b.fert.get(String(tb[0]), 0)), float(t.b.abwehr), float(tb[1]) + float(lage[0]))
	if bool(d.get("voll", false)):
		chance = 0.0
	return {"chance": roundi(chance * 100.0), "deckung": not d.is_empty() and (bool(d["voll"]) or float(d["punkte"]) > 0.0)}


## Aussicht jedes Angriffs vor dem Bestätigen (Bello 28.12., 14:47), als stünde [f] auf [von]: je Ziel {"id", "chancen": Prozent je
## Wurf, "deckung"}; leer, wenn [tun] nicht angreift. Die Zuschläge kommen aus denselben Funktionen wie beim Wurf: Waffe und Funkenpfeil
## aus treff_bonus, die übrigen Zauber und Kampfhandlungen aus mars.gd (zauber_bonus, waffe_bonus, handlung_mod). Nur für die Anzeige:
## ändert nichts, würfelt nicht; der Vorschlag rechnet weiter mit treffer_vorschau
func aussicht(f: RefCounted, t: RefCounted, tun: String, von := Vector2.INF) -> Array:
	if t == null or t.side == f.side:
		return []
	if tun == WURF:     # ein Wurfmittel trifft immer (Mars._throw)
		return [{"id": t.id, "chancen": [100], "deckung": false}]
	var kerben_schlag: bool = tun == WAFFE or tun == "Z_FUNKEN"     # held_schlag; alles andere würfelt mars.gd
	var zauber: Dictionary = BrsKampf.w()["zauber"].get(String(m.ZAUBER.get(tun, "")), {})
	var mod: Dictionary = m.handlung_mod(tun, m._hw(tun))
	if not kerben_schlag and not zauber.has("schaden") and mod.is_empty():
		return []
	var aus := []
	for z: RefCounted in m.getroffene(tun, t):
		var fert := ""
		var bonus := 0.0
		var bleibt := 1.0
		if kerben_schlag:
			var tb := treff_bonus(f, z, tun)
			fert = String(tb[0])
			bonus = float(tb[1])
		elif zauber.has("schaden"):
			fert = String(zauber["schule"])
			bonus = m.zauber_bonus(f, m._row_mode(f, z, false))
		else:
			var blatt: Dictionary = f.weapon() if f.weapon() != null else f.hero.main
			fert = BrsKampf.waffe_held(f.b, blatt, f.zweite())
			var wd: Dictionary = BrsKampf.w()["waffen"].get(fert, BrsKampf.w()["waffen"]["Faustkampf"])
			bonus = m.waffe_bonus(f, m._row_mode(f, z, true), wd, mod)
			if m.flattert_vor(z, blatt):
				bleibt -= float(m.FLUTTER)
		if f.beistand == 1:     # Beistand zählt zu Beginn des Zugs herunter (Mars._haltungen_enden): in der letzten Runde hilft er nicht mehr
			bonus -= m._beistand(f)
		var lage: Array = _lage_nach(f, z, von)
		var d: Dictionary = lage[1]
		var chancen := []
		for i: int in m.wuerfe_von(tun):
			if i == 1 and not mod.is_empty():
				bonus -= f.naechster     # Finte und Ruhige Hand gelten nur für den ersten Wurf
			var c := Brs.trefferchance(float(f.b.fert.get(fert, 0)), float(z.b.abwehr), bonus + float(lage[0])) * bleibt
			chancen.append(0 if bool(d.get("voll", false)) else roundi(c * 100.0))
		aus.append({"id": z.id, "chancen": chancen, "deckung": not d.is_empty() and (bool(d["voll"]) or float(d["punkte"]) > 0.0)})
	return aus


## Größe und Deckung von [t] für [f] auf [von] (ebene.gd treffer_lage), nachdem er gegangen ist: der Gegner dreht sich dabei zu ihm
## (ebene.gd _zuwenden), und quer ist er breiter als von vorn. Der Blick steht danach wieder wie zuvor
func _lage_nach(f: RefCounted, t: RefCounted, von: Vector2) -> Array:
	if not m._ebene_an():
		return [0.0, {}]
	var e: RefCounted = m._ebene()
	if von == Vector2.INF:
		return e.treffer_lage(f, t)
	e._faden_schutz.lock()
	e._sync()
	var g: RefCounted = e.finde(t.id)
	var alt: float = g.blick if g != null else 0.0
	if g != null:
		var gemerkt: Dictionary = e._letztes_ziel.duplicate()
		var zu: Variant = e.zuwende_ziel(g)
		e._letztes_ziel = gemerkt     # die Vorschau merkt sich nichts
		if zu == null or zu.id == f.id:
			g.blick = (von - g.p).angle()
	var lage: Array = e.treffer_lage(f, t, von)
	g = e.finde(t.id)
	if g != null:
		g.blick = alt
		e._sync()
	e._faden_schutz.unlock()
	return lage


## Ende eines Schlags mit Waffe oder Funkenpfeil (held_schlag und spanne): Schwäche [schw], Vertiefen oder Antwort [faktor],
## Geschwächt und Sättigung, danach die Rüstung, von der eine Pfeilart nur einen Anteil zählen lässt
func schlag_ende(f: RefCounted, t: RefCounted, sch: float, schw: float, faktor: float, pfeil: Dictionary, kritisch: bool) -> int:
	sch *= schw
	sch *= faktor
	sch *= m._schaden_faktor(f)
	return int(Brs.endschaden(sch, float(t.b.ruestung) * float(pfeil.get("ruestung", 1.0)), kritisch))


## K1-138 (Chef 01.01., 19:24 „welche Schadensrange habe ich denn?“, 19:44 „klar muss da stehen, was ankommt“): [von, bis], was ein
## nicht kritischer Treffer von [f] mit [tun] bei [t] abzieht, mit denselben Funktionen wie der Wurf; der Glückstreffer (brs.gd
## schaden_roh) zählt zum oberen Ende. Eine Schwäche, Stärke oder Immunität zählt erst, wenn der Held sie kennt (19:53). [n] vertiefte
## Kerben, [pfeil_id] die Pfeilart, sonst die eingelegte. Nur für die Anzeige: würfelt nicht, ändert nichts; leer ohne Angriff
func spanne(f: RefCounted, t: RefCounted, tun: String, n := 0, pfeil_id := "") -> Array:
	var W := BrsKampf.w()
	var zauber: Dictionary = W["zauber"].get(String(m.ZAUBER.get(tun, "")), {})
	var mod: Dictionary = m.handlung_mod(tun, m._hw(tun))
	if t == null or t.side == f.side or (tun != WAFFE and not zauber.has("schaden") and mod.is_empty()):
		return []
	var wd := _waffe(f)
	var pfeil: Dictionary = {} if zauber.has("schaden") else Pfeile.art(pfeil_id if pfeil_id != "" else f.pfeilart())
	var typ: Variant = zauber.get("typ") if zauber.has("schaden") else wd.get("typ")
	var fert := String(zauber["schule"]) if zauber.has("schaden") else String(wd.gruppe)
	var schw := 1.0
	if typ != null and m.kennt_art(t, String(typ)):
		schw = float((t.b.get("schwaeche", {}) as Dictionary).get(String(typ), 1.0))
	var gruende := [m.zauber_grund(f, zauber) if zauber.has("schaden") else m.waffe_grund(f, wd, wd.zweite, pfeil, mod)]
	if not mod.is_empty() and m.wuerfe_von(tun) > 1:     # Finte und Ruhige Hand gelten nur für den ersten Wurf
		gruende.append(gruende[0] / f.naechster_schaden)
	var gemerkt := [Brs.letzter_streif, Brs.letzter_abgefangen]
	var aus := []
	for grund: float in gruende:
		for z: Array in [[1.0, 0.0], [0.0, 1.0]]:     # [Glück, Streuung]: schwächster und stärkster Treffer
			var d := float(int(f.b.stufe) - int(t.b.stufe))
			var sch := Brs.schaden_roh(grund, float(f.b.fert.get(fert, 0)), d, z[0], 1.0, z[1])
			if tun == WAFFE or tun == "Z_FUNKEN":
				aus.append(schlag_ende(f, t, sch, schw, vertiefen_faktor(n), pfeil, false))
				continue
			sch = Brs.endschaden(sch, float(t.b.ruestung) * float(mod.get("ruestung", 1.0)) * float(pfeil.get("ruestung", 1.0)))
			aus.append(m.zauber_ende(f, sch, schw) if zauber.has("schaden") else m.waffe_ende(f, sch, schw))
	Brs.letzter_streif = gemerkt[0]
	Brs.letzter_abgefangen = gemerkt[1]
	return [aus.min(), aus.max()]


## Schlag des Helden mit [tun] (Waffe oder Funkenpfeil) wie glut2.py held_schlag: Treffer gegen die Abwehr, Schaden mal Schwäche
## und [faktor] (Vertiefen, Antwort), nach der Rüstung; Antworten nie kritisch und ohne Ungunst des Flatterns (Regel 7)
func held_schlag(f, t, tun: String, bonus := 0.0, faktor := 1.0, antwort := false) -> bool:
	var W := BrsKampf.w()
	if t.side == "FOES" and (tun == "Z_FUNKEN" or ab(f, t) > NAH):     # 322.5 (Chef 15.12., 10:19): Beschuss reizt die ganze Gruppe
		for g: RefCounted in gegner():
			if g.gl.art == t.gl.art:
				g.gl.gereizt = true
	var k: Dictionary = W["kampf"]
	var tb := treff_bonus(f, t, tun, antwort)     # vor den Wirkungen unten (Finte, Umreißen, offen)
	var fert_name := String(tb[0])
	bonus += float(tb[1])
	var grund := 0.0
	var typ = null
	var pfeil := {}     # K1-120: Regel der Pfeilart dieses Schusses
	if tun == "Z_FUNKEN":
		var zb: Dictionary = W["zauber"]["Funkenpfeil"]
		f.sp -= int(zb["kosten"])
		grund = m.zauber_grund(f, zb)
		typ = zb.get("typ")
		m.casting = m.ZAUBER_FX.get(tun)
		m._say(m.fmt(X.MSG72_CASTS, m.lang, [f.name(m.lang), m.ZAUBER_NAME[tun][m.lang]]), f.id)
	else:
		var wd := _waffe(f)
		typ = wd.get("typ")
		pfeil = f.verbrauche(wd.zweite)
		grund = m.waffe_grund(f, wd, wd.zweite, pfeil)
		f.naechster = 0.0
		f.naechster_schaden = 1.0
		f.zweite_benutzt = f.zweite_benutzt or wd.zweite     # 3.5: dann nutzt sie ab
		f.geschlagen = true     # Stich aus dem Hinterhalt nur als erster eigener Schlag
	var fw := float(f.b.fert.get(fert_name, 0))
	f.gl.liegt = false     # Umreißen galt für diesen Angriff (treff_bonus)
	if not antwort:
		t.gl.offen = false     # nach dem Prankenhieb offen: galt für diesen Angriff
	bonus += m.groesse_bonus(f, t)     # Größe beim Treffen (Chef 10.12., 07:38)
	var chance: float = m.deckung_chance(f, t, Brs.trefferchance(fw, float(t.b.abwehr), bonus))     # (7) Teil A: volle Deckung schützt ganz
	var z: float = m.dice.randf()
	if tun == "Z_FUNKEN" and m.gegner_ohne_rettung and t.side == "FOES":     # Testmenü „Rettung nie“ wie alt (Mars._brs_zauber)
		z = 0.0
	if z >= chance and m.glueck_nimmt(f, chance):     # Glückskind
		z = m.dice.randf()
	var info := ["BRS", int(floor(z * 100.0)) + 1, 0, roundi(chance * 100.0), z < chance, 0, false, false]
	# Chef 31.12., 11:55 („wenn ich auf die Spinne dann tippe, dann läuft er hin“): die Meldung des Ausgangs trägt das Zauberbild wie in
	# Mars._brs_zauber; ohne es spielte der Zauberer den Schlag mit der Waffe samt Hinlaufen. Die Zeilen dazwischen tragen es nicht
	var zauberbild: Variant = m.casting
	m.casting = null
	if z >= chance:
		m.casting = zauberbild
		m._say(m.fehl_text(f, t, info), f.id, t.id, 0, info, antwort)
		m.casting = null
		return false
	var krit := 0.0 if antwort else BrsKampf.krit_prozent(f.b.werte, fert_name, fw)
	if not antwort and tun == WAFFE:
		krit += float(f.b.get("zusatz", {}).get("krit", 0))     # 870.6: kritisch der Zusatzeigenschaften
	var zg: float = m.dice.randf()
	var zk: float = m.dice.randf() if krit > 0.0 else 1.0
	var zs: float = m.dice.randf()
	if not antwort and m.held_immer_krit and f == m.lead():     # Testmenü „Kritisch“ wie im alten Kampf (Mars._brs_waffe; Chef 08.12., 16:24 R4)
		krit = 100.0
		zk = 0.0
	info[7] = krit > 0.0 and zk * 100.0 < krit
	var sch := Brs.schaden_roh(grund, fw, float(int(f.b.stufe) - int(t.b.stufe)), zg, zk, zs, krit)
	var schw: float = m._schwaeche(f, t, typ, info)     # wie alt: Faktor, beim ersten Mal die Zeile (870a 8 A)
	var n := schlag_ende(f, t, sch, schw, faktor, pfeil, bool(info[7]))
	m._vor_treffer(t, typ)     # 870.5: Wiedergänger bleibt nach Feuer oder Licht liegen
	m.zauber_treffer = tun if tun != WAFFE else ""     # die Meldung trägt den Zauber (Übung der Schule)
	m.casting = zauberbild
	m._hurt(t, n, f.id, m.treffer_zeile(f, t, n), info, true)
	m.casting = null
	m.zauber_treffer = ""
	if bool(info[7]) and tun == WAFFE:     # wie alt (Mars._brs_waffe): kritisch mit Klinge blutet, mit Wucht betäubt
		var wf: Variant = f.weapon()
		m._krit_folgen(f, t, wf if wf != null else f.hero.main)
	m._gegenwirkung(f, t, typ)     # 870.5 wie alt: Rudel flieht vor Feuer, Wildschwein rasend, Schleim teilt sich; Regel 19: Feuer verbrennt das Netz
	m.pfeil_wirkung(f, t, pfeil)     # K1-120
	return true


## Zustände und Sättigung in der Trefferchance wie im alten Kampf (Mars._row_mode, _treffer_mod): Verlangsamt, Geschwächt, satt als
## Prozentpunkte (Zauber nur satt), Geblendet und Betrunken als Ungunst
func _zustand_treffer(f: RefCounted, zauber := false) -> float:
	var x: float = m._treffer_mod(f, zauber)
	if f.status.has("BLIND") or f.status.has("DRUNK"):
		x -= absf(BrsKampf.nachteil())
	return x


# ---------------------------------------------------------------- Zug der Gegner (Regel 8, 9, 15–17, 20, 21)

var getroffen: RefCounted = null     # wen der letzte Schlag eines Gegners traf (auf_held; der Schildwall lenkt um)
var wurf: Array = []     # der Wurf dieses Schlags (auf_held); das Netz meldet damit seinen Treffer


func _gold(f, perfekt := false) -> void:
	if f.side == "PARTY" and f.gl.gold_da and (perfekt or f.hp < _f("gold_unter_leben") * f.max_hp):
		f.gl.gold_da = false
		f.gl.gold_jetzt = true
		zaehler.gold += 1


## Ein Schlag von [g] auf [t] wie glut2.py auf_held: Wehr (eine Kerbe, Ungunst), Kraft des Schamanen, großer Schlag mit Ring (höchstens
## zwei je Gegnerzug, Regel 9), Schaden nach Abzug. null: verfehlt; sonst der Anteil des Rings (1 ohne Ring)
func auf_held(g, t, faktor := 1.0, gross := false, bonus := 0.0, wehr_hilft := true, schaden := true):
	var W := BrsKampf.w()
	if m._verraucht(g):     # Kerben an (Chef 08.12., 16:24 R4): Rauch wie im alten Kampf (Mars._strike, D4.1, 1222), der erste Schlag geht fehl
		m.smoke_spent = true
		g.has_hit = true
		m._say(m.fmt(m.MSG1232_RAUCH, m.lang, [g.name(m.lang)]), g.id, t.id, 0, ["BRS", 0, 0, 0, false, 0, false, false])
		return null
	if m._abstand_gegenstoss(g, t):     # 870.5 wie alt (Mars._strike): Auf Abstand, der Nahkämpfer läuft zuerst in die Spitze
		return null
	for x: RefCounted in m.all:     # 870.5 Schildwall wie alt (Mars._strike): ein Gefährte daneben fängt den Schlag (einmal, mit seiner Abwehr)
		if x != t and x.side == t.side and x.standing() and x.schildwall and x.place.x == t.place.x and absi(x.place.y - t.place.y) == 1:
			x.schildwall = false
			t = x
			break
	getroffen = t
	var wehr := false
	if wehr_hilft and int(t.gl.bereit) > 0 and t.gl.haltung == WEHR:     # Regel 7: Wehr
		t.gl.bereit -= 1
		_marke(t, M_HALT, M_GESCHLAGEN, 1)
		zaehler.wehr += 1
		wehr = true
		m._say("", t.id, g.id, 0, null, true, false, "KERBE_WEHR")
	if g.gl.kraft:
		g.gl.kraft = false
		faktor *= _f("gross_faktor")
		gross = true
	if wehr:     # 1366 (1288b A Regel 2): Wehr ist auf den großen Schlag gerichtet, gegen kleine nur ein Teil der Ungunst
		bonus += _f("wehr_ungunst") * (1.0 if gross else _f("wehr_klein_anteil"))
	var offen := false
	if wehr_hilft and gross and t.gl.haltung == GEGENSCHLAG:     # 1366 Regel 2: in Gegenschlag offen, Gunst und härter
		offen = true
		zaehler.offen += 1
		bonus -= _f("ungunst")
		faktor *= _f("offen_faktor")
	var wt = t.weapon()
	var tw := BrsKampf.waffe_held(t.b, wt if wt != null else t.hero.main, t.zweite())
	var abw: Array = BrsKampf.held_abwehr(t.b, String(g.b.get("art", "nah")), tw, t.schild_in_hand())
	bonus += _zustand_treffer(g)
	bonus += m.groesse_bonus(g, t)     # Größe beim Treffen (Chef 10.12., 07:38)
	var chance: float = m.deckung_chance(g, t, Brs.trefferchance(float(g.b.angriff), float(abw[1]), bonus))     # (7) Teil A
	var z: float = m.dice.randf()
	var info := ["BRS", int(floor(z * 100.0)) + 1, 0, roundi(chance * 100.0), z < chance, 0, false, false]
	var Ms = m.get_script()
	if Ms.test_ausweichen and t.id == "hero":     # 1020.2 C wie alt (Mars._strike): der Held weicht dem nächsten Angriff aus
		Ms.test_ausweichen = false
		Ms.test_erzwungen.append("ausweichen")
		info[4] = false
	wurf = info
	var netz: bool = String((g.gl.get("plan", {}) as Dictionary).get("art", "")) == "netz"     # Chef 27.12.: eigene Sätze für das Netz
	if not bool(info[4]):
		m._say(m.fmt(m.pick("MSG_NETZ_FEHL"), m.lang, [g.name(m.lang), t.name(m.lang)]) if netz else m.fehl_text(g, t, info), g.id, t.id, 0, info)
		return null
	var anteil := 1.0
	if gross:
		if ringe < _i("ringe_je_gegnerzug"):
			ringe += 1
			var intent: Dictionary = (m.intents.get(g.id, [m.I_HEAVY])[0] as Dictionary).duplicate()
			intent.ring = true
			intent.wehr = wehr
			intent.ring_faktor = _f("wehr_ring_faktor") if wehr else 1.0
			if not m.gesehen.has(m.GESEHEN_RING) and m._selbst_gesteuert(t.id) and not t.auto:     # 785.12 wie alt (Mars._say_announce): der erste Ring erklärt das Zeichen
				m.gesehen[m.GESEHEN_RING] = true
				m._say(m.MSG219_ERSTER[m.lang], null, null, 0, null, false, false, "RING_ERSTER")
			var r := String(m.GOOD) if m._piloted(t) or t.auto else String(m._ring(react, t, intent))     # R1 (Chef 08.12., 16:24): der Autopilot nimmt ihn gut, wie alt (Mars._lineup_attack)
			anteil = float(ANTEIL.get(r, 1.0))
			if r == String(m.GOOD) and schaden:     # 72.11 wie alt (Mars._strike): Zeile zum guten Ring
				m._say(m.fmt(m.pick("MSG72_GOOD"), m.lang, [t.name(m.lang)]), t.id)
			if anteil == 0.0:
				_gold(t, true)
		else:
			zaehler.ringe_gekappt += 1
	if anteil == 0.0:     # 949 mit Kerben: der perfekte Ring weicht aus wie im alten Kampf (Mars._lineup_attack), keine Zeile „0 Schaden“
		var vorbei := info.duplicate()
		vorbei[4] = false
		m._say(m.fmt(m.pick("MSG_NETZ_RING"), m.lang, [g.name(m.lang), t.name(m.lang)]) if netz else m.fmt(m.pick("MSG72_EVADES"), m.lang, [t.name(m.lang)]),
				g.id, t.id, 0, vorbei, false, false, "EVADED")
	elif schaden:
		var zg: float = m.dice.randf()
		var zs: float = m.dice.randf()
		var sch := Brs.schaden_roh(float(g.b.schaden), float(g.b.angriff), float(int(g.b.stufe) - int(t.b.stufe)), zg, 1.0, zs) * faktor * anteil
		sch *= m._gegenwirkung_schaden(g, t)     # 870.5 wie alt: rasend, Blutflügler gegen Blutende
		sch *= m._schaden_faktor(g)     # wie alt (Mars._strike): Schwächung als Faktor
		var n: int = m.steinhaut_schaden(t, int(Brs.endschaden(sch, BrsKampf.held_abzug(t.b, t.schild_in_hand()) + t.schutz)))     # 2.3c: Steinhaut
		m._hurt(t, n, g.id, m.treffer_zeile(g, t, n), info, true)
		# Sonderregel beim Treffer wie alt (Mars._foe_wounds): Gift, Blendung, Blutung, Lähmung; der Überfall betäubt nach Regel 4 (gegner_zug)
		if m.statuses and m.outcome == "ONGOING" and t.standing() and g.monster != null and str(g.monster.get("special", "")) != "SURPRISE_ATTACK":
			m._foe_wounds(g, t)
	if offen and t.side == "PARTY":
		m._eingebung("offen")     # [1367.offen], einmal je Spielstand
	_gold(t)
	return anteil


## Wachschuss (Regel 7): rückt [g] ein Feld vor, schießt der Held vorher, eine Kerbe, halber Schaden bis Geselle, nie kritisch
func _wachschuss(f, g) -> void:
	if int(f.gl.bereit) > 0 and f.gl.haltung == WACHSCHUSS and aktion_fern(f) != "":
		f.gl.bereit -= 1
		_marke(f, M_HALT, M_GESCHLAGEN, 1)
		zaehler.wachschuss += 1
		_antwort("wachschuss", f, g, f, g)
		m._say("", f.id, g.id, 0, null, true, false, "KERBE_WACHSCHUSS")
		var fa := aktion_fern(f)
		m.pfeil_ansagen(f)     # K1-166: was der Schuss davor aufgebraucht hat, steht vor diesem im Bericht
		held_schlag(f, g, fa, 0.0, antwort_faktor(float(f.b.fert.get(_fert_von(f, fa), 0))), true)
		m.pfeil_ansagen(f)
		if int(f.gl.bereit) > 0 and m.outcome == "ONGOING" and haltung_mit(f, WACHSCHUSS) == WEHR:     # die letzte Wurfwaffe flog als Wachschuss
			f.gl.haltung = WEHR
			m._say("", f.id, null, 0, null, false, false, "KERBE_HALTUNG_" + WEHR.to_upper())


## Gegenschlag (Regel 7): kommt [g] nah heran oder schlägt er aus nah zu, schlägt der Held vorher. Paderborn (9), Folge von 169 B
## (Chef 16.12., 16:37 „169b und 170.“; 16:57 kein Hinweis zur Platzwahl): nur, wenn der Held [g] von hier erreicht wie bei seinem
## Angriff (_held_nah: mit der Ebene trifft und ein gemessener Hieb erreicht den Körper); sonst kein Wurf, keine Zeile, die Bereitschaft
## bleibt bis zu seinem nächsten Zug. true: geschlagen
func _gegenschlag(f, g) -> bool:
	if int(f.gl.bereit) > 0 and f.gl.haltung == GEGENSCHLAG and aktion_fern(f) == "" and _held_nah(f, g):
		f.gl.bereit -= 1
		_marke(f, M_HALT, M_GESCHLAGEN, 1)
		zaehler.gegenschlag += 1
		_antwort("gegenschlag", f, g, f, g)
		m._say("", f.id, g.id, 0, null, true, false, "KERBE_GEGENSCHLAG")
		held_schlag(f, g, WAFFE, 0.0, antwort_faktor(float(f.b.fert.get(_fert_von(f, WAFFE), 0))), true)
		return true
	return false


## Fertigkeit, nach der eine Antwort voll wird (glut2.py: die der Waffe, auch für den Funkenpfeil)
func _fert_von(f, _tun: String) -> String:
	return String(_waffe(f).gruppe)


## Regel 2: [g] rückt heran, freie Felder zuerst, dann Kerben (eine bleibt fürs Tun), je Stück ein Feld in Metern. 2152 Antwort im
## Weg: in jedem Stück in Schussweite der Wachschuss (an der Grenze der Schussweite oder am Anfang des Stücks), an der Grenze der
## Reichweite der Gegenschlag (g.gl.gs_im_weg); tötet die Antwort oder lässt sie taumeln (Regel 8, 19), bricht der Angriff ab
func _heran(g, f, kerbe: int, frei_: int) -> int:
	if g.gegriffen_von != "":     # 870.5 Griff: kommt nicht vom Fleck
		return kerbe
	var besucht: Array[Vector2] = [Arena.punkt(m, g)]
	_schaut_an(f, g)
	while ab(g, f) > NAH and (frei_ > 0 or kerbe > 1):
		if frei_ > 0:
			frei_ -= 1
		else:
			kerbe -= _i("schritt")
		if not _geht_herum(g, f) and not _gegner_stueck(g, f):
			return kerbe
		_schaut_an(f, g)
		var neu_p: Vector2 = Arena.punkt(m, g)
		if besucht.any(func(q: Vector2) -> bool: return neu_p.distance_to(q) < 0.05):
			if _sucht_herum(g, f):
				continue
			return kerbe
		besucht.append(neu_p)
	return kerbe


## Nahbiss-Tiere ohne eigene Waffenreichweite (werte.json reichweite_je_figur 0,0: Riesenspinne, Riesenratte, Riesenfledermaus,
## Riesen-Hundertfüßer, Riesenegel, Wildschwein). Für die Riesenspinne schaltet spinne_biss weiterhin die Gegenprobe in tests/spinne_biss.gd ab.
func _nahbiss_tier(g: RefCounted) -> bool:
	if not m._ebene_an():
		return false
	if _hat_netz(g) and not spinne_biss:
		return false
	var e: RefCounted = m._ebene()
	e._faden_schutz.lock()
	var s: Variant = e.finde(g.id)
	if s == null:
		e._sync()
		s = e.finde(g.id)
	var b: Dictionary = e.bester(s) if s != null else {}
	e._faden_schutz.unlock()
	return not b.is_empty() and float(b["reichweite"]) <= Arena.GLEICH


## Nahbiss-Tiere (Reichweite 0,0): ihr Angriff reicht nur bis zur eigenen Vorderkante (werte.json reichweite_je_figur 0). Das Bild zeigt
## den Angegriffenen zu ihnen gedreht, die Ebene rechnete mit seinem alten Laufblick: rund um ihn blieb kaum ein Platz, von dem sie treffen
## (gemessen 29.12./30.12.: 1 von 72 Richtungen beim Wachsoldaten), sie standen davor und bissen nie (oder schoben sich seitlich in seinen
## gezeigten Umriss). Darum sieht [f] sie auch in der Ebene an; steht das Tier dafür zu dicht, tritt es erst an seinen Angriffsplatz zurück
func _schaut_an(f: RefCounted, g: RefCounted) -> void:
	if not _nahbiss_tier(g) or _dreht_zu(f, g):
		return
	var e: RefCounted = m._ebene()
	_gehe(g, e.loesen(g, f, e.angriffsplatz(e.finde(g.id), e.finde(f.id), false)))
	_dreht_zu(f, g)


## [f] dreht sich in der Ebene zu [g]; false: es ist kein Platz dafür
func _dreht_zu(f: RefCounted, g: RefCounted) -> bool:
	var e: RefCounted = m._ebene()
	e._faden_schutz.lock()     # das Bild liest die Figuren in seinem Faden neu (ebene.gd nah)
	var t: Variant = e.finde(f.id)
	var s: Variant = e.finde(g.id)
	var ja: bool = t == null or s == null or e.drehen(t, (s.p - t.p).angle(), false, s) >= 0
	e._faden_schutz.unlock()
	return ja


## Nahbiss-Tiere (Reichweite 0,0): kommt [g] aus seiner Richtung nicht zum Biss (etwa ein Fels oder Hindernis auf dem einzigen Platz),
## wählt es den auf seinem Weg nächsten anderen Platz rund um [f], von dem es ihn beißen kann (gl.herum: sein Punkt, dessen Platz)
func _sucht_herum(g: RefCounted, f: RefCounted) -> bool:
	if not _nahbiss_tier(g):
		return false
	var hier := Arena.punkt(m, f)
	if (g.gl.get("herum", [Vector2.INF]) as Array)[0] == hier:
		return false
	var e: RefCounted = m._ebene()
	var plaetze: Array[Vector2] = []
	e._faden_schutz.lock()
	var s: Variant = e.finde(g.id)
	var t: Variant = e.finde(f.id)
	if s != null and t != null:
		var alt := [s.p, s.blick, t.blick]
		var grad: float = e.SUCHE_GRAD
		for i in int(360.0 / grad):
			var d := Vector2.from_angle(deg_to_rad(grad * i))
			t.blick = d.angle()
			s.blick = (-d).angle()
			s.p = t.p + d
			s.p = t.p + d * e._angriffsplatz_in(s, t, false)
			if e._trifft_zu(s, t) and e.frei_fuer(s, e.kapsel(s)) and e.im_rand(e.kapsel(s)) and e.frei_fuer(t, e.kapsel(t), [s]):
				plaetze.append(s.p)
		s.p = alt[0]
		s.blick = alt[1]
		t.blick = alt[2]
	e._faden_schutz.unlock()
	var best := Vector2.INF
	var kurz := INF
	for q: Vector2 in plaetze:
		var w := _pfad_weit(g, q)
		var n: int = e.pfad_schritte(w)
		if w.size() > 1 and n < kurz:
			kurz = n
			best = q
	g.gl.herum = [hier, best]
	return best != Vector2.INF


## wie ebene.gd pfad, aber so breit, dass [g] ihn mit jedem Blick gehen kann (mit ebene.gd breite eckte sie mit der Vorderkante am Fels an)
func _pfad_weit(g: RefCounted, hin: Vector2) -> PackedVector2Array:
	var e: RefCounted = m._ebene()
	var s: Variant = e.finde(g.id)
	var w := PackedVector2Array()
	if s != null:
		w = Weg.suche(s.p, PackedVector2Array([hin]), maxf(e.umkreis(s), float(s.k["vorn"]) + float(s.k["laenge"]) * 0.5), e.rand, e.sperren(s), e.waende(false))
		if not w.is_empty():
			w.insert(0, s.p)
	return w


## Riesenspinne: ein Feld auf dem Weg zu ihrem Platz aus _sucht_herum, solange [f] noch am selben Punkt steht; false: sie sucht keinen,
## ist da oder kommt nicht weiter
func _geht_herum(g: RefCounted, f: RefCounted) -> bool:
	var herum: Array = g.gl.get("herum", [])
	if herum.is_empty() or herum[0] != Arena.punkt(m, f) or herum[1] == Vector2.INF:
		return false
	var e: RefCounted = m._ebene()
	if e.gehe(g, _pfad_weit(g, herum[1]), int(Arena.w()["kerbe_weg_schritte"])) == 0:
		g.gl.herum = [herum[0], Vector2.INF]
		return false
	return true


## hat [g] einen Platz rund um [f] im Blick oder findet er jetzt einen? Dann ist er unterwegs, nicht festgefahren
func _unterwegs(g: RefCounted, f: RefCounted) -> bool:
	var herum: Array = g.gl.get("herum", [])
	if herum.is_empty() or herum[0] != Arena.punkt(m, f):
		return _sucht_herum(g, f)
	return herum[1] != Vector2.INF


## Ein Stück des Wegs von [g] zu [f]; das Stück wird an der Grenze der Schussweite bzw. der Reichweite geteilt, dort antwortet der
## Held (Sokrates 01.12., 03:45). false: der Angriff bricht ab (Regel 8; g.gl.abgebrochen, gegner_zug schlägt dann nicht)
func _gegner_stueck(g: RefCounted, f: RefCounted) -> bool:
	var von := Arena.punkt(m, g)
	var nach := _stueck_ziel(g, f)
	var pf := Arena.punkt(m, f)
	# 2188.4 Sichtung: geteilt wird nur, wo eine Antwort bereit steht (sonst lag ein leeres Teilstück im Weg, das Bild hielt dort an)
	var ws_bereit: bool = int(f.gl.bereit) > 0 and f.gl.haltung == WACHSCHUSS
	var gs_bereit: bool = int(f.gl.bereit) > 0 and f.gl.haltung == GEGENSCHLAG
	var ts := _grenze_t(von, nach, g, pf, f, schuss_m(g, f)) if ws_bereit else -1.0
	if ts >= 0.0:
		_teil(g, von.lerp(nach, ts))
		_wachschuss(f, g)
		if _abbruch(g):
			return false
	var tn := -1.0 if bool(g.gl.get("gs_im_weg", false)) or not gs_bereit else _grenze_t(von, nach, g, pf, f, nah_m(g, f))
	if tn >= 0.0:
		g.gl.gs_im_weg = true
		_teil(g, von.lerp(nach, tn))
		# Paderborn: hält die Ebene den Gegner einen Schritt hinter der Grenze an und erreicht der Held ihn dort nicht, holt er den
		# Gegenschlag vor dessen Schlag nach (gegner_zug), wenn er ihn dann erreicht; geteilt wird je Zug nur einmal
		g.gl.gs_nachholen = not _gegenschlag(f, g)
		if _abbruch(g):
			return false
	_teil(g, nach)
	return true


## Regel 8: hat die Antwort [g] getötet oder taumeln lassen (angesagter großer Schlag gebrochen), ist sein Angriff weg
func _abbruch(g: RefCounted) -> bool:
	if not g.standing() or m.outcome != "ONGOING" or (bool(g.gl.get("gross_vorher", false)) and String((g.gl.get("plan", {}) as Dictionary).get("art", "")) == "gebrochen"):
		g.gl.abgebrochen = true
	return bool(g.gl.get("abgebrochen", false))


## 2.3 „Bild rechnet nichts mehr selbst“ (Chef 09.12., 17:56: „zu Nummer 1 ja“; punkte_2147: Ratte 2 und 3 standen bei der Zielwahl 2,07
## und 3,50 m neben ihrem Punkt): rückt [g] heran, ohne dass eine Meldung folgt (kein Angriff in Reichweite), lagen seine Schritte der
## Ebene bis zur nächsten Meldung (Hieb des Helden). Jetzt gehen sie am Ende seines Zugs ans Bild, wie ohne Kerben (mars.gd _foe_turn)
func _weg_melden(g: Variant) -> void:
	if g != null and m._ebene_an() and m.ebene != null and not (m.ebene.wege as Dictionary).is_empty() and m.outcome == "ONGOING":
		m._say("", g.id, null, 0, null, false, false, "EBENE_WEG")


func gegner_zug() -> void:
	ringe = 0
	var P: Dictionary = w()["plan"]
	var foes := gegner()
	var leit = m.all.filter(func(x): return x.side == "FOES")[0] if not foes.is_empty() else null
	var hetzt: bool = leit != null and leit.gl.art == "Grimmzahn" and leit.standing()
	var davor: Variant = null
	for g in foes:
		_weg_melden(davor)
		davor = g
		var f: Variant = _ziel_von(g)
		if f == null or m.outcome != "ONGOING":
			return
		if not g.standing():
			continue
		if m.order.has(g):     # wie alt: am Zug ist, wer gerade zieht (Zugfolge, „… ist am Zug“; schirm_833)
			m.turn = m.order.find(g)
		if _zustaende(g):     # Zustände wie im alten Kampf: vor dem Zug, auch vor der Flucht
			continue
		if m._flieht(g):     # 1589.2: fort erst, wenn die Gruppe seit der Ansage gehandelt hat (Mars, Zug des Gegners)
			if m._flucht_bereit(g):
				m._fort(g)
			continue
		if m.surprised.has(g.id):     # Von hinten (Chef 08.12., 22:50 „1A“) wie alt (Mars._skip_to_choice): der Überraschte setzt seinen Zug aus
			m.surprised.erase(g.id)
			m._say(m.fmt(m.MSG296_STILLSURPRISED, m.lang, [g.name(m.lang)]), g.id)
			continue
		if m._test_zug(g):     # 1020.2 C wie alt (Mars._foe_turn): der Probekampf erzwingt Reihe oder Flucht
			return
		var kerbe := int(g.gl.kerben)
		g.gl.gs_im_weg = false
		g.gl.gs_nachholen = false
		g.gl.abgebrochen = false
		g.gl.gross_vorher = bool((g.gl.get("plan", {}) as Dictionary).get("gross", false))
		g.gl.lauert = 0
		g.gl.kerben_bereit = 0
		var p: Dictionary = g.gl.plan if not (g.gl.plan as Dictionary).is_empty() else {"gross": false, "art": "schlag"}
		if g.gl.taeuscht:
			zaehler.getaeuscht += 1
		var art: String = g.gl.art
		if art == "Goblin-Schamane":
			if ab(g, f) == NAH and kerbe >= 2:
				_auf_fern(g, f)
				kerbe -= _i("schritt")
			var andere := gegner().filter(func(x): return x != g)
			# K1-150 (Kampfbericht des Chefs 02.01.: „heilt …: +0 Leben“): fiel der Verletzte seit der Ansage oder heilte ihn ein anderer
			# schon voll, heilt er keinen Unverletzten, sondern greift unten an
			var verletzt := andere.filter(func(x): return x.hp < x.max_hp)
			if p.art == "heilen" and not verletzt.is_empty():
				var a = verletzt[0]
				for x in verletzt:
					if float(x.hp) / x.max_hp < float(a.hp) / a.max_hp:
						a = x
				var n := mini(a.max_hp - a.hp, int(P["schamane_heilung"]))
				a.hp += n
				kerbe -= _i("tun")
				m._say(m.fmt(X.MSG72_HEALS, m.lang, [g.name(m.lang), a.name(m.lang), n]), g.id, a.id, 0, null, false, false, "HEAL")
			elif p.art == "kraft" and not andere.is_empty() and kerbe >= 2:
				var a = andere[0]
				for x in andere:
					if ab(x, f) < ab(a, f):
						a = x
				a.gl.kraft = true
				var pa: Dictionary = a.gl.plan if not (a.gl.plan as Dictionary).is_empty() else {"gross": false, "art": "schlag", "zeigt_gross": false}
				m.intents[a.id] = [_absicht(pa, true, String(a.monster.id)), m.intents.get(a.id, [null, [f.id]])[1]]     # R3: die Ansage zeigt den Ring
				kerbe -= _i("gross_kosten")
				m._say("", g.id, a.id, 0, null, false, false, "KERBE_KRAFT")
			if kerbe >= 1 and m.dice.randf() < float(g.gl.chance):
				auf_held(g, f)
			continue
		if p.art == "rufen" or p.art == "sammeln":     # Grak (Chef 08.12., 22:50 „5 Rat“): kostet wie ein großer Schlag, der Rest lauert (Regel 17)
			kerbe -= _i("gross_kosten")
			if p.art == "rufen":
				g.gl.gerufen = true
				m._summon(g)
			else:     # wie alt (Mars._foe_turn GATHER): heilt einen Anteil seines Lebens
				var heil := mini(g.max_hp - g.hp, m._anteil(g, float(m._zw().get("sammeln_anteil", 0.5))))
				g.hp += heil
				m._say(m.fmt(X.MSG72_GATHERS, m.lang, [g.name(m.lang), heil]), g.id, g.id, 0, null, false, false, "GATHER")
			if kerbe > 0:
				g.gl.lauert = 1
				g.gl.kerben_bereit = kerbe
				if ab(g, f) > NAH:
					_lauer_sagen(g, f, false)
			continue
		if _hat_netz(g) and p.art == "netz" and ab(g, f) > NAH:     # Netz: Ring, Treffer zieht heran und nimmt eine Kerbe
			zaehler.netz += 1
			var weit := Arena.punkt(m, g).distance_to(Arena.punkt(m, f))
			var r = auf_held(g, f, 1.0, true, 0.0, true, false)
			if r != null and float(r) > 0.0:
				# Testbuild 334: erst fliegt das Netz (mit dem Wurf spielt das Bild den Netzwurf), dann zieht es, und die Zeile sagt es
				m._say("", g.id, getroffen.id, 0, wurf, false, false, "WEB")
				var stand := Arena.punkt(m, getroffen)
				_gehe(getroffen, _stueck_ziel(getroffen, g))     # 2152: das Netz zieht den Getroffenen ein Feld heran
				getroffen.gl.minus += 1
				var zieht: bool = Arena.punkt(m, getroffen).distance_to(stand) > Arena.GLEICH
				# der Getroffene ist der Handelnde der Meldung: das Bild wartet, bis er herangezogen ist
				m._say(m.fmt(m.pick("MSG130_WEBHOLDS" if zieht else "MSG_NETZ_HAFTET"), m.lang, [g.name(m.lang), getroffen.name(m.lang)]),
						getroffen.id, null, 0, null, false, false, "KERBE_NETZ")
			g.gl.netz_leer = [] if Arena.punkt(m, g).distance_to(Arena.punkt(m, f)) < weit - Arena.GLEICH else [String(f.id), Arena.punkt(m, f)]
			continue
		if String(g.b.get("art", "nah")) != "nah":     # Schütze: aus nah zurück, dann Schuss
			if ab(g, f) == NAH and kerbe >= 2:
				_auf_fern(g, f)
				kerbe -= _i("schritt")
			var gr: bool = p.gross and kerbe >= _i("gross_kosten")
			if m.dice.randf() < float(g.gl.chance):
				auf_held(g, f, _f("gross_faktor") if gr else 1.0, gr)
			continue
		if p.art == "lauern" and ab(g, f) > NAH:     # Regel 17
			g.gl.lauert = 1
			g.gl.kerben_bereit = 1
			g.gl.lauerte = true
			_lauer_sagen(g, f, false)
			continue
		g.gl.lauerte = false
		var fr := 99 if (hetzt and g.gl.herr == leit) else frei(String(g.gl.tempo))
		if m._ebene_an():
			m._ebene().klemme_reset(g.id)
		var vorher := Arena.punkt(m, g).distance_to(Arena.punkt(m, f)) if _hat_netz(g) and ab(f, g) > NAH else 0.0
		kerbe = _heran(g, f, kerbe, fr)
		if not g.standing() or ab(g, f) > NAH:
			if _hat_netz(g) and Arena.punkt(m, g).distance_to(Arena.punkt(m, f)) > vorher - Arena.GLEICH and not _unterwegs(g, f):
				g.gl.heran_fest = [Arena.punkt(m, g), Arena.punkt(m, f)]
			continue
		if not bool(g.gl.gs_im_weg) or bool(g.gl.get("gs_nachholen", false)):     # 2152: wer schon nah stand, bekommt den Gegenschlag vor dem Schlag
			_gegenschlag(f, g)     # die Antwort löst keine Antwort aus
		if _abbruch(g):     # Regel 8 (Sokrates 01.12., 03:45): tot oder getaumelt, kein Schlag mehr, auch aus nah
			continue
		g.gl.erase("netz_leer")     # sie beißt: auf Abstand darf sie das Netz wieder versuchen (_netz_lohnt)
		if p.art == "prankenhieb" and kerbe >= int(P["prankenhieb_kosten"]):     # Krogg: Ring zum Ausweichen, Wehr hilft nicht
			kerbe -= int(P["prankenhieb_kosten"])
			zaehler.prankenhieb += 1
			if g.gl.ueb and g.gl.erster:
				g.gl.erster = false
			var r = auf_held(g, f, _f("gross_faktor"), true, 0.0, false)
			if r != null and float(r) > 0.0:
				_auf_fern(getroffen, g)     # schleudert den Getroffenen auf fern
			g.gl.offen = true
		elif p.gross and kerbe >= _i("gross_kosten"):     # Regel 16
			kerbe -= _i("gross_kosten")
			if g.gl.ueb and g.gl.erster:
				g.gl.erster = false
			var rs: Variant = auf_held(g, f, _f("gross_faktor"), true)
			if bool(p.get("springt", false)) and rs != null and float(rs) > 0.0:
				_umreissen(g, getroffen)
		else:
			kerbe -= _i("tun")
			var U: Dictionary = m._ueberfall()
			if g.gl.ueb and g.gl.erster and not m.smoke_thrown:     # Überfall: der erste Treffer mit Wucht und Ring, betäubt
				if auf_held(g, f, float(U["erster_treffer_faktor"]), true) != null:
					g.gl.erster = false
					if m.dice.randf() < float(U["betaeubt_chance"]):
						getroffen.gl.betaeubt = int(U["betaeubt_zuege"])
			elif m.dice.randf() < float(g.gl.chance):
				var UM: Dictionary = BrsKampf.w()["merkmale"]["umreissen"]
				if auf_held(g, f) != null and g.gl.umr and m.dice.randf() < float(UM["chance_bei_treffer"]):
					_umreissen(g, getroffen)
			else:     # 399.2b wie alt (Mars._foe_turn): der Jungwolf knurrt, wagt aber keinen Biss
				m._say(m.fmt(m.pick("MSG399_GROWLS"), m.lang, [g.name(m.lang)]), g.id, null, 0, null, false, false, "GROWLS")
		if not g.standing() or m.outcome != "ONGOING":     # am Gegenstoß gefallen (Auf Abstand)
			continue
		if art == "Riesenfledermaus" and kerbe >= 1:     # löst sich
			_auf_fern(g, f)
			kerbe -= _i("schritt")
		elif kerbe > 0 and art in w()["lauern_arten"]:     # Regel 17: übrige Kerben lauert
			g.gl.lauert = 1
			g.gl.kerben_bereit = kerbe
			if ab(g, f) > NAH:     # 322.5: sichtbar und im Bericht, nur wenn er auf einen Herankommenden wartet
				_lauer_sagen(g, f, false)
	_weg_melden(davor)


## Umreißen (werte.json „merkmale“ „umreissen“; Anspringen, Chef 08.12., 22:50 „4A“): [f] liegt, sein nächster Zug hat eine Kerbe
## weniger, sein nächster Angriff Ungunst; er steht in seinem Zug auf und handelt (702 C). Zeile und Stichwort wie alt (Mars._strike)
func _umreissen(g: RefCounted, f: RefCounted) -> void:
	if not f.standing() or m.outcome != "ONGOING":
		return
	if not bool(f.gl.get("am_boden", false)):
		f.gl.minus += 1
	f.gl.liegt = true
	f.gl.am_boden = true
	m._say(m.fmt(m.pick("MSG547_STOSS" if m.sturz_zwischentext else "MSG130_POUNCEHITS"), m.lang, [g.name(m.lang), f.name(m.lang)]), g.id, f.id, 0, null, false, false, "POUNCED")


## Regel 19 (Chef 28.12., 15:43, Daumen): auch die angesagte Heilung bricht wie der große Schlag, wie der Tipp es sagt
## ([870.14.ansage.gather], [1601.ansage.segen]): Grak „sammeln“, Schamane „heilen“
const HEILUNG := ["heilen", "sammeln"]


func _brechbar(p: Dictionary) -> bool:
	return bool(p.get("gross", false)) or String(p.get("art", "")) in HEILUNG


## Regel 19 Taumeln (1352a A, Chef 16.11., 10:15: „wir schauen uns das mal im Kampf an“; DESIGN-GLUT.md 19): verliert [g] seit seiner
## Ansage eines großen Schlags taumeln_anteil seines Lebens, jeder Schaden zählt (auch Zustände), geht der Schlag ins Leere
## (mars.gd _hurt ruft es nach jedem Schaden an einem Gegner, der noch steht)
func taumeln(g: Variant, schaden: int) -> bool:
	var p: Dictionary = g.gl.get("plan", {})
	if schaden <= 0 or not _brechbar(p):
		return false
	g.gl.verlust_seit_ansage = int(g.gl.get("verlust_seit_ansage", 0)) + schaden
	if float(g.gl.verlust_seit_ansage) < _f("taumeln_anteil") * float(g.max_hp):
		return false
	zaehler.getaumelt += 1
	return brechen(g)


## Regel 19: Zurückdrängen, Netz verbrennen, Taumeln lassen einen angesagten großen Schlag von [g] ins Leere gehen; [zeile] statt
## „taumelt“ (Netz verbrennen: die Zeile der Spinnseide)
func brechen(g, zeile := "", von: Variant = null) -> bool:
	var p: Dictionary = g.gl.get("plan", {})
	if not _brechbar(p):
		return false
	var echt := p.duplicate()     # der Name, den die Ansage trägt (Netz werfen, Anspringen …); bei einer Täuschung der des wahren Schlags
	echt.zeigt_gross = p.gross
	var name: Array = _absicht(echt, bool(g.gl.get("kraft", false)), String(g.monster.id)).name
	p.gross = false
	p.zeigt_gross = false
	p.art = "gebrochen"
	m.intents.erase(g.id)
	if zeile != "":
		m._say(zeile, von.id if von != null else null, g.id)
	else:
		m._say(m.fmt(m.pick("MSG72_BROKEN"), m.lang, [g.name(m.lang), name[m.lang]]), null, g.id)
	return true


## Regel 19 Netz verbrennen (1541, Rest aus 1275; DESIGN-GLUT.md 19): Feuer, das die Riesenspinne trifft, während sie das Netz
## angesagt hat, verbrennt es: das Netz geht ins Leere (Zeile [870.14.gegen.spinne]); false ohne angesagtes Netz
func netz_verbrennt(f: Variant, t: Variant) -> bool:
	if not _hat_netz(t) or String((t.gl.get("plan", {}) as Dictionary).get("art", "")) != "netz" or not t.standing():
		return false
	if not brechen(t, m.MSG870_GEGEN_SPINNE[m.lang], f):
		return false
	t.seide_weg = true     # 870.6: die Seide ist verbrannt (lohn.gd lässt sie weg)
	zaehler.netz_verbrannt += 1
	return true
