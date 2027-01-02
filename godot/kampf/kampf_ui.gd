# 348.7: Oberfläche des Kampforts nach SkirmishScreen.kt (schwarzer Stil, Theme.kt Veil): unten ein schwarzer Kasten mit
# dünnem Goldrand: Kampfbericht (nur ganze Zeilen, die neueste hell, Schaden hervorgehoben, „▴ ganzer Bericht“), je
# Mitglied ein Kasten (Farbmarke, Name, Balken in Lebensfarbe, „14/14“, ZP), zwei Knopfzeilen in Großbuchstaben. In der
# Szene: Zugleiste oben links mit ▶, Lebensbalken nur über Gegnern, gerahmte Ansagen „! Anspringen“ ohne Überlappen,
# Ring am Boden unter dem, der dran ist, Dreiecke vor den Füßen der Angezielten, Würfelkasten, Schalter Würfel.
# Maße in dp (Breite / 412), Schrift Alegreya wie im alten Spiel.
extends CanvasLayer

const Mars = preload("res://regeln/mars.gd")
const Figur = preload("res://kampf/figur.gd")     # 494: Figur.vier
const Zauber = preload("res://kampf/zauber.gd")
const VfxZauberSkript = preload("res://kampf/vfx_zauber.gd")
const Tafel = preload("res://kampf/tafel.gd")
const Vorbereiten = preload("res://kampf/vorbereiten.gd")
const Zustandsbild = preload("res://kampf/zustandsbild.gd")     # 1036: Zustände an der Figur
const Tips = preload("res://kampf/marstips.gd")
const SchussHeld = preload("res://kampf/schuss_held.gd")     # t332.9: Zahlen zur Sehne (regeln/schuss_held.json)
const Kerbbild = preload("res://kampf/kerbbild.gd")     # 930.7: Bedienung und Kerbmarken des Kerbensystems     # 536: Texte für langes Drücken (MarsTips.kt)
const HINWEIS_REIHE := "kampf_hinweis_reihe"     # 836: Flagge im Spielstand, der Reihenhinweis ist gezeigt
const HINWEIS_KERBEN := "kampf_hinweis_kerben"     # Kampf lesbar: die Erklärung der Kerben ist gezeigt

# Theme.kt, Veil
const TEXT := Color("#E6DDCB")
const DIM := Color("#948A78")
const GOLD := Color("#B59A6A")
const BRIGHT := Color("#D9BC82")
const RIM := Color(0.710, 0.604, 0.416, 0.67)
const RING_LEUCHT := Color("#FFF2C8")     # 1039: der Zielring im Fenster für „Perfekt“
const LINE := Color("#9A8155")
const WARN := Color("#D9785A")
const RAISED := Color("#17140F")
const FRIEND_COLORS := [Color("#7FB6E8"), Color("#CB9BE3"), Color("#6FCFC0")]
const ROLL_MS := 2500
const ROLL_FADE_MS := 400
## 249 (BattleBlood.kt Gore): was aus einem Getroffenen kommt, dunkel und hell; Untote sickern oder splittern, die Gallerte spritzt Schleim
const GORE := {
	"BLOOD": [Color("#6E0C12"), Color("#A4161E")], "ICHOR": [Color("#2E2416"), Color("#5A4A2A")],
	"BONE": [Color("#B8AE9C"), Color("#E8E0D0")], "SLIME": [Color("#9A7020"), Color("#D8A83A")],
}

var kampfort
var lang := 0
var root: Control
var overlay: Control
var panel: PanelContainer
var log_area: Control
var log_box: PanelContainer     # 532: weicht der rollbaren Tasche, solange sie offen ist
var party_row: HBoxContainer
var orders: VBoxContainer
var full_log: PanelContainer
var tip: Label
var verdict: Label
var verdict_antwort: Label
var ring_ergebnis := ""     # 785.12: Ergebnis des letzten Rings, solange sein Urteil steht
var ring_hilfe := false     # 785.12: [219T.jetzt] über dem ersten Ring je Spielstand
var lines: Array = []
var pick := "main"
var pick_arg = null
var ring_target := ""
var ring_t0 := 0
var roll_shown = null
var roll_at := 0
var hint_rect := Rect2()     # das Band hinter dem Hinweis unter dem Ring (leer: kein Ring)
var sign_rects := []      # Ansagen dieses Bildes, damit der Würfelkasten ihnen ausweicht
var frei_halten := []     # 1024: Anzeigen über dem Kampfort (Bildrate im Testmodus, spiel.gd), auf die keine Ansage darf
var sign_of := {}         # Ansage je Gegner in diesem Bild; Lebensbalken und Zustände hängen an ihr
var balken_of := {}       # 438: Messung (tests/wolf_mess_438.gd): Ort der Lebensleiste je Gegner in diesem Bild
var sign_wahl := {}       # 438: Platz der Ansage im letzten Bild je Gegner [Platz, mit Strich, Höhe]
var glatt := {}           # 438: gezeigter Ort je Ansage und Balken [Ort, Zeit]
var bar_unten := {}       # 438: Balken unter den Pfoten [ja, seit wann der andere Platz besser wäre]
const GLATT_MS := 120.0
const GLATT_DP_MS := 1.0      # 438: höchstens 33 dp je Bild bei 30 Bildern/s (Messung: Sprung ab 40 dp)
var dp := 2.6
var font: Font
var font_px := 38
## Freier Schirm (Chef 28.12., 17:18 „Clean-Screen-Schalter … dass ich keine Anzeigen kriege“, 18:39 „Dafür soll bitte fast alles
## ausblenden.“): aus heißt, das Bild trägt keine Zahlen, Namen, Balken, Ansagen, Zeichen und Zugleiste, der Kampfbericht ist zu. Es
## bleiben Knöpfe und Gruppenkasten unten, dieser Schalter, Zielring und Weg der Vorschau, die Namen bei der Zielwahl, das Daumenmenü
## und der Abwehrring. Die Wahl steht in Bedienung.kampfanzeigen (260, Chef 20.10.: gespeichert)
var dice_on := true
## 249: das Blut des letzten Treffers {by, on, crit, hurt, gore, seed, t0}; ein neuer Treffer ersetzt es wie im alten MARS
var bleeding := {}
## 348.7 (Rest aus 249): laufende Zauber und Pfeile {kind, by, on, crit, missed, seed, t0}, je Treffer einer (BattleFxLayer)
var spells: Array = []
var _vfx_zauber: Array[Dictionary] = []
var zauber := Zauber.new()
var kerbe     # 930.7 (kerbbild.gd), nur mit dem Schalter Mars.kerbe tätig
## 1036: was die Zustände an den Figuren zeigen (zustandsbild.gd), dazu das Aufflackern je Runde {on, st, seed, t0}
var zustandsbild := Zustandsbild.new()
var flares: Array = []
var tafel     # 348.7a: Pinsel in der 3D-Szene (tafel.gd), beim ersten Zauber
## Leistung (Probe-Log „Tafeln“): Ecken und Mikrosekunden des letzten Bilds mit Zaubern
var tafel_ecken := 0
var tafel_us := 0
var spell_seed := 0
var dice_rect := Rect2()
var karte_rect := Rect2()     # (6) Schalter Draufsicht
var tempo_rect := Rect2()      # 600: Tempo (im Spiel), links neben dem Auge
var win_rect := Rect2()        # 272 (Testmodus): Haken gewinnt, Kreuz verliert sofort
var lose_rect := Rect2()
var hilfe_rect := Rect2()      # Goslar 16.12. (Chef 16.12., 08:54/09:00): „?“ öffnet den Kampfteil des Handbuchs


func t(de: String, en: String) -> String:
	return de if lang == 0 else en


## 551: Halbmesser der unteren Bildschirmecken in dp wie alt DeviceInfo.cornerDp() (Display.getRoundedCorner, unten links
## und rechts, das größere), über das Plugin AndroidRuntime; ohne Gerät, vor Android 12 oder ohne Antwort 13 dp wie bisher.
static var ecke := -1.0
# 1039 (Lauf 383): Uhr für Ring und Würfelzeile; im Spiel die echte Zeit. Im Film (--write-movie, 6 % Echtzeit) setzt der Film eine
# Uhr nach Bildern, sonst lief der große Ring in 4 Bildern zu und die Würfelzeile stand 0,3 s statt 2,5 s
var uhr: Callable = Time.get_ticks_msec
static func ecke_dp(_vp: Viewport) -> float:
	if ecke >= 0.0:
		return ecke
	ecke = 13.0
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return ecke
	var act = Engine.get_singleton("AndroidRuntime").getActivity()
	var d = act.getDisplay() if act != null else null
	if d == null:
		return ecke
	var px := 0
	for pos: int in [3, 2]:     # RoundedCorner.POSITION_BOTTOM_LEFT, POSITION_BOTTOM_RIGHT
		var rc = d.getRoundedCorner(pos)
		if rc != null:
			px = maxi(px, int(rc.getRadius()))
	var w := DisplayServer.window_get_size()
	if w.x > 0:
		ecke = float(px) * 412.0 / float(w.x)     # dp wie dp = Breite / 412 (Gerät ohne runde Ecken: 0 wie alt)
	print("551: Bildschirmecke unten %d px, %.1f dp" % [px, ecke])
	return ecke


## 552 (Chef 04.11., 00:22, Build 249: „MARS Zugreihenfolge oben fehlt“; oben nur ein schwarzer Streifen): die Welt legt über
## alles ein schwarzes Band, so hoch wie die Kamera des Handys (Rand, 399.4, Ebene 119 über dem Kampf); der Kampf kannte es nicht
## und zeichnete die Zugleiste darunter. Dieselbe Höhe wie das Band (beim Start der Welt), sonst die sichere Fläche jetzt.
var turns_top := 0.0     # Oberkante der Zugleiste (Test zugleiste_552)
var turns_bottom := 0.0     # 997: Unterkante der Zugleiste
func rand_oben() -> float:
	return Rand.beim_start if Rand.beim_start >= 0.0 else Rand.oben(get_viewport())


## 946 (Chef 11.11., 13:29, Bild t276: „! Anspringen“ des dritten Wolfs unter der Zugleiste, nur „!ger“ sichtbar): höchste Lage
## für Ansagen und Zustände, 4 dp unter der Zugleiste (_draw_turns: Rand oben und Schriftgröße des Handys); vorher fest 34 dp,
## mit Rand 110 und Schrift 1,3 lag die Leiste bis 198 px, die Ansage bei 185 (ansage_946)
## Fund 27.12. (Schrift 1,3, vier Kämpfer): die Leiste bricht in eine zweite Zeile um, das Urteil stand auf deren Höhe. Darum
## mindestens 4 dp unter der gezeichneten Unterkante (turns_bottom); einzeilig ist das derselbe Wert wie die Rechnung
func oben_frei() -> float:
	return maxf(6 * dp + rand_oben() + sp(13) * 1.35 + 4 * dp, turns_bottom) + 4 * dp


## Schriftgröße wie Theme.kt im schwarzen Stil: sp × 0,95 × 1,04, mindestens 13,7 sp. 544 (Chef 04.11., 16:58: „relativ klein,
## aber die Schriftart müsste passen“): wie alt und wie die übrigen Schirme seit 498 mit der Schriftgröße des Handys (Compose sp =
## dp × fontScale; Stil.schriftfaktor), der Kampf rechnete fest mit 1
func sp(v: float) -> int:
	return int(maxf(v * 0.95 * 1.04, 13.7) * dp * Stil.schriftfaktor)


static func hp_color(frac: float) -> Color:
	return Color("#48C858") if frac > 0.5 else (Color("#F0C030") if frac > 0.2 else Color("#E04030"))


func _ready() -> void:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	kerbe = Kerbbild.new(self)
	Bedienung.lade()
	dice_on = Bedienung.kampfanzeigen
	dp = vs.x / 412.0
	font_px = sp(15)
	# 544 (Chef 03.11., 23:49 „Stimmt die Schrift?“): load_dynamic_font liest die rohe .ttf, die im APK fehlt (dort steht nur die
	# importierte .fontdata, export_presets include_filter); der Kampf zeigte die Ersatzschrift. Jetzt über den Import wie stil.gd
	var ff = load("res://kampf/schrift/alegreya_regular.ttf")
	font = ff if ff is Font else ThemeDB.fallback_font
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var th := Theme.new()
	th.default_font = font
	th.default_font_size = font_px
	root.theme = th
	add_child(root)
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.draw.connect(_draw_overlay)
	overlay.gui_input.connect(_scene_input)
	root.add_child(overlay)
	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# SkirmishScreen: full width, only clear of the screen's rounded corners (a third of their radius, 335); 551 (Chef 04.11.,
	# 00:21, Build 249: „MARS Kasten links und rechts unten wird unterbrochen angezeigt“, wie alt 335 am 23.10.): Godot nahm
	# geschätzte 13 dp, alt fragte DeviceInfo.cornerDp() das Gerät; jetzt ebenso über AndroidRuntime, am Rechner keine Ecke
	var m := (ecke_dp(get_viewport()) * 0.3 + 2.0) * dp if OS.get_name() == "Android" else 0.0
	panel.offset_left = m
	panel.offset_right = -m
	panel.offset_bottom = -m
	# 833: Stil des Kastens in _stil_833 (heute Goldrand; A ohne Rahmen)
	# below the scene the screen is black (SkirmishScreen: the box stands under the scene, not over it)
	backdrop = ColorRect.new()
	backdrop.color = Color.BLACK
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(backdrop)
	root.add_child(panel)
	# the scene ends above the box: when the box takes its real height, the camera fits again (Lauf 11: Helden verdeckt)
	panel.resized.connect(panel_passt)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", int(Wirkzeichen.wert("spalte_luecke_dp") * dp))
	panel.add_child(col)
	zier_833 = Spielstaende.zier()     # 833 A: oben die Zierlinie der Schirme statt des Rahmens
	col.add_child(zier_833)
	log_box = PanelContainer.new()
	log_box.custom_minimum_size = Vector2(0, 116 * dp)
	log_box.mouse_filter = Control.MOUSE_FILTER_STOP
	log_box.gui_input.connect(func(ev):
		if _pressed(ev):
			_show_full_log(true))
	col.add_child(log_box)
	log_area = Control.new()
	log_area.clip_contents = true
	log_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_area.draw.connect(_draw_log)
	log_box.add_child(log_area)
	linie_833.append(Spielstaende.linie())     # 833 A: schlichte Linien zwischen Bericht, Gruppe und Befehlen
	col.add_child(linie_833[0])
	party_row = HBoxContainer.new()
	party_row.add_theme_constant_override("separation", int(8 * dp))
	col.add_child(party_row)
	linie_833.append(Spielstaende.linie())
	col.add_child(linie_833[1])
	orders = VBoxContainer.new()
	orders.add_theme_constant_override("separation", int(6 * dp))
	orders.custom_minimum_size = Vector2(0, 106 * dp)
	col.add_child(orders)
	_stil_833()
	tip = Label.new()
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.visible = false
	tip.add_theme_color_override("font_color", TEXT)
	# Erklärtext wie Muster 326 (Chef 23.12.: „Alle Pop-up-Erklärtexte machen wir wie A. Einheitlich.“; ersetzt 833 A „ohne Goldrand“):
	# Grund, Rand und Schrift wie Menue.erklaer_kasten; Lage und die 6 s bleiben
	tip.add_theme_font_override("font", Stil.variante(0.0))
	tip.add_theme_font_size_override("font_size", int(round(14 * Stil.SP)))
	tip.add_theme_constant_override("line_spacing", int(round(2 * Stil.SP)))
	tip.add_theme_stylebox_override("normal", Menue.erklaer_grund())
	# 785.15 (alt SkirmishScreen.kt 1354–1358 clickable { tip = null }): ein Tipp auf das Erklärfenster schließt es
	tip.mouse_filter = Control.MOUSE_FILTER_STOP
	tip.gui_input.connect(_tip_eingabe)
	tip.draw.connect(_tip_pfeile)
	root.add_child(tip)
	# 785.10 (259, alt SkirmishScreen.kt 1340–1345): „Schnell ›“ im leichten Kampf am Zug der Gruppe, unten links in der Szene,
	# schwarz mit Rand wie die Schalter rechts; langes Drücken erklärt ([259T.tip])
	schnell_knopf = _button(t("Schnell ›", "Quick ›"), true, func() -> void: kampfort.schnell(), false, true, SCHNELL_TIP)
	schnell_knopf.text = t("Schnell ›", "Quick ›")
	schnell_knopf.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	schnell_knopf.custom_minimum_size = Vector2(0, 40 * dp)
	for art: String in ["normal", "hover", "pressed", "disabled"]:
		schnell_knopf.add_theme_stylebox_override(art, _box(Color.BLACK, RIM, 10, 6, 1.0))
	schnell_knopf.add_theme_color_override("font_color", GOLD)
	schnell_knopf.visible = false
	root.add_child(schnell_knopf)
	verdict = Label.new()
	verdict.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	verdict.add_theme_font_size_override("font_size", sp(20))
	verdict.add_theme_color_override("font_color", BRIGHT)
	verdict.add_theme_color_override("font_outline_color", Color.BLACK)
	verdict.add_theme_constant_override("outline_size", int(4 * dp))
	verdict.visible = false
	root.add_child(verdict)
	verdict_antwort = Label.new()     # 785.12: die Antwort der Klasse unter dem Urteil (alt SkirmishScreen 1326)
	verdict_antwort.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	verdict_antwort.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	verdict_antwort.add_theme_font_size_override("font_size", sp(15))
	verdict_antwort.add_theme_color_override("font_color", GOLD)
	verdict_antwort.add_theme_color_override("font_outline_color", Color.BLACK)
	verdict_antwort.add_theme_constant_override("outline_size", int(4 * dp))
	verdict_antwort.visible = false
	root.add_child(verdict_antwort)
	full_log = PanelContainer.new()
	full_log.set_anchors_preset(Control.PRESET_FULL_RECT)
	full_log.offset_top = rand_oben()     # 552: der ganze Bericht beginnt unter dem Band über der Kamera
	full_log.add_theme_stylebox_override("panel", _box(Color.BLACK, GOLD, 10, 10, 1.0))
	full_log.visible = false
	full_log.mouse_filter = Control.MOUSE_FILTER_STOP
	full_log.gui_input.connect(_full_log_input)
	Zurueck.melde(full_log, func() -> void: _show_full_log(false))     # 833 A, 549a: Android-Zurück schließt den Bericht (nur offen)
	root.add_child(full_log)
	_stil_833()
	# 836 (Homer 830) „Nahkampf erreicht nur die vordere Reihe.“ entfällt (Chef 09.12., 14:15): die Arena hat keine Reihen mehr; ein Tipp
	# auf einen Gegner, an den der Held nicht herankommt, sagt, wer davor steht (kerbbild.gd tippen, [kl.nicht_heran])
	if not kampfort.mars.arena_an and not kampfort.flaggen.has(HINWEIS_REIHE):
		log_line(t("Nahkampf erreicht nur die vordere Reihe.", "Melee reaches only the front row."))
		kampfort.flaggen[HINWEIS_REIHE] = true


## 399.2 (Test 133, Chef 16:4x: Schalter Position und Schaden „gehen nicht“): ein Tippen kommt als Berührung und als
## nachgebildete Maus (am Rechner umgekehrt, emulate_touch_from_mouse); beide zählten, der Schalter sprang hin und zurück.
## Nur das echte Ereignis zählt, das nachgebildete trägt DEVICE_ID_EMULATION.
func _pressed(ev) -> bool:
	if ev.device == InputEvent.DEVICE_ID_EMULATION:
		return false
	return (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed)


## Kampfkamera Teil 2 (Thread Martin, Chef 14.12., 16:20/16:21: „wenn der Held am Zug ist, dass der Spieler selber die Kamera frei
## drehen kann, wie auf der Geländekarte … soll ja meine Berührung des Bildschirms nichts dafür sorgen, dass ich irgendwelche Wege
## auswähle“): zwei Finger drehen und kneifen wie auf der Geländekarte (steuerung.gd), ein Finger wischt waagerecht zum Drehen; am Rechner
## Mausrad und rechte Taste. Sobald ein zweiter Finger liegt oder der Finger weiter als ein Tipp wandert, ist es kein Tipp mehr: bis alle
## Finger los sind, geht nichts an die Wahl (kein Weg, kein Ziel, kein Hinweis).
var _finger := {}
var _geste := false
var _wisch_x := 0.0
var _kneif_d := 0.0
var _kneif_w := 0.0

func _kamera_geste(ev: InputEvent) -> bool:
	if kampfort == null or not kampfort.has_method("kamera_drehen"):
		return false
	var d: Dictionary = kampfort.kamera_daten().get("dreh", {})
	if ev is InputEventMouseButton and ev.device != InputEvent.DEVICE_ID_EMULATION:
		var mb := ev as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if mb.pressed and kampfort.spieler_dran():
				kampfort.kamera_kneifen(1.1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.1)
			return true
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			return true
	if ev is InputEventMouseMotion and (ev as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_RIGHT != 0:
		if kampfort.spieler_dran():
			kampfort.kamera_drehen(-(ev as InputEventMouseMotion).relative.x / dp * float(d.get("grad_je_dp", 0.4)))
		return true
	if ev is InputEventScreenTouch:
		var t := ev as InputEventScreenTouch
		if t.pressed:
			_finger[t.index] = t.position
			if _finger.size() >= 2:
				_geste_an()
				var ks := _finger.keys()
				_kneif_d = (_finger[ks[0]] as Vector2).distance_to(_finger[ks[1]])
				_kneif_w = ((_finger[ks[1]] as Vector2) - (_finger[ks[0]] as Vector2)).angle()
			else:
				_wisch_x = t.position.x
		else:
			_finger.erase(t.index)
			if _geste:
				if _finger.is_empty():
					_geste = false
				return true     # das Loslassen nach einer Geste ist kein Tipp
		return _geste
	if ev is InputEventScreenDrag:
		var g := ev as InputEventScreenDrag
		var vorher: Vector2 = _finger.get(g.index, g.position)
		_finger[g.index] = g.position
		if _finger.size() >= 2:
			_geste_an()
			var ks := _finger.keys()
			var a: Vector2 = _finger[ks[0]]
			var b: Vector2 = _finger[ks[1]]
			var dd := a.distance_to(b)
			var ww := (b - a).angle()
			if kampfort.spieler_dran() and _kneif_d > 1.0:
				kampfort.kamera_kneifen(dd / _kneif_d)
				kampfort.kamera_drehen(rad_to_deg(angle_difference(_kneif_w, ww)))
			_kneif_d = dd
			_kneif_w = ww
			return true
		if not _geste and kerbe != null and absf(g.position.x - _wisch_x) > kerbe.TIPP_DP * dp:
			_geste_an()     # ein Finger wandert waagerecht weiter als ein Tipp: Wischen
		if _geste:
			if kampfort.spieler_dran():
				kampfort.kamera_drehen(-(g.position.x - vorher.x) / dp * float(d.get("grad_je_dp", 0.4)))
			return true
	return false


func _geste_an() -> void:
	_geste = true
	druck_t0 = 0
	if kerbe != null:
		kerbe.druck_t0 = 0


func _scene_input(ev) -> void:
	if _kamera_geste(ev):
		return
	if (ev is InputEventScreenTouch or ev is InputEventMouseButton) and ev.device != InputEvent.DEVICE_ID_EMULATION and not ev.pressed:
		druck_t0 = 0     # 536: losgelassen vor der halben Sekunde: kein Hinweis
		if kerbe != null:
			kerbe.losgelassen(ev.position)     # 930.7: ein kurzer Tipp auf Gegner, Helden oder ein Zeichen am Daumen
	if not _pressed(ev):
		return
	var p: Vector2 = ev.position
	if kerbe != null:
		kerbe.gedrueckt(p)
	if kerbe != null and (dice_rect.has_point(p) or karte_rect.has_point(p) or tempo_rect.has_point(p) or lose_rect.has_point(p) \
			or win_rect.has_point(p) or hilfe_rect.has_point(p) or _marke_an(p) != ""):
		kerbe.druck_t0 = 0     # (6) ein Schalter ist kein Tipp in die Szene: das Loslassen stellt keine Vorschau und nimmt keine weg
	if dice_rect.has_point(p):
		dice_on = not dice_on
		Bedienung.kampfanzeigen = dice_on
		Bedienung.speichere()
		roll_shown = null     # was vor dem Umschalten kam, taucht danach nicht wieder auf
		names_until = 0
		refresh()     # der Kampfbericht geht auf oder zu
	elif karte_rect.has_point(p) and kerbe != null:     # (6) Draufsicht auf und zu
		kerbe.vs.karte = not kerbe.vs.karte
		refresh()
	elif tempo_rect.has_point(p):
		kampfort.tempo_wechseln()
	elif lose_rect.has_point(p):
		kampfort.test_end(false)
	elif win_rect.has_point(p):
		kampfort.test_end(true)
	elif hilfe_rect.has_point(p):
		handbuch_zeigen()
	elif _marke_an(p) != "":
		# Tipp auf eine Randmarke: die Kamera fährt für diesen Zug auf die Grundstellung auf, dort steht jede Figur im Bild und ist
		# als Ziel wählbar; der nächste eigene Zug rahmt wieder den Kern (kampfort.kamera_auf_marke)
		kampfort.kamera_auf_marke()
	elif not kampfort.ring_open and _status_tip(p) != "":
		show_tip(_status_tip(p))     # 536: ein Tipp auf ein Zustandsschild erklärt es
	else:
		kampfort.tap()
		druck_t0 = int(uhr.call())     # 536: lange gedrückt auf eine Ansage oder einen Gegner sagt, was er vorhat
		druck_pos = p


## A black box with a thin rim; padding in dp (across, up and down), rim width in dp.
func _box(bg: Color, border: Color, pad_x: float, pad_y: float, rim_dp: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	# 1102 (Chef 13.11., 281.14: Streifen Wald links und rechts neben dem Kampfbericht): StyleBoxFlat malt den Grund nur innerhalb des
	# Rands; ein durchsichtiger Rand (833 A ohne Rahmen) ließ 1 dp Szene durchscheinen. Ohne Farbe kein Rand; die Ränder innen
	# (content_margin) stehen fest, die Maße bleiben
	s.set_border_width_all(0 if border.a <= 0.0 else maxi(1, int(round(rim_dp * dp))))
	s.content_margin_left = pad_x * dp
	s.content_margin_right = pad_x * dp
	s.content_margin_top = pad_y * dp
	s.content_margin_bottom = pad_y * dp
	return s


var fitted_h := -1.0
var backdrop: ColorRect

func panel_height() -> float:
	# the scene ends above the box and its outer margin (SkirmishScreen: weight 1 above, box below)
	return panel.size.y - panel.offset_bottom if panel and panel.size.y > 0 else get_viewport().get_visible_rect().size.y * 0.33


var druck_t0 := 0
var druck_pos := Vector2.ZERO
var _planzeilen_alt := ""


## Netz und Zauber dieses Kampfs, unter der Kampfblende vorbereitet (vorbereiten.gd); ohne Blende (Proben, Tests) nicht
var vorbereiten: Node3D = null

func _process(_dt: float) -> void:
	if vorbereiten == null and kampfort.verhuellt:
		vorbereiten = Vorbereiten.new(self, kampfort)
		kampfort.add_child(vorbereiten)
		vorbereiten.planen()     # der erste Schritt erst im nächsten Bild: das erste unter der Blende ist schon lang
	elif vorbereiten != null:
		vorbereiten.schritt()
	if druck_t0 > 0 and int(uhr.call()) - druck_t0 >= int(LANG_S * 1000.0):
		druck_t0 = 0
		var was := scene_tip(druck_pos)
		if was != "":
			show_tip(was)
			names_until = Time.get_ticks_msec() + NAMES_MS     # 536: wie alt (SkirmishScreen namesUntil) zeigen dann alle ihre Namen
	# 785.15 (alt SkirmishScreen.kt 1354 tip?.takeIf { ring == null }): solange der Ring auf ein Tippen wartet, ist das Erklärfenster
	# weg; läuft seine Zeit noch, kommt es danach wieder
	tip.visible = tip_offen and not kampfort.ring_open and ring_target == ""
	overlay.queue_redraw()
	# Die Erklärung im ersten Kampf (Kampf lesbar E2, Chef 08.12.) entfällt: Chef 16.12., 08:54 „dieser eingeblendete Text … ist so
	# klein und futzelig … können wir mal … weglassen“, 09:00 „die einmalige Anzeige auch nicht brauchen“; dafür „?“ (handbuch_zeigen)
	if kerbe != null and log_area != null:     # Kampf lesbar: die Planzeilen folgen jedem Tipp am Daumen
		var pz := str([kerbe.planzeilen(), kerbe.gegner_zeile(), kerbe.gegner_warum()])
		if pz != _planzeilen_alt:
			_planzeilen_alt = pz
			log_area.queue_redraw()
	_update_zauber_vfx()


# ---------------------------------------------------------------- the log: only whole lines, newest at the bottom
## 840 (210 B: „eigene Farbe oder kursiv“): Zeilen, die eine Eingebung des Helden sind, in Gold (EINGEBUNG_FARBE)
var eingebungen := {}
const EINGEBUNG_FARBE := Color("#C9A86A")
func log_line(text: String, eingebung := false) -> void:
	if eingebung:
		eingebungen[text] = true
	lines.append(text)
	while lines.size() > 300:
		lines.pop_front()
	if log_area:
		log_area.queue_redraw()


## Words of a line with their colours: the newest line in text, older ones dim, "n Schaden" bright or gold.
func _words(s: String, newest: bool) -> Array:
	var out := []
	var base := TEXT if newest else DIM
	if eingebungen.has(s):     # 840
		base = EINGEBUNG_FARBE if newest else EINGEBUNG_FARBE.darkened(0.3)
	var hi := BRIGHT if newest else GOLD
	var ws := s.split(" ", false)
	for i in ws.size():
		var w: String = ws[i]
		var c := base
		if w.is_valid_int() and i + 1 < ws.size() and (ws[i + 1].begins_with("Schaden") or ws[i + 1].begins_with("damage")):
			c = hi
		elif i > 0 and ws[i - 1].is_valid_int() and (w.begins_with("Schaden") or w.begins_with("damage")):
			c = hi
		out.append([w, c])
	return out


## 1031 (Chef 12.11., 14:08, Build 280: im ganzen Bericht „ist alles nur weiß“): der ganze Bericht in denselben Farben wie die
## Zeilen über dem Kampfort, jede Zeile hell wie die neueste (alt SkirmishScreen.kt 1365 LogLine(l, true)): Eingebung in Gold,
## „n Schaden“ hervorgehoben. Ein Farbwechsel nur, wo die Farbe wechselt; „[“ im Text als [lb].
func bericht_bbcode() -> String:
	var out := PackedStringArray()
	for s in lines:
		var teile := PackedStringArray()
		var offen := ""
		for w in _words(s, true):
			if offen != "":
				teile.append(" ")
			var c: String = (w[1] as Color).to_html(false)
			if c != offen:
				if offen != "":
					teile.append("[/color]")
				teile.append("[color=#%s]" % c)
				offen = c
			teile.append((w[0] as String).replace("[", "[lb]"))
		if offen != "":
			teile.append("[/color]")
		out.append("".join(teile))
	return "\n".join(out)


## Kampf lesbar: Wörter eines Texts in einer Farbe, für _wrap
func _words_farbe(s: String, c: Color) -> Array:
	var out := []
	for w in s.split(" ", false):
		out.append([w, c])
	return out


func _wrap(words: Array, width: float, fs: int) -> Array:
	var rows := [[]]
	var x := 0.0
	var space := font.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	for w in words:
		var ww := font.get_string_size(w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if x > 0 and x + space + ww > width:
			rows.append([])
			x = 0.0
		rows[-1].append([w[0], w[1], x + (space if x > 0 else 0.0)])
		x += (space if x > 0 else 0.0) + ww
	return rows


func _draw_log() -> void:
	var fs := sp(15 * 0.95)
	var lh := 19.5 * dp
	var w := log_area.size.x
	var h := log_area.size.y
	var more := lines.size() > 3
	var fs2 := sp(11)
	var rows_all := []
	# Kampf lesbar (Entwurf B): solange der Held plant, stehen unten die Planzeilen; der Bericht rückt darüber
	var plan_rows := []
	if kerbe != null:
		for z: Array in kerbe.planzeilen():
			for row in _wrap(_words_farbe(String(z[0]), z[1]), w, fs):
				plan_rows.append(row)
		h -= kerbe.zeile_malen(log_area)     # K1-138: die Zeile des Menüs am Gegner
	h -= plan_rows.size() * lh
	# like SkirmishScreen: the lines above, „▴ ganzer Bericht“ under them on the right
	var y := h - (fs2 * 1.3 if more else 0.0)
	for i in range(lines.size() - 1, -1, -1):
		var rows := _wrap(_words(lines[i], i == lines.size() - 1), w, fs)
		if y - rows.size() * lh < 0:
			break
		y -= rows.size() * lh
		rows_all.push_front([y, rows])
	# the shown lines stand from the top, no gap above them (Prüfer Stand 7, Lauf 14: „Lücke unter einer Zeile“)
	if not rows_all.is_empty():
		var lift: float = rows_all[0][0]
		for block in rows_all:
			block[0] -= lift
	for block in rows_all:
		var yy: float = block[0]
		for row in block[1]:
			for word in row:
				if word[0] == "◯":     # 785.12: das Ringzeichen gezeichnet wie der Ring (Homer 219T), Alegreya hat kein ◯
					var rw := font.get_string_size("◯", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
					log_area.draw_arc(Vector2(word[2] + rw * 0.5, yy + lh * 0.78 - fs * 0.32), fs * 0.3, 0, TAU, 24, GOLD, 1.5 * dp, true)
					continue
				log_area.draw_string(font, Vector2(word[2], yy + lh * 0.78), word[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, word[1])
			yy += lh
	var py := h
	for row in plan_rows:
		for word in row:
			log_area.draw_string(font, Vector2(word[2], py + lh * 0.78), word[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, word[1])
		py += lh
	if more:
		var label := t("▴ ganzer Bericht", "▴ whole log")
		var lw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
		log_area.draw_string(font, Vector2(w - lw, h - fs2 * 0.3), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, GOLD)


## 416.5 (Chef 31.10., Build 143: „nicht mehr schließbar“): der Text fing jeden Tipp ab, und die einmalige Verbindung
## löste schon die erste Fingerbewegung. Jetzt schließt ein Tipp überall (Loslassen nah am Druck), Wischen blättert.
var full_log_opened_ms := 0
var full_log_press := Vector2.INF


func _show_full_log(on: bool) -> void:
	for c in full_log.get_children():
		c.queue_free()
	full_log.visible = on
	full_log_press = Vector2.INF
	if not on:
		return
	full_log_opened_ms = Time.get_ticks_msec()
	if _a833():
		_bericht_833()
		return
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_PASS
	full_log.add_child(v)
	var h := Label.new()
	h.text = t("Kampfbericht", "Battle log")
	h.add_theme_color_override("font_color", GOLD)
	h.add_theme_font_size_override("font_size", sp(16))
	v.add_child(h)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.mouse_filter = Control.MOUSE_FILTER_PASS
	v.add_child(sc)
	var r := RichTextLabel.new()
	r.fit_content = true
	r.scroll_active = false
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	r.add_theme_color_override("default_color", TEXT)
	r.add_theme_font_override("normal_font", font)
	r.add_theme_font_size_override("normal_font_size", sp(15 * 0.95))
	r.bbcode_enabled = true
	r.text = bericht_bbcode()
	sc.add_child(r)
	var close := Label.new()
	close.text = t("Tippen schließt", "Tap to close")
	close.add_theme_color_override("font_color", DIM)
	close.add_theme_font_size_override("font_size", sp(13))
	v.add_child(close)
	# newest at the bottom, as in the small log
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(sc):
		sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)


## 833 A (Chef 12.11., 07:32: „833 passt“, mit dem ganzen Bericht ohne Goldrand): der ganze Bericht als Fenster ohne Kasten (549a):
## schwarz und deckend, Seitenrand 24 dp, oben „KAMPFBERICHT“ (Titel der Schirme) mit der Zierlinie, die Zeilen in den Farben der
## Kampfzeilen (1031), rollend, darunter eine schlichte Linie und links „‹ ZURÜCK“; Android-Zurück und Tippen neben die Spalte schließen
## auch, Tippen in den Bericht nicht (526), Wischen blättert
const BERICHT_RAND_DP := 24.0

func _bericht_833() -> void:
	var rand := MarginContainer.new()
	rand.mouse_filter = Control.MOUSE_FILTER_PASS
	for s: String in ["left", "right"]:
		rand.add_theme_constant_override("margin_" + s, int(BERICHT_RAND_DP * dp))
	rand.add_theme_constant_override("margin_top", int(12 * dp))
	rand.add_theme_constant_override("margin_bottom", int(12 * dp))
	full_log.add_child(rand)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(10 * dp))
	v.mouse_filter = Control.MOUSE_FILTER_PASS
	rand.add_child(v)
	var h := Stil.zeile(t("Kampfbericht", "Battle log").to_upper(), Stil.TITEL_SP, GOLD, 3.0)
	h.name = "Titel"
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(h)
	v.add_child(Spielstaende.zier())
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	sc.mouse_filter = Control.MOUSE_FILTER_PASS
	v.add_child(sc)
	var r := RichTextLabel.new()
	r.fit_content = true
	r.scroll_active = false
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	r.add_theme_color_override("default_color", TEXT)
	r.add_theme_font_override("normal_font", font)
	r.add_theme_font_size_override("normal_font_size", sp(15 * 0.95))
	r.bbcode_enabled = true
	r.text = bericht_bbcode()
	sc.add_child(r)
	v.add_child(Spielstaende.linie())
	v.add_child(Spielstaende.knopfzeile(Spielstaende.knopf("neben", t("Zurück", "Back"), func() -> void: _show_full_log(false), true), null))
	# newest at the bottom, as in the small log
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(sc):
		sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)


## Druck merken, beim Loslassen nah am Druck schließen; Maus und Finger kommen am Handy doppelt (emulate_mouse_from_touch),
## darum zählt der Druck, der den Bericht geöffnet hat, nicht als Schließen (250 ms).
func _full_log_input(ev) -> void:
	if not full_log.visible:
		return
	var down: bool = _pressed(ev)
	var up: bool = (ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and not ev.pressed)
	if down:
		if Time.get_ticks_msec() - full_log_opened_ms >= 250:
			full_log_press = ev.position
	elif up and full_log_press != Vector2.INF:
		var far: bool = ev.position.distance_to(full_log_press) > 12.0 * dp
		full_log_press = Vector2.INF
		if not far and (not _a833() or _neben_spalte(ev.position.x)):
			_show_full_log(false)

## 833 A: x (im Bericht) liegt neben der Spalte, im Seitenrand
func _neben_spalte(x: float) -> bool:
	return x < BERICHT_RAND_DP * dp or x > full_log.size.x - BERICHT_RAND_DP * dp


# ---------------------------------------------------------------- party boxes and orders
func _friend_color(f) -> Color:
	var i := 0
	for o in kampfort.mars.fighters():
		if o.side == "PARTY":
			if o == f:
				return FRIEND_COLORS[i % FRIEND_COLORS.size()]
			i += 1
	return TEXT


## 833 (Chef 10.11., 10:05–10:17, über Sokrates: „warum habe ich da 3 Punkte stehen … Man kann es ja auch ausgrauen“; „833 erweitern
## wie vorgeschlagen“): nur Vorschlag, aus: "" wie heute (Kasten mit Goldrand um Bericht, Gruppenkästen und Knöpfe mit Rahmen, „…“,
## solange ein anderer zieht); "A" der untere Kampfschirm wie die Schirme ohne Kasten (549a, 630): kein Rahmen um Kasten, Bericht und
## Knöpfe, oben die Zierlinie, schlichte Linien dazwischen, Knöpfe ohne Rahmen in gesperrten Versalien (Hauptbefehle hell, die übrigen
## gedämpft, gewählt hell auf erhabenem Grund); Rahmen nur noch um den Kasten dessen, der am Zug ist (565 A). Zieht ein anderer, stehen
## die Knöpfe ausgegraut an ihrem Platz (Söldner und Held Auto bleiben schaltbar wie alt), ein Tipp darauf sagt „Wolf 3 ist am Zug“ und
## lässt ihn in der Zugleiste aufleuchten. Sieg und Niederlage wie die Blenden (661): Titel gesperrt, Zierlinie, Zeilen mittig.
## Die Höhe des Kastens bleibt beim Zugwechsel gleich (709: mit „…“ sprang sie, die Kamera passte neu).
var schirm_833 := OS.get_environment("KAMPF833") if OS.get_environment("KAMPF833") != "" else "A"     # A abgenommen (Chef 12.11., 07:32: „833 passt“); KAMPF833=heute zeigt den alten Kasten
var zier_833: Control
var linie_833: Array = []
var aufleuchten_bis := 0     # 833 A: bis dahin leuchtet der, der am Zug ist, in der Zugleiste auf
const AUFLEUCHTEN_MS := 1500

func _a833() -> bool:
	return schirm_833 == "A"

## Kasten, Bericht und Linien nach dem Schalter 833
func _stil_833() -> void:
	var a := _a833()
	panel.add_theme_stylebox_override("panel", _box(Color.BLACK, Color(0, 0, 0, 0) if a else RIM, 10, 4 if a else 10, 1.0))
	log_box.add_theme_stylebox_override("panel", _box(Color.BLACK, Color(0, 0, 0, 0) if a else Color(RIM, RIM.a * 0.35), 6 if not a else 0, 2, 1.0))
	var ende: bool = kampfort.mars.outcome != "ONGOING" and not kampfort.busy
	zier_833.visible = a and not ende     # eine Zierlinie je Schirm: am Ende steht sie unter dem Titel
	for l in linie_833:
		l.visible = a and (dice_on or l != linie_833[0])     # freier Schirm: ohne Bericht keine Linie unter ihm
	# 833 A (Chef 12.11., 07:32): der ganze Bericht ohne Goldrand (549a); das kleine Erklärfenster seit 23.12. wie Muster 326 (oben)
	if full_log:
		full_log.add_theme_stylebox_override("panel", _box(Color.BLACK, Color(0, 0, 0, 0) if a else GOLD, 0 if a else 10, 0 if a else 10, 1.0))

## 833 A: Tipp auf einen ausgegrauten Knopf, während ein anderer zieht
func _wer_zieht() -> void:
	var v = _vorn()
	if v == null:
		return
	show_tip(t("%s ist am Zug", "%s is up") % v.name(lang))     # Chef 10.11., 10:07 (833): „Wolf 3 ist am Zug“
	aufleuchten_bis = Time.get_ticks_msec() + AUFLEUCHTEN_MS


func refresh() -> void:
	if not is_inside_tree():
		return
	var m = kampfort.mars
	_stil_833()
	# 988 (wolf_mess_438, Build 277: Wolf 3,6 m in einem Bild, Ansagen bis 156 dp): nur queue_free ließ die alten Kästen und Knöpfe bis
	# zum Ende des Bilds stehen, der Kasten war mit alten und neuen ein Bild lang 1207 statt 849 px hoch, die Kamera passte neu und alle
	# rückten mit dem Boden; seit 945 baut jeder Zug im Kampf die matten Knöpfe neu. Jetzt gleich heraus, dann frei
	for c in party_row.get_children():
		party_row.remove_child(c)
		c.queue_free()
	for f in m.fighters():
		if f.side != "PARTY":
			continue
		party_row.add_child(_party_box(f))
	_build_orders()
	_schnell_knopf_setzen()
	if log_area:
		log_area.queue_redraw()


var schnell_knopf: Button
## 785.10: sichtbar im leichten Kampf (mars.easy, auch mit Kerben: Chef 15.12., 11:17), wenn die Gruppe wählt: begonnen, niemand spielt, kein Ring, offen
func _schnell_knopf_setzen() -> void:
	if schnell_knopf == null:
		return
	var k: Variant = kampfort
	var m: Variant = k.mars
	var zeig: bool = m.easy() and m.started and k.tor == "" and not k.busy and not k.ring_open and m.outcome == "ONGOING"
	schnell_knopf.visible = zeig
	if zeig:
		var sr: Rect2 = k.scene_rect()
		schnell_knopf.reset_size()
		schnell_knopf.position = Vector2(sr.position.x + 4 * dp, sr.end.y - schnell_knopf.get_combined_minimum_size().y - 4 * dp)


## 565 (Chef 04.11., 17:10: „unten sehe ich gar nicht, welcher von den beiden es ist“), nur Vorschlag, aus: "" wie alt (alle Kästen
## gleich), "A" der Kasten dessen, der am Zug ist, wie sein Feld in der Zugleiste (▶ vor dem Namen, erhaben, Goldrand 1,5 dp, Name
## hell), "B" dazu die übrigen der Gruppe mit gedämpftem Rand. Am Zug ist, wer in der Zugleiste das ▶ trägt; ist es ein Gegner, bleiben
## alle Kästen wie alt.
## 565 A (Chef 08.11., 13:11: „565 A“): A ist die Vorgabe; AMZUG565 (auch leer: wie alt) bleibt für Vergleichsbilder
var am_zug_565 := OS.get_environment("AMZUG565") if OS.has_environment("AMZUG565") else "A"

func _vorn():
	for id in kampfort.shown.get("queue", []):
		var o = kampfort.mars.find(id)
		if o != null and kampfort.shown.hp.get(id, o.hp) > 0:
			return o
	return null

func _am_zug(f) -> bool:
	return _vorn() == f


func _party_box_dran(f) -> bool:
	return am_zug_565 != "" and laeuft() and _am_zug(f)


## 751 A (Chef 09.11., 21:18, t272: keine Knöpfe, keine Zugreihenfolge, „weil ich dann im dritten Zug des Wolfes … tot war …
## das ist schon alles berechnet“): MARS rechnet den Kampf voraus; für den Spieler läuft er, bis alles gezeigt ist (679)
func laeuft() -> bool:
	return kampfort.mars.outcome == "ONGOING" or kampfort.busy


## 1488 (1411b A, Chef 16.11., 20:59): Name eines Gegners mit seinem Merkmal nach der Lesestufe des Helden: 1 Pfeil (▲ stärker,
## ▼ schwächer), 2 Name, 3 Name und Wirkung. Arbeitsnamen aus werte.json, bis Homers Texte da sind (1489)
const MERKMAL_WORT := {"leben": ["Leben", "life"], "angriff": ["Angriff", "attack"], "abwehr": ["Abwehr", "defence"], "schaden": ["Schaden", "damage"]}
func merkmal_name(f: Variant) -> String:
	var nm: String = f.name(lang)
	if f.side != "FOES" or not (f.b is Dictionary) or not f.b.has("merkmal"):
		return nm
	var h: Variant = kampfort.mars.find("hero")
	var st: int = Mars.Kerbe.lesestufe(h.b, kampfort.mars.merkmal_art(f), false) if h != null and h.b is Dictionary and not h.b.is_empty() else 0
	return nm + merkmal_zusatz(f.b.merkmal, f.b.merkmal_fak, st, lang)


## K1-130: englische Namen der Merkmale, der erste je Merkmal aus [1489.name.…] (STORY-MERKMALE-TIERE.md, STORY-MERKMALE-WAFFEN.md)
const MERKMAL_EN := {"jung": "young", "alt": "old", "kräftig": "strong", "angeschlagen": "battered",
	"rostige Waffe": "rusty weapon", "gute Waffe": "fine weapon", "brüchig": "brittle", "zäh": "tough"}


## 1488: Zusatz zum Namen für Merkmal [mk] mit Faktoren [fak] auf Lesestufe [st] (leer auf Stufe 0)
static func merkmal_zusatz(mk: String, fak: Dictionary, st: int, sprache: int) -> String:
	if st <= 0:
		return ""
	var gewicht := {"leben": 1.0, "schaden": 1.0, "angriff": 0.5, "abwehr": 0.5}
	var s := 0.0
	for k: String in fak:
		s += (float(fak[k]) - 1.0) * float(gewicht.get(k, 0.0))
	if st == 1:
		return " ▲" if s > 0.0 else " ▼"
	if sprache != 0:
		mk = String(MERKMAL_EN.get(mk, mk))
	if st == 2:
		return " · " + mk
	var teile: PackedStringArray = []
	for k: String in ["leben", "angriff", "abwehr", "schaden"]:
		if fak.has(k):
			var p := roundi((float(fak[k]) - 1.0) * 100.0)
			teile.append("%s %s%d %%" % [MERKMAL_WORT[k][mini(sprache, 1)], "+" if p > 0 else "−", absi(p)])
	return " · %s (%s)" % [mk, ", ".join(teile)]


## PartyBox: Farbmarke, Name; Balken in Lebensfarbe und „hp/max“, bei Zauberern darunter ein blauer Balken „sp/max“ (1439).
func _party_box(f) -> Control:
	var box := PanelContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var dran: bool = _party_box_dran(f)
	if dran:
		box.add_theme_stylebox_override("panel", _box(RAISED, GOLD, 6, 3, 1.5))
	elif am_zug_565 == "B" and laeuft() and _vorn() != null and _vorn().side == "PARTY":
		box.add_theme_stylebox_override("panel", _box(Color.BLACK, Color(RIM, 0.3), 6, 3, 1.0))
	elif _a833():
		box.add_theme_stylebox_override("panel", _box(Color.BLACK, Color(0, 0, 0, 0), 6, 3, 1.5))     # 833 A: Rahmen nur am Zug
	else:
		box.add_theme_stylebox_override("panel", _box(Color.BLACK, RIM, 6, 3, 1.0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(2 * dp))
	box.add_child(v)
	var hp: int = maxi(0, kampfort.shown.hp.get(f.id, f.hp))
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", int(5 * dp))
	var mark := ColorRect.new()
	mark.color = _friend_color(f)
	mark.custom_minimum_size = Vector2(8, 8) * dp
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(mark)
	var n := Label.new()
	n.text = ("▶ " if dran else "") + f.name(lang)
	n.add_theme_font_size_override("font_size", sp(13))
	n.add_theme_color_override("font_color", WARN if hp <= 0 else (BRIGHT if dran else TEXT))
	n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.clip_text = true
	top.add_child(n)
	v.add_child(top)
	# 1439 (Chef 16.11., 14:15; 1448 A 14:47): Mana als eigener blauer Balken wie alt (BattleScreen.kt 1719–1721, Colors.sp) und
	# wie in der Weltleiste (Leiste.BLAU); ohne Wort davor, beide Balken gleich lang und bündig, dahinter die Zahl
	var zahl_fs := sp(13)
	var zahl_w := font.get_string_size("%d/%d" % [maxi(f.max_hp, f.max_sp), maxi(f.max_hp, f.max_sp)], HORIZONTAL_ALIGNMENT_LEFT, -1, zahl_fs).x
	v.add_child(_balken_zeile(hp, f.max_hp, hp_color(float(hp) / maxf(1.0, f.max_hp)), zahl_w, zahl_fs))
	if f.hero != null and not f.zauber.is_empty():
		var spv: int = kampfort.shown.sp.get(f.id, f.sp)
		v.add_child(_balken_zeile(spv, f.max_sp, Leiste.BLAU, zahl_w, zahl_fs))
	# 785.10 Rückläufer (Chef 17.11., 08:44: „warum taucht jetzt auf einmal der Erfahrungspunkte-Balken im Kampfbildschirm auf? … Wir haben
	# nur den Lebensbalken und den Mana-Balken. Wofür brauche ich den?“): keine Stufe und kein Erfahrungsbalken im Kasten des Helden
	# Chef 26.12. („+3 und man tippt an und dann sieht man alles“): darunter die feste Zeile der Wirkungen (Wirkzeichen.Zeile)
	v.add_child(Wirkzeichen.Zeile.new(self, f.id))
	return box


## 1439: ein Balken (4 dp) in [farbe] mit „wert/max“ dahinter, rechtsbündig in fester Breite [zahl_w], damit Balken untereinander
## gleich lang sind
func _balken_zeile(wert: int, max_wert: int, farbe: Color, zahl_w: float, zahl_fs: int, text := "") -> HBoxContainer:
	var low := HBoxContainer.new()
	low.add_theme_constant_override("separation", int(6 * dp))
	var bar := ProgressBar.new()
	bar.max_value = maxi(1, max_wert)
	bar.value = wert
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 4 * dp)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var track := StyleBoxFlat.new()
	track.bg_color = Color(1, 1, 1, 0.12)
	bar.add_theme_stylebox_override("background", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = farbe
	bar.add_theme_stylebox_override("fill", fill)
	low.add_child(bar)
	var l := Label.new()
	l.text = text if text != "" else "%d/%d" % [wert, max_wert]
	l.add_theme_font_size_override("font_size", zahl_fs)
	l.add_theme_color_override("font_color", TEXT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.custom_minimum_size = Vector2(ceilf(zahl_w), 0)
	low.add_child(l)
	return low


## PixelButton im schwarzen Stil: eckig, Rahmen 1 dp, Großbuchstaben mit Laufweite; an: erhaben mit hellem Rahmen.
## 536 (SkirmishScreen detectTapGestures onLongPress): so lange gedrückt (s, Spielzeit egal), dann sagt der Knopf, was er tut
const LANG_S := 0.5


## [grund] ([de, en]) (K1-018): warum der Knopf grau ist; ein kurzer Tipp darauf zeigt ihn im Erklärkasten, langes Drücken weiter [tip]
func _button(label: String, enabled := true, go: Callable = Callable(), selected := false, small := false, tip := [], grund := []) -> Button:
	var b := Button.new()
	b.text = label.to_upper()
	b.disabled = not enabled
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, (48 if small else 52) * dp)
	var fv := FontVariation.new()
	fv.base_font = font
	fv.spacing_glyph = int((2.0 if _a833() else 1.2) * dp)     # 833 A: Sperrung 2 sp wie die Knöpfe der Schirme
	b.add_theme_font_override("font", fv)
	b.add_theme_font_size_override("font_size", sp(13))
	if _a833():
		# ohne Rahmen; gedrückt und gewählt erhaben (RAISED), Schrift hell; gesperrt gedämpft lesbar (549a „Knöpfe“)
		var leer := _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 4, 0, 1.0)
		var erhaben := _box(RAISED, Color(0, 0, 0, 0), 4, 0, 1.0)
		var farbe: Color = BRIGHT if selected or not small else GOLD
		b.add_theme_stylebox_override("normal", erhaben if selected else leer)
		b.add_theme_stylebox_override("hover", erhaben if selected else leer)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.add_theme_stylebox_override("pressed", erhaben)
		b.add_theme_stylebox_override("disabled", leer)
		b.add_theme_color_override("font_color", farbe)
		b.add_theme_color_override("font_hover_color", farbe)
		b.add_theme_color_override("font_pressed_color", BRIGHT)
		b.add_theme_color_override("font_disabled_color", Color(DIM, 0.75))
		b.gui_input.connect(func(ev):
			if b.disabled and kampfort.busy and _pressed(ev):
				_wer_zieht())
		if not grund.is_empty():     # K1-018: erst beim Loslassen auf dem Knopf; langes Drücken und Wegziehen bleiben, wie sie sind
			b.gui_input.connect(func(ev: InputEvent) -> void:
				if not b.disabled or kampfort.busy:
					b.set_meta("kurz", false)
				elif _pressed(ev):
					b.set_meta("kurz", true)
				elif (ev is InputEventScreenTouch or ev is InputEventMouseButton) and not ev.is_pressed():
					var kurz: bool = b.get_meta("kurz", false)
					b.set_meta("kurz", false)
					if kurz and Rect2(Vector2.ZERO, b.size).has_point(ev.position):
						show_tip(String(grund[lang])))
	var n := _box(RAISED if selected else Color.BLACK, BRIGHT if selected else LINE, 6, 0, 1.5 if selected else 1.0)
	if not _a833():
		b.add_theme_stylebox_override("normal", n)
		b.add_theme_stylebox_override("hover", n)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.add_theme_stylebox_override("pressed", _box(RAISED, BRIGHT, 6, 0, 1.5))
		b.add_theme_stylebox_override("disabled", _box(Color.BLACK, Color(DIM, 0.4), 6, 0, 1.0))
		b.add_theme_color_override("font_color", BRIGHT if selected else TEXT)
		b.add_theme_color_override("font_hover_color", BRIGHT if selected else TEXT)
		b.add_theme_color_override("font_pressed_color", BRIGHT)
		b.add_theme_color_override("font_disabled_color", Color(DIM, 0.6))
	if not tip.is_empty():     # 536: langes Drücken zeigt, was der Knopf tut; losgelassen danach tut er nichts
		# 564 (Chef 04.11., 17:06: „Lambda capture at index 0 was freed“): ein kurzer Druck baut die Knöpfe neu, bevor der Zeitgeber
		# abläuft; der Zeitgeber hält den Knopf darum nur schwach (weakref), ein freigegebener Knopf ist dann einfach null
		b.button_down.connect(func() -> void: _lang_druck(b, tip))
		# ein gesperrter Knopf meldet kein button_down und kein pressed: hier zählt der Finger selbst, ausgelöst wird nichts
		b.gui_input.connect(func(ev: InputEvent) -> void:
			if not b.disabled:
				return
			if _pressed(ev):
				_lang_druck(b, tip)
			elif ((ev is InputEventScreenTouch or ev is InputEventMouseButton) and not ev.is_pressed()) \
					or ((ev is InputEventScreenDrag or ev is InputEventMouseMotion) and not Rect2(Vector2.ZERO, b.size).has_point(ev.position)):
				b.set_meta("unten", -1))
	if go.is_valid():
		b.pressed.connect(func():
			if b.get_meta("lang", false):
				b.set_meta("lang", false)
				return
			go.call())
	return b


## Langes Drücken auf [b]: nach LANG_S steht [tip] da, wenn der Finger noch darauf liegt
func _lang_druck(b: Button, tip_text: Array) -> void:
	var t0 := Time.get_ticks_msec()
	b.set_meta("unten", t0)
	var schwach: WeakRef = weakref(b)
	get_tree().create_timer(LANG_S, true, false, true).timeout.connect(func() -> void:
		var bb: Button = schwach.get_ref()
		if bb != null and (bb.disabled or bb.is_pressed()) and int(bb.get_meta("unten", -1)) == t0:
			if not bb.disabled:
				bb.set_meta("lang", true)
			bb.set_meta("kurz", false)
			show_tip(str(tip_text[lang])))


## Eine Knopfzeile; Wörter werden nie getrennt; lange Aufschriften bekommen mehr Breite, erst dann wird der Text kleiner,
## eine Größe für alle (Prüfer Lauf 14: „SÖLDNER SELBST“, „HELD SELBST“ kleiner als die übrigen Knöpfe).
func _row(items: Array, fs_cap := 0, even := false) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", int(6 * dp))
	var fs := mini(_row_size(items), fs_cap) if fs_cap > 0 else _row_size(items)
	var ws := _text_widths(items, fs)
	if _a833():
		# 833 A: passt die Zeile mit 13 sp nicht, wird erst die Sperrung enger (2 sp bis 0,6 sp), dann erst die Schrift kleiner (_row_size)
		var sperr := 2.0
		while sperr > 0.6 and _summe_833(items, fs, sperr) > _innen_833(items.size()):
			sperr -= 0.2
		for b in items:
			(b.get_theme_font("font") as FontVariation).spacing_glyph = int(sperr * dp)
		ws = _breiten_833(items, fs, sperr)
	for i in items.size():
		var b: Button = items[i]
		b.add_theme_font_size_override("font_size", fs)
		b.size_flags_stretch_ratio = 1.0 if even else maxf(ws[i], 1.0)
		if i > 0 and _a833():     # 833 A: ohne Rahmen trennt eine feine senkrechte Linie die Knöpfe
			var st := ColorRect.new()
			st.color = RIM
			st.custom_minimum_size = Vector2(maxf(1.0, round(0.6 * dp)), 22 * dp)
			st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			st.mouse_filter = Control.MOUSE_FILTER_IGNORE
			r.add_child(st)
		r.add_child(b)
	return r


func _text_widths(items: Array, fs: int) -> Array:
	var ws := []
	for b in items:
		var fnt: Font = b.get_theme_font("font")
		ws.append(fnt.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + b.text.length() * 1.2 * dp + 14 * dp)
	return ws


## 833 A: Breite je Knopf nach Aufschrift mit [sperr] sp Sperrung; Platz der Zeile im Kasten ohne Rahmen (je Trennlinie zweimal Abstand)
func _breiten_833(items: Array, fs: int, sperr: float) -> Array:
	var ws := []
	for b in items:
		ws.append(font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + b.text.length() * sperr * dp + 8 * dp)
	return ws

func _summe_833(items: Array, fs: int, sperr: float) -> float:
	var sum := 0.0
	for w in _breiten_833(items, fs, sperr):
		sum += w
	return sum

func _innen_833(n: int) -> float:
	return _kasten_innen() - 2 * 6 * dp * (n - 1)

## 1093: Breite im Kasten: Bildschirm ohne den Einzug um die Ecke (am Handy, panel.offset) und ohne die Ränder innen
func _kasten_innen() -> float:
	var sb := panel.get_theme_stylebox("panel")
	return get_viewport().get_visible_rect().size.x - panel.offset_left + panel.offset_right - sb.get_margin(SIDE_LEFT) - sb.get_margin(SIDE_RIGHT)


## Die größte Schrift (höchstens 13 sp), mit der alle Aufschriften der Zeile passen, wenn jeder Knopf nach seiner Aufschrift breit ist.
func _row_size(items: Array) -> int:
	if _a833():     # 833 A: 15 sp wie die Knöpfe der Schirme, bis 13 sp (549a „Schrift“); dann wird in _row die Sperrung enger
		var innen := _innen_833(items.size())
		var f := sp(15)
		while f > sp(13) and _summe_833(items, f, 2.0) > innen:
			f -= 1
		# fünf Knöpfe unten (Söldner oder Held Krieger mit „Decken“) passen auf 1080 px auch mit der engsten Sperrung nicht in
		# 13 sp: erst dann kleiner, wie heute bis 9 dp, sonst wird der Kasten breiter als der Bildschirm (Bild am Rechner 12.11.)
		while f > int(9 * dp) and _summe_833(items, f, 0.6) > innen:
			f -= 1
		return f
	var inner := get_viewport().get_visible_rect().size.x - 2 * (8 + 10) * dp - 6 * dp * (items.size() - 1)
	var fs := sp(13)
	while fs > int(9 * dp):
		var sum := 0.0
		for w in _text_widths(items, fs):
			sum += w
		if sum <= inner:
			break
		fs -= 1
	return fs


## Choices in rows: two side by side, three when there are more than four (SkirmishScreen.Choices), 48 dp high.
func _choices(items: Array) -> void:
	var per := 3 if items.size() > 4 else 2
	var i := 0
	while i < items.size():
		for b in items.slice(i, i + per):
			b.custom_minimum_size.y = 48 * dp
		orders.add_child(_row(items.slice(i, i + per)))
		i += per


## 751 A: wer aus der Gruppe als Nächster wählt, nach der gezeigten Zugleiste (nicht nach MARS, das schon weiter ist); sonst der Held.
func _naechster_eigener():
	var k = kampfort
	for id in k.shown.get("queue", []):
		var o = k.mars.find(id)
		if o != null and o.side == "PARTY" and k.shown.hp.get(id, o.hp) > 0:
			return o
	return k.mars.lead()


func _target_label(f) -> String:
	var hp: int = kampfort.shown.hp.get(f.id, f.hp)
	# 785.11 (alt SkirmishScreen.kt 1556–1561 targetLabel): ab drei Stehenden einer Seite die Reihe dazu, wie die Figur am Kampfort steht
	if kampfort.mars.standing_of(f.side).size() > 2:
		return "%s · %s  %d/%d" % [f.name(lang), _spot_name(f.place), maxi(0, hp), f.max_hp]
	return "%s  %d/%d" % [f.name(lang), maxi(0, hp), f.max_hp]


## Ziele für Zauber und Kampfhandlung [skill]: der Flammenfächer trifft die vordere Reihe, solange dort einer steht (mars.gd
## _brs_wirke „Z_FAECHER“); so lange steht die hintere nicht zur Wahl. Bei der Glutkugel zählt die Wahl
func _zauberziele(f: Variant, skill: String) -> Array:
	var ziele: Array = kampfort.mars.aim_at(f, skill)
	if skill != "Z_FAECHER":
		return ziele
	var vorn := ziele.filter(func(x: Variant) -> bool: return x.place.x == Mars.FRONT)
	return ziele if vorn.is_empty() else vorn


## 785.11 (alt SkirmishScreen.kt 886–891 aimed): wen der Spieler gerade wählen kann, beim Angriff, beim Zauber- und Fähigkeitsziel,
## beim Trank und beim Wurf; sonst leer
func _waehlbare(current: Variant) -> Array:
	var m: Variant = kampfort.mars
	if current == null:
		return []
	match pick:
		"target":
			return m.targets(current)
		"skill_at":
			return _zauberziele(current, pick_arg)
		"throw_at":
			return m.throw_targets(pick_arg)
		"drink_at":
			return m.fighters().filter(func(tg: Variant) -> bool: return tg.side == current.side and tg.standing() and m.drink_helps(pick_arg, tg))
	return []


## die Ziele des Befehls [o] („use“ Können, „throw“ Wurf)
func ziele_von(f: Variant, o: Array) -> Array:
	return _zauberziele(f, String(o[1])) if String(o[0]) == "use" else kampfort.mars.throw_targets(String(o[1]))


## das Ziel [id] zur offenen Zielliste (Zeile der Liste oder Tipp auf die Figur): stellt die Vorschau
func ziel_gewaehlt(f: Variant, id: String) -> void:
	var wurf: bool = pick == "throw_at"
	var was: Dictionary = kampfort.mars.items[pick_arg] if wurf else kampfort.mars.skills[pick_arg]
	_handlung(f, ["throw" if wurf else "use", pick_arg, id], [was.de, was.en][lang])


func _spot_name(s: Vector2i) -> String:
	return t("vorn", "front") if s.x == Mars.FRONT else t("hinten", "rear")


## Fund 29.12. (leere Hand nach dem letzten Wurfmesser): die andere Waffe ist zu sehen, sobald er am Zug ist, nicht erst mit der
## nächsten Meldung. waffe_ziehen richtet sie in der Ruhelage aus; von der Haltung davor blendet er in die neue, sonst spränge er
func _waffe_nachziehen(fig: Figur, an: bool) -> void:
	if fig.gezogen == an or fig.fighter.hero == null:
		return
	var a: AnimationPlayer = fig.anim
	var davor := String(a.current_animation) if a != null else ""
	var bei := a.current_animation_position if davor != "" else 0.0
	fig.waffe_ziehen(an)
	if davor != "":
		a.play(davor, 0.0)
		a.seek(bei, true)
		fig._idle()


func _build_orders() -> void:
	# 532: Bericht und Befehle zusammen, so hoch wie jetzt; die Tasche nimmt beides ein, damit der Kasten (und die Kamera) nicht springt
	var ganz_h: float = (log_box.size.y + orders.get_parent().get_theme_constant("separation") if log_box.visible else 0.0) + orders.size.y
	log_box.visible = dice_on
	if not dice_on:     # freier Schirm: die Tasche rollt so hoch wie mit Bericht
		ganz_h = log_box.custom_minimum_size.y + orders.get_parent().get_theme_constant("separation") + orders.custom_minimum_size.y
	for c in orders.get_children():     # 988: gleich heraus (refresh), sonst ein Bild lang doppelt so hoch
		orders.remove_child(c)
		c.queue_free()
	var k = kampfort
	var m = k.mars
	# 785.17 (alt SkirmishBody BackHandler; Abgleich 785): in einer Auswahl (Ziel, Können, Tasche, Wechsel …) führt Android-Zurück
	# wie der Knopf „Zurück“ ins Hauptmenü des Zugs; sonst nimmt der Kampf die Taste nicht (785.21)
	if pick != "main" and m.outcome == "ONGOING" and not k.busy:
		Zurueck.melde(orders, func() -> void: if pick != "main": _set_pick("main"))
	elif orders.is_in_group(Zurueck.GRUPPE):
		orders.remove_from_group(Zurueck.GRUPPE)
	if m.outcome != "ONGOING" and not k.busy and _a833():
		_ende_833()
		return
	if m.outcome != "ONGOING" and not k.busy:
		var won: bool = m.outcome == "WON"
		var fled: bool = m.outcome == "FLED"
		var l := Label.new()
		# [296.2.flucht]
		l.text = t("Du bist entkommen.", "You got away.") if fled else (t("Sieg.", "Victory.") if won else t("Der Kampf ist verloren.", "The fight is lost."))
		l.add_theme_font_size_override("font_size", sp(18))
		l.add_theme_color_override("font_color", TEXT if won or fled else WARN)
		orders.add_child(l)
		# 296.2: der Lohn wie im alten Kampf (EP, Gold, Beute, Stufe), eng untereinander, Luft zu den Knöpfen (Prüfer Runde 1)
		var lines: Array = k.reward.get("lines", [])
		if not lines.is_empty():
			l.add_theme_font_size_override("font_size", sp(22))
			var r := Label.new()
			r.text = "\n".join(lines)
			r.add_theme_font_size_override("font_size", sp(14))
			r.add_theme_constant_override("line_spacing", 0)
			r.add_theme_color_override("font_color", TEXT)
			r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			orders.add_child(r)
			var gap := Control.new()
			gap.custom_minimum_size.y = 6 * dp
			orders.add_child(gap)
		if m.knockouts > 0:
			var ko := Label.new()
			ko.text = t("Söldner bewusstlos: ", "Mercenaries knocked out: ") + str(m.knockouts)
			orders.add_child(ko)
		# SkirmishScreen: beide gleich breit (Prüfer: „Nochmal“ breiter als „Zurück“)
		# 399.2: aus dem Spiel (aufruf.gd) gibt es kein „Nochmal“, nur zurück in die Welt
		if k.again_fn.is_valid() and not (k.again_nicht_nach_niederlage and m.outcome == "LOST"):     # 1034: Spielheld verloren
			var zt: Array = k.zurueck_text if k.zurueck_text.size() == 2 else ["Zurück", "Back"]     # 1020.2 B: „Zurück zum Testmenü“
			orders.add_child(_row([_button(t("Nochmal", "Again"), true, func(): k.again()), _button(t(String(zt[0]), String(zt[1])), true, func(): k.finish())], 0, true))
		else:
			orders.add_child(_row([_button(t("Zurück", "Back"), true, func(): k.finish())], 0, true))
		return
	# 751 A (Chef 09.11., 17:46; t271–t273: „überhaupt keine Knöpfe mehr“, statt dessen „…“) und 833 A (10.11., 10:07: „Man kann es
	# ja auch ausgrauen“): solange ein anderer zieht (der Kampfort spielt, busy), stehen die Befehlsknöpfe matt an ihrem Platz, darüber
	# keine Zeile „<Name> ist dran“ mehr (1095, Chef 13.11., 07:55: „Ja, Zeile weg“; ▶ in der Zugleiste, Rahmen am Kasten und der Tipp
	# auf den matten Knopf 833 sagen es schon), der Kasten bleibt in jedem Zug gleich hoch (709). Gefragt wird MARS dabei nicht: der Regelfaden rechnet
	# gerade weiter. Söldner und Held Auto bleiben schaltbar, sie gelten ab der nächsten Wahl (mit dem Autopiloten ist der Kampfort
	# sonst immer beschäftigt, und er ließe sich nie mehr abschalten).
	# 841 (807a A, STORY-K1-FERTIGKEITEN.md „Einschüchtern: Goblin-Späher“): zu Beginn „Kämpfen“ oder den Späher verjagen; der Knopf
	# nennt die Fertigkeit in Klammern ([807.spaeher.wahl])
	# 785.10 (259, alt SkirmishScreen.kt 1395–1404): im leichten Kampf zu Beginn „Kämpfen“ oder „Schnell“ ([259T.knoepfe]); langes
	# Drücken auf „Schnell“ erklärt ([259T.tip])
	if k.tor == "leicht":
		var lv: int = int(k.mars.all[0].level())
		var frage := Label.new()     # [259T.frage] (1513, Homer 17.11.)
		frage.text = t("Ein leichter Kampf: dein Held Stufe %d, der stärkste Gegner Stufe %d.", "An easy fight: your hero level %d, the strongest foe level %d.") % [lv, roundi(float(lv) - float(k.mars.easy_gap))]
		frage.add_theme_font_size_override("font_size", sp(14))
		frage.add_theme_color_override("font_color", TEXT)
		frage.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		orders.add_child(frage)
		orders.add_child(_row([_button(t("Kämpfen", "Fight"), true, func() -> void: k.tor_wahl(false)),
			_button(t("Schnell", "Quick"), true, func() -> void: k.schnell(), false, false, SCHNELL_TIP)], 0, true))
		return
	if k.tor == "einschuechtern":
		orders.add_child(_row([_button(t("Kämpfen", "Fight"), true, func(): k.tor_wahl(false)),
			_button(t("Verjag den Späher (Einschüchtern)", "Scare off the scout (Intimidation)"), true, func(): k.tor_wahl(true))], 0, true))
		return
	var matt: bool = k.busy
	var f = _naechster_eigener() if matt else m.current()
	if f == null:
		return
	if not matt and f.side == "PARTY":
		var waffe_vorher: Variant = f.weapon()
		m.leere_ablegen(f)     # die letzte Wurfwaffe ist geworfen: die Wahl gilt schon der anderen Waffe
		if k.figures.has(f.id):
			if f.pfeile != null:     # K1-120: Köcher auf dem Rücken leer; ohne Zweitwaffe legt er auch den Bogen aus der Hand
				k.figures[f.id].setze_koecher_voll(Pfeile.summe(f.pfeile, HeldFigur.koecher_gruppe(f.weapon())) > 0)     # Pfeile oder Bolzen, je nach Waffe (K1-045)
				if f.weapon() == null and waffe_vorher != null:
					k.figures[f.id].gezogen = not f.drawn
			_waffe_nachziehen(k.figures[f.id], f.drawn)
	var back := _button(t("Zurück", "Back"), true, func(): _set_pick("main"))
	match "main" if matt else pick:
		"main":
			var reach: Array = [] if matt else m.targets(f)
			if m.kerbe and kerbe != null:     # Chef 14.12., 18:15–18:26: Kerbholz in der Leiste, Abbrechen und Bestätigen nur unten
				_kerb_leiste(f, matt, reach)
				return
			# (6) Bestätigen (Chef 09.12., 14:15 „Ja zu 1“; 13.12., 22:09): im Kerbensystem wird „Angriff“ zum Bestätigen-Knopf. Steht eine
			# Vorschau, löst er sie aus (gesperrt, wenn die Kerben nicht reichen); ohne Vorschau stellt er die des vorgeschlagenen Ziels
			# (bei mehreren die Zielliste), ohne Ziel ist er aus
			var vs: Variant = kerbe.vs if m.kerbe and kerbe != null else null
			var bestaetigen: bool = vs != null and not matt
			var top := [
				_button(t("Bestätigen", "Confirm") if vs != null else t("Angriff", "Attack"),     # auch gesperrt (Gegnerzug) dieselbe Beschriftung
						(vs.reicht() if vs.steht() else not reach.is_empty()) if bestaetigen else not reach.is_empty(), func():
					if bestaetigen:
						if vs.knopf(f, reach) == "liste":
							_set_pick("target")
					elif reach.size() == 1:
						_angreifen(f, reach[0].id)
					else:
						_set_pick("target"), false, false, _kerb_tip("tip.angriff", Tips.ATTACK) if m.kerbe else Tips.ATTACK),     # Ida Kampftexte (Chef 09.12., 17:14): [1267.tip.angriff]
				_button(t("Können", "Abilities"),     # [870.14.knopf.koennen]
						 not matt and not m.moves(f).is_empty(), func(): _set_pick("skills"), false, false, Tips.SKILLS),
				_button(t("Tasche", "Bag"), not matt and _tasche_offen(f), func(): _set_pick("bag"), false, false, _tip_tasche(f)),     # 1266: im Kerbensystem ein Trank je Zug
				_button(t("Wechsel", "Switch"), not matt and ((m.can_swap(f) and not _allein(f)) or m.can_draw(f)), func(): _set_pick("place"), false, false, _kerb_tip("tip.wechsel", Tips.PLACE) if m.kerbe else Tips.PLACE),     # [1267.tip.wechsel]
			]
			var low := [_button(t("Abwehr", "Defend"), not matt, func(): k.order(["wait"]), false, true, Tips.DEFEND)]
			if m.kerbe:     # 930.7 (DESIGN-GLUT.md 7.5): „Abwehr wird Haltung“: alle Kerben in die gewählte Haltung, ohne Wahl Wehr
				low = [_button(kerbe.text("name.reaktion"), not matt, func(): _handlung(f, ["KERBE", kerbe.plan_haltung(f)], kerbe.text("name.reaktion")), false, true, _kerb_tip("tip.reaktion", []))]     # Chef 09.12., 11:49: „Ja zu Reaktion“
			# 296.2: fliehen wie im klassischen Kampf, nie vor einem Boss
			if not m.all.any(func(x): return x.side == "FOES" and x.boss()):
				low.append(_button(t("Flucht", "Run"), not matt and m.can_flee(f), func():
					if m.kerbe and kerbe != null:     # (6) die Flucht zeigt erst ihre Vorschau (Chance, Nachsetzen), ausgelöst wird mit Bestätigen
						kerbe.vs.tipp(f, {"tun": Kerbbild.Kerbe.FLIEHEN}, "flucht")
					else:
						k.order(["flee"]), false, true))
			if f.hero != null and String(f.hero.get("cls", "")) == "FIGHTER":     # 870.4: der Held nach BRS hat keine Klasse
				low.append(_button(t("Decken", "Cover"), not matt and not m.guardable(f).is_empty(), func(): _handlung(f, ["guard"], t("Decken", "Cover")), false, true, Tips.COVER))
			var merc = m.find("merc")
			if merc != null:
				low.append(_button(t("Söldner ", "Mercenary ") + (t("Auto", "auto") if merc.auto else t("selbst", "manual")), true, func():
					merc.auto = not merc.auto
					if merc.auto and m.current() == merc:
						k.go_on()
					refresh(), merc.auto, true, Tips.MERC))
			low.append(_button(t("Held ", "Hero ") + (t("Auto", "auto") if m.autopilot else t("selbst", "manual")), true, func():
				if m.autopilot:
					m.set_autopilot(false)
				else:
					var lead = m.lead()
					var why = m.autopilot_blocked(k.shown.hp.get(lead.id, lead.hp))
					if why != null:
						show_tip(why[lang])
					elif m.set_autopilot(true, k.shown.hp.get(lead.id, lead.hp)) and m.pilot_next():
						k.go_on()
				refresh(), m.autopilot, true, Tips.AUTOPILOT))
			# beide Zeilen in einer Schriftgröße
			var fs := mini(_row_size(top), _row_size(low))
			orders.add_child(_row(top, fs))
			orders.add_child(_row(low, fs))
		"target":
			var items := []
			for tg in m.targets(f):
				var id: String = tg.id
				items.append(_button(_target_label(tg), true, func(): _angreifen(f, id)))
			items.append(back)
			_choices(items)
		"place":
			var items := []
			var spare = f.spare() if m.can_draw(f) else null
			for s in Mars.SPOTS:
				if s.x == f.place.x or _allein(f):     # allein gibt es keinen Platzwechsel (Chef 25.12.), nur die Waffe
					continue
				var who = null
				for o in m.fighters():
					if o.side == f.side and o.place == s and o.standing():
						who = o
				if who == null:
					var first_free = null
					for s2 in Mars.SPOTS:
						if s2.x == s.x and not m.fighters().any(func(o): return o.side == f.side and o.place == s2 and o.standing()):
							first_free = s2
							break
					if first_free != s:
						continue
				var label: String = _spot_name(s) + ((" ⇄ " + who.name(lang)) if who != null else t(" (frei)", " (free)"))
				var spot: Vector2i = s
				items.append(_button(label, m.can_swap(f), func(): _handlung(f, ["swap", spot, false], label), false, false, [], _grund("platztausch")))
				if spare != null:
					items.append(_button(label + " + " + spare[["de", "en"][lang]], m.can_swap(f), func(): _handlung(f, ["swap", spot, true], label + " + " + spare[["de", "en"][lang]]), false, false, [], _grund("platztausch")))
			if spare != null:
				items.append(_button(t("Waffe: ", "Weapon: ") + spare[["de", "en"][lang]] + _anzahl(f.wuerfe_von(spare, not f.drawn)), m.can_draw(f) if m.kerbe else true, func(): _waffe_wechseln()))     # 1275: einmal je Zug
			if m.kerbe and f.pfeilarten().size() > 1:     # K1-135: jede Art im Köcher mit ihrer Zahl, die eingelegte hervorgehoben; leere fehlen wie leere Waffen
				if not items.is_empty():
					_choices(items)
				items = []
				for id: String in f.pfeilarten():
					var da: bool = id == f.pfeilart()
					items.append(_button(kerbe.pfeil_text(f, id), da or m.gk.kann_pfeil_wechseln(f, id), func() -> void:
						if da:
							_set_pick("main")
						else:
							_handlung(f, ["arrow", id], t("Wechsel", "Switch")), da, false, [], _grund("keine_kerbe")))
				items.append(back)
				for i in range(0, items.size(), 2):     # zwei je Zeile: „Pfeil mit Stahlspitze ×6“ passt zu dritt nicht in 13 sp
					_choices(items.slice(i, i + 2))
			else:
				items.append(back)
				_choices(items)
		"skills":
			var items := []
			for s in m.moves(f):
				var sk: Dictionary = m.skills[s]
				var extra := ""
				if sk.cost == "SPELL_POINTS":
					extra = " %d" % int(sk.amount)
				elif sk.cost == "PER_BATTLE" or sk.cost == "PER_REST":
					extra = " ×%d" % f.uses.get(s, 0)
				if s == "Z_WUND":     # 1292 A (Chef 16.11., 10:4x „Ja“ zu „2/2“): übrige Segen dieses Kampfs am Knopf
					extra += " · %d/%d" % [m.wund_rest(f), Mars.wund_je_kampf()]
				var skill: String = s
				items.append(_button([sk.de, sk.en][lang] + extra, m.blocked(f, s) == null, func():
					var reach: Array = _zauberziele(f, skill)
					if Mars.ziel_von(skill) == "SELF":
						_handlung(f, ["use", skill, f.id], [sk.de, sk.en][lang])
					elif reach.size() == 1:
						_handlung(f, ["use", skill, reach[0].id], [sk.de, sk.en][lang])
					else:
						_set_pick("skill_at", skill), false, false, koennen_tip(s), _grund_koennen(f, s)))
			items.append(back)
			_choices(items)
		"skill_at":
			var items := []
			for tg in _zauberziele(f, pick_arg):
				var row := ""
				if Mars.ziel_von(pick_arg) == "ROW":
					row = t("Reihe vorn: ", "Front row: ") if tg.place.x == Mars.FRONT else t("Reihe hinten: ", "Back row: ")
				var id: String = tg.id
				items.append(_button(row + _target_label(tg), true, func(): ziel_gewaehlt(f, id)))
			items.append(back)
			_choices(items)
		"bag":
			# 532 (t273.13, Chef: „Früher gab es da so eine Scroll-Liste“; alt BattleScreen.BagMenu): je Ding eine Zeile über die
			# ganze Breite, Bild links, Name und Anzahl, rollbar an der Stelle des Berichts; „Zurück“ fest darunter. Vorher drei Kästen
			# je Zeile, nach ihrer Aufschrift breit: mit „×10“ liefen sie rechts aus dem Schirm, „Zurück“ abgeschnitten
			var liste := VBoxContainer.new()
			liste.add_theme_constant_override("separation", int(6 * dp))
			liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			for id in m.bag():
				var it: Dictionary = m.items[id]
				var item: String = id
				var wurf := String(it.get("kind", "")) == "BOMB"     # 935: Wurfmittel wirft man auf einen Gegner
				# K1-165: nach dem Trank dieses Zugs bleibt die Tasche für die Nebenhand offen, Trank und Wurf sind dann grau wie bisher der Knopf
				liste.add_child(_taschenzeile("ding-" + id, _button("%s ×%d" % [[it.de, it.en][lang], int(m.potions[id])], _trank_frei(f),
						func(): _set_pick("throw_at" if wurf else "drink_at", item), false, true, [], _kerb_tip("tip.tasche", Tips.BAG))))
			for x: Array in _nebenhand(f):     # K1-165: Fackel, Schilde, Fokus; erst die Vorschau, wie beim Trank
				var g: Dictionary = x[0]
				var sprache: String = ["de", "en"][lang]
				var name: String = Beute.name(g, sprache)
				var zahl: String = _anzahl(x[1]) if x[1] > 1 else ""
				var wert := ""
				if String(Beute.grundform(String(g["base"]))["art"]) == "SHIELD":     # mehrere Schilde: die Zahl sagt, welcher besser schützt
					wert = Mars.fmt(Mars.X.MSG165_SCHUTZ, lang, [Beute.schutzwert(g)]) + zahl
					zahl = ""
				var grund := _grund_nebenhand(f, g)
				liste.add_child(_taschenzeile("stueck-%s-%s" % [g["base"], g["rarity"]], _button(name + zahl, grund.is_empty(),
						func(): _handlung(f, ["nebenhand", int(g["uid"])], String(Beute.grundform(String(g["base"]))[sprache])), false, true, [], grund), wert))
			var rolle := ScrollContainer.new()
			rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			rolle.size_flags_vertical = Control.SIZE_EXPAND_FILL
			rolle.add_child(liste)
			log_box.visible = false
			back.custom_minimum_size.y = 48 * dp
			rolle.custom_minimum_size.y = maxf(ganz_h - 48 * dp - 6 * dp, 54 * dp)
			orders.add_child(rolle)
			orders.add_child(_row([back]))
		"drink_at":
			var items := []
			for tg in m.fighters():
				if tg.side == f.side and tg.standing():
					var id: String = tg.id
					var item: String = pick_arg
					# 532 (alt ALREADY_FULL): wem der Trank nichts bringt (volles Leben, beim Kräutertrank auch keine Zustände), der ist nicht wählbar
					items.append(_button("%s  %d/%d" % [tg.name(lang), tg.hp, tg.max_hp], m.drink_helps(item, tg), func(): _handlung(f, ["drink", item, id], [m.items[item].de, m.items[item].en][lang]), false, false, [], _grund_trank(item, tg)))
			items.append(back)
			_choices(items)
		"throw_at":
			var items := []
			for tg in m.throw_targets(pick_arg):
				var id: String = tg.id
				items.append(_button(_target_label(tg), true, func(): ziel_gewaehlt(f, id)))
			items.append(back)
			_choices(items)


## eine Zeile der Tasche: das Bild [name] links, daneben der Knopf [b] über die ganze Breite
## [wert] (K1-166: „Schutzwert 5“, bei mehreren „×2“) steht rechts und bleibt ganz lesbar, gekürzt wird der Name (Muster Laden: Name mit …, Wert rechts)
func _taschenzeile(name: String, b: Button, wert := "") -> HBoxContainer:
	var zeile := HBoxContainer.new()
	zeile.add_theme_constant_override("separation", int(8 * dp))
	var bild := TextureRect.new()
	bild.texture = Kartenreiter.bild(name)
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# 1227: die gemalten Dinge (128 px, 1073) glatt wie in Tasche und Laden (menue.gd bild_feld), alte Pixelbilder (32 px) scharf
	bild.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if bild.texture != null and bild.texture.get_width() > 32 else CanvasItem.TEXTURE_FILTER_NEAREST
	bild.custom_minimum_size = Vector2(32, 32) * dp
	bild.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	zeile.add_child(bild)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	wert = wert.strip_edges().to_upper()
	if wert != "":
		var l := Label.new()
		l.text = wert
		l.add_theme_font_override("font", b.get_theme_font("font"))
		l.add_theme_font_size_override("font_size", b.get_theme_font_size("font_size"))
		l.add_theme_color_override("font_color", b.get_theme_color("font_disabled_color" if b.disabled else "font_color"))
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		l.offset_right = -6 * dp
		b.add_child(l)
		var breit := b.get_theme_font("font").get_string_size(wert, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x + 18 * dp
		for art: String in ["normal", "hover", "pressed", "disabled"]:     # so viel Platz lässt der Name rechts
			var kasten: StyleBox = b.get_theme_stylebox(art).duplicate()
			kasten.content_margin_right = breit
			b.add_theme_stylebox_override(art, kasten)
	zeile.add_child(b)
	return zeile


func _anzahl(n: int) -> String:     # Wurfwaffen: wie viele noch da sind, Muster der Tasche („×3“); -1: keine Wurfwaffe
	return " ×%d" % n if n >= 0 else ""


## (6) Auftrag F10 „Jeder Tipp, ob auf Gegner, Platz oder Handlung, zeigt eine Vorschau“: im Kerbensystem stellt eine Handlung der
## Knopfzeile erst ihre Vorschau (Kosten in Kerben, Name), ausgelöst wird mit „Bestätigen“ oder einem zweiten Tipp; sonst wie bisher
## Chef 14.12., 18:15 („ich habe mein B und kann aber auch C nutzen“), 18:17 („Das Bestätigen und Abbrechen sozusagen nur unten …
## da gehe ich voll mit“), 18:26 („bin ich dafür, dass wir das so umsetzen“): drei Zeilen. Oben die Kerben des Zugs als Felder
## (Zeichen und Wort; fest, was die Rechnung setzt; ein Tipp auf eine wartende wechselt die Reaktion) und „Zurück“; darunter die
## Handlungen, gesperrt, solange ein Plan steht; unten „Abbrechen“ und „Bestätigen“, ohne Plan die Schalter und „Zug beenden“.
func _kerb_leiste(f: Variant, matt: bool, reach: Array) -> void:
	var m: Variant = kampfort.mars
	var vs: Variant = kerbe.vs
	var plan: bool = not matt and vs.steht()
	if matt:
		_kerb_fern_merken()
	orders.add_child(_kerb_holz(f, matt, plan))
	# 2 Handlungen
	var frei: bool = not matt and not plan
	var steht := _grund("plan") if plan else []
	var mitte := [
		_button(t("Angriff", "Attack") + _anzahl(kerbe.schuss_zahl(f)), frei and not reach.is_empty(), func() -> void:
			if vs.knopf(f, reach) == "liste":
				_set_pick("target"), false, true, _kerb_tip("tip.angriff", Tips.ATTACK), steht),
		_button(t("Können", "Abilities"), frei and not m.moves(f).is_empty(), func() -> void: _set_pick("skills"), false, true, Tips.SKILLS,
				steht if plan else _grund_nichts(f)),
		_button(t("Tasche", "Bag"), frei and _tasche_offen(f),
				func() -> void: _set_pick("bag"), false, true, _tip_tasche(f), steht if plan else _grund_tasche(f)),
		_button(t("Wechsel", "Switch"), frei and ((m.can_swap(f) and not _allein(f)) or m.can_draw(f) or f.pfeilarten().size() > 1), func() -> void: _set_pick("place"), false, true,
				_kerb_tip("tip.wechsel", Tips.PLACE), steht if plan else _grund_wechsel(f)),
	]
	if not m.all.any(func(x: Variant) -> bool: return x.side == "FOES" and x.boss()):     # 296.2: nie vor einem Boss; (6) erst die Vorschau
		mitte.append(_button(t("Flucht", "Run"), frei and m.can_flee(f), func() -> void:
			kerbe.vs.tipp(f, {"tun": Kerbbild.Kerbe.FLIEHEN}, "flucht"), false, true, _kerb_tip("tip.flucht", []), steht))     # Jena 16.12. (Chef 10:45 „130 ja“)
	if f.hero != null and String(f.hero.get("cls", "")) == "FIGHTER":
		mitte.append(_button(t("Decken", "Cover"), frei and not m.guardable(f).is_empty(), func() -> void: _handlung(f, ["guard"], t("Decken", "Cover")),
				false, true, Tips.COVER))
	# 3 Abbrechen und Bestätigen, ohne Plan die Schalter und „Zug beenden“
	var unten := []
	if plan:
		var ab := _button(t("Abbrechen", "Cancel"), true, func() -> void: kerbe.abbrechen(f), false, true, _kerb_tip("tip.abbrechen", []))     # Jena 16.12.
		var ok := _button(t("Bestätigen", "Confirm"), vs.reicht(), func() -> void: vs.bestaetigen(f), true, false, _kerb_tip("tip.angriff", Tips.ATTACK),
				_grund("zu_nah") if bool(vs.r.get("zu_nah", false)) else [])
		ok.size_flags_stretch_ratio = 2.0
		unten = [ab, ok]
	else:
		var merc: Variant = m.find("merc")
		if merc != null:
			unten.append(_button(t("Söldner ", "Mercenary ") + (t("Auto", "auto") if merc.auto else t("selbst", "manual")), true, func() -> void:
				merc.auto = not merc.auto
				if merc.auto and m.current() == merc:
					kampfort.go_on()
				refresh(), merc.auto, true, Tips.MERC))
		unten.append(_button(t("Held ", "Hero ") + (t("Auto", "auto") if m.autopilot else t("selbst", "manual")), true, func() -> void:
			if m.autopilot:
				m.set_autopilot(false)
			else:
				var lead: Variant = m.lead()
				var why: Variant = m.autopilot_blocked(kampfort.shown.hp.get(lead.id, lead.hp))
				if why != null:
					show_tip(why[lang])
				elif m.set_autopilot(true, kampfort.shown.hp.get(lead.id, lead.hp)) and m.pilot_next():
					kampfort.go_on()
			refresh(), m.autopilot, true, Tips.AUTOPILOT))
		unten.append(_button(t("Zug beenden", "End turn"), not matt, func() -> void: kerbe.zug_beenden(f), false, true, _kerb_tip("tip.reaktion", [])))
	var gr := mini(_row_size(mitte), _row_size(unten))
	orders.add_child(_row(mitte, gr))
	var ru := _row(unten, gr)
	if plan:     # mehr Abstand zwischen Abbrechen und Bestätigen gegen Fehltipps
		ru.add_theme_constant_override("separation", int(24 * dp))
	orders.add_child(ru)
	# Entwurf (Chef 26.12.): die drei Reihen sehen niedriger aus und geben der Zeile der Zeichen ihre Höhe zurück; getippt wird
	# weiter auf dem Mindestmaß, die Fläche reicht in die Lücken (Wirkzeichen.Tippknopf)
	for reihe: Node in orders.get_children():
		_tippmass(reihe)


func _tippmass(reihe: Node) -> void:
	var sicht: float = Wirkzeichen.wert("knopf_sicht_dp") * dp
	for b: Node in reihe.get_children():
		if b is Button:
			var meta := {}
			for mk: StringName in b.get_meta_list():
				meta[mk] = b.get_meta(mk)
			b.set_script(Wirkzeichen.Tippknopf)
			for mk: StringName in meta:
				b.set_meta(mk, meta[mk])
			b.custom_minimum_size.y = sicht
			# höchstens die halbe Lücke: die Flächen zweier Reihen stoßen aneinander, überlappen aber nie
			b.ueber = clampf((Wirkzeichen.wert("knopf_tipp_dp") * dp - maxf(sicht, b.get_combined_minimum_size().y)) / 2.0, 0.0, orders.get_theme_constant("separation") / 2.0)


## die Reihe der Kerben samt „Zurück“, oben in der Leiste
func _kerb_holz(f: Variant, matt: bool, plan: bool) -> HBoxContainer:
	# 1 Kerbholz: eine Schrift für alle Felder, so groß, dass das längste Wort ins Feld passt (Zeichen links, 30 dp)
	var vs: Variant = kerbe.vs
	var fs := sp(13)
	var holz := HBoxContainer.new()
	holz.add_theme_constant_override("separation", int(6 * dp))
	var felder: Array = _kerb_laufend(f) if matt else kerbe.felder(f)
	if not matt:     # K1-136: was mit dem Bestätigen gilt, samt Wort (die Vorschau ist dann schon geleert)
		kerb_plan = [f.id, felder.map(func(e: Array) -> Array: return [e[0], e[1], _feld_wort(e)]),
				maxi(0, (f.gl.get("marken", []) as Array).size() - felder.size())] if plan else []
	_kerb_gezeigt = felder.duplicate(true)
	var je: float = (_kasten_innen() - 6 * dp * felder.size() - 64 * dp) / maxf(1.0, float(felder.size()))
	for e: Array in felder:
		while fs > int(9 * dp) and font.get_string_size(_feld_wort(e), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 38 * dp > je:
			fs -= 1
	for i in felder.size():
		var e: Array = felder[i]
		var ii := i
		holz.add_child(_kerbfeld(e, not matt and not bool(e[1]), func() -> void: kerbe.feld_tipp(f, ii), fs))
	var zb := _button(kerbe.text("name.zurueck"), not matt and not (plan and vs.plan.has("order")), func() -> void: kerbe.zurueck_tipp(f),
			false, true, _kerb_tip("tip.zurueck", []), _grund("plan"))
	zb.size_flags_stretch_ratio = 0.0
	zb.custom_minimum_size = Vector2(64 * dp, 48 * dp)
	zb.add_theme_font_size_override("font_size", fs)
	holz.add_child(zb)
	holz.set_meta("kerbholz", true)
	return holz


## K1-136 (Chef 01.01.: „unten in den Kerben steht aber frei, frei, frei. Macht ja keinen Sinn.“): die Felder, während der Kampfort
## spielt. Zuerst gilt der bestätigte Plan, danach, was die Meldungen melden (kerbe.gd bild: je Kerbe frei, tun, tief, halt,
## geschlagen). So steht im eigenen Zug die Handlung und im Zug der Gegner die Reaktion, die wartet (hell), neben dem Getanen.
## MARS wird nicht gefragt, der Regelfaden rechnet schon weiter.
var kerb_plan: Array = []     # [Kennung, Felder mit Wort, Kerben davor] der stehenden Vorschau, sonst leer
var kerb_stand := {}     # Kennung -> {m: Marken der letzten Meldung, w: Felder [Art, fest, Wort], ab: erstes gezeigtes Feld, neu: seitdem war ein anderer am Zug}


func _feld_wort(e: Array) -> String:
	return String(e[2]) if e.size() > 2 else kerbe.feld_wort(e)


func _kerb_frei(n: int) -> Array:
	var aus := []
	for i in n:
		aus.append(["frei", true, kerbe.feld_wort(["frei"])])
	return aus


func _kerb_laufend(f: Variant) -> Array:
	if not kerb_plan.is_empty():
		var id := String(kerb_plan[0])
		if not kerbe.vs.steht():     # bestätigt; steht die Vorschau noch, spielt etwas anderes (Automatik)
			var w: Array = kerb_plan[1]
			var ab := int(kerb_plan[2])     # ein Trank vorweg hat seine Kerbe schon geschlagen; der Plan zählt sie nicht, also auch hier nicht
			var vor := []
			vor.resize(ab + w.size())
			vor.fill(Kerbbild.Kerbe.M_FREI)
			for i in ab:
				vor[i] = Kerbbild.Kerbe.M_GESCHLAGEN
			kerb_stand[id] = {"m": vor, "w": _kerb_frei(ab) + w, "ab": ab, "neu": false}
		kerb_plan = []
	if kerb_stand.has(f.id):
		return (kerb_stand[f.id].w as Array).slice(int(kerb_stand[f.id].ab))
	return _kerb_frei(Kerbbild.Kerbe.zug_kerben(0))


## die Meldung [e] schreibt die Felder fort; ändert sich das Gezeigte, kommt nur die Reihe der Kerben neu (nicht erst beim Aufschlag);
## die Knöpfe darunter bleiben stehen, ein Druck auf „Söldner Auto“ oder „Held Auto“ geht nicht verloren
func _kerb_meldung(e: Dictionary) -> void:
	if kerbe == null or not kampfort.busy or not e.has("gl"):
		return
	var K := Kerbbild.Kerbe
	var actor := String(e.actor) if e.get("actor") != null else ""
	var reihe: Array = e.get("queue", [])
	var dran := String(reihe[0]) if not reihe.is_empty() else ""
	for id: String in kerb_stand:
		if dran != id:
			kerb_stand[id].neu = true
	var cue := String(e.cue) if e.get("cue") != null else ""
	for id: String in e.gl:
		var marken: Array = e.gl[id].m
		if marken.is_empty():     # noch kein eigener Zug
			continue
		var st: Dictionary = kerb_stand.get(id, {"m": [], "w": [], "ab": 0, "neu": true})
		var vor: Array = st.m
		# Ein Zug beginnt, wenn eine geschlagene Kerbe wieder etwas anderes ist. Sind schon in seiner ersten Meldung alle geschlagen, sagt
		# es nur das Stichwort. Wer in der Reihe vorn steht, sagt es nicht: fällt der ziehende Gegner, rückt der Nächste sofort nach vorn
		var beginnt: bool = vor.size() != marken.size() or (bool(st.neu) and actor == id and cue in ["KERBE_GEHEN", "KERBE_LOESEN", "KERBE_PFEIL", "KERBE_NEBENHAND", "DRINK"])
		for i in mini(vor.size(), marken.size()):
			beginnt = beginnt or (vor[i] == K.M_GESCHLAGEN and marken[i] != K.M_GESCHLAGEN)
		if beginnt:
			vor = []
			vor.resize(marken.size())
			vor.fill(K.M_FREI)
			st = {"m": vor, "w": _kerb_frei(marken.size()), "ab": 0, "neu": false}
		var w: Array = st.w
		if actor == id and _ist_betaeubt(id, e):     # der Zug fällt aus; die Marken sagen es nicht, sie sind oft schon alle geschlagen
			for i in w.size():
				w[i] = ["betaeubt", true, String(Mars.STATUS["STUN"][0][lang])]
			st.ab = 0
		for i in marken.size():
			var art := String(w[i][0])
			match marken[i]:
				K.M_HALT:     # auch ohne neue Marke: die Art der Reaktion kann nach dem Schlag noch wechseln
					w[i] = [String(e.gl[id].h), false, kerbe.feld_wort([e.gl[id].h])]
				K.M_TIEF:
					w[i] = [Kerbbild.NACH, true, kerbe.feld_wort([Kerbbild.NACH])]
				K.M_TUN:
					if not art in ["schlag", "schuss", "handlung"]:
						w[i] = _kerb_tat(id, e)
				K.M_GESCHLAGEN:
					if vor[i] == K.M_HALT:     # die Reaktion ist verbraucht, das Wort bleibt
						w[i][1] = true
					elif vor[i] == K.M_FREI and not art in ["weg", "loesen", "flucht", "betaeubt"] and not (art == "handlung" and cue in ["DRINK", "KERBE_PFEIL", "KERBE_NEBENHAND"]):
						w[i] = _kerb_verbraucht(actor == id or (dran == id and actor != ""), e, cue)
		st.m = marken.duplicate()
		kerb_stand[id] = st
	var f: Variant = _naechster_eigener()
	var alt: Node = orders.get_child(0) if orders.get_child_count() > 0 else null
	if f == null or alt == null or not alt.has_meta("kerbholz") or _kerb_gezeigt == _kerb_laufend(f):
		return
	orders.remove_child(alt)
	alt.queue_free()
	var neu := _kerb_holz(f, true, false)
	orders.add_child(neu)
	orders.move_child(neu, 0)
	_tippmass(neu)


var _kerb_gezeigt: Array = []     # was die Leiste zuletzt zeigte
var _kerb_fern: Array = []     # [Kennung, schießt oder wirft er] zu Beginn des laufenden Zugs


## Ob die Waffe des Zugs schießt oder wirft, steht in keiner Meldung, und nach dem letzten Wurf ist sie abgelegt. Darum hier, wenn
## kampfort.gd _run die Leiste matt schaltet: der Regelfaden ruht und nichts ist mehr zu spielen. Eine leere Waffe legt erst mars.gd act
## ab; hier nur zur Probe, der Stand kommt zurück
func _kerb_fern_merken() -> void:
	var m: Variant = kampfort.mars
	var laeuft: bool = kampfort.worker != null and kampfort.worker.is_alive()
	if laeuft or not kampfort.busy or not kampfort.beats.is_empty() or m.outcome != "ONGOING":
		return
	var f: Variant = m.current()
	if f == null or f.side != "PARTY" or f.gl.is_empty():
		return
	var stand := [f.hero, f.b, f.second, f.drawn, f.wechsel_sagen]
	m.leere_ablegen(f)
	_kerb_fern = [f.id, m.gk.aktion_fern(f) == Kerbbild.Kerbe.WAFFE]
	f.hero = stand[0]
	f.b = stand[1]
	f.second = stand[2]
	f.drawn = stand[3]
	f.wechsel_sagen = stand[4]


func _ist_betaeubt(id: String, e: Dictionary) -> bool:
	var m: Variant = kampfort.mars
	return String(e.text) == m.fmt(Mars.ST_STUNNED, lang, [m.find(id).name(lang)])


## das Tun der Meldung [e]: der Name des Zaubers oder der Kampfhandlung, sonst Schuss oder Schlag; eine Meldung ohne Text
## (Vertiefen) nennt es noch nicht, dann bleibt das Feld bis zur nächsten ohne Wort
func _kerb_tat(id: String, e: Dictionary) -> Array:
	if String(e.text) == "" and e.get("roll") == null:
		return ["", true, ""]
	var m: Variant = kampfort.mars
	var f: Variant = m.find(id)
	for s: String in f.zauber + f.handlungen:
		var sk: Dictionary = m.skills[s]
		var name: String = [sk.de, sk.en][lang]
		if String(e.text) in [m.fmt(Mars.X.MSG72_CASTS, lang, [f.name(lang), name]), m.fmt(Mars.X.MSG72_USES, lang, [f.name(lang), name])] \
				or (s == "H_KRAFT" and e.get("cue") == "HEAL"):
			return ["handlung", true, name]
	var art := "schuss" if _kerb_fern == [id, true] else "schlag"
	return [art, true, kerbe.feld_wort([art])]


## wofür eine Kerbe ohne Tun weg ist: Lösen, Trank, Pfeilwechsel, Griff in die Nebenhand, sonst Weg; nicht im eigenen Zug: ohne Wort
func _kerb_verbraucht(im_zug: bool, e: Dictionary, cue: String) -> Array:
	var m: Variant = kampfort.mars
	if cue == "DRINK" and m.items.has(String(e.get("item", ""))):
		var it: Dictionary = m.items[String(e.item)]
		return ["handlung", true, String([it.de, it.en][lang])]
	if cue == "KERBE_PFEIL":
		return ["handlung", true, t("Wechsel", "Switch")]
	if cue == "KERBE_NEBENHAND":
		return ["handlung", true, String(Beute.grundform(String(e.item))[["de", "en"][lang]])]
	if not im_zug:
		return ["", true, ""]
	var art := "loesen" if cue == "KERBE_LOESEN" else "weg"
	return [art, true, kerbe.feld_wort([art])]


## ein Feld des Kerbholzes [e] = [Art, fest] oder [Art, fest, Wort]: Rahmen wie eine Kerbe am Holz, links das Zeichen, daneben das Wort; mindestens 48 dp hoch
func _kerbfeld(e: Array, an: bool, go: Callable, fs: int) -> Button:
	var art := String(e[0])
	var wort: String = _feld_wort(e)
	var tip: Array = _kerb_tip("tip." + ("vertiefen" if art == Kerbbild.NACH else art), []) if art in [Kerbbild.Kerbe.GEGENSCHLAG,
			Kerbbild.Kerbe.WACHSCHUSS, Kerbbild.Kerbe.WEHR, Kerbbild.NACH] else _kerb_tip("tip.kerben", [])
	var b := _button(wort, an, go, false, true, tip)
	b.set_meta("tip", tip)     # Chef 15.12., 09:45 („1 Nur unten“): die Erklärung der Kerben hängt jetzt hier, nicht mehr am Fuß
	b.text = wort     # Wort wie in der Quelle, nicht versal: die Felder sind Kerben, keine Knöpfe der Zeile
	b.clip_text = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 48 * dp)
	b.add_theme_font_size_override("font_size", fs)
	(b.get_theme_font("font") as FontVariation).spacing_glyph = 0
	var fest := bool(e[1]) and art != "frei"
	var belegt := not fest and art != "frei"
	var grund := Color(0.19, 0.15, 0.09) if fest else (RAISED if belegt else Color.BLACK)
	var rand := BRIGHT if belegt else (Color(GOLD, 0.7) if fest else RIM)
	for zustand: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := _box(grund, rand, 0, 0, 1.6 if belegt else 1.0)
		sb.content_margin_left = 30 * dp
		sb.content_margin_right = 4 * dp
		sb.corner_radius_top_left = int(4 * dp)
		sb.corner_radius_top_right = int(4 * dp)
		sb.corner_radius_bottom_left = int(4 * dp)
		sb.corner_radius_bottom_right = int(4 * dp)
		b.add_theme_stylebox_override(zustand, sb)
	var farbe: Color = BRIGHT if belegt else (TEXT if fest else DIM)
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(c, farbe)
	var z := Control.new()
	z.mouse_filter = Control.MOUSE_FILTER_IGNORE
	z.set_anchors_preset(Control.PRESET_FULL_RECT)
	z.draw.connect(func() -> void: kerbe.feld_zeichnen(z, e, Rect2(Vector2.ZERO, z.size), belegt or fest))
	b.add_child(z)
	b.set_meta("kerbfeld", art)
	return b


func _handlung(f: Variant, o: Array, name: String) -> void:
	if kampfort.mars.kerbe and kerbe != null:
		kerbe.vs.handlung(f, o, name)
		if pick != "main":
			_set_pick("main")
	else:
		kampfort.order(o)


## Chef 30.12., 23:40 („habe ich gewechselt auf Wurfmesser, aber ich kann nicht damit werfen“): als Vorschau wartete der Wechsel auf
## „Bestätigen“ und verfiel, sobald er den Gegner antippte. Er kostet nichts und beendet den Zug nicht, darum gilt er gleich
func _waffe_wechseln() -> void:
	_set_pick("main")
	kampfort.order(["draw"])


## Satz zu Kampfhandlung oder Zauber [s] aus texte.json „koennen“ als [de, en]; leer, solange er dort „entwurf“ ist
static func koennen_tip(s: String) -> Array:
	Sprache.lade()
	var e: Dictionary = Sprache.texte.get("koennen", {}).get(s, {})
	return [] if e.is_empty() or bool(e.get("entwurf", false)) else [e["de"], e["en"]]


## Kampf lesbar: Tipp [key] aus texte.json „kerben“ als [de, en] für _button, sonst [sonst]
func _kerb_tip(key: String, sonst: Array) -> Array:
	if kerbe == null:
		return sonst
	var alt: int = lang
	var out := []
	for l in 2:
		lang = l
		out.append(kerbe.text(key))
	lang = alt
	return sonst if out[0] == "" else out


## K1-018: Grund [key] ([k1018.grund.…] STORY-BRS-KAMPF.md) als [de, en] für einen grauen Knopf
func _grund(key: String) -> Array:
	return _kerb_tip("grund." + key, [])


## warum „Wechsel“ in der Hauptzeile grau ist
func _grund_wechsel(f: Variant) -> Array:
	if f.spare() != null:
		return _grund("gewechselt")
	return _grund("keine_zweite" if _allein(f) else "platztausch")


## warum „Können“ grau ist: nichts gelernt. Passt Gelerntes nur nicht zur Waffe in der Hand (mars.gd _handlung_passt), wäre der Satz falsch
func _grund_nichts(f: Variant) -> Array:
	return _grund("nichts_gelernt") if f.zauber.is_empty() and f.handlungen.is_empty() else []


## warum die Tasche zu ist: nichts darin, was jetzt geht, sonst der Trank dieses Zugs oder keine Kerbe (beides sagt der Satz der Tasche)
func _grund_tasche(f: Variant) -> Array:
	var neben: Array = _nebenhand(f)
	if not kampfort.mars.bag().is_empty() and (neben.is_empty() or int(f.gl.kerben) > 0 and _grund_nebenhand(f, neben[0][0]).is_empty()):
		return _kerb_tip("tip.tasche", Tips.BAG)
	return _grund("tasche_leer") if neben.is_empty() else _grund_nebenhand(f, neben[0][0])


## K1-165: ist in der Tasche etwas, das jetzt geht: Trank oder Wurf (einer je Zug) oder ein Stück für die Nebenhand?
func _tasche_offen(f: Variant) -> bool:
	return not kampfort.mars.bag().is_empty() and _trank_frei(f) or _nebenhand(f).any(func(x: Array) -> bool: return _grund_nebenhand(f, x[0]).is_empty())


func _trank_frei(f: Variant) -> bool:     # 1266: im Kerbensystem ein Trank je Zug
	var m: Variant = kampfort.mars
	return not m.kerbe or m.gk == null or f == null or f.gl.is_empty() or m.gk.kann_trinken(f)


## K1-165: [[Stück, Anzahl], …] für die Nebenhand; nur beim Helden mit Beutel und nur im Kerbensystem, sonst kostete es nichts
func _nebenhand(f: Variant) -> Array:
	var m: Variant = kampfort.mars
	return f.nebenhand_stuecke() if m.kerbe and m.gk != null and f != null and not f.gl.is_empty() else []


## warum [g] jetzt nicht in die Nebenhand geht (kerbe.gd nebenhand_grund) als [de, en]; leer: es geht
func _grund_nebenhand(f: Variant, g: Dictionary) -> Array:
	var warum: String = kampfort.mars.gk.nebenhand_grund(f, g)
	if warum == "":
		return []
	if not Mars.X.MSG165_GRUND.has(warum):
		return _grund("keine_kerbe")
	return [0, 1].map(func(l: int) -> String: return Mars.fmt(Mars.X.MSG165_GRUND[warum], l, [int(g["ilvl"])]))


func _tip_tasche(f: Variant) -> Array:
	var tip: Array = _kerb_tip("tip.tasche", Tips.BAG) if kampfort.mars.kerbe else Tips.BAG
	return [0, 1].map(func(l: int) -> String: return tip[l] + " " + Mars.X.MSG165_TIPP[l]) if not _nebenhand(f).is_empty() else tip


## warum Handlung oder Zauber [s] grau ist: der Grund aus den Regeln (mars.gd blocked); wo er nur „Kein Ziel in Sicht.“ oder bei
## fehlenden Messern „schon genutzt“ sagt, der wahre
func _grund_koennen(f: Variant, s: String) -> Array:
	var m: Variant = kampfort.mars
	var warum: Variant = m.blocked(f, s)
	if warum == null:
		return []
	if warum == Mars.X.MSG72_NOBATTLE and s == "H_ZWEI" and String(m.skills[s].cost) != "PER_BATTLE":
		return _grund("messer")
	if warum == Mars.X.MSG72_NOTARGET:
		match s:
			"H_KRAFT", "Z_WUND":
				return _grund("leben_voll")
			"H_FINTE", "H_RUHIG":
				return _grund("wirkt_schon")
			"H_SCHILDWALL":
				return _grund("kein_freund")
			"H_HINTERHALT":
				if f.geschlagen:     # sonst ist wirklich niemand in Reichweite
					return _grund("erster_schlag")
			"Z_BANN", "Z_HAUT":
				return Mars.X.MSG72_NOBATTLE
	return warum


## warum [item] für [tg] grau ist; Leuchtfunke und Kampftränke gelten nur dem, der am Zug ist: dafür gibt es noch keinen Satz
func _grund_trank(item: String, tg: Variant) -> Array:
	var m: Variant = kampfort.mars
	return [] if bool(m.items[item].get("licht", false)) or not m._trank_dauer(item).is_empty() else _grund("leben_voll")


## 930.7: Angriff auf [id]; im Kerbensystem mit dem Plan des Daumenmenüs (kerbbild.gd), sonst wie bisher. (6) Im Kerbensystem stellt
## das die Vorschau (Bestätigen-Knopf ohne Vorschau, Wahl aus der Zielliste); ausgelöst wird erst mit Bestätigen
func _angreifen(f, id: String) -> void:
	if kampfort.mars.kerbe and kerbe != null:
		pick = "main"
		kerbe.vs.setzen(f, kerbe.plan(f, id), id)
	else:
		kampfort.order(["attack", id])


## 833 A: Sieg, Flucht und Niederlage wie die Blenden (661): Titel gesperrt in Gold, Zierlinie, Satz und Lohn mittig; darunter eine
## schlichte Linie und die Knöpfe der Schirme (‹ ZURÜCK links, NOCHMAL › rechts im Probekampf)
const SCHNELL_TIP := ["Nur gegen schwache Gegner: dein Held mindestens 4 Stufen über dem stärksten, nie gegen Bosse. Die Automatik spielt den Kampf für Held und Söldner in einem Rutsch, ohne Bilder. Hält an, wenn dein Held unter ein Drittel seines Lebens fällt; dann übernimmst du. Ab 7 Stufen Abstand nur halber Schaden, ab 10 keiner.",
	"Weak foes only: your hero at least 4 levels above the strongest, never against bosses. The automatic plays the fight for hero and mercenary in one go, without pictures. Stops when your hero falls below a third of their life; then you take over. From 7 levels apart only half damage, from 10 none."]   # [259T.tip]

func _ende_833() -> void:
	var k = kampfort
	var m = k.mars
	var won: bool = m.outcome == "WON"
	var fled: bool = m.outcome == "FLED"
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 1093 (Chef 13.11., Test 281: Siegschirm nach rechts gerutscht, rechts abgeschnitten): so breit wie das Innere des Kastens; am
	# Handy steht er um die Bildschirmecke eingerückt (offset), die ganze Breite schob ihn um beide Einzüge nach rechts hinaus
	var breit := _kasten_innen()
	if won:
		# [296.2.flucht] „Sieg.“ als Titel ohne Punkt
		v.add_child(_mittig(t("Sieg", "Victory").to_upper(), Ortsblende.NAME_SP, GOLD, 3.0, breit))
		v.add_child(Stil.luecke(8))
	v.add_child(Ortsblende.zier())
	var satz := t("Du bist entkommen.", "You got away.") if fled else ("" if won else t("Der Kampf ist verloren.", "The fight is lost."))
	if satz != "":
		v.add_child(Stil.luecke(12))
		v.add_child(_mittig(satz, Ortsblende.SATZ_SP, TEXT, 0.6, breit))
	var lohn: Array = k.reward.get("lines", []).duplicate()
	var grau: Array = k.reward.get("grau", [])     # 1096: „Ein echter Kampf brächte …“ grau
	var vorab := 0     # Zeilen vor dem Lohn (grau und selten zählen im Lohn)
	if won and not k.schnell_verlust.is_empty():     # 785.10 [259T.tafel]: nach „Schnell“ je Gefährte, was er an Leben verlor
		var teile: Array = []
		for id in k.schnell_verlust:
			var g: Variant = m.find(id)
			# 1567 (Chef 17.11., 14:54: „Minus 0 Leben macht nicht so viel Sinn“): wer nichts verlor (oder geheilt wurde), steht nicht da
			if g != null and int(k.schnell_verlust[id]) > 0: teile.append("%s −%d %s" % [g.name(lang), int(k.schnell_verlust[id]), t("Leben", "Life")])
		if not teile.is_empty():
			vorab = 1
			lohn.push_front(" · ".join(teile))
	if m.knockouts > 0:
		lohn.append(t("Söldner bewusstlos: ", "Mercenaries knocked out: ") + str(m.knockouts))
	if not lohn.is_empty():
		var luft := 10.0
		v.add_child(Stil.luecke(luft))
		var stufe: Array = k.reward.get("stufe", [])     # K1-088: der Stufenaufstieg als Satz der Blende in BRIGHT, mit Luft darum
		var selten: Dictionary = k.reward.get("selten", {})     # 785.10: Beute in Seltenheitsfarbe wie alt (BattleScreen.kt 1569)
		for i in lohn.size():
			var j := i - vorab
			var farbe := DIM if grau.has(j) else (Color(Menue.SELTEN.get(String(selten[j]), "e6ddcb")) if selten.has(j) else TEXT)
			if i > 0 and stufe.has(j) != stufe.has(j - 1):
				v.add_child(Stil.luecke(luft))
			if stufe.has(j):
				v.add_child(_mittig(String(lohn[i]), Ortsblende.SATZ_SP, BRIGHT, 0.0, breit))
			else:
				v.add_child(_mittig(String(lohn[i]), 15, farbe, 0.0, breit))
	v.add_child(Stil.luecke(12))
	v.add_child(Spielstaende.linie())
	var zurueck := Spielstaende.knopf("neben", t("Zurück", "Back"), func(): k.finish(), true)
	var nochmal = Spielstaende.knopf("haupt", t("Nochmal", "Again"), func(): k.again()) if k.again_fn.is_valid() else null
	v.add_child(Spielstaende.knopfzeile(zurueck, nochmal))
	orders.add_child(v)

func _mittig(text: String, groesse_sp: float, farbe: Color, sperrung_sp: float, breit: float) -> Label:
	var l := Stil.zeile(text, groesse_sp, farbe, sperrung_sp)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = breit
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _set_pick(p: String, arg = null) -> void:
	pick = p
	pick_arg = arg
	_build_orders()


## Chef 25.12. (Testbuild 333: „ich bin allein. Mit wem soll ich denn da wechseln? … ausblenden oder inaktiv schalten“): wer ohne
## stehenden Gefährten kämpft, bekommt keinen Platzwechsel angeboten; „Wechsel“ führt dann nur noch zur Zweitwaffe oder ist matt
func _allein(f: Variant) -> bool:
	return f == null or not kampfort.mars.fighters().any(func(x: Variant) -> bool: return x != f and x.side == f.side and x.standing())


## [bleibt] (Kampf lesbar E2): an derselben Stelle wie jedes Erklärfenster, aber ohne Uhr; nur ein Tipp schließt es (Chef 08.12.,
## 17:2x: „Fenster nach unten“)
func show_tip(text: String, bleibt := false) -> void:
	# 536 (Chef 04.11., 16:56: „Das erste Fenster … war riesig … Die anderen waren dann okay“; namen_536: erstes 6445 px hoch,
	# zweites 175 px): der Text kam, solange das Fenster noch 0 breit war, und brach nach jedem Wort um; erst die Breite, dann der Text
	var vs: Vector2 = get_viewport().get_visible_rect().size
	tip.size = Vector2(vs.x - 16 * dp, 0)
	tip.text = text
	tip_offen = true
	tip.visible = not kampfort.ring_open and ring_target == ""     # 785.15
	tip.position = Vector2(8 * dp, kampfort.scene_rect().size.y - 70 * dp)
	tip.size = Vector2(vs.x - 16 * dp, 0)
	# Gegenlesen 26.12. (große Schrift, viele Wirkungen): das Fenster lief oben aus dem Schirm. Es bleibt unter oben_frei(); passt
	# der Text nicht, zeigt es so viele Zeilen wie passen und rollt beim Ziehen (_tip_eingabe), ohne Uhr
	tip.max_lines_visible = -1
	tip.lines_skipped = 0
	tip_rollt = false
	var grund: StyleBox = tip.get_theme_stylebox("normal")
	var zeile: float = _tip_zeile()
	var hoehe: float = tip.get_line_count() * zeile - tip.get_theme_constant("line_spacing") + grund.get_minimum_size().y
	var unten: float = kampfort.scene_rect().size.y - 56 * dp if _a833() else tip.position.y + hoehe
	var platz: float = unten - oben_frei()
	if hoehe > platz:
		tip.max_lines_visible = maxi(1, int((platz - grund.get_minimum_size().y + tip.get_theme_constant("line_spacing")) / zeile))
		hoehe = tip.max_lines_visible * zeile - tip.get_theme_constant("line_spacing") + grund.get_minimum_size().y
		tip_rollt = true
		tip.size = Vector2(vs.x - 16 * dp, hoehe)
	if _a833():     # 833 A: über den Schaltern (40 dp), nicht auf ihnen
		tip.position.y = kampfort.scene_rect().size.y - 56 * dp - (hoehe if tip_rollt else tip.get_combined_minimum_size().y)
	tip.position.y = maxf(tip.position.y, oben_frei())
	tip_nr += 1
	if bleibt or tip_rollt:
		return
	var nr := tip_nr     # die Uhr eines früheren Fensters schließt nicht das neue
	get_tree().create_timer(6.0).timeout.connect(func(): if nr == tip_nr: tip_schliessen())
var tip_nr := 0
var tip_rollt := false     # der Text ist länger als das Fenster: Ziehen rollt ihn, ein Tipp ohne Ziehen schließt
var tip_zug := 0.0     # gezogener Weg seit der letzten gerollten Zeile
var tip_gezogen := false
var tip_offen := false     # 785.15: das Erklärfenster steht (während des Rings verborgen)


## Höhe einer Textzeile des Erklärfensters samt Zeilenabstand
func _tip_zeile() -> float:
	return tip.get_line_height() + tip.get_theme_constant("line_spacing")


## 785.15: ein Tipp auf das Erklärfenster schließt es; rollt es (tip_rollt), schiebt Ziehen den Text zeilenweise und erst
## Loslassen ohne Ziehen schließt
func _tip_eingabe(ev: InputEvent) -> void:
	if not tip_rollt:
		if _pressed(ev):
			tip_schliessen()
			tip.accept_event()
		return
	if ev.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if _pressed(ev):
		tip_zug = 0.0
		tip_gezogen = false
		tip.accept_event()
	elif ev is InputEventScreenDrag or (ev is InputEventMouseMotion and (ev as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT != 0):
		tip_rolle(-float(ev.relative.y))
		tip.accept_event()
	elif (ev is InputEventScreenTouch and not ev.pressed) or (ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		if not tip_gezogen:
			tip_schliessen()
		tip.accept_event()


## rollt den Text des Erklärfensters um [weg] Pixel weiter (nach unten positiv), in ganzen Zeilen
func tip_rolle(weg: float) -> void:
	tip_zug += weg
	var zeile: float = _tip_zeile()
	while absf(tip_zug) >= zeile:
		var s: float = signf(tip_zug)
		tip.lines_skipped = clampi(tip.lines_skipped + int(s), 0, maxi(0, tip.get_line_count() - tip.max_lines_visible))
		tip_zug -= s * zeile
		tip_gezogen = true


## kleine Pfeile am rechten Rand, solange über oder unter dem gezeigten Text noch Zeilen stehen
func _tip_pfeile() -> void:
	if not tip_rollt:
		return
	var b: float = 5 * dp
	var x: float = tip.size.x - 3 * dp - b
	if tip.lines_skipped > 0:
		tip.draw_colored_polygon(PackedVector2Array([Vector2(x - b, 3 * dp + b), Vector2(x + b, 3 * dp + b), Vector2(x, 3 * dp)]), RIM)
	if tip.lines_skipped + tip.max_lines_visible < tip.get_line_count():
		var y: float = tip.size.y - 3 * dp
		tip.draw_colored_polygon(PackedVector2Array([Vector2(x - b, y - b), Vector2(x + b, y - b), Vector2(x, y)]), RIM)


func tip_schliessen() -> void:
	tip_nr += 1     # die Uhr des geschlossenen Fensters schließt kein späteres
	tip_offen = false
	tip.visible = false


# ---------------------------------------------------------------- ring, rolls, verdict
func ring_open(target_id: String, _intent: Dictionary) -> void:
	ring_target = target_id
	ring_t0 = uhr.call()
	ring_stand = -1
	pick = "main"
	ring_hilfe = not kampfort.mars.gesehen.has(Mars.GESEHEN_RING_JETZT)


func ring_close() -> void:
	ring_target = ""


## 1094 (Chef 13.11., Test 281: „der bleibt nicht mehr stehen, der läuft durch, wenn ich drücke … er sagt dann zwar, dass ich perfekt
## gedrückt habe, aber er lief durch“): nach der Antwort zeichnet kampfort den Ring noch 0,3 s (_play_ring); seit 1039 läuft der große
## Ring über den kleinen hinaus weiter. Beim Tippen (und wenn die Zeit um ist) bleibt er jetzt stehen, wo er war.
var ring_stand := -1

func ring_halt() -> void:
	if ring_stand < 0:
		ring_stand = int(uhr.call())

## ms seit dem Aufgehen des Rings, wie gezeichnet: nach der Antwort fest
func ring_ms_bild() -> float:
	return float((ring_stand if ring_stand >= 0 else int(uhr.call())) - ring_t0)


## 785.12 (alt SkirmishScreen 721–725, 1321–1328): Urteil in der Farbe des Ergebnisses ([219.ring.*]), perfekt hell, gut im Text,
## verpasst warnend; die Antwort der Klasse darunter in Gold (ring_folge)
const URTEIL_FARBE := {"PERFECT": BRIGHT, "GOOD": TEXT, "NONE": WARN}
var urteil_nr := 0

func ring_verdict(r: String) -> void:
	ring_halt()
	if ring_hilfe:
		kampfort.mars.gesehen[Mars.GESEHEN_RING_JETZT] = true
		ring_hilfe = false
	ring_ergebnis = r
	verdict.text = {"PERFECT": t("Perfekt: ausgewichen", "Perfect: dodged"), "GOOD": t("Gut: halber Schaden", "Good: half damage"),
		"NONE": t("Verpasst", "Missed")}[r]
	verdict.add_theme_color_override("font_color", URTEIL_FARBE[r])
	verdict.visible = dice_on     # freier Schirm: kein Urteil auf dem Bild
	verdict_antwort.visible = false
	var vs: Vector2 = get_viewport().get_visible_rect().size
	# Fund im Krogg-Film (27.12.): fest auf 18 % der Höhe lag „Verpasst“ auf der Ansage des Gegners. Jetzt direkt unter der
	# Zugleiste, eine Zeile hoch, die Antwort der Klasse darunter; die Ansagen sparen beides aus (urteil_rects)
	verdict.position = Vector2(0, oben_frei())
	verdict.size = Vector2(vs.x, 0)
	verdict.size = Vector2(vs.x, verdict.get_combined_minimum_size().y)
	verdict_antwort.position = Vector2(16 * dp, verdict.position.y + verdict.size.y)
	verdict_antwort.size = Vector2(vs.x - 32 * dp, 0)
	urteil_nr += 1
	var nr := urteil_nr
	get_tree().create_timer(2.2 if r == "PERFECT" else 1.2).timeout.connect(func():
		if nr == urteil_nr:
			verdict.visible = false
			verdict_antwort.visible = false
			ring_ergebnis = "")


## 785.12: was die Meldung nach dem Ring am Urteil ändert, solange es steht: gut, aber der Schlag verfehlt ohnehin, zeigt nur das
## Wort ([219.4T.gut]; der Bericht sagt „verfehlt“); die Antwort der Klasse (answer) steht darunter
func ring_folge(e: Dictionary) -> void:
	_kerb_meldung(e)
	if not verdict.visible or ring_ergebnis == "":
		return
	var by: Variant = kampfort.mars.find(String(e.actor)) if e.get("actor") != null else null
	var r: Variant = e.get("roll")
	if ring_ergebnis == "GOOD" and r is Array and r.size() > 4 and not bool(r[4]) and by != null and by.side != "PARTY":
		verdict.text = t("Gut", "Good")
	if e.get("answer", false) and String(e.get("text", "")) != "":
		verdict_antwort.text = String(e.text)
		verdict_antwort.size = Vector2(verdict_antwort.size.x, 0)
		verdict_antwort.visible = true


## das Urteil nach dem Ring, solange es steht: das Wort (mittig in seiner Zeile) und die Antwort der Klasse darunter, je so
## breit wie die Schrift samt ihrem schwarzen Umriss (eine kurze Antwort sperrt nicht die ganze Zeile); Ansagen und Marken am
## Rand legen sich nicht darauf
func urteil_rects() -> Array:
	var out := []
	if verdict == null or not verdict.visible:
		return out
	var umriss := float(verdict.get_theme_constant("outline_size"))
	var w := font.get_string_size(verdict.text, HORIZONTAL_ALIGNMENT_LEFT, -1, sp(20)).x
	var g := verdict.get_rect()
	out.append(Rect2(g.get_center().x - w * 0.5, g.position.y, w, g.size.y).grow(umriss))
	if verdict_antwort.visible:
		var ga := verdict_antwort.get_rect()
		var wa := minf(font.get_multiline_string_size(verdict_antwort.text, HORIZONTAL_ALIGNMENT_LEFT, ga.size.x, sp(15)).x, ga.size.x)
		out.append(Rect2(ga.get_center().x - wa * 0.5, ga.position.y, wa, ga.size.y).grow(umriss))
	return out


func show_roll(e: Dictionary) -> void:
	if e.roll != null and e.target != null:
		roll_shown = [e.target, e.roll, e.actor, String(e.get("fehl", "")) if e.get("fehl") != null else ""]
		roll_at = uhr.call()


# ---------------------------------------------------------------- drawing over the scene
## 536: was langes Drücken an [p] in der Szene sagt: auf einer Ansage, was sie heißt und was hilft (MarsTips intent, 210T);
## auf einem Gegner sein Name, seine Absicht und ihr Ziel (SkirmishScreen whoIs); auf Held oder Söldner _eigener_tip; sonst nichts.
## 536 (Chef 04.11., 17:02: „Auch kein Hilfetext, wenn ich den Status-Text oder Status-Effekt anklicke.“): das Zustandsschild unter
## [p] erklärt sich mit Namen und Wirkung (Status.kt title und desc, wortgetreu in Mars.STATUS_DESC); sonst „“
## Chef 26.12.: ein Tipp auf ein Zeichen erklärt alle Wirkungen der Figur, auch die hinter „+N“
func _status_tip(p: Vector2) -> String:
	for e in status_rects:
		if (e[0] as Rect2).grow(4 * dp).has_point(p):
			return wirk_text(e[2])
	return ""


## Chef 26.12.: alle Wirkungen von [id], das Wichtigste zuerst: [Kennung, Restrunden, gut, Zeichen]; die Zustände wie gezeigt
## (kampfort.shown), dazu die wirkenden Kampftränke
func wirkungen(id: Variant) -> Array:
	var out: Array = []
	var wer: Variant = kampfort.mars.find(id)     # wer gefallen ist, trägt nichts mehr (auch nicht im Kasten unten)
	if wer == null or int(kampfort.shown.hp.get(id, wer.hp)) <= 0:
		return out
	var st_of: Dictionary = kampfort.shown.get("status", {})
	for st: Variant in st_of.get(id, {}):
		out.append([String(st), int(st_of[id][st]), false, String(st)])
	for tr: Array in _traenke(id):
		out.append([tr[1], tr[2], true, tr[3]])
	out.append_array(_segen(id))
	return Wirkzeichen.wichtig(out)


## Chef 26.12.: je Wirkung von [id] eine Zeile „Name Runden: Erklärung“, Namen und Erklärungen wortgetreu aus der Quelle
## (Mars.STATUS, Mars.STATUS_DESC; Kampftrank: Name und Text aus dem Gegenstandskatalog); „“ ohne Wirkung
func wirk_text(id: Variant) -> String:
	var zeilen: PackedStringArray = []
	for e: Array in wirkungen(id):
		var kenn: String = e[0]
		var runden: String = "" if int(e[1]) >= Mars.LASTING else " %d" % int(e[1])
		if kenn.begins_with(SEGEN_SCHILD):     # K1-073: Name und Satz aus der Quelle (koennen_tip); ohne Satz dort (Satt) und beim Söldner nur der Name, die Sätze sagen „du“
			var was: String = kenn.trim_prefix(SEGEN_SCHILD)
			var namen: Array = Leiste.SATT if was == SATT else (Mars.ZAUBER_NAME[was] if Mars.ZAUBER_NAME.has(was) else Mars.HANDLUNG_NAME[was])     # Satt: das Wort der Weltleiste
			var satz: Array = koennen_tip(was)
			zeilen.append("%s%s%s" % [namen[lang], runden, "" if satz.is_empty() or String(id) != "hero" else ": " + String(satz[lang])])
		elif kenn.begins_with(TRANK_SCHILD):
			var ding: String = kenn.trim_prefix(TRANK_SCHILD)
			var def: Dictionary = kampfort.mars.items.get(ding, {})
			Sprache.lade()
			zeilen.append("%s%s: %s" % [String(def.get(["de", "en"][lang], "")), runden,
				String(Sprache.texte.get("dinge", {}).get(ding, {}).get("info", {}).get(["de", "en"][lang], ""))])
		else:
			zeilen.append("%s%s: %s" % [Mars.STATUS[kenn][0][lang], runden, Mars.STATUS_DESC.get(kenn, ["", ""])[lang]])
	return "\n".join(zeilen)


## K1-087 (Chef 20.10., 07:05 zu 211.15: Waffe und Klasse per langem Druck auf die Figur): „Name · Herkunft · Waffe“, darunter die
## Wirkungen wie beim Gegner; was in den Daten fehlt (ohne Waffe), fällt weg
func _eigener_tip(f: Variant) -> String:
	var teile: PackedStringArray = [f.name(lang)]
	var herkunft: Dictionary = ErschaffungBrs.HERKUNFT.get(String(f.hero.get("herkunft", "")), {})
	if not herkunft.is_empty():
		teile.append(String(herkunft[["de", "en"][lang]]))
	var waffe: Variant = f.weapon()
	if waffe != null:
		teile.append(String(waffe[["de", "en"][lang]]))
	var wt: String = wirk_text(f.id)
	return " · ".join(teile) + ("\n" + wt if wt != "" else "")


func scene_tip(p: Vector2) -> String:
	var k = kampfort
	if kerbe != null and kerbe.tip_an(p) != "":     # Kampf lesbar: Kerben am Fuß, Zeichen am Daumen
		return kerbe.tip_an(p)
	if _status_tip(p) != "":
		return _status_tip(p)
	for id in sign_of:
		if (sign_of[id] as Rect2).grow(6 * dp).has_point(p) and k.shown.intents.has(id):
			var ansage: Dictionary = k.shown.intents[id][0]
			var tx = Tips.INTENTS.get(String(ansage.get("tipp", ansage.id)))
			if tx != null:
				if tx[0] is Array:     # mehrere Fassungen ([de, en]-Paare): eine zufällig (Chef 15.12., 10:36 „Varianz“)
					tx = (tx as Array).pick_random()
				return str(tx[lang])
	if kerbe != null:     # K1-087: Held und Söldner, getroffen wie beim Tipp (kerbbild.gd tippen): der Nächste am Finger, der eigene nur auf dem Körper
		var eigen: Variant = kerbe._am_finger(k.mars.fighters(), p)
		if eigen != null and eigen.side == "PARTY" and kerbe._trifft_selbst(eigen, p):
			return _eigener_tip(eigen)
	for id in k.figures:
		var fig = k.figures[id]
		var f = k.mars.find(id)
		if f == null or f.side != "FOES" or not fig.visible or fig.down:
			continue
		var h := _tall(fig)
		var ft := _foot(fig)
		if Rect2(ft.x - h * 0.5, ft.y - h * 1.1, h, h * 1.2).has_point(p):
			var s: String = f.name(lang)
			if k.shown.intents.has(id):
				var plan: Array = k.shown.intents[id]
				s += ": " + str(plan[0].name[lang])
				if plan.size() > 1 and not (plan[1] as Array).is_empty() and k.mars.find(plan[1][0]) != null:
					s += " → " + k.mars.find(plan[1][0]).name(lang)
			var w: String = k.mars.wissen(f, lang)     # 960: Schwächen ab Verstand 6 (870d)
			if w == k.mars.MSG960_UNBEKANNT[lang]:     # Chef 10.12.: „unbekannt“ nicht einblenden, bis ein Bestiarium über Kämpfe da ist
				w = ""
			var wt: String = wirk_text(id)     # Fund 26.12.: der Gegnertipp nannte seine Zustände nicht
			return s + ("\n" + w if w != "" else "") + ("\n" + wt if wt != "" else "")
	return ""


## 567: die Plätze links und rechts neben dem Kopf (spots 1 und 2 in _draw_intents)
static func _seitlich(qi: int) -> bool:
	return qi == 1 or qi == 2


## Foot point and height on the screen of a figure.
func _foot(fig) -> Vector2:
	return kampfort.screen_of(fig.position)


func _tall(fig) -> float:
	return maxf(20 * dp, _foot(fig).y - kampfort.screen_of(fig.head()).y)


## A circle on the ground round [p] (world), as the camera sees it. 561 (Chef 04.11., 16:56: „der Zuganzeiger, der goldene Kreis,
## wieder nicht dreidimensional richtig unterbrochen ist durch die Figur, die drin steht. Das war auch alles in der alten Fassung“;
## 17:00 ebenso die Zielringe): nicht mehr über alles gemalt, sondern als flaches Band am Boden in der Welt (_ringe_bauen), so
## verdecken Beine und Körper davor den Ring wie in BattleScene (CamRing); Breite [w] in Bildpunkten wie bisher, mit dunklem Rand
var _ring_liste := []
var _scheiben := []     # 930.7: [Welt, Halbmesser, Farbe, Zacken, Zufall] flache Scheiben am Boden (Kerben und ihr Schein)
## 930.7: eine flache Scheibe am Boden wie die Ringe (Beine davor verdecken sie); [zacken] > 0 macht sie unregelmäßig wie ein Glutstück (vor 1266)
func _scheibe(p: Vector3, r: float, c: Color, zacken := 0.0, zufall := 0) -> void:
	_scheiben.append([p, r, c, zacken, zufall])
func _ground_ring(p: Vector3, r: float, c: Color, w: float, grund := Color(0, 0, 0, 0)) -> void:
	_ring_liste.append([p, r, c, w, grund])


var _ringe: MeshInstance3D
var _ring_mesh: ImmediateMesh
const RING_HOCH := 0.02
func _ringe_bauen() -> void:
	if _ringe == null or not is_instance_valid(_ringe):
		_ring_mesh = ImmediateMesh.new()
		_ringe = MeshInstance3D.new()
		_ringe.name = "Ringe"
		_ringe.mesh = _ring_mesh
		_ringe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.vertex_color_use_as_albedo = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_ringe.material_override = mat
		kampfort.add_child(_ringe)
	_ring_mesh.clear_surfaces()
	if _ring_liste.is_empty() and _scheiben.is_empty():
		# 2085 (blende_2085 Kampf Ratte kalt 1,8–2,4-fach warm): unter der Kampfblende hat Ringe noch keine Fläche, ihre Pipeline
		# entstand erst im ersten Bild nach der Blende. Solange die Blende steht, ein unsichtbares Dreieck (ein Punkt, Alpha 0)
		# unter einer Figur, damit der Treiber sie unter der Blende baut.
		if kampfort.verhuellt and not kampfort.figures.is_empty():
			var p: Vector3 = kampfort.figures.values()[0].global_position + Vector3(0, RING_HOCH, 0)
			_ring_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			for i: int in 3:
				_ring_mesh.surface_set_color(Color(0, 0, 0, 0))
				_ring_mesh.surface_add_vertex(p)
			_ring_mesh.surface_end()
		return
	_ring_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for e in _scheiben:     # 930.7: unter den Ringen, je Scheibe ein Fächer
		var mitte: Vector3 = e[0] + Vector3(0, RING_HOCH - 0.004, 0)
		var n := 14
		for i in n:
			var a0 := TAU * i / n
			var a1 := TAU * (i + 1) / n
			var r0: float = float(e[1]) * (1.0 - float(e[3]) * (0.5 + 0.5 * sin(a0 * 3.0 + float(e[4]) * 1.7)))
			var r1: float = float(e[1]) * (1.0 - float(e[3]) * (0.5 + 0.5 * sin(a1 * 3.0 + float(e[4]) * 1.7)))
			for q in [Vector3.ZERO, Vector3(cos(a0) * r0, 0, sin(a0) * r0), Vector3(cos(a1) * r1, 0, sin(a1) * r1)]:
				_ring_mesh.surface_set_color(e[2])
				_ring_mesh.surface_add_vertex(mitte + q)
	_scheiben.clear()
	for e in _ring_liste:
		var mdp: float = kampfort.m_per_dp(e[0])
		var w: float = float(e[3]) / dp * mdp
		if e[4].a > 0.0:     # 998: Grund als volle Scheibe bis an den Ring
			_band(e[0], float(e[1]) * 0.5, float(e[1]), e[4], RING_HOCH - 0.002)
		_band(e[0], float(e[1]), w + 2.0 * mdp, Color(0, 0, 0, 0.5), RING_HOCH)
		_band(e[0], float(e[1]), w, e[2], RING_HOCH + 0.002)
	_ring_mesh.surface_end()
	_ring_liste.clear()


func _band(p: Vector3, r: float, w: float, c: Color, hoch: float) -> void:
	var innen := maxf(r - w * 0.5, 0.0)
	var aussen := r + w * 0.5
	for i in 40:
		var a0 := TAU * i / 40.0
		var a1 := TAU * (i + 1) / 40.0
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		var y := Vector3(0, hoch, 0)
		for q in [d0 * innen, d0 * aussen, d1 * aussen, d0 * innen, d1 * aussen, d1 * innen]:
			_ring_mesh.surface_set_color(c)
			_ring_mesh.surface_add_vertex(p + y + q)


func _chip(rect: Rect2, bg: Color, border: Color, rim_dp: float) -> void:
	overlay.draw_rect(rect, bg)
	overlay.draw_rect(rect, border, false, maxf(1.0, rim_dp * dp))


func _draw_overlay() -> void:
	var k = kampfort
	var m = k.mars
	var sr: Rect2 = k.scene_rect()
	# SkirmishScreen: nach dem Ende kein Ring, keine Zugleiste, keine Schalter (Prüfer: nach dem Sieg noch Pfeil und Würfel).
	# 679 (Chef 08.11., 16:11, Build 269: „die Wölfe haben einen Lauf und ich habe keine Zusatzfunktionen mehr“): MARS rechnet im
	# Hintergrund voraus, der Ausgang steht fest, während die letzten Züge noch spielen; zu Ende ist es erst, wenn alles gezeigt ist
	var ended: bool = m.outcome != "ONGOING" and not k.busy
	var current = m.current() if not k.busy and not ended else null
	var waehlbar: Array = _waehlbare(current)
	# under the figures: the ring under the one whose turn it is, chosen targets (CamRing)
	for id in k.figures:
		var fig = k.figures[id]
		if not fig.visible or k.shown.hp.get(id, fig.fighter.hp) <= 0:
			continue
		var beast: bool = Figur.vier(fig.fighter)
		if fig.fighter == current and dice_on:
			_ground_ring(fig.position, 0.75 if beast else 0.55, BRIGHT, 2.5 * dp)
		elif waehlbar.has(fig.fighter):
			_ground_ring(fig.position, 0.75 if beast else 0.55, TEXT, 2.0 * dp)
	# Raster entfernt (Chef 08.12., 17:43 über Sokrates): die Arena hat keine festen Plätze mehr, die Ringe zeigten die alten vier
	if kerbe != null:
		kerbe.zeichnen(sr)     # 930.7: Kerben vor dem Bau der Ringe (Boden), Zeichen, Daumenmenü und Vorschau darüber
	_ringe_bauen()     # 561
	# triangles before the feet of those a foe aims at (CamAim)
	var aimed_at := {}
	for id in k.shown.intents if dice_on else {}:
		for aimed in k.shown.intents[id][1]:
			aimed_at[aimed] = true
	var away := Vector3(0, 0, -1)
	var across := Vector3(1, 0, 0)
	for id in aimed_at:
		if not k.figures.has(id):
			continue
		var fig = k.figures[id]
		if fig.fighter.side != "PARTY" or not fig.visible:
			continue
		var tri := PackedVector2Array()
		var welt: Array = []
		for q in [Vector2(0, -0.22), Vector2(-0.2, -0.5), Vector2(0.2, -0.5)]:
			welt.append(fig.position + across * q.x + away * q.y + Vector3(0, 0.02, 0))
			tri.append(k.screen_of(welt[welt.size() - 1]))
		if _hidden_by_front(fig, tri, welt):     # 348.7b r3 (Chef 10:43: „das Dreieck … müsste dann halt ebenentechnisch weg sein“)
			continue
		overlay.draw_colored_polygon(tri, _friend_color(fig.fighter))
		tri.append(tri[0])
		overlay.draw_polyline(tri, Color(0, 0, 0, 0.8), maxf(1.0, dp), true)
	if kerbe != null:
		kerbe.zeichnen_oben(sr)     # 930.7: Kerben über den Dreiecken, Daumenmenü, Vorschau
	# names only while choosing a target (NameTag); 536 (Chef 04.11., 16:56: „In der alten Fassung war es so, dass die Bezeichnungen
	# der Gegner eingeblendet wurden, auch wenn man länger drückt“; 17:00: „Ein Wolfsname steht da, die anderen stehen nicht da“):
	# wie alt jeder Wählbare und nach langem Drücken alle drei Sekunden lang (sanft aus, SOFT_MS); die Ansage steigt dann über den
	# Namen (_draw_intents named), vorher lag sie auf ihm
	named.clear()
	name_rects.clear()
	var weich := clampf(float(names_until - Time.get_ticks_msec()) / SOFT_MS, 0.0, 1.0) if dice_on else 0.0
	for id in k.figures:
		var fig = k.figures[id]
		var f = fig.fighter
		fig.gedaempft(not waehlbar.is_empty() and not waehlbar.has(f))     # 785.11: die übrigen gedämpft
		if not fig.visible or fig.down or k.shown.hp.get(id, f.hp) <= 0:
			continue
		var a: float = 1.0 if waehlbar.has(f) else weich
		if a > 0.0:
			named[id] = true
			name_rects[id] = _name_tag(_foot(fig), _tall(fig), merkmal_name(f), f == current, a, f.side == "FOES")
	_draw_spells()
	# 249: Blut unter den Ansagen (Prüfer 26.10.: Tropfen lagen auf dem Text)
	_draw_blood()
	if zustand_563 != "":
		# 563: nur die Leisten dieses Bilds (Zustände weichen ihnen aus); die des letzten Bilds meiden die Ansagen
		balken_vor = balken_of.duplicate()
		balken_of.clear()
	_draw_intents(sr)
	# life bars only over foes (MarsLabels.barsOnlyFoes); wer eine Ansage hat, trägt ihn unter ihr (_draw_intents)
	for id in k.figures:
		var fig = k.figures[id]
		var f = fig.fighter
		var hp: int = k.shown.hp.get(id, f.hp)
		if not dice_on or f.side != "FOES" or not fig.visible or (hp <= 0 and not fig.falling()) or sign_of.has(id):
			continue
		var p := _foot(fig)
		var top := p.y - _tall(fig) - 8 * dp
		var w := 44 * dp
		var r := Rect2(p.x - w / 2, top, w, 4 * dp)
		# Prüfer Runde 27: über dem Kopf des vorderen Wolfs lag der Balken auf den Pfoten des hinteren und las sich als dessen;
		# dann unter die eigenen Pfoten. Nur neben Gegnern: der Held trägt keinen Balken über dem Kopf (29.12.: die Riesenspinne biss
		# aus der Nähe, beim Gift sprang ihr Balken unter ihren Körper)
		var unten := false
		var below := p.y + 4 * dp + _tall(fig) * 0.1
		for oid in k.figures:
			var o = k.figures[oid]
			if oid != id and o.fighter.side == "FOES" and o.visible and k.shown.hp.get(oid, o.fighter.hp) > 0:
				var of := _foot(o)
				var ot := _tall(o)
				var half: float = ot * (0.8 if Figur.vier(o.fighter) else 0.45)
				if r.grow(3 * dp).intersects(Rect2(of.x - half, of.y - ot, half * 2.0, ot + 6 * dp)):
					unten = below + r.size.y <= sr.size.y - 4 * dp
					break
		# 563 (Chef 04.11., 17:02: die grüne Leiste lief durch die Schrift der Ansage): auch nie auf der Ansage eines anderen
		if zustand_563 != "" and not unten:
			for o in sign_rects:
				if r.grow(2 * dp).intersects(o):
					unten = below + r.size.y <= sr.size.y - 4 * dp
					break
		# 438 (Prüfer Film r2: Leisten springen über und unter, 18,6 s, 33,0 s): der Platz wechselt erst, wenn der andere 0,8 s lang
		# besser ist (vorher 0,3 s: 9 Wechsel in 48 s), und gleitet dann hin
		var bu = bar_unten.get(id, [unten, -1.0])
		if unten != bu[0]:
			if bu[1] < 0.0:
				bu[1] = k.clock_ms
			elif k.clock_ms - bu[1] >= 800.0:
				bu = [unten, -1.0]
		else:
			bu[1] = -1.0
		bar_unten[id] = bu
		if bu[0] and below + r.size.y <= sr.size.y - 4 * dp:
			r.position.y = below
		r.position = p + _gleiten("balken:" + String(id), r.position - p)
		balken_of[id] = r.position
		overlay.draw_rect(r.grow(1), Color(0, 0, 0, 0.7))
		overlay.draw_rect(Rect2(r.position, Vector2(w * clampf(float(hp) / f.max_hp, 0, 1), r.size.y)), hp_color(float(hp) / f.max_hp))
	if zustand_563 != "":
		_paint_signs()
	_draw_statuses(sr)
	if ended:
		dice_rect = Rect2()
		tempo_rect = Rect2()
		win_rect = Rect2()
		lose_rect = Rect2()
		hilfe_rect = Rect2()
	else:
		if dice_on:
			_draw_turns(sr)
			_draw_bewegungen()
		else:
			turns_bottom = 0.0
		_draw_switches(sr)
	# the roll over the one struck (RollTag)
	var age := int(uhr.call()) - roll_at
	if dice_on and roll_shown != null and age < ROLL_MS + ROLL_FADE_MS and k.figures.has(roll_shown[0]):
		_roll_tag(sr, k.figures[roll_shown[0]], roll_shown[1], roll_shown[2], 1.0 - clampf(float(age - ROLL_MS) / ROLL_FADE_MS, 0, 1), String(roll_shown[3]) if roll_shown.size() > 3 else "")
	if kerbe != null:
		kerbe.oberste(sr)     # (6) Draufsicht, Geisterfigur, Kosten der Vorschau, ✗ (über Namen und Ansagen, unter dem Ring)
		if kerbe.vs.karte and not ended:
			_draw_switches(sr)     # die Schalter bleiben über der Draufsicht bedienbar
	# the ring: a large ring closing on a small one round the one attacked (RingAround)
	hint_rect = Rect2()
	if ring_target != "" and k.figures.has(ring_target):
		var fig = k.figures[ring_target]
		var h := _tall(fig)
		var c2 := _foot(fig) - Vector2(0, h * 0.45)
		var rf: float = k.ring_faktor     # 930.7: langsamer Ring in Wehr
		var p3 := clampf(ring_ms_bild() / (k.RING_MS * rf), 0.0, 1.3)
		var r0 := h * 0.55
		# 1039 (Chef 12.11., 15:04, Build 280: „tat ich mich ganz schwer, den inneren Ring zu sehen. Also wann ich überhaupt den Ring
		# drücken muss“): der Zielring kräftig in Gold mit schwarzem Rand (alt 1,5 dp, Gold 55 %, ging vor Gras und Figur unter);
		# im Fenster für „Gut“ leuchtet er auf, am hellsten im Fenster für „Perfekt“ (kampfort.gd GOOD_MS, PERFECT_MS)
		var off_ms := absf(ring_ms_bild() - k.RING_MS * rf)
		var jetzt := clampf(1.0 - (off_ms - k.PERFECT_MS * rf) / float((k.GOOD_MS - k.PERFECT_MS) * rf), 0.0, 1.0)
		var wi := (3.0 + 1.5 * jetzt) * dp
		overlay.draw_arc(c2, r0, 0, TAU, 64, Color(0, 0, 0, 0.6), wi + 2.5 * dp, true)
		overlay.draw_arc(c2, r0, 0, TAU, 64, BRIGHT.lerp(RING_LEUCHT, jetzt), wi, true)
		# der große Ring zieht sich zusammen und läuft wie alt (RingAround) noch etwas über den kleinen hinaus, blasser werdend
		var k1 := maxf(1.0 - p3, -0.25)
		var now := r0 * (1.0 + 1.6 * k1)
		if now > 0.0:
			var a := clampf(1.0 - absf(k1) * 0.4, 0.3, 1.0)
			overlay.draw_arc(c2, now, 0, TAU, 64, Color(0, 0, 0, 0.5 * a), 6.0 * dp, true)
			overlay.draw_arc(c2, now, 0, TAU, 64, Color(GOLD, a), 4.0 * dp, true)
		# 785.12 (alt SkirmishScreen 1257–1262): beim ersten Ring je Spielstand ein Wort darüber, bis getippt oder vorbei ([219T.jetzt])
		if ring_hilfe and kampfort.ring_open:
			var wort := t("Tippen, wenn die Ringe aufeinanderliegen!", "Tap when the rings meet!")
			var ws := font.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, sp(14))
			var bx := Rect2(Vector2(clampf(c2.x - ws.x * 0.5 - 8 * dp, 4 * dp, maxf(4 * dp, sr.size.x - ws.x - 20 * dp)),
				maxf(4 * dp, _foot(fig).y - h - 24 * dp - ws.y)), ws + Vector2(16 * dp, 6 * dp))     # wie alt über dem Kopf
			overlay.draw_rect(bx, Color.BLACK)
			overlay.draw_rect(bx, GOLD, false, 1.0 * dp)
			overlay.draw_string(font, bx.position + Vector2(8 * dp, 3 * dp + font.get_ascent(sp(14))), wort, HORIZONTAL_ALIGNMENT_LEFT, -1, sp(14), BRIGHT)
		if not dice_on:     # freier Schirm: nur der Ring, ohne den ständigen Satz darunter
			return
		var hint := t("Tippen, wenn der große Ring auf dem kleinen liegt", "Tap when the large ring lies on the small one")
		# Fund 27.12.: der äußere Ring lief durch die Schrift; ein dunkles Band dahinter, Maße wie der Kasten bx, Grund wie die Leisten
		var hs := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, sp(14))
		var hb := minf(hs.x + 16 * dp, sr.size.x)     # nie über den Schirm hinaus
		hint_rect = Rect2(Vector2((sr.size.x - hb) * 0.5, sr.size.y - 12 * dp - font.get_ascent(sp(14)) - 3 * dp), Vector2(hb, hs.y + 6 * dp))
		overlay.draw_rect(hint_rect, Color(0, 0, 0, 0.7))
		overlay.draw_string(font, Vector2(0, sr.size.y - 12 * dp), hint, HORIZONTAL_ALIGNMENT_CENTER, sr.size.x, sp(14), DIM)


## 249: ein Treffer, der blutet: [by] schlug [on]; [hurt] wie schwer der Getroffene danach verwundet ist (0..1).
## Auftrag 34: [ort] ist die Stelle am Körper, an der die Klinge ihn berührt (im Kampfort); ohne sie spritzt es von der Brust
func bleed(by: String, on: String, crit: bool, hurt: float, monster_id: String, ort := Vector3.INF) -> void:
	var gore: String = {"skeleton": "BONE", "zombie": "ICHOR", "ghoul": "ICHOR", "ochre_jelly": "SLIME"}.get(monster_id, "BLOOD")
	bleeding = {"by": by, "on": on, "crit": crit, "hurt": clampf(hurt, 0.0, 1.0), "gore": gore,
		"seed": int(bleeding.get("seed", 0)) + 1, "t0": kampfort.clock_ms, "ort": ort}


var _in_row := {}     # Wirkender und Art -> [Start ms, Nummer in Folge]

## 348.7: ein Zauber oder Pfeil von by nach on, ab after_ms; kommt nach Zauber.arrives am Ziel an. 348.7b: steht ein eigener
## Mann in der Linie, tritt der Wirkende erst zur Seite; gibt zurück, um wie viele ms der Zauber darum später losgeht
func cast(kind: String, by: String, on: String, crit: bool, missed: bool, after_ms := 0.0) -> float:
	spell_seed += 1
	var k = kampfort
	var step_ms := 0.0
	var aw: Node3D = abwehr_ziel if missed else null     # Quakenbrück (10): wehrt das Ziel mit Schild oder Waffe ab, endet er dort
	abwehr_ziel = null
	# 993: der Arkanpfeil aus R2 fliegt gerade wie Funkenpfeil und Pfeil, darum mit Seitenschritt (348.7b (1)); die Ausnahme (5) galt
	# den gefächerten Geschossen
	var r2: bool = kind == "MISSILES" and by != on and arkan_r2() != null and k.figures.has(by) and k.figures.has(on)
	# 601: der Späher mit Schussbewegung tritt zuerst zur Seite, dann hebt er den Bogen (schuss.gd wartet so lange); der Pfeil ist
	# ein Körper im Raum mit Spur (R3 Arrow Streak), kein gemalter Strich
	var schuetze = k.figures[by].schuss if kind == "ARROW" and by != on and k.figures.has(by) and k.figures.has(on) else null
	if schuetze != null:
		step_ms = _step_aside(kind, k.figures[by], k.figures[on], 0.0, after_ms + Zauber.arrives(kind))
		schuetze.verschieben(step_ms / 1000.0)
		_pfeil_flug(k.figures[by], k.figures[on], missed, after_ms + step_ms, step_ms, aw)
		return step_ms
	if (kind in STEP_KINDS or r2) and by != on and k.figures.has(by) and k.figures.has(on):
		step_ms = _step_aside(kind, k.figures[by], k.figures[on], after_ms, Zauber.arrives(kind))
	var zd: Dictionary = Figur.zauber_cast_daten(kind)
	var hat_3d_zauber: bool = not zd.is_empty() and OS.get_environment("FX_AUS") == "" and by != on and k.figures.has(by) and k.figures.has(on) and k.figures[by].kann_zauber_cast(kind)
	if step_ms > 0.0:
		k.figures[by].zauber_verzoegern(kind, step_ms / 1000.0)
	after_ms += step_ms
	if hat_3d_zauber:
		_zauber_vfx_flug(kind, zd, k.figures[by], k.figures[on], missed, after_ms, aw)
		return step_ms
	if r2:
		_arkan_flug(k.figures[by], k.figures[on], missed, after_ms, aw)
		return step_ms
	# Ignaz 15.12. (Chef 14:01 „beim Feuerball musst du laufen“): Feuerzauber fliegen als Geschoss aus dem Combat Mega (R1), wenn
	# werte.json fx.zauber einen Effekt der Art geschoss nennt und das Paket da ist; sonst malt zauber.gd wie bisher. K1-137: auf jeder
	# Grafikstufe (vorher nahm Niedrig diesen Weg, bekam aber kein Geschoss, und gemalt wurde auch nichts)
	var r1n: String = TrefferFx.fuer_zauber(kind) if kind != "MISSILES" and TrefferFx.geschoss_aktiv() else ""
	if r1n != "" and by != on and k.figures.has(by) and k.figures.has(on) and String(TrefferFx.eintrag(r1n).get("art", "")) == "geschoss" and TrefferFx.szene(r1n) != null:
		k.fire_light(on, after_ms + Zauber.arrives(kind), Zauber.duration(kind) - Zauber.arrives(kind), kind == "FIREBALL")
		_geschoss_flug(r1n, kind, k.figures[by], k.figures[on], missed, after_ms, aw)
		return step_ms
	# 348.7a Runde 5 (Prüfer r4: „drei Strahlen eine Bahn“): der wievielte Strahl dieses Wirkenden in Folge
	var t: float = k.clock_ms + after_ms
	var last: Array = _in_row.get(by + kind, [-INF, -1])
	var nr: int = last[1] + 1 if t - float(last[0]) < 3000.0 else 0
	_in_row[by + kind] = [t, nr]
	spells.append({"kind": kind, "by": by, "on": on, "crit": crit, "missed": missed, "seed": spell_seed * 7919,
		"t0": k.clock_ms + after_ms, "nr": nr, "abwehr": aw})
	# Feuer wirft Licht auf Gegner und Boden (Helfer Lauf 126: „Feuer ohne Licht“; DESIGN-STIL Signatur: Licht aus Quellen)
	if kind in ["FIRE_BOLT", "RAYS", "FIREBALL", "BURNING_HANDS", "BOMB_FIRE"]:
		k.fire_light(on, after_ms + Zauber.arrives(kind), Zauber.duration(kind) - Zauber.arrives(kind), kind == "FIREBALL")
	return step_ms


## 993 (Chef 11.11., 20:47, Test 277, Probekampf Zauberlehrling: Arkanpfeil „sieht überhaupt nicht gut aus“): ein Pfeil aus R2
## Stylized Projectiles, Element arcane (LISTE-EFFEKTE: R2 arcane; gekauft 623, Chef 08.11., 19:42 zu den Proben:
## „die Effekte sind besser als unsere eigenen“), statt der drei gemalten Splitter aus dem alten Spiel (BRS: ein Pfeil).
## Von der Stabspitze zur Brust des Ziels, daneben auf den freien Fleck am Boden (_miss_point); er kommt nach Zauber.arrives an wie
## bisher, dann zeigt der Kampfort den Treffer. Aufruf des Pakets wie in der Probe 623.5 (effektprobe.gd _projektil, 163f07e84).
## Fehlt das Paket (am Rechner, in den Tests ohne Kaufrepo), malt zauber.gd wie bisher.
## 623.2: Pfad aus werte.json fx (zauber MISSILES → arkan)
static func arkan_pfad() -> String:
	return TrefferFx.pfad(TrefferFx.fuer_zauber("MISSILES"))

## 993, für den Test arkan_993: je Flug [Knoten, Start, Ziel, Ankunft in ms Uhrzeit]
var arkan_fluege: Array = []

static func arkan_r2() -> PackedScene:
	return TrefferFx.szene_r2(TrefferFx.fuer_zauber("MISSILES"))     # K1-139: in Gold und Rot nach werte.json fx „arkan“


func _arkan_flug(by, on, missed: bool, after_ms: float, aw: Node3D = null) -> void:
	if after_ms > 0.0:
		get_tree().create_timer(after_ms / 1000.0).timeout.connect(func(): _arkan_los(by, on, missed, aw))
	else:
		_arkan_los(by, on, missed, aw)


## Quakenbrück (10) (Fund Offenbach 17.12.): wehrt das Ziel einen Fernangriff mit Schild oder Waffe ab (kampfort.gd _fern_abwehr),
## endet das Geschoss an deren Vorderseite (zum Schützen hin), nicht am Boden daneben; Lage im Kampfort wie die Figuren
const ABWEHR_VOR_M := 0.06
var abwehr_ziel: Node3D = null
func _abwehr_punkt(aw: Node3D, von: Vector3) -> Vector3:
	var p: Vector3 = kampfort.to_local(aw.global_position)
	var d := (von - p) * Vector3(1, 0, 1)
	return p + (d.normalized() * ABWEHR_VOR_M if d.length() > 0.01 else Vector3.ZERO)


## Ignaz 15.12.: Flug eines R1-Geschosses [name] für Zauber [kind] von [by] nach [on]; Ankunft nach Zauber.arrives wie die gemalten
func _geschoss_flug(name: String, kind: String, by, on, missed: bool, after_ms: float, aw: Node3D = null) -> void:
	var los := func() -> void:
		var k = kampfort
		if not is_instance_valid(k) or not is_instance_valid(by) or not is_instance_valid(on):
			return
		var dir: Vector3 = (on.position - by.position) * Vector3(1, 0, 1)
		dir = dir.normalized() if dir.length() > 0.01 else Vector3.ZERO
		var hand = by.zauber_start(kind)
		var von: Vector3 = hand if hand != null else by.position + Vector3.UP * (by.head().y - by.position.y) * START_UP + dir * (_girth(by) + 0.1)
		var ziel: Vector3 = _miss_point(by, on, true) if missed else _aim_point(on, dir, von)
		if is_instance_valid(aw):
			ziel = _abwehr_punkt(aw, von)
		var p: Node3D = TrefferFx.projektil(name)
		if p == null:
			return
		var s := maxf(Zauber.arrives(kind) / 1000.0, 0.05)
		p.set("travel_speed", maxf(von.distance_to(ziel), 0.1) / s)
		k.add_child(p)
		p.call("launch", von, ziel)
		# Offenbach 17.12. (Chef 22:10 „Abschusspunkt ist die Spitze des Stabes“): der Schweif des Geschosses ragt beim Start über
		# einen halben Meter hinter den Abschusspunkt (in den Stab, hinter den Werfer); der Körper bleibt verborgen, bis sein Schweif
		# den Abschusspunkt verlassen hat, bis dahin zeigt nur das Mündungsfeuer an der Spitze
		var body := p.get_node_or_null("Body") as Node3D
		if body != null:
			var hinten := 0.0
			var inv := body.global_transform.affine_inverse()
			for mm: Node in body.find_children("*", "MeshInstance3D", true, false):
				var bb: AABB = (mm as MeshInstance3D).get_aabb()
				for i in 8:
					hinten = maxf(hinten, (inv * ((mm as MeshInstance3D).global_transform * bb.get_endpoint(i))).z)
			var tempo: float = float(p.get("travel_speed"))
			if hinten > 0.0 and tempo > 0.0:
				body.visible = false
				var bw: WeakRef = weakref(body)
				get_tree().create_timer(hinten / tempo).timeout.connect(func() -> void: if bw.get_ref() != null: bw.get_ref().visible = true)
		var w: WeakRef = weakref(p)
		get_tree().create_timer(s + 3.0).timeout.connect(func() -> void: if w.get_ref() != null: w.get_ref().queue_free())
	if after_ms > 0.0:
		get_tree().create_timer(after_ms / 1000.0).timeout.connect(los)
	else:
		los.call()


func _zauber_vfx_flug(kind: String, zd: Dictionary, by: Node3D, on: Node3D, missed: bool, after_ms: float, aw: Node3D = null) -> void:
	for pflicht: String in ["knochen", "dauer_s", "arrive_share"]:
		if not zd.has(pflicht):
			push_error("zauber_cast.json: Pflichtschluessel '%s' fehlt fuer %s" % [pflicht, kind])
			return
	if kind == "BURNING_HANDS" and not zd.has("flame_end"):
		push_error("zauber_cast.json: Pflichtschluessel 'flame_end' fehlt fuer BURNING_HANDS")
		return
	var knochen: String = String(zd["knochen"])
	var dauer_s: float = float(zd["dauer_s"])
	var arrive_share: float = float(zd["arrive_share"])
	var flame_end: float = float(zd["flame_end"]) if kind == "BURNING_HANDS" else 0.0
	var seed_v: int = spell_seed * 7919
	var los := func() -> void:
		var k: Node = kampfort
		if not is_instance_valid(k) or not is_instance_valid(by) or not is_instance_valid(on):
			return
		var dir: Vector3 = (on.position - by.position) * Vector3(1, 0, 1)
		dir = dir.normalized() if dir.length() > 0.01 else Vector3.ZERO
		var hand: Variant = by.hand_welt(knochen)
		if hand == null:
			hand = by.cast_point()
		var von: Vector3 = hand as Vector3 if hand != null else by.position + Vector3.UP * (by.head().y - by.position.y) * START_UP + dir * (_girth(by) + 0.1)
		var ziel: Vector3 = _miss_point(by, on, true) if missed else _aim_point(on, dir, von)
		if is_instance_valid(aw):
			ziel = _abwehr_punkt(aw, von)
		var vfx: Node3D = VfxZauberSkript.new()
		var vkind: int = VfxZauberSkript.Kind.RAYS if kind == "RAYS" else VfxZauberSkript.Kind.BURNING_HANDS
		k.add_child(vfx)
		vfx.setup(vkind, von, ziel, seed_v, dauer_s, arrive_share, flame_end, by.position.y)
		vfx.orient_billboards(k.cam)
		_vfx_zauber.append({"node": vfx, "t0": k.clock_ms, "dauer_ms": dauer_s * 1000.0})
	if after_ms > 0.0:
		get_tree().create_timer(after_ms / 1000.0).timeout.connect(los)
	else:
		los.call()


func _update_zauber_vfx() -> void:
	if _vfx_zauber.is_empty():
		return
	var k: Node = kampfort
	var aktiv: Array[Dictionary] = []
	for e: Dictionary in _vfx_zauber:
		var vfx: Node3D = e.get("node") as Node3D
		if not is_instance_valid(vfx):
			continue
		var dur: float = maxf(float(e["dauer_ms"]), 1.0)
		var p: float = (k.clock_ms - float(e["t0"])) / dur
		if p >= 1.0:
			vfx.queue_free()
			continue
		vfx.set_progress(clampf(p, 0.0, 1.0))
		vfx.orient_billboards(k.cam)
		aktiv.append(e)
	_vfx_zauber = aktiv


func _arkan_los(by, on, missed: bool, aw: Node3D = null) -> void:
	var k = kampfort
	if not is_instance_valid(k) or not is_instance_valid(by) or not is_instance_valid(on):
		return
	var dir: Vector3 = (on.position - by.position) * Vector3(1, 0, 1)
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.ZERO
	var hand = by.zauber_start("MISSILES")
	var von: Vector3 = hand if hand != null else by.position + Vector3.UP * (by.head().y - by.position.y) * START_UP + dir * (_girth(by) + 0.1)
	var ziel: Vector3 = _miss_point(by, on, true) if missed else _aim_point(on, dir, von)
	if is_instance_valid(aw):
		ziel = _abwehr_punkt(aw, von)
	var s := maxf(Zauber.arrives("MISSILES") / 1000.0, 0.05)
	var p := arkan_r2().instantiate()
	for kv in [["fly_on_ready", false], ["collision_mask", 0], ["impact_on_expire", true],
			["speed", maxf(von.distance_to(ziel), 0.1) / s], ["lifetime", s]]:
		if kv[0] in p:
			p.set(kv[0], kv[1])
	k.add_child(p)
	if p.has_method("launch"):
		p.call("launch", von, ziel - von, -1.0, true)
	arkan_fluege.append([p, von, ziel, Time.get_ticks_msec() + s * 1000.0])


## 601 (Chef 05.11., Build 266, t266.5: „Pfeil passt nicht“; 13.11., 17:06: „Der ominöse, selbstgebaute Pfeil. Haben wir da nicht
## auch irgendwas in unserem Kaufbibliothek“): Pfeil aus Avramania Weapons & Shields Free (mdvl_weapons_arrow_01, CC0, im Bau aus
## dem Kaufrepo, godot.yml), sonst ein eigener aus Schaft, Spitze und Federn; dahinter die Spur R3 Arrow Streak (Weapon & Motion
## Trails, gekauft 09.11. für die Pfeilspur des Spähers), Farben gedämpft (623.8 A). Vom Ziehen bis zum Lösen liegt er auf der Sehne,
## beim Lösen fliegt er zum Ziel oder daneben, steckt im Getroffenen (geht mit ihm) oder im Boden und vergeht.
const PFEIL_AVR := "res://addons/pfeil_avr/mdvl_weapons_arrow_01.glb"
const PFEIL_AVR_LANG := 0.776     # m, Nocke bis Spitze längs +Y (Ursprung an der Nocke)
const SPUR_R3_SKRIPT := TrefferFx.SPUR_SKRIPT
## Länge des Pfeils als Anteil der Größe des Schützen (der Kurzbogen hat 0,48, figur.gd GOB_BOGEN)
const PFEIL_ANTEIL := 0.5
const STECKT_S := 1.6
## 601, für den Test schuss_601: je Pfeil der Knoten
var pfeile: Array = []
## (7) Teil A: steht hier ein Punkt, endet der nächste Pfeil dort in der Deckung (kampfort.gd setzt ihn vor cast)
var deckung_ziel := Vector3.INF
## K1-045: hier trägt der nächste Pfeil ein, wo er in den Körper geht ([Ort im Kampfort]); dort kommt das Blut (kampfort.gd)
var einstich_ziel: Array = []
## gedämpft: grauweiß, halb durchsichtig, wenig Leuchten (Vorgabe hell weißblau, Energie 1,8); 623.2: Stil und Dämpfung aus
## werte.json fx (waffengruppe Bogen → pfeilspur)
static func spur_r3():
	return TrefferFx.stil(TrefferFx.fuer_waffe("Bogen", "geschoss"))


## der Pfeil als Körper: Nocke im Ursprung, Spitze nach −Z, [lang] m
static func pfeil_koerper(lang: float) -> Node3D:
	var n := Node3D.new()
	n.name = "Pfeil"
	if ResourceLoader.exists(PFEIL_AVR):
		var sz = load(PFEIL_AVR)
		if sz is PackedScene:
			var m: Node3D = (sz as PackedScene).instantiate()
			var f := lang / PFEIL_AVR_LANG
			m.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0).scaled(Vector3(f, f, f)), Vector3.ZERO)
			n.add_child(m)
			n.set_meta("quelle", "avr")
			return n
	# eigener: dunkler Schaft, Eisenspitze, drei graubraune Federn (wie zauber.gd _arrow)
	var mat := Licht.matt(StandardMaterial3D.new())   # 2127
	mat.albedo_color = Color("6a5038")
	var schaft := MeshInstance3D.new()
	var zy := CylinderMesh.new()
	zy.top_radius = lang * 0.012
	zy.bottom_radius = lang * 0.012
	zy.height = lang * 0.9
	zy.radial_segments = 6
	schaft.mesh = zy
	schaft.material_override = mat
	schaft.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, 0, -lang * 0.45))
	n.add_child(schaft)
	var eisen := Licht.matt(StandardMaterial3D.new())
	eisen.albedo_color = Color("3a3a3c")
	var sp := MeshInstance3D.new()
	var ke := CylinderMesh.new()
	ke.top_radius = 0.0
	ke.bottom_radius = lang * 0.03
	ke.height = lang * 0.1
	ke.radial_segments = 6
	sp.mesh = ke
	sp.material_override = eisen
	sp.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, 0, -lang * 0.95))
	n.add_child(sp)
	var feder := Licht.matt(StandardMaterial3D.new())
	feder.albedo_color = Color("a08c6c")
	feder.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 3:
		var fe := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(lang * 0.05, lang * 0.16)
		fe.mesh = q
		fe.material_override = feder
		fe.transform = Transform3D(Basis(Vector3.BACK, TAU * i / 3.0) * Basis(Vector3.RIGHT, -PI / 2.0),
			Vector3(0, 0, -lang * 0.1)) * Transform3D(Basis.IDENTITY, Vector3(lang * 0.025, 0, 0))
		n.add_child(fe)
	n.set_meta("quelle", "eigen")
	return n


## Pfeil von [by] auf [on]: legt ihn nach [auf_ms] (Seitenschritt) auf die Sehne, fliegt nach [los_ms] (ab jetzt) los
func _pfeil_flug(by, on, missed: bool, los_ms: float, auf_ms: float, aw: Node3D = null) -> void:
	var k = kampfort
	var h: float = maxf(by.head().y - by.position.y, 0.3)
	var p := Pfeil.new()
	p.lang = h * PFEIL_ANTEIL
	# wer den ganzen Pfeil trägt (schuss_held.gd): so lang wie sein Auszug, nicht wie die feste Kopfhöhe (Hügelvolk: Auszug 0,48 m,
	# der Pfeil von 0,95 m ragte 47 cm über den Bogen)
	var sh: Variant = by.get("schuss")
	if sh != null and sh.has_method("pfeil_lang") and sh.pfeil_lang() > 0.0:
		p.lang = sh.pfeil_lang()
	p.koerper = pfeil_koerper(p.lang)
	p.add_child(p.koerper)
	p.bolzen = sh is Figur.SchussArmbrust
	p.ui = self
	p.by = by
	p.on = on
	p.missed = missed
	p.deckung = deckung_ziel
	deckung_ziel = Vector3.INF
	p.einstich = einstich_ziel
	einstich_ziel = []
	p.abwehr = aw
	p.auf_s = auf_ms / 1000.0
	p.los_s = los_ms / 1000.0
	p.flug_s = maxf(Zauber.arrives("ARROW") / 1000.0, 0.05)
	p.visible = false
	k.add_child(p)
	var st = spur_r3()
	if st != null:
		var tr = load(SPUR_R3_SKRIPT).new()
		tr.style = st
		tr.emitting = false
		if "width_scale" in tr:
			tr.width_scale = clampf(p.lang / 0.75, 0.3, 1.5)
		p.add_child(tr)
		p.spur = tr
	pfeile.append(p)
	if sh != null and float(sh.get("einstieg") if sh.get("einstieg") != null else 0.0) > 0.0:     # K1-021: er liegt schon auf der Sehne
		p.auf_s = -INF
		if is_instance_valid(by.ruhe_pfeil):
			by.ruhe_pfeil.weg()
		p.folge(by)
		p.phase = "sehne"
	print("601 Pfeil: %s, Spur %s, %s" % [p.koerper.get_meta("quelle"), "R3" if st != null else "ohne", "daneben" if missed else "Treffer"])


## K1-021 (Chef 30.12., Haltung B): der Pfeil, der in der Bogenhaltung von [by] auf der Sehne liegt (figur.gd pfeil_liegt_auf)
func ruhepfeil(by) -> Node3D:
	var p := Ruhepfeil.new()
	p.lang = by.schuss_held.pfeil_lang()
	p.koerper = pfeil_koerper(p.lang)
	p.add_child(p.koerper)
	p.ui = self
	p.by = by
	p.phase = "ruhe"
	p.visible = false
	kampfort.add_child(p)
	p.folge(by)
	return p


## Chef 24.12. (t332.9: „… Zielen, spannen, schießen“; die Sehne blieb beim Spannen gerade am Bogen): der Bogen (waffen.py, ein
## Netz mit Farben je Ecke) ohne seine gerade Sehne, dazu ihre Enden, Dicke und Farbe (im Raum des Netzes). Die Sehne ist die
## Farbgruppe mit den wenigsten Ecken, die fast über die ganze Länge des Bogens reicht (regeln/schuss_held.json sehne_anteil);
## sonst leer (der Bogen bleibt, wie er ist). Das Ergebnis hängt am Netz (Meta), es lebt und geht mit ihm
const SEHNE_META := "ohne_sehne"

static func bogen_ohne_sehne(m: Mesh) -> Dictionary:
	if m == null or m.get_surface_count() != 1:
		return {}
	if m.has_meta(SEHNE_META):
		return m.get_meta(SEHNE_META)
	var erg := {}
	m.set_meta(SEHNE_META, erg)
	var a := m.surface_get_arrays(0)
	if a[Mesh.ARRAY_COLOR] == null or a[Mesh.ARRAY_INDEX] == null:
		return erg
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	if v.is_empty() or c.size() != v.size():
		return erg
	var gruppen := {}
	var bb := AABB(v[0], Vector3.ZERO)
	for i in v.size():
		bb = bb.expand(v[i])
		var k := c[i].to_html(false)
		if not gruppen.has(k):
			gruppen[k] = []
		(gruppen[k] as Array).append(i)
	var sehne: Array = []
	for k: String in gruppen:
		if sehne.is_empty() or (gruppen[k] as Array).size() < sehne.size():
			sehne = gruppen[k]
	if gruppen.size() < 2:
		return erg
	var achse := bb.get_longest_axis_index()
	var sb := AABB(v[sehne[0]], Vector3.ZERO)
	for i: int in sehne:
		sb = sb.expand(v[i])
	if sb.size[achse] < bb.size[achse] * float(SchussHeld.lade().get("sehne_anteil", 1.0)) or sb.get_longest_axis_index() != achse:
		return erg
	var mitte: float = sb.get_center()[achse]
	var oben := Vector3.ZERO
	var unten := Vector3.ZERO
	var no := 0
	var ist := {}
	for i: int in sehne:
		ist[i] = true
		if v[i][achse] > mitte:
			oben += v[i]
			no += 1
		else:
			unten += v[i]
	if no == 0 or no == sehne.size():
		return erg
	var rest := PackedInt32Array()
	for t in range(0, idx.size() - 2, 3):
		if not (ist.has(idx[t]) and ist.has(idx[t + 1]) and ist.has(idx[t + 2])):
			rest.append_array([idx[t], idx[t + 1], idx[t + 2]])
	var a2 := a.duplicate()
	a2[Mesh.ARRAY_INDEX] = rest
	var neu := ArrayMesh.new()
	neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a2)
	neu.surface_set_material(0, m.surface_get_material(0))
	var quer := sb.size
	quer[achse] = INF
	erg["netz"] = neu
	erg["oben"] = oben / no
	erg["unten"] = unten / (sehne.size() - no)
	erg["dick"] = minf(minf(quer.x, quer.y), quer.z) * 0.5
	erg["farbe"] = c[sehne[0]]
	return erg


class Pfeil extends Node3D:
	var ui
	var by
	var on
	var missed := false
	var deckung := Vector3.INF     # (7) Teil A: der Pfeil steckt in der Deckung
	var abwehr: Node3D = null     # Quakenbrück (10): Schild oder Waffe, die ihn abwehrt; er folgt ihr im Flug und steckt im Schild
	var einstich: Array = []     # K1-045: [Stelle, an der er in den Körper geht], für das Blut
	var bolzen := false     # K1-045: er verlässt die Schiene in ihrer Richtung und fällt dann (_bolzen_hub)
	var voll_n := 0     # so viele Marken des Flugs (waffen_stopp.json fern „voll_ab“) sind voll gerechnet
	var knochen_voll := Transform3D.IDENTITY     # der getroffene Knochen bei der letzten vollen Rechnung
	var stelle := {}     # K1-045: wo er beim Treffer steckt (figur.gd einschlag_fern); leer: geschätzter Punkt oder Fehlschuss
	var richt := Vector3.ZERO     # seine Richtung am Ende der Bahn
	var am_knochen := Transform3D.IDENTITY     # seine Lage am getroffenen Knochen
	var blut_bis := 0.0     # so lange (kampfort.clock_ms) geht das Blut mit dem Einstich
	var lang := 0.5
	var auf_s := 0.0
	var los_s := 0.7
	var flug_s := 0.45
	var koerper: Node3D
	var spur = null
	var t := 0.0
	var von := Vector3.ZERO
	var ziel := Vector3.ZERO
	var ende := Vector3.ZERO
	var hub := 0.0
	var steckt := -1.0
	var phase := "warten"     # warten, sehne, flug, steckt
	var _skala := -1.0
	var bogen_netz: MeshInstance3D = null     # der Bogen, solange seine Sehne zur Zughand gezogen ist (bogen_ohne_sehne)
	var bogen_alt: Mesh = null
	var sehne_bild: MeshInstance3D = null
	var sehne_gesucht := false
	var ab := Vector3.ZERO     # Richtung des Pfeils auf der Sehne im Bild des Lösens (vom Zug durch den Bogengriff)
	var ab_s := 0.0            # so lange (s) geht der Flug von dieser Richtung in die Bahn zum Ziel über; 0: gleich die Bahn
	var folgt := false         # liegt nach der fertigen Pose auf (folge), nicht nach der rohen Bewegung
	const MIT_SEHNE := "mit_sehne"     # am Netzknoten des Bogens: sein Netz mit Sehne, solange ein Pfeil sie zieht

	func _process(delta: float) -> void:
		t += delta
		if not is_instance_valid(by) or not is_instance_valid(on):
			queue_free()
			return
		match phase:
			"warten", "sehne":
				if t >= los_s:
					_los()
				elif t >= auf_s + 0.25:
					phase = "sehne"
					if not folgt:
						_auf_sehne()
			"flug":
				var x := clampf((t - los_s + (0.0 if stelle.is_empty() else delta)) / flug_s, 0.0, 1.0)     # die Uhr des Treffers zählt ein Bild früher
				if is_instance_valid(abwehr):     # der Schild hebt sich noch, während der Pfeil fliegt
					ende = _ende_an(ui._abwehr_punkt(abwehr, von))
					_bolzen_hub()
				elif not stelle.is_empty():     # der Körper bewegt sich noch, während der Pfeil fliegt
					var marken: Array = Figur._waffen_stopp_regel()["fern"]["voll_ab"]
					var voll := false     # die Haut kostet am Handy zu viel für jedes Bild: voll nur an den Marken
					while voll_n < marken.size() and x >= float(marken[voll_n]):
						voll_n += 1
						voll = true
					if voll:
						_in_koerper()
					else:
						_mitlaufen()
				var p := _ort(x)
				var q := _ort(minf(x + 0.02, 1.0)) if x < 0.98 else p + (p - _ort(x - 0.02))
				_stelle(p, q - p if stelle.is_empty() else (q - p).normalized().lerp(richt, x))     # auch aus nächster Nähe in den Körper, nicht quer
				if x >= 1.0:
					_landet()
			"steckt":
				steckt -= delta
				if steckt < 0.4:
					koerper.scale = Vector3.ONE * maxf(steckt / 0.4, 0.01) * _skala
				elif _skala < 0.0:
					_skala = koerper.scale.x
				if steckt <= 0.0:
					queue_free()

	## K1-021: Nocke und Sehne nach der Pose samt ihren Schichten (Atem, gehaltene Arme) stellen, im selben Bild wie der Bogen
	func folge(f) -> void:
		var sk := f._find(f.model, "Skeleton3D") as Skeleton3D
		if sk != null:
			folgt = true
			sk.skeleton_updated.connect(_nach_pose.bind(sk))

	func _nach_pose(_sk: Skeleton3D) -> void:
		if phase == "sehne" and is_instance_valid(by):
			_auf_sehne()

	## Ort der Nocke im Flug: die Bahn zum Ziel; wer den Pfeil durch den Bogengriff aufgelegt hat (ab, ab_s), fliegt erst in
	## dieser Richtung am Bogen vorbei und geht in ab_s weich in die Bahn über (Chef 24.12.: er fliegt „am Bogen“ los; ohne das
	## knickte er im Bild des Lösens 9 bis 14 Grad zum Ziel)
	func _ort(x: float) -> Vector3:
		var p := _bahn(x)
		var w := smoothstep(0.0, 1.0, x * flug_s / minf(ab_s, flug_s)) if ab_s > 0.0 and flug_s > 0.0 else 1.0     # ein kurzer Flug endet trotzdem im Ziel
		return p if w >= 1.0 else (von + ab * von.distance_to(p)).lerp(p, w)

	func _bahn(x: float) -> Vector3:
		return von.lerp(ende, x) + Vector3.UP * (4.0 * hub * x * (1.0 - x))

	func _stelle(p: Vector3, d: Vector3) -> void:
		global_position = p
		if d.length() > 0.0001:
			var up := Vector3.UP if absf(d.normalized().dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
			look_at(p + d, up)

	## Nocke an der Zughand, Spitze am Bogen vorbei zum Ziel
	func _auf_sehne() -> void:
		var hand = by.hand_welt("hand_r")
		var bogen = by.cast_point()
		if hand == null or bogen == null:
			return
		visible = true
		# Chef 24.12. (t332.9: „vom Pfeil einlegen über Bogen anheben, Zielen, spannen, schießen“): wer den Pfeil aus dem Köcher
		# holt (schuss_held.gd pfeil_in_hand), trägt ihn in ganzer Länge mit der Spitze zum Bogen und legt ihn dort auf
		var sh: Variant = by.get("schuss")     # Figuren ohne Schuss (Tests) haben das Feld nicht
		var ganz: bool = sh != null and sh.has_method("pfeil_in_hand")
		if ganz and sh.pfeil_in_hand():
			koerper.scale = Vector3.ONE
			_stelle(hand, bogen - hand)
			return
		var d: Vector3 = ui._aim_point(on, (on.position - by.position).normalized()) - hand
		if ganz:     # Chef 24.12. (er fliegt „am Bogen“ los): der Pfeil liegt am Griff des Bogens, nicht auf der Linie zum Gegner
			d = bogen - hand     # (die gekaufte Bewegung hält den Bogen 9 bis 14 Grad neben das Ziel, der Pfeil lag 18 bis 22 cm daneben)
		# so lang wie der Auszug: von der Sehne an der Wange bis eine Handbreit über den Bogen hinaus
		var auszug: float = (bogen - hand).length() * 1.15
		if ganz:     # ein ganzer Pfeil schrumpft auf der Sehne nicht; er wächst nur, wenn der Auszug länger ist als er
			koerper.scale = Vector3.ONE * maxf(1.0, auszug / lang)
		elif auszug > lang * 0.4 and absf(auszug - lang) > 0.01:
			koerper.scale = Vector3.ONE * (auszug / lang)
		_stelle(hand, d)
		_sehne_ziehen(hand, sh.sehne_zug() if sh != null and sh.has_method("sehne_zug") else 0.0)

	## die Sehne von den Spitzen des Bogens zur Zughand (schuss_held.gd sehne_zug: 0 gerade, 1 an der Hand); der Bogen zeigt
	## solange das Netz ohne seine gerade Sehne
	func _sehne_ziehen(hand: Vector3, zug: float) -> void:
		if zug <= 0.0:
			return
		if bogen_netz == null:
			if sehne_gesucht:     # ohne erkannte Sehne nicht in jedem Bild neu über das Modell suchen
				return
			sehne_gesucht = true
			var w: Node = by.model.find_child("Waffe", true, false) if by.model != null else null
			var netze: Array = w.find_children("*", "MeshInstance3D", true, false) if w != null else []
			if netze.is_empty():
				return
			# zieht schon ein anderer Pfeil dieses Schützen die Sehne, ist das Netz mit Sehne an ihm gemerkt
			var mit: Mesh = netze[0].get_meta(MIT_SEHNE) if netze[0].has_meta(MIT_SEHNE) else (netze[0] as MeshInstance3D).mesh
			if ui.bogen_ohne_sehne(mit).is_empty():
				return
			bogen_netz = netze[0]
			bogen_alt = mit
			bogen_netz.set_meta(MIT_SEHNE, mit)
			bogen_netz.mesh = ui.bogen_ohne_sehne(bogen_alt)["netz"]
			sehne_bild = MeshInstance3D.new()
			sehne_bild.mesh = ImmediateMesh.new()
			sehne_bild.material_override = bogen_netz.get_active_material(0)
			bogen_netz.add_child(sehne_bild)
		if not is_instance_valid(bogen_netz) or not is_instance_valid(sehne_bild):
			return
		var s: Dictionary = ui.bogen_ohne_sehne(bogen_alt)
		var oben: Vector3 = s["oben"]
		var unten: Vector3 = s["unten"]
		var p: Vector3 = ((oben + unten) * 0.5).lerp(bogen_netz.to_local(hand), zug)
		var im := sehne_bild.mesh as ImmediateMesh
		im.clear_surfaces()
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for st: Array in [[oben, p], [p, unten]]:
			var r: Vector3 = (st[1] - st[0]).normalized()
			var u: Vector3 = r.cross(Vector3.RIGHT if absf(r.dot(Vector3.RIGHT)) < 0.9 else Vector3.UP).normalized() * float(s["dick"])
			var q: Vector3 = r.cross(u)
			var ecken := [u + q, u - q, -u - q, -u + q]
			for i in 4:
				var e0: Vector3 = ecken[i]
				var e1: Vector3 = ecken[(i + 1) % 4]
				for pt: Vector3 in [st[0] + e0, st[1] + e0, st[1] + e1, st[0] + e0, st[1] + e1, st[0] + e1]:
					im.surface_set_normal((e0 + e1).normalized())
					im.surface_set_color(s["farbe"])
					im.surface_add_vertex(pt)
		im.surface_end()

	## die Sehne schnellt zurück: der Bogen zeigt wieder sein ganzes Netz
	func _sehne_los() -> void:
		if is_instance_valid(bogen_netz) and bogen_alt != null:
			bogen_netz.mesh = bogen_alt
			bogen_netz.remove_meta(MIT_SEHNE)
		if is_instance_valid(sehne_bild):
			sehne_bild.queue_free()
		bogen_netz = null
		sehne_bild = null

	func _exit_tree() -> void:
		_sehne_los()

	func _los() -> void:
		_sehne_los()
		var bogen = by.cast_point()
		var dir: Vector3 = (on.position - by.position) * Vector3(1, 0, 1)
		dir = dir.normalized() if dir.length() > 0.01 else Vector3.FORWARD
		# Chef 24.12. (t332.9: er fliegt „am Bogen“ los): genau dort, wo er auf der Sehne liegt, bei Held und Späher. Beim Späher
		# liegt er dort erst richtig, seit schuss.gd die Hände seiner Schicht merkt (hand_welt, 25.12.)
		if phase == "sehne" and visible:
			von = global_position
			ab = -global_transform.basis.z.normalized()     # K1-045: auch beim Späher, seit die Bahn in den Körper zielt statt auf die Brust
			ab_s = float(SchussHeld.lade().get("flug_blende_s", 0.0))
		else:
			von = bogen if bogen != null else by.position + Vector3.UP * lang
			von -= dir * lang * koerper.scale.x * 0.85     # die Nocke an der Sehne, die Spitze knapp vor dem Bogen
		# (7) Teil A (Chef 15.12., 09:46: „der Pfeil geht in den Boden und definitiv nicht in die Fledermaus“): beim Flieger der
		# genaue Punkt am Rumpf (figur.gd treffpunkt_fern), nicht die geschätzte Brusthöhe über dem Boden
		var ort: Variant = ui.get("kampfort")     # ohne Kampfort (Pfeil allein): wie bisher
		var flieger: bool = ort != null and ort.has_method("fliegt") and ort.fliegt(on)
		ziel = ui._miss_point(by, on, true) if missed else (ui._aim_point(on, dir, von) if flieger else ui._aim_point(on, dir))
		# daneben: fliegt am Ziel vorbei weiter, bis er im Boden steckt
		ende = ziel
		var weit := von.distance_to(ziel)
		if deckung != Vector3.INF:     # (7) Teil A (Chef 11.12., 10:57): der Pfeil trifft die Deckung und bleibt dort stecken
			ziel = deckung
			ende = ziel
			weit = von.distance_to(ziel)
		elif is_instance_valid(abwehr):
			ziel = ui._abwehr_punkt(abwehr, von)
			ende = ziel
			weit = von.distance_to(ziel)
		elif missed:     # _miss_point liegt am Boden neben dem Ziel: in Brusthöhe dort vorbei, dahinter in den Boden
			ziel.y = ui._aim_point(on, dir).y
			var fl := (ziel - von) * Vector3(1, 0, 1)
			ende = ziel + fl.normalized() * minf(1.5, weit * 0.5)
			ende.y = on.position.y
		lang *= koerper.scale.x     # Länge aus dem Auszug (_auf_sehne)
		koerper.scale = Vector3.ONE * koerper.scale.x
		ende = _ende_an(ende)     # Weg der Nocke: die Spitze steckt ein Fünftel tief
		flug_s *= von.distance_to(ende) / maxf(weit, 0.1)
		hub = weit * 0.04
		if not missed and deckung == Vector3.INF and not is_instance_valid(abwehr) and on.has_method("einschlag_fern"):
			_in_koerper()
			if not stelle.is_empty():     # er steckt in dem Bild, in dem der Treffer fällt (Zauber.arrives), auch aus der Nähe
				flug_s = ui.Zauber.arrives("ARROW") / 1000.0
		_bolzen_hub()
		phase = "flug"
		visible = true
		_stelle(von, ab if ab_s > 0.0 else ende - von + Vector3.UP * 4.0 * hub if bolzen else ende - von)
		if spur != null:
			spur.clear()
			spur.emitting = true

	## K1-045: Ende der Bahn so, dass die Spitze in der Mitte des getroffenen Körperteils steckt, und der Ort, an dem er durch die Haut geht
	func _in_koerper() -> void:
		stelle = on.einschlag_fern(von, stelle)
		if stelle.is_empty():
			return
		ziel = stelle["haut"]
		_bahn_ende()
		var haut: Array = on.haut_tiefe(stelle["tief"], richt, stelle["knochen"], von.distance_to(stelle["tief"]))
		stelle["haut_knochen"] = haut[1]
		var zu_tief: float = float(haut[0]) - float(stelle["radius"])
		if zu_tief > 0.0:     # liegt vor dem Teil schon anderer Körper, steckt die Spitze nur so tief, wie der Teil dick ist: der Schaft bleibt sichtbar
			stelle["tief"] = (stelle["tief"] as Vector3) - richt * zu_tief
			stelle["am_knochen"] = (stelle["lage"] as Transform3D).affine_inverse() * (stelle["tief"] as Vector3)
			haut[0] = stelle["radius"]
			_bahn_ende()
		if not einstich.is_empty():
			einstich[0] = ui.kampfort.to_local((stelle["tief"] as Vector3) - richt * (float(haut[0]) if float(haut[0]) > 0.0 else float(stelle["dick"])))
		knochen_voll = _knochen_jetzt()

	func _knochen_jetzt() -> Transform3D:
		var sk := on._find(on.model, "Skeleton3D") as Skeleton3D
		return sk.global_transform * sk.get_bone_global_pose(int(stelle["knochen"]))

	## zwischen zwei vollen Rechnungen: die Stelle geht mit ihrem Knochen
	func _mitlaufen() -> void:
		var jetzt := _knochen_jetzt()
		var um := jetzt * knochen_voll.affine_inverse()
		knochen_voll = jetzt
		stelle["tief"] = um * (stelle["tief"] as Vector3)
		ziel = um * ziel
		if not einstich.is_empty() and einstich[0] != Vector3.INF:
			einstich[0] = ui.kampfort.to_local(um * (ui.kampfort.to_global(einstich[0]) as Vector3))
		_bahn_ende()

	## der Bolzen beginnt waagerecht wie die Schiene: die Bahn (_bahn) steigt am Anfang mit ende.y - von.y + 4 hub, also 0; liegt das Ziel
	## höher, fliegt er gerade hin
	func _bolzen_hub() -> void:
		if bolzen:
			hub = maxf((von.y - ende.y) / 4.0, 0.0)

	## setzt [ende] und [richt], die Richtung des Pfeils dort: die seiner fallenden Bahn (_bahn), nicht die der Geraden
	func _bahn_ende() -> void:
		for _i in (4 if bolzen else 1):     # beim Bolzen hängen Richtung und Scheitel voneinander ab
			richt = ((stelle["tief"] as Vector3) - von - Vector3.UP * 4.0 * hub).normalized()
			ende = (stelle["tief"] as Vector3) - richt * lang
			_bolzen_hub()

	## steckt er im Körper, geht er mit dem getroffenen Knochen
	func _mit_knochen(sk: Skeleton3D, bi: int) -> void:
		global_transform = sk.global_transform * sk.get_bone_global_pose(bi) * am_knochen
		_blut_mit()

	## solange das Blut austritt (waffen_stopp.json fern „blut_mit_ms“), bleibt es am Einstich; danach fällt es frei
	func _blut_mit() -> void:
		if not einstich.is_empty() and ui.kampfort.clock_ms <= blut_bis:
			ui.kampfort.einstich_nach(einstich, global_transform * (stelle["ein"] as Vector3))

	func _ende_an(z: Vector3) -> Vector3:
		return z - (z - von).normalized() * lang * 0.8

	func _landet() -> void:
		phase = "steckt"
		steckt = STECKT_S
		if spur != null:
			spur.emitting = false
		if is_instance_valid(abwehr):     # Quakenbrück (10): steckt im Schild und geht mit ihm; an der Klinge prallt er ab und vergeht
			if abwehr.name == "Schild":
				var g0 := global_transform
				get_parent().remove_child(self)
				abwehr.add_child(self)
				global_transform = g0
			else:
				steckt = 0.4
			return
		if not missed and is_instance_valid(on):
			var g := global_transform
			get_parent().remove_child(self)
			on.add_child(self)
			global_transform = g
			var sk := on._find(on.model, "Skeleton3D") as Skeleton3D if not stelle.is_empty() else null
			if sk != null:
				if not einstich.is_empty():
					stelle["ein"] = g.affine_inverse() * (ui.kampfort.to_global(einstich[0]) as Vector3)
					blut_bis = ui.kampfort.clock_ms + float(Figur._waffen_stopp_regel()["fern"]["blut_mit_ms"])
				var erst := func() -> void:     # an der fertigen Pose dieses Bilds festmachen; er geht mit der Haut, in der er steckt
					stelle["tief"] = sk.global_transform * sk.get_bone_global_pose(stelle["knochen"]) * (stelle["am_knochen"] as Vector3)
					_bahn_ende()
					_stelle(ende, richt)
					am_knochen = (sk.global_transform * sk.get_bone_global_pose(stelle["haut_knochen"])).affine_inverse() * global_transform
					_blut_mit()
					sk.skeleton_updated.connect(_mit_knochen.bind(sk, int(stelle["haut_knochen"])))
				sk.skeleton_updated.connect(erst, CONNECT_ONE_SHOT)


## K1-021: der Pfeil in der Bogenhaltung: Nocke und Sehne an den Fingern der Zughand, Schaft am Griff des Bogens
class Ruhepfeil extends Pfeil:
	func _process(_delta: float) -> void:
		if not is_instance_valid(by):
			queue_free()
		elif not by.pfeil_liegt_auf():
			weg()

	func weg() -> void:
		if visible:
			visible = false
			_sehne_los()
			sehne_gesucht = false

	func _nach_pose(sk: Skeleton3D) -> void:
		if not is_instance_valid(by):
			return
		if not by.pfeil_liegt_auf():     # gibt die Sehne frei, bevor der Pfeil des Schusses sie nimmt
			weg()
			return
		var hand: Variant = SchussHeld.zughand(sk)
		var bogen: Variant = by.cast_point()
		if hand == null or bogen == null:
			return
		if bogen_alt != null and not is_instance_valid(bogen_netz):     # ein anderer Bogen in der Hand
			bogen_netz = null
			bogen_alt = null
			sehne_gesucht = false
		visible = true
		_stelle(hand, bogen - hand)
		_sehne_ziehen(hand, 1.0)


## 348.7b (Chef 27.10., 19:49): wer einen eigenen Mann in der geraden Linie von Hand oder Stabspitze zum Ziel hat, tritt einen
## kleinen Schritt nach links oder rechts (die Seite, auf der das Ziel am Hindernis vorbei liegt; die nähere freie), wirkt dort
## und tritt zurück: nur Darstellung, Gegner ebenso; ein Gegner in der Linie zählt nicht (keine Deckung), das Magische Geschoss
## braucht keinen Schritt. Gibt die Dauer des Schritts zurück (ms, 0: Linie frei)
const STEP_KINDS := ["ARROW", "FIRE_BOLT", "RAYS", "FIREBALL", "BURNING_HANDS"]
# 348.7b r3 b (Chef 28.10., 10:43, Votum Jerry): bis 2 m, damit der Start im Bild neben der eigenen Figur liegt (bei 0,8 m lag er auf
# der Heldin; nach Rechnung r3 etwa 1,7 m); längere Wege mit STEP_V statt fest STEP_S, sonst flöge er
const STEP_M := [0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0, 1.2, 1.4, 1.6, 1.8, 2.0]
const STEP_S := 0.22     # je Weg hin und zurück, kürzester
const STEP_V := 4.0      # m/s für längere Schritte
const BH_FLAME := Zauber.BH_FLAME

func _step_aside(kind: String, by, on, after_ms: float, arrives_ms: float) -> float:
	var k = kampfort
	if k.mars._ebene_an():     # 2188.4 Teil 2: den Seitschritt rechnet die Ebene, das Bild spielt ihn (ebene_spielen)
		return 0.0
	var dir: Vector3 = (on.position - by.home) * Vector3(1, 0, 1)
	if dir.length() < 0.01:
		return 0.0
	dir = dir.normalized()
	var side := Vector3(-dir.z, 0, dir.x)
	var hand = by.cast_point()
	var rel: Vector3 = (hand - by.position) if hand != null else Vector3.UP * (by.head().y - by.position.y) * START_UP
	var b3: Vector3 = _aim_point(on, dir)
	var mates := []
	for id in k.figures:
		var o = k.figures[id]
		if o != by and o != on and o.visible and not o.down and o.fighter.side == by.fighter.side:
			mates.append(o)
	var blocker = _line_blocker(by.home + rel, b3, mates)
	if blocker == null:
		return 0.0
	# zuerst die Seite zur Bildmitte (Prüfer 348.7b r1: zum Rand hin stand Bertram halb außerhalb des Bildes), sonst die, auf der
	# das Ziel neben dem Hindernis liegt; der Fleck muss ganz im Bild liegen
	var vs: Vector2 = overlay.get_viewport_rect().size
	var mid_x: float = vs.x * 0.5
	var first: float = signf(side.dot(on.position - blocker.position))
	if first == 0.0:
		first = 1.0
	var to_mid: float = k.screen_of(by.home + side * 0.5).x - k.screen_of(by.home - side * 0.5).x
	if absf(to_mid) > 1.0:
		first = signf(to_mid) * signf(mid_x - k.screen_of(by.home).x)
	# der kleinste Schritt mit freier Linie und Platz; einer, der aus dem Bild führt, zählt wie 2 m mehr
	var off := Vector3.ZERO
	var best := INF
	for m in STEP_M:
		# 1589.4 (DESIGN-GEGNER.md 5 „ein Seitschritt nur als einzelner Ausweichschritt“, F4; wege_15894 quer: bis 2 m glitt er im Bild):
		# höchstens der einzelne Seitschritt (Figur.ZUR_SEITE_M); weiter nicht, Schüsse gehen über Wesen hinweg (arena.gd, Versperren)
		if m > Figur.ZUR_SEITE_M + 0.001:
			continue
		for sg in [first, -first]:
			var q: Vector3 = by.home + side * (m * sg)
			var room := INF
			for id in k.figures:
				var o = k.figures[id]
				if o != by and o.visible and not o.down:
					room = minf(room, o.clearance(q))
			if room <= 0.15 or _line_blocker(q + rel, b3, mates) != null:
				continue
			var sx: float = k.screen_of(q).x
			var cost: float = m + (0.01 if sg != first else 0.0) + (2.0 if sx < vs.x * 0.1 or sx > vs.x * 0.9 else 0.0)
			if _starts_on_mate(q + rel, b3, mates):     # Prüfer r2: Glutkugel über der Schulter der Heldin, „als käme er aus ihr“
				cost += 3.0     # r3 b: lieber jeder längere Schritt (bis 2 m) als ein Start auf dem eigenen Mann
			if cost < best:
				best = cost
				off = side * (m * sg)
	if off == Vector3.ZERO:     # 1589.4: kein freier Fleck in einem Seitschritt: er bleibt stehen und schießt über den Eigenen hinweg
		return 0.0
	if OS.get_environment("SCHRITT_DEBUG") != "":
		print("Seitenschritt %s -> %s: %s in der Linie, %+.1f m (Bild %s, Platz x %.0f, Seite zur Mitte %+.0f, Start auf eigenem Mann: %s)" % [by.fighter.id, on.fighter.id, blocker.fighter.id, off.dot(side), vs, k.screen_of(by.home).x, first, _starts_on_mate(by.home + off + rel, b3, mates)])
	var hold := maxf(arrives_ms, 250.0) / 1000.0 + 0.15
	if kind == "BURNING_HANDS":     # Prüfer r1: der Kegel hing am Seitenplatz, als er schon zurücktrat; er bleibt, solange er brennt
		hold = Zauber.duration(kind) * BH_FLAME / 1000.0
	var zd: Dictionary = by.zauber_bewegung(kind)
	if not zd.is_empty():
		hold = maxf(hold, maxf(float(zd["t_hold_s"]) - float(zd["t_start_s"]), 0.0) + float(zd["dauer_s"]))
	var step_s := maxf(STEP_S, off.length() / STEP_V)
	if after_ms > 0.0:
		get_tree().create_timer(after_ms / 1000.0).timeout.connect(func(): by.side_step(off, hold, step_s))
	else:
		by.side_step(off, hold, step_s)
	return step_s * 1000.0


## 348.7b Prüfer r2 (am Seitenplatz stand Bertram im Bild genau vor der Heldin, Funkenpfeil und Glutkugel begannen auf Höhe
## ihrer Brust und Schulter): ob Start oder erstes Viertel der Bahn a → b am Schirm im Umriss eines eigenen Manns liegt
func _starts_on_mate(a: Vector3, b: Vector3, mates: Array) -> bool:
	var k = kampfort
	var sa: Vector2 = k.screen_of(a)
	var sb: Vector2 = k.screen_of(b)
	for o in mates:
		var box: AABB = o.footprint()
		var r := Rect2(k.screen_of(o.global_transform * box.get_endpoint(0)), Vector2.ZERO)
		for i in range(1, 8):
			r = r.expand(k.screen_of(o.global_transform * box.get_endpoint(i)))
		r = r.grow(4 * dp)
		for f in [0.0, 0.08, 0.16, 0.25]:
			if r.has_point(sa.lerp(sb, f)):
				return true
	return false


## 348.7b r3: das Dreieck am Boden liegt im Bild auf einer Figur, die näher an der Kamera steht (Bertram im Seitenschritt vor der
## Heldin); die Überlage malt über alles, darum dann gar nicht
func _hidden_by_front(fig, pts: PackedVector2Array, welt := []) -> bool:
	var k = kampfort
	var cp: Vector3 = k.cam.global_position
	var d: float = cp.distance_to(fig.position)
	for id in k.figures:
		var o = k.figures[id]
		if o == fig or not o.visible or o.down or cp.distance_to(o.position) >= d:
			continue
		# 438 (Prüfer Film r2: Ansgars Dreieck 11 s fort, Bertrams ab 43,2): der Kasten um den Kaufkörper (1,8 m hoch) deckte im Bild
		# weit mehr als der Körper; jetzt der Blick von der Kamera zu jeder Ecke gegen die Kapseln um die Knochen (ein Wolf vor dem
		# Dreieck verdeckt es auch nur, wo sein Körper ist)
		var kap: Array = o.kapseln() if not welt.is_empty() else []
		if not kap.is_empty():
			for q in welt:
				for c in kap:
					var s: PackedVector3Array = Geometry3D.get_closest_points_between_segments(cp, q, c[0], c[1])
					if s[0].distance_to(s[1]) < float(c[2]) + 0.02:
						return true
			continue
		var box: AABB = o.footprint()
		var r := Rect2(k.screen_of(o.global_transform * box.get_endpoint(0)), Vector2.ZERO)
		for i in range(1, 8):
			r = r.expand(k.screen_of(o.global_transform * box.get_endpoint(i)))
		for p in pts:
			if r.has_point(p):
				return true
	return false


## Brust des Ziels, zum Wirkenden hin (Ende der Bahn)
## 601.1 (Chef 15.11., 11:02: Pfeil in der Fußspitze, Zucken oben): mit [von] (Start des Geschosses) die Stelle am Rumpf, die dem
## Schützen zugewandt ist (Figur.treffpunkt_fern), dort zuckt der Getroffene; _aim_genau sagt, ob es sie gab. Ohne Gerüst geschätzt
## wie bisher (Höhe des Namensbalkens × 0,55, vor dem Umriss)
var _aim_genau := false
func _aim_point(on, dir: Vector3, von := Vector3.INF) -> Vector3:
	_aim_genau = false
	if von != Vector3.INF and on.has_method("treffpunkt_fern"):
		var p: Vector3 = on.treffpunkt_fern(von)
		if p != Vector3.INF:
			_aim_genau = true
			return p
	# (7) Teil A (Chef 15.12., 09:46: „der Pfeil geht in den Boden und definitiv nicht in die Fledermaus“): beim Flieger der
	# Rumpf, wo er wirklich fliegt (auch für Blut), von der Seite des Angreifers; die geschätzte Brusthöhe lag unter ihm
	if von == Vector3.INF and kampfort.has_method("fliegt") and kampfort.fliegt(on) and on.has_method("treffpunkt_fern"):
		var q: Vector3 = on.treffpunkt_fern(on.position - dir * 3.0 + Vector3.UP * (on.head().y - on.position.y))
		if q != Vector3.INF:
			return q
	var hub: float = float(on.flughub_welt()) if on.has_method("flughub_welt") else 0.0
	return on.position + Vector3.UP * ((on.head().y - on.position.y) * 0.55 + hub) - dir * _girth(on)


## 1222: der gekaufte Rauch aus R7 (Stylized VFX v2.0, smoke_poof; LISTE-EFFEKTE Krogg „R7“, 1036 im Film „Geblendet“), nur im Bau
## (Lizenz: nie ins Repo); er platzt an Kroggs Kopf und läuft aus. Fehlt das Paket (am Rechner, in den Tests), malt zauber.gd die
## eigene Wolke. true, wenn der gekaufte Rauch steht

func _rauch_r7(on, at: Vector3) -> bool:
	if OS.get_environment("RAUCH_EIGEN") != "":     # Vergleich im Film: eigene Wolke auch mit Paket
		return false
	for pfad in TrefferFx.pfade(TrefferFx.fuer_zauber("BOMB_SMOKE")):     # 623.2: werte.json fx (rauch)
		if not ResourceLoader.exists(pfad):
			continue
		var sz = load(pfad)
		if not sz is PackedScene:
			continue
		# Lauf 470: ein smoke_poof verpufft in gut einer Sekunde, der Rauch muss aber an Kroggs Augen hängen, bis sein Schlag ins Leere
		# geht: das Bündel platzt vor den Füßen, dann quillt alle RAUCH_TAKT s ein neuer Ballen vor dem Kopf, bis SMOKE_MS um ist
		_rauch_ballen(sz, on, at, 1.0)
		var n := int((Zauber.SMOKE_MS - Zauber.SMOKE_FLUG_MS) / (RAUCH_TAKT * 1000.0))
		for i in range(1, n + 1):
			get_tree().create_timer(RAUCH_TAKT * i).timeout.connect(func():
				if is_instance_valid(on) and not on.down:
					var dir: Vector3 = (kampfort.cam.global_position - on.global_position) * Vector3(1, 0, 1)
					dir = dir.normalized() if dir.length() > 0.01 else Vector3.ZERO
					var kopf: Vector3 = on.position + Vector3.UP * (on.head().y - on.position.y) * 0.82 + dir * _girth(on) * 0.4
					_rauch_ballen(sz, on, kopf + Vector3((randf() - 0.5) * 0.25, 0.0, (randf() - 0.5) * 0.25), 0.75))
		print("1222 Rauch R7: %s, %d Ballen vor dem Kopf" % [pfad, n])
		return true
	print("1222 Rauch R7: nicht da, eigene Wolke")
	return false


## 1222: Takt der Rauchballen vor Kroggs Kopf (s); ein smoke_poof läuft gut 1 s
const RAUCH_TAKT := 0.4

func _rauch_ballen(sz: PackedScene, on, at: Vector3, groesse: float) -> void:
	var fx: Node = sz.instantiate()
	# nur der Rauch: der weiße Bodenring und die Sternchen des Pakets sind zu bunt für unseren Kampfort (düster), das Aufblitzen nur beim
	# Platzen vor den Füßen
	for weg in ["Ring", "Stars"] + ([] if groesse >= 1.0 else ["Flash"]):
		var n := fx.get_node_or_null(weg)
		if n != null:
			fx.remove_child(n)
			n.free()
	kampfort.add_child(fx)
	if fx is Node3D:
		(fx as Node3D).global_position = at
		(fx as Node3D).scale = Vector3.ONE * clampf((on.head().y - on.position.y) / 1.8, 0.7, 2.0) * groesse
	if fx.has_method("play"):
		fx.call("play")
	var w: WeakRef = weakref(fx)     # das Paket gibt seine Effekte selbst frei (auto_free); sonst nach 3 s
	get_tree().create_timer(3.0).timeout.connect(func(): if w.get_ref() != null: w.get_ref().queue_free())


## Die erste der Figuren figs, durch deren Umriss (eine Handbreit darum) die Strecke a → b läuft; sonst null
func _line_blocker(a: Vector3, b: Vector3, figs: Array):
	for o in figs:
		var inv: Transform3D = o.global_transform.affine_inverse()
		var box: AABB = o.footprint().grow(0.05)
		for i in range(1, LANE_STEPS):
			if box.has_point(inv * a.lerp(b, float(i) / LANE_STEPS)):
				return o
	return null


## Wie BattleFxLayer im alten MARS, u = Höhe des Getroffenen / 40, bei kritisch 1,35-fach. 348.7a (Chef 27.10., 09:38): im Raum
## gemalt als Tafeln (tafel.gd), Figuren davor verdecken. 348.7b (Chef 27.10., 19:36 „D“): gerade von Hand oder Stabspitze
## (Figur.cast_point, beim Loslassen festgehalten) zur Brust des Getroffenen, über alles hinweg, was dazwischen steht
func _draw_spells() -> void:
	var k = kampfort
	if spells.is_empty() and tafel == null and not _zustaende_da():
		return
	var t0 := Time.get_ticks_usec()
	if tafel == null:
		tafel = Tafel.new(k, k.cam)
	tafel.begin(overlay.get_viewport_rect().size)
	zauber.ci = tafel
	Zauber.cam = k.cam
	var still := []
	for sp in spells:
		var dur := Zauber.duration(sp.kind)
		var p: float = (k.clock_ms - float(sp.t0)) / dur
		if p >= 1.0 or not k.figures.has(sp.on):
			continue
		still.append(sp)
		if p < 0.0:
			continue
		var on = k.figures[sp.on]
		var by = k.figures.get(sp.by, on)
		var to := _foot(on)
		var tall := _tall(on)
		var flying: bool = by != on and sp.kind in ["ARROW", "FIRE_BOLT", "MISSILES", "FIREBALL", "RAYS", "BURNING_HANDS", "WEB", "BOMB_FIRE", "BOMB_HOLY", "BOMB_SMOKE"]
		var dir: Vector3 = (on.position - by.position) * Vector3(1, 0, 1)
		dir = dir.normalized() if dir.length() > 0.01 else Vector3.ZERO
		var h_by: float = by.head().y - by.position.y
		if not sp.has("from"):
			var hand = by.zauber_start(sp.kind) if flying else null
			sp["from"] = hand if hand != null else by.position + Vector3.UP * h_by * (START_UP if flying else 0.55) + dir * (_girth(by) + 0.1 if flying else 0.0)
		var a3: Vector3 = sp["from"]
		var b3: Vector3 = _aim_point(on, dir, a3 if flying else Vector3.INF)
		var am_abwehr: bool = sp.missed and is_instance_valid(sp.get("abwehr"))     # Quakenbrück (10): schlägt am Schild ein
		if am_abwehr:
			b3 = _abwehr_punkt(sp["abwehr"], a3)
		Zauber.ziel_genau = _aim_genau and not sp.missed
		if sp.kind == "BOMB_SMOKE":     # 1222: das Bündel landet vor den Füßen (zauber.gd), der gekaufte Rauch steht davor
			if not sp.has("r7") and p >= Zauber.SMOKE_FLUG_MS / Zauber.SMOKE_MS:
				sp["r7"] = _rauch_r7(on, on.position - dir * _girth(on))
			Zauber.nur_flug = sp.get("r7", false)
		var u := tall / 40.0 * (1.35 if sp.crit else 1.0)
		Zauber.d_to = _depth(b3)
		# 348.7a Prüfer 1b (Funkenpfeil, Glutkugel, Gleißstrahl brannten hinter Kopf und Brust des Wolfs): der Einschlag liegt
		# vor der Figur, in der Tiefe ihres der Kamera nächsten Umrisspunkts
		Zauber.d_hit = _front_depth(on)
		Zauber.m_px = (on.head().y - on.position.y) / maxf(tall, 1.0)
		# Prüfer Runde 4d: der Fehlschuss lag auf dem Wolf vor dem Ziel („Treffer am falschen Wolf“); der freieste Fleck, im Raum
		# gewählt (348.7a Prüfer 1b: am Schirm lag der Gleißstrahl im Busch hinten)
		Zauber.miss_at = Vector2.INF
		if am_abwehr:
			Zauber.d_hit = _depth(b3)
		elif sp.missed and (flying or sp.kind == "SACRED_FLAME"):     # der Gleißstrahl fällt neben dem Ziel (leckte am Nachbarn)
			if not sp.has("miss"):
				sp["miss"] = _miss_point(by, on, flying)
			Zauber.miss_at = k.screen_of(sp["miss"])
			Zauber.d_miss = _depth(sp["miss"])
		var from: Vector2 = k.screen_of(a3)
		Zauber.d_from = _depth(a3)
		Zauber.bahn.clear()
		zauber.draw(sp.kind, int(sp.seed), p, from, k.screen_of(b3), u, to.y, sp.missed and not am_abwehr)
		if Zauber.pruef and flying:
			_bahn_pruef(sp, by, on, p)
	spells = still
	Zauber.nur_flug = false
	_draw_zustaende()
	tafel.end()
	if tafel.verts > 0:
		tafel_ecken = tafel.verts
		tafel_us = Time.get_ticks_usec() - t0


## 1036: trägt eine Figur einen Zustand, eine positive Wirkung oder flackert einer auf (sonst braucht es keine Tafel)
func _zustaende_da() -> bool:
	return not flares.is_empty() or not (kampfort.shown.get("status", {}) as Dictionary).is_empty() or not (kampfort.shown.get("gute", {}) as Dictionary).is_empty() or not _paket_fx.is_empty()


## 1036 (Chef 12.11., 20:52, Film 18:22): diese Zustände zeigt der gekaufte Effekt (Status Effects VFX und Stylized VFX, REEBOO;
## nur im Bau unter addons/reeboo_vfx, Lizenz: nie ins Repo); fehlt das Paket, malt zustandsbild.gd wie bisher. Brennend „gefällt
## mir gut“, Vergiftet, Blutend (die Lache bringt der Effekt mit), Betäubt („besser als diese Vögelchen“, also nicht stun_stars),
## Verlangsamt; Geschwächt, Geblendet, Betrunken bleiben eigen (neue Vorlage)
## 623.2: die Pfade stehen in werte.json fx (zustand → effekte)
## laufende Effekte aus dem Paket: "<id>|<Zustand>" -> Knoten an der Figur
var _paket_fx := {}
static var _paket_szene := {}


## 1036: die Szene des Pakets zum Zustand st, oder null ohne Paket (einmal geladen)
static func zustand_szene(st: String):
	var pfad := TrefferFx.pfad(TrefferFx.fuer_zustand(st))
	if pfad == "":
		return null
	if not _paket_szene.has(st):
		var r = load(pfad) if ResourceLoader.exists(pfad) else null
		_paket_szene[st] = r if r is PackedScene else null
	return _paket_szene[st]


## true, wenn ein eigener 3D-Wirkungseffekt (WirkungsVfx) oder eine eingetragene Paket-Szene für [st] da ist
static func zustand_aktiv(st: String) -> bool:
	return WirkungsVfx.hat(st) or zustand_szene(st) != null


## hängt den Effekt (WirkungsVfx, oder eine explizit injizierte Paket-Szene wie in koerper_kasten_334.gd) an die Figur,
## solange der Zustand hält; true, wenn dieser Pfad den Zustand zeigt (dann malt zustandsbild.gd ihn nicht).
func _paket_an(id: String, st: String, fig, aktiv: Dictionary) -> bool:
	var has_custom_sz: bool = _paket_szene.has(st) and _paket_szene[st] is PackedScene
	var has_own: bool = WirkungsVfx.hat(st)
	var sz: Variant = _paket_szene[st] if has_custom_sz else (null if has_own else zustand_szene(st))
	if not has_own and sz == null:
		return false
	var key := id + "|" + st
	if st == "BLEED" and kampfort.blood_level() <= 0:
		return true
	aktiv[key] = true
	if _paket_fx.has(key) and is_instance_valid(_paket_fx[key]):
		return true
	var kw: Dictionary = WirkungsVfx.kasten_werte()
	var ref_h: float = float(kw["referenz_hoehe_m"])
	var min_sc: float = float(kw["min_skale"])
	var max_sc: float = float(kw["max_skale"])
	var xz_f: float = float(kw["groesse_xz_faktor"])
	if has_custom_sz or not has_own:
		var fx: Node = (sz as PackedScene).instantiate()
		var fx_name: String = TrefferFx.fuer_zustand(st)
		var fx_e: Dictionary = TrefferFx.eintrag(fx_name)
		TrefferFx.daempfe(fx_name, fx, fx_e)
		if "loop" in fx:
			fx.set("loop", true)
		fig.add_child(fx)
		if fx is Node3D:
			(fx as Node3D).position = Vector3.ZERO
			if fig.fighter != null and fig.fighter.monster != null:
				var box: AABB = _koerper_kasten(fig)
				var gr: float = maxf(box.size.y, maxf(box.size.x, box.size.z) * xz_f)
				(fx as Node3D).scale = Vector3.ONE * clampf(gr / ref_h, min_sc, max_sc)
		_paket_fx[key] = fx
		return true
	var box_w: AABB = _koerper_kasten(fig)
	var b_h: float = box_w.size.y
	var b_r: float = maxf(box_w.size.x * float(kw["radius_x_faktor"]), box_w.size.z * float(kw["radius_z_faktor"]))
	var b_len: float = maxf(box_w.size.z, box_w.size.x * float(kw["laenge_x_faktor"]))
	var c_z: float = box_w.get_center().z
	var is_quad: bool = fig.fighter != null and Figur.vier(fig.fighter)
	var cam: Camera3D = kampfort.get_viewport().get_camera_3d() if kampfort != null else null
	var allg: Dictionary = WirkungsVfx.allgemein()
	var cam_d: float = cam.global_position.distance_to(fig.global_position) if cam != null else float((allg["entfernung"] as Dictionary)["standard_m"])
	var seed_step: int = int(allg["seed_step"])
	var vfx := WirkungsVfx.new()
	fig.add_child(vfx)
	vfx.position = Vector3.ZERO
	vfx.setup(st, b_h, b_r, b_len, is_quad, absi(hash(key)) + seed_step, c_z, cam_d, fig, cam, kampfort.blood_level())
	_paket_fx[key] = vfx
	return true


## Effekte, deren Zustand vorbei ist (oder deren Figur fiel), blenden weich aus und geben sich selbst frei
func _paket_aus(aktiv: Dictionary) -> void:
	var fallback_s: float = float(WirkungsVfx.allgemein()["paket_aus_s"])
	for key in _paket_fx.keys():
		if aktiv.has(key):
			continue
		var fx = _paket_fx[key]
		_paket_fx.erase(key)
		if not is_instance_valid(fx):
			continue
		if fx.has_method("stop_soft"):
			fx.call("stop_soft")
			continue
		if fx.has_method("stop"):
			fx.call("stop")
		get_tree().create_timer(fallback_s).timeout.connect(func(): if is_instance_valid(fx): fx.queue_free())


## 1036 (Chef 12.11., 14:48: „da sieht man kein Brennen. Das hatten wir alles schon unter Kotlin“): die Zustände an jeder
## Figur, solange sie halten (alt BattleScreen drawStatus, je Figur im eigenen Takt), die Blutlache am Platz, das Aufflackern
## beim Schaden je Runde; dazu positive Wirkungen (Steinhaut, Berserkertrank, Bannschild/Arkanhaut) aus shown.gute
func _draw_zustaende() -> void:
	var k = kampfort
	zustandsbild.ci = tafel
	_flare_merken()
	var st_of: Dictionary = k.shown.get("status", {})
	var gute_of: Dictionary = k.shown.get("gute", {})
	var blood: int = k.blood_level()
	var t: float = k.clock_ms / 1000.0
	var aktiv := {}     # laufende 3D-Effekte, die bleiben
	var zahl_je_fig: Dictionary = {}
	for id in st_of:
		if not k.figures.has(id) or (st_of[id] as Dictionary).is_empty():
			continue
		var fig = k.figures[id]
		if not fig.visible or fig.down or k.shown.hp.get(id, fig.fighter.hp) <= 0:
			continue
		var paket := {}
		for st in st_of[id]:
			if _paket_an(String(id), String(st), fig, aktiv):
				paket[st] = true
				zahl_je_fig[String(id)] = int(zahl_je_fig.get(String(id), 0)) + 1
		if paket.size() == (st_of[id] as Dictionary).size():
			continue
		var body := _koerper(fig)
		# nicht im Gleichtakt (alt: Held 0,7 s versetzt)
		var ts: float = t + (0.7 if fig.fighter.side == "PARTY" else 0.0) + float(absi(hash(String(id))) % 97) * 0.031
		if (st_of[id] as Dictionary).has("BLEED") and not paket.has("BLEED") and blood > 0:
			var heim: Vector2 = k.screen_of(fig.home)
			tafel.depth = _depth(fig.home)
			zustandsbild.pool(ts, heim.x, heim.y, body.u, blood)
		tafel.depth = _front_depth(fig)
		for st in st_of[id]:
			if not paket.has(st):
				zustandsbild.draw_status(String(st), ts, body, body.u, blood)
	for id in gute_of:
		if not k.figures.has(id):
			continue
		var fig_g: Variant = k.figures[id]
		if not fig_g.visible or fig_g.down or k.shown.hp.get(id, fig_g.fighter.hp) <= 0:
			continue
		var glist: Array = gute_of[id] as Array
		for gst: Variant in glist:
			if _paket_an(String(id), String(gst), fig_g, aktiv):
				zahl_je_fig[String(id)] = int(zahl_je_fig.get(String(id), 0)) + 1
	for key_v: Variant in aktiv.keys():
		var key_s: String = String(key_v)
		var fx_n: Variant = _paket_fx.get(key_s, null)
		if fx_n != null and is_instance_valid(fx_n) and fx_n.has_method("set_dim"):
			var fid: String = key_s.get_slice("|", 0)
			fx_n.call("set_dim", WirkungsVfx.dim_fuer_anzahl(int(zahl_je_fig.get(fid, 1))))
	_paket_aus(aktiv)
	var still := []
	for fl in flares:
		var p: float = (k.clock_ms - float(fl.t0)) / Zustandsbild.FLARE_MS
		if p >= 1.0 or not k.figures.has(fl.on):
			continue
		still.append(fl)
		if p < 0.0:
			continue
		var fig = k.figures[fl.on]
		tafel.depth = _front_depth(fig)
		zustandsbild.flare(String(fl.st), int(fl.seed), p, _koerper(fig).chest, _tall(fig) / 40.0)
	flares = still


## 1036: Schaden eines Zustands zu Beginn des Zugs (mars.gd _tick: ohne Täter, Zeile nach ST_HURTS) flackert einmal auf, aber nur
## ohne eigenen Effekt (WirkungsVfx.hat): sonst lagen die alten Giftringe über dem neuen Rauch (Chef 29.12., Testbuild 335)
var _flare_seen = null
func _flare_merken() -> void:
	var k = kampfort
	var e = k.shown
	if is_same(e, _flare_seen):
		return
	_flare_seen = e
	if not (e is Dictionary) or e.get("actor") != null or e.get("target") == null or int(e.get("damage", 0)) <= 0:
		return
	var f = k.mars.find(e.target)
	if f == null:
		return
	var sid := String(e.get("status_id", ""))
	if sid != "" and String(e.get("status_art", "")) == "tick" and Mars.ST_HURTS.has(sid):
		if WirkungsVfx.hat(sid):
			return
		spell_seed += 1
		flares.append({"on": String(e.target), "st": sid, "seed": spell_seed * 7919, "t0": k.clock_ms})
		return
	var txt := String(e.get("text", ""))
	for st in Mars.ST_HURTS:
		if txt.begins_with(String(Mars.ST_HURTS[st][lang]).format([f.name(lang)])):
			if WirkungsVfx.hat(st):
				return
			spell_seed += 1
			flares.append({"on": String(e.target), "st": st, "seed": spell_seed * 7919, "t0": k.clock_ms})
			return


## 1036 (alt BodyFit): wo der Körper einer Figur am Schirm liegt: Umriss ihrer Netze (ohne Bodenschatten) als Rechteck, Mitte
## und halbe Breite des Rumpfs, Brust, Boden, Kopf (Knochen, sonst oben in der Mitte), u wie alt (Held: Brusthöhe / 70,
## Gegner: Breite / 90)
var _zk_box := {}
var _zk_kopf := {}
func _koerper(fig) -> Dictionary:
	var k = kampfort
	var id := String(fig.fighter.id)
	if not _zk_box.has(id):
		_zk_box[id] = _koerper_kasten(fig)
	var box: AABB = _zk_box[id]
	var foot := _foot(fig)
	var r := Rect2(k.screen_of(fig.global_transform * box.get_endpoint(0)), Vector2.ZERO)
	for i in range(1, 8):
		r = r.expand(k.screen_of(fig.global_transform * box.get_endpoint(i)))
	if r.size.y < 4 * dp:     # ohne Netze: die Höhe der Figur
		r = Rect2(foot.x - _tall(fig) * 0.2, foot.y - _tall(fig), _tall(fig) * 0.4, _tall(fig))
	var vier: bool = Figur.vier(fig.fighter)
	var unten := minf(foot.y, r.end.y)
	var chest := Vector2(0, lerpf(unten, r.position.y, 0.55))
	var cx: float = r.get_center().x if vier else foot.x
	var half: float = r.size.x * 0.5 * 0.85 if vier else minf(r.size.x * 0.5, (unten - r.position.y) * 0.17)
	chest.x = cx
	var h := maxf(foot.y - chest.y, 4 * dp)
	var u: float = maxf(r.size.x / 90.0 if vier else h / 70.0, 0.5 * dp)
	var head := Vector2(cx, chest.y - h * 0.8 + h * 0.12)
	var kopf = _kopf_punkt(fig)
	if kopf != null:
		head = kopf
	return {"rect": r, "cx": cx, "half": half, "chest": chest, "ground": foot.y, "head": head, "u": u}


## Kasten einer Figur in ihrem eigenen Raum (einmal je Figur, in Ruhe): über die Knochenkapseln (fig.koerper()), damit geskinnte
## Kauftiere (Bind-AABB in cm) und Bosse (T-Pose/Axt) echte Meter liefern; ohne Gerüst Rückfall auf die Netze ohne Bodenschatten
func _koerper_kasten(fig) -> AABB:
	var inv: Transform3D = fig.global_transform.affine_inverse()
	var box := AABB()
	var first := true
	if fig.has_method("koerper"):
		var koerper_caps: Array = fig.koerper()
		for c_v: Variant in koerper_caps:
			var c: Array = c_v as Array
			if c.size() < 3:
				continue
			var a: Vector3 = inv * (c[0] as Vector3)
			var b: Vector3 = inv * (c[1] as Vector3)
			var r: float = float(c[2])
			var rv := Vector3(r, r, r)
			var cb: AABB = AABB(a - rv, rv * 2.0).merge(AABB(b - rv, rv * 2.0))
			box = cb if first else box.merge(cb)
			first = false
		if not first:
			var kw: Dictionary = WirkungsVfx.kasten_werte()
			var y0: float = maxf(box.position.y, float(kw.get("min_y", 0.0)))
			var min_h: float = float(kw.get("min_hoehe", 0.05))
			return AABB(Vector3(box.position.x, y0, box.position.z), Vector3(box.size.x, maxf(box.end.y - y0, min_h), box.size.z))
	for m in fig.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.name == "Bodenschatten" or mi.has_meta("pfotenschatten") or mi.mesh == null or not mi.visible:
			continue
		var b: AABB = (inv * mi.global_transform) * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


## Kopf am Schirm aus dem Kopfknochen (Kaufheld „Head“, Tiere „kopf“), eine Handbreit darüber (Augen); null ohne Knochen
func _kopf_punkt(fig):
	var id := String(fig.fighter.id)
	if not _zk_kopf.has(id):
		var sk: Skeleton3D = null
		for n in fig.find_children("*", "Skeleton3D", true, false):
			sk = n as Skeleton3D
			break
		var bi := -1
		if sk != null:
			for nm in ["Head", "head", "kopf", "Kopf", "neck_01", "hals"]:
				bi = sk.find_bone(nm)
				if bi >= 0:
					break
		_zk_kopf[id] = [sk, bi]
	var e: Array = _zk_kopf[id]
	if e[0] == null or not is_instance_valid(e[0]) or int(e[1]) < 0:
		return null
	var sk: Skeleton3D = e[0]
	return kampfort.screen_of(sk.global_transform * sk.get_bone_global_pose(int(e[1])).origin + Vector3.UP * 0.08)


var _umriss := {}

## 348.7a Runde 3 (Prüfer r2: Strahl durch Wolf 3 und hinter Bertrams Kopf, Geschoss daneben durch Wolf 3 und 1): je Bild, wie viele
## Bahnpunkte im Umriss einer Figur stecken (im Raum, unter dem Kopf) und wie viele am Schirm hinter ihr liegen (verdeckt)
func _bahn_pruef(sp, by, on, p: float) -> void:
	var k = kampfort
	const C := 12
	var txt := ""
	for id in k.figures:
		var o = k.figures[id]
		if not o.visible or o.down:
			continue
		_cells(id)
		var inside := 0
		var hidden := 0
		var over := 0
		var box: AABB = o.footprint()
		for q in Zauber.bahn:
			var loc: Vector3 = o.global_transform.affine_inverse() * q
			if o != on and box.grow(-0.05).has_point(loc) and q.y < o.head().y:
				inside += 1
			var c := Vector2i(k.screen_of(q) / C)
			if _umriss[id].has(c) and _depth(q) > _umriss[id][c] + 0.15:
				hidden += 1
			elif _umriss[id].has(c) and o != on:
				over += 1
		if inside > 0 or hidden > 0 or over > 0:
			txt += " %s%s: in %d, verdeckt %d, davor %d;" % [id, " (Ziel)" if o == on else (" (wirkt)" if o == by else ""), inside, hidden, over]
	print("Bahn %s %.2f %d Punkte:%s" % [sp.kind, p, Zauber.bahn.size(), txt if txt != "" else " frei"])


## Probe: Zellen (12 px) am Schirm mit der nächsten Tiefe der Figur, aus den Netzen in Ruhelage
func _cells(id: String) -> void:
	if _umriss.has(id):
		return
	var k = kampfort
	var cells := {}
	for mi in k.figures[id].find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		if m == null:
			continue
		for si in m.get_surface_count():
			var vs: PackedVector3Array = m.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			for i in range(0, vs.size(), 3):
				var w: Vector3 = (mi as MeshInstance3D).global_transform * vs[i]
				var c := Vector2i(k.screen_of(w) / 12)
				cells[c] = minf(cells.get(c, INF), _depth(w))
	_umriss[id] = cells


## 348.7a: Start der Geschosse in Anteilen der Höhe des Wirkenden (Brust bis Schulter)
const START_UP := 0.5     # Runde 5 (Prüfer r4: Start wirkt aus Bertrams Kopf): an der Hand statt vor der Brust


## Tiefe (m vor der Kamera) des der Kamera nächsten Punkts im Umriss der Figur, eine Handbreit davor
func _front_depth(fig) -> float:
	var box: AABB = fig.footprint()
	var best := INF
	for i in 8:
		best = minf(best, _depth(fig.global_transform * box.get_endpoint(i)))
	return maxf(best - 0.1, 0.3)


## 348.7a Prüfer 1b: Fehlschuss am Boden im Raum, neben dem Ziel und etwas davor (Geschosse) oder seitlich (Gleißstrahl), wo
## am meisten Platz zu jeder Figur ist; nicht hinter dem Ziel (dort Busch und Bäume) und im Bild
func _miss_point(by, on, flying: bool) -> Vector3:
	var k = kampfort
	var a: Vector3 = by.position * Vector3(1, 0, 1)
	var b: Vector3 = on.position * Vector3(1, 0, 1)
	var dir := (b - a).normalized() if a.distance_to(b) > 0.01 else Vector3.FORWARD
	var side := Vector3(-dir.z, 0, dir.x)
	var d_on := _depth(b)
	var vs: Vector2 = overlay.get_viewport_rect().size
	var best := b + side
	var best_score := -INF
	var rects := _lane_obs(by, null)     # Runde 5 (Prüfer r4: Feuerpfeil daneben schlug über dem Hinterteil von Wolf 2 ein)
	for back in ([0.4, 0.8, 1.2] if flying else [0.0, 0.3]):
		for lat in [-0.7, 0.7, -1.0, 1.0, -1.4, 1.4]:
			var q: Vector3 = b - dir * back + side * lat
			var sq: Vector2 = k.screen_of(q)
			if sq.x < vs.x * 0.08 or sq.x > vs.x * 0.92:
				continue
			var clear := INF
			for id in k.figures:
				var o = k.figures[id]
				if o.visible and not o.down:
					clear = minf(clear, o.clearance(q))
			var score: float = minf(clear, 0.8) - maxf(_depth(q) - d_on, 0.0) - absf(lat) * 0.1
			for ob in rects:     # am Schirm im Umriss einer Figur: verdeckt oder „auf“ ihr
				# Runde 6 (Prüfer r5: Feuerpfeil daneben deckt 20 px des Hinterteils von Wolf 3): mit dem Funkenkreis des Einschlags
				if ob.rect.grow(24 * dp).has_point(sq):
					score -= 1.0
			if score > best_score:
				best_score = score
				best = q
	return best


## Wie weit eine Figur um ihre Mitte reicht (m): Wölfe sind lang und stehen mit der Brust zur Gruppe
func _girth(fig) -> float:
	var beast: bool = Figur.vier(fig.fighter)
	return (0.4 if beast else 0.25) * (kampfort.foe_scale(fig.fighter) if fig.fighter.monster != null else 1.0)


## Meter vor der Kamera
func _depth(q: Vector3) -> float:
	return -(kampfort.cam.global_transform.affine_inverse() * q).z


## Je stehende Figur: Umkehrung ihrer Lage, Kasten (_lane_box), Umriss am Schirm (Rechteck um den Kasten, etwas eingezogen, der
## Kasten reicht über Schnauze und Rute), Tiefe, ob sie wirkt oder getroffen wird
func _lane_obs(by, on, missed := false) -> Array:
	var k = kampfort
	var obs := []
	for id in k.figures:
		var o = k.figures[id]
		if not o.visible or o.down:
			continue
		var box: AABB = o.footprint()
		var r := Rect2(k.screen_of(o.global_transform * box.get_endpoint(0)), Vector2.ZERO)
		for i in range(1, 8):
			r = r.expand(k.screen_of(o.global_transform * box.get_endpoint(i)))
		# Runde 5 (Prüfer r4: Pfeil daneben über der Brust von Wolf 1): beim Fehlschuss ist das Ziel ein Hindernis wie jede Figur
		obs.append({"inv": o.global_transform.affine_inverse(), "box": _lane_box(o), "by": o == by, "on": o == on and not missed,
			"rect": r.grow_individual(-r.size.x * 0.1, -r.size.y * 0.05, -r.size.x * 0.1, 0.0), "depth": _depth(o.position)})
	return obs


## Kasten einer Figur, dem die Bahn fernbleibt: LANE_GAP ringsum, über Gegnern bis über den Lebensbalken (Prüfer r3: vier
## Zauber liefen durch den Balken von Wolf 3, der am Schirm über allem liegt)
func _lane_box(o) -> AABB:
	var box: AABB = o.footprint().grow(LANE_GAP)
	if o.fighter.side == "FOES":
		box.size.y += BAR_M
	return box


const LANE_STEPS := 24
## Abstand (m), den die Bahn zu jeder Figur hält, die sie nicht wirkt oder trifft (Linie frei, 348.7b)
const LANE_GAP := 0.15
## Runde 4: Höhe des Lebensbalkens über dem Kopf eines Gegners (m, mit Rand), den der Fehlschuss meidet
const BAR_M := 0.35


## 249 (BattleBlood.kt drawBloodSpray): Tropfen von der Brust des Getroffenen, weg vom Schlagenden und etwas aufwärts, die zu
## Boden fallen; mehr bei kritisch und je schwerer verwundet. Maß wie alt: dort steht ein Wolf rund 40 Einheiten hoch.
func _draw_blood() -> void:
	if bleeding.is_empty():
		return
	var k = kampfort
	var level: int = k.blood_level()
	var p: float = (k.clock_ms - bleeding.t0) / (1300.0 if level >= 2 else 750.0)
	if level <= 0 or p >= 1.0 or not k.figures.has(bleeding.on):
		if p >= 1.0:
			bleeding = {}
		return
	if bool(bleeding.get("ohne_bild", false)):     # 438a: der Biss zeigt sein Blut als Effekt am Körper (kampfort._fx_biss)
		return
	var on = k.figures[bleeding.on]
	var to := _foot(on)
	var from := _foot(k.figures[bleeding.by]) if k.figures.has(bleeding.by) else to
	var tall := _tall(on)
	var dx := to.x - from.x
	var dy := (to.y - from.y) * 0.5 - 0.3 * to.distance_to(from)
	var base := -25.0 if dx == 0.0 and dy == 0.0 else rad_to_deg(atan2(dy, dx))
	var unit := tall / 40.0
	var origin := Vector2(to.x, to.y - tall * 0.55)
	if bleeding.get("ort", Vector3.INF) != Vector3.INF:
		origin = k.screen_of(bleeding["ort"])
	var ground := to.y
	var cols: Array = GORE[bleeding.gore]
	var rnd := RandomNumberGenerator.new()
	rnd.seed = int(bleeding.seed) * 31
	var count := maxi(int(((15 if level >= 2 else 6) + ((8 if level >= 2 else 3) if bleeding.crit else 0)) * (0.55 + 1.1 * bleeding.hurt)), 2)
	var flight := 0.55 if level >= 2 else 1.0
	for i in count:
		var ang := deg_to_rad(base + rnd.randf_range(-70.0, 55.0))
		var speed := unit * ((rnd.randf() * 70.0 + 40.0) if level >= 2 else (rnd.randf() * 45.0 + 25.0))
		var size := unit * ((rnd.randf() * 2.2 + 1.6) if level >= 2 else (rnd.randf() * 1.4 + 1.1))
		var delay := rnd.randf() * 0.12
		var light := rnd.randi_range(0, 2) == 0
		var t := clampf((p - delay) / flight, 0.0, 1.0)
		if t <= 0.0:
			continue
		var x := origin.x + cos(ang) * speed * t
		var y := origin.y + sin(ang) * speed * t + 160.0 * unit * t * t
		var landed := y >= ground
		if landed:
			y = ground
		var fade := (1.0 - clampf((p - 0.55) / 0.45, 0.0, 1.0)) if level >= 2 else (1.0 - clampf((t - 0.6) / 0.4, 0.0, 1.0))
		if fade <= 0.0:
			continue
		var c: Color = cols[1] if light else cols[0]
		if landed and level >= 2:
			# ein kleiner Fleck am Boden, flach in der Schräge
			var r := Rect2(x - size * 1.6, y - size * 0.4, size * 3.2, size * 0.9)
			overlay.draw_set_transform(r.get_center(), 0.0, Vector2(1.0, r.size.y / r.size.x))
			overlay.draw_circle(Vector2.ZERO, r.size.x / 2.0, Color(c, 0.85 * fade))
			overlay.draw_set_transform(Vector2.ZERO)
		elif not landed:
			# ein runder Tropfen mit kurzer Spur dahinter
			overlay.draw_circle(Vector2(x, y), size * 0.55, Color(c, fade))
			overlay.draw_circle(Vector2(x - cos(ang) * size * 0.9, y - sin(ang) * size * 0.9 - 2.0 * unit * t), size * 0.35, Color(c, fade * 0.5))


var placed_status := []
var placed_status_of := []     # 563: wem die Zeile gehört (Messung tests/zustaende_563.gd)
var status_rects := []     # 536: [Rect2, "", Figur] je gezeichnete Zeile der Zeichen (Tippfläche, _status_tip)
## 563 (Chef 04.11., 17:02: „die Statuseffekte sind ja gruselig“); 563 A (Chef 08.11., 13:09: „563 A mit hellerem Rot“) ist die
## Vorgabe, ZUSTAND563 (auch leer: wie vorher) bleibt für Vergleichsbilder
var zustand_563 := OS.get_environment("ZUSTAND563") if OS.has_environment("ZUSTAND563") else "A"
var balken_vor := {}    # 563: Leisten des letzten Bilds


## Whether status signs at [r] would lie on another figure, an intent sign or signs placed before.
func _status_clash(r: Rect2, own: String) -> bool:
	var k = kampfort
	for o in sign_rects + placed_status:
		if r.intersects(o.grow(2 * dp)):
			return true
	# 563: auch nie auf einer Lebensleiste
	if zustand_563 != "":
		for bid in balken_of:
			if r.intersects(Rect2(balken_of[bid], Vector2(44 * dp, 4 * dp)).grow(2 * dp)):
				return true
	for id in k.figures:
		var o = k.figures[id]
		if id == own or not o.visible or k.shown.hp.get(id, o.fighter.hp) <= 0:
			continue
		var of := _foot(o)
		var ot := _tall(o)
		var half: float = ot * (0.8 if Figur.vier(o.fighter) else 0.45)
		if r.intersects(Rect2(of.x - half, of.y - ot - 8 * dp, half * 2.0, ot + 12 * dp)):
			return true
	return false


## 563, Chef 26.12.: die Zeichen an [id] in der Arena: [Lage aus Wirkzeichen.lage, Gesamtbreite, Höhe]; leer ohne Wirkung, für
## Held und Gefährten und wenn gegner_zeichen aus ist
func _status_chips(id) -> Array:
	# Chef 26.12.: Held und Gefährte tragen ihre Wirkungen unten im Kasten; an den Gegnern steht als Übergang ein Zeichen, das
	# Wichtigste, der Rest als „+N“ (regeln/wirkanzeige.json gegner_zeichen: aus, sobald die Effekte an der Figur tragen)
	var f: Variant = kampfort.mars.find(id)
	if f == null or f.side != "FOES" or not Wirkzeichen.gegner_zeichen():
		return []
	var alle: Array = wirkungen(id)
	if alle.is_empty():
		return []
	var l: Array = Wirkzeichen.lage(self, alle, INF, 1)
	return [l, (l[1] as Vector2).x, (l[1] as Vector2).y]


## Chef 25.12. (Testbuild 333, Prüfpunkt 4: „keine Anzeige, wenn ein Effekt wirkt, wie Steinhaut oder Berserkerrank“): die wirkenden
## Kampftränke von [id] (mars.gd Fighter.trank): [[„Name Runden“, Kennung, Runden, Zeichen], …]. Name aus dem Gegenstandskatalog,
## Runden wie das Regelwerk sie zählt; gezeigt als gute Wirkung in BRIGHT („wirksame Boni“, DESIGN-STIL „Farben“)
const TRANK_SCHILD := "TRANK:"
func _traenke(id: Variant) -> Array:
	var k: Variant = kampfort
	var out: Array = []
	if not k.figures.has(id):
		return out
	var wirkt: Dictionary = k.mars.trank_stand(k.figures[id].fighter)     # eigener Stand: der Faden der Regeln ändert den echten
	if wirkt.is_empty():
		return out
	for ding: Variant in k.mars.items:
		var def: Dictionary = k.mars.items[ding]
		var regel: String = String(def.get("brs", ""))
		if wirkt.has(regel):
			out.append(["%s %d" % [String(def.get(["de", "en"][lang], regel)), int(wirkt[regel].runden)], TRANK_SCHILD + String(ding), int(wirkt[regel].runden),
				Wirkzeichen.trank_zeichen(regel)])
	return out


## Bello 26.12., 14:25: die guten Wirkungen aus Zaubern und Kampfhandlungen von [id], wie das Regelwerk sie führt (mars.gd Fighter):
## Bannschild und Arkanhaut bis Kampfende, Beistand mit seinen Runden, Schildwall bis zum eigenen nächsten Zug; als Wirkungen
## [Kennung, Restrunden, gut, Zeichen]
const SEGEN_SCHILD := "SEGEN:"
const SATT := "SATT"
func _segen(id: Variant) -> Array:
	var out: Array = []
	if not kampfort.figures.has(id):
		return out
	var f: Variant = kampfort.figures[id].fighter
	if f.bann_genutzt:
		out.append([SEGEN_SCHILD + "Z_BANN", Mars.LASTING, true, Wirkzeichen.segen_zeichen("Z_BANN")])
	if f.haut_genutzt:
		out.append([SEGEN_SCHILD + "Z_HAUT", Mars.LASTING, true, Wirkzeichen.segen_zeichen("Z_HAUT")])
	if f.beistand > 0:
		out.append([SEGEN_SCHILD + "Z_BEISTAND", int(f.beistand), true, Wirkzeichen.segen_zeichen("Z_BEISTAND")])
	if f.schildwall:
		out.append([SEGEN_SCHILD + "H_SCHILDWALL", Mars.LASTING, true, Wirkzeichen.segen_zeichen("H_SCHILDWALL")])
	if kampfort.mars.fed and f == kampfort.mars.lead():     # satt gilt nur für den Helden, den ganzen Kampf (mars.gd _fed)
		out.append([SEGEN_SCHILD + SATT, Mars.LASTING, true, Wirkzeichen.segen_zeichen(SATT)])
	return out


## 296.2: the statuses with the turns left, as in the old fight (StatusChips), under the feet of each who has any;
## lower still where an intent sign lies there.
## 563 (Vorschlag, aus): "A" im Stil der Ansage (schwarz, Rand und Schrift in der Farbe des Zustands), weicht auch den Lebensleisten
## aus; die Leisten weichen den Ansagen, die Ansagen den Leisten
func _draw_statuses(sr: Rect2) -> void:
	var k = kampfort
	var gap := 4 * dp
	placed_status.clear()
	placed_status_of.clear()
	status_rects.clear()
	if not dice_on:
		return
	var mit: Array = (k.shown.get("status", {}) as Dictionary).keys()
	for id: Variant in k.figures:     # auch wer keinen Zustand trägt, aber einen wirkenden Kampftrank
		if not mit.has(id) and not (k.mars.trank_stand(k.figures[id].fighter) as Dictionary).is_empty():
			mit.append(id)
	for id in mit:
		if not k.figures.has(id):
			continue
		var fig = k.figures[id]
		if not fig.visible or k.shown.hp.get(id, fig.fighter.hp) <= 0:
			continue
		var zs := _status_chips(id)
		if zs.is_empty():
			continue
		var width: float = zs[1]
		var h: float = zs[2]
		var foot := _foot(fig)
		var x := clampf(foot.x - width / 2, 4 * dp, sr.size.x - width - 4 * dp)
		var y := foot.y + 8 * dp + _tall(fig) * 0.12
		# Prüfer: unter dem grauen Wolf lagen sie auf dem schwarzen davor; dann seitlich am eigenen Rumpf, sonst über dem Kopf
		var half: float = _tall(fig) * (0.8 if Figur.vier(fig.fighter) else 0.45)
		var mid := foot.y - _tall(fig) * 0.5 - h / 2
		# Prüfer Runde 2: seitlich lag „Betäubt“ noch auf dem eigenen Hinterteil; weiter weg, und nie an den Rand gedrückt
		var spots := [Vector2(x, y), Vector2(foot.x + half * 1.15 + gap, mid), Vector2(foot.x - half * 1.15 - gap - width, mid),
			Vector2(x, foot.y - _tall(fig) - 12 * dp - h)]
		# Runde 16: wer eine Ansage hat, trägt die Zustände gleich darüber (schwebten ohne Bezug über der Ansage des grauen Wolfs)
		if sign_of.has(id):
			var sg: Rect2 = sign_of[id]
			# unter den Pfoten darunter, sonst lägen sie zwischen Wolf und Ansage auf Strich und Balken
			var under: bool = sg.position.y > foot.y
			spots.push_front(Vector2(sg.get_center().x - width / 2, sg.end.y + gap if under else sg.position.y - gap - h))
		# Prüfer Runde 3: ging nichts davon, fiel es auf die Lage unter den Füßen zurück; dann höher über den Kopf, bis frei
		var row := Rect2(clampf(x, 4 * dp, sr.size.x - width - 4 * dp), spots[3].y, width, h)
		var schritt: float = h + 2 * dp     # Zeilenhöhe und Abstand (bei normaler Schrift wie vorher 26 dp, bei großer Schrift mehr)
		while _status_clash(row, id) and row.position.y - schritt >= oben_frei():
			row.position.y -= schritt
		for q in spots:
			var r := Rect2(clampf(q.x, 4 * dp, sr.size.x - width - 4 * dp), q.y, width, h)
			var squeezed: bool = q != spots[0] and q != spots[spots.size() - 1] and not (sign_of.has(id) and q == spots[1]) and (absf(r.position.x - q.x) > 0.5 or r.position.x < 12 * dp or r.end.x > sr.size.x - 12 * dp)
			if not squeezed and r.end.y <= sr.size.y - 4 * dp and not _status_clash(r, id):
				row = r
				break
		placed_status.append(row)
		placed_status_of.append(id)
		# Chef 26.12.: Zeichen statt Wörter; die ganze Zeile ist die Tippfläche der Figur (_status_tip)
		Wirkzeichen.male(overlay, self, row.position, zs[0])
		status_rects.append([row, "", id])


const NAMES_MS := 3000     # SkirmishScreen NAMES_MS
const SOFT_MS := 400.0     # SkirmishScreen SOFT_MS
var names_until := 0
var ANSAGEN: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/ansagen.json"))     # 536: Stufen der Ansagen
var named := {}     # 536: wer gerade seinen Namen trägt (die Ansage steigt darüber)
var name_rects := {}     # 536 t270.10: wo die Namen dieses Bilds stehen; keine Ansage legt sich darauf

func _name_h() -> float:
	return sp(12) * 1.35 + 2 * dp

## 536 t268.20 (Chef 07.11.: „Aktion der Jungwölfe dann sehr weit von Wolf weg“): Oberkante wie alt (SkirmishScreen NameTag:
## y - tall - 28 dp mit Leiste, sonst 24 dp); vorher lag hier die Unterkante, Name und Ansage standen 18 dp zu hoch
func _name_top(foot: Vector2, tall: float, bar: bool) -> float:
	return foot.y - tall - (28.0 if bar else 24.0) * dp

func _name_tag(foot: Vector2, tall: float, nm: String, now: bool, alpha := 1.0, bar := true) -> Rect2:
	var fs := sp(12)
	var w := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 12 * dp
	var h := _name_h()
	var r := Rect2(foot.x - w / 2, _name_top(foot, tall, bar), w, h)
	var rim: Color = GOLD if now else RIM
	_chip(r, Color(0, 0, 0, alpha), Color(rim, rim.a * alpha), 1.0)
	var tc: Color = BRIGHT if now else TEXT
	overlay.draw_string(font, Vector2(r.position.x + 6 * dp, r.position.y + h * 0.76), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(tc, tc.a * alpha))
	return r


## Ansagen (IntentSign): „! Anspringen“ im Rahmen, Farbe des Angezielten; von unten nach oben ohne Überlappen (layOut).
func _draw_intents(sr: Rect2) -> void:
	var k = kampfort
	var m = k.mars
	var fs := sp(14)
	var signs := []
	if not dice_on:
		rand_marken.clear()
		marken_placed.clear()
		sign_rects.clear()
		sign_of.clear()
		signs_placed = []
		return
	_rand_marken_setzen(sr)
	for id in k.shown.intents:
		# 348.7 (Helfer Lauf 126): wer fällt, sagt nichts mehr an (die Ansage zeigte bis zur Meldung „fällt“ auf leeren Boden)
		if not k.figures.has(id) or not k.figures[id].visible or k.figures[id].down:
			continue
		if rand_marken.has(id):     # wer außerhalb des Bilds steht, trägt statt der Ansage die Marke am Rand
			continue
		var fig = k.figures[id]
		# Kampfkamera nah (Chef 14.12., 13:50): während einer Handlung sagen nur Handelnder und Ziel an; die übrigen stehen oft halb aus
		# dem Bild, ihre Ansagen hingen dann unter fremden Pfoten oder am oberen Rand auf dem Namen (ansage_536). In deinem Zug alle
		if not k.fokus.is_empty() and not k.fokus.has(id):
			continue
		var plan: Array = k.shown.intents[id]
		var intent: Dictionary = plan[0]
		var mark := "!"
		match intent.kind:
			"STRIKE":
				mark = "!!" if intent.strong else "!"
			"CALL":
				mark = "»"
			"GATHER":
				mark = "!" if intent.get("effect") == "CIRCLE" else "+"
			"WAIT":
				mark = "…"     # 399.2b: Jungwolf knurrt nur, kein Angriff
		var tg = m.find(plan[1][0]) if not plan[1].is_empty() else null
		var fc: Color = _friend_color(tg) if tg != null else GOLD
		var border: Color = WARN if intent.strong else fc
		var bw := (2.0 if tg != null else 1.0) if intent.strong else 1.0
		var tc: Color = fc if tg != null else (WARN if intent.strong else BRIGHT)
		var ring: bool = intent.kind == "STRIKE" and intent.get("ring", false)
		var label: String = intent.name[lang]
		var w := font.get_string_size(mark + " " + label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 12 * dp + (18 * dp if ring else 0.0)
		# Runde 16: der Lebensbalken hängt unter der Ansage (lag beim vorderen Wolf allein unter den Pfoten, ohne Bezug)
		var ch := fs * 1.35 + 4 * dp
		var h := ch + 10 * dp     # 6 dp Abstand, 4 dp Balken (Prüfer: mit 3 dp „Unterstrich“ der Ansage)
		var foot := _foot(fig)
		# über dem Kopf des Ansagenden, mittig (Prüfer Stand 7: „! Anspringen“ schwebte links daneben ohne Bezug)
		var head_y := foot.y - _tall(fig) - 10 * dp
		var want_y := head_y - 6 * dp - h
		if named.has(id):     # 536 wie alt (242: „over the name while names show“)
			want_y = _name_top(foot, _tall(fig), true) - 4 * dp - h
		var x := clampf(foot.x - w / 2, 4 * dp, sr.size.x - w - 4 * dp)
		# Prüfer Stand 9: Ansagen der vorderen Wölfe lagen auf dem hinteren; daneben am eigenen Kopf, wenn darüber ein anderer steht
		var side := _tall(fig) * (0.8 if Figur.vier(fig.fighter) else 0.42) + 4 * dp
		var head_mid := head_y + 10 * dp - h
		signs.append({"x": x, "y": want_y, "w": w, "h": h, "ch": ch, "mark": mark, "label": label, "border": border, "bw": bw, "tc": tc, "ring": ring,
			"fx": foot.x, "head": head_y, "top": foot.y - _tall(fig) * (1.0 if _bat(fig) else 0.88), "hx": kampfort.screen_of(fig.head()).x, "id": id, "alts": [
				Vector2(clampf(foot.x - side - w, 4 * dp, sr.size.x - w - 4 * dp), head_mid),
				Vector2(clampf(foot.x + side, 4 * dp, sr.size.x - w - 4 * dp), head_mid),
				# unter den Pfoten, wenn darüber und daneben andere stehen (Prüfer Runde 6: Schild ohne Strich über dem falschen Wolf)
				# Runde 24: knapp unter dem Ursprung ragte es in die Läufe (die vorderen Pfoten stehen im Bild tiefer)
				Vector2(x, foot.y + 10 * dp + _tall(fig) * 0.2)], "foot": foot.y, "paw": foot.y + _tall(fig) * 0.12})
	signs.sort_custom(func(a, b): return a.y > b.y)
	# Körper aller Figuren (Rumpf ohne Kopfraum), damit keine Ansage auf einem anderen liegt
	var bodies := {}
	for id in k.figures:
		var o = k.figures[id]
		# 348.7 (Prüfer 26.10.: beim tödlichen Treffer sprang die Ansage des Nachbarn über den Sterbenden): wer fällt, steht noch im Bild
		if o.visible and not o.lunging() and (k.shown.hp.get(id, o.fighter.hp) > 0 or o.falling()):
			var of := _foot(o)
			var ot := _tall(o)
			# ein Wolf ist länger als hoch: im Bild etwa 1,6 mal so breit (Prüfer: Ansage lag auf dem Hinterteil des grauen)
			var half: float = ot * (0.8 if Figur.vier(o.fighter) else 0.45)
			bodies[id] = Rect2(of.x - half, of.y - ot - 12 * dp, half * 2.0, ot + 12 * dp)
	var placed := []
	var step: float = float(ANSAGEN.stufe_dp) * dp     # 536 daten/ansagen.json: Stufe nach oben, wenn über dem Kopf belegt
	var oben := oben_frei()
	var gesperrt: Array = frei_halten + urteil_rects()     # 1024 und das Urteil nach dem Ring
	for s in signs:
		# Prüfstufe: 2 frei von fremden Körpern samt Strich, 1 nur der Schild frei von Körpern, 0 wie alt (SkirmishScreen layOut):
		# nur nie auf einer anderen Ansage, einem Namen oder einer Leiste
		var clash := func(r: Rect2, mode: int) -> bool:
			# 1024 (Chef 12.11., 09:04: „Ansage ! Anspringen“ über der Bildrate-Zeile): nie auf einer Anzeige über dem Kampfort
			for fr in gesperrt:
				if r.intersects((fr as Rect2).grow(2 * dp)):
					return true
			for o in placed:
				if r.intersects(Rect2(o.x, o.y, o.w, o.h).grow(2 * dp)):
					return true
			for mid: Variant in rand_marken:     # nie auf einer Marke am Rand
				if r.intersects((rand_marken[mid] as Rect2).grow(2 * dp)):
					return true
			# 536 t270.10 (Chef 08.11., 20:54: beim rechten Jungwolf verdeckte die Ansage den Namen): nie auf einem Namen, auch dem eigenen
			for nid in name_rects:
				if r.intersects((name_rects[nid] as Rect2).grow(1 * dp)):
					return true
			# 563: nie auf der Lebensleiste eines anderen (die grüne Leiste lief durch die Schrift)
			for bid in balken_vor:
				if bid != s.id and r.intersects(Rect2(balken_vor[bid], Vector2(44 * dp, 4 * dp)).grow(2 * dp)):
					return true
			if mode == 0:
				return false
			# auch der Strich zum eigenen Kopf darf durch keinen anderen laufen (Prüfer Runde 4: durch das Hinterteil des grauen)
			var a := _stroke_from(r, s.fx, s.head)
			var e := _stroke_to(r, s)
			for id in bodies:
				if id != s.id and (r.intersects(bodies[id]) or (mode == 2 and _seg_hits(a, e, bodies[id].grow(-2 * dp)))):
					return true
			return false
		var spots: Array = [Vector2(s.x, s.y)] + s.alts
		var frei := func(q: Vector2, mode: int) -> bool:
			return q.y >= oben and q.y + s.h <= sr.size.y - 4 * dp and not clash.call(Rect2(q.x, q.y, s.w, s.h), mode)
		# 536 t270.10 (Chef 08.11., 20:54, Foto Wolfsrudel: „Klappt wohl nicht so, oder????“, wiederholt nach t268.20): die Ansagen
		# hingen seitlich mit langer Linie statt dicht über dem Kopf (Messung ansage_536: mit Namen jede zweite). Wie alt zuerst über
		# dem eigenen Kopf (über dem Namen), auch wenn dahinter ein anderer steht; deckt sie eine andere Ansage, einen Namen oder eine
		# Leiste, eine Stufe höher (Höhe und Zahl daten/ansagen.json); erst danach die Plätze neben dem Kopf und unter den Pfoten
		var wege: Array = [[0, 2, 0.0], [0, 0, 0.0]]
		for i in range(1, int(ANSAGEN.stufen) + 1):
			wege.append([-1, 0, -step * i])
		wege += [[1, 2, 0.0], [2, 2, 0.0], [3, 2, 0.0], [3, 1, 0.0]]
		var y: float = s.y
		var x: float = s.x
		var done := false
		s.stroke = true
		# 438 (Prüfer Film r2: Ansagen springen über und unter, 21,6–25 s): der Platz vom letzten Bild bleibt, solange er frei ist und
		# kein besserer frei wird (536: vorher blieb eine Ansage seitlich, auch wenn über dem Kopf längst Platz war)
		var alt = sign_wahl.get(s.id)
		var bester := -1
		for wi in wege.size():
			var w0: Array = wege[wi]
			var q: Vector2 = spots[w0[0]] if w0[0] >= 0 else Vector2(s.x, s.y + w0[2])
			if frei.call(q, w0[1]):
				bester = wi
				break
		if alt != null and alt.size() == 3 and alt[0] < spots.size():
			var q: Vector2 = spots[alt[0]] if alt[0] >= 0 else Vector2(s.x, s.y + alt[2])
			var rang := wege.find(alt)
			if rang < 0:
				rang = wege.size()
			# 567: ohne Strich nie neben dem Kopf
			if not (alt[1] != 2 and _seitlich(alt[0])) and (bester < 0 or rang <= bester) and frei.call(q, alt[1]):
				x = q.x
				y = q.y
				done = true
				s.stroke = alt[1] != 1
		if not done and bester >= 0:
			var w1: Array = wege[bester]
			var q: Vector2 = spots[w1[0]] if w1[0] >= 0 else Vector2(s.x, s.y + w1[2])
			x = q.x
			y = q.y
			done = true
			s.stroke = w1[1] != 1     # geht der Strich durch einen anderen, lieber keiner (Prüfer Runde 5)
			sign_wahl[s.id] = w1.duplicate()
		if not done:
			# höher über dem eigenen Kopf, bis frei
			var yy: float = s.y
			while clash.call(Rect2(s.x, yy, s.w, s.h), 0) and yy - step >= oben:
				yy -= step
			yy = clampf(yy, oben, maxf(oben, sr.size.y - s.h - 4 * dp))     # 946: nie unter der Zugleiste oder dem Bildrand
			# Kampfkamera im eigenen Zug (Film 25.12., 7,6 s: zwei Ansagen übereinander in der Ecke oben rechts): ist bis zur Zugleiste
			# nichts frei, stufenweise nach unten, bis sie auf keiner anderen Ansage, Marke, Leiste oder keinem Namen liegt
			if clash.call(Rect2(s.x, yy, s.w, s.h), 0):
				var yu: float = yy     # ab dem Platz im Schirm, nicht ab dem über dem Rand (sonst blieb sie oben auf dem Urteil liegen)
				while clash.call(Rect2(s.x, yu, s.w, s.h), 0) and yu + step + s.h <= sr.size.y - 4 * dp:
					yu += step
				if not clash.call(Rect2(s.x, yu, s.w, s.h), 0):
					yy = yu
			x = s.x
			y = yy
			sign_wahl[s.id] = [-1, 0, yy - s.y]
		# 438: ein neuer Platz wird angefahren (gut 0,1 s), nicht gesprungen
		var fuss := Vector2(s.fx, s.foot)
		var ziel := fuss + _gleiten("ansage:" + String(s.id), Vector2(x, y) - fuss)     # am eigenen Fußpunkt, sonst hinkt es dem Laufenden nach
		# 1029 (schalter_1024, Lauf 380: 1 von 2202 Bildern): der Platz ist frei, der Weg dorthin nicht immer; führt das Gleiten über
		# eine Anzeige (Bildrate im Testmodus), springt die Ansage gleich an ihren Platz
		for fr in gesperrt:
			if Rect2(ziel.x, ziel.y, s.w, s.h).intersects(fr as Rect2):
				ziel = Vector2(x, y)
				glatt["ansage:" + String(s.id)] = [ziel - fuss, kampfort.clock_ms]
				break
		s.x = ziel.x
		s.y = clampf(ziel.y, oben, maxf(oben, sr.size.y - s.h - 4 * dp))     # 946: auch beim Gleiten nie unter der Zugleiste
		placed.append(s)
	sign_rects.clear()
	sign_of.clear()
	for mid: Variant in rand_marken:
		sign_rects.append(rand_marken[mid])
	for s in placed:
		sign_rects.append(Rect2(s.x, s.y, s.w, s.h))
		sign_of[s.id] = Rect2(s.x, s.y, s.w, s.h)
	signs_placed = placed
	# 563 A: gemalt erst nach den Lebensleisten (_draw_overlay), damit keine fremde Leiste durch die Schrift läuft (Chef 04.11., 17:02,
	# Bild: die grüne Leiste eines anderen Wolfs über „pringen“ von „! Anspringen“)
	if zustand_563 == "":
		_paint_signs()


var signs_placed := []     # 563: die Ansagen dieses Bilds, gesetzt, noch nicht gemalt

## Kampfkamera im eigenen Zug (Chef 25.12., 10:21, Vorschau mit Randmarke): steht die Kamera weit (kein Fokus) und eine Figur
## außerhalb des Bilds (die Mitte ihres Körpers liegt nicht in der Szene), trägt sie statt der Ansage eine Marke am Bildrand in
## ihrer Richtung, im Stil der Ansagen: ihr Zeichen (! + » …), ihr Name, der Abstand zum Helden in Metern und ein Pfeil. Je Figur
## genau eine; Marken überdecken einander nicht, Ansagen weichen ihnen aus. Maße: daten/ansagen.json „randmarke“.
var rand_marken := {}     # Kennung -> Rect2 der Marke in diesem Bild
var marken_placed := []

## Kennung der Figur, deren Randmarke der Finger an [p] trifft (Tippfläche um tipp_dp größer als das Schild), sonst leer
func _marke_an(p: Vector2) -> String:
	var mehr: float = float((ANSAGEN.get("randmarke", {}) as Dictionary).get("tipp_dp", 0.0)) * dp
	for id: Variant in rand_marken:
		if (rand_marken[id] as Rect2).grow(mehr).has_point(p):
			return String(id)
	return ""


func _rand_marken_setzen(sr: Rect2) -> void:
	var k: Variant = kampfort
	rand_marken.clear()
	marken_placed.clear()
	var rm: Dictionary = ANSAGEN.get("randmarke", {})
	if not k.fokus.is_empty() or not bool(rm.get("an", false)) or (k.mars.outcome != "ONGOING" and not k.busy):     # K1-166: nach dem Ende keine
		return
	var fs := sp(14)
	var rand: float = float(rm.get("rand_dp", 0.0)) * dp
	var pfeil: float = float(rm.get("pfeil_dp", 0.0)) * dp
	var luecke: float = float(rm.get("luecke_dp", 0.0)) * dp
	var h := fs * 1.35 + 4 * dp
	var oben := oben_frei()
	var held: Variant = k.figures.get("hero")
	for id: Variant in k.figures:
		var fig: Variant = k.figures[id]
		if not fig.visible or fig.down or fig.dead_at >= 0:
			continue
		var mitte: Vector2 = _foot(fig) - Vector2(0.0, _tall(fig) * 0.5)
		if Rect2(Vector2.ZERO, sr.size).has_point(mitte):
			continue
		var mark := ""
		var border: Color = RIM
		var tc: Color = TEXT
		var plan: Variant = k.shown.intents.get(id)
		if plan != null:
			var intent: Dictionary = plan[0]
			match intent.kind:
				"STRIKE":
					mark = "!!" if intent.strong else "!"
				"CALL":
					mark = "»"
				"GATHER":
					mark = "!" if intent.get("effect") == "CIRCLE" else "+"
				"WAIT":
					mark = "…"
			var tg: Variant = k.mars.find(plan[1][0]) if not plan[1].is_empty() else null
			var fc: Color = _friend_color(tg) if tg != null else GOLD
			border = WARN if intent.strong else fc
			tc = fc if tg != null else (WARN if intent.strong else BRIGHT)
		# der Pfeil zeigt gerade zu dem Bildrand, hinter dem die Figur steht (wie in der Skizze der Vorschau)
		var nach := Vector2.RIGHT if mitte.x >= sr.size.x else (Vector2.LEFT if mitte.x < 0.0 else (Vector2.UP if mitte.y < 0.0 else Vector2.DOWN))
		var text: String = (mark + " " if mark != "" else "") + (merkmal_name(fig.fighter) if bool(rm.get("merkmal", false)) else String(fig.fighter.name(lang)))
		if held != null:
			text += "  %d m" % roundi(Vector2(fig.position.x - held.position.x, fig.position.z - held.position.z).length())
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 12 * dp + pfeil + 4 * dp
		var r := Rect2(clampf(mitte.x - w / 2, rand, maxf(rand, sr.size.x - w - rand)), clampf(mitte.y - h / 2, oben, maxf(oben, sr.size.y - h - rand)), w, h)
		# liegt sie auf einer anderen Marke oder auf einer Figur im Bild, rückt sie am Rand entlang, abwechselnd nach unten und oben,
		# bis sie frei steht (höchstens stufen Schritte je Richtung)
		var y0 := r.position.y
		for i: int in range(0, 2 * int(rm.get("stufen", 0)) + 1):
			r.position.y = y0 + (h + luecke) * float((i + 1) / 2) * (1.0 if i % 2 == 1 else -1.0)
			if r.position.y < oben or r.end.y > sr.size.y - rand:
				continue
			var frei := true
			for o: Variant in marken_placed:
				if r.intersects((o.r as Rect2).grow(luecke)):
					frei = false
			for fr: Variant in frei_halten + urteil_rects():     # 1024: nie auf einer Anzeige über dem Kampfort (Bildrate im Testmodus), nie auf dem Urteil
				if r.intersects((fr as Rect2).grow(luecke)):
					frei = false
			for oid: Variant in k.figures:
				var o: Variant = k.figures[oid]
				if oid != id and o.visible and not o.down and o.dead_at < 0:
					var of := _foot(o)
					var ot := _tall(o)
					var half: float = ot * (0.8 if Figur.vier(o.fighter) else 0.45)
					# samt dem Platz über dem Kopf, an dem ihre Ansage steht (Schild, Leiste, Abstand wie _draw_intents)
					var kopf: float = 12 * dp + 6 * dp + h + 10 * dp
					if r.intersects(Rect2(of.x - half, of.y - ot - kopf, half * 2.0, ot + kopf)):
						frei = false
			if frei:
				break
			if i == 2 * int(rm.get("stufen", 0)):
				r.position.y = y0
		rand_marken[id] = r
		marken_placed.append({"id": id, "r": r, "text": text, "border": border, "tc": tc, "nach": nach, "pfeil": pfeil})


## die gesetzten Ansagen malen: Strich zum Ansagenden, eigene Leiste, Schild mit Zeichen und Namen
func _paint_signs() -> void:
	var k = kampfort
	var m = k.mars
	var fs := sp(14)
	for mk: Variant in marken_placed:
		var mr: Rect2 = mk.r
		_chip(mr, Color.BLACK, mk.border, 1.0)
		var links: bool = (mk.nach as Vector2).x < 0.0     # der Pfeil sitzt an der Seite, zu der die Figur steht
		var tx: float = mr.position.x + 6 * dp + (float(mk.pfeil) + 4 * dp if links else 0.0)
		overlay.draw_string(font, Vector2(tx, mr.position.y + mr.size.y * 0.74), mk.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, mk.tc)
		var pm := Vector2(mr.position.x + 6 * dp + float(mk.pfeil) / 2.0 if links else mr.end.x - 6 * dp - float(mk.pfeil) / 2.0, mr.get_center().y)
		var n: Vector2 = mk.nach
		var q := Vector2(-n.y, n.x) * float(ANSAGEN.get("randmarke", {}).get("pfeil_schlank", 1.0))     # schlank, damit die Richtung lesbar ist
		var hp_: float = float(mk.pfeil) / 2.0
		overlay.draw_colored_polygon(PackedVector2Array([pm + n * hp_, pm - n * hp_ + q * hp_, pm - n * hp_ - q * hp_]), mk.border)
	for s in signs_placed:
		var r := Rect2(s.x, s.y, s.w, s.h)
		# a thin stroke down to the one who announces it, so a sign pushed up still belongs to someone
		var a := _stroke_from(r, s.fx, s.head)
		var e := _stroke_to(r, s)
		# 536: über dem eigenen Namen endet der Strich an ihm (lief sonst senkrecht durch die Schrift)
		if name_rects.has(s.id) and r.end.y <= (name_rects[s.id] as Rect2).position.y + 1:
			e.y = minf(e.y, (name_rects[s.id] as Rect2).position.y)
		if s.stroke and a.distance_to(e) > 2 * dp and (r.position.y > s.foot or s.head - r.end.y > 2 * dp or s.fx < r.position.x or s.fx > r.end.x):
			overlay.draw_line(a, e, Color(s.border, 0.7), maxf(1.0, dp), true)
		var f = m.find(s.id)
		var hp: int = k.shown.hp.get(s.id, f.hp) if f != null else 0
		# Balken 44 dp wie über dem Kopf, auf der Seite zum Wolf und auf dem Strich (Prüfer: in Schildbreite „Sockel des Schilds“)
		var below: bool = r.position.y > s.head + 20 * dp
		if f != null and hp > 0:
			var bw := 44 * dp
			var bar := Rect2(clampf(s.fx, r.position.x + bw / 2, r.end.x - bw / 2) - bw / 2, r.position.y if below else r.end.y - 4 * dp, bw, 4 * dp)
			overlay.draw_rect(bar.grow(1), Color(0, 0, 0, 0.7))
			overlay.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(float(hp) / f.max_hp, 0, 1), bar.size.y)), hp_color(float(hp) / f.max_hp))
		if below:
			r.position.y = r.end.y - s.ch
		r.size.y = s.ch
		_chip(r, Color.BLACK, s.border, s.bw)
		var x: float = r.position.x + 6 * dp
		var base: float = r.position.y + s.ch * 0.74
		overlay.draw_string(font, Vector2(x, base), s.mark, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, s.tc)
		x += font.get_string_size(s.mark + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if s.ring:
			overlay.draw_arc(Vector2(x + 6.5 * dp, r.position.y + s.ch / 2), 6.5 * dp, 0, TAU, 24, GOLD, 1.5 * dp, true)
			x += 18 * dp
		overlay.draw_string(font, Vector2(x, base), s.label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, s.tc)


## 438 (Prüfer Film r2: Leisten und Ansagen springen über und unter): der gezeigte Ort folgt [ziel] in etwa GLATT_MS;
## war [key] eine Weile nicht zu sehen, steht er gleich dort
func _gleiten(key: String, ziel_px: Vector2) -> Vector2:
	# Kampfkamera (Chef 14.12., 13:50): während sie fährt oder dreht, folgt der Ort ohne Gleiten (die Fahrt ist selbst weich; sonst
	# hinkte die Ansage dem wachsenden Abstand zum Fuß nach und lag auf dem eigenen Namen, ansage_536)
	var ziel := ziel_px
	var now: float = kampfort.clock_ms
	var g = glatt.get(key)
	if g == null or now - g[1] > 250.0 or bool(kampfort.get("kamera_faehrt")):
		glatt[key] = [ziel, now]
		return ziel_px
	var p: Vector2 = (g[0] as Vector2).lerp(ziel, 1.0 - exp(-(now - g[1]) / GLATT_MS))
	# 438 (wolf_mess_438, Lauf 153: Ansage von Wolf 3 wechselte von oben links nach unten rechts, gut 200 dp; ein Viertel davon
	# im ersten Bild sind 47 dp): ein weiter Weg wird mit höchstens GLATT_DP_MS je ms gefahren, nie gesprungen
	var cap: float = GLATT_DP_MS * dp * maxf(now - g[1], 0.0)
	if p.distance_to(g[0]) > cap:
		p = (g[0] as Vector2) + ((p - g[0]) as Vector2).normalized() * cap
	glatt[key] = [p, now]
	return p


## Der Hintergrund des Kastens folgt seiner Höhe; ändert sie sich, passt die Kamera neu. 709 (treffen_709, Grimmzahn: stand im Zug
## eines anderen „…“ statt der Knöpfe, wurde der Kasten niedriger, die Kamera passte neu und alle rückten mit dem Boden 0,65 m,
## nur der Weg des Helden, der gerade zum Hieb ging, nicht: die Klinge schlug 0,45 m vor dem Wolf in die Luft): während eines
## Zugs nie, erst wenn er vorbei ist (kampfort._done)
var _passt_warte := 0
func panel_passt() -> void:
	var vs2: Vector2 = get_viewport().get_visible_rect().size
	backdrop.position = Vector2(0, vs2.y - panel_height())
	backdrop.size = Vector2(vs2.x, panel_height())
	if kampfort.busy and kampfort.zuege > 0:     # beim Aufbau (vor dem ersten Zug) gleich, wie bisher
		return
	# 992 (kamera_992: nach dem letzten Treffer wuchs der Kasten um eine Zeile, 849 → 881 px, die Kamera passte neu, der Boden rückte
	# 0,32 m, 47 px in einem Bild): ist der Kampf aus, bleibt die Kamera, wo sie ist
	if kampfort.mars != null and kampfort.mars.outcome != "ONGOING" and fitted_h > 0.0:
		return
	if absf(panel.size.y - fitted_h) > 1.0:
		# 864 (beam_864, Wölfe): wer gerade noch geht, folgt einer festen Bahn; rückte der Boden dabei, sprang er danach 0,65 m. Darum
		# erst, wenn alle stehen (höchstens 2 s warten)
		if kampfort.zuege > 0 and _passt_warte < 20:
			for fig in kampfort.figures.values():
				if fig.dead_at < 0 and fig.tween != null and fig.tween.is_running():
					_passt_warte += 1
					get_tree().create_timer(0.1).timeout.connect(panel_passt)
					return
		_passt_warte = 0
		fitted_h = panel.size.y
		kampfort._fit_camera()
		_schnell_knopf_setzen()     # K1-135: refresh setzt ihn vor dem Ordnen; wächst der Kasten (Pfeilarten), lag er sonst darin


## Zugleiste (TurnBar) oben links: „▶ “ vor dem, der dran ist, dann alle in Zugfolge, „|“ und der Erste der nächsten Runde.
func _draw_turns(sr: Rect2) -> void:
	var k = kampfort
	var m = k.mars
	var fs := sp(13)
	var x := 6 * dp
	var y := 6 * dp + rand_oben()     # 552: unter dem schwarzen Band über der Kamera des Handys (Rand, 399.4)
	turns_top = y
	var h := fs * 1.35 + 4 * dp
	var q: Array = []
	for id in k.shown.get("queue", []):
		var f = m.find(id)
		if f != null and k.shown.hp.get(id, f.hp) > 0:
			q.append(f)
	var items := []
	for i in q.size():
		items.append([q[i], i == 0, false])
	if not q.is_empty():
		items.append(["|", false, false])
		items.append([q[0], false, true])
	for it in items:
		if typeof(it[0]) == TYPE_STRING:
			var bw := font.get_string_size("|", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 4 * dp
			overlay.draw_string(font, Vector2(x + 2 * dp, y + h * 0.74), "|", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, DIM)
			x += bw + 3 * dp
			continue
		var f = it[0]
		var now: bool = it[1]
		var next: bool = it[2]
		var hero: bool = f.side == "PARTY"
		var label: String = ("▶ " if now else "") + f.name(lang) + (" …" if next else "")
		var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 14 * dp
		if x + w > sr.size.x - 6 * dp:
			x = 6 * dp
			y += h + 3 * dp
		var r := Rect2(x, y, w, h)
		var hell := now and Time.get_ticks_msec() < aufleuchten_bis     # 833 A: nach einem Tipp auf einen ausgegrauten Knopf
		if hell:
			_chip(r, RAISED, BRIGHT, 2.5)
		elif now:
			_chip(r, RAISED, GOLD if hero else WARN, 1.5)
		elif next:
			_chip(r, Color.BLACK, Color(DIM, 0.4), 1.0)
		else:
			_chip(r, Color.BLACK, RIM if hero else Color(WARN, 0.67), 1.0)
		var tc: Color = BRIGHT if now else (DIM if next else (TEXT if hero else WARN))
		overlay.draw_string(font, Vector2(x + 7 * dp, y + h * 0.74), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tc)
		x += w + 3 * dp
	turns_bottom = y + h


## 997 (233, 288, 333; alt SkirmishScreen.kt 1315): nur im Testmodus unter der Zugleiste je Figur, die nicht ruht, „Name: Bewegung“,
## die Fassung steht im Namen der Bewegung (Bibliothek „paket/…“ und Nummer), damit der Chef sie ablesen und weitergeben kann
const RUHE_997 := ["", "Stehen", "Hocke", "Ruhelage"]
func bewegungen() -> Array:
	var out := []
	for id in kampfort.figures:
		var fig = kampfort.figures[id]
		if not fig.visible or fig.anim == null or kampfort.shown.hp.get(id, fig.fighter.hp) <= 0:
			continue
		var a := String(fig.anim.current_animation)
		if a in RUHE_997 or a in Figur.RUHE_GESTEN or "idle" in a.to_lower():
			continue
		out.append("%s: %s" % [fig.fighter.name(lang), a])
	return out

func _draw_bewegungen() -> void:
	if not Testmodus.ist_an():
		return
	var lines := bewegungen()
	if lines.is_empty():
		return
	var fs := sp(12)
	var lh := fs * 1.3
	var w := 0.0
	for l in lines:
		w = maxf(w, font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	var r := Rect2(6 * dp, turns_bottom + 6 * dp, w + 12 * dp, lh * lines.size() + 4 * dp)
	overlay.draw_rect(r, Color(0, 0, 0, 0.7))
	for i in lines.size():
		overlay.draw_string(font, Vector2(r.position.x + 6 * dp, r.position.y + 2 * dp + lh * (i + 0.78)), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, TEXT)


## Schalter unten rechts in der Szene: das Auge (Anzeigen an und aus, Chef 28.12.), 40 dp; das Raster ist entfernt (Chef 08.12.).
func _draw_switches(sr: Rect2) -> void:
	# 1001 (alt 229.1, 260, SkirmishScreen.kt 1330: „away while the ring wants a tap anywhere or a tip is shown“): Raster, Würfel, Tempo
	# und die Prüfknöpfe sind weg, solange der Ring auf ein Tippen wartet, ein Hinweis oder das Urteil des Rings steht
	if kampfort.ring_open or ring_target != "" or tip.visible or verdict.visible:
		dice_rect = Rect2()
		tempo_rect = Rect2()
		win_rect = Rect2()
		lose_rect = Rect2()
		hilfe_rect = Rect2()
		return
	var s := 40 * dp
	# 1024 (Chef 12.11., 09:04, Wolfskampf Build 278: Schalterreihe halb vom Kasten verdeckt; schalter_1024): seit 992 ist die Szene
	# die der zuletzt gepassten Kastenhöhe, die Kamera passt erst nach dem Zug neu (709); wächst der Kasten im Zug, standen die Schalter
	# bis zu seinem Zuwachs darunter. Sie stehen über dem Kasten, wie er jetzt ist
	var unten := minf(sr.size.y, overlay.get_viewport_rect().size.y - panel_height())
	var y := unten - 4 * dp - 44 * dp
	dice_rect = Rect2(sr.size.x - 4 * dp - 44 * dp, y, 48 * dp, 48 * dp)     # an der Stelle des alten Rasters
	var d := Rect2(dice_rect.position + Vector2(4, 4) * dp, Vector2(s, s))
	_chip(d, Color.BLACK, GOLD if dice_on else RIM, 1.0)
	var dc := Color(GOLD, 0.9 if dice_on else 0.5)
	AktionsKnopf.auge(overlay, d.get_center() - Vector2(12, 12) * dp, dp, dc)     # 24er-Raster zu 24 dp
	# 600: Tempo wie Würfel und Raster, ein bis drei Spitzen für Ruhig, Normal, Schnell. t268.22 (Chef 07.11.: „Stufe 1 und 3 heller,
	# Stufe 2 dunkler?“): kein Schalter mit an und aus, sondern ein Wert; jede Stufe gleich hell, nur die Zahl der Spitzen wechselt
	tempo_rect = Rect2()
	if not dice_on and not (kerbe != null and kerbe.vs.karte):     # freier Schirm: nur dieser Schalter; die offene Draufsicht behält ihren
		karte_rect = Rect2()
		hilfe_rect = Rect2()
		win_rect = Rect2()
		lose_rect = Rect2()
		return
	var links := sr.size.x - 52 * dp
	if kampfort.tempo_knopf:
		tempo_rect = Rect2(links - 48 * dp, y, 48 * dp, 48 * dp)
		links -= 48 * dp
		var stufe: int = Bedienung.tempo
		var tr := Rect2(tempo_rect.position + Vector2(4, 4) * dp, Vector2(s, s))
		_chip(tr, Color.BLACK, RIM, 1.0)
		var tcol := Color(GOLD, 0.9)
		var mitte := tr.get_center()
		var hoch := tr.size.y * 0.2
		var breit := tr.size.x * 0.13
		for i in stufe + 1:
			var x0 := mitte.x + (i - stufe * 0.5) * breit * 1.1 - breit * 0.5
			overlay.draw_polyline(PackedVector2Array([Vector2(x0, mitte.y - hoch), Vector2(x0 + breit, mitte.y), Vector2(x0, mitte.y + hoch)]), tcol, 1.8 * dp, true)
	# (6) Raum und Flucht Schritt 4: Schalter Draufsicht links daneben, solange der Spieler plant (eine Raute wie die Kampffläche von
	# oben); in der Knopfzeile schob ein sechster Knopf den Kasten über den Rand (schirm_833), darum hier bei den Schaltern
	karte_rect = Rect2()
	if kerbe != null and kerbe.waehlender() != null and kampfort.mars._ebene_an():
		karte_rect = Rect2(links - 48 * dp, y, 48 * dp, 48 * dp)
		links -= 48 * dp
		var an: bool = kerbe.vs.karte
		var kb := Rect2(karte_rect.position + Vector2(4, 4) * dp, Vector2(s, s))
		_chip(kb, Color.BLACK, GOLD if an else RIM, 1.0)
		var kc := kb.get_center()
		var kr := kb.size.x * 0.3
		var raute := PackedVector2Array([kc + Vector2(0, -kr * 0.7), kc + Vector2(kr, 0), kc + Vector2(0, kr * 0.7), kc + Vector2(-kr, 0), kc + Vector2(0, -kr * 0.7)])
		overlay.draw_polyline(raute, Color(GOLD, 0.9 if an else 0.55), 1.5 * dp, true)
		overlay.draw_circle(kc + Vector2(-kr * 0.3, kr * 0.1), 2.0 * dp, Color(GOLD, 0.9 if an else 0.55))
		overlay.draw_circle(kc + Vector2(kr * 0.4, -kr * 0.1), 2.0 * dp, Color(WARN, 0.9 if an else 0.55))
	# Goslar 16.12. (Chef 16.12., 08:54 „Ein Button der erklärt, wie der Kampf läuft … aus dem Handbuch, ein Auszug“; 09:00 „ein
	# Fragezeichen [ist] sehr selbsterklärend“): „?“ links neben der Draufsicht, solange der Kampf läuft
	hilfe_rect = Rect2()
	if laeuft():
		hilfe_rect = Rect2(links - 48 * dp, y, 48 * dp, 48 * dp)
		links -= 48 * dp
		var hb := Rect2(hilfe_rect.position + Vector2(4, 4) * dp, Vector2(s, s))
		_chip(hb, Color.BLACK, RIM, 1.0)
		overlay.draw_string(font, Vector2(hb.position.x, hb.position.y + hb.size.y * 0.5 + font.get_ascent(sp(20)) * 0.4), "?", HORIZONTAL_ALIGNMENT_CENTER, hb.size.x, sp(20), Color(GOLD, 0.9))
	# 272 (Chef 20.10., nur im Testmodus, TestEndUi.kt): links neben dem Auge Kreuz (verlieren) und Haken (gewinnen), solange
	# der Kampf läuft und kein Ring offen ist; das angetippte leuchtet, bis es gilt
	win_rect = Rect2()
	lose_rect = Rect2()
	if not Testmodus.ist_an() or not laeuft() or kampfort.ring_open:
		return
	win_rect = Rect2(links - 48 * dp, y, 48 * dp, 48 * dp)
	lose_rect = Rect2(links - 96 * dp, y, 48 * dp, 48 * dp)
	for win in [false, true]:
		var r: Rect2 = win_rect if win else lose_rect
		var on: bool = kampfort.end_asked != null and bool(kampfort.end_asked) == win
		var b := Rect2(r.position + Vector2(4, 4) * dp, Vector2(s, s))
		# 545 (Chef 04.11., 17:15: „die waren halt so ausgegraut“): wie Würfel und Raster, schwarz und deckend mit Rand, Zeichen
		# kräftig; angetippt goldener Rand
		_chip(b, Color.BLACK, GOLD if on else RIM, 1.0)
		var col := Color(GOLD if win else WARN, 1.0 if on else 0.9)
		var q := b.grow(-10 * dp)
		if win:
			overlay.draw_line(q.position + Vector2(0, q.size.y * 0.55), q.position + Vector2(q.size.x * 0.38, q.size.y * 0.9), col, 2 * dp, true)
			overlay.draw_line(q.position + Vector2(q.size.x * 0.38, q.size.y * 0.9), q.position + Vector2(q.size.x, q.size.y * 0.1), col, 2 * dp, true)
		else:
			overlay.draw_line(q.position, q.end, col, 2 * dp, true)
			overlay.draw_line(Vector2(q.end.x, q.position.y), Vector2(q.position.x, q.end.y), col, 2 * dp, true)


## Goslar 16.12.: der Kampfteil des Handbuchs in normaler Schrift (Menue.absaetze), „‹ ZURÜCK“ schließt ihn
func handbuch_zeigen() -> void:
	if has_node("Schirm"):
		return
	var d := Spielstaende.schirm(self, Sprache.t(Sprache.texte.get("anleitung", {}).get("titel", "")), func() -> void: pass)
	Menue.absaetze(d["inhalt"], Menue.anleitung_teile(true))

## Where the stroke from a sign to its own head starts: from below when the sign is above, else from the near edge.
func _stroke_from(r: Rect2, fx: float, head: float) -> Vector2:
	if r.position.y > head + 20 * dp:     # unter den Pfoten: von oben
		return Vector2(clampf(fx, r.position.x + 4 * dp, r.end.x - 4 * dp), r.position.y)
	if head - r.end.y > 2 * dp:
		return Vector2(clampf(fx, r.position.x + 4 * dp, r.end.x - 4 * dp), r.end.y)
	return Vector2(r.position.x if fx < r.position.x else r.end.x, r.get_center().y)


## Fledermaus Runde 4c (Prüfer 4b: der Strich endete im Gesicht und deckte Maul und Augen): sie hängt aufrecht, das Gesicht liegt
## knapp unter den Ohrspitzen; der Strich endet darum an den Ohrspitzen
func _bat(fig) -> bool:
	return Figur.vier(fig.fighter) and fig._mein_ersatz() == "giant_bat"     # 494: auch die Fledermaus mit eigenen Regeln (giant_bat)


func _stroke_to(r: Rect2, s: Dictionary) -> Vector2:
	# Runde 16: von unten bis knapp unter die Pfoten (die vorderen stehen im Bild tiefer als der Ursprung; der Strich lief in den Bauch)
	# von oben bis an die Kopfmarke (Prüfer: endete am alten Platz des Balkens 60 px über den Ohren, „Stummel“)
	# Prüfer Runde 3: oben bis an die Ohren über dem Kopf (die Kopfmarke liegt über den Ohrspitzen, der Kopf eines Wolfs vorn)
	return Vector2(s.fx, minf(s.paw, r.position.y)) if r.position.y > s.head + 20 * dp else Vector2(s.hx, maxf(s.head, s.top))


func _seg_hits(a: Vector2, b: Vector2, box: Rect2) -> bool:
	for i in 13:
		if box.has_point(a.lerp(b, i / 12.0)):
			return true
	return false


func _fehl_wort(r: Array, fehl: String) -> String:
	if not String(r[0]) in ["BRS", "ATTACK"]:     # Abwehrproben und anderes wie bisher
		return t("daneben", "Miss")
	var w: Array = FEHL_WORT.get(fehl, ["Ausweichen", "Dodge"])
	return t(String(w[0]), String(w[1]))


## Würfelkasten (RollTag) über dem Getroffenen, Gold, wenn es der Gruppe hilft.
## Chef 13.12., 12:20 („Danebenbisse gibt es nicht“; Sokrates 15.12., 07:17): ein Fehlangriff heißt im Kasten nach seinem Ausgang
## (Meldung „fehl“: Deckung, Schild, Waffe = Parade; sonst Ausweichen), nicht mehr „daneben“
const FEHL_WORT := {"Deckung": ["Deckung", "Cover"], "Schild": ["Schild", "Shield"], "Waffe": ["Parade", "Parry"]}
func _roll_tag(sr: Rect2, fig, r: Array, actor_id, alpha: float, fehl := "") -> void:
	var fs := sp(13)
	var hit: bool = r[4]
	var by = kampfort.mars.find(actor_id) if actor_id != null else null
	# gold, wenn es der Gruppe hilft: ihr Angriff trifft; gegen sie umgekehrt
	var helps: bool = hit if by == null or by.side == "PARTY" else not hit
	# 868 (870.14 Kasten): nur Ergebnis und Trefferchance, kein Wurf; Gunst oder Ungunst dahinter
	var res := t("kritisch", "Critical") if (hit and r.size() > 7 and r[7]) else (t("Treffer", "Hit") if hit else _fehl_wort(r, fehl))
	var gunst := t(" mit Gunst", " with favor") if int(r[5]) > 0 else (t(" mit Ungunst", " at disfavor") if int(r[5]) < 0 else "")
	if hit and r.size() > 8:     # 870.5: Schwäche oder Stärke ([870.14.kasten.schwach], [870.14.kasten.stark])
		res += t(" · verwundbar", " · vulnerable") if float(r[8]) > 1.0 else t(" · widersteht", " · resists")
	var txt: String = res + (" · %d %%" if lang == 0 else " · %d%%") % int(r[3]) + gunst
	if String(r[0]) in ["BRS", "ATTACK"]:     # Chef 15.12., 07:22: „Deckung 0 %“ liest sich als „keine Deckung“; nach dem Wurf nur der Ausgang, auch beim Treffer (Sokrates 07:41)
		txt = res + (gunst if hit else "")
	var w := minf(340 * dp, sr.size.x - 8 * dp)
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 16 * dp
	w = minf(w, tw)
	var h := fs * 1.35 + 6 * dp
	var foot := _foot(fig)
	var x := clampf(foot.x - w / 2, 4 * dp, sr.size.x - w - 4 * dp)
	# über dem Getroffenen, aber nicht auf einer anderen Figur oder Ansage (Prüfer Lauf 14: „Wurfzeile über Wolf“):
	# erst über dem Kopf, sonst höher, sonst unter den Füßen
	var block := sign_rects.duplicate()
	for id in kampfort.figures:
		var o = kampfort.figures[id]
		if o == fig or not o.visible:
			continue
		var of := _foot(o)
		var ot := _tall(o)
		var half: float = ot * (0.8 if Figur.vier(o.fighter) else 0.4)   # Wolf breiter als hoch
		block.append(Rect2(of.x - half, of.y - ot, half * 2.0, ot))
	var top := foot.y - _tall(fig) - 12 * dp - h
	var bodies := block.slice(sign_rects.size())
	var tries := [Vector2(x, top)]
	# daneben in Kopfhöhe vor dem Ausweichen nach oben (Prüfer Runde 5: langer Strich durch den Kopf des braunen Wolfs)
	var side := _tall(fig) * 0.45 + 6 * dp
	var mid := foot.y - _tall(fig) * 0.8
	tries.append(Vector2(clampf(foot.x - side - w, 4 * dp, sr.size.x - w - 4 * dp), mid))
	tries.append(Vector2(clampf(foot.x + side, 4 * dp, sr.size.x - w - 4 * dp), mid))
	# nie unter die Füße: dort liegen Ring und Zieldreieck (Prüfer Stand 9: Würfelzeile auf Bertrams Ring)
	for k in range(1, 10):
		tries.append(Vector2(x, top - k * (h + 4 * dp)))
	var y := maxf(4 * dp, top)
	for q in tries:
		if q.y < 4 * dp or q.y + h > sr.size.y - 4 * dp:
			continue
		var free := true
		for b in block:
			if b.intersects(Rect2(q.x, q.y, w, h)):
				free = false
				break
		if free:
			x = q.x
			y = q.y
			break
	var rr := Rect2(x, y, w, h)
	# Strich zum Getroffenen (Prüfer Stand 9: Würfelzeile ohne erkennbaren Bezug), nie durch einen anderen
	var hy := foot.y - _tall(fig) - 6 * dp
	var a: Vector2
	var b2: Vector2
	if rr.end.y < hy:
		a = Vector2(clampf(foot.x, rr.position.x + 4 * dp, rr.end.x - 4 * dp), rr.end.y)
		b2 = Vector2(foot.x, hy)
	elif rr.end.x < foot.x or rr.position.x > foot.x:
		a = Vector2(rr.end.x if rr.end.x < foot.x else rr.position.x, rr.get_center().y)
		b2 = Vector2(foot.x, rr.get_center().y)
	else:
		a = Vector2(foot.x, rr.end.y)
		b2 = a
	var crosses := false
	for bb in bodies:
		if _seg_hits(a, b2, bb.grow(-2 * dp)):
			crosses = true
	if not crosses and a.distance_to(b2) > 2 * dp:
		overlay.draw_line(a, b2, Color(GOLD if helps else TEXT, alpha * 0.7), maxf(1.0, dp), true)
	overlay.draw_rect(rr, Color(0, 0, 0, alpha))
	overlay.draw_rect(rr, Color(GOLD if helps else RIM, alpha * (1.0 if helps else RIM.a)), false, maxf(1.0, dp))
	overlay.draw_string(font, Vector2(x + 8 * dp, y + h * 0.74), txt, HORIZONTAL_ALIGNMENT_LEFT, w - 16 * dp, fs, Color(TEXT, alpha))
