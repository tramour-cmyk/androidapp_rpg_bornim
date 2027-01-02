class_name HeldFigur
extends RefCounted
# 376.1 (Chef 28.10., 22:0x: „die vier spielbaren Klassen mal auf das gute Modell mit dem guten Kopf … in der [Charaktererstellung]
# doch auch Einfluss nehmen … die jeweiligen Klassen ihre Standard-Grundausruestung kriegen, sichtbar“): der Held je Klasse auf dem
# Kaufkoerper (tools/blender348/v3/held_klassen.py: daten/held_<KLASSE>.bin, haare.bin, bewegungen.bin, held-klassen.json).
# Aussehen (Erschaffung, Zustand.aussehen): Kopfform als Formschluessel, Haar und Bart am Kopfknochen, Haar- und Hautfarbe getoent;
# die angelegte Waffe und der Schild haengen unterwegs auf dem Ruecken (DESIGN-STIL „Ausruestung unterwegs“).
# Fehlen die Dateien (Bau ohne Kaufmodelle), bleibt der bisherige Held (daten/held.bin).
# 376.1 Tracht je Herkunft (Chef 01.11., 11:19 „wie Sokrates“, Archiv): Modell je Tracht und Geschlecht (daten/held_<TRACHT>_<M|W>.bin),
# welche Herkunft welche Tracht traegt, sagt held-klassen.json (herkuenfte); 870.4: die Wahl traegt die Herkunft nach BRS
# („Wachsoldat“ oder ihre Kennung „WACHSOLDAT“), keine Klasse mehr. Kapuze nur, wenn die Herkunft sie traegt; unter ihr kein Haar (langes Haar verborgen). Geschlecht und Statur wie
# alt (CreateScreen.kt, Appearance.kt Sex, Build): aussehen.geschlecht „m“/„w“, aussehen.statur „schlank“/„normal“/„kraeftig“.

const INFO := "res://daten/held-klassen.json"
# form: Formschluessel (leer: wie gekauft); frisur, bart: Netz in haare.bin (leer: ohne); haut, haarfarbe: Nummer im Volk (held.json
# voelker.<VOLK>.haut/haar, Appearance.kt wie die alte Erschaffung)
const VORGABE := {"form": "", "frisur": "Hair_SimpleParted", "bart": "", "haarfarbe": 0, "haut": 0, "geschlecht": "m", "statur": "normal"}
# Heldin: eigene Frisur je Herkunft, ohne Bart (Gesicht, Haut, Haar wie beim Mann der Herkunft); 870.4: je Herkunft wie bisher
# die der Klasse, zu der sie gehoerte (Wachsoldat, Schmiedelehrling, Wanderer wie der Kaempfer …)
const FRAU_FRISUR := {"WACHSOLDAT": "Hair_Ponytail_2", "SCHMIEDELEHRLING": "Hair_Ponytail_2", "WANDERER": "Hair_Ponytail_2",
	"KLOSTERSCHUELER": "Hair_Buns", "HERUMTREIBER": "Hair_Bob", "JAEGERKIND": "Hair_Bob", "KRAEUTERSAMMLER": "Hair_Bob", "ZAUBERLEHRLING": "Hair_Long"}
const GESCHLECHTER := ["m", "w"]
const STATUREN := ["schlank", "normal", "kraeftig"]
# Chef 28.10., 23:0x („die 6 Beispielköpfe … auf Helden drauf basteln“; Haut „klinisch tot“, „normale Hautfarbe oder eine
# klassentypische“): je Klasse ein fertiger Beispielkopf als Vorgabe, keiner mit „Hell“; in der Erschaffung frei aenderbar.
# 870.4: je Herkunft der Kopf der Klasse, zu der sie bisher gehoerte (dasselbe Bild wie vorher)
# 867 (Chef 12.11., 21:55 „dunkelhaariges Jägerkind“; Sokrates: Haarfarbe beim Namen statt Nummer im Volk, die 3 gab Zwerg Grau und Elf
# Weißgrau): „haar“ = Namen in Vorrangfolge, der erste, den das Volk hat (held.json voelker.<VOLK>.haar name.de); vorgabe() macht daraus
# die Nummer „haarfarbe“. Keine Vorgabe ergibt Grau oder Weißgrau (tests/menuehelden_867.gd)
const KAEMPFER_KOPF := {"form": "kantig", "frisur": "Hair_Buzzed", "bart": "Hair_Beard", "haar": ["Braun", "Silberblond", "Dunkelbraun"], "haut": 1}
const SCHURKEN_KOPF := {"form": "schmal", "frisur": "Hair_Ponytail", "bart": "", "haar": ["Rot", "Kupfer", "Rostbraun"], "haut": 1}
# Sokrates 23:13: das Braun des Zwergs wirkte im warmen Licht rotbraun; dunkelbraun bis schwarz
const JAEGER_KOPF := {"form": "schmal", "frisur": "Hair_Ponytail", "bart": "", "haar": ["Dunkelbraun", "Schwarz"], "haut": 1}
const HERKUNFT_VORGABE := {
	"WACHSOLDAT": KAEMPFER_KOPF, "SCHMIEDELEHRLING": KAEMPFER_KOPF, "WANDERER": KAEMPFER_KOPF,
	"KLOSTERSCHUELER": {"form": "rund", "frisur": "Hair_Balding", "bart": "Hair_Beard", "haar": ["Schwarz"], "haut": 2},
	"HERUMTREIBER": SCHURKEN_KOPF, "JAEGERKIND": JAEGER_KOPF, "KRAEUTERSAMMLER": SCHURKEN_KOPF,
	"ZAUBERLEHRLING": {"form": "hager", "frisur": "Hair_SlickBack", "bart": "Hair_Moustache", "haar": ["Schwarz"], "haut": 3},
}
# 870.4: Volk nach BRS -> Koerper und Farben der Figur (held.json voelker, held_klassen.py; Kennungen der Modelle bleiben)
const VOLK_MODELL := {"Mensch": "HUMAN", "Elf": "ELF", "Zwerg": "DWARF", "Hügelvolk": "HALFLING", "Orkblütiger": "HALF_ORC"}
static func volk_modell(v: String) -> String: return String(VOLK_MODELL.get(v, v if v == v.to_upper() and v != "" else "HUMAN"))
# Haut lebendig (Chef 23:0x „klinisch tot“): Licht, Umgebung und Stimmung (licht.gd) nehmen der Haut Farbe (Lauf 1, haut.txt: Wange
# „Warm“ 166/137/104 statt Feld 212/162/124, „Hell“ grau 180/165/141); je Kanal geeicht auf die Farbe des Felds bei gleicher
# Helligkeit (Eichung 1,66/1,39/1,40 durch ihre Helligkeit; nicht heller: Chef „dunkler“), dazu ein Teil der Farbschwankung des Bildes
# 431 (Chef 02.11., 20:37 „Heldenhaut so“; 431e eine Eichung, Bezug Kampfortlicht): gemessen in Lauf 5 41504744398 (EICHUNG HELD)
const HAUT_EICHUNG := Vector3(0.355, 0.219, 0.270)
# 431 (Befund Pruefer 24.11., 18:14: Orkbluetiger braun trotz graugruener Wahl; tests/orkhaut_431.gd): der Rotueberhang der Eichung
# (R/G 1,62) gilt fuer Menschenhaut; Voelker mit nicht menschlichen Hauttoenen nehmen nur ihre Helligkeit (Luminanz), Farbton wie gewaehlt
const HAUT_EICHUNG_VOLK := {"HALF_ORC": Vector3(0.2516, 0.2516, 0.2516)}
const HAUT_FARBE := 0.5
# Bewegungen, die sich wiederholen (wie held.gd Gebiet.bewegungen)
const SCHLEIFEN := ["Stehen", "Gehen", "Rennen", "Stehen_2", "Stehen_3", "Sitzen", "Gesten", "Bodensitz", "Nicken", "Hocken",
	"Rueckwaerts", "Rueckwaerts_L", "Rueckwaerts_R", "Seitschritt_L", "Seitschritt_R", "Stehen_Schleichen", "Stehen_Schleichen_R"]
# Schleichen (Chef 28.12.): geduckter Gang und Stand aus der UAL Pro (schleich_gang.py), eigene Datei; fehlt sie, geht der Held beim
# Schleichen aufrecht und langsam (held.gd)
const SCHLEICH_BEW := "res://daten/schleich-bewegungen.bin"
const SCHLEICH_GANG := "Gehen_Schleichen"
# 1589.3 (Perikles 1600, DESIGN-GEGNER.md 5 und 11.2, Tom 17.11.): rueckwaerts gerade und schraeg, Seitschritt, das Gesicht bleibt vorn
# (UAL2, held_klassen.py RICHTUNGEN). Wahl je Richtung wie ein BlendSpace2D im Modus „diskret“ (Godot: die Bewegung, deren Punkt am
# naechsten liegt; Unity und Unreal: acht Richtungen zu je 45 Grad), einfachste Form: Achtel des Winkels zwischen Blick und Weg ->
# Bewegung; vorn und schraeg vorn Gehen (die Figur dreht sich zum Weg wie bisher)
const RICHTUNG := {0: "Gehen", 1: "Gehen", -1: "Gehen", 2: "Seitschritt_L", -2: "Seitschritt_R", 3: "Rueckwaerts_L", -3: "Rueckwaerts_R",
	4: "Rueckwaerts", -4: "Rueckwaerts"}
const RICHTUNG_NEU := ["Rueckwaerts", "Rueckwaerts_L", "Rueckwaerts_R", "Seitschritt_L", "Seitschritt_R"]

static var info := {}
static var haare_szenen := {}   # Geschlecht -> haare.bin (m), haare_w.bin
static var schrank_szenen := {}  # 431h Stufe 2: Datei schrank_<G>_<TEIL>.bin -> Szene
static var bew_lib: AnimationLibrary = null
static var bew_becken := 1.0
static var bew_sk: Skeleton3D = null    # Skelett von bewegungen.bin (Ruhelage fuer rennen_umformen)
static var bew_raum := Transform3D.IDENTITY
static var renn_lib := {}               # Art -> umgeformtes „Rennen“
const TAKT_GEHEN := 1.84 * 1.16          # 416.4: m/s, auf die Gehen und Rennen umgetaktet werden (karte.gd gehen, laufen auf Gras)
const TAKT_RENNEN := 3.68 * 1.16
static var tritt_cache := {}             # 416.4: Bewegung|Art -> Vector2(Zeit rechter, linker Ballen setzt auf)
static var stand_cache := {}             # 417: Bewegung|Art|Tracht|Becken|Bein -> Tempo des Standfusses an dieser Figur (m/s)
# 416.4 (Chef 31.10., Build 143: Rennen wirkt „als würde er Hochsprung machen“; 01.11., 11:28 „neuer Film“ mit heute, A, B):
# Jog_Fwd_Loop der UAL ist ein Sprunglauf. flug = Zeit, in der kein Fuss am Boden ist, so viel kuerzer (der Stand bleibt wie die Quelle,
# darum gleitet nichts, held.gd speed_scale bleibt); hub = Anteil, um den sich das Becken ueber seinen Tiefstand hebt. Werte wie
# Spike am CC0-Helden (geruest.py RENNEN_ARTEN); hier am Kaufkoerper, wie er im Spiel laeuft. Urteil des Chefs: Vorgabe RENNEN.
const RENNEN_ARTEN := {"heute": {}, "A": {"flug": 2.0, "hub": 0.35}, "B": {"flug": 2.5, "hub": 0.25}}
const RENNEN := "A"   # Chef 01.11., 13:1x (Archiv 416.4): „Wir nehmen tatsächlich A“; mit Waffe die Pakete (417)
# 417 (Chef 02.11., 14:50/14:52: im Dorf-Film läuft der Held mit Rennen A und mitgetragener Waffe „vernünftig“): Rennen mit Waffe
# „paket“ = Paketbewegung ganz (Sprint, Oberkoerper aufgerichtet, waffengang.py); „A“ = Beine und Rumpf aus Rennen A, Arme ab dem
# Schluesselbein aus der Paketbewegung, im Tritt (rennen_mischen). Vergleichsfilm beider Fassungen, Urteil des Chefs
const WAFFEN_RENNEN := "A"   # 417a 2 (Chef 02.11., 21:24, Votum Tom): Rennen mit Waffe wie im Dorf-Film, Beine und Rumpf aus Rennen A
# 1619 (Chef 18.11., 07:29: „warum der Held gar so stakst … sah gar nicht mehr so nach Gehen aus“; gang_mess_1619): die Pakete gehen mit
# kurzem Schritt (einhand 0,52 m, axt 0,59 m), auf das Spieltempo 2,13 m/s umgetaktet trippelt der Held 4,1 bzw. 3,7 Schritte je Sekunde
# (Gehen ohne Waffe 3,1 bei 0,69 m). „A“ wie beim Rennen: Beine und Rumpf aus Gehen, Arme ab dem Schluesselbein aus dem Paket, im Tritt;
# „paket“ wie vorher (Vergleichsfilm)
static var waffen_gehen := "A"

# Woerter der Erschaffung (376.1; Homer prueft sie, Vorgang 376.1 bei Homer): Gesicht nach den Formen des Kopfblatts (Chef 27.10.,
# 21:41 „Gefällt mir gut“), Frisur und Bart nach den Netzen des Pakets; Frisuren nach dem Bild (Homer 405, STORY-SPIEL [405.frisur])
const WORTE := {
	"form": ["Gesicht", "Face"], "frisur": ["Frisur", "Hairstyle"], "bart": ["Bart", "Beard"],
	"form:": ["Oval", "Oval"], "form:schmal": ["Schmal", "Narrow"], "form:rund": ["Rund", "Round"], "form:kantig": ["Kantig", "Angular"],
	"form:hager": ["Hager", "Gaunt"],
	"frisur:": ["Kahl", "Bald"], "frisur:Hair_SimpleParted": ["Scheitel", "Parted"], "frisur:Hair_Buzzed": ["Kurz", "Buzzed"],
	"frisur:Hair_SlickBack": ["Zerzaust", "Tousled"], "frisur:Hair_Ponytail": ["Zopf", "Ponytail"], "frisur:Hair_Balding": ["Halbglatze", "Balding"],
	"frisur:Hair_Dreads": ["Locken", "Curls"], "frisur:Hair_Mohawk": ["Schopf", "Forelock"],
	"bart:": ["Ohne", "None"], "bart:Hair_Beard": ["Vollbart", "Full beard"], "bart:Hair_Moustache": ["Schnurrbart", "Moustache"],
	"bart:Hair_MuttonChops": ["Koteletten", "Mutton chops"],
	# Frauenhaar (Archiv 376.1 Frisuren, Chef 29.10., 11:43 „Alle bleiben“; Woerter Homer STORY-SPIEL [409.frisur])
	"frisur:Hair_Long": ["Schulterlang", "Shoulder-length"], "frisur:Hair_LongDreads": ["Mähne", "Mane"],
	"frisur:Hair_Ponytail_2": ["Hoher Zopf", "High ponytail"], "frisur:Hair_Bob": ["Pagenkopf", "Bob"], "frisur:Hair_Buns": ["Zwei Knoten", "Twin buns"],
	# Kopfteile aus 2029 (Chef 29.11., 14:16 „2040 A“; STORY-SPIEL [2040.frisur])
	"frisur:Haar_MH01": ["Wallend", "Flowing"],
	"bart:Bart_Breit,Hair_Moustache": ["Langbart", "Long beard"], "bart:Bart_Wikinger,Hair_Moustache": ["Struppbart", "Shaggy beard"],
	# wie alt (Appearance.kt Sex, Build)
	"geschlecht:m": ["Männlich", "Male"], "geschlecht:w": ["Weiblich", "Female"],
	"statur:schlank": ["Schlank", "Slim"], "statur:normal": ["Normal", "Average"], "statur:kraeftig": ["Kräftig", "Sturdy"],
}

static func wort(k: String) -> String:
	var w: Array = WORTE.get(k, [k, k])
	return String(w[0] if Sprache.aktiv() == "de" else w[1])

static func formen() -> Array: return [""] + Array(lade_info().get("formen", []))
static func frisuren(g := "m", volk := "HUMAN") -> Array: return _volk_filter(Array(geschlecht_info(g).get("haare", [])) + [""], volk, g, "frisur")
static func baerte(g := "m", volk := "HUMAN") -> Array: return _volk_filter([""] + Array(geschlecht_info(g).get("baerte", [])), volk, g, "bart")

# 431 (LISTE-FIGUREN.md „Völker“ Punkt 3; Systemfrage 431: die Volksregel geht ueber die Herkunft, ein Filter je Volk fuer Held, Leute
# und Soeldner): erlaubte Frisuren und Baerte je Volk und Geschlecht, das erste ist der Ersatz, wenn Herkunft oder Wahl anderes bringt.
# Elf langes Haar, nie Bart; Zwerg Vollbart bis aufs Brustbein mit Schnauzbart (held_klassen.py Bart_Breit, Hair_Moustache), Zwergin ohne
# Bart, zwei Zoepfe von den Schlaefen bis auf die Brust (ZOPF); Huegelvolk hoechstens kurzer Bart
const VOLK_KOPF := {
	"ELF": {"m": {"frisur": ["Hair_Long", "Hair_LongDreads", "Haar_MH01"], "bart": [""]}, "w": {"frisur": ["Hair_Long", "Hair_LongDreads"], "bart": [""]}},
	"DWARF": {"m": {"bart": ["Bart_Breit,Hair_Moustache", "Bart_Wikinger,Hair_Moustache"]}, "w": {"frisur": ["Zopf_Zwergin"], "bart": [""]}},
	"HALFLING": {"m": {"bart": ["", "Hair_Moustache"]}},
}
static func _volk_filter(l: Array, volk: String, g: String, teil: String) -> Array:
	var erlaubt: Array = VOLK_KOPF.get(volk_modell(volk), {}).get(g.to_lower(), {}).get(teil, [])
	return l if erlaubt.is_empty() else erlaubt

static func volk_kopf(a: Dictionary, volk: String) -> Dictionary:
	var g := String(a.get("geschlecht", "m")).to_lower()
	for teil in ["frisur", "bart"]:
		var erlaubt: Array = VOLK_KOPF.get(volk_modell(volk), {}).get(g, {}).get(teil, [])
		if not erlaubt.is_empty() and String(a.get(teil, "")) not in erlaubt and not _probe_teil(String(a.get(teil, ""))): a[teil] = erlaubt[0]
	return a

# 2029: starre Kopfteile (KOPFTEILE ausser dem Zopf) ohne Eintrag in der Liste dieses Volks und Geschlechts (Teil 2: Haar_MH01 Elf Mann,
# Bart_Wikinger Zwerg Mann) stehen in keiner Wahl; gesetzt (Probe, Beleg, tests/kopfteil_2029.gd) bleiben sie
static func _probe_teil(v: String) -> bool:
	for n in v.split(",", false):
		if KOPFTEILE.has(n) and KOPFTEILE[n] != ZOPF: return true
	return false

# Angaben zum Kopf des Geschlechts (held_klassen.py haare): kopf, haut_bild, haar_bild, haare, baerte; ohne „geschlechter“ wie bisher oben
static func geschlecht_info(g: String) -> Dictionary:
	var gs: Dictionary = lade_info().get("geschlechter", {})
	return gs.get(g.to_upper(), gs.get("M", info))

# Herkunft (Spielsystem 2.0, 870.4) der Wahl als Kennung der Trachten (held-klassen.json herkuenfte): „Jägerkind“ -> „JAEGERKIND“;
# ohne Angabe der Wanderer
static func herkunft(w: Dictionary) -> String:
	var h := String(w.get("herkunft", ""))
	return kennung(h if h != "" else "Wanderer")

static func kennung(h: String) -> String:
	return h.to_upper().replace("Ä", "AE").replace("Ö", "OE").replace("Ü", "UE").replace("ß", "SS")

# Modell der Wahl: Tracht der Herkunft und Geschlecht, z. B. „WACHE_W“; kapuze: ob die Herkunft die Kapuze traegt
static func tracht(w: Dictionary) -> Dictionary:
	if String(w.get("modell", "")) != "":   # 475: eine Person des Dorfs (person)
		return {"modell": String(w["modell"]), "kapuze": bool(w.get("kapuze", false)), "geschlecht": String(w["modell"]).right(1)}
	var h: Dictionary = lade_info().get("herkuenfte", {}).get(herkunft(w), {})
	var g := String((w.get("aussehen", {}) as Dictionary).get("geschlecht", "m")).to_upper()
	return {"modell": "%s_%s" % [String(h.get("tracht", "WACHE")), g], "kapuze": bool(h.get("kapuze", false)), "geschlecht": g}

static func lade_info() -> Dictionary:
	if info.is_empty() and FileAccess.file_exists(INFO):
		var j = JSON.parse_string(FileAccess.get_file_as_string(INFO))
		if j is Dictionary: info = j
	return info

static func da(herkunft_: String = "Wachsoldat", geschlecht := "m") -> bool:
	var t := tracht({"herkunft": herkunft_, "aussehen": {"geschlecht": geschlecht}})
	return lade_info().get("trachten", {}).has(t["modell"]) and FileAccess.file_exists("res://daten/held_%s.bin" % t["modell"]) \
		and FileAccess.file_exists("res://daten/bewegungen.bin")

# Auswahl aus dem Spielstand (870.4: der Held nach BRS)
static func wahl(w: BrsHeld, z: Zustand) -> Dictionary:
	return {"herkunft": w.herkunft if w else "Wanderer", "volk": volk_modell(w.volk) if w else "HUMAN", "aussehen": z.aussehen if z else {},
		"ausruestung": w.ausruestung if w else {}, "koecher_voll": Pfeile.summe(z.koecher, koecher_gruppe(w.waffe() if w else null)) > 0 if z else true,   # K1-120
		"guertel": true}   # K1-033: jeder Held trägt Gürteltasche und Trinkflasche

static func vorgabe(herkunft_: String, geschlecht := "m", volk := "HUMAN") -> Dictionary:
	var v := VORGABE.duplicate()
	var k := kennung(herkunft_)
	v.merge(HERKUNFT_VORGABE.get(k, {}), true)
	if v.has("haar"):   # 867: Name -> Nummer im Volk
		v["haarfarbe"] = haar_nummer(volk, v["haar"])
		v.erase("haar")
	v["geschlecht"] = geschlecht
	if geschlecht == "w":
		v["frisur"] = String(FRAU_FRISUR.get(k, "Hair_Long")); v["bart"] = ""
	return volk_kopf(v, volk)

static func aussehen_voll(a: Dictionary, herkunft_ := "", volk := "HUMAN") -> Dictionary:
	var v := vorgabe(herkunft_, String(a.get("geschlecht", "m")), volk)
	for k in a: v[k] = a[k]
	return volk_kopf(v, volk)

# 416.4: Tempo ohne Gleiten der Bewegung n in der Bewegungsdatei (held-klassen.json; Pakete unter gang.<art>), vor dem Umtakten
static func _eigen(n: String) -> float:
	if n == "Gehen": return float(info.get("gehen_m_je_s", 1.08))
	if n == "Rennen": return float(info.get("rennen_m_je_s", 0.0))
	var g: Dictionary = info.get("gang", {}).get(n.get_slice("_", 1), {})
	return float(g.get(("gehen" if n.begins_with("Gehen") else "rennen") + "_m_je_s", 0.0))

# Zeit der Bewegung mal k (k < 1 schneller); Tritte mit
static func umtakten(an: Animation, k: float) -> void:
	if absf(k - 1.0) < 0.001: return
	for t in an.get_track_count():
		var nk := an.track_get_key_count(t)
		for i in (range(nk - 1, -1, -1) if k > 1.0 else range(nk)): an.track_set_key_time(t, i, an.track_get_key_time(t, i) * k)
	an.length *= k
	if an.has_meta("tritt"): an.set_meta("tritt", (an.get_meta("tritt") as Vector2) * k)
	an.set_meta("takt", k)

# 416.4: Zeit, zu der der rechte und der linke Ballen aufsetzt (erstes Bild unter 2 cm ueber dem Tiefstand nach einem Bild darueber);
# Vector2(-1, -1), wenn ein Fuss nie abhebt
static func tritte(an: Animation, sk: Skeleton3D, raum: Transform3D) -> Vector2:
	var h := renn_hoehen(an, sk, raum)
	var z: Array = h["zeit"]
	var r := Vector2(-1, -1)
	for s in 2:
		var y: Array = h["r" if s == 0 else "l"]
		var tief: float = y.min()
		var n := y.size() - 1   # letztes Bild = erstes (Schleife)
		for i in n:
			if y[i] < tief + 0.02 and y[(i - 1 + n) % n] >= tief + 0.02:
				if s == 0: r.x = z[i]
				else: r.y = z[i]
				break
	return r if r.x >= 0.0 and r.y >= 0.0 else Vector2(-1, -1)

# Die Figur: Wurzel des glb mit AnimationPlayer „AnimationPlayer“ (Stehen, Gehen, Rennen, Stehen_2, Stehen_3, …); mats bekommt die
# Toon-Materialien (held.gd: fill, Nacht). Ergebnis in meta: „gehen_m_je_s“, „rennen_m_je_s“, „faust_L“ (Knochen, Griff, Achse)
# 463 (Chef 01.11., 20:3x „Umhang … durchschimmert“, Robe): Rueckseiten und Aermel in der Tiefe zurueck, Werte nach pruef_flecken RUECK
const RUECK := 0.04   # Laeufe 41427986678, 41449210697: mit Unterlagen weg (kauf_kleid UNTER_WEG) Wache Mann 11404 -> 5831, Frau 14284 -> 4788 Flecken
const NACH := 0.0
static func baue(w: Dictionary, mats: Array) -> Node3D:
	var fertig := bool(w.get("fertig", false))
	var k := String(w.get("herkunft", ""))   # leer (Leute des Dorfs mit „modell“): ohne Beispielkopf
	var a := aussehen_voll(w.get("aussehen", {}), k, String(w.get("volk", "HUMAN")))
	var t := tracht({"herkunft": k, "aussehen": a, "modell": w.get("modell", ""), "kapuze": w.get("kapuze", false)})
	if not FileAccess.file_exists("res://daten/held_%s.bin" % t["modell"]) or not FileAccess.file_exists("res://daten/bewegungen.bin"): return null
	if String(w.get("modell", "")) == "": t["modell"] = volk_tracht(String(w.get("volk", "HUMAN")), String(t["modell"]))   # 431
	var m := ModellSpeicher.kopie("res://daten/held_%s.bin" % t["modell"])   # 1270.2: einmal je Spielstart gebaut, danach Kopie
	if m == null: return null
	bilder_vom_menschen(m, String(t["modell"]))   # 431: Volksmodelle ohne eigene Bilder
	m.name = "Held_" + herkunft(w)
	m.set_meta("tracht", t["modell"])
	if not fertig: kapuze(m, t["kapuze"])
	var kl := kleide(m, w, String(t["modell"]))   # 431h: was in den Plaetzen steht; Kapuze nur mit Stueck auf dem Kopf
	if kl.has("kapuze"): t["kapuze"] = kl["kapuze"]
	if kl.has("helm") and String(a.get("helm", "")) == "": a["helm"] = kl["helm"]   # 2029 Teil 2: Gegenstand mit starrem Helm (helmet)
	if String(a.get("helm", "")) != "": t["kapuze"] = true   # 2029: starrer Helm (KOPFTEILE) deckt das Haar wie KNIGHT_HELM
	Messung.teil("Kleiden")   # 2086
	if t["kapuze"]: a["frisur"] = ""   # langes Haar unter der Kapuze verborgen (Archiv 376.1)
	if String(a.get("helm", "")) != "": nacken_unter_helm(a)
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	if sk == null:   # 680: Datei ohne Skelett (verschluesselt ohne Schluessel, beschaedigt): nichts liegen lassen, alte Figur
		m.free()
		return null
	sk.set_meta("koecher_voll", bool(w.get("koecher_voll", true)))   # K1-120
	if "--ohneheben" not in OS.get_cmdline_user_args(): sk.add_child(FigurenProbe.KopfHeben.new())   # UAL senkt den Kopf (Helfer 20:2x)
	haltung(sk, String(w.get("volk", "HUMAN")), String(t["modell"]))
	var umhang := bool(kl.get("umhang", false)) and Umhang.an(m, sk, String(t["modell"]), String(kl.get("schnitt", "")))   # Rücken-Umhang (umhang.gd), nach Haltung und KopfHeben
	Gebiet.male(m, null, 2, mats)
	for x in mats:   # 463: Kleidung geschlossen (Innenseiten und Aermel verlieren in der Tiefe; toon.gdshader rueck, nach)
		(x as ShaderMaterial).set_shader_parameter("rueck", RUECK)
		(x as ShaderMaterial).set_shader_parameter("nach", NACH)
		(x as ShaderMaterial).set_shader_parameter("innen_hell", 1.0)   # 2131: Innenseite der Kleidung in Stofffarbe (toon.gdshader)
	if umhang: Umhang.faerbe(sk, String(kl.get("stoff", "")))
	Messung.teil("Haltung, Stoffe")
	if not fertig:
		haare(m, sk, String(t["modell"]), a, mats)
		Messung.teil("Haare")
		form(m, String(a["form"]))
		statur(m, String(a.get("statur", "normal")))
		toene(m, a, String(w.get("volk", "HUMAN")))
		Messung.teil("Form, Töne")
	var f := bewegungen(m, sk, String(w.get("rennen", RENNEN)), String(w.get("waffen_rennen", WAFFEN_RENNEN)))
	m.set_meta("massstab", f)                 # Figur gegen die Bewegungsdatei (Becken)
	m.set_meta("gehen_m_je_s", TAKT_GEHEN)   # 416.4: umgetaktet (bewegungen)
	m.set_meta("rennen_m_je_s", TAKT_RENNEN if float(info.get("rennen_m_je_s", 0.0)) > 0.01 else 0.0)
	m.set_meta("faust_L", faust(sk, "l"))
	Messung.teil("Bew. Rest")
	bewaffne(m, sk, w.get("ausruestung", {}))
	Guertel.an(m, sk, w, mats)   # K1-033: Tasche und Flasche, nur der Held („guertel“)
	# 1140 (Chef 13.11., 14:26: Fackel ausgerüstet, im Menü nicht am Helden): mit „fackel_zeigen“ (Ausrüstung, Drehteller) hält die
	# Figur eine Fackel aus der Nebenhand in der linken Faust wie in der Welt (fackel.gd), steht in „Stehen_Fackel“; die Welt (held.gd)
	# baut ihre eigene, darum nur auf Wunsch. Ohne Licht: die Szene des Menüs bleibt, wie sie ist, die Flamme leuchtet selbst
	if fackel_in_hand(w):
		var fa: Dictionary = m.get_meta("faust_L")
		if fa.has("knochen"):
			var fk := Fackel.an(sk, String(fa["knochen"]), fa["griff"], fa["achse"], m)
			fk.selbst = true
			fk.kraft = 0.0
			fk.licht.visible = false
			m.set_meta("stehen", "Stehen_Fackel")
			var arm := Fackelarm.an(sk, fk, m)
			if arm: arm.oben = true; arm.lage = "menue"   # Gesicht und Brust frei
	# 417 Runde 4: mit Paketbewegung („gang“) Tempo ohne Gleiten aus held-klassen.json gang.<art> (held_klassen.py)
	var g: Dictionary = info.get("gang", {}).get(String(m.get_meta("gang", "")), {})
	if not g.is_empty():
		m.set_meta("gang_gehen_m_je_s", TAKT_GEHEN if float(g.get("gehen_m_je_s", 0.0)) > 0.01 else 0.0)
		m.set_meta("gang_rennen_m_je_s", TAKT_RENNEN if float(g.get("rennen_m_je_s", 0.0)) > 0.01 else 0.0)
	Messung.teil("Waffe, Rest")
	return m

# 431 (Chef 12.11., 17:37 „431 jetzt“): der Held auf dem Koerper seines Volkes (held_klassen.py VOELKER, held_voelker.py):
# held_<VOLK>_<TRACHT>_<G>.bin, Eintrag wie die Tracht des Menschen in held-klassen.json trachten (dazu „volk“, „bilder_von“); fehlt
# das Modell (Bau ohne Kaufmodelle, Volk gescheitert), traegt der Held den Menschenkoerper wie bisher
static var ohne_volk := false   # Vergleichsbild alt (tests/voelker_bild_431.gd): Menschenkoerper wie vor 431
static func volk_tracht(volk: String, modell: String) -> String:
	var vm := "%s_%s" % [volk_modell(volk), modell]
	if ohne_volk or volk_modell(volk) == "HUMAN" or not lade_info().get("trachten", {}).has(vm) or not FileAccess.file_exists("res://daten/held_%s.bin" % vm):
		return modell
	return vm

# 431: Haltung des Volkes (LISTE-FIGUREN.md „Völker“ Punkt 5, abgenommen 02.11. mit VoelkerProbe.HALTUNG), nur am Volkskoerper; vor
# KopfHeben (der Kopf hebt sich danach auf die neue Brust)
static func haltung(sk: Skeleton3D, volk: String, modell: String) -> void:
	if not lade_info().get("trachten", {}).get(modell, {}).has("volk"): return
	var name := String(VOLK_MODELL.find_key(volk_modell(volk)))
	if not VoelkerProbe.HALTUNG.has(name): return
	var hm := VoelkerProbe.Haltung.new()
	hm.name = "Haltung"
	hm.liste = VoelkerProbe.HALTUNG[name]
	sk.add_child(hm)
	sk.move_child(hm, 0)

# 431: Abbildung G des Knochens bn (Raum des Menschen -> Raum des Volkes, held-klassen.json voelker.<VOLK>.<G>.G); ohne: Einheit
static func volk_G(modell: String, bn: String) -> Transform3D:
	var tr: Dictionary = lade_info().get("trachten", {}).get(modell, {})
	if not tr.has("volk"): return Transform3D.IDENTITY
	var l: Array = info.get("voelker", {}).get(String(tr["volk"]), {}).get(String(tr.get("geschlecht", "M")), {}).get("G", {}).get(bn, [])
	if l.size() != 12: return Transform3D.IDENTITY
	return Transform3D(Basis(Vector3(l[0], l[4], l[8]), Vector3(l[1], l[5], l[9]), Vector3(l[2], l[6], l[10])), Vector3(l[3], l[7], l[11]))

# 431: die Volksmodelle tragen die Bilder der Kleidung nicht selbst (App-Groesse); sie kommen aus dem Modell des Menschen („bilder_von“),
# je Material nach Namen. Die Vorlage im ModellSpeicher bekommt sie einmal, jede Kopie teilt sie
static var bilder_vorrat := {}
static func bilder_vom_menschen(m: Node3D, modell: String) -> void:
	var von := String(lade_info().get("trachten", {}).get(modell, {}).get("bilder_von", ""))
	if von == "": return
	if not bilder_vorrat.has(von):
		var d := {}
		var h := ModellSpeicher.kopie("res://daten/held_%s.bin" % von)
		if h:
			for mi in h.find_children("*", "MeshInstance3D", true, false):
				var me := (mi as MeshInstance3D).mesh
				for i in me.get_surface_count():
					var s := me.surface_get_material(i) as BaseMaterial3D
					if s and s.albedo_texture: d[String(s.resource_name)] = s.albedo_texture
			h.free()
		bilder_vorrat[von] = d
	var bv: Dictionary = bilder_vorrat[von]
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var me := (mi as MeshInstance3D).mesh
		for i in me.get_surface_count():
			var s := me.surface_get_material(i) as BaseMaterial3D
			if s and s.albedo_texture == null and bv.has(String(s.resource_name)): s.albedo_texture = bv[String(s.resource_name)]

## 1140: zeigt die Figur eine Fackel? Nur mit „fackel_zeigen“ und einer Fackel (Grundform der Art LIGHT) in der Nebenhand
static func fackel_in_hand(w: Dictionary) -> bool:
	var neben = w.get("ausruestung", {}).get("OFF_HAND")
	return bool(w.get("fackel_zeigen", false)) and neben is Dictionary \
		and String(Beute.grundform(String(neben.get("base", ""))).get("art", "")) == "LIGHT"

# Transform des Knotens n im Raum der Wurzel m (ohne Baum: Figur noch nicht eingehaengt)
static func im_raum(m: Node, n: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var x := n
	while x != null and x != m:
		if x is Node3D: t = (x as Node3D).transform * t
		x = x.get_parent()
	return t

# ---------------------------------------------------------------- Bewegungen (UAL, nur Drehungen; Becken im Verhaeltnis der Beckenhoehe)
# 2086 (c) (leute_laden_2086, Stand 76ce496d5: Bewegungen 50–65 ms je Person, davon Tempo messen 26–34): alle Kaufpersonen eines
# Geschlechts haben dasselbe Skelett (Ruhelagen gleich, 13 Personen geprüft); die Bewegungen hängen nur am Skelett, dem Pfad zu ihm,
# seiner Lage in der Figur, Art und Waffenrennen. Darum einmal je solcher Kennung gebaut (_bewegungen_bau, wie bisher) und als
# Vorlage gehalten; jede Figur bekommt eigene Kopien (Figuren bauen ihre Bewegungen um). BEWEGUNGEN_TEILEN=0 baut jedes Mal neu.
static var bew_vorlagen := {}             # Kennung -> [f, AnimationLibrary]
static func bewegungen(m: Node3D, sk: Skeleton3D, art := RENNEN, waffen_rennen := WAFFEN_RENNEN) -> float:
	Messung.teil("Bew. Rest")
	var pfad := String(m.get_path_to(sk)) if sk.is_inside_tree() else str(_pfad(m, sk))
	var k := "%s|%s|%s|%s|%s|%s|%s|%s" % [skelett_kennung(sk), pfad, im_raum(m, sk), art, waffen_rennen, "--takt_alt" in OS.get_cmdline_user_args(),
		gang_volk_modell(String(m.get_meta("tracht", ""))), sammel_haltung_modell(String(m.get_meta("tracht", "")))]
	m.set_meta("bew_kennung", k)
	var teilen := OS.get_environment("BEWEGUNGEN_TEILEN") != "0"
	if not teilen or not bew_vorlagen.has(k):
		var neu := _bewegungen_bau(m, sk, art, waffen_rennen)
		if not teilen:
			_spieler(m, neu[1])
			return neu[0]
		bew_vorlagen[k] = neu
	var vl: Array = bew_vorlagen[k]
	var lib := AnimationLibrary.new()
	for n in (vl[1] as AnimationLibrary).get_animation_list(): lib.add_animation(n, (vl[1] as AnimationLibrary).get_animation(n).duplicate(true))
	Messung.teil("Bew. kopieren")
	_spieler(m, lib)
	return vl[0]

static func _spieler(m: Node3D, lib: AnimationLibrary) -> void:
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	m.add_child(ap)
	ap.root_node = NodePath("..")
	ap.add_animation_library("", lib)

## 2086: Kennung eines Skeletts (Namen und Ruhelagen aller Knochen)
static func skelett_kennung(sk: Skeleton3D) -> String:
	var t := PackedStringArray()
	for b in sk.get_bone_count(): t.append("%s %s %d" % [sk.get_bone_name(b), sk.get_bone_rest(b), sk.get_bone_parent(b)])
	return "|".join(t).md5_text()

# Chef 10.12., 06:12 (Zwerg: „bei Gehen wirkte das schon sehr staksig“): der Zwerg läuft so schnell wie der Mensch, mit Beinen von gut
# halber Länge; umgetaktet auf das Spieltempo macht er darum fast doppelt so viele Schritte je Sekunde (gang_mess_volk). Fassungen in
# werte.json „gang_volk“.<Volk>.<Fassung>, gewählt mit „wahl“ (Vorgabe heute): „weit“ = der Oberschenkel schwingt um so viel weiter
# (schritt_weiten: längerer Schritt, weniger Schritte), „tempo“ = so viel vom Tempo unterwegs (held.gd volk_tempo)
static var zwerg_gang := ""              # Film und Test: übersteuert „wahl“
static func gang_volk(volk_name: String) -> Dictionary:
	var gv: Dictionary = BrsHeld.lade().get("gang_volk", {}).get(volk_name, {})
	return gv.get(zwerg_gang if zwerg_gang != "" else String(gv.get("wahl", "heute")), {})

static func gang_volk_modell(modell: String) -> Dictionary:
	var tr: Dictionary = lade_info().get("trachten", {}).get(modell, {})
	return gang_volk(String(tr["volk"])) if tr.has("volk") else {}

## Oberschenkel schwingen k-mal so weit um ihre mittlere Lage; das Becken gleicht je Bild aus, was der tiefere Ballen dadurch steigt
## oder sinkt (der Standfuß bleibt am Boden, der Flug im Rennen so hoch wie vorher)
static func schritt_weiten(an: Animation, sk: Skeleton3D, raum: Transform3D, k: float) -> void:
	var sp := _spuren(an)
	if not sp.get("pelvis", {}).has("pos"): return
	var vor := an.duplicate(true) as Animation
	for bn in ["thigh_l", "thigh_r"]:
		if not sp.get(bn, {}).has("rot"): return
		var t: int = sp[bn]["rot"]
		var n := an.track_get_key_count(t)
		var q0 := an.track_get_key_value(t, 0) as Quaternion
		var sum := Vector4.ZERO
		for i in n:
			var q := an.track_get_key_value(t, i) as Quaternion
			if q.dot(q0) < 0.0: q = -q
			sum += Vector4(q.x, q.y, q.z, q.w)
		var mitte := Quaternion(sum.x, sum.y, sum.z, sum.w).normalized()
		for i in n:
			var d := (mitte.inverse() * (an.track_get_key_value(t, i) as Quaternion)).normalized()
			if d.w < 0.0: d = -d
			var w := d.get_angle()
			an.track_set_key_value(t, i, (mitte * Quaternion(d.get_axis().normalized(), w * k)).normalized() if w > 0.0001 else mitte * d)
	var pe := sk.find_bone("pelvis")
	var bl := sk.find_bone("ball_l"); var br := sk.find_bone("ball_r")
	if bl < 0 or br < 0: bl = sk.find_bone("foot_l"); br = sk.find_bone("foot_r")
	var eltern := sk.get_bone_parent(pe)
	var st: int = sp["pelvis"]["pos"]
	for i in an.track_get_key_count(st):
		var t := an.track_get_key_time(st, i)
		var h0 := minf(knochen_lage(vor, sp, sk, raum, bl, t).origin.y, knochen_lage(vor, sp, sk, raum, br, t).origin.y)
		var h1 := minf(knochen_lage(an, sp, sk, raum, bl, t).origin.y, knochen_lage(an, sp, sk, raum, br, t).origin.y)
		var b := knochen_lage(vor, sp, sk, raum, eltern, t).basis if eltern >= 0 else raum.basis
		an.track_set_key_value(st, i, (an.track_get_key_value(st, i) as Vector3) + b.inverse() * Vector3(0, h0 - h1, 0))

# Mainz 23.12. (Bello 21:50; Chef: beim Sammeln ist die Hand nicht am Ding): der Zwerg hat kurze Beine und Arme in Menschenlänge, die
# Rumpfbeuge der Kaufbewegung drückt seine Hand beim Pflücken gut 17 cm in den Boden, beim Aufheben tritt seine Fußspitze 7–10 cm hinein
# (tests/sammeln_hand_568.gd). Je Volk und Bewegung Schritte in werte.json „sammeln_haltung“ (beuge_daempfen); andere Völker ohne Eintrag
const SAMMEL_HAND := ["hand_r", "index_01_r", "index_02_r", "index_03_r", "index_04_leaf_r", "middle_01_r", "middle_02_r", "middle_03_r",
	"middle_04_leaf_r", "ring_01_r", "ring_02_r", "ring_03_r", "ring_04_leaf_r", "pinky_01_r", "pinky_02_r", "pinky_03_r", "pinky_04_leaf_r",
	"thumb_01_r", "thumb_02_r", "thumb_03_r", "thumb_04_leaf_r"]
const SAMMEL_FUSS := ["ball_leaf_l", "ball_leaf_r"]
static func sammel_haltung() -> Dictionary: return BrsHeld.lade().get("sammeln_haltung", {})
static func sammel_haltung_modell(modell: String) -> Dictionary:
	var tr: Dictionary = lade_info().get("trachten", {}).get(modell, {})
	return sammel_haltung().get(String(tr["volk"]), {}) if tr.has("volk") else {}

## Die Drehung der Knochen schritt.knochen weicht nur k-mal so weit vom ersten Bild ab (k so groß wie möglich, 1 = Kaufbewegung), bis
## schritt.messen (hand: tiefste Fingerspitze rechts über dem Boden; fuss: Fußspitzen gegenüber dem ersten Bild) nirgends unter
## schritt.min_m liegt. Das erste Bild bleibt, wie es ist (Überblendung aus dem Stehen). Gibt k zurück
static func beuge_daempfen(an: Animation, sk: Skeleton3D, raum: Transform3D, schritt: Dictionary) -> float:
	var sp := _spuren(an)
	var spuren := []   # [Spur, Drehungen der Kaufbewegung]
	for bn in schritt.get("knochen", []):
		if not sp.get(String(bn), {}).has("rot"): continue
		var t: int = sp[String(bn)]["rot"]
		var w := []
		for i in an.track_get_key_count(t): w.append(an.track_get_key_value(t, i))
		spuren.append([t, w])
	var fuss := String(schritt.get("messen", "")) == "fuss"
	var punkte := []
	for bn in (SAMMEL_FUSS if fuss else SAMMEL_HAND):
		if sk.find_bone(bn) >= 0: punkte.append(sk.find_bone(bn))
	if spuren.is_empty() or punkte.is_empty(): return 1.0
	var sh := sammel_haltung()
	var dt := 1.0 / float(sh.get("proben_je_s", 30))
	var null_y := {}
	for b in punkte: null_y[b] = knochen_lage(an, sp, sk, raum, b, 0.0).origin.y if fuss else 0.0
	var tief := func() -> float:
		var y := INF
		var t := 0.0
		while t <= an.length + dt * 0.5:
			for b in punkte: y = minf(y, knochen_lage(an, sp, sk, raum, b, minf(t, an.length)).origin.y - float(null_y[b]))
			t += dt
		return y
	var setze := func(k: float) -> void:
		for s in spuren:
			var w: Array = s[1]
			for i in w.size(): an.track_set_key_value(s[0], i, (w[0] as Quaternion).slerp(w[i] as Quaternion, k))
	var min_m := float(schritt.get("min_m", 0.0))
	if tief.call() >= min_m: return 1.0
	var lo := 0.0
	var hi := 1.0
	for i in int(sh.get("teilungen", 12)):
		var k := (lo + hi) * 0.5
		setze.call(k)
		if tief.call() >= min_m: lo = k
		else: hi = k
	setze.call(lo)
	return lo

## Je Bild der Spur des Fußes schritt.knochen (Name -> Spitze): liegt die Spitze tiefer als schritt.min_m gegenüber dem ersten Bild,
## kippt der Fuß im Knöchel um so viel nach oben, dass sie dort liegt (Suche in schritt.teilungen Schritten bis zur halben Drehung).
## Gibt den größten Winkel zurück (Grad)
static func fuss_kippen(an: Animation, sk: Skeleton3D, raum: Transform3D, schritt: Dictionary) -> float:
	var sp := _spuren(an)
	var groesst := 0.0
	var paare: Dictionary = schritt.get("knochen", {})
	for fn in paare:
		var fb := sk.find_bone(String(fn)); var tb := sk.find_bone(String(paare[fn]))
		if fb < 0 or tb < 0 or not sp.get(String(fn), {}).has("rot"): continue
		var tr: int = sp[String(fn)]["rot"]
		var null_y := knochen_lage(an, sp, sk, raum, tb, 0.0).origin.y
		var soll := null_y + float(schritt.get("min_m", 0.0))
		var eltern := sk.get_bone_parent(fb)
		for i in an.track_get_key_count(tr):
			var t := an.track_get_key_time(tr, i)
			var g := knochen_lage(an, sp, sk, raum, fb, t)
			var spitze := knochen_lage(an, sp, sk, raum, tb, t).origin
			if spitze.y >= soll: continue
			var v := spitze - g.origin
			var achse := v.cross(Vector3.UP)
			if achse.length() < 1e-6: continue
			achse = achse.normalized()
			var lo := 0.0
			var hi := PI * 0.5
			for k in int(sammel_haltung().get("teilungen", 12)):
				var w := (lo + hi) * 0.5
				if (g.origin + v.rotated(achse, w)).y >= soll: hi = w
				else: lo = w
			var pg := knochen_lage(an, sp, sk, raum, eltern, t).basis if eltern >= 0 else raum.basis
			var neu := (pg.orthonormalized().inverse() * Basis(achse, hi) * g.basis.orthonormalized()).get_rotation_quaternion()
			an.track_set_key_value(tr, i, neu)
			groesst = maxf(groesst, rad_to_deg(hi))
	return groesst

static func _bewegungen_bau(m: Node3D, sk: Skeleton3D, art: String, waffen_rennen: String) -> Array:
	var weit := float(gang_volk_modell(String(m.get_meta("tracht", ""))).get("weit", 1.0))
	var sammel := sammel_haltung_modell(String(m.get_meta("tracht", "")))
	if bew_lib == null:
		var sc := Gebiet.lade_glb("res://daten/bewegungen.bin")
		var ap0 := Gebiet.finde(sc, "AnimationPlayer") as AnimationPlayer
		var sk0 := Gebiet.finde(sc, "Skeleton3D") as Skeleton3D
		bew_becken = maxf(0.01, sk0.get_bone_rest(sk0.find_bone("pelvis")).origin.length())
		bew_lib = AnimationLibrary.new()
		for n in ap0.get_animation_list(): bew_lib.add_animation(n, ap0.get_animation(n).duplicate(true))
		if FileAccess.file_exists(SCHLEICH_BEW):
			var scs := Gebiet.lade_glb(SCHLEICH_BEW)
			var aps := Gebiet.finde(scs, "AnimationPlayer") as AnimationPlayer
			for n in aps.get_animation_list(): bew_lib.add_animation(n, aps.get_animation(n).duplicate(true))
			scs.free()
		bew_raum = im_raum(sc, sk0)
		sk0.get_parent().remove_child(sk0)
		bew_sk = sk0
		sc.free()
		Messung.teil("Bew. Datei (einmal)")
	if not RENNEN_ARTEN.has(art): art = RENNEN
	if art != "heute" and not renn_lib.has(art) and bew_lib.has_animation("Rennen"):
		var o: Dictionary = RENNEN_ARTEN[art]
		renn_lib[art] = rennen_umformen(bew_lib.get_animation("Rennen"), bew_sk, bew_raum, float(o.get("flug", 1.0)), float(o.get("hub", 1.0)))
	var f := sk.get_bone_rest(sk.find_bone("pelvis")).origin.length() / bew_becken
	var lib := AnimationLibrary.new()
	var pfad := String(m.get_path_to(sk)) if sk.is_inside_tree() else str(_pfad(m, sk))
	for n in bew_lib.get_animation_list():
		var mix: bool = waffen_rennen == "A" and n.begins_with("Rennen_") and renn_lib.has(art) and info.get("gang", {}).has(n.get_slice("_", 1))   # 417: Beine und Rumpf aus Rennen A
		var gmix: bool = waffen_gehen == "A" and n.begins_with("Gehen_") and bew_lib.has_animation("Gehen") and info.get("gang", {}).has(n.get_slice("_", 1))   # 1619
		var mk := "%s|%s" % [n, art]
		if gmix: mk = n + "|gehenA"
		if mix and not renn_lib.has(mk): renn_lib[mk] = rennen_mischen(renn_lib[art], bew_lib.get_animation(n), bew_sk, bew_raum)
		if gmix and not renn_lib.has(mk): renn_lib[mk] = rennen_mischen(bew_lib.get_animation("Gehen"), bew_lib.get_animation(n), bew_sk, bew_raum)
		var quelle: Animation = renn_lib[mk] if mix or gmix else (renn_lib[art] if n == "Rennen" and renn_lib.has(art) else bew_lib.get_animation(n))
		var an := quelle.duplicate(true) as Animation
		for t in range(an.get_track_count() - 1, -1, -1):
			var bn := String(an.track_get_path(t)).get_slice(":", 1)
			an.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
			var ty := an.track_get_type(t)
			if ty == Animation.TYPE_SCALE_3D or (ty == Animation.TYPE_POSITION_3D and bn not in ["pelvis", "root"]) or sk.find_bone(bn) < 0:
				an.remove_track(t)
			elif ty == Animation.TYPE_POSITION_3D:
				for i in an.track_get_key_count(t): an.track_set_key_value(t, i, an.track_get_key_value(t, i) * f)
		if n in SCHLEIFEN or n.begins_with("Gehen_") or n.begins_with("Rennen_"): an.loop_mode = Animation.LOOP_LINEAR   # 417 Pakete
		if sammel.has(n):   # Mainz 23.12.: Sammelbewegung des Volkes (beuge_daempfen)
			var ks := []
			for s in sammel[n]: ks.append(fuss_kippen(an, sk, im_raum(m, sk), s) if String(s.get("art", "")) == "kippen" else beuge_daempfen(an, sk, im_raum(m, sk), s))
			an.set_meta("sammel_k", ks)
		if weit != 1.0 and (n == "Gehen" or n == "Rennen" or n.begins_with("Gehen_") or n.begins_with("Rennen_") or n in RICHTUNG_NEU):
			schritt_weiten(an, sk, im_raum(m, sk), weit)
		if n == "Gehen" or n == "Rennen" or n.begins_with("Gehen_") or n.begins_with("Rennen_"):   # 416.4: Tritte fuer Held.wechsel
			var key := n + "|" + (art if n == "Rennen" or mix else "") + ("|A" if mix else "") + ("|GA" if gmix else "")
			if not tritt_cache.has(key): tritt_cache[key] = tritte(quelle, bew_sk, bew_raum)
			if tritt_cache[key].x >= 0.0: an.set_meta("tritt", tritt_cache[key])
			# 416.4 Nachmessung (Lauf 41317137978): ein speed_scale fuer beide Bewegungen der Ueberblendung; Gehen (1,0 m/s) und Rennen
			# (5,5 m/s) lagen 5,5-fach auseinander, im Wechsel lief das Rennen 2,9-fach (Beine 40-67 Grad je Bild). Umgetaktet auf das
			# Spieltempo (TAKT_*), dann laufen beide bei speed_scale 1 ohne Gleiten und liegen nur 2-fach auseinander
			# 417 (Pruefer Film 00:53: „Rennen: Fuss 17-28 % langsamer als der Boden, rutscht (alle vier)“): das Tempo der Quelle (held_klassen.py,
			# am UAL-Geruest, 3 cm Toleranz, Bilder) mal Beckenverhaeltnis f traf den Kaufkoerper nicht; jetzt am Skelett dieser Figur gemessen
			# (stand_tempo: Standfuss am Ballen, 120 Proben je Umlauf), Quelle nur, wenn dort nichts messbar ist. „--takt_alt“: wie vorher
			var v0 := _eigen("Rennen" if mix else ("Gehen" if gmix else n)) * f
			var v := v0
			if v0 > 0.01 and "--takt_alt" not in OS.get_cmdline_user_args():
				var tk := "%s|%s|%s|%.4f|%.4f|%s|%.3f" % [n, art, m.get_meta("tracht", ""), f, _beinlaenge(sk), str(mix) + str(gmix), weit]
				Messung.teil("Bew. kopieren")
				if not stand_cache.has(tk): stand_cache[tk] = stand_tempo(an, sk, im_raum(m, sk))
				Messung.teil("Bew. Tempo messen")
				if float(stand_cache[tk]) > 0.01: v = float(stand_cache[tk])
			an.set_meta("v_quelle", v0); an.set_meta("v_figur", v)
			var ziel: float = TAKT_RENNEN if n.begins_with("Rennen") else TAKT_GEHEN
			if v > 0.01: umtakten(an, v / ziel)
		if n in RICHTUNG_NEU or n == SCHLEICH_GANG:   # 1589.3: Tempo und Richtung ohne Gleiten an dieser Figur, nicht umgetaktet (Schrittfolge der Quelle)
			var rk := "%s|%s|%.4f|%.4f|%.3f" % [n, m.get_meta("tracht", ""), f, _beinlaenge(sk), weit]
			Messung.teil("Bew. kopieren")
			if not stand_cache.has(rk): stand_cache[rk] = stand_vektor(an, sk, im_raum(m, sk))
			var sv: Vector2 = stand_cache[rk]
			var v := gleich_takten(an, sk, im_raum(m, sk), sv.normalized(), 120, n == SCHLEICH_GANG) if sv.length() > 0.01 else 0.0
			Messung.teil("Bew. Tempo messen")
			an.set_meta("m_je_s", v)
			an.set_meta("grad", rad_to_deg(atan2(sv.x, sv.y)))
			if n == SCHLEICH_GANG:   # halber Umlauf (Stehen_Schleichen_R) nach dem Umlegen der Zeit
				for t in an.get_track_count():
					if an.track_get_key_count(t) > 2:
						an.set_meta("halb", an.track_get_key_time(t, an.track_get_key_count(t) / 2))
						break
		lib.add_animation(n, an)
	Messung.teil("Bew. kopieren")
	ruhe_spuren(lib, sk)
	return [f, lib]

# 417 (Pruefer Film 03:39: bei 1,0 s schnellt die Figur aus etwa 40 Grad gebueckt auf; Lauf 41387533240): der AnimationPlayer mischt
# nicht deterministisch, ein Knochen ohne Spur in der laufenden Bewegung behaelt die Pose der vorigen. Die Pakete richten im Gehen und
# Rennen spine_01 auf (waffengang.py AUFRICHTEN), Stehen hat dort keine Spur: nach dem Rennen stand die Brust 29-45 Grad vor, bis das
# Gehen sie setzte (Sprung -19 bis -33 Grad in einem Bild); im Spiel ebenso beim Halt aus dem Rennen. Darum bekommt jede Bewegung jede
# Drehspur, die eine andere hat, mit der Ruhelage dieses Skeletts (so wie ohne die fehlende Spur frisch gezeichnet)
static func ruhe_spuren(lib: AnimationLibrary, sk: Skeleton3D) -> void:
	var alle := {}
	for n in lib.get_animation_list():
		if n.ends_with("_Schleichen") or n.ends_with("_Schleichen_R"): continue   # sonst neigte sich jede Figur, auch im Kampf (schleich_spuren)
		var an := lib.get_animation(n)
		for t in an.get_track_count():
			var ty := an.track_get_type(t)
			if ty == Animation.TYPE_ROTATION_3D: alle[an.track_get_path(t)] = true   # Becken (Lage) setzen Kampf und Rennen selbst
	for n in lib.get_animation_list():
		var an := lib.get_animation(n)
		for k in alle:
			if an.find_track(k, Animation.TYPE_ROTATION_3D) >= 0: continue
			var b := sk.find_bone(String(k).get_slice(":", 1))
			if b < 0: continue
			var t := an.add_track(Animation.TYPE_ROTATION_3D)
			an.track_set_path(t, k)
			an.rotation_track_insert_key(t, 0.0, sk.get_bone_rest(b).basis.get_rotation_quaternion())

## Nur für den Helden auf der Karte: was allein das Schleichen dreht (spine_01), hält jede andere Bewegung in der Haltung, die das frisch
## gebaute Skelett [sk] hat; sonst bliebe er nach dem Schleichen gebeugt. Nicht die Ruhelage: die liegt dort 11 Grad daneben, und der
## Magier stand damit auch im Kampf schief (arkan_993, Fund 28.12.)
static func schleich_spuren(ap: AnimationPlayer, sk: Skeleton3D) -> void:
	if not ap.has_animation(SCHLEICH_GANG): return
	var gang := ap.get_animation(SCHLEICH_GANG)
	for i in gang.get_track_count():
		if gang.track_get_type(i) != Animation.TYPE_ROTATION_3D: continue
		var k := gang.track_get_path(i)
		var b := sk.find_bone(String(k).get_slice(":", 1))
		if b < 0: continue
		for n in ap.get_animation_list():
			var an := ap.get_animation(n)
			if an.find_track(k, Animation.TYPE_ROTATION_3D) >= 0: continue
			var t := an.add_track(Animation.TYPE_ROTATION_3D)
			an.track_set_path(t, k)
			an.rotation_track_insert_key(t, 0.0, sk.get_bone_pose_rotation(b))

## Trinken im geduckten Stand, je Stand eine Bewegung SCHLEICH_TRINKEN + Stand: der Stand trägt Beine und Becken, TRINK_OBEN kommt aus Ruhe_Trinken
const SCHLEICH_TRINKEN := "Trinken_"
const TRINK_OBEN := ["spine_02", "spine_03", "neck_01", "Head"]   # dazu der rechte Arm (…_r über dem Becken)
const BEINE := ["thigh", "calf", "foot", "ball"]
static func schleich_trinken(ap: AnimationPlayer, staende: Array) -> void:
	if not ap.has_animation("Ruhe_Trinken"): return
	var trinken := ap.get_animation("Ruhe_Trinken")
	for st: String in staende:
		if not ap.has_animation(st): continue
		var an := ap.get_animation(st).duplicate(true) as Animation
		an.loop_mode = Animation.LOOP_NONE
		an.length = trinken.length
		for t in trinken.get_track_count():
			var k := trinken.track_get_path(t)
			var bn := String(k).get_slice(":", 1)
			if not (bn in TRINK_OBEN or bn.ends_with("_r") and bn.get_slice("_", 0) not in BEINE): continue
			var alt := an.find_track(k, trinken.track_get_type(t))
			if alt >= 0: an.remove_track(alt)
			trinken.copy_track(t, an)
		ap.get_animation_library("").add_animation(SCHLEICH_TRINKEN + st, an)

static func _pfad(m: Node, n: Node) -> NodePath:
	var teile: PackedStringArray = []
	var x := n
	while x != null and x != m:
		teile.insert(0, String(x.name))
		x = x.get_parent()
	return NodePath("/".join(teile))

# ---------------------------------------------------------------- Kopf: Form, Haar, Bart, Farben
static func form(m: Node3D, f: String) -> void:
	_schluessel(m, formen(), f)

# Statur (376.1): Formschluessel „statur_schlank“, „statur_kraeftig“ an jedem Netz (held_klassen.py statur); „normal“: keiner
static func statur(m: Node3D, s: String) -> void:
	_schluessel(m, STATUREN.map(func(x): return "statur_" + x), "statur_" + s)

# aus der Gruppe namen genau den Schluessel n an, die anderen der Gruppe aus (andere Schluessel bleiben)
static func _schluessel(m: Node3D, namen: Array, n: String) -> void:
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var me := (mi as MeshInstance3D).mesh as ArrayMesh
		if me == null: continue
		for i in me.get_blend_shape_count():
			var bn := String(me.get_blend_shape_name(i))
			if bn in namen: (mi as MeshInstance3D).set_blend_shape_value(i, 1.0 if bn == n else 0.0)

# 431h A (Chef 16.11., 10:08, Archiv: „der Held traegt genau das, was in den Ausruestungsplaetzen steht“): je Platz (Kopf, Oberkoerper,
# Arme, Beine, Umhang) zeigt die Tracht ihr Teil nur, wenn dort ein Stueck liegt. Darunter der Koerper mit Unterwaesche in Stuecken
# (held_klassen.py leib, held-klassen.json trachten.<T>: „teile“ {PLATZ: [Netze]}, „leib“ {Leib_<STUECK>: [Plaetze, die es decken]},
# „unter“ {Netz: [Platz, Platz darueber]}): ein Leibstueck ist zu sehen, wenn keiner der Plaetze, die es decken, gezeigt wird; Kleidung
# unter dem Teil eines anderen Platzes (frueher weggeschnitten) nur, wenn ihr Platz gezeigt wird und der darueber nicht; Formschluessel
# „unter_<PLATZ>“ zieht die Haut unter einem gezeigten Teil ein (sticht nicht durch). Stufe 1: das Teil der eigenen Tracht steht fuer
# jedes Stueck des Platzes (die Startstuecke sind die Teile der Tracht, welt.start); eigene Teile je Ruestung erst mit Stufe 2.
# Ohne „teile“ (Bau vor 431h), fuer die Leute des Dorfs (modell) und mit „kleid“ null (Kampfproben ohne Spielstand): die ganze Tracht.
# Alt (Dress.kt, Kotlin): der Held Platz fuer Platz aus den Stuecken, leerer Oberkoerper zeigte das Kleid der Klasse; hier zeigt er den Koerper.
# Gibt {"kapuze": …} zurueck (Haar darunter weg)
const KLEID_PLAETZE := ["HEAD", "CHEST", "ARMS", "LEGS", "CLOAK"]
static func kleide(m: Node3D, w: Dictionary, modell: String) -> Dictionary:
	var tr: Dictionary = lade_info().get("trachten", {}).get(modell, {})
	var teile: Dictionary = tr.get("teile", {})
	# „kleid“: Plaetze, nach denen sich die Kleidung richtet, wenn „ausruestung“ etwas anderes traegt (Kampfort: Waffe in der Hand statt
	# auf dem Ruecken)
	var aus = w.get("kleid", w.get("ausruestung", {}))
	if teile.is_empty() or String(w.get("modell", "")) != "" or not (aus is Dictionary): return {}
	var zeig := {}
	# 431h Stufe 2 (Chef 17.11., 09:45, „431h A“): ein Stueck, das die Tracht nicht selbst traegt („eigen“: Startstuecke ihrer Herkuenfte
	# und Stuecke aus ihren Teilen), zeigt sein Teil aus dem Kleiderschrank des Geschlechts (schrank_<G>.bin, Feld „teil“ der
	# Gegenstandsliste; je Teil schrank_<G>_<TEIL>.bin); das eigene Teil des Platzes faellt dann weg. Ohne „eigen“ (Bau vor Stufe 2) wie Stufe 1
	var eigen: Array = tr.get("eigen", [])
	var sch: Dictionary = lade_info().get("schrank", {}).get(String(tr.get("geschlecht", "M")), {})
	var fremd := []   # Kennungen der Schrankteile
	var helm := String((w.get("aussehen", {}) as Dictionary).get("helm", ""))   # 2029: starrer Helm (KOPFTEILE) statt Teil am Kopf
	var hk = aus.get("HEAD")   # 2029 Teil 2: Stueck auf dem Kopf, dessen Teil ein starrer Helm ist (helmet: Helm_Templer)
	if helm == "" and hk is Dictionary:
		for tl in teil_von(String(hk.get("base", ""))):
			if KOPFTEILE.has(tl): helm = String(tl)
	var mh := []      # 2045: Kennungen der MakeHuman-Schrankteile (MH_SCHRANK)
	var umhang := false
	var schnitt := ["", ""]
	for p in KLEID_PLAETZE:
		var st = aus.get(p) if Beute.platz_an(p) else null   # Umhang ruht (held.json plaetze_aus): der Held trägt ihn nicht
		# Rücken-Umhang (Chef 19.12., umhang.gd): statt des Umhangs der Tracht (Kleid_CLOAK) und des Schrankteils UMHANG, die über Arme
		# und Beine liefen. Die Kleidung bleibt dabei ganz wie ohne Umhang (nichts darunter weg, kein unter_CLOAK), baue hängt ihn an
		if p == "CLOAK" and st is Dictionary and Umhang.da(modell):
			zeig[p] = false
			umhang = true
			schnitt = Umhang.wahl(String(st.get("base", "")))   # K1-031: Schnitt und Stoff nennt der Gegenstand
			continue
		zeig[p] = st is Dictionary and teile.has(p)
		if p == "HEAD" and helm != "":
			zeig[p] = false
			continue
		if st is Dictionary and mh_teil(String(st.get("base", "")), String(tr.get("geschlecht", "M"))) != "":   # 2045: MakeHuman-Teil des Gegenstands (MH_GEGENSTAND)
			zeig[p] = false
			mh.append(mh_teil(String(st.get("base", "")), String(tr.get("geschlecht", "M"))))
			continue
		if not (st is Dictionary) or eigen.is_empty() or w.get("stufe1", false): continue   # „stufe1“: Vergleichsfilm alt
		var b := String(st.get("base", ""))
		# Robe (held-klassen.json „rock“: CHEST): unter dem eigenen Rock bleiben die eigenen Beine (sonst stechen fremde Hosen durch);
		# ohne Rock zeigt auch das Startstueck (Hose) sein Teil, die Tracht hat keine Hose
		var rock := String(tr.get("rock", ""))
		if p == "LEGS" and rock != "":
			if bool(zeig.get(rock, false)): continue
		elif b in eigen: continue
		# 1569 (Chef 17.11., 16:12, t297.18: angelegter Umhang in der Welt nie zu sehen): ein fremdes Stueck ohne Schrankteil (Umhang,
		# Mantel: „teil“ leer; oder Teil nicht gebaut) zeigt wie Stufe 1 das Teil der eigenen Tracht, statt den Platz leer zu lassen
		var tl := teil_von(b).filter(func(t): return sch.has(t))
		if tl.is_empty(): continue
		zeig[p] = false
		fremd += tl
	var leib: Dictionary = tr.get("leib", {})
	var unter: Dictionary = tr.get("unter", {})
	var kap := false
	var fremd_leib := {}   # Leib_<STUECK> -> von einem Schrankteil gedeckt
	var fremd_platz := {}  # 1569: Plaetze mit Schrankteil (Kleidung darunter zieht unter_<PLATZ> ein, held_klassen.py umhang_unter)
	for t in fremd:
		for lo in Array(sch[t].get("leib", [])): fremd_leib[lo] = true
		fremd_platz[String(sch[t].get("platz", ""))] = true
		if t in ["RANGER_HOOD", "KNIGHT_HELM", "LEATHER_CAP"]: kap = true   # Haar darunter weg (Topfhelm deckt den ganzen Kopf, Lederkappe liegt eng an)
	if not fremd.is_empty(): schrank_an(m, String(tr.get("geschlecht", "M")), fremd, sch)
	for t in mh:   # 2031: wie ein Schrankteil (Leib darunter weg, Kleidung darunter zieht unter_<PLATZ> ein, Kapuze deckt das Haar)
		var e: Dictionary = MH_SCHRANK[t]
		for lo in Array(e["leib"]): fremd_leib[lo] = true
		fremd_platz[String(e["platz"])] = true
		if bool(e.get("kapuze", false)): kap = true
		for p in Array(e.get("deckt", [])): zeig[p] = false
		var sz := load(String(e["datei"]) % String(tr.get("geschlecht", "M"))) as PackedScene
		if sz: teil_an(m, sz.instantiate() as Node3D, Array(e["netze"]), true)
		# 2045 (09.12.): Netze, die ganz unter einem anderen Platz liegen (Kutte tief unter dem Umhang), sind mit ihm weg
		for pl in Dictionary(e.get("unter_weg", {})):
			if not (fremd_platz.has(pl) or bool(zeig.get(pl, false))): continue
			for nn in Array(e["unter_weg"][pl]):
				var q := m.find_child(String(nn), true, false) as MeshInstance3D
				if q: q.visible = false
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var x := mi as MeshInstance3D
		var n := String(x.name)
		for p in teile:
			if n in Array(teile[p]):
				x.visible = bool(zeig.get(p, false))
				if p == "HEAD" and x.visible and n.contains("Hood"): kap = true
		if unter.has(n): x.visible = bool(zeig.get(String(unter[n][0]), false)) and not bool(zeig.get(String(unter[n][1]), false))
		if leib.has(n):
			x.visible = not Array(leib[n]).any(func(p): return bool(zeig.get(String(p), false))) and not fremd_leib.has(n)
			if x.mesh is ArrayMesh:
				var me := x.mesh as ArrayMesh
				for i in me.get_blend_shape_count():
					var bn := String(me.get_blend_shape_name(i))
					if bn.begins_with("unter_"): x.set_blend_shape_value(i, 1.0 if bool(zeig.get(bn.substr(6), false)) else 0.0)
		elif x.mesh is ArrayMesh:
			var me := x.mesh as ArrayMesh
			for i in me.get_blend_shape_count():
				var bn := String(me.get_blend_shape_name(i))
				if bn.begins_with("unter_"): x.set_blend_shape_value(i, 1.0 if fremd_platz.has(bn.substr(6)) else 0.0)
	var erg := {"kapuze": kap}
	if helm != "": erg["helm"] = helm
	if umhang: erg.merge({"umhang": true, "schnitt": schnitt[0], "stoff": schnitt[1]})
	return erg

# 431h Stufe 2: Teile eines Stuecks (Grundform; Einzelstuecke ueber ihre Grundform); leer (Mantel, Umhang): kleide zeigt das Teil der
# eigenen Tracht (1569)
static func teil_von(base: String) -> Array:
	var e := Katalog.eintrag(base)
	if not e.has("teil") and e.has("grundform"): e = Katalog.eintrag(String(e["grundform"]))
	return Array(e.get("teil", []))

# 431h Stufe 2: Netze der Schrankteile ans Skelett des Helden (gleiches Geruest des Kaufkoerpers; Bindung ueber Knochennamen, weil die
# Datei zur Laufzeit mit Bindung nach Nummern geladen wird). Vor Gebiet.male, statur, toene: die Teile werden wie die Figur gezeichnet
static func schrank_an(m: Node3D, g: String, fremd: Array, sch: Dictionary) -> void:
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	if sk == null: return
	for t in fremd:
		var datei := "res://daten/schrank_%s_%s.bin" % [g, t]   # je Teil eine Datei, einmal je Spielstart geladen
		if not FileAccess.file_exists(datei): continue
		if not schrank_szenen.has(datei): schrank_szenen[datei] = Gebiet.lade_glb(datei)
		var sz: Node3D = schrank_szenen[datei]
		if sz == null: continue
		teil_an(m, sz, Array(sch[t].get("netze", [])))

# Netze eines Schrankteils (Szene mit Skelett des Kaufkoerpers) ans Skelett des Helden; frei: die Szene danach freigeben (2031)
static func teil_an(m: Node3D, sz: Node3D, netze: Array, frei := false) -> void:
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	if sk == null or sz == null: return
	var ssk := Gebiet.finde(sz, "Skeleton3D") as Skeleton3D
	var modell := String(m.get_meta("tracht", ""))
	var volk := bool(lade_info().get("trachten", {}).get(modell, {}).has("volk"))
	for n in netze:
		var q := sz.find_child(String(n), true, false) as MeshInstance3D
		if q == null or q.skin == null: continue
		var skin := Skin.new()
		for i in q.skin.get_bind_count():
			var bn := String(q.skin.get_bind_name(i))
			if bn == "" and ssk: bn = ssk.get_bone_name(q.skin.get_bind_bone(i))
			var bind := q.skin.get_bind_pose(i)
			# 431: am Volkskoerper waechst das Teil mit wie die Tracht (Bindung = Ruhelage des Volkes invers * G * Ruhelage des Menschen)
			if volk and ssk and sk.find_bone(bn) >= 0 and ssk.find_bone(bn) >= 0:
				bind = sk.get_bone_global_rest(sk.find_bone(bn)).affine_inverse() * volk_G(modell, bn) * ssk.get_bone_global_rest(ssk.find_bone(bn)) * bind
			skin.add_named_bind(bn, bind)
		var mi := MeshInstance3D.new()
		mi.name = String(n)
		mi.mesh = q.mesh
		mi.skin = skin
		sk.add_child(mi)
		mi.skeleton = NodePath("..")
	if frei: sz.free()

# 2045 (Chef 26.11., 00:06): MakeHuman-Kleidung als Schrankteil (abgelost durch Tempel-Robe v8c2 als KLOSTER/CLOTH_BODY).
const MH_GEGENSTAND := {}
const MH_SCHRANK := {
	"MH_KUTTE": {"platz": "CHEST", "netze": ["Teil_MH_KUTTE", "Teil_MH_KUTTE_R"], "unter_weg": {"CLOAK": ["Teil_MH_KUTTE_R"]},
		"datei": "res://figuren/mh_kutte_%s.glb", "kapuze": true, "deckt": ["ARMS", "LEGS"],
		"leib": ["Leib_BECKEN", "Leib_OBERARM", "Leib_OBERSCHENKEL", "Leib_RUMPF", "Leib_UNTERARM", "Leib_UNTERSCHENKEL"]},
}
static var mh_fehlt := false   # nur Pruefung und Beleg (kutte_2045): so tun, als fehle die Datei (Rueckfall, Bild alt)
static func mh_teil(base: String, g: String) -> String:
	var t := String(MH_GEGENSTAND.get(base, ""))
	if mh_fehlt or t == "" or not MH_SCHRANK.has(t) or not ResourceLoader.exists(String(MH_SCHRANK[t]["datei"]) % g): return ""
	return t

## Unter einer Robe fehlen die Beine (kleide: Leib_UNTERSCHENKEL aus); geduckt reicht der Rock nicht bis zum hinteren Fuss, der Stiefel
## schwebte, und Knie und Hosen staechen durch den Stoff. Solange der Held schleicht, zeigt die Figur darum nur das Bein bis knapp unter
## das Knie (rock_beine an, werte.json schleichen.rock_bein), danach wieder alles wie vorher (aus). Ohne Robe geschieht nichts
static func rock_beine(m: Node3D, sk: Skeleton3D, an: bool) -> void:
	var netze := m.find_children("*", "MeshInstance3D", true, false)
	if not an:
		for x: MeshInstance3D in netze:
			if x.has_meta("rock_netz"):
				_netz(x, x.get_meta("rock_netz")[0])
				x.visible = x.get_meta("rock_netz")[1]
				x.remove_meta("rock_netz")
		return
	var eigen: bool = lade_info().get("trachten", {}).get(String(m.get_meta("tracht", "")), {}).has("rock")
	if not netze.any(func(x): return x.visible and (String(x.name).begins_with("Teil_ROBE") or String(x.name).begins_with("Teil_MH_KUTTE")
			or (eigen and x.name == "Kleid_CHEST"))): return
	var knie := sk.find_bone("calf_l")
	var fuss := sk.find_bone("foot_l")
	if knie < 0 or fuss < 0: return
	var hoch := lerpf(sk.get_bone_global_rest(fuss).origin.y, sk.get_bone_global_rest(knie).origin.y, float(Schleichen.werte()["rock_bein"]))
	var hose := netze.any(func(x): return x.visible and _ist_bein(String(x.name)) and not String(x.name).contains("Feet"))
	for x: MeshInstance3D in netze:
		var n := String(x.name)
		if not x.mesh is ArrayMesh or x.has_meta("rock_netz"): continue
		if (x.visible and _ist_bein(n)) or (n == "Leib_UNTERSCHENKEL" and not hose):
			x.set_meta("rock_netz", [x.mesh, x.visible])
			_netz(x, unter_hoehe(x.mesh, hoch))
			x.visible = true

static func _ist_bein(n: String) -> bool:
	return n.begins_with("Kleid_LEGS") or n.contains("_LEGS") or n.contains("_Legs") or n.contains("Feet") or n == "Leib_UNTERSCHENKEL" or n == "Leib_OBERSCHENKEL"

## Netz tauschen; Formen und Stoffe der Figur bleiben
static func _netz(x: MeshInstance3D, neu: Mesh) -> void:
	var formen_ := []
	for i in x.get_blend_shape_count(): formen_.append(x.get_blend_shape_value(i))
	var stoffe := []
	for i in x.get_surface_override_material_count(): stoffe.append(x.get_surface_override_material(i))
	x.mesh = neu
	for i in formen_.size(): x.set_blend_shape_value(i, formen_[i])
	for i in stoffe.size(): x.set_surface_override_material(i, stoffe[i])

## dasselbe Netz nur mit den Dreiecken, die in Ruhelage ganz unter der Hoehe [hoch] liegen
static func unter_hoehe(me: ArrayMesh, hoch: float) -> ArrayMesh:
	if me.has_meta("bis_knie"): return me.get_meta("bis_knie")   # je Netz einmal
	var r := ArrayMesh.new()
	r.blend_shape_mode = me.blend_shape_mode
	for i in me.get_blend_shape_count(): r.add_blend_shape(me.get_blend_shape_name(i))
	for f in me.get_surface_count():
		var a := me.surface_get_arrays(f)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
		var neu := PackedInt32Array()
		for k in range(0, idx.size() - 2, 3):
			if v[idx[k]].y < hoch and v[idx[k + 1]].y < hoch and v[idx[k + 2]].y < hoch: neu.append_array([idx[k], idx[k + 1], idx[k + 2]])
		if neu.is_empty(): neu = PackedInt32Array([0, 0, 0])   # die Flaeche bleibt, damit die Stoffe zu ihrer Nummer passen
		a[Mesh.ARRAY_INDEX] = neu
		var weit := me.surface_get_format(f) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, me.surface_get_blend_shape_arrays(f), {}, weit)
		r.surface_set_material(f, me.surface_get_material(f))
	me.set_meta("bis_knie", r)
	return r

# Kapuze der Waldtracht (Head_Hood) nur, wenn die Herkunft sie traegt (Jaegerkind ja, Herumtreiber nein)
static func kapuze(m: Node3D, an: bool) -> void:
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name).contains("Head_Hood"): (mi as MeshInstance3D).visible = an

# 431 (Sokrates 25.11., 08:08): Doppelzopf aus MakeHuman hair01 „elvs_double_mh_braid“ (Elvaerwyn, CC0), tools/blender348/v3/zopf_mh.py
const ZOPF := "res://figuren/zopf_zwergin.glb"
# 2029 (Systemfrage): starre Kopfteile aus eigenen Dateien (MakeHuman-Pakete, CC0; tools/blender348/v3/kopfteil_mh.py), Kennung -> Datei.
# Kennung als frisur, bart (auch in der Kommaliste) oder helm (aussehen „helm“, deckt das Haar). Netz „<Kennung>_<M|W>“ in der Ruhelage
# der Bezugsfigur des Geschlechts, sonst „<Kennung>“ (Zopf). Fehlt die Datei, bleibt der Kopf ohne das Teil (Held laedt weiter)
const KOPFTEILE := {
	"Zopf_Zwergin": ZOPF,
	"Haar_MH01": "res://figuren/haar_mh01.glb",          # hair01 culturalibre_hair_01
	"Bart_Wikinger": "res://figuren/bart_wikinger.glb",  # bodyparts05 rehmanpolanski_beard_viking
	"Helm_Templer": "res://figuren/helm_templer.glb",    # hats02 javherre templar_knight_helmet
}
# 2029 Teil 2 (Sokrates 25.11., 17:11; Auftrag 2029 Feld 2): unter einem starren Helm nie Glatze im Nacken, eine Regel fuer alle Helme.
# „A“ (Chef 29.11., 17:27 „2029 A“): statt keiner Frisur die kuerzeste aus haare.bin, die nicht durch den Helm sticht (Hair_Buzzed,
# tests/kopfteil_2029.gd); der Nackenschirm B entfaellt
const UNTER_HELM := "Hair_Buzzed"
const UNTER_HELM_MASS := 0.98
static var nacken := "A"
static func nacken_unter_helm(a: Dictionary) -> void:
	if nacken != "alt":   # „alt“: wie vor Teil 2 (ohne Frisur), nur fuer Vergleich und Pruefung
		a["frisur"] = UNTER_HELM
static var kopfteil_szenen := {}
# 2029: Helm seitlich weiter fuer Voelker mit Ohren ueber der Stirnlinie (Spitzohren der Elfen, Ohren von Huegelvolk und Orkbluetigen
# stachen seitlich durch den Helm; tests/kopfteil_2029.gd). Kennung -> Volk des Modells -> Geschlecht -> [Breite, Hoehe, Tiefe] gegen den Menschen
static var kopfteil_breite := {
	"Helm_Templer": {"ELF": {"M": [1.35, 1.0, 1.0], "W": [1.2, 1.0, 1.0]}, "HALFLING": {"M": [1.15, 1.0, 1.0]}, "HALF_ORC": {"M": [1.15, 1.0, 1.0]}},
}
static func kopfteil(n: String, g: String) -> MeshInstance3D:
	var datei := String(KOPFTEILE.get(n, ""))
	if datei == "" or not ResourceLoader.exists(datei): return null
	if not kopfteil_szenen.has(datei):
		var ps := load(datei) as PackedScene
		kopfteil_szenen[datei] = ps.instantiate() as Node3D if ps else null
	var s: Node3D = kopfteil_szenen[datei]
	if s == null: return null
	var q := s.find_child("%s_%s" % [n, g.to_upper()], true, false) as MeshInstance3D
	return q if q else s.find_child(n, true, false) as MeshInstance3D
static func haare(m: Node3D, sk: Skeleton3D, k: String, a: Dictionary, mats: Array) -> void:
	var g := String(a.get("geschlecht", "m")).to_lower()
	var datei := "res://daten/haare.bin" if g == "m" else "res://daten/haare_%s.bin" % g
	if not FileAccess.file_exists(datei): return
	if not haare_szenen.has(g): haare_szenen[g] = Gebiet.lade_glb(datei)
	var hs: Node3D = haare_szenen[g]
	var kb := sk.find_bone("Head")
	if hs == null or kb < 0: return
	# Haare liegen in der Ruhelage der Bezugsfigur des Geschlechts (Kopfknochen bei kopf); an diesen Kopf nur verschoben
	var ref: Array = geschlecht_info(g).get("kopf", [0, 0, 0])
	var tr: Dictionary = info.get("trachten", {}).get(k, {})
	# 431: am Volkskoerper vom Kopf des Menschen aus, dann mit dem Kopfknochen gewachsen (G)
	var ich: Array = info.get("trachten", {}).get(String(tr.get("bilder_von", k)), tr).get("kopf", ref)
	var gk := volk_G(k, "Head")
	var vers := Vector3(ich[0] - ref[0], ich[1] - ref[1], ich[2] - ref[2])
	var ruhe := im_raum(m, sk) * sk.get_bone_global_rest(kb)
	# 475 Lauf 2: Bart auch als Liste mit Komma (Schnauzer und Kinnbart), weitere Formen aus held_klassen.py baerte_mehr
	for n in [String(a.get("frisur", ""))] + Array(String(a.get("bart", "")).split(",", false)) + [String(a.get("helm", ""))]:
		if n == "": continue
		var q := hs.find_child(n, true, false) as MeshInstance3D
		var qs := hs
		if q == null:   # 2029: starre Kopfteile (eigene Dateien, Ruhelage wie haare*.bin; importiert, im APK)
			q = kopfteil(n, g)
			qs = kopfteil_szenen.get(String(KOPFTEILE.get(n, "")))
		if q == null: continue
		var ba := BoneAttachment3D.new()
		ba.name = "Haar_" + n
		ba.bone_name = "Head"
		sk.add_child(ba)
		var mi := MeshInstance3D.new()
		mi.name = n
		mi.mesh = q.mesh
		mi.transform = ruhe.affine_inverse() * gk * Transform3D(Basis(), vers) * im_raum(qs, q)
		var br: Dictionary = kopfteil_breite.get(n.trim_suffix("_B"), {})
		for vo in br:   # Modell der Figur beginnt mit dem Volk (ELF_WACHE_M), Geschlecht am Ende
			if k.begins_with(String(vo) + "_") and (br[vo] as Dictionary).has(k.right(1)):
				var f: Array = br[vo][k.right(1)]   # Breite, Hoehe, Tiefe; um die Mittellinie des Kopfes auf Hoehe der Unterkante des Stuecks
				var qa := kopfteil(n.trim_suffix("_B"), g) if n.ends_with("_B") else q   # B um denselben Punkt wie der Helm ohne Schirm
				var u := Vector3(0, (qa if qa else q).mesh.get_aabb().position.y, 0)
				mi.transform = mi.transform * Transform3D(Basis(), u) * Transform3D(Basis.from_scale(Vector3(float(f[0]), float(f[1]), float(f[2]))), Vector3.ZERO) * Transform3D(Basis(), -u)
		if n == UNTER_HELM and String(a.get("helm", "")) != "":   # 2029 Teil 2 A: unter dem Helm um den Haaransatz eingezogen (stach oben 0,7 mm durch)
			var ab := q.mesh.get_aabb()
			var u := Vector3(0, ab.position.y, ab.get_center().z)
			mi.transform = mi.transform * Transform3D(Basis(), u) * Transform3D(Basis.from_scale(Vector3.ONE * UNTER_HELM_MASS), Vector3.ZERO) * Transform3D(Basis(), -u)
		ba.add_child(mi)
		Gebiet.male(mi, null, 2, mats)

# Haut und Haar: die Zeichnung des Bildes im Ton des Volks (Appearance.kt): Farbe = Zielton x Bildhelligkeit / mittlere Helligkeit
# des Bildes an Gesicht bzw. Haar (held_klassen.py: haut_bild, haar_bild). Ein Faktor je Kanal (Lauf 1) gab fahles Gelbgruen: Rot
# des hell-rosigen Bildes lief ueber, Gruen und Blau wurden vervielfacht (Pruefer 22:5x: Wange 193/192/157 statt „Hell“ EACBAE)
static func toene(m: Node3D, a: Dictionary, volk: String) -> void:
	var haut := ton(volk, "haut", int(a.get("haut", 0)))
	var haar := ton(volk, "haar", int(a.get("haarfarbe", 0)))
	if a.has("haut_rgb"): haut = Color.html(String(a["haut_rgb"]))   # 475: Leute mit eigenem Ton (leute.json haut, haar)
	if a.has("haar_rgb"): haar = Color.html(String(a["haar_rgb"]))
	var gi := geschlecht_info(String(a.get("geschlecht", "m")))
	# 431: der Superheld (Orkbluetiger) hat ein eigenes Hautbild (held_voelker.py haut_bild), Bezug der Toenung wie VoelkerProbe._eigene_haut
	var hbm: Array = lade_info().get("trachten", {}).get(String(m.get_meta("tracht", "")), {}).get("haut_bild", gi.get("haut_bild", [1, 1, 1]))
	var hb := _hell(hbm)
	var hh := _hell(gi.get("haar_bild", [1, 1, 1]))
	var hbild := _lin(hbm)
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var me := (mi as MeshInstance3D).mesh
		for i in me.get_surface_count():
			var src := me.surface_get_material(i)
			var rn := String(src.resource_name) if src else ""
			var sm := (mi as MeshInstance3D).get_surface_override_material(i) as ShaderMaterial
			if sm == null: continue
			var z := Color(-1, 0, 0)
			var b := 0.0
			var ist_haut := rn.contains("Regular") or rn.contains("Superhero")
			if rn.begins_with("Hauer"):   # 431: Hauer des Orkbluetigen, vergilbter Knochen (merkmale.py ZAHN, wie VoelkerProbe._zahn)
				var zl := VoelkerProbe.ZAHN.srgb_to_linear()
				sm.set_shader_parameter("toenung", Vector3(zl.r, zl.g, zl.b))
				continue
			if ist_haut: z = haut; b = hb
			elif rn.contains("Hair"):
				z = haar; b = hh
				# 475 (Lauf 10.11., 02:06: Brauen bei hellem Haar zu hell, Morwen, Liska, Pim, Lyra): Brauen der Leute dunkler als das Haar
				if a.has("haar_rgb") and String(mi.name).begins_with("Eyebrows"): z = haar.darkened(0.45)
			if z.r < 0.0: continue
			var l := z.srgb_to_linear()
			var t := Vector3(l.r, l.g, l.b)
			if ist_haut:
				t *= haut_eichung(volk)
				sm.set_shader_parameter("toen_bild", hbild)
				sm.set_shader_parameter("toen_farbe", haut_farbe())
			sm.set_shader_parameter("toenung", t)
			sm.set_shader_parameter("toen_hell", b)

# Probe am Rechner (Klassenlauf): --hauteichung=r,g,b und --hautfarbe=x ersetzen die Konstanten
static func haut_eichung(volk := "HUMAN") -> Vector3:
	for x in OS.get_cmdline_user_args():
		if x.begins_with("--hauteichung="):
			var p := x.substr(14).split(",")
			return Vector3(float(p[0]), float(p[1]), float(p[2]))
	return HAUT_EICHUNG_VOLK.get(volk_modell(volk), HAUT_EICHUNG)

static func haut_farbe() -> float:
	for x in OS.get_cmdline_user_args():
		if x.begins_with("--hautfarbe="): return float(x.substr(12))
	return HAUT_FARBE

static func _lin(c: Array) -> Vector3:
	var l := Color(float(c[0]), float(c[1]), float(c[2])).srgb_to_linear()
	return Vector3(l.r, l.g, l.b)

static func _hell(c: Array) -> float:
	var l := Color(float(c[0]), float(c[1]), float(c[2])).srgb_to_linear()
	return maxf(0.01, 0.2126 * l.r + 0.7152 * l.g + 0.0722 * l.b)

# 867: die erste der Haarfarben namen (deutsch), die das Volk hat; sonst die erste des Volks
static func haar_nummer(volk: String, namen: Array) -> int:
	var l := toene_liste(volk, "haar")
	for n in namen:
		for i in l.size():
			if String(l[i].get("name", {}).get("de", "")) == String(n): return i
	return 0

static func toene_liste(volk: String, was: String) -> Array:
	var v: Dictionary = BrsHeld.daten().get("voelker", {}).get(volk_modell(volk), {})
	return v.get(was, [])

static func ton(volk: String, was: String, i: int) -> Color:
	var l := toene_liste(volk, was)
	if l.is_empty(): return Color(-1, 0, 0)
	return Color.html(String(l[clampi(i, 0, l.size() - 1)]["rgb"]))

# Faust der Kaufhand: Griff zwischen den Knoecheln von Zeige- und Kleinfinger, Achse dazwischen; 653: aus der Halterung je Koerper
# (Halt.halterung „faust_r“/„faust_l“), eine Quelle fuer Tragen, Prüfbild und Kampf
static func faust(sk: Skeleton3D, s: String) -> Dictionary:
	var h := Halt.halterung(sk, "faust_" + s)
	if h.is_empty(): return {}
	var l: Transform3D = h["lage"]
	return {"knochen": h["knochen"], "griff": l.origin, "achse": l.basis.y.normalized()}

# ---------------------------------------------------------------- Ausruestung unterwegs: Schild und Waffe auf dem Ruecken
static func bewaffne(m: Node3D, sk: Skeleton3D, aus: Dictionary) -> void:
	for alt in sk.find_children("Ruecken*", "", false, false): alt.free()
	for alt in sk.find_children("Fokus*", "", false, false): alt.free()
	Umhang.schild_weg(sk)
	var bi := sk.find_bone("spine_03")
	if bi < 0: return
	# Rückenschild auf dem Umhang (Bello 24.12., 14:17; Messung 552: am mittleren Wirbel stach das Tuch im Rennen bei allen zehn Körpern
	# durch das Brett): nur mit Umhang hängt der Schild am Brustwirbel und liegt mit eigener Luft auf dem Tuch (daten/umhang.json
	# „schild“), eine Sperrebene hält das Tuch davor. Ohne Umhang bleibt alles wie abgenommen (spine_02, werte.json rueckenschild.luft)
	# K1-142: je Volk liegt das Tuch unter dem Schild näher am Rücken („schild.voelker“ „anlage“)
	var tracht := String(m.get_meta("tracht", ""))
	var um := Umhang.schild_werte(String(lade_info().get("trachten", {}).get(tracht, {}).get("volk", "")), tracht) if Umhang.traegt(sk) else {}
	var brust := im_raum(m, sk) * sk.get_bone_global_rest(bi)
	Umhang.fuer_schild(sk, true)
	var pts := haut_punkte(m, sk, false)
	# 522 (Chef 04.11., 11:55: Streitkolben und Dolch angelegt, am Helden nichts): ein Dolch in der Nebenhand ist kein Schild; bis er
	# einen eigenen Platz am Koerper hat, haengt nur ein Schild auf dem Ruecken
	var neben = aus.get("OFF_HAND")
	var schild := _modell(neben) if neben is Dictionary and String(Beute.grundform(String(neben.get("base", ""))).get("art", "")) == "SHIELD" else ""
	var waffe := _modell(aus.get("MAIN_HAND"))
	var dolch := _modell(neben) if neben is Dictionary and schild == "" and String(neben.get("base", "")) == "dagger" else ""
	if dolch != "": dolch_anlegen(m, sk, dolch, pts)
	# Ruhelage: die Figur blickt nach +Z, ihre linke Seite ist +X. Schild auf dem Ruecken (Vorderseite nach hinten), geneigt wie der
	# Ruecken zwischen Schulterblatt und Kreuz (Pruefer Lauf 1: unten 5-7 cm Spalt); die Waffe schraeg, Griff ueber der rechten
	# Schulter, hinter allem, was hinten am weitesten absteht (Lauf 1: Schwert hinter dem Schild verdeckt, Parierstange im Umhang)
	var y := brust.origin.y
	var r := ruecken_aus(pts, y - 0.63, y + 0.1)   # [z oben, z unten, hinterste z]: Ruecken an Ober- und Unterkante des Schilds
	var aussen: float = r[2]
	if schild != "":
		# Pruefer Lauf 2 (Kaempfer: Schild ragt von vorn ueber die Schultern; Schild 0,72 m, Oberkante 1,54 m, Schultern 1,46 m):
		# Mitte 29 cm unter spine_03, Oberkante etwa 1,32 m (376.1 Lauf 1: bei 1,42 m von schraeg oben noch ueber den Schultern)
		var oben := Vector3(0, y - 0.05, float(r[0]) - 0.03)
		var unten := Vector3(0, y - 0.53, float(r[1]) - 0.03)
		var hoch := (oben - unten).normalized()
		var t := Transform3D(Basis(Vector3.LEFT, hoch, Vector3.LEFT.cross(hoch)), (oben + unten) * 0.5)
		# 406 (Jerry): gewölbte Kaufschilde reichen am Rand hinter die Fessel (Drachenschild 3,8 cm, rund 1,7 cm); so weit weiter
		# vom Rücken, wie der Rand hinter ihr liegt (die eigenen aus waffen.py sind am Rand flach: 0), sonst ragten Schulter und
		# Oberarm tiefer hinein als beim alten Schild (gemessen tests/schild_406.gd)
		var weg := rand_hinten(schild)
		t.origin += t.basis.z * weg
		# 499 (Chef 07.11.: „Schild unten zu weit weg“; Lauf 291): in „Stehen“ kippt spine_03 21,8 Grad vor, Becken und spine_01 7-8 Grad
		# zurueck; am Brustwirbel schwang die Unterkante 28-30 cm vom Ruecken (oben 4 cm). Der Schild haengt darum am mittleren Wirbel
		# (spine_02, 2 Grad), der zwischen Ober- und Unterkante liegt, und liegt am Ruecken, wie er in „Stehen“ steht (Drehteller,
		# Erschaffung, Ruhe im Spiel; am Rechner mit spine_02 aus der Ruhe noch 4 bzw. 8 cm unten)
		var mi := sk.find_bone(String(um.get("knochen", "spine_02")))
		if mi < 0: mi = bi
		var anker := im_raum(m, sk) * sk.get_bone_global_rest(mi)
		var k := rueckenschild_faktor(m, sk, schild)   # 431: am kleineren Volkskoerper kleiner (Sokrates 25.11., 08:08)
		var lagen := haltung_lagen(m, sk, probe_schildpose)   # Berta-Probe (nur Messung, Vorgabe „Stehen“ wie bisher)
		if not um.is_empty(): Umhang.fall_lagen(sk, lagen, float(um.get("anlage", 0.0)))   # das Tuch, wie es im Stehen fällt
		if not lagen.is_empty():
			# Mitte 29 cm unter spine_03 wie oben; die Neigung nach dem ganzen Schild: die Gerade, die hinter allem zwischen Unter- und
			# Oberkante liegt und in der Mitte am naechsten am Ruecken ist (am Rechner Kaempfer unten 3,6 cm, oben 1,9 cm; Kleriker oben
			# 2,6 cm, die Spitze des Drachenschilds 8 cm ueber den Oberschenkeln, das Gesaess steht 5 cm weiter ab)
			var hh := schild_hoehe(schild) * k
			# 499 (Chef 08.11., 12:41: „früher … eher am Nackenabschluss … jetzt … eher über den Arsch“): Oberkante wie alt (Dress.kt
			# shieldOnBack) 0,045 x Koerperhoehe ueber der Schulterlinie (Schultergelenke 0,022 x Hoehe tiefer), in „Stehen“; vorher Mitte
			# 29 cm unter spine_03 (Oberkante 1,32 m, etwa Brusthoehe)
			var yc := y - 0.29
			var ul := sk.find_bone("upperarm_l"); var ur := sk.find_bone("upperarm_r")
			if ul >= 0 and ur >= 0:
				var ks := im_raum(m, sk)
				var sy := ((ks * (lagen[ul] as Transform3D)).origin.y + (ks * (lagen[ur] as Transform3D)).origin.y) * 0.5
				var hy := Vector2(INF, -INF)
				for p in pts: hy = Vector2(minf(hy.x, p.y), maxf(hy.y, p.y))
				var koerper := hy.y - hy.x if hy.x < hy.y else 1.8
				yc = sy + 0.023 * koerper - hh.y
			var li := ruecken_linie(haut_punkte(m, sk, true, null, lagen), yc + hh.x, yc + hh.y)
			if not li.is_empty():
				var o2 := Vector3(0, yc + hh.y, float(li[0]) + float(li[1]) * (yc + hh.y) - 0.03)
				var u2 := Vector3(0, yc + hh.x, float(li[0]) + float(li[1]) * (yc + hh.x) - 0.03)
				var h2 := (o2 - u2).normalized()
				t = Transform3D(Basis(Vector3.LEFT, h2, Vector3.LEFT.cross(h2)), Vector3(0, yc, float(li[0]) + float(li[1]) * yc - 0.03))
				t.origin += t.basis.z * weg
			anker = im_raum(m, sk) * (lagen[mi] as Transform3D)
		# auf dem Umhang: das Tuch fällt unten weiter vom Rücken als oben, das Brett stand oben ab (drehteller_499: 6,5 cm); es neigt sich
		# um seine Mitte zum Nacken (daten/umhang.json „schild“ „neigung“, Grad) und rückt danach heran wie immer
		if not um.is_empty() and not lagen.is_empty(): t.basis = t.basis.rotated(t.basis.x.normalized(), deg_to_rad(float(um.get("neigung", 0.0))))
		t.basis = t.basis * Basis.from_scale(Vector3.ONE * k)
		# Chef 11.12., 08:22 (Build 318, Ausrüstung: „schwebt das Schild doch wieder deutlich in der Luft und nicht direkt am Rücken“):
		# die Gerade oben liegt hinter der Wirbelsäule (|x| < 0,12), dazu 3 cm und die Wölbung des Rands; der Schild stand darum 3 bis
		# 14 cm von Körper und Kleidung ab. Er rückt jetzt heran, bis an der nächsten Stelle nur die Luft aus werte.json bleibt
		if not lagen.is_empty():
			# ohne Griff: er reicht in der Mitte tiefer hinter das Brett als der Rand (rand_hinten) und steckt am Rücken unter dem Schild;
			# mit ihm blieb das Brett 3 bis 5 cm vom Rücken (Bild Xanthippe 11.12.: von der Seite schwebt das Brett auf dem Griff)
			t = anlegen_ruecken(t, brett_punkte(schild, weg), haut_punkte(m, sk, true, null, lagen, INF), float(um.get("luft", NAN)))   # ganze Breite: sonst stach beim Zwerg der Umhang durch
		_haenge(m, sk, mi, anker, schild, t, "RueckenSchild")
		if not um.is_empty(): Umhang.schild_ebene(sk, sk.get_bone_name(mi), anker, t, um)
		aussen = minf(aussen, (oben.z + unten.z) * 0.5) - 0.10 - weg   # Schild mit Buckel (376.1 Lauf 2: bei 7 cm durchdrang der Buckel das Schwert)
	Umhang.fuer_schild(sk, false)
	# 417 Runde 6: Godot benennt den zweiten gleichnamigen Knoten „@Getragen@…“ bzw. „@Tragen@…“; „Getragen*“ fand ihn nicht, beim
	# Wechsel der Ausruestung blieb der Schild der Paketbewegung in der Hand (Messung: zweiter Tragen-Knoten nie gefunden)
	for alt in m.get_children():
		if String(alt.name).contains("Getragen"): alt.free()
	for alt in sk.get_children():
		if alt is Tragen: alt.free()
	var art := Tragen.art_von(waffe)
	held_koecher(m, sk, art in ["bogen", "armbrust"], bool(sk.get_meta("koecher_voll", true)), art == "armbrust")   # K1-119, K1-045: mit Pfeilen oder Bolzen
	var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
	# die Fackel belegt die linke Hand wie ein Schild: den Speer führt dann die rechte allein (Bello 29.12., 12:17)
	var fackel := neben is Dictionary and String(Beute.grundform(String(neben.get("base", ""))).get("art", "")) == "LIGHT"
	var fokus := _modell(neben) if neben is Dictionary and String(Beute.grundform(String(neben.get("base", ""))).get("art", "")) == "FOCUS" else ""
	var gang := Tragen.gang_von(waffe, schild != "" or fackel or fokus != "")
	# 417a (Chef 02.11., 21:24 „was gut funktioniert … das Schild darf halt weder da schweben, noch darf, wenn es am Arm ist, der Arm
	# durchschauen“; Votum 1a): Kaempfer wie Kleriker, Schild flach auf dem Ruecken (oben), Schwert in der Hand mit dem Einhandgang;
	# der Schildgang des Pakets hielt den Schild vor dem Bauch und die Klinge quer vor dem Hals (Pruefer Vergleichsfilm 19:1x, E3, E8)
	if gang == "schild": gang = "einhand"
	if fokus != "" and gang != "bogen" and gang != "axt" and art != "bogen":
		_fokus_anlegen(m, sk, fokus)
	if gang != "" and ap and ap.has_animation("Gehen_" + gang):   # 417 Runde 4: Paketbewegung fuehrt den Arm, Waffe in der Hand
		var paare := [[waffe, gang, "r"]] + ([[schild, "schildarm", "l"]] if gang == "schild" else [])
		if gang == "bogen": paare[0][2] = "l"
		for p in paare:
			var d := Gebiet.lade_glb("res://daten/waffen/%s.bin" % p[0])
			if d == null: continue
			d.name = "Getragen"
			d.top_level = true
			m.add_child(d)
			Gebiet.male(d, null, 2, [])
			var t := Tragen.new("", d, m, faust(sk, String(p[2])))
			t.halt = Halt.gegenstand(String(p[0]))   # 653: Griff und Schneide je Modell
			t.gang = String(p[1]); t.seite = String(p[2]); t.anim = ap
			t.stange = String(p[0]) in Tragen.SCHILD_STANGE   # 4.4.1
			sk.add_child(t)
		m.set_meta("gang", gang)
		gang_schultern(m, sk, ap, gang)
		return
	if art != "":   # 417: Stab, Axt, Bogen unterwegs in der Hand (tragen.gd)
		var d := Gebiet.lade_glb("res://daten/waffen/%s.bin" % waffe)
		if d == null: return
		d.name = "Getragen"
		d.top_level = true
		m.add_child(d)
		Gebiet.male(d, null, 2, [])
		var t := Tragen.new(art, d, m, faust(sk, String(Tragen.LAGE[art]["seite"])))
		t.halt = Halt.gegenstand(waffe)   # 653
		t.anim = Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
		sk.add_child(t)
		return
	if waffe != "":
		var lang := waffe in ["quarterstaff", "staff", "spear", "greataxe"]
		var achse := Vector3(0.42, -1.0, 0.0).normalized() if not lang else Vector3(0.62, -1.0, 0.0).normalized()   # Klinge zur linken Huefte
		var griff := Vector3(-0.17, y + 0.22, aussen - 0.03) if not lang else Vector3(-0.05, y + 0.05, aussen - 0.03)
		var quer := Vector3.FORWARD
		var t := Transform3D(Basis(achse.cross(quer).normalized(), achse, quer), griff)
		_haenge(m, sk, bi, brust, waffe, t, "RueckenWaffe")

## K1-042: Fokus (art == FOCUS) in der geschlossenen linken Faust im Menue und in der Welt
static func _fokus_anlegen(m: Node3D, sk: Skeleton3D, fokus: String) -> void:
	var bi := sk.find_bone("hand_l")
	if bi < 0 or Tragen.faust_daten("einhand").is_empty(): return
	var d := Halt.anlegen(sk, "faust_l", fokus, "FokusHand")     # 653: die eine Stelle für Gegenstände in der Hand
	if d == null: return
	Gebiet.male(d, null, 2, [])
	var ff := preload("res://kampf/buch_hand.gd").halter(fokus)     # Buch am Rücken, sonst feste Faust
	ff.name = "FokusFesteFaust"
	ff.waffe = d
	ff.knochen = bi
	ff.welche = "einhand"
	ff.seite = "l"
	ff.modell = m
	ff.alt = d.transform
	sk.add_child(ff)

# K1-119: Rueckenkoecher des Helden (eigenes Modell koecher_voll.bin / koecher_leer.bin, getrennt von Garricks RueckenKoecher)
const KOECHER_DATEN := "res://daten/koecher.json"
const KOECHER_VOLL_BIN := "res://daten/waffen/koecher_voll.bin"
static var _koecher_cfg := {}
static var _koecher_korpus_ecken := PackedVector3Array()

static func koecher_daten() -> Dictionary:
	if _koecher_cfg.is_empty() and FileAccess.file_exists(KOECHER_DATEN):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(KOECHER_DATEN))
		if j is Dictionary:
			_koecher_cfg = j
	return _koecher_cfg

static func _koecher_hk() -> Dictionary:
	return koecher_daten().get("held_koecher", {})

static func _held_koecher_ecken() -> PackedVector3Array:
	if not _koecher_korpus_ecken.is_empty(): return _koecher_korpus_ecken
	var hk := _koecher_hk()
	var korpus_name := String(hk.get("korpus_node", "Koecher_Korpus"))
	var aus := PackedVector3Array()
	var d := Gebiet.lade_glb(KOECHER_VOLL_BIN)
	if d == null: return aus
	var korpus := d.find_child(korpus_name, true, false) as MeshInstance3D
	if korpus != null and korpus.mesh != null:
		var tr := im_raum(d, korpus)
		for s in korpus.mesh.get_surface_count():
			for v in korpus.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]: aus.append(tr * v)
	d.free()
	_koecher_korpus_ecken = aus
	return aus

## K1-045 (Chef 02.01.: „alle, die einen Bogen oder eine Armbrust verwenden, dann einen Köcher tragen müssen“): wessen Vorrat der Köcher zeigt
static func koecher_gruppe(waffe: Variant) -> String:
	var id := String(waffe.get("base", waffe.get("id", ""))) if waffe is Dictionary else ""
	return "Armbrust" if Tragen.art_von(id) == "armbrust" else "Bogen"

## die Bolzen im Köcher: derselbe Körper wie im Flug (kampf_ui.gd pfeil_koerper), Spitze unten, zu einem Netz vereint
static var _koecher_bolzen_netz: ArrayMesh = null
static func _koecher_bolzen() -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = "Koecher_Bolzen"
	if _koecher_bolzen_netz == null:
		var bk: Dictionary = _koecher_hk()["bolzen"]
		var eins: Node3D = load("res://kampf/kampf_ui.gd").pfeil_koerper(float(Tragen.armbrust_regel()["bolzen_m"]) * float(bk["laenge"]))
		var je := {}     # Stoff -> Netz aller Bolzen
		for o: Array in bk["orte"]:     # [links, hinten, Neigung zur Seite, Neigung nach hinten in Grad]
			var t := Transform3D(Basis.from_euler(Vector3(deg_to_rad(float(o[3])), 0.0, deg_to_rad(float(o[2])))) * Basis(Vector3.RIGHT, -PI / 2.0), Vector3(float(o[0]), float(bk["oben_m"]), float(o[1])))
			for mi: MeshInstance3D in eins.find_children("*", "MeshInstance3D", true, false):
				for f in mi.mesh.get_surface_count():
					var stoff := mi.get_active_material(f)
					if not je.has(stoff):
						je[stoff] = SurfaceTool.new()
					(je[stoff] as SurfaceTool).append_from(mi.mesh, f, t * im_raum(eins, mi))
		eins.free()
		_koecher_bolzen_netz = ArrayMesh.new()
		for stoff: Material in je:
			(je[stoff] as SurfaceTool).commit(_koecher_bolzen_netz)
			_koecher_bolzen_netz.surface_set_material(_koecher_bolzen_netz.get_surface_count() - 1, stoff)
	n.mesh = _koecher_bolzen_netz
	return n

static func ist_koecher_voll(sk: Skeleton3D) -> bool:
	return true if sk == null else bool(sk.get_meta("koecher_voll", true))

static func setze_koecher_voll(sk: Skeleton3D, voll: bool) -> void:
	if sk == null: return
	sk.set_meta("koecher_voll", voll)
	var hk := _koecher_hk()
	var ba := sk.get_node_or_null(String(hk.get("node", "HeldKoecher")))
	if ba == null: return
	var pf := ba.find_child(String(hk.get("pfeile_node", "Koecher_Pfeile")), true, false) as Node3D
	var bo := ba.find_child("Koecher_Bolzen", true, false) as Node3D
	if bo: bo.visible = voll
	if pf: pf.visible = voll and bo == null

static func held_koecher(m: Node3D, sk: Skeleton3D, an: bool, voll := true, bolzen := false, gebeugt := false) -> void:
	if sk == null: return
	sk.set_meta("koecher_voll", voll)
	var hk := _koecher_hk()
	var node_name := String(hk.get("node", "HeldKoecher"))
	var alt := sk.get_node_or_null(node_name)
	if alt: alt.free()
	if not an or m == null or hk.is_empty(): return
	if not FileAccess.file_exists(KOECHER_VOLL_BIN): return
	var bi := sk.find_bone(String(hk.get("knochen", "spine_03")))
	if bi < 0: return
	var ecken := _held_koecher_ecken()
	if ecken.is_empty(): return
	var ks := im_raum(m, sk)
	var lagen := haltung_lagen(m, sk, "Stehen")
	if lagen.is_empty():
		for b in sk.get_bone_count(): lagen.append(sk.get_bone_global_rest(b))
	var mit_umhang := Umhang.traegt(sk)
	var brust := ks * (lagen[bi] as Transform3D)
	var y3 := brust.origin.y
	var sk_cfg: Dictionary = hk.get("skalierung", {})
	var ref_rumpf := float(sk_cfg.get("ref_rumpf_m", 0.0))
	var ref_schulter := float(sk_cfg.get("ref_schulter_m", 0.0))
	var bip := sk.find_bone("pelvis")
	var yp := (ks * (lagen[bip] as Transform3D)).origin.y if bip >= 0 else y3 - ref_rumpf
	var buar := sk.find_bone("upperarm_r")
	var bual := sk.find_bone("upperarm_l")
	var sh_w := (ks * (lagen[buar] as Transform3D)).origin.distance_to((ks * (lagen[bual] as Transform3D)).origin) if buar >= 0 and bual >= 0 else ref_schulter
	var s_min := float(sk_cfg.get("min", 0.0))
	var s_max := float(sk_cfg.get("max", 0.0))
	var s_k := clampf((absf(y3 - yp) / ref_rumpf) * float(sk_cfg.get("gewicht_rumpf", 0.0)) + (sh_w / ref_schulter) * float(sk_cfg.get("gewicht_schulter", 0.0)), s_min, s_max)
	s_k = minf(s_k, clampf((y3 - float(sk_cfg.get("boden_offset_m", 0.0))) / float(sk_cfg.get("boden_norm_m", 1.0)), s_min, s_max))
	# Rumpf-/Ruestungspunkte ohne Kapuze, Haar, Bart und ohne steifes fall_lagen-Tuch (Umhang haengt im Spiel unter Schwerkraft enger am Ruecken)
	var body_pts := PackedVector3Array()
	for x in m.find_children("*", "MeshInstance3D", true, false):
		var nm_l := String(x.name).to_lower()
		if not (x as MeshInstance3D).skin or not (x as MeshInstance3D).visible: continue
		if nm_l.begins_with("cape_") or nm_l.contains("hood") or nm_l.contains("hair") or nm_l.contains("bart") or nm_l.contains("beard") or nm_l == "gurt": continue
		body_pts.append_array(haut_punkte(m, sk, true, x, lagen))
	if body_pts.is_empty(): body_pts = haut_punkte(m, sk, true, null, lagen)
	var rk_cfg: Dictionary = hk.get("ruecken", {})
	if gebeugt: rk_cfg = rk_cfg.merged(hk.get("ruecken_gebeugt", {}), true)     # der krumme Rücken des Goblins
	var li := ruecken_linie(body_pts, y3 + float(rk_cfg.get("band_unten_m", 0.0)) * s_k, y3 + float(rk_cfg.get("band_oben_m", 0.0)) * s_k)
	var steig: float = clampf(float(li[1]) * float(rk_cfg.get("steigung_faktor", 0.0)) if not li.is_empty() else 0.0, float(rk_cfg.get("steigung_min", 0.0)), float(rk_cfg.get("steigung_max", 0.0)))
	var ist_robe := String(m.get_meta("tracht", "")).contains("ROBE")
	var neig_cfg: Dictionary = hk.get("neigung_z", {})
	# Mit Umhang folgt der Koecher leicht der schraeg nach hinten fallenden Tuchlinie (0 mm Durchstich, kein abstehender Boden)
	var z_neig: float = (float(neig_cfg.get("robe", 0.0)) if ist_robe else float(neig_cfg.get("umhang", 0.0))) if mit_umhang else steig
	var hd: Array = hk.get("hoch_dir", [0.0, 1.0, 0.0])
	var up_dir := Vector3(float(hd[0]), float(hd[1]), z_neig).normalized()
	# GLB +Z (Schnalle/Aussenseite) zeigt nach hinten (-Z im Modellraum); GLB -Z (abgeflachte Innenseite) liegt am Ruecken/Umhang an
	var z_dir := (Vector3.FORWARD - up_dir * Vector3.FORWARD.dot(up_dir)).normalized()
	var x_dir := up_dir.cross(z_dir).normalized()
	var basis := Basis(x_dir, up_dir, z_dir).scaled(Vector3.ONE * s_k)
	var mf: Array = hk.get("mitte_faktor", [0.0, 0.0, 0.0])
	var mitte := Vector3(float(mf[0]) * s_k, y3 + float(mf[1]) * s_k, float(mf[2]) * s_k)
	var feld := _feld(body_pts)
	var ab_cfg: Dictionary = hk.get("abstand", {})
	var luft := (float(ab_cfg.get("robe_basis_m", 0.0)) + float(ab_cfg.get("robe_skala_m", 0.0)) * s_k if ist_robe else float(ab_cfg.get("umhang_basis_m", 0.0)) + float(ab_cfg.get("umhang_skala_m", 0.0)) * s_k) if mit_umhang else float(ab_cfg.get("ohne_umhang_m", 0.0))
	var ziel_z := float(hk.get("ersatz_z_start_m", 0.0))
	var raster := float(hk.get("raster_m", 0.015))
	var r_s := int(hk.get("such_radius", 1))
	var gefunden := false
	for e in ecken:
		var w := basis * e + mitte
		var ix := floori(w.x / raster)
		var iy := floori(w.y / raster)
		for dx in range(-r_s, r_s + 1):
			for dy in range(-r_s, r_s + 1):
				var arr = feld.get(Vector2i(ix + dx, iy + dy))
				if arr == null: continue
				for pz: float in arr:
					var req := pz - luft - w.z
					if not gefunden or req < ziel_z:
						ziel_z = req
						gefunden = true
	if not gefunden:
		ziel_z = (float(li[0]) + steig * mitte.y - float(hk.get("ersatz_z_tiefe_m", 0.0)) * s_k - luft) if not li.is_empty() else float(hk.get("ersatz_z_ohne_linie_m", 0.0))
	var t := Transform3D(basis, Vector3(mitte.x, mitte.y, ziel_z))
	var ba := BoneAttachment3D.new()
	ba.name = node_name
	ba.bone_name = sk.get_bone_name(bi)
	sk.add_child(ba)
	var d := Gebiet.lade_glb(KOECHER_VOLL_BIN)
	if d == null:
		ba.free()
		return
	d.transform = brust.affine_inverse() * t
	ba.add_child(d)
	Gebiet.male(d, null, int(hk.get("farb_modus", 2)), [])
	if bolzen:
		d.add_child(_koecher_bolzen())
	setze_koecher_voll(sk, voll)

# 531 (Chef 03.11., 23:42: „Garrick wie alt …: Langbogen auf dem Rücken“): was eine Person ohne Hand auf dem Rücken trägt, Modelle aus
# waffen.py (643: longbow.bin Griff am Ursprung, Wurfarme +Y, Rücken +X, Spitzen −X; quiver.bin Mitte, Öffnung +Y, Rückseite −Z).
# Alt (MapFolk.kt garrick: „the longbow slung across his back over the quiver, both hands free“; Dress.kt bow, bowOnBack): der Bogen
# quer von der linken Hüfte über die rechte Schulter, die Spitzen liegen am Rücken, der Griff steht eine Handbreit ab; der Köcher
# darunter schräg zur anderen Schulter (Dress.kt: oben 0,45 der Schulterbreite zur Seite, unten 0,15 zur Gegenseite), über Kreuz
const RUECKEN_JE := {"garrick": ["quiver", "longbow"]}
const KOECHER_HOCH := Vector3(0.26, 1.0, 0.0)    # Ruhelage, +X links: oben über die linke Schulter
const BOGEN_HOCH := Vector3(-0.55, 1.0, 0.0)     # oben über die rechte Schulter (Dress.kt sk.upper.dir(P3(-0.55, 1.0, 0.0)))
# 531.2 (Chef 16.11., 17:34 zum Bild im Profil: „Da schwebt ein Gürtel über Schulter … Köcher … und Bogen schwebt auch“): Köcher, Bogen
# und Gurt lagen nach der Ruhelage (T-Pose des Kaufkörpers) am Brustwirbel; in „Stehen“ kippt spine_03 21,8 Grad vor (wie der Schild,
# 499), die Teile schwangen nach hinten weg (tests/schweben_531.gd: Köcher 12,4 cm, Bogen 4,7 cm, Gurt 7 cm Luft). Jetzt in „Stehen“
# gerechnet, wie der Spieler Garrick sieht: Neigung nach der Rückenlinie, dann von hinten an Körper und Kleidung herangeschoben, bis sie
# anliegen (ANLIEGEN Luft); der Bogen an Köcher und Rücken. Am Brustwirbel in seiner Lage in „Stehen“
const ANLIEGEN := 0.004
static func ruecken_tragen(m: Node3D, sk: Skeleton3D, was: Array) -> void:
	if was.is_empty() or sk == null: return
	var bi := sk.find_bone("spine_03")
	if bi < 0: return
	var ks := im_raum(m, sk)
	var lagen := haltung_lagen(m, sk, "Stehen")
	if lagen.is_empty():
		for b in sk.get_bone_count(): lagen.append(sk.get_bone_global_rest(b))
	var brust := ks * (lagen[bi] as Transform3D)
	var y := brust.origin.y
	var pts := haut_punkte(m, sk, true, null, lagen)   # ohne Arme (Ruhelage |x| > 0,2)
	var li := ruecken_linie(pts, y - 0.45, y + 0.15)
	var steig: float = float(li[1]) if not li.is_empty() else 0.0
	var ruecken := func(yy: float) -> float: return float(li[0]) + steig * yy if not li.is_empty() else -0.15
	var feld := _feld(pts)
	var anlage := PackedVector3Array()   # woran der Bogen anliegt: Körper und Köcher
	anlage.append_array(pts)
	if "quiver" in was:
		var ecken := _modell_ecken("quiver")
		var t := _anlegen(ecken, feld, Vector3(KOECHER_HOCH.x, KOECHER_HOCH.y, 0.0), Vector3.FORWARD, steig, Vector3(0.03, y - 0.12, ruecken.call(y - 0.12) - 0.3))
		_haenge(m, sk, bi, brust, "quiver", t, "RueckenKoecher")
		for e in ecken: anlage.append(t * e)
	for bogen: String in Tragen.GANG_BOGEN:   # 966: auch der Kurzbogen des Helden am Lagerfeuer
		if bogen not in was: continue
		var t := _anlegen(_modell_ecken(bogen), _feld(anlage), Vector3(BOGEN_HOCH.x, BOGEN_HOCH.y, 0.0), Vector3.FORWARD, steig, Vector3(0.0, y - 0.1, ruecken.call(y - 0.1) - 0.4), true)
		_haenge(m, sk, bi, brust, bogen, t, "RueckenBogen")
	if "quiver" in was: ruecken_gurt(m, sk, bi, brust, lagen, ruecken, y)

## Ecken eines Modells aus daten/waffen (Raum des Modells)
static func _modell_ecken(was: String) -> PackedVector3Array:
	var aus := PackedVector3Array()
	var d := Gebiet.lade_glb("res://daten/waffen/%s.bin" % was)
	if d == null: return aus
	for mi in d.find_children("*", "MeshInstance3D", true, false) + ([d] if d is MeshInstance3D else []):
		var tr := im_raum(d, mi)
		for s in (mi as MeshInstance3D).mesh.get_surface_count():
			for v in (mi as MeshInstance3D).mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]: aus.append(tr * v)
	d.free()
	return aus

## Punkte nach Spalten von 1,5 cm (x, y): je Spalte die Liste der z
static func _feld(pts: PackedVector3Array) -> Dictionary:
	var f := {}
	for p in pts:
		var k := Vector2i(floori(p.x / 0.015), floori(p.y / 0.015))
		if not f.has(k): f[k] = PackedFloat32Array()
		f[k].append(p.z)
	return f

## Lage eines starren Teils: Längsachse hoch (x, y in der Ruhelage, z nach der Rückenlinie steig, dazu um die Querachse gekippt), Modell +Z
## bzw. +X (bogen) zeigt nach vorn_modell; von start (hinten) entlang +z an feld herangeschoben, bis die nächste Ecke ANLIEGEN Luft hat.
## Gekippt wird so, dass beide Enden möglichst anliegen (kleinste größere Luft an oberem und unterem Viertel)
static func _anlegen(ecken: PackedVector3Array, feld: Dictionary, hoch: Vector3, vorn_modell: Vector3, steig: float, start: Vector3, bogen := false) -> Transform3D:
	var bester := Transform3D(Basis(), start); var wert := INF
	var ylo := INF; var yhi := -INF
	for e in ecken: ylo = minf(ylo, e.y); yhi = maxf(yhi, e.y)
	for kipp in range(-14, 15, 2):
		var hy := Vector3(hoch.x, hoch.y, 0.0).normalized()
		hy = (hy + Vector3(0, 0, steig * hy.y)).normalized().rotated(Vector3.RIGHT, deg_to_rad(float(kipp)))
		var zf := (vorn_modell - hy * hy.dot(vorn_modell)).normalized()
		var b := Basis(zf, hy, zf.cross(hy)) if bogen else Basis(hy.cross(zf), hy, zf)
		var t := Transform3D(b, start)
		# Luft je Ecke entlang +z bis zur nächsten Fläche davor (Spalte 1,5 cm, Nachbarn mit)
		var luft := PackedFloat32Array(); luft.resize(ecken.size())
		var min_l := INF
		for i in ecken.size():
			var p := t * ecken[i]
			var k := Vector2i(floori(p.x / 0.015), floori(p.y / 0.015))
			var l := INF
			var z0 = feld.get(k)
			if z0 != null:
				for zz in z0:
					if zz > p.z: l = minf(l, zz - p.z)
			if l == INF:
				for dx in [-1, 0, 1]:
					for dy in [-1, 0, 1]:
						var z = feld.get(k + Vector2i(dx, dy))
						if z == null: continue
						for zz in z:
							if zz > p.z: l = minf(l, zz - p.z)
			luft[i] = l; min_l = minf(min_l, l)
		if min_l == INF: continue
		var schub := min_l - ANLIEGEN
		# je Abschnitt (unteres, mittleres, oberes Viertel) die kleinste Luft; ein Abschnitt ohne Fläche davor (Bogen über der Schulter)
		# zählt nicht
		var oben := INF; var unten := INF; var mitte := INF
		for i in ecken.size():
			var a := (ecken[i].y - ylo) / maxf(yhi - ylo, 1e-4)
			if a > 0.75: oben = minf(oben, luft[i] - schub)
			elif a < 0.25: unten = minf(unten, luft[i] - schub)
			elif absf(a - 0.5) < 0.12: mitte = minf(mitte, luft[i] - schub)
		var w := 0.0
		for x in [oben, unten, mitte]: if x < INF: w = maxf(w, x)
		if w < wert:
			wert = w; bester = t; bester.origin.z += schub
	return bester

# 531 (Chef 16.11., 12:26 zum Bild von hinten: „wie ist der Langbogen befestigt? … wahrscheinlich ist er am Köcher befestigt“): der Köcher
# hängt an einem Gurt (Riemen, GURT_BREIT breit) von seinem oberen Ende über die linke Schulter, schräg über die Brust zur rechten Seite
# und hinten zurück zu seinem unteren Ende; der Bogen steckt zwischen Gurt und Rücken. Alt hatte keinen Gurt (Dress.kt bowOnBack).
# Der Gurt liegt in der schrägen Ebene durch die Schulter (x GURT_SCHULTER, +X links) und die rechte Seite unter dem Köcherende; je Winkel
# in der Ebene der äußerste Punkt des Körpers mit Kleidung (Ruhelage, ohne Arme) und GURT_LUFT darüber; am Knochen spine_03 wie Köcher
# und Bogen. gurt_punkte gibt die Mittellinie (für den Test gurt_531)
const GURT_BREIT := 0.038
const GURT_LUFT := 0.020
const GURT_SCHULTER := 0.115  # 531.2: 0,085 lief über den Ausschnitt des Kleids (3 cm Luft über der Haut); 0,13 an Ärmelkappe (2,2 cm)
const GURT_UNTEN := 0.28   # 531.2: rechte Seite über der Hüfte; mit 0,34 lief der Riemen unten durch den abstehenden Rock (schweben_531)
static func gurt_punkte(pts: PackedVector3Array, hals_y: float, unten_y: float, breite := 0.21, drunter := 0.2) -> Array:
	var koerper := PackedVector3Array()
	for q in pts:
		if absf(q.x) < breite and q.y < hals_y + 0.1 and q.y > unten_y - drunter: koerper.append(q)   # ohne Arme (Ruhelage T) und Kopf (Kragen der Kapuze mit)
	var oben := hals_y - 0.05
	for q in koerper:
		if absf(q.x - GURT_SCHULTER) < 0.02 and absf(q.z) < 0.08 and q.y < hals_y + 0.06: oben = maxf(oben, q.y)
	var a := Vector3(GURT_SCHULTER, oben, 0.0)
	var b := Vector3(-0.16, unten_y, 0.0)
	var c := (a + b) * 0.5
	var u := (a - b).normalized()
	var n := u.cross(Vector3.BACK).normalized()
	var w := n.cross(u).normalized()
	const SCHRITTE := 72
	var radien := []
	for i in SCHRITTE:
		var f := TAU * i / SCHRITTE
		var d := u * cos(f) + w * sin(f)
		var r := -1.0
		for q in koerper:
			var v := q - c
			v -= n * v.dot(n)
			if absf((q - c).dot(n)) > 0.025: continue
			var l := v.length()
			if l > 0.01 and v.dot(d) / l > 0.9986: r = maxf(r, v.dot(d))   # 3 Grad um die Richtung
		radien.append(r)
	for i in SCHRITTE:   # Lücken (kein Punkt in der Richtung) aus den Nachbarn
		if radien[i] < 0.0:
			var j := 1
			while j < SCHRITTE / 2 and radien[(i - j) % SCHRITTE] < 0.0 and radien[(i + j) % SCHRITTE] < 0.0: j += 1
			radien[i] = maxf(radien[(i - j + SCHRITTE) % SCHRITTE], radien[(i + j) % SCHRITTE])
	var glatt := []
	for i in SCHRITTE:   # Höcker (Falten, Knöpfe) überspannt der Riemen: Höchstwert der Nachbarn, dann Mittel
		glatt.append(maxf(radien[i], maxf(radien[(i + 1) % SCHRITTE], radien[(i - 1 + SCHRITTE) % SCHRITTE])))
	var aus := []
	for i in SCHRITTE:
		var f := TAU * i / SCHRITTE
		var r: float = (glatt[(i - 1 + SCHRITTE) % SCHRITTE] + 2.0 * glatt[i] + glatt[(i + 1) % SCHRITTE]) / 4.0
		aus.append(c + (u * cos(f) + w * sin(f)) * (r + GURT_LUFT))
	return [aus, n]

## 531.2: Schnitt der gehäuteten Netze (Haltung lagen, Raum von m) mit der Ebene n·(p − c) = 0: je Dreieck die Punkte, wo seine Kanten
## die Ebene kreuzen; ohne Netze, deren Name ohne enthält, und ohne Ecken mit Ruhelage |x| > breite (Arme)
static func haut_schnitt(m: Node3D, sk: Skeleton3D, lagen: Array, c: Vector3, n: Vector3, breite: float, ohne: Array) -> PackedVector3Array:
	var aus := PackedVector3Array()
	var ks := im_raum(m, sk)
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var x := mi as MeshInstance3D
		if not x.skin or ohne.any(func(o): return String(x.name).containsn(o)): continue
		var t := im_raum(m, x)
		for s in x.mesh.get_surface_count():
			var arr := x.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bo = arr[Mesh.ARRAY_BONES]; var we = arr[Mesh.ARRAY_WEIGHTS]
			if bo == null or vs.is_empty(): continue
			var nn := int(bo.size() / vs.size())
			var pos := PackedVector3Array(); pos.resize(vs.size())
			var frei := PackedByteArray(); frei.resize(vs.size())
			for i in vs.size():
				frei[i] = 1 if absf((t * vs[i]).x) <= breite else 0
				if frei[i] == 0: continue
				var w := Vector3.ZERO
				for j in nn:
					var gg: float = we[i * nn + j]
					if gg <= 0.0: continue
					var bind: int = bo[i * nn + j]
					var bone := x.skin.get_bind_bone(bind)
					if bone < 0: bone = sk.find_bone(x.skin.get_bind_name(bind))
					w += (ks * (lagen[bone] as Transform3D) * x.skin.get_bind_pose(bind) * vs[i]) * gg
				pos[i] = w
			var idx = arr[Mesh.ARRAY_INDEX]
			var nd: int = (idx.size() if idx != null else vs.size()) / 3
			for d in nd:
				var e := [idx[d * 3] if idx != null else d * 3, idx[d * 3 + 1] if idx != null else d * 3 + 1, idx[d * 3 + 2] if idx != null else d * 3 + 2]
				if frei[e[0]] == 0 or frei[e[1]] == 0 or frei[e[2]] == 0: continue
				var zwei := PackedVector3Array()
				for k in 3:
					var a: Vector3 = pos[e[k]]; var b: Vector3 = pos[e[(k + 1) % 3]]
					var da := n.dot(a - c); var db := n.dot(b - c)
					if (da < 0.0) != (db < 0.0): zwei.append(a + (b - a) * (da / (da - db)))
				if zwei.size() == 2:   # die Schnittstrecke im Dreieck, alle 5 mm ein Punkt
					var st := maxi(1, ceili(zwei[0].distance_to(zwei[1]) / 0.005))
					for k in st + 1: aus.append(zwei[0].lerp(zwei[1], float(k) / st))
	return aus

## 531.2: Gurt als straff gespannter Riemen: der Schnitt des Körpers mit der schrägen Ebene (Schulter GURT_SCHULTER bis rechte Hüfte,
## Schicht ±1,5 cm), davon die konvexe Hülle (ein Riemen überspannt Mulden), GURT_LUFT nach außen; 72 Punkte gleichen Abstands.
## Die Ringrechnung gurt_punkte (je Richtung der äußerste Punkt, Lücken aus den Nachbarn) ließ vorn an der Brust 5 cm Luft
static func gurt_huelle(pts: PackedVector3Array, hals_y: float, unten_y: float, breite := 0.3, m: Node3D = null, sk: Skeleton3D = null, lagen := []) -> Array:
	var oben := hals_y - 0.05
	for q in pts:
		if absf(q.x - GURT_SCHULTER) < 0.02 and absf(q.z) < 0.08 and q.y < hals_y + 0.06 and absf(q.x) < breite: oben = maxf(oben, q.y)
	var a := Vector3(GURT_SCHULTER, oben, 0.0)
	# 531.2: das untere Ende neben dem Körper (Hüfte), die Ebene verlässt ihn an der rechten Flanke etwa auf Höhe unten_y und der Schnitt
	# schließt sich dort von selbst; endete sie in ihm, lief der Riemen unten quer durch die Hüfte (4 cm tief)
	var b := Vector3(-0.16, unten_y, 0.0) + (Vector3(-0.16, unten_y, 0.0) - a).normalized() * 0.25
	var c := (a + b) * 0.5
	var u := (a - b).normalized()
	var n := u.cross(Vector3.BACK).normalized()
	var flach := PackedVector2Array()
	# genau der Schnitt der Flächen mit der Ebene (die Ecken allein liegen am Rumpf 3 bis 5 cm auseinander, die Hülle schnitt innen durch)
	var schnitt := haut_schnitt(m, sk, lagen, c, n, breite, ["hood", "Gurt"]) if m != null else pts
	for q in schnitt:
		if q.y > hals_y + 0.1 or q.y < b.y - 0.1: continue
		var v := q - c
		if absf(v.dot(n)) > 0.025: continue
		flach.append(Vector2(v.dot(u), v.z))
	if flach.size() < 8: return [[], n]
	# Umriss: je Grad um die Mitte der äußerste Punkt (Lücken linear dazwischen); dann straff: eine Ecke, die weniger als MULDE hinter der
	# Strecke ihrer Nachbarn liegt, fällt weg (der Riemen überspannt Falten und flache Mulden, folgt aber dem Körper; die konvexe Hülle
	# überspannte die Mulde unter der Brust mit 4 cm Luft, der Höchstwert über Nachbarfelder trug die Schulter 5 cm vor die Brust)
	var mz := Vector2.ZERO
	for f in flach: mz += f
	mz /= flach.size()
	const FELDER := 360
	var r := []; r.resize(FELDER); r.fill(-1.0)
	for f in flach:
		var d := f - mz
		var i := int(fposmod(d.angle(), TAU) / TAU * FELDER) % FELDER
		r[i] = maxf(r[i], d.length())
	var voll := []
	for i in FELDER: if r[i] >= 0.0: voll.append(i)
	if voll.size() < 8: return [[], n]
	for i in FELDER:
		if r[i] >= 0.0: continue
		var lo := i; var hi := i
		while r[(lo + FELDER) % FELDER] < 0.0: lo -= 1
		while r[hi % FELDER] < 0.0: hi += 1
		r[i] = lerpf(r[(lo + FELDER) % FELDER], r[hi % FELDER], float(i - lo) / float(hi - lo))
	var poly := []
	for i in FELDER:
		var wi := (i + 0.5) / FELDER * TAU
		poly.append(mz + Vector2(cos(wi), sin(wi)) * float(r[i]))
	const MULDE := 0.045
	for runde in 160:
		var raus := false
		var rest := []
		var kk := poly.size()
		for i in kk:
			var pa: Vector2 = poly[(i - 1 + kk) % kk]; var pb: Vector2 = poly[(i + 1) % kk]; var pp: Vector2 = poly[i]
			var tt := pb - pa
			var nor := Vector2(tt.y, -tt.x).normalized()
			if nor.dot((pa + pb) * 0.5 - mz) < 0.0: nor = -nor
			var hinter := (pa - pp).dot(nor)   # > 0: pp liegt innen hinter der Strecke pa-pb
			if hinter > 0.0 and hinter < MULDE and i % 2 == runde % 2 and kk > 12: raus = true; continue
			rest.append(pp)
		poly = rest
		if not raus: break
	var h := PackedVector2Array()
	for pp in poly: h.append(pp)
	h.append(poly[0])
	# Umfang, dann 72 Punkte gleichen Abstands, je um GURT_LUFT entlang der Normale der Hülle nach außen
	var lang := 0.0
	for i in h.size() - 1: lang += h[i].distance_to(h[i + 1])
	var mitte := Vector2.ZERO
	for i in h.size() - 1: mitte += h[i]
	mitte /= h.size() - 1
	var aus := []
	const N := 72
	var k := 0; var weg := 0.0
	for j in N:
		var ziel := lang * j / N
		while k < h.size() - 2 and weg + h[k].distance_to(h[k + 1]) < ziel:
			weg += h[k].distance_to(h[k + 1]); k += 1
		var seg := h[k + 1] - h[k]
		var p := h[k] + seg * clampf((ziel - weg) / maxf(seg.length(), 1e-6), 0.0, 1.0)
		var nor := Vector2(seg.y, -seg.x).normalized()
		if nor.dot(p - mitte) < 0.0: nor = -nor
		p += nor * GURT_LUFT
		aus.append(c + u * p.x + Vector3.BACK * p.y)
	return [aus, n]

static func ruecken_gurt(m: Node3D, sk: Skeleton3D, bi: int, brust: Transform3D, lagen: Array, ruecken: Callable, y: float) -> void:
	var hb := sk.find_bone("neck_01")
	var ks := im_raum(m, sk)
	var hals_y := (ks * (lagen[hb] as Transform3D)).origin.y if hb >= 0 else y + 0.2
	# 531.2: in „Stehen“ hängen die Arme; ohne sie (Ruhelage |x| > 0,3) reicht der Körper bis an die Hüfte (mit 0,2 fehlte die rechte
	# Hüfte, der Gurt stand dort 6 cm ab)
	# ohne die Kapuze: der Gurt liegt unter ihr am Körper (Chef 17:34: „Gürtel über Schulter und durch die Kapuze“; ihr Kragen stand
	# vorn ab, der Gurt spannte darüber 5,7 cm über der Brust)
	var koerper := PackedVector3Array()
	for x in m.find_children("*", "MeshInstance3D", true, false):
		if (x as MeshInstance3D).skin and not String(x.name).containsn("hood") and x.name != "Gurt": koerper.append_array(haut_punkte(m, sk, true, x, lagen, 0.3))
	var g := gurt_huelle(koerper, hals_y, y - GURT_UNTEN, 0.3, m, sk, lagen)
	if (g[0] as Array).is_empty(): return
	var linie: Array = g[0]; var n: Vector3 = g[1]
	# 531.2: der Gurt ist in „Stehen“ gerechnet; jede Ecke folgt den Knochen der nächsten Ecke von Körper und Kleidung, in die Ruhelage
	# zurückgerechnet (Umkehr ihrer Häutung), damit er in „Stehen“ genau dort liegt und in den Bewegungen mitgeht
	var quelle := _haut_gewichte(m, sk, lagen)
	var st := SurfaceTool.new()
	st.set_skin_weight_count(SurfaceTool.SKIN_4_WEIGHTS)
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kinv := ks.affine_inverse()
	var k := linie.size()
	var rumpf := ks * (lagen[maxi(sk.find_bone("spine_02"), 0)] as Transform3D).origin
	var min_z_je_y := {}
	for q in koerper:
		if absf(q.x) < 0.14 and q.z > -0.14:
			var yb := roundi(q.y / 0.04)
			min_z_je_y[yb] = minf(float(min_z_je_y.get(yb, INF)), q.z)
	for i in k:
		var p0: Vector3 = linie[i]; var p1: Vector3 = linie[(i + 1) % k]
		var z_cut0: float = maxf(float(ruecken.call(p0.y)), float(min_z_je_y.get(roundi(p0.y / 0.04), -9.0)))
		var z_cut1: float = maxf(float(ruecken.call(p1.y)), float(min_z_je_y.get(roundi(p1.y / 0.04), -9.0)))
		if p0.z < z_cut0 + 0.12 or p1.z < z_cut1 + 0.12: continue   # hinten liegen Köcher und Umhang darüber
		# 531.2: der Riemen liegt flach am Körper: Fläche nach außen von der Rumpfachse (waagrecht, über der Schulter nach oben), Breite quer
		# dazu; mit der Breite quer zur Ebene stand er an den Flanken wie eine Flosse ab
		# Fläche des Körpers: Mittel aus der Normale des Umrisses in der Ebene (über der Schulter nach oben, vorn nach vorn) und waagrecht
		# weg von der Rumpfachse (an den Flanken zur Seite)
		var pm := (p0 + p1) * 0.5
		var tang := (p1 - p0).normalized()
		var im_umriss := n.cross(tang).normalized()
		if im_umriss.dot(pm - rumpf) < 0.0: im_umriss = -im_umriss
		var waag := Vector3(pm.x - rumpf.x, 0.0, pm.z - rumpf.z).normalized()
		var aussen := (im_umriss + waag * 0.6).normalized()
		var quer := (p1 - p0).cross(aussen).normalized()
		if quer.dot(n) < 0.0: quer = -quer
		for s in [1.0, -1.0]:
			var e := [p0 + quer * GURT_BREIT * 0.5, p0 - quer * GURT_BREIT * 0.5, p1 - quer * GURT_BREIT * 0.5, p1 + quer * GURT_BREIT * 0.5]
			for j in ([0, 1, 2, 0, 2, 3] if s > 0.0 else [0, 2, 1, 0, 3, 2]):
				var q: Vector3 = e[j] + aussen * s * 0.002
				var gw: Array = _naechste_gewichte(quelle, q)
				var mm := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)
				for jj in 4:
					var w: float = gw[1][jj]
					if w <= 0.0: continue
					var bt: Transform3D = ks * (lagen[gw[0][jj]] as Transform3D) * sk.get_bone_global_rest(gw[0][jj]).affine_inverse() * kinv
					mm.basis = Basis(mm.basis.x + bt.basis.x * w, mm.basis.y + bt.basis.y * w, mm.basis.z + bt.basis.z * w)
					mm.origin += bt.origin * w
				var ruhe := mm.affine_inverse() * q
				st.set_normal((kinv.basis * (mm.basis.inverse() * (aussen * s))).normalized())
				st.set_bones(gw[0]); st.set_weights(gw[1])
				st.add_vertex(kinv * ruhe)
	var skin := Skin.new()
	for b in sk.get_bone_count(): skin.add_named_bind(sk.get_bone_name(b), sk.get_bone_global_rest(b).affine_inverse())
	var mi := MeshInstance3D.new()
	mi.name = "Gurt"
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, _leder())
	mi.skin = skin
	sk.add_child(mi)
	mi.skeleton = NodePath("..")
	Gebiet.male(mi, null, 2, [])
	# Schlaufe: wo der Bogen den Köcher kreuzt, ein Lederband um beide, quer zum Bogen; Lage aus den angelegten Teilen
	var kq := sk.get_node_or_null("RueckenKoecher"); var kb := sk.get_node_or_null("RueckenBogen")
	if kq == null or kb == null or kq.get_child_count() == 0 or kb.get_child_count() == 0: return
	var tq: Transform3D = brust * (kq.get_child(0) as Node3D).transform
	var tb: Transform3D = brust * (kb.get_child(0) as Node3D).transform
	var qd := Vector2(tq.basis.y.x, tq.basis.y.y).normalized(); var bd := Vector2(tb.basis.y.x, tb.basis.y.y).normalized()
	var q0 := Vector2(tq.origin.x, tq.origin.y); var b0 := Vector2(tb.origin.x, tb.origin.y)
	var tt := ((b0 - q0).x * bd.y - (b0 - q0).y * bd.x) / (qd.x * bd.y - qd.y * bd.x)
	var x2 := q0 + qd * tt
	var hb3 := Vector3(bd.x, bd.y, 0.0); var quer := hb3.cross(Vector3.BACK).normalized()
	var zq: float = tq.origin.z + tq.basis.y.z * (tt / maxf(Vector2(tq.basis.y.x, tq.basis.y.y).length(), 1e-4))
	var sb := (x2.y - tb.origin.y) / maxf(tb.basis.y.y, 1e-4)
	var zb: float = tb.origin.z + tb.basis.y.z * sb
	var z0: float = float(ruecken.call(x2.y)) - 0.002; var z1: float = minf(zb, zq) - 0.03
	var ecken := [Vector3(x2.x, x2.y, z0) + quer * 0.075, Vector3(x2.x, x2.y, z1) + quer * 0.03, Vector3(x2.x, x2.y, z1) - quer * 0.03, Vector3(x2.x, x2.y, z0) - quer * 0.075]
	var sm: Vector3 = (ecken[0] + ecken[1] + ecken[2] + ecken[3]) * 0.25
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 3:
		var p0: Vector3 = ecken[i]; var p1: Vector3 = ecken[i + 1]
		var aussen: Vector3 = ((p0 + p1) * 0.5 - sm).normalized()
		for s in [1.0, -1.0]:
			st2.set_normal(aussen * s)
			var e := [p0 + hb3 * 0.0125, p0 - hb3 * 0.0125, p1 - hb3 * 0.0125, p1 + hb3 * 0.0125]
			for j in ([0, 1, 2, 0, 2, 3] if s > 0.0 else [0, 2, 1, 0, 3, 2]): st2.add_vertex(e[j])
	var sl := MeshInstance3D.new()
	sl.name = "Schlaufe"
	sl.mesh = st2.commit()
	sl.mesh.surface_set_material(0, _leder())
	var ba := BoneAttachment3D.new()
	ba.name = "RueckenSchlaufe"
	ba.bone_name = sk.get_bone_name(bi)
	sk.add_child(ba)
	sl.transform = brust.affine_inverse()
	ba.add_child(sl)
	Gebiet.male(sl, null, 2, [])

static func _leder() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	var img := Image.create(2, 2, false, Image.FORMAT_RGB8)
	img.fill(Color.html("3A2618"))   # dunkles Leder wie der Köcher
	mat.albedo_texture = ImageTexture.create_from_image(img)
	return mat

## Ecken mit Haut in der Haltung lagen (Raum von m, ohne Arme: Ruhelage |x| < 0,25) und ihre vier Knochen (Nummern im Skelett) mit Gewichten
static func _haut_gewichte(m: Node3D, sk: Skeleton3D, lagen: Array) -> Array:
	var pos := PackedVector3Array(); var kn := []; var gw := []
	var ks := im_raum(m, sk)
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var x := mi as MeshInstance3D
		if not x.skin or x.name == "Gurt": continue
		var t := im_raum(m, x)
		for s in x.mesh.get_surface_count():
			var arr := x.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bo = arr[Mesh.ARRAY_BONES]; var we = arr[Mesh.ARRAY_WEIGHTS]
			if bo == null or vs.is_empty(): continue
			var nn := int(bo.size() / vs.size())
			for i in vs.size():
				if absf((t * vs[i]).x) > 0.25: continue
				var b4 := PackedInt32Array([0, 0, 0, 0]); var w4 := PackedFloat32Array([0, 0, 0, 0])
				var p := Vector3.ZERO
				var kopf := 0.0
				for j in mini(nn, 4):
					var bind: int = bo[i * nn + j]
					var bone := x.skin.get_bind_bone(bind)
					if bone < 0: bone = sk.find_bone(x.skin.get_bind_name(bind))
					b4[j] = maxi(bone, 0); w4[j] = we[i * nn + j]
					if w4[j] > 0.0: p += (ks * (lagen[b4[j]] as Transform3D) * x.skin.get_bind_pose(bind) * vs[i]) * w4[j]
					var bn := sk.get_bone_name(b4[j]).to_lower()
					if bn.contains("neck") or bn.contains("head"): kopf += w4[j]
				# 531.2: nicht an Hals und Kopf (Kopfhaltung der Person dreht sie; der Gurt an der Schulter ging mit und stand 5 cm ab)
				if kopf > 0.2: continue
				pos.append(p); kn.append(b4); gw.append(w4)
	return [pos, kn, gw]

static func _naechste_gewichte(quelle: Array, q: Vector3) -> Array:
	var pos: PackedVector3Array = quelle[0]
	var bi := 0; var bd := INF
	for i in pos.size():
		var d := pos[i].distance_squared_to(q)
		if d < bd: bd = d; bi = i
	return [quelle[1][bi], quelle[2][bi]]

# 1149 (aus 1140, 522; Chef 04.11., 11:55 „Streitkolben und Dolch angelegt, am Helden nichts“): der Dolch der Nebenhand am Körper,
# unterwegs, im Drehteller und in der Ausrüstung; Platz ist Aussehen, darum zur Wahl (Chefsache 1149, Probebild tests/dolch_bild_1149.gd):
# „guertel“ senkrecht an der linken Hüfte, Griff vorn oben, Klinge schräg nach hinten unten, flach am Bein; „kreuz“ waagrecht quer
# über dem Kreuz, Griff rechts. Am Becken (pelvis), damit er mit der Hüfte geht. Ruhelage wie oben: Blick +Z, links +X
static var dolch_platz := "guertel"   # 1149 A (Chef 13.11., 19:44): links an der Hüfte; „kreuz“ bleibt nur für das Probebild
static func dolch_anlegen(m: Node3D, sk: Skeleton3D, was: String, pts: PackedVector3Array) -> void:
	var pi := sk.find_bone("pelvis")
	if pi < 0: return
	var becken := im_raum(m, sk) * sk.get_bone_global_rest(pi)
	var yp := becken.origin.y
	var t: Transform3D
	if dolch_platz == "kreuz":
		var hinten := 9.0   # hinterste Stelle des Rumpfs 6–12 cm über dem Becken (z am kleinsten), nur die Mitte
		for p in pts:
			if absf(p.x) < 0.1 and p.y > yp + 0.06 and p.y < yp + 0.12: hinten = minf(hinten, p.z)
		if hinten > 8.0: hinten = becken.origin.z - 0.12
		var achse := Vector3(1.0, -0.12, 0.0).normalized()   # Griff rechts (-X), Klinge nach links
		var quer := (Vector3.UP - achse * achse.dot(Vector3.UP)).normalized()   # Schneide nach oben, flach am Rücken
		t = Transform3D(Basis(achse.cross(quer).normalized(), achse, quer), Vector3(-0.11, yp + 0.09, hinten - 0.025))
	else:
		# 1149 A mit Scheide (Chef 13.11., 19:45 „Ja, einen Ort zum Wegstecken.“): wie die alte Fassung (Dress.kt stowed, „10.10., 2“):
		# Mundblech knapp unter dem Gürtel (held3.py beltY = Hüfte + 0,22 Rumpf), Griff vorn oben, Scheide schräg nach hinten unten
		# (alt P3(0,1; -0,9; -0,4)), flach am Bein; seitlich so weit hinaus, dass die ganze Scheide 8 mm vor der Haut bleibt
		var achse := Vector3(0.1, -0.9, -0.4).normalized()
		var quer := (Vector3.BACK - achse * achse.dot(Vector3.BACK)).normalized()   # Schneide nach vorn, Fläche am Bein
		var hu := sk.find_bone("thigh_l"); var sh := sk.find_bone("upperarm_l")
		var hy := (im_raum(m, sk) * sk.get_bone_global_rest(hu).origin).y if hu >= 0 else yp
		var sy := (im_raum(m, sk) * sk.get_bone_global_rest(sh).origin).y if sh >= 0 else yp + 0.5
		var mund := Vector3(0.0, hy + 0.22 * (sy - hy) - 0.01, becken.origin.z + 0.035)
		# Maße der Scheide aus der Klinge dieses Dolchs (Chef 14.11., 10:12), vor dem Anhängen aus einem Probestück des Modells
		var probe := Gebiet.lade_glb("res://daten/waffen/%s.bin" % was) if FileAccess.file_exists("res://daten/waffen/%s.bin" % was) else null
		var rg := scheide_ringe_aus(klinge_mass(probe)) if probe else []
		if probe: probe.free()
		var s_mund: float = rg[0][0] + 0.002 if rg.size() > 0 else 0.054
		var s_ende: float = rg[rg.size() - 1][0] if rg.size() > 0 else 0.322
		var s_breit: float = rg[0][1] if rg.size() > 0 else 0.038
		var s_dick: float = rg[0][2] if rg.size() > 0 else 0.016
		var o := mund - achse * s_mund
		var haut := haut_punkte(m, sk, false, null, [], INF)
		var x0 := 0.12
		for i in 15:
			var c := o + achse * lerpf(s_mund, s_ende, i / 14.0)
			for p in haut:
				if p.x > 0.0 and p.x < 0.26 and absf(p.y - c.y) < 0.02 and absf(p.z - c.z) < s_breit + 0.01:
					x0 = maxf(x0, p.x + s_dick + 0.008 - achse.x * lerpf(s_mund, s_ende, i / 14.0))
		o.x = x0
		t = Transform3D(Basis(achse.cross(quer).normalized(), achse, quer), o)
	var h := Halt.gegenstand(was)   # 653: Griff, Achse und Schneide des Modells (Dolch: Schneide +X), t gilt für den Griffrahmen
	if not h.is_empty(): t = t * Halt.griff_rahmen(h).affine_inverse()
	_haenge(m, sk, pi, becken, was, t, "RueckenDolch")
	if dolch_platz == "kreuz": return
	var ba := sk.get_node_or_null("RueckenDolch")
	if ba == null or ba.get_child_count() == 0: return
	var d := ba.get_child(0) as Node3D
	var sc := scheide(d)
	if sc == null: return
	d.add_child(sc)
	Gebiet.male(sc, null, 2, [])

# 1149: Lederscheide des Dolchs im Raum des Waffenmodells (waffen.py: Griff im Ursprung, Klinge +Y, Schneide ±X, Fläche ±Z), nach
# Dress.kt (SCABBARD dagger 23 × 1,6 cm, Rand 0,6 cm; Mundblech 2,6 cm, Ortband 3,5 cm in Metall). Chef 14.11., 10:12 („Also muss doch
# das mal allgemein berechnet werden, oder?“): die Scheide wird aus der Klinge des Modells gerechnet, das am Gürtel hängt (größer,
# kleiner, dicker, dünner), nicht aus festen Maßen: Klinge = Ecken in der Farbe des Stahls vor der Parierstange, je Höhe der größte
# Abstand zur Achse (Schneide x, Fläche z) und ein Rand darum: Mundblech 8/6 mm, Leder 3,5/3 mm, Ortband 5/4 mm (alt 6 mm; Lauf 466:
# die Klinge ragte mit festen halben Maßen seitlich heraus). Mit dem Dolch aus waffen.py (25 cm, Wurzel ±3/±1 cm) ergibt das dieselben
# Maße wie die festen Werte aus Lauf 468 (Mund ±3,8/±1,6 cm). Farben aus dem Modell selbst (Leder des Griffs, Stahl der Klinge)
const SCHEIDE_RAND := [[0.008, 0.006], [0.0035, 0.003], [0.005, 0.004]]   # Mundblech, Leder, Ortband: Rand (Schneide, Fläche)
# Ringe: y, halbe Breite (x), halbe Dicke (z), Metall; Mundblech, Leder, Ortband, Spitze. Gilt für die zuletzt gebaute Scheide
static var scheide_ringe: Array = []

## Klinge des Waffenmodells d (Modellraum): {"wurzel": y, "spitze": y, "quer": [[y, hx, hz], …] aufsteigend, "stahl", "leder"}; leer ohne Klinge
static func klinge_mass(d: Node3D) -> Dictionary:
	var pts := PackedVector3Array(); var cols := PackedColorArray()
	for mi in d.find_children("*", "MeshInstance3D", true, false) + ([d] if d is MeshInstance3D else []):
		var me := (mi as MeshInstance3D).mesh
		if me == null: continue
		var tr := im_raum(d, mi)
		for s in me.get_surface_count():
			var arr := me.surface_get_arrays(s)
			var cs = arr[Mesh.ARRAY_COLOR]
			if cs == null or (cs as PackedColorArray).is_empty(): continue
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for i in vs.size():
				pts.append(tr * vs[i]); cols.append(cs[i])
	if pts.is_empty(): return {}
	var spitze := -INF
	for p in pts: spitze = maxf(spitze, p.y)
	if spitze <= 0.02: return {}
	# Stahl: Farbe der Ecke, die der Achse auf 60 % der Länge am nächsten liegt; Leder: Ecke am Griff (Ursprung)
	var stahl := Color(0.53, 0.56, 0.6); var leder := Color(0.24, 0.17, 0.13)
	var bs := INF; var bl := INF
	for i in pts.size():
		var ks := pts[i].distance_to(Vector3(0.0, 0.6 * spitze, 0.0))
		var gl := pts[i].distance_to(Vector3(0.0135, 0.0, 0.0))
		if ks < bs: bs = ks; stahl = cols[i]
		if gl < bl: bl = gl; leder = cols[i]
	var klinge := PackedVector3Array()
	for i in pts.size():
		var c := cols[i]
		if pts[i].y > 0.0 and absf(c.r - stahl.r) + absf(c.g - stahl.g) + absf(c.b - stahl.b) < 0.06: klinge.append(pts[i])
	if klinge.size() < 4: return {}
	var wurzel := INF
	for p in klinge: wurzel = minf(wurzel, p.y)
	# je Höhe des Netzes (Querschnitte der Klinge liegen auf wenigen Höhen) der größte Abstand; 2 mm zusammengefasst
	var quer := {}
	for p in klinge:
		var k := int(roundf(p.y / 0.002))
		var q: Vector2 = quer.get(k, Vector2.ZERO)
		quer[k] = Vector2(maxf(q.x, absf(p.x)), maxf(q.y, absf(p.z)))
	var ks2 := quer.keys(); ks2.sort()
	var liste := []
	for k in ks2: liste.append([k * 0.002, (quer[k] as Vector2).x, (quer[k] as Vector2).y])
	return {"wurzel": wurzel, "spitze": spitze, "quer": liste, "stahl": stahl, "leder": leder}

## halbe Breite und Dicke der Klinge auf Höhe y (linear zwischen den Querschnitten), Vector2.ZERO außerhalb
static func klinge_quer(km: Dictionary, y: float) -> Vector2:
	var l: Array = km.get("quer", [])
	if l.is_empty() or y < float(l[0][0]) - 0.001 or y > float(l[l.size() - 1][0]) + 0.001: return Vector2.ZERO
	if l.size() == 1 or y <= float(l[0][0]): return Vector2(l[0][1], l[0][2])
	for j in l.size() - 1:
		var a: Array = l[j]; var b: Array = l[j + 1]
		if y > float(b[0]): continue
		var f := (y - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.0001)
		return Vector2(lerpf(a[1], b[1], f), lerpf(a[2], b[2], f))
	var e: Array = l[l.size() - 1]
	return Vector2(e[1], e[2])

## Ringe der Scheide zur Klinge: Mundblech 2,8 cm ab 4 mm unter der Wurzel (so breit wie die Klinge dort am breitesten), Leder bis
## 92 % der Klinge, Ortband bis zur Klingenspitze, Spitze 1,6 cm darüber. Leder und Ortband haben Ringe auf denselben Höhen wie die
## Querschnitte der Klinge, beide laufen dazwischen gerade: so umschließt die Scheide die Klinge überall mit genau dem Rand
static func scheide_ringe_aus(km: Dictionary) -> Array:
	if km.is_empty(): return []
	var w0: float = km["wurzel"]; var w1: float = km["spitze"]
	var lang := w1 - w0
	var rand: Array = SCHEIDE_RAND
	var y_mb := w0 + 0.024; var y_ob := w0 + 0.924 * lang; var y_sp := w1 + 0.016
	var mund := Vector2.ZERO
	for i in 9:
		var v := klinge_quer(km, lerpf(w0, y_mb, i / 8.0))
		mund = Vector2(maxf(mund.x, v.x), maxf(mund.y, v.y))
	var r := []
	r.append([w0 - 0.004, mund.x + rand[0][0], mund.y + rand[0][1], true])
	r.append([y_mb, mund.x + rand[0][0], mund.y + rand[0][1], true])
	var hoehen := func(ya: float, yb: float) -> Array:
		var h := [ya]
		for q in km["quer"]:
			if float(q[0]) > ya + 0.001 and float(q[0]) < yb - 0.001: h.append(float(q[0]))
		h.append(yb)
		return h
	for y in hoehen.call(y_mb, y_ob):
		var q := klinge_quer(km, y)
		r.append([y, q.x + rand[1][0], q.y + rand[1][1], false])
	for y in hoehen.call(y_ob, w1):
		var q := klinge_quer(km, y)
		r.append([y, q.x + rand[2][0], q.y + rand[2][1], true])
	r.append([y_sp, 0.0035, 0.003, true])
	return r

## halbe Breite und Dicke der Scheide auf Höhe y (Modellraum), innen (Leder vor Blech); Vector2.ZERO außerhalb
static func scheide_quer(y: float, ringe: Array = scheide_ringe) -> Vector2:
	var q := Vector2.ZERO
	for j in ringe.size() - 1:
		var a: Array = ringe[j]; var b: Array = ringe[j + 1]
		if float(a[0]) == float(b[0]) or y < float(a[0]) or y > float(b[0]): continue
		var f := (y - float(a[0])) / (float(b[0]) - float(a[0]))
		var w := Vector2(lerpf(a[1], b[1], f), lerpf(a[2], b[2], f))
		q = w if q == Vector2.ZERO else Vector2(minf(q.x, w.x), minf(q.y, w.y))
	return q
static func scheide(d: Node3D, km: Dictionary = {}) -> MeshInstance3D:
	if km.is_empty(): km = klinge_mass(d)
	scheide_ringe = scheide_ringe_aus(km)
	if scheide_ringe.is_empty(): return null
	var lc: Color = km["leder"]; var stahl: Color = km["stahl"]
	var leder := Color(lc.r * 0.9, lc.g * 0.9, lc.b * 0.9, 1.0)   # Scheide etwas dunkler als der Griff (alt darkLeather)
	stahl.a = 1.0
	var ringe := []
	for r in scheide_ringe: ringe.append([r[0], r[1], r[2], stahl if r[3] else leder])
	var n := 12
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := func(r: Array, k: int) -> Vector3:
		var w := TAU * k / n
		return Vector3(cos(w) * float(r[1]), float(r[0]), sin(w) * float(r[2]))
	for j in ringe.size() - 1:
		var a: Array = ringe[j]; var b: Array = ringe[j + 1]
		var col: Color = stahl if is_equal_approx(float(a[0]), float(b[0])) else b[3]   # Stufe zwischen Leder und Metall: Rand des Blechs
		for k in n:
			var p0: Vector3 = ring.call(a, k); var p1: Vector3 = ring.call(a, k + 1)
			var q0: Vector3 = ring.call(b, k); var q1: Vector3 = ring.call(b, k + 1)
			for v in [p0, q1, q0, p0, p1, q1]:   # Godot: Vorderseite im Uhrzeigersinn
				st.set_color(col); st.add_vertex(v)
	# Deckel am Mund (unter der Parierstange) und an der Spitze
	for e in [[ringe[0], false], [ringe[ringe.size() - 1], true]]:
		var r: Array = e[0]
		var mi := Vector3(0, float(r[0]), 0)
		for k in n:
			var p0: Vector3 = ring.call(r, k); var p1: Vector3 = ring.call(r, k + 1)
			for v in ([mi, p0, p1] if e[1] else [mi, p1, p0]):
				st.set_color(stahl); st.add_vertex(v)
	st.index()
	st.generate_normals()
	var x := MeshInstance3D.new()
	x.name = "Scheide"
	x.mesh = st.commit()
	return x

# hinterste Stelle des Rumpfs (z, Ruhelage) auf Hoehe des Schulterblatts (y1 - 0,15) und des Kreuzes (y0 + 0,1), dazu die hinterste
# zwischen y0 und y1; nur die Mitte (|x| < 0,12), alle Netze mit Haut (Koerper, Kleidung, Umhang)
static func ruecken(m: Node3D, y0: float, y1: float) -> Array: return ruecken_aus(haut_punkte(m, null, false), y0, y1)

static func ruecken_aus(pts: PackedVector3Array, y0: float, y1: float) -> Array:
	var oben := 9.0; var unten := 9.0; var ganz := 9.0
	for p in pts:
		if absf(p.x) > 0.12 or p.y < y0 or p.y > y1: continue
		ganz = minf(ganz, p.z)
		if absf(p.y - (y1 - 0.15)) < 0.04: oben = minf(oben, p.z)
		if absf(p.y - (y0 + 0.1)) < 0.04: unten = minf(unten, p.z)
	if ganz > 8.0: ganz = -0.15
	return [oben if oben < 8.0 else ganz, unten if unten < 8.0 else ganz, ganz]

# 499: Lagen aller Knochen (im Raum des Skeletts) in der Haltung [name] zur Zeit 0, aus dem AnimationPlayer der Figur, von Hand
# vorwaerts gerechnet: ausserhalb des Baums rechnet das Skelett set_bone_pose nicht nach (Lauf 291 und am Rechner: der Versuch mit
# „Stehen“ aenderte nichts). Leer, wenn die Haltung fehlt
static func haltung_lagen(m: Node3D, sk: Skeleton3D, name: String) -> Array:
	var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
	if ap == null or not ap.has_animation(name): return []
	var an := ap.get_animation(name)
	var sp := _spuren(an)
	var lagen := []
	lagen.resize(sk.get_bone_count())
	var fertig := []
	fertig.resize(sk.get_bone_count())
	fertig.fill(false)
	var rechne := func(selbst: Callable, b: int) -> Transform3D:
		if fertig[b]: return lagen[b]
		var rest := sk.get_bone_rest(b)
		var e: Dictionary = sp.get(sk.get_bone_name(b), {})
		var q: Quaternion = an.rotation_track_interpolate(e["rot"], 0.0) if e.has("rot") else rest.basis.get_rotation_quaternion()
		var p: Vector3 = an.position_track_interpolate(e["pos"], 0.0) if e.has("pos") else rest.origin
		var l := Transform3D(Basis(q).scaled(sk.get_bone_pose_scale(b)), p)
		var v := sk.get_bone_parent(b)
		if v >= 0: l = selbst.call(selbst, v) * l
		lagen[b] = l; fertig[b] = true
		return l
	for b in sk.get_bone_count(): rechne.call(rechne, b)
	return lagen

# Ecken aller Netze mit Haut im Raum der Wurzel m (ohne deren eigene Lage): Ruhelage, oder mit [haltung] nach der Lage der Knochen
# (wie die Haut sie zeichnet); [nur]: ein Netz. Mit Haltung nur die Mitte (Ruhe |x| < 0,2), sonst dauert es zu lange
# Berta-Proben (12.12., Ursachenanalyse; nur passform_mess.gd setzt sie, Vorgabe = bisheriges Verhalten): Haltung, in der der
# Rückenschild angelegt wird; Formschlüssel (Statur, unter_…) in haut_punkte mitrechnen
static var probe_schildpose := "Stehen"
static var probe_formen := false
static func haut_punkte(m: Node3D, _sk: Skeleton3D, haltung: bool, nur: MeshInstance3D = null, lagen := [], breite := 0.2) -> PackedVector3Array:
	var aus := PackedVector3Array()
	for mi in ([nur] if nur else m.find_children("*", "MeshInstance3D", true, false)):
		var x := mi as MeshInstance3D
		if not x.skin or not x.visible: continue   # 431h: abgelegte Teile und verdeckter Leib zaehlen nicht
		var t := im_raum(m, x)
		var sk := x.get_node_or_null(x.skeleton) as Skeleton3D
		if sk == null: sk = _sk
		var ks := im_raum(m, sk) if sk else Transform3D.IDENTITY
		for s in x.mesh.get_surface_count():
			var arr := x.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if probe_formen and x.mesh is ArrayMesh:
				var formen := (x.mesh as ArrayMesh).surface_get_blend_shape_arrays(s)
				var basis_v := vs
				vs = vs.duplicate()
				for fi in formen.size():
					var fw := x.get_blend_shape_value(fi)
					if absf(fw) < 0.001: continue
					var fv: PackedVector3Array = formen[fi][Mesh.ARRAY_VERTEX]
					for i in vs.size(): vs[i] += (fv[i] - basis_v[i]) * fw
			if not haltung or sk == null:
				for v in vs: aus.append(t * v)
				continue
			var bo = arr[Mesh.ARRAY_BONES]; var we = arr[Mesh.ARRAY_WEIGHTS]
			if bo == null or vs.is_empty(): continue
			var n := int(bo.size() / vs.size())
			for i in vs.size():
				if absf((t * vs[i]).x) > breite: continue   # 653: mit breite = INF auch die Arme (Schild am Unterarm)
				var w := Vector3.ZERO
				for j in n:
					var g: float = we[i * n + j]
					if g <= 0.0: continue
					var bind: int = bo[i * n + j]
					var bone := x.skin.get_bind_bone(bind)
					if bone < 0: bone = sk.find_bone(x.skin.get_bind_name(bind))
					var gl: Transform3D = lagen[bone] if bone < lagen.size() else sk.get_bone_global_pose(bone)
					w += (ks * gl * x.skin.get_bind_pose(bind) * vs[i]) * g
				aus.append(w)
	return aus

## 406: wie weit der Schild außerhalb der Mitte (mehr als Halt.RAND_AB seitlich der Fessel, ohne Griff) hinter die Fessel reicht (glTF: vorn +z), in m
static func rand_hinten(was: String) -> float:
	var d := Gebiet.lade_glb("res://daten/waffen/%s.bin" % was)
	if d == null: return 0.0
	var h := 0.0
	for mi in d.find_children("*", "MeshInstance3D", true, false) + ([d] if d is MeshInstance3D else []):
		var me := (mi as MeshInstance3D).mesh
		var tr := im_raum(d, mi)
		for s in me.get_surface_count():
			for v in me.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var p: Vector3 = tr * v
				if absf(p.x) > Halt.RAND_AB: h = maxf(h, -p.z)
	d.free()
	return h

## 499: Unter- und Oberkante des Schilds (y im Raum des Modells, Vector2(unten, oben))
static func schild_hoehe(was: String) -> Vector2:
	var d := Gebiet.lade_glb("res://daten/waffen/%s.bin" % was)
	if d == null: return Vector2(-0.24, 0.24)
	var r := Vector2(INF, -INF)
	for mi in d.find_children("*", "MeshInstance3D", true, false) + ([d] if d is MeshInstance3D else []):
		var me := (mi as MeshInstance3D).mesh
		var tr := im_raum(d, mi)
		for s in me.get_surface_count():
			for v in me.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var y: float = (tr * v).y
				r = Vector2(minf(r.x, y), maxf(r.y, y))
	d.free()
	return r if r.x < r.y else Vector2(-0.24, 0.24)

## 499: Ruecken als Gerade z = a + b * y zwischen y0 und y1 (Mitte |x| < 0,12, Baender zu 3 cm, je die hinterste Stelle): die Gerade
## durch zwei Baender, hinter der kein Band liegt und die in der Mitte am wenigsten Abstand hat; [a, b], leer ohne zwei Baender
static func ruecken_linie(pts: PackedVector3Array, y0: float, y1: float) -> Array:
	var n := maxi(2, int((y1 - y0) / 0.03))
	var z := []
	z.resize(n); z.fill(INF)
	for p in pts:
		if absf(p.x) > 0.12 or p.y < y0 or p.y > y1: continue
		var i := mini(n - 1, int((p.y - y0) / (y1 - y0) * n))
		z[i] = minf(z[i], p.z)
	var bd := []
	for i in n:
		if z[i] < INF: bd.append(Vector2(y0 + (i + 0.5) * (y1 - y0) / n, z[i]))
	if bd.size() < 2: return []
	var ym := (y0 + y1) * 0.5
	var best := []
	var bester := -INF
	for i in bd.size():
		for j in range(i + 1, bd.size()):
			var b: float = (bd[j].y - bd[i].y) / (bd[j].x - bd[i].x)
			var a: float = bd[i].y - b * bd[i].x
			var ok := true
			for q in bd:
				if a + b * q.x > q.y + 0.001: ok = false; break
			if ok and a + b * ym > bester: bester = a + b * ym; best = [a, b]
	return best

static func _modell(g) -> String:
	if not g is Dictionary: return ""
	var b := String(g.get("base", ""))
	return b if FileAccess.file_exists("res://daten/waffen/%s.bin" % b) else ""

# 431 (Pruefer 24.11., 18:06: Huegelvolk-Rundschild ragt hinter dem Koerper heraus; Sokrates 25.11., 08:08: Rueckenschild auf die
# Schulterbreite des Volkes): Faktor = Schulterbreite (Abstand der Oberarmgelenke in Ruhe) zu der des Menschen gleichen Geschlechts
# (Mann 0,384 m, Frau 0,303 m), hoechstens 1; nur am Volkskoerper (Mensch und Leute unveraendert). Huegelvolk Mann 0,59, Elf 0,84
const SCHULTER_MENSCH := {"M": 0.384, "W": 0.303}
static func rueckenschild_mass(m: Node3D, sk: Skeleton3D) -> float:
	var tr: Dictionary = lade_info().get("trachten", {}).get(String(m.get_meta("tracht", "")), {})
	var ul := sk.find_bone("upperarm_l"); var ur := sk.find_bone("upperarm_r")
	if not tr.has("volk") or ul < 0 or ur < 0: return 1.0
	var a := sk.get_bone_global_rest(ul).origin.distance_to(sk.get_bone_global_rest(ur).origin)
	return clampf(a / float(SCHULTER_MENSCH.get(String(tr.get("geschlecht", "M")), 0.384)), 0.4, 1.0)

## K1-041: dazu auf dem Rücken höchstens so viele Rumpflängen (Schulter bis Hüfte, Ruhe) hoch wie werte.json
## (rueckenschild.rumpf_hoechstens); am Rumpf gemessen haben die Völker für denselben Schild dasselbe Maß, an der Körperhöhe nicht. Der
## Turmschild reichte beim Zwerg (Schultern wie der Mensch, Faktor 1) bis an die Stiefel; an ihnen kippte er oben 28 cm vom Rücken weg
static func rueckenschild_faktor(m: Node3D, sk: Skeleton3D, was: String) -> float:
	var k := rueckenschild_mass(m, sk)
	var grenze := float(BrsHeld.lade().get("rueckenschild", {}).get("rumpf_hoechstens", INF))
	var ul := sk.find_bone("upperarm_l"); var bl := sk.find_bone("thigh_l")
	if ul < 0 or bl < 0: return k
	var ks := im_raum(m, sk)
	var rumpf := (ks * sk.get_bone_global_rest(ul)).origin.y - (ks * sk.get_bone_global_rest(bl)).origin.y
	var hs := schild_hoehe(was)
	return k if (hs.y - hs.x) * k <= grenze * rumpf else grenze * rumpf / (hs.y - hs.x)

## Chef 11.12., 08:22: Spalt eines Rückenschilds (Lage t, Ecken im Modell, Vorderseite +Z nach hinten) zu Körper und Kleidung, entlang
## der Schildachse. Feld in der Schildebene zu 2 cm: je Zelle die körpernächste Schildecke gegen die schildnächste Körperecke.
## Vector3(kleinster Spalt, kleinster im unteren Fünftel, kleinster im oberen Fünftel); INF, wo nichts gegenübersteht
static func schild_spalt(t: Transform3D, ecken: PackedVector3Array, koerper: PackedVector3Array) -> Vector3:
	var n := -t.basis.z.normalized()   # zum Körper
	var u := t.basis.x.normalized(); var w := t.basis.y.normalized()
	var zelle := 0.02
	var schild := {}   # Zelle -> größte Tiefe einer Schildecke zum Körper hin
	var w0 := INF; var w1 := -INF
	for e in ecken:
		var p := t * e
		var c := Vector2i(floori(p.dot(u) / zelle), floori(p.dot(w) / zelle))
		schild[c] = maxf(float(schild.get(c, -INF)), p.dot(n))
		w0 = minf(w0, p.dot(w)); w1 = maxf(w1, p.dot(w))
	var r := Vector3(INF, INF, INF)
	var fuenftel := (w1 - w0) * 0.2
	for q in koerper:
		var c := Vector2i(floori(q.dot(u) / zelle), floori(q.dot(w) / zelle))
		if not schild.has(c): continue
		var d := q.dot(n) - float(schild[c])
		r.x = minf(r.x, d)
		if q.dot(w) < w0 + fuenftel: r.y = minf(r.y, d)
		if q.dot(w) > w1 - fuenftel: r.z = minf(r.z, d)
	return r

## Chef 11.12., 08:22: Rückenschild an Körper und Kleidung legen: entlang seiner Achse zum Körper gerückt, bis an der nächsten Stelle nur
## die Luft (werte.json rueckenschild.luft; negativ: so tief in Umhang und Stoff) bleibt; nur heran, nie weiter weg (Zopf, Kapuze).
## Ohne Gegenüber bleibt t
## [luft_eigen]: statt der Luft aus werte.json (Rückenschild auf dem Umhang, daten/umhang.json „schild“)
static func anlegen_ruecken(t: Transform3D, ecken: PackedVector3Array, koerper: PackedVector3Array, luft_eigen := NAN) -> Transform3D:
	if ecken.is_empty() or koerper.is_empty(): return t
	var luft := float(BrsHeld.lade().get("rueckenschild", {}).get("luft", 0.0)) if is_nan(luft_eigen) else luft_eigen
	var sp := schild_spalt(t, ecken, koerper)
	if sp.x == INF: return t
	var tt := t
	tt.origin += -t.basis.z.normalized() * maxf(0.0, sp.x - luft)
	return tt

## Chef 11.12., 08:22: Punkte auf der ganzen Fläche des Bretts (ohne Griff, wie ohne_griff), etwa alle 1 cm: die Schilde haben große
## Flächen ohne Ecken, nur mit den Ecken stach der Umhang des Zwergs mitten durch das Brett
static func brett_punkte(was: String, rand: float) -> PackedVector3Array:
	var aus := PackedVector3Array()
	var d := Gebiet.lade_glb("res://daten/waffen/%s.bin" % was)
	if d == null: return aus
	for mi in d.find_children("*", "MeshInstance3D", true, false) + ([d] if d is MeshInstance3D else []):
		var tr := im_raum(d, mi)
		var me := (mi as MeshInstance3D).mesh
		for s in me.get_surface_count():
			var arr := me.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size()))
			for i in range(0, idx.size() - 2, 3):
				var a := tr * vs[idx[i]]; var b := tr * vs[idx[i + 1]]; var c := tr * vs[idx[i + 2]]
				if [a, b, c].any(func(p): return absf(p.x) < Halt.RAND_AB and -p.z > rand): continue
				var n := clampi(int(maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) / 0.01), 1, 60)
				for j in n + 1:
					for k in n + 1 - j:
						aus.append(a + (b - a) * (float(j) / n) + (c - a) * (float(k) / n))
	d.free()
	return aus

## Chef 11.12., 08:22: am Rücken steckt der Griff zwischen Brett und Rücken; von der Seite sah das Brett auf ihm wie auf einem Steg
## schwebend aus. Ohne die Dreiecke des Griffs (Mitte, |x| < Halt.RAND_AB, tiefer hinter dem Brett als der Rand: rand_hinten)
static func ohne_griff(mi: MeshInstance3D, rand: float) -> void:
	var alt := mi.mesh
	if alt == null: return
	var neu := ArrayMesh.new()
	for s in alt.get_surface_count():
		var arr := alt.surface_get_arrays(s)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size()))
		var griff := func(i: int) -> bool: return absf(vs[i].x) < Halt.RAND_AB and -vs[i].z > rand
		var bleibt := PackedInt32Array()
		for i in range(0, idx.size() - 2, 3):
			if griff.call(idx[i]) or griff.call(idx[i + 1]) or griff.call(idx[i + 2]): continue   # auch die Stege vom Brett zum Griff
			bleibt.append_array([idx[i], idx[i + 1], idx[i + 2]])
		arr[Mesh.ARRAY_INDEX] = bleibt
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		neu.surface_set_material(neu.get_surface_count() - 1, alt.surface_get_material(s))
	mi.mesh = neu

static func _haenge(m: Node3D, sk: Skeleton3D, bi: int, brust: Transform3D, was: String, t: Transform3D, nm: String) -> void:
	var ba := BoneAttachment3D.new()
	ba.name = nm
	ba.bone_name = sk.get_bone_name(bi)
	sk.add_child(ba)
	var d := Gebiet.lade_glb("res://daten/waffen/%s.bin" % was)
	if d == null: return
	d.transform = brust.affine_inverse() * t
	ba.add_child(d)
	if nm == "RueckenSchild":
		for sm in d.find_children("*", "MeshInstance3D", true, false) + ([d] if d is MeshInstance3D else []):
			if (sm as Node3D).transform.is_equal_approx(Transform3D.IDENTITY) or sm == d: ohne_griff(sm as MeshInstance3D, rand_hinten(was))
	Gebiet.male(d, null, 2, [])

# ---------------------------------------------------------------- 416.4 Rennen umformen (ohne Baum: Vorwaertskinematik aus den Spuren)
# Spuren je Knochen: {"rot": Spur, "pos": Spur}
static func _spuren(an: Animation) -> Dictionary:
	var sp := {}
	for t in an.get_track_count():
		var bn := String(an.track_get_path(t)).get_slice(":", 1)
		if bn == "": continue
		var ty := an.track_get_type(t)
		if not sp.has(bn): sp[bn] = {}
		var e: Dictionary = sp[bn]
		if ty == Animation.TYPE_ROTATION_3D: e["rot"] = t
		elif ty == Animation.TYPE_POSITION_3D: e["pos"] = t
	return sp

# Lage des Knochens b im Raum der Figur (raum = Skelett in der Figur) zur Zeit t; ab: Ersatz der Lage einzelner Knochen {Name: Vector3}
static func knochen_lage(an: Animation, sp: Dictionary, sk: Skeleton3D, raum: Transform3D, b: int, t: float, ab := {}) -> Transform3D:
	var kette := []
	var i := b
	while i >= 0:
		kette.push_front(i); i = sk.get_bone_parent(i)
	var g := raum
	for k in kette:
		var rest := sk.get_bone_rest(k)
		var n := sk.get_bone_name(k)
		var s: Dictionary = sp.get(n, {})
		var q: Quaternion = an.rotation_track_interpolate(s["rot"], t) if s.has("rot") else rest.basis.get_rotation_quaternion()
		var p: Vector3 = an.position_track_interpolate(s["pos"], t) if s.has("pos") else rest.origin
		if ab.has(n): p = ab[n]
		g = g * Transform3D(Basis(q), p)
	return g

# Zeiten der Bilder: die Schluessel der laengsten Spur (UAL: jedes Bild), dazu das Ende
static func _bilder(an: Animation) -> Array:
	var best := -1
	for t in an.get_track_count():
		if best < 0 or an.track_get_key_count(t) > an.track_get_key_count(best): best = t
	var z := []
	for k in an.track_get_key_count(best): z.append(an.track_get_key_time(best, k))
	if z.is_empty() or z[-1] < an.length - 0.0001: z.append(an.length)
	return z

# 417: Tempo ohne Gleiten an diesem Skelett (wie figurenprobe.gd schritt_tempo): je Ballen die Rueckwaertsgeschwindigkeit (Blick +Z) in den
# Proben hoechstens tol ueber seinem Tiefstand, Median; 0, wenn weniger als vier Proben
static func stand_tempo(an: Animation, sk: Skeleton3D, raum: Transform3D, tol := 0.02, n := 120) -> float:
	var sp := _spuren(an)
	var L := maxf(0.001, an.length)
	var vs := []
	for bn in ["ball_l", "ball_r"]:
		var b := sk.find_bone(bn)
		if b < 0: b = sk.find_bone(bn.replace("ball", "foot"))
		if b < 0: return 0.0
		var d := []; var h := []
		for j in n + 1:
			var o := knochen_lage(an, sp, sk, raum, b, L * j / n).origin
			d.append(o.z); h.append(o.y)
		var tief: float = h.min()
		for j in n:
			if h[j] < tief + tol and h[j + 1] < tief + tol: vs.append((d[j] - d[j + 1]) * n / L)
	if vs.size() < 4: return 0.0
	vs.sort()
	return maxf(float(vs[vs.size() / 2]), 0.0)

# 1589.3: wie stand_tempo in jede Richtung: Vector2(links, vor) in m/s, der Koerper kommt entgegen dem gleitenden Standfuss voran
# (Blick +Z, links +X); je Achse der Median der Proben hoechstens tol ueber dem Tiefstand (Messung 24.11.: das Tempo, bei dem der
# Median des Gleitens am kleinsten ist, lag 10 % zu hoch, der Fuss glitt im Film mit dem Koerper mit)
static func stand_vektor(an: Animation, sk: Skeleton3D, raum: Transform3D, tol := 0.02, n := 120) -> Vector2:
	var sp := _spuren(an)
	var L := maxf(0.001, an.length)
	var vx := []; var vz := []
	for bn in ["ball_l", "ball_r"]:
		var b := sk.find_bone(bn)
		if b < 0: b = sk.find_bone(bn.replace("ball", "foot"))
		if b < 0: return Vector2.ZERO
		var p := []
		for j in n + 1: p.append(knochen_lage(an, sp, sk, raum, b, L * j / n).origin)
		var tief: float = p.map(func(o): return o.y).min()
		for j in n:
			if p[j].y < tief + tol and p[j + 1].y < tief + tol:
				vx.append((p[j].x - p[j + 1].x) * n / L); vz.append((p[j].z - p[j + 1].z) * n / L)
	if vx.size() < 4: return Vector2.ZERO
	vx.sort(); vz.sort()
	return Vector2(vx[vx.size() / 2], vz[vz.size() / 2])

# 1589.3 (Messung 24.11.: in Walk_Bwd der UAL2 laeuft der Standfuss gegen den Koerper ungleich, 0,2 bis 1,55 m/s; auch die Fassung
# mit Wurzelbewegung (UAL2_RM, Wurzel gleichmaessig 1,31 m/s) laesst ihn dabei 0,1 bis 0,5 m/s gleiten): die Zeit so umlegen, dass
# der tiefere Ballen in Richtung r (links, vor) gleichmaessig zurueckgeht; dann traegt ein gleichmaessiger Weg (Tween) die Figur ohne
# Gleiten. Laenge der Bewegung bleibt; Ergebnis Tempo in m/s bei speed_scale 1, 0 ohne Messung
# Mindestschritt der neuen Zeit (Anteil des Mittels): wo der Fuss beim Abheben vor- und zurueckzuckt, wuerde die Zeit sonst so stark
# gestaucht, dass er springt (Messung Film 24.11., Standfuss 90 %: 0,1 -> 160 cm/s, 0,5 -> 111, 0,7 -> 97; Median 1,3 bis 1,8)
const KLEMME := 0.7
static func gleich_takten(an: Animation, sk: Skeleton3D, raum: Transform3D, r: Vector2, n := 120, geordnet := false) -> float:
	var sp := _spuren(an)
	var L := maxf(0.001, an.length)
	var bl := sk.find_bone("ball_l"); var br := sk.find_bone("ball_r")
	if bl < 0 or br < 0: return 0.0
	var pl := []; var pr := []
	for j in n + 1:
		pl.append(knochen_lage(an, sp, sk, raum, bl, L * j / n).origin)
		pr.append(knochen_lage(an, sp, sk, raum, br, L * j / n).origin)
	var s := []   # Tempo des Koerpers je Probe: Ruecklauf des tieferen Ballens in Richtung r
	for j in n:
		var p: Array = pl if pl[j].y + pl[j + 1].y < pr[j].y + pr[j + 1].y else pr
		var d: Vector3 = p[j] - p[j + 1]
		s.append(maxf(0.0, d.x * r.x + d.z * r.y) * n / L)
	var mittel: float = s.reduce(func(x, y): return x + y, 0.0) / n
	if mittel < 0.01: return 0.0
	var neu := PackedFloat32Array([0.0])   # neue Zeit je Probe; Mindestschritt KLEMME
	var summe := 0.0
	for j in n: summe += maxf(float(s[j]), KLEMME * mittel)
	for j in n: neu.append(neu[j] + L * maxf(float(s[j]), KLEMME * mittel) / summe)
	for t in an.get_track_count():
		var zeiten := PackedFloat64Array()
		for k in an.track_get_key_count(t):
			if k >= an.track_get_key_count(t): break   # unterwegs ist einer weggefallen (siehe unten, Fund 28.12.): den letzten gibt es nicht mehr
			var x := an.track_get_key_time(t, k) / L * n
			var i := clampi(int(x), 0, n - 1)
			if geordnet: zeiten.append(lerpf(neu[i], neu[i + 1], x - i))
			else: an.track_set_key_time(t, k, lerpf(neu[i], neu[i + 1], x - i))
		# geordnet (Schleichen): erst alle Schlüssel hinter das Ende, dann an ihren Platz. Sonst rückt einer an seinem Nachbarn vorbei, sie
		# tauschen die Nummern, und fällt er auf ihn, geht einer verloren. Die Kampfschritte bleiben, wie sie abgenommen sind (Fund 28.12.)
		for k in range(zeiten.size() - 1, -1, -1): an.track_set_key_time(t, k, zeiten[k] + 2.0 * L)
		for k in zeiten.size(): an.track_set_key_time(t, k, zeiten[k])
	return summe / n   # Tempo des Standfusses nach dem Umlegen (ausser, wo der Mindestschritt greift)

## 1589.3: Bewegung fuer einen Weg im Winkel w (rad, gegen den Uhrzeigersinn von oben, 0 = in Blickrichtung) zur Blickrichtung, fuer
## Welt und Kampf. {"name", "m_je_s" (Tempo bei speed_scale 1), "rueck" (nur ohne Kaufbewegung: Gehen rueckwaerts abspielen wie
## bisher), "dreht" (vorn und schraeg vorn, ohne Kaufbewegung auch seitlich: die Figur wendet sich zum Weg und geht vorwaerts)}
static func gang_wahl(ap: AnimationPlayer, w: float) -> Dictionary:
	var a := wrapi(roundi(wrapf(w, -PI, PI) / (PI / 4.0)), -4, 4)
	var n: String = RICHTUNG[a]
	if n != "Gehen" and ap and ap.has_animation(n) and float(ap.get_animation(n).get_meta("m_je_s", 0.0)) > 0.01:
		return {"name": n, "m_je_s": float(ap.get_animation(n).get_meta("m_je_s")), "rueck": false, "dreht": false}
	return {"name": "Gehen", "m_je_s": TAKT_GEHEN, "rueck": absi(a) >= 3, "dreht": absi(a) <= 2}

static func _beinlaenge(sk: Skeleton3D) -> float:
	var s := 0.0
	for bn in ["calf_l", "foot_l", "ball_l"]:
		var b := sk.find_bone(bn)
		if b >= 0: s += sk.get_bone_rest(b).origin.length()
	return s

# Hoehe beider Fuesse und des Beckens je Bild: {"zeit": [], "l": [], "r": [], "becken": []}; Fuss am Ballen (Spike, rennen_4164:
# im Lauf hebt sich die Ferse im Stand, der Knoechel stieg ueber 2 cm und galt als Flug)
static func renn_hoehen(an: Animation, sk: Skeleton3D, raum: Transform3D) -> Dictionary:
	var sp := _spuren(an)
	var fl := sk.find_bone("ball_l"); var fr := sk.find_bone("ball_r"); var pe := sk.find_bone("pelvis")
	if fl < 0 or fr < 0: fl = sk.find_bone("foot_l"); fr = sk.find_bone("foot_r")
	var h := {"zeit": _bilder(an), "l": [], "r": [], "becken": []}
	for t in h["zeit"]:
		h["l"].append(knochen_lage(an, sp, sk, raum, fl, t).origin.y)
		h["r"].append(knochen_lage(an, sp, sk, raum, fr, t).origin.y)
		h["becken"].append(knochen_lage(an, sp, sk, raum, pe, t).origin.y)
	return h

static func rennen_umformen(an0: Animation, sk: Skeleton3D, raum: Transform3D, flug: float, hub: float) -> Animation:
	var an := an0.duplicate(true) as Animation
	var sp := _spuren(an)
	var h := renn_hoehen(an0, sk, raum)
	var zeit: Array = h["zeit"]
	var tl: float = h["l"].min(); var tr: float = h["r"].min(); var bm: float = h["becken"].min()
	# Becken: Heben ueber den Tiefstand auf hub gedaempft, im Raum der Figur senkrecht, zurueck in den Raum des Elternknochens.
	# Lauf 1 (01.11., 12:4x, rennen_kauf_4164: Ballen bei A 2,2 cm, bei B 3,0 cm unter dem Boden): das Becken senkte sich auch, wenn ein
	# Fuss stand. Gesenkt wird hoechstens so weit, wie der tiefere Ballen ueber seinem Tiefstand ist (das Becken traegt beide Fuesse mit)
	var pe := sk.find_bone("pelvis")
	var bl := sk.find_bone("ball_l"); var br := sk.find_bone("ball_r")
	if bl < 0 or br < 0: bl = sk.find_bone("foot_l"); br = sk.find_bone("foot_r")
	if hub != 1.0 and sp.get("pelvis", {}).has("pos"):
		var st: int = sp["pelvis"]["pos"]
		var eltern := sk.get_bone_parent(pe)
		for k in an.track_get_key_count(st):
			var t := an.track_get_key_time(st, k)
			var y := knochen_lage(an0, sp, sk, raum, pe, t).origin.y
			var b := knochen_lage(an0, sp, sk, raum, eltern, t).basis if eltern >= 0 else raum.basis
			var frei := maxf(0.0, minf(knochen_lage(an0, sp, sk, raum, bl, t).origin.y - tl, knochen_lage(an0, sp, sk, raum, br, t).origin.y - tr))
			var d := b.inverse() * Vector3(0, -minf((1.0 - hub) * (y - bm), frei), 0)
			an.track_set_key_value(st, k, (an.track_get_key_value(st, k) as Vector3) + d)
	# Zeit: Bilder ohne Fuss am Boden (2 cm ueber seinem Tiefstand) laufen flug-mal so schnell
	if flug != 1.0:
		var gew := []
		for i in zeit.size(): gew.append(1.0 if (h["l"][i] < tl + 0.02 or h["r"][i] < tr + 0.02) else 1.0 / flug)
		var neu := [0.0]
		for i in zeit.size() - 1: neu.append(neu[i] + (zeit[i + 1] - zeit[i]) * (gew[i] + gew[i + 1]) / 2.0)
		for t in an.get_track_count():
			for k in an.track_get_key_count(t):
				an.track_set_key_time(t, k, _abbild(an0.track_get_key_time(t, k), zeit, neu))
		an.length = neu[-1]
	return an

# 417 Fassung „A“ (WAFFEN_RENNEN): Rennen A (a0, schon umgeformt) mit den Armen der Paketbewegung p0. Arme = Schluesselbein und alles
# darunter (Hand, Finger; die Waffe sitzt an der Faust, tragen.gd); Beine, Becken, Ruecken, Kopf aus A. Je Bild von A die Pose des Arms
# aus p0 in derselben Schrittphase (0 rechter Ballen setzt auf, 0,5 linker; Held.schritt_phase), damit der Arm gegen das Bein schwingt
static func rennen_mischen(a0: Animation, p0: Animation, sk: Skeleton3D, raum: Transform3D) -> Animation:
	var an := a0.duplicate(true) as Animation
	var arm := {}
	for i in sk.get_bone_count():
		var j := i
		while j >= 0:
			if sk.get_bone_name(j).begins_with("clavicle_"):
				arm[sk.get_bone_name(i)] = true
				break
			j = sk.get_bone_parent(j)
	for t in range(an.get_track_count() - 1, -1, -1):
		if arm.has(String(an.track_get_path(t)).get_slice(":", 1)): an.remove_track(t)
	# Stellvertreter nur fuer die Phase (Laenge und Tritte), die Bibliothek bleibt unberuehrt
	var za := Animation.new(); za.length = a0.length
	var zp := Animation.new(); zp.length = p0.length
	var ta := tritte(a0, sk, raum); var tp := tritte(p0, sk, raum)
	if ta.x >= 0.0 and tp.x >= 0.0:
		za.set_meta("tritt", ta); zp.set_meta("tritt", tp)
	var zeiten := _bilder(a0)
	for t in p0.get_track_count():
		if p0.track_get_type(t) != Animation.TYPE_ROTATION_3D: continue
		if not arm.has(String(p0.track_get_path(t)).get_slice(":", 1)): continue
		var nt := an.add_track(Animation.TYPE_ROTATION_3D)
		an.track_set_path(nt, p0.track_get_path(t))
		for z in zeiten:
			var zt := Held.schritt_zeit(zp, Held.schritt_phase(za, z))
			an.rotation_track_insert_key(nt, z, p0.rotation_track_interpolate(t, zt))
	an.set_meta("gemischt", [ta, tp])
	return an

# K1-146 (Chef 02.01., 14:51: „Hohlbrusthette, die Schultern sind voll nach vorne gezogen“): rennen_mischen setzt die Schlüsselbeine der
# Pakete (gegen deren eigene Brust gedreht) auf die Brust der UAL; die Schultern standen 33 bis 75 Grad vor, ohne Waffe 0 bis 4 zurück.
# Darum im Gang der getragenen Waffe die Schlüsselbeine aus Gehen und Rennen ohne Waffe; Drehung und Schwung der Hände (Klinge, Bogen,
# Schaft) bleiben aus dem Paket, die Ellbogen gleichen aus. Werte und was die Hände mitgehen: werte.json „gang_schulter“. Nur die Figur
# auf der Karte: im Kampf gibt es keinen getragenen Gang, er bleibt
static var schulter_vorrat := {}   # Bewegung, Werte und Skelett -> Bewegung
static func gang_schultern(m: Node3D, sk: Skeleton3D, ap: AnimationPlayer, gang: String) -> void:
	var r: Dictionary = BrsHeld.lade().get("gang_schulter", {})
	if float(r.get("anteil", 0.0)) <= 0.0: return
	var hw: Array = (r.get("haende", {}) as Dictionary).get(gang, [])
	var lib := ap.get_animation_library("")
	for wort: String in ["Gehen", "Rennen"]:
		var n := wort + "_" + gang
		if not lib.has_animation(n) or not lib.has_animation(wort) or lib.get_animation(n).has_meta("schulter"): continue
		var k := "%s|%s|%s|%s" % [n, r, m.get_meta("bew_kennung", ""), lib.get_animation(n).length]
		if not schulter_vorrat.has(k): schulter_vorrat[k] = _schultern_wie(lib.get_animation(n), lib.get_animation(wort), sk, im_raum(m, sk), r, hw)
		lib.remove_animation(n)
		lib.add_animation(n, (schulter_vorrat[k] as Animation).duplicate(true))

static func _schultern_wie(an0: Animation, ohne: Animation, sk: Skeleton3D, raum: Transform3D, r: Dictionary, hw: Array) -> Animation:
	var an := an0.duplicate(true) as Animation
	an.set_meta("schulter", true)
	var sp := _spuren(an0); var so := _spuren(ohne)
	var arme := []
	for s: String in ["l", "r"]:
		var ks := ["clavicle_" + s, "upperarm_" + s, "lowerarm_" + s, "hand_" + s]
		if ks.any(func(x: String) -> bool: return sk.find_bone(x) < 0 or not sp.get(x, {}).has("rot")) or not so.get(ks[0], {}).has("rot"): return an
		arme.append(ks.map(func(x: String) -> int: return sk.find_bone(x)))
	var spur := func(b: int) -> int: return int(sp[sk.get_bone_name(b)]["rot"])
	var hand_weg := Vector3(hw[0], hw[1], hw[2]) if hw.size() == 3 else Vector3.ZERO
	var zeiten := _bilder(an0)
	var neu := {}
	for z: float in zeiten:
		for a: Array in arme:
			var brust := knochen_lage(an0, sp, sk, raum, sk.get_bone_parent(a[0]), z)
			var l := [brust]
			for b: int in a: l.append((l[-1] as Transform3D) * Transform3D(Basis(an0.rotation_track_interpolate(spur.call(b), z)), sk.get_bone_rest(b).origin))
			var u0 := (l[2] as Transform3D).origin; var e0 := (l[3] as Transform3D).origin; var h0 := (l[4] as Transform3D).origin
			var l1 := u0.distance_to(e0); var l2 := e0.distance_to(h0)
			var lot := brust.basis * (raum * sk.get_bone_global_rest(sk.get_bone_parent(a[0]))).basis.inverse()   # Brust gegen die Ruhe
			var h := h0 + lot * hand_weg * (l1 + l2)
			var weit := (l1 + l2) * float(r["arm_hoechstens"])
			var qa := an0.rotation_track_interpolate(spur.call(a[0]), z)
			var qo := ohne.rotation_track_interpolate(so[sk.get_bone_name(a[0])]["rot"], z * ohne.length / an0.length)
			# so weit zurück wie im Gang ohne Waffe. Fassen beide Hände die Waffe („haende“), bleibt die Schulter gerade so weit vorn, dass der
			# Arm bis zum Schaft reicht; sonst kommt die Hand mit, wo der Arm zu kurz ist
			var vor := 0.0; var gut := float(r["anteil"])
			var schulter := func(k: float) -> Vector3: return brust * (sk.get_bone_rest(a[0]).origin + Basis(qa.slerp(qo, k)) * sk.get_bone_rest(a[1]).origin)
			if hw.size() == 3 and h.distance_to(schulter.call(gut)) > weit:
				for i in 10:
					var k := (vor + gut) * 0.5
					if h.distance_to(schulter.call(k)) > weit: gut = k
					else: vor = k
				gut = vor
			var q := qa.slerp(qo, gut)
			var c := brust * Transform3D(Basis(q), sk.get_bone_rest(a[0]).origin)
			var u: Vector3 = schulter.call(gut)
			if hw.size() != 3:
				h += (u - u0) * float(r["hand_mit"]) + lot * Vector3(signf(sk.get_bone_global_rest(a[1]).origin.x), 0, 0) * float(r["hand_aus"]) * (l1 + l2)
			var v := h - u
			var d := clampf(v.length(), absf(l1 - l2) * 1.01, weit)
			v = v.normalized()
			# Ellbogen in der Ebene von vorher, mit der Linie Schulter-Hand gedreht
			var v0 := (h0 - u0).normalized()
			var quer := Quaternion(v0, v) * (e0 - u0)
			quer = (quer - v * quer.dot(v)).normalized()
			var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
			var e := u + v * x + quer * sqrt(maxf(0.0, l1 * l1 - x * x))
			var ob := Basis(Quaternion((e0 - u0).normalized(), (e - u).normalized())) * (l[2] as Transform3D).basis.orthonormalized()
			var ub := Basis(Quaternion((h0 - e0).normalized(), (u + v * d - e).normalized())) * (l[3] as Transform3D).basis.orthonormalized()
			var hb := (l[4] as Transform3D).basis.orthonormalized()
			var cb := c.basis.orthonormalized()
			for p: Array in [[a[0], q], [a[1], (cb.inverse() * ob).get_rotation_quaternion()], [a[2], (ob.inverse() * ub).get_rotation_quaternion()], [a[3], (ub.inverse() * hb).get_rotation_quaternion()]]:
				if not neu.has(p[0]): neu[p[0]] = []
				neu[p[0]].append(p[1])
	for b: int in neu:
		var t: int = spur.call(b)
		for i in range(an.track_get_key_count(t) - 1, -1, -1): an.track_remove_key(t, i)
		for i in zeiten.size(): an.rotation_track_insert_key(t, zeiten[i], neu[b][i])
	return an

static func _abbild(t: float, zeit: Array, neu: Array) -> float:
	for i in zeit.size() - 1:
		if t <= zeit[i + 1]:
			var a: float = (t - zeit[i]) / maxf(0.000001, zeit[i + 1] - zeit[i])
			return lerpf(neu[i], neu[i + 1], clampf(a, 0.0, 1.0))
	return neu[-1]

# ---------------------------------------------------------------- 475 Leute auf dem Kaufkoerper
# Chef 03.11., 07:45/07:47 („die NPCs alle noch ganz schrecklich … mit individuellem Gesicht und nicht nur das Standard-Volksgesicht“):
# jede Person des Dorfs als Kaufkoerper in ihrer Kleidung (held_klassen.py LEUTE_KAUF: daten/held_L_<id>_<M|W>.bin, leute-kauf.json)
# mit eigenem Gesicht aus den Wahlen des Kaufkopfs (leute.json „kauf“: form, frisur, bart, statur; Liste Person -> Wahl im Vorrat,
# Zu 475), Haut- und Haarton der Person (leute.json haut, haar), Haltung (gebeugt, kopfhaltung), Kind und Zwerg: Groesse und Kopf.
# Ohne Kaufdateien null: dann bleibt die alte Figur (daten/leute/<id>.bin)
const LEUTE_KAUF := "res://daten/leute-kauf.json"
const LEUTE_LISTE := "res://daten/leute/leute.json"
static var leute_liste := {}
static var leute_kauf := {}

static func person_daten(id: String) -> Dictionary:
	if leute_liste.is_empty() and FileAccess.file_exists(LEUTE_LISTE):
		var j = JSON.parse_string(FileAccess.get_file_as_string(LEUTE_LISTE))
		if j is Dictionary: leute_liste = j
	return leute_liste.get(id, {})

# Modellname der Person (L_<id>_<M|W>), leer ohne Kaufdatei
static func person_modell(id: String) -> String:
	var p := person_daten(id)
	if (p.get("kauf", {}) as Dictionary).is_empty(): return ""
	if leute_kauf.is_empty() and FileAccess.file_exists(LEUTE_KAUF):
		var j = JSON.parse_string(FileAccess.get_file_as_string(LEUTE_KAUF))
		if j is Dictionary: leute_kauf = j
	var mo := "L_%s_%s" % [id, "W" if String(p.get("sex", "m")) == "w" else "M"]
	if not leute_kauf.get("trachten", {}).has(mo): return ""
	if not FileAccess.file_exists("res://daten/held_%s.bin" % mo) or not FileAccess.file_exists("res://daten/bewegungen.bin"): return ""
	return mo

# 1044: Personen mit Damenstand (Haltung.dame); Lyra (Vorentscheid Sokrates 13.11., 00:09), nach „Lyra passt“ (02:30) alle Frauen
# ausserhalb des Kampfs aus leute.json (sex w): die Heldin nicht
# 1044 zurueck bis auf Lyra (Chef 13.11., 09:35: „Hände vorne, Quatsch. Macht vielleicht die Priesterin, aber alle anderen können doch
# ganz normal stehen“): Damenstand nur Lyra; die anderen wieder normaler Stand mit Ruhebewegung (je Figur eigene folgt im Neubau)
const DAMEN := ["lyra"]
# 1044 zurueck (Sokrates nach Chef 09:35: „je Figur eine eigene, passend zum Wesen in LISTE-FIGUREN … keine zwei gleich“): neben
# Stehen (Idle_Loop mit eigenem Atem, Gebiet.atem_an) die Ruhebewegungen je Person aus der UAL Pro (held_klassen.py BEWEGUNGEN):
# Stehen_2 Umsehen, Gesten Reden, Ruhe_Tresen (Counter_Idle_Loop, die Haende auf dem Tresen), Ruhe_Trinken (Drink), Ruhe_Weinen
# (Crying), Ruhe_Greifen (Interact). Alt (MapFolk.kt 424-490): eigene Schleifen hatten nur Garrick (Haende am Feuer waermen, in den
# Wald spaehen) und Rowena hinter dem Tresen (wischen, einschenken), alle anderen ruhten gleich; uebernommen: Garrick spaeht und greift
# zum Feuer, Rowena und Thessa stehen am Tresen (karten.json: beide hinter der Tresenreihe K); besser: jede Person eine eigene Auswahl.
# Aldric wuerdevoll, besorgt: umsehen, reden. Osric sanft, Hand wie zum Segen: greifen, umsehen. Jorin Wache: umsehen. Thessa
# geschaeftstuechtig: Tresen, reden, greifen. Borin Becher: trinken. Garrick wortkarg am Feuer: umsehen, greifen, trinken. Morwen
# verschlossen, Kraeuter: greifen. Gwenna trauernd: weinen, umsehen. Pim neugierig: greifen, reden, umsehen. Bram bodenstaendig:
# greifen, trinken. Liska klatschfreudig: reden. Lyra (Damenstand) wie bisher
# Gwenna weint nur gelegentlich (Sokrates 13.11., 09:48: „nicht in Dauerschleife“): ein Eintrag mehrfach zaehlt mehrfach, bei ihr jede
# vierte Ruhebewegung, sonst umsehen
# K1-144 (Chef 02.01., 12:28/12:29): dazu Geminis Gewichtsverlagerung (nicht bei Jorin und Aldric: ihr Speer oder Stab steht am Boden
# und hüpfte mit, tragen.gd _stab; nicht bei Lyra: Damenstand), Osric meist mit den Händen auf dem Rücken, Pim winkt
# selten (leute.gd stand_anim)
const RUHE_JE := {"aldric": ["Stehen_2", "Gesten"], "rowena": ["Ruhe_Tresen", "Gesten", "Wischen", "Wischen", Gebiet.GEWICHT], "osric": [Gebiet.RUECKEN, Gebiet.RUECKEN, Gebiet.RUECKEN, "Ruhe_Greifen", "Stehen_2", Gebiet.GEWICHT],
	"jorin": ["Stehen_2"], "thessa": ["Ruhe_Tresen", "Gesten", "Ruhe_Greifen", Gebiet.GEWICHT], "borin": ["Ruhe_Trinken", Gebiet.GEWICHT],
	"garrick": ["Waermen", "Waermen", "Spaehen", "Stehen_2", "Hocken", "Ruhe_Greifen", "Ruhe_Trinken", Gebiet.GEWICHT], "morwen": ["Ruhe_Greifen", Gebiet.GEWICHT], "gwenna": ["Stehen_2", "Stehen_2", "Stehen_2", "Ruhe_Weinen", Gebiet.GEWICHT],
	"pim": ["Ruhe_Greifen", "Gesten", "Stehen_2", Gebiet.WINKEN, Gebiet.GEWICHT], "bram": ["Ruhe_Greifen", "Ruhe_Trinken", Gebiet.GEWICHT], "liska": ["Gesten", Gebiet.GEWICHT]}
# 11.12. (Chef 06:29, Garrick „genau eine Bewegung“; alt MapFolk.kt squatAt): Garrick spaeht oefter, hockt am Feuer (Hocken als Folge,
# daten/ruhe.json), nachts sitzt er am Boden (ruhe_nacht_von)
static func ruhe_von(id: String) -> Array:
	return ["Stehen"] + RUHE_JE.get(id, Gebiet.RUHE.slice(1))

# 11.12.: Ruhebewegungen nachts (daten/ruhe.json „nacht“), ohne Eintrag wie tags
static func ruhe_nacht_von(id: String) -> Array:
	var n: Array = Leute.ruhe_daten().get("nacht", {}).get(id, [])
	return ["Stehen"] + n if not n.is_empty() else ruhe_von(id)

static func person(id: String, mats: Array) -> Node3D:
	var mo := person_modell(id)
	if mo == "": return null
	var p := person_daten(id)
	var ka: Dictionary = p["kauf"]
	var fertig := bool((leute_kauf.get("trachten", {}).get(mo, {}) as Dictionary).get("fertig", false))
	lade_info()
	if not info.has("trachten"): info["trachten"] = {}
	info["trachten"][mo] = leute_kauf["trachten"][mo]   # haare(): Lage des Kopfs dieses Modells
	var g := mo.right(1).to_lower()
	var kopf := String(p.get("kopf", "haar"))
	var a := {"form": String(ka.get("form", "")), "frisur": String(ka.get("frisur", "")), "bart": String(ka.get("bart", "")),
		"geschlecht": g, "statur": String(ka.get("statur", "normal")), "haut_rgb": String(p.get("haut", "D4A27C")),
		"haar_rgb": String(p.get("haar", "5E3C26"))}
	if kopf in ["helm", "tuch", "kapuze"]: a["frisur"] = ""   # unter Helm, Kopftuch, Kapuze kein Haar (wie Archiv 376.1)
	var w := {"herkunft": "", "modell": mo, "kapuze": kopf == "kapuze", "aussehen": a, "volk": "HUMAN", "fertig": fertig,
		"ausruestung": {"MAIN_HAND": {"base": String(p["traegt"])}} if String(p.get("traegt", "")) != "" else {}}
	Messung.teil("Vorlauf")
	var m := baue(w, mats)
	if m == null: return null
	if not fertig:
		gesicht(m, ka.get("gesicht", {}))
		Messung.teil("Gesicht")
	m.name = "Person_" + id
	m.scale = Vector3.ONE * float(ka.get("groesse", p.get("groesse", 1.0)))
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	ruecken_tragen(m, sk, RUECKEN_JE.get(id, []))   # 531
	var kh: Array = p.get("kopfhaltung", [0, 0, 0])
	var h := Haltung.new()
	h.name = "Haltung"
	h.gebeugt = float(p.get("gebeugt", 0.0))
	h.kopf = Vector3(float(kh[0]), float(kh[1]), float(kh[2]))
	h.kopf_gross = 1.0 if fertig else float(ka.get("kopf", 1.0))
	h.dame = id in DAMEN   # 1044
	h.grund = not h.dame   # 1044 Grundstand
	h.arme = p.get("arme", {}) if p.get("arme", {}) is Dictionary else {}
	if String(p.get("traegt", "")) != "": h.arme["R"] = "traegt"   # die Faust haelt das Ding (leute.gd baue_ding), nicht stellen
	h.anim = m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	sk.add_child(h)
	for c in sk.get_children():   # das Ding erst nach der Haltung in die Faust, sonst beugt sie die Hand vom Schaft weg (Aldric 6 cm)
		if c is Tragen: sk.move_child(c, -1)
	Messung.teil("Haltung")
	return m

# 475 (Chef 04.11., 13:26: „Borik, Bran und Ostik sehen sich aus, als ob sie eineiige Zwillinge wären … ein Gesicht definiert sich über die
# Form des Gesichts“): Gesicht je Person aus den Reglern des Kopfs (kopf.py REGLER, EINHEIT; held_klassen.py Schluessel „r_<regler>“),
# an Haut, Augen, Brauen, Haar und Bart gleich; g = {regler: Wert} wie kopf.form_aus
const EINHEIT := {"breite": 0.1, "kiefer": 0.1, "laenge": 0.1, "kinn": 0.01, "nase": 0.1, "wangen": 0.01, "brauen": 0.01, "ohren": 0.1, "augen": 0.01,
	"hoecker": 0.01, "nasenbreite": 0.1, "spitze": 0.01, "augen_gross": 0.1, "augen_schmal": 0.1, "augen_tief": 0.01, "bdick": 0.1, "bwinkel": 0.01}   # Lauf 2: Form (kopf.py)
static func gesicht(m: Node3D, g: Dictionary) -> void:
	if g.is_empty(): return
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var me := (mi as MeshInstance3D).mesh as ArrayMesh
		if me == null: continue
		for i in me.get_blend_shape_count():
			var bn := String(me.get_blend_shape_name(i))
			if bn.begins_with("r_") and EINHEIT.has(bn.substr(2)):
				(mi as MeshInstance3D).set_blend_shape_value(i, float(g.get(bn.substr(2), 0.0)) / float(EINHEIT[bn.substr(2)]))

# 475: Haltung der Person nach der Bewegung: gebeugt (Grad, auf spine_01..03 verteilt, nach vorn), Kopf [nicken, drehen, neigen] (Grad,
# auf neck_01 und Head), Kopfgroesse (Kind, Zwerg). Figur blickt nach +Z: nach vorn beugen = um +X
class Haltung extends SkeletonModifier3D:
	var gebeugt := 0.0
	var kopf := Vector3.ZERO
	var kopf_gross := 1.0
	var nick := 0.0   # 11.12.: Grad nach vorn dazu (leute.gd einnicken: Garrick nickt nachts am Feuer ein)
	# 1044 (Chef 12.11., 16:08; Vorentscheid Sokrates 13.11., 00:09, Weg 2): Frauen stehen ausserhalb des Kampfs wie eine Dame, nicht
	# breitbeinig wie die UAL-Ruhe: Fuesse zusammen, Gewicht auf dem rechten Bein (Becken dorthin, linke Huefte sinkt, linkes Knie locker
	# vor), aufrecht, Haende vorn uebereinander (rechte oben); das Atmen der Ruhe bleibt (nur Lage, keine eigene Zeit). Nur in „Stehen…“,
	# beim Gehen blendet es in DAME_BLENDE s aus. Wer: DAMEN (hier statt in leute.json, das in die Kennung der Kaufmodelle geht, 854);
	# anim setzt person()
	var dame := false
	var anim: AnimationPlayer
	var dame_w := -1.0
	var dame_mass := Vector2.ZERO   # Fuesse, Handgelenke auseinander in Hueftbreiten nach dem letzten _dame (dame_1044; ausserhalb der Modifikation zeigt das Skelett wieder die Bewegung)
	var _dame_t := 0
	# 1144 (Chef 13.11., 14:49, Lyra in Graks Halle: „Die steht aber noch da, ob es angekettet wäre“): mit den Händen vorn wirkt der
	# Damenstand in der Halle wie gefesselt. Bei „Die Ketten fallen klirrend zu Boden“ (befreie) reibt sie die Handgelenke, erst die
	# rechte Hand über das linke, dann umgekehrt (REIB_S), dann sinken die Arme und sie steht frei (SINK_S); danach ohne Damenstand
	var frei_seit := -1
	const REIB_S := 2.0
	const SINK_S := 0.8
	func befreie() -> void:
		if dame and frei_seit < 0: frei_seit = Time.get_ticks_msec()
	## 1144: [Reiben 0–1 (welche Hand reibt: 0 rechte, 1 linke), Gewicht des Damenstands] t s nach befreie
	static func frei_phase(t: float) -> Vector2:
		if t < REIB_S: return Vector2(0.0 if t < REIB_S * 0.5 else 1.0, 1.0)
		return Vector2(-1.0, 1.0 - smoothstep(0.0, 1.0, (t - REIB_S) / SINK_S))
	func _drehe(sk: Skeleton3D, i: int, r: Basis) -> void:
		var g := sk.get_bone_global_pose(i)
		var pa := sk.get_bone_parent(i)
		var pg := sk.get_bone_global_pose(pa) if pa >= 0 else Transform3D.IDENTITY
		sk.set_bone_pose_rotation(i, (pg.basis.orthonormalized().inverse() * (r * g.basis.orthonormalized())).get_rotation_quaternion())
	func _process_modification() -> void:
		var sk := get_skeleton()
		if sk == null: return
		if absf(gebeugt) > 0.1:
			for n in ["spine_01", "spine_02", "spine_03"]:
				var i := sk.find_bone(n)
				if i >= 0: _drehe(sk, i, Basis(Vector3.RIGHT, deg_to_rad(gebeugt / 3.0)))
		var kk := kopf + Vector3(nick, 0.0, 0.0)
		if kk.length() > 0.1:
			var r := Basis(Vector3.UP, deg_to_rad(kk.y)) * Basis(Vector3.RIGHT, deg_to_rad(kk.x)) * Basis(Vector3.BACK, deg_to_rad(kk.z))
			var q := r.get_rotation_quaternion()
			for n in ["neck_01", "Head"]:
				var i := sk.find_bone(n)
				if i >= 0: _drehe(sk, i, Basis(Quaternion.IDENTITY.slerp(q, 0.5)))
		var h := sk.find_bone("Head")
		if h >= 0 and absf(kopf_gross - 1.0) > 0.001: sk.set_bone_pose_scale(h, Vector3.ONE * kopf_gross)
		if dame: _dame(sk)
		elif grund: _grund(sk)

	# 1044 wiederholt (Chef 15.11., 21:50, Film 1040.1: „steht in Kampfstellung … dass die Damen und Frauen so stehen, wie es zur Rolle
	# passt?“; t283.3 Osric): Ursache gemessen (UAL1.glb, erstes Bild): Idle_Loop und alle UAL-Ruhen daraus (Umsehen, Reden, Fackel)
	# stehen mit den Knoecheln 3,0 Abstaende der Hueftgelenke auseinander, Knie 14-21 Grad gebeugt, Oberarm 26 Grad abgespreizt; eine
	# ruhige Stehbewegung ohne Kampfstand hat die UAL nicht (Protofactor IdleUnarmed 1,6, IdleWizard 1,4, aber ohne Reden, Tresen,
	# Trinken auf demselben Stand). Dazu las die Armhaltung je Person (leute.json „arme“: Bram Hand in der Seite, Osric Haende auf dem
	# Ruecken …) nur das alte Geruest (rig.py arm_ziel), der Kaufkoerper (475) nicht mehr. Darum hier, wie der Damenstand ueber jeder
	# Bewegung: in der Ruhe (Stehen…, Ruhe_…, Gesten) Fuesse etwa hueftbreit (GRUND_FUSS), Knie fast gestreckt (das Becken hebt sich,
	# GRUND_STRECK); in Stehen und beim Umsehen (K1-144: nicht in Stehen_2, sonst neigte sich nur der Kopf, die Hand kam nie)
	# dazu die Arme je Person (haengen, huefte, ruecken, guertel, brust; „vorn“ haengt, Chef
	# 13.11., 09:35: „Hände vorne, Quatsch“), sonst die Arme der Bewegung (Reden, Tresen, Trinken …). Beim Gehen blendet es aus.
	var grund := false
	var arme: Dictionary = {}
	var grund_w := -1.0
	var arm_w := -1.0
	# 11.12. (Bildpruefer Garrick-Film: Aufstehen aus dem Hocken „springt in 2 Bildern“): der Grundstand blendet so lange wie die
	# Bewegung (leute.gd setzt es bei jedem Wechsel, daten/ruhe.json blende), in Spielzeit statt Uhrzeit
	var grund_blende := DAME_BLENDE
	var _grund_t := 0
	var grund_mass := Vector3.ZERO   # Knoechel auseinander in Hueftgelenkabstaenden, Knie links/rechts gebeugt (Grad), nach dem letzten _grund
	const GRUND_FUSS := 1.25
	const GRUND_STRECK := 0.997   # Hueftgelenk bis Knoechel in Beinlaengen: Knie etwa 9 Grad gebeugt
	const ARM_RUHE := ["Stehen", Gebiet.UMSEHEN, Gebiet.GEWICHT, Gebiet.RUECKEN]   # Osric: so liegen die Hände ineinander
	# K1-144: in diesen Ruhen wandert das Becken, die Füße bleiben, wo sie in Stehen standen (sonst zog die Mitte der Hüften sie mit),
	# auch solange danach in Stehen zurückgeblendet wird
	const FUSS_FEST := [Gebiet.UMSEHEN, Gebiet.GEWICHT, Gebiet.RUECKEN, Gebiet.WINKEN]
	var steht_s := 0.0
	var stand_fuss := []   # Knöchel links, rechts nach 1 s Stehen, im Raum des Geruests
	# 4.3 (Chef 08.12.: Gwenna „als würde sie gleich einen Kung-Fu-Roundkick machen … wie eine normale Dorffrau“): die Stehbewegungen
	# der Taetigkeiten (karten.json „taetigkeiten“) aus derselben breiten UAL-Ruhe stehen ebenso im Grundstand
	const GRUND_AUCH := ["Gesten", "Arme_Verschraenkt", "Ja_Nicken", "Kopf_Nein", "Tresen_Zeigen"]
	func _grund(sk: Skeleton3D) -> void:
		var jetzt := Time.get_ticks_msec()
		var cur := String(anim.current_animation) if anim else "Stehen"
		var soll := 1.0 if cur.begins_with("Stehen") or cur.begins_with("Ruhe_") or cur in GRUND_AUCH else 0.0
		var soll_a := 1.0 if cur in ARM_RUHE else 0.0
		var dt := clampf(get_process_delta_time(), 0.0, 0.1) / maxf(grund_blende, 0.01)
		grund_w = soll if grund_w < 0.0 else move_toward(grund_w, soll, dt)
		arm_w = soll_a if arm_w < 0.0 else move_toward(arm_w, soll_a, dt)
		_grund_t = jetzt
		if grund_w < 0.01: return
		var b := {}
		for n in ["pelvis", "thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r", "upperarm_l", "upperarm_r", "lowerarm_l",
				"lowerarm_r", "hand_l", "hand_r", "spine_03"]:
			b[n] = sk.find_bone(n)
			if b[n] < 0: return
		var g := func(n: String) -> Vector3: return sk.get_bone_global_pose(b[n]).origin
		var hl: Vector3 = g.call("thigh_l"); var hr: Vector3 = g.call("thigh_r")
		var links := hl - hr; links.y = 0.0
		var breite := links.length()
		if breite < 0.001: return
		links /= breite
		var vorn := links.cross(Vector3.UP).normalized()
		var zehen := Vector3.ZERO
		for e in ["_l", "_r"]:
			var ib := sk.find_bone("ball" + e)
			if ib >= 0: zehen += sk.get_bone_global_pose(ib).origin - sk.get_bone_global_pose(b["foot" + e]).origin
		zehen.y = 0.0
		if zehen.length() > 0.001: vorn = zehen.normalized()
		var w := smoothstep(0.0, 1.0, grund_w)
		var fuesse := [sk.get_bone_global_pose(b["foot_l"]), sk.get_bone_global_pose(b["foot_r"])]
		var mitte := (hl + hr) * 0.5
		# Ziel je Knoechel: seitlich GRUND_FUSS/2 Hueftgelenkabstaende von der Mitte, vor/zurueck halb wie in der Bewegung, Hoehe bleibt
		var zf := []
		if cur != "Stehen" and not cur in FUSS_FEST: stand_fuss = []
		var fest := not stand_fuss.is_empty() and (cur != "Stehen" or steht_s <= 1.0)
		for s in 2:
			var f0: Vector3 = fuesse[s].origin
			var rel := f0 - mitte
			var seite := (1.0 if s == 0 else -1.0) * GRUND_FUSS * 0.5 * breite
			var z: Vector3 = mitte + links * seite + vorn * (rel.dot(vorn) * 0.5)
			z.y = f0.y
			if fest: z = stand_fuss[s]
			zf.append(f0.lerp(z, w))
		steht_s = steht_s + get_process_delta_time() if cur == "Stehen" else 0.0
		if not fest and w >= 1.0 and (steht_s > 1.0 or cur in FUSS_FEST): stand_fuss = zf
		# Becken so weit heben, dass das kuerzere Bein auf GRUND_STRECK gestreckt ist (nie senken)
		var heb := INF
		for s in 2:
			var e := "_l" if s == 0 else "_r"
			var hp: Vector3 = g.call("thigh" + e)
			var bein: float = hp.distance_to(g.call("calf" + e)) + (g.call("calf" + e) as Vector3).distance_to(g.call("foot" + e))
			var waag: Vector3 = zf[s] - hp; waag.y = 0.0
			var d := GRUND_STRECK * bein
			var senk := sqrt(maxf(0.0, d * d - waag.length_squared()))
			heb = minf(heb, senk - (hp.y - (zf[s] as Vector3).y))
		heb = maxf(0.0, heb) * w
		if heb > 0.0:
			var pg := sk.get_bone_global_pose(b["pelvis"])
			var ziel_p := pg.origin + Vector3.UP * heb
			var pa := sk.get_bone_parent(b["pelvis"])
			sk.set_bone_pose_position(b["pelvis"], (sk.get_bone_global_pose(pa).affine_inverse() * ziel_p) if pa >= 0 else ziel_p)
		for s in 2:
			var e := "_l" if s == 0 else "_r"
			_zwei(sk, b["thigh" + e], b["calf" + e], b["foot" + e], zf[s], vorn)
			_setze_global(sk, b["foot" + e], fuesse[s].basis)
		# Arme je Person
		var aw := smoothstep(0.0, 1.0, maxf(0.0, arm_w)) * w
		if aw > 0.01:
			var pel: Vector3 = g.call("pelvis")
			var rumpf := maxf(0.05, (g.call("spine_03") as Vector3).y - pel.y)
			for s in 2:
				var e := "_l" if s == 0 else "_r"
				var art := String(arme.get("L" if s == 0 else "R", "haengen"))
				if art == "traegt": continue
				var aussen := links if s == 0 else -links
				var su: Vector3 = g.call("upperarm" + e)
				var hu: Vector3 = g.call("thigh" + e)
				var la: float = su.distance_to(g.call("lowerarm" + e)) + (g.call("lowerarm" + e) as Vector3).distance_to(g.call("hand" + e))
				var ziel: Vector3; var pol: Vector3
				match art:
					"huefte":
						ziel = hu + aussen * (0.75 * breite) + Vector3.UP * (0.32 * rumpf) + vorn * (0.1 * breite); pol = aussen - vorn * 0.4
					"ruecken":
						ziel = pel + aussen * (0.2 * breite) + Vector3.UP * (0.3 * rumpf) - vorn * (0.95 * breite); pol = aussen * 0.7 - vorn * 0.3 - Vector3.UP * 0.6
					"guertel":
						ziel = hu + aussen * (0.3 * breite) + Vector3.UP * (0.28 * rumpf) + vorn * (0.85 * breite); pol = aussen * 0.9 - vorn * 0.5
					"brust":
						ziel = (g.call("spine_03") as Vector3) + aussen * (0.1 * breite) + vorn * (0.9 * breite) - Vector3.UP * (0.25 * rumpf); pol = aussen * 0.5 - Vector3.UP * 0.9
					_:   # haengen
						ziel = su - Vector3.UP * (0.95 * la) + aussen * (0.08 * la) + vorn * (0.03 * la); pol = -vorn + aussen * 0.3
				var h0: Vector3 = g.call("hand" + e)
				_zwei(sk, b["upperarm" + e], b["lowerarm" + e], b["hand" + e], h0.lerp(ziel, aw), pol)
		var fl: Vector3 = g.call("foot_l"); var fr: Vector3 = g.call("foot_r")
		var knie := func(e: String) -> float:
			var a: Vector3 = g.call("thigh" + e); var m: Vector3 = g.call("calf" + e); var c: Vector3 = g.call("foot" + e)
			return 180.0 - rad_to_deg((a - m).angle_to(c - m))
		grund_mass = Vector3(Vector2(fl.x - fr.x, fl.z - fr.z).length() / breite, knie.call("_l"), knie.call("_r"))

	const DAME_BLENDE := 0.25   # s: so schnell wie die Ueberblendung Stehen/Gehen (Held.ueberblendung)
	const DAME_KIPP := 4.0      # Grad: die freie (linke) Huefte sinkt, der Rumpf richtet sich zur Haelfte dagegen auf
	func _dame(sk: Skeleton3D) -> void:
		var jetzt := Time.get_ticks_msec()
		var soll := 1.0 if anim == null or String(anim.current_animation).begins_with("Stehen") else 0.0
		if dame_w < 0.0: dame_w = soll
		else: dame_w = move_toward(dame_w, soll, clampf((jetzt - _dame_t) / 1000.0, 0.0, 0.1) / DAME_BLENDE)
		_dame_t = jetzt
		var reib := -1.0   # 1144: welche Hand reibt (befreie), -1 keine
		var t_frei := (jetzt - frei_seit) / 1000.0 if frei_seit >= 0 else 0.0
		if frei_seit >= 0:
			var ph := frei_phase(t_frei)
			reib = ph.x
			dame_w = minf(dame_w, ph.y)
			if ph.y <= 0.0:
				dame = false
				return
		if dame_w < 0.01: return
		var w := smoothstep(0.0, 1.0, dame_w)
		var b := {}
		for n in ["pelvis", "spine_01", "thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r", "upperarm_l", "upperarm_r",
				"lowerarm_l", "lowerarm_r", "hand_l", "hand_r", "middle_01_l", "middle_01_r", "spine_03"]:
			b[n] = sk.find_bone(n)
			if b[n] < 0 and not n.begins_with("middle"): return
		var g := func(n: String) -> Vector3: return sk.get_bone_global_pose(b[n]).origin
		var hl: Vector3 = g.call("thigh_l"); var hr: Vector3 = g.call("thigh_r")
		var links := hl - hr; links.y = 0.0
		var breite := links.length()
		if breite < 0.001: return
		links /= breite
		# vorn nach den Zehen (Fuss -> Ballen), nicht nach den Hueften: bei Liska und Gwenna lag thigh_l rechts (Probebild 02:36, Haende
		# landeten hinter dem Ruecken); nur ohne Ballen aus den Hueften (Figur blickt nach +Z, links +X)
		var vorn := links.cross(Vector3.UP).normalized()
		var zehen := Vector3.ZERO
		for e in ["_l", "_r"]:
			var ib := sk.find_bone("ball" + e)
			if ib >= 0: zehen += sk.get_bone_global_pose(ib).origin - sk.get_bone_global_pose(b["foot" + e]).origin
		zehen.y = 0.0
		if zehen.length() > 0.001: vorn = zehen.normalized()
		var kr: Vector3 = g.call("calf_r")
		var bein: float = hr.distance_to(kr) + kr.distance_to(g.call("foot_r"))
		var fuesse := [sk.get_bone_global_pose(b["foot_l"]), sk.get_bone_global_pose(b["foot_r"])]
		var boden: float = minf(fuesse[0].origin.y, fuesse[1].origin.y)
		# Becken ueber das rechte Bein, linke Huefte sinkt; Rumpf halb zurueck (bleibt aufrecht)
		var pg := sk.get_bone_global_pose(b["pelvis"])
		var ziel_p := pg.origin - links * (0.32 * breite * w)
		var pa := sk.get_bone_parent(b["pelvis"])
		sk.set_bone_pose_position(b["pelvis"], (sk.get_bone_global_pose(pa).affine_inverse() * ziel_p) if pa >= 0 else ziel_p)
		var kipp := deg_to_rad(DAME_KIPP) * w
		if (Basis(vorn, kipp) * links).y > 0.0: kipp = -kipp   # so, dass die linke Seite sinkt
		_drehe(sk, b["pelvis"], Basis(vorn, kipp))
		_drehe(sk, b["spine_01"], Basis(vorn, -kipp * 0.5))
		# Fuesse zusammen unter dem Koerper: rechts Standbein knapp rechts der Mitte, links locker daneben, etwas vor, Ferse leicht hoch
		var mitte: Vector3 = ziel_p; mitte.y = boden
		var zl: Vector3 = mitte + links * (0.28 * breite) + vorn * (0.025 * bein)
		zl.y = boden + 0.01 * bein
		var zf := [zl, mitte - links * (0.22 * breite)]
		for s in 2:
			var e := "_l" if s == 0 else "_r"
			var f0: Vector3 = fuesse[s].origin
			var z: Vector3 = f0.lerp(zf[s], w)
			z.y = f0.y + (zf[s].y - boden) * w
			_zwei(sk, b["thigh" + e], b["calf" + e], b["foot" + e], z, vorn)
			_setze_global(sk, b["foot" + e], fuesse[s].basis)   # Fuss bleibt flach wie in der Bewegung
		# Haende vorn uebereinander unter dem Bauch: Handgelenke vor der Huefte, Finger zur Mitte, rechte Hand ueber der linken
		var oben: Vector3 = g.call("spine_03")
		var rumpf := maxf(0.05, oben.y - ziel_p.y)
		var bauch := ziel_p + Vector3.UP * (0.08 * rumpf)
		var zh := [bauch + links * (0.42 * breite) + vorn * (0.75 * breite), bauch - links * (0.36 * breite) + vorn * (0.85 * breite) + Vector3.UP * (0.06 * rumpf)]
		if reib >= 0.0:
			# 1144: die reibende Hand kreist über dem Handgelenk der anderen (etwa zwei Kreise je Hand), die gehaltene liegt etwas höher
			var r := 0 if reib < 0.5 else 1
			var o := 1 - r
			var ph := TAU * 2.2 * t_frei
			zh[o] = bauch + vorn * (0.8 * breite) + Vector3.UP * (0.12 * rumpf) + (links if o == 0 else -links) * (0.08 * breite)
			zh[r] = zh[o] + (links if o == 0 else -links) * (0.1 * breite + 0.06 * breite * cos(ph)) + Vector3.UP * (0.05 * rumpf + 0.04 * rumpf * sin(ph)) + vorn * (0.05 * breite)
		for s in 2:
			var e := "_l" if s == 0 else "_r"
			var aussen := links if s == 0 else -links
			var h0: Vector3 = g.call("hand" + e)
			_zwei(sk, b["upperarm" + e], b["lowerarm" + e], b["hand" + e], h0.lerp(zh[s], w), aussen * 1.0 - vorn * 0.6 - Vector3.UP * 0.4)
			if b["middle_01" + e] >= 0:
				var hd: Vector3 = g.call("middle_01" + e) - g.call("hand" + e)
				var soll_d := (-aussen * 0.85 - Vector3.UP * 0.35 + vorn * 0.1).normalized()
				_drehe(sk, b["hand" + e], Basis(Quaternion.IDENTITY.slerp(Quaternion(hd.normalized(), soll_d), w)))
		var fl: Vector3 = g.call("foot_l"); var fr: Vector3 = g.call("foot_r")
		dame_mass = Vector2(Vector2(fl.x - fr.x, fl.z - fr.z).length() / breite, (g.call("hand_l") - g.call("hand_r")).length() / breite)

	func _richte(sk: Skeleton3D, i: int, von: Vector3, nach: Vector3) -> void:
		if von.length() < 1e-5 or nach.length() < 1e-5: return
		_drehe(sk, i, Basis(Quaternion(von.normalized(), nach.normalized())))

	func _setze_global(sk: Skeleton3D, i: int, basis: Basis) -> void:
		var pa := sk.get_bone_parent(i)
		var pg := sk.get_bone_global_pose(pa) if pa >= 0 else Transform3D.IDENTITY
		sk.set_bone_pose_rotation(i, (pg.basis.orthonormalized().inverse() * basis.orthonormalized()).get_rotation_quaternion())

	# zwei Knochen (Oberarm/Unterarm, Oberschenkel/Unterschenkel) so, dass das Ende c auf ziel liegt; das Mittelgelenk zur Seite pol
	func _zwei(sk: Skeleton3D, a: int, m: int, c: int, ziel: Vector3, pol: Vector3) -> void:
		var pa := sk.get_bone_global_pose(a).origin
		var pm := sk.get_bone_global_pose(m).origin
		var pc := sk.get_bone_global_pose(c).origin
		var la := pa.distance_to(pm); var lb := pm.distance_to(pc)
		var d := ziel - pa
		if d.length() < 1e-4 or la < 1e-4 or lb < 1e-4: return
		var dl := clampf(d.length(), absf(la - lb) + 1e-4, (la + lb) * 0.999)
		var dn := d.normalized()
		var ca := clampf((la * la + dl * dl - lb * lb) / (2.0 * la * dl), -1.0, 1.0)
		var pn := pol - dn * pol.dot(dn)
		if pn.length() < 1e-4: pn = (pm - pa) - dn * (pm - pa).dot(dn)
		pn = pn.normalized()
		var neu_m := pa + dn * (ca * la) + pn * (sqrt(1.0 - ca * ca) * la)
		_richte(sk, a, pm - pa, neu_m - pa)
		var pm2 := sk.get_bone_global_pose(m).origin
		var pc2 := sk.get_bone_global_pose(c).origin
		_richte(sk, m, pc2 - pm2, pa + dn * dl - pm2)
