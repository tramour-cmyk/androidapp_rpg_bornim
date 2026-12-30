class_name Ortsblende
extends Control
# 399.1 Schwarzblende zwischen Orten wie alt (24.1, InterludeUi.kt MapVeil und InterludeVeil, InterludeClock.kt, Interlude.kt):
# der Name des Orts gesperrt, Zierleiste, darunter ein Satz (661: worte_spalte); nur bei haeufigen Wechseln der Name allein (951); eine Tuer
# im Dorf blinzelt nur. Die Worte kommen, stehen, bis sie zu lesen sind (Tippen beendet frueher), gehen, dann steigt der Ort aus
# dem Schwarz. In Godot ist alles schon gezeichnet, wenn die Blende kommt: ohne Ladebalken und Spruch (267.1). Zeiten und Saetze
# aus core: intro.json „blende“ (IntroExport.kt).

signal fertig

const DP := AktionsKnopf.DP
# VeilInk (InterludeUi.kt)
const TEXT := Color("e6ddcb")

static var letzter := {}                  # VeilMemory.last: der zuletzt gezeigte Satz, nie zweimal hintereinander

var art: Dictionary
var art_name := ""
var ms := 0.0
var verlassen := -1.0                     # leaveMs
var lesen := 0.0                          # 556: Lesezeit der Worte (readMs)
var tippt := false
var worte: Control
var steht := false                        # 4.1: nach „Weiter“ steht der Name schon (Ladeblende), nur der Satz kommt
var glut: Control

static func daten() -> Dictionary: return Zwischenbild.daten().get("blende", {})

## 556: der Grund jeder Blende, reines Schwarz ueber den ganzen Schirm
static func schwarz() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color.BLACK
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

## t63.1, 556 (Chef 04.11., 07:52 „teilweise zu kurz zum Lesen“): wie lange Worte mit [zeichen] Zeichen stehen (InterludeClock.readMs);
## alt stand die Blende zwischen Orten, bis die Karte gezeichnet war (Sekunden), in Godot ist alles schon da
static func lese_ms(zeichen: int, d: Dictionary) -> float:
	return float(d.get("lesen_ms", 1000)) + float(d.get("lesen_je_zeichen_ms", 40)) * zeichen

# 951 (Fund t276, Chef 11.11., 13:44: Flüsterwald zeigte nur den Namen; DESIGN-BLENDE 6): Name und Satz bei jedem Besuch, nur bei
# haeufigen Wechseln (der Ort schon [HAEUFIG_AB]-mal unter den letzten [HAEUFIG_FENSTER] betretenen, etwa zum fuenften Mal) nur der
# Name; BLINK von Tuer zu Tuer im Dorf; derselbe Ort neu (Test „ort_neu“) nur der Name. Alt (InterludeClock.kindFor) zeigte ab dem
# zweiten Besuch immer nur den Namen. [vorher] die zuletzt betretenen Orte, neuester hinten (ohne: [besuche])
const HAEUFIG_FENSTER := 8
const HAEUFIG_AB := 4
static var besuche: Array = []

## Chef 26.12. („Ja, dann Haustüren nicht.“): ein Wechsel durch eine Haustür im Dorf, also zwischen zwei Orten der Liste „dorf“
## (Dorf und seine Räume, intro.json blende.dorf); jeder andere Wechsel führt zu Fuß in ein anderes Gebiet und zeigt das Ladebild
static func haustuer(von: String, nach: String) -> bool:
	var dorf: Array = daten().get("dorf", [])
	return von in dorf and nach in dorf

static func art_fuer(von: String, nach: String, erster: bool, vorher = null) -> String:
	if von == "" or erster: return "FULL"
	if haustuer(von, nach): return "BLINK"
	if von == nach: return "NAME"
	var l: Array = besuche if vorher == null else vorher
	if l.slice(-HAEUFIG_FENSTER).count(nach) >= HAEUFIG_AB: return "NAME"
	return "FULL"

## 951: [nach] betreten, fuer die Zaehlung der haeufigen Wechsel
static func merke(nach: String) -> void:
	besuche.append(nach)
	if besuche.size() > HAEUFIG_FENSTER: besuche = besuche.slice(-HAEUFIG_FENSTER)

# Interlude.placeLines: was beim Betreten von [karte] passt; nachts kommen die eigenen Saetze der Nacht doppelt ins Los
static func saetze(karte: String, z: Zustand, nacht: bool) -> Array:
	var alle: Array = daten().get("orte", {}).get(karte, []).filter(func(l):
		return (not l.has("nacht") or bool(l["nacht"]) == nacht) and (not l.has("braucht") or z.has(String(l["braucht"]))) \
			and (not l.has("ohne") or not z.has(String(l["ohne"]))))
	var eigen := alle.filter(func(l): return l.has("nacht") and bool(l["nacht"]))
	if eigen.is_empty(): return alle
	return eigen + eigen + alle.filter(func(l): return not l.has("nacht"))

# Interlude.pick: einer zufaellig, nie der letzte, ausser es gibt nur ihn
static func waehle(l: Array, zuletzt, zufall: RandomNumberGenerator):
	if l.is_empty(): return null
	var frei := l.filter(func(x): return x != zuletzt)
	if frei.is_empty(): frei = l
	return frei[zufall.randi_range(0, frei.size() - 1)]

static func glatt(x: float) -> float: return x * x * (3.0 - 2.0 * x)

# InterludeClock.at, alles gezeichnet: [Schleier, Worte, vorbei]
func bei(t: float) -> Array:
	var ein := float(art["ein_ms"]); var aus := float(art["aus_ms"]); var weg := float(art["schleier_aus_ms"])
	if verlassen < 0.0 and (t >= maxf(float(art["mind_ms"]), lesen) or tippt): verlassen = t
	var geht := 1.0 - clampf((t - verlassen) / maxf(1.0, aus), 0.0, 1.0) if verlassen >= 0.0 else 1.0
	var w := 0.0
	if art_name != "BLINK":
		w = glatt(minf(1.0 if ein == 0.0 else clampf(t / ein, 0.0, 1.0), geht))
	var s := 1.0 - glatt(clampf((t - verlassen - aus * 2.0 / 3.0) / weg, 0.0, 1.0)) if verlassen >= 0.0 else 1.0
	return [s, w, s <= 0.0]

func _init(art_: String, name_: String, satz, steht_ := false, bild := "") -> void:
	art_name = art_
	steht = steht_
	art = daten().get("arten", {}).get(art_, {"ein_ms": 0, "mind_ms": 0, "aus_ms": 0, "schleier_aus_ms": 500})
	if art_ != "BLINK":
		lesen = lese_ms(name_.length() + (Sprache.t(satz).length() if satz != null else 0), daten())
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# 556 (Chef 04.11., 07:52: „nicht komplett schwarz im Hintergrund, sondern haben ein ‚Leuchten‘ in der Mitte. Bitte klassische
	# schwarz. Das andere wirft Ringe.“): reines Schwarz statt der Vignette (der Radialverlauf in 8 Bit zeigte Stufen)
	add_child(Ortsblende.schwarz())
	worte = Ortsblende.worte_spalte(name_, Sprache.t(satz) if satz != null else "")
	if steht:
		glut = Ladeglut.new()
		# 4.5 (Chef 08.12., 16:24, 2a): das Ladebild bleibt, wo es war; Name und Zierleiste darüber, der Satz kommt darunter
		var flaeche: Control = Ladebild.flaeche(bild) if bild != "" else null
		if flaeche: add_child(flaeche)
		var kopf := Ortsblende.kopf_mittig(worte, glut)
		if flaeche: Ladebild.kopf_oben(kopf)
		add_child(kopf)
	else:
		var mitte := CenterContainer.new()
		mitte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(mitte)
		mitte.add_child(worte)
	_stelle()

## 4.1 (Chef 07.12., 21:1x „Passt“ zum Entwurf): Name und Zierleiste genau in der Mitte des Schirms, darunter die Glut; so steht der
## Name in der Ladeblende des Hauptmenüs und in der Ortsblende danach an derselben Stelle, der Satz kommt darunter dazu
const KOPF := 3                           # Name, Lücke, Zierleiste
const GLUT_ABSTAND_DP := 22.0

static func kopf_mittig(w: VBoxContainer, gl: Control) -> Control:
	var halter := Control.new()
	halter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	halter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	halter.add_child(w)
	gl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	halter.add_child(gl)
	var stelle := func():
		w.custom_minimum_size.x = halter.size.x - 2 * 36 * DP
		w.size = w.get_combined_minimum_size()
		var kopf := 0.0
		for i in mini(KOPF, w.get_child_count()): kopf += (w.get_child(i) as Control).get_combined_minimum_size().y
		w.position = Vector2((halter.size.x - w.size.x) / 2, halter.size.y / 2 - kopf / 2)
		gl.size = gl.get_combined_minimum_size()
		gl.position = Vector2((halter.size.x - gl.size.x) / 2, w.position.y + kopf + GLUT_ABSTAND_DP * DP)
	halter.resized.connect(stelle)
	w.minimum_size_changed.connect(stelle)
	return halter

## 661 (Chef 08.11., 15:11; 10.11., 09:34 Kramladen „wieder relativ klein“; 10:17 „die Blenden wie von dir vorgeschlagen …
## gebrochene Zierleiste gefällt mir“): ein Aufbau fuer alle Blenden, Ort, Rast (753), Kampf normal, Hinterhalt, Boss: der Name
## gesperrt so gross wie die Titel der Schirme ohne Kasten (549a), darunter deren Zierleiste mit Raute (Spielstaende.zier), dann der
## Satz gross, beim Kampf darunter der Satz des Gegners etwas kleiner. Der Kampf unterscheidet sich nur durch Tempo und Klang, der
## Hinterhalt dazu durch die gebrochene Zierleiste. Vorher (556, 753, 402): Name 13 sp, Goldstrich 44 dp, Satz 19 sp; im Kampf
## erst der Satz, dann Strich und Name 24/30 sp.
const NAME_SP := Stil.TITEL_SP            # 22 sp wie die Titel der Schirme (586a)
const SATZ_SP := 21.0
const SATZ_ZEILE := 31.0
const NEBEN_SP := 17.0
const NEBEN_ZEILE := 25.0

static func worte_spalte(name_: String, satz: String, neben := "", gebrochen := false) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	v.add_child(_zeile(name_.to_upper().replace("ß", "SS"), NAME_SP, Stil.GOLD, 3.0, 0.0))
	v.add_child(Stil.luecke(8))
	v.add_child(zier(gebrochen))
	if satz != "":
		v.add_child(Stil.luecke(14))
		v.add_child(_zeile(satz, SATZ_SP, TEXT, 0.6, SATZ_ZEILE))
	if neben != "":
		v.add_child(Stil.luecke(14))
		v.add_child(_zeile(neben, NEBEN_SP, Color(TEXT, 0.8), 0.4, NEBEN_ZEILE))
	return v

static func _zeile(text: String, sp: float, farbe: Color, sperrung: float, zeile_sp: float) -> Label:
	var l := Stil.zeile(text, sp, farbe, sperrung)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if zeile_sp > 0.0: l.add_theme_constant_override("line_spacing", int((zeile_sp - sp * 1.2) * Stil.SP))
	return l

## die Zierleiste der Schirme (549a); beim Hinterhalt gebrochen: jede Seite zweimal gerissen und versetzt, die Raute gespalten
static func zier(gebrochen := false) -> Control:
	if not gebrochen: return Spielstaende.zier()
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 14 * DP)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var mi := c.size / 2
		var w := 1.0 * DP
		var x := c.size.x
		# je Seite drei Stuecke mit zwei Rissen (Luecke 1,5 dp), aussen ruhig, zur Raute hin staerker versetzt (dp)
		var luecke := 1.5 * DP
		for seite in [[x * 0.12, mi.x - 10 * DP, [0.0, 1.6, -1.2]], [x * 0.88, mi.x + 10 * DP, [0.0, -1.6, 1.2]]]:
			var aussen: float = seite[0]; var innen: float = seite[1]
			var punkte := [aussen, lerp(aussen, innen, 0.55), lerp(aussen, innen, 0.8), innen]
			var richtung := signf(innen - aussen)
			for i in 3:
				var von: float = punkte[i] + (richtung * luecke / 2 if i > 0 else 0.0)
				var bis: float = punkte[i + 1] - (richtung * luecke / 2 if i < 2 else 0.0)
				var y: float = mi.y + float(seite[2][i]) * DP
				c.draw_line(Vector2(von, y), Vector2(bis, y), Stil.RIM, w, true)
		# Raute senkrecht gespalten, die Haelften gegeneinander versetzt
		var r := 4.5 * DP
		var links := mi + Vector2(-1.4, -1.0) * DP
		var rechts := mi + Vector2(1.4, 1.0) * DP
		c.draw_polyline(PackedVector2Array([links + Vector2(0, -r), links + Vector2(-r, 0), links + Vector2(0, r)]), Stil.GOLD, w, true)
		c.draw_polyline(PackedVector2Array([rechts + Vector2(0, -r), rechts + Vector2(r, 0), rechts + Vector2(0, r)]), Stil.GOLD, w, true))
	return c

func _ready() -> void:
	if not steht: worte.custom_minimum_size.x = get_viewport_rect().size.x - 2 * 36 * DP
	_stelle()

# 619 (Chef 07.11., 268.18: „Aktionsknopf drückt die Blende gleich mit weg“): wie alt (InterludeUi detectTapGestures) zaehlt nur ein
# ganzer Tipp auf der Blende, Druck und Loslassen; ein Finger, der schon unten war, als sie kam, beendet sie nicht
var unten := false

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) and not e is InputEventScreenTouch: return
	if e.pressed: unten = true
	elif unten: tippt = true
	accept_event()

func _process(dt: float) -> void:
	ms += Bildzeit.ms(dt)   # 2097: ein langes Bild zaehlt hoechstens Bildzeit.DECKEL_MS
	if _stelle():
		set_process(false)
		fertig.emit()

func _stelle() -> bool:
	var b := bei(ms)
	modulate.a = b[0]
	if steht:
		# 4.1: der Name steht, bis die Blende geht; der Satz kommt wie sonst; die Glut erlischt, während der Satz kommt
		# ohne Zeit zum Ausblenden (BLINK, hinaus ins Dorf) geht der Name mit dem Bild, statt vor ihm zu verschwinden
		var geht := 1.0 - clampf((ms - verlassen) / float(art["aus_ms"]), 0.0, 1.0) if verlassen >= 0.0 and float(art["aus_ms"]) > 0.0 else 1.0
		for i in worte.get_child_count(): (worte.get_child(i) as CanvasItem).modulate.a = glatt(geht) if i < KOPF else b[1]
		glut.modulate.a = 1.0 - glatt(clampf(ms / maxf(1.0, float(art["ein_ms"])), 0.0, 1.0))
	else: worte.modulate.a = b[1]
	if b[0] < 0.5: mouse_filter = Control.MOUSE_FILTER_IGNORE   # der Ort nimmt das Tippen wieder, sobald er aufsteigt
	return b[2]
