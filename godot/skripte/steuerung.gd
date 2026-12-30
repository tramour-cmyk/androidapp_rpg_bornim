class_name Steuerung
extends CanvasLayer
# 348.6: Bedienung am Handy: Tippen = hingehen, Ziehen = Joystick, zwei Finger = drehen und zoomen;
# Knopf Laufen (131) und Aktionsknopf (215: Ausgaenge nur mit dem Knopf, nicht beim Betreten); Textfeld schwarz-gold;
# oben Ortsname, Windrose, Tag/Nacht, Nah/Fern, Drehen und die Messzeile.

signal tippen(bildpunkt: Vector2)
signal joystick(v: Vector2)            # Laenge 0..1, Bildschirmachsen
signal kneifen(faktor: float, drehung_grad: float)
signal aktion
signal laufen(an: bool)
signal knopf(was: String)
signal gelesen                          # 390: Textfeld zu, die Szene geht weiter (Game.advance)
signal gewaehlt(id: String)             # 390 (Rast): Knopf im Wahlfeld, "" = Weiter
signal knopf_im_text(nr: int)           # 842: Knopf unter der Zeile im Textkasten (spiel.gd _knopf_gewaehlt); 1086: welcher, ab 0
signal knopf_aus                        # 842: „Nicht jetzt“ neben der Wahl (spiel.gd _knopf_ausgelassen)

const GOLD := Color(0.86, 0.68, 0.32)
var JOY := 94.0 * AktionsKnopf.DP            # 131 (alt StickFeel.runAt): im Ring gehen, darueber hinaus laufen; 399.1 nach Bedienung.ring

var finger := {}
var kneif_d := 0.0
var kneif_w := 0.0
var unten := false
var zieht := false
var joy_von := Vector2.ZERO
var joy_v := Vector2.ZERO
var zeichner: Control
var aktion_knopf: AktionsKnopf
var ort_schild: Label                  # wohin der Ausgang fuehrt, neben dem Knopf (alt 215, 254: actionPlace)
var schleich_knopf: AktionsKnopf         # Schleichen (Chef 28.12.), fest über dem Platz des Aktionsknopfs, ob er da ist oder nicht
signal schleichen()                      # getippt; spiel.gd entscheidet
var ausdauer_balken: Ausdauer.Balken      # 399.1 StaminaBar
var ort: Label
var mess: Label
var warnung: Label
var textfeld: PanelContainer
var sprecher: Label                     # 399.1: Name im Kasten, gesperrte Versalien in Gold
var weiter_zeichen: Label               # ▼, blinkt wie alt alle 400 ms
var text_knopf: HBoxContainer           # 842: Knopf im Gespraech unter der Zeile
var knopf_text := ""
var text: Label
var zeilen: Array = []
var ring_lauf := false
var windrose: Windrose
var wahl_grund: ColorRect               # 390 (RestScreen): die Welt gedimmt dahinter, nicht zu beruehren
var wahl_box: VBoxContainer
var wahl_rolle: ScrollContainer
const WAHL_HOEHE := 1500.0
var leiste: Leiste                       # 399.1 Leiste oben wie alt (HudChip)
var oben: VBoxContainer                 # Probeknoepfe (Tag/Nacht, Nah/Fern, Drehen): gibt es im alten Spiel nicht, in Vergleichsbildern aus

func _ready() -> void:
	name = "Steuerung"
	zeichner = Control.new()
	zeichner.set_anchors_preset(Control.PRESET_FULL_RECT)
	zeichner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zeichner.draw.connect(_zeichne_joy)
	add_child(zeichner)
	# 399.1 Leiste oben wie alt (HudChip, Test 132): ueber die ganze Breite; Ortsname, Windrose und Probeknoepfe darunter
	leiste = Leiste.new()
	leiste.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	add_child(leiste)
	var oy := leiste.get_combined_minimum_size().y + 8 * AktionsKnopf.DP
	ort = schild(Vector2(24, oy), 34)
	# 348.6 (Befund 7, „Bornim“ schlecht lesbar): auf dunklem Grund wie HudChip (0xAA000000, Ecken 8 dp)
	var chip := StyleBoxFlat.new()
	chip.bg_color = Color(0, 0, 0, 0.667); chip.set_corner_radius_all(int(8 * AktionsKnopf.DP))
	chip.content_margin_left = 6 * AktionsKnopf.DP; chip.content_margin_right = 6 * AktionsKnopf.DP
	chip.content_margin_top = 3 * AktionsKnopf.DP; chip.content_margin_bottom = 3 * AktionsKnopf.DP
	ort.add_theme_stylebox_override("normal", chip)
	# 624 (Chef 07.11., 17:5x: „ein bisschen größer … sehr kleine Mikroschrift … FPS … Speicherverbrauch“): 14 sp mit der Schriftgroesse
	# des Handys (Stil.SP) statt fest 22 px, bricht innerhalb des Schirms um
	mess = schild(Vector2(24, oy + 60), int(round(14 * Stil.SP)))
	mess.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mess.custom_minimum_size.x = 1080 - 48
	mess.visible = "--messen" in OS.get_cmdline_user_args()   # 399.1: im Spiel nur mit dem Testmodus (Bildrate, Standort), wie alt FrameMeter
	warnung = schild(Vector2(24, oy + 60), int(round(14 * Stil.SP)))     # Testschalter, die Prüfpunkte verfälschen, unter dem Ortsnamen, links der Windrose
	warnung.add_theme_color_override("font_color", Stil.WARN)
	warnung.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warnung.custom_minimum_size.x = 1080 - 48 - Windrose.GROESSE - 32 * AktionsKnopf.DP
	warnung.visible = false
	windrose = Windrose.new()                # 348.6 Runde 11 (Chefrunde 25.10., 11:48): rechts oben, Probeknoepfe darunter
	windrose.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	windrose.position = Vector2(-Windrose.GROESSE - 16 * AktionsKnopf.DP, oy)
	add_child(windrose)
	oben = VBoxContainer.new()
	oben.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	oben.position = Vector2(-300, oy + Windrose.GROESSE + 16 * AktionsKnopf.DP)
	oben.add_theme_constant_override("separation", 12)
	add_child(oben)
	# 500 (Chef 03.11., 07:24): die Probeknoepfe (Tag/Nacht, Nah/Fern, Drehen, Sprache, Tiere) sind weg; Tag/Nacht und Tiere im
	# Testmenue (Reiter „Test“, Welt), Sprache im Hauptmenue, Drehen und Zoomen mit zwei Fingern; „Karte Näher/Normal“ im System bleibt
	# 348.6 (Befund 7): rund mit Zeichen wie alt (76 dp, 22 dp vom Rand), das Schild links daneben (106 dp, 46 dp)
	aktion_knopf = AktionsKnopf.new()
	aktion_knopf.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	aktion_knopf.position = Vector2(-98, -98) * AktionsKnopf.DP
	aktion_knopf.visible = false
	aktion_knopf.pressed.connect(func():
		if textfeld.visible: weiter(); return
		aktion.emit())
	add_child(aktion_knopf)
	ort_schild = Label.new()
	ort_schild.add_theme_font_size_override("font_size", int(14 * AktionsKnopf.DP * 1.15))
	ort_schild.add_theme_color_override("font_color", AktionsKnopf.RAND)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.7); sb.border_color = Color(0.604, 0.506, 0.333); sb.set_border_width_all(int(AktionsKnopf.DP))
	sb.content_margin_left = 8 * AktionsKnopf.DP; sb.content_margin_right = 8 * AktionsKnopf.DP
	sb.content_margin_top = 3 * AktionsKnopf.DP; sb.content_margin_bottom = 3 * AktionsKnopf.DP
	ort_schild.add_theme_stylebox_override("normal", sb)
	ort_schild.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	ort_schild.grow_vertical = Control.GROW_DIRECTION_BEGIN
	ort_schild.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ort_schild.offset_right = -106 * AktionsKnopf.DP; ort_schild.offset_bottom = -46 * AktionsKnopf.DP
	ort_schild.offset_left = ort_schild.offset_right; ort_schild.offset_top = ort_schild.offset_bottom
	ort_schild.visible = false
	add_child(ort_schild)
	# Chef 28.12., 18:43 („es braucht eine feste Position“): ueber dem Aktionsknopf, 58 dp, 31 dp vom Rand, 112 dp von unten; die Renntaste,
	# die dort stand, gibt es nicht mehr
	schleich_knopf = AktionsKnopf.new(58)
	schleich_knopf.setze("SNEAK")
	schleich_knopf.matt = true
	schleich_knopf.visible = false
	schleich_knopf.button_down.connect(func(): if not schleich_knopf.gesperrt: schleichen.emit())
	add_child(schleich_knopf)
	# 399.1 (Chef 14:38 „auch in den Dialogen“): Textkasten wie im alten Spiel (DialogDraft.kt DialogBoxVeil, 42b): ganz schwarz,
	# duenner Goldrand, Sprecher klein, gesperrt, in Versalien und Gold im Kasten, Worte in gebrochenem Weiss, Erzaehltes schraeg,
	# ▼ in Gold blinkt; mindestens 132 dp hoch, waechst mit dem Text nach oben
	textfeld = PanelContainer.new()
	textfeld.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	textfeld.offset_left = 30; textfeld.offset_right = -30; textfeld.offset_bottom = -60
	textfeld.offset_top = textfeld.offset_bottom - 132 * AktionsKnopf.DP
	textfeld.grow_vertical = Control.GROW_DIRECTION_BEGIN
	textfeld.custom_minimum_size.y = 132 * AktionsKnopf.DP
	var tk := Stil.kasten(Color.BLACK, Stil.RIM, 1.0)
	tk.content_margin_left = 18 * AktionsKnopf.DP; tk.content_margin_right = 18 * AktionsKnopf.DP
	tk.content_margin_top = 12 * AktionsKnopf.DP; tk.content_margin_bottom = 16 * AktionsKnopf.DP
	textfeld.add_theme_stylebox_override("panel", tk)
	textfeld.visible = false
	textfeld.gui_input.connect(_text_tippen)
	add_child(textfeld)
	ausdauer_balken = Ausdauer.Balken.new()
	add_child(ausdauer_balken)
	wahl_grund = ColorRect.new()
	wahl_grund.color = Color(0, 0, 0, 0.6)                      # alt 0x99000000
	wahl_grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	wahl_grund.mouse_filter = Control.MOUSE_FILTER_STOP
	wahl_grund.visible = false
	add_child(wahl_grund)
	var wahlfeld := PanelContainer.new()
	wahlfeld.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	wahlfeld.offset_left = 30; wahlfeld.offset_right = -30; wahlfeld.offset_bottom = -60
	wahlfeld.grow_vertical = Control.GROW_DIRECTION_BEGIN
	wahlfeld.add_theme_stylebox_override("panel", rahmen())
	wahl_grund.add_child(wahlfeld)
	wahl_rolle = ScrollContainer.new()     # 390 (Laden): lange Listen rollen, hoechstens WAHL_HOEHE hoch
	wahl_rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	wahlfeld.add_child(wahl_rolle)
	wahl_box = VBoxContainer.new()
	wahl_box.add_theme_constant_override("separation", 14)
	wahl_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wahl_rolle.add_child(wahl_box)
	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", int(6 * AktionsKnopf.DP))
	textfeld.add_child(spalte)
	sprecher = Stil.zeile("", 12, Stil.GOLD, 3.0)
	spalte.add_child(sprecher)
	text = Stil.zeile("", 17, Stil.TEXT, 0.3)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_constant_override("line_spacing", int(4 * Stil.SP))   # Zeilenhoehe 24 sp bei 17 sp
	spalte.add_child(text)
	# 842 (807a A): Knopf im Gespraech (Probe, Kaufen) unter der Zeile, rechts, wie die Knoepfe ohne Kasten (549a: Versalien, hell golden,
	# „›“); erst, wenn die Zeile ganz steht (wie ▼)
	text_knopf = HBoxContainer.new()
	text_knopf.alignment = BoxContainer.ALIGNMENT_END
	text_knopf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_knopf.visible = false
	spalte.add_child(text_knopf)
	# 583 (Abgleich 512b, „Sammel▼“): das ▼ lag unten rechts im Textbereich und damit auf der letzten Zeile; jetzt steht es unter
	# dem Text im unteren Rand des Kastens (16 dp), rechts in den Seitenrand geschoben, und deckt nie ein Wort
	var ecke := Control.new()
	ecke.mouse_filter = Control.MOUSE_FILTER_IGNORE
	textfeld.add_child(ecke)
	weiter_zeichen = Stil.zeile("▼", 12, Stil.GOLD)
	weiter_zeichen.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	weiter_zeichen.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	weiter_zeichen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	weiter_zeichen.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	weiter_zeichen.offset_left = -10 * AktionsKnopf.DP; weiter_zeichen.offset_right = 10 * AktionsKnopf.DP
	weiter_zeichen.offset_top = 0; weiter_zeichen.offset_bottom = 0
	weiter_zeichen.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	weiter_zeichen.grow_vertical = Control.GROW_DIRECTION_END
	ecke.add_child(weiter_zeichen)
	var blinken := Timer.new()
	blinken.wait_time = 0.4
	blinken.autostart = true
	blinken.timeout.connect(func(): weiter_zeichen.modulate.a = 1.0 - weiter_zeichen.modulate.a)
	add_child(blinken)
	richte_ein()
	# 399.4: oben frei, was die Kamera des Handys verdeckt (Rand.gd); der Zeichner des Rings zeichnet, wo der Finger ist, er bleibt
	var r := Rand.oben(get_viewport())
	for c in get_children():
		if c is Control and c != zeichner: Rand.ruecke(c, r)

# 399.1 Bedienung aus dem Menue System (Bedienung.gd): Ring, Seite des Aktionsknopfs (663: nur Touch, kein Steuerkreuz).
# Masse wie alt in dp: Wischen Aktionsknopf 76, 22 vom Rand, Schleichtaste 58, 31 vom Rand, 112 von unten, Schild 106 und 46;
func richte_ein() -> void:
	Bedienung.lade()
	mess.visible = "--messen" in OS.get_cmdline_user_args() or Testmodus.bildrate or Testmodus.standort or Testmodus.klang   # 636 A Klang
	var dp := AktionsKnopf.DP
	var li := Bedienung.links
	JOY = Bedienung.ring_dp() * dp
	var a := 76.0
	aktion_knopf.custom_minimum_size = Vector2(a, a) * dp
	aktion_knopf.size = aktion_knopf.custom_minimum_size
	for c in [aktion_knopf, schleich_knopf]:
		c.set_anchors_preset(Control.PRESET_BOTTOM_LEFT if li else Control.PRESET_BOTTOM_RIGHT)
	an_ecke(aktion_knopf, Vector2(22 if li else -98, -98) * dp)
	an_ecke(schleich_knopf, Vector2(31 if li else -(31 + 58), -(112 + 58)) * dp)
	ort_schild.set_anchors_preset(Control.PRESET_BOTTOM_LEFT if li else Control.PRESET_BOTTOM_RIGHT)
	ort_schild.grow_horizontal = Control.GROW_DIRECTION_END if li else Control.GROW_DIRECTION_BEGIN
	ort_schild.offset_left = 106 * dp if li else -106 * dp
	ort_schild.offset_right = ort_schild.offset_left
	ort_schild.offset_bottom = -46 * dp; ort_schild.offset_top = ort_schild.offset_bottom
	textfeld.offset_bottom = -60.0
	textfeld.offset_top = textfeld.offset_bottom - 132 * dp
	zeige_knoepfe()

# 399.1 (Test 139: „Aktionsbutton … gefehlt“): Lage vom Anker aus. position zaehlt ab der linken oberen Ecke, sobald der Knopf im Baum
# haengt; nach dem ersten Aufbau (Menue zu, Hauptmenue, neues Spiel) lag der Aktionsknopf damit ausserhalb des Schirms
func an_ecke(c: Control, p: Vector2) -> void:
	c.offset_left = p.x; c.offset_top = p.y
	c.offset_right = p.x + c.custom_minimum_size.x; c.offset_bottom = p.y + c.custom_minimum_size.y

# was gerade zu sehen ist: den Aktionsknopf nur mit Angebot
func zeige_knoepfe() -> void:
	var frei := not textfeld.visible and not wahl_grund.visible
	aktion_knopf.matt = false
	aktion_knopf.setze(angebot)
	aktion_knopf.visible = angebot != "" and frei
	schleich_knopf.visible = frei and _schleichen_da
	ort_schild.visible = ort_schild.text != "" and aktion_knopf.visible and frei

var angebot := ""
var _schleichen_da := false

## [an]: der Held hat die Taste; [wirkt]: hier gehen Gegner um, sonst steht sie grau an derselben Stelle (spiel.gd)
func schleichen_da(an: bool, wirkt := true) -> void:
	if an == _schleichen_da and schleich_knopf.gesperrt != wirkt: return
	_schleichen_da = an
	schleich_knopf.gesperrt = not wirkt
	schleich_knopf.queue_redraw()
	zeige_knoepfe()

func schleicht(an: bool) -> void:
	if schleich_knopf.matt == not an: return
	schleich_knopf.matt = not an
	schleich_knopf.queue_redraw()

func rahmen() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0.82)
	s.border_color = GOLD
	s.set_border_width_all(2)
	s.set_content_margin_all(28)
	return s

func schild(p: Vector2, groesse: int) -> Label:
	var l := Label.new()
	l.position = p
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", GOLD)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	add_child(l)
	return l

func knopf_neu(t: String, groesse: Vector2, schrift: int) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = groesse
	b.size = groesse
	b.add_theme_font_size_override("font_size", schrift)
	b.add_theme_color_override("font_color", GOLD)
	b.add_theme_color_override("font_pressed_color", Color(1, 0.9, 0.6))
	for zustand in ["normal", "hover", "focus"]: b.add_theme_stylebox_override(zustand, rahmen_knopf(0.7))
	b.add_theme_stylebox_override("pressed", rahmen_knopf(0.9))
	return b

func rahmen_knopf(a: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, a)
	s.border_color = GOLD
	s.set_border_width_all(2)
	s.set_corner_radius_all(6)
	return s

# ---------------------------------------------------------------- Aktionsknopf, Textfeld
# z: Zeichen wie ActionKind (ENTER, READ, LOOK, TALK, OPEN), "" = nichts; wohin: Name des Ziels oder ""
func biete_an(z: String, wohin: String = "") -> void:
	angebot = z
	ort_schild.text = wohin
	zeige_knoepfe()

func sage(neu: Array) -> void:
	# neu: [{wer?: String, text: String}, ...], eine Zeile je Tippen
	zeilen = neu.duplicate()
	naechste()

func spricht() -> bool: return textfeld.visible

# 490: kurze Notiz oben in der Mitte wie alt (App.kt toast, Game.notices): schwarz mit Goldrand, die naechste ersetzt sie; steht
# so lange wie werte.json „anzeige“ „meldung_ms“, umgebrochen „meldung_lang_ms“, „meldung_abstand_dp“ unter der Leiste
var notiz_feld: PanelContainer
var notiz_bis := 0
## [steht_ms] > 0: so lange statt der üblichen Zeit (Hinweis zu den Ausrufezeichen, spiel.gd schleichen_um)
func kurz(t: String, steht_ms := 0) -> void:
	if notiz_feld == null:
		notiz_feld = PanelContainer.new()
		var k := Stil.kasten(Color.BLACK, Stil.RIM, 1.0)
		k.content_margin_left = 14 * AktionsKnopf.DP; k.content_margin_right = 14 * AktionsKnopf.DP
		k.content_margin_top = 8 * AktionsKnopf.DP; k.content_margin_bottom = 8 * AktionsKnopf.DP
		notiz_feld.add_theme_stylebox_override("panel", k)
		notiz_feld.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := Label.new()
		l.add_theme_font_size_override("font_size", int(16 * Stil.SP))
		l.add_theme_color_override("font_color", Stil.TEXT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		notiz_feld.add_child(l)
		add_child(notiz_feld)
	var lb := notiz_feld.get_child(0) as Label
	lb.text = t
	var anzeige: Dictionary = Brs.lade()["anzeige"]
	var vs := get_viewport().get_visible_rect().size
	notiz_feld.custom_minimum_size = Vector2(0, 0)
	notiz_feld.size = Vector2(0, 0)
	var font := lb.get_theme_font("font")
	var fs := lb.get_theme_font_size("font_size")
	var breit := minf(vs.x * 0.8, font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 4)
	# 550 (Chef 04.11., 00:19: beim ersten Mal ein riesiger Kasten): eine umbrechende Zeile rechnet ihre Hoehe mit der Breite, die sie gerade
	# hat, beim ersten Mal 0 (jedes Wort eine Zeile), danach die der vorigen Notiz. Darum Breite und Hoehe vorher ausmessen und fest setzen;
	# passt der Text in eine Zeile, bricht er nicht um
	var passt := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 4 <= vs.x * 0.8
	lb.autowrap_mode = TextServer.AUTOWRAP_OFF if passt else TextServer.AUTOWRAP_WORD_SMART
	lb.custom_minimum_size = Vector2(breit, 0.0 if passt else font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, breit, fs).y)
	lb.size = lb.custom_minimum_size
	var lege := func():
		if notiz_feld == null: return
		notiz_feld.reset_size()
		notiz_feld.position = Vector2((vs.x - notiz_feld.size.x) / 2, leiste.position.y + leiste.size.y + float(anzeige["meldung_abstand_dp"]) * AktionsKnopf.DP)
		notiz_feld.visible = true
	# bricht er um, kennt die Zeile ihre Hoehe erst nach dem ersten Bild mit der neuen Breite: so lange unsichtbar
	if passt: lege.call()
	else:
		notiz_feld.visible = false
		get_tree().process_frame.connect(lege, CONNECT_ONE_SHOT)
	var dauer := steht_ms if steht_ms > 0 else int(anzeige["meldung_ms" if passt else "meldung_lang_ms"])
	notiz_bis = Time.get_ticks_msec() + dauer
	get_tree().create_timer(dauer / 1000.0 + 0.05).timeout.connect(func(): if Time.get_ticks_msec() >= notiz_bis and notiz_feld: notiz_feld.visible = false)

## steht gerade die kurze Meldung [t] da?
func zeigt_kurz(t: String) -> bool:
	return notiz_feld != null and notiz_feld.visible and (notiz_feld.get_child(0) as Label).text == t

# ---------------------------------------------------------------- Wahlfeld (390, RestScreen): Titel gold, Zeilen darunter,
# je Wahl ein Knopf und darunter matt, was sie tut oder warum nicht; unten „Weiter“
# knoepfe: [{text, info, an, id}]; notiz: Antwort auf die letzte Wahl (Met, kein Gold)
func zeige_wahl(titel: String, zeilen_: Array, knoepfe: Array, weiter_text: String, notiz: String = "") -> void:
	for c in wahl_box.get_children():
		wahl_box.remove_child(c)
		c.queue_free()
	var t := Label.new()
	t.text = titel
	t.add_theme_font_size_override("font_size", 44)
	t.add_theme_color_override("font_color", GOLD)
	wahl_box.add_child(t)
	for z in zeilen_ + ([notiz] if notiz != "" else []):
		if z is Control:   # 399.1 (Laden): fertige Zeilen wie GearDetails
			wahl_box.add_child(z)
			continue
		var l := Label.new()
		l.text = String(z)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 30)
		l.add_theme_color_override("font_color", Color(0.93, 0.88, 0.76))
		wahl_box.add_child(l)
	for k in knoepfe + [{"text": weiter_text, "id": ""}]:
		if k.has("zeile"):   # 399.1 (Anschlagbrett): ein Satz zwischen den Knoepfen, matt mit „matt“
			var zl := Label.new()
			zl.text = String(k["zeile"])
			zl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			zl.add_theme_font_size_override("font_size", 30)
			zl.add_theme_color_override("font_color", Color(0.62, 0.58, 0.50) if k.get("matt", false) else Color(0.93, 0.88, 0.76))
			wahl_box.add_child(zl)
			continue
		if k.has("kopf"):   # Ueberschrift eines Teils (Laden: Vorraete, Brauen, Verkaufen, Zurueckkaufen)
			var kl := Label.new()
			kl.text = String(k["kopf"])
			kl.add_theme_font_size_override("font_size", 34)
			kl.add_theme_color_override("font_color", GOLD)
			wahl_box.add_child(kl)
			continue
		var b := knopf_neu(String(k["text"]), Vector2(0, 96), 32)
		b.disabled = not bool(k.get("an", true))
		if k.has("bild"):   # 399.1 (ShopScreen): das Bild des Dings links im Knopf, Pixel scharf
			b.icon = Kartenreiter.bild(String(k["bild"]))
			b.expand_icon = true
			b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			b.add_theme_constant_override("icon_max_width", 80)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var id := String(k["id"])
		b.pressed.connect(func(): gewaehlt.emit(id))
		wahl_box.add_child(b)
		if k.has("info"):
			var l := Label.new()
			l.text = String(k["info"])
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.add_theme_font_size_override("font_size", 26)
			l.add_theme_color_override("font_color", Color(0.62, 0.58, 0.50))   # Colors.textDim
			wahl_box.add_child(l)
	if unten or zieht:
		unten = false; zieht = false; joy_v = Vector2.ZERO
		joystick.emit(joy_v)
		ring(false)
		zeichner.queue_redraw()
	wahl_grund.visible = true
	zeige_knoepfe()
	_wahl_hoehe.call_deferred()

func _wahl_hoehe() -> void:
	wahl_rolle.custom_minimum_size.y = minf(wahl_box.get_combined_minimum_size().y, WAHL_HOEHE)

func schliesse_wahl() -> void:
	wahl_grund.visible = false
	zeige_knoepfe()
func waehlt() -> bool: return wahl_grund.visible

# 785.19 (alt WorldScreen.kt 123-130, 382-388): der Text erscheint Zeichen für Zeichen, ein Zeichen je 18 ms; ein Tippen, solange er
# noch läuft, zeigt ihn ganz, erst das nächste geht weiter. naechste() selbst (Spiel, Tests) geht immer weiter
const ZEICHEN_MS := 18.0
var schreib_ms := 0.0

func schreibt() -> bool:
	return textfeld.visible and text.visible_characters >= 0 and text.visible_characters < text.get_total_character_count()

# 842: der Knopf steht und laesst sich tippen (Zeile ganz geschrieben)
## trägt die offenen Knopf-Befehle [knoepfe] (spiel.gd knopf_offen) in die Zeile [e] für sage() ein: ihre Aufschriften und, ob
## einer von ihnen das eigene Nein der Wahl ist (Kennzeichen „ablehnung“ am Befehl, aus den Daten; kein Wortvergleich)
static func knoepfe_an(e: Dictionary, knoepfe: Array) -> void:
	if knoepfe.is_empty(): return
	e["knopf"] = knoepfe.map(func(k): return Sprache.t(k["knopf"]))
	if knoepfe.any(func(k) -> bool: return bool(k.get("ablehnung", false))): e["knopf_eigenes_nein"] = true

func knopf_bereit() -> bool: return textfeld.visible and text_knopf.visible and knopf_text != "" and not schreibt()

# 842: Zeile zu ohne weitere Zeilen; die Szene geht weiter (gelesen)
func schliesse_text() -> void:
	zeilen.clear()
	knopf_text = ""
	naechste()

func weiter() -> void:
	if knopf_bereit(): return   # 842: Wahl und „Nicht jetzt“ stehen, einer von beiden schaltet weiter
	if schreibt():
		text.visible_characters = -1
		return
	naechste()

func _process(dt: float) -> void:
	# ▼ erst, wenn der Text ganz steht (alt DialogDraft.kt 65); 842: nicht, solange Wahl und „Nicht jetzt“ stehen (Tippen schaltet dann nicht weiter)
	if weiter_zeichen != null: weiter_zeichen.visible = not schreibt() and not knopf_bereit()
	if text_knopf != null: text_knopf.modulate.a = 0.0 if schreibt() else 1.0   # 842: Platz von Anfang an, nichts springt
	if not schreibt(): return
	schreib_ms += dt * 1000.0
	var n := int(schreib_ms / ZEICHEN_MS)
	text.visible_characters = -1 if n >= text.get_total_character_count() else n

func naechste() -> void:
	if zeilen.is_empty():
		var war := textfeld.visible
		textfeld.visible = false
		zeige_knoepfe()
		if war: gelesen.emit()
		return
	var z: Dictionary = zeilen.pop_front()
	# 390 (Pruefer): ein Finger, der schon lag (Joystick), laeuft nicht weiter und schaltet die Zeile nicht weiter
	if not textfeld.visible and (unten or zieht):
		unten = false; zieht = false; joy_v = Vector2.ZERO
		joystick.emit(joy_v)
		ring(false)
		zeichner.queue_redraw()
	if not textfeld.visible: druck_im_text = false
	sprecher.text = String(z["wer"]).to_upper() if z.has("wer") else ""
	sprecher.visible = z.has("wer")
	text.text = String(z["text"])
	text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING   # Umbruch und Kastenhöhe gleich vom ganzen Text, nichts springt
	text.visible_characters = 0   # 785.19: Zeichen für Zeichen wie alt
	schreib_ms = 0.0
	text.add_theme_font_override("font", Stil.variante(0.3, not z.has("wer")))   # Erzaehltes schraeg wie alt
	var kz = z.get("knopf", "")   # 842; 1086: auch mehrere (Pim: Ueberreden, Gold)
	var knoepfe: Array = kz if kz is Array else ([kz] if String(kz) != "" else [])
	knopf_text = " / ".join(knoepfe.map(func(x): return String(x)))
	for c in text_knopf.get_children():
		text_knopf.remove_child(c)
		c.queue_free()
	if knopf_text != "":
		# 842 zurueck (Chef 12.11., 20:31 „weder ein Abbrechen … sondern es gibt genau eins“; 20:33 „wo ist denn hier weiter?“): neben der
		# Wahl rechts ein zweiter Knopf links, fuer jede Wahl derselbe (Homer [1074.zweit]); er laesst die Wahl aus, das Gespraech laeuft
		# weiter wie beim Weitertippen. Solange beide stehen, schaltet Tippen auf den Text nicht weiter (_tipp_text)
		# Chef 27.12. (Daumen 454514265 bis 454514274, Wahl A): hat die Wahl selbst eine ablehnende Antwort (Lehrmeister „Noch nicht.“),
		# entfällt der Zusatzknopf; die Wahlen stehen wie sonst rechts, die linke Hälfte bleibt leer
		var nein: PanelContainer = null if bool(z.get("knopf_eigenes_nein", false)) else Spielstaende.knopf("neben", Sprache.t({"de": "Nicht jetzt", "en": "Not now"}), func(): if knopf_bereit(): knopf_aus.emit(), true)
		# die Wahl rechts, „Nicht jetzt“ links darunter: nebeneinander passen sie nicht immer (Vorlage 22:43: Pims Wahl und „Nicht
		# jetzt“ in einer Reihe schoben den Kasten rechts aus dem Bild); immer gleich, damit jede Wahl gleich aussieht
		var spalten := VBoxContainer.new()
		spalten.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spalten.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# 1086 (Homer 1085): mehrere Wahlen rechts untereinander, die erste oben
		# 1120 (Chef 13.11., 10:32, Osric: „Kann man die Auswahl nicht auf gleiche Höhe stellen? Warum ist das unterschiedlich hoch?“):
		# „‹ Nicht jetzt“ links auf derselben Höhe wie die (untere) Wahl rechts, wie Abbrechen und Benutzen in der Tasche (1074)
		for i in knoepfe.size():
			var nr := i
			var kn := Spielstaende.knopf("haupt", String(knoepfe[i]), func(): if knopf_bereit(): knopf_im_text.emit(nr))
			kn.size_flags_horizontal = Control.SIZE_SHRINK_END
			if i < knoepfe.size() - 1:
				spalten.add_child(kn)
				continue
			var reihe := Spielstaende.knopfzeile(nein, kn)   # je die halbe Breite wie in der Tasche
			reihe.name = "Reihe"
			if nein != null: nein.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			kn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			# lange Aufschriften (Pims „Schick Pim heim (Überreden)“) schoben den Kasten aus dem Bild (Vorlage 22:43): in der Reihe
			# bricht die Aufschrift um, statt die halbe Breite zu sprengen
			for l2 in kn.find_children("Text", "Label", true, false):
				(l2 as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				(l2 as Label).custom_minimum_size.x = 0.0
				(l2 as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# 1120 (Chef 13.11., 16:52: „Der muss da randrücken ans Größerzeichen.“): die Aufschrift füllt die halbe Breite, steht
				# aber rechtsbündig direkt am Pfeil ›
				(l2 as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			spalten.add_child(reihe)
		text_knopf.add_child(spalten)
	text_knopf.visible = knopf_text != ""
	text_knopf.modulate.a = 0.0
	textfeld.visible = true
	zeige_knoepfe()   # ein Knopf schien durch das Textfeld (Helferbefund 348.6)

# 390 (Pruefer): ein Tippen kommt als Beruehrung und als nachgebildete Maus; nur Beruehrungen zaehlen, je Bild hoechstens eine,
# und nur ein Druck, der bei offenem Textfeld begann
var druck_im_text := false
var letzter_tipp := -1

func _text_tippen(e: InputEvent) -> void:
	if e is InputEventScreenTouch: _tipp_text(e as InputEventScreenTouch)

func _tipp_text(t: InputEventScreenTouch) -> void:
	if knopf_bereit():   # 842: Wahl und „Nicht jetzt“ stehen: nur die Knoepfe, Tippen auf den Text schaltet nicht weiter
		druck_im_text = false
		return
	if t.pressed:
		druck_im_text = true
		return
	if not druck_im_text or Engine.get_process_frames() == letzter_tipp: return
	druck_im_text = false
	letzter_tipp = Engine.get_process_frames()
	weiter()

# 390: Aufschriften neu nach dem Sprachwechsel
func sprache_neu() -> void:
	pass

# ---------------------------------------------------------------- Finger
func _zeichne_joy() -> void:
	if not zieht: return
	zeichner.draw_circle(joy_von, JOY, Color(0, 0, 0, 0.25))
	zeichner.draw_arc(joy_von, JOY, 0, TAU, 48, Color(GOLD, 0.9 if ring_lauf else 0.45), 6 if ring_lauf else 4)   # alt: Ring golden, solange er laeuft
	zeichner.draw_circle(joy_von + joy_v * JOY * 1.15, 46, Color(GOLD, 0.55))

func _unhandled_input(e: InputEvent) -> void:
	if wahl_grund.visible: return
	if textfeld.visible:
		if e is InputEventScreenTouch: _tipp_text(e as InputEventScreenTouch)
		return
	if _maus(e): return
	if e is InputEventScreenTouch:
		var t := e as InputEventScreenTouch
		if t.pressed: finger[t.index] = t.position
		else: finger.erase(t.index)
		if finger.size() >= 2:
			var ks := finger.keys()
			var a: Vector2 = finger[ks[0]]; var b: Vector2 = finger[ks[1]]
			kneif_d = a.distance_to(b); kneif_w = (b - a).angle()
			unten = false; zieht = false; joy_v = Vector2.ZERO
			joystick.emit(joy_v)
		elif t.index == 0:
			if t.pressed:
				unten = true; zieht = false; joy_von = t.position; joy_v = Vector2.ZERO
			else:
				if unten and not zieht: tippen.emit(t.position)
				unten = false; zieht = false; joy_v = Vector2.ZERO
				joystick.emit(joy_v)
				ring(false)
		zeichner.queue_redraw()
	elif e is InputEventScreenDrag:
		var dg := e as InputEventScreenDrag
		finger[dg.index] = dg.position
		if finger.size() >= 2:
			var ks := finger.keys()
			var a: Vector2 = finger[ks[0]]; var b: Vector2 = finger[ks[1]]
			var d := a.distance_to(b); var w := (b - a).angle()
			if kneif_d > 1.0: kneifen.emit(kneif_d / maxf(d, 1.0), rad_to_deg(angle_difference(kneif_w, w)))
			kneif_d = d; kneif_w = w
			return
		if unten and dg.index == 0:
			var d := dg.position - joy_von
			if d.length() > 28: zieht = true
			joy_v = d / (JOY * 1.15)
			if joy_v.length() > 1.0: joy_v = joy_v.normalized()
			if zieht: joystick.emit(joy_v)
			ring(zieht and d.length() > JOY)
			zeichner.queue_redraw()

# 673 A (Chef 08.11., 15:39 „673 ja“): am Rechner zoomt das Mausrad, rechte Maustaste ziehen dreht die Kamera um den Helden; über
# dasselbe Signal wie zwei Finger (kneifen), darum gleiche Grenzen (NAH bis WEIT). Auf dem Handy nichts (Touch erzeugt dort höchstens
# die linke Maustaste, und „mobile“ schaltet ganz ab)
const MAUS_ZOOM := 1.1                   # je Rastung des Mausrads
const MAUS_GRAD_JE_PX := 0.4             # Drehung je Pixel Mausweg, rechte Taste gehalten
var _rechts := false

func _maus(e: InputEvent) -> bool:
	if OS.has_feature("mobile"): return false
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		match mb.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if mb.pressed: kneifen.emit(1.0 / MAUS_ZOOM, 0.0)
				return true
			MOUSE_BUTTON_WHEEL_DOWN:
				if mb.pressed: kneifen.emit(MAUS_ZOOM, 0.0)
				return true
			MOUSE_BUTTON_RIGHT:
				_rechts = mb.pressed
				return true
	elif e is InputEventMouseMotion and _rechts:
		if (e as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_RIGHT == 0:
			_rechts = false
			return false
		kneifen.emit(1.0, (e as InputEventMouseMotion).relative.x * MAUS_GRAD_JE_PX)
		return true
	return false


# Gerannt wird nur über den Ring (Chef 28.12., 18:43; überholt 1421 „Rennen B“)
func ring(an: bool) -> void:
	if an == ring_lauf: return
	ring_lauf = an
	laufen.emit(an)

var standort := ""                       # 399.1 Testmodus „Standort anzeigen“ (PlaceMeter): Karte und Kachel, von spiel.gd

## solange ein Testschalter an ist, der Prüfpunkte verfälscht, sagt es eine Zeile auf der Karte; die Messwerte rücken darunter
func _warne() -> void:
	var w := Testmodus.verfaelscht(Sprache.aktiv() == "de") if Testmodus.ist_an() else ""
	if w == warnung.text: return
	warnung.text = w
	warnung.visible = w != ""
	warnung.size.y = 0.0
	warnung.position.y = ort.position.y + ort.get_combined_minimum_size().y + 2 * AktionsKnopf.DP
	mess.position.y = warnung.position.y + warnung.get_combined_minimum_size().y if warnung.visible else ort.position.y + 60

func messe(times: Array) -> void:
	if Engine.get_process_frames() % 15 == 0: Testmodus.leistung_anwenden(get_tree())   # 1145: Schalter „Messen ohne …“
	if Engine.get_process_frames() % 15 == 0: _warne()
	if not mess.visible or Engine.get_process_frames() % 15 != 0 or times.is_empty(): return
	if not ("--messen" in OS.get_cmdline_user_args() or Testmodus.bildrate):
		mess.text = standort if Testmodus.standort else ""
		_klang_zeilen()
		return
	var s := times.duplicate()
	s.sort()
	var avg := 0.0
	for x in s: avg += x
	avg /= s.size()
	var p95: float = s[int(s.size() * 0.95) - 1] if s.size() > 20 else s[s.size() - 1]
	mess.text = "Bilder/s %d  (Mittel %.1f ms, 95 %% unter %.1f ms)\nSpeicher %.0f MB, Grafik %.0f MB, Zeichenaufrufe %d, Dreiecke %dk" % [
		Engine.get_frames_per_second(), avg * 1000.0, p95 * 1000.0,
		OS.get_static_memory_usage() / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0)]
	# 1145 (Chef 13.11., 14:35, Bilder/s 45 bei 90 Hz): Bildzeit samt Warten auf den Bildschirm ist nicht die Arbeit; Grafik und Rechnen
	# je Bild (vom Grafiktreiber gemessen, 0 wo er es nicht kann), der Takt des Bildschirms und was im Testmenue zum Messen aus ist
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var aus := []
	if Testmodus.ohne_tusche: aus.append("Tusche")
	if Testmodus.ohne_tuschelampen: aus.append("Tusche nach Lampen")
	if Testmodus.ohne_nebel: aus.append("Nebel")
	if Testmodus.ohne_schatten: aus.append("Schatten")
	mess.text += "\nGrafikzeit %.1f ms, Rechenzeit %.1f ms je Bild, Bildschirm %.0f Hz%s" % [RenderingServer.viewport_get_measured_render_time_gpu(vp),
		RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(), DisplayServer.screen_get_refresh_rate(),
		(", aus: " + ", ".join(aus)) if not aus.is_empty() else ""]
	# 1270.6 Messbuild: Stufe, 3D-Aufloesung, Takt und Renderer in jeder kopierten Messung
	mess.text += "\nStufe %s, 3D %d %%, Takt %s, Renderer %s" % [Grafik.name_stufe(Grafik.aktiv, true), roundi(get_tree().root.scaling_3d_scale * 100.0),
		"frei" if Engine.max_fps == 0 else str(Engine.max_fps), Testmodus.renderer_name(RenderingServer.get_current_rendering_method(), true)]
	if Testmodus.standort: mess.text += "\n" + standort
	_klang_zeilen()

# 636 A: Testmodus „Klang“, die letzten Effekte (klang.gd protokoll_zeilen) unter den übrigen Messwerten
func _klang_zeilen() -> void:
	var k := get_node_or_null("/root/Klang")
	if not Testmodus.klang or k == null: return
	mess.text = ("" if mess.text == "" else mess.text + "\n") + "\n".join(k.protokoll_zeilen())
