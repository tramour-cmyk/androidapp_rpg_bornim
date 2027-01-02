extends Node3D
# 348.6: Chroniken von Bornim in Godot, Fundament: Gebietskarte aus core (karten.json) und Blender, Held, Steuerung,
# Kamera, Licht, Tusche; Ausgaenge wie im alten Spiel: Tuer mit dem Aktionsknopf (215), gesperrte Wege mit ihrem Text.
# Grundrisse folgen nach der Bestandsliste (348.8); bis dahin zeigt eine Tuer den Namen des Grundrisses und fuehrt zurueck.
# Am Rechner: godot --path godot -- --bilder=<ordner> legt Standbilder ab (Vergleich alt/neu) und beendet sich.

const START := "village"
const START_KACHEL := Vector2i(19, 13)          # Dorfplatz am Brunnen (Probe Build 11)

var karte: Karte
# 834 (Spike): Held aus „Erschaffung BRS“ im Testmenue; nach dem Neuladen der Szene beginnt mit ihm ein neues Spiel ohne Hauptmenue
static var neu_brs := {}
var gebiet: Gebiet
var held: Held
var leute: Node3D                                # 348.6 Leute der Karte (leute.gd)
var kamera: Kamera
var licht: Licht
var wetter: Wetter   # W3/W4 Wetter und Spuren (Quelle 10.12.)
var ui: Steuerung
var kein_weg: KeinWeg   # Kreuz am Tipp-Punkt, wenn es dorthin nicht geht (keinweg.gd)
var blende: ColorRect
var zeiten: Array = []
var ziel_stoss := Vector2i(-1, -1)               # angetippter gesperrter Ausgang: beim Ankommen Text zeigen
var zustand := Zustand.new()                     # 390: Flaggen, Taschen, Gold (GameState)
var szene: Array = []                            # 390: Befehle, die noch laufen (Game.queue)
var ziel_person: Leute                           # 390: angetippte Person: beim Ankommen ansprechen
var angebot_uhr := 0.0                           # 390: Knopf neu, wenn Leute herankommen oder gehen
var werte: BrsHeld                               # 870.4: der Held nach BRS (Leben, Mana, Ausruestung, Stufe), einzige Quelle seiner Werte
var rast_ort := ""                               # 390 (Mode.Rest): Feld offen an "feuer", "schenke" oder "zimmer"
var rast_notiz := ""
var rast_zweites := false
var laden: Laden                                 # 390 (Mode.Shop): offen, bis „Schließen“
var laden_schirm: LadenSchirm                    # 416.3
var laufen_will := false                        # 399.1 Ring (Stamina.step run)
var brett_offen := false
var brett_schirm: BrettSchirm                    # 416.3
var rufe := {}                                   # 399.1 Ruf: Person -> seit wann (ms) sie ruft, -1 = bemerkt, nichts Neues
var rufe_karte := ""
var naechster_ruf := 0                           # 134.3 Game.nextCallAt: vorher ruft kein anderer
var spricht_mit := ""                            # bis das Gespraech vorbei ist, dann gilt gehoert (Game.talkingTo)                        # 399.1 Anschlagbrett (Mode.Board)
var herde: Herde                                 # 490 Monster auf der Karte (herde.gd, streuner.gd)
var im_kampf := false                            # 490: vom Angriff bis zurueck auf der Karte
var nebel: Nebel                                 # 505 Nebel des Krieges in der Wildnis (nebel.gd)
var kraut_tag := -1                              # 490 Heilkraeuter: fuer welchen Tag sie stehen (Game.herbDay)

## 1062: ein Film (--write-movie) des Spiels ohne Argument hinter „--“ zeigte nur das Hauptmenü (399); so ein Lauf bricht ab
const FILM_OHNE_ZIEL := "1062: Film ohne Argument hinter „--“ zeigt nur das Hauptmenü; im Aufruf „-- --<was>“ anhängen"
static func film_ohne_ziel(user_args: PackedStringArray, film_pfad: String) -> bool:
	return film_pfad != "" and user_args.is_empty()


func _ready() -> void:
	PipelineAblage.start()   # Samuel: Befund der Pipeline-Ablage für die Feedback-Zeile (pipelineablage.gd)
	if not OS.get_cmdline_user_args().size(): PipelineAblage.wache(self)   # Rostock 24.12.: wiederholt heilen, solange das Spiel läuft
	# 492 (Diogenes 04.11., 14:0x: „HP/XP“, „Day 1“, „Bloodfang Cave“ in den Vergleichsbildern): Bildlaeufe am Bauserver laufen mit
	# englischem Gebietsschema; Bilder fuer den Chef immer deutsch, ausser --sprache=en
	var bildlauf := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sprache="): Sprache.lang = a.substr(10)
		elif a.begins_with("--") and a.contains("="): bildlauf = true
	if bildlauf and Sprache.lang == "": Sprache.lang = "de"
	if not bildlauf and DisplayServer.get_name() != "headless": Testmodus.takt_setzen(Testmodus.takt_beim_start())   # 1270.6: fest 30; Siegmund 15.12.: außer der Chef hat im Testmenü gewählt
	licht = Licht.new()
	add_child(licht)
	wetter = Wetter.new()
	add_child(wetter)
	Wetter.von_selbst = Wetter.im_spiel(OS.get_cmdline_user_args(), DisplayServer.get_name())   # W3: im normalen Spiel regnet es von selbst
	kamera = Kamera.new()
	add_child(kamera)
	ui = Steuerung.new()
	add_child(ui)
	kein_weg = KeinWeg.new()   # vor der Blende angelegt: liegt unter ihr und dunkelt mit dem Schirm ab
	ui.add_child(kein_weg)
	blende = ColorRect.new()
	blende.color = Color(0, 0, 0, 0)
	blende.set_anchors_preset(Control.PRESET_FULL_RECT)
	blende.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(blende)
	ui.tippen.connect(_tippen)
	ui.joystick.connect(func(v): if held: held.richtung = kamera.richtung(v))
	ui.kneifen.connect(func(f, w): kamera.kneifen(f); kamera.drehe(w))
	ui.laufen.connect(func(an): laufen_will = an)   # 399.1 ob er rennt, entscheidet der Atem (Ausdauer.schritt)
	ui.aktion.connect(_aktion)
	ui.schleichen.connect(schleichen_um)
	ui.knopf.connect(_knopf)
	ui.windrose.zurueck.connect(kamera.nach_norden)
	# 764 (Chef 09.11., 14:49: „wenn ich im Status oben in der Statusleiste drücke … kriege ich keine Erklärung“): mit einem Zustand
	# in der Leiste oeffnet sie den Heldenreiter, dort steht er mit Erklaerung
	ui.leiste.menue.connect(func(): oeffne_menue("held" if ui.leiste.zustaende_da else ""))
	ui.leiste.karte.connect(func(): oeffne_menue("karte"))   # 528 (86.2)
	ui.gelesen.connect(weiter)
	ui.knopf_im_text.connect(_knopf_gewaehlt)   # 842
	ui.knopf_aus.connect(_knopf_ausgelassen)   # 842 „Nicht jetzt“
	ui.gewaehlt.connect(_rast_wahl)
	licht.nacht_geaendert.connect(_nacht)
	Leute.uhr = func(): return zustand.minuten   # 390 Tagesablauf
	Leute.daheim = func(id: String) -> Array: return Geschichte.daheim(id, zustand)   # 1108: Pim nach dem Heimschicken bei seiner Huette
	Leute.tag = func(): return zustand.tag   # 4.3 Leute am Markt: Platz der Taetigkeit je Tag
	Rand.beim_start = Rand.oben(get_viewport())
	add_child(Rand.band(Rand.beim_start))   # 399.4: schwarz, was die Kamera des Handys verdeckt
	# 399: Hauptmenue und Erschaffung zuerst, ausser bei Probelaeufen am Rechner (--bilder, --figuren …, Tests ohne Fenster)
	if not neu_brs.is_empty():   # 834: neues Spiel mit dem Helden aus „Erschaffung BRS“ (Testmenue), wie aus dem Hauptmenue
		var nw: Dictionary = neu_brs
		neu_brs = {}
		add_child(Helligkeit.schicht())
		starte(nw)
		return
	# 1021 (Chef 12.11., 08:09): hat Android das Spiel im Hintergrund beendet, gleich im Spielstand weiter, ohne Vorspann und Hauptmenue
	var fp := Fortsetzen.offen() if OS.get_cmdline_user_args().is_empty() and DisplayServer.get_name() != "headless" else 0
	if fp > 0:
		Fortsetzen.vergiss()
		add_child(Helligkeit.schicht())
		starte({"platz": fp, "laden": true, "ladeblende": true})
		return
	if OS.get_cmdline_user_args().is_empty() and DisplayServer.get_name() != "headless":
		# 1062 (Sokrates 12.11., 18:00; Läufe 384, 389 und 814: der ganze Film zeigte nur das Hauptmenü): ein Film des Spiels ohne
		# Argument hinter „--“ bricht gleich mit Fehler ab, statt einen Lauf mit dem Hauptmenü zu verbrauchen
		if film_ohne_ziel(OS.get_cmdline_user_args(), Engine.get_write_movie_path()):
			push_error(FILM_OHNE_ZIEL)
			print("FEHLER " + FILM_OHNE_ZIEL)
			get_tree().quit(1)
			return
		var ebene := CanvasLayer.new()   # 399.1 (Test 130: Probeknoepfe und Windrose lagen ueber dem Menue): eigene Ebene ueber allem
		ebene.layer = 50
		add_child(ebene)
		var menue := Hauptmenue.new(ui)
		ebene.add_child(menue)
		# 399.3 (Jerry): die Titelmusik startet das Hauptmenue, beim Kaltstart erst nach dem Vorspann (292)
		var w: Dictionary = await menue.fertig
		ebene.queue_free()
		add_child(Helligkeit.schicht())   # 399.1: Helligkeit ueber dem ganzen Spiel, nicht im Hauptmenue (App.kt liftBlack)
		starte(w)
		return
	betrete(START, START_KACHEL, "DOWN")
	bilder()
	pruefliste_bild()
	staub_bild()
	gang_film()
	leute_blatt()
	held_film()
	gehen_499()
	tusche_blatt()
	probe_blatt()
	haeuser_blatt()
	dorftiere_blatt()
	tusche_nacht()
	wende_film()
	rast_probe()
	raeume_bilder()
	wald_bilder()
	tiefwald_bilder()
	gluehen_bilder()
	hoehle_bilder()
	nebel_bilder()
	robe_bilder()
	bildrate_lauf()
	grafik_bilder()
	ueberzeichnung_bilder()
	if FigurenProbe.an(): add_child(FigurenProbe.new(self))   # 376.1 Probeblatt Quaternius-Figuren (figurenprobe.gd)

# 399: Spielbeginn aus dem Hauptmenue: geladen an den gespeicherten Ort, sonst ein neues Spiel mit frischem Zustand (Test 139: das neue
# Spiel begann dort, wo das vorige stand; seit 3b17961e9 nach der Ankunft im Bett der Schenke). Eigene Funktion fuer tests/neues_spiel_399.gd
func starte(w: Dictionary) -> void:
	Spielstand.platz = maxi(1, int(w.get("platz", 1)))   # 399.1: vier Plaetze wie alt; gespeichert wird in diesen
	var stand := Spielstand.lade(Spielstand.platz) if w.get("laden", false) else {}
	Herde.neues_spiel()   # 490: Game.herds gehoeren zum laufenden Spiel
	Testmodus.lage_vorbei()
	if not stand.is_empty():
		zustand = Zustand.aus_daten(stand["zustand"])
		werte = BrsHeld.aus_spiel_daten(stand["held"])   # 870.4
		zustand.koecher_nachtragen(werte)   # K1-120
		_ruhende_plaetze()
		var neben_satz := nebenhand_ausraeumen()   # 1291
		stufe_abgleichen()
		var o: Dictionary = stand["ort"]
		blende.color.a = 1.0
		klang("verhuelle", [true])
		var bild := String(w.get("ladebild", ""))
		if w.get("ladeblende", false): bild = await ladeblende_vor(String(o["karte"]), Vector2i(int(o["x"]), int(o["y"])))   # 4.5: Rückkehr nach Android-Beenden
		var aufbau0 := Time.get_ticks_usec()   # 4.1: Ortsaufbau nach „Weiter“ (Messung.weiter_aufgebaut)
		betrete(String(o["karte"]), Vector2i(int(o["x"]), int(o["y"])), String(o["blick"]))
		Messung.weiter_aufgebaut(karte.id, (Time.get_ticks_usec() - aufbau0) / 1000.0)
		ortsworte("", false, w.get("weiter", false) or lange(), bild)   # 24.1 Spielbeginn: Name und Satz; 4.1 nach „Weiter“ steht der Name schon
		if neben_satz != "": ui.kurz(neben_satz)
		return
	zustand = Zustand.new()   # nichts vom vorigen Spiel: Flaggen, Gold, Taschen, Ort
	zustand.name = String(w.get("name", zustand.name))
	zustand.aussehen = (w.get("aussehen", {}) as Dictionary).duplicate()   # 376.1
	# 470, 870.4: der Held nach BRS (Erschaffung 1.1) mit der Startausruestung seiner Herkunft (werte.json „welt“ „start“)
	zustand.brs = (w.get("brs", {}) as Dictionary).duplicate(true)
	werte = BrsHeld.aus_daten(zustand.brs) if not zustand.brs.is_empty() else BrsHeld.neu()
	if zustand.brs.is_empty(): zustand.brs = werte.als_daten()
	werte.name = zustand.name
	werte.ausstatten(zustand.neue_uid)
	_ruhende_plaetze()
	startvorrat(zustand)
	stufe_abgleichen()
	werte.voll()
	# 399.1 wie alt (69, GameViewModel.newGame): einmal die Ankunft bei Nacht, dann erwacht der Held neben dem Bett der Schenke
	# (Story.START), wo Rowena ihn weckt; vorher begann das neue Spiel am Brunnen
	# 1020.1 A (Chef 12.11., 07:55: „das 50. Mal die Intro-Szene überspringen“): Schnellstart im Testmodus ohne Intro, schon erwacht
	if w.get("schnell", false): zustand.setze(Geschichte.INTRO_DONE)
	else: await zwischenbild("intro")
	blende.color.a = 1.0
	klang("verhuelle", [true])
	var bild := await ladeblende_vor(String(Rast.START["karte"]), Vector2i(int(Rast.START["x"]), int(Rast.START["y"])))   # 4.5: der Aufbau der Schenke nach dem Vorspann
	betrete(String(Rast.START["karte"]), Vector2i(int(Rast.START["x"]), int(Rast.START["y"])), String(Rast.START["blick"]))
	ortsworte("", true, lange(), bild)   # 24.1 Spielbeginn: Name und Satz

## 1291 (1291a D, Chef 16.11., 10:37: die Nebenhand hält nur Schild oder Fackel): eine Waffe in der Nebenhand aus einem alten
## Spielstand kommt beim Laden in die Tasche, mit einer Zeile Meldung ([1380.laden]); gibt die Meldung zurück ("" ohne Waffe)
func nebenhand_ausraeumen() -> String:
	var n = werte.nebenwaffe()
	if n == null: return ""
	werte.ablegen("OFF_HAND")
	zustand.beutel.append(n)
	return ("Aus deiner Nebenhand in die Tasche gelegt: %s." if Sprache.aktiv() == "de" else "Moved from your off hand to your bag: %s.") % Beute.name(n)

## 555 (Chef 04.11., 17:20, t257 D: Testmenue „Zeit auf 1 Uhr nachts … Es ist aber taghell“; 17:22: „da es nie Nacht wird“): das
## Licht folgte nur der Rast und dem Schalter Tag/Nacht, nie der Uhr. Jetzt wie alt (Game.daylight): 7-19 Uhr Tag, 19-21 Uhr
## Daemmerung, 21-5 Uhr Nacht, 5-7 Uhr Morgen; licht.nacht = 1 - Tageslicht. Nur wenn sich der Wert der Uhr aendert (Minute ueber
## die Daemmerung, Uhr vorgestellt, Rast), sonst bleibt, was ein Schalter gesetzt hat; Bildlaeufe (Argumente) stellen ihr Licht selbst
static func tageslicht(m: int) -> float:
	if m >= 7 * 60 and m < 19 * 60: return 1.0
	if m >= 19 * 60 and m < 21 * 60: return 1.0 - (m - 19 * 60) / 120.0
	if m >= 5 * 60 and m < 7 * 60: return (m - 5 * 60) / 120.0
	return 0.0
var uhr_nacht := -1.0
func licht_nach_uhr(sofort := false) -> void:
	if OS.get_cmdline_user_args().size() > 0 or zustand == null: return
	var k := 1.0 - tageslicht(zustand.minuten)
	if absf(k - uhr_nacht) < 0.001 and not sofort: return
	uhr_nacht = k
	licht.ziel = k
	if sofort: licht.stelle(k)

func betrete(id: String, t: Vector2i, blick: String) -> void:
	var t0 := Time.get_ticks_usec()   # 399.1 Gerät: Ladezeit je Ort
	Messung.schritt("")   # 1484 (b): Ladeschritte
	Vorlader.betreten(id)   # Samuel: merkt, welche Modelle dieser Ort liest (vorlader.gd)
	var grafik_satz := Grafik.ladepunkt(get_tree(), Sprache.aktiv() == "de")   # 698: Grafikstufe nur an Ladepunkten, vor dem Aufbau
	if gebiet: gebiet.queue_free()
	if held: held.queue_free()
	if leute: leute.queue_free()
	if herde: herde.queue_free()
	herde = null
	if nebel: nebel.queue_free()
	Messung.schritt("aufräumen")
	karte = Karte.lade(id, zustand.flaggen)   # 390: Schlagbaum, Tor, Ausgaenge und Wege lesen den Spielstand
	t = karte.ankunft(t)   # K1-075, K1-163: wo jetzt Amboss oder Truhe steht, war vorher frei; ein alter Spielstand kann dort liegen
	zustand.setze("besucht:" + id)   # 399.1 Chronik „Die Blutzahnhöhle“ (alt GameState.explored)
	licht.innen = String(karte.daten.get("art", "")) in ["INTERIOR", "CAVE"]   # 399.1 Grundriss; 492 die Hoehle wie ein Grundriss
	licht.hoehle = String(karte.daten.get("art", "")) == "CAVE"
	for m in kamera.tusche_mats: m.set_shader_parameter("relativ", 1.0 if licht.innen else 0.0)   # 399.5: Tusche nie heller als die Flaeche
	licht.herd = "".join(karte.zeilen).contains("Z")   # 399.5 wie alt hasHearth
	licht.stelle(licht.nacht)
	licht_nach_uhr(true)   # 555: auch nach dem Laden eines Spielstands um Mitternacht gleich Nacht
	Messung.schritt("Karte, Licht")
	gebiet = Gebiet.new(karte)
	add_child(gebiet)
	Messung.schritt("Gebiet, Rest")
	Messung.teil("")   # 2086 (a): Bauzeit des Helden zerlegt
	held = Held.new(karte, figur_wahl())   # 376.1 Klasse, Aussehen, Ausruestung; 1168 innen ohne Waffe
	add_child(held)
	schleichen_aus()   # aufrecht; zu Fuß kommt er geduckt an (_geh_hinaus)
	Messung.teil("Held-Rest")
	Messung.figur("Held")
	Messung.schritt("Held")
	held.setze(t, blick)
	fackel_neu()   # 399.1 Light.burns
	held.steht_auf.connect(_betritt)
	held.stoesst.connect(_stoesst)
	leute = Node3D.new()
	leute.name = "Leute"
	add_child(leute)
	for l in Leute.alle(karte, held): leute.add_child(l)
	for l in Leute.dorftiere(karte, held): leute.add_child(l)   # 348.6 Dorftiere (Chefrunde 28.10., 08:09)
	held.leute = leute.get_children()
	Messung.schritt("Leute, Tiere")
	# 490: Monster auf der Karte und Ueberfall im hohen Gras (Encounters), Heilkraeuter auf den Blumenwiesen des Walds
	if karte.daten.has("begegnungen"):
		herde = Herde.new(karte, self)
		add_child(herde)
		herde.kampf.connect(_kampf_auf_karte)
		herde.bemerkt.connect(_schleichen_bemerkt)
		herde.gemeldet.connect(_am_schutz)
		herde.abgewehrt.connect(_abwehr)
	kraut_tag = -1
	kraeuter_neu()
	_spaehen_reset()
	spaehen_lauerer_seen.clear()
	sichtbar_neu()
	gitter_neu()
	nebel = Nebel.new(self, karte)   # 505
	add_child(nebel)
	Wandfackeln.baue(gebiet)   # Chef 28.12.: dunkle Fackeln in der Höhle, angezündete brennen weiter
	wandfackeln_sicht()
	# 505c (3): die Kamera haelt am Randwald (kamera.gd am_rand); Grundriss wie bisher
	var rand_an := String(karte.daten.get("art", "")) in ["FOREST", "TOWN", "CAVE"]
	kamera.rand(Rect2(0, 0, karte.breite * Karte.TS, karte.hoehe * Karte.TS), Nebel.RAND_SCHWARZ * Karte.TS if rand_an else 0.0)
	kamera.ziel = held
	gebiet.held = held
	gebiet.kamera = kamera
	gebiet.gras_neu()   # 804: der Held schiebt das Gras des Kits beiseite
	if gebiet.gluehwuermchen:
		gebiet.gluehwuermchen.zustand = zustand   # 514: nur in manchen Naechten
		var nb = get("nebel")   # 505 (eigener Zweig): ausser Sicht vergehen sie mit dem Nebel
		if nb: gebiet.gluehwuermchen.sicht = nb.zeigt
	kamera.springe()
	wetter.ort(karte, gebiet, held, kamera, licht, leute, nebel)   # W3/W4
	ui.ort.text = karte.name()
	klang("ort", [karte, held])   # 399.3 (Jerry): Ortsmusik, Schritte nach dem Boden
	_nacht(licht.nacht)
	_steht_auf(t)
	spiele(Geschichte.betreten(id, zustand))   # 390: MapDef.onEnter
	speichere()   # 399: wie alt beim Kartenwechsel
	if grafik_satz != "": ui.kurz(grafik_satz)   # 698: Automatisch hat gesenkt, einmal unten am Rand
	Messung.schritt("Herde, Nebel, Klang, Rest")
	Vorlader.betreten_fertig()
	Messung.geladen(id, (Time.get_ticks_usec() - t0) / 1000.0)

func speichere() -> void:
	if held and karte and not OS.get_cmdline_user_args().size():
		buche_spielzeit()
		Spielstand.speichere(zustand, held_werte(), platz())

# 529 (PlayClock.book): die Zeit seit dem letzten Buchen zur gespielten Zeit; laeuft, solange die App vorn ist (alt: Screen.PLAYING)
var spiel_seit := -1
func buche_spielzeit() -> void:
	var jetzt := Time.get_ticks_msec()
	if spiel_seit >= 0 and jetzt > spiel_seit: zustand.gespielt_ms += jetzt - spiel_seit
	spiel_seit = jetzt

func _notification(what: int) -> void:   # 399: auch beim Verlassen der App (alt: onPause)
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		speichere()
		if what == NOTIFICATION_APPLICATION_PAUSED: PipelineAblage.heile()   # Samuel: Android beendet oft ohne Schließen (pipelineablage.gd)
		spiel_seit = -1   # 529: im Hintergrund zaehlt nichts (alt pausePlayClock)
		# 1021: beendet Android das Spiel im Hintergrund, geht es beim naechsten Start gleich hier weiter (fortsetzen.gd)
		if what == NOTIFICATION_APPLICATION_PAUSED and held and karte and not OS.get_cmdline_user_args().size():
			Fortsetzen.merke(Spielstand.platz)
		elif what == NOTIFICATION_WM_CLOSE_REQUEST:
			Fortsetzen.vergiss()
	if what == NOTIFICATION_APPLICATION_RESUMED:
		Fortsetzen.vergiss()   # 1021: die App lief weiter, nichts fortzusetzen
		if spiel_seit < 0: spiel_seit = Time.get_ticks_msec()
	# 416.1: Android-Zurück schliesst das oberste Fenster (zurueck.gd); ohne Fenster nichts (vorher beendete es das Spiel)
	# 785.21 (WorldScreen.kt 139): ohne Fenster öffnet sie in der Welt das Menü (oeffne_menue prüft Gespräch, Rast, Kampf, Pause)
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and not Zurueck.taste(get_tree()) and held and karte: oeffne_menue()
	# Build 145 (Tests mit spiel.tscn brachen beim Beenden ab, „corrupted size vs. prev_size“): die statische Uhr der Leute hielt eine
	# Funktion auf dieses Spiel, Godot raeumt statische Variablen erst nach den Knoten ab; beim Verlassen des Baums loesen
	if what == NOTIFICATION_EXIT_TREE: Leute.uhr = Callable(); Leute.daheim = Callable(); Leute.tag = Callable()

func _nacht(k: float) -> void:
	# 348.13b: Tusche nach Laterne, Fenster, Fackel; 1630: in der Höhle auch am Tag nach Fackeln und Feuer (vorher nach der fehlenden Sonne)
	kamera.nacht = Licht.dunkel_am_ort(String(karte.daten.get("art", "")) if karte else "", k)
	if gebiet: gebiet.nacht(k)
	# 492/505: DorfEffekte.nacht zuendet abends die Fackeln (Licht und Flamme sichtbar), auch auf nie gesehenen Kacheln; der Nebel
	# schaltet sie dort gleich wieder aus (dinge_zeigen, Chef 03.11., 16:12: nichts scheint durch)
	if nebel and nebel.an: nebel.dinge_zeigen()
	if held: held.nacht(k)
	if leute:
		for l in leute.get_children(): l.nacht(k)

func _knopf(was: String) -> void:
	match was:
		"nacht":
			licht.umschalten()
			zustand.minuten = 23 * 60 if licht.ziel > 0.5 else 12 * 60   # 390: die Leute folgen der Uhr (Tag mittags, Nacht 23 Uhr)
		"nah": kamera.nah_fern()
		"links": kamera.drehe(-45.0)
		"rechts": kamera.drehe(45.0)
		"tiere": tiere_an_aus()
		"sprache": sprache_wechseln()

# 390: Sprache umschalten; Ortsname und Schild am Knopf gleich neu, Gesagtes ab der naechsten Zeile
func sprache_wechseln() -> void:
	Sprache.wechsle()
	ui.sprache_neu()
	ui.ort.text = karte.name()
	_steht_auf(held.kachel)

# 348.6: Tiere zum Anschauen (Chef 16:52), nur im Test-APK; gehen wie die Leute, der Held geht nicht durch sie
func tiere_an_aus() -> void:
	var da := leute.get_children().filter(func(l): return String(l.daten.get("datei", "")).begins_with("res://daten/tiere/"))
	if da.is_empty():
		for t in Leute.tiere(karte, held):
			leute.add_child(t)
			t.nacht(licht.nacht)
	else:
		for t in da: t.queue_free()
	held.leute = leute.get_children().filter(func(l): return not l.is_queued_for_deletion())
	Testmodus.tiere = da.is_empty()   # 991: Zustand am Zeichen im Testmenue

# ---------------------------------------------------------------- Tippen, Ausgaenge, Schilder
const NACHBARN := [Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0)]

func _tippen(sp: Vector2) -> void:
	if held == null: return
	var alt := [ziel_stoss, ziel_person, held.weg.duplicate()]   # für einen Fehl-Tipp (_fehl_tipp)
	ziel_stoss = Vector2i(-1, -1)
	ziel_person = null
	# 390 (Ui.touchHint: "Tippe auf Personen …, um sie direkt anzusprechen"): hin, neben sie, und ansprechen
	var wer := person_bei(sp)
	if wer:
		if wer == person_nah(): sprich(wer)
		else:
			ziel_person = wer
			var n := naechster_nachbar(wer.kachel)
			held.geh_zu(karte.kachel_pos(n) if n.x >= 0 else wer.position)
		return
	var fackel := wandfackel_bei(sp)
	if not fackel.is_empty():   # sie hängt über dem Boden: der Tipp träfe sonst eine Kachel hinter der Wand
		ziel_stoss = Wandfackeln.kachel(fackel["wand"])
		held.geh_zu(karte.kachel_pos(Wandfackeln.kachel(fackel["vor"])))
		return
	if amboss_bei(sp):   # K1-075: steht hoch, der Tipp traefe sonst die Wand dahinter
		ziel_stoss = amboss_ort()
		var davor := _amboss_platz()
		if davor.x < 0 or not held.geh_zu(karte.kachel_pos(davor)): _fehl_tipp(sp, alt)
		return
	var p = kamera.boden(sp)
	if p == null: _fehl_tipp(sp, alt); return   # unter dem Tipp liegt kein Boden
	var b := karte.pos_kachel(p)
	if karte.begehbar(b):
		if not held.geh_zu(p): _fehl_tipp(sp, alt)   # kein Weg dorthin (WorldScreen route == null)
		return
	# Tuer, gesperrter Ausgang, Schild, Schlagbaum: davor stellen, dann Knopf oder Text
	if not (karte.tuer(b) or not karte.sperrt(b).is_empty() or zeichen_lesbar(b) or brett(b) or karte.zeichen(b) in ["z", "L"] or kiste(b) != {}):   # 492 Gitter
		_fehl_tipp(sp, alt)
		return
	var ziel := naechster_nachbar(b)
	if ziel.x < 0: _fehl_tipp(sp, alt); return
	ziel_stoss = b
	held.geh_zu(karte.kachel_pos(ziel))

## die sichtbare Wandfackel unter dem Tipp [sp]; {} ohne
func wandfackel_bei(sp: Vector2) -> Dictionary:
	for f: Dictionary in Wandfackeln.an(karte):
		var h := Wandfackeln.halter(gebiet, f)
		if h == null or not h.visible or not (nebel == null or nebel.zeigt(Wandfackeln.kachel(f["vor"]))): continue
		var p := Wandfackeln.flamme_ort(gebiet, f)
		if kamera.is_position_behind(p): continue
		var ab := kamera.unproject_position(p).distance_to(sp)
		var nah := float(Wandfackeln.daten()["tipp_dp"])
		if Wandfackeln.brennt(karte, f):     # an ihr geht er oft vorbei: nur der Tipp auf sie selbst, nicht auf den Boden daneben oder hinter ihrer Wand
			var vorn: Vector2i = Wandfackeln.kachel(f["vor"]) - Wandfackeln.kachel(f["wand"])
			if Vector2(vorn).dot(Vector2(kamera.global_basis.z.x, kamera.global_basis.z.z)) <= 0.0: continue
			ab = Geometry2D.get_closest_point_to_segment(sp, kamera.unproject_position(h.global_position), kamera.unproject_position(p)).distance_to(sp)
			nah = float(Wandfackeln.daten()["tipp_brennt_dp"])
		if ab <= nah * AktionsKnopf.DP: return f
	return {}

## Chef 28.12. (Daumen 454514324): der Held zündet die dunkle Wandfackel [f] an; sie brennt weiter und steht im Spielstand. Geht er vorher
## los, bleibt sie dunkel (wie beim Sammeln); fehlt die Bewegung, brennt sie sofort. [loeschen] (Chef 29.12., 16:17): die brennende
## geht mit derselben Bewegung aus und lässt sich wieder anzünden; was er im Dunkel schon gesehen hat, bleibt auf der Karte
func zuende_an(f: Dictionary, loeschen := false) -> void:
	var b: Dictionary = Wandfackeln.daten()["bewegung"]
	var wer := held
	var ort := Wandfackeln.flamme_ort(gebiet, f)
	if wer.zuendet() and wer.zuend_ort.is_equal_approx(ort): return   # noch einmal gedrückt: dieselbe Fackel zündet er schon an
	wer.haende_frei()   # isst oder trinkt er noch, liefe die Drehung erst danach
	while wer.wende != "":   # erst zu Ende drehen, sonst stünde er seitlich zur Fackel
		await get_tree().process_frame
		if not is_instance_valid(wer) or wer != held or held.geht() or im_kampf: return
	if held.sammelt(): return
	if held.zuende(ort, String(b["name"]), float(b["ueberblendung_s"]), float(b["hand_s"]), Wandfackeln.boden.bind(gebiet, f)) > 0.0:
		var bis := held.sammeln_bis
		await get_tree().create_timer(held.tritt_s + float(b["hand_s"])).timeout
		if not is_instance_valid(held) or held.sammeln_bis != bis or Wandfackeln.brennt(karte, f) != loeschen: return   # losgegangen oder etwas anderes begonnen
	if loeschen:
		zustand.flaggen.erase(Wandfackeln.merker(f))
		Wandfackeln.loesche(gebiet, f)
	else:
		zustand.setze(Wandfackeln.merker(f))
		Wandfackeln.entfache(gebiet, f, true)
	held.hand_zurueck()
	wandfackeln_sicht()
	_steht_auf(held.kachel)
	speichere()

## zündet er gerade eine Wandfackel an, isst oder trinkt [was] er erst, wenn er zurückgetreten ist; geht er los, gar nicht mehr sichtbar
func _nach_dem_zuenden(was: Callable) -> void:
	var wer := held
	if wer.zuendet():
		while is_instance_valid(wer) and wer.zuendet(): await get_tree().process_frame
		if not is_instance_valid(wer) or wer != held or wer.geht() or im_kampf: return
	was.call()

func wandfackeln_sicht() -> void:   # brennende lichten das Dunkel der Karte
	for f: Dictionary in Wandfackeln.an(karte):
		if Wandfackeln.brennt(karte, f): nebel.licht(Wandfackeln.merker(f), Wandfackeln.kachel(f["vor"]), Wandfackeln.daten()["sicht"])
		else: nebel.licht_aus(Wandfackeln.merker(f))

## Fehl-Tipp (Bello 25.12., Fund Gemini): das Kreuz zeigen; am laufenden Gang ändert sich nichts. [alt] = Ziel an Tür oder Schild,
## angetippte Person und Weg von vor dem Tipp: der Held läuft weiter zum alten Ziel und löst dort aus wie ohne den Fehl-Tipp.
func _fehl_tipp(sp: Vector2, alt: Array) -> void:
	ziel_stoss = alt[0]
	ziel_person = alt[1]
	held.weg.assign(alt[2])
	kein_weg.zeige(sp)

func naechster_nachbar(b: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_n := 1 << 30
	for d in NACHBARN:
		var n: Vector2i = b + d
		var tresen := karte.zeichen(n) == "K"
		if tresen: n += d   # 416.7 (Navigation.route): wer hinter dem Tresen steht, wird von davor angesprochen, nicht von hinten
		if not karte.begehbar(n): continue
		var w := karte.weg_eck(held.kachel, n)
		if w.is_empty() and n != held.kachel: continue
		var wn := w.size() - (1000 if tresen else 0)
		if wn < best_n: best_n = wn; best = n
	return best

func zeichen_lesbar(t: Vector2i) -> bool:
	return karte.zeichen(t) == "S" and schild(t) != ""

func gitter_zu(t: Vector2i) -> bool: return karte.zeichen(t) == "L" and not karte.flaggen.has("gate_open")   # 492 Tile.GATE

func brett(t: Vector2i) -> bool: return karte.zeichen(t) == "!"   # 399.1 Tile.NOTICE (Navigation: READ)

func schild(t: Vector2i) -> String:
	for s in karte.daten["schilder"]:
		if int(s["x"]) == t.x and int(s["y"]) == t.y: return Sprache.t(s["text"])
	return ""

func _steht_auf(t: Vector2i) -> void:
	ui.biete_an.callv(angebot(t))

# 390: der Held tritt auf eine Kachel (Trigger der Karte)
func _betritt(t: Vector2i) -> void:
	zustand.schritte += 1   # 399.1: GameState.steps, je betretene Kachel (System „Schritte“)
	_steht_auf(t)
	# 1142 (Chef 13.11., 14:44: nach dem Sieg über Grak „etwas Text … dann kam nochmal der Kampf“): nach dem Kampf setzt
	# kampf_im_wald den Helden zurück auf seine Kachel (held.setze → steht_auf), bevor _szenenkampf grak_defeated setzt; stand er
	# auf dem Auslöser vor Graks Halle, hängte sich ein zweites grak_talk an die laufende Szene. Kein Auslöser im Kampf oder in
	# einer laufenden Szene
	if Geschichte.ausloeser_frei(ui.spricht(), im_kampf, szene.is_empty()): spiele(Geschichte.ausloeser(karte.id, t, zustand))
	# Mainz 23.12. (Chef 10.12.: „nicht einfach durch Rüberrennen Sachen eingesammelt … ein aktiver Akt“): kein Pflücken mehr beim
	# Betreten, nur mit dem Knopf (angebot GATHER, sammle)
	if herde and not im_kampf and not ui.spricht(): herde.betreten(t)   # 490 respawnRoamers, Ueberfall im hohen Gras

# was der Held von t aus mit dem Knopf tun kann: Ausgang unter ihm, Tuer daneben (zuerst die vor ihm), Schild daneben
func vor_ihm(t: Vector2i) -> Vector2i:
	if not karte.ausgang(t).is_empty(): return t
	var vorn := Vector2i(roundi(sin(held.rotation.y)), roundi(cos(held.rotation.y)))
	for d in [vorn] + NACHBARN:
		if karte.tuer(t + d) or zeichen_lesbar(t + d) or brett(t + d) or rast_kachel(t + d) != "" or kiste(t + d) != {} or ansehbar(t + d) or fund(t + d) or gitter_zu(t + d) or flickt_an(t + d) or kraut_da(t + d) or not Wandfackeln.dunkel(karte, t + d, t).is_empty() or d == vorn and not Wandfackeln.bei(karte, t + d, t).is_empty(): return t + d
	for d in NACHBARN:     # eine brennende Wandfackel neben ihm zuletzt: Löschen verdeckt weder Truhe noch Tür
		if not Wandfackeln.bei(karte, t + d, t).is_empty(): return t + d
	return Vector2i(-1, -1)

# wie Navigation.actionAt: Ausgang und Tuer (auch verschlossen) ENTER, Schild READ; dazu actionPlace: wohin, wenn offen
func angebot(t: Vector2i) -> Array:
	# 390 (actionTarget): Ausgang unter dem Helden zuerst; dann Person im Faecher vor Ding, Ding vor Person ausserhalb
	if karte.ausgang(t).is_empty() and monster_vorn() != null: return ["FIGHT", ""]   # 541 Navigation.actionAt: roamerAt
	var pv := person_vorn() if karte.ausgang(t).is_empty() else [null, false]
	if pv[0] and pv[1]: return ["TALK", ""]
	var z := vor_ihm(t)
	# Mainz 23.12.: ein Kraut unter dem Helden sammelt der Knopf, wenn vor ihm nichts ist (vor einer Person ausserhalb des Faechers)
	if z.x < 0: return ["GATHER", ""] if kraut_da(t) else (["TALK", ""] if pv[0] else ["", ""])
	if zeichen_lesbar(z) or brett(z): return ["READ", ""]
	if kiste(z) != {}: return ["OPEN", ""]   # 490 Tile.CHEST (Navigation: OPEN)
	if fund(z): return ["LOOK", ""]   # 542 Jobs.findAt: Jorins Fetzen am Steinkreis
	if flickt_an(z): return ["MEND", ""]   # K1-133 (Chef 01.01., 337.2: „Keine Aktionstaste zum Schmieden / Flicken“)
	if kraut_da(z): return ["GATHER", ""]   # Mainz 23.12.: Heilkraut vor ihm (Zeichen Korb, aktionsknopf.gd)
	var wf := Wandfackeln.bei(karte, z, t)
	if not wf.is_empty(): return ["DOUSE" if Wandfackeln.brennt(karte, wf) else "LIGHT", ""]   # Chef 28.12.: dunkle Wandfackel anzünden; 29.12.: brennende löschen
	if gitter_zu(z): return ["UNLOCK", ""]   # 492 Tile.GATE (Navigation: UNLOCK), bis gate_open
	var rk := rast_kachel(z)
	if rk != "": return ["REST" if rk in ["feuer", "zimmer"] else "LOOK", ""]
	if ansehbar(z): return ["UNLOCK" if karte.zeichen(z) == "L" else "LOOK", ""]   # 541 Navigation.actionAt
	var a := karte.ausgang(z)
	if bool(a["verschlossen"]): return ["ENTER", ""] if a.has("klopfen") else ["", ""]
	return ["ENTER", Sprache.t(Karte.namen.get(String(a["ziel"]["karte"]), ""))]

func _aktion() -> void:
	var m := monster_vorn() if karte.ausgang(held.kachel).is_empty() else null
	if m != null:   # 541 Game.interact: roamerAt -> engage
		herde.greife_an(m)
		return
	var pv := person_vorn() if karte.ausgang(held.kachel).is_empty() else [null, false]
	var z := vor_ihm(held.kachel)
	var unter := z.x < 0 and kraut_da(held.kachel)   # Mainz 23.12.: Kraut unter dem Helden (wie angebot)
	if pv[0] and (pv[1] or (z.x < 0 and not unter)):
		sprich(pv[0])
		return
	if unter:
		sammle(held.kachel)
		return
	if z.x < 0: return
	if z != held.kachel: held.drehe_zu(atan2(float(z.x - held.kachel.x), float(z.y - held.kachel.y)))   # 2199: mit Schritten
	if zeichen_lesbar(z):
		ui.sage([{"text": schild(z)}])
		return
	if brett(z):
		oeffne_brett()
		return
	if fund(z):
		spiele(Auftraege.fund_bei(zustand, karte.id, karte.zeichen(z)))
		return
	if flickt_an(z):
		oeffne_reparatur("", true)
		return
	if kraut_da(z):
		sammle(z)
		return
	if kiste(z) != {}:
		oeffne_kiste(kiste(z))
		return
	var wf := Wandfackeln.bei(karte, z, held.kachel)
	if not wf.is_empty():
		zuende_an(wf, Wandfackeln.brennt(karte, wf))
		return
	if ansehbar(z):   # 541 Game.interact: Schlagbaum, Gitter, Brunnen, Regal, Altar …
		match karte.zeichen(z):
			"z", "L": _stoesst(z)   # Game.barrier, Game.gate: dasselbe wie beim Anstossen
			"m": ui.sage(zeilen(variiere([{"text": Geschichte.ansehen("m", z, zustand, false, licht.innen)}])))   # 4.3: drei Saetze je Stand
			_: ui.sage([{"text": Sprache.t(Geschichte.ansehen(karte.zeichen(z), z, zustand, licht.nacht > 0.5, licht.innen))}])
		return
	match rast_kachel(z):
		"feuer", "zimmer": oeffne_rast(rast_kachel(z)); return
		"hoehle": ui.sage(zeilen(variiere([{"text": Rast.FEUER_HOEHLE}]))); return
		"bett": ui.sage(zeilen(variiere([{"text": Rast.FREMDES_BETT}]))); return
	var a := karte.ausgang(z)
	if bool(a["verschlossen"]):
		var nachts := licht.ist_nacht()   # 539 Game.isNight
		if a.has("klopfen"):
			# 611 (Chef 07.11., 268.8: „Klopfen sollte deutlicher sein“): man hoert es klopfen wie alt (Game.kt 1024: Sound.KNOCK, 215.1,
			# drei Aufnahmen knock_1–3); in Godot fehlte der Klang ganz
			klang("effekt", ["knock"])
			# 1086 (Chef 13.11., 10:23: „Pim ist ja noch zu sehen, also er kann nicht zu Hause sein“): gedankt wird erst, wenn Pim angekommen
			# ist; rennt er noch, ist er nicht da ([504.tuer.pim]), der Dank kommt beim naechsten Klopfen
			var pim_unterwegs := karte.id == "village" and z == Geschichte.PIMS_TUER and pim_rennt_heim()
			var dankt := karte.id == "village" and z == Geschichte.PIMS_TUER and Geschichte.pim_dankt(zustand) and not pim_unterwegs   # 842 [807.pim.dank], einmal
			var anders := {} if pim_unterwegs else Geschichte.klopfen(karte.id, z, zustand)   # 540: nach Kapitel 1 sagt 12/5 etwas anderes
			if dankt:
				zustand.setze(Geschichte.PIM_DANK)
				anders = {"de": String(anders["de"]).replace("{name}", zustand.name), "en": String(anders["en"]).replace("{name}", zustand.name)}
			var gesagt: Array = [{"text": anders}] if not anders.is_empty() else variiere(a["klopfen"]["nacht" if nachts else "tag"])   # 504.1 Varianten
			# 1086 [1085.pim.dank]: nach dem ersten Heimschicken fuer Gold dankt die Mutter einmal, ohne Ruf; nach [807.pim.dank], wenn beide anliegen
			if pim_unterwegs: pass
			elif not dankt and karte.id == "village" and z == Geschichte.PIMS_TUER and Geschichte.pim_gold_dankt(zustand):
				zustand.setze(Geschichte.PIM_GOLD_DANK)
				gesagt = Geschichte.PIM_GOLD_DANK_TEXT.map(func(t): return {"text": {"de": String(t["de"]).replace("{name}", zustand.name), "en": String(t["en"]).replace("{name}", zustand.name)}})
			elif not dankt and Geschichte.pim_tuer_daheim(karte.id, z, zustand):   # 1108 [1108.tuer.pim.daheim] statt [504.tuer.pim]
				var mk := "1108.tuer.pim.daheim"
				var i := Skript.wahl(zustand, mk, Geschichte.PIM_TUER_DAHEIM.size())
				zustand.varianten[mk] = [int((zustand.varianten.get(mk, [0, -1]) as Array)[0]) + 1, i]
				gesagt = [{"text": Geschichte.PIM_TUER_DAHEIM[i]}]
			ui.sage(zeilen(Geschichte.klopf_sprecher(karte.id, z, gesagt)))   # 629.1 mit dem Namen der Stimme
			zustand.setze("heard_%d_%d" % [z.x, z.y])   # 399.1 Karte: wer hier wohnt (MapPeople.heard)
		return
	if a.has("braucht") and not karte.flaggen.has(a["braucht"]):
		ui.sage(zeilen(a.get("abgewiesen", [])))
		return
	geh_hinaus(a)

## 1086: Pim ist heimgeschickt und rennt noch zu seiner Huette (leute.gd eilt)
func pim_rennt_heim() -> bool:
	if leute == null: return false
	for l in leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) == "pim" and l.eilt: return true
	return false

func _stoesst(t: Vector2i) -> void:
	if await _schiebt(t): return
	if karte.zeichen(t) == "z" and not karte.flaggen.has("barrier_open"):
		ui.sage(zeilen(variiere([{"text": Geschichte.schlagbaum(zustand)}])))   # 540: nach dem Auftrag „Sprich mit Wache Jorin“; 504.1 Varianten
		return
	if karte.zeichen(t) == "L" and not karte.flaggen.has("gate_open"):   # 390: Game.gate
		spiele(Geschichte.gitter(zustand))
		return
	var a := karte.sperrt(t)
	if a.is_empty(): return
	if bool(a["umkehren"]):   # 540 Story.southEdge: nach dem Stand der Geschichte, gemerkt im Spielstand
		ui.sage([{"text": Sprache.t(Geschichte.suedrand(zustand)["text"])}])
	else:
		ui.sage(zeilen(a.get("abgewiesen", [])))

# 348.6 Ausweichen wie alt (Game.nudge, makeWay; 92): wer vor dem Helden steht und weicht (Leute.weicht), tritt zur Seite. Mit dem
# Steuerkreuz erst, wenn der Held weiter drueckt (alt zwei Stoesse, PUSH_BUMPS 2); auf einem getippten Weg gleich
func _schiebt(t: Vector2i) -> bool:
	var wer: Leute = null
	for l in leute.get_children():
		if l is Leute and l.weicht() and (l.kachel == t or l.ziel == t): wer = l
	if wer == null: return false
	if held.richtung.length() > 0.15:
		# Test 133.7: weiter gedrueckt heisst weiter gegen ihn; abbrechen nur, wenn losgelassen, abgewandt oder vorbei
		# Test 139.7: „gegen ihn“ heisst ungefaehr zu ihm hin (die Kamera blickt schraeg, der Joystick zeigt selten genau entlang
		# der Kacheln, der Held gleitet an ihm entlang); vorher musste der Joystick genau auf seine Kachel zeigen, so wich fast nie jemand
		await (Engine.get_main_loop() as SceneTree).create_timer(0.5).timeout
		if not is_instance_valid(wer) or not drueckt_gegen(wer): return true
	var zu := wo_ist(wer) - Vector2(held.position.x, held.position.z)
	if zu.length() < 0.05: zu = Vector2(held.richtung.x, held.richtung.z)
	var d := Vector2i(int(signf(zu.x)), 0) if absf(zu.x) >= absf(zu.y) else Vector2i(0, int(signf(zu.y)))
	if d == Vector2i.ZERO: return true
	wer.weiche(d)
	return true

# der Held drueckt noch gegen [wer]: Joystick oder Kreuz gehalten, ungefaehr zu ihm hin (bis 60 Grad daneben), und noch an ihm dran
func drueckt_gegen(wer: Leute) -> bool:
	var r := Vector2(held.richtung.x, held.richtung.z)
	var zu := wo_ist(wer) - Vector2(held.position.x, held.position.z)
	if r.length() <= 0.15 or zu.length() > wer.leib + Held.RAND + 0.5: return false
	return zu.length() < 0.05 or r.normalized().dot(zu.normalized()) > 0.5

func wo_ist(l: Leute) -> Vector2:   # ausserhalb des Baums (Proben) die Mitte ihrer Kachel
	var p := l.position if l.is_inside_tree() else held.karte.kachel_pos(l.kachel)
	return Vector2(p.x, p.z)

# 504.1 (Chef 03.11., 07:52, STORY-VARIANTEN-K1-WALD.md „Türen, Schlagbaum, Rast“): Texte, die nicht aus geschichte.gd kommen
# (Klopfen an Türen aus Story.kt, Schlagbaum aus Game.kt, Rast, Erwachen), erkennt man an Wortlaut 1; je Marke wie Skript.variante.
# Gesagtes („…“) bleibt in Anführungszeichen, Erzähltes ohne
const TEXT_MARKE := {
	"„Wer ist da? … Ich mach nicht auf. Für niemanden.“": "504.tuer.edrik",
	"„Du hast die Goblins vertrieben? … Morgen vielleicht. Heute nicht.“": "504.tuer.edrik.ende",
	"„Geh weiter. Ich hab in meinem Leben genug an fremde Türen klopfen hören.“": "504.tuer.kael",
	"Hier wohnt Gwenna. Seit ihr Mann nicht zurückkam, bleibt die Tür verschlossen.": "504.tuer.gwenna",
	"„Nicht nachts. Nicht mehr.“": "504.tuer.gwenna.nacht",
	"Borins Schmiede. Ausgebrannt, die Tür verkohlt.": "504.tuer.schmiede",
	"Die Tür ist verkohlt. Dahinter ist es still und kalt.": "504.tuer.schmiede.nacht",
	"„Pim ist nicht da. Wenn du ihn am Schlagbaum siehst, schick ihn heim.“": "504.tuer.pim",
	"„Pim schläft. Und du solltest um diese Zeit auch nicht draußen sein.“": "504.tuer.pim.nacht",
	"Der Schlagbaum ist unten. Ohne Erlaubnis des Ältesten kommst du hier nicht durch.": "504.schlagbaum",
	"Der Schlagbaum ist unten. Sprich mit Wache Jorin, damit er ihn öffnet.": "504.schlagbaum.quest",
	"Das Feuer der Goblins. Es ist viel zu gefährlich, hier in der Höhle zu rasten.": "504.rast.hoehle",
	"Ein weiches Bett.": "504.rast.bett",
	"Ein Marktstand mit rotbackigen Äpfeln und frischem Gemüse.": "504.markt.obst",   # 4.3
	"Bunte Stoffe und Wollknäuel liegen auf dem Stand aus.": "504.markt.tuch",
	"Der Stand duftet nach Kräutern und getrockneten Pilzen.": "504.markt.kraeuter",
	"Du erwachst an einem sicheren Ort … Der Heimweg hat Stunden gedauert.": "504.erwachen",
}
func variiere(liste: Array) -> Array:
	if liste.size() != 1 or not (liste[0].get("text") is Dictionary): return liste
	var de := String(liste[0]["text"].get("de", ""))
	var marke := String(TEXT_MARKE.get(de, ""))
	if marke == "": return liste
	var alle: Array = [[[de, String(liste[0]["text"].get("en", ""))]]] + Array((Varianten.V.get(marke, {}) as Dictionary).get("v", []))
	var i := Skript.wahl(zustand, marke, alle.size())
	var vv: Array = zustand.varianten.get(marke, [0, -1])
	zustand.varianten[marke] = [int(vv[0]) + 1, i]
	var r: Array = []
	for b in alle[i]:
		var d := String(b[0]); var e := String(b[1])
		if i > 0 and de.begins_with("„"): d = "„" + d + "“"; e = "“" + e + "”"
		var z := {"text": {"de": d, "en": e}}
		if liste[0].has("wer"): z["wer"] = liste[0]["wer"]
		r.append(z)
	return r

func zeilen(liste: Array) -> Array:
	var r: Array = []
	for z in liste:
		var e := {"text": Sprache.t(z["text"])}
		if z.has("wer"): e["wer"] = Sprache.t(z["wer"])
		r.append(e)
	return r

# Ziel gebaut: hinein; sonst Name des Grundrisses zeigen und vor der Tuer wieder herauskommen
# 495 (Lauf 259, Zufallsspieler Saat 4: Held im Haus des Aeltesten auf (5, 21), ausserhalb des Grundrisses, 481 Spielminuten fest):
# zweimal der Knopf an der Tuer waehrend der Blende, beide gingen hinaus; der zweite fand die Karte schon gewechselt (id == karte.id)
# und setzte den Helden auf das Feld vor der Dorftuer, nun im Grundriss. Ein Weg hinaus zur Zeit, jeder weitere wartet nicht, er entfaellt
var geht_hinaus := false
func geh_hinaus(a: Dictionary) -> void:
	if geht_hinaus: return
	geht_hinaus = true
	await _geh_hinaus(a)
	geht_hinaus = false

func _geh_hinaus(a: Dictionary) -> void:
	var z: Dictionary = a["ziel"]
	var id := String(z["karte"])
	ui.biete_an("")
	klang("effekt", ["door"])   # 399.3 (Jerry): Game.kt DOOR
	await abblenden(1.0)
	if FileAccess.file_exists("res://daten/" + Gebiet.datei(id) + ".bin") and id != karte.id:
		var von := karte.id
		var erster := not zustand.has("besucht:" + id)
		# Chef 26.12. („Ja, dann Haustüren nicht.“): zu Fuß in ein anderes Gebiet steht das Ladebild des Ziels, passend zur
		# Ankunftsstelle und Tageszeit (Ladebild.vorlade), während der Ort aufgebaut wird. Chef 29.12., 15:11 („nicht erst einen
		# schwarzen Bildschirm anglotze“): auch durch die Haustür hinaus ins Dorf; hinein in die Räume bleibt es kurz schwarz
		var bild := ""
		if Ladebild.beim_wechsel(von, id): bild = await ladeblende_vor(id, Vector2i(int(z["x"]), int(z["y"])))
		var duckt := held.schleicht
		betrete(id, Vector2i(int(z["x"]), int(z["y"])), String(z["blick"]))
		if duckt and herde != null: schleichen_an()   # Chef 28.12., 18:43: ein Ortswechsel unterbricht das Schleichen nicht
		await ortsworte(von, erster, lange(), bild)
		return
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	var name := Sprache.t(alle["karten"][id]["name"]) if alle["karten"].has(id) else id
	var zurueck := vor_tuer(alle, id, a)
	# 399.1: Wald noch nicht gebaut, dort wartet der Kampf. Test 130 (Chef 14:31, „Grundriss folgt“ statt Kampf): FileAccess.file_exists
	# auf ein .gd ist im APK falsch (Skripte liegen dort uebersetzt), ResourceLoader.exists findet sie
	if id in WALD and ResourceLoader.exists("res://kampf/kampfort.gd"):
		await kampf_im_wald(zurueck)
		return
	held.setze(zurueck, "DOWN")
	kamera.springe()
	await abblenden(0.0)
	ui.sage([{"text": "%s: Grundriss folgt im Umzug (348)." % name}])

# das Feld vor dem Ausgang a dieser Karte nach id (wie der Rueckweg aus id)
func vor_tuer(alle: Dictionary, id: String, a: Dictionary) -> Vector2i:
	var zurueck := Vector2i(int(a["x"]), int(a["y"]) + 1)
	for r in alle["karten"].get(id, {}).get("ausgaenge", []):
		if String(r["ziel"]["karte"]) == karte.id: zurueck = Vector2i(int(r["ziel"]["x"]), int(r["ziel"]["y"]))
	return zurueck

# ---------------------------------------------------------------- Kampf (399.1, Chef 28.10., 12:34: im Dorf herumlaufen, in einen Kampf kommen)
# Der Weg in den Wald fuehrt in den Kampfort von Jerry (kampf/kampfort.gd, MARS) gegen ein Wolfsrudel, bis Wald und tiefer Wald als
# Gebietskarten stehen; danach zurueck vor den Ausgang, die Trefferpunkte bleiben. Verloren: wie Game.kt (154) vier Stunden vergehen,
# der Held erwacht ganz geheilt im Wiederkehrort (steht dieser Grundriss noch nicht, vor dessen Tuer im Dorf). Das Kampfblatt
# kommt aus BrsHeld (kampf/aufruf.gd, 399.2 Jerry; 870.4).
const WALD := ["forest", "deep_forest"]
const AufrufS = preload("res://kampf/aufruf.gd")
var kampf: Node
var leiste_uhr := 0.0
var kampf_mess: Label   # 211.14: Bildrate im Kampf (Testmodus „Bildrate“ oder --messen); eigene Ebene, die Steuerung ist dann verborgen

# 399.3 (Jerry): Musik und Klang ueber den Autoload Klang; ueber den Knoten statt den Namen, denn mit -s (skripte_pruefen,
# Lauf 135) gibt es den Autoload noch nicht und spiel.gd liesse sich nicht laden
# 1144 (Chef 13.11., 14:49: „Die Ketten fallen klirrend zu Boden. Da wäre vielleicht ein Geräusch nicht das Schlechteste … erst wenn der
# Dialog rum ist … geht sie heraus und hat … keine Ketten mehr an, weil sie die Arme bewegt. Das könnte man … cleverer timen“): zur
# Zeile der Ketten, kurz nach dem Schlüssel, der Klang (tools/klang/ketten.py) und Lyra frei (Haltung.befreie); dann spricht sie, geht erst
# nach dem Gespräch (LYRA_RESCUED am Ende der Szene)
const KETTEN_NACH := 0.45   # s: erst dreht sich der Schlüssel
func ereignis(was: String) -> void:
	if was != "ketten": return
	var ly: Leute = null
	for l in leute_liste():
		if String(l.daten.get("id", "")) == "lyra_cave": ly = l
	get_tree().create_timer(KETTEN_NACH).timeout.connect(func():
		klang("effekt", ["chains", 0.9])
		var sk := Gebiet.finde(ly, "Skeleton3D") if ly != null and is_instance_valid(ly) else null
		var h := sk.get_node_or_null("Haltung") if sk != null else null
		if h != null and h.has_method("befreie"): h.befreie())

func klang(was: String, mit := []) -> void:
	var k := get_node_or_null("/root/Klang")
	if k: k.callv(was, mit)

func tageszeit() -> String:   # Kampfort.tageszeit: tag, abend, nacht
	var m := zustand.minuten
	return "nacht" if m < 6 * 60 or m >= 21 * 60 else ("abend" if m >= 18 * 60 else "tag")

# gegner wie kampf/probe.gd FOES; [probe] (Test „MARS-Probekampf“, Skirmish.probe): Held und Soeldner [klasse, stufe] statt des eigenen
# Helden, danach bleibt er, wie er war (kein Lohn, keine TP, kein Tod)
## 532, 935: was der Held im Kampf trinken oder werfen kann (alt ItemKind POTION, BOMB; Battle.useItem), in dieser Folge in der
## Tasche des Kampforts
static var KAMPF_TASCHE: Array = Katalog.kampftasche_folge()   # 161 Schritt 1: Gegenstandskatalog „kampftasche“ (spark_potion: Chef 14.12., 18:05)

## 1034: [spielprobe] Probekampf aus dem Reiter Test mit dem Spielhelden: alles zählt wie im Spiel (ohne [probe]), dazu der Söldner
## der Wahl, Gegnerzug, Ausweichen und „Nochmal“; nach „Nochmal“ ist der Lohn gutgeschrieben und es kommt "AGAIN" zurück
## 1025 (Chef 12.11., 10:25–10:28, Build 278): ein Kampf zur Zeit. Der Weg in den Wald und der Probekampf aus dem Reiter „Test“ setzten
## `im_kampf` nie, darum zog die Herde weiter (`_process` → `herde.schritt`) und ihr Angriff begann mitten im laufenden Kampf einen
## zweiten: zwei Kampforte übereinander (schwarzes Bild, wenige Bilder/s), nach dem Ende blieb die Kampfoberfläche über der Karte, weil
## der zweite Kampf Welt und Umgebung erst wieder einschaltete, als der erste sie schon abgebaut hatte. Jetzt sperrt der laufende Kampf
## jeden weiteren Aufruf (Ergebnis „NONE“) und hält die Welt an; danach lassen die Monster den Helden kurz in Ruhe wie nach einem Kampf
## auf der Karte (herde.gd nach_kampf, alt Game.peaceUntil).
var kampf_laeuft := false

func kampf_im_wald(zurueck: Vector2i, gegner := "RUDEL", probe: Array = [], eroeffnung := "", nr := 0, spielprobe := false, begleiter := -1) -> String:
	if kampf_laeuft:
		push_warning("1025: ein Kampf läuft schon, %s beginnt nicht" % gegner)
		return "NONE"
	kampf_laeuft = true
	var kampf_vorher := im_kampf
	im_kampf = true
	var ergebnis: String = await _kampf_lauf(zurueck, gegner, probe, eroeffnung, nr, spielprobe, begleiter)
	kampf_laeuft = false
	im_kampf = kampf_vorher
	# Schonzeit wie nach einem Kampf auf der Karte, auch nach Probekampf und Waldkampf; sie deckt auch die wenigen Bilder, in denen
	# „Nochmal“ (Ergebnis AGAIN) denselben Probekampf wieder aufbaut
	if herde:
		herde.frieden_bis = herde.jetzt + 2500
		herde.schonzeit = 3
	return ergebnis

## K1-165: was der Held [f] im Kampf zuletzt in der Nebenhand hatte, trägt er auch in der Welt; das Alte liegt dafür im Beutel. Ein
## zweiter Aufruf ändert nichts mehr. Ist die Hauptwaffe zweihändig (er hatte im Kampf die einhändige gezogen), ist nach dem Kampf keine
## Hand frei: das Stück bleibt im Beutel
var nebenhand_gewechselt := false     # die Figur der Welt ist noch neu zu bauen (K1-167: auch ohne das letzte Wurfmesser)
func nebenhand_aus_kampf(f) -> void:
	var neu: Variant = f.nebenhand() if f != null else null
	var hw := held_werte()
	var alt: Variant = hw.ding("OFF_HAND")
	if neu == null or (alt != null and int(alt["uid"]) == int(neu["uid"])): return
	if hw.waffe() != null and bool(BrsHeld.grundform(String(hw.waffe()["base"]))["zweihaendig"]): return
	for i in zustand.beutel.size():
		if int(zustand.beutel[i]["uid"]) != int(neu["uid"]): continue
		var g: Dictionary = zustand.beutel[i]
		zustand.beutel.remove_at(i)
		if alt != null: zustand.beutel.append(alt)
		hw.ausruestung["OFF_HAND"] = g
		hw.begrenze()
		nebenhand_gewechselt = true
		return

## K1-165: im Probekampf mit Testheld liegt je Art ein schlichtes Stück in der Tasche, damit der Griff in die Nebenhand zu sehen ist
func probe_nebenhand() -> Array:
	var ids := ["torch", "shield", "round_shield", "holy_symbol"]
	return ids.map(func(id: String) -> Dictionary: return {"uid": -101 - ids.find(id), "base": id, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0})

func _kampf_lauf(zurueck: Vector2i, gegner := "RUDEL", probe: Array = [], eroeffnung := "", nr := 0, spielprobe := false, begleiter := -1) -> String:
	# 1020.2 B: Held, Söldner, Leben, Tasche und Tageszeit des Probekampfs nach der Wahl im Reiter Test (Testmodus.probe_aufbau)
	var pa: Dictionary = {} if probe.is_empty() else Testmodus.probe_aufbau(String(probe[0]), int(probe[1]), zustand.name)
	var hw: BrsHeld = held_werte() if probe.is_empty() else pa["held"]
	var soeldner = (Testmodus.probe_soeldner_fuer(hw) if spielprobe else null) if probe.is_empty() else pa["soeldner"]
	var probekampf := spielprobe or not probe.is_empty()
	var mars_s = load("res://regeln/mars.gd")
	mars_s.test_gegnerzug = Testmodus.probe_zug if probekampf else ""     # 1020.2 C: nur im Probekampf, nie im Spiel
	mars_s.test_ausweichen = Testmodus.probe_ausweichen if probekampf else false
	mars_s.test_kerbe = Testmodus.probe_kerben if probekampf else false     # 2188.4 (C): nur im Probekampf
	var erg := {"ende": "", "tp": {}, "lohn": {}, "rest": {}, "held": null}
	# 532 (Durchspielregel 488): die ganze Tasche in den Kampf; danach wird nur weggenommen, was verbraucht ist
	var tasche := {}
	for id in KAMPF_TASCHE:
		if zustand.anzahl(id) > 0: tasche[id] = zustand.anzahl(id)
	var aufruf := AufrufS.new()
	add_child(aufruf)
	aufruf.ende.connect(func(o, tp, lohn):
		erg["tp"] = tp; erg["lohn"] = lohn
		if aufruf.kampf and aufruf.kampf.mars:
			erg["rest"] = aufruf.kampf.mars.potions.duplicate()
			erg["held"] = aufruf.kampf.mars.find("hero")     # 532: ZP, Verbrauchtes, Zustände nach dem Kampf
			erg["rauch"] = aufruf.kampf.mars.smoke_thrown     # 494: Morwens Rauchbündel geworfen (Battle.smokeBundle nimmt es weg)
			if not probekampf: zustand.kampf_zaehlen(String(o), aufruf.kampf.mars.all)     # K1-156: für den Spielbericht, vor dem Lohn
		erg["ende"] = String(o))
	held.halt(); held.haende_frei(); held.richtung = Vector3.ZERO
	# die Welt ruht unsichtbar; Kamera und Umgebung des Kampforts gelten (sonst zeichnet unsere Kamera, unsere Umgebung zuerst)
	var umgebung: Array = find_children("*", "WorldEnvironment", true, false)
	var env_alt := umgebung.map(func(we): return we.environment)
	var belichtung_alt := umgebung.map(func(we): return we.camera_attributes)   # K1-132: die Höhle belichtet fünffach (licht.gd), der Kampfort nicht
	# 399.2a (Chef 14:19 „a“): Wolf mit 1–2 Jungwölfen wie im alten Spiel
	klang("verhuelle", [true])   # 402 (Jerry): unter der Blende vor dem Kampf schweigt alles; sie bringt den Klang des Kampfbeginns
	# 399.2 (Jerry 3b9fb3116): Ausruestung als Beute nach einem Sieg wie Battle.finishWin (Loot.drops, einmal je Kampf). 644a A: in der
	# Stufe des staerksten besiegten Gegners, hoechstens Heldenstufe + 1 (statt der Gebietsstufe, 543); 633: mit Boss Bossbeute und sein
	# Einzelstueck (Beute.kampfbeute). [m]: der MARS des Kampfs (kampfort.gd _done)
	var beute := func(m) -> Array:
		var w := KotlinZufall.new(randi())
		if probe.is_empty(): nebenhand_aus_kampf(m.find("hero"))   # K1-165: vor den Warnungen im Siegfenster (Abnutzung.sieg_zeilen liest werte)
		var besiegt: Array = m.all.filter(func(f): return f.side == "FOES" and f.monster != null and not f.called_in and not f.get("verjagt") and not f.get("vor_feuer")).map(func(f): return String(f.monster.get("id", "")))
		if besiegt.is_empty() or m.kein_lohn:     # 915: das Rudel floh vor dem Feuer, keiner erlegt: keine Beute
			return []
		var st: Dictionary = BrsHeld.daten()["seltenheiten"]
		return Beute.kampfbeute(hw, w, besiegt, zustand.neue_uid).map(func(g): return {"gear": g, "name": Beute.name(g), "rarity": Sprache.t(st[String(g["rarity"])]["name"])})
	var k0 := Time.get_ticks_msec()
	var lage := {"atemlos": zustand.atemlos, "satt": zustand.satt} if probe.is_empty() else {}   # 399.2 (Jerry): wie der Held kommt
	if Testmodus.ist_an(): lage["eroeffnung"] = Testmodus.eroeffnung   # 399.2 (Jerry): Eröffnung aus dem Reiter Test
	if eroeffnung != "": lage["eroeffnung"] = eroeffnung   # 490: Ueberfall, Held zuerst (Opening) vom Monster auf der Karte
	lage["blende"] = true   # 402 (Jerry): die Blende vor dem Kampf wie alt, auch im Probekampf
	lage["verjagen"] = true   # 841: mit einem Goblin-Späher „Kämpfen“ oder „Verjag den Späher“ zu Beginn (Kampfort.tor), auch im Probekampf
	if begleiter >= 0: lage["begleiter"] = begleiter   # so viele, wie auf der Karte mitliefen (Streuner.begleiter)
	if nr > 0: lage["nr"] = nr   # 494 (Prüfer 512b): im Kampf dasselbe Fell wie das Monster auf der Karte (Streuner.nr)
	if probe.is_empty(): lage["aussehen"] = zustand.aussehen   # 403 (Jerry): der Held im Kampf wie im Dorf (HeldFigur)
	# Chef 14.12., 10:28: der Leuchtfunke leuchtet auch im Kampf (figur.gd _funke_kampf); Chef 15.12., 09:43 (Build 329, Lage
	# „Kampfwölfe“): „wenn ich ihn vorher habe, sollte ich ihn im Kampf auch haben“, also auch im Probekampf mit Testheld
	lage["funke"] = zustand.funke
	lage["beutel"] = zustand.beutel if probe.is_empty() else probe_nebenhand()   # K1-165: Fackel, Schilde und Fokus für die Nebenhand (aufruf.gd)
	# 1211 (Chef 17.11., 23:56): Grad der Dunkelheit wie in der Welt, nicht die Uhrzeit; wählt der Probekampf die Tageszeit selbst,
	# gilt die des Kampforts (funke.json kampf_dunkel)
	if probe.is_empty() or String(pa.get("zeit", "")) == "": lage["funke_dunkel"] = 1.0 if held.in_hoehle else held.nacht_k
	if probe.is_empty(): lage["leiden"] = zustand.leiden.duplicate()   # 532 (Jerry): Zustände aus dem letzten Kampf (GameState.ailments)
	if probe.is_empty(): lage["betrunken"] = zustand.betrunken()   # 532 Metrausch wie alt (Battle.drunk): betrunken aus der Schenke in den Kampf
	if probe.is_empty(): lage["tasche"] = tasche   # 532: die ganze Tasche (aufruf.gd starte)
	else: lage["tasche"] = pa["tasche"]   # 1020.2 B: Tasche nach der Wahl im Reiter
	if probe.is_empty(): lage["rauch"] = zustand.anzahl(Geschichte.SMOKE_BUNDLE)   # 494 (Jerry, D4.1): Morwens Rauchbündel gegen Krogg
	if probe.is_empty(): lage.merge({"pfeile": zustand.koecher, "pfeil": zustand.pfeil})   # K1-120 (aufruf.gd kopiert)
	else: lage.merge({"pfeile": Pfeile.w()["probekampf"], "pfeil": ""})   # K1-138: mehrere Arten, damit der Wechsel zu sehen ist
	if probe.is_empty(): lage["flaggen"] = zustand.flaggen   # 836: Hinweise einmal je Spielstand (Kampfort.flaggen, nicht kopiert)
	if probe.is_empty(): lage["schwierigkeit"] = zustand.schwierigkeit_stufe()   # 39: Stufe des Helden, gilt für diesen Kampf (aufruf.gd)
	var ort := "hoehle" if String(karte.daten.get("art", "")) == "CAVE" else "wald"   # 492: Kampforte der Hoehle (507, Jerry)
	if probe.is_empty(): lage["brs"] = zustand.brs   # 478 (Jerry): der Held nach BRS, wenn der Kampf nach BRS rechnet (brs_kampf.gd)
	if probe.is_empty() and not zustand.fert.is_empty(): lage["brs_fert"] = zustand.fert["werte"]   # 471: was er seither geuebt hat
	# 870.5 (Jerry, lohn.gd): Lohn nach BRS aus dem Stand der Heldenstufe und dem Erfahrungstopf des Gebiets (werte.json „welt“ „gebiet“)
	if probe.is_empty(): lage["stand"] = zustand.stufe_brs()
	if probe.is_empty(): lage["gebiet"] = String(BrsHeld.welt().get("gebiet", {}).get(karte.id, ""))
	# 493 (Jerry): Kampfort im Wald nach dem, was um den Helden steht (wie alt BattleScene.spotFor); im Testmodus wählbar
	# 507 (Jerry): in der Höhle ebenso nach dem, was um den Helden steht (CaveScene.spotFor); „hoehle:<ort>“ im Testmodus auch vom Wald aus
	var test_ort := Testmodus.kampfort if Testmodus.ist_an() else ""
	if test_ort.begins_with("hoehle:"):
		ort = "hoehle"
		lage["platz"] = test_ort.trim_prefix("hoehle:")
	elif ort == "wald": lage["platz"] = test_ort if test_ort != "" else load("res://kampf/kampfort.gd").platz_fuer(karte, held.kachel)
	else:
		lage["platz"] = load("res://kampf/kampfort.gd").hoehlenplatz_fuer(karte, held.kachel)
		lage["licht"] = Hoehlenlicht.lage(karte, held.kachel)   # Chef 01.01., 19:25: im Kampf leuchtet nur, was hier leuchtet
	var zeit := tageszeit() if probe.is_empty() or String(pa["zeit"]) == "" else String(pa["zeit"])   # 1020.2 B: Tageszeit nach Wahl
	var grafik_satz := Grafik.ladepunkt(get_tree(), Sprache.aktiv() == "de")   # 698: der Kampfort ist ein Ladepunkt
	var gestartet: bool = aufruf.starte(gegner, hw, soeldner, ort, zeit, zustand.anzahl("potion") if probe.is_empty() else 2, -1, -1, int(probe_saat.call()) if probe_saat.is_valid() else -1, beute, lage)
	# 399.3 (Jerry): Kampfmusik wie alt (300 ms), nach der Blende. 4.6 (Erfurt, Chef 22.12.: „folgt der Empfehlung“): mit einem Boss
	# die Bossmusik (klang.gd kampfmusik); den MARS mit den Gegnern baut aufruf.starte ohne await, also im selben Bild wie bisher
	if gestartet and aufruf.kampf != null and aufruf.kampf.mars != null: aufruf.kampf.mars.eroeffnung_grund = eroeffnung_grund     # K1-158
	if gestartet and aufruf.kampf != null and aufruf.kampf.mars != null: klang("kampfmusik", [aufruf.kampf.mars])
	else: klang("spiele_szene", ["BATTLE"])
	# 1020.2 B: nach dem Probekampf „Nochmal“ mit derselben Wahl (Kampfort.again_fn, wie kampf/probe.gd) und „Zurück zum Testmenü“
	if gestartet and not probe.is_empty() and aufruf.kampf != null:
		aufruf.kampf.again_fn = func(): aufruf._fertig("AGAIN")
		aufruf.kampf.zurueck_text = ["Zurück zum Testmenü", "Back to test menu"]
		aufruf.kampf.ohne_folgen = true   # 1034 (Chef 12.11., 15:04): Siegfenster „ohne Folgen“, keine Geschichtsgegenstände als Beute
	# 1034: mit dem Spielhelden zählt der Ausgang wie im Spiel, „Nochmal“ schreibt ihn gut und startet neu (nach einer Niederlage nicht:
	# der Held erwacht wie im Spiel an einem sicheren Ort)
	if gestartet and spielprobe and aufruf.kampf != null:
		var kf = aufruf.kampf
		kf.again_fn = func():
			erg["nochmal"] = true
			aufruf._fertig(String(kf.mars.outcome))
		kf.again_nicht_nach_niederlage = true
		kf.zurueck_text = ["Zurück zum Testmenü", "Back to test menu"]
	if probe.is_empty(): zustand.satt = false   # 399.1: Battle.wellFed endet mit dem Kampfbeginn (der Kampfort gibt +1, 399.2)
	# 471: welche Fertigkeiten der Held im Kampf benutzt, hoert Kampfuebung mit (wie der Kampfort); gutgeschrieben am Kampfende
	var uebung: Kampfuebung = null
	var gegner_stufe := 0   # 3.5
	Abnutzung.kampf_beginn(0, 1)   # 3.5: nichts vom vorigen Kampf
	if gestartet and probe.is_empty() and not zustand.fertigkeiten_stand().is_empty() and aufruf.kampf != null and aufruf.kampf.mars != null:
		uebung = Kampfuebung.new()
		uebung.erschlichen = angeschlichen
		var m_ref: WeakRef = weakref(aufruf.kampf.mars)
		var vorher: Callable = aufruf.kampf.mars.listener
		var daten := zustand.brs
		aufruf.kampf.mars.listener = func(e: Variant) -> void:
			var m_leb: Variant = m_ref.get_ref()
			if m_leb != null:
				uebung.hoere(e, m_leb, daten)
			if vorher.is_valid(): vorher.call(e)
	if gestartet:
		for we in umgebung: we.environment = null; we.camera_attributes = null
		licht.set_process(false)   # K1-132: die Uhr läuft im Kampf weiter; in der Dämmerung setzte licht.stelle sonst die Belichtung der Höhle wieder
		visible = false; ui.visible = false
		while aufruf.kampf != null and not aufruf.kampf.is_inside_tree() and erg["ende"] == "": await get_tree().process_frame
		kampf = aufruf.kampf
		Messung.kampf_ms = Time.get_ticks_msec() - k0
		# 3.5 Abnutzung: Stufe des staerksten Gegners (wie mars.gd easy_gap), nur gelesen
		if kampf and kampf.mars:
			for f in kampf.mars.all:
				if f != null and f.side == "FOES" and f.monster != null: gegner_stufe = maxi(gegner_stufe, int(load("res://regeln/brs_kampf.gd").gegner(f.monster).get("stufe", 1)))
		Abnutzung.kampf_beginn(gegner_stufe if probe.is_empty() else 0, zustand.stufe(), kampf.mars.find("hero") if kampf and kampf.mars else null)   # 3.5: fuer das Siegfenster (sieg_zeilen); Probekampf ohne
		# 1104 (Chef 13.11., 09:09, t281.11): in der Hoehle hat lage kein „platz“ (seit 492 nur im Wald); der Fehler brach kampf_im_wald
		# ab, nach jedem Hoehlenkampf blieb die Welt unsichtbar (schwarz). Name des Orts ersatzweise
		Messung.kampf_beginn("%s, %s" % [gegner, String(lage.get("platz", ort))])   # 211.14: Leistung je Kampf am Gerät
		if kampf and Bausteine806.naechster:   # 806: Testmenü „Kampf messen“, nur dieser Kampf
			Bausteine806.naechster = false
			kampf.add_child(Bausteine806.new(kampf))
		if kampf and kampf.cam: kampf.cam.make_current()
	while erg["ende"] == "": await get_tree().process_frame
	kampf = null
	if not OS.get_cmdline_user_args().size(): PipelineAblage.heile()   # Rostock 24.12.: im Kampf entstehen neue Pipelines
	if kampf_mess: kampf_mess.get_parent().visible = false
	for k in umgebung.size(): umgebung[k].environment = env_alt[k]; umgebung[k].camera_attributes = belichtung_alt[k]
	licht.set_process(true)
	licht.stelle(licht.ziel)   # K1-132: gleich das Licht zur Uhrzeit nach dem Kampf
	kamera.make_current()
	visible = true; ui.visible = true
	if grafik_satz != "": ui.kurz(grafik_satz)   # 698: gesenkt, gesagt zurück in der Welt
	var messer_weg := 0   # K1-167: nach Niederlage oder Flucht verlorene Wurfmesser
	if probe.is_empty():
		nebenhand_aus_kampf(erg["held"])   # K1-165: jeder Ausgang, vor Leben, Mana und Abnutzung
		# K1-167: vor der Abnutzung, sonst warnt sie vor einem Bündel, das weg ist
		if erg["held"] != null and String(erg["ende"]) in ["LOST", "FLED"]:
			messer_weg = int(erg["held"].geworfen[0]) + int(erg["held"].geworfen[1])
			if hw.wuerfe_abrechnen(erg["held"].geworfen): nebenhand_gewechselt = true
		if nebenhand_gewechselt:
			nebenhand_gewechselt = false
			held_figur_neu("")
			fackel_neu()
		for id in tasche:   # 532, 935: getrunken oder geworfen (fehlt ein Ding in der Tasche des Kampfs, ist nichts verbraucht)
			var rest := int((erg["rest"] as Dictionary).get(id, tasche[id]))
			if rest < int(tasche[id]): zustand.weg(id, int(tasche[id]) - rest)
		# Chef 14.12., 18:05: im Kampf getrunkener Leuchtfunke brennt danach in der Welt weiter (mars.gd _drink setzt hero „funke“)
		var funke_held = erg.get("held")
		if funke_held != null and funke_held.hero != null and bool(funke_held.hero.get("funke", false)): zustand.funke = true
	if probe.is_empty() and bool(erg.get("rauch", false)) and zustand.anzahl(Geschichte.SMOKE_BUNDLE) > 0: zustand.weg(Geschichte.SMOKE_BUNDLE, 1)   # 494: geworfen
	var pfeile_da := {}   # K1-120: verschossen, nach dem Sieg zum Teil aufgesammelt
	if probe.is_empty() and erg["held"] != null:
		var sieg := String(erg["ende"]) in ["WON", "ENEMY_FLED"]
		zustand.pfeile_abrechnen(erg["held"].verschossen, sieg)
		if sieg: pfeile_da = Pfeile.zurueck(erg["held"].verschossen)
		koecher_zeigen()
	var lohn: Dictionary = erg["lohn"]
	var ende := [String(erg["ende"])]
	if ende[0] == "AGAIN": return ende[0]   # 1020.2 B: die Blende bleibt schwarz, test_tat startet denselben Probekampf neu
	var nochmal: bool = bool(erg.get("nochmal", false)) and ende[0] != "LOST"   # 1034: Spielheld, „Nochmal“
	if not nochmal: klang("nach_kampf", [ende[0] == "WON", karte])   # 399.3 (Jerry): Sieg mit sieg_, sonst Ortsmusik nach 10 s
	if ende[0] == "NONE" or not probe.is_empty():
		held.setze(zurueck, "DOWN"); kamera.springe(); await abblenden(0.0)
		return ende[0]
	var tp_nach := int(erg["tp"].get("hero", hw.leben))
	# 532 (Jerry, Abgleich 512; alt Battle.kt 487–489, Game.keepAilments): Mana verbraucht, Zustände bleiben; 870.4: kürzer je Zähigkeit
	var hf = erg["held"]
	if hf != null:
		hw.mana = clampi(int(hf.sp), 0, hw.max_mana())
		if ende[0] in ["WON", "ENEMY_FLED"]:   # 1478 (1411 A): nach dem Sieg Mana + Wille / 2, aufgerundet, hoechstens voll
			hw.mana_nach_sieg()
	zustand.leiden = AufrufS.leiden_nach(hf, ende[0], maxi(0, hw.wert("zaehigkeit") - int(BrsHeld.welt().get("leiden_zaehigkeit_ab", 5))))
	# 3.5 (Chef 06.12.): am Kampfende nutzt alles Angelegte ab, jeder Ausgang; Warnungen als Zeilen nach dem Kampf
	var warn: Array = []
	if gegner_stufe > 0:
		for x in Abnutzung.nach_kampf(hw, gegner_stufe, zustand.stufe()): warn.append(Abnutzung.warnung(String(x[0]), x[1]))
	if ende[0] == "LOST":
		if messer_weg > 0: warn.push_front({"text": Laden.messer_weg(messer_weg)})
		Rast.vergeht(zustand, 4 * 60)   # Game.DEATH_HOURS
		hw.voll()   # 532: Hero.restoreFully (Leben, Mana)
		var wk: Dictionary = zustand.wiederkehr
		var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
		# Test 132 (Chef 16:09: „Bei Heilung bin ich nicht vor der Schenke, sondern vor dem Tempel“): wie Game.kt state.place =
		# state.respawn im Wiederkehrort selbst (Schenke neben dem Bett, Tempel nach der Heilung des Priesters), seit die Grundrisse stehen
		if String(wk["karte"]) == karte.id: held.setze(Vector2i(int(wk["x"]), int(wk["y"])), String(wk["blick"]))
		elif FileAccess.file_exists("res://daten/" + Gebiet.datei(String(wk["karte"])) + ".bin"):
			var von := karte.id
			var bild := await ladeblende_vor(String(wk["karte"]), Vector2i(int(wk["x"]), int(wk["y"])))   # 4.5: Erwachen an einem anderen Ort
			betrete(String(wk["karte"]), Vector2i(int(wk["x"]), int(wk["y"])), String(wk["blick"]))
			if lange(): kamera.springe(); await ortsworte(von, false, true, bild)
		else:
			var tuer := zurueck
			for a in alle["karten"][karte.id].get("ausgaenge", []):
				if String(a["ziel"]["karte"]) == String(wk["karte"]): tuer = vor_tuer(alle, String(wk["karte"]), a)
			held.setze(tuer, "DOWN")
		kamera.springe(); await abblenden(0.0)
		ui.sage(zeilen(erwache(gegner, bool(erg.get("rauch", false)), warn)))
		return ende[0]
	hw.leben = clampi(tp_nach, 1, hw.max_leben())
	if ende[0] in ["WON", "ENEMY_FLED"]: zustand.siege += 1   # 492 (Game.kt 1498): Flucht von Grak oder Krogg zaehlt als Sieg; 399.1: GameState.battlesWon (System „Siege“, Thessas Ware); zaehlte bisher nie
	var gestiegen := kampf_gutschreiben(lohn, uebung, ende[0])
	if nochmal: return "AGAIN"   # 1034: gutgeschrieben; die Blende bleibt schwarz, test_tat startet denselben Probekampf neu
	held.setze(zurueck, blick_nach)
	kamera.springe()
	await abblenden(0.0)
	if not pfeile_da.is_empty(): gestiegen = Laden.aufgesammelt(pfeile_da) + ("\n" + gestiegen if gestiegen != "" else "")   # K1-120
	if messer_weg > 0: gestiegen = Sprache.t(Laden.messer_weg(messer_weg)) + ("\n" + gestiegen if gestiegen != "" else "")   # K1-167
	if gestiegen != "": ui.kurz(gestiegen)   # 471: „Bogen ↑ 12“, wenn die Welt wieder zu sehen ist
	# 3.5: Warnungen zur Abnutzung; im Kampf einer Szene (Grimmzahn) vor deren naechster Zeile
	if not warn.is_empty() and not Abnutzung.gezeigt:   # 3.5: schon im Siegfenster gezeigt, dann kein Textkasten
		if szene.is_empty(): ui.sage(zeilen(warn))
		else:
			for i in range(warn.size() - 1, -1, -1): szene.push_front({"art": "sagen", "text": warn[i]["text"]})
	if grundwert_gestiegen: klang("effekt", ["level_up"])   # 644a F: ein Grundwert gestiegen, gemeldet wie ein Aufstieg
	return ende[0]

## Lohn [lohn] (lohn.gd, leer ohne Sieg) und Uebung [uebung] des Kampfs mit dem Ausgang [ende] gutschreiben; gibt die Notiz der
## gestiegenen Fertigkeiten zurueck (fertigkeiten_nach_kampf)
func kampf_gutschreiben(lohn: Dictionary, uebung: Kampfuebung, ende: String) -> String:
	grundwert_gestiegen = false   # 644a F (Homer 1026): ein Kampf ohne Uebung spielt den Aufstiegsklang des vorigen nicht noch einmal
	# Fund Homer (Bello 27.12.): der Lohn ist aus einer Kopie des Stands vor dem Kampf gerechnet (lohn.gd reward); als ganzer Stand
	# uebernommen, ueberschrieb er die Erfahrung aus Fertigkeitsaufstieg und Bewaehrungsprobe. Jetzt wie die Simulation
	# (tools/sim444/sim.py: Ueben im Kampf, dann gib_ep „kampf“, nach_sieg, erst danach stufe_auf): die Uebung zaehlt mit der Stufe
	# vor dem Kampf, die Erfahrung des Siegs kommt dazu, dann steigt die Stufe
	var vor: Dictionary = zustand.stufe_brs().duplicate(true)
	var gestiegen := fertigkeiten_nach_kampf(uebung, ende) if uebung != null else ""   # 471
	if not lohn.is_empty():
		zustand.gold += int(lohn.get("gold", 0))
		for d in lohn.get("items", []): zustand.dazu(String(d))   # Beute (Felle, Zaehne)
		for g in lohn.get("gear", []): zustand.ausruestung_dazu(g)   # 399.2 Ausruestung aus dem Kampflohn
		# 870.5 (Jerry, lohn.gd): Heldenstufe nach BRS; was der Sieg gab (Grenze, weiche Grenze und Topf hat Brs.gib_erfahrung dort
		# schon gerechnet), ist der Unterschied zwischen dem Stand des Lohns und dem vor dem Kampf; Stufe hoeher heilt ganz
		if lohn.get("stand") is Dictionary and not (lohn["stand"] as Dictionary).is_empty():
			var nach: Dictionary = lohn["stand"]
			var h := zustand.stufe_brs()
			h["toepfe"] = (nach.get("toepfe", {}) as Dictionary).duplicate(true)   # der Topf des Gebiets, einmal gemindert
			if int(h["stufe"]) < Brs.hoechste_stufe():
				h["ep"] = float(h["ep"]) + Brs.gesamt(nach) - Brs.gesamt(vor)
				Brs.aufsteigen(h)
		stufe_abgleichen()
	return gestiegen

## Erwachen nach der Niederlage gegen [gegner] ([mit_rauch]: Morwens Rauch war geworfen): die Zeilen dazu (mit [warn], 3.5) und die
## Folgen im Zustand; dann wird gespeichert (der Held steht schon am Wiederkehrort, der Kampf ist vorbei)
func erwache(gegner: String, mit_rauch: bool, warn: Array) -> Array:
	var erwachen := variiere([{"text": {"de": "Du erwachst an einem sicheren Ort … Der Heimweg hat Stunden gedauert.", "en": "You wake up somewhere safe… The way home took hours."}}])
	# 1160 (427.1, 427.2, 427.2a): gegen Krogg verloren: zweite Zeile mit dem Hinweis auf Morwens Rauch; mit Rauch: neues Bündel fällig
	if gegner == "KROGG" and not zustand.has(Geschichte.KROGG_DEFEATED):
		if mit_rauch: zustand.setze(Geschichte.SMOKE_DUE)
		var kn := Geschichte.krogg_niederlage(zustand, mit_rauch)
		var wi := Skript.wahl(zustand, String(kn[0]), (kn[1] as Array).size())
		var kv: Array = zustand.varianten.get(String(kn[0]), [0, -1])
		zustand.varianten[String(kn[0])] = [int(kv[0]) + 1, wi]
		erwachen.append({"text": {"de": String(kn[1][wi][0]), "en": String(kn[1][wi][1])}})
	erwachen.append_array(warn)   # 3.5
	speichere()   # Handbuch „speichert von selbst, wenn du … fällst“ (Bello 27.12.): am sicheren Ort, mit den Folgen der Niederlage
	return erwachen

# 471: Uebung aus dem Kampf gutschreiben (nur nach einem Sieg), Bewaehrungsprobe; die Erfahrung der Fertigkeiten geht in die Heldenstufe
# nach BRS (zustand.brs_stufe, Stufe wie der Held, bis 472 ihn fuehrt). Gibt die Notiz „Bogen ↑ 12“ zurueck oder leer.
# 644a F: ist dabei ein Grundwert durchs Ueben gestiegen (BrsHeld.uebungs_plus), steht er dahinter wie eine Fertigkeit
# („Gewandtheit ↑ 6“, Wert wie im Heldenreiter) und grundwert_gestiegen ist wahr (Klang wie ein Aufstieg)
var grundwert_gestiegen := false
func fertigkeiten_nach_kampf(u: Kampfuebung, ende: String) -> String:
	grundwert_gestiegen = false
	var s := zustand.fertigkeiten_stand()
	if s.is_empty(): return ""
	var vorher: Dictionary = (s.get("werte", {}) as Dictionary).duplicate()
	var ev := u.gutschreiben(ende, s, zustand.stufe_brs())
	zustand.spiegle()
	stufe_abgleichen()   # 870.4: die Erfahrung der Fertigkeiten kann die Heldenstufe heben
	var t := Kampfuebung.notiz(zustand.fert_ev + ev)     # samt Schleichen vor dem Kampf
	zustand.fert_ev.clear()
	var gw := grundwerte_notiz(vorher)
	grundwert_gestiegen = gw != ""
	return gw if t == "" else (t if gw == "" else t + "  ·  " + gw)

## 644a F: „Kraft ↑ 5“ je Grundwert, der seit [vorher] (Geuebtes vor dem Kampf) durchs Ueben gestiegen ist, sonst leer
func grundwerte_notiz(vorher: Dictionary) -> String:
	var hw := held_werte()
	return "  ·  ".join(hw.grundwerte_gestiegen(vorher).map(func(g): return "%s ↑ %d" % [Sprache.t(ErschaffungBrs.GRUNDWERT[String(g)]), hw.wert(String(g))]))

# ---------------------------------------------------------------- Schleichen (schleichen.gd)
var angeschlichen := false     # der Kampf, der gerade beginnt, war ein gelungenes Anschleichen (zaehlt fuer die Bewaehrungsprobe)
var eroeffnung_grund := ""     # K1-158: warum er so beginnt, für den ersten Satz im Bericht (herde.gd eroeffnung_grund)

## Chef 28.12., 22:40: „Ja, unbemerktes Herankommen zählt, Fehlschlag auch ein wenig“: Schleichen uebt sofort, gleich wie der Kampf
## ausgeht, gelungen mit „uebung“, bemerkt mit „uebung_bemerkt“ (werte.json schleichen). Jeder Gegner zaehlt einmal, bis er neu erscheint
func schleichen_geuebt(wer: Streuner, gelungen: bool) -> void:
	if wer == null or wer.geuebt: return
	wer.geuebt = true
	herde._merke(wer)
	var gs: int = Begleiter.gruppe(wer.art).reduce(func(a, f): return maxi(a, Kampfuebung.stufe_von(f)), 0)
	zustand.uebe(Schleichen.FERTIGKEIT, float(Schleichen.werte()["uebung" if gelungen else "uebung_bemerkt"]), gs)
	stufe_abgleichen()

func _schleichen_bemerkt(wer: Streuner) -> void: _schleichen_geuebt_jetzt(wer, false)

func _schleichen_geuebt_jetzt(wer: Streuner, gelungen: bool) -> void:
	schleichen_geuebt(wer, gelungen)
	var auf := zustand.fert_notiz()
	if auf != "": ui.kurz(auf)

## K1-160 (Chef 02.01., 18:00): Wer unbemerkt bis direkt neben einen Gegner schleicht, hat sofort geübt, auch ohne Kampf. Daneben heißt
## wie beim Angriff (monster_vorn) ein Nachbarfeld, auch das eines Begleiters; dazwischen ist nichts, was verdecken könnte. Er muss gehen:
## sich erst daneben zu ducken zählt nicht. Ebenso wenig zählt, wo ihn gerade keiner entdecken könnte (herde.gd _horche)
func _schleichen_daneben() -> void:
	if herde == null or not held.schleicht or not held.geht() or herde.aus or Herde.beachten_nicht or herde.jetzt < herde.frieden_bis \
			or not herde.sicher(held.kachel).is_empty(): return
	for d in NACHBARN:
		var s := herde.bei(held.kachel + d)
		if s == null or s.geuebt or s.heimweg or s.flieht or herde.jetzt < s.ruhig_bis or not herde.erschlichen(s): continue
		_schleichen_geuebt_jetzt(s, true)

## die Schleichtaste: um- oder mit einem Satz nicht einschalten
func schleichen_um() -> void:
	if held == null or herde == null: return
	if held.schleicht:
		schleichen_aus()
		return
	var nein := Schleichen.hindernis(held_werte(), zustand)
	if nein != "":
		ui.kurz(nein)
		return
	schleichen_an()
	_zeichen_hinweis()

## der Hinweis zu den Ausrufezeichen: gemerkt erst, wenn er lange genug stand; verdrängt ihn vorher eine andere Meldung oder ein Kampf,
## kommt er beim nächsten Schleichen wieder (Bello 29.12.)
func _zeichen_hinweis() -> void:
	var z := zustand
	if z.has(Schleichen.HINWEIS_FLAGGE): return
	var t := Sprache.t(Schleichen.HINWEIS)
	var anzeige: Dictionary = Brs.lade()["anzeige"]
	ui.kurz(t, int(anzeige["hinweis_zeichen_ms"]))
	await get_tree().create_timer(int(anzeige["meldung_lang_ms"]) / 1000.0).timeout
	if ui.zeigt_kurz(t) and not im_kampf: z.setze(Schleichen.HINWEIS_FLAGGE)

func schleichen_an() -> void:
	held.schleicht = true
	ui.schleicht(true)

func schleichen_aus() -> void:
	if held: held.schleicht = false
	ui.schleicht(false)

## jedes Bild: die Taste steht ueberall auf der Karte (Chef 28.12., 18:43: „Die muss immer da sein“), grau, wo kein Gegner umgeht. Handeln
## (pfluecken, oeffnen, lesen, ansehen, Tuer) beendet das Schleichen nicht; Rast, Laden, Kampf, schwere Ruestung und Last beenden es,
## das Gespraech mit einer Person in sprich und weiter
func _schleichen_takt() -> void:
	ui.schleichen_da(Schleichen.hat(held_werte()), herde != null)
	if held.schleicht and (herde == null or im_kampf or kampf_laeuft or rast_ort != "" or laden != null
			or Schleichen.hindernis(held_werte(), zustand) != ""): schleichen_aus()
	_schleichen_daneben()

# ---------------------------------------------------------------- 490 Kampf mit einem Monster der Karte (Game.engage, startBattle, endBattle)
# Die Welt ruht im Kampf; danach steht der Held, wo er stand, mit seinem Blick; das Monster ist nach dem Sieg fort (herde.gd)
func _kampf_auf_karte(monster: String, eroeffnung: String, wer: Streuner) -> void:
	if im_kampf or not Streuner.GRUPPE.has(monster): return
	im_kampf = true
	angeschlichen = herde != null and herde.erschlichen(wer)
	eroeffnung_grund = herde.eroeffnung_grund(wer, eroeffnung) if herde != null else ""     # vor schleichen_aus
	# bemerkt, aber er stiess an ihn, bevor die Jagd begann: auch das ist ein Fehlschlag
	if angeschlichen or (wer != null and held.schleicht and not wer.jagt and not Schleichen.wachsam(wer.art)): schleichen_geuebt(wer, angeschlichen)
	schleichen_aus()
	held.halt(); held.haende_frei(); held.richtung = Vector3.ZERO
	ziel_person = null; ziel_stoss = Vector2i(-1, -1)
	var hier := karte.id
	blick_nach = held.blick()
	var ende := await kampf_im_wald(held.kachel, String(Streuner.GRUPPE[monster]), [], eroeffnung, wer.nr if wer != null else 0, false, wer.begleiter if wer != null else -1)
	blick_nach = "DOWN"
	angeschlichen = false
	eroeffnung_grund = ""
	var auf := zustand.fert_notiz()     # „Schleichen ↑ 11“, wenn sie nicht schon in der Notiz des Siegs stand
	if auf != "": ui.kurz(auf)
	if herde and karte.id == hier: herde.nach_kampf(wer, ende)
	im_kampf = false

var blick_nach := "DOWN"   # 490: Blick nach dem Kampf (Monster der Karte: wie vorher)

# 491 Kampf aus der Geschichte (Grimmzahn: fight("dire_wolf", GRIMFANG_DEFEATED)): Gruppe wie die Monster der Karte (Streuner.GRUPPE,
# Grimmzahn mit seiner Leibwache), danach steht der Held, wo er stand; gewonnen: Flagge, wer besiegt ist, verschwindet, die Szene
# geht weiter (Grimmzahn bricht zusammen …); verloren oder geflohen: die Szene endet (Game.endBattle)
func _szenenkampf(monster: String, flagge: String) -> void:
	im_kampf = true
	held.halt(); held.haende_frei(); held.richtung = Vector3.ZERO
	blick_nach = held.blick()
	var gegner: Leute = null
	for l in leute.get_children():
		if l is Leute and l.da and String(l.daten.get("aussehen", "")) == "monster:" + monster: gegner = l
	var ende := await kampf_im_wald(held.kachel, String(Streuner.GRUPPE[monster]))
	blick_nach = "DOWN"
	im_kampf = false
	if ende != "WON" and ende != "ENEMY_FLED":   # 492 Game.kt 1498: auch wenn der Gegner flieht, gilt der Sieg (winFlag)
		szene.clear()
		return
	if flagge != "":
		zustand.setze(flagge)
		flaggen_neu()
	sichtbar_neu()
	if ende == "WON" and is_instance_valid(gegner): wetter.blut(gegner.global_position, gegner.get_instance_id())   # K1-148: wie herde.gd nach_kampf
	weiter()

# ---------------------------------------------------------------- 490 Truhen (Tile.CHEST, Game.openChest): einmal je Truhe, Inhalt aus der Karte
func kiste(t: Vector2i) -> Dictionary:
	if karte.zeichen(t) != "C": return {}
	for k in karte.daten.get("kisten", []):
		if int(k["x"]) == t.x and int(k["y"]) == t.y: return k
	return {}

# 541 Navigation.actionAt LOOK/UNLOCK: Dinge, die man untersuchen kann, der Schlagbaum, solange er zu ist, das Gitter, solange zu
func ansehbar(t: Vector2i) -> bool:
	var z := karte.zeichen(t)
	if z == "z": return not karte.flaggen.has("barrier_open")
	if z == "L": return not karte.flaggen.has("gate_open")
	return not Geschichte.ansehen(z, t, zustand, false, licht.innen).is_empty()

# 541 Game.roamerAt vor dem Helden: auf der Kachel vor ihm, sonst auf einer Nachbarkachel (wie vor_ihm)
func monster_vorn() -> Streuner:
	if herde == null or held == null: return null
	var vorn := Vector2i(roundi(sin(held.rotation.y)), roundi(cos(held.rotation.y)))
	for d in [vorn] + NACHBARN:
		var s := herde.bei(held.kachel + d)
		if s != null: return s
	return null

# 542 Jobs.findAt: am Stein t liegt etwas fuer einen angenommenen Auftrag
func fund(t: Vector2i) -> bool:
	return not Auftraege.fund_bei(zustand, karte.id, karte.zeichen(t)).is_empty()
func oeffne_kiste(k: Dictionary) -> void:
	var id := "kiste:" + String(k["id"])   # GameState.openedChests
	if Auftraege.ring_in(zustand, String(k["id"])):   # 542 Jobs.ringIn: Gwennas Ring, auch in einer schon leeren Truhe
		zustand.setze(id)
		klang("effekt", ["chest"])
		if gebiet: gebiet.truhe_oeffnen(String(k["id"]), false)
		spiele([{"art": "sagen", "text": Auftraege.RING_FUND}, {"art": "geben", "ding": Auftraege.RING, "anzahl": 1}])
		return
	if zustand.has(id):
		ui.sage([{"text": Sprache.u("chestEmpty")}])
		return
	if String(k["id"]) == Geschichte.GRAK_TRUHE and not zustand.has(Geschichte.GRAK_DEFEATED):   # K1-151: wer an Grak vorbei ist und zugreift
		spiele(Geschichte.gespraech("grak", zustand))
		return
	var stufe := int(k.get("schloss", 0))
	if stufe > 0:
		var sk := Skript.new()
		sk.say_t({}, schloss_verschlossen(stufe))
		sk.knopf(schloss_text("knopf_knacken"), [{"art": "truhe_knacken", "kiste": k}])
		_knopf_aufbrechen(sk, stufe, k)
		# K1-151: Graks Schlüssel schließt immer, auch nach Lyras Ketten (dort verbraucht, geschichte.gd), sonst hinge die Truhe an der Reihenfolge
		if k.has("schluessel"): sk.knopf(Katalog.eintrag(String(k["schluessel"]))["name"], [{"art": "truhe_schluessel", "kiste": k}])
		spiele(sk.befehle)
		return
	var bef := _gib_kisteninhalt(k)
	if bef.is_empty(): ui.sage([{"text": Sprache.u("chestEmpty")}])
	spiele(bef)

func _gib_kisteninhalt(k: Dictionary, aufgebrochen := false) -> Array:
	var id := "kiste:" + String(k["id"])   # GameState.openedChests
	zustand.setze(id)
	# K1-157 (Chef 02.01., 17:21): Aufbrechen kracht, daten/klang/sfx/krach_1 bis krach_3 im Wechsel; solange sie fehlen, der alte Klang
	var kl := get_node_or_null("/root/Klang")
	var nr: int = kl.naechste_aufnahme("krach") if aufgebrochen and kl else -1
	klang("effekt", ["krach", 0.8, 1.0, nr] if nr >= 0 else ["chest"])
	if gebiet: gebiet.truhe_oeffnen(String(k["id"]), false)
	var bef: Array = []
	if String(k["id"]) == Geschichte.GRAK_TRUHE: bef.append({"art": "sagen", "text": Geschichte.GRAK_TRUHE_SATZ})
	if k.has("ding"):
		var ding := String(k["ding"])
		if ding == Geschichte.CLASS_WEAPON: ding = Geschichte.truhen_waffe(held_werte().fertigkeiten_jetzt())   # 632, 870.4: nach der stärksten Fertigkeit
		bef.append({"art": "geben", "ding": ding, "anzahl": int(k.get("anzahl", 1)), "truhe": true})
	if int(k.get("gold", 0)) > 0: bef.append({"art": "gold", "anzahl": int(k["gold"]), "truhe": true})
	return bef

# ---------------------------------------------------------------- K1-090 Verschlossene Truhen (ohne Fallen; Bratring + Kraft-Laerm)
static func knacken_werte() -> Dictionary: return BrsHeld.welt()["knacken"]

static func knacken_stufe_daten(stufe: int) -> Dictionary:
	return (knacken_werte()["stufen"] as Dictionary).get(str(stufe), (knacken_werte()["stufen"] as Dictionary)["1"])

static func knacken_ring_ms(hw: BrsHeld, stufe: int) -> float:
	var cfg := knacken_werte()
	var st := knacken_stufe_daten(stufe)
	var k: float = hw.fertigkeit(String(cfg["fertigkeit"]))
	var unter := float(cfg["schneller_unter"])   # Chef 01.01., 17:42: auf niedriger Fertigkeit laeuft der Ring schneller
	var anteil := clampf((unter - k) / (unter - float(cfg["schneller_bis"])), 0.0, 1.0)
	return float(st["ring_ms"]) + float(cfg["ring_je_knacken"]) * k - float(st["schneller_ms"]) * anteil

static func knacken_fenster_ms(hw: BrsHeld, stufe: int) -> float:
	var cfg := knacken_werte()
	var st := knacken_stufe_daten(stufe)
	var gew := maxi(0, hw.wert("gewandtheit") - int(cfg["gewandtheit_ab"]))
	return float(st["fenster_ms"]) + float(cfg["fenster_je_knacken"]) * hw.fertigkeit(String(cfg["fertigkeit"])) + float(cfg["fenster_je_gewandtheit"]) * gew

static func knackt_leicht(hw: BrsHeld, stufe: int) -> bool:
	var fert := String(knacken_werte()["fertigkeit"])
	return BrsFertigkeit.rang(hw.fertigkeit(fert)) > stufe - 1

## K1-157 (Chef 02.01., 17:20): mit Kraft geht ein Schloss erst ab diesem Wert auf
static func aufbrechen_ab(stufe: int) -> int: return int(knacken_stufe_daten(stufe)["kraft_ab"])

const AUFBRECHEN_AB := {"de": "Aufbrechen (ab\u00a0Kraft\u00a0%d)", "en": "Force (from Strength\u00a0%d)"}   # wie „ab Stufe %d tragbar“ (menue.gd); Abnahme offen

## wer zu schwach ist, sieht den Knopf grau mit der nötigen Kraft („aus“: _sperre_knoepfe, _knopf_gewaehlt)
func _knopf_aufbrechen(sk: Skript, stufe: int, k: Dictionary) -> void:
	var ab := aufbrechen_ab(stufe)
	if held_werte().wert("kraft") >= ab:
		sk.knopf(schloss_text("knopf_aufbrechen"), [{"art": "truhe_aufbrechen", "kiste": k}])
		return
	var text := {}
	for s: String in AUFBRECHEN_AB: text[s] = String(AUFBRECHEN_AB[s]) % ab
	sk.knopf(text, [])
	sk.befehle[-1]["aus"] = true

static func schloss_text(schluessel: String):
	Sprache.lade()
	return (Sprache.texte.get("schloss", {}) as Dictionary).get(schluessel, {})

static func schloss_verschlossen(stufe: int) -> Dictionary:
	var d: Dictionary = schloss_text("verschlossen")
	return d.get(str(stufe), d.get("1", {}))

static func _schloss_variante(sk: Skript, z: Zustand, schluessel: String) -> void:
	var liste: Array = schloss_text(schluessel)
	if liste.is_empty(): return
	var erste: Array = [[String(liste[0]["de"]), String(liste[0]["en"])]]
	var weitere: Array = []
	for i in range(1, liste.size()):
		weitere.append([[String(liste[i]["de"]), String(liste[i]["en"])]])
	sk.variante(z, "954a.1." + schluessel, {}, erste, weitere)

func truhe_knacken_ergebnis(k: Dictionary, gut: bool, leicht := false) -> Array:
	var cfg := knacken_werte()
	var stufe := int(k.get("schloss", 1))
	var st := knacken_stufe_daten(stufe)
	var sk := Skript.new()
	if not gut:
		zustand.weg(String(cfg["dietrich_id"]), 1)
		zustand.uebe(String(cfg["fertigkeit"]), float(st["uebung"]) * float(cfg["fehlversuch_uebung_faktor"]))
		_schloss_variante(sk, zustand, "gebrochen")
		return sk.befehle
	var menge := float(st["uebung"]) * (float(cfg["leicht_uebung_faktor"]) if leicht else 1.0)
	zustand.uebe(String(cfg["fertigkeit"]), menge)   # K1-154 (Chef 02.01., 16:16): Schloss und Fertigkeit zählen, nicht Gebiet und Heldenstufe
	if leicht: sk.say_t({}, schloss_text("leicht"))
	else: _schloss_variante(sk, zustand, "offen")
	var bef := sk.befehle
	bef.append_array(_gib_kisteninhalt(k))
	return bef

func truhe_aufbrechen_ergebnis(k: Dictionary) -> Array:
	var cfg := knacken_werte()
	var ort := Vector2i(int(k["x"]), int(k["y"]))
	if herde != null: herde.laerm(ort, int(cfg["kraft_laerm_felder"]))
	var sk := Skript.new()
	_schloss_variante(sk, zustand, "aufgebrochen")
	var bef := sk.befehle
	bef.append_array(_gib_kisteninhalt(k, true))
	return bef

func _knacke_truhe(k: Dictionary) -> void:
	if bratring != null: return
	var cfg := knacken_werte()
	var stufe := int(k.get("schloss", 1))
	var st := knacken_stufe_daten(stufe)
	var ringe := int(st["ringe"])
	var hw := held_werte()
	var ring_ms := knacken_ring_ms(hw, stufe)
	var fenster_ms := knacken_fenster_ms(hw, stufe)
	var ort := karte.kachel_pos(Vector2i(int(k["x"]), int(k["y"]))) + Vector3.UP * 0.6 if karte != null else Vector3.INF
	if held: held.halt(); held.richtung = Vector3.ZERO
	var ebene := CanvasLayer.new()
	ebene.layer = 39
	add_child(ebene)
	bratring = Bratring.new()
	ebene.add_child(bratring)
	var hud := ui.visible
	ui.visible = false
	var gut := true
	for r in ringe * 2:   # je Zuhaltung einmal hinein, einmal von innen nach außen (Chef 30.12., 23:18 und 23:23)
		var aussen := r % 2 == 1
		var ok := await bratring.lauf(ring_ms, fenster_ms, ort, aussen)
		if not ok:
			klang("effekt", ["ring_daneben", 0.7])
			gut = false
		await get_tree().create_timer(float(cfg["urteil_s" if aussen or not gut else "wechsel_s"])).timeout
		if not gut: break
	bratring.halt = false
	bratring.queue_redraw()
	ebene.queue_free()
	bratring = null
	ui.visible = hud
	var bef := truhe_knacken_ergebnis(k, gut, false)
	var auf := zustand.fert_notiz()
	spiele(bef)
	if auf != "": ui.kurz(auf)

# ---------------------------------------------------------------- 490 Heilkraeuter (Game.herbAt, pickHerbs): auf Blumenwiesen der Wildnis,
# auf der Haelfte der Blumenkacheln, je Tag andere; gepflueckt mit dem Knopf (Mainz 23.12., sammle), nicht mehr im Darueberlaufen;
# sie wachsen bei Sonnenaufgang (6:30) nach. K1-050: zusaetzlich ein Teil der leeren f-Kacheln (kraut_bis) als verborgene Kraeuter beim Spaehen.
const SONNENAUFGANG := 6 * 60 + 30   # Game.SUNRISE_MIN
static func spaehen_werte() -> Dictionary: return BrsHeld.welt()["spaehen"]

var spaehen_still_s := 0.0
var spaehen_wieder_s := 0.0
var spaehen_kachel := Vector2i(-1, -1)
var spaehen_ausgeloest := false
var spaehen_kopf_s := -1.0
var spaehen_kopf_basis := 0.0
var spaehen_lauerer_seen := {}         # Laufzeit-Set: Instanz-ID -> true (lebende Lauerer nie doppelt ueben)

func kraut_heute() -> int: return zustand.tag if zustand.minuten >= SONNENAUFGANG else zustand.tag - 1

static func _i32(x: int) -> int:   # wie Kotlin Int: auf 32 Bit mit Vorzeichen
	x = x & 0xFFFFFFFF
	return x - 0x100000000 if x >= 0x80000000 else x

static func _hash_text(t: String) -> int:   # String.hashCode
	var h := 0
	for i in t.length(): h = _i32(31 * h + t.unicode_at(i))
	return h

func _kraut_wert(t: Vector2i, tag: int) -> int:
	var h := _i32(_i32(_i32(_i32(_hash_text(karte.id) * 31) + _i32(t.x * 73856093)) + _i32(t.y * 19349663)) + _i32(tag * 83492791))
	h = _i32(h ^ ((h & 0xFFFFFFFF) >> 13)) * 0x5bd1e995
	h = _i32(h)
	h = _i32(h ^ ((h & 0xFFFFFFFF) >> 15))
	return posmod(h, 100)

func kraut_offen_da(t: Vector2i) -> bool:
	if String(karte.daten.get("art", "")) != "FOREST" or karte.zeichen(t) != "f": return false
	var tag := kraut_heute()
	if int(zustand.gepflueckt.get("%s:%d:%d" % [karte.id, t.x, t.y], -999)) == tag: return false
	return _kraut_wert(t, tag) < int(spaehen_werte()["kraut_von"])   # Game.HERB_CHANCE

func spaeh_kraut_key(t: Vector2i) -> String: return "kraut:%s:%d:%d" % [karte.id, t.x, t.y]
func spaeh_fackel_key(f: Dictionary) -> String: return "wf:%s:%s" % [karte.id, String(f["id"])]
func spaeh_lauer_key(s: Streuner) -> String: return "lauer:%s:%s:%d:%d:%d" % [karte.id, s.art, s.nr, s.heim.x, s.heim.y]

func kraut_verborgen_da(t: Vector2i) -> bool:
	if String(karte.daten.get("art", "")) != "FOREST" or karte.zeichen(t) != "f": return false
	var tag := kraut_heute()
	if int(zustand.gepflueckt.get("%s:%d:%d" % [karte.id, t.x, t.y], -999)) == tag: return false
	var cfg := spaehen_werte()
	var w := _kraut_wert(t, tag)
	return w >= int(cfg["kraut_von"]) and w < int(cfg["kraut_bis"])

func kraut_verborgen_entdeckt(t: Vector2i) -> bool:
	return int(zustand.erspaeht.get(spaeh_kraut_key(t), -999)) == kraut_heute()

func kraut_da(t: Vector2i) -> bool:
	return kraut_offen_da(t) or (kraut_verborgen_da(t) and kraut_verborgen_entdeckt(t))

# ---------------------------------------------------------------- K1-050 Spaehen durch Verweilen (ohne Bodenring)
static func spaeh_radius(spaehen_wert: int, wahrnehmung_wert: int) -> int:
	var cfg := spaehen_werte()
	return int(cfg["basis_radius"]) + floori(float(maxi(0, spaehen_wert) + maxi(0, wahrnehmung_wert)) / float(cfg["teiler"]))

static func spaeh_warte_s(spaehen_wert: int) -> float:
	var cfg := spaehen_werte()
	var w_max := float(cfg["warte_max_s"])
	var w_min := float(cfg["warte_min_s"])
	return clampf(w_max - (w_max - w_min) * (float(maxi(0, spaehen_wert - 1)) / float(cfg["warte_spanne"])), w_min, w_max)

func _spaeh_radius_jetzt() -> int:
	var hw := held_werte()
	var fert := String(spaehen_werte()["fertigkeit"])
	return spaeh_radius(hw.fertigkeit(fert) + hw.fertigkeit_bonus(fert), hw.wert("wahrnehmung"))

func _spaehen_warte_jetzt() -> float:
	var hw := held_werte()
	var fert := String(spaehen_werte()["fertigkeit"])
	return spaeh_warte_s(hw.fertigkeit(fert) + hw.fertigkeit_bonus(fert))

func _spaehen_reset() -> void:
	spaehen_still_s = 0.0
	spaehen_wieder_s = 0.0
	spaehen_ausgeloest = false
	spaehen_kachel = held.kachel if held != null else Vector2i(-1, -1)
	if spaehen_kopf_s >= 0.0:
		spaehen_kopf_s = -1.0
		if is_instance_valid(held): held._kopf_zu(NAN)

func _spaehen_kopf_start() -> void:
	if not is_instance_valid(held): return
	spaehen_kopf_s = 0.0
	spaehen_kopf_basis = held.rotation.y
	held._kopf_zu(spaehen_kopf_basis + deg_to_rad(float(spaehen_werte()["kopf_grad"])))

func _spaehen_kopf_takt(dt: float) -> void:
	if spaehen_kopf_s < 0.0: return
	var cfg := spaehen_werte()
	var schritt := float(cfg["kopf_schritt_s"])
	var grad := float(cfg["kopf_grad"])
	spaehen_kopf_s += dt
	if spaehen_kopf_s < schritt:
		held._kopf_zu(spaehen_kopf_basis + deg_to_rad(grad))
	elif spaehen_kopf_s < schritt * 2.0:
		held._kopf_zu(spaehen_kopf_basis - deg_to_rad(grad))
	else:
		spaehen_kopf_s = -1.0
		held._kopf_zu(NAN)

func _spaeh_sichtbar(t: Vector2i) -> bool:
	return nebel == null or not nebel.an or nebel.zeigt(t)

func _spaeh_im_blick(t: Vector2i) -> bool:
	if held == null: return false
	if t == held.kachel: return true
	var d := Vector2(t - held.kachel).normalized()
	var blick := Vector2(sin(held.rotation.y), cos(held.rotation.y))
	return d.dot(blick) >= cos(deg_to_rad(float(spaehen_werte()["blick_grad"]))) - 1e-5

func spaehen_suche() -> Array:
	if karte == null or held == null: return []
	var art := String(karte.daten.get("art", ""))
	if art != "FOREST" and art != "CAVE": return []
	var cfg := spaehen_werte()
	var fert := String(cfg["fertigkeit"])
	var uebung := float(cfg["uebung"])
	var marke_s := float(cfg["marke_s"])
	var r := _spaeh_radius_jetzt()
	var h := held.kachel
	var funde: Array = []
	var kraut_neu := false
	var raschel := false
	# (a) dunkle Wandfackeln (bleiben dunkel und unauffaellig, nur kurze Namensmarke ohne Leuchten/Ring)
	for f: Dictionary in Wandfackeln.an(karte):
		if Wandfackeln.brennt(karte, f): continue
		var vor := Wandfackeln.kachel(f["vor"])
		var wand := Wandfackeln.kachel(f["wand"])
		if Vector2(vor - h).length() > r or not _spaeh_sichtbar(vor) or not _spaeh_im_blick(wand if vor == h else vor): continue
		var fl := Wandfackeln.halter(gebiet, f) if gebiet != null else null
		if fl != null and not fl.visible: continue
		var key := spaeh_fackel_key(f)
		if zustand.erspaeht.has(key): continue
		zustand.erspaeht[key] = 1
		var label := Sprache.t({"de": "Wandfackel (aus)", "en": "Wall torch (out)"})
		if gebiet != null:
			var pos := Wandfackeln.flamme_ort(gebiet, f)
			if pos != Vector3.INF: gebiet.zeige_spaeh_marke(pos + Vector3(0, 0.35, 0), label, marke_s)
		zustand.uebe(fert, uebung)
		funde.append({"art": "fackel", "id": String(f["id"]), "kachel": vor, "name": label})
	# (b) lauernde Gegner (Lauerer-Hinweis ueber dem Gegner, ohne „!“ zu verdecken)
	if herde != null:
		for s: Streuner in herde.liste:
			if not is_instance_valid(s) or s.temper() != "LAUERER": continue
			if Vector2(s.kachel - h).length() > r or not s.visible or not _spaeh_sichtbar(s.kachel) or not _spaeh_im_blick(s.kachel): continue
			var key := spaeh_lauer_key(s)
			if spaehen_lauerer_seen.has(s.get_instance_id()) or zustand.erspaeht.has(key): continue
			spaehen_lauerer_seen[s.get_instance_id()] = true
			zustand.erspaeht[key] = 1
			var label := Sprache.t({"de": "lauert", "en": "lurking"})
			var meldung := Sprache.t({"de": "Lauerer", "en": "Lurker"})
			if gebiet != null: gebiet.zeige_spaeh_marke(s.position + Vector3(0, 2.35, 0), label, marke_s)
			var gs: int = Begleiter.gruppe(s.art).reduce(func(a, ff): return maxi(a, Kampfuebung.stufe_von(ff)), 0)
			zustand.uebe(fert, uebung, gs if gs > 0 else -1)
			funde.append({"art": "lauerer", "id": key, "kachel": s.kachel, "name": meldung})
			raschel = true
	# (d) Chef 30.12., 23:50 („Ja, das Spähen so erweitern“): ungeoeffnete Truhen und Gegner in Sicht, weiter weg als Verstecktes; jedes
	# Stueck meldet er einmal, Gegner einmal je Begegnung. Mit mehr Koennen nennt er die Stufe des Gegners dazu
	var weit := float(r) * float(cfg["sicht_mal"])
	for k: Dictionary in karte.daten.get("kisten", []):
		var t := Vector2i(int(k["x"]), int(k["y"]))
		var key := "truhe:" + String(k["id"])
		if zustand.has("kiste:" + String(k["id"])) or zustand.erspaeht.has(key): continue
		if Vector2(t - h).length() > weit or not _spaeh_sichtbar(t) or not _spaeh_im_blick(t): continue
		zustand.erspaeht[key] = 1
		var label := Sprache.t({"de": "Truhe", "en": "Chest"})
		if gebiet != null: gebiet.zeige_spaeh_marke(karte.kachel_pos(t) + Vector3(0, 1.0, 0), label, marke_s)
		zustand.uebe(fert, uebung)
		funde.append({"art": "truhe", "id": key, "kachel": t, "name": label})
	if herde != null:
		var hw := held_werte()
		var genau: bool = hw.fertigkeit(fert) + hw.fertigkeit_bonus(fert) >= int(cfg["stufe_ab"])
		for s: Streuner in herde.liste:
			if not is_instance_valid(s) or s.temper() == "LAUERER" or s.jagt or spaehen_lauerer_seen.has(s.get_instance_id()): continue
			if Vector2(s.kachel - h).length() > weit or not s.visible or not _spaeh_sichtbar(s.kachel) or not _spaeh_im_blick(s.kachel): continue
			var label := Sprache.t({"de": Brs.name(s.art), "en": Brs.name(s.art, 1)})
			if label == "": continue
			spaehen_lauerer_seen[s.get_instance_id()] = true
			var gs: int = Begleiter.gruppe(s.art).reduce(func(a, ff): return maxi(a, Kampfuebung.stufe_von(ff)), 0)
			if genau and gs > 0: label += Sprache.t({"de": ", Stufe %d", "en": ", level %d"}) % gs
			if gebiet != null: gebiet.zeige_spaeh_marke(s.position + Vector3(0, 2.35, 0), label, marke_s)
			var key := spaeh_lauer_key(s)
			if not zustand.erspaeht.has(key):     # geuebt wird jeder nur einmal
				zustand.erspaeht[key] = 1
				zustand.uebe(fert, uebung, gs if gs > 0 else -1)
			funde.append({"art": "gegner", "id": key, "kachel": s.kachel, "name": label})
	# (c) verborgene Heilkraeuter auf leeren f-Kacheln (Anteil kraut_von bis kraut_bis)
	if art == "FOREST":
		var tag := kraut_heute()
		for y in range(maxi(0, h.y - r), mini(karte.hoehe, h.y + r + 1)):
			for x in range(maxi(0, h.x - r), mini(karte.breite, h.x + r + 1)):
				var t := Vector2i(x, y)
				if Vector2(t - h).length() > r or not _spaeh_sichtbar(t) or not _spaeh_im_blick(t): continue
				if not kraut_verborgen_da(t) or kraut_verborgen_entdeckt(t): continue
				var key := spaeh_kraut_key(t)
				zustand.erspaeht[key] = tag
				var label := Sprache.t({"de": "Heilkraut", "en": "Healing herb"})
				if gebiet != null: gebiet.zeige_spaeh_marke(gebiet.kraut_lage(t) + Vector3(0, 0.55, 0), label, marke_s)
				zustand.uebe(fert, uebung)
				funde.append({"art": "kraut", "id": key, "kachel": t, "name": label})
				kraut_neu = true
				raschel = true
	if kraut_neu: kraeuter_neu()
	if not funde.is_empty():
		stufe_abgleichen()
		if raschel: klang("effekt", ["step_tallgrass", float(cfg["raschel_pegel"]), float(cfg["raschel_tempo"])])
		var auf := zustand.fert_notiz()
		var namen: Array[String] = []
		for f: Dictionary in funde:
			var n := String(f["name"])
			if not n in namen: namen.append(n)
		var kopf := Sprache.t({"de": "Entdeckt: ", "en": "Spotted: "}) + ", ".join(namen)
		if ui != null: ui.kurz(kopf + ("\n" + auf if auf != "" else ""))
	return funde

func spaehen_takt(dt: float) -> Array:
	if held == null or karte == null: return []
	var art := String(karte.daten.get("art", ""))
	var frei := (art == "FOREST" or art == "CAVE") and not im_kampf and (ui == null or not ui.spricht()) \
		and rast_ort == "" and laden == null and not brett_offen and not get_tree().paused \
		and not held.geht() and not held.laeuft and not held.sammelt() and not held.zuendet() \
		and not sammel_hin and not held.atemlos
	if not frei or held.kachel != spaehen_kachel:
		_spaehen_reset()
		return []
	_spaehen_kopf_takt(dt)
	if not spaehen_ausgeloest:
		spaehen_still_s += dt
		if spaehen_still_s >= _spaehen_warte_jetzt():
			spaehen_ausgeloest = true
			spaehen_wieder_s = 0.0
			_spaehen_kopf_start()
			return spaehen_suche()
		return []
	spaehen_wieder_s += dt
	if spaehen_wieder_s >= float(spaehen_werte()["wieder_s"]):
		spaehen_wieder_s = 0.0
		var funde := spaehen_suche()
		if not funde.is_empty(): _spaehen_kopf_start()
		return funde
	return []

func kraeuter_neu() -> void:
	kraut_tag = kraut_heute()
	if gebiet == null: return
	var da: Array[Vector2i] = []
	if String(karte.daten.get("art", "")) == "FOREST":
		for y in karte.hoehe:
			for x in karte.breite:
				if kraut_da(Vector2i(x, y)): da.append(Vector2i(x, y))
	gebiet.zeige_kraeuter(da)

func pfluecke(t: Vector2i) -> void:
	if not kraut_da(t): return
	zustand.gepflueckt["%s:%d:%d" % [karte.id, t.x, t.y]] = kraut_heute()
	var weise := Laden.kraut_chance(held_werte())   # 870.4: Kräutersammeln (875) und Wahrnehmung (alt Perks.extraHerbChance)
	var n := 1 + (1 if randf() < 0.3 else 0) + (1 if randf() < weise else 0)
	zustand.dazu("herbs", n)
	klang("effekt", ["loot"])
	zustand.uebe("Kräutersammeln")   # 471: Pfluecken uebt Kraeutersammeln (875, 857a A)
	var auf := zustand.fert_notiz()
	ui.kurz(Sprache.t({"de": "Du pflückst Heilkräuter (+%d)." % n, "en": "You pick healing herbs (+%d)." % n}) + ("\n" + auf if auf != "" else ""))
	kraeuter_neu()

# Mainz 23.12. (Plan 3.4, 568 A; Chef 23.12.: „ist ein aktiver Ack … das Sammeln-Icon“): Sammeln mit dem Knopf. Der Held spielt
# eine Bewegung der Art (daten/sammeln.json, abwechselnd), gutgeschrieben wird, wenn die Hand am Ding ist; geht er vorher los, bleibt das Kraut.
# Ohne die Bewegung (ohne Kaufmodelle) sofort
static var _sammeln := {}
static func sammel_daten() -> Dictionary:
	if _sammeln.is_empty() and FileAccess.file_exists("res://daten/sammeln.json"):
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://daten/sammeln.json"))
		if j is Dictionary: _sammeln = j
	return _sammeln

# Chef 23.12. („nicht immer die gleiche Bewegung“): aus der Liste der Art die naechste nach dem Zug, die der Held hat; {} ohne
static func sammel_wahl(liste: Array, hat: Callable, zug: int) -> Dictionary:
	var da := liste.filter(func(b): return hat.call(String(b.get("name", ""))))
	return {} if da.is_empty() else da[posmod(zug, da.size())]

var sammel_zug := 0
var sammel_hin := false   # geht zum Kraut (sammel_stand)

func sammle(t: Vector2i) -> void:
	if held.sammelt() or sammel_hin: return   # schon dabei: genau einmal
	var liste: Array = sammel_daten().get("arten", {}).get("kraut", {}).get("bewegungen", [])
	var b := sammel_wahl(liste, held.kann_sammeln, sammel_zug)
	sammel_zug += 1
	if not await sammel_stand(t, String(b.get("name", "")), float(b.get("hand_s", 0.0))): return   # unterwegs abgebrochen
	var dauer := held.sammle(String(b.get("name", "")), float(sammel_daten().get("ueberblendung_s", 0.0)), float(b.get("hand_s", 0.0)))
	if dauer > 0.0:
		await get_tree().create_timer(clampf(float(b.get("hand_s", 0.0)) - held.sammeln_von, 0.0, dauer)).timeout
		if not is_instance_valid(held) or not held.sammelt(): return   # losgegangen: nichts gesammelt
	pfluecke(t)
	_steht_auf(held.kachel)   # der Knopf zeigt, was jetzt geht

# Mainz 23.12. (Bello 21:50: die Hand soll am Kraut sein, nicht eine Handbreit daneben): das Kraut steht irgendwo auf seiner Kachel
# (gebiet.gd kraut_lage), die Hand greift je Volk und Bewegung woanders hin (held.gd hand_bei). Der Held geht dorthin, von wo seine
# Hand im Moment hand_s am Kraut ist, und dreht sich zum Kraut; ab stand_ab_m (sammeln.json) Abstand. Bello 28.12.: ist der Weg zur
# nächsten Stelle versperrt (Baum), nimmt er die nächste ums Kraut herum, zu der er hinkommt; gibt es keine, pflückt er, wo er steht.
# false, wenn er unterwegs anders gelenkt wurde (dann nichts gesammelt)
func sammel_stand(t: Vector2i, n: String, s: float) -> bool:
	var o := held.hand_bei(n, s)
	if o == Vector3.INF: return true   # ohne Kaufmodell: wie bisher
	var ziel: Vector3 = held.get_parent().to_local(gebiet.to_global(gebiet.kraut_lage(t))) if gebiet else karte.kachel_pos(t)
	var zu := Vector3(ziel.x - held.position.x, 0.0, ziel.z - held.position.z)
	var yaw := atan2(zu.x, zu.z) if zu.length() > 0.0 else held.rotation.y
	var ab := float(sammel_daten().get("stand_ab_m", 0.0))
	var stand := held.position
	for i in 24:     # geradeaus zuerst, dann abwechselnd links und rechts herum, je 15 Grad
		var w := yaw + (i + 1) / 2 * (1 if i % 2 == 0 else -1) * TAU / 24
		var p: Vector3 = ziel - Vector3(o.x, 0.0, o.z).rotated(Vector3.UP, w)
		p.y = held.position.y
		if p.distance_to(held.position) > ab and not held.kommt_hin(p): continue
		stand = p
		yaw = w
		break
	if stand.distance_to(held.position) > ab:
		sammel_hin = true
		held.weg.clear()
		held.weg.append(stand)
		while is_instance_valid(held) and held.weg.size() > 0: await get_tree().process_frame
		sammel_hin = false
		if not is_instance_valid(held) or Vector2(stand.x - held.position.x, stand.z - held.position.z).length() > ab: return false
	held.drehe_zu(yaw, true)
	while is_instance_valid(held) and held.wende != "": await get_tree().process_frame
	if not is_instance_valid(held): return false
	if absf(angle_difference(held.rotation.y, yaw)) > 0.0:   # kleine Wende ohne Schritte: der Körper mit, in der Überblendung
		create_tween().tween_property(held, "rotation:y", held.rotation.y + angle_difference(held.rotation.y, yaw), float(sammel_daten().get("ueberblendung_s", 0.0)))
	return true

func abblenden(ziel: float) -> void:
	klang("verhuelle", [ziel > 0.5])   # 399.3 (Jerry): in der Schwarzblende schweigen die Effekte, Musik erst danach (Hush.kt)
	if ziel > 0.5: Messung.blende(true)
	if ziel <= 0.5 and blende.color.a > 0.5: await einmessen()   # 698: erste Ladung, unter der Blende
	var tw := create_tween()
	tw.tween_property(blende, "color:a", ziel, 0.35)
	await tw.finished
	if ziel <= 0.5: Messung.blende(false)

# ---------------------------------------------------------------- Gespraeche (390)
const REICHWEITE := 1.3                          # Kacheln vom Helden zur Person (Navigation.ACTION_REACH)
const TIPP_DP := 26.0                            # so nah (dp, etwa eine Fingerkuppe) am Bild der Person, Fuesse bis Kopf, trifft ein Tippen sie

func spricht_was(l: Leute) -> bool:
	return l.visible and not Geschichte.gespraech(String(l.daten.get("id", "")), zustand).is_empty()

func leute_liste() -> Array:
	if leute == null: return []
	return leute.get_children().filter(func(l): return l is Leute and not l.is_queued_for_deletion() and l.visible)

# wie Navigation.actionTarget: Personen in Reichweite; [Person, im Faecher von 120 Grad vor dem Helden], die im Faecher zuerst,
# dann die naehere; [null, false] ohne
func person_vorn() -> Array:
	if held == null: return [null, false]
	var vorn := Vector2(sin(held.rotation.y), cos(held.rotation.y))
	var best: Leute = null
	var best_w := INF
	var best_f := false
	for l in leute_liste():
		var d := Vector2(l.position.x - held.position.x, l.position.z - held.position.z) / Karte.TS
		var n := d.length()
		if n > REICHWEITE:
			# 416.7 (Chef 31.10.: am Tresen in Schenke und Laden ging der Knopf nicht): wie actionTarget ueber den Tresen, gerade
			# hinueber; die Reichweite zaehlt bis zur Mitte der Tresenkachel
			var k := tresen_kachel(held.kachel, l.kachel)
			if k.x < 0: continue
			var kp := karte.kachel_pos(k)
			d = Vector2(kp.x - held.position.x, kp.z - held.position.z) / Karte.TS
			n = d.length()
		if n > REICHWEITE or not spricht_was(l): continue
		var f := n < 0.01 or d.normalized().dot(vorn) >= 0.5
		var w := n + (0.0 if f else 10.0)
		if w < best_w: best_w = w; best = l; best_f = f
	return [best, best_f]

func person_nah() -> Leute: return person_vorn()[0]

# 416.7: die Tresenkachel zwischen a und b, wenn b gerade zwei Kacheln hinter einem Tresen (Tile.COUNTER) liegt; sonst (-1, -1)
func tresen_kachel(a: Vector2i, b: Vector2i) -> Vector2i:
	for o in NACHBARN:
		if b - a == o * 2 and karte.zeichen(a + o) == "K": return a + o
	return Vector2i(-1, -1)

# angetippt: wessen Bild (Fuesse bis Kopf, 0–1,8 m) dem Finger am naechsten ist (Pruefer: ein Tippen auf den Kopf traf den
# Boden 1–1,5 m hinter der Figur). Plan 2.1 (welt_tippen_21, Bauserver 23.12.: Krogg 2,75 m, Grak, Grimmzahn): groessere Figuren bis
# zu ihrem gezeichneten Scheitel (Leute.kopfhoehe), Menschen und Kleinere wie bisher bis Karte.kopf (karten.json fuss_hoehe[1])
func person_bei(sp: Vector2) -> Leute:
	var cam := get_viewport().get_camera_3d()
	if cam == null: return null
	var best: Leute = null
	var best_d := TIPP_DP * AktionsKnopf.DP
	for l in leute_liste():
		if cam.is_position_behind(l.position): continue
		var a := cam.unproject_position(l.position)
		var b := cam.unproject_position(l.position + Vector3(0, maxf(karte.kopf, l.kopfhoehe()), 0))
		var d := Geometry2D.get_closest_point_to_segment(sp, a, b).distance_to(sp)
		# Plan 2.1 (welt_tippen_21, Bauserver 24.12.): ein Monster der Geschichte (Grimmzahn) ist lang und steht nicht über seinem Knoten,
		# darum zählt bei ihm auch jede Kapsel seines Leibs in der jetzigen Haltung (kampf/figur.gd kapseln)
		if l.monster and l.modell.has_method("kapseln"):
			for c in l.modell.kapseln():
				if cam.is_position_behind(c[0]) or cam.is_position_behind(c[1]): continue
				d = minf(d, Geometry2D.get_closest_point_to_segment(sp, cam.unproject_position(c[0]), cam.unproject_position(c[1])).distance_to(sp))
		if d < best_d and spricht_was(l): best_d = d; best = l
	return best

func sprich(l: Leute) -> void:
	schleichen_aus()
	held.drehe_zu(atan2(l.position.x - held.position.x, l.position.z - held.position.z))   # 2199: mit Schritten
	l.wende_zu()   # 416.8
	ui.biete_an("")
	zustand.setze("met_" + String(l.daten["id"]))   # 399.1 Karte: wen der Held kennt (MapMarks.met, Game.talk)
	Ruf.gehoert(zustand, String(l.daten["id"]), false)   # 399.1 Hail.heard vor dem Gespraech
	spricht_mit = String(l.daten["id"])
	rufe.erase(spricht_mit)
	stufe_abgleichen()   # 538: auch nach dem Testmenue (Stufe) sprechen die Leute zur wahren Stufe
	var abgabe := Auftraege.abgabe(zustand, String(l.daten["id"]))   # 399.1 Game.talk: Jobs.handIn vor dem Gespraech
	spiele(abgabe if not abgabe.is_empty() else Geschichte.mit_amboss(spricht_mit, Geschichte.gespraech(spricht_mit, zustand), held_werte(), zustand))

## Befehl „probe_bestanden“: Decke, Erfahrung und Puffer (Auftraege.probe_bestanden), die neue Heldenstufe gilt sofort; zurueck
## kommt die Notiz (Ruf, „Bewährungsprobe bestanden“, Aufstieg der Fertigkeit)
func probe_bestanden(c: Dictionary) -> String:
	var t := Auftraege.probe_bestanden(zustand, c)
	stufe_abgleichen()
	return t

# wie Game.enqueue: neue Befehle hinten an; laufen nur, wenn gerade kein Text offen ist (Mode.Explore)
func spiele(befehle: Array) -> void:
	szene.append_array(befehle)
	if not ui.spricht(): weiter()

# wie Game.runQueue: Befehle der Reihe nach, bis einer auf den Spieler wartet (Text); der Rest nach dem Tippen
func weiter() -> void:
	while not szene.is_empty():
		var c: Dictionary = szene.pop_front()
		match String(c["art"]):
			"sagen":
				var e := {"text": Sprache.t(c["text"]).replace("{name}", zustand.name)}
				if c.has("wer"):
					e["wer"] = Sprache.t(c["wer"]).replace("{name}", zustand.name)
					if c["wer"] != Auftraege.HELD: schleichen_aus()   # eine Person spricht mit ihm
				knopf_offen = _knopf_danach()   # 842: Knoepfe (Probe, Kaufen, 1086 Gold) stehen unter der letzten Zeile davor
				Steuerung.knoepfe_an(e, knopf_offen)
				zeige(e)
				_sperre_knoepfe()
				return
			"flagge":
				zustand.setze(String(c["flagge"]))
				if String(c["flagge"]) == Geschichte.BARRIER_OPEN: klang("effekt", ["door"])   # 636 Game.kt SetFlag: Schlagbaum auf mit Türgeräusch
				flaggen_neu()
			"reparatur":   # 3.5: Borin repariert (Geschichte.reparatur_befehle), danach die Liste
				var rb: Array = Geschichte.reparatur_befehle(held_werte(), zustand, String(c.get("wer", "borin")))
				for i in range(rb.size() - 1, -1, -1): szene.push_front(rb[i])
			"reparatur_liste":   # 3.5 (Chef 07.12.): Liste „Was flicken?“ mit Einzelreparatur; die Szene geht weiter, wenn sie zu ist
				oeffne_reparatur(String(c.get("wer", "borin")))
				return
			"flagge_weg":   # 1160: Morwens neues Bündel (Geschichte.SMOKE_DUE)
				zustand.flaggen.erase(String(c["flagge"]))
			"variante":   # 504.1: Wortlaut gehoert (Skript.variante)
				var vm := String(c["marke"])
				var vv: Array = zustand.varianten.get(vm, [0, -1])
				zustand.varianten[vm] = [int(vv[0]) + 1, int(c["wahl"])]
			"geben":   # K1-082 (Chef 31.12.): Gabe aus einem Gespräch hörbar; die Truhe hat ihren eigenen Klang
				if not bool(c.get("truhe", false)): klang("tat", ["fund"])
				if String(c["ding"]).begins_with("@gear:"):   # 399.1 Game.kt Cmd.Give „@gear:RARITY:SLOT“ (Jorins Kopfschutz)
					zeige({"text": Sprache.u("found", [gear_gabe(String(c["ding"]))])})
					return
				if einzelstueck(String(c["ding"])):   # 542 Uniques.exists: Aldrics Ring als Ausruestung, nicht als Ding
					zeige({"text": Sprache.u("found", [einzel_gabe(String(c["ding"]))])})
					return
				zustand.dazu(String(c["ding"]), int(c["anzahl"]))
				zeige({"text": Sprache.u("found", [Sprache.ding(String(c["ding"]), int(c["anzahl"]))])})
				return
			"nehmen": zustand.weg(String(c["ding"]), int(c["anzahl"]))
			"zahlen": zustand.gold = maxi(0, zustand.gold - int(c["anzahl"]))   # 1086: Gold geben ohne eigene Zeile (Pim)
			"kurz": ui.kurz(Sprache.t(c["text"]))   # 3.3: Notiz „Ruf bei {person} ↑“ (Auftraege.abgabe)
			"probe_bestanden": ui.kurz(probe_bestanden(c))   # Bewaehrungsprobe ausserhalb des Kampfs abgeliefert (Auftraege.abgabe)
			"gold":
				if not bool(c.get("truhe", false)) and int(c["anzahl"]) > 0: klang("tat", ["muenzen"])   # K1-082
				zustand.gold += int(c["anzahl"])
				zeige({"text": Sprache.u("foundGold", [int(c["anzahl"])])})
				return
			"rast":   # Cmd.Rest (Tempel): dazu der Wiederkehrort
				Rast.heilen(zustand, held_werte(), platz())
				klang("tat", ["heilen"])
			"heilen": Rast.heilen(zustand, held_werte())
			"ereignis": ereignis(String(c["was"]))
			"laden":   # Cmd.OpenShop: Thessa oder Morwen; die Szene geht weiter, wenn der Laden zu ist
				oeffne_laden(c["waren"], bool(c.get("brauen", false)), bool(c.get("nur_vorraete", false)), String(c.get("wer", "")))
				return
			"kampf":   # 491 Cmd.Fight (Game.startBattle aus der Szene): Sieg setzt die Flagge, die Szene geht weiter; sonst endet sie
				if Geschichte.kampf_schon_gewonnen(c, zustand): continue   # 1142: ein Kampf, dessen Sieg schon gilt, nie zweimal
				if Streuner.da(String(c["monster"])) and ResourceLoader.exists("res://kampf/kampfort.gd"):   # 492: Gruppe und Modell (Grak, Krogg)
					_szenenkampf(String(c["monster"]), String(c.get("flagge", "")))
					return
				szene.clear()
			"schenke":   # Cmd.Tavern: Rowenas Theke; die Szene geht weiter, wenn das Feld zu ist (Game.advance)
				oeffne_rast("schenke")
				return
			"kapitelende":   # 537 Cmd.ChapterEnd: der Schirm bleibt, bis „Weiter“
				kapitelende()
				return
			"tempelszene":   # 537 Cmd.TempleScene: die Bilder der Morgenandacht, bis vorbei oder uebersprungen
				tempelszene()
				return
			"morgen":   # 537 Cmd.Morning: die Nacht ist vorbei, der Held erwacht am Ort des Morgens
				morgen(c["ort"])
				return
			"truhe_knacken":   # K1-090: verschlossene Truhe mit Dietrich (Bratring)
				var tk: Dictionary = c["kiste"]
				var diet := String(knacken_werte()["dietrich_id"])
				if zustand.anzahl(diet) <= 0:
					szene.push_front({"art": "sagen", "text": schloss_text("kein")})
				elif knackt_leicht(held_werte(), int(tk.get("schloss", 1))):
					var lb := truhe_knacken_ergebnis(tk, true, true)
					for i in range(lb.size() - 1, -1, -1): szene.push_front(lb[i])
					var lauf := zustand.fert_notiz()
					if lauf != "": ui.kurz(lauf)
				else:
					_knacke_truhe(tk)
					return
			"truhe_aufbrechen":   # K1-090, K1-157: ab der Kraft des Schlosses, erzeugt Laerm (herde.gd)
				var ab := truhe_aufbrechen_ergebnis(c["kiste"])
				for i in range(ab.size() - 1, -1, -1): szene.push_front(ab[i])
			"truhe_schluessel":   # K1-151
				var au := _gib_kisteninhalt(c["kiste"])
				for i in range(au.size() - 1, -1, -1): szene.push_front(au[i])
			_:
				# Kampf (Jerry 348.7): in Kotlin wartet die Szene dort; bis er
				# gebaut ist, endet sie hier, damit nichts danach (Flaggen, Saetze) ohne das Ereignis geschieht (Pruefer)
				szene.clear()
	if spricht_mit != "" and not ui.spricht():   # Hail.heard nach dem Gespraech
		Ruf.gehoert(zustand, spricht_mit, true)
		spricht_mit = ""
	if held: _steht_auf(held.kachel)

# 842 (807 A): folgt nach dieser Zeile (nur Buchfuehrung „variante“ dazwischen) ein Knopf (Skript.knopf, Skript.probe), kommt er aus der
# Szene und unter die Zeile; wer weitertippt, laesst ihn aus
var knopf_offen: Array = []   # 1086: alle Knoepfe hintereinander (Pim: Ueberreden, Gold)
var probe_wurf := Callable()   # Tests: fester Wurf 0–1; sonst randf()
var probe_saat := Callable()   # Tests: Saat für die Würfel des nächsten Kampfs (tests/feste_saat.gd, Taktikspieler); sonst würfelt der Kampf frei
func _knopf_danach() -> Array:
	var r: Array = []
	var i := 0
	while i < szene.size():
		var a := String(szene[i]["art"])
		if a == "variante":
			i += 1; continue
		if a != "knopf": break
		r.append(szene[i])
		szene.remove_at(i)
	return r

# 842 „Nicht jetzt“ (Homer [1074.zweit]): die Wahl faellt weg, das Gespraech laeuft weiter wie beim Weitertippen
func _knopf_ausgelassen() -> void:
	if knopf_offen.is_empty(): return
	knopf_offen = []
	ui.naechste()

## K1-157: Wahlen mit „aus“ stehen grau und tun nichts (Spielstaende.knopf ohne [an]), am selben Platz und mit demselben Umbruch
func _sperre_knoepfe() -> void:
	if not knopf_offen.any(func(k: Dictionary) -> bool: return bool(k.get("aus", false))): return
	var da := ui.text_knopf.find_children("*", "PanelContainer", true, false).filter(func(p: Node) -> bool: return String(p.get_meta("knopf", "")) == "haupt")
	for i in mini(da.size(), knopf_offen.size()):
		if not bool(knopf_offen[i].get("aus", false)): continue
		var alt: PanelContainer = da[i]
		var neu := Spielstaende.knopf("haupt", Sprache.t(knopf_offen[i]["knopf"]), Callable(), false, false)
		neu.size_flags_horizontal = alt.size_flags_horizontal
		var von := alt.find_child("Text", true, false) as Label
		var nach := neu.find_child("Text", true, false) as Label
		nach.autowrap_mode = von.autowrap_mode
		nach.custom_minimum_size = von.custom_minimum_size
		nach.size_flags_horizontal = von.size_flags_horizontal
		nach.horizontal_alignment = von.horizontal_alignment
		alt.add_sibling(neu)
		alt.get_parent().remove_child(alt)
		alt.queue_free()

func _knopf_gewaehlt(nr := 0) -> void:
	if knopf_offen.is_empty() or nr < 0 or nr >= knopf_offen.size(): return
	var k: Dictionary = knopf_offen[nr]
	if bool(k.get("aus", false)): return   # K1-157: grau
	knopf_offen = []
	var bef: Array = k.get("dann", [])
	var auf := ""
	if k.has("probe"):
		var p: Dictionary = k["probe"]
		var fert := String(p["fert"])
		var fs := zustand.fertigkeiten_stand()
		var chance := Geschichte.probe_chance(fert, BrsFertigkeit.wert(fs, fert) if not fs.is_empty() else 0, String(p["gegen"]), held_werte().stufe)   # 1084
		var wurf: float = float(probe_wurf.call()) if probe_wurf.is_valid() else randf()
		zustand.uebe(fert)   # 471: jeder Versuch uebt, gelungen oder nicht (1037)
		auf = zustand.fert_notiz()
		bef = p["ja"] if wurf * 100.0 < chance else p["nein"]
	for i in range(bef.size() - 1, -1, -1): szene.push_front(bef[i])
	ui.schliesse_text()   # die Szene geht mit dem Gewaehlten weiter (gelesen -> weiter)
	if auf != "": ui.kurz(auf)

# 542 Uniques.make: das Einzelstueck, Stufe aus dem Gegenstandskatalog (644a A, DESIGN-BRS.md 11 „Funde“; vorher maxOf(areaLevel,
# hero.level)); zurueck „Name (Seltenheit)“. 870.6: Grundform,
# Seltenheit, Guete und Zusatzeigenschaften nach dem BRS aus dem Gegenstandskatalog (Feld einzel, 161; frueher werte.json „einzelstuecke“), Name aus dem
# Gegenstandskatalog (Beute.name)
static func einzelstueck(id: String) -> bool: return Beute.einzelstueck(id).has("grundform")

func einzel_gabe(id: String) -> String:
	var g := Beute.einzel(id, zustand.neue_uid(), Katalog.stufe(id))
	zustand.ausruestung_dazu(g)
	return "%s (%s)" % [Beute.name(g), Sprache.t(BrsHeld.daten()["seltenheiten"][String(g["rarity"])]["name"])]

# Loot.generate mit Mindestseltenheit (rarityFor special, floor) und Platz, Stufe wie maxOf(areaLevel, hero.level), hoechstens
# Heldenstufe + 1 (644a A, Beute.gabe_stufe)
func gear_gabe(was: String) -> String:
	var t := was.trim_prefix("@gear:").split(":")
	var hw := held_werte()
	var w := KotlinZufall.new(randi())
	var ilvl := Beute.gabe_stufe(int(karte.daten.get("stufe", 1)), hw.stufe)
	var g := Beute.erzeuge(w, zustand.neue_uid(), ilvl, Beute.seltenheit_fuer(hw, w, ilvl, true, t[0]), hw, t[1] if t.size() > 1 else "", true)   # 870.6: nach seinen Fertigkeiten, besonderer Fund
	zustand.ausruestung_dazu(g)
	return "%s (%s)" % [Beute.name(g), Sprache.t(BrsHeld.daten()["seltenheiten"][String(g["rarity"])]["name"])]

# ---------------------------------------------------------------- Anschlagbrett (399.1, BoardScreen.kt): was haengt, mit Aushang
# und Lohn, je einer „Annehmen“ (angenommen: grau); nichts: verblichene Naegel; „Zurück“ schliesst (Game.advance)
# 416.3: bildschirmfuellend wie alt (brettschirm.gd)
func oeffne_brett() -> void:
	Auftraege.lies(zustand)
	zettel_neu()
	brett_offen = true
	held.halt()
	held.richtung = Vector3.ZERO
	var ebene := CanvasLayer.new()
	ebene.layer = 40
	add_child(ebene)
	brett_schirm = BrettSchirm.new(zustand)
	ebene.add_child(brett_schirm)
	brett_schirm.wahl.connect(_brett_wahl)

func _brett_wahl(id: String) -> void:
	if not brett_offen: return
	if id.begins_with("nimm:"):
		Auftraege.nimm(zustand, Auftraege.von(id.trim_prefix("nimm:")))
		speichere()
		brett_schirm.baue()
		return
	brett_offen = false
	brett_schirm.get_parent().queue_free()
	brett_schirm = null
	weiter()

# 399.1 Game.updateHails: wer den Helden bemerkt (Reichweite, sichtbar), ruft einmal, wenn er Neues hat; wieder erst, wenn der Held
# zwei Kacheln weiter weg war; ein neuer Ort zaehlt als neu herankommen
func rufe_neu() -> void:
	if karte.id != rufe_karte:
		rufe.clear(); rufe_karte = karte.id
	var jetzt := Time.get_ticks_msec()
	var r := Ruf.reichweite(held_werte())
	for l in leute_liste():
		var id := String(l.daten.get("id", ""))
		var d := absi(l.kachel.x - held.kachel.x) + absi(l.kachel.y - held.kachel.y)
		if rufe.has(id):
			if d > r + 2: rufe.erase(id)
		elif d <= r and id != spricht_mit:
			rufe[id] = jetzt if Ruf.neu(zustand, id) else -1
			if int(rufe[id]) >= 0:
				l.ruft_bis = jetzt + Ruf.WIEDER_MS + Ruf.ZEIGT_MS   # 306 Hail.calms
				var st := Ruf.stimme(id)                             # 134.3 mit dem Zeichen ein Ruf ohne Worte, nie zwei zugleich
				if st == "": st = Ruf.stimme(String(l.daten.get("aussehen", "")))   # 635: lyra_temple ruft wie „lyra“
				if st != "" and jetzt >= naechster_ruf:
					klang("effekt", [st, Ruf.pegel(d)])
					naechster_ruf = jetzt + Ruf.RUF_ABSTAND_MS
		l.rufe(rufe.has(id) and int(rufe[id]) >= 0 and Ruf.zeigt(jetzt - int(rufe[id])) and not ui.spricht())

# ---------------------------------------------------------------- Rast (390, RestScreen.kt, Game.rest)
# was an Kachel t zu tun ist: Lagerfeuer (in der Hoehle nur ansehen), Bett der Schenke (anderswo fremd), sonst ""
func rast_kachel(t: Vector2i) -> String:
	match karte.zeichen(t):
		"F": return "hoehle" if String(karte.daten.get("art", "")) == "CAVE" else "feuer"
		"B": return "zimmer" if karte.id == "inn" else "bett"
	return ""

# 399.1 Menue wie alt (menue.gd): die Leiste oeffnet es, nur beim Erkunden (alt: game.mode == Mode.Explore); das Spiel steht so lange
# reiter: „karte“ vom Kartenzeichen der Leiste (528): die Karte gleich offen; der Reiter Karte noch einmal fuehrt zurueck ins Spiel
func oeffne_menue(reiter := "") -> void:
	if ui.spricht() or rast_ort != "" or laden != null or kampf != null or get_tree().paused: return
	held.halt(); held.richtung = Vector3.ZERO
	var ebene := CanvasLayer.new()
	ebene.layer = 40
	ebene.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ebene)
	var m := Menue.new(held_werte(), zustand)
	var figur_vorher := JSON.stringify(figur_wahl())   # 522: Ausruestung vorher
	m.ort = platz()
	m.dunkel = im_dunkeln()
	if reiter != "":
		m.reiter = reiter
		m.karte_direkt = reiter == "karte"
	ebene.add_child(m)
	m.speichern.connect(speichere)
	m.ankunft.connect(func():   # 399.1 Chronik „Die Ankunft ansehen“ (69d, vm.watchIntro)
		m.zu.emit()
		get_tree().paused = true
		await zwischenbild("intro")
		get_tree().paused = false
		klang("ort", [karte, held]))
	m.andacht.connect(func():   # 537 Chronik „Die Morgenandacht ansehen“ (68, vm.watchTemple): danach zurueck ins Spiel
		m.zu.emit()
		klang("spiele_szene", ["TEMPLE"])
		get_tree().paused = true
		await zwischenbild("tempel")
		get_tree().paused = false
		klang("ort", [karte, held]))
	m.sprache.connect(sprache_wechseln)
	m.test.connect(func(was: String, mit: Array):   # 399.1 Reiter „Test“: erst das Menue zu, dann in der Welt
		# 555 (Chef 11:52: „Wenn ich auf Kartenzoom klicke, dann bin ich sofort aus dem Testmenü draußen“): Schalter bleiben wie alt im
		# Menue, die Wirkung steht als kurze Meldung; nur Orts-, Kampf- und Schirmwechsel schliessen
		if was in ["zoom", "nacht", "tiere", "gras", "bodenleben", "kampfeffekte", "kampfmessen", "wetter"]:
			test_tat(was, [])
			var de := Sprache.aktiv() == "de"
			match was:
				"zoom": m.meldung(String(mit[0]) if mit.size() > 0 else ("Kartenzoom gestellt" if de else "Map zoom set"))
				"nacht": m.meldung(("Nacht, 23:00 Uhr" if de else "Night, 11 pm") if licht.ziel > 0.5 else ("Tag, 12:00 Uhr" if de else "Day, noon"))
				"tiere": m.meldung("Tiere umgeschaltet" if de else "Animals toggled")
				"gras": m.meldung(("Gras: Grass & Wind" if de else "Grass: Grass & Wind") if GrasBausatz.an else ("Gras: unser altes" if de else "Grass: our old one"))
				"bodenleben": m.meldung(("Bodenleben: " if de else "Ground life: ") + BodenLeben.name_stufe(de))
				"kampfeffekte": m.meldung(("Lichtschächte an" if de else "Light shafts on") if KampfEffekte.an else ("Lichtschächte aus" if de else "Light shafts off"))
				"wetter": m.meldung(Testmodus.wetter_name())
				"kampfmessen": m.meldung(("Der nächste Kampf misst jeden Baustein (etwa 40 s)" if de else "The next battle measures each part (about 40 s)") if Bausteine806.naechster else ("Kampf messen aus" if de else "Battle measuring off"))
			return
		m.zu.emit()
		test_tat(was, mit))
	m.ueber.connect(func():   # 399.1 System „Über“ wie alt: vm.toMenu, dann Screen.ABOUT
		Hauptmenue.ueber_zuerst = true
		m.hauptmenue.emit())
	m.hauptmenue.connect(func():   # 399.1: wie alt vm.toMenu: speichern, dann von vorn mit dem Hauptmenue
		speichere()
		get_tree().paused = false
		get_tree().reload_current_scene())
	get_tree().paused = true
	m.zu.connect(func():
		get_tree().paused = false
		ebene.queue_free()
		speichere()
		ui.richte_ein()      # 399.1 Bedienung aus dem Menue System
		held_figur_neu(figur_vorher)
		fackel_neu()
		if m.getrunken != "" and held: _nach_dem_zuenden(held.trinke.bind(m.getrunken))   # Samuel 14.12.: er trinkt sichtbar, sobald die Welt wieder laeuft
		elif m.gegessen and held: _nach_dem_zuenden(held.iss)   # Chef 28.12., 21:08: und isst sichtbar; wie oft er aß, zeigt eine Bewegung
		kamera.fern_neu()
		ui.leiste.zeige(held_werte(), zustand, licht.nacht > 0.65)
		# 1670a A (Chef 18.11., 15:37; Fund 1670: „die Anpassung der Grafik ist nicht erfolgt, ich musste das Spiel neu starten“): Gras,
		# Kits, Innenschatten und Tusche nach Lampen entstehen beim Bau des Orts; nach einer Grafikwahl den Ort hinter der Blende neu
		# aufbauen wie „ort_neu“, kein Neustart (das Menue oeffnet nicht im Kampf)
		if Grafik.neu_laden:
			Grafik.neu_laden = false
			test_tat("ort_neu", []))

# 399.1 Reiter „Test“ (Testmodus.gd) wie alt: cheatWarp, cheatChapterEnd, cheatFight, startProbe
func test_tat(was: String, mit: Array) -> void:
	match was:
		"nacht", "tiere": _knopf(was)   # 500: aus dem Testmenue statt der Probeknoepfe
		"gras":   # 804: Gras des Kits gegen unser altes, zum Vergleich und fuer die Bilder/s vorher und nachher
			GrasBausatz.an = not GrasBausatz.an
			if gebiet: gebiet.gras_neu()
		"bodenleben":   # Wilhelm (Chef 11.12., 11:02): Waldstreu, Moos, Streu, Krähen und Laub der Gebietskarten, gleich am Ort
			BodenLeben.weiter()
			if gebiet: BodenLeben.neu(gebiet)
		"wetter":   # W3 (Quelle 10.12.): von selbst, aus, Schauer, Regen, Gewitter; kommt und geht weich
			Wetter.weiter()
			if wetter: wetter.blitz_in = minf(wetter.blitz_in, 2.0)   # nach dem Umschalten bald ein Blitz
		"kampfeffekte":   # 806: Lichtschächte im Kampfort, ab dem nächsten Kampf (Bodennebel seit Test 277 aus)
			KampfEffekte.an = not KampfEffekte.an
		"kampfmessen":   # 806: der nächste Kampf misst Bild-, Grafik- und Zeichenzeit je Baustein (Bausteine806)
			Bausteine806.naechster = not Bausteine806.naechster
		"lage_merken":   # 1020.1 A: die Lage jetzt in den Lageplatz (Testmodus.LAGEPLATZ), der eigene Platz bleibt
			var eigen := Spielstand.platz
			buche_spielzeit()
			Spielstand.platz = Testmodus.LAGEPLATZ
			Spielstand.speichere(zustand, held_werte(), platz())
			Spielstand.platz = eigen
			ui.kurz(Sprache.t({"de": "Lage gemerkt.", "en": "Situation saved."}))
		"lage_zurueck":   # 1020.1 A: zurück in die gemerkte Lage; gespeichert wird weiter in den eigenen Platz
			var eigen2 := Spielstand.platz
			var stand := Spielstand.lade(Testmodus.LAGEPLATZ)
			if stand.is_empty():
				ui.kurz(Sprache.t({"de": "Noch keine Lage gemerkt.", "en": "No situation saved yet."}))
				return
			await abblenden(1.0)
			var von2 := karte.id
			zustand = Zustand.aus_daten(stand["zustand"])
			werte = BrsHeld.aus_spiel_daten(stand["held"])
			zustand.koecher_nachtragen(werte)   # K1-120
			_ruhende_plaetze()
			stufe_abgleichen()
			var o: Dictionary = stand["ort"]
			betrete(String(o["karte"]), Vector2i(int(o["x"]), int(o["y"])), String(o["blick"]))
			Spielstand.platz = eigen2
			await ortsworte(von2, false)
			ui.kurz(Sprache.t({"de": "Gemerkte Lage.", "en": "Saved situation."}))
		"einmaliges":   # 1020.1 A: Eingebungen, Kampfhinweise und Ortssätze wie beim ersten Mal
			for f in zustand.flaggen.keys():
				if String(f).begins_with("eingebung_") or String(f).begins_with("kampf_hinweis_"): zustand.flaggen.erase(f)
			Ortsblende.besuche.clear()
			Ortsblende.letzter.clear()
			ui.kurz(Sprache.t({"de": "Eingebungen, Kampfhinweise und Ortssätze wie beim ersten Mal.", "en": "Insights, fight hints and place lines as the first time."}))
		"teleport":
			await abblenden(1.0)
			var von := karte.id
			betrete(String(mit[0]), Vector2i(int(mit[1]), int(mit[2])), String(mit[3]))
			await ortsworte(von, false)
		"kapitelende":   # Hoehle geschafft, Lyra frei, das Amulett in der Tasche, Abend, vor Aldric in seinem Haus
			for f in [Geschichte.INTRO_DONE, Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, Geschichte.KROGG_DEFEATED, Geschichte.GRAK_DEFEATED,
					Geschichte.LYRA_RESCUED, Geschichte.LYRA_GONE]:
				zustand.setze(f)
			if zustand.anzahl("sun_amulet") == 0: zustand.dazu("sun_amulet")
			if zustand.minuten < 18 * 60: zustand.minuten = 20 * 60
			var ziel := Testmodus.vor_aldric()
			if ziel.is_empty(): return
			await abblenden(1.0)
			var von := karte.id
			betrete("elder", ziel[0], ziel[1])
			await ortsworte(von, false)
			ui.sage([{"text": Sprache.t({"de": "Höhle geschafft, Lyra frei, Amulett in der Tasche: sprich mit Aldric.", "en": "Cave cleared, Lyra free, the amulet in your bag: talk to Aldric."})}])
		"station":   # 555: an eine Station von Kapitel 1 mit dem Stand, den ein Spieler dort hat (Testmodus.STATIONEN)
			var ziel := Testmodus.station(String(mit[0]), zustand)
			if ziel.is_empty(): return
			await abblenden(1.0)
			var von := karte.id
			betrete(String(ziel[0]), ziel[1], String(ziel[2]))
			await ortsworte(von, false)
			ui.kurz(String(ziel[3]))
		"ort_neu":   # 555: Merker, Bosse, Truhen, Kraeuter geaendert: der Ort neu aus dem Stand, der Held bleibt, wo er steht
			await abblenden(1.0)
			betrete(karte.id, held.kachel, held.blick())
			await ortsworte(karte.id, false)
			if mit.size() > 0: ui.kurz(String(mit[0]))
		"holen":   # 555 wie alt cheatBring: ein Monster neben den Helden, 2 Minuten friedlich; auch wo sonst keine streifen
			if herde == null:
				herde = Herde.new(karte, self)
				add_child(herde)
				herde.kampf.connect(_kampf_auf_karte)
				herde.bemerkt.connect(_schleichen_bemerkt)
				herde.gemeldet.connect(_am_schutz)
			var de := Sprache.aktiv() == "de"
			ui.kurz(("In der Nähe, 2 Minuten friedlich." if de else "Nearby, peaceful for 2 minutes.") if herde.hole(String(mit[0])) else ("Hier ist kein Platz." if de else "No room here."))
		"zoom":   # 555 Kartenzoom wie alt: gleich sichtbar, auch nach Kneifen
			kamera.fern_neu()
			kamera.nah = false
			kamera.zoom = kamera.fern
			if mit.size() > 0: ui.kurz(String(mit[0]))
		"strahlen":   # 415 (Jerry): Strahlenprobe im Kampfort (kampf/strahlprobe.gd); dort lädt „Zurück“ das Spiel neu
			speichere()
			var s = load("res://kampf/strahlprobe.gd").new()
			get_tree().root.add_child(s)
			get_tree().current_scene.queue_free()
			get_tree().current_scene = s
		"erschaffung_brs":   # 470a B; 834 (Spike, Chef 10.11., 10:21): „Abenteuer beginnen“ speichert das laufende Spiel und beginnt ein neues
			# mit dem Helden nach BRS (zustand.brs) im freien oder gewaehlten Platz
			var ebene := CanvasLayer.new()
			ebene.layer = 40
			ebene.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(ebene)
			var e := ErschaffungBrs.new()
			e.ziel = 0   # 834: erster freier Platz, sind alle belegt, die Platzwahl (795)
			ebene.add_child(e)
			get_tree().paused = true
			var weg := func():
				ebene.queue_free()
				get_tree().paused = false
			e.zurueck.connect(weg)
			e.fertig.connect(func(w):
				weg.call()
				speichere()
				neu_brs = w
				get_tree().reload_current_scene())
		"lage":   # 1156: Lage einer Zeile der Prüfliste (Knopf „Lage herstellen“)
			await lage_herstellen(mit[0])
		"kampf", "probe":
			if not ResourceLoader.exists("res://kampf/kampfort.gd"): return
			await abblenden(1.0)
			# 1034: Probekampf mit dem Spielhelden (mit[4] „spiel“) wie ein Kampf im Spiel, mit Söldner und „Nochmal“
			var spielheld: bool = was == "probe" and mit.size() > 4 and String(mit[4]) == "spiel"
			var pr: Array = [] if was == "kampf" or spielheld else [String(mit[1]), int(mit[2])]
			var ende := await kampf_im_wald(held.kachel, String(mit[0]), pr, "", 0, spielheld)
			while ende == "AGAIN" and was == "probe":   # 1020.2 B: „Nochmal“ mit derselben Wahl
				ende = await kampf_im_wald(held.kachel, String(mit[0]), pr, "", 0, spielheld)
			# 1020.2 B: aus dem Reiter gestartet, führt „Zurück zum Testmenü“ dorthin (Tests rufen ohne das vierte Feld)
			if was == "probe" and mit.size() > 3 and bool(mit[3]) and ende != "NONE": oeffne_menue("test")

# 399.1 Schwarzblende mit Worten wie alt (Ortsblende, 24.1): auf der stehenden Blende Name und Satz, dann steigt der Ort auf;
# 1156 (Vorlage 1020 D Stufe 2): stellt die Lage einer Zeile der Prüfliste her (Testmodus.LAGE_SCHLUESSEL): erst Held und Uhr,
# dann der Ort (Station mit ihrem Stand der Geschichte, Kapitelende oder ort=), dann die Merker der Lage, zuletzt der Probekampf mit
# der Wahl der Lage („Zurück zum Testmenü“ führt wieder in den Reiter). Fehlerhafte Lage: eine Meldung, nichts geändert.
func lage_herstellen(l: Dictionary) -> void:
	var fehler := Testmodus.lage_fehler(l)
	if not fehler.is_empty():
		ui.kurz(Sprache.t({"de": "Lage nicht herstellbar: ", "en": "Cannot set up: "}) + String(fehler[0]))
		return
	Testmodus.lage_schalter(l)   # 1480; 542: ruhig wie „Monster: beachten nicht“ im Reiter, kein Kampf auf dem Weg; nur für diese Lage
	if l.has("stufe"): Testmodus.stufe_setzen(werte, zustand, int(l["stufe"]))
	if l.has("vorraete"): Testmodus.vorraete(werte, zustand)
	if l.has("einmaliges"): await test_tat("einmaliges", [])
	if l.has("uhr"): zustand.minuten = Testmodus.lage_uhr(String(l["uhr"]))
	var merker := func() -> void:
		for w in String(l.get("merker", "")).split(",", false):
			if w.begins_with("-"): zustand.flaggen.erase(w.substr(1))
			else: zustand.setze(w.trim_prefix("+"))
		Testmodus.lage_auftraege(l, zustand)   # 785.8
	# 542 (Fund t284.4: Station „Krogg“ lag vor dem Aushang, „Teleport Dorf“ stand nur im Text): Station mit ort= nimmt den Stand
	# der Station und stellt den Helden an den Ort, eine Blende
	if l.has("station") and l.has("ort") and String(l["station"]) != "Kapitelende":
		Testmodus.station(String(l["station"]), zustand)
		merker.call()
		var o := String(l["ort"]).split(":")
		await test_tat("teleport", [o[0], int(o[1]), int(o[2]), o[3] if o.size() > 3 else held.blick()])
	elif l.has("station"):
		await test_tat("kapitelende" if String(l["station"]) == "Kapitelende" else "station", [String(l["station"])])
		if l.has("merker") or l.has("auftrag") or l.has("unerkundet"):
			merker.call()
			await test_tat("ort_neu", [])
	else:
		merker.call()
		if l.has("ort"):
			var o := String(l["ort"]).split(":")
			await test_tat("teleport", [o[0], int(o[1]), int(o[2]), o[3] if o.size() > 3 else held.blick()])
		elif l.has("merker") or l.has("uhr") or l.has("auftrag") or l.has("unerkundet"):
			await test_tat("ort_neu", [])
	if l.has("zustand"):   # 3.5: Angelegtes auf diese Zustandspunkte
		for g: Variant in werte.ausruestung.values():
			if Abnutzung.nutzt_ab(g): g["haltbar"] = float(l["zustand"])
	var pr := Testmodus.lage_probe(l)
	if not pr.is_empty(): await test_tat("probe", pr)

# [von] leer beim Spielbeginn, [erster] beim ersten Besuch. Ohne daten/intro.json wie bisher nur die Blende
# 698, 1365 (Chef 16.11., 06:55: „Da kann man ja auch eine Blende machen, tatsächlich einmalig … Dann muss der Spieler nicht dumm
# sterben.“): Automatisch misst die Grafik einmal beim ersten Start, hinter einer schwarzen Blende wie die Ortsblende mit den Worten
# [1365.einmessen.*]; sie stehen, bis sie zu lesen sind (Ortsblende.lese_ms), höchstens EINMESS_MAX_MS, mindestens so lange wie die Messung
const EINMESS_MAX_MS := 7000.0
func einmessen(gezeigt := Callable()) -> void:
	if not Grafik.braucht_messung(): return
	var de := Sprache.aktiv() == "de"
	var w: Array = [Grafik.EINMESSEN_TITEL, Grafik.EINMESSEN_TEXT, Grafik.EINMESSEN_WAHL].map(func(x): return String(x[0 if de else 1]))
	var e := Control.new()
	e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	e.mouse_filter = Control.MOUSE_FILTER_STOP   # nichts dahinter nimmt ein Tippen
	e.add_child(Ortsblende.schwarz())
	var mitte := CenterContainer.new()
	mitte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e.add_child(mitte)
	var worte := Ortsblende.worte_spalte(w[0], w[1], w[2])
	worte.custom_minimum_size.x = get_viewport().get_visible_rect().size.x - 2 * 36 * Ortsblende.DP
	worte.modulate.a = 0.0
	mitte.add_child(worte)
	ui.add_child(e)
	var bis := Time.get_ticks_msec() + minf(Ortsblende.lese_ms(String(w[0] + w[1] + w[2]).length(), Ortsblende.daten()), EINMESS_MAX_MS)
	var ein := create_tween()
	ein.tween_property(worte, "modulate:a", 1.0, 0.4)
	await ein.finished
	if gezeigt.is_valid(): await gezeigt.call()   # Bildlauf --grafik698: knipsen, wenn die Worte stehen
	await Grafik.messen(get_tree())
	while Time.get_ticks_msec() < bis: await get_tree().process_frame
	var tw := create_tween()
	tw.tween_property(worte, "modulate:a", 0.0, 0.4)
	await tw.finished
	e.queue_free()

# 4.5 (Chef 10.12., 18:12: „alle Szenarien, wo halt es länger dauert“): vor einem langen Ortsaufbau außerhalb des Hauptmenüs
# (Rückkehr, nachdem Android das Spiel beendet hat; neues Spiel nach dem Vorspann; Erwachen nach einer Niederlage an einem anderen
# Ort; Morgen nach dem Kapitelende) dieselbe Ladeblende wie nach „Weiter“: Schwarz, Name, Glut, Bild des Orts. Türen nicht (Chef 18:12);
# seit Chef 26.12. („Ja, dann Haustüren nicht.“) auch beim Wechsel zu Fuß in ein anderes Gebiet (_geh_hinaus), seit Chef 29.12. auch hinaus ins Dorf (Ladebild.beim_wechsel).
# Gibt das Bild zurück; danach betrete() und ortsworte(…, lange(), bild). Ohne Bildschirm (Tests) und ohne intro.json nichts.
var _ladeblende: Control
var ladeblende_fuer := []   # für welche Orte eine Ladeblende verlangt wurde, auch ohne Bildschirm (tests/ladebild_wechsel.gd)

func ladeblende_vor(karte_id: String, kachel: Vector2i) -> String:
	ladeblende_fuer.append([karte_id, kachel])
	if not Zwischenbild.da() or DisplayServer.get_name() == "headless": return ""
	Ladebild.vorlade(karte_id, zustand.minuten, kachel)
	var lb := Ladebild.blende(Hauptmenue.ortsname(karte_id), Ladebild.wahl)
	_ladeblende = lb[0]
	_ladeblende.modulate.a = 0.0
	ui.add_child(_ladeblende)
	var tw := create_tween()
	tw.tween_property(_ladeblende, "modulate:a", 1.0, Hauptmenue.weiter_ms("schwarz_ms") / 1000.0)
	await tw.finished
	for i in 2: await RenderingServer.frame_post_draw   # die Blende steht auf dem Schirm, bevor der Aufbau das Spiel anhält
	return String(lb[1])

## steht eine Ladeblende (ladeblende_vor), bleibt der Name in der Ortsblende danach stehen
func lange() -> bool: return _ladeblende != null

func ortsworte(von: String, erster: bool, steht := false, bild := "") -> void:   # 4.5 bild: Ladebild aus „Weiter“, bleibt stehen
	await einmessen()   # 698, 1365: vor den Worten des Orts, einmal beim ersten Start
	if not Zwischenbild.da():
		await abblenden(0.0)
		return
	var a := Ortsblende.art_fuer(von, karte.id, erster)
	Ortsblende.merke(karte.id)
	var satz = null
	if a == "FULL":
		var z := RandomNumberGenerator.new()
		z.randomize()
		satz = Ortsblende.waehle(Ortsblende.saetze(karte.id, zustand, tageszeit() == "nacht"), Ortsblende.letzter.get("satz"), z)
		if satz != null: Ortsblende.letzter["satz"] = satz
	var o := Ortsblende.new(a, karte.name(), satz, steht, bild)
	ui.add_child(o)
	ortsblende = o
	if _ladeblende: _ladeblende.queue_free(); _ladeblende = null   # 4.5: die Ortsblende steht an ihrer Stelle
	blende.color.a = 0.0   # das Schwarz traegt jetzt die Ortsblende
	await o.fertig
	o.queue_free()
	Messung.blende(false)
	klang("verhuelle", [false])   # 319: Effekte und Musik erst, wenn der Ort da ist

# 399.1 Zwischensequenz (Zwischenbild, 69): ueber allem, laeuft auch, wenn das Spiel steht; ohne daten/intro.json gleich vorbei
# ---------------------------------------------------------------- Kapitelende (537, Game.kt Cmd.ChapterEnd, TempleScene, Morning)

# Mode.ChapterEnd (ChapterEndScreen): schwarz bis „Weiter“, dann speichern (vm.save) und weiter (Game.advance); Musik CHAPTER_END
# (App.kt). Die Welt dahinter wird schon schwarz, damit nach Schirm und Tempelszene der Morgen aus dem Schwarz aufsteigt.
func kapitelende() -> void:
	held.halt(); held.richtung = Vector3.ZERO
	blende.color.a = 1.0
	klang("spiele_szene", ["CHAPTER_END"])
	var ebene := CanvasLayer.new()
	ebene.layer = 40
	ebene.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ebene)
	var s := KapitelSchirm.new(held_werte(), Geschichte.CHAPTER_END_TEXT)
	ebene.add_child(s)
	get_tree().paused = true
	await s.weiter
	get_tree().paused = false
	ebene.queue_free()
	speichere()
	weiter()

# Mode.TempleScene (TempleSceneScreen, 68): die Bilder der Morgenandacht ueber dieselbe Uhr wie das Intro, Musik TEMPLE (App.kt);
# vorbei oder uebersprungen: weiter (vm.endTemple)
func tempelszene() -> void:
	klang("spiele_szene", ["TEMPLE"])
	get_tree().paused = true
	await zwischenbild("tempel")
	get_tree().paused = false
	weiter()

# Cmd.Morning: die Nacht zaehlt als Rast (68g): ganz geheilt, Rast vorbei, die Uhr bei Sonnenaufgang des naechsten Tages, der Held
# dort, wo ihn der Morgen findet (auch Wiederkehrort), lange Rast fuer heute verbraucht; brannte der Funke, ist die erste Zeile
# nach dem Erwachen, dass er erloschen ist (84.5). Was die Szene danach sagt (Lyra), kommt erst, wenn der Ort aufgeblendet ist.
func morgen(ort: Dictionary) -> void:
	Rast.heilen(zustand, held_werte())
	var funkte := zustand.funke
	Rast.endet(zustand)
	if zustand.minuten >= SONNENAUFGANG: zustand.tag += 1
	zustand.minuten = SONNENAUFGANG
	zustand.wiederkehr = ort.duplicate()
	zustand.lange_rast_tag = zustand.tag
	var rest := szene.duplicate()
	szene.clear()
	if funkte: rest.push_front({"art": "sagen", "text": Sprache.r("sparkFaded")})
	klang("verhuelle", [true])
	blende.color.a = 1.0
	var nachts := zustand.minuten >= 21 * 60 or zustand.minuten < 5 * 60   # Licht zur neuen Stunde wie raste()
	if (licht.ziel > 0.5) != nachts: licht.umschalten()
	var von := karte.id
	var bild := ""
	if String(ort["karte"]) != von: bild = await ladeblende_vor(String(ort["karte"]), Vector2i(int(ort["x"]), int(ort["y"])))   # 4.5: Morgen an einem anderen Ort
	betrete(String(ort["karte"]), Vector2i(int(ort["x"]), int(ort["y"])), String(ort.get("blick", "DOWN")))
	if lange(): await ortsworte(von, false, true, bild)
	else: await abblenden(0.0)
	spiele(rest)

func zwischenbild(art: String) -> void:
	if not Zwischenbild.da(): return
	var ebene := CanvasLayer.new()
	ebene.layer = 60
	ebene.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ebene)
	var z := Zwischenbild.new(art, get_node_or_null("/root/Klang"))
	ebene.add_child(z)
	await z.fertig
	ebene.queue_free()

# 399.1 Game.heroInDark: nachts draussen, in der Hoehle immer
func im_dunkeln() -> bool:
	var art := String(karte.daten.get("art", ""))
	return (licht.ist_nacht() and art != "INTERIOR") or art == "CAVE"   # 539 Game.isNight

## K1-120: der Koecher auf dem Ruecken zeigt, ob noch Pfeile da sind
func koecher_zeigen() -> void:
	var sk := Gebiet.finde(held.modell, "Skeleton3D") as Skeleton3D if held.modell else null
	if sk != null: HeldFigur.setze_koecher_voll(sk, Pfeile.summe(zustand.koecher, HeldFigur.koecher_gruppe(werte.waffe())) > 0)

## 1168 (410, Chef 31.10., 21:17: Waffen „innen ausgeblendet“, nach 417 geblieben): in Schenke, Laden und Haus traegt die Figur keine
## Waffe, weder in der Haupthand noch eine Waffe in der Nebenhand (Dolch); Schild und Fackel bleiben. Die Ausruestung im Spielstand bleibt,
## nur die Figur der Welt zeigt sie nicht; draussen (Blende an der Tuer, betrete) ist sie wieder da
func figur_wahl() -> Dictionary:
	var w := HeldFigur.wahl(held_werte(), zustand)
	if karte == null or String(karte.daten.get("art", "")) != "INTERIOR": return w
	var aus: Dictionary = (w.get("ausruestung", {}) as Dictionary).duplicate()
	aus.erase("MAIN_HAND")
	var neben = aus.get("OFF_HAND")
	var nb := String(neben.get("base", "")) if neben is Dictionary else ""
	if nb != "" and Beute.grundformen().has(nb) and Beute.ist_waffe(Beute.grundform(nb)): aus.erase("OFF_HAND")
	w["ausruestung"] = aus
	return w

# 522 (Chef 03.11., 23:33): Schild, Waffe, Kleidung aus Testmenue oder Ausruestungsschirm gleich am Helden, nicht erst nach Kartenwechsel
func held_figur_neu(vorher: String) -> void:
	var w := figur_wahl()
	if held == null or JSON.stringify(w) == vorher: return
	held.neu_figur(w)

## Satz am Schutzort (Garrick, Morwen); wehren sie mehrere Tiere ab, bleibt er stehen, statt je Tier neu zu beginnen
func _am_schutz(t: String) -> void:
	if not ui.zeigt_kurz(t): ui.kurz(t)

# 531 (wie alt WorldScreen lastWardOff: wer am Schutzort steht, npc.x == wo.x): die Person naechst der Mitte nimmt die Fackel
func _abwehr(schutz: Dictionary, wo: Vector3) -> void:
	var mitte := Vector2i(int(schutz.get("x", -99)), int(schutz.get("y", -99)))
	var r := int(schutz.get("radius", 0)) + 1
	var wer: Leute = null
	var best := 999
	for l in leute.get_children():
		if not (l is Leute) or not l.da or l.drinnen: continue
		var d := absi(l.kachel.x - mitte.x) + absi(l.kachel.y - mitte.y)
		if d <= r and d < best: best = d; wer = l
	if wer: wer.wehre_ab(wo)

func fackel_neu() -> void:
	if held: held.fackel_neu(Menue.fackel(held_werte()), String(karte.daten.get("art", "")) == "INTERIOR", String(karte.daten.get("art", "")) == "CAVE")

# 538, 870.4: die Heldenstufe steht im Stand nach BRS (zustand.brs_stufe, Kampf und Uebung schreiben hinein); der Held spiegelt sie,
# eine Stufe hoeher heilt ganz (Jerry 870.5: Leben und Mana voll)
func stufe_abgleichen() -> void:
	var h := held_werte()
	var neu := zustand.stufe()
	if neu > h.stufe:
		h.stufe = neu
		h.voll()
	else:
		h.stufe = neu
		h.begrenze()

# 543, 870.4: Startgold und Heiltraenke fuer jede Herkunft gleich (werte.json „wirtschaft“ startgold, start_heiltraenke);
# K1-090: Herumtreiber startet mit 2 Dietrichen (werte.json „wirtschaft“ start_dietriche)
static func startvorrat(z: Zustand) -> void:
	var wi: Dictionary = BrsHeld.lade().get("wirtschaft", {})
	z.gold = int(wi.get("startgold", 20))
	z.dazu("potion", int(wi.get("start_heiltraenke", 2)))
	var hk := String(z.brs.get("herkunft", ""))
	var diet := int((wi.get("start_dietriche", {}) as Dictionary).get(hk, 0))
	if diet > 0: z.dazu("lockpick", diet)
	var pfeile: Dictionary = (Pfeile.w()["start"] as Dictionary).get(hk, {})   # K1-120
	for id: String in pfeile: z.dazu(id, int(pfeile[id]))

func held_werte() -> BrsHeld:
	if werte == null:
		werte = BrsHeld.aus_daten(zustand.brs) if not zustand.brs.is_empty() else BrsHeld.neu()
		werte.name = zustand.name
		# 2125 (Fund Jana 30.11.: Held am Brunnen nackt): ohne starte() (Bildskripte, Filme) mit der Startausruestung wie ein neues Spiel;
		# seit 431h zeigt ein leerer Platz den Leib
		if zustand.brs.is_empty(): werte.ausstatten(zustand.neue_uid)
		_ruhende_plaetze()
		werte.voll()
	if not zustand.fert.is_empty(): werte.geuebt = zustand.fert["werte"]   # 471: was er seither geuebt hat
	return werte

func platz() -> Dictionary:
	return {"karte": karte.id, "x": held.kachel.x, "y": held.kachel.y, "blick": held.blick()}

func oeffne_rast(ort: String) -> void:
	rast_ort = ort
	rast_notiz = ""
	rast_zweites = randf() < 0.5   # Rowena sagt das eine oder das andere
	held.halt()
	held.richtung = Vector3.ZERO
	zeige_rast()

# RestBody: Feuer kurz und lang; Theke Met, Fleisch (525, solange der Held welches traegt) und Zimmer; Bett Zimmer
func zeige_rast() -> void:
	var z := zustand
	var lang_ok := Rast.lange_erlaubt(z)
	var titel := Sprache.r({"feuer": "ask", "schenke": "tavern", "zimmer": "room"}[rast_ort])
	var zeilen_: Array = []
	if rast_ort != "feuer": zeilen_.append("%d %s" % [z.gold, Sprache.u("gold")])   # 557 (Chef 19:54): „23 Gold“
	if rast_ort == "schenke": zeilen_.append(Rast.rowena_sagt(z, held_werte().name, rast_zweites))
	var k: Array = []
	if rast_ort == "feuer":
		k.append({"text": Sprache.r("short"), "info": Sprache.r("shortDoes"), "id": "kurz"})
		k.append({"text": Sprache.r("long"), "info": Sprache.r("longDoes" if lang_ok else "longDone"), "an": lang_ok, "id": "lang"})
		if z.anzahl("raw_meat") > 0:   # [972.kochen.knopf]
			k.append({"text": Sprache.r("roastButton"), "info": "%d× %s" % [z.anzahl("raw_meat"), Laden.name("raw_meat")], "id": "braten"})
		for gruppe: String in Pfeile.gruppen():   # K1-120; K1-121: je Waffe
			if z.hat_waffe(held_werte(), gruppe):
				k.append({"text": Sprache.t(Rast.schnitzen_text(gruppe)), "info": Rast.schnitzen_info(z, held_werte(), gruppe), "an": Rast.schnitzbar(z, held_werte(), gruppe) > 0, "id": "schnitzen:" + gruppe})
		if z.anzahl("roast_meat") > 0:   # Chef 28.12., 18:46: „wenn man isst, wäre die Aktion ja auch ganz schön“
			k.append({"text": "Essen" if Sprache.aktiv() == "de" else "Eat", "id": "essen",   # wie der Knopf in der Tasche (menue.gd)
				"info": " · ".join(["%d× %s" % [z.anzahl("roast_meat"), Laden.name("roast_meat")]] + LadenSchirm.kurz("roast_meat", held_werte()))})
	else:
		if rast_ort == "schenke" and not z.betrunken():
			var preis := Rast.met_preis(z)
			k.append({"text": Sprache.r("meadBuy", [preis]), "info": Sprache.r("meadDoes"), "an": z.gold >= preis, "id": "met"})
		if rast_ort == "schenke" and z.anzahl("raw_meat") > 0:   # 525 (RestScreen.kt 113–122): Rowena kauft rohes Fleisch
			k.append({"text": Sprache.r("meatSell", [Rast.fleisch_preis(z, held_werte())]), "info": "%d× %s" % [z.anzahl("raw_meat"), Laden.name("raw_meat")], "id": "fleisch"})
		k.append({"text": Sprache.r("roomBuy", [Rast.ZIMMER_PREIS]), "info": Sprache.r("roomDoes" if lang_ok else "longDone"),
			"an": lang_ok and z.gold >= Rast.ZIMMER_PREIS, "id": "lang"})
	if Spielstaende.entwurf == "B":
		zeige_rastfeld(titel, zeilen_, k)
		return
	ui.zeige_wahl(titel, zeilen_, k, Sprache.r("leave"), rast_notiz)

# 549 in 557 (Archiv 05.11., 08:18: „557 wie gebaut“): die Rast im Stil B (rastfeld.gd) statt der allgemeinen Wahl; je Wahl Name und
# Dauer oder Preis aus dem Text („Kurze Rast · 1 Stunde“), was sie bringt, und ein Zeichen wie in den Bildern 557 (Uhr, Mond, Krug,
# Keule, Bett); Gold als kleine Angabe unter dem Titel, Rowenas Satz darunter, an der Theke das Wirtshausschild
const RAST_ZEICHEN := {"kurz": "CLOCK", "lang": "MOON", "met": "MUG", "fleisch": "MEAT", "braten": "REST", "essen": "MEAT"}
var rast_feld: Rastfeld

func zeige_rastfeld(titel: String, zeilen_: Array, k: Array) -> void:
	rast_feld_zu()
	var wahlen: Array = []
	for e in k:
		var t := String(e["text"]).split(" · ")
		var id := String(e["id"])
		wahlen.append({"id": id, "name": t[0], "dauer": t[1] if t.size() > 1 else "", "tut": String(e.get("info", "")), "an": bool(e.get("an", true)),
			"zeichen": "BED" if id == "lang" and rast_ort != "feuer" else String(RAST_ZEICHEN.get(id, "CLOCK"))})
	var unter := String(zeilen_[0]) if rast_ort != "feuer" and not zeilen_.is_empty() else ""
	var rest: Array = zeilen_.slice(1) if unter != "" else zeilen_
	rast_feld = Rastfeld.neu("B", titel, unter, wahlen, Sprache.r("leave"), rast_notiz, rest, "SCHENKE" if rast_ort == "schenke" else "REST")
	rast_feld.gewaehlt.connect(_rast_wahl)
	Zurueck.melde(rast_feld, func(): _rast_wahl(""))   # 416.1: die Android-Taste wie „‹ Zurück“
	ui.add_child(rast_feld)

func rast_feld_zu() -> void:
	if rast_feld and is_instance_valid(rast_feld): rast_feld.queue_free()
	rast_feld = null

func _rast_wahl(id: String) -> void:
	if rast_ort == "": return
	var gold := zustand.gold
	match id:
		"":
			rast_ort = ""
			rast_feld_zu()
			ui.schliesse_wahl()
			weiter()
			_steht_auf(held.kachel)
		"met":
			rast_notiz = Rast.met_trinken(zustand, held_werte().name)
			speichere()   # 525: wie alt vm.save() nach dem Met
			zeige_rast()
		"fleisch":
			rast_notiz = Rast.fleisch_verkaufen(zustand, held_werte())
			speichere()
			zeige_rast()
		"braten":
			await brate()
			return
		"essen":
			if ess_flaeche != null: return
			var hatte := zustand.anzahl("roast_meat")
			rast_notiz = Menue.benutze(zustand, held_werte(), "roast_meat", Callable())
			var ass := zustand.anzahl("roast_meat") < hatte
			if ass: klang("effekt", ["heal"])   # wie aus der Tasche (menue.gd benutze_mit_klang)
			speichere()
			if ass: await iss_am_feuer()
			else: zeige_rast()
			return
		"schnitzen:Bogen", "schnitzen:Armbrust":
			await schnitze_am_feuer(id.get_slice(":", 1))
			return
		"kurz", "lang":
			await raste(id)
			return
	if id != "" and zustand.gold != gold: klang("tat", ["muenzen"])   # Met, Fleisch

## K1-120: Pfeile schnitzen, die Zeit vergeht unter der Blende wie bei der Rast; danach wieder das Rastfeld mit dem Ergebnis
func schnitze_am_feuer(gruppe: String) -> void:
	rast_feld_zu()
	ui.schliesse_wahl()
	await abblenden(1.0)
	await _rast_worte(Sprache.t(Rast.schnitzen_text(gruppe)), Sprache.r("hourGone"))
	rast_notiz = Rast.schnitze(zustand, held_werte(), gruppe)
	stufe_abgleichen()
	koecher_zeigen()
	licht_nach_uhr(true)
	kamera.springe()
	speichere()
	await abblenden(0.0)
	zeige_rast()

## 966: der Held hockt sich ans Feuer und brät (held.gd hocke), der Ring liegt um das Feuer; danach wieder das Rastfeld mit dem Ausgang.
## Solange bleibt rast_ort gesetzt: Uhr und Monster stehen, das Menue geht nicht auf. Knoepfe und Leisten sind so lange weg
var bratring: Bratring
func brate() -> void:
	if bratring != null: return
	rast_feld_zu()
	ui.schliesse_wahl()
	var ebene := CanvasLayer.new()
	ebene.layer = 39
	add_child(ebene)
	bratring = Bratring.new()
	ebene.add_child(bratring)
	var hud := ui.visible
	ui.visible = false
	var ort := feuer_ort()
	var werte_ := Rast.braten_werte()
	var zurueck := _brat_blick(ort)
	var leicht := Rast.braet_leicht(held_werte())
	bratring.satz.visible = not leicht   # schon beim Hinhocken: der Ring ist zu schnell, um ihn dann erst zu lesen
	await get_tree().create_timer(held.hocke(ort, _brat_ort(ort)) if held else 0.0).timeout
	var gut := true
	if leicht:
		await get_tree().create_timer(float(werte_["leicht_s"])).timeout
		if held and held.feuerhaende: held.feuerhaende.fleisch_fertig(true)
		await get_tree().create_timer(float(werte_["urteil_s"])).timeout
	else:
		gut = await bratring.lauf(Rast.braten_ring(held_werte()), Rast.braten_fenster(held_werte()), ort + Vector3.UP * 0.3 if ort != Vector3.INF else ort)
		klang("effekt", ["brand", 0.6] if gut else ["ring_daneben", 0.7])
		if held and held.feuerhaende: held.feuerhaende.fleisch_fertig(gut)
		await get_tree().create_timer(float(werte_["urteil_s"])).timeout
	bratring.halt = false
	bratring.queue_redraw()
	rast_notiz = Rast.braten(zustand, held_werte(), gut, bratring.t_ms < bratring.ring_ms)
	speichere()
	zurueck.call()
	if held:
		await get_tree().create_timer(held.steh_auf()).timeout
		held.nimm_auf()
	ebene.queue_free()
	bratring = null
	ui.visible = hud
	zeige_rast()

## Chef 28.12., 21:08: der Held hockt sich ans Feuer und isst; gebucht, geheilt und gespeichert ist schon vorher. Ein Tipp irgendwo oder
## die Android-Taste bricht ab (niemand muss warten); das Rastfeld deckt, waehrend er aufsteht
var ess_flaeche: Control
func iss_am_feuer() -> void:
	var ort := feuer_ort()
	if held == null or ort == Vector3.INF:
		zeige_rast()
		return
	rast_feld_zu()
	ui.schliesse_wahl()
	var ebene := CanvasLayer.new()
	ebene.layer = 39
	add_child(ebene)
	var ab := [false]
	ess_flaeche = Control.new()
	ess_flaeche.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ess_flaeche.mouse_filter = Control.MOUSE_FILTER_STOP
	ess_flaeche.gui_input.connect(func(e: InputEvent) -> void: if Spielstaende.tipp(e) and e.is_pressed(): ab[0] = true)
	Zurueck.melde(ess_flaeche, func() -> void: ab[0] = true)
	ebene.add_child(ess_flaeche)
	var hud := ui.visible
	ui.visible = false
	var zurueck := _brat_blick(ort)
	var warte := func(s: float) -> void:
		while s > 0.0 and not ab[0]:
			await get_tree().process_frame
			s -= get_process_delta_time()
	await warte.call(held.hocke_zum_essen(ort))
	if not ab[0]: await warte.call(held.iss(true))
	zurueck.call()
	held.steh_auf()
	ebene.queue_free()
	ess_flaeche = null
	ui.visible = hud
	zeige_rast()

## Kamera sanft auf Held und Feuer (Nahstufe der Karte, kamera.gd folge zieht nach); gibt den Rueckweg
var _blick_zurueck: Tween   # Rueckfahrt; wer waehrenddessen wieder isst oder braet, behaelt den Zoom von davor
var _blick_zoom := 0.0
func _brat_blick(ort: Vector3) -> Callable:
	if held == null or kamera == null or ort == Vector3.INF: return func() -> void: pass
	if _blick_zurueck and _blick_zurueck.is_running():
		_blick_zurueck.kill()
		if kamera.ziel != held: kamera.ziel.queue_free()
	else: _blick_zoom = kamera.zoom
	var war_zoom := _blick_zoom
	var a: Dictionary = Leute.ruhe_daten()["arme"]
	var s := float(a["braten_blick_s"])
	var mitte := Node3D.new()
	held.get_parent().add_child(mitte)
	mitte.global_position = held.global_position
	kamera.ziel = mitte
	var hin := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hin.tween_property(kamera, "zoom", Kamera.NAH, s)
	hin.tween_property(mitte, "global_position", (held.global_position + ort) * 0.5 + Vector3.UP * float(a["braten_blick_hoch_m"]), s)
	return func() -> void:
		hin.kill()
		var her := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_blick_zurueck = her
		her.tween_property(kamera, "zoom", war_zoom, s)
		her.tween_property(mitte, "global_position", held.global_position, s)
		her.chain().tween_callback(func() -> void:
			if kamera.ziel == mitte: kamera.ziel = held
			mitte.queue_free())

## wo das Fleisch liegt (Welt): in der Glut zum Helden hin und auf der Seite der Kamera, neben dem Kessel ueber der Feuermitte
func _brat_ort(ort: Vector3) -> Vector3:
	if held == null or ort == Vector3.INF: return ort
	var a: Dictionary = Leute.ruhe_daten()["arme"]
	var zu := held.global_position - ort
	zu = Vector3(zu.x, 0.0, zu.z).normalized()
	var quer := zu.cross(Vector3.UP)
	if kamera and quer.dot(kamera.global_basis.z) < 0.0: quer = -quer
	return ort + zu * float(a["braten_zu_m"]) + quer * float(a["braten_quer_m"]) + Vector3.UP * float(a["braten_hoch_m"])

## die Feuerstelle neben dem Helden (Welt), zuerst die vor ihm; INF ohne
func feuer_ort() -> Vector3:
	if held == null: return Vector3.INF
	for d: Vector2i in [Vector2i(roundi(sin(held.rotation.y)), roundi(cos(held.rotation.y)))] + NACHBARN:
		if rast_kachel(held.kachel + d) == "feuer": return held.get_parent().to_global(karte.kachel_pos(held.kachel + d))
	return Vector3.INF

## 753: Name der Rast ueber dem Satz der Blende, aus dem Text der Wahl („Lange Rast · 8 Stunden“, „Zimmer · 5 Gold“)
static func rast_name(art: String, ort: String) -> String:
	var schluessel := "short" if art == "kurz" else ("long" if ort == "feuer" or ort == "" else "roomBuy")
	return Sprache.r(schluessel).split(" · ")[0]

## nach einer gelungenen Rast (Ergebnis [r] von Rast.rasten): der Held steht am Platz der Rast, dann wird gespeichert
## (Handbuch „speichert von selbst, wenn du rastest“, Bello 27.12.)
func rast_fertig(r: Dictionary) -> void:
	rast_ort = ""
	var neu: Dictionary = r.get("ort", {})
	if not neu.is_empty() and String(neu["karte"]) == karte.id: held.setze(Vector2i(int(neu["x"]), int(neu["y"])), String(neu["blick"]))
	speichere()

# die Welt wird schwarz, die Zeit vergeht (Satz in Gold), dann die Welt zur neuen Stunde mit dem Satz der Rast
func raste(art: String) -> void:
	var ort := rast_ort
	rast_feld_zu()
	ui.schliesse_wahl()
	if ort != "feuer": klang("tat", ["muenzen"])   # das Zimmer, vor der Blende (darin schweigt alles)
	await abblenden(1.0)
	await _rast_worte(rast_name(art, ort), Sprache.r("hourGone" if art == "kurz" else "hoursGone"))
	var r := Rast.rasten(zustand, held_werte(), art, ort, platz())
	if r.has("nein"):
		rast_notiz = String(r["nein"])
		await abblenden(0.0)
		zeige_rast()
		return
	rast_fertig(r)
	licht_nach_uhr(true)   # Licht zur neuen Stunde (555, 539: die Uhr fuehrt das Licht)
	kamera.springe()
	await abblenden(0.0)
	klang("tat", ["heilen"])
	var zeilen_: Array = []
	for t in r["zeilen"]: zeilen_.append({"text": t})
	zeige_zeilen(zeilen_)

## die Worte unter der Blende, waehrend Zeit vergeht (Rast, Schnitzen)
func _rast_worte(name_: String, satz: String) -> void:
	# 753 (Chef 09.11., 14:09: „klein und futzelig … nicht wie unser neues Design“): wie die Ortsblende (556) die Rast klein und
	# gesperrt, Goldstrich, der Satz in Alegreya; die Worte kommen, stehen, gehen wie alt (RestScreen.kt: 500, 1300, 400 ms)
	var mitte := CenterContainer.new()
	mitte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mitte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var worte := Ortsblende.worte_spalte(name_, satz)
	worte.custom_minimum_size.x = get_viewport().get_visible_rect().size.x - 2 * 36 * AktionsKnopf.DP
	worte.modulate.a = 0.0
	mitte.add_child(worte)
	blende.add_child(mitte)
	var tw := create_tween()
	tw.tween_property(worte, "modulate:a", 1.0, 0.5)
	tw.tween_interval(1.3)
	tw.tween_property(worte, "modulate:a", 0.0, 0.4)
	await tw.finished
	mitte.queue_free()

# ---------------------------------------------------------------- Laden (390, ShopScreen.kt): Dinge kaufen (Menge waehlen, 59.5),
# Verkaeufliches aus der Tasche verkaufen, die letzten fuenf Verkaeufe zurueckkaufen, bei Morwen brauen; Ausruestung bei Thessa
# kaufen (Tragbares zuerst, 59.2), ueberall verkaufen (Seltenes zuerst), Gewoehnliches auf einmal.
# 416.3 (Chef 31.10.): bildschirmfuellend wie alt (ladenschirm.gd, ShopScreen.kt); zu: die Szene geht weiter (Game.advance)
func oeffne_laden(waren: Array, brauen: bool, nur_vorraete := false, wer := "") -> void:
	laden = Laden.new(waren, brauen, Ansehen.rabatt(zustand, wer))   # 3.3: Nachlass nach dem Ruf beim Haendler [wer]
	laden.nur_vorraete = nur_vorraete   # 842: Osric verkauft nur Verbände
	held.halt()
	held.richtung = Vector3.ZERO
	var ebene := CanvasLayer.new()
	ebene.layer = 40
	add_child(ebene)
	laden_schirm = LadenSchirm.new(held_werte(), zustand, laden)
	laden_schirm.am_kessel = brauen and not kessel_platz().is_empty()   # K1-051
	laden_schirm.selbst.connect(braue_am_kessel)
	ebene.add_child(laden_schirm)
	laden_schirm.zu.connect(func():
		ebene.queue_free()
		laden = null
		laden_schirm = null
		koecher_zeigen()   # K1-120: vielleicht wieder voll
		weiter()
		var auf := zustand.fert_notiz()   # 471: „Handeln ↑ 3“ nach dem Laden
		if auf != "": ui.kurz(auf)
		_steht_auf(held.kachel))

## K1-051: [Feuerkachel, Kachel daneben, auf der der Held braut] beim naechsten Feuer in „sud“ kessel_felder; leer ohne. Steht er schon
## daneben, bleibt er stehen; besetzte Kacheln (Morwen) zaehlen nicht
func kessel_platz() -> Array:
	if held == null or karte == null: return []
	var weit := int(Laden.sud_werte()["kessel_felder"])
	var best: Array = []
	var best_w := INF
	for dy in range(-weit, weit + 1):
		for dx in range(-weit, weit + 1):
			var f := held.kachel + Vector2i(dx, dy)
			if rast_kachel(f) != "feuer": continue
			var t := _platz_neben(f)
			var w := Vector2(t - held.kachel).length()
			if t.x >= 0 and w < best_w:
				best_w = w
				best = [f, t]
	return best

## die naechste freie Kachel neben [f], auf der der Held stehen kann; (-1, -1) ohne
func _platz_neben(f: Vector2i, seiten := NACHBARN) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_w := INF
	for d: Vector2i in seiten:
		var t := f + d
		if not karte.begehbar(t) or leute_liste().any(func(l: Leute) -> bool: return l.kachel == t): continue
		var w := Vector2(t - held.kachel).length()
		if w < best_w:
			best_w = w
			best = t
	return best

## K1-051 (966 Alchemie „mit Ring“): der Laden weicht, der Held geht an den Kessel, beugt sich darueber und ruehrt, der Ring liegt um den
## Kessel; danach wieder der Laden mit dem Ausgang. Gebucht und gespeichert wird erst nach dem Ring: endet die App davor, fehlt nichts.
## Solange bleibt laden gesetzt: Uhr und Monster stehen, das Menue geht nicht auf
func braue_am_kessel(r: Dictionary, n: int) -> void:
	if bratring != null or laden == null: return
	var platz_ := kessel_platz()
	if platz_.is_empty(): return
	var ebene := CanvasLayer.new()
	ebene.layer = 39
	add_child(ebene)
	bratring = Bratring.new()   # deckt gleich alles ab: unterwegs lenkt niemand
	ebene.add_child(bratring)
	laden_schirm.visible = false
	var hud := ui.visible
	ui.visible = false
	var w := Laden.sud_werte()
	var leicht := Laden.sud_leicht(held_werte(), r)
	await _an_den_kessel(platz_[0], platz_[1], float(w["geh_max_s"]))
	var ort := held.get_parent().to_global(karte.kachel_pos(platz_[0])) as Vector3
	var a: Dictionary = Leute.ruhe_daten()["arme"]
	var topf := ort + Vector3.UP * float(a["ruehren_hoch_m"])
	var zurueck := _brat_blick(ort)
	await get_tree().create_timer(held.ruehre(topf)).timeout
	var guete := "leicht"
	if leicht: await get_tree().create_timer(float(w["leicht_s"])).timeout
	else:
		var gut := await bratring.lauf(Laden.sud_ring(held_werte()), Laden.sud_fenster(held_werte()), topf)
		guete = Laden.sud_guete(gut, bratring.t_ms - bratring.ring_ms)
	if guete == "daneben": klang("effekt", ["ring_daneben", 0.7])
	else: klang("tat", ["brauen"])
	await get_tree().create_timer(float(w["urteil_s"])).timeout
	bratring.halt = false
	bratring.queue_redraw()
	var satz := laden.braue_selbst(zustand, held_werte(), r, n, guete)
	speichere()
	zurueck.call()
	await get_tree().create_timer(held.ruehre_aus()).timeout
	held.nimm_auf()
	ebene.queue_free()
	bratring = null
	ui.visible = hud
	laden_schirm.visible = true
	laden_schirm.sage(satz)
	laden_schirm.baue()

func _an_den_kessel(feuer: Vector2i, stand: Vector2i, max_s: float) -> void:
	if held.kachel != stand and held.geh_zu(karte.kachel_pos(stand)):
		while held.weg.size() > 0 and max_s > 0.0:
			await get_tree().process_frame
			max_s -= get_process_delta_time()
		held.halt()
	if held.kachel != stand: held.setze(stand)   # verstellt: er steht trotzdem am Kessel
	var nah := karte.kachel_pos(stand) - karte.kachel_pos(feuer)   # dichter heran, auf seiner Kachel: sonst reicht der Stock nicht hinein
	nah = karte.kachel_pos(feuer) + nah.normalized() * float(Leute.ruhe_daten()["arme"]["ruehren_stand_m"])
	held.weg.append(Vector3(nah.x, held.position.y, nah.z))
	while held.weg.size() > 0 and max_s > 0.0:
		await get_tree().process_frame
		max_s -= get_process_delta_time()
	held.halt()
	var hin := karte.kachel_pos(feuer) - held.position
	var yaw := atan2(hin.x, hin.z)
	held.drehe_zu(yaw, true)
	while held.wende != "": await get_tree().process_frame
	held.rotation.y = yaw

# 3.5: Borins Liste ueber allem wie der Laden; zu: sein Satz danach, dann weiter
var reparatur_schirm: ReparaturSchirm
func oeffne_reparatur(wer: String, selbst := false) -> void:
	held.halt()
	held.richtung = Vector3.ZERO
	var ebene := CanvasLayer.new()
	ebene.layer = 40
	add_child(ebene)
	reparatur_schirm = ReparaturSchirm.new(held_werte(), zustand, wer, selbst)
	reparatur_schirm.bezahlt.connect(klang.bind("tat", ["muenzen"]))   # K1-083 (Chef 31.12.): Münzen, je Bezahlung einmal
	ebene.add_child(reparatur_schirm)
	reparatur_schirm.zu.connect(func(rep: bool):
		ebene.queue_free()
		reparatur_schirm = null
		if selbst: return
		var nb: Array = Geschichte.nach_liste_befehle(rep, held_werte(), zustand, wer)
		for i in range(nb.size() - 1, -1, -1): szene.push_front(nb[i])
		weiter())
	reparatur_schirm.gewaehlt.connect(func(g: Dictionary):
		ebene.queue_free()
		reparatur_schirm = null
		flicke_am_amboss(g))
	var grau := func(satz: Dictionary) -> void:
		ebene.queue_free()
		reparatur_schirm = null
		ui.sage([{"text": Sprache.t(satz)}])
	reparatur_schirm.zu_schwer.connect(grau.bind(Flicken.ZU_SCHWER))
	reparatur_schirm.gesperrt.connect(grau.bind(Flicken.GESPERRT))

## die Kachel des Ambosses auf dieser Karte (karten.json „@“); (-1, -1) ohne
func amboss_ort() -> Vector2i:
	for y in karte.zeilen.size():
		var x := karte.zeilen[y].find("@")
		if x >= 0: return Vector2i(x, y)
	return Vector2i(-1, -1)

## K1-133: steht auf [t] der Amboss, und darf und kann der Held dort etwas flicken (K1-141)? Ohne das kein Knopf (er bewirkte nichts)
func flickt_an(t: Vector2i) -> bool: return karte.zeichen(t) == "@" and Flicken.kann(held_werte(), zustand)

## liegt der Tipp [sp] auf dem Amboss? K1-141: jeder darf hin, flicken oder nur ansehen (_process)
func amboss_bei(sp: Vector2) -> bool:
	var f := amboss_ort()
	if f.x < 0 or not (nebel == null or nebel.zeigt(f)): return false
	var fuss := held.get_parent().to_global(karte.kachel_pos(f)) as Vector3
	var oben := fuss + Vector3.UP * float(karte.kacheln["@"]["hoch_cm"]) / 100.0
	if kamera.is_position_behind(fuss) or kamera.is_position_behind(oben): return false
	var naechst := Geometry2D.get_closest_point_to_segment(sp, kamera.unproject_position(fuss), kamera.unproject_position(oben))
	return naechst.distance_to(sp) <= float(Flicken.w()["tipp_dp"]) * AktionsKnopf.DP

## vor der langen Seite der Bahn, nicht vor dem Horn; steht dort einer, daneben
func _amboss_platz() -> Vector2i:
	var t := _platz_neben(amboss_ort(), [Vector2i(0, 1), Vector2i(0, -1)])
	return t if t.x >= 0 else _platz_neben(amboss_ort())

## K1-075: der Held geht an den Amboss (Kachel „@“) und flickt [g], je Schlag ein Ring; danach der Satz zum Ausgang. Gebucht und
## gespeichert wird erst nach dem letzten Ring: endet die App davor, bleibt das Stueck, wie es war
func flicke_am_amboss(g: Dictionary) -> void:
	if bratring != null: return
	var hw := held_werte()
	var w := Flicken.w()
	var f := amboss_ort()
	var ebene := CanvasLayer.new()
	ebene.layer = 39
	add_child(ebene)
	bratring = Bratring.new()   # deckt gleich alles ab: unterwegs lenkt niemand
	ebene.add_child(bratring)
	var leicht := Flicken.leicht(hw, g)
	bratring.satz.text = Sprache.t(Flicken.HINWEIS)   # K1-141: bis zum ersten Ring, dann steht dort dessen Satz
	bratring.satz.visible = not leicht
	var gelesen := get_tree().create_timer(float(Brs.lade()["anzeige"]["meldung_ms"]) / 1000.0)   # so lange wie jede kurze Meldung
	var hud := ui.visible
	ui.visible = false
	await _an_den_kessel(f, _amboss_platz(), float(w["geh_max_s"]))
	var ort := held.get_parent().to_global(karte.kachel_pos(f)) as Vector3
	var bahn := ort + Vector3.UP * float(karte.kacheln["@"]["hoch_cm"]) / 100.0
	var zurueck := _brat_blick(ort)
	# der Weg endet zu weit weg (held.gd RAND vor festen Kacheln): beim Vorbeugen noch heran, so weit sein Arm es braucht
	var bereit := held.schmiede(bahn)
	if held.feuerhaende:
		var blende := float(Leute.ruhe_daten()["arme"]["blende_s"])
		await get_tree().create_timer(blende * 0.5).timeout   # erst steht er, dann ist seine Schulter zu messen
		var platz := held.feuerhaende.amboss_platz(bahn)
		var nah := karte.kachel_pos(f) - Basis(Vector3.UP, held.rotation.y) * Vector3(-platz.x, 0.0, platz.y)
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(held, "position", Vector3(nah.x, held.position.y, nah.z), blende)
	await get_tree().create_timer(bereit).timeout
	if not leicht and gelesen.time_left > 0.0: await gelesen.timeout
	var gut := true
	var satz := ""
	for i in Flicken.schlaege(g):
		if leicht: await get_tree().create_timer(float(w["leicht_s"])).timeout
		else: gut = await bratring.lauf(Flicken.ring(hw), Flicken.fenster(hw), bahn)
		if not gut:   # K1-141: sofort gebucht, sonst entginge der Strafe, wer jetzt die App beendet
			satz = Flicken.fertig(zustand, hw, g, false)
			speichere()
		if held.feuerhaende: await get_tree().create_timer(held.feuerhaende.hiebe()).timeout
		var kl := get_node_or_null("/root/Klang")   # drei Ambosse, nie derselbe Schlag zweimal hintereinander (Chef 31.12.)
		klang("effekt", ["anvil", 0.8, 1.0, kl.naechste_aufnahme("anvil") if kl else -1] if gut else ["anvil_daneben", 0.7])
		await get_tree().create_timer(float(w["urteil_s"])).timeout
		if not gut: break
	bratring.halt = false
	bratring.queue_redraw()
	if gut:
		satz = Flicken.fertig(zustand, hw, g, true)
		speichere()
	zurueck.call()
	await get_tree().create_timer(held.ruehre_aus()).timeout
	held.nimm_auf()
	ebene.queue_free()
	bratring = null
	ui.visible = hud
	ui.sage([{"text": satz}])

func zeige_zeilen(z: Array) -> void:
	held.halt()
	held.richtung = Vector3.ZERO
	ui.sage(z)

# eine Zeile zeigen; der Held bleibt stehen wie in Mode.Dialog (Pruefer: lief mit dem Joystick weiter)
func zeige(e: Dictionary) -> void:
	held.halt()
	held.richtung = Vector3.ZERO
	ui.sage([e])

# nach einer neuen Flagge: Wege (Schlagbaum, Tor) und wer zu sehen ist (Story.kt visible)
func flaggen_neu() -> void:
	karte.baue_wege()
	if gebiet: gebiet.schlagbaum(karte.flaggen.has("barrier_open"))   # 530
	sichtbar_neu()
	gitter_neu(true)

func zettel_neu() -> void:   # 29.3 neuer Aushang am Brett
	if gebiet: gebiet.zettel(Auftraege.frisch(zustand))

## steht eine Blende ganz vor der Welt? Dann darf der Aufbau Zeit kosten (herde.gd _baue_weiter)
var ortsblende: Ortsblende
func verdeckt() -> bool:
	return blende.color.a >= 1.0 or _ladeblende != null or (is_instance_valid(ortsblende) and ortsblende.modulate.a >= 1.0)

func sichtbar_neu() -> void:
	zettel_neu()
	if leute == null: return
	for l in leute.get_children():
		if l is Leute:
			l.zeige(Geschichte.sichtbar(String(l.daten.get("id", "")), zustand))
			# 492 (356.1 Leave): Lyra, befreit, geht durch das offene Gitter aus der Halle (10/7), dort ist sie fort (LYRA_GONE)
			if String(l.daten.get("id", "")) == "lyra_cave" and zustand.has(Geschichte.LYRA_RESCUED) and not zustand.has(Geschichte.LYRA_GONE):
				l.geht_fort(Vector2i(10, 7), func():
					zustand.setze(Geschichte.LYRA_GONE)
					sichtbar_neu())
	if herde: herde.gaeste_neu()   # Grimmzahns Leibwache

# 492 das Gitter der Hoehle (hoehle.py Gitter_L, Gitter_R, Ursprung an der Angel): offen schwenken die Fluegel nach Norden in die
# Halle; beim Oeffnen sieht man es, beim Betreten steht es schon offen
func gitter_neu(schwenk := false) -> void:
	if gebiet == null: return
	var auf := zustand.has(Geschichte.GATE_OPEN)
	for n in [["Gitter_L", 1.0], ["Gitter_R", -1.0]]:
		var g := gebiet.find_child(String(n[0]), true, false) as Node3D
		if g == null: continue
		var soll := deg_to_rad(100.0) * float(n[1]) if auf else 0.0
		if schwenk and absf(g.rotation.y - soll) > 0.01: create_tween().tween_property(g, "rotation:y", soll, 1.4).set_trans(Tween.TRANS_SINE)
		else: g.rotation.y = soll

# ---------------------------------------------------------------- Lauf
func _process(dt: float) -> void:
	if held == null: return
	if blende.color.a < 0.5: Grafik.bild(get_tree(), dt)   # 698 Automatisch: misst mit, senkt erst am nächsten Ladepunkt
	Messung.bild(dt, ("Kampf " + Messung.kampf_wo) if kampf != null else "%s %d/%d" % [karte.id, held.kachel.x, held.kachel.y],
		kamera.zoom if kampf == null and kamera != null else -1.0)   # 399.1 Gerät: Messwerte wie alt; Zoom der Karte (Richard 11.12.)
	if kampf != null:
		Messung.kampf_bild(dt)
		_kampf_messe()
	_schleichen_takt()
	held.laeuft = Ausdauer.schritt(zustand, held_werte(), dt * 1000.0, held.geht(), laufen_will and not held.schleicht)   # 399.1 Stamina.step
	held.last_faktor = Tragkraft.tempo(Tragkraft.last(held_werte(), zustand), Tragkraft.grenze(held_werte(), zustand))   # 2.9 Tragkraft
	held.atemlos_neu(zustand.atemlos and kampf == null)   # 592: leer kurz stehen, Haende auf den Knien
	if held.funke_an != zustand.funke: held.funke_neu(zustand.funke)   # 677: getrunken, geloescht, nach der Rast verglommen
	ui.ausdauer_balken.z = zustand
	# 399.3 (Jerry): atemlos keucht er (Panting.kt); 1003: die Heldin mit Frauenstimme (alt Panting.kt hero.sex, Erschaffung „geschlecht“)
	klang("atme", [zustand.atemlos and kampf == null, zustand.ausdauer, String(zustand.aussehen.get("geschlecht", "m")) == "w"])
	rufe_neu()
	Leute.still = ui.spricht()   # 390: wer spricht, bleibt stehen (Mode.Dialog)
	if is_instance_valid(ziel_person) and not ui.spricht():
		var nah := person_nah()
		if nah == ziel_person or not held.geht():
			var wer := ziel_person
			ziel_person = null
			if nah == wer:
				held.halt()
				sprich(wer)
	angebot_uhr -= dt
	if angebot_uhr <= 0.0 and not ui.spricht():
		angebot_uhr = 0.25
		_steht_auf(held.kachel)
	if ziel_stoss.x >= 0 and not held.geht():
		var s := ziel_stoss
		ziel_stoss = Vector2i(-1, -1)
		if (s - held.kachel).length_squared() == 1:
			held.drehe_zu(atan2(float(s.x - held.kachel.x), float(s.y - held.kachel.y)))   # 2199: mit Schritten
			if karte.tuer(s) or zeichen_lesbar(s) or rast_kachel(s) != "" or kiste(s) != {} or not Wandfackeln.bei(karte, s, held.kachel).is_empty(): ui.biete_an.callv(angebot(held.kachel))
			elif s == amboss_ort():
				if Flicken.kann(held_werte(), zustand): oeffne_reparatur("", true)
				else: ui.sage([{"text": Flicken.ansehen(held_werte(), zustand)}])
			else: _stoesst(s)
	if rast_ort == "" and laden == null: zustand.uhr(dt)   # 390: in Rast und Laden steht die Uhr; die Rast stellt sie selbst weiter
	Wetter.uhr(zustand.minuten, wetter.rng)   # W3: Regen von selbst nach der Spieluhr
	licht_nach_uhr()
	# 490: Monster ziehen, solange der Held frei unterwegs ist (Mode.Explore); Kraeuter wachsen bei Sonnenaufgang nach
	var monster_los: bool = not im_kampf and not ui.spricht() and rast_ort == "" and laden == null and not brett_offen and not get_tree().paused \
		and reparatur_schirm == null and bratring == null   # K1-075: auch am Amboss draussen
	if monster_los:
		if herde: herde.schritt(dt)
		else: Herde.uhr += int(dt * 1000.0)     # an Orten ohne Monster läuft ihre Uhr weiter (Ruhe nach der Flucht)
	if kraut_tag != kraut_heute(): kraeuter_neu()
	if nebel and nebel.an:   # 505: Nebel nachziehen; Leute und Monster nur in Sicht (WorldScreen: fog != VISIBLE nicht gezeichnet)
		nebel.schritt(dt)
		if herde:
			herde.zeige_sicht(nebel, dt if monster_los else 0.0)     # steht ihre Uhr, steht auch das Blenden
		for l in leute.get_children():
			if l is Leute:
				# 531: Garricks Fackel leuchtet, solange er abwehrt; so sieht man das Tier, das er vertreibt
				if l.abwehr and l.abwehr.laeuft(): nebel.licht("fackel_" + String(l.name), l.kachel, Nebel.TORCH_SIGHT)
				else: nebel.licht_aus("fackel_" + String(l.name))
				l.visible = l.da and not l.drinnen and nebel.zeigt(l.kachel)
	spaehen_takt(dt)   # K1-050: Spaehen durch Verweilen ohne Bodenring
	leiste_uhr -= dt
	if leiste_uhr <= 0.0:   # 399.1 Leiste: viermal je Sekunde reicht fuer Uhr und Werte
		leiste_uhr = 0.25
		ui.leiste.zeige(held_werte(), zustand, licht.nacht > 0.65)
	kamera.folge(minf(1.0, dt * 5.0))
	ui.windrose.richte(kamera.nord_winkel())
	gebiet.nah(kamera.nah, held.position, person_nah())   # Cäsar 10.12.: Durchsicht auch fuer die Person in Sprechweite
	zeiten.append(dt)
	if zeiten.size() > 240: zeiten.pop_front()
	if Testmodus.standort: ui.standort = "%s %d/%d" % [karte.id, held.kachel.x, held.kachel.y]
	ui.messe(zeiten)

# 211.14 (Rest 211.13, Sokrates 20.10.: „Leistung am A56 messen“): im Kampf ist die Steuerung mit ihrer Bildrate verborgen; dieselbe
# Anzeige auf eigener Ebene unter dem Rand (Rand.EBENE - 1), links in der Mitte über dem Kampfort, wo weder Zugleiste noch Knöpfe sind
func _kampf_messe() -> void:
	var bs = kampf.get_node_or_null("Bausteine806") if kampf else null   # 806: Messlauf „Kampf messen“ zeigt sich immer
	var an: bool = "--messen" in OS.get_cmdline_user_args() or Testmodus.bildrate or bs != null
	if kampf_mess == null:
		if not an: return
		var e := CanvasLayer.new()
		e.layer = Rand.EBENE - 1
		e.name = "KampfMessung"
		add_child(e)
		kampf_mess = Label.new()
		kampf_mess.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var vs := get_viewport().get_visible_rect().size
		kampf_mess.position = Vector2(24, vs.y * 0.30)
		kampf_mess.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # wie die Steuerung (624): bricht innerhalb des Schirms um
		kampf_mess.custom_minimum_size.x = vs.x - 48
		kampf_mess.add_theme_font_size_override("font_size", int(round(14 * Stil.SP)))
		kampf_mess.add_theme_color_override("font_color", Color(0.86, 0.68, 0.32))   # wie Steuerung.GOLD
		kampf_mess.add_theme_color_override("font_outline_color", Color.BLACK)
		kampf_mess.add_theme_constant_override("outline_size", 8)
		e.add_child(kampf_mess)
	kampf_mess.get_parent().visible = an
	if an and kampf and kampf.get("ui") != null:     # Chef 14.12., 16:51: höher, aber unter der Zugleiste und links vom Schließen-Knopf
		var vsz := get_viewport().get_visible_rect().size
		kampf_mess.position = Vector2(24, kampf.ui.oben_frei() + 6)
		kampf_mess.custom_minimum_size.x = vsz.x * 0.72 - 24
		kampf_mess.size.x = kampf_mess.custom_minimum_size.x
	if an and Engine.get_process_frames() % 15 == 0: kampf_mess.text = bs.stand if bs != null else Messung.kampf_zeile()
	# 1024 (Chef 12.11., 09:04: Ansage über der Bildrate-Zeile): der Kampfschirm hält die Zeile frei
	if kampf and kampf.get("ui") != null: kampf.ui.frei_halten = [kampf_mess.get_global_rect()] if an and kampf_mess.text != "" else []

# ---------------------------------------------------------------- Standbilder am Rechner (Vergleich alt/neu)
func bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bilder="): dir = a.substr(9)
	if dir == "": return
	held.fackel_neu(true, false)   # 399.1: Probe wie bisher mit Fackel (im Spiel nur in der Nebenhand)
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false   # 348.6 (Befund 7): Probeknoepfe standen vor der Turmspitze
	ui.leiste.visible = false   # 399.1: Vergleichsbilder ohne Leiste
	await get_tree().create_timer(1.0).timeout
	await knips(dir + "/tag.png")
	held.geh_zu(held.position + Vector3(3.0, 0, -2.0))
	await get_tree().create_timer(0.8).timeout
	await knips(dir + "/gehen.png")
	kamera.drehe(90.0)                              # Windrose dreht mit, Tippen auf sie zurueck nach Norden
	await get_tree().create_timer(2.0).timeout
	await knips(dir + "/drehen.png")
	kamera.nach_norden()
	await get_tree().create_timer(2.0).timeout
	licht.umschalten()
	await get_tree().create_timer(2.5).timeout
	await knips(dir + "/nacht.png")
	licht.umschalten()
	held.setze(Vector2i(6, 6), "UP")                # vor dem Gasthaus: Aktionsknopf an der Tuer
	held.geh_zu(karte.kachel_pos(Vector2i(6, 5)))
	await get_tree().create_timer(2.5).timeout
	await knips(dir + "/tuer.png")
	held.setze(Vector2i(17, 3), "UP")               # Schlagbaum: unten, Text aus Game.barrier
	held.richtung = Vector3(0, 0, -1)
	await get_tree().create_timer(1.0).timeout
	held.richtung = Vector3.ZERO
	await knips(dir + "/schlagbaum.png")
	ui.sage([])
	held.setze(Vector2i(28, 7), "UP")               # Laden (Haus 26/3, Tuer 28/5): Markise vor der Front; Grundansicht wie alt (3486 a)
	await get_tree().create_timer(1.0).timeout
	await knips(dir + "/laden.png")
	held.setze(Vector2i(27, 2), "UP")               # hinter dem Laden: das Haus verdeckt ihn und wird als Ganzes halb durchsichtig (Durchsicht)
	await get_tree().create_timer(1.0).timeout
	await knips(dir + "/hinter.png")
	held.setze(Vector2i(31, 22), "UP")              # Kirche (Haus 26/18, Tuer 28/20, Glockenturm am Ostende) von Suedosten
	await get_tree().create_timer(1.0).timeout
	await knips(dir + "/kirche.png")
	held.setze(Vector2i(15, 24), "UP")              # Fluss mit Bruecke (17-18/25-27) und Brueckenlaterne 19/27, Schilf am Nordufer
	await get_tree().create_timer(1.0).timeout
	await knips(dir + "/fluss.png")
	licht.umschalten()
	await get_tree().create_timer(2.5).timeout
	await knips(dir + "/fluss_nacht.png")
	licht.umschalten()
	for st in [[Licht.Stand.MORGEN, "morgen"], [Licht.Stand.ABEND, "abend"]]:   # Runde 11: drei Sonnenstaende wie MapSun.Stand
		licht.setze_stand(st[0])
		for o in [[Vector2i(31, 22), "kirche"], [Vector2i(19, 13), "markt"]]:
			held.setze(o[0], "UP")
			await get_tree().create_timer(1.0).timeout
			await knips(dir + "/%s_%s.png" % [o[1], st[1]])
	licht.ziel = 0.5                                # 348.9: Abenddaemmerung wie alt um 20 Uhr (Tageslicht halb)
	licht.stelle(0.5)
	for o in [[Vector2i(31, 22), "kirche"], [Vector2i(19, 13), "markt"]]:
		held.setze(o[0], "UP")
		await get_tree().create_timer(1.0).timeout
		await knips(dir + "/%s_daemmerung.png" % o[1])
	licht.ziel = 0.0
	licht.stelle(0.0)
	licht.setze_stand(Licht.Stand.MITTAG)
	held.setze(Vector2i(19, 13), "UP")
	await get_tree().create_timer(1.0).timeout
	await knips(dir + "/markt.png")
	held.setze(Vector2i(16, 17), "UP")              # 348.6 Leute: Pim streift um seinen Platz (15/14), Jorin auf der Runde
	await get_tree().create_timer(6.0).timeout
	await knips(dir + "/leute.png")
	held.setze(Vector2i(31, 22), "DOWN")            # Nahstufe zur Kamera gewandt (von hinten sah man kein Gesicht)
	kamera.nah_fern()                               # Nahstufe: Gesicht, Haende, Linie am Helden
	var zu: Vector3 = kamera.global_basis.z   # zur Kamera (Blick ist -z); Runde 2b: DOWN zeigte das Gesicht halb seitlich, ein Auge hinter der Nase
	held.rotation.y = atan2(zu.x, zu.z)
	await get_tree().create_timer(2.0).timeout
	await knips(dir + "/nah.png")
	# 870.4 (LISTE-UMZUG-BRS.md Schritt 4 Pruefung): der Heldenreiter nach BRS als Bild vor B1, Spielgroesse, Held wie im Spiel
	kamera.nah_fern()
	ui.leiste.visible = true
	oeffne_menue("held")
	await get_tree().create_timer(2.0).timeout
	await knips(dir + "/heldenreiter.png")
	get_tree().quit()

# 1020.1: --pruefbild=<ordner> zeigt den Reiter „Test“ mit der Prüfliste des Builds: zwei Zeilen beantwortet (passt, falsch mit
# Wort), die dritte aufgeklappt; ein Bild zugeklappt (oben), eines aufgeklappt (Zeile offen). Nur am Rechner (eigene Ablage user://)
func pruefliste_bild() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pruefbild="): dir = a.substr(12)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	Testmodus.an = true
	Testmodus.geladen = true
	Sprache.setze("de")
	var zl := Pruefliste.zeilen()
	if zl.size() >= 3:
		Pruefliste.setze(String(zl[0]["nr"]), "✓")
		Pruefliste.setze(String(zl[1]["nr"]), "✗ kein Staub")
		Pruefliste.setze(String(zl[2]["nr"]), "")
	await get_tree().create_timer(1.0).timeout
	oeffne_menue("test")
	await get_tree().create_timer(1.5).timeout
	await knips(dir + "/pruefliste.png")
	if zl.size() >= 3:
		Pruefliste._oeffne(String(zl[1]["nr"]))
		var m = get_tree().root.find_children("*", "Menue", true, false)
		if not m.is_empty(): m[0].baue()
		await get_tree().create_timer(1.0).timeout
		await knips(dir + "/pruefliste_offen.png")
	get_tree().quit()

# 814 (Fund t278.2, dritter: Chef sieht den Fussstaub nicht): --staubbild=<ordner> laesst den Helden um 10 Uhr auf dem Erdweg vor dem
# Schlagbaum nach Norden gehen und rennen, je 0,15 s ein Bild, und schreibt, wie viele Staubwoelkchen leben und wo (Ursache nachstellen)
func staub_bild() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--staubbild="): dir = a.substr(12)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	zustand.minuten = 10 * 60
	licht_nach_uhr(true)
	ui.mess.visible = false
	held.setze(Vector2i(17, 9), "UP")
	if OS.get_environment("STAUB_NAH") != "": kamera.nah_fern()
	await get_tree().create_timer(1.5).timeout
	var fx = gebiet.effekte
	print("STAUB erde am Helden ", fx.erde(held.global_position) if fx else "ohne Effekte", " Paket ", fx.szene("effects/footstep_dust.tscn") != null if fx else false)
	if fx and OS.get_environment("STAUB_STILL") != "":   # eine Wolke neben dem stehenden Helden, in Zeitlupe, Bilder in festen Abstaenden
		var at: Vector3 = held.global_position + Vector3(0.5, 0.02, -0.5)
		fx.fussstaub(at, false)
		var t0 := Time.get_ticks_msec()
		print("STAUB Wolke am Bild ", kamera.get_viewport().get_camera_3d().unproject_position(at))
		for i in 6:
			await get_tree().create_timer(0.06).timeout
			await knips(dir + "/still_%d.png" % i)
			print("STAUB still %d nach %d ms" % [i, Time.get_ticks_msec() - t0])
		get_tree().quit()
		return
	held.geh_zu(held.position + Vector3(0, 0, -2.0 * Karte.TS))
	for i in 8:
		await get_tree().create_timer(0.15).timeout
		var wolken: Array = fx.get_children().filter(func(c): return String(c.scene_file_path).ends_with("footstep_dust.tscn")) if fx else []
		print("STAUB Bild %d: %d Woelkchen, Held %s, Anim %s, Tempo %.2f" % [i, wolken.size(), held.global_position.snapped(Vector3.ONE * 0.01),
			held.anim.current_animation if held.anim else "-", held.tempo_jetzt])
		if i == 2 and not wolken.is_empty():
			for gp in (wolken[-1] as Node).find_children("*", "GPUParticles3D", true, false):
				var p := gp as GPUParticles3D
				var pm := p.process_material as ParticleProcessMaterial
				var mesh = p.draw_pass_1
				var mat = mesh.surface_get_material(0) if mesh else null
				print("STAUB Teil %s: an %s, einmal %s, Menge %d, Leben %.2f, Groesse %s, global %s, Mesh %s, Mat %s, Skala %.2f-%.2f, Farbe %s, sichtbar %s" % [p.name,
					p.emitting, p.one_shot, p.amount, p.lifetime, (mesh.get_aabb().size if mesh else Vector3.ZERO), p.global_transform.basis.get_scale(),
					mesh.get_class() if mesh else "-", (mat.get_class() + " " + str(mat.resource_path)) if mat else "-",
					pm.scale_min if pm else 0.0, pm.scale_max if pm else 0.0,
					(pm.color_ramp.gradient.colors if pm and pm.color_ramp else "-"), p.is_visible_in_tree()])
		await knips(dir + "/staub_%d.png" % i)
	# gross und ohne Daempfen: wird die Vorlage hier ueberhaupt gezeichnet? Dazu Kaminrauch zum Vergleich
	if fx:
		for k in [4.0, 5.0]:
			var g = fx.setze("effects/footstep_dust.tscn", held.global_position + Vector3(0.6, 0.02, 0), 4.0)
			if k == 5.0:   # dieselbe Wolke mit ausdruecklich gesetzten Vorgaben des Shaders (in der Vorlage „null“)
				for gi in g.find_children("*", "GeometryInstance3D", true, false):
					var sm = (gi as GeometryInstance3D).material_override
					if sm is ShaderMaterial:
						sm.set_shader_parameter("alpha_scale", 1.0); sm.set_shader_parameter("noise_scale", 1.0)
						sm.set_shader_parameter("erosion_edge", 0.06); sm.set_shader_parameter("proximity_fade", 0.0); sm.set_shader_parameter("alpha_scale", 1.0)
			await get_tree().create_timer(0.12).timeout
			await knips(dir + "/gross_%d.png" % int(k))
		print("STAUB Kaminrauch ", fx.kamine.size(), " Teile ", fx.get_children().filter(func(c): return String(c.scene_file_path).contains("chimney")).size())
	get_tree().quit()

# 348.6 Leute: --gang=<ordner> stellt die Leute nebeneinander auf den Platz, seitlich zur Kamera, und legt je 0,1 s
# ein Bild eines Doppelschritts ab (Gang je Figur pruefen, Chef 17:03); die Figuren gehen auf der Stelle
func gang_film() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--gang="): dir = a.substr(7)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false   # 399.1: Vergleichsbilder ohne Leiste
	blatt_ohne_nebel()
	held.setze(Vector2i(25, 9), "DOWN")
	for l in leute.get_children():   # nur die Leute
		if l.daten.has("tier"): l.free()
	held.leute = leute.get_children()
	var quer: Vector3 = kamera.global_basis.x
	quer.y = 0
	quer = quer.normalized()
	var mitte := karte.kachel_pos(Vector2i(19, 15))
	var n := leute.get_child_count()
	for i in n:
		var l: Leute = leute.get_child(i)
		l.set_process(false)
		l.position = mitte + quer * (float(i) - (n - 1) / 2.0) * 0.7
		l.rotation.y = atan2(quer.x, quer.z)
		l.anim.play("Gehen")
		l.anim.speed_scale = Leute.TEMPO
	kamera.ziel = leute.get_child(n / 2)
	kamera.nah_fern()
	kamera.springe()
	await get_tree().create_timer(1.5).timeout
	for f in 14:
		await knips(dir + "/gang_%02d.png" % f)
		await get_tree().create_timer(0.1).timeout
	get_tree().quit()

# 2124: die Blaetter --leute und --gang stellen die Kamera auf Kachel 19/15, der Held steht auf 25/9; seit dem Nebel im Dorf (505 Lauf 2,
# 6dc89c11ec) lag 19/15 im Nebel: Flaeche schwarz und jede Person ausser Sicht unsichtbar (_process, nebel.zeigt). Pruefgegenstand sind
# die Figuren, nicht der Nebel: wie das Testmenue „Sichtlinie aus“ (555)
func blatt_ohne_nebel() -> void:
	Testmodus.alles_sichtbar = true

# 348.6 Leute (Diogenes: naechstes Blatt im Spiel-Licht): --leute=<ordner> stellt alle Figuren aus daten/leute in zwei Reihen
# auf den Dorfplatz, in Ruhehaltung zur Kamera; Bilder in der Grundansicht und nah, je vorn und hinten, Mittag und Nacht
func leute_blatt() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--leute="): dir = a.substr(8)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false   # 399.1: Vergleichsbilder ohne Leiste
	blatt_ohne_nebel()
	for l in leute.get_children(): l.free()
	var ids: Array = []
	for f in DirAccess.get_files_at("res://daten/leute"):
		if f.ends_with(".bin"): ids.append(f.get_basename())
	ids.sort()
	held.setze(Vector2i(25, 9), "DOWN")
	var quer: Vector3 = kamera.global_basis.x
	quer.y = 0
	quer = quer.normalized()
	var tief := Vector3(-quer.z, 0, quer.x)          # von der Kamera weg (zweite Reihe dahinter)
	var zu: Vector3 = kamera.global_basis.z
	var mitte := karte.kachel_pos(Vector2i(19, 15))
	var reihe := ceili(ids.size() / 2.0)
	var mitte_n: Node3D
	for i in ids.size():
		var l := Leute.new(karte, {"id": ids[i], "x": 19, "y": 15}, held)
		leute.add_child(l)
		l.set_process(false)
		var r := i / reihe
		var k := i % reihe
		l.position = mitte + quer * (float(k) - (reihe - 1) / 2.0) * 1.0 + tief * float(r) * 1.6
		l.rotation.y = atan2(zu.x, zu.z)
		if l.anim:
			l.anim.play("Stehen")
			l.anim.seek(0.0, true)
			l.anim.pause()
		if r == 0 and k == reihe / 2: mitte_n = l
	held.leute = leute.get_children()
	print("LEUTE BLATT ", ids)
	if "--gesichter" in OS.get_cmdline_user_args():   # 475: zuerst alle Gesichter nebeneinander
		if "--gesichtervergleich" in OS.get_cmdline_user_args():   # Lauf 2: wie Lauf 1 (Nahebene) und doppelt so weit (Zoom), zum Vergleich
			await gesichter(dir, true, "leute_gesichter_nah.png")
			await gesichter(dir, false, "leute_gesichter_weit.png", 2.0)
		if "--gesichterspiel" in OS.get_cmdline_user_args():   # Spur (c): Spielgroesse (Chef 04.11., 20:49), Tusche wie im Spiel
			await gesichter(dir, false, "leute_gesichter_spiel.png", Kamera.NAH / GESICHT_BREITE, true)
		await gesichter(dir)
	kamera.ziel = mitte_n
	kamera.springe()
	await get_tree().create_timer(1.5).timeout
	for seite in ["vorn", "hinten"]:
		await knips(dir + "/leute_%s.png" % seite)
		kamera.nah_fern()
		kamera.springe()
		await get_tree().create_timer(1.0).timeout
		await knips(dir + "/leute_%s_nah.png" % seite)
		kamera.nah_fern()
		kamera.springe()
		for l in leute.get_children(): l.rotation.y += PI
		await (Engine.get_main_loop() as SceneTree).create_timer(0.5).timeout
	# Leute Runde 4 (Helfer: Bein durch den Rock im Gang): alle gehen auf der Stelle, seitlich zur Kamera, vier Bilder nah
	for l in leute.get_children():
		l.rotation.y = atan2(zu.x, zu.z) + PI / 2
		if l.anim: l.anim.play("Gehen")
	kamera.nah_fern()
	var vorn_reihe: Array = leute.get_children().slice(0, reihe)
	for t in 3:   # links, Mitte, rechts: die Nahstufe zeigt je drei Figuren einer Reihe
		kamera.ziel = vorn_reihe[clampi(1 + t * 2, 0, reihe - 1)]
		kamera.springe()
		await get_tree().create_timer(0.8).timeout
		for f in 2:
			await knips(dir + "/leute_gang_%d%d.png" % [t, f])
			await get_tree().create_timer(0.27).timeout
	kamera.ziel = mitte_n
	kamera.nah_fern()
	kamera.springe()
	for l in leute.get_children():
		l.rotation.y = atan2(zu.x, zu.z)
		if l.anim:
			l.anim.play("Stehen")
			l.anim.seek(0.0, true)
			l.anim.pause()
	licht.umschalten()
	await get_tree().create_timer(2.5).timeout
	await knips(dir + "/leute_nacht.png")
	get_tree().quit()

# 475 (Chef 03.11., 07:47: „mit individuellem Gesicht … damit die alle wieder gleich ausschauen“): je Person ein Bild des Kopfs mit der
# Spielkamera (Tusche, Licht wie im Spiel), schmal und flacher wie das Kopfblatt (figurenprobe.gd), die anderen ausgeblendet; zusammen
# in leute_gesichter.png (4 Spalten, Name darunter). Zeilen GESICHT: Person, Kaufkoerper oder alt
const GESICHT_BREITE := 0.55          # m Bildbreite der Kamera
const GESICHT_KACHEL := 420           # Punkte je Bild (Quadrat um den Kopf)
const GESICHT_NAME := 50              # Punkte fuer den Namen unter dem Quadrat (Lauf 2, Pruefer 22:24: Aldrics Bart lag in der Schrift)
# 475 Lauf 2 (Pruefer 20:39: „Im ganzen Blatt fehlt die Tuschelinie“): nah = wie Lauf 1 (Nahebene kurz vor die Person); sonst bleibt die
# Nahebene, und statt dessen sind Dorf und Held ausgeblendet (was vor dem Kopf stand, waren Haeuser); Licht und Kamera wie im Spiel
# 475 Spur (c) (Tom 04.11., 22:3x): bei 0,55 m Bildbreite traf tusche.gdshader „knick“ (0,06 m Tiefenkruemmung ueber 1–2 Bildpunkte) kaum
# eine Kante, nur der Umriss blieb; ausschnitt = Spielgroesse: Kamera auf weit × 0,55 m (NAH 3,4 m), aus dem Bild nur die 0,55 m um den Kopf,
# ohne Glaetten vergroessert (so gross wie am Handy, jeder Bildpunkt sichtbar)
# 2124 Lauf 2 (Pruefer 30.11., 16:20: Aldric nur Haar, Morwen nur Kapuze): -12 Grad liegt knapp ueber der Grenze 0,2 rad von
# kamera.am_rand (505c Kartenrand); der Rand verkleinerte den Ausschnitt bis 0,3 x 0,55 m und schob den Blickpunkt. Im Blatt ohne Rand
func gesicht_kamera(weit: float) -> Array:
	var vorher := [kamera.neigung, kamera.zoom, kamera.rand_weit]
	kamera.neigung = -12.0
	kamera.zoom = GESICHT_BREITE * weit
	kamera.rand_weit = 0.0
	return vorher

func gesicht_kamera_zurueck(vorher: Array) -> void:
	kamera.neigung = vorher[0]; kamera.zoom = vorher[1]; kamera.rand_weit = vorher[2]

func gesichter(dir: String, nah := false, datei := "leute_gesichter.png", weit := 1.0, ausschnitt := false) -> void:
	var alle: Array = leute.get_children().filter(func(x): return x is Leute and not x.is_queued_for_deletion())
	var mk := Node3D.new()
	leute.add_child(mk)
	var kam_vorher := gesicht_kamera(weit)
	# Lauf 258 (Pruefer 05:16: fuenf von zwoelf Bildern zeigten nur Dachziegel): die Kamera steht 40 m zurueck (kamera.gd folge), Haeuser
	# davor verdeckten den Kopf; die Nahebene kurz vor die Person, was davor steht, faellt weg
	var near_vorher: float = kamera.near
	if nah: kamera.near = 40.0 - 1.5
	var welt_sichtbar: Array = []
	if not nah:
		for n in [gebiet, held]:
			if n is Node3D: welt_sichtbar.append([n, (n as Node3D).visible]); (n as Node3D).visible = false
	var name_l := Label.new()
	name_l.add_theme_font_override("font", Stil.schrift())
	name_l.add_theme_font_size_override("font_size", 30)
	name_l.add_theme_color_override("font_color", Color("f0c850"))
	name_l.add_theme_color_override("font_outline_color", Color("201408"))
	name_l.add_theme_constant_override("outline_size", 8)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var grund := StyleBoxFlat.new()   # der Streifen unter dem Quadrat zeigt sonst den Rumpf hinter dem Namen
	grund.bg_color = Color("0e0b08")
	name_l.add_theme_stylebox_override("normal", grund)
	var ebene := CanvasLayer.new()
	ebene.layer = 50
	add_child(ebene)
	ebene.add_child(name_l)
	var vp := get_viewport().get_visible_rect().size
	name_l.size = Vector2(GESICHT_KACHEL, 40)
	name_l.size = Vector2(vp.x, 90)
	name_l.add_theme_font_size_override("font_size", 64)   # das Quadrat wird von der Bildbreite auf 420 Punkte verkleinert
	name_l.position = Vector2(0, vp.y * 0.5 + vp.x * 0.5 + 10)   # unter dem Quadrat, nie ueber Bart oder Kinn
	var kacheln: Array[Image] = []
	for l in alle:
		if l == mk: continue
		for x in alle: x.visible = x == l; x.da = x == l   # 2124: _process setzt visible je Bild aus da (ohne Nebel sonst alle sichtbar)
		var kopf: Vector3 = l.global_position + Vector3.UP * (l.kopfhoehe() - 0.13)
		var sk := Gebiet.finde(l.modell, "Skeleton3D") as Skeleton3D
		if sk and sk.find_bone("Head") >= 0:
			kopf = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin + Vector3.UP * 0.09
		mk.position = leute.to_local(kopf)
		# zur Kamera gewandt (Lauf 258: Gesichter nicht zu sehen); die Kamera sitzt auf ihrer +Z-Seite, die Person blickt nach +Z (leute.gd)
		var blick_vorher: float = l.blick
		l.blick = deg_to_rad(kamera.gieren_ziel); l.rotation.y = l.blick
		kamera.ziel = mk
		kamera.springe()
		name_l.text = String(l.daten["id"]).capitalize()
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		# Lauf 258 (Pruefer 05:16: je Bild nur das Viertel oben links, Rest schwarz): vp ist die Flaeche der Oberflaeche (1080 x 2340,
		# canvas_items), das Bild hat die Fenstergroesse (--resolution 540x1170); Ausschnitt in Bildpunkten des Bilds
		# und das Quadrat ueber die ganze Bildbreite (GESICHT_BREITE 0,55 m), 420 von 1080 Punkten waren nur 0,21 m, enger als ein Kopf
		var kk := im.get_width()
		if ausschnitt: kk = int(round(im.get_width() / weit))
		var c := Vector2i(im.get_width() / 2 - kk / 2, im.get_height() / 2 - kk / 2)
		var stueck := im.get_region(Rect2i(c, Vector2i(kk, kk)))
		if kk != GESICHT_KACHEL: stueck.resize(GESICHT_KACHEL, GESICHT_KACHEL, Image.INTERPOLATE_NEAREST if ausschnitt else Image.INTERPOLATE_LANCZOS)
		# der Name steht unter dem Quadrat: als eigener Streifen unter die Kachel
		var sc := im.get_width() / vp.x
		var ny := clampi(int(name_l.position.y * sc) + 1, 0, im.get_height() - 1)
		var streifen := im.get_region(Rect2i(0, ny, im.get_width(), mini(int(88.0 * sc), im.get_height() - ny)))
		streifen.resize(GESICHT_KACHEL, GESICHT_NAME, Image.INTERPOLATE_LANCZOS)
		var kachel := Image.create(GESICHT_KACHEL, GESICHT_KACHEL + GESICHT_NAME, false, stueck.get_format())
		kachel.blit_rect(stueck, Rect2i(Vector2i.ZERO, stueck.get_size()), Vector2i.ZERO)
		kachel.blit_rect(streifen, Rect2i(Vector2i.ZERO, streifen.get_size()), Vector2i(0, GESICHT_KACHEL))
		stueck = kachel
		kacheln.append(stueck)
		l.blick = blick_vorher; l.rotation.y = blick_vorher
		print("GESICHT ", l.daten["id"], " ", "Kaufkoerper" if String(l.modell.name).begins_with("Person_") else "alt", " Kopf ", kopf)
	var sp := 4
	var zeilen := ceili(kacheln.size() / float(sp))
	var blatt := Image.create(sp * GESICHT_KACHEL, zeilen * (GESICHT_KACHEL + GESICHT_NAME), false, kacheln[0].get_format() if kacheln.size() > 0 else Image.FORMAT_RGBA8)
	blatt.fill(Color("0e0b08"))
	for i in kacheln.size():
		blatt.blit_rect(kacheln[i], Rect2i(Vector2i.ZERO, kacheln[i].get_size()), Vector2i((i % sp) * GESICHT_KACHEL, (i / sp) * (GESICHT_KACHEL + GESICHT_NAME)))
	blatt.save_png(dir + "/" + datei)
	print("GESICHTER ", kacheln.size(), " ", dir + "/" + datei, " nah" if nah else " ohne Dorf")
	for w in welt_sichtbar: (w[0] as Node3D).visible = w[1]
	ebene.queue_free()
	mk.queue_free()
	kamera.near = near_vorher
	for x in alle: x.visible = true; x.da = true
	gesicht_kamera_zurueck(kam_vorher)

# 348.6 Held (Chef 18:06/18:20 zur Dorf-APK): --held=<ordner> Brunnen und Marktstand, Gehen in Rennen (Bild je 1/15 s),
# Rennen seitlich nah, nachts Stehen, Gehen, Rennen mit der Fackel
func held_film() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--held="): dir = a.substr(7)
	if dir == "": return
	held.fackel_neu(true, false)   # 399.1: Probe wie bisher mit Fackel (im Spiel nur in der Nebenhand)
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false   # 399.1: Vergleichsbilder ohne Leiste
	for l in leute.get_children(): l.free()
	held.leute = []
	held.setze(Vector2i(18, 18), "UP")              # Brunnen 16/16 (348.6, vorher 17/14) und Staende 14-15/12, 20-21/12
	await get_tree().create_timer(1.5).timeout
	await knips(dir + "/brunnen.png")
	kamera.nah_fern()
	kamera.springe()
	await get_tree().create_timer(1.0).timeout
	await knips(dir + "/brunnen_nah.png")
	kamera.drehe(180.0)
	await get_tree().create_timer(2.0).timeout
	await knips(dir + "/brunnen_nah_gegen.png")
	kamera.nach_norden()
	held.setze(Vector2i(21, 14), "UP")
	await get_tree().create_timer(2.0).timeout
	await knips(dir + "/stand_nah.png")
	kamera.nah_fern()
	for nacht in [false, true]:
		if nacht:
			licht.umschalten()
			await get_tree().create_timer(2.5).timeout
		var tag := "nacht" if nacht else "tag"
		held.setze(Vector2i(6, 8), "RIGHT")            # Strasse im Norden: frei, nichts wird durchsichtig
		laufen_will = false
		kamera.springe()
		await get_tree().create_timer(1.0).timeout
		await knips(dir + "/%s_stehen.png" % tag)
		held.richtung = Vector3(1, 0, 0)
		await get_tree().create_timer(1.0).timeout
		await knips(dir + "/%s_gehen.png" % tag)
		laufen_will = true
		for f in (20 if not nacht else 0):
			await knips(dir + "/wechsel_%02d.png" % f)
			await get_tree().create_timer(1.0 / 15.0).timeout
		await get_tree().create_timer(0.8 if nacht else 0.1).timeout
		await knips(dir + "/%s_rennen.png" % tag)
		held.richtung = Vector3.ZERO
	kamera.nah_fern()                               # nah, nachts: Fackel im Stehen, dann Rennen (ein Doppelschritt)
	held.setze(Vector2i(6, 8), "RIGHT")
	laufen_will = false
	kamera.springe()
	await get_tree().create_timer(1.0).timeout
	await knips(dir + "/nacht_nah_stehen.png")
	for nacht in [true, false]:
		if not nacht:
			licht.umschalten()
			await get_tree().create_timer(2.5).timeout
		held.setze(Vector2i(6, 8), "RIGHT")
		held.richtung = Vector3(1, 0, 0)
		laufen_will = true
		await get_tree().create_timer(1.5).timeout
		for f in 10:
			await knips(dir + "/rennen_nah_%s_%02d.png" % ["nacht" if nacht else "tag", f])
			await get_tree().create_timer(1.0 / 30.0).timeout
		held.richtung = Vector3.ZERO
	get_tree().quit()

# 499 (Chef 08.11., 12:41: „Und wie bewegen die sich dann mit beim Gehen?“; 646: Bewegung als Film): Kaempfer und Kleriker mit der
# Grundausruestung gehen im Dorf die Strasse im Norden (6/8) 4 s nach Osten und 4 s zurueck, Spielkamera nah (Tusche, Signatur wie im
# Spiel), die Kamera kreist dabei einmal um den Helden; ohne Leute. --gehen499=<ordner>: Probebild, je Held ein Streifen (nach 1, 3,
# 5, 7 s); mit --write-movie derselbe Ablauf als Film (dann ohne Bilder)
func gehen_499() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--gehen499="): dir = a.substr(11)
	if dir == "": return
	var film := OS.get_cmdline_args().has("--write-movie") or "--gehen499film" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false
	zustand.minuten = 11 * 60
	for k in ["Wachsoldat", "Klosterschüler"]:
		werte = BrsHeld.fuer_spiel("Thora", "Mensch", k, zustand.neue_uid)
		_ruhende_plaetze()
		betrete("village", Vector2i(6, 8), "RIGHT")
		for l in leute.get_children(): l.free()
		held.leute = []
		if not kamera.nah: kamera.nah_fern()
		kamera.nach_norden()
		kamera.springe()
		laufen_will = false
		await get_tree().create_timer(1.5).timeout
		ui.textfeld.visible = false
		var reihe: Array[Image] = []
		var zeiten := [1.0, 3.0, 5.0, 7.0]
		var t := 0.0
		var dt := 1.0 / 30.0
		while t < 8.0:
			held.richtung = Vector3(1, 0, 0) if t < 4.0 else Vector3(-1, 0, 0)
			kamera.drehe(45.0 * dt)
			await get_tree().process_frame
			t += dt
			if not film and not zeiten.is_empty() and t >= zeiten[0]:
				zeiten.pop_front()
				await RenderingServer.frame_post_draw
				var b := get_viewport().get_texture().get_image(); b.convert(Image.FORMAT_RGBA8)
				reihe.append(b)
		held.richtung = Vector3.ZERO
		print("GEHEN499 %s: Held bei %s, Kamera %.0f Grad" % [k, held.kachel, kamera.gieren])
		if not reihe.is_empty():
			var bb := reihe[0].get_width(); var hh := reihe[0].get_height()
			var ges := Image.create(bb * reihe.size(), hh, false, Image.FORMAT_RGBA8)
			for i in reihe.size(): ges.blit_rect(reihe[i], Rect2i(0, 0, bb, hh), Vector2i(bb * i, 0))
			ges.save_png("%s/499_gehen_%s.png" % [dir, k])
			print("BILD %s/499_gehen_%s.png" % [dir, k])
		await get_tree().create_timer(0.5).timeout
	print("GEHEN499 fertig")
	get_tree().quit()

# 348.13 Zoom-Blatt (Chef 20:24: „nicht vergessen, dass wir zoomen koennen“): --tusche=<ordner> legt je Ort und Sonnenstand
# ein Bild in der Nahstufe, der Grundansicht und ganz herausgezoomt ab (Kamera.kneifen: WEIT)
func tusche_blatt() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tusche="): dir = a.substr(9)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false   # 399.1: Vergleichsbilder ohne Leiste
	if "--ohneheld" in OS.get_cmdline_user_args(): held.visible = false   # Maske des Helden: Bild mit minus ohne
	for st in [[Licht.Stand.MORGEN, "morgen"], [Licht.Stand.MITTAG, "mittag"], [Licht.Stand.ABEND, "abend"]]:
		licht.setze_stand(st[0])
		for o in [[Vector2i(31, 22), "kirche"], [Vector2i(19, 13), "markt"], [Vector2i(10, 17), "gras"]]:
			held.setze(o[0], "DOWN")
			for z in [[Kamera.NAH, "nah"], [Kamera.FERN, "grund"], [Kamera.WEIT, "weit"]]:
				kamera.zoom = z[0]
				kamera.nah = z[0] < (Kamera.NAH + Kamera.FERN) * 0.5
				kamera.springe()
				await get_tree().create_timer(0.6).timeout
				await knips(dir + "/%s_%s_%s.png" % [o[1], st[1], z[1]])
	get_tree().quit()

# 376 Probehaus (dorf.py PROBEHAUS=3,12): --probe=<ordner> legt das Haus 3/12 und das Nachbarhaus 3/18 in der Grundansicht
# bei Mittag, Abend und Nacht ab, dazu herausgezoomt und nah vor der Tuer (Vergleich mit einem Lauf ohne PROBEHAUS)
func probe_blatt() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--probe="): dir = a.substr(8)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false   # 399.1: Vergleichsbilder ohne Leiste
	held.setze(Vector2i(7, 16), "UP")
	for st in [[Licht.Stand.MITTAG, "mittag"], [Licht.Stand.ABEND, "abend"]]:
		licht.setze_stand(st[0])
		for z in [[Kamera.FERN, "grund"], [Kamera.WEIT, "weit"]]:
			kamera.zoom = z[0]
			kamera.nah = false
			kamera.springe()
			await get_tree().create_timer(1.0).timeout
			await knips(dir + "/%s_%s.png" % [st[1], z[1]])
	licht.setze_stand(Licht.Stand.MITTAG)
	kamera.zoom = Kamera.FERN
	kamera.springe()
	licht.umschalten()
	await get_tree().create_timer(2.5).timeout
	await knips(dir + "/nacht_grund.png")
	licht.umschalten()
	await get_tree().create_timer(2.5).timeout
	for dk in [[90, Vector2i(7, 11)], [180, Vector2i(3, 11)], [270, Vector2i(3, 15)]]:   # Chef 27.10., 19:38: Seiten und Rueckseite (Fenster), gedreht; Held auf der Kameraseite, sonst wird das Haus durchsichtig
		var d: int = dk[0]
		held.setze(dk[1], "DOWN")
		kamera.gieren_ziel = Kamera.NORD + d
		kamera.springe()
		await get_tree().create_timer(1.0).timeout
		await knips(dir + "/mittag_dreh%d.png" % d)
	kamera.nach_norden()
	held.setze(Vector2i(5, 15), "DOWN")
	kamera.zoom = Kamera.NAH
	kamera.nah = true
	kamera.springe()
	await get_tree().create_timer(1.0).timeout
	await knips(dir + "/mittag_nah.png")
	get_tree().quit()

# 348.6 Haeuser mit Innenraum (dorf.py KITHAUS): --haeuser=<ordner>:<name>,c0,r0,c1,r1,tuer;... legt je Haus die Grundansicht
# bei Mittag, Abend und Nacht ab, gedreht 90/180/270 (Held auf der Kameraseite) und nah vor der Tuer
func haeuser_blatt() -> void:
	var arg := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--haeuser="): arg = a.substr(10)
	if arg == "": return
	var dir := arg.get_slice(":", 0)
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false   # 399.1: Vergleichsbilder ohne Leiste
	for hs in arg.get_slice(":", 1).split(";"):
		var f := hs.split(",")
		var n := f[0]
		var c0 := int(f[1]); var r0 := int(f[2]); var c1 := int(f[3]); var r1 := int(f[4]); var tuer := int(f[5])
		kamera.nach_norden()
		kamera.zoom = Kamera.FERN
		kamera.nah = false
		held.setze(Vector2i(c1 + 1, r1 + 2), "UP")
		for st in [[Licht.Stand.MITTAG, "mittag"], [Licht.Stand.ABEND, "abend"]]:
			licht.setze_stand(st[0])
			kamera.springe()
			await get_tree().create_timer(1.0).timeout
			await knips(dir + "/%s_%s_grund.png" % [n, st[1]])
		licht.setze_stand(Licht.Stand.MITTAG)
		licht.umschalten()
		await get_tree().create_timer(2.5).timeout
		await knips(dir + "/%s_nacht_grund.png" % n)
		licht.umschalten()
		await get_tree().create_timer(2.5).timeout
		for dk in [[90, Vector2i(c1 + 1, r0 - 1)], [180, Vector2i(c0, r0 - 1)], [270, Vector2i(c0, r1 + 1)]]:
			var d: int = dk[0]
			held.setze(dk[1], "DOWN")
			kamera.gieren_ziel = Kamera.NORD + d
			kamera.springe()
			await get_tree().create_timer(1.0).timeout
			await knips(dir + "/%s_mittag_dreh%d.png" % [n, d])
		kamera.nach_norden()
		held.setze(Vector2i(tuer, r1 + 1), "DOWN")
		kamera.zoom = Kamera.NAH
		kamera.nah = true
		kamera.springe()
		await get_tree().create_timer(1.0).timeout
		await knips(dir + "/%s_mittag_nah.png" % n)
	get_tree().quit()

# 348.6 Dorftiere (Chefrunde 28.10., 08:09): --dorftiere=<ordner> legt die Grundansicht an jedem Ort der Tiere ab (Wiese suedlich
# des Flusses mit Rind, Ziegen, Huehnern; Heuballen im Westen; Kaninchen am Waldrand), nah bei den Huehnern, nachts;
# --dorftierfilm (mit --write-movie) zeigt sie in Bewegung: Wiese, Huehner nah, Westen, je einige Sekunden
# Pruefung 09:04: der Held stand fuer „huehner_nah“ auf dem Platz eines Huhns (Huhn im Stiefel)
const TIERORTE := [[Vector2i(29, 28), "wiese", false], [Vector2i(31, 28), "huehner_nah", true], [Vector2i(13, 28), "west", false],
	[Vector2i(29, 23), "kaninchen_ufer", false], [Vector2i(4, 24), "kaninchen_west", false]]

func dorftiere_blatt() -> void:
	var dir := ""
	var film := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dorftiere="): dir = a.substr(12)
		if a == "--dorftierfilm": film = true
	if dir == "" and not film: return
	if dir != "": DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false   # 399.1: Vergleichsbilder ohne Leiste
	for l in leute.get_children():
		if l.daten.has("tier"):
			print("DORFTIERE %s %s %s Fell %s Gang %.2f m/s Leib %.2f m Bewegungen %s" % [l.daten["id"], l.kachel, l.daten["tier"], l.daten["fell"], l.gang, l.leib, l.anim.get_animation_list() if l.anim else []])
	var orte: Array = TIERORTE if not film else [TIERORTE[0], TIERORTE[1], TIERORTE[2]]
	for o in orte:
		held.setze(o[0], "UP")
		kamera.zoom = Kamera.NAH if o[2] else Kamera.FERN
		kamera.nah = o[2]
		kamera.springe()
		await get_tree().create_timer(6.0 if film else 3.0).timeout
		if not film: await knips(dir + "/%s.png" % o[1])
	if not film:
		held.setze(TIERORTE[0][0], "UP")
		kamera.zoom = Kamera.FERN
		kamera.nah = false
		kamera.springe()
		licht.umschalten()
		await get_tree().create_timer(2.5).timeout
		await knips(dir + "/wiese_nacht.png")
	get_tree().quit()

# 416.8 (Chef 03.11., 07:44: „… auf der Stelle drehen, wie als ob sie auf Eis wären … Wie eine Schachfigur“): --wendefilm (mit
# --write-movie) zeigt eine Person in Hosen (Bram, sonst Pim), vom Helden abgewandt; der Held spricht sie an (ohne Text, nur
# wende_zu): sie wendet sich mit Schritten um (180 Grad), der Held geht eine Kachel zur Seite, ihr Blick folgt; danach wendet sie
# sich wieder ab. --wendebild=<png> ist das Probebild (511) aus derselben Szene, mitten in der ersten Wende
func wende_film() -> void:
	var film := false
	var bild := ""
	for a in OS.get_cmdline_user_args():
		if a == "--wendefilm": film = true
		if a.begins_with("--wendebild="): bild = a.substr(12)
	if not film and bild == "": return
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false
	betrete("village", Vector2i(11, 7), "DOWN")
	await get_tree().create_timer(0.5).timeout
	var wer: Leute = null
	for id in ["bram", "pim"]:
		for l in leute_liste():
			if wer == null and String(l.daten.get("id", "")) == id: wer = l
	if wer == null:
		print("WENDE keine Person"); get_tree().quit(); return
	wer.warte = 999.0
	wer.ziel = Vector2i(-1, -1)
	wer.weg.clear()
	wer.position = karte.kachel_pos(wer.kachel)
	var stand := Vector2i(-1, -1)
	var seite := Vector2i.ZERO
	for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
		var q := Vector2i(d.y, d.x)
		for sq in [q, -q]:
			if stand.x < 0 and karte.begehbar(wer.kachel + d) and karte.begehbar(wer.kachel + d + sq): stand = wer.kachel + d; seite = sq
	if stand.x < 0:
		print("WENDE kein Platz neben ", wer.daten["id"]); get_tree().quit(); return
	var weg_vom := atan2(float(wer.kachel.x - stand.x), float(wer.kachel.y - stand.y))
	wer.blick = weg_vom
	wer.rotation.y = weg_vom
	held.setze(stand, "UP")
	held.rotation.y = atan2(wer.position.x - held.position.x, wer.position.z - held.position.z)
	kamera.zoom = Kamera.NAH
	kamera.nah = true
	kamera.springe()
	print("WENDE %s auf %s, Held %s, Seite %s, Wenden %s" % [wer.daten["id"], wer.kachel, stand, seite, wer.wende_kurve.keys()])
	await get_tree().create_timer(1.5).timeout
	wer.wende_zu()
	if bild != "":
		await get_tree().create_timer(0.55).timeout
		print("WENDE Bild bei %s, %.0f Grad gedreht" % [wer.wende, rad_to_deg(absf(angle_difference(wer.rotation.y, weg_vom)))])
		await knips(bild)
		get_tree().quit()
		return
	await get_tree().create_timer(2.5).timeout
	held.geh_zu(karte.kachel_pos(stand + seite))
	await get_tree().create_timer(2.5).timeout
	held.rotation.y = atan2(wer.position.x - held.position.x, wer.position.z - held.position.z)
	await get_tree().create_timer(1.0).timeout
	wer.zugewandt_bis = Time.get_ticks_msec() + 100   # Gespraech vorbei (sonst nach ZUGEWANDT s): wieder wie vorher
	await get_tree().create_timer(3.5).timeout
	print("WENDE Ende, %.0f Grad vom Anfang" % rad_to_deg(absf(angle_difference(wer.rotation.y, weg_vom))))
	get_tree().quit()

# 348.13b (Chef 28.10., 08:09: Tusche nach Fackel, Feuer, Fenster; Dorf zuerst, Kosten messen): --tuschenacht=<ordner> legt nachts
# an Laterne, Gasthausfenster und auf freier Wiese (nur die Fackel) je ein Bild mit und ohne Lichter in der Tusche ab, im selben
# Augenblick (Welt angehalten), und misst die Zeit der Grafik je Bild (Mittel ueber 90 Bilder, an und aus abwechselnd)
func tusche_nacht() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tuschenacht="): dir = a.substr(14)
	if dir == "": return
	held.fackel_neu(true, false)   # 399.1: Probe wie bisher mit Fackel (im Spiel nur in der Nebenhand)
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false   # 399.1: Vergleichsbilder ohne Leiste
	licht.umschalten()
	await get_tree().create_timer(2.5).timeout
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var orte := [[Vector2i(6, 7), "gasthaus"], [Vector2i(10, 17), "wiese"]]
	for o in gebiet.lampen.slice(0, 2):   # Laternen: Held eine Kachel suedoestlich
		orte.append([karte.pos_kachel(o.global_position) + Vector2i(1, 1), "laterne%d" % orte.size()])
	for o in orte:
		held.setze(o[0], "UP")
		kamera.springe()
		await get_tree().create_timer(1.5).timeout
		var zeit := {true: [], false: []}
		for i in 240:   # je 60 Bilder an, aus, an, aus; die ersten 5 je Block zaehlen nicht (Messung haengt ein Bild nach)
			kamera.lampen_an = (i / 60) % 2 == 0
			await RenderingServer.frame_post_draw
			if i % 60 >= 5: zeit[kamera.lampen_an].append(RenderingServer.viewport_get_measured_render_time_gpu(vp) + RenderingServer.viewport_get_measured_render_time_cpu(vp))
		get_tree().paused = true
		for an in [true, false]:
			kamera.lampen_an = an
			kamera.tusche_lampen()
			await knips(dir + "/%s_%s.png" % [o[1], "an" if an else "aus"])
		get_tree().paused = false
		kamera.lampen_an = true
		var mittel := func(l: Array) -> float: return l.reduce(func(s, x): return s + x, 0.0) / maxf(l.size(), 1)
		print("KOSTEN %s an %.2f ms aus %.2f ms Lichter %d" % [o[1], mittel.call(zeit[true]), mittel.call(zeit[false]),
			get_tree().get_nodes_in_group("tuschelicht").filter(func(n): return n.is_visible_in_tree()).size()])
	get_tree().quit()

func knips(p: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(p)
	print("ZEICHNEN ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " Aufrufe ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " Dreiecke")
	if leute: print("LEUTE ", leute.get_children().map(func(l): return "%s %s %s" % [l.daten["id"], l.kachel, l.anim.current_animation if l.anim else "-"]))
	print("BILD ", p, " Held ", held.kachel, " ", held.position, " Kamera ", kamera.position, " Text ", ui.textfeld.visible, " '", ui.text.text, "' Knopf ", ui.aktion_knopf.visible, " ", ui.aktion_knopf.zeichen, " '", ui.ort_schild.text, "' durchsichtig ", gebiet.gruppen.keys().filter(func(k): return gebiet.gruppen[k]["a"] < 1.0))

# 490 Flüsterwald am Rechner: --wald=<ordner> knipst aus Sicht des Helden: Ankunft vom Dorf, Garrick am Feuer, Teich, Blumenwiese
# mit Kraeutern, ein Wolf bemerkt den Helden („!“), Hoehlenmund, Kartenrand im Osten; Feuer und Ankunft auch nachts
func wald_bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--wald="): dir = a.substr(7)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	zustand.minuten = 10 * 60
	betrete("forest", Vector2i(9, 30), "UP")
	if herde: herde.aus = true   # Bilder ohne Angriff
	await get_tree().create_timer(1.5).timeout
	var orte := [["ankunft", Vector2i(9, 29), "UP"], ["feuer", Vector2i(9, 10), "RIGHT"], ["teich", Vector2i(6, 15), "LEFT"],
		["kraeuter", Vector2i(5, 7), "LEFT"], ["hoehle", Vector2i(9, 2), "UP"], ["rand", Vector2i(17, 18), "RIGHT"]]
	for o in orte:
		held.setze(o[1], o[2]); kamera.springe()
		await get_tree().create_timer(1.0).timeout
		ui.textfeld.visible = false   # Tipps beim Betreten nicht ueber dem Ort
		await knips("%s/%s.png" % [dir, o[0]])
	if herde and not herde.liste.is_empty():   # ein Jaeger zwei Kacheln vor dem Helden, gerade aufmerksam geworden
		var s: Streuner = herde.liste[0]
		for x in herde.liste:
			if x.art == "wolf": s = x
		held.setze(Vector2i(17, 19), "LEFT"); kamera.springe()   # (14, 20) war ein Baum; Zeile 19 ist hohes Gras
		s.kachel = Vector2i(15, 19); s.von = s.kachel; s.blick = Vector2i(1, 0); s.alarm_bis = herde.jetzt + 5000
		await get_tree().create_timer(1.0).timeout
		ui.textfeld.visible = false   # Tipps beim Betreten nicht ueber dem Ort
		await knips("%s/monster.png" % dir)
	licht.umschalten()
	zustand.minuten = 23 * 60   # wie der Knopf „nacht“ (390): Leute und Monster nach der Uhr
	await get_tree().create_timer(2.5).timeout
	for o in [["nacht_feuer", Vector2i(9, 10), "RIGHT"], ["nacht_ankunft", Vector2i(9, 29), "UP"]]:
		held.setze(o[1], o[2]); kamera.springe()
		await get_tree().create_timer(1.0).timeout
		ui.textfeld.visible = false   # Tipps beim Betreten nicht ueber dem Ort
		await knips("%s/%s.png" % [dir, o[0]])
	print("WALDBILDER fertig")
	get_tree().quit()

# 491 Tiefer Flüsterwald am Rechner: --tiefwald=<ordner> knipst aus Sicht des Helden: Ankunft vom Flüsterwald, Weg zwischen den
# Baeumen (Sicht 353a: Held ganz zu sehen, Weg voraus erkennbar), Morwen an ihrem Feuer mit der Huette, Grimmzahn vor seinem Platz;
# Morwen und Grimmzahn auch nachts
func tiefwald_bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tiefwald="): dir = a.substr(11)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	zustand.minuten = 10 * 60
	betrete("deep_forest", Vector2i(1, 18), "RIGHT")
	if herde: herde.aus = true   # Bilder ohne Angriff
	await get_tree().create_timer(1.5).timeout
	var orte := [["ankunft", Vector2i(1, 18), "RIGHT"], ["weg", Vector2i(21, 14), "UP"], ["morwen", Vector2i(24, 31), "UP"],
		["grimmzahn", Vector2i(22, 7), "UP"]]
	for o in orte:
		held.setze(o[1], o[2]); kamera.springe()
		await get_tree().create_timer(1.0).timeout
		ui.textfeld.visible = false
		await knips("%s/%s.png" % [dir, o[0]])
	licht.umschalten()
	zustand.minuten = 23 * 60
	await get_tree().create_timer(2.5).timeout
	for o in [["nacht_morwen", Vector2i(24, 31), "UP"], ["nacht_grimmzahn", Vector2i(22, 7), "UP"]]:
		held.setze(o[1], o[2]); kamera.springe()
		await get_tree().create_timer(1.0).timeout
		ui.textfeld.visible = false
		await knips("%s/%s.png" % [dir, o[0]])
	print("TIEFWALDBILDER fertig")
	get_tree().quit()

# 514 Gluehwuermchen am Rechner: --gluehen=<ordner> knipst nachts (23 Uhr, eine Nacht mit Gluehwuermchen) je Gebietskarte den
# groessten Schwarm aus Sicht des Helden, zwei Kacheln suedlich davon; im Augenblick, in dem die meisten dieses Schwarms leuchten
# (fester Augenblick), dazu derselbe Ort 0,8 s spaeter (Takt, Nachbar antwortet). Wald nur, wenn seine Daten im Bau sind (490).
func gluehen_bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--gluehen="): dir = a.substr(10)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	zustand.tag = 1
	while not Gluehwuermchen.heute(zustand.tag, 23 * 60): zustand.tag += 1
	for id in ["village", "forest"]:
		if not FileAccess.file_exists("res://daten/" + Gebiet.datei(id) + ".bin"): continue
		var k := Karte.lade(id)
		var fl := Gluehwuermchen.schwaerme(k)
		var zahl := {}
		for f in fl: zahl[f["mitte"]] = int(zahl.get(f["mitte"], 0)) + 1
		var best := Vector2i(-1, -1)
		for m in zahl:
			var st: Vector2i = m + Vector2i(0, 2)
			if k.begehbar(st) and (best.x < 0 or zahl[m] > zahl[best]): best = m
		if best.x < 0: continue
		var uhr := 0; var meist := -1.0
		for ms in range(0, 60000, 100):
			var s := 0.0
			for f in fl: if f["mitte"] == best: s += Gluehwuermchen.glanz(f, ms)
			if s > meist: meist = s; uhr = ms
		print("GLUEHEN %s Schwarm %s mit %d, Augenblick %d ms" % [id, best, zahl[best], uhr])
		zustand.minuten = 23 * 60
		betrete(id, best + Vector2i(0, 2), "UP")
		var hd = get("herde")   # 490 (eigener Zweig): Monster ruhig
		if hd: hd.aus = true
		licht.ziel = 1.0
		licht.stelle(1.0)
		for t in [[uhr, "a"], [uhr + 800, "b"]]:
			Gluehwuermchen.uhr_fest = t[0]
			await get_tree().create_timer(1.5).timeout
			ui.textfeld.visible = false
			await knips("%s/%s_%s.png" % [dir, id, t[1]])
	Gluehwuermchen.uhr_fest = -1
	print("GLUEHBILDER fertig")
	get_tree().quit()

# 492 Blutzahnhoehle am Rechner: --hoehle=<ordner> knipst aus Sicht des Helden: Eingang vom Wald, Gang mit Stuetzbalken, Gitter vor
# Graks Halle, Krogg im Ostfluegel, Lager am Feuer, Teich im Westen, Westfluegel mit Truhe und Kristallen, Graks Halle mit Lyra;
# dazu der Gang um 180 Grad gedreht (die Waende wechseln hoch und niedrig, raumlicht.gd)
func hoehle_bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--hoehle="): dir = a.substr(9)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	zustand.minuten = 10 * 60
	zustand.setze("cave_seen")
	betrete("cave", Vector2i(10, 18), "UP")
	if herde: herde.aus = true   # Bilder ohne Angriff
	await get_tree().create_timer(1.5).timeout
	# 492 G1 (Pruefer 08.11., 19:29: im Lager steht eine Gestalt am Bildrand): das Lager (Feuer 16/15, Lager 14-19/13-15) von unten
	# mittig statt von links, die ganze Lagerstatt im Bild
	var orte := [["eingang", Vector2i(10, 18), "UP"], ["gang", Vector2i(11, 14), "UP"], ["gitter", Vector2i(10, 7), "UP"],
		["krogg", Vector2i(15, 11), "UP"], ["lager", Vector2i(16, 16), "UP"], ["teich", Vector2i(5, 14), "LEFT"],
		["westfluegel", Vector2i(5, 9), "UP"], ["halle", Vector2i(10, 3), "UP"]]
	# 492 (Chef 04.11., 13:54, Zu 492 und 505: „Und wenn ich schon mal was gesehen habe … dann sehe ich das halt abgedunkelt“): der Held
	# geht den echten Weg Kachel fuer Kachel (Nebel: nur Betretenes und Gesehenes gedaempft, der Rest schwarz), das Gitter steht offen
	zustand.setze(Geschichte.GATE_OPEN); flaggen_neu()
	if nebel: nebel.vergiss()
	for o in orte:
		var ziel: Vector2i = o[1]
		# Lauf 308: der Weg in die Halle trat auf Graks Kachel (y 4), sein Gespräch und der Kampf liefen in die Fassung B; in die
		# Halle darum ohne Weg
		for t in ([] if o[0] == "halle" else karte.weg_eck(held.kachel, ziel)):
			var d: Vector2i = t - held.kachel
			held.setze(t, "UP" if d.y < 0 else ("DOWN" if d.y > 0 else ("LEFT" if d.x < 0 else ("RIGHT" if d.x > 0 else String(o[2])))))
			kamera.springe()
			await get_tree().create_timer(0.12).timeout
		held.setze(ziel, o[2]); kamera.springe()
		await get_tree().create_timer(1.0).timeout
		ui.textfeld.visible = false
		await knips("%s/%s.png" % [dir, o[0]])
	held.setze(Vector2i(11, 14), "DOWN"); kamera.springe()
	kamera.drehe(180.0)
	await get_tree().create_timer(2.5).timeout
	ui.textfeld.visible = false
	await knips("%s/gang_gedreht.png" % dir)
	# 492 Fassung B (Chef 08.11., 21:46 „492b“) ist seit 13.11. der Standard (licht.gd HOEHLE_UMGEBUNG 0,12, kalte Farbe); die zweite
	# Bildreihe mit B entfaellt, die erste ist B
	print("HOEHLENBILDER fertig")
	get_tree().quit()

# 505c Nebel, Rand, Ausgaenge am Rechner: --nebel=<ordner> (Chef 04.11., 14:06 „Vorgang 505c“, Zu 505 (Rand)): eine Vorlage fuer
# Wald, Dorf und Hoehle. Wald: der Weg vom Dorf nach Norden, die drei Stufen beschriftet und gemessen (Fassung B); die Ausgaenge mit
# Blick zum Rand (Sueden zum Dorf, Osten zum Tiefen Wald, Norden der Hoehlenmund); eine Ecke ganz herausgezoomt (Kamera haelt). Dorf:
# Sued- und Nordausgang. Hoehle: Nebel im Gang, beschriftet, und der Ausgang zum Tageslicht. Dazu Dreiecke mit und ohne Randwald.
# Monster ruhig, Tag (10 Uhr).
func nebel_bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nebel="): dir = a.substr(8)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	zustand.minuten = 10 * 60
	zustand.setze("quest_started"); zustand.setze("cave_seen")
	var schilder := CanvasLayer.new()
	schilder.layer = 30
	add_child(schilder)
	# Wald, Stufen: Kachel fuer Kachel nach Norden bis vor Garricks Lichtung
	betrete("forest", Vector2i(9, 29), "UP")
	if herde: herde.aus = true
	await get_tree().create_timer(1.0).timeout
	nebel.vergiss()
	for y in range(29, 17, -1):
		held.setze(Vector2i(9, y), "UP"); kamera.springe()
		await get_tree().create_timer(0.25).timeout
		if y == 22:   # dieselbe Kachel in Sicht und spaeter erkundet: Verhaeltnis der Helligkeit (Zu 505 (Rand) (1): Werte messen)
			await get_tree().create_timer(1.0).timeout
			ui.textfeld.visible = false
			# Lauf 1: (9, 25) lag bei (9, 18) unter dem Bildrand (Messung 0); am Rechner blieb (9, 21) bei (9, 18) in Sicht (rundum 5,2);
			# (11, 23): bei (9, 22) in Sicht, bei (9, 18) 5,4 Kacheln weit, also erkundet, und noch im Bild
			print("NEBELMASS Wald (11, 23) Stufe %d Helligkeit %.0f" % [nebel.nebel(11, 23), await nebel_hell(Vector2i(11, 23))])
	await get_tree().create_timer(1.0).timeout
	print("NEBELMASS Wald (11, 23) Stufe %d Helligkeit %.0f" % [nebel.nebel(11, 23), await nebel_hell(Vector2i(11, 23))])
	await nebel_stufen(schilder, "Wald: Fassung B, drei Stufen", [[0, "unbekannt: schwarz", Vector2i(3, 14)], [1, "erkundet: abgedunkelt", Vector2i(9, 25)], [2, "in Sicht: hell", Vector2i(10, 19)]])
	await knips("%s/1_wald_stufen.png" % dir)
	for c in schilder.get_children(): c.queue_free()
	# Ausgaenge mit Blick zum Rand (Drehung: 0 Norden oben, 180 Sueden oben, 270 Osten oben)
	for b in [["2_wald_sued", "forest", Vector2i(9, 30), 180.0, "Wald, Süden: Weg zum Dorf"], ["3_wald_ost", "forest", Vector2i(18, 10), 270.0, "Wald, Osten: Weg zum Tiefen Wald"],
			["4_wald_hoehlenmund", "forest", Vector2i(10, 2), 0.0, "Wald, Norden: Höhlenmund"], ["6_dorf_sued", "village", Vector2i(17, 30), 180.0, "Dorf, Süden: Feldweg"],
			["7_dorf_nord", "village", Vector2i(17, 1), 0.0, "Dorf, Norden: Weg zum Wald"],
			# Lauf 2 (Pruefer der Vorlage 15:58): alle Ausgaenge der Liste, auch der Bach im Westen und Osten und der Weg aus dem Tiefen Wald
			["10_dorf_west", "village", Vector2i(1, 24), 90.0, "Dorf, Westen: Bach"], ["11_dorf_ost", "village", Vector2i(34, 24), 270.0, "Dorf, Osten: Bach"],
			["12_tiefwald_west", "deep_forest", Vector2i(1, 18), 90.0, "Tiefer Wald, Westen: Weg zum Wald"]]:
		if karte.id != b[1]:
			betrete(b[1], b[2], "UP")
			if herde: herde.aus = true
		await nebel_blick(b[2], b[3], Kamera.FERN)
		await nebel_titel(schilder, b[4])
		await knips("%s/%s.png" % [dir, b[0]])
		print("NEBELRAND %s Ausschnitt %.2f m (gewaehlt %.2f) verkleinert %s" % [b[0], kamera.size, Kamera.FERN, kamera.rand_klein])
	# Ecke ganz herausgezoomt: die Kamera haelt am Randwald, der Ausschnitt wird kleiner
	betrete("forest", Vector2i(1, 30), "UP")
	if herde: herde.aus = true
	await nebel_blick(Vector2i(1, 30), 135.0, Kamera.WEIT)
	await nebel_titel(schilder, "Wald, Ecke Südwest, ganz herausgezoomt")
	await knips("%s/5_wald_ecke_weit.png" % dir)
	print("NEBELRAND Ecke Ausschnitt %.2f m (gewaehlt %.2f) verkleinert %s" % [kamera.size, Kamera.WEIT, kamera.rand_klein])
	# Dreiecke mit und ohne Randwald (Dorf, Suedrand)
	betrete("village", Vector2i(17, 28), "UP")
	if herde: herde.aus = true
	await nebel_blick(Vector2i(17, 28), 180.0, Kamera.FERN)
	for mit in [true, false]:
		for n in gebiet.find_children("Randwald_*", "", true, false): n.visible = mit
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		print("NEBELRAND Dreiecke %s Randwald %d, Zeichenaufrufe %d" % ["mit" if mit else "ohne", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	# 505 Lauf 2 (Chef 16:12: „Dorf mit Nebel zeigen“): vom Nordtor den Weg hinab, Stufen beschriftet (Haeuser als Ganzes)
	for n in gebiet.find_children("Randwald_*", "", true, false): n.visible = true
	betrete("village", Vector2i(17, 1), "DOWN")
	if herde: herde.aus = true
	await get_tree().create_timer(1.0).timeout
	nebel.vergiss()
	for y in range(1, 11):
		held.setze(Vector2i(17, y), "DOWN"); kamera.springe()
		await get_tree().create_timer(0.25).timeout
	kamera.zoom = Kamera.FERN; kamera.size = Kamera.FERN; kamera.nah = false; kamera.gieren_ziel = 0.0
	for i in 3: kamera.springe()
	await get_tree().create_timer(1.2).timeout
	await nebel_stufen(schilder, "Dorf: drei Stufen", [[0, "unbekannt: schwarz", Vector2i(26, 16)], [1, "erkundet: abgedunkelt", Vector2i(17, 3)], [2, "in Sicht: hell", Vector2i(17, 12)]])
	await knips("%s/13_dorf_stufen.png" % dir)
	for c in schilder.get_children(): c.queue_free()
	# Hoehle: vom Eingang in den Gang, Stufen beschriftet; dann der Ausgang mit Blick hinaus
	betrete("cave", Vector2i(10, 18), "UP")
	if herde: herde.aus = true
	await get_tree().create_timer(1.0).timeout
	nebel.vergiss()
	for t in [Vector2i(10, 18), Vector2i(10, 17), Vector2i(10, 16), Vector2i(11, 15), Vector2i(11, 14)]:
		held.setze(t, "UP"); kamera.springe()
		await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(1.0).timeout
	await nebel_stufen(schilder, "Höhle: drei Stufen", [[0, "unbekannt: schwarz", Vector2i(5, 9)], [1, "erkundet: abgedunkelt", Vector2i(10, 18)], [2, "in Sicht: hell", Vector2i(11, 12)]])
	await knips("%s/8_hoehle_stufen.png" % dir)
	for c in schilder.get_children(): c.queue_free()
	await nebel_blick(Vector2i(10, 17), 180.0, Kamera.FERN)
	await nebel_titel(schilder, "Höhle: Ausgang zum Tageslicht")
	await knips("%s/9_hoehle_ausgang.png" % dir)
	schilder.queue_free()
	print("NEBELBILDER fertig")
	get_tree().quit()

## Held auf t, Kamera mit Blick dorthin (Drehung wie kamera.gieren ab Norden), Zoom, ohne Text
func nebel_blick(t: Vector2i, drehung: float, zoom: float) -> void:
	held.setze(t, "UP")
	kamera.zoom = zoom; kamera.size = zoom; kamera.nah = false
	kamera.gieren_ziel = drehung; kamera.springe()
	for i in 3: kamera.springe()
	await get_tree().create_timer(1.2).timeout
	ui.textfeld.visible = false

func nebel_titel(e: CanvasLayer, text: String) -> void:
	for c in e.get_children(): c.queue_free()
	nebel_schild(e, text, Vector2(get_viewport().get_visible_rect().size.x / 2.0, 60), 26)
	await get_tree().create_timer(0.3).timeout
	ui.textfeld.visible = false

## mittlere Helligkeit (0-255) des Bilds um die Mitte der Kachel t (9 x 9 Punkte)
func nebel_hell(t: Vector2i) -> float:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var q := kamera.unproject_position(karte.kachel_pos(t))
	var sk := Vector2(img.get_width(), img.get_height()) / get_viewport().get_visible_rect().size
	var summe := 0.0; var n := 0
	for dy in range(-4, 5):
		for dx in range(-4, 5):
			var x := int(q.x * sk.x) + dx * 2; var y := int(q.y * sk.y) + dy * 2
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
			var c := img.get_pixel(x, y)
			summe += (0.299 * c.r + 0.587 * c.g + 0.114 * c.b) * 255.0; n += 1
	return summe / n if n > 0 else -1.0   # -1: Kachel nicht im Bild (Lauf 1 meldete 0)

## mittlere Helligkeit (0-255) von img um die Mitte der Kachel t (9 x 9 Punkte), wie nebel_hell
func bild_hell(img: Image, t: Vector2i) -> float:
	var q := kamera.unproject_position(karte.kachel_pos(t))
	var sk := Vector2(img.get_width(), img.get_height()) / get_viewport().get_visible_rect().size
	var summe := 0.0; var n := 0
	for dy in range(-4, 5):
		for dx in range(-4, 5):
			var x := int(q.x * sk.x) + dx * 2; var y := int(q.y * sk.y) + dy * 2
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
			var c := img.get_pixel(x, y)
			summe += (0.299 * c.r + 0.587 * c.g + 0.114 * c.b) * 255.0; n += 1
	return summe / n if n > 0 else -1.0

## je Stufe die naechste Kachel im Bild beschriften; Helligkeit des Bilds dort (9 x 9 Punkte um die Kachelmitte) messen, vor den Schildern
func nebel_stufen(e: CanvasLayer, titel: String, stufen: Array) -> void:
	# 505 Lauf 2 (Pruefer 16:01, Bild 2: „Titel doppelt übereinander“): der Titel des vorigen Bilds stand noch
	for c in e.get_children(): c.queue_free()
	await get_tree().process_frame
	ui.textfeld.visible = false
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var orte := []
	for st in stufen:
		var t := nebel_kachel(int(st[0]), st[2])
		if t.x < 0: print("NEBELMASS %s %s: keine Kachel im Bild" % [titel, st[1]]); continue
		var q := kamera.unproject_position(karte.kachel_pos(t))
		var sk := Vector2(img.get_width(), img.get_height()) / get_viewport().get_visible_rect().size
		var summe := 0.0; var n := 0
		for dy in range(-4, 5):
			for dx in range(-4, 5):
				var x := int(q.x * sk.x) + dx * 2; var y := int(q.y * sk.y) + dy * 2
				if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
				var c := img.get_pixel(x, y)
				summe += (0.299 * c.r + 0.587 * c.g + 0.114 * c.b) * 255.0; n += 1
		print("NEBELMASS %s %s Kachel %s Helligkeit %.0f" % [titel, st[1], t, summe / maxf(1.0, n)])
		orte.append([st[1], q])
		# 505 Lauf 2 (Uebergabe 17:20: Hoehle „nie gesehen“ 27 statt 0, Ursache offen): Fels gilt bis 2 Kacheln vom gesehenen Boden
		# als gesehen und ragt im Bild nach oben ueber die Kachel dahinter; streng misst eine Kachel, um die bis 2 Kacheln (nach Sueden,
		# zur Kamera, bis 4) auch Fels und Baeume dieselbe Stufe haben. Gleich dunkel wie oben: der Wert ist echt; 0: die Messung traf Fels
		var ts := nebel_kachel(int(st[0]), st[2], true)
		if ts.x >= 0: print("NEBELMASS %s %s streng Kachel %s Helligkeit %.0f" % [titel, st[1], ts, bild_hell(img, ts)])
		elif ts.x < 0: print("NEBELMASS %s %s streng: keine Kachel im Bild" % [titel, st[1]])
	nebel_schild(e, titel, Vector2(get_viewport().get_visible_rect().size.x / 2.0, 60), 26)
	for o in orte: nebel_schild(e, o[0], o[1], 20)
	await get_tree().create_timer(0.3).timeout
	ui.textfeld.visible = false

## naechste Kachel mit dieser Stufe (kein Baum), die im Bild liegt; sonst (-1, -1)
func nebel_kachel(stufe: int, gern: Vector2i, streng := false) -> Vector2i:
	var r := get_viewport().get_visible_rect().size
	var best := Vector2i(-1, -1); var bd := 1e9
	for ty in karte.hoehe:
		for tx in karte.breite:
			var t := Vector2i(tx, ty)
			if nebel.nebel(tx, ty) != stufe or nebel.zeichen_name(tx, ty) in ["TREE"] + Nebel.HOEHLENFELS: continue
			# Lauf 1: am Uebergang mischt der Nebel weich mit den Nachbarn (nie gesehen 24 und 31 statt etwa 10); nur Kacheln, deren
			# Nachbarn dieselbe Stufe haben; in der Hoehle nicht am Ausgang (Tageslicht, „erkundet“ 64 heller als „in Sicht“)
			var rein := true
			for d in NACHBARN + [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
				var u: Vector2i = t + d
				if u.x >= 0 and u.y >= 0 and u.x < karte.breite and u.y < karte.hoehe and not nebel.fest(u.x, u.y) and nebel.nebel(u.x, u.y) != stufe: rein = false
			if rein and streng:
				for dy in range(-2, 5):
					for dx in range(-2, 3):
						var u := t + Vector2i(dx, dy)
						if u.x >= 0 and u.y >= 0 and u.x < karte.breite and u.y < karte.hoehe and nebel.nebel(u.x, u.y) != stufe: rein = false
			if not rein: continue
			if karte.id == "cave" and ty >= karte.hoehe - 3: continue
			var p := karte.kachel_pos(t)
			if kamera.is_position_behind(p): continue
			var q := kamera.unproject_position(p)
			if q.x < 90 or q.x > r.x - 90 or q.y < 120 or q.y > r.y - 120: continue
			var d := Vector2(t - gern).length()
			if d < bd: bd = d; best = t
	return best

func nebel_schild(e: CanvasLayer, text: String, p: Vector2, groesse: int) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", Color(0.96, 0.93, 0.85))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 8)
	e.add_child(l)
	l.reset_size()
	l.position = p - Vector2(l.size.x / 2.0, l.size.y / 2.0)
	if groesse < 26:   # Punkt auf der Kachel, Schrift darueber
		var punkt := ColorRect.new()
		punkt.color = Color(0.85, 0.68, 0.25)
		punkt.size = Vector2(10, 10)
		punkt.position = p - Vector2(5, 5)
		e.add_child(punkt)
		l.position.y -= l.size.y * 0.8

# 1268.5 (1268 A, Chef 15.11., 10:51: „Bildrate und Ladezeit je Ort in jedem Lauf melden, Warnung beim Abfall“): --bildrate=<datei.json>
# geht Dorf, Wald und Höhle ab und beginnt im Wald den Wolfskampf; je Ort Ladezeit (Messung.laden), dann BILDRATE_SEK Sekunden Bildzeiten
# (Schnitt, langsamstes 1 %, längste, über 50 ms) und die höchsten Zeichenaufrufe und Dreiecke. Monster ruhig, 10 Uhr. Der Lauf ruft es im
# Renderer des Handys (mobile, Lavapipe) und vergleicht mit tools/bildrate.py gegen godot/tests/bildrate_grundwert.json
const BILDRATE_RUHE := 1.5
const BILDRATE_SEK := 4.0
func bildrate_lauf() -> void:
	var datei := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bildrate="): datei = a.substr(11)
	if datei == "": return
	zustand.minuten = 10 * 60
	licht_nach_uhr(true)
	var orte := {}
	for o in [["dorf", START, START_KACHEL, "DOWN"], ["wald", "forest", Vector2i(9, 29), "UP"], ["hoehle", "cave", Vector2i(10, 18), "UP"]]:
		if o[1] != karte.id: betrete(String(o[1]), o[2], String(o[3]))
		if herde: herde.aus = true
		await get_tree().create_timer(BILDRATE_RUHE).timeout
		var w := await _bildrate_fenster()
		w["laden_ms"] = roundf(float(Messung.laden.get(String(o[1]), -1.0)))
		orte[o[0]] = w
		print("BILDRATE %s %s" % [o[0], JSON.stringify(w)])
	betrete("forest", Vector2i(9, 29), "UP")
	if herde: herde.aus = true
	await get_tree().create_timer(BILDRATE_RUHE).timeout
	kampf_im_wald(Vector2i(9, 29), "RUDEL")   # ohne await: der Kampf wartet auf den Zug des Helden, gemessen wird der stehende Kampfort
	var bis := Time.get_ticks_msec() + 60000
	while kampf == null and Time.get_ticks_msec() < bis: await get_tree().process_frame
	if kampf != null:
		await get_tree().create_timer(BILDRATE_RUHE).timeout
		var w := await _bildrate_fenster()
		w["laden_ms"] = roundf(Messung.kampf_ms)
		orte["kampf"] = w
		print("BILDRATE kampf %s" % JSON.stringify(w))
	else: print("FEHLER BILDRATE kein Kampfort nach 60 s")
	var f := FileAccess.open(datei, FileAccess.WRITE)
	f.store_string(JSON.stringify({"renderer": RenderingServer.get_current_rendering_method(), "grafik": RenderingServer.get_video_adapter_name(),
		"cpu": OS.get_processor_name(), "kerne": OS.get_processor_count(), "fenster": str(get_viewport().get_visible_rect().size), "orte": orte}, "  "))
	f.close()
	print("BILDRATE fertig %s" % datei)
	get_tree().quit()

## BILDRATE_SEK Sekunden Bildzeiten, gemessen von Bild zu Bild (unabhängig von _process der Welt, die im Kampf ruht)
func _bildrate_fenster(je_bild := Callable()) -> Dictionary:
	var ms: Array = []
	var zeichen := 0
	var dreiecke := 0
	var t := Time.get_ticks_usec()
	var ende := t + int(BILDRATE_SEK * 1e6)
	while t < ende:
		await get_tree().process_frame
		var n := Time.get_ticks_usec()
		ms.append((n - t) / 1000.0)
		t = n
		if je_bild.is_valid(): je_bild.call()   # 698: Grafikzeit je Bild dazu
		zeichen = maxi(zeichen, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		dreiecke = maxi(dreiecke, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	var w := Messung.werte(ms)
	return {"fps": snappedf(float(w["fps"]), 0.1), "eins_ms": roundf(float(w["eins"])), "laengste_ms": roundf(float(w["laengste"])),
		"ueber50": int(w["langsam"]), "bilder": ms.size(), "zeichen": zeichen, "dreiecke": dreiecke}

# 698 Grafikstufen (698a A, Folgerungen): --grafik698=<ordner> misst und knipst je Stufe (Hoch, Mittel, Niedrig) das Dorf am Abend
# (Brunnen, 20 Uhr: Lampen, Rauch und Fackeln der Kits) und die Höhle (Eingang wie 1268.5); je Stufe ein neuer Aufbau des Orts wie am
# Ladepunkt. Zeilen GRAFIK698 (Grafikzeit je Bild, Bilder/s) und <ort>_<stufe>.png; der Lauf setzt Hoch und Niedrig nebeneinander
func grafik_bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--grafik698="): dir = a.substr(12)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false
	# zuerst die Einmess-Blende (1365) wie beim ersten Start, geknipst, wenn die Worte stehen
	blende.color.a = 1.0
	Grafik.probe = true; Grafik.wahl = "auto"; Grafik.auto_stufe = -1
	await einmessen(func(): await knips("%s/einmessen.png" % dir))
	Grafik.probe = false
	blende.color.a = 0.0
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for o in [["dorf", START, START_KACHEL, "DOWN", 0.5], ["hoehle", "cave", Vector2i(10, 18), "UP", -1.0]]:
		for st in [Grafik.HOCH, Grafik.MITTEL, Grafik.NIEDRIG]:
			Grafik.zwang = st
			betrete(String(o[1]), o[2], String(o[3]))
			if herde: herde.aus = true
			if float(o[4]) >= 0.0: licht.ziel = float(o[4]); licht.stelle(float(o[4]))
			kamera.springe()
			await get_tree().create_timer(BILDRATE_RUHE).timeout
			ui.textfeld.visible = false
			var gpu: Array = []
			var w := await _bildrate_fenster(func(): gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp)))
			var gw := Messung.werte(gpu)
			print("GRAFIK698 %s %s: Grafikzeit %.1f ms je Bild (langsamstes 1 %%: %.1f), Bilder/s %.1f, Zeichenaufrufe %d, Schatten %d px, 3D %.0f %%" % [o[0],
				Grafik.STUFE_NAME[st], 1000.0 / maxf(float(gw.get("fps", 0.0)), 0.001) if not gw.is_empty() else -1.0, float(gw.get("eins", -1.0)), float(w["fps"]),
				int(w["zeichen"]), Grafik.SONNE_PX[Grafik.aktiv], Grafik.SCHAERFE[Grafik.aktiv] * 100.0])
			await knips("%s/%s_%s.png" % [dir, o[0], Grafik.STUFE_NAME[st]])
	Grafik.zwang = -1
	print("GRAFIK698 fertig")
	get_tree().quit()

# 1270.6 (1270.5 A, Votum Sokrates „Überzeichnungs-Ansicht vorher am Rechner“): --ueberzeichnung1270=<ordner> knipst Wald 11/19 und
# Tiefer Flüsterwald 9/12 (die Messorte des Chefs) je normal und in Godots Überzeichnungs-Ansicht (je heller, desto öfter wird der
# Bildpunkt gemalt), Stufe Niedrig wie das Tablet; Zeilen UEBERZ1270 mit der mittleren Helligkeit der Ansicht als Maß
func ueberzeichnung_bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ueberzeichnung1270="): dir = a.substr(21)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false
	zustand.minuten = 11 * 60
	licht_nach_uhr(true)
	Grafik.zwang = Grafik.NIEDRIG
	for o in [["wald", "forest", Vector2i(11, 19)], ["tiefwald", "deep_forest", Vector2i(9, 12)]]:
		betrete(String(o[1]), o[2], "DOWN")
		if herde: herde.aus = true
		kamera.springe()
		await get_tree().create_timer(BILDRATE_RUHE).timeout
		ui.textfeld.visible = false
		get_viewport().debug_draw = Viewport.DEBUG_DRAW_DISABLED
		await knips("%s/%s_normal.png" % [dir, o[0]])
		get_viewport().debug_draw = Viewport.DEBUG_DRAW_OVERDRAW
		for i in 3: await get_tree().process_frame
		await knips("%s/%s_ueberzeichnung.png" % [dir, o[0]])
		var img := get_viewport().get_texture().get_image()
		img.resize(img.get_width() / 8, img.get_height() / 8)
		var summe := 0.0
		for y in img.get_height():
			for x in img.get_width(): summe += img.get_pixel(x, y).get_luminance()
		print("UEBERZ1270 %s: mittlere Helligkeit %.3f, Zeichenaufrufe %d, Renderer %s" % [o[0], summe / (img.get_width() * img.get_height()),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), RenderingServer.get_current_rendering_method()])
		get_viewport().debug_draw = Viewport.DEBUG_DRAW_DISABLED
	Grafik.zwang = -1
	print("UEBERZ1270 fertig")
	get_tree().quit()

# 558 Robe am Rechner (Chef 04.11., 11:31, Bild Build 257 im Tiefen Fluesterwald): --robe558=<ordner> knipst den Magier wie im Spiel,
# zur Kamera gewandt: Tiefer Fluesterwald am Weg Tag und Nacht (wie das Bild des Chefs), Dorfplatz Tag, Nahstufe; der Ablauf
# tom-probe-558.yml ruft es einmal mit der Robe von jetzt und einmal mit der neuen (held3.py STOFF) und setzt beide nebeneinander
func robe_bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--robe558="): dir = a.substr(10)
	if dir == "": return
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false
	werte = BrsHeld.fuer_spiel(zustand.name, "Mensch", "Zauberlehrling")
	_ruhende_plaetze()
	var orte := [["wald_tag", "deep_forest", Vector2i(21, 14), 10 * 60, false], ["wald_nacht", "deep_forest", Vector2i(21, 14), 22 * 60 + 25, true],
		["dorf_tag", "village", Vector2i(6, 8), 11 * 60, false], ["dorf_nah", "village", Vector2i(6, 8), 11 * 60, false]]
	var nacht := false
	for o in orte:
		zustand.minuten = int(o[3])
		if karte == null or karte.id != String(o[1]): betrete(String(o[1]), o[2], "DOWN")
		if herde: herde.aus = true   # Bilder ohne Angriff
		if bool(o[4]) != nacht:
			licht.umschalten(); nacht = bool(o[4])
		held.neu_figur(HeldFigur.wahl(werte, zustand))
		held.setze(o[2], "DOWN")
		if String(o[0]) == "dorf_nah": kamera.nah_fern()
		kamera.springe()
		var zu: Vector3 = kamera.global_basis.z   # zur Kamera gewandt (wie --bilder nah)
		held.rotation.y = atan2(zu.x, zu.z)
		await get_tree().create_timer(2.5).timeout
		ui.textfeld.visible = false
		await knips("%s/%s.png" % [dir, o[0]])
	print("ROBE558 fertig")
	get_tree().quit()

# 399.5 Grundrisse am Rechner: --raeume=<ordner> knipst je Grundriss aus der Grundansicht wie die alten Vergleichsbilder (Held wie
# HELDORT inn:4:6, sonst 4:4, Blick nach oben) Tag und Nacht, dazu um 180 Grad gedreht (die Waende vor dem Raum werden zur Bruestung)
func raeume_bilder() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--raeume="): dir = a.substr(9)
	if dir == "": return
	var stufen: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nachtstufen="): stufen = a.substr(14).split(",")
	DirAccess.make_dir_recursive_absolute(dir)
	ui.mess.visible = false
	ui.oben.visible = false
	ui.leiste.visible = false
	for r in [["inn", Vector2i(4, 6)], ["shop", Vector2i(4, 4)], ["elder", Vector2i(4, 4)], ["temple", Vector2i(4, 4)]]:
		licht.ziel = 0.0
		licht.stelle(0.0)
		betrete(r[0], r[1], "UP")
		await get_tree().create_timer(1.5).timeout
		ui.sage([])
		ui.textfeld.visible = false   # Gruss beim Eintreten und Tipps: nicht ueber dem Raum
		ui.textfeld.visible = false   # Lauf 1: der Gruss kam nach dem Ausblenden wieder (Textkasten unten im Bild)
		await knips(dir + "/%s_tag.png" % r[0])
		kamin_lage(r[0] + "_tag")
		if "--kerzenprobe" in OS.get_cmdline_user_args(): await kerzen_probe(dir, r[0] + "_tag")
		licht.ziel = 1.0
		licht.stelle(1.0)
		await get_tree().create_timer(1.0).timeout
		ui.textfeld.visible = false
		await knips(dir + "/%s_nacht.png" % r[0])
		kamin_lage(r[0] + "_nacht")
		if "--kerzenprobe" in OS.get_cmdline_user_args(): await kerzen_probe(dir, r[0] + "_nacht")
		for v in stufen:   # Probe: Umgebung nachts in Stufen „Umgebung[:Kontrast[:Mondfaktor]]“, ein Lauf fuer mehrere Messungen
			var t := String(v).split(":")
			licht.env.ambient_light_energy = float(t[0])
			if t.size() > 1: licht.env.adjustment_contrast = float(t[1])
			if t.size() > 2 and gebiet.raumlicht:
				for f in gebiet.raumlicht.fenster: (f[0] as SpotLight3D).light_energy = f[1] * float(t[2])
			await get_tree().create_timer(0.3).timeout
			await knips(dir + "/%s_nacht_%s.png" % [r[0], v])
		licht.stelle(1.0)
		licht.ziel = 0.0
		licht.stelle(0.0)
		kamera.drehe(180.0)
		await get_tree().create_timer(2.5).timeout
		ui.textfeld.visible = false
		await knips(dir + "/%s_gedreht.png" % r[0])
		kamera.nach_norden()
		await get_tree().create_timer(2.5).timeout
	get_tree().quit()

# 501: wo im Bild der Kamin brennt (Fuss der Flamme), damit das Bild fuer den Chef darum ausgeschnitten wird (ohne Ansehen)
func kamin_lage(name: String) -> void:
	var cam := kamera.get_viewport().get_camera_3d()
	for f in gebiet.raumlicht.flammen:
		var kern: Node3D = f[0]
		if kern.global_basis.get_scale().y < 1.0 or not kern.is_visible_in_tree(): continue
		var q := cam.unproject_position(kern.global_position)
		print("KAMIN %s %d %d" % [name, q.x, q.y])

# 399.5 Lichtinseln (Pruefer Lauf 6: keine um die Tischkerzen): dasselbe Bild ohne Kerzenlicht und die Kerzen am Schirm, damit
# raeume_blatt.py den Anteil der Kerzen am Boden misst (ohne Ansehen)
func kerzen_probe(dir: String, name: String) -> void:
	var aus: Array = []
	for f in gebiet.raumlicht.feuer:
		var o: OmniLight3D = f[0]
		if o.get_meta("art", "") == "kerze" and o.visible:
			var q := kamera.get_viewport().get_camera_3d().unproject_position(o.global_position)
			var b := kamera.get_viewport().get_camera_3d().unproject_position(o.global_position - Vector3(0, o.global_position.y, 0))
			print("KERZE %s %d %d %d %d %.2f %.2f" % [name, q.x, q.y, b.x, b.y, o.omni_range, o.global_position.y])
			o.visible = false
			aus.append(o)
	await get_tree().create_timer(0.3).timeout
	await knips(dir + "/%s_ohnekerzen.png" % name)
	for o in aus: (o as OmniLight3D).visible = true
	await get_tree().create_timer(0.3).timeout

# 390 (Rast) am Rechner: --rastprobe oeffnet das Feuer und die Theke, waehlt und schreibt den Stand je Schritt (ohne Bild);
# Ende mit quit. Gegenprobe der Regeln: tests/rast_test.gd
func rast_probe() -> void:
	if not "--rastprobe" in OS.get_cmdline_user_args(): return
	await get_tree().create_timer(0.5).timeout
	var h := held_werte()
	var log := func(was: String) -> void:
		var knoepfe := ui.wahl_box.get_children().filter(func(c): return c is Button).map(func(b): return "%s%s" % [b.text, "" if not b.disabled else " (aus)"])
		print("RASTPROBE %s | Feld %s %s | Text %s '%s' | Tag %d %02d:%02d | TP %d/%d | Gold %d | Met %d | Nacht %s | %s" % [was, ui.waehlt(), knoepfe,
			ui.spricht(), ui.text.text, zustand.tag, zustand.minuten / 60, zustand.minuten % 60, h.leben, h.max_leben(), zustand.gold, zustand.met, licht.ziel > 0.5,
			zustand.taschen])
	h.leben = 1
	zustand.minuten = 20 * 60
	oeffne_rast("feuer")
	log.call("Feuer offen")
	ui.gewaehlt.emit("kurz")
	await get_tree().create_timer(3.0).timeout
	log.call("nach kurz")
	ui.naechste()
	log.call("Zeile weg")
	oeffne_rast("feuer")
	ui.gewaehlt.emit("lang")
	await get_tree().create_timer(3.0).timeout
	log.call("nach lang")
	ui.naechste()
	oeffne_rast("feuer")
	log.call("Feuer wieder")
	ui.gewaehlt.emit("")
	log.call("Weiter")
	zustand.gold = 12
	spiele([{"art": "schenke"}, {"art": "sagen", "text": {"de": "Nach der Theke.", "en": "After the counter."}}])
	log.call("Theke")
	for i in 5: ui.gewaehlt.emit("met")
	log.call("fuenf Met")
	ui.gewaehlt.emit("lang")
	await get_tree().create_timer(3.0).timeout
	log.call("Zimmer heute")
	ui.gewaehlt.emit("")
	log.call("Theke zu")
	ui.naechste()
	# Laden: tests/laden_test.gd (Regeln) und tests/bedienung_test.gd (ladenschirm.gd, 416.3)
	get_tree().quit()


## Umhang ruht (Chef 14.12., 20:24): Angelegtes an ausgeblendeten Plätzen wandert in den Rucksack, seine Werte zählen nicht
func _ruhende_plaetze() -> void:
	for g in werte.ablegen_ausgeblendet(): zustand.beutel.append(g)
