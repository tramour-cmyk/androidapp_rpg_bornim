class_name Held
extends Node3D
# 348.6: der Held aus tools/blender348/v3 (held.glb in Metern, Skelett, Gehen/Stehen, gebackene Textur) mit Fackel;
# geht einen Weg aus Kachelmitten (Tippen) oder in eine Richtung (Joystick), stoesst nirgends durch (Karte.begehbar).
# Tempo wie im alten Spiel (FreeWalk.WALK/RUN, Terrain.stepFactor); Gehen wird so schnell abgespielt, dass nichts gleitet.

signal steht_auf(kachel: Vector2i)
signal stoesst(kachel: Vector2i)       # will auf eine Kachel, die sperrt (Game.move: Move.Blocked)

const RAND := 0.3                      # Meter: so nah kommt die Koerpermitte an Unbegehbares

var karte: Karte
var modell: Node3D
var anim: AnimationPlayer
var gang := 1.08                       # m/s, mit denen „Gehen“ ohne Gleiten laeuft (held-info.json)
var renn := 0.0                        # m/s, mit denen „Rennen“ ohne Gleiten laeuft (held-info.json; 0: altes Modell ohne Rennen)
var waffengang := ""                   # 417 Runde 4: Gehen_<gang>, Rennen_<gang> aus den Paketen (heldfigur.gd bewaffne), leer: ohne
var gang_w := 0.0                      # m/s ohne Gleiten der Paketbewegungen
var renn_w := 0.0
# Schleichen (Chef 28.12., 15:46): geduckt und langsamer; schleichen.gd schaltet, hier nur Tempo (werte.json schleichen.tempo) und Bewegung
var schleicht := false
var gang_s := 0.0                      # m/s ohne Gleiten von HeldFigur.SCHLEICH_GANG (0: ohne die Bewegung)
const SCHLEICH_STAND := ["Stehen_Schleichen", "Stehen_Schleichen_R"]   # linker, rechter Fuß vorn

## der geduckte Stand, in dem die Füße dem laufenden Schritt am nächsten sind
func _schleich_stand() -> String:
	var cur := String(anim.assigned_animation)   # auch wenn sie eben zu Ende ging (Trinken)
	if cur in SCHLEICH_STAND: return cur
	if cur.begins_with(HeldFigur.SCHLEICH_TRINKEN): return cur.trim_prefix(HeldFigur.SCHLEICH_TRINKEN)
	if cur != HeldFigur.SCHLEICH_GANG or not anim.has_animation(SCHLEICH_STAND[1]): return SCHLEICH_STAND[0]
	var a := anim.get_animation(cur)
	var halb := float(a.get_meta("halb", a.length / 2.0))
	var t := anim.current_animation_position
	return SCHLEICH_STAND[1] if t > halb * 0.5 and t < (halb + a.length) * 0.5 else SCHLEICH_STAND[0]

## Bewegung unter dem Essen und Trinken aus der Tasche: geduckt bleibt er geduckt (Chef 28.12., 18:43: Handeln unterbricht das Schleichen nicht)
func _haltung_zu(aufrecht: String) -> String:
	if not schleicht or gang_s <= 0.01: return aufrecht
	return HeldFigur.SCHLEICH_TRINKEN + _schleich_stand() if aufrecht == "Ruhe_Trinken" else _schleich_stand()

## die Schleichtaste währenddessen: Beine und Rumpf wechseln, Arm und Kopf laufen an derselben Stelle weiter
func _haltung_nach(aufrecht: String) -> void:
	var cur := anim.current_animation
	if cur == "" or (cur.trim_prefix(HeldFigur.SCHLEICH_TRINKEN) in SCHLEICH_STAND) == (schleicht and gang_s > 0.01): return
	var soll := _haltung_zu(aufrecht)
	var stelle := anim.current_animation_position
	anim.play(soll, ueberblendung("Stehen", false), anim.get_playing_speed() / maxf(0.01, anim.speed_scale))
	if aufrecht == "Ruhe_Trinken": anim.seek(stelle)

## Beim Ducken und Aufrichten mischt die Überblendung zwei Beinstellungen, die Ballen sanken dabei bis 12 cm in den Boden: so weit hebt
## es die Figur. Nur solange er schleicht und kurz danach
var _ballen := PackedInt32Array()
var _boden_bis := -1.0
var _geruest: Skeleton3D               # der Figur, einmal gesucht (neu_figur leert es)
func _am_boden() -> void:
	if schleicht:
		if _geruest == null and modell: _geruest = Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
		if _boden_bis < 0.0 and modell: HeldFigur.rock_beine(modell, _geruest, true)
		_boden_bis = zeit + float(Schleichen.werte()["boden_ms"]) / 1000.0
	if modell == null or zeit > _boden_bis:
		if modell and _boden_bis >= 0.0:
			modell.position.y = 0.0
			HeldFigur.rock_beine(modell, null, false)
		_boden_bis = -1.0
		return
	var sk := _geruest
	if sk == null: return
	if _ballen.is_empty(): _ballen = PackedInt32Array([sk.find_bone("ball_l"), sk.find_bone("ball_r")])
	var tief := 0.0
	for b in _ballen:
		if b >= 0: tief = minf(tief, (sk.global_transform * sk.get_bone_global_pose(b).origin).y - modell.global_position.y)
	modell.position.y = -tief
static var schnell := 1.0              # 555 Testmenue „Schnell“: Gehen und Laufen dreifach, damit das Durchspielen flott geht
var last_faktor := 1.0                 # 2.9 Tragkraft: wer mehr traegt als seine Grenze, geht langsamer (Tragkraft.tempo; spiel.gd setzt es)
# Chef 10.12., 06:12 („nach Last … sieht dann beim Rennen wieder aus, als würde er in Zeitlupe rennen … ich bleibe in der Luft“): die Last
# senkte Tempo und Rennschwelle zugleich, das Rennen lief darum bis halb so schnell ab, der Flug doppelt so lang. Tragkraft.gang() (werte.json
# tragkraft.gang) wählt, wie er unter Last läuft: „heute“ wie bisher; „tempo“ die Bewegung nach dem wahren Tempo (unter der Rennschwelle
# ohne Last geht er, in vollem Takt); „schwer“ dazu vorgebeugt (lastbeuge.gd) und hörbarer Atem; „deckel“ die Last deckelt nur das
# Höchsttempo, Gehen bleibt, wie es ist
var volk_tempo := 1.0                  # Zwergengang „tempo“ (HeldFigur.gang_volk): Anteil am Tempo unterwegs, Gehen und Rennen
static var last_gang := ""             # Film und Test: übersteuert werte.json
var last_beuge: Lastbeuge
static func last_art() -> String: return last_gang if last_gang != "" else Tragkraft.gang()
var tempo_jetzt := 0.0                 # Chef 25.10., 18:20: „Übergang von Gehen zu Rennen ist zu krass“: das Tempo steigt und faellt weich
const BESCHL := 5.0                    # m/s²: von Gehen (2,1) auf Rennen (4,3) in gut 0,4 s
var weg: Array[Vector3] = []
var richtung := Vector3.ZERO           # Joystick, Laenge 0..1
var laeuft := false
var fackel: OmniLight3D
var flamme: MeshInstance3D
var fackel_teil: Fackel   # 1140: fackel.gd, auch im Menü und im Kampfort
var fackelarm: Fackelarm   # hebt den linken Arm mit der Fackel (fackelarm.gd)
var kachel := Vector2i(-1, -1)
var auf := Vector2i(-1, -1)   # Paula 10.12.: Kachel, fuer die steht_auf zuletzt kam
var zeit := 0.0
var ruhe := "Stehen"                  # 397: jetzige Ruhebewegung (Gebiet.ruhe_naechste)
var ruhe_bis := -1.0
var ruhe_zufall := RandomNumberGenerator.new()
# 592 (Chef 05.11., 19:3x und 22:0x „592 so“): geht ihm die Ausdauer aus, bleibt er etwa 1 s stehen, die Haende auf den Knien
# (Stehen_3, Idle_Tired), und atmet schwer (Keuchen: klang.gd atme); danach geht er steuerbar weiter, bis ein Viertel zurueck ist
# (Ausdauer.WIEDER). Steht er atemlos, bleibt er so gebeugt; das Stehen erholt doppelt so schnell wie das Gehen (Ausdauer)
const ATEM_HALT := 1.0                 # s
const MUEDE := "Stehen_3"
var atemlos := false
var atem_halt_bis := -1.0              # zeit

# jedes Bild aus spiel.gd mit Zustand.atemlos
func atemlos_neu(an: bool) -> void:
	if an and not atemlos and anim and anim.has_animation(MUEDE): atem_halt_bis = zeit + ATEM_HALT
	atemlos = an
var gestossen := Vector2i(-1, -1)
var stoss_zeit := -9.0
var leute: Array = []                  # Leute der Karte (spiel.gd): durch sie geht er nicht
var atem = null                        # 453.2: kampf/atem.gd (null ohne UAL-Geruest)
var renn_s := 0.0                      # 453.2: so lange rennt er schon (s); danach atmet er schneller und beruhigt sich
# 453.2 (Chef 13:0x: „nach Rennen schneller und abklingend“): nach RENN_VOLL s Rennen volle Anstrengung, nach Gehen etwas
const RENN_VOLL := 6.0
const GEH_ANSTRENGUNG := 0.15

var abbremsen := false                # 416.4: wird langsamer ohne Halt (ABBREMS, auslaufen)
var soll_jetzt := 0.0                  # 416.4: Zieltempo dieses Bilds
var faellt := false                    # 416.4: tempo_jetzt sinkt in diesem Bild

var wahl := {}                         # 376.1 Klasse, Aussehen, Ausruestung (HeldFigur.wahl); leer: der bisherige Held

func _init(k: Karte, w: Dictionary = {}) -> void:
	karte = k
	wahl = w
	name = "Held"

func _ready() -> void:
	baue_figur()

# 522 (Chef 03.11., 23:33, Build 249: „Ausrüstung geändert (Schild gegeben), aber im Spiel kein Schild“): die Figur wurde nur beim
# Betreten einer Karte gebaut; nach einer Aenderung der Ausruestung (Testmenue, Ausruestungsschirm) baut spiel.gd sie hier neu,
# Ort, Blick, Weg und Fackel bleiben, die Bewegung laeuft weiter
func neu_figur(w: Dictionary) -> void:
	var war: String = String(anim.current_animation) if anim else ""
	if modell:
		remove_child(modell)
		modell.queue_free()
	modell = null; anim = null; atem = null; fackel = null; flamme = null; last_beuge = null; feuerhaende = null; trinken_bis = -1.0; sammeln_bis = -1.0
	mats.clear()
	waffengang = ""; gang_w = 0.0; renn_w = 0.0
	_ballen.clear(); _boden_bis = -1.0; _geruest = null
	wahl = w
	baue_figur()
	nacht(nacht_k)
	if anim and war != "" and anim.has_animation(war): anim.play(war, 0.0)

func baue_figur() -> void:
	# 376.1: je Klasse der Held auf dem Kaufkoerper (heldfigur.gd), sonst der bisherige (held.bin, rig.py)
	modell = HeldFigur.baue(wahl, mats) if not wahl.is_empty() else null
	var kauf := modell != null
	if not kauf:
		modell = Gebiet.lade_glb("res://daten/held.bin")
		Gebiet.male(modell, null, 2, mats)
	add_child(modell)
	for m in mats: (m as ShaderMaterial).set_shader_parameter("metall", 1.0)   # 348.6 Glanz an Kette und Helm (toon.gdshader)
	if "--teilfarbe" in OS.get_cmdline_user_args():   # nur zum Messen: Teile in Falschfarben (toon.gdshader teil, rig.py TEILMASKE)
		for m in mats: (m as ShaderMaterial).set_shader_parameter("teil", 1.0)
	# 348.6 Kette nachts (Helfer: Kette fast weiss, Gesicht darunter schwarz wie eine Maske; gemessen ohne Fackel Kette = Gesicht, mit Fackel
	# Kette 0,29, Gesicht 0,22: das Licht sass 9 cm ueber der Flamme seitlich am Kopf, traf die Brust von oben, das Gesicht streifend):
	# Metall streut Lampenlicht wenig (kette_lampe), nachts weniger Umgebung (kette_umgebung in nacht()); Licht vor der Flamme (richte_fackel)
	for m in mats: (m as ShaderMaterial).set_shader_parameter("kette_lampe", 0.35)
	if not kauf and not FileAccess.file_exists("res://daten/held-info.json"):   # nur ohne gebaute Modelle (Kerntest): hier endet der Aufbau
		push_error("Held ohne gebaute Modelle: held-info.json fehlt")
		return
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/held-info.json")) if not kauf else \
		{"gehen_m_je_s": modell.get_meta("gehen_m_je_s"), "rennen_m_je_s": modell.get_meta("rennen_m_je_s"), "faust_L": modell.get_meta("faust_L")}
	volk_tempo = float(HeldFigur.gang_volk_modell(String(modell.get_meta("tracht", ""))).get("tempo", 1.0)) if kauf else 1.0
	gang = float(info.get("gehen_m_je_s", gang))
	renn = float(info.get("rennen_m_je_s", 0.0))
	if kauf and modell.has_meta("gang_gehen_m_je_s"):
		waffengang = String(modell.get_meta("gang", "")); gang_w = float(modell.get_meta("gang_gehen_m_je_s")); renn_w = float(modell.get_meta("gang_rennen_m_je_s"))
	# 348.6 CC0-Geruest (348.12): Knochen der Faust und Griff stehen in held-info.json (geruest.py), sonst das alte Skelett
	var fa: Dictionary = info.get("faust_L", {})
	if fa.has("knochen"):
		faust_knochen = String(fa["knochen"])
		faust_griff = fa["griff"] if fa["griff"] is Vector3 else Vector3(fa["griff"][0], fa["griff"][1], fa["griff"][2])
		faust_achse = fa["achse"] if fa["achse"] is Vector3 else Vector3(fa["achse"][0], fa["achse"][1], fa["achse"][2])
	anim = Gebiet.finde(modell, "AnimationPlayer") as AnimationPlayer
	if anim: Gebiet.bewegungen(anim, ["Gehen", "Stehen", "Rennen", "Gehen_Fackel", "Stehen_Fackel", "Rennen_Fackel", "Stehen_2", "Stehen_3", "Stehen_2_Fackel", "Stehen_3_Fackel"])
	# am aufgestellten Stab dreht sich nur der Kopf, keine Gewichtsverlagerung: sein Fuß hüpfte sonst mit (tragen.gd _stab)
	var am_stab := modell.find_children("*", "", true, false).any(func(t): return t is Tragen and t.art == "stab")
	Gebiet.umsehen_an(anim, am_stab)   # K1-144
	if kauf and not am_stab: Gebiet.ruhe_bewegungen_an(anim, [Gebiet.GEWICHT])
	gang_s = float(anim.get_animation(HeldFigur.SCHLEICH_GANG).get_meta("m_je_s", 0.0)) if anim and anim.has_animation(HeldFigur.SCHLEICH_GANG) else 0.0
	if anim: baue_aus(anim)   # 416.4: RennenAus… fuer das Auslaufen
	if anim and kauf:
		HeldFigur.schleich_spuren(anim, Gebiet.finde(modell, "Skeleton3D") as Skeleton3D)
		HeldFigur.schleich_trinken(anim, SCHLEICH_STAND)
	if anim: anim.play("Stehen")
	atem = Gebiet.atem_an(modell, anim, 4532)   # 453.2: eigene Atemschicht (gebiet.gd atem_an)
	baue_fackel()
	if kauf and fackel_teil:   # beim An- und Ablegen (neu_figur) hebt und senkt er den Arm von dort, wo er war
		var war := fackelarm.w if fackelarm else -1.0
		fackelarm = Fackelarm.an(Gebiet.finde(modell, "Skeleton3D") as Skeleton3D, fackel_teil, modell)
		if fackelarm: fackelarm.w = war
	feuerhaende = null
	var hsk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
	if kauf and hsk:   # Samuel 14.12.: die Flasche in der Hand beim Trinken (trinke), wie Borins Becher (leute.gd)
		feuerhaende = Feuerhaende.new()
		feuerhaende.name = "Feuerhaende"
		feuerhaende.koerper = self
		feuerhaende.gefaess = "flasche"
		hsk.add_child(feuerhaende)

# Samuel 14.12. (Chef 19:30: „Unter Kotlin hatten wir eine Trinkbewegung von allen Tränken“; 22:09: Flasche an den Mund, mit dem
# Arm mit): der Held trinkt mit der gekauften Bewegung Drink (Ruhe_Trinken, rechte Hand), die Flasche fest in der Hand
# (feuerhaende.gd trinken_hand); die Waffe der rechten Hand haengt derweil an der linken Hüfte (Tragen aus). Wer losgeht, bricht ab.
# Zahlen in daten/trinken.json
var feuerhaende: Feuerhaende = null
var trinken_bis := -1.0
var trage_weg: Tragen = null   # beim Trinken abgeschaltet (Waffe am Gürtel)

func trinke(id: String) -> float:
	if anim == null or feuerhaende == null or not anim.has_animation("Ruhe_Trinken"): return 0.0
	var tp := Feuerhaende.tz("tempo", 1.0)
	var dauer := Feuerhaende.tz("dauer_s", 3.0) / tp
	halt(); richtung = Vector3.ZERO
	haende_frei()
	feuerhaende.trank_farbe = Color(String(Feuerhaende.trinken_daten().get("farben", {}).get(id, Feuerhaende.trinken_daten().get("glas_farbe", "8a1418"))))
	if feuerhaende.becher: feuerhaende.becher.queue_free(); feuerhaende.becher = null   # neue Farbe
	feuerhaende.zug_t = 0.0
	feuerhaende.guertel = null
	feuerhaende._guertel_von = Transform3D()
	for t in Gebiet.finde(modell, "Skeleton3D").get_children():
		if t is Tragen and t.seite == "r" and t.waffe != null:
			feuerhaende.guertel = t.waffe
			feuerhaende.guertel_art = t.art
			t.active = false
			trage_weg = t
	feuerhaende.pose = "trinken_hand"
	_takt_frei()
	anim.play(_haltung_zu("Ruhe_Trinken"), 0.2, tp)
	trinken_bis = zeit + dauer
	var k := get_node_or_null("/root/Klang")   # Korken und Trank wie Kotlin (Chef 14.12., 20:06), wenn der Korken gezogen wird
	if k: get_tree().create_timer(Feuerhaende.tz("klang_korken_s", 0.45)).timeout.connect(func() -> void: if trinken_bis > 0.0: k.effekt("potion"))
	return dauer

## true, solange er trinkt (die Bewegung bleibt); losgehen bricht ab
func _trinkt(moving: bool) -> bool:
	if trinken_bis < 0.0: return false
	if moving or zeit >= trinken_bis:
		trinken_bis = -1.0
		if feuerhaende: feuerhaende.pose = ""; feuerhaende.guertel = null
		if trage_weg and is_instance_valid(trage_weg): trage_weg.active = true
		trage_weg = null
		ruhe = "Stehen"; ruhe_bis = -1.0
		return false
	_haltung_nach("Ruhe_Trinken")
	return true

## geduckt beginnt es nicht im Takt des Gangs oder des Anhaltens davor (wie sammle)
func _takt_frei() -> void:
	if not schleicht or gang_s <= 0.01: return
	if anim.has_meta("halt"): anim.remove_meta("halt")
	anim.speed_scale = 1.0

# Chef 28.12., 21:08 („Ja, Essbewegung bauen lassen“): er isst gebratenes Fleisch wie er trinkt (Fleisch in der Rechten, feuerhaende.gd
# „essen“, Zahlen ruhe.json essen_*): in der Welt im Stehen, am Lagerfeuer in der Hocke (hocke_zum_essen). Wer losgeht, bricht ab
var essen_bis := -1.0

## Sekunden, die er isst; [hockt]: er sitzt schon am Feuer, dort endet es mit steh_auf
func iss(hockt := false) -> float:
	if anim == null or feuerhaende == null: return 0.0
	var dauer := float(Leute.ruhe_daten()["arme"]["essen_dauer_s"])
	if not hockt:
		haende_frei()
		halt(); richtung = Vector3.ZERO
		_lege_ab(false)
		_takt_frei()
		anim.play(_haltung_zu("Stehen"), 0.2, 1.0)
		dauer += Feuerhaende.tz("guertel_s", 0.35)
		essen_bis = zeit + dauer
	feuerhaende.beginne_essen()
	return dauer

## hinhocken ohne Stock, das Fleisch kommt erst mit iss(true); Sekunden, bis er hockt
func hocke_zum_essen(ort: Vector3) -> float:
	_isst(true)
	var s := hocke(ort, ort)
	if feuerhaende: feuerhaende.pose = ""
	return s

## true, solange er in der Welt isst; losgehen bricht ab
func _isst(moving: bool) -> bool:
	if essen_bis < 0.0: return false
	var ende := moving or zeit >= essen_bis
	var greif := Feuerhaende.tz("guertel_s", 0.35)   # erst senkt er den Arm, dann kommt die Waffe von der Huefte in die Hand
	if ende or zeit >= essen_bis - greif - float(Leute.ruhe_daten()["arme"]["blende_s"]): feuerhaende.pose = ""
	if ende or zeit >= essen_bis - greif: feuerhaende.ablegen = false
	if not ende:
		_haltung_nach("Stehen")
		return true
	essen_bis = -1.0
	nimm_auf()
	ruhe = "Stehen"; ruhe_bis = -1.0
	return false

# Mainz 23.12. (Chef: Sammeln „ist ein aktiver Ack … Nicht einfach doch rüberrödeln“): der Held sammelt mit einer Bewegung
# (daten/sammeln.json je Art, spiel.gd sammle); gibt die Dauer, 0 ohne die Bewegung. Wer losgeht, bricht ab (wie trinke)
var sammeln_bis := -1.0

## Trinken, Essen und das Anzünden enden, bevor die Hände etwas Neues tun: Waffe zurück, nichts bleibt in der Hand hängen
func haende_frei() -> void:
	_trinkt(true); _isst(true)
	if zuendet(): _sammelt(true)

var sammeln_von := 0.0   # so weit in der Bewegung beginnt er (geduckt: dort, wo er schon so tief ist)
## [hand_s]: wann die Hand am Ding ist, so lange läuft sie mindestens
func sammle(bewegung: String, blende: float, hand_s := 0.0) -> float:
	sammeln_von = 0.0
	if anim == null or not anim.has_animation(bewegung): return 0.0
	haende_frei()
	halt(); richtung = Vector3.ZERO
	var bis: float = anim.get_animation(bewegung).length
	if schleicht and gang_s > 0.01:
		var g := _geduckt_teil(bewegung)
		if g.x >= 0.0:     # kommt sie nie so tief (Anzünden der Wandfackel), steht er auf und spielt sie ganz
			sammeln_von = minf(g.x, hand_s)
			bis = maxf(g.y, minf(hand_s + blende, bis))
		if anim.has_meta("halt"): anim.remove_meta("halt")   # sonst kröche der geduckte Stand danach im Takt des Anhaltens
	anim.play(bewegung, blende)
	if sammeln_von > 0.0: anim.seek(sammeln_von, true)
	anim.speed_scale = 1.0   # nach dem Gehen zum Kraut stand noch dessen Takt (0,12): die Bewegung kroch und brach vor der Hand ab
	sammeln_bis = zeit + bis - sammeln_von
	return bis - sammeln_von

## Chef 28.12., 18:43 (Pflücken unterbricht das Schleichen nicht): der Teil einer stehend beginnenden Bewegung (von, bis in s), in dem das
## Becken nicht höher ist als im geduckten Stand; davor und danach richtete er sich auf. (-1, -1), wenn es nie so tief kommt
func _geduckt_teil(n: String) -> Vector2:
	var an := anim.get_animation(n)
	var ganz := Vector2(0.0, an.length)
	var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
	var becken := sk.find_bone("pelvis") if sk else -1
	if becken < 0 or not anim.has_animation(SCHLEICH_STAND[0]): return ganz
	var raum := HeldFigur.im_raum(self, sk)
	var stand := anim.get_animation(SCHLEICH_STAND[0])
	var hoch := HeldFigur.knochen_lage(stand, HeldFigur._spuren(stand), sk, raum, becken, 0.0).origin.y
	var sp := HeldFigur._spuren(an)
	var r := Vector2(-1.0, -1.0)
	var bild := 1.0 / float(Engine.physics_ticks_per_second)
	for i in int(an.length / bild) + 1:
		if HeldFigur.knochen_lage(an, sp, sk, raum, becken, i * bild).origin.y > hoch: continue
		if r.x < 0.0: r.x = i * bild
		r.y = i * bild
	return r

## kann er so, wie er gerade steht, mit der Bewegung [n] sammeln? Geduckt nur mit einer, die so tief kommt: beim Pfluecken bückt er sich im
## Stehen (Becken nie unter 0,72 m, geduckt 0,49 m), dafür richtete er sich auf (Bauserver 28.12.); er nimmt dann das Aufheben im Knien
func kann_sammeln(n: String) -> bool:
	return hat_bewegung(n) and (not schleicht or gang_s <= 0.01 or _geduckt_teil(n).x >= 0.0)

var zuend_ort := Vector3.INF   # Welt: Kopf der Wandfackel, die er gerade anzündet
var zuend_bis := -1.0          # sammeln_bis dieses Anzündens
var tritt_s := 0.0             # so lange tritt er vorher näher heran und danach zurück
var _tritt := {}               # der Schritt: von (Stand), los (hier beginnt er), weg (Welt, samt Höhe des Bodens), ab, gang; dann: Hand hin; um: zurück ab

## true, solange er eine Wandfackel anzündet (Schritt heran, Hand hin, Schritt zurück)
func zuendet() -> bool: return sammeln_bis >= 0.0 and sammeln_bis == zuend_bis

## die linke Hand an den Kopf [ort] (Welt) der Wandfackel, der Körper gerade davor; trägt er selbst eine Fackel, zündet er mit ihr: die
## Flamme trifft den Kopf (fackelarm.gd), dafür tritt er so weit heran, wie der Arm nach [hand_s] noch nicht reicht, und danach zurück.
## [boden]: wie fackelarm.gd fehlt. Sekunden bis zum Ende
func zuende(ort: Vector3, bewegung: String, ueberblendung: float, hand_s: float, boden: Callable) -> float:
	tritt_s = 0.0
	if ort.is_finite() and fackelarm and flamme and flamme.visible and hat_bewegung(bewegung) and hat_bewegung("Gehen"):
		haende_frei()
		# steht er noch beim Schritt zu einer anderen Fackel, geht es von da los, gerechnet wird aber vom alten Stand aus: dorthin tritt er zurück
		var los := position
		if not _tritt.is_empty(): position = _tritt["von"]
		_tritt = {}
		zuend_ort = ort
		fackelarm.lampe_haelt(ort)
		var hin := ort - global_position
		var weit := Vector2(hin.x, hin.z).length()
		var f := fackelarm.fehlt(knochen_bei(bewegung, hand_s, "upperarm_l"), weit, hin.y, boden)
		fackelarm.zehen = f.z
		if f.x >= Fackelarm.z("schritt_ab_m") or not los.is_equal_approx(position):
			var mit := waffengang != "" and hat_bewegung("Gehen_" + waffengang) and gang_w > 0.01
			var weg := Vector3(hin.x, 0, hin.z) / weit * f.x + Vector3.UP * f.y
			tritt_s = maxf(maxf(f.x, los.distance_to(position + weg)) / maxf(0.01, gang_w if mit else gang), Fackelarm.z("schritt_s"))
			halt(); richtung = Vector3.ZERO
			var dauer := tritt_s + maxf(anim.get_animation(bewegung).length, hand_s + ueberblendung + tritt_s)
			_tritt = {"von": position, "los": los, "weg": weg, "ab": zeit, "gang": "Gehen_" + waffengang if mit else "Gehen",
				"dann": _zuende_hand.bind(ort, bewegung, ueberblendung), "um": zeit + dauer - tritt_s}
			anim.play(_tritt["gang"], minf(ueberblendung, tritt_s * 0.5))
			anim.speed_scale = 1.0
			sammeln_bis = zeit + dauer
			zuend_bis = sammeln_bis
			create_tween().tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, atan2(hin.x, hin.z)), tritt_s)
			position = los
			return dauer
	return _zuende_hand(ort, bewegung, ueberblendung)

func _tritt_bild() -> void:
	var k := clampf((zeit - float(_tritt["ab"])) / tritt_s, 0.0, 1.0)
	var von: Vector3 = _tritt["los"]
	if zeit >= float(_tritt["um"]):
		von = _tritt["von"]
		if _tritt["gang"] != "":
			anim.play(_tritt["gang"], minf(0.2, tritt_s * 0.5), -1.0, true)
			_tritt["gang"] = ""
		k = clampf((float(_tritt["um"]) + tritt_s - zeit) / tritt_s, 0.0, 1.0)
	position = von.lerp((_tritt["von"] as Vector3) + (_tritt["weg"] as Vector3), k)
	if k >= 1.0 and _tritt.has("dann"):
		var bis := sammeln_bis
		var dann: Callable = _tritt["dann"]
		_tritt.erase("dann")
		sammeln_bis = -1.0
		dann.call()
		sammeln_bis = bis; zuend_bis = bis   # spiel.gd zuende_an erkennt daran, ob es noch dasselbe Anzünden ist

## der Schritt ist zu Ende oder abgebrochen: wieder auf die Höhe der Kachel
func _tritt_ab() -> void:
	if _tritt.is_empty(): return
	var tief: float = (_tritt["von"] as Vector3).y
	_tritt = {}
	if not is_equal_approx(position.y, tief): create_tween().tween_property(self, "position:y", tief, 0.15)

func _zuende_hand(ort: Vector3, bewegung: String, ueberblendung: float) -> float:
	var dauer := sammle(bewegung, ueberblendung)
	if dauer <= 0.0 or not ort.is_finite(): return dauer
	zuend_bis = sammeln_bis
	zuend_ort = ort
	var hin := ort - global_position
	create_tween().tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, atan2(hin.x, hin.z)), ueberblendung)
	if feuerhaende:
		var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
		if traegt_fackel and fackel_teil: fackel_teil.richte()   # gemessen an der Hand der Bewegung, nicht am erhobenen Arm
		var lang := flamme.global_position.y - (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_l"))).origin.y if traegt_fackel and flamme else 0.0
		feuerhaende.feuer = Vector3.INF if fackelarm and flamme and flamme.visible else ort - Vector3.UP * lang   # INF: fackelarm.gd führt die Flamme
		feuerhaende.pose = "zuenden"
	return dauer

func hand_zurueck() -> void:
	if feuerhaende and feuerhaende.pose == "zuenden": feuerhaende.pose = ""

func hat_bewegung(n: String) -> bool: return anim != null and anim.has_animation(n)

## Mainz 23.12. (Bello 21:50: die Hand soll am Kraut sein): Greifmitte der rechten Hand (Ansatz von Zeige-, Mittel- und kleinem Finger)
## im Moment s der Bewegung n, im Raum des Helden (aus den Spuren, ohne Haltung des Volkes); INF ohne Skelett oder Bewegung
const GREIF := ["index_01_r", "middle_01_r", "pinky_01_r"]
func hand_bei(n: String, s: float) -> Vector3:
	return _mitte_bei(n, s, GREIF)

## ein Gelenk [bn] ebenso
func knochen_bei(n: String, s: float, bn: String) -> Vector3: return _mitte_bei(n, s, [bn])

func _mitte_bei(n: String, s: float, namen: Array) -> Vector3:
	var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D if modell else null
	if sk == null or not hat_bewegung(n): return Vector3.INF
	var an := anim.get_animation(n)
	var sp := HeldFigur._spuren(an)
	var raum := HeldFigur.im_raum(self, sk)
	var summe := Vector3.ZERO
	var zahl := 0
	for bn: String in namen:
		var b := sk.find_bone(bn)
		if b < 0: continue
		summe += HeldFigur.knochen_lage(an, sp, sk, raum, b, minf(s, an.length)).origin
		zahl += 1
	return summe / zahl if zahl > 0 else Vector3.INF

## true, solange er sammelt (die Bewegung bleibt); losgehen bricht ab
func sammelt() -> bool: return sammeln_bis >= 0.0

func _sammelt(moving: bool) -> bool:
	if sammeln_bis < 0.0: return false
	if not moving and not _tritt.is_empty(): _tritt_bild()
	if moving or zeit >= sammeln_bis:
		sammeln_bis = -1.0
		hand_zurueck()
		if schleicht: anim.play(anim.current_animation, -1.0, 0.0)   # sie liefe in der Überblendung weiter und richtete ihn auf
		nimm_auf()   # nach dem Hocken: Waffe und Bogen wieder in der Hand
		ruhe = "Stehen"; ruhe_bis = -1.0
		return false
	return true

# 966 (Chef 28.12., 18:46): der Held hockt am Feuer und hält einen Stock in die Glut, solange er brät; Bewegungen und Arme wie Garrick
# (ruhe.json „folgen“ Hocken und Schueren, feuerhaende.gd stochern)
## hinhocken, zum Feuer [ort] (Welt) hin, das Fleisch am Stock nach [brat_ort] (Welt); Sekunden, bis er hockt (0 ohne die Bewegung)
func hocke(ort: Vector3, brat_ort: Vector3) -> float:
	var f: Dictionary = Leute.ruhe_daten().get("folgen", {}).get("Hocken", {})
	var rein := String(f.get("rein", ""))
	if anim == null or not anim.has_animation(rein) or not anim.has_animation("Hocken"): return 0.0
	haende_frei()
	halt(); richtung = Vector3.ZERO
	anim.speed_scale = 1.0
	anim.play(rein, float(f.get("blende", 0.5)), Leute.ruhe_tempo(rein))
	anim.queue("Hocken")
	sammeln_bis = INF
	if feuerhaende:
		feuerhaende.feuer = ort
		feuerhaende.brat_ort = brat_ort
		feuerhaende.fleisch_roh()
		feuerhaende.pose = "braten"
		_lege_ab()
		feuerhaende.aufrichten_grad = float(f.get("aufrichten_grad", 0.0))
	return Leute.ruhe_laenge(anim, rein)

## K1-051: im Stehen ueber den Kessel gebeugt mit dem Stock ruehren, [topf] Mitte im Kessel (Welt); aus der Hocke reicht der Arm nicht
## hoch genug, der Stock laege auf dem Rand. Sekunden, bis er ruehrt (0 ohne die Bewegung)
func ruehre(topf: Vector3) -> float:
	if anim == null or feuerhaende == null or not anim.has_animation("Stehen"): return 0.0
	haende_frei()
	halt(); richtung = Vector3.ZERO
	anim.speed_scale = 1.0
	anim.play("Stehen", 0.2)
	sammeln_bis = INF
	feuerhaende.brat_ort = topf
	feuerhaende.pose = "ruehren"
	feuerhaende.aufrichten_grad = -float(Leute.ruhe_daten()["arme"]["ruehren_beugen_grad"])
	_lege_ab()
	feuerhaende.ablage_flach = false
	return Feuerhaende.tz("guertel_s", 0.35) + float(Leute.ruhe_daten()["arme"]["blende_s"])

## K1-075: am Amboss, den Hammer erhoben, [bahn] Mitte der Ambossbahn (Welt); Sekunden, bis er bereit steht (0 ohne die Bewegung).
## Geschlagen wird mit feuerhaende.hiebe(), zurueck wie vom Kessel (ruehre_aus)
func schmiede(bahn: Vector3) -> float:
	var dauer := ruehre(bahn)
	if feuerhaende and feuerhaende.pose == "ruehren":
		feuerhaende.pose = "schmieden"
		feuerhaende.aufrichten_grad = 0.0   # wie weit er sich beugt, sagt feuerhaende.amboss_platz
	return dauer

## Sekunden, bis er wieder aufrecht steht und die Waffen in der Hand sind (dann nimm_auf)
func ruehre_aus() -> float:
	if sammeln_bis != INF: return 0.0
	feuerhaende.pose = ""
	feuerhaende.ablegen = false
	feuerhaende.aufrichten_grad = 0.0
	var dauer := maxf(Feuerhaende.tz("guertel_s", 0.35), float(Leute.ruhe_daten()["arme"]["blende_s"]))
	sammeln_bis = zeit + dauer
	return dauer

## die Haende frei: Waffe der Rechten an die Huefte (die Armbrust neben ihn auf den Boden), Bogen auf den Ruecken (feuerhaende.gd abgelegt); der Schild haengt schon dort
## [hockt] false (Essen im Stehen): nur die Rechte, der Bogen bleibt in der Linken
func _lege_ab(hockt := true) -> void:
	var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
	nimm_auf()
	feuerhaende.ablage_flach = hockt
	for t in sk.get_children():
		if not (t is Tragen) or t.waffe == null or not t.active or (t.seite == "l" and not hockt): continue
		var anker: Node3D = null
		if t.seite == "l":
			var id := HeldFigur._modell((wahl.get("ausruestung", {}) as Dictionary).get("MAIN_HAND"))
			HeldFigur.ruecken_tragen(modell, sk, [id])
			var ba := sk.get_node_or_null("RueckenBogen")
			if ba == null or ba.get_child_count() == 0: continue
			anker = ba.get_child(0) as Node3D
			anker.visible = false   # nur der Platz; der Bogen selbst kommt aus der Hand dorthin
		t.active = false
		feuerhaende.abgelegt.append({"ding": t.waffe, "von": t.waffe.global_transform, "anker": anker, "tragen": t, "boden": _boden_seite(t.waffe) if t.art == "armbrust" else 0.0})
	feuerhaende.ablegen = true

## K1-045: wo die Armbrust am Boden Platz hat: rechts von ihm (1), sonst links (-1), nicht in Wand, Feuer oder Leuten
func _boden_seite(waffe: Node3D) -> float:
	var k: Array = Halt.feld()[String(Tragen.armbrust_regel()["boden"]["masse"])]["kasten"]
	var best := 1.0
	var meist := -1
	for seite: float in [1.0, -1.0]:
		var ort := feuerhaende.am_boden(waffe, seite)
		ort.basis = ort.basis.scaled(waffe.global_basis.get_scale())
		var n := 0
		for x: float in [k[0], 0.0, k[3]]:
			for y: float in [k[1], 0.0, k[4]]:
				if frei((get_parent() as Node3D).to_local(ort * Vector3(x, y, 0.0))): n += 1
		if n > meist:
			meist = n
			best = seite
	return best

## steht er wieder: Waffe und Bogen zurueck in der Hand
func nimm_auf() -> void:
	if feuerhaende == null: return
	for a in feuerhaende.abgelegt:
		(a["tragen"] as Tragen).active = true
		if a["anker"]: (a["anker"] as Node3D).get_parent().free()
	feuerhaende.abgelegt.clear()
	feuerhaende.ablegen = false
	feuerhaende._ab_w = 0.0

## wieder aufstehen; Sekunden, bis er steht (dann nimm_auf)
func steh_auf() -> float:
	if feuerhaende:
		feuerhaende.pose = ""
		feuerhaende.ablegen = false
		feuerhaende.aufrichten_grad = 0.0
	if sammeln_bis != INF: return 0.0
	var f: Dictionary = Leute.ruhe_daten()["folgen"]["Hocken"]
	var raus := String(f.get("raus", ""))
	sammeln_bis = zeit
	if not anim.has_animation(raus): return 0.0
	anim.clear_queue()
	anim.play(raus, float(f.get("blende", 0.5)), Leute.ruhe_tempo(raus))
	var dauer := Leute.ruhe_laenge(anim, raus)
	sammeln_bis = zeit + dauer
	return dauer

# 28.12. (neuer Spieler kam vom Startplatz der Schenke per Tippen nicht an Borin vorbei): wo der Held auf Kachel t geht und steht. Sonst die
# Mitte; auf der Kachel eines Sitzenden (leute.json „sitzt“, er weicht nicht) um weg_cm hinter seinen Rücken gerückt
func stehplatz(t: Vector2i) -> Vector3:
	var p := karte.kachel_pos(t)
	for n: Dictionary in karte.daten.get("leute", []):
		if int(n["x"]) != t.x or int(n["y"]) != t.y: continue
		var st: Dictionary = HeldFigur.person_daten(String(n["id"])).get("sitzt", {})
		var b := float({"UP": PI, "DOWN": 0.0, "LEFT": -PI / 2, "RIGHT": PI / 2}.get(String(n.get("blick", "DOWN")), 0.0))
		p -= Vector3(sin(b), 0, cos(b)) * float(st.get("weg_cm", 0)) / 100.0
	return p

func setze(t: Vector2i, blick := "DOWN") -> void:
	_tritt = {}   # sonst zöge ihn der Schritt zur Wandfackel an den alten Ort zurück
	position = stehplatz(t)
	rotation.y = {"UP": PI, "DOWN": 0.0, "LEFT": -PI / 2, "RIGHT": PI / 2}.get(blick, 0.0)
	weg.clear()
	kachel = t; auf = t
	steht_auf.emit(t)

# 390 (Rast: Wiederkehrort wie Place.facing): die naechste der vier Richtungen von setze
func blick() -> String:
	var w := wrapf(rotation.y, -PI, PI)
	if absf(w) <= PI / 4: return "DOWN"
	if absf(w) >= 3 * PI / 4: return "UP"
	return "RIGHT" if w > 0 else "LEFT"

func geh_zu(ziel: Vector3) -> bool:
	var b := karte.pos_kachel(ziel)
	var von := karte.pos_kachel(position)
	if not karte.begehbar(von): von = kachel   # Paula 10.12.: an der Ecke eines Laternenfusses zaehlt die Kachel davor
	var ids := karte.weg_eck(von, b)
	# 28.12.: um den herum, der nicht zur Seite tritt (Jorin auf seiner Runde); an einem Sitzenden führt der Weg vorbei (stehplatz)
	for l: Node in leute:
		if is_instance_valid(l) and l is Leute and l.da and not l.drinnen and not l.weicht() and l.sitzt.is_empty() and l.kachel in ids:
			var herum := karte.weg_eck_ohne(von, b, l.kachel)
			if not herum.is_empty(): ids = herum
	weg.clear()
	if ids.is_empty(): return false   # 399.1: kein Weg (WorldScreen route == null)
	for k in range(1, ids.size()): weg.append(stehplatz(ids[k]))
	if weg.is_empty(): weg.append(stehplatz(b))
	return true

# 390: stehen bleiben (vor einer angetippten Person)
func halt() -> void: weg.clear()

func sperrer(p: Vector3) -> Leute:
	for l in leute:
		if is_instance_valid(l) and l.sperrt(p): return l
	return null

# der Teil des Schritts quer zu [wer] (wie Karte.um_fuss an Dingen), sonst ZERO; nur wer fast gerade auf ihn zu geht, bleibt stehen
const SITZ_GLEIT := 0.35                 # Anteil quer ab hier (etwa 20 Grad neben seiner Mitte): in der engen Gasse zählt schon ein kleiner Winkel
func um_sitzenden(wer: Leute, p: Vector3, step: Vector3) -> Vector3:
	var ab := Vector3(p.x - wer.position.x, 0.0, p.z - wer.position.z)
	var n := ab.normalized()
	var quer := step - n * minf(0.0, step.dot(n))
	if quer.length() <= step.length() * SITZ_GLEIT: return Vector3.ZERO
	return quer + n * maxf(0.0, wer.leib - ab.length())   # auf den Rand seines Leibs, sonst hing er genau daran fest

func frei(p: Vector3) -> bool:
	if not karte.frei_mitte(p): return false   # Paula 10.12.: an einer Laterne sperrt nur ihr Fuss (Karte.fuss)
	for l in leute:
		if is_instance_valid(l) and l.sperrt(p): return false
	return true

## kommt er geradeaus bis [ziel]? Mit demselben Abstand zu Unbegehbarem, mit dem _process ihn gehen lässt
func kommt_hin(ziel: Vector3) -> bool:
	var zu := Vector3(ziel.x - position.x, 0.0, ziel.z - position.z)
	var n := maxi(1, ceili(zu.length() / 0.04))
	for i in range(1, n + 1):
		var p := position + zu * i / n
		if not frei(p) or not frei(p + zu.normalized() * RAND): return false
	return true

# Tempo und Ueberblendung fuer Held, Leute, Tiere und den Film der Tragprobe (tragprobe.gd, 417). 416.4 (Chef 01.11., 13:1x: „von
# Stehen zu Gehen oder Laufen muss weich sein. Egal, wer sich bewegt“): aus dem Stand mit ANLAUF des Gehtempos los (bisher sofort
# voll), dann mit BESCHL schneller oder langsamer; am Ende des Wegs bremst bremse() auf ANLAUF herunter (bisher voller Schritt bis
# zum Halt); ohne Weg (Steuerkreuz losgelassen) haelt er sofort
const ANLAUF := 0.35                   # Anteil des Gehtempos im ersten Bild aus dem Stand und beim letzten Schritt
const BREMS := 3.5                     # m/s²: vor dem Ziel langsamer werden (aus dem Rennen etwa 2,5 m vorher)
# 416.4 (Chef 01.11., 20:3x: „anlaufen, das passt … der Übergang wieder von laufen zu gehen … völlig abrupt … Von Sprint langsam über
# langsamer über in den Gang gehen“; Stehenbleiben aus dem Sprint geht): langsamer werden, ohne anzuhalten, mit ABBREMS statt BESCHL
# (Rennen 4,3 -> Gehen 2,1 m/s in gut 1 s statt 0,4 s; schneller werden bleibt BESCHL); vor dem Halt weiter bremse() wie bisher
const ABBREMS := 2.0
static func tempo_schritt(jetzt: float, soll: float, geh_t: float, dt: float, ab := BESCHL) -> float:
	if soll <= 0.0: return 0.0
	return minf(soll, geh_t) * ANLAUF if jetzt <= 0.0 else move_toward(jetzt, soll, (BESCHL if soll >= jetzt else ab) * dt)

static func bremse(tempo: float, rest: float, geh_t: float) -> float:   # rest: m bis zum Halt
	return minf(tempo, maxf(geh_t * ANLAUF, sqrt(2.0 * BREMS * maxf(0.0, rest))))

# Runde 5 (Helfer Runde 3: „Haltung springt beim Anlaufen in 0,1 s“): Gehen <-> Rennen 0,6 s (Rumpf neigt sich weich; 0,45: in 1/15 s
# 9 Grad), aus dem Stehen 0,5 s (397: Ruhe in Ruhe weich); 416.4: aus Gehen oder Rennen in den Stand 0,45 s statt 0,25 s
static func ueberblendung(cur: String, moving: bool) -> float:
	var schritt := cur.begins_with("Gehen") or cur.begins_with("Rennen")
	if schritt: return 0.6 if moving else 0.45
	return 0.5 if cur.begins_with("Stehen") else 0.25

# 416.4 (Pruefer 15:1x: „Rennen → Gehen springt in einem Bild in die aufrechte Haltung“; Messung rennen_wechsel_4164, Lauf 41316403849):
# Godot zaehlt die Ueberblendung in Zeit der Bewegung, also mal speed_scale. Gleich nach dem Wechsel ins Gehen ist das Tempo noch
# 2,9 m/s, das Gehen (1,0 m/s) laeuft 2,9-fach, die 0,6 s waren 0,2 s (Neigung 25 -> 15 Grad in 4 Bildern); ins Rennen (0,57-fach)
# gut 1 s, das blieb (Chef: „Rennen und Übergang passen“). Dazu der selbe Schritt nach den Tritten (heldfigur.gd Meta „tritt“: Zeit,
# zu der der rechte und der linke Ballen aufsetzt) statt nach dem Anteil der Zeit: Rennen A laeuft in der Luft doppelt so schnell, der
# Anteil traf das Gehen im falschen Schritt (Wade 69 Grad in einem Bild). sp: speed_scale der neuen Bewegung
# sanft (held.gd, rennen_film_4164; Pruefer Film 03:55, Messung Lauf 41381478168: Fuesse gleiten beim Anlaufen 1 m, beim Halt 0,35 m,
# in beiden Fassungen): aus dem Stehen in den Schritt (gut 0,6 s) traegt das Gehen mit kleinem Anteil die Fuesse nur zum Teil mit, der
# Koerper laeuft schon, die Sohlen schleiften; jetzt gleitet das Tempo ohne Gleiten dabei von ANLAUF_V des Gehens herauf (takt): erst
# kleine schnelle Schritte, der Standfuss steht. In den Stand lief das Gehen 0,45 s in vollem Takt weiter, obwohl er stand: jetzt mit HALT_TAKT (stand_takt)
const ANLAUF_V := 0.15
const ANLAUF_BLENDE := 0.8             # in Zeit der Bewegung: aus dem Stand wie bisher 0,6–0,7 s (Chef 20:3x: „anlaufen, das passt“)
const HALT_TAKT := 0.12
static func wechsel(ap: AnimationPlayer, want: String, moving: bool, sp: float, sanft := false) -> void:
	var cur := ap.current_animation
	var schritt := moving and (cur.begins_with("Gehen") or cur.begins_with("Rennen"))
	var bl := ueberblendung(cur, moving)
	var ph := 0.0
	if schritt:
		ph = schritt_phase(ap.get_animation(cur), ap.current_animation_position)
		# 417 (Lauf 41372776505 FILMNACH: Gehen nach dem Rennen Standfuss +0,9 bis +1,5 m/s, Pruefer Film 02:2x „Auslaufen Fuesse gleiten
		# deutlich“): seit dem Umtakten (TAKT_*) beginnt die Ueberblendung mit dem speed_scale der alten Bewegung (takt: v gleitet von der
		# alten), nicht mit sp = Tempo / v der neuen; Rennen -> Gehen war sp 2, die 0,6 s wurden 1,2 s Bewegungszeit, real etwa 1,6 s halb
		# Rennen, halb Gehen. Jetzt mit dem speed_scale, der gerade laeuft (ohne takt wie vorher sp)
		var sp0 := ap.speed_scale if ap.has_meta("v") else sp
		if ap.has_meta("v"): ap.set_meta("blende", [0.0, bl, float(ap.get_meta("v"))])   # takt: Tempo gleitend
		bl *= maxf(1.0, sp0)
	elif sanft and moving and cur.begins_with("Stehen"):
		bl = ANLAUF_BLENDE
		ap.set_meta("blende", [0.0, bl, -ANLAUF_V, true])   # Tempo ohne Gleiten von ANLAUF_V mal dem des Gehens herauf
	elif sanft and not moving and (cur.begins_with("Gehen") or cur.begins_with("Rennen")):
		if ap.has_meta("blende"): ap.remove_meta("blende")
		ap.set_meta("halt", [0.0, bl])
		bl *= HALT_TAKT
	ap.play(want, bl)
	if schritt: ap.seek(schritt_zeit(ap.get_animation(want), ph))

# speed_scale im Stand: nach dem Halt (wechsel sanft) so lange HALT_TAKT, bis die Ueberblendung in den Stand vorbei ist
static func stand_takt(ap: AnimationPlayer, dt: float) -> float:
	if not ap.has_meta("halt"): return 1.0
	var h: Array = ap.get_meta("halt")
	h[0] = float(h[0]) + dt
	if float(h[0]) >= float(h[1]):
		ap.remove_meta("halt")
		return 1.0
	return HALT_TAKT

# speed_scale fuer Tempo und Tempo ohne Gleiten v der laufenden Bewegung; waehrend der Ueberblendung Gehen <-> Rennen gleitet v von
# der alten zur neuen (Nachmessung 416.4: ein speed_scale fuer beide, sonst laeuft die alte im Tempo der neuen)
# (auslaufen: Zeit der Ueberblendung in Zeit der Bewegung wie Godot, b[3] wahr)
static func takt(ap: AnimationPlayer, tempo: float, v: float, dt: float) -> float:
	ap.set_meta("v", v)
	if ap.has_meta("blende"):
		var b: Array = ap.get_meta("blende")
		var echt := b.size() < 4 or not bool(b[3])
		if echt: b[0] = float(b[0]) + dt
		var w := clampf(float(b[0]) / maxf(0.01, float(b[1])), 0.0, 1.0)
		if w >= 1.0: ap.remove_meta("blende")
		else: v = lerpf(float(b[2]) if float(b[2]) >= 0.0 else -float(b[2]) * v, v, w)
		if not echt: b[0] = float(b[0]) + dt * tempo / maxf(0.01, v)
	return tempo / maxf(0.01, v)

# 416.4 Auslaufen (Chef 20:3x: „Von Sprint langsam über langsamer über in den Gang“): beim Langsamerwerden aus dem Rennen blendet die
# Haltung ueber die ganze Bremszeit (ABBREMS) ins Gehen, Schritt kuerzer und langsamer zugleich, Fuesse im Tempo des Bodens (takt). Damit
# beide Bewegungen der Ueberblendung im selben Schritt bleiben, laeuft das Rennen dabei als „RennenAus…“, umgetaktet auf die Laenge des
# Gehens (ein speed_scale fuer beide; bei verschiedener Laenge liefen sie in 1 s um einen halben Schritt auseinander)
static func aus_name(n: String) -> String:
	return "RennenAus" + n.substr(6) if n.begins_with("Rennen") and not n.begins_with("RennenAus") else ""

static func baue_aus(ap: AnimationPlayer) -> void:
	for n in ap.get_animation_list():
		var aus := aus_name(n)
		var g := "Gehen" + String(n).substr(6)
		if aus == "" or ap.has_animation(aus) or not ap.has_animation(g): continue
		var r := ap.get_animation(n)
		var lg := ap.get_animation(g).length
		if r.length < 0.05 or lg < 0.05: continue
		var a := r.duplicate(true) as Animation
		if r.has_meta("tritt"): a.set_meta("tritt", r.get_meta("tritt"))
		HeldFigur.umtakten(a, lg / r.length)
		a.set_meta("aus_k", lg / r.length)
		ap.get_animation_library(ap.find_animation_library(r)).add_animation(aus, a)

# ob er rennt (Tempo ueber 1,45 Gehtempo): wird er langsamer (faellt), geht es aus dem Gehen nie zurueck ins Rennen, auch nicht, wenn vor
# dem Ziel bremse() uebernimmt; ohne Halt (abbremsen) blendet das Rennen ueber die ganze Bremszeit ins Gehen (auslaufen). Fuer held.gd
# und die Filme (rennen_film_4164, rennen_auslauf_4164); v_r, v_g Tempo ohne Gleiten der laufenden Bewegung und ihres Gehens
static func rennt_jetzt(ap: AnimationPlayer, kann: bool, tempo: float, soll: float, geh_t: float, faellt: bool, abbremsen: bool,
		v_r: float, v_g: float) -> bool:
	var rennt := kann and tempo > geh_t * 1.45
	if kann and faellt:
		var cur := ap.current_animation
		if not cur.begins_with("Rennen") or cur.begins_with("RennenAus"): return false
		if rennt and abbremsen and auslaufen(ap, "Gehen" + cur.substr(6), tempo, soll, v_r, v_g): return false
	return rennt

# aus dem Rennen (laufende Bewegung) ins Gehen want: tempo jetzt, soll Ziel, v_r und v_g Tempo ohne Gleiten bei speed_scale 1; falsch,
# wenn es kein RennenAus gibt (dann wie bisher wechsel)
static func auslaufen(ap: AnimationPlayer, want: String, tempo: float, soll: float, v_r: float, v_g: float) -> bool:
	var cur := ap.current_animation
	var aus := aus_name(cur)
	if aus == "" or not ap.has_animation(aus) or not ap.has_animation(want): return false
	var v_a := v_r / float(ap.get_animation(aus).get_meta("aus_k", 1.0))
	var ph := schritt_phase(ap.get_animation(cur), ap.current_animation_position)
	ap.play(aus, 0.0)
	ap.seek(schritt_zeit(ap.get_animation(aus), ph), true)
	var bl := maxf(0.3, (tempo - soll) / ABBREMS) * 0.5 * (tempo / maxf(0.01, v_a) + soll / maxf(0.01, v_g))
	ap.play(want, bl)
	ap.seek(schritt_zeit(ap.get_animation(want), ph))
	ap.set_meta("blende", [0.0, bl, v_a, true])
	return true

# Schrittphase 0 bis 1: 0 rechter Ballen setzt auf, 0,5 linker; ohne Meta „tritt“ der Anteil der Zeit
static func schritt_phase(a: Animation, t: float) -> float:
	var L := maxf(0.001, a.length)
	if not a.has_meta("tritt"): return fposmod(t, L) / L
	var tr: Vector2 = a.get_meta("tritt")
	var d := fposmod(tr.y - tr.x, L)
	if d < 0.01 or d > L - 0.01: return fposmod(t, L) / L
	var u := fposmod(t - tr.x, L)
	return 0.5 * u / d if u < d else 0.5 + 0.5 * (u - d) / (L - d)

static func schritt_zeit(a: Animation, ph: float) -> float:
	var L := maxf(0.001, a.length)
	if not a.has_meta("tritt"): return fposmod(ph, 1.0) * L
	var tr: Vector2 = a.get_meta("tritt")
	var d := fposmod(tr.y - tr.x, L)
	if d < 0.01 or d > L - 0.01: return fposmod(ph, 1.0) * L
	ph = fposmod(ph, 1.0)
	var u := ph * 2.0 * d if ph < 0.5 else d + (ph - 0.5) * 2.0 * (L - d)
	return fposmod(tr.x + u, L)

func _process(dt: float) -> void:
	zeit += dt
	var dir := Vector3.ZERO
	if richtung.length() > 0.15:
		dir = richtung
		weg.clear()
	else:
		# 416.4 (Pruefer Film 4611: „Rennen zum angetippten Ziel stockt je Kachel“; nachgerechnet: an jedem Wegpunkt ein Bild ohne Schritt,
		# das setzte tempo_jetzt auf 0, er lief je Kachel neu an und kam nie ueber 3,4 m/s): erreichte Wegpunkte im selben Bild abhaken
		while weg.size() > 0:
			var to := weg[0] - position
			to.y = 0
			if to.length() >= 0.06:
				dir = to.normalized()
				break
			position = Vector3(weg[0].x, position.y, weg[0].z)
			weg.pop_front()
	if zeit < atem_halt_bis: dir = Vector3.ZERO   # 592: kurz stehen und schnaufen; ein angetippter Weg geht danach weiter
	var moving := dir.length() > 0.05
	var vorher := position
	var tempo := 0.0
	if moving:
		var kps := karte.laufen if laeuft else karte.gehen
		# 1421 (Chef 16.11., 12:54: „Ja, so machen wir das“): zwei feste Tempi wie alt (WorldScreen.kt 726: der Joystick gibt nur die Richtung,
		# Rennen über den Ring), statt Tempo nach Ausschlag (348.6: clampf(dir.length(), 0.5, 1.0); halber Ausschlag
		# gab halbes Tempo, das Gehen lief dann gedehnt, „große Schritte … wie in Zeitlupe“)
		tempo = kps * Karte.TS / karte.schritt(karte.pos_kachel(position)) * schnell * last_faktor
		# aus dem Stand mit ANLAUF los (416.4), schneller oder langsamer werden weich
		var geh_t := karte.gehen * Karte.TS / karte.schritt(karte.pos_kachel(position)) * schnell * last_faktor
		if last_art() == "deckel":   # die Last deckelt nur das Höchsttempo: Rennen mal Faktor, Gehen bleibt (tempo_min 0,5: Rennen = Gehen)
			var ohne := Karte.TS / karte.schritt(karte.pos_kachel(position)) * schnell
			tempo = minf(kps, karte.laufen * last_faktor) * ohne
			geh_t = minf(karte.gehen, karte.laufen * last_faktor) * ohne
		tempo *= volk_tempo; geh_t *= volk_tempo
		if schleicht:
			geh_t *= float(BrsHeld.welt()["schleichen"]["tempo"])
			tempo = geh_t
		var ab := BESCHL if schleicht else ABBREMS   # 416.4: langsamer werden ohne Halt (Rennen -> Gehen) gut 1 s
		if richtung.length() <= 0.15 and weg.size() > 0:   # 416.4: vor dem Ende des Wegs langsamer
			var bis := Vector2(weg[0].x - position.x, weg[0].z - position.z).length()
			for i in range(1, weg.size()): bis += Vector2(weg[i].x - weg[i - 1].x, weg[i].z - weg[i - 1].z).length()
			var b := bremse(tempo, bis, geh_t)
			if b < tempo - 0.001: ab = BESCHL   # vor dem Halt wie bisher („Stehenbleiben aus dem Sprint geht“)
			tempo = b
		abbremsen = ab == ABBREMS and tempo_jetzt > tempo + 0.05 and tempo <= geh_t * 1.45   # (auslaufen)
		soll_jetzt = tempo
		var tempo_vor := tempo_jetzt
		tempo_jetzt = tempo_schritt(tempo_jetzt, tempo, geh_t, dt, ab)
		faellt = tempo_jetzt < tempo_vor - 1e-5
		tempo = tempo_jetzt
		# in kleinen Stuecken, damit ein langes Bild (dt gross) nicht ueber Kanten springt oder zu frueh anstoesst; auf dem Weg ueber
		# Wegpunkte hinweg weiter (416.4: bisher endete das Stueck am Wegpunkt, das naechste Bild stand)
		var d := dir.normalized()
		var rest := tempo * dt
		var am_weg := weg.size() > 0 and richtung.length() <= 0.15
		while rest > 1e-4:
			var lang := 0.08
			if am_weg:
				var bis_p := Vector2(weg[0].x - position.x, weg[0].z - position.z).length()
				if bis_p < 1e-4:
					if weg.size() == 1: break   # am Ziel: oben im naechsten Bild abgehakt, dann steht er
					position = Vector3(weg[0].x, position.y, weg[0].z)
					weg.pop_front()
					var nach := weg[0] - position
					nach.y = 0
					if nach.length() > 1e-4:
						d = nach.normalized()
						dir = d
					continue
				lang = minf(lang, bis_p)
			var step := d * minf(rest, lang)
			rest -= step.length()
			var np := position + step
			var vorn_frei := frei(np) and frei(np + d * RAND)
			# Test 139.7: steht jemand vorn im Weg, ist er gemeint, auch wenn der Held schraeg an ihm entlang gleitet (die Kamera blickt
			# schraeg, der Joystick zeigt selten genau entlang der Kacheln); spiel.gd _schiebt entscheidet, ob er zur Seite tritt
			var um := Vector3.ZERO   # 28.12.: an einem Sitzenden (er tritt nicht zur Seite) gleitet er entlang (um_sitzenden)
			var gegen := false   # ungefaehr auf die Person zu (bis 60 Grad): er bleibt vor ihr stehen, statt um sie herumzugleiten
			if not vorn_frei:
				var wer := sperrer(np + d * RAND)
				if wer == null: wer = sperrer(np)
				if wer:
					var zu := Vector3(wer.position.x - position.x, 0, wer.position.z - position.z)
					gegen = zu.length() < 0.05 or d.dot(zu.normalized()) > 0.5
					if not wer.sitzt.is_empty(): um = um_sitzenden(wer, np + d * RAND, step)
					if um != Vector3.ZERO: gegen = false
					if wer.kachel != gestossen or zeit - stoss_zeit > 2.0:
						gestossen = wer.kachel; stoss_zeit = zeit
						stoesst.emit(wer.kachel)
			# 540 (t274.12, Chef 10.11.: am Südrand kein Text): schräg gegen einen gesperrten Ausgang glitt der Held an ihm entlang und
			# stieß nie an (suedrand_540: gerade ja, schräg nie; die Spielkamera blickt schräg, der Joystick zeigt selten genau entlang
			# der Kacheln). Ein gesperrter Ausgang vorn meldet sich darum auch beim Entlanggleiten, alle 2 s höchstens einmal
			if not vorn_frei and not gegen:
				var aus := karte.pos_kachel(np + d * RAND)
				if not karte.sperrt(aus).is_empty() and zeit - stoss_zeit > 2.0:   # je Rand einmal, nicht je Kachel
					gestossen = aus; stoss_zeit = zeit
					stoesst.emit(aus)
			# Paula 10.12.: am Fuss einer Laterne gleitet er an ihr vorbei (der Teil des Schritts quer zu ihr)
			var gleit := um if um != Vector3.ZERO else Vector3.ZERO if vorn_frei or gegen else karte.um_fuss(np + d * RAND, step)
			if gleit == Vector3.ZERO and not vorn_frei and not gegen: gleit = karte.um_fuss(np, step)
			if vorn_frei:
				position = np
			elif gegen:
				weg.clear()
				break
			elif gleit != Vector3.ZERO and frei(position + gleit) and frei(position + gleit + gleit.normalized() * RAND):
				position += gleit
			elif absf(step.x) > 1e-5 and frei(position + Vector3(step.x + signf(step.x) * RAND, 0, 0)):
				position.x += step.x
			elif absf(step.z) > 1e-5 and frei(position + Vector3(0, 0, step.z + signf(step.z) * RAND)):
				position.z += step.z
			else:
				weg.clear()
				var vor := karte.pos_kachel(position + d * (RAND + 0.05))
				var wer := sperrer(np + d * RAND)   # vor einer breiten Person (Rind) stand der Held noch auf der eigenen Kachel
				if wer: vor = wer.kachel
				var rand := not karte.sperrt(vor).is_empty()   # 540: an einem gesperrten Ausgang zählt nur die Zeit
				if (vor != gestossen and not rand) or zeit - stoss_zeit > 2.0:
					gestossen = vor; stoss_zeit = zeit
					stoesst.emit(vor)
				break
		rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), minf(1.0, dt * 12.0))
	if moving and kopf_dreher and kopf_dreher.ziel != Vector3.INF: _kopf_zu(NAN)     # 2199-Ü10: im Gehen wieder geradeaus
	if anim and not _trinkt(moving) and not _isst(moving) and not _sammelt(moving) and not _wende_bild(dt, moving):
		# Runde 4 (5): gegen Schlagbaum oder Wand (Text offen) stand der Held in Gehhaltung: nur gehen, wenn er vorankommt
		if moving and (position - vorher).length() < tempo * dt * 0.2: moving = false
		if not moving: tempo_jetzt = 0.0
		# 1285 (Chef 15.11., 12:09: „immer im Sprint … ganz kleine Joystick-Bewegungen“, nachgestellt joystick_1285): mit „Schnell“ (555)
		# zaehlt das Gehtempo dreifach wie oben, sonst lag schon der kleinste Ausschlag (3,2 m/s) ueber 1,45 Gehtempo und er rannte
		# unter Last (ausser „heute“) entscheidet das wahre Tempo, ob er rennt: Schwelle ohne Last
		var geh_t := karte.gehen * Karte.TS / karte.schritt(karte.pos_kachel(position)) * schnell * last_faktor
		if last_art() != "heute": geh_t /= maxf(0.01, last_faktor)
		geh_t *= volk_tempo
		_last_haltung(dt, moving)
		var cur := anim.current_animation
		var paket := waffengang != "" and (cur.begins_with("Rennen_" + waffengang) or cur.begins_with("Gehen_" + waffengang))
		var rennt := rennt_jetzt(anim, moving and renn > 0.0 and not schleicht, tempo, soll_jetzt, geh_t, faellt, abbremsen, renn_w if paket else renn,
			gang_w if paket else gang)
		renn_s = renn_s + dt if rennt else 0.0
		if atem != null:
			if rennt: atem.anstrengen(minf(1.0, renn_s / RENN_VOLL))
			elif moving: atem.anstrengen(GEH_ANSTRENGUNG)
		if moving: ruhe = "Stehen"; ruhe_bis = -1.0
		elif ruhe_bis < 0.0: ruhe_bis = zeit + anim.get_animation("Stehen").length * ruhe_zufall.randi_range(2, 4)
		elif zeit >= ruhe_bis:
			var r := Gebiet.ruhe_naechste(anim, ruhe, ruhe_zufall, Gebiet.RUHE_HELD)
			ruhe = r[0]; ruhe_bis = zeit + float(r[1])
		var want := ("Rennen" if rennt else "Gehen") if moving else (MUEDE if atemlos and anim.has_animation(MUEDE) else ruhe)   # 592
		var mit := moving and waffengang != "" and anim.has_animation(want + "_" + waffengang) and (gang_w if not rennt else renn_w) > 0.01
		if mit: want += "_" + waffengang
		if fackel and traegt_fackel:
			if anim.has_animation(want + "_Fackel"): want += "_Fackel"
			elif not moving: want = "Stehen_Fackel" if anim.has_animation("Stehen_Fackel") else "Stehen"   # Fackel bleibt in der Hand
		var v := ((renn_w if rennt else gang_w) if mit else (renn if rennt else gang))
		# geduckt; Waffe und Fackel bleiben in der Hand (tragen.gd, richte_fackel); aus dem Rennen erst langsamer werden
		var duckt := schleicht and gang_s > 0.01 and (not moving or tempo <= geh_t * float(BrsHeld.welt()["schleichen"]["ducken_ab"]) or cur == HeldFigur.SCHLEICH_GANG)
		if duckt:
			want = HeldFigur.SCHLEICH_GANG if moving else _schleich_stand()
			v = gang_s
		# Gehen <-> Rennen im selben Schritt, Ueberblendung in echter Zeit, Tempo gleitend (416.4, wechsel, takt)
		if anim.current_animation != want:
			wechsel(anim, want, moving, tempo / maxf(0.01, v) if moving else 1.0, true)
			if duckt and moving and cur.ends_with(SCHLEICH_STAND[1]): anim.seek(float(anim.get_animation(want).get_meta("halb", 0.0)))
		if moving and anim.has_meta("halt"): anim.remove_meta("halt")
		anim.speed_scale = takt(anim, tempo, v, dt) if moving else stand_takt(anim, dt)
	if anim: _am_boden()
	if not _tritt.is_empty() and not zuendet(): _tritt_ab()
	# Paula 10.12.: im Fuss einer Laterne zaehlt die naechste begehbare Kachel; steht_auf erst, wenn er wirklich auf einer steht
	var k := karte.pos_kachel(position)
	if karte.begehbar(k):
		if k != auf:
			kachel = k; auf = k
			steht_auf.emit(k)
	else:
		kachel = karte.begehbar_nah(position, kachel); auf = Vector2i(-1, -1)
	if fackel: fackel.light_energy = fackel_kraft * (0.88 + 0.12 * sin(zeit * 17.0) * sin(zeit * 7.3))
	if flamme:
		var innen := flamme.get_child(1) as Node3D
		innen.scale = Vector3.ONE * (0.85 + 0.2 * sin(zeit * 17.0 + 1.3))
	# Schleichen, Essen, und Sammeln führen beide Arme selbst; ohne Flamme (344.1: in Räumen) hängt der Arm mit dem kalten Stiel
	# Beim Anzünden führt dieselbe Schicht die brennende Flamme an die Wandfackel und danach zurück
	if fackelarm:
		fackelarm.lampe_vor = zuend_ort if zuendet() else Vector3.INF
		fackelarm.ziel = zuend_ort if zuendet() and feuerhaende and feuerhaende.pose == "zuenden" else Vector3.INF
		fackelarm.oben = flamme != null and flamme.visible and (zuendet() or essen_bis < 0.0 and not sammelt() and not (schleicht and gang_s > 0.01))
	if fackel and traegt_fackel: richte_fackel()   # Runde 5b: erst nach dem Schritt (vorher blieb die Fackel ein Bild zurueck)
	richte_funke(dt)   # 677

# „schwer“: je weiter über der Grenze, desto tiefer vorgebeugt (auch im Stehen), im Gehen atmet er sichtbar und hörbar schwerer
func _last_haltung(dt: float, moving: bool) -> void:
	var schwer := last_art() == "schwer" and last_faktor < 0.999
	if last_beuge == null:
		if not schwer: return
		var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
		if sk == null: return
		last_beuge = Lastbeuge.new()
		sk.add_child(last_beuge)
	var t := Tragkraft.t()
	var tief := clampf((1.0 - last_faktor) / maxf(0.01, 1.0 - float(t.get("tempo_min", 0.5))), 0.0, 1.0) if schwer else 0.0
	last_beuge.grad = float(t.get("beuge_grad", 0.0))
	last_beuge.ziel = tief
	if schwer and moving:
		if atem != null: atem.anstrengen(float(t.get("atem_last", 0.0)) * tief)
		# Chef 10.12., 07:33 („bei Last nehmen wir B“); damit es auf langen Wegen nicht eintönig wird: der Abstand zwischen zwei Atemzügen
		# schwankt (keuchen_s von, bis), nach keuchen_folge Zügen eine längere Pause (keuchen_pause_s von, bis), nie dieselbe Aufnahme zweimal
		last_atem -= dt
		if last_atem <= 0.0:
			var ks: Array = t.get("keuchen_s", [3.0, 3.0])
			var kp: Array = t.get("keuchen_pause_s", ks)
			last_zuege += 1
			var pause := last_zuege >= int(t.get("keuchen_folge", 1000000))
			if pause: last_zuege = 0
			last_atem = last_zufall.randf_range(float(kp[0]), float(kp[1])) if pause else last_zufall.randf_range(float(ks[0]), float(ks[1]))
			var kl := get_node_or_null("/root/Klang")
			if kl and float(t.get("keuchen_pegel", 0.0)) > 0.0:
				var id := "pant_woman" if String(wahl.get("aussehen", {}).get("geschlecht", "m")) == "w" else "pant_man"
				var n: int = (kl.get("liste") as Dictionary).get("sfx", []).filter(func(x): return String(x).begins_with(id + "_")).size()
				if n > 1: last_aufnahme = (last_aufnahme + last_zufall.randi_range(1, n - 1)) % n
				kl.call("effekt", id, float(t["keuchen_pegel"]) * tief, 1.0, last_aufnahme if n > 1 else -1)
var last_atem := 1.5
var last_zuege := 0
var last_aufnahme := 0
var last_zufall := RandomNumberGenerator.new()

# ---------------------------------------------------------------- Leuchtfunke (84.5)
# 677: der Funke über dem Kopf; gebaut und gerichtet in skripte/funke.gd (eine Quelle für Welt und Kampfort, Chef 14.12., 10:28),
# Zahlen in daten/funke.json. Hier nur, was die Welt weiß: im Raum, in der Höhle, Licht des Orts (nacht_k)
var funke_an := false
var funke: Funke
var funke_licht: OmniLight3D:
	get: return funke.licht if funke else null
var funke_kern: MeshInstance3D:
	get: return funke.kern if funke else null
var funke_hof: MeshInstance3D:
	get: return funke.hof if funke else null
var funke_r7: Node3D:
	get: return funke.r7 if funke else null
	set(v): if funke: funke.r7 = v
var funke_grund: float:     # 1211: Stärke des Funkenlichts im Dunkeln (vor Glanz); Film A/B/C stellt sie um
	get: return funke.grund if funke else float(Funke.daten().get("staerke", 0.0))
	set(v): if funke: funke.grund = v

func funke_neu(an: bool) -> void:
	funke_an = an
	if an and funke == null: baue_funke()
	if funke: funke.visible = an

func baue_funke() -> void:
	funke = Funke.neu(self, self)

func richte_funke(dt: float) -> void:
	if funke == null or not funke.visible: return
	funke.im_raum = im_raum
	funke.zeit = zeit
	# 1211: in der Höhle immer dunkel wie bei der Fackel (492), draußen und in Häusern nach dem Licht des Orts (nacht_k)
	funke.dunkel = 1.0 if in_hoehle else nacht_k
	funke.richte(dt)

## 2199 (Chef 02.12., 21:37: „grundsätzlich muss es so sein. Drehen mit Schritten. Wir haben eine Animation dafür.“): im Stehen
## (Ansprechen, Kachel vor ihm) wendet der Held mit der Drehbewegung wie die Leute (Leute.drehe_stehend, 1040.1, 1406, 2179): Kurve
## Leute.kauf_wende, verkuerzt auf den noetigen Winkel; 2199-Ü10 (Chef 03.12., 07:27: „man kann auch den Hals ein bisschen drehen“):
## unter Leute.WENDE_AB bleibt der Rumpf stehen und nur der Kopf blickt hin (Leute.KopfDreher), bis er wieder geht. Ohne Drehbewegung
## (ohne Kaufkoerper) wie bisher in einem Bild
var wende := ""
var wende_start := 0.0
var wende_mass := 1.0
var _wende_kurve = null
## [ganz]: geduckt auch bei kleinem Winkel mit Schritten, damit er mit dem linken Fuß vorn steht
func drehe_zu(yaw: float, ganz := false) -> void:
	if _wende_kurve == null:
		_wende_kurve = Leute.kauf_wende(anim) if anim else {}
	var rest := angle_difference(rotation.y, yaw)
	if (_wende_kurve as Dictionary).is_empty():
		rotation.y = yaw
		return
	var duckt := schleicht and gang_s > 0.01
	if absf(rest) <= Leute.WENDE_AB and not (duckt and ganz):
		_kopf_zu(yaw)
		return
	var n := ""     # wie Leute.wende_von: ab WENDE_180 die halbe Drehung, darunter nie
	for k in _wende_kurve:
		var kv: PackedFloat32Array = _wende_kurve[k]
		if signf(kv[kv.size() - 1]) != signf(rest): continue
		var ist_halb := String(k).begins_with("Drehen180")
		if ist_halb and absf(rest) < Leute.WENDE_180: continue
		if ist_halb or n == "": n = k
	if n == "" and not duckt:
		rotation.y = yaw
		return
	if duckt:   # die Kaufwenden stehen aufrecht: geduckt wendet er mit den Schritten des Schleichens
		wende = HeldFigur.SCHLEICH_GANG
		wende_start = rotation.y
		wende_mass = rest
		_kopf_zu(yaw)
		if anim.current_animation != wende: wechsel(anim, wende, true, 1.0)
		anim.speed_scale = float(Schleichen.werte()["wende_takt"])
		return
	var kn: PackedFloat32Array = _wende_kurve[n]
	wende = n
	wende_start = rotation.y
	wende_mass = clampf(absf(rest) / absf(kn[kn.size() - 1]), 0.0, 1.0)
	_kopf_zu(yaw)     # 2199-Ü11: erst der Kopf, dann der Körper
	anim.play(n, Leute.WENDE_BLEND)
	anim.seek(0.0, true)
	anim.speed_scale = 1.0

var kopf_dreher: Leute.KopfDreher
func _kopf_zu(yaw: float) -> void:
	if kopf_dreher == null:
		var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D if modell else null
		if sk == null or sk.find_bone("Head") < 0: return
		kopf_dreher = Leute.KopfDreher.new()
		kopf_dreher.koerper = self
		sk.add_child(kopf_dreher)
	kopf_dreher.ziel = Vector3.INF if is_nan(yaw) else global_position + Vector3(sin(yaw) * 10.0, 1.5, cos(yaw) * 10.0)

## 2199: ein Bild der laufenden Wende; true, solange sie laeuft (dann waehlt _process keine andere Bewegung)
func _wende_bild(dt: float, moving: bool) -> bool:
	if wende == "":
		return false
	if moving or anim.current_animation != wende:
		wende = ""
		return false
	if wende == HeldFigur.SCHLEICH_GANG:
		rotation.y = rotate_toward(rotation.y, wende_start + wende_mass, deg_to_rad(float(Schleichen.werte()["wende_grad_je_s"])) * dt)
		if absf(angle_difference(rotation.y, wende_start + wende_mass)) < 0.001 and anim.current_animation_position + dt * anim.speed_scale >= anim.current_animation_length: wende = ""
		return true     # bis der linke Fuß vorn ist (SCHLEICH_STAND[0]) und mit diesem Bild: von dort überblendet, was folgt (sammle)
	var k: PackedFloat32Array = _wende_kurve[wende]
	var t := minf(anim.current_animation_position + dt * anim.speed_scale, anim.current_animation_length)
	rotation.y = wende_start + Leute.kurve(k, t) * wende_mass
	if t < anim.current_animation_length - 0.02 and absf(Leute.kurve(k, t)) < 0.98 * absf(k[k.size() - 1]):
		return true
	wende = ""
	return true     # 2199: das letzte Bild der Wende gehört noch zu ihr (drehschritt_2199: 2,4° im Bild danach in „Stehen“)

func geht() -> bool:
	return weg.size() > 0 or richtung.length() > 0.15

# ---------------------------------------------------------------- Fackel (nachts), in der linken Hand
var fackel_kraft := 0.0
var traegt_fackel := false   # 399.1 Light.torch: nur mit einer Fackel in der Nebenhand (vorher nachts immer)
var im_raum := false         # Light.burns (344.1, Chef 23.10.): in Haeusern, Schenke, Laden, Tempel ohne Flamme gehalten
var nacht_k := 0.0

# 344.1: die Fackel brennt ueberall ausser in einem Raum, Tag und Nacht; ihr Licht zaehlt nur im Dunkeln (Staerke nach der Nacht)
var in_hoehle := false   # 492: alt MapLight „dark = if (map.kind == CAVE) 1.0“: die Fackel brennt dort wie nachts
func fackel_neu(traegt: bool, raum: bool, hoehle := false) -> void:
	traegt_fackel = traegt; im_raum = raum; in_hoehle = hoehle
	if in_hoehle and modell: Hoehlenlicht.figur_grenze(modell)
	nacht(nacht_k)

var mats: Array = []   # Held im Schatten nicht nur Umriss (Probe Build 11), nachts nicht (sonst leuchtet er)

func nacht(k: float) -> void:
	nacht_k = k
	fackel_kraft = 2.2 * (1.0 if in_hoehle else k)
	for m in mats:
		(m as ShaderMaterial).set_shader_parameter("fill", 0.42 * (1.0 - k))
		(m as ShaderMaterial).set_shader_parameter("kette_umgebung", lerpf(1.0, 0.7, k))
	if fackel:
		(fackel.get_parent() as Node3D).visible = traegt_fackel
		flamme.visible = traegt_fackel and not im_raum
		fackel.visible = traegt_fackel and not im_raum and (k > 0.02 or in_hoehle)

func baue_fackel() -> void:
	# 1140: dieselbe Fackel wie Ausrüstung und Kampfort (fackel.gd); Stiel, Flamme und Licht unverändert aus Runde 5 bis 5c
	var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
	if sk == null: return
	fackel_teil = Fackel.an(sk, faust_knochen, faust_griff, faust_achse, self)
	flamme = fackel_teil.flamme
	fackel = fackel_teil.licht
	nacht(0.0)

func richte_fackel() -> void:
	# Fackel in der linken Faust (Bewegungen _Fackel: Arm vor der Schulter); Haltung und Flamme in fackel.gd richte()
	if fackel_teil == null: return
	fackel_teil.tempo = tempo_jetzt
	fackel_teil.zeit = zeit
	fackel_teil.richte()
const FACKEL_VOR := 0.25
var faust_knochen := "foL-wrL"
var faust_griff := Vector3(-0.0187, 0.187, 0.0072)     # Knochenraum foL-wrL in Ruhelage (aus held3.py hand(): pc + d·3, 2 cm zur Handinnenseite)
var faust_achse := Vector3(-0.358, 0.0, -0.934)        # Breite der Hand (fw) im Knochenraum: der Stiel liegt quer in der Faust
