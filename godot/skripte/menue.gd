class_name Menue
extends Control
# 399.1 Menue wie im alten Spiel (MenuScreen.kt MenuBody; Test 132, Chef 16:09: „Gold … Trefferpunkte … Taschen … weiß ich alles
# nicht … es gibt ja kein Menü und nichts“): oben gross der Name des Reiters in gesperrten Goldversalien, darunter die Reiter, im
# Kasten der Inhalt, unten „Schließen“. Die Leiste (Tasche) oeffnet es, das Spiel steht so lange. Reiter wie alt:
# - Held (HeroTab, 870.4 nach BRS): der Held auf dem Drehteller, Name, Volk · Herkunft, Heldenstufe und Gold; Leben, Mana, Erfahrung
#   als Balken; Schutzwert, Schaden, Kritisch; die sechs Grundwerte mit Erklaerung; Fertigkeiten (762) und Volksmerkmal.
# - Tasche (BagTab): Vorraete mit Gold zuerst, Dinge mit Anzahl; Ausruestung in der Tasche nach Seltenheit.
#   Antippen (BagTab): Traenke, Essen, Ausdauertrank und Leuchtfunke benutzen (Game.useItemOutside), Ausruestung anlegen,
#   wegwerfen (mit Rueckfrage und Haendlerpreis).
# - Ausruestung (GearTab): Plaetze links und rechts des Helden (PaperDoll), Antippen legt ab, wechselt oder waehlt aus der Tasche,
#   was passt; darunter die Kampfwerte.
# - System (SystemSigns, 425): Zeichen wie alt, Gedrueckthalten erklaert; Spiel, Kampf, Bedienung; Lautstaerke (399.3.1), Helligkeit;
#   Siege, Geraet.
# - Karte (MapTab, 62): kartenreiter.gd.
# - Test (TestTab, nur im Testmodus, 399.1): testmodus.gd.
# - Chronik (ChronicleTab): Hauptauftrag in Gold, Auftraege der Geschichte, Nebenauftraege vom Brett, Erledigt zum Aufklappen, „Bisher geschehen“.
# Noch nicht wie alt: in der Chronik Ankunft und Morgenandacht ansehen; im System die MARS-Probe (Jerry); Bilder der Dinge;
# Fackel im Dunkeln.

signal zu
signal speichern                   # 399.1 System: die Welt haelt den Stand fest (spiel.gd speichere)
signal sprache                     # die Welt wechselt die Sprache (spiel.gd sprache_wechseln)
signal hauptmenue                  # speichern und zum Hauptmenue (spiel.gd)
signal ueber                       # 399.1 „Über“: wie hauptmenue, dort gleich „Über das Spiel“
signal ankunft                     # 399.1 Chronik: die Ankunft (Intro) noch einmal ansehen (spiel.gd zwischenbild)
signal andacht                     # 537 Chronik: die Morgenandacht (Tempelszene, 68) nach Kapitel 1 noch einmal ansehen
signal test(was: String, mit: Array)   # 399.1 Reiter „Test“: teleport, kapitelende, kampf, probe (spiel.gd test_tat)

const DP := AktionsKnopf.DP
const BLAU := Color("82aaf2")      # gearBlue auf Schwarz (Veil.of rare)
const GRUEN := Color("86c46e")     # Veil.good: geplante Werte
const SELTEN := {"COMMON": "bdb6a8", "UNCOMMON": "86c46e", "RARE": "82aaf2", "VERY_RARE": "bc8ef2", "EPIC": "f29e50", "DIVINE": "eac650"}

var hw: BrsHeld
var z: Zustand
var reiter := "held"
var ort := {}                      # 399.1 Karte: wo der Held steht (spiel.gd platz)
var kopf: Label
var leiste: HBoxContainer
var inhalt: VBoxContainer
var rolle: ScrollContainer
var rest: Control   # unter dem Fuss die Luecke, die folge_inhalt frei laesst (nicht bei der Karte)
var bisher := false               # Chronik: „Bisher geschehen“ statt Auftraege
var bestiar := false              # 4.4.2 Chronik: Bestiarium (bestiarium.gd); Reiter, zugeklappte Gebiete, offene Figur
var bestiar_reiter := "monster"
var bestiar_zu := {}
var bestiar_figur := ""
var erledigt_auf := false
var karte_direkt := false         # 528 (86.2, vm.mapDirect): vom Kartenzeichen geoeffnet; der Reiter Karte noch einmal schliesst
var meldung_: Label                # 399.1: was Benutzen, Anlegen, Wegwerfen sagt (alt vm.toast), drei Sekunden
var wuerfel := func(n: int, w: int) -> int:
	var t := 0
	for i in n: t += randi_range(1, w)
	return t

func _init(h: BrsHeld, zu_: Zustand) -> void:
	hw = h; z = zu_
	name = "Menue"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Rand.ruecke(self, Rand.oben(get_viewport()))   # 399.4: unter der Kamera des Handys
	Zurueck.melde(self, func(): zurueck_taste())   # 416.1: Android-Zurück wie „Schließen“; Viktor: in der Auswahl erst die Auswahl beenden
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var rand := MarginContainer.new()
	rand.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# 630 (549a „Schirm“): Seitenrand 24 dp, Titel oben in derselben Hoehe wie jeder Schirm (OBEN_DP)
	for s in ["left", "right"]: rand.add_theme_constant_override("margin_" + s, int(24 * DP))
	rand.add_theme_constant_override("margin_top", int(Spielstaende.OBEN_DP * DP)); rand.add_theme_constant_override("margin_bottom", int(12 * DP))
	add_child(rand)
	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", int(10 * DP))
	rand.add_child(spalte)
	kopf = Stil.zeile("", 22, Stil.GOLD, 3.0)   # 630 (549a): Titel eines Schirms 22 sp Versalien gesperrt in Gold, darunter die Zierlinie
	kopf.name = "Titel"
	kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spalte.add_child(kopf)
	spalte.add_child(Spielstaende.zier())
	leiste = HBoxContainer.new()
	leiste.add_theme_constant_override("separation", int(6 * DP))
	spalte.add_child(leiste)
	meldung_ = Stil.txt("", 15, Stil.BRIGHT)
	meldung_.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meldung_.visible = false
	spalte.add_child(meldung_)
	rolle = ScrollContainer.new()
	rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolle.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	rolle.size_flags_vertical = Control.SIZE_EXPAND_FILL   # 630: ohne Kasten (549a)
	spalte.add_child(rolle)
	inhalt = VBoxContainer.new()
	inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inhalt.add_theme_constant_override("separation", 0)
	rolle.add_child(inhalt)
	# 618 (Chef 07.11., 22:21: „Zurück für alles“): was ins Spiel zurueckfuehrt, heisst „Zurück“ wie die Zurueck-Taste von Android
	spalte.add_child(Spielstaende.linie())   # 630 (549a): schlichte Linie, darunter „‹ ZURÜCK“ links
	fuss_box = VBoxContainer.new()   # Viktor: in der Auswahl stehen hier „‹ ABBRECHEN“ und „× WEGWERFEN (n)“
	fuss_box.name = "Fuss"
	fuss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spalte.add_child(fuss_box)
	# Nacht 22.12. (Chef: „‚Zurück‘ direkt unter den Inhalt“; Leitfaden „Lage“, 557a B): der Fuss folgt dem Inhalt, fest unten nur,
	# wenn der Reiter rollt
	Spielstaende.folge_inhalt(spalte, rolle, inhalt)
	rest = spalte.get_node("Rest")
	baue()

var _gebaut := ""   # der Reiter, den baue() zuletzt zeigte

# Nacht 22.12. (Leitfaden „Aufbau“ 4: „eine, nicht doppelt unter der letzten Listenzeile“): seit „‹ ZURÜCK“ dem Inhalt folgt, stand eine
# Linie am Ende der Liste direkt über der Linie vor dem Fuss; die am Ende der Liste (hinter Luecken) bleibt darum verborgen
func linie_am_ende_weg() -> void:
	var c: Node = inhalt
	while c != null and c.get_child_count() > 0:
		var letzte: Node = null
		for k in c.get_children():
			if k is Control and (k as Control).visible and not (k.get_class() == "Control" and k.get_child_count() == 0): letzte = k
		if letzte is ColorRect and (letzte as ColorRect).color == Stil.RIM:
			(letzte as ColorRect).visible = false
			return
		c = letzte if letzte is VBoxContainer else null

func baue() -> void:
	# 425 (Pruefer 01.11.: Bildrate und Standort oben abgeschnitten): ein anderer Reiter beginnt oben wie alt (je Tab ein eigener
	# Rollzustand); nur derselbe Reiter behaelt nach Antippen seine Stelle
	var y := rolle.scroll_vertical if reiter == _gebaut else 0
	_gebaut = reiter
	kopf.text = wort(reiter).to_upper().replace("ß", "SS")
	for c in leiste.get_children():
		leiste.remove_child(c)
		c.queue_free()
	# 399.1: Reiter als Zeichen wie alt (TabSign, 60j); Woerter passten zu viert nicht in die Breite
	for r in ["held"] + (["fertigkeiten"] if not brs_fertigkeiten().is_empty() else []) + ["tasche", "ausruestung", "karte", "chronik", "system"] + (["test"] if Testmodus.ist_an() else []):   # 399.1 wie alt Tab.TEST
		var stern: bool = r == "chronik" and reiter != "chronik" and Chronik.frisch(z)   # 870.4: keine Attributspunkte mehr
		leiste.add_child(Reiterzeichen.knopf(r, wort(r), func(): tippe_reiter(r), r == reiter, stern))
	for c in inhalt.get_children():
		inhalt.remove_child(c)
		c.queue_free()
	# die Karte nimmt wie bisher den ganzen Platz bis zum Fuss (sie schiebt und zoomt selbst); jeder andere Reiter: Fuss am Inhalt
	rolle.size_flags_vertical = Control.SIZE_EXPAND_FILL if reiter == "karte" else Control.SIZE_FILL
	rest.visible = reiter != "karte"
	match reiter:
		"held": held()
		"fertigkeiten": fertigkeiten_reiter()
		"tasche": tasche()
		"ausruestung": ausruestung()
		"chronik": chronik()
		"karte": inhalt.add_child(Kartenreiter.new(z, ort, rolle.size.y, func(): reiter = "chronik"; baue()))
		"test": Testmodus.reiter(self)
		_: system()
	linie_am_ende_weg()
	fuss_neu()
	# die Karte schiebt und zoomt selbst, der Kasten rollt dann nicht
	rolle.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if reiter == "karte" else ScrollContainer.SCROLL_MODE_SHOW_NEVER
	await get_tree().process_frame
	rolle.scroll_vertical = y

const CHRONIK := {"de": "Chronik", "en": "Chronicle"}   # MenuScreen.kt labels
const KARTE := {"de": "Karte", "en": "Map"}
const WORT := {"held": "hero", "tasche": "bag", "ausruestung": "equipment", "system": "system"}

# 528 (MenuScreen.kt 122–126): die Karte, vom Kartenzeichen geoeffnet, noch einmal angetippt: gleich zurueck ins Spiel
func tippe_reiter(r: String) -> void:
	if karte_direkt and r == "karte" and reiter == "karte":
		zu.emit()
		return
	if r != "karte": karte_direkt = false
	auswahl = false; gewaehlt.clear()
	reiter = r; schliesse_erklaerung(); baue()

func wort(r: String) -> String:
	if r == "chronik": return Sprache.t(CHRONIK)
	if r == "karte": return Sprache.t(KARTE)
	if r == "test": return "Test"
	if r == "fertigkeiten": return "Fertigkeiten" if Sprache.aktiv() == "de" else "Skills"
	return Sprache.u(WORT[r])

func meldung(t: String) -> void:
	if t == "": return
	meldung_.text = t
	meldung_.visible = true
	var mein := t
	var schwach: WeakRef = weakref(meldung_)   # 574: wie Hauptmenue.hinweis, das Menue kann vorher zu sein
	get_tree().create_timer(3.0, true).timeout.connect(func():
		var f = schwach.get_ref()
		if f != null and f.text == mein: f.visible = false)

func zeile(t: String, sp: float, farbe := Stil.TEXT, fett := false) -> Label:
	var l := Stil.txt(t, sp, farbe, fett)
	inhalt.add_child(l)
	return l

func luecke(dp: float) -> void: inhalt.add_child(Stil.luecke(dp))

# LabeledBar: Wort 36 dp, Balken, Wert 96 dp
func balken(wort: String, wert: int, hoechst: int, farbe: Color, text := "") -> void:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", int(8 * DP))
	r.name = "Balken_" + wort   # 1448 A (Chef 16.11., 14:47): kein Wort vor dem Balken, Balken gleich lang und bündig, dahinter die Zahl
	var b := Leiste.Balken.new()
	b.custom_minimum_size = Vector2(0, 10 * DP)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.anteil = float(wert) / maxf(1.0, float(hoechst)); b.farbe = farbe
	r.add_child(b)
	var v := Stil.txt(text if text != "" else "%d / %d" % [wert, hoechst], 14)
	v.size_flags_horizontal = Control.SIZE_FILL
	v.custom_minimum_size.x = 96 * DP
	r.add_child(v)
	inhalt.add_child(r)

# ---------------------------------------------------------------- Held (HeroTab)
# 870.4 (LISTE-UMZUG-BRS.md Schritt 4): der Held nach BRS: Name, Volk · Herkunft, Heldenstufe und Gold; Leben, Mana, Erfahrung nach
# BRS (Brs.bedarf); Schutzwert, Schaden, Kritisch; die sechs Grundwerte (in Kapitel 1 fest, 870a 4), antippbar mit Erklaerung
# ([870.14.wert.…]); Fertigkeiten (762), Volksmerkmal. Keine Klasse, keine Attributspunkte, kein Uebungsbonus mehr.
func held() -> void:
	var de := Sprache.aktiv() == "de"
	var oben := HBoxContainer.new()
	oben.add_theme_constant_override("separation", int(10 * DP))
	oben.add_child(Drehteller.new(HeldFigur.wahl(hw, z)))
	var wer := VBoxContainer.new()
	wer.add_theme_constant_override("separation", 0)
	wer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wer.add_child(Stil.zeile(hw.name.to_upper(), 14, Stil.GOLD, 3.0))   # MenuHead
	wer.add_child(Stil.txt("%s · %s" % [ErschaffungBrs.volk_name(hw.volk), ErschaffungBrs.herkunft_name(hw.herkunft)], 15))
	wer.add_child(Stil.txt("%s   %s: %d" % [ErschaffungBrs.heldenstufe(hw.stufe), Sprache.u("gold"), z.gold], 15, Stil.TEXT, true))   # 584: MenuScreen.kt 586
	oben.add_child(wer)
	inhalt.add_child(oben)
	luecke(8)
	var anteil := float(hw.leben) / maxf(1.0, float(hw.max_leben()))
	balken(Sprache.u("hp"), hw.leben, hw.max_leben(), Leiste.HP_GRUEN if anteil > 0.5 else (Leiste.HP_GELB if anteil > 0.2 else Leiste.ROT))
	if hw.max_mana() > 0: balken(Sprache.u("sp"), hw.mana, hw.max_mana(), Leiste.BLAU)
	var st := z.stufe_brs()
	if int(st["stufe"]) >= Brs.hoechste_stufe():
		# 528 (MenuScreen.kt 594–601, Story.capped): auf der hoechsten Stufe des Kapitels gibt es keine Erfahrung mehr; der Balken voll
		balken(Sprache.u("xp"), 1, 1, Leiste.GOLD_HELL, ("St. " if de else "Lv ") + str(hw.stufe))   # 1448 A: bei Erfahrung die Stufe
		var satz := zeile("Höchststufe für Kapitel 1 erreicht. In diesem Kapitel gibt es keine weiteren EP; Kämpfe lohnen sich weiter für Beute und Ausrüstung." if de
			else "Maximum level for Chapter 1 reached. No more XP this chapter; fights still pay off in loot and gear.", 13, Stil.DIM)
		satz.name = "Hoechststufe"
	else:
		var bis := roundi(Brs.bedarf(int(st["stufe"])))
		balken(Sprache.u("xp"), int(st["ep"]), bis, Leiste.GOLD_HELL, ("St. " if de else "Lv ") + str(hw.stufe))   # 1448 A: bei Erfahrung die Stufe
	luecke(8)
	zeile("%s %d   %s %d   %s %d %%" % [KAMPFWERT["schutz"][0 if de else 1], hw.schutzwert(), KAMPFWERT["schaden"][0 if de else 1], schaden_mit_pfeil(hw.waffe()),
		KAMPFWERT["krit"][0 if de else 1], hw.krit_prozent()], 15, Stil.TEXT, true)   # 584: MenuScreen.kt 605
	if hw.waffe() != null: zeile(Beute.name(hw.waffe()), 14, Stil.DIM)
	luecke(10)
	zustaende_kurz()
	zeile("Tippe auf einen Grundwert, um zu sehen, was er bringt." if de else "Tap an attribute to see what it does.", Stil.KLEIN_SP, Stil.DIM)
	# jeder Name behält seine ganze Breite (große Systemschrift: „Wahrnehm…“, obwohl rechts Platz war; Bello 27.12.): die Spalte der
	# Namen ist mindestens so breit wie der längste samt Abstand zum Wert; reicht ihr Drittel der Zeile, bleibt alles, wo es war
	var namen_breit := 0.0
	for g in BrsHeld.grundwerte():
		var probe := Stil.txt(ErschaffungBrs.tx(ErschaffungBrs.GRUNDWERT[g]), 16)
		namen_breit = maxf(namen_breit, ceilf(probe.get_theme_font("font").get_string_size(probe.text, HORIZONTAL_ALIGNMENT_LEFT, -1, probe.get_theme_font_size("font_size")).x) + 6 * DP)
		probe.free()
	for g in BrsHeld.grundwerte():
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 0)
		var n := Stil.txt(ErschaffungBrs.tx(ErschaffungBrs.GRUNDWERT[g]), 16)
		n.autowrap_mode = TextServer.AUTOWRAP_OFF
		n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		n.custom_minimum_size.x = namen_breit
		n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(n)
		tippbar(n, func(): erklaere(g))
		var l := Stil.txt(str(hw.wert(g)), 16, Stil.TEXT, true)   # 584: Wert fett wie alt (MenuScreen.kt 632)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.custom_minimum_size.x = 56 * DP
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(l)
		# 785.1 (MenuScreen.kt 633–637): der Anteil der Ausruestung am Wert blau daneben; ohne Stern, seit 644b A gibt es keinen Deckel
		var plus := hw.ausruestungs_bonus(g)
		var b := Stil.txt(("%+d" % plus) if plus != 0 else "", 14, BLAU, true)
		b.name = "Ausruestung_" + String(g)
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		b.custom_minimum_size.x = 30 * DP
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)
		inhalt.add_child(r)
	# 785.1 (MenuScreen.kt 650–651): Satz zur Farbe wie alt; der Satz zur Obergrenze entfaellt (644b A, Chef 12.11., 13:40: kein Deckel)
	if BrsHeld.grundwerte().any(func(g): return hw.ausruestungs_bonus(String(g)) != 0):
		zeile("Blau: Bonus durch Ausrüstung (im Wert enthalten)" if de else "Blue: bonus from gear (included in the score)", 12, BLAU).name = "Ausruestung_Satz"
	luecke(10)
	fertigkeiten_kurz()
	if hw.merkmal() != "": zeile(hw.merkmal() if de else String(ErschaffungBrs.ERKLAER["volk"].get(hw.volk, {}).get("en", hw.merkmal())).get_slice(":", 0), 14, Stil.GOLD)   # Fulda 22.12.: englisch aus [954.1.volk.…]

# 764 (Chef 09.11., 14:49: „wenn ich ins Menü gehe auf mein Held, sollte das da auch angezeigt werden und vor allem auch gegebenenfalls
# mit Erklärung“): die Zustände, die gerade in der Leiste stehen, mit dem Schild wie dort und dem Satz, was sie bewirken
# ([870.14.zustand.*], Mars.STATUS_DESC, derselbe Satz wie beim Tipp auf das Schild im Kampf); ohne Zustand nichts
func zustaende_kurz() -> void:
	var de := Sprache.aktiv() == "de"
	var zd: Dictionary = BrsHeld.daten().get("zustaende", {})
	var Mars = load("res://regeln/mars.gd")
	var welche := []
	for st in zd:   # wie Leiste: Reihenfolge Status.entries, betrunken bis zur Rast
		if int(z.leiden.get(st, 0)) > 0 or (st == "DRUNK" and z.betrunken()): welche.append(st)
	if welche.is_empty(): return
	gruppe("Zustände" if de else "Afflictions")   # [870.15.zustaende]
	for st in welche:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", int(8 * DP))
		var k := PanelContainer.new()
		var s := StyleBoxFlat.new()
		s.bg_color = Color(String(zd[st]["farbe"])); s.set_corner_radius_all(int(3 * DP))
		s.content_margin_left = 4 * DP; s.content_margin_right = 4 * DP
		k.add_theme_stylebox_override("panel", s)
		k.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		# t282.12 (Chef 13.11., 10:25, Bild: „Betrunken“ senkrecht, ein Buchstabe je Zeile): Stil.txt bricht um und dehnt sich, neben dem
		# ebenso dehnbaren Satz blieb dem Schild nur die Mindestbreite eines Buchstabens. Das Wort steht jetzt in einer Zeile, das Schild
		# so breit wie das Wort, der Satz nimmt den Rest und bricht dort um
		var kw := Stil.txt(Sprache.t(zd[st]["kurz"]), 13, Color.WHITE)
		kw.autowrap_mode = TextServer.AUTOWRAP_OFF
		kw.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		kw.name = "Schild_" + String(st)
		k.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		k.add_child(kw)
		r.add_child(k)
		var d: Array = Mars.STATUS_DESC.get(st, ["", ""])
		var t := Stil.txt(String(d[0 if de else 1]), 14, Stil.TEXT)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(t)
		inhalt.add_child(r)
		luecke(4)
	luecke(6)

const KAMPFTEMPO := [["Ruhig", "Normal", "Schnell", "Sehr schnell"], ["Calm", "Normal", "Fast", "Very fast"]]   # 1020.2 C: das vierte nur im Testmodus

# 870.14 (STORY-BRS-HELD.md „Kampfwerte“): Woerter der Kampfwerte, deutsch und englisch
const KAMPFWERT := {"leben": ["Leben", "Life"], "mana": ["Mana", "Mana"], "ausdauer": ["Ausdauer", "Stamina"], "schutz": ["Schutzwert", "Protection"],
	"schaden": ["Schaden", "Damage"], "krit": ["Kritisch", "Critical"]}

# 762 (Chef 09.11., 14:49): die Fertigkeiten des Helden nach BRS mit Wert, Rang und dem Weg bis zum Ende des Rangs; Raenge und
# Grenzen aus dem Handbuch [423.rang] (Anfaenger bis 24, Geselle bis 49, Meister bis 74, Grossmeister bis 100). Chef 20:59 (Rat
# Sokrates): eigener Reiter „Fertigkeiten“ neben Held, weil es 37 werden (BRS Abschnitt 3); dort nach den acht Gruppen, die
# geuebten mit Rang, Wert und Balken, die noch ungeuebten matt als Namen. Im Heldenreiter nur die drei hoechsten mit Sprung zum
# Reiter. Alte Spielstaende ohne BRS-Held zeigen weder Reiter noch Abschnitt. Steigen durch Tun (471) liest dieselbe Quelle.
const RAENGE := [[24, "Anfänger", "Novice"], [49, "Geselle", "Journeyman"], [74, "Meister", "Master"], [100, "Großmeister", "Grandmaster"]]

static func rang_von(wert: int) -> Array:
	for r in RAENGE:
		if wert <= int(r[0]): return r
	return RAENGE[RAENGE.size() - 1]

## Name -> Wert der Fertigkeiten, die der Held hat (einzige Stelle, die den Spielstand liest)
func brs_fertigkeiten() -> Dictionary:
	return (z.brs.get("fertigkeiten", {}) as Dictionary) if z != null and z.brs is Dictionary else {}

func _nach_wert(f: Dictionary) -> Array:
	var namen := f.keys()
	namen.sort_custom(func(a, b): return int(f[a]) > int(f[b]) or (int(f[a]) == int(f[b]) and String(a) < String(b)))
	return namen

## eine Fertigkeit: Name links, Rang und Wert rechts in Gold, darunter der Weg bis zum Ende des Rangs
func fertigkeit_zeile(n: String, w: int) -> void:
	var de := Sprache.aktiv() == "de"
	var r := rang_von(w)
	var unten := 0
	var i := RAENGE.find(r)
	if i > 0: unten = int(RAENGE[i - 1][0])
	var z1 := HBoxContainer.new()
	z1.add_theme_constant_override("separation", int(8 * DP))
	var l := Stil.txt(ErschaffungBrs.fert_name(n), 15)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	z1.add_child(l)
	var rw := Stil.txt("%s  %d" % [String(r[1] if de else r[2]), w], 15, Stil.GOLD)
	rw.autowrap_mode = TextServer.AUTOWRAP_OFF
	rw.size_flags_horizontal = Control.SIZE_FILL
	z1.add_child(rw)
	z1.name = "Fert_" + n
	if ErschaffungBrs.erklaerung("fert", n) != "": tippbar(z1, func(): erklaere_fert(n))   # 785.2
	inhalt.add_child(z1)
	var b := Leiste.Balken.new()
	b.custom_minimum_size = Vector2(0, 6 * DP)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.anteil = float(w - unten) / maxf(1.0, float(int(r[0]) - unten))
	b.farbe = Leiste.GOLD_HELL
	inhalt.add_child(b)
	luecke(4)

## 785.2 (alt Satz je Faehigkeit, MenuScreen.kt 692): Antippen einer Fertigkeit zeigt im Erklaerfenster, was sie tut, mit demselben
## Satz wie in der Erschaffung ([954.1.fert.…], mit [954.1.spaeter], wo sie noch nicht wirkt)
func erklaere_fert(n: String) -> void:
	erklaere_zeichen(ErschaffungBrs.fert_name(n), ErschaffungBrs.erklaerung("fert", n, String(Flicken.w()["herkunft"])))   # K1-141: im Spiel flickt jeder, also für alle der Satz des Lehrlings

## Heldenreiter: die drei hoechsten, darunter der Sprung zum Reiter „Fertigkeiten“
func fertigkeiten_kurz() -> void:
	var f := brs_fertigkeiten()
	if f.is_empty(): return
	zeile(wort("fertigkeiten").to_upper(), 14, Stil.GOLD).add_theme_font_override("font", Stil.variante(3.0))   # MenuHead
	var namen := _nach_wert(f)
	for n in namen.slice(0, 3): fertigkeit_zeile(String(n), int(f[n]))
	inhalt.add_child(Spielstaende.knopf("neben", wort("fertigkeiten"), func(): tippe_reiter("fertigkeiten")))   # 549a: Wort statt Kasten
	luecke(10)

## Reiter „Fertigkeiten“: je Gruppe (Reihenfolge der Datei) erst die geuebten nach Wert, dann die uebrigen matt
func fertigkeiten_reiter() -> void:
	var f := brs_fertigkeiten()
	var gruppen: Dictionary = BrsHeld.e().get("fertigkeiten", {})
	var nein: Array = BrsHeld.e().get("im_menue_verborgen", [])   # nicht „nicht_waehlbar“: was nur die Erschaffung sperrt, bleibt hier stehen (Chef 28.12.)
	var erst := true
	for gr in BrsHeld.ohne_info(gruppen):
		var alle: Array = gruppen[gr]
		var hat := {}
		for n in alle:
			if f.has(n): hat[n] = f[n]
		var rest := alle.filter(func(n): return not f.has(n) and not nein.has(n))
		if hat.is_empty() and rest.is_empty(): continue
		if not erst:   # 549a: Zwischenueberschriften durch eine schlichte Linie getrennt
			luecke(2); inhalt.add_child(Spielstaende.linie()); luecke(2)
		erst = false
		var offen := gruppe_offen(gr, not hat.is_empty())
		inhalt.add_child(gruppen_kopf(gr, hat.size(), hat.size() + rest.size(), offen))
		if not offen: continue
		luecke(2)
		for n in _nach_wert(hat): fertigkeit_zeile(String(n), int(hat[n]))
		if not rest.is_empty():   # 785.2: je Name antippbar, sonst wie die Zeile „a, b, c“
			var fl := HFlowContainer.new()
			fl.add_theme_constant_override("h_separation", int(5 * DP))
			fl.add_theme_constant_override("v_separation", 0)
			for k in rest.size():
				var rn := String(rest[k])
				var m := Stil.txt(ErschaffungBrs.fert_name(rn) + ("," if k < rest.size() - 1 else ""), 14, Stil.DIM)
				m.autowrap_mode = TextServer.AUTOWRAP_OFF
				m.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				m.name = "Fert_" + rn
				if ErschaffungBrs.erklaerung("fert", rn) != "": tippbar(m, func(): erklaere_fert(rn))
				fl.add_child(m)
			inhalt.add_child(fl)
		luecke(6)

## 762 (Chef 21:25 Idee, 21:33 „Ja.“, Votum Sokrates): Gruppen ein- und aufklappbar; ohne Umklappen offen, wer schon etwas kann,
## zu, wer nichts kann; was der Spieler umklappt, bleibt gemerkt (Bedienung, ueber Neustarts)
static func gruppe_offen(gr: String, vorgabe: bool) -> bool:
	Bedienung.lade()
	return bool(Bedienung.fert_gruppen.get(gr, vorgabe))

func klappe_gruppe(gr: String, offen: bool) -> void:
	Bedienung.fert_gruppen[gr] = not offen
	Bedienung.speichere()
	baue()

## Kopf einer Gruppe als ganze Zeile zum Antippen (48 dp): Name in Goldversalien, rechts „geuebt/alle“ matt und der Winkel wie bei
## den Lizenzen (585): zu nach rechts, offen nach unten
func gruppen_kopf(gr: String, geuebt: int, alle: int, offen: bool) -> Control:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.custom_minimum_size.y = 48 * DP
	h.add_theme_constant_override("separation", int(10 * DP))
	var l := Stil.txt(ErschaffungBrs.tx(ErschaffungBrs.GRUPPE.get(gr, {"de": gr, "en": gr})).to_upper(), 14, Stil.GOLD)
	l.add_theme_font_override("font", Stil.variante(3.0))   # MenuHead
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(l)
	var a := Stil.txt("%d/%d" % [geuebt, alle], 14, Stil.GOLD if geuebt > 0 else Stil.DIM)
	a.autowrap_mode = TextServer.AUTOWRAP_OFF
	a.size_flags_horizontal = Control.SIZE_SHRINK_END
	a.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(a)
	# der Winkel in einer Huelle ohne Container: HBoxContainer setzt die Drehung seiner Kinder beim Anordnen auf 0 zurueck
	var pf := Spielstaende.pfeil(Stil.GOLD, false)
	pf.name = "Winkel"
	var hl := Control.new()
	hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hl.custom_minimum_size = Vector2(16 * DP, 16 * DP)
	hl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pf.size = pf.custom_minimum_size
	pf.pivot_offset = pf.size / 2
	pf.position = (hl.custom_minimum_size - pf.size) / 2
	pf.rotation = PI / 2 if offen else 0.0
	hl.add_child(pf)
	h.add_child(hl)
	var k := Spielstaende.tippbar(h, func(): klappe_gruppe(gr, offen))
	k.name = "Gruppe_" + gr
	return k

# 870.4 ([870.14.wert.…], STORY-BRS-HELD.md): was ein Grundwert bringt, mit den Zahlen der Regelwerte. Bauregel: nur Zeilen, deren
# Wirkung im Code steht. 989 (Homer 1008, nach 952 D): kritisch je Waffengruppe und Schule (werte.json „kritisch“) ohne Zahl, die
# Aussicht mit der Hauptwaffe zeigen die Kampfwerte; Zauberschaden Evokation aus Verstand, Heilmagie aus Wille. Ruhen ohne Wirkung:
# Gewandtheit „Flächenwirkungen“, Wille „Furcht und Zauber“, Verstand „Wissen“ (kennt_schwaechen ruft nur der Test) und „Handwerk“;
# 963: Zähigkeit ohne Krankheit, Wahrnehmung nur Kraut (Laden.kraut_chance). 1017 (Homer 1015): „Wurfwaffen“ seit dem Wurfmesser (28.12.)
const WERT_KOPF := ["Wert %d", "Value %d"]
const WERT_TEXT := {
	"kraft": [["Schaden mit Nahkampfwaffen und Fäusten, außer Dolchen.", "Damage with melee weapons and fists, except daggers."]],
	"gewandtheit": [["Schaden mit Dolchen, Bögen und Wurfwaffen.", "Damage with daggers, bows and throwing weapons."],
		["Wer ausweicht, ist schwerer zu treffen: +%d je Punkt.", "When you dodge, you are harder to hit: +%d per point.", "ausweichen"],
		["Kritische Treffer (anderthalbfacher Schaden) mit Nahkampfwaffen und Fäusten, außer Dolchen; die Waffenfertigkeit zählt mit.",
			"Critical hits (half again as much damage) with melee weapons and fists, except daggers; weapon skill counts as well."],
		["Die Aussicht zu fliehen.", "Your chance to flee."]],
	"zaehigkeit": [["Leben: +%d je Punkt.", "Life: +%d per point.", "leben"],
		["Ausdauer, zusammen mit Wille.", "Stamina, together with Will."],
		["Abwehr gegen Gift, Betäubung und Blendung.", "Resisting poison, stunning and blinding."]],
	"verstand": [["Schaden mit Kampfmagie.", "Damage with Battle Magic."]],
	"wille": [["Mana: +%d je Punkt.", "Mana: +%d per point.", "mana"],
		["Heilung und Schaden mit Heilmagie.", "Healing and damage with Healing Magic."],
		["Kritische Treffer (anderthalbfacher Schaden) mit Kampfmagie; die Fertigkeit zählt mit.",
			"Critical hits (half again as much damage) with Battle Magic; the skill counts as well."],
		["Ausdauer, zusammen mit Zähigkeit.", "Stamina, together with Toughness."]],
	"wahrnehmung": [["Treffen im Fernkampf: +%d %% je Punkt.", "Ranged accuracy: +%d%% per point.", "fern"],
		["Kritische Treffer (anderthalbfacher Schaden) mit Dolchen, Bögen, Armbrüsten und Wurfwaffen; die Waffenfertigkeit zählt mit.",
			"Critical hits (half again as much damage) with daggers, bows, crossbows and throwing weapons; weapon skill counts as well."],
		["Hinterhalte bemerken.", "Noticing ambushes."],
		["Aussicht auf ein Kraut mehr beim Sammeln.", "A chance of an extra herb when foraging."]],
}

static func erklaerung(h: BrsHeld, g: String) -> Array:
	var i := 0 if Sprache.aktiv() == "de" else 1
	var W := BrsHeld.lade()
	var zahl := {"ausweichen": int(W["kampf"]["ausweichen_je_gewandtheit"]), "leben": int(W["held"]["leben_je_zaehigkeit"]),
		"mana": int(W["held"]["mana_je_wille"]), "fern": int(W["kampf"]["fernkampf_treffer_je_wahrnehmung"])}
	var out := [WERT_KOPF[i] % h.wert(g)]
	for t in WERT_TEXT.get(g, []):
		out.append(String(t[i]) % zahl[t[2]] if t.size() > 2 else String(t[i]))
	return out

# Erklärtext (Chef 23.12.: „Alle Pop-up-Erklärtexte machen wir wie A. Einheitlich.“): der Kasten unten wie beim Gedrückthalten
func erklaere(g: String) -> void:
	erklaere_zeichen(ErschaffungBrs.tx(ErschaffungBrs.GRUNDWERT[g]), "\n".join(erklaerung(hw, g)))

# ---------------------------------------------------------------- Tasche (BagTab)
func tasche() -> void:
	var de := Sprache.aktiv() == "de"
	zeile(("Vorräte" if de else "Supplies").to_upper(), 14, Stil.GOLD).add_theme_font_override("font", Stil.variante(3.0))
	inhalt.add_child(posten(Sprache.u("gold"), str(z.gold), Stil.BRIGHT, Menue.vorrat_bild("gold")))   # 171: Gold zuerst, eine Zeile fuer sich
	# 2.9 Tragkraft (Chef 06.12.: „Last 33 / 55“, ohne Einheit): unter dem Gold; ueber der Grenze die Zahl rot (er geht langsamer)
	var platz_ := Control.new()
	platz_.custom_minimum_size = Vector2(36, 36) * DP
	var lr := posten("Last" if de else "Load", Tragkraft.anzeige(hw, z), Stil.BRIGHT, platz_)
	if Tragkraft.last(hw, z) > Tragkraft.grenze(hw, z): (lr.get_child(lr.get_child_count() - 1) as Label).add_theme_color_override("font_color", ZUSTAND_ROT)
	inhalt.add_child(lr)
	auswahl_kopf("Tippe an, was weg soll." if de else "Tap what should go.")
	# 523 (Abgleich 512) wie alt (84.5): der Funke brennt bis zur naechsten Rast; „Löschen“, weg ist weg
	if z.funke:
		var fr := HBoxContainer.new()
		var fn := Stil.txt(Laden.name("spark_potion"), 15)
		fn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fr.add_child(fn)
		var be: Dictionary = Sprache.texte.get("benutzen", {})
		# Leitfaden „Knöpfe“ (Nacharbeit 23.12.): ohne Rahmen; Löschen zerstört, also Gefahr mit „×“, rechtsbündig in der Zeile
		var kn := Spielstaende.knopf("gefahr", Sprache.t(be.get("sparkOut", {"de": "Löschen", "en": "Put out"})), func():
			z.funke = false
			meldung(Sprache.t(be.get("sparkGone", {"de": "Der Funke verglimmt. Weg ist weg.", "en": "The spark fades. Gone is gone."})))
			baue())
		kn.size_flags_horizontal = Control.SIZE_SHRINK_END
		fr.add_child(kn)
		inhalt.add_child(fr)
	if z.taschen.is_empty(): zeile(Sprache.u("nothing"), 16, Stil.DIM)
	for id in z.taschen:
		var dd := Laden.ding(String(id))
		var p := posten(Laden.name(String(id)), "×%d" % int(z.taschen[id]), Color(SELTEN.get(String(dd.get("seltenheit", "COMMON")), "e6ddcb")), Menue.vorrat_bild(String(id)))
		var info := Sprache.t(dd.get("info", ""))
		var spalte: VBoxContainer = p.get_child(1)   # nach dem Bild
		for k in LadenSchirm.kurz(String(id), hw): spalte.add_child(Stil.txt(String(k), 13))   # 1663: Wirkung wie im Laden
		spalte.add_child(Stil.txt(Menue.last_je(String(id)), 13, Stil.DIM))   # Viktor (Chef 11.12., 06:39): Gewicht je Gegenstand
		if info != "": spalte.add_child(Stil.txt(info, 13, Stil.DIM))
		# Leitfaden „Antippbar“: rechts das goldene „›“ (Nacht 22.12., Chef), mittig zur Anzahl „×3“ wie bei „AUSWÄHLEN ›“
		var anzahl: Control = p.get_child(p.get_child_count() - 1)
		var rechts := HBoxContainer.new()
		rechts.add_theme_constant_override("separation", p.get_theme_constant("separation"))
		rechts.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		rechts.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.remove_child(anzahl)
		rechts.add_child(anzahl)
		var pf := Spielstaende.pfeil(Stil.GOLD, false)
		pf.name = "Pfeil"
		rechts.add_child(pf)
		p.add_child(rechts)
		inhalt.add_child(p)
		var sl := "" if Menue.questding(String(id)) else "d:" + String(id)
		mit_wahl(p, sl, "quest")
		tippbar(p, func(): tippe_zeile(sl, "quest", func(): frage_ding(String(id))))
	luecke(10)
	var dinge: Array = z.beutel.duplicate()
	dinge.sort_custom(vor)
	var k := zeile((("Ausrüstung" if de else "Equipment") + " (%d)" % dinge.size()).to_upper(), 14, Stil.GOLD)
	k.add_theme_font_override("font", Stil.variante(3.0))
	if dinge.is_empty():
		zeile("Besiege Monster und öffne Truhen, um Ausrüstung zu finden." if de else "Defeat monsters and open chests to find equipment.", 14, Stil.DIM)
	for g in dinge:
		# ▲ besser in allem, ▼ schlechter; nichts, wenn gemischt oder gleich (GearUi.kt upgradeVerdict)
		var p := ausruestungszeile(g)
		(p.get_child(1) as VBoxContainer).add_child(Stil.txt(Menue.last_stueck(g), 12, Stil.DIM))   # Viktor (Chef 11.12., 06:39)
		inhalt.add_child(p)
		var sl := "" if Menue.einzelstueck(g) else "g:%d" % int(g["uid"])
		mit_wahl(p, sl, "einzel")
		tippbar(p, func(): tippe_zeile(sl, "einzel", func(): frage_stueck(g)))

# nach Seltenheit, dann Gegenstandsstufe, absteigend (alt: rarity, slot, ilvl)
const REIHE := ["COMMON", "UNCOMMON", "RARE", "VERY_RARE", "EPIC", "DIVINE"]
# 523 (Abgleich 512): dazwischen nach Platz wie alt (GearSlot.ordinal: Kopf, Umhang, Oberkoerper, Arme, Beine, Amulett, Ring, Haupthand, Nebenhand)
const PLATZ_REIHE := ["HEAD", "CLOAK", "CHEST", "ARMS", "LEGS", "AMULET", "RING", "MAIN_HAND", "OFF_HAND"]
static func vor(a: Dictionary, b: Dictionary) -> bool:
	var ra := REIHE.find(String(a["rarity"])); var rb := REIHE.find(String(b["rarity"]))
	if ra != rb: return ra > rb
	var pa := PLATZ_REIHE.find(String(Beute.grundform(String(a["base"]))["slot"])); var pb := PLATZ_REIHE.find(String(Beute.grundform(String(b["base"]))["slot"]))
	if pa != pb: return pa < pb
	return int(a["ilvl"]) > int(b["ilvl"])

# 521, 523 (Chef 03.11., 23:23: „Leider kann man da die Items null unterscheiden … Zweihänder? Was überhaupt? Sind gesperrte
# Gegenstände darunter?“; 23:26 „besser machen“): wie alt GearRow (GearUi.kt 119) in Tasche und Wechselschirm: Bild 42 dp, Name in
# der Farbe der Seltenheit (bis zwei Zeilen), darunter listLine (Art, Waffe oder Platz, Kennwert), besser als alt dazu „zweihändig“;
# nicht Tragbares mit der Sperre als eigener Zeile (sperr_zeile); rechts ▲ gruen besser in allem, ▼ rot schlechter (upgradeVerdict; Angelegtes nie)
const BESSER := Color("2a8a3a")
const AKZENT := Color("e05a3a")       # Colors.accent
## Chef 29.12., 16:15 („dass es ab Stufe X tragbar ist erst. Weil ansonsten verkaufe ich Sachen, die mir vielleicht was bringen würden“):
## true, wenn dem Helden für [g] nur die Stufe fehlt
static func nur_stufe_fehlt(hw_: BrsHeld, g: Dictionary) -> bool: return Beute.stueck_an(g) and not hw_.kann_tragen(g)
## warum [g] nicht tragbar ist, für die Zeile in Tasche, Wechselliste und Laden; „“, wenn es tragbar ist
static func sperre_kurz(hw_: BrsHeld, g: Dictionary) -> String:
	var de := Sprache.aktiv() == "de"
	if hw_.kann_tragen(g): return ""
	if nur_stufe_fehlt(hw_, g): return ("ab Stufe %d tragbar" if de else "wearable from Level %d").replace(" ", "\u00a0") % int(g.get("ilvl", 1))   # bricht nie mitten darin um
	return "nicht tragbar" if de else "can't wear"
## die Sperre als eigene Zeile gleich unter dem Namen, in Tasche, Wechselliste und Laden gleich; [] wenn tragbar
static func sperr_zeile(hw_: BrsHeld, g: Dictionary) -> Array[Label]:
	var t := sperre_kurz(hw_, g)
	return [] if t == "" else [Stil.txt(t, Stil.KLEIN_SP, Spielstaende.mangel())]

## Angaben mit „ · “ in [l]: umbrochen wird nur zwischen zwei Angaben, der Punkt dort entfällt (kein hängender „·“)
static func punkt_zeile(l: Label, t: String) -> Label:
	var ordne := func() -> void:
		var f := l.get_theme_font("font")
		var gr := l.get_theme_font_size("font_size")
		var zeilen := PackedStringArray()
		for teil in t.split(" · "):
			var mehr := teil if zeilen.is_empty() else zeilen[-1] + " · " + teil
			if zeilen.is_empty() or f.get_string_size(mehr, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > l.size.x - 1.0: zeilen.append(teil)
			else: zeilen[-1] = mehr
		var neu := "\n".join(zeilen)
		if l.text != neu: l.text = neu
	l.resized.connect(ordne)
	return l

func ausruestungszeile(g: Dictionary) -> HBoxContainer:
	var de := de_()
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", int(8 * DP))
	var rahmen_ := Menue.stueck_rahmen(g, 42)
	if merkmale and not hw.kann_tragen(g): rahmen_.modulate.a = 0.5   # 756: wie die Wechselliste
	r.add_child(rahmen_)
	var s := VBoxContainer.new()
	s.add_theme_constant_override("separation", 0)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var n := Stil.txt(Beute.name(g), 16, farbe_von(g))
	n.max_lines_visible = 2
	s.add_child(n)
	var ok := hw.kann_tragen(g)
	# 521/523 (Chef 04.11., 12:01: Robe des Ankers zeigte nur „Oberkörper“): ohne Kennwert die zwei ersten Boni wie im Wechselschirm (557)
	var unten := Menue.listen_zeile_b(g)
	if unten == "": unten = Testmodus.gross_anfang(Sprache.t(BrsHeld.daten()["seltenheiten"][String(g["rarity"])].get("name", g["rarity"])))   # Ring, Amulett ohne Kennwert: alt leer
	if zweihaendig(g) and not unten.containsn("zweih") and not Beute.name(g).containsn("zweih"): unten += " · " + ("zweihändig" if de else "two-handed")
	for sz in Menue.sperr_zeile(hw, g): s.add_child(sz)
	s.add_child(Menue.punkt_zeile(Stil.txt(unten, Stil.KLEIN_SP, Stil.DIM), unten))
	r.add_child(s)
	var angelegt := false
	for pl in PLATZ_REIHE:
		var x = hw.ding(pl)
		if x != null and int(x["uid"]) == int(g["uid"]): angelegt = true
	var u = Vergleich.von(hw, g).urteil() if ok and not angelegt else null
	# 521/523 (Chef 04.11., 12:01: „das in der Mitte … wird gar nicht bewertet“): gemischt mit ◆ in Gold wie der Wechselschirm (557)
	if u != null:
		var pf := Stil.txt({1: "▲", -1: "▼", 0: "◆"}[int(u)], 18, {1: BESSER, -1: AKZENT, 0: Stil.BRIGHT}[int(u)])
		pf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pf.size_flags_horizontal = Control.SIZE_SHRINK_END   # Chef 11.12., 07:30 („mach's breiter“): der Pfeil nahm die halbe Breite, Namen brachen um
		pf.autowrap_mode = TextServer.AUTOWRAP_OFF
		r.add_child(pf)
	r.set_meta("tragbar", ok)
	r.set_meta("pfeil", 0 if u == null else int(u))
	return r

# ItemRow, GearRow: Bild, Name (in der Farbe der Seltenheit), rechts die Anzahl oder der Kennwert
func posten(n: String, rechts: String, farbe: Color, bild: Control = null) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", int(8 * DP))
	if bild: r.add_child(bild)
	var s := VBoxContainer.new()
	s.add_theme_constant_override("separation", 0)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(Stil.txt(n, 16, farbe))
	r.add_child(s)
	var w := Stil.txt(rechts, 15)
	w.size_flags_horizontal = Control.SIZE_FILL
	w.autowrap_mode = TextServer.AUTOWRAP_OFF
	w.size_flags_vertical = Control.SIZE_SHRINK_BEGIN   # Helfer: „×2“ stand auf Hoehe der Beschreibung statt des Namens
	r.add_child(w)
	return r

# 399.1: eine Zeile antippen (Modifier.tap); verschoben zum Rollen loest nichts aus
func tippbar(c: Control, was: Callable) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	var da := {"p": Vector2.INF}
	c.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			# 571: Weg des Fingers auf dem Schirm, nicht in der Zeile; rollt die Liste mit, bleibt die Stelle in der Zeile gleich
			var wo: Vector2 = c.get_global_transform_with_canvas() * e.position
			if e.pressed: da["p"] = wo
			elif da["p"] != Vector2.INF and wo.distance_to(da["p"]) < 12 * DP:
				da["p"] = Vector2.INF
				was.call())

# 630 (549a, Chef 04.11., 19:28; 557a B): jedes Laden- und Menuefenster ohne Kasten wie Spielstaende.frage: schwarz und ganz deckend,
# oben der Kopf (Titel; beim Ding Bild links, Name daneben), genau eine Zierlinie, der Inhalt, eine schlichte Linie, die Knoepfe.
# Knoepfe [Text, Tat, an?]: der letzte „Abbrechen“/„Schliessen“/„Zurueck“ links unten (Nebenwahl), der erste rechts unten
# (Hauptwahl, Wegwerfen/Loeschen in Warnfarbe), weitere in Reihen darueber (Gefahr links, sonst rechts); ein einzelnes „OK“ ist ein
# Fenster ohne Wahl: „‹ SCHLIESSEN“ links. Rueckfragen (Titel mit „?“) mittig, Text ab vier Zeilen linksbuendig
func dialog(titel: String, farbe: Color, zeilen: Array, knoepfe: Array) -> Control: return fenster(self, titel, farbe, zeilen, knoepfe)

## das Fenster (549a) ueber [host], auch ausserhalb des Menues (3.5: Borins Liste „Was flicken?“, ReparaturSchirm)
static func fenster(host: Control, titel: String, farbe: Color, zeilen: Array, knoepfe: Array) -> Control:
	var schleier := Rueckfrage.schleier(host)   # 526: Tippen daneben und Android-Zurück wie „Abbrechen“ (416.1)
	schleier.color = Color.BLACK   # 549a: ganz deckend, nichts scheint durch
	var mitte := Spielstaende.oben()   # 557a B: Titel in derselben Hoehe wie auf jedem Schirm
	schleier.add_child(mitte)
	var v := VBoxContainer.new()
	v.name = "Fenster"
	v.add_theme_constant_override("separation", int(10 * DP))
	v.custom_minimum_size.x = host.get_viewport_rect().size.x - 48 * DP
	mitte.add_child(Rueckfrage.halte(v))   # 526: Tippen ins Fenster schliesst nicht
	var frage := titel.strip_edges().ends_with("?")
	v.add_child(Menue.dialog_kopf(titel, farbe, zeilen, frage))
	v.add_child(Spielstaende.zier())
	for c in zeilen:
		if c.get_parent() != null: continue
		v.add_child(c)
		if frage and c is Label:
			var l := c as Label
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.resized.connect(func(): l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if l.get_line_count() <= 3 else HORIZONTAL_ALIGNMENT_LEFT)
		elif frage and c is Control:
			(c as Control).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(Spielstaende.linie())
	v.add_child(Menue.dialog_fuss(knoepfe, func(): schleier.queue_free(), v.custom_minimum_size.x))
	return schleier

# 549a Kopf: Titel eines Fensters (586a: 22 sp wie ein Schirm) Versalien gesperrt in Gold, mittig; beim Ding (eigene Farbe) das Bild (erste Zeile) links,
# daneben der Name 16 sp normal in der Farbe der Seltenheit; eine Rueckfrage hat immer den Titel in Gold (Spielstaende.frage)
static func dialog_kopf(titel: String, farbe: Color, zeilen: Array, frage := false) -> Control:
	if farbe == Stil.GOLD or frage:
		var t := Stil.zeile(titel.to_upper().replace("ß", "SS"), Stil.TITEL_SP, Stil.GOLD, 3.0)   # 586a
		t.name = "Titel"
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return t
	var kopf := HBoxContainer.new()
	kopf.add_theme_constant_override("separation", int(12 * DP))
	if not zeilen.is_empty() and zeilen[0] is TextureRect:
		var bild: Control = zeilen[0]
		bild.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		bild.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		kopf.add_child(bild)
	var n := Stil.zeile(titel, 16, farbe)
	n.name = "Titel"
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	kopf.add_child(n)
	return kopf

const GEFAHR := ["Wegwerfen", "Discard", "Löschen", "Delete"]

# 549a Knoepfe (Spielstaende.knopf, knopfzeile): je die halbe Breite, Seite nach Bedeutung; [zu] schliesst das Fenster vor der Tat
static func dialog_fuss(knoepfe: Array, zu: Callable, breite: float) -> Control:
	var zurueck := [Sprache.t(ABBRECHEN), Sprache.u("close"), Sprache.u("back")]
	var ks := knoepfe.duplicate()
	var neben: Array = []
	if ks.size() == 1 and String(ks[0][0]) == "OK": neben = [Sprache.u("back"), ks.pop_back()[1]]   # Fenster ohne Wahl: „‹ ZURÜCK“ (Leitfaden 618, Gotha 23.12.)
	elif not ks.is_empty() and String(ks[-1][0]) in zurueck: neben = ks.pop_back()
	var halb := (breite - 8 * DP) / 2.0
	var mach := func(k: Array, art: String, links: bool) -> Control:
		var tat: Callable = k[1]
		var an := k.size() < 3 or bool(k[2])
		if art == "haupt" and String(k[0]) in GEFAHR: art = "gefahr"
		var p := Spielstaende.knopf(art, String(k[0]), func(): zu.call(); tat.call(), links, an)
		Menue.passe_knopf(p, halb)
		return p
	var v := VBoxContainer.new()
	v.name = "Knoepfe"
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var haupt: Array = ks.pop_front() if not ks.is_empty() else []
	var l: Array = ks.filter(func(k): return String(k[0]) in GEFAHR)
	var r: Array = ks.filter(func(k): return not String(k[0]) in GEFAHR)
	for i in maxi(l.size(), r.size()):
		v.add_child(Spielstaende.knopfzeile(mach.call(l[i], "gefahr", true) if i < l.size() else null,
			mach.call(r[i], "neben", false) if i < r.size() else null))
	v.add_child(Spielstaende.knopfzeile(mach.call(neben, "neben", true) if not neben.is_empty() else null,
		mach.call(haupt, "haupt", false) if not haupt.is_empty() else null))
	return v

# 549a Knopfschrift 15 sp; passt der Text nicht in die halbe Breite („VERKAUFEN ×5 · 120 GOLD“): kleiner bis 13 sp (nie darunter,
# 549a Schrift), dann zwei Zeilen
static func passe_knopf(p: Control, breite: float, groessen := [15.0, 14.0, 13.0]) -> void:
	var l := p.find_child("Text", true, false) as Label
	if l == null: return
	var innen := breite - 9 * DP - 6 * DP   # Winkel „›“ bzw. „×“ und Abstand
	var schrift := l.get_theme_font("font")
	for sp in groessen:
		var g := int(round(sp * Stil.SP))
		if schrift.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x <= innen:
			l.add_theme_font_size_override("font_size", g)
			return
	l.add_theme_font_size_override("font_size", int(round(13.0 * Stil.SP)))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Breite der laengeren Zeile (gierig wie der Umbruch), dann steht „›“ bzw. „‹“ direkt am Text (Pruefer 10:06: abgesetzt rechts)
	var g := int(round(13.0 * Stil.SP))
	var worte := l.text.split(" ", false)
	var zeile := ""; var breit := 0.0
	for w in worte:
		var probe: String = w if zeile == "" else zeile + " " + w
		if zeile != "" and schrift.get_string_size(probe, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x > innen:
			breit = maxf(breit, schrift.get_string_size(zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x); zeile = w
		else: zeile = probe
	breit = maxf(breit, schrift.get_string_size(zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x)
	l.custom_minimum_size.x = minf(innen, ceilf(breit) + 2.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if bool(p.get_meta("links", false)) else HORIZONTAL_ALIGNMENT_RIGHT

# 630 (Chef 08.11., 15:11: „Abenteuer R bricht um … der Kasten rechts unten muss schon mal größer sein“): Breite, die ein Knopf in
# einer Zeile bei [sp] braucht (Text mit Sperrung, Winkel, Abstand)
static func knopf_breite(p: Control, sp: float) -> float:
	var l := p.find_child("Text", true, false) as Label
	if l == null: return 0.0
	return ceilf(l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(round(sp * Stil.SP))).x) + 2.0 + 9 * DP + 6 * DP

# eine Knopfzeile (Spielstaende.knopfzeile) in [breite]: je die halbe Breite, wenn beide in eine Zeile passen; sonst bekommt der
# rechte (Hauptwahl) so viel, wie er in einer Zeile braucht, der linke den Rest, beide in derselben Groesse; erst wenn auch das nicht
# geht, bricht der Text um (passe_knopf)
static func passe_knopfzeile(zeile: HBoxContainer, breite: float) -> void:
	var k := zeile.get_children()
	if k.size() != 2: return
	var frei := breite - zeile.get_theme_constant("separation")
	for sp in [15.0, 14.0, 13.0]:
		var bl := knopf_breite(k[0], sp)
		var br := knopf_breite(k[1], sp)
		if bl + br > frei: continue
		var wr := maxf(frei / 2.0, br)
		if bl > frei / 2.0: wr = frei - bl
		(k[0] as Control).size_flags_stretch_ratio = frei - wr
		(k[1] as Control).size_flags_stretch_ratio = wr
		passe_knopf(k[0], frei - wr, [sp])
		passe_knopf(k[1], wr, [sp])
		return
	for c in k: passe_knopf(c, frei / 2.0)

const ABBRECHEN := {"de": "Abbrechen", "en": "Cancel"}
func abbrechen() -> String: return Sprache.t(ABBRECHEN)

# ---------------------------------------------------------------- Dinge benutzen (Game.useItemOutside)
# Leuchtfunke, Ausdauertrank, Essen, Heiltrank und Kraeutertrank ausserhalb des Kampfes; Antwort wie alt (Light, Resting, Msgs, Ui)
# 870.4: Leben fest nach BRS (werte.json „welt“ „heilung“, wie im Kampf); 870.20: nur dort, ohne Würfel im Ding; null heilt nicht
static func heilung(id: String):
	return BrsHeld.welt().get("heilung", {}).get(id)

static func benutze(z: Zustand, hw: BrsHeld, id: String, _wuerfel: Callable) -> String:
	var dd := Laden.ding(id)
	var art := String(dd.get("art", ""))
	var b: Dictionary = Sprache.texte.get("benutzen", {})
	var sag := func(k: String, werte: Array = []) -> String:
		var s := Sprache.t(b.get(k, k))
		for i in werte.size(): s = s.replace("{%d}" % i, str(werte[i]))
		return s
	if z.anzahl(id) <= 0: return Sprache.u("cannotUseHere")
	if id == "spark_potion":
		if z.funke: return sag.call("sparkAlready")
		z.weg(id); z.funke = true
		return sag.call("sparkDrunk")
	if art == "TONIC":
		if z.ausdauer_trank: return Sprache.r("staminaAlready")
		z.weg(id); z.ausdauer_trank = true
		return Sprache.r("staminaDrunk", [hw.name])
	if art == "BANDAGE": return verband(z, hw, id)   # 842
	var h = heilung(id)
	if art == "FOOD" and h != null:
		if z.satt and hw.leben >= hw.max_leben(): return sag.call("alreadyFed", [hw.name])
		z.weg(id)
		var vor := hw.leben
		hw.leben = mini(hw.max_leben(), hw.leben + int(h) + Laden.essen_bonus(hw))   # Perks.mealBonus (870.4: Kochen)
		z.satt = true
		return sag.call("ate", [hw.name, Laden.name(id), hw.leben - vor])
	if art != "POTION" or h == null: return Sprache.u("cannotUseHere")
	var heilt := bool(dd.get("heilt_leiden", false)) and not z.leiden.is_empty()
	if hw.leben >= hw.max_leben() and not heilt: return Sprache.u("alreadyFull")
	z.weg(id)
	var vor := hw.leben
	hw.leben = mini(hw.max_leben(), hw.leben + int(h))
	if heilt: z.leiden.clear()
	var geheilt: String = sag.call("healed", [hw.name, hw.leben - vor])
	return (sag.call("cured", [hw.name]) + " " + geheilt) if heilt else geheilt

# 842 (807 A, 1038 A, STORY-K1-FERTIGKEITEN.md „Heilkunde: Verband“): nur ausserhalb des Kampfs (hier immer); stillt zuerst die
# Blutung (z.leiden „BLEED“, darum halbiert sie die Heilung nicht), dann grund + je_heilkunde x Heilkunde Leben (werte.json „welt“
# „verband“, gerundet), uebt Heilkunde; ohne Blutung und mit vollem Leben nichts verbraucht ([807.verband.voll])
const VERBAND_AN := [   # [807.verband.an] (der Held blutete nicht)
	["Du ziehst den Verband fest. +{0} Leben.", "You pull the bandage tight. +{0} Life."],
	["Du wäschst die Wunde aus und wickelst den Verband darum. +{0} Leben.", "You wash out the wound and wrap the bandage around it. +{0} Life."],
	["Du verbindest die Wunde und prüfst, ob der Verband sitzt. +{0} Leben.", "You bind the wound and check that the bandage holds. +{0} Life."]]
const VERBAND_BLUT := [   # [807.verband.blut] (die Blutung ist gestillt)
	["Ein fester Knoten, und das Blut steht. +{0} Leben.", "One firm knot, and the blood stops. +{0} Life."],
	["Du presst den Verband auf die Wunde. Sie blutet nicht mehr. +{0} Leben.", "You press the bandage onto the wound. It bleeds no more. +{0} Life."],
	["Lage um Lage, straff gewickelt. Die Blutung hört auf. +{0} Leben.", "Layer on layer, wrapped tight. The bleeding stops. +{0} Life."]]
const VERBAND_KAMPF := {"de": "Im Kampf bleibt keine Zeit für einen Verband.", "en": "There's no time for a bandage in combat."}   # [807.verband.kampf]
const VERBAND_VOLL := {"de": "Du bist unverletzt.", "en": "You are unhurt."}   # [807.verband.voll]

static func verband_heilung(hw: BrsHeld) -> int:
	var v: Dictionary = BrsHeld.welt().get("verband", {})
	return roundi(float(v.get("grund", 5)) + float(v.get("je_heilkunde", 0.2)) * hw.fertigkeit("Heilkunde"))

static func verband(z: Zustand, hw: BrsHeld, id: String) -> String:
	var blutet := int(z.leiden.get("BLEED", 0)) > 0
	if not blutet and hw.leben >= hw.max_leben(): return Sprache.t(VERBAND_VOLL)
	z.weg(id)
	z.leiden.erase("BLEED")
	var vor := hw.leben
	hw.leben = mini(hw.max_leben(), hw.leben + verband_heilung(hw))
	z.uebe("Heilkunde", float(BrsHeld.welt().get("verband", {}).get("uebung", 1.0)))
	Auftraege.zaehle(z, "verband", 1)   # Bewaehrungsprobe „Heilkunde“: jeder angelegte Verband
	var marke := "807.verband.blut" if blutet else "807.verband.an"
	var liste: Array = VERBAND_BLUT if blutet else VERBAND_AN
	var i := Skript.wahl(z, marke, liste.size())
	var vv: Array = z.varianten.get(marke, [0, -1])
	z.varianten[marke] = [int(vv[0]) + 1, i]
	var t := String(liste[i][0 if Sprache.aktiv() == "de" else 1])
	var plus := hw.leben - vor
	t = t.replace(" +{0} Leben.", "").replace(" +{0} Life.", "") if plus == 0 else t.replace("{0}", str(plus))   # 1047: bei 0 entfaellt „ +{0} Leben“
	var auf := z.fert_notiz()
	return t + ("\n" + auf if auf != "" else "")

# 523 (Abgleich 512, Game.kt useItemOutside): wie alt ein Klang, wenn etwas wirklich benutzt wurde: Essen „heal“, Traenke und Funke
# „potion“; nichts, wenn der Held schon voll ist oder der Funke schon brennt
func benutze_mit_klang(id: String, art: String) -> void:
	var vor := z.anzahl(id)
	meldung(Menue.benutze(z, hw, id, wuerfel))
	var k := get_node_or_null("/root/Klang")
	# Samuel 14.12.: Traenke klingen erst, wenn der Held in der Welt den Korken zieht (held.gd trinke)
	if k and z.anzahl(id) < vor and not art in ["POTION", "TONIC"]: k.effekt("heal" if art in ["FOOD", "BANDAGE"] else "potion")   # 842: Verband wie Essen
	letzter_klang = ("heal" if art in ["FOOD", "BANDAGE"] else "potion") if z.anzahl(id) < vor else ""
	if z.anzahl(id) < vor and art in ["POTION", "TONIC"]: getrunken = id
	if z.anzahl(id) < vor and art == "FOOD": gegessen = true

var letzter_klang := ""   # 523: fuer den Test ohne Klangknoten
var getrunken := ""       # Samuel 14.12.: zuletzt getrunkener Trank; spiel.gd laesst den Helden nach dem Schliessen trinken (held.gd trinke)

var gegessen := false     # Chef 28.12., 21:08: ebenso das Essen (held.gd iss)

func frage_ding(id: String) -> void:
	var dd := Laden.ding(id)
	var art := String(dd.get("art", ""))
	var de := Sprache.aktiv() == "de"
	var trinkbar := art in ["POTION", "FOOD", "TONIC", "BANDAGE"]   # 842: Verband anlegen
	var zeilen: Array = []
	var bild := Menue.bild_feld("ding-" + id, 48)   # Dialogs.kt: SupplyPicture 48 dp
	bild.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	zeilen.append(bild)
	# 944 (Chef 11.11., 13:22, t276.5): keine Würfel im Text; was er heilt, sagt die Meldung (STORY-BRS-OBERFLAECHE „Gegenstände“)
	var sk := String(dd.get("seltenheit", "COMMON"))
	var farbe := Color(SELTEN.get(sk, "e6ddcb"))
	# 785.3 (Dialogs.kt 116 ItemDetails): die Seltenheit als Wort in ihrer Farbe ueber dem Satz, wie alt (14 sp)
	var sw := Stil.txt(Testmodus.gross_anfang(Sprache.t(BrsHeld.daten()["seltenheiten"].get(sk, {}).get("name", sk))), 14, farbe)
	sw.name = "Seltenheit"
	zeilen.append(sw)
	for k in LadenSchirm.kurz(id, hw): zeilen.append(Stil.txt(String(k), 15))   # 1663 (Chef 18.11., 14:17): die Wirkung
	var info := Sprache.t(dd.get("info", ""))
	if info != "": zeilen.append(Stil.txt(info, 15))
	zeilen.append(Stil.txt(Menue.last_je(id), 14, Stil.DIM))   # Viktor (Chef 11.12., 06:39)
	# Viktor (Chef 11.12., 06:30: „einen Wegwerfknopf“): jeder Vorrat ausser Questdingen laesst sich wegwerfen, mit Mengenwahl
	var weg_: Array = [] if Menue.questding(id) else [["Wegwerfen" if de else "Discard", func(): frage_weg_menge(id, 1)]]
	if id == String(Reparatur.w().get("set_id", "repair_kit")):   # 3.5 Reparaturset: erst waehlen, was es flickt
		dialog(Laden.name(id), farbe, zeilen, [[Sprache.u("use"), func(): set_wahl()]] + weg_ + [[abbrechen(), func(): pass]])
	elif trinkbar:
		var wort := ("Essen" if de else "Eat") if art == "FOOD" else Sprache.u("use")
		dialog(Laden.name(id), farbe, zeilen, [[wort, func(): benutze_mit_klang(id, art); baue()]] + weg_ + [[abbrechen(), func(): pass]])
	elif not weg_.is_empty():
		dialog(Laden.name(id), farbe, zeilen, weg_ + [[Sprache.u("close"), func(): pass]])
	else:
		dialog(Laden.name(id), farbe, zeilen, [["OK", func(): pass]])

# 3.5 Reparaturset ([3.5.set.…] STORY-AUSRUESTUNG.md, Chef 07.12.: „der Textentwurf passt soweit“): Liste der Stuecke unter „Benutzt“,
# angetippt +25 hoechstens bis 50 (Reparatur.set_flicken); keins da: Meldung
const SET_TEXT := {"wahl": {"de": "Was flicken?", "en": "Mend what?"}, "geflickt": {"de": "{ding} ist notdürftig geflickt.", "en": "{ding} is patched up for now."},
	"nichts": {"de": "Hier gibt es nichts, was ein Reparaturset besser macht.", "en": "There's nothing here a repair kit can improve."}}
func set_wahl() -> void:
	var ziele := Reparatur.set_ziele(hw, z)
	if ziele.is_empty():
		meldung(Sprache.t(SET_TEXT["nichts"]))
		return
	var fenster: Array = [null]
	var zeilen_: Array = []
	for g: Dictionary in ziele:
		zeilen_.append(ReparaturSchirm.stueck_zeile(g, "", true, func():   # Chef 07.12. ueber Sokrates 13:03: Bild, Name, Zustand
			Reparatur.set_flicken(z, g)
			if fenster[0] != null: (fenster[0] as Node).queue_free()
			baue()
			meldung(Sprache.t(SET_TEXT["geflickt"]).replace("{ding}", Beute.name(g)))))
	fenster[0] = dialog(Sprache.t(SET_TEXT["wahl"]), Stil.GOLD, zeilen_, [[abbrechen(), func(): pass]])
	for c: Control in zeilen_: c.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # Liste ueber die ganze Breite, auch unter einer Frage

# ---------------------------------------------------------------- Ausruestung anlegen, ablegen, wegwerfen
func farbe_von(g: Dictionary) -> Color: return Color(SELTEN.get(String(g["rarity"]), "e6ddcb"))
func zweihaendig(g) -> bool: return g != null and bool(Beute.grundform(String(g["base"]))["zweihaendig"])
func einhandwaffe(g: Dictionary) -> bool: return Beute.ist_waffe(Beute.grundform(String(g["base"]))) and not zweihaendig(g)

# GearDetails, soweit ohne Vergleich: was und wo, Stufe, Gewicht; die Grundzahl; jede Eigenschaft (Affix.line)
func stueck_zeilen(g: Dictionary) -> Array: return Menue.stueck_zeilen_von(hw, g)

# 870.4 ([870.14.ding.…], DESIGN-BRS.md 7): jeder darf alles tragen; was darin nicht geht, nur wenn es zutrifft: [Text, Warnung]
static func tragen_hinweise(hw: BrsHeld, g: Dictionary) -> Array:
	var de := Sprache.aktiv() == "de"
	var b := Beute.grundform(String(g["base"]))
	var r: Array = []
	# 756 A (Chef 09.11., 17:46: Sperren zeigen): warum „Anlegen“ matt ist, zuerst und hervorgehoben ([870.14.ding.stufe], 644a A);
	# nicht an Getragenem, das bleibt angelegt (644a A)
	if not hw.kann_tragen(g) and not hw.ausruestung.values().any(func(x): return x != null and int(x["uid"]) == int(g["uid"])):
		r.append([("Erst ab Heldenstufe %d." if de else "Only from Hero Level %d.") % int(g.get("ilvl", 1)), true])
	if BrsHeld.metall(String(g["base"])):
		r.append(["Metall: Kampfmagie, Illusion und Beschwörung wirken darin nicht." if de else "Metal: Battle Magic, Illusion and Summoning will not work in it.", false])
	if Schleichen.klirrt(BrsHeld.fertigkeit_von(String(g["base"]))): r.append([Sprache.t(Schleichen.KLIRRT), false])   # [870.14.ding.klirrt]
	if Beute.ist_waffe(b) and bool(b.get("zweihaendig", false)):
		r.append(["Braucht beide Hände: kein Schild dazu." if de else "Needs both hands: no shield with it.", false])
	var f := BrsHeld.fertigkeit_von(String(g["base"]))
	if f != "" and hw.fertigkeit(f) <= 0:
		r.append(["Noch nie benutzt: du fängst bei null an." if de else "Never used: you start from nothing.", true])
	return r

# GearDetails fuer Tasche, Ausruestung und Laden (399.1: auch spiel.gd zeige_stueck)
static func stueck_zeilen_von(hw: BrsHeld, g: Dictionary) -> Array:
	var de := Sprache.aktiv() == "de"
	var farbe_von := func(x: Dictionary) -> Color: return Color(SELTEN.get(String(x["rarity"]), "e6ddcb"))
	var zweihaendig := func(x) -> bool: return x != null and bool(Beute.grundform(String(x["base"]))["zweihaendig"])
	var b := Beute.grundform(String(g["base"]))
	var d := BrsHeld.daten()
	var z_: Array = []
	var sp := "de" if de else "en"
	var fett := func(l: Label) -> Label:
		l.add_theme_constant_override("outline_size", int(DP * 0.6)); l.add_theme_color_override("font_outline_color", l.get_theme_color("font_color"))
		return l
	var bild := Menue.bild_feld("stueck-%s-%s" % [g["base"], g["rarity"]], 48)   # Dialogs.kt: GearPicture 48 dp
	bild.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	z_.append(bild)
	# 524 (Abgleich 512, Chef 23:26 „besser machen“, alt ist die Untergrenze): Reihenfolge und Inhalt wie GearDetails alt (GearUi.kt 156–243)
	# Gear.kindLine: Seltenheit und Art, wenn der Name sie nicht schon sagt
	var selten := Sprache.t(d["seltenheiten"][String(g["rarity"])]["name"])
	var gezeigt := Beute.name(g)
	var art := String(b[sp])
	var hat_art := gezeigt.containsn(art)
	var art_zeile := ""
	if not (hat_art and gezeigt.containsn(selten)):
		var gross := selten.left(1).to_upper() + selten.substr(1)
		art_zeile = gross if hat_art else ((gross + String(d["endungen"][String(b["geschlecht"])]) + " " + art) if de else (gross + " " + art))
	if art_zeile != "": z_.append(Stil.txt(art_zeile, 14, farbe_von.call(g)))
	# Gear.wearLine · Stufe · Gewicht; beidhaendige Waffe fett in Rot (ein Schild muss herunter)
	var waffe := Beute.ist_waffe(b)
	var wo := String(d["plaetze"][String(b["slot"])][sp])
	if waffe and zweihaendig.call(g): wo = "Beide Hände" if de else "Both hands"
	elif waffe: wo = "Haupthand" if de else "Main hand"   # [1380.wo.waffe] (1291a D: die Nebenhand hält nur Schild oder Fackel)
	wo += (" · Stufe " if de else " · Level ") + str(int(g["ilvl"]))
	var gewicht := String(b.get("gewicht", "NONE"))
	if gewicht != "NONE": wo += " · " + Sprache.t(d["ruestungsarten"].get(gewicht, {"de": "Stoff", "en": "cloth"}))
	var wl := Stil.txt(wo, 13, Stil.WARN if waffe and zweihaendig.call(g) else Stil.DIM)
	z_.append(fett.call(wl) if waffe and zweihaendig.call(g) else wl)
	# [84.1.laden] wozu die Fackel ist (Light.torchAbout)
	if String(b["art"]) == "LIGHT":
		z_.append(Stil.txt("Pech und Werg auf einem Stock. In der Nebenhand, statt eines Schilds. Im Dunkeln siehst du weiter als mit einem Leuchtfunken. Brennt, solange du sie trägst." if de else
			"Pitch and tow on a stick. Held in the off hand, instead of a shield. In the dark you see further than with a Lightspark. Burns as long as you carry it.", 14))
	# was dafuer abgelegt wird und das Urteil gleich oben, ohne Rollen; die Tabelle unten sagt warum (59.3: nie fuer Getragenes)
	var liegt: bool = hw.zweite != null and int(hw.zweite["uid"]) == int(g["uid"])   # im Platz „Zweitwaffe“: kein Vergleich mit der Hauptwaffe
	var v: Vergleich = Vergleich.von(hw, g) if hw.kann_tragen(g) and not liegt and not hw.ausruestung.values().any(func(x): return x != null and int(x["uid"]) == int(g["uid"])) else null
	if v:
		if not v.ersetzt.is_empty():
			var anderer := v.ersetzt.any(func(x): return String(Beute.grundform(String(x["base"]))["slot"]) != String(b["slot"]))
			var el := Stil.txt(("Ersetzt: " if de else "Replaces: ") + ", ".join(PackedStringArray(v.ersetzt.map(func(x): return Beute.name(x)))), 13, Stil.WARN if anderer else Stil.DIM)
			z_.append(fett.call(el) if anderer else el)
		z_.append(fett.call(Stil.txt(v.satz(), 14, {1: GRUEN, -1: Stil.WARN}.get(v.urteil(), Stil.TEXT))))
	# Grundzahlen (870.7, [870.14.ding.…]): Schaden mit Guete und Schadensart, ohne Würfel (944) und ohne „vielseitig“ (Homer 870.14),
	# der Grundwert im Schaden statt Finesse/Fernkampf; Schutzwert mit Guete ohne Gewandtheit; Guete statt „Angriff +n“; Fertigkeit
	if Beute.ist_waffe(b):
		z_.append(fett.call(Stil.txt(schaden_text(g, de), 16)))
		z_.append(Stil.txt(grundwert_text(g, de), 13, Stil.DIM))
		if wuerfe_text(g, de) != "": z_.append(Stil.txt(wuerfe_text(g, de), 13, Stil.DIM))
	elif hat_kennwert(g):
		z_.append(fett.call(Stil.txt(("Schutzwert %d" if de else "Protection %d") % Beute.schutzwert(g), 16)))
	if hat_kennwert(g): z_.append(Stil.txt(guete_text(g, de), 14, guete_farbe(g)))
	if merkmale and zustand_von(g) > 0: z_.append(Stil.txt(zustand_text(g, de), 14, zustand_farbe(g)))   # 756
	if fertigkeit_text(g, de) != "": z_.append(Stil.txt(fertigkeit_text(g, de), 13, Stil.DIM))
	# Zusatzeigenschaften (870.7: Wortlaut Beute.zusatz_text, STORY-BRS-HELD.md), blau wie alt
	for r in g["rolls"]:
		z_.append(Stil.txt(Beute.zusatz_text(r), 16, Color(SELTEN["RARE"])))
	# Warnungen
	for t in Menue.tragen_hinweise(hw, g): z_.append(Stil.txt(t[0], 15 if t[1] else 13, Stil.WARN if t[1] else Stil.DIM))
	# Vergleich: alles, was sich aendert, Getragenes neben dem Neuen, Gewinn gruen, Verlust rot, Hinweise darunter
	if v and not v.zeilen.is_empty(): z_.append(vergleich_tabelle(v.zeilen, de))
	return z_

# 416.9 (Chef 01.11., 11:30 „pseudotabellarisch“, 02.11., 10:52 „tabellarische Gegenüberstellung“): wie GearDetails alt,
# Kopf „Vergleich | Angelegt | Neu“ (1,8 : 0,9 : 0,9), Strich, je Wert eine Zeile; vorher matt, nachher fett in Gruen oder Rot
static func vergleich_tabelle(zeilen: Array, de: bool) -> Control:
	var t := VBoxContainer.new()
	t.add_theme_constant_override("separation", int(2 * DP))
	var spalte := func(text: String, sp: float, farbe: Color, anteil: float, fett := false) -> Label:
		var l := Stil.zeile(text, sp * 0.95, farbe, 0.2)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_stretch_ratio = anteil
		if fett: l.add_theme_constant_override("outline_size", int(DP * 0.6)); l.add_theme_color_override("font_outline_color", farbe)
		return l
	var kopf := HBoxContainer.new()
	kopf.add_child(spalte.call("Vergleich" if de else "Compare", 15.0, Stil.TEXT, 1.8, true))
	kopf.add_child(spalte.call("Angelegt" if de else "Equipped", 13.7, Spielstaende.ANGABE if Spielstaende.vorlage2 else Stil.DIM, 0.9))   # Zu 557 (8)
	kopf.add_child(spalte.call("Neu" if de else "New", 13.7, Stil.DIM, 0.9))
	t.add_child(kopf)
	var strich := ColorRect.new()
	strich.color = Color(Stil.DIM, 0.35)
	strich.custom_minimum_size.y = maxf(1.0, DP)
	t.add_child(strich)
	for r in zeilen:
		var h := HBoxContainer.new()
		var besser := int(r["besser"])
		h.add_child(spalte.call(String(r["wort"]), 15.0, Stil.TEXT, 1.8))
		h.add_child(spalte.call(String(r["vorher"]), 15.0, Stil.DIM, 0.9))
		h.add_child(spalte.call(String(r["nachher"]), 15.0, {1: GRUEN, -1: Spielstaende.mangel()}.get(besser, Stil.DIM), 0.9, besser != 0))   # 557 Runde 5 (Prüfer 19:47: „1 W6+3“ in Warnfarbe)
		t.add_child(h)
		# 519 GearDetails: der Hinweis der Zeile (Obergrenze, Schnitt) darunter, 10 dp eingerueckt, matt
		if String(r.get("notiz", "")) != "":
			var n := MarginContainer.new()
			n.add_theme_constant_override("margin_left", int(10 * DP))
			n.add_child(Stil.txt(String(r["notiz"]), 12, Stil.DIM))
			t.add_child(n)
	return t

func im_beutel(g: Dictionary) -> int:
	for i in z.beutel.size():
		if int(z.beutel[i]["uid"]) == int(g["uid"]): return i
	return -1

# GameState.equipFromBag: was dafuer herunter muss, kommt in die Tasche
func lege_an(g: Dictionary, neben := false) -> String:
	var i := im_beutel(g)
	if i < 0 or not hw.kann_tragen(g): return ""
	var war := Menue.fackel(hw)
	z.beutel.remove_at(i)
	for x in (hw.anlegen_nebenhand(g) if neben else hw.anlegen(g)): z.beutel.append(x)
	var f := fackel_satz(war)
	return f if f != "" else "%s: %s" % [Beute.name(g), Sprache.u("equipped")]

# die zweite Waffe des Kampfes (BrsHeld.zweite, Chef 25.12., „B“): aus der Tasche in den eigenen Platz, jede Waffe, die er führen
# darf; die bisherige kommt in die Tasche. Die Hauptwaffe und die Nebenhand bleiben, wie sie sind
func lege_zweite(g: Dictionary) -> String:
	var i := im_beutel(g)
	if i < 0 or not BrsHeld.ist_waffe(g) or not hw.kann_tragen(g): return ""
	z.beutel.remove_at(i)
	if hw.zweite != null: z.beutel.append(hw.zweite)
	hw.zweite = g
	return "%s: %s" % [Beute.name(g), Sprache.u("equipped")]

# was im Platz liegt: die Ausrüstung, im Platz „Zweitwaffe“ die zweite Waffe
func im_platz(platz: String): return hw.zweite if platz == BrsHeld.ZWEITE else hw.ding(platz)

func lege_ab(platz: String) -> void:
	if platz == BrsHeld.ZWEITE:
		if hw.zweite != null: z.beutel.append(hw.zweite)
		hw.zweite = null
		return
	var war := Menue.fackel(hw)
	var g = hw.ablegen(platz)
	if g != null: z.beutel.append(g)
	meldung(fackel_satz(war))

# 399.1 Light.torch: eine Fackel in der Nebenhand; torchChange: nur im Dunkeln (nachts draussen, in der Hoehle) sagt es etwas
var dunkel := false
static func fackel(h: BrsHeld) -> bool:
	var g = h.ding("OFF_HAND")
	return g != null and String(Beute.grundform(String(g["base"]))["art"]) == "LIGHT"

func fackel_satz(war: bool) -> String:
	if not dunkel or Menue.fackel(hw) == war: return ""
	return Sprache.t(Sprache.texte.get("benutzen", {}).get("torchLit" if Menue.fackel(hw) else "torchSnuffed", ""))

func frage_stueck(g: Dictionary) -> void:
	var de := Sprache.aktiv() == "de"
	var ok := hw.kann_tragen(g)
	if entwurf == "B":   # 557: Entwurf B, im Spiel weiter „“
		fenster_b(g)
		return
	var k: Array = [[Sprache.u("equip"), func(): meldung(lege_an(g)); baue(), ok]]
	k.append(["Wegwerfen" if de else "Discard", func(): frage_wegwerfen(g)])
	k.append([abbrechen(), func(): pass])
	dialog(Beute.name(g), farbe_von(g), stueck_zeilen(g), k)

func frage_wegwerfen(g: Dictionary) -> void:
	var de := Sprache.aktiv() == "de"
	var preis := Laden.verkaufspreis_von(hw, g)
	if not Bedienung.rueckfragen:   # 399.1 Rückfragen aus (MenuScreen.kt: if (!vm.confirmations) discard())
		wirf_weg(g)
		return
	if entwurf == "B" and Spielstaende.vorlage2:   # 557 Vorlage 2: Rueckfrage ohne Rahmen
		Spielstaende.frage(self, "Wirklich wegwerfen?" if de else "Really discard?", [
			Stil.txt(Menue.name_mit_seltenheit(g), 16, farbe_von(g)),
			Menue.last_aenderung(hw, z, -Tragkraft.last_gear(g)),   # Viktor (Chef 11.12., 06:37)
			Stil.txt(("Der Gegenstand ist danach verloren. Beim Händler bekämst du dafür %d Gold." if de else "The item will be gone for good. A trader would pay you %d gold for it.") % preis, 15)],
			"KREUZ", "Wegwerfen" if de else "Discard", Stil.WARN, func(): wirf_weg(g))
		return
	dialog("Wirklich wegwerfen?" if de else "Really discard?", farbe_von(g), [
		Stil.txt("%s (%s)" % [Beute.name(g), Sprache.t(BrsHeld.daten()["seltenheiten"][String(g["rarity"])].get("name", g["rarity"]))], 16, farbe_von(g)),
		Menue.last_aenderung(hw, z, -Tragkraft.last_gear(g)),
		Stil.txt(("Der Gegenstand ist danach verloren. Beim Händler bekämst du dafür %d Gold." if de else "The item will be gone for good. A trader would pay you %d gold for it.") % preis, 15)],
		[["Wegwerfen" if de else "Discard", func(): wirf_weg(g)], [abbrechen(), func(): pass]])

func wirf_weg(g: Dictionary) -> void:
	var i := im_beutel(g)
	if i >= 0: z.beutel.remove_at(i)
	meldung(("%s weggeworfen." if de_() else "%s discarded.") % Beute.name(g))
	baue()

# ---------------------------------------------------------------- Wegwerfen und Mehrfachauswahl
# Viktor (Chef 11.12., 06:30: „wenn wir noch einen Wegwerfknopf hätten … eine Multi-Auswahl treffen könnte und dann wegwerfen
# könnte. Und die Multi-Auswahl würde mir auch im Laden helfen … auf einmal verkaufen“): „Auswählen“ oben in der Tasche (und im Laden
# auf „Verkaufen“) schaltet die Auswahl an; Antippen setzt dann ein Häkchen statt das Fenster zu öffnen; unten „‹ ABBRECHEN“ und
# „× WEGWERFEN (n)“ (im Laden „VERKAUFEN (n) · x GOLD ›“), eine Rückfrage für alles (Bedienung.rueckfragen). Vorräte zählen als ganzer
# Stapel. Questdinge (art KEY) wirft man nie weg, wie man sie nie verkauft; Einzelstücke nur einzeln mit Rückfrage, nicht in der Auswahl.
var auswahl := false
var gewaehlt := {}                 # „d:<id>“ ein Vorrat als ganzer Stapel, „g:<uid>“ ein Stück Ausrüstung
var fuss_box: VBoxContainer        # unten: „‹ ZURÜCK“ oder in der Auswahl „‹ ABBRECHEN“ und die Tat
const NICHT_WAEHLBAR := {"quest": {"de": "Questgegenstände bleiben beim Helden.", "en": "Quest items stay with the hero."},
	"einzel": {"de": "Einzelstücke nur einzeln wegwerfen.", "en": "Discard unique items one at a time."}}

static func questding(id: String) -> bool: return String(Laden.ding(id).get("art", "")) == "KEY"
static func einzelstueck(g: Dictionary) -> bool:
	var u: Variant = g.get("unique")
	return u != null and String(u) != "" and String(u) != "false"

func zurueck_taste() -> void:
	if auswahl: ende_auswahl()
	else: zu.emit()

func ende_auswahl() -> void:
	auswahl = false
	gewaehlt.clear()
	baue()

## oben in der Liste: „AUSWÄHLEN ›“ rechts; in der Auswahl statt dessen der Hinweis [satz] und wie viel gewählt ist
func auswahl_kopf(satz: String) -> void:
	if not auswahl:
		var k := Spielstaende.knopf("neben", "Auswählen" if de_() else "Select", func(): auswahl = true; gewaehlt.clear(); baue())
		k.name = "Auswaehlen"
		inhalt.add_child(Spielstaende.knopfzeile(null, k))
		return
	var l := Stil.txt(satz, 14, Stil.DIM)
	l.name = "AuswahlSatz"
	l.custom_minimum_size.y = 48 * DP
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	inhalt.add_child(l)

## in der Auswahl vorn ein Kästchen; nicht Wählbares ([schluessel] leer) matt, ohne Kästchen
func mit_wahl(p: HBoxContainer, schluessel: String, _grund: String) -> void:
	if not auswahl: return
	var k: Control
	if schluessel == "":
		k = Control.new()
		k.custom_minimum_size = Vector2(22, 22) * DP
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.modulate.a = 0.4
	else:
		k = Menue.wahl_kaestchen(gewaehlt.has(schluessel))
		p.set_meta("wahl", schluessel)
	p.add_child(k)
	p.move_child(k, 0)
	for l in p.find_children("*", "Label", true, false): (l as Label).max_lines_visible = -1   # Pruefer: mit Kaestchen ist die Spalte schmaler, der Name nie abgeschnitten

func tippe_zeile(schluessel: String, grund: String, sonst: Callable) -> void:
	if not auswahl:
		sonst.call()
		return
	if schluessel == "":
		meldung(Sprache.t(NICHT_WAEHLBAR[grund]))
		return
	if gewaehlt.has(schluessel): gewaehlt.erase(schluessel)
	else: gewaehlt[schluessel] = true
	baue()

## Kästchen 22 dp: dunkler Grund, Rand matt; gewählt Rand und Haken in Gold
static func wahl_kaestchen(an: bool) -> Control:
	var c := Control.new()
	c.name = "Wahl"
	c.set_meta("gewaehlt", an)
	c.custom_minimum_size = Vector2(22, 22) * DP
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var r := Rect2(Vector2.ONE * DP, c.size - Vector2.ONE * 2 * DP)
		c.draw_rect(r, Color("0e0c0a"))
		c.draw_rect(r, Stil.GOLD if an else Color(Stil.DIM, 0.8), false, maxf(1.0, 1.5 * DP))
		if an: c.draw_polyline(PackedVector2Array([c.size * Vector2(0.24, 0.52), c.size * Vector2(0.43, 0.72), c.size * Vector2(0.78, 0.28)]), Stil.GOLD, maxf(1.5, 2.2 * DP), true))
	return c

## die gewählten Dinge, wie sie noch da sind: [{"ding": id, "anzahl": n}] und [{"ausruestung": g}]; Geschütztes fällt heraus
static func gewaehlte(z: Zustand, schluessel: Array) -> Array:
	var aus: Array = []
	for s: String in schluessel:
		if s.begins_with("d:"):
			var id := s.substr(2)
			if z.anzahl(id) > 0 and not Menue.questding(id): aus.append({"ding": id, "anzahl": z.anzahl(id)})
		elif s.begins_with("g:"):
			for g: Dictionary in z.beutel:
				if int(g["uid"]) == int(s.substr(2)) and not Menue.einzelstueck(g): aus.append({"ausruestung": g})
	return aus

static func stueckzahl(liste: Array) -> int:
	var n := 0
	for e: Dictionary in liste: n += int(e.get("anzahl", 1))
	return n

static func namen_von(liste: Array) -> String:
	return ", ".join(PackedStringArray(liste.map(func(e): return Beute.name(e["ausruestung"]) if e.has("ausruestung") else Laden.mit_anzahl(String(e["ding"]), int(e["anzahl"])))))

## was ein Händler für alles zahlen würde
static func erloes(hw: BrsHeld, liste: Array) -> int:
	var p := 0
	for e: Dictionary in liste:
		if e.has("ausruestung"): p += Laden.verkaufspreis_von(hw, e["ausruestung"]) if Laden.ausruestung_verkaeuflich(e["ausruestung"]) else 0
		elif Laden.verkaeuflich(String(e["ding"])): p += Laden.verkaufspreis(hw, String(e["ding"])) * int(e["anzahl"])
	return p

## wirft alles Gewählte weg (Geschütztes nie); gibt die Zahl der Gegenstände
static func wirf_weg_alle(z: Zustand, schluessel: Array) -> int:
	var liste := Menue.gewaehlte(z, schluessel)
	for e: Dictionary in liste:
		if e.has("ausruestung"): z.beutel.erase(e["ausruestung"])
		else: z.weg(String(e["ding"]), int(e["anzahl"]))
	return Menue.stueckzahl(liste)

static func gegenstaende_text(n: int, de: bool) -> String:
	if de: return "1 Gegenstand" if n == 1 else "%d Gegenstände" % n
	return "1 item" if n == 1 else "%d items" % n

func fuss_neu() -> void:
	if fuss_box == null: return
	for c in fuss_box.get_children():
		fuss_box.remove_child(c)
		c.queue_free()
	if not auswahl or reiter != "tasche":
		fuss_box.add_child(Spielstaende.knopfzeile(Spielstaende.knopf("neben", Sprache.u("back"), func(): zu.emit(), true), null))
		return
	var n := Menue.stueckzahl(Menue.gewaehlte(z, gewaehlt.keys()))
	var weg_ := Spielstaende.knopf("gefahr", ("Wegwerfen (%d)" if de_() else "Discard (%d)") % n, func(): frage_weg_mehrere(), false, n > 0)
	weg_.name = "WegwerfenAlle"
	fuss_box.add_child(Spielstaende.knopfzeile(Spielstaende.knopf("neben", abbrechen(), func(): ende_auswahl(), true), weg_))

func frage_weg_mehrere() -> void:
	var de := de_()
	var liste := Menue.gewaehlte(z, gewaehlt.keys())
	if liste.is_empty(): return
	var tu := func():
		var n := Menue.wirf_weg_alle(z, gewaehlt.keys())
		auswahl = false
		gewaehlt.clear()
		meldung(("%s weggeworfen." if de else "%s discarded.") % Menue.gegenstaende_text(n, de))
		baue()
	if not Bedienung.rueckfragen:
		tu.call()
		return
	Spielstaende.frage(self, "Wirklich wegwerfen?" if de else "Really discard?", [
		Stil.zeile(Laden.anzahl_gegenstaende(Menue.stueckzahl(liste), de).to_upper(), 14, Stil.GOLD, 3.0),
		Stil.txt(Menue.namen_von(liste), 14, Stil.DIM),
		Menue.last_aenderung(hw, z, -Menue.last_von_liste(liste)),
		Stil.txt(("Die Gegenstände sind danach verloren. Beim Händler bekämst du dafür %d Gold." if de else "The items will be gone for good. A trader would pay you %d gold for them.") % Menue.erloes(hw, liste), 15)],
		"KREUZ", "Wegwerfen" if de else "Discard", Stil.WARN, tu)

## einen Vorrat wegwerfen: „−  n  +“ und ALLE wie der Mengenkasten im Laden; bei einem Stück gleich die Rückfrage
func frage_weg_menge(id: String, n_: int, alle := false) -> void:
	var de := de_()
	var most := z.anzahl(id)
	if most < 1: return
	var n := clampi(n_, 1, most)
	var tu := func(): wirf_weg_vorrat(id, n)
	if most == 1 and not Bedienung.rueckfragen:
		tu.call()
		return
	var zl: Array = [Stil.txt(Laden.name(id) if most > 1 else Laden.mit_anzahl(id, n), 16, Color(SELTEN.get(String(Laden.ding(id).get("seltenheit", "COMMON")), "e6ddcb")))]
	var h := {}
	if most > 1:
		var neu_ := func(nn: int, ia: bool): (h["s"] as Node).queue_free(); frage_weg_menge(id, nn, ia)
		var mr := HBoxContainer.new()
		mr.name = "Menge"
		mr.alignment = BoxContainer.ALIGNMENT_CENTER
		mr.add_theme_constant_override("separation", int(10 * DP))
		mr.add_child(Menue.zahl_knopf("−", func(): neu_.call(n - 1, false), n > 1))
		var zahl := Stil.zeile(str(n), 34, Stil.BRIGHT)
		zahl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		zahl.custom_minimum_size.x = 64 * DP
		zahl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mr.add_child(zahl)
		mr.add_child(Menue.zahl_knopf("+", func(): neu_.call(n + 1, false), n < most))
		zl.append(mr)
		var al := Stil.zeile(Sprache.t(Laden.ALLE).to_upper(), 15, Stil.BRIGHT if alle or n == most else Stil.GOLD, 2.0)
		al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		al.custom_minimum_size.y = 40 * DP
		var ap := Spielstaende.tippbar(al, func(): neu_.call(most, true))
		ap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		zl.append(ap)
		zl.append(Stil.txt(Sprache.t(Laden.BESITZ) + "%d → %d" % [most, most - n], 14, Spielstaende.ANGABE))
	zl.append(Menue.last_aenderung(hw, z, -Tragkraft.last_von(id) * n))
	zl.append(Stil.txt(("Weg ist weg. Beim Händler bekämst du dafür %d Gold." if de else "Gone is gone. A trader would pay you %d gold for it.") % (Laden.verkaufspreis(hw, id) * n if Laden.verkaeuflich(id) else 0), 15))
	h["s"] = Spielstaende.frage(self, "Wirklich wegwerfen?" if de else "Really discard?", zl, "KREUZ",
		("Wegwerfen ×%d" if de else "Discard ×%d") % n if n > 1 else ("Wegwerfen" if de else "Discard"), Stil.WARN, tu)

func wirf_weg_vorrat(id: String, n: int) -> void:
	if Menue.questding(id) or n < 1 or z.anzahl(id) < n: return
	z.weg(id, n)
	meldung(("%s weggeworfen." if de_() else "%s discarded.") % Laden.mit_anzahl(id, n))
	baue()

# Viktor (Chef 11.12., 06:37: „hier fehlt mir noch die Last … bei Verkaufen und Kaufen, damit man … beurteilen kann, ob man ein
# Problem kriegt … ob er endlich wieder ausreichend wenig Gewicht hat“; 06:39: „das Gewicht fehlt auch grundsätzlich bei den Items“):
# Gewicht je Gegenstand („Last 3“, Vorrat „Last 0,5 je Stück“) und vor jedem Handel und Wegwerfen „Last 41 → 38 / 40“, rot, solange
# es über der Grenze bleibt oder darüber kommt. Zahlen aus Tragkraft (werte.json „tragkraft“).
static func zahl(x: float) -> String:
	var t := str(int(x)) if is_equal_approx(x, roundf(x)) else "%.1f" % x
	return t.replace(".", ",") if Sprache.aktiv() == "de" else t

static func last_wort() -> String: return "Last" if Sprache.aktiv() == "de" else "Load"
static func last_je(id: String) -> String:
	return "%s %s%s" % [Menue.last_wort(), Menue.zahl(Tragkraft.last_von(id)), " je Stück" if Sprache.aktiv() == "de" else " each"]
static func last_stueck(g: Dictionary) -> String: return "%s %s" % [Menue.last_wort(), Menue.zahl(Tragkraft.last_gear(g))]

static func last_von_liste(liste: Array) -> float:
	var n := 0.0
	for e: Dictionary in liste: n += Tragkraft.last_gear(e["ausruestung"]) if e.has("ausruestung") else Tragkraft.last_von(String(e["ding"])) * int(e["anzahl"])
	return n

## „Last 41 → 38 / 40“; rot, wenn es danach über der Grenze ist
static func last_aenderung(hw: BrsHeld, z: Zustand, um: float) -> Label:
	var vor := Tragkraft.last(hw, z)
	var nach := maxf(0.0, vor + um)
	var gr := Tragkraft.grenze(hw, z)
	var a := str(ceili(vor - 0.001)); var b := str(ceili(nach - 0.001))
	if a == b and not is_zero_approx(um):   # Pruefer: 3 Kraeuter (0,3) zeigten „41 → 41“; dann mit einer Stelle hinter dem Komma
		a = Menue.zahl(snappedf(vor, 0.1)); b = Menue.zahl(snappedf(nach, 0.1))
	var l := Stil.txt("%s: %s → %s / %d" % [Menue.last_wort(), a, b, gr], 14, ZUSTAND_ROT if nach > gr else Spielstaende.ANGABE)
	l.name = "LastAenderung"
	return l

static func zahl_knopf(t: String, tat: Callable, an: bool) -> Control:
	var l := Stil.zeile(t, 30, Stil.BRIGHT if an else Stil.DIM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(56, 56) * DP
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p := Spielstaende.tippbar(l, tat if an else func(): pass)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.set_meta("an", an)
	return p

func de_() -> bool: return Sprache.aktiv() == "de"

# 214: was in der Tasche an den Platz passt; Tragbares zuerst, dann Seltenheit, Stufe (1291a D: die Nebenhand nimmt nur Schild und
# Fackel, keine Einhandwaffe mehr)
func passend(platz: String) -> Array:
	var l: Array = z.beutel.filter(func(g): return BrsHeld.ist_waffe(g) if platz == BrsHeld.ZWEITE else String(Beute.grundform(String(g["base"]))["slot"]) == platz)
	l.sort_custom(func(a, b):
		if hw.kann_tragen(a) != hw.kann_tragen(b): return hw.kann_tragen(a)
		return Menue.vor(a, b))
	return l

func platzname(platz: String) -> String: return Sprache.t(BrsHeld.daten()["plaetze"][platz])

# 557 (Chef 04.11., 12:38: „noch eine andere Stelle im Spiel im neuen Design dazupacken, um einen besseren Eindruck (vorher-nachher)
# zu gewinnen“): Wechselliste eines Platzes als Entwurf B „ohne Kasten“ (549a), im Spiel weiter „“ (Kasten wie alt) bis zum Urteil
static var entwurf := "B"   # 557 eingeschaltet (Archiv 05.11., 08:18: „557 wie gebaut“; Runde 5 Vorlage 2 mit Mängelton, Chef 04.11., 19:54)

func waehle(platz: String) -> void:
	if entwurf == "B":
		_waehle_b(platz)
		return
	var de := Sprache.aktiv() == "de"
	var l := passend(platz)
	var zeilen: Array = []
	if l.is_empty(): zeilen.append(Stil.txt("Nichts Passendes im Beutel." if de else "Nothing in the bag fits.", 15, Stil.DIM))
	var schleier := {}   # 399.1 (Test 139.10): ein Lambda haelt den Wert von damals; die Liste wird erst unten zum Kasten
	for g in l:
		# 521: Zeile wie in der Tasche; nicht Tragbares matt mit dem Grund darunter wie alt (MenuScreen choose)
		var p: Control = ausruestungszeile(g)   # 870.4: jeder darf alles tragen
		tippbar(p, func():
			schleier["k"].queue_free()
			dialog(Beute.name(g), farbe_von(g), stueck_zeilen(g), [[Sprache.u("equip"), func(): meldung(lege_zweite(g) if platz == BrsHeld.ZWEITE else lege_an(g)); baue(), hw.kann_tragen(g)],
				[Sprache.u("back"), func(): waehle(platz)]]))
		zeilen.append(p)
	schleier["k"] = dialog(platzname(platz), Stil.GOLD, zeilen, [[Sprache.u("back"), func(): pass]])   # 618

# 557 Entwurf B: ganzer Schirm schwarz, Titel ohne Rahmen mit Zierlinie, oben was angelegt ist (nur Auskunft, ohne „›“), darunter je
# Stueck eine Zeile zwischen feinen Goldlinien, ueber die ganze Breite antippbar (mindestens 56 dp, dunkel beim Antippen): links das
# Bild (Behaelter, Rahmen bleibt: 549a Punkt 5), Name in der Farbe der Seltenheit, darunter Art, Platz, Wert; rechts das Urteil
# (▲ besser, ▼ schlechter, ◆ gemischt: Chef 12:01 „das in der Mitte … wird gar nicht bewertet“) und goldenes „›“; nicht Tragbares
# matt mit dem Grund. Unten „‹ ZURÜCK“ als Nebenwahl. Antippen oeffnet das Fenster des Stuecks wie bisher (Anlegen, Zurueck).
func _waehle_b(platz: String) -> void:
	var de := Sprache.aktiv() == "de"
	var schirm := ColorRect.new()
	schirm.color = Color.BLACK
	schirm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	schirm.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(schirm)
	var zu := func(): schirm.queue_free()
	Zurueck.melde(schirm, zu)
	var rand := MarginContainer.new()
	rand.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for sd in ["left", "right"]: rand.add_theme_constant_override("margin_" + sd, int(20 * DP))
	rand.add_theme_constant_override("margin_top", int(36 * DP)); rand.add_theme_constant_override("margin_bottom", int(16 * DP))
	schirm.add_child(rand)
	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", 0)
	rand.add_child(spalte)
	var kopf := Stil.zeile(platzname(platz).to_upper(), 22, Stil.GOLD, 3.0)
	kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spalte.add_child(kopf)
	spalte.add_child(Stil.luecke(6))
	spalte.add_child(Spielstaende.zier())
	spalte.add_child(Stil.luecke(8))
	if platz == "OFF_HAND":   # [1380.hinweis] (1291a D, Chef 16.11., 10:37: die Nebenhand nimmt nur Schild und Fackel)
		var hin := Stil.txt("Die Nebenhand hält einen Schild oder eine Fackel." if de else "The off hand holds a shield or a torch.", 15, Stil.DIM)
		hin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		spalte.add_child(hin)
		spalte.add_child(Stil.luecke(8))
	var an = im_platz(platz)
	var jetzt := HBoxContainer.new()
	jetzt.add_theme_constant_override("separation", int(14 * DP))
	jetzt.custom_minimum_size.y = 56 * DP
	var jt := Stil.zeile(("Angelegt" if de else "Equipped").to_upper(), 13, Spielstaende.ANGABE if Spielstaende.vorlage2 else Stil.DIM, 2.0)   # Zu 557 (8)
	jt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	jt.custom_minimum_size.x = 60 * DP
	jetzt.add_child(jt)
	if Spielstaende.vorlage2 and an != null:   # Pruefer 07:46 (557a B): nur dem Angelegten fehlte das Bild, jede Zeile darunter hat eines
		var jb := Menue.bild_feld("stueck-%s-%s" % [an["base"], an["rarity"]], 40)
		jb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		jetzt.add_child(jb)
	var jn := Stil.zeile(Beute.name(an) if an != null else ("nichts" if de else "nothing"), 16, farbe_von(an) if an != null else Stil.DIM)
	jn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	jn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	jn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if an != null:   # Helfer 13:04: angelegt nur der Name; darunter Art, Platz, Wert wie in den Zeilen
		var jv := VBoxContainer.new()
		jv.add_theme_constant_override("separation", int(2 * DP))
		jv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		jv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		jv.add_child(jn)
		var ju := Menue.listen_zeile_b(an)
		if ju != "":
			var jl := Menue.punkt_zeile(Stil.zeile(ju, 13, Stil.DIM), ju)
			jl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			jv.add_child(jl)
		jetzt.add_child(jv)
	else: jetzt.add_child(jn)
	spalte.add_child(jetzt)
	spalte.add_child(Spielstaende.linie())
	var rolle := ScrollContainer.new()
	rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolle.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	rolle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spalte.add_child(rolle)
	var liste := VBoxContainer.new()
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	liste.add_theme_constant_override("separation", 0)
	rolle.add_child(liste)
	var l := passend(platz)
	if l.is_empty(): liste.add_child(Stil.txt("Nichts Passendes im Beutel." if de else "Nothing in the bag fits.", 15, Stil.DIM))
	for g in l:
		if liste.get_child_count() > 0: liste.add_child(Spielstaende.linie())
		liste.add_child(_wechsel_zeile_b(g, platz, zu, de))
	spalte.add_child(Spielstaende.linie())
	if Spielstaende.vorlage2:   # 557 Runde 4 (Chef 17:40, 549a (9)): „‹ ZURÜCK“ links, nicht mittig, so gross wie jeder Knopf
		spalte.add_child(Spielstaende.knopfzeile(Spielstaende.knopf("neben", Sprache.u("back"), zu, true), null))
		Spielstaende.folge_inhalt(spalte, rolle, liste)   # 557a B: „Zurück“ am Inhalt, fest unten nur, wenn die Liste rollt
		Menue.wuerfel_lesbar(spalte)
		return
	var z := HBoxContainer.new()
	z.custom_minimum_size.y = 52 * DP
	z.alignment = BoxContainer.ALIGNMENT_CENTER
	z.mouse_filter = Control.MOUSE_FILTER_IGNORE
	z.add_child(Stil.zeile("‹  " + Sprache.u("back").to_upper(), 14, Stil.GOLD, 2.0))   # Nebenwahl (549a Punkt 4)
	spalte.add_child(Spielstaende.tippbar(z, zu))

# 557 (Helfer 13:07: Roben zeigten keinen Wert, nur der Plattenpanzer „RK 18“): ohne Kennwert (Roben, Ringe, Umhaenge …) stehen die zwei
# ersten Boni kurz an seiner Stelle („+2 GES · +2 RK“), damit jede Zeile eine Zahl hat; sonst wie Gear.listLine
static func listen_zeile_b(g: Dictionary) -> String:
	var t := Beute.listen_zeile(g)
	if Beute.kennwert(g) != "" or g.get("rolls", []).is_empty(): return t
	var teile: Array = []
	for r in g["rolls"]:     # 870.7: Zusatzeigenschaften nach dem BRS im Wortlaut des Fensters (Beute.zusatz_text)
		teile.append(Beute.zusatz_text(r))
		if teile.size() == 2: break
	var k := " · ".join(PackedStringArray(teile)) + (" …" if g["rolls"].size() > 2 else "")
	return k if t == "" else t + " · " + k

func _wechsel_zeile_b(g: Dictionary, platz: String, zu: Callable, de: bool) -> Control:
	var ok := hw.kann_tragen(g)
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", int(14 * DP))
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.custom_minimum_size.y = 64 * DP
	var bild := Menue.stueck_rahmen(g, 46)
	bild.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not ok: bild.modulate.a = 0.5
	r.add_child(bild)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(2 * DP))
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var n := Stil.zeile(Beute.name(g), 16, farbe_von(g) if ok else Color(farbe_von(g), 0.5))
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n.custom_minimum_size.x = 60 * DP
	v.add_child(n)
	var unten := Menue.listen_zeile_b(g)
	if unten == "": unten = Testmodus.gross_anfang(Sprache.t(BrsHeld.daten()["seltenheiten"][String(g["rarity"])].get("name", g["rarity"])))
	if zweihaendig(g) and not unten.containsn("zweih") and not Beute.name(g).containsn("zweih"): unten += " · " + ("zweihändig" if de else "two-handed")
	var zweite := platz == BrsHeld.ZWEITE   # zweite Waffe: kein Urteil (der Vergleich mäße sie an der Hauptwaffe), Antippen wählt sie
	var u = Vergleich.von(hw, g).urteil() if ok and not zweite else null
	var wort := ""
	if u == 1: wort = "besser" if de else "better"
	elif u == -1: wort = "schlechter" if de else "worse"
	elif u == 0: wort = "gemischt" if de else "mixed"
	if wort != "": unten += " · " + wort
	# 521 (Chef 03.11., 23:23, „nicht tragbar“ matt mit dem Grund; seit 644a A die Mindeststufe): wie die Zeile der Tasche
	for sz in Menue.sperr_zeile(hw, g): v.add_child(sz)
	var ul := Menue.punkt_zeile(Stil.zeile(unten, 13, Stil.DIM), unten)
	ul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ul.custom_minimum_size.x = 60 * DP
	v.add_child(ul)
	r.add_child(v)
	if u != null:
		var pf := Stil.zeile("▲" if u == 1 else ("▼" if u == -1 else "◆"), 18, GRUEN if u == 1 else (Spielstaende.mangel() if u == -1 else Stil.BRIGHT))   # wie das Fenster
		pf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(pf)
	var c := Control.new()   # goldenes „›“ wie die Hauptwahl der Spielstaende
	c.custom_minimum_size = Vector2(9 * DP, 16 * DP)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var m := c.size / 2
		var a := 4.0 * DP
		c.draw_polyline(PackedVector2Array([m + Vector2(-a * 0.55, -a * 1.5), m + Vector2(a * 0.75, 0), m + Vector2(-a * 0.55, a * 1.5)]), Stil.BRIGHT if ok else Color(Stil.DIM, 0.6), 1.8 * DP, true))
	r.add_child(c)
	var rand := MarginContainer.new()
	rand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rand.add_theme_constant_override("margin_top", int(6 * DP)); rand.add_theme_constant_override("margin_bottom", int(6 * DP))
	rand.add_child(r)
	return Spielstaende.tippbar(rand, func():
		zu.call()
		if zweite and ok:
			meldung(lege_zweite(g)); baue()
			return
		fenster_b(g, func(): meldung(lege_an(g)); baue(), func(): waehle(platz)))

# ---------------------------------------------------------------- 557 / 524.1 Gegenstandsfenster im Stil B
# Chef 04.11., 13:32 („524.1 nach B in 557“): der aeussere Goldrahmen bleibt (Entscheidung, 549a (3)), innen nur Linien und Abstand.
# Kopf: Bild (Behaelter mit Rahmen der Seltenheit, 549a (5)), Name in seiner Farbe, darunter Seltenheit und Art; gleich darunter das Urteil
# als Zeile (▲ gruen „Besser“, ▼ rot „Schlechter“, ◆ gold „Gemischt“, dieselben Zeichen wie die Wechselliste) und was abgelegt wird.
# Dann die Grundzahlen (Tragort, Schaden oder RK, Finesse und Fernkampf erklaert), die Boni in Gold (kein Hellblau), verpuffte und zum
# Teil verpuffte matt mit „wirkt nicht“ oder „wirkt +n (Obergrenze)“, die Warnungen, die Tabelle, „Händler zahlt n Gold“. Unten
# „× WEGWERFEN“ als Nebenwahl links, „ANLEGEN ›“ als Hauptwahl rechts; Abbrechen ueber Zurueck oder Tippen daneben (526).
# [anlegen]: was „Anlegen“ tut (Tasche: lege_an; Wechselliste: an den gewaehlten Platz); [zurueck]: wohin Zurueck fuehrt (sonst nur zu)
func fenster_b(g: Dictionary, anlegen := Callable(), zurueck := Callable()) -> Control:
	var de := Sprache.aktiv() == "de"
	var ok := hw.kann_tragen(g)
	var h := {}
	var schleier := Rueckfrage.schleier(self, func():
		(h["s"] as Node).queue_free()
		if zurueck.is_valid(): zurueck.call())
	h["s"] = schleier
	schleier.color = Color(0, 0, 0, 0.86)
	var mitte: Container = Spielstaende.oben() if Spielstaende.vorlage2 else CenterContainer.new()   # 557a B: oben wie jeder Schirm
	mitte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	schleier.add_child(mitte)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(8 * DP))
	var breite := get_viewport_rect().size.x - 2 * 16 * DP - 2 * 14 * DP
	if Spielstaende.vorlage2:   # Zu 557 (1), (2) (Chef 16:42: „beim Gegenstand neu, da ist er noch rum“): ohne Rahmen wie Rueckfrage
		# und Mengenkasten, so breit wie sie, Grund deckend (Pruefer 16:43: Reiterkacheln, Seitenkasten, SCHLIESSEN schienen durch)
		schleier.color = Color.BLACK
		breite = get_viewport_rect().size.x - 48 * DP
	v.custom_minimum_size.x = breite
	mitte.add_child(Rueckfrage.halte(v if Spielstaende.vorlage2 else Stil.rahmen(v)))
	var inhalt: VBoxContainer = v
	if Spielstaende.vorlage2:   # 605 (Chef 08.11., 15:57, Bild t268-kopffeld): bei vielen Boni und Notizen im Vergleich lag der Fuss unter dem Schirm
		inhalt = _rollend(v)
	for c in Menue.stueck_zeilen_b(hw, g): inhalt.add_child(c)
	inhalt.add_child(Spielstaende.linie())
	var zu := func(): schleier.queue_free()
	var an_c := anlegen if anlegen.is_valid() else func(): meldung(lege_an(g)); baue()
	if Spielstaende.vorlage2:   # 557 Vorlage 2 (Chef 14:26): „‹ ABBRECHEN“ links, ANLEGEN rechts
		# 557 Runde 4 (Chef 17:44, Variante B): Wegwerfen und Nebenhand echte Knoepfe, so gross wie Abbrechen und Anlegen, in zwei Reihen
		# zu je zwei: oben „× WEGWERFEN“ (Warnfarbe wie in der Rueckfrage, Chef 17:43) links und „NEBENHAND ›“ rechts, unten „‹ ABBRECHEN“
		# und „ANLEGEN ›“ (Pruefer 17:12: Wegwerfen und Nebenhand standen zu nah beieinander)
		var oben: Array = [Spielstaende.knopf("gefahr", "Wegwerfen" if de else "Discard", func(): zu.call(); frage_wegwerfen(g), true)]
		v.add_child(Spielstaende.fuss(func(): schleier.queue_free(); if zurueck.is_valid(): zurueck.call(), "", Sprache.u("equip"), Stil.BRIGHT, func(): zu.call(); an_c.call(), ok, oben))
		Menue.wuerfel_lesbar(v)
		return schleier
	var unten := HBoxContainer.new()
	unten.mouse_filter = Control.MOUSE_FILTER_IGNORE
	unten.add_child(Spielstaende.nebenwahl("KREUZ", "Wegwerfen" if de else "Discard", func(): zu.call(); frage_wegwerfen(g)))
	var mitte_ := Control.new()
	mitte_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mitte_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	unten.add_child(mitte_)
	var an_ := anlegen if anlegen.is_valid() else func(): meldung(lege_an(g)); baue()
	unten.add_child(Spielstaende.hauptwahl(Sprache.u("equip"), func(): zu.call(); an_.call(), ok))
	v.add_child(unten)
	return schleier

# 605 (Chef 08.11., 15:57: aus leerem Kopffeld die goettliche Kapuze, „nur Wegwerfen, kein Anlegen“, Zurueck fehlt; Bild t268-kopffeld):
# Kopf, Boni und Vergleich (je gedeckeltem Attribut eine Notiz in zwei Zeilen) wurden hoeher als der Schirm, „Abbrechen“ und „Anlegen“
# lagen darunter. Wie alt (Dialogs.kt 64–104: Inhalt in verticalScroll mit heightIn, Knoepfe fest darunter): der Inhalt rollt in [v],
# so hoch er ist, hoechstens bis der Fuss unten noch ganz im Schirm steht; besser als alt: die Hoehe aus dem Schirm statt fester 520 dp.
# Gibt die Spalte zurueck, in die der Inhalt kommt; was danach in [v] kommt (der Fuss), steht unter der Rolle fest.
func _rollend(v: VBoxContainer) -> VBoxContainer:
	var rolle := ScrollContainer.new()
	rolle.name = "Rolle"
	rolle.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolle.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	Spielstaende.rollhinweis(rolle)   # Chef 27.12. (👍 Telegram 454514280): Winkel, solange es nach unten weitergeht
	v.add_child(rolle)
	var innen := VBoxContainer.new()
	innen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	innen.add_theme_constant_override("separation", v.get_theme_constant("separation"))
	rolle.add_child(innen)
	var passe := func():
		if not is_instance_valid(rolle) or not rolle.is_inside_tree(): return
		var fuss := 0.0
		for c in v.get_children():
			if c != rolle and c is Control and (c as Control).visible: fuss += (c as Control).get_combined_minimum_size().y + v.get_theme_constant("separation")
		var frei := get_viewport_rect().size.y - Spielstaende.OBEN_DP * DP - 16 * DP - fuss
		var h := minf(innen.get_combined_minimum_size().y, maxf(0.0, frei))
		if absf(rolle.custom_minimum_size.y - h) > 0.5: rolle.custom_minimum_size.y = h
	innen.minimum_size_changed.connect(passe)
	v.child_entered_tree.connect(func(_k): passe.call_deferred())
	get_viewport().size_changed.connect(passe)
	rolle.tree_exiting.connect(func(): if get_viewport().size_changed.is_connected(passe): get_viewport().size_changed.disconnect(passe))
	passe.call_deferred()
	return innen

# Name mit Seltenheit in Klammern, „Göttlicher Ring Thors“ ohne „(göttlich)“ dahinter: steht sie schon im Namen, nicht doppelt
# (Pruefer 17:12 zur Rueckfrage Wegwerfen)
static func name_mit_seltenheit(g: Dictionary) -> String:
	var n := Beute.name(g)
	var s := Sprache.t(BrsHeld.daten()["seltenheiten"][String(g["rarity"])].get("name", g["rarity"]))
	return n if n.containsn(s) else "%s (%s)" % [n, s]

# Pruefer 17:12: „1W6“ liest sich in Alegreya wie „IW6“ (die Eins ist dort ein I mit Faehnchen, auch in den Ziffernformen lnum, tnum):
# nur in der Darstellung ein festes Leerzeichen zwischen Anzahl und W („1 W6“), der Wuerfeltext aus den Daten bleibt
const _WUERFEL := "(\\d)W(\\d)"
static func wuerfel_lesbar(wurzel: Node) -> void:
	var re := RegEx.create_from_string(_WUERFEL)
	for l in wurzel.find_children("*", "Label", true, false):
		if re.search(l.text): l.text = re.sub(l.text, "$1\u00a0W$2", true)

static func stueck_zeilen_b(hw: BrsHeld, g: Dictionary) -> Array:
	var de := Sprache.aktiv() == "de"
	var sp := "de" if de else "en"
	var d := BrsHeld.daten()
	var b := Beute.grundform(String(g["base"]))
	var farbe := Color(SELTEN.get(String(g["rarity"]), "e6ddcb"))
	var fett := func(l: Label) -> Label:
		l.add_theme_constant_override("outline_size", int(DP * 0.6)); l.add_theme_color_override("font_outline_color", l.get_theme_color("font_color"))
		return l
	var satz := func(t: String, gr: float, f: Color) -> Label:
		var l := Stil.zeile(Spielstaende.ohne_waise(t), gr, f)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 60 * DP
		return l
	var z_: Array = []
	# Kopf
	var kopf := HBoxContainer.new()
	kopf.add_theme_constant_override("separation", int(12 * DP))
	if Spielstaende.vorlage2:   # Zu 557 (1): Bild im Kopf frei, ohne Goldkaestchen (wie der Mengenkasten)
		var bf := Menue.bild_feld("stueck-%s-%s" % [g["base"], g["rarity"]], 48)
		bf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		kopf.add_child(bf)
	else: kopf.add_child(Menue.stueck_rahmen(g, 52))
	var kv := VBoxContainer.new()
	kv.add_theme_constant_override("separation", int(2 * DP))
	kv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Pruefer 07:46 (557a B): der Name stand mittig neben dem Bild 29 px tiefer als jeder Titel; oben wie der Kopf jedes Fensters
	kv.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if Spielstaende.vorlage2 else Control.SIZE_SHRINK_CENTER
	# 870.7: kein „+n“ mehr am Namen (557 Runde 5); die Guete steht unten bei den Grundzahlen ([870.14.ding.guete])
	var nl: Label = fett.call(satz.call(Beute.name(g), 19, farbe))
	kv.add_child(nl)
	var selten := Testmodus.gross_anfang(Sprache.t(d["seltenheiten"][String(g["rarity"])]["name"]))
	var art := String(b[sp])
	var art_z := selten + ((String(d["endungen"][String(b["geschlecht"])]) if de else "") + " " + art if not Beute.name(g).containsn(art) else "")
	if Spielstaende.vorlage2 and Beute.name(g).containsn(art) and Beute.name(g).containsn(selten):   # Pruefer 17:12: „Göttlicher Ring …“, darunter
		art_z = ""   # noch einmal „Göttlich“: was der Name sagt, steht nicht doppelt da (wie stueck_zeilen, 524)
	if art_z != "": kv.add_child(satz.call(art_z, 13, Color(farbe, 0.8)))
	kopf.add_child(kv)
	z_.append(kopf)
	if Spielstaende.vorlage2: z_.append(Spielstaende.zier())   # Chef 16:51 (549a (8)): Kopf zuerst, gleich darunter die Zierlinie
	# Urteil als Zeile (statt Band): Zeichen und Satz in der Farbe des Urteils, darunter was abgelegt wird
	var v: Vergleich = Vergleich.von(hw, g) if hw.kann_tragen(g) and not hw.ausruestung.values().any(func(x): return x != null and int(x["uid"]) == int(g["uid"])) else null
	if v:
		var u = v.urteil()
		var uf: Color = {1: GRUEN, -1: Spielstaende.mangel(), 0: Stil.BRIGHT}.get(u, Stil.DIM)
		var ur := HBoxContainer.new()
		ur.add_theme_constant_override("separation", int(8 * DP))
		if u != null:
			var zl := Stil.zeile({1: "▲", -1: "▼", 0: "◆"}[u], 17, uf)
			zl.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			ur.add_child(zl)
		var ut: Label = fett.call(satz.call(v.satz(), 15, uf))
		ut.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ur.add_child(ut)
		z_.append(ur)
		if not v.ersetzt.is_empty():
			var anderer := v.ersetzt.any(func(x): return String(Beute.grundform(String(x["base"]))["slot"]) != String(b["slot"]))
			z_.append(satz.call(("Ersetzt: " if de else "Replaces: ") + ", ".join(PackedStringArray(v.ersetzt.map(func(x): return Beute.name(x)))), 13, Spielstaende.mangel() if anderer else Stil.DIM))
	# 549a (8): keine zweite schlichte Linie unter der Zierlinie; Abstand statt Linie
	z_.append(Stil.luecke(4) if Spielstaende.vorlage2 else Spielstaende.linie())
	# Grundzahlen
	var waffe := Beute.ist_waffe(b)
	var zwei := waffe and bool(b["zweihaendig"])
	var wo := String(d["plaetze"][String(b["slot"])][sp])
	if zwei: wo = "Beide Hände" if de else "Both hands"
	elif waffe: wo = "Haupthand" if de else "Main hand"   # [1380.wo.waffe] (1291a D: die Nebenhand hält nur Schild oder Fackel)
	wo += (" · Stufe " if de else " · Level ") + str(int(g["ilvl"]))
	var gewicht := String(b.get("gewicht", "NONE"))
	if gewicht != "NONE": wo += " · " + Sprache.t(d["ruestungsarten"].get(gewicht, {"de": "Stoff", "en": "cloth"}))
	var wl: Label = satz.call(wo, 13.5 if Spielstaende.vorlage2 else 13.0, Spielstaende.mangel() if zwei else (Spielstaende.ANGABE if Spielstaende.vorlage2 else Stil.DIM))   # Zu 557 (8)
	z_.append(fett.call(wl) if zwei else wl)
	if String(b["art"]) == "LIGHT":
		z_.append(satz.call("Pech und Werg auf einem Stock. In der Nebenhand, statt eines Schilds. Im Dunkeln siehst du weiter als mit einem Leuchtfunken. Brennt, solange du sie trägst." if de else
			"Pitch and tow on a stick. Held in the off hand, instead of a shield. In the dark you see further than with a Lightspark. Burns as long as you carry it.", 14, Stil.TEXT))
	# 870.7 ([870.14.ding.…]): wie stueck_zeilen_von: Schaden mit Guete (944: ohne Würfel), Grundwert, Schutzwert mit Guete, Guete, Fertigkeit
	if waffe:
		z_.append(fett.call(satz.call(schaden_text(g, de), 16, Stil.TEXT)))
		z_.append(satz.call(grundwert_text(g, de), 13, Stil.DIM))
		if wuerfe_text(g, de) != "": z_.append(satz.call(wuerfe_text(g, de), 13, Stil.DIM))
	elif hat_kennwert(g):
		z_.append(fett.call(satz.call(("Schutzwert %d" if de else "Protection %d") % Beute.schutzwert(g), 16, Stil.TEXT)))
	if hat_kennwert(g): z_.append(satz.call(guete_text(g, de), 14, guete_farbe(g)))
	if merkmale and zustand_von(g) > 0: z_.append(satz.call(zustand_text(g, de), 14, zustand_farbe(g)))   # 756
	if fertigkeit_text(g, de) != "": z_.append(satz.call(fertigkeit_text(g, de), 13, Stil.DIM))
	# Boni: wirksam in Gold; was die Obergrenze ganz oder zum Teil schluckt, matt mit dem, was wirkt
	if not g.get("rolls", []).is_empty():
		z_.append(Spielstaende.linie())
		var wk := Vergleich.wirkung(hw, g) if hw.kann_tragen(g) else {}
		for r in g["rolls"]:
			var a := String(r[0]); var w := int(r[1])
			var t := Beute.zusatz_text(r)     # 870.7: Wortlaut STORY-BRS-HELD.md
			var e: Array = wk.get(a, [w, w]) if a != "SKILL" else [w, w]     # Fertigkeit +n hat keine Obergrenze (BrsHeld.fertigkeit_bonus)
			if e.size() > 2 and int(e[1]) != int(e[2]):   # alle Attribute: je Attribut verschieden viel (Helfer 14:18: „wirkt nur teils“ sagte zu wenig)
				z_.append(satz.call(t + (" – wirkt +%d bis +%d (Obergrenze)" if de else " – gives +%d to +%d (limit)") % [int(e[1]), int(e[2])], 15, Stil.DIM))
			elif int(e[1]) == 0: z_.append(satz.call(t + (" – wirkt nicht (Obergrenze)" if de else " – no effect (limit)"), 15, Stil.DIM))
			elif int(e[1]) < w:
				var pz := "%" if Beute.zusatz_prozent(a) else ""
				z_.append(satz.call(t + (" – wirkt +%d%s (Obergrenze)" if de else " – gives +%d%s (limit)") % [int(e[1]), pz], 15, Stil.DIM))
			else: z_.append(satz.call(t, 16, Stil.BRIGHT))
	# Warnungen (870.4: Tragen nach BRS)
	for t in Menue.tragen_hinweise(hw, g): z_.append(satz.call(t[0], 15 if t[1] else 13, Spielstaende.mangel() if t[1] else Stil.DIM))
	# Helfer 14:18: die Sammelzeile „Attribute: … Bonus wirkt nicht“ der Tabelle widersprach den Bonuszeilen („wirkt +1“: was das Stueck
	# selbst bringt; die Sammelzeile: gegen das, was es ersetzt). Jede Bonuszeile sagt schon, was die Obergrenze schluckt: hier ohne sie.
	# 701 (Chef 08.11., 20:37 „wirkt überbordend“): ohne jede Zeile, die nur den Deckel wiederholt („doppelt“, Vergleich.von)
	var tz: Array = v.zeilen.filter(func(x): return not bool(x.get("doppelt", false))) if v else []
	if not tz.is_empty():
		z_.append(Spielstaende.linie())
		z_.append(vergleich_tabelle(tz, de))
	if Laden.ausruestung_verkaeuflich(g):
		z_.append(satz.call(("Händler zahlt %d Gold" if de else "A trader pays %d gold") % Laden.verkaufspreis_von(hw, g), 13.5 if Spielstaende.vorlage2 else 13.0, Stil.BRIGHT if Spielstaende.vorlage2 else Stil.GOLD))   # Zu 557 (8)
	return z_

# PaperDoll: links Kopf, Umhang, Oberkoerper, Arme, Beine; rechts Amulett, Ring, Haupthand, Nebenhand; der Held dazwischen
func ausruestung() -> void:
	var de := Sprache.aktiv() == "de"
	var puppe := HBoxContainer.new()
	# 581 (Abgleich 512b): 2 × 96 + 165 + 2 × 6 dp waren 369 dp in 361 dp Kasten, die Seite wurde 16 px breiter und die Reiter
	# sprangen; mit 2 dp Abstand passt die Puppe bei Figur in alter Groesse (520)
	puppe.add_theme_constant_override("separation", int(2 * DP))
	for seite in [["HEAD", "CLOAK", "CHEST", "ARMS", "LEGS"], ["AMULET", "RING", "MAIN_HAND", "OFF_HAND", BrsHeld.ZWEITE]]:
		var spalte := VBoxContainer.new()
		spalte.add_theme_constant_override("separation", int(4 * DP))
		spalte.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for platz in seite:
			if Beute.platz_an(platz): spalte.add_child(fach(platz))
		puppe.add_child(spalte)
		if seite[0] == "HEAD":
			# 520 (Chef 03.11., 23:19 „Warum ist der Held so klein?“, 23:21 „Größe jetzt“): wie PaperDoll alt (GearUi.kt 274)
			# HeroTurntable mit 1,1 dp je Bildpunkt (150 × 230), nicht 0,62 wie im Reiter Held
			var t := Drehteller.new(HeldFigur.wahl(hw, z), 1.1)
			t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			puppe.add_child(t)
	inhalt.add_child(puppe)
	for gruppe: String in Pfeile.gruppen():   # K1-120; K1-121: je Waffe eine Zeile
		if z.hat_waffe(hw, gruppe): pfeil_zeile(gruppe)
	luecke(10)
	inhalt.add_child(Spielstaende.linie())   # Leitfaden „Grund und Rahmen“: Zwischenüberschrift durch schlichte Linie getrennt (Nacht 22.12., Chef)
	zeile(("Kampfwerte" if de else "Combat stats").to_upper(), 14, Stil.GOLD).add_theme_font_override("font", Stil.variante(3.0))
	# 870.4 ([870.14.kw.…]): Leben, Mana, Ausdauer, Schutzwert, Schaden als Zahl, Kritisch in Prozent; Magiefund bleibt (13 offen)
	var i := 0 if de else 1
	wert_zeile(KAMPFWERT["leben"][i], "%d/%d" % [hw.leben, hw.max_leben()])
	if hw.max_mana() > 0: wert_zeile(KAMPFWERT["mana"][i], "%d/%d" % [hw.mana, hw.max_mana()])
	wert_zeile(KAMPFWERT["ausdauer"][i], str(roundi(hw.ausdauer_s())))
	wert_zeile(KAMPFWERT["schutz"][i], str(hw.schutzwert()))
	wert_zeile(KAMPFWERT["schaden"][i], str(schaden_mit_pfeil(hw.waffe())))
	# K1-081: die Zweitwaffe darunter, gerechnet wie im Kampf nach dem Wechsel; ohne Zweitwaffe keine Zeile
	if hw.zweite != null: wert_zeile("%s (%s)" % [KAMPFWERT["schaden"][i], platzname(BrsHeld.ZWEITE)], str(schaden_mit_pfeil(hw.zweite)))
	wert_zeile(KAMPFWERT["krit"][i], ("%d %%" if de else "%d%%") % hw.krit_prozent())
	if hw.zweite != null: wert_zeile("%s (%s)" % [KAMPFWERT["krit"][i], platzname(BrsHeld.ZWEITE)], ("%d %%" if de else "%d%%") % hw.krit_mit(hw.zweite))
	# 785.6 (MenuScreen.kt 882–887): wie alt die Boni der getragenen Stuecke, die nicht schon in einem Wert stecken; Lebensraub,
	# Widerstand, Goldfund, EP entfallen im BRS (870.6), an ihrer Stelle Zauberschaden und Abwehrprobe (Wort wie Beute.zusatz_text)
	var boni := {"SPELL": ["Zauberschaden", "Spell damage"], "TENACITY": ["Abwehrprobe", "Resistance roll"]}
	for a in boni:
		if hw.bonus(a) > 0: wert_zeile(boni[a][i], ("+%d %%" if de else "+%d%%") % hw.bonus(a))
	var ad: Dictionary = BrsHeld.daten()["affixdaten"]
	if hw.bonus("MAGIC_FIND") > 0: wert_zeile(Sprache.t(ad["MAGIC_FIND"]["name"]), "+%d%%" % hw.bonus("MAGIC_FIND"))

# K1-120 (Chef 30.12.): die Zeile mit der Pfeilart und ihrer Zahl unter der Figur; antippen klappt fünf Felder auf, ein Feld wählt die
# Art. Texte Vorschlag vom 31.12., Abnahme offen. Aufbau nach DESIGN-STIL „Antippbar“ (Zeile ohne Rahmen, Winkel wie gruppen_kopf) und
# „Grund und Rahmen“ (Rahmen nur am Behälter, gewählt BRIGHT auf RAISED)
const PFEILE_WORT := {"de": "Pfeile", "en": "Arrows"}
const PFEIL_TIPPEN := {"de": "Tippen: Pfeilart wählen", "en": "Tap to choose arrows"}
const KOECHER_LEER := {"de": "Köcher leer", "en": "Quiver empty"}
const BOLZEN_WORT := {"de": "Bolzen", "en": "Bolts"}   # K1-121
const BOLZEN_TIPPEN := {"de": "Tippen: Bolzenart wählen", "en": "Tap to choose bolts"}
var pfeile_offen := ""   # Waffengruppe, deren Felder offen sind

## die Art, die der Held mit einer Waffe der Gruppe [gruppe] jetzt verschiesst; "" ohne Vorrat
func pfeilart(gruppe := "Bogen") -> String: return Pfeile.aktuelle(z.koecher, z.pfeil, gruppe)

## Schaden mit der Waffe [g] wie in der Anzeige, bei Bogen und Armbrust mit dem Faktor der gewählten Art (im Kampf mars.gd _brs_waffe)
func schaden_mit_pfeil(g: Variant) -> int: return Menue.schaden_gezeigt(hw, z, g)
## dasselbe ohne offenes Menü (K1-156 Auszug)
static func schaden_gezeigt(h: BrsHeld, zu_: Zustand, g: Variant) -> int:
	var n := h.schaden_mit(g)
	var id := Pfeile.aktuelle(zu_.koecher, zu_.pfeil, h.gruppe_mit(g)) if g != null else ""
	return Brs.runde(n * float(Pfeile.art(id).get("schaden", 1.0))) if id != "" else n

func pfeil_zeile(gruppe: String) -> void:
	var id := pfeilart(gruppe)
	var bolzen := gruppe == "Armbrust"
	var wort := Sprache.t(BOLZEN_WORT if bolzen else PFEILE_WORT)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.custom_minimum_size.y = 48 * DP
	h.add_theme_constant_override("separation", int(10 * DP))
	h.add_child(Menue.vorrat_bild(id if id != "" else Pfeile.fuer(String(Pfeile.w()["ersatz"][0]), gruppe)))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var leer := "%s: %s" % [wort, Sprache.t(KOECHER_LEER)] if bolzen else Sprache.t(KOECHER_LEER)   # bei zwei Waffen muss klar sein, was fehlt
	v.add_child(Stil.txt("%s: %s" % [wort, Laden.name(id)] if id != "" else leer, 15, Stil.TEXT if id != "" else Spielstaende.mangel()))
	if id != "": v.add_child(Stil.txt(Sprache.t(BOLZEN_TIPPEN if bolzen else PFEIL_TIPPEN), 13, Stil.DIM))
	h.add_child(v)
	var n := Stil.zeile(str(z.anzahl(id) if id != "" else 0), 15, Stil.BRIGHT)
	n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(n)
	luecke(4)
	if id == "":   # nichts zu wählen: nur die Auskunft
		inhalt.add_child(h)
		return
	h.add_child(Bestiarium._winkel(pfeile_offen == gruppe, DP))
	var k := Spielstaende.tippbar(h, func(): pfeile_offen = "" if pfeile_offen == gruppe else gruppe; baue())
	k.name = "Bolzenzeile" if bolzen else "Pfeilzeile"
	inhalt.add_child(k)
	if pfeile_offen != gruppe: return
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", int(4 * DP))
	for a: String in Pfeile.arten(gruppe): r.add_child(pfeil_feld(a, a == id))
	inhalt.add_child(r)

func pfeil_feld(id: String, gewaehlt: bool) -> Control:
	var n := z.anzahl(id)
	var p := PanelContainer.new()
	p.name = "Pfeil_" + id
	p.add_theme_stylebox_override("panel", Stil.kasten(Stil.RAISED if gewaehlt else Color.BLACK, Stil.LINE, 1.0))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size.y = 56 * DP
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var b := Menue.vorrat_bild(id)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if n < 1: b.modulate.a = 0.35
	v.add_child(b)
	var t := Stil.zeile(str(n), 14, Stil.BRIGHT if gewaehlt else (Stil.TEXT if n > 0 else Stil.DIM))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	p.add_child(v)
	if n > 0: tippbar(p, func(): z.pfeil = Pfeile.waehle(z.pfeil, id); speichern.emit(); baue())
	return p

func wert_zeile(wort: String, wert: String) -> void:
	var r := HBoxContainer.new()
	r.add_child(Stil.txt(wort, 15))
	var w := Stil.txt(wert, 15, Stil.BRIGHT)
	w.size_flags_horizontal = Control.SIZE_FILL
	w.autowrap_mode = TextServer.AUTOWRAP_OFF
	r.add_child(w)
	inhalt.add_child(r)

# 399.1 Bilder der Dinge wie alt (SupplyPicture 36 dp, GearIcon: dunkler Grund mit einem Hauch der Seltenheit, Rand in ihrer Farbe,
# das Bild auf 78 %), gezeichnet im Bau von core (ThingArtExport: daten/ding-<id>.bild, stueck-<grundform>-<seltenheit>.bild), Pixel scharf
static func bild_feld(name: String, dp: float) -> Control:
	var t := TextureRect.new()
	t.texture = Kartenreiter.bild(name)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# 1073: die gemalten Dinge (128 px, Signatur) glatt, die alten Pixelbilder (32 px) scharf
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if t.texture != null and t.texture.get_width() > 32 else CanvasItem.TEXTURE_FILTER_NEAREST
	t.custom_minimum_size = Vector2(dp, dp) * DP
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

static func vorrat_bild(id: String) -> Control: return bild_feld("ding-" + id, 36)

static func stueck_rahmen(g: Dictionary, dp: float) -> Control:
	var farbe := Color(SELTEN.get(String(g["rarity"]), "e6ddcb"))
	var p := PanelContainer.new()
	var st := Stil.kasten(Color("0e0c0a").lerp(farbe, 0.16), farbe, 2.0 if Beute.stufe_von(String(g["rarity"])) >= Beute.stufe_von("EPIC") else 1.0)
	st.set_corner_radius_all(int(3 * DP))
	p.add_theme_stylebox_override("panel", st)
	p.custom_minimum_size = Vector2(dp, dp) * DP
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(bild_feld("stueck-%s-%s" % [g["base"], g["rarity"]], dp * 0.78))
	p.add_child(c)
	var b := Beute.grundform(String(g["base"]))
	if Beute.ist_waffe(b) and bool(b["zweihaendig"]):   # „2H“ oben rechts, unten sitzen die Steine der Seltenheit
		var t := Stil.zeile("2H", clampf(dp / 5.0, 8.0, 12.0), Stil.GOLD)
		var ts := Stil.kasten(Color(0, 0, 0, 0.88), Color(0, 0, 0, 0), 0.0)
		ts.content_margin_left = 2 * DP; ts.content_margin_right = 2 * DP
		t.add_theme_stylebox_override("normal", ts)
		t.size_flags_horizontal = Control.SIZE_SHRINK_END
		t.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		p.add_child(t)
	if merkmale: Menue.merkmal_ecken(p, g, c.get_child(0))
	return p

# ---------------------------------------------------------------- 756 Merkmale am Bild
# 756 A (Chef 09.11., 17:46: „Probebild Merkmale jetzt“; Vorschlag Sokrates 14:28): feste Stellen am Bild eines Stuecks, hoechstens drei
# Zeichen zugleich: Rahmenfarbe = Seltenheit (wie bisher), oben rechts „2H“ (wie bisher), oben links die Guete (Normal nichts, Gut ein
# Goldpunkt, Meisterhaft zwei, Schlecht ein roter Punkt (756.1); Schlecht kommt mit 976), unten der Zustand als Balken nur bei
# Abnutzung (Beschaedigt gelb, Defekt rot, das Bild entsaettigt; Benutzt ohne Balken); nicht Tragbares abgedunkelt. Zustand gibt es im
# Spiel noch nicht (DESIGN-BRS.md 11: eigener Vorgang nach dem Umzug), gelesen wird „zustand“ 0–3 am Stueck.
# An seit dem „passt“ des Chefs (12.11., 20:14: „Einer wäre gut und 2 wären dann das Beste“).
static var merkmale := true
const ZUSTAND := [["Makellos", "Pristine"], ["Benutzt", "Worn"], ["Beschädigt", "Damaged"], ["Defekt", "Broken"]]   # DESIGN-BRS.md 11
const ZUSTAND_GELB := Color("d9b24a")
const ZUSTAND_ROT := Color("c4523c")
## 756.1 Zeichen fuer Schlecht (Chef 13.11., 13:45: „voller Punkt wie in 3, aber etwas heller (wie vorgeschlagen)“): ein voller Punkt
## so gross wie ein Goldpunkt, im Rot der Leiste fuer Defekt (Kontrast auf Schwarz 4,6 statt 2,8 des Dunkelrots der Vorlage)
const SCHLECHT_FARBE := ZUSTAND_ROT

static func zustand_von(g) -> int:
	if g is Dictionary and g.has("haltbar"): return Abnutzung.stufe(g)   # 3.5: aus den Zustandspunkten
	return clampi(int(g.get("zustand", 0)), 0, 3) if g is Dictionary else 0
static func zustand_text(g: Dictionary, de: bool) -> String:
	return ("Zustand: %s" if de else "Condition: %s") % ZUSTAND[zustand_von(g)][0 if de else 1]
static func zustand_farbe(g: Dictionary) -> Color:
	return [Stil.TEXT, Stil.TEXT, ZUSTAND_GELB, ZUSTAND_ROT][zustand_von(g)]

## Zustandsbalken (Chef 07.12., 17:09 ueber Sokrates): Punkte 0-100 fuer den Balken, -1 ohne Balken (nutzt nicht ab); Stuecke ohne
## „haltbar“ mit altem „zustand“ 0-3: Ersatzwert je Stufe (werte.json „ersatz_punkte“)
static func balken_punkte(g: Dictionary) -> float:
	if g.has("haltbar"): return Abnutzung.punkte(g)
	if not Abnutzung.nutzt_ab(g) and not g.has("zustand"): return -1.0
	var ers: Dictionary = Abnutzung.w().get("ersatz_punkte", {})
	return float(ers.get(Abnutzung.STUFEN[zustand_von(g)], 100))
static func balken_farbe(pk: float) -> Color:
	if pk < float(Abnutzung.w().get("warnung_unter", 10)): return ZUSTAND_ROT
	if pk < float(Abnutzung.w().get("zustand_ab", {}).get("Benutzt", 50)): return ZUSTAND_GELB
	return BALKEN_GRAU
const BALKEN_GRAU := Color("a8a293")

## Guete fuers Zeichen: -1 Schlecht (mit 976), 0 Normal, 1 Gut, 2 Meisterhaft
static func guete_zeichen_von(g: Dictionary) -> int: return clampi(int(g.get("guete", 0)), -1, 2)

## legt die Zeichen ueber [p] (Rahmen eines Stuecks); [bild] wird bei Defekt entsaettigt; mit [balken_am_bild] sitzt der Balken unten
## am Bild statt unten im Rahmen (Platz der Ausruestung: darunter steht der Name, eigenes Einzelbild 14:14)
static func merkmal_ecken(p: Control, g: Dictionary, bild: Control = null, balken_am_bild := false) -> void:
	var gu := guete_zeichen_von(g)
	var zu := zustand_von(g)
	if zu == 3 and bild is CanvasItem:
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = "shader_type canvas_item;\nvoid fragment() { vec4 c = texture(TEXTURE, UV); float l = dot(c.rgb, vec3(0.299, 0.587, 0.114)); COLOR = vec4(vec3(l) * 0.75, c.a * COLOR.a); }"
		(bild as CanvasItem).material = m
	var pk := balken_punkte(g)
	if gu == 0 and pk < 0.0: return
	var o := Control.new()
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	o.size_flags_horizontal = Control.SIZE_FILL
	o.size_flags_vertical = Control.SIZE_FILL
	o.draw.connect(func():
		var s := o.size
		var r := clampf(minf(s.x, s.y) / 17.0, 2.0 * DP, 3.2 * DP)
		var rand := 3.5 * DP + r
		if gu == -1:
			# so gross und deutlich wie ein Goldpunkt (Chef 12.11., 20:14: „So ein hohler wäre schlecht“), auf schwarzem Hof wie die Punkte
			var mi := Vector2(rand, rand)
			o.draw_circle(mi, r + 1.0 * DP, Color(0, 0, 0, 0.85))
			o.draw_circle(mi, r, SCHLECHT_FARBE)
		for i in maxi(gu, 0):
			var m_ := Vector2(rand + i * (2.0 * r + 2.0 * DP), rand)
			o.draw_circle(m_, r + 1.0 * DP, Color(0, 0, 0, 0.85))
			o.draw_circle(m_, r, Stil.BRIGHT)
		if pk >= 0.0:   # Chef 07.12., 17:09 (ueber Sokrates): immer da, schmal, Laenge = Punkte / 100; 50-100 hellgrau, darunter gelb, unter 10 rot
			var h := maxf(2.0 * DP, s.y / 24.0)
			var x0 := 4.0 * DP
			var w := s.x - 2.0 * x0
			var y := s.y - 3.0 * DP - h
			if balken_am_bild and is_instance_valid(bild): y = bild.get_global_rect().end.y - o.get_global_rect().position.y - h
			o.draw_rect(Rect2(x0 - DP, y - DP, w + 2.0 * DP, h + 2.0 * DP), Color(0, 0, 0, 0.85))
			o.draw_rect(Rect2(x0, y, w * pk / 100.0, h), balken_farbe(pk))
			if pk <= 0.0: o.draw_rect(Rect2(x0, y, w, h), ZUSTAND_ROT, false, maxf(1.0, DP)))   # Defekt: leere Spur, rot umrandet
	p.add_child(o)

# ein Platz: Rahmen mit Bild und Namen des Getragenen in seiner Farbe, darunter der Platz; eine Zweihandwaffe
# fuellt auch die Nebenhand
func fach(platz: String) -> Control:
	var zwei := platz == "OFF_HAND" and zweihaendig(hw.waffe())
	var g = hw.waffe() if zwei else im_platz(platz)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.custom_minimum_size.x = 96 * DP
	var rahmen := PanelContainer.new()
	rahmen.add_theme_stylebox_override("panel", Stil.kasten(Color.BLACK, Stil.LINE if g == null else farbe_von(g), 1.0))
	rahmen.custom_minimum_size = Vector2(96, 56) * DP
	rahmen.size_flags_horizontal = Control.SIZE_FILL
	rahmen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Helfer an der Probe 17:11: lange Namen („Arkanes Heiligensymbol des Gelehrten“) stiessen an den Rahmen und brachen ab:
	# 96 dp breit, 13 sp (DESIGN-STIL „Oberfläche“: mindestens 13 sp), bis drei Zeilen, sonst mit Auslassung
	var n := Stil.zeile(Beute.name(g) if g != null else "–", 13.0, farbe_von(g) if g != null else Stil.DIM, 0.0)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD   # Helfer 17:24: WORD_SMART trennte „Heiligensymb/ol“ mitten im Wort
	n.custom_minimum_size.x = 90 * DP
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	n.max_lines_visible = 3
	n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if zwei: n.modulate.a = 0.5
	if g != null:   # 399.1: das Bild ueber dem Namen
		var sp := VBoxContainer.new()
		sp.add_theme_constant_override("separation", 0)
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# 1309 (Chef 15.11., 17:12/18:20: „Göttliche Beinschienen…“ abgeschnitten, Feld „Kopf“ unter der Reiterleiste): wie alt
		# (GearUi.kt slotCell: GearIcon 48 dp, darunter nur der Platz) ohne Namen im Fach; der Name steht beim Antippen. Mit Namen
		# brauchten göttliche Stücke 4 Zeilen (2 sichtbar) und die Seite war 47 px höher als der Rollkasten, sie rollte
		var b := Menue.bild_feld("stueck-%s-%s" % [g["base"], g["rarity"]], 48)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if zwei: b.modulate.a = 0.5
		sp.alignment = BoxContainer.ALIGNMENT_CENTER
		sp.add_child(b)
		n.free()
		rahmen.add_child(sp)
	else: rahmen.add_child(n)
	if merkmale and g != null: Menue.merkmal_ecken(rahmen, g, rahmen.get_child(0).get_child(0), true)   # 756
	v.add_child(rahmen)
	var p := Stil.txt(platzname(platz), 11, Stil.DIM)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(p)
	tippbar(v, func(): tippe_fach("MAIN_HAND" if zwei else platz))
	return v

func tippe_fach(platz: String) -> void:
	var de := Sprache.aktiv() == "de"
	var g = im_platz(platz)
	if g == null: waehle(platz); return
	var k: Array = [[Sprache.u("unequip"), func(): lege_ab(platz); baue()]]
	if not passend(platz).is_empty(): k.append(["Wechseln" if de else "Swap", func(): waehle(platz)])
	k.append([abbrechen(), func(): pass])   # 618: angelegtes Stueck „Abbrechen“ statt „Schließen“
	dialog(Beute.name(g), farbe_von(g), stueck_zeilen(g), k)

# ---------------------------------------------------------------- System (SystemSigns)
# 425 (Chef 31.10., 21:30 zu Build 143: alte Menues mit Zeichen „super klasse“, neue „viel zu viel Text“) wie alt (MenuSigns.kt
# SystemSigns, 326): oben die Version, dann vier Gruppen von Zeichen statt Knoepfen mit Saetzen: „Spiel“ (Speichern, Sprache,
# Hauptmenü; Anleitung, Über), „Kampf“ (Blut, Tempo, Kampftext, Rückfragen), „Bedienung“ (Steuerung, Joystick und Rennen nur beim
# Wischen, Aktion; Karte, Schritte). Antippen wechselt, Gedrueckthalten erklaert (erklaere_zeichen); Regler fuer Klang und
# Licht bleiben; unten Schritte und Siege, Geraet. Die MARS-Probe (alt „M“) folgt mit ihrem Schirm (Jerry).
# 698: Erklärung des Zeichens „Grafik“ ([1370.grafik.satz], STORY-MENUE.md)
# Chef 27.12. (Daumen auf Telegram): ohne den Halbsatz „Antippen wechselt: …“, seit die Grafik eine Auswahlseite hat
const GRAFIK_SATZ := ["Wie viel das Handy zeichnet. Automatisch geht eine Stufe herunter, wenn es ruckelt, und nie von selbst herauf. Niedrig spart an Schatten, Schärfe und Effekten; Schrift und Tuschelinie bleiben, wie sie sind. Gras und Effekte wechseln, sobald du das Menü schließt.",
	"How much the phone draws. Automatic steps down one level when the game stutters and never steps back up on its own. Low cuts back on shadows, sharpness and effects; text and the ink line stay as they are. Grass and effects change as soon as you close the menu."]

func system() -> void:
	var de := Sprache.aktiv() == "de"
	Bedienung.lade()
	# Chef 27.12. („Super Menü. … So an allen Stellen umsetzen.“; Bello 21:25): der Hinweis „Halte ein Zeichen gedrückt …“ entfällt hier,
	# langes Drücken erklärt weiter
	var t := func(d: String, e: String) -> String: return d if de else e
	var an := func(b: bool) -> String: return t.call("An", "On") if b else t.call("Aus", "Off")
	luecke(6)
	zeile(Hauptmenue.fassung() if Hauptmenue.fassung() != "" else "Version –", 13, Stil.DIM)   # Chef 11.12., 07:41: Testbuild-Nummer, nicht 0.348.x
	luecke(10)
	# Chef 27.12. (ein Stil für alle Einstellungen, DESIGN-STIL.md „Oberfläche“): keine runden Zeichen mehr, sondern Einstellzeilen
	# zwischen feinen Linien (Spielstaende.einstell_zeile): 2 bis 3 Werte schalten weiter, ab 4 Werten, Unterseiten und Handlungen „›“
	var kopf := func(w: String) -> void:
		gruppe(w)
		inhalt.add_child(Spielstaende.linie())
	var ez := func(name_: String, wert, art: String, satz: String, tut: Callable, an_ := true, zeichen_ := "", buchstabe := "", schluessel := "") -> void:
		inhalt.add_child(Spielstaende.einstell_zeile(name_, wert, art, func(): _tue(tut), erklaere_zeichen, satz, zeichen_, buchstabe, an_, schluessel))
		inhalt.add_child(Spielstaende.linie())
	var spar := func(tut: Callable) -> Callable: return func(): tut.call(); Bedienung.speichere()
	var W := Spielstaende.WECHSEL
	kopf.call(t.call("Spielstand", "Saved game"))
	ez.call(t.call("Spielstand", "Saved game"), t.call("Speichern", "Save"), Spielstaende.TAT, t.call("Hält deinen Stand jetzt fest. Beim Verlassen des Spiels und auf dem Weg ins Hauptmenü speichert es ohnehin.", "Saves your progress now. The game also saves when you leave it or go to the main menu."),
		func(): speichern.emit(); meldung(Sprache.u("saved")), true, "SAVE")
	luecke(14)
	kopf.call(t.call("Spiel", "Game"))
	ez.call(t.call("Sprache", "Language"), "Deutsch" if de else "English", W, t.call("Wechselt zwischen Deutsch und Englisch.", "Switches between German and English."), func(): sprache.emit(), true, "", "DE" if de else "EN", "sprache")   # fester Schlüssel: das Wort wechselt mit dem Tipp
	# 39 (STORY-BLENDE.md 39.2: „System-Reiter unter ‚Sprache‘“): Schwierigkeit dieses Helden (regeln/schwierigkeit.gd); Antippen stellt
	# eine Stufe weiter, Gedrückthalten erklärt die gewählte Stufe und nennt, was immer gilt. Als Zeichen der Anfangsbuchstabe der Stufe
	var stufe_name := Schwierigkeit.name_stufe(z.schwierigkeit)
	ez.call(Schwierigkeit.titel(), stufe_name, W, Schwierigkeit.erklaerung(z.schwierigkeit), func(): z.schwierigkeit_weiter(), true, "", stufe_name.left(1))
	# 698 (698a A): Grafikstufe, vier Werte, darum eine Auswahlseite; Schatten und Schärfe sofort, Gras und Effekte ab dem nächsten Ort
	inhalt.add_child(Spielstaende.einstell_zeile("Grafik" if de else "Graphics", Grafik.name_wahl(de), Spielstaende.WEITER,
		func(): Spielstaende.grafik_schirm(self, t.call(GRAFIK_SATZ[0], GRAFIK_SATZ[1]), func(): if is_inside_tree() and not is_queued_for_deletion(): baue()),
		erklaere_zeichen, t.call(GRAFIK_SATZ[0], GRAFIK_SATZ[1]), "GFX"))
	inhalt.add_child(Spielstaende.linie())
	luecke(14)
	kopf.call(t.call("Kampf", "Combat"))
	var blut := ["Aus", "Dezent", "Deutlich"] if de else ["Off", "Subtle", "Strong"]
	var tempo: Array = KAMPFTEMPO[0 if de else 1]
	ez.call(t.call("Blut", "Blood"), blut[Bedienung.blut], W, t.call("Wie viel Blut Treffer zeigen. Antippen wechselt: Aus, Dezent, Deutlich.", "How much blood hits show. Tap to change: off, subtle, strong."), spar.call(func(): Bedienung.blut = (Bedienung.blut + 1) % 3), Bedienung.blut > 0, "BLOOD")
	ez.call(t.call("Tempo", "Pace"), tempo[Bedienung.tempo], W, t.call("Wie schnell Züge und Zeilen im Kampf ablaufen. Antippen wechselt: Ruhig, Normal, Schnell.", "How fast turns and text play out in battle. Tap to change: calm, normal, fast."), spar.call(func(): Bedienung.tempo = (Bedienung.tempo + 1) % 3), true, "TEMPO")
	# 527 (Abgleich 512): „Kampftext“ (Antippen oder von selbst) wirkte alt nur im klassischen Kampf; im MARS laufen die Zeilen
	# immer von selbst. Ausgeblendet, bis der Kampf auf ein Antippen warten kann; die Einstellung bleibt gespeichert
	ez.call(t.call("Rückfragen", "Confirmations"), an.call(Bedienung.rueckfragen), W, Sprache.u("confirmHint"), spar.call(func(): Bedienung.rueckfragen = not Bedienung.rueckfragen),
		Bedienung.rueckfragen, "", "?")
	luecke(14)
	kopf.call(t.call("Bedienung", "Input"))   # Homer [326.abschnitt.bedienung]: so steht „Steuerung“ nicht zweimal
	# 663 (Chef 08.11., 15:24): nur Touch, die Wahl „Steuerung“ (Wischen/Klassisch) ist weg; 86.4, 131: Joystick; die Renntaste ist weg (Chef 28.12., 18:43)
	var gefuehl := ["Fein", "Normal", "Ruhig"] if de else ["Fine", "Normal", "Calm"]
	ez.call("Joystick", gefuehl[Bedienung.ring], W, t.call("Im Kreis geht man, über den Ring hinaus rennt man. Fein: kleiner Ring. Ruhig: großer Ring.", "Inside the ring you walk, beyond it you run. Fine: small ring. Calm: large ring."), spar.call(func(): Bedienung.ring = (Bedienung.ring + 1) % 3), true, "STICK")
	ez.call(t.call("Aktion", "Action"), t.call("Links", "Left") if Bedienung.links else t.call("Rechts", "Right"), W, t.call("Auf welcher Seite der Aktionsknopf steht: rechts, oder links für Linkshänder.", "Which side the action button sits on: right, or left for left-handed players."), spar.call(func(): Bedienung.links = not Bedienung.links), true, "HAND")
	ez.call(t.call("Karte", "Map"), t.call("Näher", "Close") if Bedienung.karte_nah else "Normal", W, t.call("Wie nah die Karte ist. Näher zeigt weniger Umgebung, dafür größer.", "Map zoom. Close shows less of your surroundings, but larger."), spar.call(func(): Bedienung.karte_nah = not Bedienung.karte_nah), true, "MAP")
	var k := get_node_or_null("/root/Klang")   # ueber den Knoten wie spiel.gd klang(): mit -s gibt es den Autoload nicht
	if k:   # Schritte an oder aus wie alt (vm.toggleSteps); gespeichert mit den Reglern
		ez.call(t.call("Schritte", "Steps"), an.call(k.schritte_an), W, t.call("Die Schritte deines Helden hörbar oder still; alle anderen Geräusche bleiben.", "Your hero's footsteps audible or silent; all other sounds stay."), func(): k.schritte_an = not k.schritte_an; k.stelle("all", int(k.lautstaerke["all"])), k.schritte_an, "STEPS")
	luecke(14)
	# 399.3.1 Lautstaerke wie alt (SoundSettings.kt SoundAndLight, 40): Gesamt, Musik, Effekte und Ortsklang, in Schritten zu 5 (Mix.STEP);
	# Loslassen bei Gesamt und Effekten klickt einmal, so hoert man, wie laut es nun ist (40a)
	if k:
		gruppe(t.call("Lautstärke", "Volume"))   # 584: Kopf wie alt (SoundSettings.kt 43, MenuHead); 27.12.: 10 dp darunter wie bei jeder Gruppe
		for r in [["all", t.call("Gesamt", "Overall"), true], ["music", t.call("Musik", "Music"), false], ["fx", t.call("Effekte und Ortsklang", "Effects and ambience"), true]]:
			var an_: bool = k.musik_an if r[0] == "music" else (k.effekte_an if r[0] == "fx" else true)
			inhalt.add_child(Regler.new(String(r[1]), int(k.lautstaerke[r[0]]) if an_ else 0, t.call("Aus", "Off"),
				func(v: int): k.stelle(r[0], v), (func(): k.effekt("click", 0.35)) if r[2] else Callable()))
		luecke(14)
	# Helligkeit wie alt (SoundAndLight, 13e.6): „Dunkle Töne“ hebt das Schwarz, das Probezeichen liegt mit unter der Hebung
	gruppe(t.call("Helligkeit", "Brightness"))   # 584: SoundSettings.kt 48 (MenuHead)
	inhalt.add_child(Regler.new(t.call("Dunkle Töne", "Shadows"), Helligkeit.lade(), t.call("Aus", "Off"), func(v: int): Helligkeit.setze(v), Callable()))
	inhalt.add_child(Probezeichen.new())
	zeile(t.call("So einstellen, dass das Zeichen gerade noch zu sehen ist. Die Höhle bleibt dunkel.", "Adjust until the sign is barely visible. The cave stays dark."), 13, Stil.DIM)
	luecke(14)
	# was zu lesen ist und der Ausgang, abgesetzt am Ende: kein versehentliches Verlassen (352 Handbuch, Über, Hauptmenü)
	kopf.call(t.call("Hilfe und Ausgang", "Help and exit"))
	var a: Dictionary = Sprache.texte.get("anleitung", {})
	ez.call(Sprache.t(a.get("zeichen", {"de": "Handbuch", "en": "Handbook"})), null, Spielstaende.WEITER, Sprache.t(a.get("hinweis", "")), anleitung, true, "RULES")
	ez.call(t.call("Über", "About"), null, Spielstaende.WEITER, t.call("Wer das Spiel macht und worauf seine Regeln beruhen.", "Who makes the game and what its rules are based on."), func(): ueber.emit(), true, "ABOUT")
	ez.call(t.call("Hauptmenü", "Main menu"), null, Spielstaende.WEITER, t.call("Speichert und kehrt zum Hauptmenü zurück.", "Saves and returns to the main menu."), func(): hauptmenue.emit(), true, "MENU")
	luecke(16)
	zeile(t.call("Schritte: %d · Siege: %d", "Steps: %d · Victories: %d") % [z.schritte, z.siege], 13, Stil.DIM)
	# 388 (DeviceBox, Chef 27.10., 21:58): Geraeteangaben zum Kopieren, damit Tester sie schicken koennen, wenn das Spiel ruckelt
	luecke(10)
	geraet_box()
	auszug_box()

# ein Zeichen getippt: tun, dann neu aufbauen, wenn das Menue noch steht (Hauptmenü und Über laden die Szene neu)
func _tue(tut: Callable) -> void:
	tut.call()
	if is_inside_tree() and not is_queued_for_deletion(): baue()

# MenuHead: Ueberschrift einer Gruppe, gesperrte Goldversalien wie der Titel des Hauptmenues, kleiner
func gruppe(w: String) -> void:
	zeile(w.to_upper(), 14, Stil.GOLD).add_theme_font_override("font", Stil.variante(3.0))
	luecke(10)

# SignRow: die Zeichen gleichmaessig ueber die Breite verteilt (Arrangement.SpaceEvenly), oben buendig
# 1027 (Chef 12.11., 11:42, Build 279: Reiter „Test“ breiter als der Schirm): eine Reihe, die breiter wird als der Schirm innerhalb des
# Rands (fünf Zeichen à 80 dp), zog den ganzen Reiter mit (die Rolle waechst mit ihrem Inhalt); sie bricht jetzt in weitere Reihen um
func zeichenreihe(zeichen: Array) -> void:
	var r := _zeichen_hbox(zeichen)
	inhalt.add_child(r)   # erst im Baum kennen die Zeichen ihre Breite (Zeichenknopf._ready)
	var frei := innen_breite()
	if r.get_combined_minimum_size().x > frei and zeichen.size() > 1:
		inhalt.remove_child(r)
		for zk in zeichen: r.remove_child(zk)
		r.free()
		var reihe: Array = []
		var breit := 0.0
		for zk in zeichen:
			var w: float = (zk as Control).get_combined_minimum_size().x
			if not reihe.is_empty() and breit + w > frei:
				inhalt.add_child(_zeichen_hbox(reihe)); luecke(10)
				reihe = []; breit = 0.0
			reihe.append(zk); breit += w
		inhalt.add_child(_zeichen_hbox(reihe))
	luecke(10)

## Breite innerhalb des Seitenrands (24 dp je Seite, wie in _ready)
func innen_breite() -> float:
	return get_viewport_rect().size.x - 48 * DP

func _zeichen_hbox(zeichen: Array) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 0)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	for zk in zeichen:
		var l := Control.new(); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.add_child(l)
		(zk as Control).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		r.add_child(zk)
	var l2 := Control.new(); l2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(l2)
	return r

# MenuExplainWindow: das Fenster des Gedrueckthaltens liegt ueber dem unteren Teil des Menues, ueber „Schließen“; darunter bewegt sich
# nichts. Oben ein Schatten, dann schwarz, darin erhaben mit Goldrand: Name als Ueberschrift, der Satz; Antippen schliesst es.
var erklaer_fenster: Control

func erklaere_zeichen(name_: String, satz: String) -> void:
	schliesse_erklaerung()
	Zeichenknopf.offen = name_
	_zeichen_neu()
	var f := erklaer_kasten(name_, satz, schliesse_erklaerung)
	add_child(f)
	erklaer_fenster = f
	Zurueck.melde(f, schliesse_erklaerung)   # alt back: erst das Fenster, dann das Menue
	_erklaer_frei(f)

# Chef 23.12. (Mangel 1, über Sokrates): steht „‹ ZURÜCK“ am kurzen Inhalt (Heldenreiter) dort, wo der Kasten liegt, rückt der Kasten
# darunter, damit das Wort frei lesbar bleibt; passt er dort nicht ganz auf den Schirm, rückt er darüber. Im Menü „System“ (Muster 326) überdeckt der
# Kasten „Zurück“ nicht und bleibt, wo er ist
func _erklaer_frei(f: Control) -> void:
	await get_tree().process_frame   # erst gelegt, dann gemessen
	if not is_instance_valid(f) or fuss_box == null or not fuss_box.is_visible_in_tree(): return
	var z := fuss_box.get_global_rect()
	var r := f.get_global_rect()
	if not r.intersects(z): return
	if z.end.y + r.size.y <= get_viewport_rect().size.y: f.offset_bottom += z.end.y - r.position.y   # darunter
	else: f.offset_bottom -= r.end.y - z.position.y   # passt er dort nicht, darüber

# 954: dasselbe Fenster auch in der Erschaffung (ErschaffungBrs.erklaere); [zu] schliesst es beim Antippen; [dazu] steht unter dem
# Satz (Karte: „In der Chronik ›“)
static func erklaer_kasten(name_: String, satz: String, zu: Callable, dazu: Control = null) -> Control:
	var f := VBoxContainer.new()
	f.add_theme_constant_override("separation", 0)
	f.anchor_left = 0; f.anchor_right = 1; f.anchor_top = 1; f.anchor_bottom = 1
	f.offset_left = 10 * DP; f.offset_right = -10 * DP; f.offset_bottom = -72 * DP
	f.grow_vertical = Control.GROW_DIRECTION_BEGIN
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var schatten := TextureRect.new()
	schatten.name = "Schatten"
	var gt := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.set_offset(0, 0.0); gr.set_color(0, Color(0, 0, 0, 0))
	gr.set_offset(1, 0.6); gr.set_color(1, Color.BLACK)
	gr.add_point(1.0, Color.BLACK)
	gt.gradient = gr
	gt.fill_from = Vector2(0, 0); gt.fill_to = Vector2(0, 1)
	gt.width = 4; gt.height = 64
	schatten.texture = gt
	schatten.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	schatten.stretch_mode = TextureRect.STRETCH_SCALE
	schatten.custom_minimum_size = Vector2(0, 28 * DP)
	schatten.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.add_child(schatten)
	var aussen := PanelContainer.new()
	var sa := StyleBoxFlat.new()
	sa.bg_color = Color.BLACK
	sa.content_margin_left = 6 * DP; sa.content_margin_right = 6 * DP; sa.content_margin_bottom = 6 * DP
	aussen.add_theme_stylebox_override("panel", sa)
	aussen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.add_child(aussen)
	var innen := PanelContainer.new()
	innen.add_theme_stylebox_override("panel", erklaer_grund())
	innen.mouse_filter = Control.MOUSE_FILTER_STOP
	innen.gui_input.connect(func(e: InputEvent):
		if Spielstaende.tipp(e) and not e.pressed: zu.call())   # 605: nur die Maus, sonst zweimal
	aussen.add_child(innen)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(4 * DP))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	innen.add_child(v)
	var kopf_ := Stil.zeile(name_.to_upper(), 14, Stil.GOLD, 3.0)
	kopf_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(kopf_)
	if satz != "":
		var s := Stil.zeile(satz, 14, Stil.TEXT)
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s.add_theme_constant_override("line_spacing", int(round(2 * Stil.SP)))   # lineHeight 19 sp
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(s)
	if dazu: v.add_child(dazu)
	return f

# Grund des Erklärkastens (Muster 326): erhaben mit Goldrand; auch der Erklärtext im Kampf (kampf_ui.gd tip)
static func erklaer_grund() -> StyleBoxFlat:
	var si := Stil.kasten(Stil.RAISED, Stil.GOLD, 1.0)
	si.content_margin_left = 12 * DP; si.content_margin_right = 12 * DP; si.content_margin_top = 9 * DP; si.content_margin_bottom = 9 * DP
	return si

func schliesse_erklaerung() -> void:
	if is_instance_valid(erklaer_fenster): erklaer_fenster.queue_free()
	erklaer_fenster = null
	if Zeichenknopf.offen != "":
		Zeichenknopf.offen = ""
		_zeichen_neu()

func _zeichen_neu() -> void:
	for c in inhalt.find_children("*", "Zeichenknopf", true, false): (c as Zeichenknopf).neu_zeichnen()

func _exit_tree() -> void:
	Zeichenknopf.offen = ""   # DisposableEffect: MenuExplain.shown = null

# DeviceBox: „Gerät zeigen …“ klappt die Geraeteangaben mit den Messwerten auf, „Kopieren“ legt sie in die Ablage
func geraet_box() -> void:
	var de := Sprache.aktiv() == "de"
	# Nacht 22.12. (Chef: „Rahmen an … den Test-Knöpfen weg“): wie die übrigen Knöpfe des Testmenüs, ohne Rahmen
	inhalt.add_child(Testmodus.test_knopf(("Gerät schließen" if de else "Hide device info") if geraet_auf else ("Gerät zeigen …" if de else "Show device…"), func(): geraet_auf = not geraet_auf; baue()))
	if geraet_auf: inhalt.add_child(Testmodus.test_knopf("Kopieren" if de else "Copy", func(): DisplayServer.clipboard_set(geraeteangaben()); meldung("Geräteangaben kopiert." if de else "Device details copied.")))
	if geraet_auf: zeile(geraeteangaben(), 14, Stil.TEXT)   # 624: lesbar (vorher 11 sp)

var geraet_auf := false

# K1-156 (Chef 02.01., 16:20 und 16:30): der Auszug aus dem Spiel, nach dem Vorbild von geraet_box: zeigen, ganz lesen, kopieren.
# Nichts wird verschickt oder gespeichert
func auszug_box() -> void:
	var de := Sprache.aktiv() == "de"
	var t := Spielauszug.text(hw, z, String(ort.get("karte", "")), ort) if auszug_auf else ""
	inhalt.add_child(Testmodus.test_knopf(("Spielbericht schließen" if de else "Hide game report") if auszug_auf else ("Spielbericht zeigen …" if de else "Show game report…"), func(): auszug_auf = not auszug_auf; baue()))
	if not auszug_auf: return
	inhalt.add_child(Testmodus.test_knopf("Spielbericht kopieren" if de else "Copy game report", func(): DisplayServer.clipboard_set(t); meldung("Spielbericht kopiert." if de else "Game report copied.")))
	zeile(t, 14, Stil.TEXT)

var auszug_auf := false


# 352 GuideScreen wie alt: schwarz, ein Kasten, oben der Titel, je Absatz die fette Eroeffnung als Ueberschrift in Gold (16 sp),
# der Rest 15 sp, fette Woerter (Knoepfe) halbfett in Gold; unten „Zurück“. 870.13: Handbuch nach dem BRS (Homer 870.15,
# STORY-BRS-ANLEITUNG.md, STORY-HANDBUCH-1.md), ohne Klassen; Zahlen als Platzhalter aus den Regelwerten (Chef 01.11., 423 2)
# Goslar 16.12. (Chef 16.12., 08:54/09:00: „?“ in der Arena zeigt den Kampfteil des Handbuchs): nur_kampf nimmt die Absätze mit „kampf“
static func anleitung_teile(nur_kampf := false) -> Array:
	var r := []
	# Ida Kampftexte (Chef 09.12., 17:14): ein Absatz mit „kerbe“ gilt nur, wenn der Schalter des Kerbensystems so steht
	# (werte.json „kerbe“ „an“, wie Kerbe.an()); mit Kerben [1267.handbuch.kampf] und [1267.handbuch.kerben] statt [870.15.kampf]
	var kerbe_an := bool(BrsHeld.lade().get("kerbe", {}).get("an", false))
	for p in Sprache.texte.get("anleitung", {}).get("teile", []):
		if p is Dictionary and p.has("kerbe") and bool(p["kerbe"]) != kerbe_an:
			continue
		if nur_kampf and not (p is Dictionary and bool(p.get("kampf", false))):
			continue
		r.append(platzhalter(Sprache.t(p)))
	return r

# 423 „Für Tom“: {block.schluessel} aus daten/werte.json, „|prozent“ als ganze Prozentzahl („40 %“, englisch „40%“);
# Schluessel des Handbuchs, die in den Regelwerten anders heissen, ueber HANDBUCH_WERTE
const HANDBUCH_WERTE := {"held.grenze_weich_stufen": "erfahrung.weich_stufen", "held.grenze_weich_anteil": "erfahrung.weich_faktor"}
static func platzhalter(t: String) -> String:
	var re := RegEx.create_from_string("\\{([a-z_]+\\.[a-z_]+)(\\|prozent)?\\}")
	for m in re.search_all(t):
		var pfad := String(HANDBUCH_WERTE.get(m.get_string(1), m.get_string(1))).split(".")
		var w = BrsHeld.lade().get(pfad[0], {}).get(pfad[1], null)
		if w == null:
			push_warning("870.13: Platzhalter %s fehlt in werte.json" % m.get_string(1))
			continue
		var s := ("%d" % roundi(float(w) * 100.0) + (" %" if Sprache.aktiv() == "de" else "%")) if m.get_string(2) != "" else ("%d" % int(w) if float(w) == floorf(float(w)) else str(w))
		t = t.replace(m.get_string(0), s)
	return t

# (Text, fett) der Reihe nach, wie Guide.pieces
static func stuecke(t: String) -> Array:
	var r := []
	var s := t.split("**")
	for i in s.size():
		if s[i] != "": r.append([s[i], i % 2 == 1])
	return r

func anleitung() -> void:
	# 630 (549a „Schirm“): ohne Kasten, Titel 22 sp mit Zierlinie, unten „‹ ZURÜCK“ (Spielstaende.schirm)
	var d := Spielstaende.schirm(self, Sprache.t(Sprache.texte.get("anleitung", {}).get("titel", "")), func(): pass)
	var v: VBoxContainer = d["inhalt"]
	absaetze(v, anleitung_teile())   # 870.13: Handbuch nach dem BRS (Homer 870.15)

# Die Absätze des Handbuchs in v; auch für den Kampfteil hinter „?“ in der Arena (kampf_ui.gd, Goslar 16.12.)
static func absaetze(v: VBoxContainer, teile: Array) -> void:
	var halbfett := Stil.variante(0.2, false, true)   # 584: der echte halbfette Schnitt wie alt (GuideScreen.kt 57, SemiBold) statt kuenstlich verdickt
	var gerade := Stil.variante(0.2)
	for t in teile:
		var st := stuecke(t)
		var absatz := VBoxContainer.new()
		absatz.add_theme_constant_override("separation", 0)
		if not st.is_empty() and st[0][1]:
			var h := Stil.zeile(String(st[0][0]).strip_edges(), 16, Stil.GOLD)
			h.add_theme_font_override("font", halbfett)
			h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # bei großer Schrift ist sie breiter als die Seite (englisch, 1,3)
			absatz.add_child(h)
			st = st.slice(1)
		var rt := RichTextLabel.new()
		rt.bbcode_enabled = true
		rt.fit_content = true
		rt.scroll_active = false
		rt.mouse_filter = Control.MOUSE_FILTER_IGNORE   # 399.1 (Test 139: „Anleitung. Kann man nicht scrollen“): sonst schluckt der Text das Wischen
		rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rt.add_theme_font_override("normal_font", gerade)
		rt.add_theme_font_override("bold_font", halbfett)
		rt.add_theme_font_size_override("normal_font_size", int(round(15 * 0.95 * Stil.SP)))
		rt.add_theme_font_size_override("bold_font_size", int(round(15 * 0.95 * Stil.SP)))
		rt.add_theme_constant_override("line_separation", int(round(15 * 0.35 * Stil.SP)))
		rt.add_theme_color_override("default_color", Stil.TEXT)
		var b := ""
		for i in st.size():
			var s := String(st[i][0])
			if i == 0: s = s.lstrip(" ")
			s = s.replace("[", "[lb]")
			b += ("[b][color=#%s]%s[/color][/b]" % [Stil.GOLD.to_html(false), s]) if st[i][1] else s
		rt.text = b
		absatz.add_child(rt)
		v.add_child(absatz)

# DeviceInfo.lines: was Geraet, System und Grafik sind, dazu die Messwerte des Spiels
static func geraeteangaben() -> String:
	var gr := DisplayServer.screen_get_size()
	var z_ := [
		"Testbuild: %s" % String(ProjectSettings.get_setting("application/config/build", "–")),   # Chef 11.12., 07:41: zuerst die Testbuild-Nummer
		"Version: %s" % String(ProjectSettings.get_setting("application/config/version", "")),
		"Gerät: %s" % OS.get_model_name(),
		"System: %s %s" % [OS.get_name(), OS.get_version()],
		"Grafik: %s (%s), %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor(), String(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))],
		"Bildschirm: %d × %d, %d dpi" % [gr.x, gr.y, DisplayServer.screen_get_dpi()],
		"Speicher: %d MB" % int(OS.get_static_memory_usage() / 1048576),
		"Prozessorkerne: %d" % OS.get_processor_count(),
	]
	var ml := Engine.get_main_loop()
	z_.append_array(Messung.zeilen(ml.root if ml is SceneTree else null))   # 399.1 Messwerte wie alt (deviceReadings)
	return "\n".join(PackedStringArray(z_))

# BrightnessSign: ein Ring mit Flammenstrich in 10 von 255 auf reinem Schwarz, so dunkel wie der Umriss einer Hoehle
class Probezeichen extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(0, 96 * AktionsKnopf.DP)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
	const RAND_DP := 1.0     # Breite der Rahmenlinie
	# 27.12. (Bello 21:50): die Fläche, die der Rahmen mit seiner Linie einnimmt. Sie liegt ganz im Feld; vorher lag die Linie zur
	# Hälfte außerhalb und der Rollbereich schnitt die rechte Kante ab
	func rahmen_flaeche() -> Rect2:
		return Rect2(Vector2.ZERO, size).grow(-RAND_DP * AktionsKnopf.DP)
	func _draw() -> void:
		var dp := AktionsKnopf.DP
		draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
		draw_rect(rahmen_flaeche().grow(RAND_DP * dp / 2), Stil.RIM, false, RAND_DP * dp)
		var c := Color(Helligkeit.ZEICHEN, Helligkeit.ZEICHEN, Helligkeit.ZEICHEN)
		var m := size / 2
		var r := 28 * dp
		draw_arc(m, r, 0, TAU, 48, c, 5 * dp, true)
		draw_line(m - Vector2(0, r * 0.6), m + Vector2(0, r * 0.6), c, 6 * dp)

# GoldSlider (SoundSettings.kt): Name und Wert darueber, eine Goldlinie darunter; Antippen oder Ziehen, in Schritten zu 5
class Regler extends VBoxContainer:
	var wert := 0
	var aus := ""
	var aendert: Callable
	var fertig: Callable
	var zahl: Label
	var linie: Control

	func _init(name_: String, w: int, aus_: String, aendert_: Callable, fertig_: Callable) -> void:
		wert = w; aus = aus_; aendert = aendert_; fertig = fertig_
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var kopf := HBoxContainer.new()
		add_child(kopf)
		var n := Stil.txt(name_, 14)
		kopf.add_child(n)
		zahl = Stil.zeile("", 14 * 0.95, Stil.BRIGHT, 0.2, false, true)   # 584: Wert halbfett wie alt (SoundSettings.kt 64)
		kopf.add_child(zahl)
		linie = Control.new()
		linie.custom_minimum_size = Vector2(0, 36 * AktionsKnopf.DP)
		linie.mouse_filter = Control.MOUSE_FILTER_STOP
		linie.draw.connect(_zeichne)
		linie.gui_input.connect(_eingabe)
		add_child(linie)
		zeige()

	func zeige() -> void:
		zahl.text = aus if wert == 0 else "%d %%" % wert
		linie.queue_redraw()

	static func stufe(p: int) -> int: return ((clampi(p, 0, 100) + 2) / 5) * 5   # Mix.clamp

	func _eingabe(e: InputEvent) -> void:
		var x := -1.0
		if e is InputEventScreenTouch or e is InputEventScreenDrag: x = e.position.x
		elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION: x = e.position.x
		if x < 0: return
		var neu := stufe(roundi(x / linie.size.x * 100))
		if neu != wert:
			wert = neu
			aendert.call(wert)
			zeige()
		if e is InputEventScreenTouch and not e.pressed and fertig.is_valid(): fertig.call()
		linie.accept_event()

	const KNOPF_DP := 7.0       # halbe Breite des Knopfs
	const KNOPF_LINIE_DP := 1.5
	const KNOPF_RAND_DP := 1.5  # 27.12. (Bello 21:50): so weit bleibt der Knopf samt Linie vom Rand weg; vorher lag seine Linie bei 0
	                            # und 100 % zur Hälfte außerhalb, der Rollbereich schnitt die rechte Kante ab
	func _knopf_mitte() -> float:
		var rand := (KNOPF_DP + KNOPF_RAND_DP) * AktionsKnopf.DP
		return rand + (linie.size.x - 2 * rand) * wert / 100.0
	## die Fläche, die der Knopf mit seiner Linie einnimmt
	func knopf_flaeche() -> Rect2:
		var knopf := KNOPF_DP * AktionsKnopf.DP
		return Rect2(_knopf_mitte() - knopf, linie.size.y / 2 - knopf * 1.6, knopf * 2, knopf * 3.2).grow(KNOPF_LINIE_DP * AktionsKnopf.DP / 2)
	func _zeichne() -> void:
		var dp := AktionsKnopf.DP
		var y := linie.size.y / 2
		var rand := (KNOPF_DP + KNOPF_RAND_DP) * dp
		var x := _knopf_mitte()
		linie.draw_line(Vector2(rand, y), Vector2(linie.size.x - rand, y), Stil.RIM, 2 * dp)
		linie.draw_line(Vector2(rand, y), Vector2(x, y), Stil.GOLD, 3 * dp)
		var r := knopf_flaeche().grow(-KNOPF_LINIE_DP * dp / 2)
		linie.draw_rect(r, Color.BLACK)
		linie.draw_rect(r, Stil.BRIGHT, false, KNOPF_LINIE_DP * dp)

# ---------------------------------------------------------------- Chronik (ChronicleTab)
# 860 (Chef 10.11., 13:07, t274.10 „Ja“; 549a „Listen als Zeilen zwischen schlichten Linien, keine Kästen um Zeilen“): ein Eintrag der
# Chronik zwischen zwei schlichten Linien; folgt einer dem anderen, teilen sie sich die Linie
func kaestchen(zeilen: Array) -> void:
	var n := inhalt.get_child_count()
	if n == 0 or not inhalt.get_child(n - 1).has_meta("linie"):
		inhalt.add_child(Spielstaende.linie())
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	for c in zeilen: v.add_child(c)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_top", int(8 * DP))
	m.add_theme_constant_override("margin_bottom", int(8 * DP))
	m.add_child(v)
	inhalt.add_child(m)
	var l := Spielstaende.linie()
	l.set_meta("linie", true)
	inhalt.add_child(l)

# 528 (ChronicleTab.kt 100): „Auf der Karte“, nur wo die Karte ein Zeichen des Auftraggebers hat; oeffnet die Karte auf ihm
func auf_der_karte(wer: String) -> Array:
	if not Kartenreiter.hat_geber(z, wer): return []
	# 860 (549a „Wahlen in einer Listenzeile stehen rechtsbündig in der Zeile, Schrift wie Knöpfe“): ohne Kasten, „AUF DER KARTE ›“
	var b := Spielstaende.knopf("neben", "Auf der Karte" if de_() else "On the map", func():
		Kartenreiter.fokus_wer = wer
		karte_direkt = false
		reiter = "karte"; baue())
	b.name = "AufDerKarte"
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	return [b]

func chronik() -> void:
	var de := Sprache.aktiv() == "de"
	Chronik.gelesen(z)
	# Bello 27.12.: passt die Zeile nicht in die Breite (Systemschrift ab etwa 1,06), bricht sie um wie die Namen im Heldenblatt
	# (HFlowContainer, 785.2); bei 1,0 bleibt sie einzeilig
	var r := HFlowContainer.new()
	r.add_theme_constant_override("h_separation", int(6 * DP))
	r.add_theme_constant_override("v_separation", int(6 * DP))
	r.add_child(Spielstaende.wahl("Aufträge" if de else "Quests", func(): bisher = false; bestiar = false; baue(), not bisher and not bestiar))   # 860: ohne Kasten
	r.add_child(Spielstaende.wahl("Bisher geschehen" if de else "Story so far", func(): bisher = true; bestiar = false; baue(), bisher and not bestiar))
	r.add_child(Spielstaende.wahl(Sprache.t(Bestiarium.NAME), func(): bestiar = true; bestiar_figur = ""; baue(), bestiar))   # 4.4.2 (Chef 16.12., 09:02)
	for w in r.get_children():     # 4.4.2: drei Schalter, Breite nach der Breite des Worts (sonst „BISHER GESCHEHEN“ abgeschnitten)
		var wl := w.get_child(0) as Label
		wl.add_theme_font_size_override("font_size", int(round(12 * Stil.SP)))   # „Begegnungen“ (Chef 27.12.) ist länger: mit 13 passen die drei Worte nicht in die Zeile
		var breite: float = wl.get_theme_font("font").get_string_size(wl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, wl.get_theme_font_size("font_size")).x
		wl.custom_minimum_size.x = ceilf(breite)     # das ganze Wort; was nicht mehr in die Zeile passt, rückt in die nächste
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		w.size_flags_stretch_ratio = breite
	inhalt.add_child(r)
	luecke(10)
	if bestiar:
		Bestiarium.baue(self, inhalt)
		return
	if bisher:
		var l := Chronik.bisher(z)
		for i in l.size():
			if i > 0: luecke(12)
			zeile(Sprache.t(l[i]["titel"]), 17, Stil.BRIGHT if i == 0 else Stil.GOLD, true)   # 584: ChronicleTab.kt 54 halbfett
			zeile(Sprache.t(l[i]["text"]).replace("{name}", hw.name), 15, Stil.TEXT if i == 0 else Stil.DIM)
		# 68: die Morgenandacht am Ende von Kapitel 1 kann man wieder ansehen, sobald das Kapitel vorbei ist (ChronicleTab onTemple)
		if Zwischenbild.da() and z.has(Geschichte.CHAPTER1_DONE):
			luecke(12)
			inhalt.add_child(Spielstaende.zeile_mit_pfeil("Die Morgenandacht ansehen" if de else "Watch the dawn service", func(): andacht.emit(), Stil.GOLD))   # 860
		# 69d: die Ankunft bei Nacht gehoert vor den ersten Eintrag; man kann sie wieder ansehen (ChronicleTab onIntro)
		if Zwischenbild.da():
			luecke(12)
			inhalt.add_child(Spielstaende.zeile_mit_pfeil("Die Ankunft ansehen" if de else "Watch the arrival", func(): ankunft.emit(), Stil.GOLD))   # 860
		return
	kaestchen([Stil.txt("Hauptauftrag" if de else "Main quest", 13, Stil.GOLD), Stil.txt(Sprache.t(Geschichte.ziel(z)), 16, Stil.BRIGHT, true)])   # 584: ChronicleTab.kt 72, 78, 92 halbfett
	for t in Chronik.offen(z):
		kaestchen([Stil.txt(Sprache.t(t["titel"]), 16, Stil.TEXT, true), Stil.txt(Sprache.t(t["text"]).replace("{name}", hw.name), 14)])
	# 399.1 Nebenauftraege vom Anschlagbrett (ChronicleTab): Titel, von wem, Aushang, Stand oder „Bereit zur Abgabe“, Lohn
	var getragen := Auftraege.getragen(z)
	if not getragen.is_empty():
		luecke(12)
		zeile("Nebenaufträge" if de else "Side quests", 15, Stil.GOLD)
	for j in getragen:
		var hat := Auftraege.stand(z, j)
		var bereit := hat >= Auftraege.anzahl(j)
		var wer := Sprache.t(j["geber_name"])
		kaestchen([Stil.txt(Sprache.t(j["titel"]), 16, Stil.TEXT, true), Stil.txt(("von " if de else "from ") + wer, 13, Stil.DIM),
			Stil.txt(Sprache.t(j["aushang"]), 14),
			Stil.txt((("Bereit zur Abgabe – bei %s" if de else "Ready to turn in to %s") % wer) if bereit
				else "%d %s %d" % [hat, "von" if de else "of", Auftraege.anzahl(j)] + (" · " + Laden.name(String(j["ding"])) if j.has("ding") else ""), 14, GRUEN if bereit else Stil.GOLD)]
			+ ([Stil.txt(("Lohn: " if de else "Reward: ") + Sprache.t(j["lohn"]), 13, Stil.DIM)] if j.has("lohn") else [])   # Proben: kein Lohn, Stand ohne Ding
			+ auf_der_karte(String(j["geber"])))
	var fertig := Chronik.fertig(z)
	var fertig_j := Auftraege.alle().filter(func(j): return Auftraege.erledigt(z, j))
	if not fertig.is_empty() or not fertig_j.is_empty():
		luecke(12)
		# 860: aufklappbare Zeile ohne Kasten, „›“ nach unten gedreht, wenn offen
		var ez := Spielstaende.zeile_mit_pfeil(("Erledigt (%d)" if de else "Done (%d)") % (fertig.size() + fertig_j.size()), func(): erledigt_auf = not erledigt_auf; baue(), Stil.GOLD)
		if erledigt_auf: (ez.get_child(0).get_child(1) as Control).rotation = PI / 2
		inhalt.add_child(ez)
		if erledigt_auf:
			for t in fertig: zeile("✓ " + Sprache.t(t["titel"]), 14, Stil.DIM)
			for j in fertig_j: zeile("✓ " + Sprache.t(j["titel"]) + " · " + Sprache.t(j["geber_name"]), 14, Stil.DIM)


## 944 (Chef 11.11., 13:22, t276.5): [870.14.ding.schaden] „Schaden %d · %s“, Grundschaden der Waffengruppe (werte.json „waffen“,
## wie BrsHeld.schaden und mars.gd _brs_waffe), Schadensart wie bisher; nie ein Würfel
# 870.7 ([870.14.ding.schaden]): Schaden der Waffe mit ihrer Guete und der Schadensart aus den Regelwerten (Beute.schaden,
# Beute.schadensart); ohne Schadensart nur die Zahl
static func schaden_text(g: Dictionary, de: bool) -> String:
	var art: Array = Beute.SCHADENSART.get(Beute.schadensart(g), ["", ""])
	var n := Beute.schaden(g)
	if String(art[0]) == "": return ("Schaden %d" if de else "Damage %d") % n
	return ("Schaden %d · %s" if de else "Damage %d · %s") % [n, art[0 if de else 1]]

# 870.7 ([870.14.ding.guete], statt „Angriff +%d“): Guete jedes Stuecks, dessen Zahl sie aendert (Waffe, Brustruestung, Schild)
static func guete_farbe(g: Dictionary) -> Color:
	return SCHLECHT_FARBE if guete_zeichen_von(g) == -1 else Stil.TEXT

static func guete_text(g: Dictionary, de: bool) -> String:
	return ("Güte: %s" if de else "Quality: %s") % Beute.guete_name(Beute.guete_von(g), "de" if de else "en")

# 870.7 ([870.14.ding.fertigkeit]): die Fertigkeit, die das Stueck braucht (Waffe, Ruestung, Schild), "" sonst
static func fertigkeit_text(g: Dictionary, de: bool) -> String:
	var f := BrsHeld.fertigkeit_von(String(g["base"]))
	if f == "": return ""
	return ("Fertigkeit: %s" if de else "Skill: %s") % ErschaffungBrs.fert_name(f, de)

# 870.4 ([870.14.ding.grundwert], [870.14.ding.armbrust]): der Grundwert im Schaden nach werte.json „waffen“
static func grundwert_text(g: Dictionary, de: bool) -> String:
	var gw = BrsHeld.lade()["waffen"].get(BrsHeld.fertigkeit_von(String(g["base"])), {}).get("grundwert")
	if gw == null: return "Schaden ohne Grundwert." if de else "Damage without an attribute."
	return ("Schaden mit %s" if de else "Damage with %s") % ErschaffungBrs.tx(ErschaffungBrs.GRUNDWERT.get(String(gw), {"de": gw, "en": gw}))

# [870.14.ding.wuerfe]: Wuerfe je Kampf einer Wurfwaffe (Grundform „wuerfe“), "" sonst
static func wuerfe_text(g: Dictionary, de: bool) -> String:
	var n := int(Beute.grundform(String(g["base"])).get("wuerfe", 0))
	return ("Würfe: %d je Kampf" if de else "Throws: %d per battle") % n if n > 0 else ""

# 870.7: Stueck mit einer Zahl, die die Guete aendert (Beute.kennwert)
static func hat_kennwert(g: Dictionary) -> bool:
	var b := Beute.grundform(String(g["base"]))
	return Beute.ist_waffe(b) or BrsHeld.schutzwert_von(String(g["base"])) > 0     # 870.20: Brustrüstung mit Gewicht oder Schild
