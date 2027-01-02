class_name Leute
extends Node3D
# 348.6 Leute: eine Person der Karte (karten.json „leute“, MapExport.kt) als Figur aus tools/blender348/v3 (held3.py FIGUR=<id>,
# rig.py: Gehen/Stehen, Gang je Figur), daten/leute/<id>.bin. Bewegt sich wie Game.updateWalkers; 390 mit Tagesplan (VillageDay,
# karten.json „tagesablauf“): zur vollen Stunde zum naechsten Ort ihres Tages, dort streifen; nachts an der eigenen Tuer hinein.
# „streifen“ n: Schritt fuer Schritt um den eigenen Platz (Manhattan <= n), Pause 1,5–4 s; „runde“: Wache von Punkt zu Punkt,
# dort 2,5–5 s Umschauen, jedes zweite Mal laenger (55.1b). Steht der Held daneben, bleibt sie stehen; durch sie geht er nicht.

const TEMPO := 1.2                     # Gehen etwas flotter als gebacken; jede Figur in ihrem Takt (rig.py „gang“, Chef 17:03)
const LEIB := 0.45                     # Meter: so nah kommt der Held an die Koerpermitte
# Chef Lauf 75 (26.10., 11:41: Leute wenden um 180 Grad „sehr flott … wirkt jetzt nicht sehr natuerlich“): gewendet wird mit
# fester Drehrate im Bogen ueber Schritte; waehrend der Drehung geht sie langsamer in Blickrichtung weiter, der Gang laeuft im Takt
# des echten Tempos (kein Gleiten). 180 Grad in gut 1,2 s, etwa zwei Schritte; im Stehen (Umschauen) gemaechlicher
const DREH := 2.5                      # rad/s im Gehen
const DREH_STEH := 1.4                 # rad/s im Stehen
const DREH_ZU := 2.5                   # rad/s zum Helden hin (416.8, Chef 02.11., 10:52, Build 146: „zombie-mäßig“, „ein Ticken schneller“), 180 Grad in 1,3 s
const BOGEN := 0.45                    # rad: ab dieser Abweichung geht sie in Blickrichtung statt aufs Ziel
const BOGEN_TEMPO := 0.4               # Anteil des Tempos bei 180 Grad Abweichung (bei 0 Grad 1)

var karte: Karte
var daten: Dictionary
var held: Node3D
var modell: Node3D
var anim: AnimationPlayer
var gang := 1.08                       # m/s ohne Gleiten (held-info.json der Figur)
# 475 Kaufkoerper: die Bewegung laeuft ohne Gleiten mit gang (umgetaktet, heldfigur.gd TAKT_GEHEN); gehen ist das Tempo der Person
# (wie die alte Figur, etwas flotter), geh_anim „Gehen“ oder mit getragenem Ding „Gehen_<gang>“ (417, heldfigur.gd bewaffne)
var gehen := -1.0
var geh_anim := "Gehen"
const KAUF_GEHEN := 0.62               # Anteil von TAKT_GEHEN: die Leute gehen gemaechlicher als der Held
var mats: Array = []
var heim := Vector2i.ZERO
var kachel := Vector2i.ZERO
var ziel := Vector2i(-1, -1)           # Kachel, auf die sie gerade geht
var weg: Array[Vector2i] = []          # Runde: Weg zum naechsten Punkt
var bein := 0                          # Runde: Index des Punkts, zu dem sie geht (Walker.leg)
var warte := 0.0
var tempo_jetzt := 0.0                 # 416.4: m/s, steigt beim Anlaufen und faellt vor dem Halt (Held.tempo_schritt)
const DURCH_MS := 1800                  # 416.2: so lange nach einem Platzwechsel sperrt sie den Helden nicht (ein Schritt etwa 1 s)
var durch_bis := 0                      # Time.get_ticks_msec() bis dahin
var blick := 0.0
var leib := LEIB
var pause := "Stehen"                  # Dorftiere: Stehen oder Fressen in der Pause
var zufall := RandomNumberGenerator.new()
var ruhe_bis := -1.0                   # 397: Wechsel der Ruhebewegung (Gebiet.ruhe_naechste), nur bei pause Stehen
var ruhe_liste: Array = Gebiet.RUHE     # 1044 zurueck: eigene Ruhebewegungen je Person (HeldFigur.ruhe_von)
var ruhe_nacht: Array = Gebiet.RUHE     # 11.12.: nachts (HeldFigur.ruhe_nacht_von, daten/ruhe.json)
var ruhe_folge: Array = []              # 11.12.: was von einer Folge (Hocken, Bodensitz) noch kommt, je [Bewegung, Dauer s]
var kopf_warte := 0.0                   # K1-144: s bis zur nächsten seltenen Geste (stand_anim)
var kopf_zufall := RandomNumberGenerator.new()   # eigener, damit die übrigen Würfe der Person bleiben
var ruhe_raus := ""                     # 11.12.: Aufstehen der laufenden Folge (Bodensitz_raus), wenn der Held stoert
var streifen_n := 0                    # Kacheln um heim (alt wander; mit Tagesplan der des Orts)
var drinnen := false                   # 390 (5la): an der Tuer fuer die Nacht hineingegangen: nicht zu sehen, nicht im Weg
static var uhr := Callable()           # 390: Minute des Tages (spiel.gd, Zustand.minuten)
static var daheim := Callable()        # 1108: (id) -> [x, y, streifen] wo die Person tagsueber daheim bleibt, [] sonst (Geschichte.daheim)
static var tag := Callable()            # 4.3: Tag des Spiels (Zustand.tag), waehlt den Platz der Taetigkeit
static var still := false              # 390: waehrend eines Gespraechs bleiben alle stehen (Mode.Dialog)
# 416.8 (Chef 31.10., 20:5x: „NPC dreht sich bei Interaktion zum Helden, nach etwa 10 s ignoriert er ihn wieder und spielt Leerlauf“;
# alt Game.talk npcFacing): angesprochen wendet sich die Person dem Helden zu und folgt ihm mit dem Blick; ZUGEWANDT s nach dem
# Gespraech dreht sie sich zurueck und macht weiter, was sie tat (Ruhebewegung, Streifen, Runde)
const ZUGEWANDT := 10.0
var zugewandt_bis := 0                  # ms (Time.get_ticks_msec); 0: niemandem zugewandt
var blick_vorher := 0.0
# 1040.1 (Spike; Tuffy aus 1040, Chef 12.11., 15:13, Lyra: „dreht sich ja genauso bescheuert, ohne Schritte … wie auf dem Drehteller“):
# wer dem gehenden Helden mit dem Blick folgt, holte ihn je Bild ein, der Rest blieb unter WENDE_AB, sie drehte stetig ohne Schritte.
# Jetzt: wandert das Ziel (blick schneller als FOLGE_RATE), haelt sie still und wendet mit Schritten, sobald es WENDE_FOLGE voraus
# ist; bleibt es stehen, holt ein letzter Wendeschritt den Rest ueber WENDE_FEIN nach. Ein ruhendes Ziel unter WENDE_AB wie bisher
const FOLGE_RATE := 0.15                # rad/s (gut 8 Grad je Sekunde, wie Streuner bei Tuffy 1040)
const FOLGE_NACH := 0.4                 # s, so lange gilt das Ziel nach der letzten Bewegung noch als wandernd
const FOLGE_SPRUNG := 4.0              # rad/s: schneller springt blick (blick_vorher, Teleport), das ist kein Folgen
const WENDE_FOLGE := 0.26               # rad (15 Grad): so weit laesst sie das wandernde Ziel voraus, dann ein Wendeschritt
const WENDE_FEIN := 0.1                 # rad (6 Grad): kleinerer Rest nach dem Folgen ohne Schritt
var blick_letzt := 0.0
var folgt := 0.0                        # s: das Ziel wandert noch (FOLGE_NACH nach der letzten Bewegung)
var nachholen := false                  # nach dem Folgen: den Rest ueber WENDE_FEIN mit einem Schritt
var blockiert := 0.0                    # 1674: so lange (s) wartet sie schon vor einer besetzten Kachel
# 416.8 (Chef 03.11., 07:44: „völlig ohne irgendeine Form der Bewegung … auf der Stelle drehen … wie eine Schachfigur“): im Stehen
# wendet die Person mit Schritten (Drehen_L/R aus Turn90 der UAL Pro, geruest.py ohne die Drehung des Beckens gebacken); der Knoten
# dreht nach der gemessenen Kurve der Bewegung (held-info.json gier), so bleibt der Standfuss stehen; Tempo wie bisher (rate)
const WENDE_AB := 0.44                  # rad (25 Grad): kleinere Wenden ohne Schritte, nur mit dem Kopf (2199)
# 2199-Ü10 (Chef 03.12., 07:27: „man muss jetzt nicht immer die Schritte drehen, man kann auch den Hals ein bisschen drehen“; Idee
# „Erst der Kopf, dann der Körper“, Chef 15.11., 11:01): unter WENDE_AB bleibt der Rumpf stehen und nur der Kopf blickt hin
# (KopfDreher, wie am Sitzenden, 758); darüber die Wende mit Schritten (1040.1), der Kopf voraus. Vorher drehte der Rest unter
# WENDE_AB stetig ohne Schritte. Grenze: die Wende Drehen_L/R dreht linear 90 Grad mit vollen Schritten (held-klassen.json gier);
# auf 25 Grad verkürzt rutschten die Füße um 72 % ihres Schritts, der Kopf (bis 70 Grad) deckt 25 Grad ohne Mühe
const WENDE_BLEND := 0.2                # s Uebergang aus dem Stehen in die Wende
# 1406 (Chef 16.11. zu 1386: „Drehen auf der Stelle … ganz Entscheidendes“): ab 135 Grad eine Wende Drehen180_L/R (Turn180 der UAL2)
# statt zwei Turn90 nacheinander; fehlt sie (ohne Kaufdaten), wie bisher
const WENDE_180 := 2.356                # rad (135 Grad)
var wende_kurve := {}                   # Name -> PackedFloat32Array, Drehung in rad je Bild (30 Bilder/s) seit Beginn
var wende := ""                         # laufende Wende
var dreh_frei := 1.0                    # Monster mit Leibwache: so schnell (Anteil) darf es sich gerade drehen (herde.gd _dreh_frei)
var dreh_frage := Callable()
var wende_start := 0.0                  # rotation.y beim Beginn der Wende
var tier_platz := 0                      # Dorfhund: Index des aktuellen Platzes in daten.tier_runde
var tier_ankunft := false                # Dorfhund: wartet am Zielplatz vor dem Hinsetzen
# Dorfhund (Chef 28.12., 14:10): läuft im Bogen wie die Katze (bogenweg.gd), winselt und weicht, wenn der Held gegen ihn läuft, und
# kommt ab und zu heran, wenn der Held ruhig steht (tiersinn.gd)
var sinn: Tiersinn
var bogen: Array[Vector3] = []
var bogen_t := 0.0
var scheu := false                       # läuft gerade vor dem Helden weg (nicht „flucht“: das gackert und bellt in klang.gd)
var besuch := false                      # geht zum ruhigen Helden oder sitzt und liegt bei ihm
var besuch_kachel := Vector2i.ZERO
var besuch_punkt := Vector3.ZERO
var besuch_blick := 0.0
var monster := false                   # 560 (Jerry): ein Monster der Geschichte (Grimmzahn, aussehen „monster:…“)
var tritt_bis := 0                      # 1040: bis wann es beim Wenden tritt (Streuner.tritt_bis)
const MONSTER_SIEHT := 4               # 560: Kacheln, ab denen es sich dem Helden zuwendet (herde.gd Lauerer 9i.2)
var da := true                         # 390: nach der Geschichte zu sehen (Story.kt visible: besiegt, befreit)

## 635: Figurdatei einer Person der Karte: nach Kennung, sonst nach Aussehen; "" ohne Modell
static func datei_von(d: Dictionary) -> String:
	for n in [String(d.get("id", "")), String(d.get("aussehen", ""))]:
		if n != "" and not n.begins_with("monster:") and FileAccess.file_exists("res://daten/leute/%s.bin" % n):
			return "res://daten/leute/%s.bin" % n
	return ""

static func alle(k: Karte, h: Node3D) -> Array:
	var r := []
	for d in k.daten.get("leute", []):
		var mo := String(d.get("aussehen", ""))
		if mo.begins_with("monster:"):   # 491: Grimmzahn (Npc „monster:dire_wolf“) als Modell des Kampforts, wie die Monster der Karte
			if Streuner.da(mo.trim_prefix("monster:")): r.append(Leute.new(k, d, h))
			continue
		# 635 (Abgleich 620.2a): Lyra heisst auf den Karten lyra_temple und lyra_cave, gebaut ist sie als ihr Aussehen „lyra“
		# (Story.kt Npc(id, x, y, look)); ohne Datei der Kennung gilt die des Aussehens
		var datei := datei_von(d)
		if datei == "": continue
		var dd: Dictionary = d
		if datei != "res://daten/leute/%s.bin" % d["id"]:
			dd = d.duplicate()
			dd["datei"] = datei
			dd["person"] = String(d.get("aussehen", ""))   # 635 (t277.16): auch der Kaufkoerper nach dem Aussehen (heldfigur.gd person)
		var l := Leute.new(k, dd, h)
		r.append(l)
	return r

# 348.6 Tiere zum Anschauen (Chef 25.10., 16:52: „temporaer ins Dorf stellen, muessen nicht kaempfen“): jedes Modell aus
# daten/tiere (Jerry: <name>.bin mit Stehen/Gehen, dazu <name>-info.json) streift um einen freien Platz nahe beim Helden
static func tiere(k: Karte, h: Node3D) -> Array:
	var r := []
	var namen: Array = []
	for f in DirAccess.get_files_at("res://daten/tiere"):
		if f.ends_with(".bin"): namen.append(f.get_basename())
	var mitte := k.pos_kachel(h.position)
	var frei: Array[Vector2i] = []
	for dy in range(-5, 6):
		for dx in range(-5, 6):
			var t := mitte + Vector2i(dx, dy)
			var m := absi(dx) + absi(dy)
			if m >= 3 and m <= 5 and k.begehbar(t) and k.ausgang(t).is_empty(): frei.append(t)
	for i in namen.size():
		if frei.is_empty(): break
		var t: Vector2i = frei.pop_at((i * 7919) % frei.size())
		r.append(Leute.new(k, {"id": namen[i], "x": t.x, "y": t.y, "blick": "DOWN", "streifen": 3, "datei": "res://daten/tiere/%s.bin" % namen[i]}, h))
	return r

# 348.6 Dorftiere (Chefrunde 28.10., 08:09: „lieber ein paar Tiere zuerst ‚Platzieren‘“): die gekauften Tiere aus 387 (Jerrys
# kauftier.py, daten/dorftiere/kauf_<tier>-<fell>.bin, kauf_<tier>-info.json je Fell). Huehner wie alt zwei an jedem Heuballen auf
# der freien Seite (MapHen.find: westlich, noerdlich, nordwestlich, oestlich nur, wenn sonst nichts frei ist); neu Rind und Ziegen
# auf der Wiese suedlich des Flusses beim Kornfeld, Kaninchen am Westrand und am Nordufer, frei vor Kronen und Daechern (Pruefung
# 09:04: unter Krone und Dach nicht zu sehen). Tiere bleiben auf Wiese und Blumen (TIERBODEN); grosse Tiere (Ziege, Rind) nicht
# neben Feld, Garten, Zaun, Heu, ihr Koerper ragte sonst hinein (Pruefung: Ziege halb im Korn)
# Chef 28.10., 16:12 („südlich des Flusses Hühner, Ziegen und Kühe und der Bauer … Das ist zu viel … die Kuh muss da unten weg …
# auch die Ziegen zum Teil … unter Umständen auch die Durchgang da blockiert“): Rind vorerst ganz weg, suedlich des Flusses eine Ziege
# statt drei, abseits von Bruecke und Weg
# 161 Schritt 3: Plätze, Pause und Flucht der Dorftiere stehen im Figurenkatalog (tools/figuren/figuren.json „dorftiere“)
static var DORFTIERE: Dictionary = _dorftiere_plaetze()
const HUHN_PLATZ := [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(1, 0), Vector2i(0, 1)]
const TIERBODEN := ".f,"
# Pause zwischen zwei Schritten (s) und Anteil Fressen statt Stehen: Huehner picken oft, das Rind grast lange
static var TIERPAUSE: Dictionary = _dorftiere_feld(func(v): return [float(v["pause"][0]), float(v["pause"][1]), float(v["fressen"])])
# 591 (Chef 05.11., Build 266: „Hühner und Kaninchen sollten grundsätzlich weglaufen (wie Hühner in der Kotlin-Fassung)“): MapHen
# FLEE/WARY: kommt der Held näher als SHY (46 px = 1,44 Kacheln), rennt das Tier geradewegs von ihm weg, seitlich ausweichend, wo der
# Weg zu ist, bis SAFE (90 px = 2,8 Kacheln); dann steht es 2,5 s wachsam, danach wieder wie sonst und streift heim; höchstens
# LEASH (120 px = 3,75 Kacheln) von daheim
static var FLIEHEN: Array = FigurenKatalog.figuren("dorftiere").keys().filter(func(t): return bool(FigurenKatalog.figur("dorftiere", t).get("flieht", false)))

## 161 Schritt 3: {Karte: [[Tier, x, y], …]} in der Folge des Katalogs (früher Konstante DORFTIERE)
static func _dorftiere_plaetze() -> Dictionary:
	var out := {}
	for t in FigurenKatalog.figuren("dorftiere"):
		var st: Dictionary = FigurenKatalog.figur("dorftiere", t).get("stellen", {})
		for karte in st:
			if not out.has(karte): out[karte] = []
			for p in st[karte]: out[karte].append([String(t), int(p[0]), int(p[1])])
	return out

static func _dorftiere_feld(f: Callable) -> Dictionary:
	var out := {}
	for t in FigurenKatalog.figuren("dorftiere"): out[t] = f.call(FigurenKatalog.figur("dorftiere", t))
	return out
const FLUCHT_NAH := 1.45               # Kacheln (MapHen.SHY)
const FLUCHT_SICHER := 2.8             # Kacheln (MapHen.SAFE)
const FLUCHT_LEINE := 4                # Kacheln um heim (MapHen.LEASH)
const WACHSAM := 2.5                   # s (MapHen: WARY 2500 ms)
const FLUCHT_TEMPO := 1.3              # Rennen etwas schneller als gebacken
var flucht := false                    # rennt gerade vor dem Helden weg (klang.gd: Gackern, Flügel)
# W3 Hühner im Regen (Release-Plan Block A; Altquelle LISTE-ABGLEICH-ALT Zeile 49, MapHen.kt: „bei Regen … ziehen sie sich unter die
# Bäume zurück“; Bello 24.12.: Unterstand Bäume; 25.12.: unter die Krone, dicht beieinander, still): regnet es stark genug, verlegt
# das Huhn seinen Platz (heim) auf eine freie Tierkachel unter der Krone, so nah am Stamm wie möglich, rennt dorthin, steht dort
# still, bis der Regen endet, und geht dann zurück. Vor dem Helden flieht es
# weiter wie sonst (591), nur um den Unterstand. Regeln und Zahlen in daten/wetter.json „unterstand“
var unter := false                     # steht oder läuft zum Unterstand; heim ist der Platz am Baum
var unter_heim := Vector2i.ZERO        # sein Platz im Trockenen (heim vor dem Regen)
var unter_streifen := 0                # sein Streifen im Trockenen
var unter_eile := false                # rennt eben zum Unterstand
var unter_zurueck := false             # geht nach dem Regen zurück auf seinen Platz
var unter_uhr := 0.0                   # s bis zur nächsten Prüfung des Wetters
# 1086 (Chef 13.11., 10:22, t282.9: „sagt der Text, er … rennt heim. Fakt ist, er steht ja bei mir“): wer eben heimgeschickt wurde
# (Leute.daheim wird nicht leer), rennt gleich nach dem Gespraech sichtbar dorthin, ohne sich dem Helden noch zuzuwenden; angekommen
# (innerhalb des Streifens) bleibt er dort wie 1108. Schneller als der rennende Held (3,68 m/s), damit er vor ihm an der Tuer ist
var eilt := false
var war_daheim := false
var eil_m := 0.0                       # m/s der Bewegung Rennen der Person (heldfigur.gd rennen_m_je_s), 0: keine
var renn := 0.0                        # m/s der Bewegung Rennen bei Tempo 1 (0: keine, dann Gehen doppelt)
var renn_soll := 0.0                   # m/s, wie kauftier.py es meint (Weg mal Tempo)

static func dorftiere(k: Karte, h: Node3D) -> Array:
	var r := []
	if not DirAccess.dir_exists_absolute("res://daten/dorftiere"): return r
	var felle := {}                    # Tier -> Felle, nach Namen sortiert
	for f in DirAccess.get_files_at("res://daten/dorftiere"):
		if not f.ends_with(".bin"): continue
		var n := f.get_basename()
		var t := n.get_slice("-", 0).trim_prefix("kauf_")
		if not felle.has(t): felle[t] = []
		felle[t].append(n.get_slice("-", 1))
	for t in felle: felle[t].sort()
	var plaetze := []                  # [Tier, Kachel]
	var belegt := {}
	if felle.has("huhn"):
		for y in k.hoehe:
			for x in k.breite:
				if k.zeichen(Vector2i(x, y)) != "y": continue
				var frei := HUHN_PLATZ.filter(func(d): return Leute.tierboden(k, Vector2i(x, y) + d) and not belegt.has(Vector2i(x, y) + d))
				var offen := frei.filter(func(d): return d != Vector2i(1, 0))
				if offen.is_empty(): offen = frei
				for d in offen.slice(0, 2):
					belegt[Vector2i(x, y) + d] = true
					plaetze.append(["huhn", Vector2i(x, y) + d])
	var runde_plaetze := {}              # Tier -> Array begehbarer Kacheln fuer einzeln=true (Dorfhund)
	for p in DORFTIERE.get(k.id, []):
		var t := Vector2i(int(p[1]), int(p[2]))
		var boden_ok := Leute.tierboden_gross(k, t) if p[0] in ["rind", "ziege"] else Leute.tierboden(k, t)
		if felle.has(p[0]) and boden_ok and not belegt.has(t):
			if bool(FigurenKatalog.figur("dorftiere", String(p[0])).get("einzeln", false)):
				if not runde_plaetze.has(p[0]):
					runde_plaetze[p[0]] = []
					belegt[t] = true
					plaetze.append([p[0], t])
				runde_plaetze[p[0]].append([t.x, t.y])
			else:
				belegt[t] = true
				plaetze.append([p[0], t])
	var zahl := {}
	for p in plaetze:
		var tier: String = p[0]
		var i: int = zahl.get(tier, 0)
		zahl[tier] = i + 1
		var fell: String = felle[tier][i % felle[tier].size()]
		var blicke := ["DOWN", "LEFT", "UP", "RIGHT"]
		var d := {"id": "%s%d" % [tier, i + 1], "x": p[1].x, "y": p[1].y, "blick": blicke[(i + p[1].x) % 4], "streifen": 2,
			"tier": tier, "fell": fell, "datei": "res://daten/dorftiere/kauf_%s-%s.bin" % [tier, fell],
			"info": "res://daten/dorftiere/kauf_%s-info.json" % tier}
		if runde_plaetze.has(tier):
			d["tier_runde"] = runde_plaetze[tier]
			d["tier_verhalten"] = FigurenKatalog.figur("dorftiere", tier).get("verhalten", {})
		r.append(Leute.new(k, d, h))
	return r

static func tierboden(k: Karte, t: Vector2i) -> bool:
	return k.begehbar(t) and k.ausgang(t).is_empty() and TIERBODEN.contains(k.zeichen(t))

const FELDRAND := "cvxy"
static func tierboden_gross(k: Karte, t: Vector2i) -> bool:
	if not tierboden(k, t): return false
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if FELDRAND.contains(k.zeichen(t + Vector2i(dx, dy))): return false
	return true

func _init(k: Karte, d: Dictionary, h: Node3D) -> void:
	karte = k
	daten = d
	held = h
	name = "Leute_" + String(d["id"])
	heim = Vector2i(int(d["x"]), int(d["y"]))
	streifen_n = int(d.get("streifen", 0))
	# 5l: beim Betreten der Karte steht jeder schon dort, wohin sein Tag ihn gefuehrt hat (Game.walkersHere)
	var st := plan_jetzt()
	if not st.is_empty() and k.begehbar(Vector2i(int(st[1]), int(st[2]))): heim = Vector2i(int(st[1]), int(st[2]))
	kachel = heim
	zufall.seed = hash(String(d["id"]))
	warte = zufall.randf_range(0.5, 3.0)
	kopf_zufall.seed = zufall.seed ^ 144
	kopf_warte = kopf_zufall.randf_range(0.0, kopf_pause().y)

# 390: nach der Geschichte da oder nicht (Geschichte.sichtbar)
# 399.1 Ruf (134.1): ein goldenes „!“ mit dunklem Rand ueber dem Kopf, durch alles sichtbar, immer zur Kamera
var ruf_zeichen: Label3D
var ruft_bis := 0                       # ms (Hail.calms)

func rufe(an: bool) -> void:
	if not an and ruf_zeichen == null: return
	if ruf_zeichen == null:
		# Chef 28.12. (👍 zum Probebild): kräftiger, Zahlen in daten/ruhe.json „ruf_zeichen“. Der Rand ist ein eigenes Schild dahinter:
		# der Nebel malt schon auf der höchsten Priorität (nebel.gd), darüber ordnet nur noch sorting_offset
		var w: Dictionary = ruhe_daten()["ruf_zeichen"]
		ruf_zeichen = _ruf_schild(w, String(w["farbe"]), 0, float(w["vor_nebel_m"]) + float(w["vor_rand_m"]))
		ruf_zeichen.position = Vector3(0, kopfhoehe() + float(w["ueber_kopf_m"]), 0)
		ruf_zeichen.add_child(_ruf_schild(w, String(w["rand_farbe"]), int(w["rand"]), float(w["vor_nebel_m"])))
		add_child(ruf_zeichen)
	ruf_zeichen.visible = an

func _ruf_schild(w: Dictionary, farbe: String, rand: int, vor: float) -> Label3D:
	var s := Label3D.new()
	s.text = "!"
	s.font = Stil.schrift()
	s.font_size = 96
	s.outline_size = rand
	s.modulate = Color(farbe)
	s.outline_modulate = Color(farbe)
	s.pixel_size = float(w["pixel_m"])
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.no_depth_test = true
	s.shaded = false
	s.render_priority = Material.RENDER_PRIORITY_MAX
	s.outline_render_priority = Material.RENDER_PRIORITY_MAX
	s.sorting_offset = vor
	return s

# Scheitel ueber den Fuessen: aus den Netzen der Figur, sonst 1,75 m
func kopfhoehe() -> float:
	var oben := 0.0
	if modell:
		for m in modell.find_children("*", "MeshInstance3D", true, false):
			var bb: AABB = (m as MeshInstance3D).get_aabb()
			var t: Transform3D = global_transform.affine_inverse() * (m as MeshInstance3D).global_transform if m.is_inside_tree() and is_inside_tree() else Transform3D()
			oben = maxf(oben, (t * bb).end.y)
	return oben if oben > 0.5 else 1.75

# 492 (Story.kt Leave, Game.leave): geht auf dem kuerzesten Weg zu fort_nach, dort ist sie fort (fertig wird gerufen)
var fort_nach := Vector2i(-1, -1)
var fort_fertig := Callable()
func geht_fort(nach: Vector2i, fertig: Callable) -> void:
	if fort_nach == nach: return
	fort_nach = nach; fort_fertig = fertig
	zugewandt_bis = 0; weg.clear(); warte = 0.4

func zeige(ja: bool) -> void:
	da = ja
	visible = da and not drinnen

# der Ort des Tages jetzt: [ab, x, y, streifen, drinnen] wie VillageDay.stopAt, [] ohne Tagesplan
func plan_jetzt() -> Array:
	var p: Array = Karte.tagesablauf.get(String(daten["id"]), [])
	if p.is_empty() or not uhr.is_valid(): return []
	var m := int(uhr.call())
	var st: Array = p[p.size() - 1]
	for e in p:
		if int(e[0]) <= m: st = e
	# 1108 (Chef 13.11., 09:38): Pim nach dem Heimschicken tagsueber bei seiner Huette statt am Schlagbaum, nachts drinnen wie sonst
	var dh: Array = daheim.call(String(daten["id"])) if daheim.is_valid() else []
	if not dh.is_empty() and not war_daheim and not bool(st[4]): eilt = absi(kachel.x - int(dh[0])) + absi(kachel.y - int(dh[1])) > int(dh[2])   # 1086
	war_daheim = not dh.is_empty()
	# 4.3 Option A (Chef 08.12., 10:06): eine Taetigkeit mit „erst_daheim“ (Pims Reifen) erst nach dem Heimschicken, bei der Huette mit
	# ihrem „streifen“; vorher steht die Person auf der Kachel des Tagesablaufs (Pim am Schlagbaum)
	var tn := String(st[5]) if st.size() > 5 else ""
	var erst_daheim := bool(Karte.taetigkeiten.get(tn, {}).get("erst_daheim", false))
	if not dh.is_empty() and not bool(st[4]):
		if erst_daheim: return [st[0], int(dh[0]), int(dh[1]), maxi(int(dh[2]), int(Karte.taetigkeiten[tn].get("streifen", 0))), false, tn]
		return [st[0], int(dh[0]), int(dh[1]), int(dh[2]), false]
	if erst_daheim: return st.slice(0, 5)
	if st.size() > 5:   # 4.3: je Tag einer der Plaetze der Taetigkeit
		var pl := platz_heute(String(st[5]))
		if not pl.is_empty(): return [st[0], int(pl["kachel"][0]), int(pl["kachel"][1]), 0, false, st[5]]
	return st

# 4.3 (Chef 07.12., 21:0x: „einmal A, einmal B, zufällig … nicht jeden Tag gleich“): der Platz der Taetigkeit [n] heute, fest je Tag
# und Person; {} ohne Plaetze
func platz_heute(n: String) -> Dictionary:
	var pl: Array = Karte.taetigkeiten.get(n, {}).get("plaetze", [])
	if pl.is_empty(): return {}
	var t := int(tag.call()) if tag.is_valid() else 1
	return pl[absi(hash("%s:%s:%d" % [String(daten["id"]), n, t])) % pl.size()]

func _ready() -> void:
	Messung.teil("")   # 2086 (a): Bauzeit je Figur
	_bau()
	if modell and String(karte.daten.get("art", "")) == "CAVE": Hoehlenlicht.figur_grenze(modell)   # Lyra, Krogg, Grak
	var st := plan_jetzt()   # 4.3: wer beim Betreten schon am Ort seiner Taetigkeit steht, ist gleich dabei
	if st.size() > 5 and (kachel == Vector2i(int(st[1]), int(st[2])) or Karte.taetigkeiten.get(String(st[5]), {}).has("runde")):
		setze_taetig(String(st[5]))
		if not taetig.is_empty() and not taetig.has("runde"): rotation.y = taetig_blick   # steht schon so da, wendet sich nicht erst
	Messung.teil("Leute-Rest")
	Messung.figur(String(daten.get("id", "")))

func _bau() -> void:
	var datei := String(daten.get("datei", "res://daten/leute/%s.bin" % daten["id"]))
	var aus := "res://daten/leute/%s.bin" % String(daten.get("aussehen", ""))   # 492: Lyra (lyra_cave, lyra_temple) als Figur „lyra“
	if not daten.has("datei") and not FileAccess.file_exists(datei) and FileAccess.file_exists(aus): datei = aus
	var p := datei.get_basename() + "-info.json"
	var mo := String(daten.get("aussehen", ""))
	if mo.begins_with("monster:"):
		# 491: ein Monster der Geschichte (Grimmzahn) steht als Figur des Kampforts (kampf/figur.gd, Jerry) wie die Monster der Karte
		# (streuner.gd): dasselbe Modell, Fell und dieselbe Groesse wie im Kampf; streift nicht, spricht nicht, angesprochen greift es an
		var f = Streuner.kaempfer(mo.trim_prefix("monster:"), 1)
		if Streuner.helfer == null: Streuner.helfer = Streuner.Kampfort.new()
		var fig = Streuner.Figur.new()
		fig.fighter = f
		fig.kampfort = Streuner.Stub.new(Streuner.helfer)
		add_child(fig)
		fig.setup(f, fig.kampfort)
		fig.rotation.y = 0.0
		fig.set_process(true)
		modell = fig
		anim = fig.anim
		monster = true
		gang = 1.0
		leib = 0.8
		position = platz(kachel)
		blick = {"UP": PI, "DOWN": 0.0, "LEFT": -PI / 2, "RIGHT": PI / 2}.get(String(daten.get("blick", "DOWN")), 0.0)
		rotation.y = blick
		if anim and anim.has_animation("Stehen"): anim.play("Stehen")
		return
	if (not daten.has("datei") or daten.has("person")) and baue_kauf(p):   # 635: Lyra (lyra_temple, lyra_cave) als Person „lyra“
		setze_sitzen()
		return
	Messung.teil("Vorlauf")
	# 2086 (c): Dorftiere gleichen Fells (sechs Hühner in drei Fellen) einmal gelesen, danach Kopie (ModellSpeicher, eigene Bewegungen)
	modell = ModellSpeicher.kopie(datei) if daten.has("tier") else Gebiet.lade_glb(datei)
	Messung.teil("Lesen, glTF-Bau (Tier/alt)")
	if modell != null:
		add_child(modell)
		Gebiet.male(modell, null, 2, mats)
	if daten.has("info") and FileAccess.file_exists(String(daten["info"])):
		# Dorftiere (kauftier.py): je Fell ein Eintrag; Tempo ohne Gleiten aus dem Wurzelweg des Gehens (Weg fuer Tempo 1)
		var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(String(daten["info"])))
		var info: Dictionary = alle.get(String(daten["fell"]), {})
		var w: Array = info.get("weg", {}).get("Gehen", [])
		if w.size() > 1 and float(info.get("Gehen", 0.0)) > 0.0: gang = float(w[w.size() - 1][1]) / float(info["Gehen"])
		var wr: Array = info.get("weg", {}).get("Rennen", [])
		if wr.size() > 1 and float(info.get("Rennen", 0.0)) > 0.0:
			renn = float(wr[wr.size() - 1][1]) / float(info["Rennen"])
			renn_soll = renn * float(info.get("tempo", {}).get("Rennen", 1.0))
		# Pruefung 09:04: Rind (2,5 m) hielt 1 m Abstand, der Kopf reicht 1,25 m vor die Mitte: halbe Laenge plus eine Handbreit
		leib = clampf(float(info.get("laenge_m", 1.0)) * 0.5 + 0.15, 0.3, 1.5)
	elif FileAccess.file_exists(p):
		var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(p))
		gang = float(info.get("gehen_m_je_s", gang))
		baue_ding(info)
		for n in ["Drehen_L", "Drehen_R"]:   # 416.8
			var g: Array = info.get("bewegungen", {}).get(n, {}).get("gier", [])
			if g.size() > 1 and absf(float(g[g.size() - 1])) > 30.0:
				wende_kurve[n] = PackedFloat32Array(g.map(func(x): return deg_to_rad(float(x))))
	if modell != null:
		anim = Gebiet.finde(modell, "AnimationPlayer") as AnimationPlayer
		if anim: Gebiet.bewegungen(anim, ["Gehen", "Rennen", "Stehen", "Fressen", "Stehen_2", "Stehen_3", "Sitzen", "Schlafen", "Wedeln"])   # 591: Rennen der Flucht; Dorfhund: Sitzen, Schlafen, Wedeln
		Gebiet.umsehen_an(anim)   # K1-144
		if anim:
			anim.play("Stehen")
			anim.seek(zufall.randf() * 2.0, true)   # nicht alle im selben Atemzug
		if Gebiet.atem_an(modell, anim, hash(String(daten.get("id", ""))) ^ 4532) == null and daten.has("tier"):   # 453.2: eigener Takt je Person (gebiet.gd)
			Gebiet.tier_atem_an(modell, hash(String(daten.get("id", ""))) ^ 1167)   # 1167: Dorftiere atmen wie die Tiere im Kampf
	position = platz(kachel)
	blick = {"UP": PI, "DOWN": 0.0, "LEFT": -PI / 2, "RIGHT": PI / 2}.get(String(daten.get("blick", "DOWN")), 0.0)
	if daten.has("tier_runde"):
		_tier_runde_start()
	rotation.y = blick
	setze_sitzen()

# W12 (Bello 24.12.: Rowena stand 86 cm vor der Tresenplatte, Hände und Lappen schwebten davor): Standplatz aus den Daten. Wer in
# leute.json „steht“ hat (vor_cm), steht auf seiner Kachel der Karte um so viel aus der Kachelmitte in seine Blickrichtung der
# Karte gerückt (an den Tresen); auf jeder anderen Kachel in der Mitte. Die Kachel bleibt dieselbe (Gespräch, Weg, Blick).
func platz(k: Vector2i) -> Vector3:
	var p := karte.kachel_pos(k)
	if k != Vector2i(int(daten.get("x", -1)), int(daten.get("y", -1))): return p
	var st: Dictionary = HeldFigur.person_daten(String(daten.get("person", daten.get("id", "")))).get("steht", {})
	if st.is_empty(): return p
	var b := float({"UP": PI, "DOWN": 0.0, "LEFT": -PI / 2, "RIGHT": PI / 2}.get(String(daten.get("blick", "DOWN")), 0.0))
	return p + Vector3(sin(b), 0, cos(b)) * float(st.get("vor_cm", 0)) / 100.0

## W12: Ruhen, die hier gehen: eine Ruhe mit „vor_kachel“ (daten/ruhe.json folgen, Wischen: COUNTER) nur auf der eigenen Kachel
## der Karte und wenn die Kachel in Blickrichtung der Karte so heißt; sonst wischte sie in der Luft
func ruhe_hier(liste: Array) -> Array:
	return liste.filter(func(n):
		var vk := String(ruhe_daten().get("folgen", {}).get(n, {}).get("vor_kachel", ""))
		if vk == "": return true
		if kachel != Vector2i(int(daten.get("x", -1)), int(daten.get("y", -1))): return false
		var bd: Vector2i = {"UP": Vector2i(0, -1), "DOWN": Vector2i(0, 1), "LEFT": Vector2i(-1, 0), "RIGHT": Vector2i(1, 0)}.get(String(daten.get("blick", "DOWN")), Vector2i(0, 1))
		var z := karte.zeichen(kachel + bd)
		return karte.kacheln.has(z) and String(karte.kacheln[z]["name"]) == vk)

# 758 A (Chef 09.11., 20:45, Archiv „758 A“; alt MapFolk.kt 103 sits, WorldScreen.kt 1088 dem Tisch zugewandt): Merkmal „sitzt“ je
# Person (leute.json: sitz_cm Hoehe des Hockers, zum_tisch_cm aus der Kachelmitte zum Tisch, raum.py setzt Hocker und Krug dorthin).
# Wer es hat, sitzt mit der Bewegung „Sitzen“ auf dem Hocker, Blick wie in der Karte (zum Tisch), steht nicht auf, weicht nicht und
# dreht sich nicht; schaut er her oder spricht er (wende_zu), wendet er nur den Kopf zum Helden (KopfDreher). Ohne „Sitzen“ (Figur
# ohne Kaufkoerper) steht er wie bisher.
const SITZ_BECKEN := 0.08                # m: Beckenknochen ueber der Sitzflaeche
var sitzt := {}
var kopf_dreher: KopfDreher

func setze_sitzen() -> void:
	var st: Dictionary = HeldFigur.person_daten(String(daten.get("id", ""))).get("sitzt", {})
	if st.is_empty() or anim == null or not anim.has_animation("Sitzen") or kachel != Vector2i(int(daten["x"]), int(daten["y"])): return
	var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
	var b := sk.find_bone("pelvis") if sk else -1
	if b < 0: return
	sitzt = st
	leib = float(st.get("leib_cm", LEIB * 100.0)) / 100.0   # 28.12.: er weicht nicht; so nah kommt der Held seiner Mitte (held.gd stehplatz)
	anim.get_animation("Sitzen").loop_mode = Animation.LOOP_LINEAR
	anim.play("Sitzen")
	anim.seek(zufall.randf() * anim.get_animation("Sitzen").length, true)
	var vor := Vector3(sin(rotation.y), 0, cos(rotation.y))
	var sitz := karte.kachel_pos(kachel) + vor * float(st.get("zum_tisch_cm", 0)) / 100.0
	position = sitz
	var becken := to_local(sk.to_global(sk.get_bone_global_pose(b).origin))   # Leute-Knoten: Figur steht auf y 0
	position = sitz + Vector3(0, float(st.get("sitz_cm", 45)) / 100.0 + SITZ_BECKEN - becken.y, 0) - global_basis * Vector3(becken.x, 0, becken.z)
	kopf_dreher = KopfDreher.new()
	kopf_dreher.vor = vor
	sk.add_child(kopf_dreher)
	if feuerhaende: feuerhaende.krug_name = "Klein_Krug_" + String(daten.get("id", ""))   # sein Krug auf dem Tisch (raum.py)

func sitzen(dt: float) -> void:
	# Chef 25.12., 17:00 (👍 auf Telegram, Nachricht 6124 „Frage zu Borin im Gasthaus“): wer sitzt und eine Sitz-Ruhe hat, schaut erst her, wenn der Held so nah steht wie in
	# daten/ruhe.json „sitz_ruhe“ je Person „schaut_kacheln“ (sonst trinkt er fast nie im Bild); ohne den Wert wie alle
	var sr: Dictionary = ruhe_daten().get("sitz_ruhe", {}).get(String(daten.get("person", daten.get("id", ""))), {})
	var s := schaut_her(dt, int(sr.get("schaut_kacheln", SCHAUT_KACHELN)))
	var zu := zugewandt_bis > 0 and Time.get_ticks_msec() < zugewandt_bis
	if zugewandt_bis > 0 and not zu: zugewandt_bis = 0
	kopf_dreher.ziel = held.global_position + Vector3(0, 1.5, 0) if held and (s or zu) else Vector3.INF
	if anim.current_animation != "Sitzen": anim.play("Sitzen", 0.3)
	# W12 (Release-Plan Block A; Chef 23.12., 11:17: Borin soll eine Trinkbewegung bekommen): wer sitzt, zieht ab und zu seine
	# Sitz-Ruhe (daten/ruhe.json „sitz_ruhe“ je Person: ruhe, pause_s von bis, dauer_s), die Arme macht feuerhaende.gd ueber
	# „Sitzen“; schaut der Held her oder spricht er, laesst er es. Der Klang haengt an pause (klang.gd _leute_klang)
	if sr.is_empty(): return
	if s or zu:
		pause = "Stehen"
		ruhe_bis = -1.0
	else:
		var ps: Array = sr["pause_s"]
		if ruhe_bis < 0.0: ruhe_bis = zufall.randf_range(float(ps[0]), float(ps[1]))
		ruhe_bis -= dt
		if ruhe_bis <= 0.0:
			if pause == "Stehen":
				pause = String(sr["ruhe"])
				ruhe_bis = float(sr["dauer_s"])
			else:
				pause = "Stehen"
				ruhe_bis = -1.0
	if feuerhaende: feuerhaende.pose = arme_pose(pause)

## 758: dreht nur Hals und Kopf zum Ziel (hoechstens 70 Grad zur Seite), weich hin und zurueck; Vector3.INF: geradeaus
class KopfDreher extends SkeletonModifier3D:
	const HOECHSTENS := 70.0
	const TEMPO := 3.0                   # 1/s
	var ziel := Vector3.INF
	var vor := Vector3.BACK              # Blick des Koerpers in der Welt (sitzt still)
	var koerper: Node3D = null           # 2199-Ü10: steht er, gilt dessen Blick (rotation.y) als vor, auch waehrend der Wende
	var winkel := 0.0                    # rad, jetzt
	func _process_modification() -> void:
		var sk := get_skeleton()
		var h := sk.find_bone("Head")
		if h < 0: return
		var soll := 0.0
		if koerper: vor = Vector3(sin(koerper.global_rotation.y), 0.0, cos(koerper.global_rotation.y))
		var kopf := sk.global_transform * sk.get_bone_global_pose(h)
		if ziel != Vector3.INF:   # Winkel um die Hochachse von vor nach hin (positiv: von +z nach +x)
			var hin := ziel - kopf.origin
			soll = clampf(atan2(vor.z * hin.x - vor.x * hin.z, vor.x * hin.x + vor.z * hin.z), -deg_to_rad(HOECHSTENS), deg_to_rad(HOECHSTENS))
		winkel = move_toward(winkel, soll, TEMPO * get_process_delta_time())
		if absf(winkel) < 0.001: return
		var kette := ["neck_01", "Head"].map(func(n): return sk.find_bone(n)).filter(func(i): return i >= 0)
		for i in kette:   # je Knochen die Haelfte um die Hochachse der Welt
			var g := sk.get_bone_global_pose(i)
			var auf := sk.global_basis.inverse() * Vector3.UP
			var n := Basis(auf.normalized(), winkel / kette.size()) * g.basis.orthonormalized()
			var pg := sk.get_bone_global_pose(sk.get_bone_parent(i))
			sk.set_bone_pose_rotation(i, (pg.basis.orthonormalized().inverse() * n).get_rotation_quaternion())

## 2199-Ü10: der Kopf blickt zur Richtung [b] (rad, wie rotation.y), der Rumpf steht; ein KopfDreher am Skelett (Hals neck_01, Head),
## einmal je Figur; ohne Kopfknochen nichts
func kopf_blick(b: float) -> void:
	if kopf_dreher == null:
		if wende_kurve.is_empty() or modell == null: return
		var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
		if sk == null or sk.find_bone("Head") < 0: return
		kopf_dreher = KopfDreher.new()
		kopf_dreher.koerper = self
		sk.add_child(kopf_dreher)
	if not sitzt.is_empty(): return
	kopf_dreher.ziel = global_position + Vector3(sin(b) * 10.0, 1.5, cos(b) * 10.0)

# 475: die Person auf dem Kaufkoerper mit eigenem Gesicht (heldfigur.gd person); false ohne Kaufdateien
# 1040.1 (Chef 13.11., 15:58, t283: „alle wie auf dem Drehteller“): Wenden mit Schritten auch auf dem Kaufkoerper. Vorher blieb
# wende_kurve hier leer (nur der Weg ueber -info.json fuellte sie), wende_von fand nichts und drehte stetig. Kurven aus
# held-klassen.json wende (held_klassen.py), Bewegungen Drehen_L/R aus bewegungen.bin
static func kauf_wende(ap: AnimationPlayer) -> Dictionary:
	var aus := {}
	var wi: Dictionary = HeldFigur.lade_info().get("wende", {})
	for n in ["Drehen_L", "Drehen_R", "Drehen180_L", "Drehen180_R"]:   # 1406
		var g: Array = (wi.get(n, {}) as Dictionary).get("gier", [])
		if ap and ap.has_animation(n) and g.size() > 1 and absf(float(g[g.size() - 1])) > 30.0:
			aus[n] = PackedFloat32Array(g.map(func(x): return deg_to_rad(float(x))))
	return aus

func baue_kauf(info_datei: String) -> bool:
	var m := HeldFigur.person(String(daten.get("person", daten["id"])), mats)
	if m == null: return false
	modell = m
	add_child(modell)
	anim = modell.get_node_or_null("AnimationPlayer") as AnimationPlayer
	ruhe_liste = HeldFigur.ruhe_von(String(daten.get("person", daten["id"])))   # 1044 zurueck
	ruhe_nacht = HeldFigur.ruhe_nacht_von(String(daten.get("person", daten["id"])))   # 11.12.
	var hsk := Gebiet.finde(modell, "Skeleton3D")
	if hsk: haltung = hsk.get_node_or_null("Haltung") as HeldFigur.Haltung
	var auf: Dictionary = HeldFigur.person_daten(String(daten.get("person", daten["id"]))).get("tragen", {})
	if hsk and not auf.is_empty():   # K1-076: Jorins Speer steht neben ihm wie Aldrics Stab, er geht damit wie ohne
		HeldFigur.bewaffne(modell, hsk, {"MAIN_HAND": {"base": String(auf["ding"])}})   # nach der Haltung, wie HeldFigur.person es ordnet
		if haltung: haltung.arme["R"] = "traegt"
		for c in hsk.get_children():
			if c is Tragen: (c as Tragen).stelle_auf(auf)
		if modell.has_meta("gang"): modell.remove_meta("gang")
	if hsk:   # 11.12.: Arme am Feuer (waermen, spaehen, stochern), nach der Haltung, damit sie darueber liegt
		feuerhaende = Feuerhaende.new()
		feuerhaende.name = "Feuerhaende"
		feuerhaende.koerper = self
		feuerhaende.rechts_voll = haltung != null and String(haltung.arme.get("R", "")) == "traegt"
		var bd: Vector2i = {"UP": Vector2i(0, -1), "DOWN": Vector2i(0, 1), "LEFT": Vector2i(-1, 0), "RIGHT": Vector2i(1, 0)}.get(String(daten.get("blick", "DOWN")), Vector2i(0, 1))
		feuerhaende.feuer = karte.kachel_pos(kachel + bd)   # Garrick: das Feuer liegt eine Kachel in Blickrichtung (abwehr wie 531)
		hsk.add_child(feuerhaende)
	wende_kurve = kauf_wende(anim)   # 1040.1
	gang = float(modell.get_meta("gehen_m_je_s", HeldFigur.TAKT_GEHEN))
	var alt := 1.08
	if FileAccess.file_exists(info_datei):
		var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(info_datei))
		alt = float(info.get("gehen_m_je_s", alt))
	gehen = HeldFigur.TAKT_GEHEN * KAUF_GEHEN * clampf(alt / 1.08, 0.8, 1.2)
	var wg := String(modell.get_meta("gang", ""))
	if wg != "" and anim and anim.has_animation("Gehen_" + wg) and float(modell.get_meta("gang_gehen_m_je_s", 0.0)) > 0.01:
		geh_anim = "Gehen_" + wg
		gang = float(modell.get_meta("gang_gehen_m_je_s"))
	eil_m = float(modell.get_meta("rennen_m_je_s", 0.0))   # 1086
	Gebiet.umsehen_an(anim)   # K1-144
	Gebiet.ruhe_bewegungen_an(anim, [Gebiet.GEWICHT, Gebiet.RUECKEN, Gebiet.WINKEN].filter(func(n): return n in ruhe_liste))
	if anim:
		anim.play("Stehen")
		anim.seek(zufall.randf() * 2.0, true)
	Gebiet.atem_an(modell, anim, hash(String(daten.get("id", ""))) ^ 4532)
	position = platz(kachel)
	blick = {"UP": PI, "DOWN": 0.0, "LEFT": -PI / 2, "RIGHT": PI / 2}.get(String(daten.get("blick", "DOWN")), 0.0)
	rotation.y = blick
	return true

func tempo_soll() -> float: return gehen if gehen > 0.0 else gang
# m/s, die die Figur jetzt anstrebt: Flucht (591), Heimrennen (1086) oder Gehen
func laufe_soll() -> float:
	if flucht or unter_eile: return flucht_tempo()   # W3: vor dem Regen rennt es wie auf der Flucht
	if eilt: return eil_m if eil_m > 0.0 else karte.laufen * 1.15
	if taetig.has("gang") and eil_m > 0.0: return eil_m * float(taetig.get("tempo", 1.0))   # 4.3: mit dem Reifen   # ohne Rennen der Figur etwas schneller als der rennende Held
	return tempo_soll() * TEMPO

# 348.6 Leute Runde 4b (Chef 25.10., 21:33: „Wieso tragen die … NPC nicht Objekte“): Stab, Speer, Hammer als eigene .glb aus
# Jerrys waffen.py (Modellregel 4, daten/waffen/<kennung>.bin, Griff = Ursprung, Schaft nach +Y) in der rechten Faust; die Haltung
# (Faust vor der Brust) backt rig.py. Der Schaft steht aufrecht, oben etwas nach hinten an die Schulter gelehnt, und folgt der Faust.
var ding: Node3D
var ding_griff := Vector3.ZERO
# CC0 Runde 4 (Fremdpruefung Runde 3: Aldrics Stab schwebt): reicht das Ding weit unter den Ursprung (Stab: Mitte, 0,85 m nach
# unten), steht es mit dem unteren Ende auf dem Boden und gleitet durch die Faust; ding_unten = Laenge unter dem Ursprung
var ding_unten := 0.0
func baue_ding(info: Dictionary) -> void:
	var k := String(info.get("traegt", ""))
	if k == "" or not FileAccess.file_exists("res://daten/waffen/%s.bin" % k): return
	var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D
	var kn := String(info.get("knochen_R", "foR-wrR"))     # 348.6 CC0-Geruest: hand_r (geruest.py)
	if sk == null or sk.find_bone(kn) < 0: return
	var g: Array = info.get("griff_R", [0.0, 0.2, 0.0])
	ding_griff = Vector3(float(g[0]), float(g[1]), float(g[2]))
	var ba := BoneAttachment3D.new()
	ba.bone_name = kn
	sk.add_child(ba)
	ding = Gebiet.lade_glb("res://daten/waffen/%s.bin" % k)
	ding.name = "Ding"
	ba.add_child(ding)
	for m in ding.find_children("*", "MeshInstance3D", true, false):
		ding_unten = maxf(ding_unten, -(m as MeshInstance3D).get_aabb().position.y)
	Gebiet.male(ding, null, 2, mats)
	var am := Gebiet.finde(modell, "AnimationPlayer") as AnimationPlayer
	if am: am.mixer_applied.connect(richte_ding)   # nach jedem Schritt der Bewegung (die Fackel des Helden hing ein Bild nach, Runde 5b)

# auch ohne laufende Bewegung (Ansicht --leute haelt die Figuren an und dreht sie danach; der Stab lag dort quer durch den Hals)
func _physics_process(_dt: float) -> void:
	if ding: richte_ding()

# CC0 Feinschliff (Fremdpruefung 4c: Aldrics Stab lief dicht hinter Hals und Kopf, die Spitze wanderte im Gehen nicht mit, der Fuss
# glitt ueber den Boden): ein langer Stab steht vorn neben dem rechten Fuss und laeuft oben durch die Faust (aussen vor der Schulter, rig.py); im Gehen bleibt
# der Fuss stehen, bis die Faust STAB_VOR ueber ihn hinaus ist, dann setzt sie ihn in STAB_SETZ s vor sich neu auf
# Feinschliff 2: das Ziel geht beim Umsetzen mit der Faust (landet immer STAB_SETZ_VOR vor ihr). Fast senkrecht (5 cm vor der Faust)
# war beim Helfer schlechter: die Spitze stand im Gehen genau ueber dem Kopf und ragte aus dem Schaedel; zurueckgeneigt liegt sie dahinter
# Feinschliff 3 (Helfer: auch zurueckgeneigt kreuzte die Spitze den Kopf, auf Kopfhoehe lag der Stab 13-17 cm neben der Kopfmitte):
# Wanderstab, die Faust vorn vor der Brust (rig.py „stab“), der Schaft fast senkrecht vor dem Gesicht, umgesetzt etwa jeden Schritt
const STAB_VOR := 0.14                 # m: so weit geht die Faust ueber den stehenden Stab hinaus
const STAB_SETZ := 0.22                # s: Umsetzen
const STAB_SETZ_VOR := 0.14            # m: so weit vor der Faust setzt er auf (wie das Pruefblatt)
const STAB_AB := Vector2(0.03, 0.03)   # m: Fuss des Stabs in Ruhe aussen und vorn von der Faust (fast senkrecht)
var stab_fuss := Vector3.INF           # unteres Ende (Welt); INF: noch nicht gesetzt
var stab_von := Vector3.ZERO
var stab_nach := Vector3.ZERO
var stab_t := 1.0                      # Umsetzen 0..1
var stab_geht := false
var stab_uhr := 0

func richte_ding() -> void:
	var ba := ding.get_parent() as BoneAttachment3D
	var sk := ba.get_parent() as Skeleton3D
	var pose := sk.global_transform * sk.get_bone_global_pose(sk.find_bone(ba.bone_name))
	var p := pose * ding_griff
	var y := (Vector3.UP - global_basis.z.normalized() * 0.18 - global_basis.x.normalized() * 0.08).normalized()
	if ding_unten > 0.3:
		var jetzt := Time.get_ticks_usec()
		var dt := clampf((jetzt - stab_uhr) / 1e6, 0.0, 0.1) if stab_uhr > 0 else 0.0
		stab_uhr = jetzt
		var vorn := global_basis.z.normalized()
		var aussen := -global_basis.x.normalized()      # die Figur blickt nach +Z, ihre Rechte ist -X
		var ruhe := Vector3(p.x, global_position.y, p.z) + aussen * STAB_AB.x + vorn * STAB_AB.y
		if stab_fuss == Vector3.INF:
			stab_fuss = ruhe
			stab_nach = ruhe
		if stab_t >= 1.0:
			var geht := anim != null and anim.current_animation == "Gehen" and anim.is_playing()
			var neu := Vector3.INF
			if geht and (p - stab_fuss).dot(vorn) > STAB_VOR: neu = ruhe + vorn * (STAB_SETZ_VOR - STAB_AB.y)
			elif not geht and stab_fuss.distance_to(ruhe) > 0.04: neu = ruhe
			if neu != Vector3.INF:
				stab_von = stab_fuss
				stab_nach = neu
				stab_t = 0.0
				stab_geht = geht
		if stab_t < 1.0:
			if stab_geht: stab_nach = ruhe + vorn * (STAB_SETZ_VOR - STAB_AB.y)   # das Ziel geht mit der Faust
			stab_t = minf(1.0, stab_t + dt / STAB_SETZ)
			stab_fuss = stab_von.lerp(stab_nach, smoothstep(0.0, 1.0, stab_t)) + Vector3.UP * 0.06 * sin(PI * stab_t)
		y = p - stab_fuss
		y.y = maxf(y.y, 0.5)
		y = y.normalized()
	var x := (global_basis.x - y * global_basis.x.dot(y)).normalized()
	ding.global_basis = Basis(x, y, x.cross(y))
	if ding_unten > 0.3:
		p = stab_fuss + y * ding_unten   # der Schaft laeuft durch den Griff, das untere Ende steht auf stab_fuss
	ding.global_position = p

var nacht_k := 0.0
func nacht(k: float) -> void:
	nacht_k = k
	if abwehr: abwehr.nacht_k = k
	for m in mats: (m as ShaderMaterial).set_shader_parameter("fill", 0.42 * (1.0 - k))

# fuer Held.frei: steht hier jemand?
func sperrt(p: Vector3) -> bool:
	if drinnen or not da or Time.get_ticks_msec() < durch_bis: return false
	var ab := Vector2(p.x - position.x, p.z - position.z).length()
	# Dorfhund: wer schon dicht bei ihm steht, kommt immer von ihm fort (er setzt sich zu ihm, Chef 28.12.)
	if sinn and held and ab >= Vector2(held.position.x - position.x, held.position.z - position.z).length(): return false
	return ab < leib

# 348.6 Ausweichen wie alt (Game.makeWay, 92; Chef 16:12: „man kann ja auch noch keine NPCs oder Tiere … schieben“): wer vom Helden
# geschoben wird, tritt zur Seite (links oder rechts des Wegs, sonst voran) und bleibt dort einen Moment (alt 4 s), bevor der Tag
# weitergeht; Wachen auf ihrer Runde nicht (alt: patrol). Tiere auch.
func weicht() -> bool: return da and not drinnen and not daten.has("runde") and sitzt.is_empty()   # 758: wer sitzt, steht nicht auf

func weiche(d: Vector2i) -> bool:
	if sinn and tier_schreck(): return true   # der Held drückt aus dem Stand gegen den Hund
	# 416.2 (Chef 31.10.: „Platzwechsel statt nur Schieben“; 02.11., 10:52, Build 146: „Ziege wird geschoben, kein Platztausch“):
	# zuerst tauscht, wer geschoben wird, mit dem Helden den Platz; solange gehen beide durcheinander hindurch. Nur wo das nicht
	# geht (Held nicht daneben, sein Platz nicht fuer sie, etwa ein Tier auf dem Weg), tritt sie zur Seite, sonst voran (alt makeWay)
	var h := held_kachel()
	var u := h - kachel
	var nachbar := absi(u.x) + absi(u.y) == 1 or (absi(u.x) == 1 and absi(u.y) == 1 and karte.begehbar(kachel + Vector2i(u.x, 0)) and karte.begehbar(kachel + Vector2i(0, u.y)))
	if nachbar and frei_fuer_mich(h, true):
		# 1079 (ziege_4162 rot in Lauf 413, 450, 467; am Rechner mit den Hühnern am Heuhaufen nachgestellt): ein fliehendes Huhn,
		# dessen Schritt auf die Kachel des Helden zielt, sperrte den Tausch, die Ziege wurde geschoben. Es sucht sich neu einen Weg
		# 1325 (Lauf 499, 500; in ziege_4162 nachgestellt): ebenso jeder, der zur Kachel des Helden nur unterwegs ist (sein Schritt
		# galt, bevor der Held dort stand), etwa eine Person auf ihrem Weg; er plant neu (gehe_nach geht um den Helden herum)
		for l in get_parent().get_children():
			if l is Leute and l != self and l.ziel == h and l.kachel != h:
				l.ziel = Vector2i(-1, -1)
				l.weg.clear()
		ziel = h
		warte = 4.0
		durch_bis = Time.get_ticks_msec() + DURCH_MS
		if daten.has("tier_runde"):
			pause = "Stehen"
			tier_ankunft = false
			bogen.clear()
		return true
	var seiten := [Vector2i(d.y, d.x), Vector2i(-d.y, -d.x)]   # quer zum Weg, in zufaelliger Folge
	if zufall.randf() < 0.5: seiten.reverse()
	for s in seiten + [d]:
		var n: Vector2i = kachel + s
		if frei_fuer_mich(n):
			ziel = n
			warte = 4.0
			if daten.has("tier_runde"):
				pause = "Stehen"
				tier_ankunft = false
				bogen.clear()
			return true
	return false

func held_kachel() -> Vector2i:
	if not held: return Vector2i(-99, -99)
	var k := karte.pos_kachel(held.position)
	if not karte.begehbar(k) and held is Held: return (held as Held).kachel   # Paula 10.12.: an einer Laternenecke die Kachel davor
	return k

func nah_am_held(t: Vector2i) -> bool:
	var h := held_kachel()
	return absi(t.x - h.x) + absi(t.y - h.y) <= 1

func frei_fuer_mich(t: Vector2i, held_da := false) -> bool:
	if not karte.begehbar(t) or not karte.ausgang(t).is_empty(): return false
	# beim Platzwechsel (held_da) darf ein Tier kurz auf den Weg des Helden; zurueck auf seinen Boden streift es von selbst
	# Tiere auf fester Dorfrunde (Dorfhund) nutzen auf dem Weg zwischen ihren Plaetzen auch feste Wege
	if daten.has("tier") and not held_da and not daten.has("tier_runde") and not (Leute.tierboden_gross(karte, t) if leib > 0.7 else Leute.tierboden(karte, t)): return false
	if t == held_kachel() and not held_da: return false
	# im Weg ist, wer da und nicht im Haus ist (390), auch im Nebel: visible trägt seit 505 auch die Sicht des Helden
	for l in get_parent().get_children():
		if l is Leute and l != self and l.da and not l.drinnen and (l.kachel == t or l.ziel == t):
			if held_da and l.kachel != t: continue   # 1079, 1325: nur im Schritt dorthin, er plant neu (weiche)
			# 1383 (Lauf 513, in ziege_4162 nachgestellt): ein Tier, das eben von der Kachel des Helden flieht (Schritt fort), steht dort
			# nur noch im Aufbruch; es sperrte den Tausch, die Ziege trat voran
			if held_da and l.flucht and l.ziel.x >= 0 and l.ziel != t: continue
			return false
	return true

## K1-007: Bosse stehen als Leute auf der Karte, streuner.gd gibt nur seinen eigenen Monstern Laut; Krogg und Grak waren darum stumm.
## Sie haben keine Ruhegeste: Der Laut kommt mit dem Beginn einer sichtbaren Bewegung (jede Runde des Stehens, erster Tritt beim
## Wenden). Orte, Hörweite und Pause: kampfklang.json „ruhelaut_karte“ „bosse“
var laut_pause := 0.0                   # s bis zum nächsten
var laut_anim := ""
var laut_stelle := 0.0
func _ruhelaut(dt: float) -> void:
	var w: Dictionary = Streuner.laut_werte()["bosse"]
	var klang := get_node_or_null("/root/Klang")
	if klang == null or held == null or anim == null or not String(karte.daten.get("art", "")) in w["orte"]: return
	laut_pause -= dt
	var beginnt := String(anim.current_animation) != laut_anim or anim.current_animation_position < laut_stelle
	laut_anim = anim.current_animation
	laut_stelle = anim.current_animation_position
	if not beginnt or laut_pause > 0.0 or still or not is_visible_in_tree(): return
	modell.kampfort.hoerer = held.global_position
	modell.kampfort.hoerweite = w
	if Streuner.gib_laut(klang, String(daten["aussehen"]).trim_prefix("monster:"), "Boss", modell.kampfort, global_position):
		laut_pause = zufall.randf_range(float(w["pause_ms"][0]), float(w["pause_ms"][1])) / 1000.0

# 416.4 (Chef 01.11., 13:1x: „von Stehen zu Gehen oder Laufen muss weich sein. Egal, wer sich bewegt“): wer auf der Runde von Kachel
# zu Kachel weitergeht, stand bisher ein Bild lang (Stehen 0,25 s angespielt, dann Gehen 0,18 s an zufaelliger Stelle: Sprung je
# Kachel). Jetzt entscheidet sie erst, ob sie weitergeht; nur wer stehen bleibt, blendet in die Pause
func _process(dt: float) -> void:
	# 814 (Chef 11.11., 16:14: „der Held steht direkt beim Hühnchen. Da passiert halt einfach wieder nichts“): auch unterwegs; vorher
	# prüfte nur ein stehendes Tier die Flucht, ein Huhn auf seinem Streifgang (langsam, gut die Hälfte der Zeit) floh nie. MapHen
	# prüft jedes Bild (near < SHY); das Tier bricht den Schritt ab, fliehe() wählt die Kachel weg vom Helden
	if ziel.x >= 0 and not flucht and kann_fliehen() and held_abstand() < FLUCHT_NAH:
		ziel = Vector2i(-1, -1)
		weg.clear()
	unterstand_pruefe(dt)   # W3
	kopf_warte -= dt
	# 977 (Tuffy 744): der Kampfort-Ersatz Streuner.Stub hat keine laufende Uhr, figur._ruhebewegung wartete bei 0 ewig; Grimmzahn
	# stand darum ohne Ruhebewegung. Die Uhr läuft mit der Spielzeit (vor der Figur, die als Kind danach verarbeitet wird)
	if monster and modell != null and "kampfort" in modell and modell.kampfort != null:
		modell.kampfort.clock_ms = float(Time.get_ticks_msec())
		_ruhelaut(dt)
	if not sitzt.is_empty():
		sitzen(dt)
		return
	if sinn: tier_sinne(dt)
	if ziel.x >= 0:
		laufe(dt)
		return
	if fliehe():   # 591: ohne ein Bild Stehen zwischen zwei Kacheln der Flucht
		laufe(dt)
		return
	if anim and not taetig.is_empty():   # 4.3: Grundbewegung der Taetigkeit, dazwischen je ein Einschub
		if ruhe_bis < 0.0:
			ruhe_bis = taetig_grund_dauer()
			taetig_klang(pause)
		ruhe_bis -= dt
		if ruhe_bis <= 0.0:
			var dazu: Array = taetig.get("dazu", []).filter(func(n): return anim.has_animation(String(n)))
			if pause == String(taetig["grund"]) and not dazu.is_empty():
				pause = String(dazu[zufall.randi_range(0, dazu.size() - 1)])
				ruhe_bis = anim.get_animation(pause).length
				taetig_klang(pause)
			else:
				pause = String(taetig["grund"])
				ruhe_bis = taetig_grund_dauer()
				taetig_klang(pause)   # Liska redet weiter
	# 11.12. (Chef 06:29: Garrick „die ganze Zeit die Hand an seinen Kopf … Nonstop“): seit 1044 kommen Ruhebewegungen ohne „Stehen“
	# im Namen (Ruhe_Trinken, Ruhe_Greifen, Gesten …); die Bedingung kannte nur „Stehen*“, wer eine davon zog, blieb fuer immer darin
	elif anim and not daten.has("tier_runde") and (pause.begins_with("Stehen") or ruhe_liste.has(pause) or ruhe_nacht.has(pause) or ruhe_teil(pause)):   # 397
		if ruhe_bis < 0.0: ruhe_bis = anim.get_animation("Stehen").length * zufall.randi_range(2, 4)
		ruhe_bis -= dt
		if ruhe_bis <= 0.0:
			if not ruhe_folge.is_empty():   # 11.12.: naechster Teil der Folge (Schleife, Aufstehen)
				var f: Array = ruhe_folge.pop_front()
				pause = f[0]; ruhe_bis = float(f[1])
				if ruhe_folge.is_empty(): ruhe_raus = ""
			else:
				var r := Gebiet.ruhe_naechste(anim, pause, zufall, ruhe_hier(ruhe_nacht if nachts() else ruhe_liste))
				pause = r[0]; ruhe_bis = float(r[1])
				folge_an()
	stehen(dt)
	if anim and (nick > 0.0 or pause == "Bodensitz"): einnicken(dt)   # 11.12.
	if ziel.x >= 0: return
	tempo_jetzt = 0.0
	if monster and anim and anim.has_animation("Gehen") and (absf(angle_difference(rotation.y, blick)) > Streuner.DREH_TRITT and dreh_frei > 0.0 or Time.get_ticks_msec() < tritt_bis):
		if anim.current_animation != "Gehen": anim.play("Gehen", 0.2)     # 560: wendet mit Tritten
		anim.speed_scale = Streuner.TRITT_TEMPO
		return
	var soll_anim := stand_anim(pause)   # 11.12.: Waermen laeuft auf Stehen, Schueren auf Hocken (Arme: feuerhaende.gd)
	if feuerhaende:
		# 11.12.: beim Spaehen die Hand erst an die Stirn, wenn er sich hingedreht hat
		feuerhaende.pose = arme_pose(pause) if wende == "" and absf(angle_difference(rotation.y, blick)) < WENDE_AB else ""
		# W6 (alt MapFolk.kt:216-229 „Geste bei Neuem“, Normalfall Hand): solange das Zeichen „!“ steht, hebt sie die rechte Hand
		if ruf_zeichen and ruf_zeichen.visible: feuerhaende.pose = "ruf_hand"
		feuerhaende.aufrichten_grad = float(ruhe_daten().get("folgen", {}).get(soll_anim, {}).get("aufrichten_grad", 0.0))
	# 4.3: wendet sie sich vom Stand weg (Held hinter ihr), steht sie normal statt mit den Haenden in der Luft
	if not taetig.is_empty() and not taetig.has("runde") and absf(angle_difference(rotation.y, taetig_blick)) > deg_to_rad(float(taetig.get("abwenden_grad", 45))): soll_anim = "Stehen"
	if anim and anim.current_animation != soll_anim and wende == "":
		var bl := ruhe_blende(anim.current_animation, soll_anim)
		anim.play(soll_anim, bl, ruhe_tempo(pause))
		if haltung == null and modell: haltung = Gebiet.finde(modell, "Skeleton3D").get_node_or_null("Haltung") as HeldFigur.Haltung if Gebiet.finde(modell, "Skeleton3D") else null
		if haltung: haltung.grund_blende = maxf(bl, HeldFigur.Haltung.DAME_BLENDE)   # 11.12.: Grundstand so weich wie die Bewegung
		anim.speed_scale = 1.0

# 11.12. (Chef 06:29, Garrick; alt MapFolk.kt squatAt): Ruhe-Folgen aus daten/ruhe.json. Zieht ruhe_naechste eine Folge (Hocken,
# Bodensitz), kommt erst „rein“, dann die Schleife (schleifen von, bis), dann „raus“; danach wieder Stehen
var feuerhaende: Feuerhaende = null      # 11.12.: Arme ueber der Ruhe (Garrick waermt, spaeht, stochert)
var haltung: HeldFigur.Haltung = null   # 11.12.: Grundstand der Person (heldfigur.gd), Blende beim Wechsel
static var _ruhe := {}
static func ruhe_daten() -> Dictionary:
	if _ruhe.is_empty() and FileAccess.file_exists("res://daten/ruhe.json"):
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://daten/ruhe.json"))
		if j is Dictionary: _ruhe = j
	return _ruhe

## K1-144 (Chef 02.01., 12:03: „gerne die Dorfbewohner ab und zu mal … aber nicht regelmäßig“): Stehen_2 (Hand am Kopf) läuft je Person
## erst nach kopf_pause Sekunden wieder, sonst dasselbe Umsehen mit hängenden Armen; ebenso Pims Winken, sonst verlagert er das Gewicht.
## Wer etwas in der Hand hält (Jorins Speer, Aldrics Stab) oder die Hände vorn hat (Lyras Damenstand), fasst sich nie an den Kopf. Eine begonnene Geste läuft zu Ende
func stand_anim(n: String) -> String:
	var a := ruhe_anim(n)
	var sonst: String = {Gebiet.KOPFGESTE: Gebiet.UMSEHEN, Gebiet.WINKEN: Gebiet.GEWICHT}.get(a, "")
	if sonst == "" or anim == null or not anim.has_animation(sonst): return a
	var cur := String(anim.current_animation)
	if cur == a and kopf_warte <= 0.0: kopf_warte = kopf_zufall.randf_range(kopf_pause().x, kopf_pause().y)
	if cur in [a, sonst]: return cur
	var hand_frei := haltung == null or not haltung.dame and String(haltung.arme.get("R", "")) != "traegt"
	return a if hand_frei and kopf_warte <= 0.0 else sonst

static func kopf_pause() -> Vector2:
	var p: Array = ruhe_daten().get("seltene_geste", {}).get("pause_s", [90, 240])
	return Vector2(float(p[0]), float(p[1]))

## 11.12.: die Bewegung, die fuer die Ruhe n laeuft (daten/ruhe.json folgen.<n>.basis, sonst n)
static func ruhe_anim(n: String) -> String:
	return String(ruhe_daten().get("folgen", {}).get(n, {}).get("basis", n))

## 11.12. (Sokrates 11:12: Hinhocken, Aufstehen, Hinsetzen zu schnell; Trinken endet mit Armschwung): Tempo je Bewegung
## (daten/ruhe.json „tempo“, 1 = wie gekauft) und Ende je Bewegung („ende_s“, abgeschnitten); Laenge in Spielsekunden
static func ruhe_tempo(n: String) -> float:
	return maxf(float(ruhe_daten().get("tempo", {}).get(n, 1.0)), 0.05)

static func ruhe_laenge(ap: AnimationPlayer, n: String) -> float:
	var l: float = ap.get_animation(ruhe_anim(n)).length
	return minf(l, float(ruhe_daten().get("ende_s", {}).get(n, l))) / ruhe_tempo(n)

## 11.12.: Pose der Arme bei der Ruhe n fuer diese Person (feuerhaende.gd), "" keine
func arme_pose(n: String) -> String:
	var je: Dictionary = ruhe_daten().get("arme_je", {}).get(String(daten.get("person", daten.get("id", ""))), {})
	if je.has(n): return String(je[n])
	return String(ruhe_daten().get("folgen", {}).get(n, {}).get("arme", ""))

func nachts() -> bool:
	return nacht_k >= float(ruhe_daten().get("nacht_ab", 0.5))

## Teil einer Folge (rein, raus) zaehlt zur Ruhe
func ruhe_teil(n: String) -> bool:
	for f in ruhe_daten().get("folgen", {}).values():
		if String(f.get("rein", "")) == n or String(f.get("raus", "")) == n or String(f.get("mitte", "")) == n: return true
	return false

func folge_an() -> void:
	var f: Dictionary = ruhe_daten().get("folgen", {}).get(pause, {})
	if f.is_empty(): return
	if schaut or zugewandt_bis > 0:   # der Held steht bei ihm: nicht hinhocken oder hinsetzen
		pause = "Stehen"
		ruhe_bis = anim.get_animation("Stehen").length * zufall.randi_range(2, 4)
		return
	var schleife := pause
	var sch: Array = f.get("schleifen_nacht" if nachts() and f.has("schleifen_nacht") else "schleifen", [1, 1])
	var lang := ruhe_laenge(anim, schleife) * zufall.randi_range(int(sch[0]), int(sch[1]))
	var rein := String(f.get("rein", ""))
	var raus := String(f.get("raus", ""))
	var mitte := String(f.get("mitte", ""))   # 11.12.: dazwischen einmal (Garrick stochert in der Glut, alt STOKE)
	var teile: Array = []
	if rein != "" and anim.has_animation(rein): teile.append([rein, ruhe_laenge(anim, rein)])
	if mitte != "" and anim.has_animation(ruhe_anim(mitte)) and zufall.randf() < float(f.get("mitte_anteil", 1.0)):
		var mb: Array = f.get("mitte_bei", [0.3, 0.6])   # Anteil der Schleife vor dem Einschub
		var a := lang * zufall.randf_range(float(mb[0]), float(mb[1]))
		teile.append([schleife, a])
		teile.append([mitte, ruhe_laenge(anim, mitte) * int(f.get("mitte_mal", 1))])
		teile.append([schleife, lang - a])
	else:
		teile.append([schleife, lang])
	ruhe_raus = ""
	if raus != "" and anim.has_animation(raus):
		teile.append([raus, ruhe_laenge(anim, raus)])
		ruhe_raus = raus
	var erst: Array = teile.pop_front()
	pause = erst[0]
	ruhe_bis = float(erst[1])
	ruhe_folge = teile
	nick_t = 0.0
	nick_abschnitt = -1

## 11.12. (Chef 07:34 „Eindüsen am Feuer“; alt MapFolk.kt dozing): nachts in einer Folge mit „einnicken“ sinkt der Kopf nach einer
## Weile auf die Brust; alle paar Sekunden faehrt er manchmal kurz hoch. Gibt den Nickwinkel (Grad nach vorn) fuer die Haltung
var nick_t := 0.0
var nick := 0.0
var nick_zuck := -1.0
var nick_abschnitt := -1
func einnicken(dt: float) -> void:
	var f: Dictionary = {}
	for k in ruhe_daten().get("folgen", {}):
		if k == pause: f = ruhe_daten()["folgen"][k]
	var e: Dictionary = f.get("einnicken", {})
	var soll := 0.0
	if not e.is_empty() and nachts() and not schaut and zugewandt_bis == 0:
		nick_t += dt
		var ab: float = float(e.get("nach_s", 4.0))
		if nick_t > ab:
			soll = float(e.get("tief_grad", 25.0))
			var alle := float(e.get("zucken_alle_s", 6.0))
			var p := fmod(nick_t - ab, alle)
			var abschnitt := int((nick_t - ab) / alle)
			if abschnitt != nick_abschnitt:   # neuer Abschnitt: zuckt er diesmal hoch, und wann
				nick_abschnitt = abschnitt
				nick_zuck = zufall.randf_range(float(e.get("zucken_ab_s", 1.5)), alle - float(e.get("zucken_rand_s", 1.0))) if zufall.randf() < float(e.get("zucken_anteil", 0.5)) else -1.0
			if nick_zuck >= 0.0 and p >= nick_zuck and p < nick_zuck + float(e.get("zucken_s", 0.45)): soll = 0.0
	var tempo := float(e.get("sinken_grad_je_s", 15.0)) if soll > nick else float(e.get("hoch_grad_je_s", 120.0))
	nick = move_toward(nick, soll, tempo * dt)
	if haltung: haltung.nick = nick

## Ueberblendung in eine Folge und aus ihr heraus (daten/ruhe.json blende), sonst wie Held
func ruhe_blende(von: String, nach: String) -> float:
	var fo: Dictionary = ruhe_daten().get("folgen", {})
	var je: Dictionary = ruhe_daten().get("blende_je", {})   # 11.12.: je Bewegung (Trinken weich zurueck, Bildpruefer „ruckt“)
	for n in [von, nach]:
		if je.has(n): return float(je[n])
	for n in [von, nach]:
		for k in fo:
			if (k == n or String(fo[k].get("rein", "")) == n or String(fo[k].get("raus", "")) == n or String(fo[k].get("mitte", "")) == n) and fo[k].has("blende"):
				return float(fo[k]["blende"])
	return Held.ueberblendung(von, false)

## 11.12. (Chef 12:20 zu Garrick: „natürlich mit Schritten drehen und mal woanders hinspähen und sich dann wieder halt gemütlich
## zum Feuer umdrehen … nicht wie im Playmobil-Männchen“): eine Ruhe mit „dreh_grad“ (daten/ruhe.json, Spaehen) wendet ihn mit
## Schritten (drehe_stehend, Drehen_L/R) zu einer Seite; danach zurueck zur alten Blickrichtung, gemaechlich (dreh_rad_je_s)
var spaeh_heim := INF          # Blickrichtung vor dem Wegdrehen; INF: dreht nicht weg
var spaeh_rate := 0.0          # rad/s beim Weg- und Zurueckdrehen, 0: wie sonst
var spaeh_tempo_min := 0.7     # kleinstes Abspieltempo der Wende dabei
var spaeh_warte := 0.0         # s seit dem Ende des Spaehens: erst die Hand sinken lassen, dann zurueckdrehen
func spaeh_wende(dt: float) -> void:
	var f: Dictionary = ruhe_daten().get("folgen", {}).get(pause, {})
	if f.has("dreh_grad") and spaeh_heim == INF and zugewandt_bis == 0 and not schaut:
		var g: Array = f["dreh_grad"]
		spaeh_heim = blick
		spaeh_warte = 0.0
		spaeh_rate = float(f.get("dreh_rad_je_s", DREH_STEH))
		spaeh_tempo_min = float(f.get("dreh_tempo_min", 0.7))
		blick = spaeh_heim + deg_to_rad(zufall.randf_range(float(g[0]), float(g[1]))) * (1.0 if zufall.randf() < 0.5 else -1.0)
	elif not f.has("dreh_grad") and spaeh_heim != INF:
		spaeh_warte += dt
		if spaeh_warte >= float(ruhe_daten().get("folgen", {}).get("Spaehen", {}).get("zurueck_nach_s", 0.0)): spaeh_ende()
	if spaeh_heim == INF and spaeh_rate > 0.0 and absf(angle_difference(rotation.y, blick)) < WENDE_AB and wende == "": spaeh_rate = 0.0

## 11.12. (Pruefer): steht er gerade aus Hocke oder Sitz auf, wendet er sich erst danach (sonst Drehschritte am Boden)
func steht_auf() -> bool:
	if ruhe_bis <= 0.0: return false
	for f in ruhe_daten().get("folgen", {}).values():
		if String(f.get("raus", "")) == pause: return true
	return false

func spaeh_ende() -> void:
	if spaeh_heim == INF: return
	blick = spaeh_heim
	spaeh_heim = INF

## der Held stoert (schaut her, spricht): wer hockt oder sitzt, steht auf; aus einer Folge mit „raus“ ueber diese, sonst gleich Stehen.
## sofort (ein Tier kommt, alt „he starts up“): gleich ins Stehen, ohne „raus“
func ruhe_aufstehen(sofort := false) -> void:
	spaeh_ende()
	if sofort and (ruhe_teil(pause) or ruhe_daten().get("folgen", {}).has(pause)):
		pause = "Stehen"
		ruhe_bis = -1.0
		ruhe_folge.clear()
		ruhe_raus = ""
	elif ruhe_raus != "" and pause != ruhe_raus:
		pause = ruhe_raus
		ruhe_bis = ruhe_laenge(anim, ruhe_raus)
		ruhe_folge.clear()
		ruhe_raus = ""
	elif ruhe_daten().get("folgen", {}).has(pause):
		pause = "Stehen"
		ruhe_bis = -1.0
		ruhe_folge.clear()

# 531: Garrick wehrt am Schutzort ein Tier mit der Fackel ab (herde.gd abgewehrt, abwehr.gd); so lange steht er und schaut zum Tier
var abwehr: Abwehr
func wehre_ab(wo: Vector3) -> void:
	if abwehr == null:
		var sk := Gebiet.finde(modell, "Skeleton3D") as Skeleton3D if modell else null
		if sk == null: return
		abwehr = Abwehr.baue(sk, self)
		abwehr.nacht_k = nacht_k
	if abwehr.laeuft(): return
	ruhe_aufstehen(true)   # 11.12.: hockt oder sitzt er, springt er auf
	# 531 Film: das Feuer liegt eine Kachel in seiner Blickrichtung (Story.kt: Garrick links vom Feuer, Blick RECHTS)
	var k := (karte.kachel_pos(Vector2i(1, 0)) - karte.kachel_pos(Vector2i(0, 0))).length()
	abwehr.los(wo, global_position + Vector3(sin(blick), 0, cos(blick)) * k)

func stehen(dt: float) -> void:
	if abwehr and abwehr.laeuft():
		var soll := atan2(abwehr.ziel.x - global_position.x, abwehr.ziel.z - global_position.z) if abwehr.zum_tier() else blick
		rotation.y = drehe(rotation.y, soll, DREH_ZU * dt)
		warte = maxf(warte, 1.0)
		return
	# 1086 (Chef 13.11., 15:47, t283.5: „Text sagt, er rennt heim, steht aber neben mir, passiert nichts“; nachgestellt in pim_rennt_1086):
	# eilt setzte erst plan_jetzt im Tagesplan, und den erreichte Pim erst nach der Zuwendung (10 s) und nur, wenn der Held nicht mehr
	# bei ihm stand (schaut). Jetzt gleich nach dem Gespraech, in dem er heimgeschickt wurde
	if not war_daheim and not still and daheim.is_valid() and not (daheim.call(String(daten["id"])) as Array).is_empty():
		plan_jetzt()
		if eilt: warte = 0.0
	if (fort_nach.x >= 0 or eilt) and not still: zugewandt_bis = 0   # 492: wer fortgeht, geht gleich nach dem Gespraech (Game.leave); 1086 wer heimrennt
	var s := schaut_her(dt) and fort_nach.x < 0 and not eilt   # zaehlt den Stillstand des Helden auch waehrend des Gespraechs und danach; wer fortgeht (492), schaut nicht her
	if zugewandt_bis > 0:
		if still: zugewandt_bis = Time.get_ticks_msec() + int(ZUGEWANDT * 1000)   # waehrend des Gespraechs zaehlt die Zeit nicht
		if Time.get_ticks_msec() < zugewandt_bis and held:
			blick = atan2(held.global_position.x - global_position.x, held.global_position.z - global_position.z)
		else:
			zugewandt_bis = 0
			schaut = false
			blick = blick_vorher
			ruhe_bis = -1.0   # die Ruhebewegung beginnt neu
	else:
		if s:
			if not schaut:
				ruhe_aufstehen()   # 11.12.: wer hockt oder sitzt, steht auf (und wer wegspaeht, blickt wieder wie vorher)
				blick_vorher = blick
			schaut = true
			blick = atan2(held.global_position.x - global_position.x, held.global_position.z - global_position.z)
		elif schaut:
			schaut = false
			blick = blick_vorher
			ruhe_bis = -1.0
	# 560 (Chef 04.11., 16:22, Grimmzahn: „wenn sich die Monster … alles zum Held drehen … mit Bewegung drehen“): ein Monster der
	# Geschichte wendet sich dem nahen Helden zu, mit fester Rate und Tritten (_process), wie die Monster der Karte (streuner.gd)
	if monster and held and zugewandt_bis == 0 and held_abstand() <= MONSTER_SIEHT:
		blick = atan2(held.global_position.x - global_position.x, held.global_position.z - global_position.z)
	if monster:
		var vorher := rotation.y
		dreh_frei = dreh_frage.call(rotation.y, drehe(rotation.y, blick, Streuner.DREH * dt), dt) if dreh_frage.is_valid() else 1.0
		rotation.y = drehe(rotation.y, blick, Streuner.DREH * dreh_frei * dt)
		# steht ihm seine Leibwache im Weg, folgt er nur mit dem Kopf
		if "neck" in modell and modell.neck != null:
			var kopf := float(Begleiter.werte()["kopf_grad"])
			modell.neck.want = clampf(rad_to_deg(angle_difference(rotation.y, blick)), -kopf, kopf) if dreh_frei <= 0.0 else 0.0
		tritt_bis = Streuner.tritt_bis(tritt_bis, angle_difference(vorher, rotation.y), dt, Time.get_ticks_msec())     # 1040
	else:
		spaeh_wende(dt)
		var rate := DREH_ZU if zugewandt_bis > 0 or schaut else (spaeh_rate if spaeh_rate > 0.0 else DREH_STEH)
		if not steht_auf(): drehe_stehend(dt, rate)     # 416.8 (Tom): Wende mit Schritten; 11.12.: erst nach dem Aufstehen
	if still or not da: return
	if zugewandt_bis > 0 or schaut: return
	if Time.get_ticks_msec() < ruft_bis: return   # 399.1 (306): wer ruft, haelt still, bis das zweite Zeichen vorbei ist
	warte -= dt
	if warte > 0: return
	if fort_nach.x >= 0:
		if kachel == fort_nach:
			fort_nach = Vector2i(-1, -1)
			if fort_fertig.is_valid(): fort_fertig.call()
			return
		gehe_nach(fort_nach)
		return
	if tagesplan(): return
	if not daten.has("tier_runde") and nah_am_held(kachel):
		warte = 0.8
		return
	if taetig.has("runde"): taetig_runde()
	elif daten.has("tier_runde"): tier_runde_schritt()
	elif daten.has("runde"): runde()
	else: streife()

# 591: Abstand zum Helden in Kacheln (MapHen: hypot zum Helden)
func held_abstand() -> float:
	if held == null: return 99.0
	return Vector2(held.position.x - position.x, held.position.z - position.z).length() / Karte.TS

# 591 (MapHen.at FLEE): true, wenn das Tier jetzt eine Kachel weiter vom Helden weg rennt (ziel gesetzt)
func kann_fliehen() -> bool:
	return daten.has("tier") and String(daten["tier"]) in FLIEHEN and not still and da and not drinnen

func fliehe() -> bool:
	if not kann_fliehen():
		return false
	var a := held_abstand()
	if not flucht and a >= FLUCHT_NAH: return false
	if flucht and a > FLUCHT_SICHER:
		# MapHen WARY: steht wachsam, dann wie sonst
		flucht = false
		warte = WACHSAM
		pause = "Stehen"
		ruhe_bis = -1.0
		return false
	var n := flucht_kachel()
	# 814: aufgeschreckt ist es immer, auch eingeklemmt (MapHen: FLEE schon bei near < SHY, stuck zeigt „alert“); vorher blieb ein
	# Huhn in der Ecke am Heuhaufen (612: einen Stall gibt es nicht; Bäume, Wasser, das zweite Huhn, die Leine) ohne Laut, Federn und Haltung einfach stehen
	if not flucht:
		flucht = true
		if String(daten["tier"]) == "huhn" and DorfEffekte.jetzt: DorfEffekte.jetzt.federn(global_position)   # 814 Federn (R4)
	if n.x < 0:
		# eingeklemmt (MapHen stuck: „alert“): steht wachsam mit erhobenem Kopf, bis der Weg frei ist oder der Held geht
		warte = 0.3
		if pause != "Stehen":
			pause = "Stehen"
			ruhe_bis = -1.0
		return false
	if ziel.x < 0 and tempo_jetzt < flucht_tempo() * 0.6: tempo_jetzt = flucht_tempo() * 0.6   # aufgeschreckt: gleich mit Schwung
	ziel = n
	weg.clear()
	return true

# geradewegs weg vom Helden, sonst bis 110 Grad zur Seite (MapHen: 0, ±35, ±70, ±110), nicht weiter als die Leine von daheim
func flucht_kachel() -> Vector2i:
	var weg_v := Vector2(position.x - held.position.x, position.z - held.position.z)
	if weg_v.length() < 0.01: weg_v = Vector2(sin(rotation.y), cos(rotation.y))
	weg_v = weg_v.normalized()
	var best := Vector2i(-1, -1)
	var best_w := -2.0
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			var d := Vector2i(dx, dy)
			if d == Vector2i.ZERO: continue
			var n := kachel + d
			if absi(n.x - heim.x) + absi(n.y - heim.y) > FLUCHT_LEINE: continue
			if not frei_fuer_mich(n): continue
			if dx != 0 and dy != 0 and not (karte.begehbar(kachel + Vector2i(dx, 0)) and karte.begehbar(kachel + Vector2i(0, dy))): continue
			var w := Vector2(dx, dy).normalized().dot(weg_v)
			if w < cos(deg_to_rad(110.0)): continue
			if w > best_w:
				best_w = w
				best = n
	return best

# m/s im Rennen (Weg mal Tempo aus kauftier.py), ohne Rennen das Gehen doppelt
func flucht_tempo() -> float:
	return (renn_soll if renn > 0.0 else gang * 2.0) * FLUCHT_TEMPO

## W3: die Regeln des Unterstands für diese Figur am Ort (leer: stellt sich nicht unter)
func unterstand_regeln() -> Dictionary:
	if not daten.has("tier"): return {}
	return Wetter.unterstand(String(daten["tier"]), String(karte.daten.get("art", "")))

## W3, jedes Bild: wird der Regen stark genug, den Platz unter einen Baum verlegen; hört er auf, zurück. Gelaufen wird in streife()
func unterstand_pruefe(dt: float) -> void:
	unter_uhr -= dt
	if unter_uhr > 0.0: return
	var u := unterstand_regeln()
	if u.is_empty() or drinnen or not da: return
	unter_uhr = float(u["pruef_s"])
	var nass := Wetter.stand > float(u["bis_stand"]) if unter else Wetter.stand >= float(u["ab_stand"])
	if nass == unter: return
	var z: Array = u["zoegern_s"]
	if nass:
		var p := unterstand_platz(u)
		if p.x < 0: return
		unter_heim = heim
		unter_streifen = streifen_n
		heim = p
		streifen_n = 0
		unter = true
		unter_eile = true
		unter_zurueck = false
	else:
		heim = unter_heim
		streifen_n = unter_streifen
		unter = false
		unter_eile = false
		unter_zurueck = true
	warte = zufall.randf_range(float(z[0]), float(z[1]))

## W3: steht auf t ein anderer (auch im Nebel)? Ein nur vergebener, noch leerer Unterstand ist kein Hindernis
func unterstand_besetzt(t: Vector2i) -> bool:
	for l in get_parent().get_children():
		if l is Leute and l != self and l.da and not l.drinnen and l.kachel == t and l.ziel.x < 0: return true
	return false

## W3: Kacheln, die das Tier von a aus über Tierboden in höchstens weit Schritten erreicht, um jeden herum, der steht (um_andere):
## {Kachel: [Schritte, Kachel davor]}
func tier_feld(a: Vector2i, weit: int, um_andere := true) -> Dictionary:
	var feld := {a: [0, a]}
	var offen: Array[Vector2i] = [a]
	while not offen.is_empty():
		var t: Vector2i = offen.pop_front()
		if int(feld[t][0]) >= weit: continue
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = t + d
			if feld.has(n) or not Leute.tierboden(karte, n) or (um_andere and n != kachel and unterstand_besetzt(n)): continue
			feld[n] = [int(feld[t][0]) + 1, t]
			offen.append(n)
	return feld

## W3: so weit (Kacheln) ist t vom nächsten Unterstand: von den Bäumen, die daten/wetter.json für diesen Ort nennt (der Spieler
## sieht die Gruppe dort aus der Grundansicht), sonst von der nächsten Kachel der Art u.kachel; INF: keiner unter der Krone
func unterstand_weit(u: Dictionary, t: Vector2i) -> float:
	var krone := float(u["krone_kacheln"])
	var best := INF
	var liste: Array = u.get("baeume", {}).get(karte.id, [])
	if not liste.is_empty():
		for b in liste: best = minf(best, Vector2(t - Vector2i(int(b[0]), int(b[1]))).length())
	else:
		var art := String(u["kachel"])
		var r := int(ceilf(krone))
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var z := karte.zeichen(t + Vector2i(dx, dy))
				if karte.kacheln.has(z) and String(karte.kacheln[z]["name"]) == art: best = minf(best, Vector2(dx, dy).length())
	return best if best <= krone else INF

## W3: der Platz am Unterstand: erreichbare freie Tierkachel unter der Krone, so nah am Stamm wie möglich (so stehen die Hühner
## dicht beieinander), bei Gleichstand die nächste; nicht der Platz eines anderen. (-1, -1), wenn es in Reichweite keinen gibt
func unterstand_platz(u: Dictionary) -> Vector2i:
	# ohne Umweg um die anderen: unter der Krone ist es eng, wer vorn steht, rückt auf (unterstand_schritt tauscht die Plätze)
	var feld := tier_feld(kachel, int(u["weit_kacheln"]), false)
	var best := Vector2i(-1, -1)
	var best_w := INF
	for t in feld:
		var w := unterstand_weit(u, t)
		if w == INF or w > best_w or (w == best_w and int(feld[t][0]) >= int(feld[best][0])): continue
		var vergeben := false
		for l in get_parent().get_children():
			# auch wer im Nebel nicht zu sehen ist: sonst stünden drei Hühner auf einer Kachel, wenn der Held hinkommt
			if l is Leute and l != self and l.da and not l.drinnen and (l.heim == t or (l.kachel == t and l.unterstand_regeln().is_empty())): vergeben = true
		if vergeben: continue
		best = t
		best_w = w
	return best

## W3: ein Schritt über Tierboden auf dem kürzesten Weg nach heim; true, solange das Tier noch unterwegs ist
func unterstand_schritt() -> bool:
	if not unter and not unter_zurueck: return false
	if kachel == heim:   # nach dem Regen bis auf seinen Platz, nicht nur in seinen Streifen: die Rückkehr soll man sehen
		unter_eile = false
		unter_zurueck = false
		return false
	var u := unterstand_regeln()
	if u.is_empty(): return false
	var feld := tier_feld(heim, int(u["weg_kacheln"]))
	if not feld.has(kachel):
		# kein Weg um die anderen herum (ein Huhn steht im Gang zwischen Heu und Bäumen): mit dem, das auf dem Weg an seinem
		# Unterstand steht, den Platz tauschen (es rückt auf, dieses nimmt seinen); sonst ein neuer Platz, der zu erreichen ist
		warte = float(u["pruef_s"])
		if not unter:
			# auf dem Rückweg versperrt: es wartet, bis die vor ihm den Gang frei machen; kehrt sonst keiner mehr zurück, ist es in
			# seinem Streifen daheim
			var andere := false
			for l in get_parent().get_children():
				if l is Leute and l != self and l.unter_zurueck: andere = true
			if not andere and absi(kachel.x - heim.x) + absi(kachel.y - heim.y) <= streifen_n: unter_zurueck = false
			return true
		var offen := tier_feld(heim, int(u["weg_kacheln"]), false)
		var t := kachel
		while offen.has(t) and t != heim:
			t = offen[t][1]
			for l in get_parent().get_children():
				if l is Leute and l != self and l.unter and l.heim == t and l.kachel == t and l.ziel.x < 0 and t != heim:
					l.heim = heim
					l.unter_eile = true
					l.warte = 0.0
					heim = t
					return true
		var p := unterstand_platz(u)
		if p.x >= 0: heim = p
		return true
	# frei_fuer_mich lässt durch, wer im Nebel nicht zu sehen ist; hier zählt jeder, der Held kann jederzeit hinsehen
	var n: Vector2i = feld[kachel][1]
	var besetzt := false
	for l in get_parent().get_children():
		if l is Leute and l != self and l.da and not l.drinnen and (l.kachel == n or l.ziel == n): besetzt = true
	if not besetzt and frei_fuer_mich(n): ziel = n
	elif unter_zurueck and n == heim and absi(kachel.x - heim.x) + absi(kachel.y - heim.y) <= streifen_n: unter_zurueck = false   # sein Platz ist besetzt
	else: warte = float(u["pruef_s"])   # jemand geht eben dort: gleich wieder schauen
	return true

func streife() -> void:
	if unterstand_schritt(): return   # W3
	if unter:
		# W3: am Unterstand steht es still und pickt nicht, bis der Regen endet (eine Sitzhaltung hat das Huhn nicht)
		warte = float(unterstand_regeln()["pruef_s"])
		if pause != "Stehen":
			pause = "Stehen"
			ruhe_bis = -1.0
		return
	warte = zufall.randf_range(1.5, 4.0)
	if daten.has("tier"):
		var tp: Array = TIERPAUSE.get(String(daten["tier"]), [1.5, 4.0, 0.5])
		warte = zufall.randf_range(tp[0], tp[1])
		pause = "Fressen" if anim and anim.has_animation("Fressen") and zufall.randf() < tp[2] else "Stehen"
		ruhe_bis = -1.0
	# 1212 (Lauf 450, ziege_4162: die Ziege trat von selbst auf die Kachel vor dem Helden und wurde danach doch geschoben; 416.2
	# „Ziege wird geschoben, kein Platztausch“): steht der Held hoechstens zwei Kacheln weit, tritt niemand von selbst los; kommt er
	# heran, tauscht sie mit ihm den Platz (weiche)
	var h0 := held_kachel()
	if absi(h0.x - kachel.x) + absi(h0.y - kachel.y) <= 2: return
	# 591: nach der Flucht weiter weg als sonst: Schritt fuer Schritt heim (MapHen IDLE: „far from home it goes back first“)
	if absi(kachel.x - heim.x) + absi(kachel.y - heim.y) > streifen_n:
		var h := Vector2i(signi(heim.x - kachel.x), signi(heim.y - kachel.y))
		for d in [h, Vector2i(h.x, 0), Vector2i(0, h.y)]:
			if d == Vector2i.ZERO or not frei_fuer_mich(kachel + d): continue
			if d.x != 0 and d.y != 0 and not (karte.begehbar(kachel + Vector2i(d.x, 0)) and karte.begehbar(kachel + Vector2i(0, d.y))): continue
			ziel = kachel + d
			return
		return
	var d := Vector2i(zufall.randi_range(-1, 1), zufall.randi_range(-1, 1))
	if d == Vector2i.ZERO: return
	var n := kachel + d
	if absi(n.x - heim.x) + absi(n.y - heim.y) > streifen_n: return
	if not frei_fuer_mich(n): return
	if d.x != 0 and d.y != 0 and not (karte.begehbar(kachel + Vector2i(d.x, 0)) and karte.begehbar(kachel + Vector2i(0, d.y))): return
	ziel = n

# 4.3 Leute am Markt (Chef 07.12., LISTE-IDEEN „Dorfbewohner mit Taetigkeit“): am Ort des Tages mit sechstem Feld (karten.json
# „taetigkeiten“) steht die Person still mit festem Blick und spielt die Grundbewegung (Schleifen von, bis), dazwischen je einen
# Einschub; Figur ohne die Grundbewegung: wie bisher
var taetig := {}
var taetig_name := ""
var taetig_blick := 0.0
var reifen: Reifen                       # 4.3: Pims Reifen und Stock (Taetigkeit mit „ding“)
func setze_taetig(n: String) -> void:
	if n == taetig_name: return
	taetig_name = n
	taetig = (Karte.taetigkeiten.get(n, {}) as Dictionary).duplicate() if n != "" else {}
	taetig.merge(platz_heute(n), true)   # Blick, Grund und Einschuebe des Platzes von heute
	ruhe_bis = -1.0
	pause = "Stehen"
	if reifen:
		reifen.queue_free()
		reifen = null
	if taetig.is_empty() or anim == null or not anim.has_animation(String(taetig.get("grund", ""))):
		taetig = {}
		return
	pause = String(taetig["grund"])
	if taetig.has("ding"): reifen = Reifen.baue(self, taetig["ding"])
	if taetig.has("runde"): return   # unterwegs: kein fester Blick
	taetig_blick = {"UP": PI, "DOWN": 0.0, "LEFT": -PI / 2, "RIGHT": PI / 2}.get(String(taetig.get("blick", "DOWN")), 0.0)
	blick = taetig_blick
	blick_vorher = taetig_blick

# 4.3 (Chef 07.12., 21:0x: „Einheit von Bild und Ton … ja, mach das so mit dem Sound“): je Bewegung ihr Laut an der Person
func taetig_klang(bew: String) -> void:
	var k := get_node_or_null("/root/Klang")
	if k == null: return
	for l in taetig.get("klang", {}).get(bew, []):
		k.laut_bei(String(l[0]), float(l[1]), global_position, float(l[2]), float(l[3]))

# 4.3 (Pim mit dem Reifen): Runde ueber die Punkte der Taetigkeit („runde“), unterwegs in „gang“; am Punkt kippt der Reifen mit
# „faellt“ um (Bewegung aufheben, danach die Grundbewegung), sonst faengt er ihn und steht eine Weile (Grundbewegung, schleifen)
var taetig_punkt := 0
var taetig_los := true                  # der naechste Schritt beginnt einen neuen Lauf (Klang des Laufs)
func taetig_runde() -> void:
	var r: Array = taetig["runde"]
	var p := Vector2i(int(r[taetig_punkt][0]), int(r[taetig_punkt][1]))
	if kachel != p:
		gehe_nach(p)
		if taetig_los and ziel.x >= 0:
			taetig_los = false
			taetig_klang(String(taetig.get("gang", "")))
		return
	taetig_punkt = (taetig_punkt + 1) % r.size()
	taetig_los = true
	weg.clear()
	var auf := String(taetig.get("ding", {}).get("aufheben", ""))
	warte = taetig_grund_dauer()
	if auf != "" and anim.has_animation(auf) and zufall.randf() < float(taetig.get("faellt", 0.0)):
		pause = auf
		ruhe_bis = anim.get_animation(auf).length
		warte += ruhe_bis
		taetig_klang(auf)
	else:
		pause = String(taetig["grund"])
		ruhe_bis = warte

func taetig_grund_dauer() -> float:
	var sch: Array = taetig.get("schleifen", [2, 4])
	return anim.get_animation(String(taetig["grund"])).length * zufall.randi_range(int(sch[0]), int(sch[1]))

# 390 (Game.updateWalkers 5l): weit vom Ort des Tages: dorthin, dort erst eine Weile stehen (330); an der Tuer fuer die Nacht
# hinein. true: die Person ist unterwegs oder drinnen, das Streifen faellt aus
func tagesplan() -> bool:
	var st := plan_jetzt()
	if st.is_empty(): return false
	var ort := Vector2i(int(st[1]), int(st[2]))
	heim = ort
	streifen_n = int(st[3])
	# 607 (Chef 07.11.: Pim „läuft um 0300 Uhr immer noch rum“, nachgestellt in nacht_607): wer klopft, steht auf genau der Kachel, auf
	# der die Person fuer die Nacht hineingeht; ist sie besetzt, geht sie von der Nachbarkachel aus hinein, statt davor zu warten
	var vor_tuer := absi(kachel.x - ort.x) + absi(kachel.y - ort.y) == 1 and not frei_fuer_mich(ort)
	drinnen = bool(st[4]) and (kachel == ort or vor_tuer)
	visible = da and not drinnen
	if drinnen:
		warte = 5.0
		return true
	if absi(kachel.x - ort.x) + absi(kachel.y - ort.y) <= streifen_n:
		eilt = false   # 1086: daheim angekommen
		setze_taetig(String(st[5]) if st.size() > 5 and (kachel == ort or Karte.taetigkeiten.get(String(st[5]), {}).has("runde")) else "")
		return false
	setze_taetig("")
	gehe_nach(ort)
	if absi(ziel.x - ort.x) + absi(ziel.y - ort.y) <= streifen_n and ziel.x >= 0: warte = zufall.randf_range(5.0, 10.0)
	return true

# ein Schritt auf dem Weg nach p (Wegsuche der Karte); wartet, wenn jemand im Weg steht
func gehe_nach(p: Vector2i) -> void:
	if weg.is_empty() or weg[weg.size() - 1] != p:
		weg = karte.weg(kachel, p)
		if not weg.is_empty(): weg.pop_front()
	if weg.is_empty():
		warte = 1.0
		return
	# 1674 (Chef 18.11., t299: Bewohner hing 2 Minuten an der Bank am Brunnen; in bank_1674 nachgestellt): steht der Held auf dem Weg,
	# zuerst ein ganzer Weg ohne seine Kachel. Vorher ging sie nur eine Kachel zur Seite (umweg), plante von dort wieder durch ihn und
	# trat hin und her; in der Enge zwischen Bank und Brunnen kam sie nie vorbei. Ebenso, wenn dort eine andere Person steht (nicht nur
	# durchgeht) und sie schon 1,5 s wartet: zwei, die je auf die Kachel des anderen wollten, warteten sonst für immer
	var h := held_kachel()
	var schraeg_am_held: bool = weg[0].x != kachel.x and weg[0].y != kachel.y and (Vector2i(weg[0].x, kachel.y) == h or Vector2i(kachel.x, weg[0].y) == h)
	if weg[0] == h or schraeg_am_held or (blockiert >= 1.5 and steht_dort(weg[0])):   # schräg an ihm vorbei streifte sie seine Kachel
		var ohne := karte.weg_ohne(kachel, p, h if weg[0] == h or schraeg_am_held else weg[0])
		if ohne.size() > 1:
			ohne.pop_front()
			weg = ohne
	if not frei_fuer_mich(weg[0]):
		blockiert += 0.5
		# 1086 (pim_rennt_1086): steht der Held auf dem Weg, aussen herum; vorher wartete die Person, bis er ging (Pim blieb neben ihm)
		var um := umweg(p) if weg[0] == held_kachel() else Vector2i(-1, -1)
		if um.x >= 0:
			weg.clear()
			ziel = um
			return
		warte = 0.5
		return
	blockiert = 0.0
	ziel = weg.pop_front()

# 1674: steht auf t eine andere Person (nicht nur im Schritt dorthin)? Wie frei_fuer_mich: da und nicht im Haus, auch im Nebel
func steht_dort(t: Vector2i) -> bool:
	for l in get_parent().get_children():
		if l is Leute and l != self and l.da and not l.drinnen and l.kachel == t and l.ziel.x < 0: return true
	return false

# 1086: freie Nachbarkachel, von der der Weg nach p am kuerzesten ist (nicht die des Helden); (-1, -1) ohne
func umweg(p: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_n := 1 << 30
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var n: Vector2i = kachel + d
		if not frei_fuer_mich(n): continue
		var w := karte.weg(n, p)
		if (not w.is_empty() or n == p) and w.size() < best_n:
			best_n = w.size()
			best = n
	return best

func runde() -> void:
	var r: Array = daten["runde"]
	var p := Vector2i(int(r[bein][0]), int(r[bein][1]))
	if kachel == p:
		# angekommen: umschauen, dann zum naechsten Punkt; jedes zweite Mal laenger (55.1b), zur Strasse oder ins Dorf
		bein = (bein + 1) % r.size()
		var lang := zufall.randf() < 0.5
		blick = [0.0, -PI / 2, PI / 2][zufall.randi_range(0, 2)] if lang else [PI, 0.0, -PI / 2, PI / 2][zufall.randi_range(0, 3)]
		warte = zufall.randf_range(10.0, 16.0) if lang else zufall.randf_range(2.5, 5.0)
		weg.clear()
		return
	gehe_nach(p)

func _tier_verhalten() -> Dictionary:
	return daten.get("tier_verhalten", {})

func _tier_zahl(key: String) -> float:
	var v := _tier_verhalten()
	if not v.has(key):
		push_error("leute.gd: tier_verhalten.%s fehlt" % key)
		return 0.0
	return float(v[key])

func _tier_bereich(key: String) -> float:
	var b: Variant = _tier_verhalten().get(key)
	if not (b is Array and b.size() >= 2):
		push_error("leute.gd: tier_verhalten.%s fehlt" % key)
		return 0.0
	return zufall.randf_range(float(b[0]), float(b[1]))

func _tier_clip_dauer(clip: String) -> float:
	if anim and anim.has_animation(clip):
		return anim.get_animation(clip).length
	var dauern: Dictionary = _tier_verhalten().get("dauern", {})
	if not dauern.has(clip):
		push_error("leute.gd: tier_verhalten.dauern.%s fehlt" % clip)
		return 0.0
	return float(dauern[clip])

## Ort, zu dem der Hund gerade will: sein Platz der Runde oder der Held
func _tier_ort() -> Vector2i:
	if besuch: return besuch_kachel
	var p: Array = daten["tier_runde"][tier_platz]
	return Vector2i(int(p[0]), int(p[1]))

func _tier_blick(idx: int) -> float:
	if besuch: return besuch_blick
	var bl: Variant = _tier_verhalten().get("schlaf_blick", [])
	if bl is Array and idx >= 0 and idx < bl.size():
		return float(bl[idx])
	return blick

func _tier_spiele(clip: String, dauer: float) -> void:
	pause = clip
	warte = dauer
	if anim and anim.has_animation(clip):
		anim.speed_scale = 1.0   # nach dem Laufen wieder im eigenen Tempo (sonst atmete, saß und schlief er zu schnell)
		if anim.current_animation == clip:
			anim.seek(0.0, true)
		else:
			anim.play(clip, 0.2)

## je Bild: läuft der Held gegen ihn, geht er weg, oder steht er ruhig da?
func tier_sinne(dt: float) -> void:
	if held == null or not da: return
	sinn.merke(held, dt)
	if still: return
	if not scheu and sinn.rempelt(position):
		tier_schreck()
	elif besuch and not tier_ankunft and pause == "Gehen" and sinn.ruhig <= 0.0:   # er geht, bevor der Hund da ist
		_tier_halt(_tier_zahl("warte_blockiert_s"))
	elif pause == "Schlafen" and not besuch and sinn.will_hin(position):
		warte = 0.0

func _tier_halt(dauer: float) -> void:
	scheu = false
	besuch = false
	tier_ankunft = false
	ziel = Vector2i(-1, -1)
	weg.clear()
	bogen.clear()
	tempo_jetzt = 0.0
	blick = rotation.y
	_tier_spiele("Stehen", dauer)

## der Held läuft gegen ihn: winseln (höchstens alle laut_pause_s) und aus seiner Bahn laufen, auch aus dem Schlaf; so lange hält er
## den Helden nicht auf. false: kein Ausweg
func tier_schreck() -> bool:
	sinn.hat_genug()
	durch_bis = Time.get_ticks_msec() + int(_tier_zahl("schreck_durch_s") * 1000)
	var klang := get_node_or_null("/root/Klang")
	if sinn.klagt() and klang: klang.tier_klagt(self, "winseln")
	var flucht_w := sinn.flucht_weg(karte, kachel, position, frei_fuer_mich)
	if flucht_w.is_empty(): return false
	besuch = false
	scheu = true
	tier_ankunft = false
	pause = "Gehen"
	weg = flucht_w
	ziel = weg.pop_front()
	bogen.clear()
	return true

## der Held steht ruhig in der Nähe: zu ihm. false: er will nicht oder kommt nicht hin
func _tier_zum_helden() -> bool:
	if sinn == null or scheu or besuch or not sinn.will_hin(position): return false
	sinn.hat_genug()   # danach erst nach einer Weile wieder
	var n := sinn.platz_beim_helden(karte, kachel, frei_fuer_mich, _tier_weg)
	if n.x < 0: return false
	besuch = true
	besuch_kachel = n
	besuch_punkt = sinn.nah_punkt(karte.kachel_pos(n))
	besuch_blick = sinn.blick_zum_helden(besuch_punkt)
	tier_ankunft = false
	weg.clear()
	return true

func _tier_weg(nach: Vector2i) -> Array[Vector2i]:
	var w := karte.weg_ohne(kachel, nach, held_kachel())
	if not w.is_empty(): w.pop_front()
	return w

func _tier_runde_start() -> void:
	if held:
		var fehlt := Tiersinn.fehlt(_tier_verhalten().get("sinne"))
		if fehlt.is_empty(): sinn = Tiersinn.new(_tier_verhalten()["sinne"], zufall)
		else: push_error("leute.gd: tier_verhalten unvollständig (%s)" % ", ".join(fehlt))
	tier_platz = 0
	tier_ankunft = false
	blick = _tier_blick(0)
	_tier_spiele("Schlafen", _tier_bereich("schlaf_s"))
	if anim and anim.has_animation("Schlafen"):
		anim.seek(zufall.randf() * anim.current_animation_length, true)

func tier_runde_schritt() -> void:
	var r: Array = daten.get("tier_runde", [])
	if r.is_empty():
		streife()
		return
	var wedel_nah: bool = held != null and held_abstand() <= _tier_zahl("wedel_abstand")
	if pause in ["Strecken", "Wedeln", "Stehen", "Gehen"] and _tier_zum_helden():
		if kachel == besuch_kachel: ziel = kachel   # nur noch das Stück bis zu ihm
		else: gehe_nach(besuch_kachel)
		if ziel.x >= 0: pause = "Gehen"
		else: _tier_halt(_tier_zahl("warte_blockiert_s"))
		return
	var p := _tier_ort()
	match pause:
		"Schlafen":
			besuch = false
			_tier_spiele("Aufstehen", _tier_clip_dauer("Aufstehen"))
		"Aufstehen":
			_tier_spiele("Strecken", _tier_clip_dauer("Strecken"))
		"Strecken":
			if wedel_nah:
				_tier_spiele("Wedeln", _tier_bereich("wedel_s"))
			else:
				_tier_spiele("Stehen", _tier_bereich("steh_s"))
		"Wedeln", "Stehen":
			if tier_ankunft and kachel == p:
				tier_ankunft = false
				blick = _tier_blick(tier_platz)
				_tier_spiele("Hinsetzen", _tier_clip_dauer("Hinsetzen"))
			elif kachel != p:
				gehe_nach(p)
				if ziel.x >= 0:
					pause = "Gehen"
				else:
					_tier_spiele("Stehen", _tier_zahl("warte_blockiert_s"))
			else:
				tier_platz = (tier_platz + 1) % r.size()
				var naechst := Vector2i(int(r[tier_platz][0]), int(r[tier_platz][1]))
				gehe_nach(naechst)
				if ziel.x >= 0:
					pause = "Gehen"
				else:
					_tier_spiele("Stehen", _tier_zahl("warte_blockiert_s"))
		"Gehen":
			if kachel == p:
				tier_ankunft = true
				weg.clear()
				blick = _tier_blick(tier_platz)
				if wedel_nah or besuch:
					_tier_spiele("Wedeln", _tier_bereich("wedel_s"))
				else:
					_tier_spiele("Stehen", _tier_bereich("steh_s"))
			else:
				gehe_nach(p)
				if ziel.x < 0:
					_tier_spiele("Stehen", _tier_zahl("warte_blockiert_s"))
		"Hinsetzen":
			_tier_spiele("Sitzen", sinn.bereich("besuch_sitz_s") if besuch else _tier_bereich("sitz_s"))
		"Sitzen":
			_tier_spiele("Hinlegen", _tier_clip_dauer("Hinlegen"))
		"Hinlegen":
			tier_ankunft = false
			_tier_spiele("Schlafen", _tier_bereich("schlaf_s"))
		_:
			_tier_runde_start()

# Dorfhund: geht im Bogen von Kante zu Kante und nur, wohin er schaut, ohne Halt an der Kachel (Chef 28.12. zu den Wegen der Katze:
# „die gleiche Frage stellt sich natürlich dann beim Hund“). Vorher von Mitte zu Mitte mit Knick und einem Bild Stand je Kachel
func tier_laufe(dt: float) -> void:
	if ziel != kachel and ziel == held_kachel() and Time.get_ticks_msec() >= durch_bis:   # wie laufe (1325)
		_tier_halt(_tier_zahl("warte_blockiert_s"))
		return
	var hier := Vector3(position.x, 0.0, position.z)
	if bogen.is_empty():
		bogen_t = 0.0
		if ziel == kachel: _tier_bogen_ende(hier)
		else:
			bogen = Bogenweg.los(hier, karte.kachel_pos(kachel), karte.kachel_pos(ziel))
			if hier.is_equal_approx(bogen[2]): _tier_bogen_weiter()   # steht schon auf der Kante
	var ab := Bogenweg.richtung(bogen, bogen_t)
	if ab.is_zero_approx():
		_tier_angekommen()
		return
	var soll := atan2(ab.x, ab.z)
	rotation.y = drehe(rotation.y, soll, (sinn.zahl("flucht_dreh_rad_je_s") if scheu else _tier_zahl("dreh_rad_je_s")) * dt)
	var voll := (sinn.zahl("flucht_m_je_s") if scheu else laufe_soll()) / karte.schritt(kachel)
	if anim and anim.current_animation != "Gehen":
		anim.play("Gehen", 0.15 if scheu else Held.ueberblendung(anim.current_animation, true))
		anim.seek(zufall.randf() * anim.current_animation_length)
	if absf(angle_difference(rotation.y, soll)) > deg_to_rad(_tier_zahl("laufrichtung_max_grad")):   # erst drehen, dann gehen
		tempo_jetzt = 0.0
		if anim: anim.speed_scale = voll / gang
		return
	var tempo := voll
	if weg.is_empty() and not scheu:   # vor dem Halt langsamer (416.4)
		tempo = Held.bremse(voll, (1.0 - bogen_t) * ab.length() + (Karte.TS / 2.0 if ziel != kachel else 0.0), voll)
	tempo_jetzt = voll if scheu else Held.tempo_schritt(tempo_jetzt, tempo, voll, dt)
	if anim: anim.speed_scale = tempo_jetzt / gang
	bogen_t = minf(bogen_t + tempo_jetzt * dt / ab.length(), 1.0)
	var p := Bogenweg.punkt(bogen, bogen_t)
	position = Vector3(p.x, position.y, p.z)
	if bogen_t >= 1.0: _tier_bogen_weiter()

func _tier_bogen_ende(ein: Vector3) -> void:
	var mitte := karte.kachel_pos(kachel)
	bogen = Bogenweg.ende(ein, mitte, besuch_punkt if besuch else mitte)

# am Ende eines Bogens: durch die nächste Kachel weiter, in der letzten bis zum Platz, dort anhalten
func _tier_bogen_weiter() -> void:
	if ziel == kachel:
		_tier_angekommen()
		return
	var ein := bogen[2]
	kachel = ziel
	bogen_t = 0.0
	if scheu:
		ziel = weg.pop_front() if not weg.is_empty() and frei_fuer_mich(weg[0]) else kachel
	else:
		_tier_zum_helden()
		ziel = Vector2i(-1, -1)
		if kachel != _tier_ort(): gehe_nach(_tier_ort())
		if ziel.x < 0:   # am Platz, oder jemand steht im Weg: bis zur Mitte, dort neu schauen
			ziel = kachel
	if ziel == kachel: _tier_bogen_ende(ein)
	else: bogen = Bogenweg.weiter(ein, karte.kachel_pos(kachel), karte.kachel_pos(ziel))

func _tier_angekommen() -> void:
	if scheu:   # nach dem Schreck: kurz stehen, dann zu einem Platz, an dem der Held nicht steht
		_tier_halt(sinn.bereich("schreck_steh_s"))
		for _i in (daten["tier_runde"] as Array).size():
			if not nah_am_held(_tier_ort()): break
			tier_platz = (tier_platz + 1) % (daten["tier_runde"] as Array).size()
		return
	ziel = Vector2i(-1, -1)
	bogen.clear()
	blick = rotation.y
	warte = 0.0

func laufe(dt: float) -> void:
	if sinn:
		tier_laufe(dt)
		return
	wende = ""
	# 1325 (Lauf 499, 500; in ziege_4162 nachgestellt): steht der Held auf der Kachel, zu der jemand eben unterwegs ist (der Schritt
	# galt, bevor er dort stand), bleibt der stehen und plant neu, statt in ihn hineinzulaufen; nur wer mit ihm den Platz tauscht
	# (weiche, durch_bis), geht hindurch. Vorher sperrte so jemand den Tausch, die Ziege trat voran statt zu tauschen
	if ziel != kachel and ziel == held_kachel() and Time.get_ticks_msec() >= durch_bis:
		ziel = Vector2i(-1, -1)
		weg.clear()
		return
	var zp := platz(ziel)
	var to := zp - position
	to.y = 0
	var tempo := laufe_soll() / karte.schritt(ziel)
	var soll := atan2(to.x, to.z)
	rotation.y = drehe(rotation.y, soll, DREH * (2.0 if flucht else 1.0) * dt)   # 591: rennend schnell herum (MapHen.TURN_RUN)
	var ab := absf(angle_difference(rotation.y, soll))
	tempo *= lerpf(BOGEN_TEMPO, 1.0, (cos(ab) + 1.0) * 0.5)
	# 1086 (pim_rennt_1086: Pim rannte nach dem Ausweichen um die Nachbarkachel im Kreis): liegt das Ziel quer und nah, nur so schnell,
	# dass der Bogen (Tempo / DREH) hineinpasst; sonst umkreist die Person es, ohne anzukommen
	if ab > BOGEN: tempo = minf(tempo, DREH * to.length() * 0.5)
	# 416.4: anlaufen und vor dem letzten Schritt langsamer werden wie der Held (Held.tempo_schritt, Held.bremse)
	if weg.is_empty() and not flucht: tempo = Held.bremse(tempo, to.length(), laufe_soll())   # letzte Kachel des Wegs (Runde, Tagesplan) oder Streifen
	tempo_jetzt = Held.tempo_schritt(tempo_jetzt, tempo, laufe_soll(), dt)
	tempo = tempo_jetzt
	var s := tempo * dt
	if ab < BOGEN and to.length() <= s:
		position = Vector3(zp.x, position.y, zp.z)
		kachel = ziel
		ziel = Vector2i(-1, -1)
		blick = rotation.y
		# 1086 (film_pim_1086: Pim stand 6 s vor der Huette noch als „rennt heim“, die Mutter dankte so lange nicht): angekommen ist
		# er, sobald er in seinem Streifen steht, nicht erst nach der Pause dort
		if eilt and absi(kachel.x - heim.x) + absi(kachel.y - heim.y) <= streifen_n: eilt = false
		# auf der Runde ohne Halt zur naechsten Kachel
		if daten.has("runde") or daten.has("tier_runde") or taetig.has("runde"): warte = 0.0
		return
	var vor := to.normalized() if ab < BOGEN else Vector3(sin(rotation.y), 0.0, cos(rotation.y))
	var neu := position + vor * s
	# der Bogen fuehrt nie auf eine gesperrte Kachel; 1674 (bank_1674): auch nicht auf die des Helden (sie stand danach in ihm, das Ziel
	# schraeg hinter der Brunnenecke, und kam nicht mehr fort)
	var nk := karte.pos_kachel(neu)
	if karte.begehbar(nk) and (nk == kachel or nk == ziel or nk != held_kachel()): position = neu
	kachel = karte.pos_kachel(position)
	if anim:
		# 591: auf der Flucht das Rennen (Huhn, Kaninchen aus kauftier.py), sonst Gehen (mit getragenem Ding geh_anim, 417)
		var gangart := "Rennen" if (flucht or unter_eile) and renn > 0.0 and anim.has_animation("Rennen") else geh_anim
		var rennt := eilt and eil_m > 0.0 and anim.has_animation("Rennen")   # 1086
		if rennt: gangart = "Rennen"
		var t_gang := String(taetig.get("gang", ""))   # 4.3: Pim laeuft mit dem Reifen
		if t_gang != "" and anim.has_animation(t_gang) and eil_m > 0.0:
			gangart = t_gang
			rennt = true
		if anim.current_animation != gangart:   # CC0-Geruest Runde 2 (Fremdpruefung: Gleichschritt): jede mit eigenem Schritt
			# 416.4: aus dem Stand weich (Held.ueberblendung, 0,5 s statt 0,18 s); der Schritt beginnt an zufaelliger Stelle, nur
			# beim Anlaufen (die Pause steht noch voll im Bild, der Sprung im Gang faellt nicht auf)
			anim.play(gangart, 0.15 if flucht else Held.ueberblendung(anim.current_animation, true))
			anim.seek(zufall.randf() * anim.current_animation_length)
		anim.speed_scale = tempo / (eil_m if rennt else (renn if gangart == "Rennen" else gang))

# 416.8: im Stehen zu blick drehen; ab WENDE_AB mit Schritten (Drehen_L/R), der Knoten folgt der Kurve der Bewegung; Ziel erreicht
# oder Bewegung zu Ende: zurueck ins Stehen, ist noch viel uebrig, gleich die naechste Wende (ab 135 Grad eine halbe Drehung, 1406)
func drehe_stehend(dt: float, rate: float) -> void:
	kopf_blick(blick)     # 2199-Ü10: der Kopf voraus, in der Wende und beim Rest unter WENDE_AB
	var db := absf(angle_difference(blick_letzt, blick))     # 1040.1: wandert das Ziel? (Spruenge zaehlen nicht)
	blick_letzt = blick
	folgt = FOLGE_NACH if db > FOLGE_RATE * dt and db < FOLGE_SPRUNG * dt else maxf(0.0, folgt - dt)
	if folgt > 0.0: nachholen = true
	var ab := WENDE_FOLGE if folgt > 0.0 else (WENDE_FEIN if nachholen else WENDE_AB)
	if wende != "":
		var k: PackedFloat32Array = wende_kurve[wende]
		var spielt := anim != null and anim.current_animation == wende
		# 1355 (Lauf 509): die Bewegung laeuft erst nach diesem Knoten weiter (Kind im Baum); ohne Vorgriff stand der Knoten je Bild
		# um dt dahinter (bei 60 Bildern/s 2 Grad, bei 20 Bildern/s 6 Grad) und der Standfuss rutschte
		var t := minf(anim.current_animation_position + dt * anim.speed_scale, anim.current_animation_length) if spielt else INF
		var soll := wende_start + kurve(k, t)
		var vorbei := signf(angle_difference(soll, blick)) != signf(k[k.size() - 1])   # Ziel erreicht oder ueberholt
		if not vorbei: rotation.y = soll   # ueberholt: stehen lassen, den Rest dreht drehe (der Held kann auch die Seite gewechselt haben)
		if spielt and not vorbei and t < anim.current_animation_length - 0.02: return
		wende = ""
		if absf(angle_difference(rotation.y, blick)) <= ab:
			anim.play(stand_anim(pause), 0.3, ruhe_tempo(pause))   # Pruefer 11.12.: „Spaehen“ ist keine Kaufbewegung
			anim.speed_scale = 1.0
			return
	var rest := angle_difference(rotation.y, blick)
	var n := wende_von(rest)
	if absf(rest) > ab and n != "":
		var k: PackedFloat32Array = wende_kurve[n]
		var gleich: bool = anim.current_animation == n   # zweite Wende derselben Seite: play liefe nur weiter
		wende = n
		wende_start = rotation.y
		anim.play(n, WENDE_BLEND)
		if gleich: anim.seek(0.0, true)
		# 1040.1: dem wandernden Ziel im eigenen Tempo der Bewegung (der Schritt soll als Schritt lesbar sein), sonst nach rate
		var tempo := 1.0 if nachholen else rate * anim.get_animation(n).length / absf(k[k.size() - 1])
		anim.speed_scale = clampf(tempo, spaeh_tempo_min if spaeh_rate > 0.0 else 0.7, 2.0)   # 11.12.: Spaehen gemaechlicher
		nachholen = folgt > 0.0
		return
	if folgt > 0.0 and n != "": return     # 1040.1: haelt still, bis das Ziel WENDE_FOLGE voraus ist
	nachholen = false
	# 2199-Ü10: mit Drehbewegung bleibt der Rest unter ab stehen, der Kopf blickt (kopf_blick); ohne (Figur ohne Kaufkoerper) wie bisher
	if wende_kurve.is_empty(): rotation.y = drehe(rotation.y, blick, rate * dt)

# 416.8: Wende zur Seite von rest (Drehen_L/R), "" ohne passende Bewegung oder wenn sie nicht zu sehen ist;
# 1406: ab WENDE_180 die halbe Drehung (Drehen180_L/R), darunter nie (sie dreht ueber das Ziel hinaus)
func wende_von(rest: float) -> String:
	if anim == null or drinnen or not visible or rest == 0.0: return ""
	var halb := absf(rest) >= WENDE_180
	var aus := ""
	for n in wende_kurve:
		var k: PackedFloat32Array = wende_kurve[n]
		if signf(k[k.size() - 1]) != signf(rest) or not anim.has_animation(n): continue
		var ist_halb := String(n).begins_with("Drehen180")
		if ist_halb and not halb: continue
		if ist_halb or aus == "": aus = n
	return aus

# Drehung der Kurve k (je Bild, 30 Bilder/s) nach t Sekunden, zwischen den Bildern linear; nach dem Ende der letzte Wert
static func kurve(k: PackedFloat32Array, t: float) -> float:
	var f := t * 30.0
	if f >= k.size() - 1: return k[k.size() - 1]
	var i := int(f)
	return lerpf(k[i], k[i + 1], f - i)

# 416.8 (Chef 08.11., 15:43, t269.11: „beim Annähern richtet sich keiner zum Helden aus“; DESIGN-STIL „Lebendige Welt“: bis 3 Felder
# anschauen, nach etwa 10 s Stillstand das Interesse verlieren, 5la.3). Wie alt (MapFolk.kt 853–871 WATCH_TILES, BORED_MS, watches,
# Stillness): steht der Held hoechstens 3 Kacheln je Richtung entfernt und steht er noch keine 10 s auf derselben Kachel, wendet sich
# die Person ihm zu (mit Schritten wie beim Ansprechen, drehe_stehend) und haelt in ihrem Tun inne; danach blickt sie wie vorher und
# macht weiter. Tiere nicht (alt nur die Leute). Besser als alt: die Zeit laeuft mit dem Spiel (dt), steht still, solange es ruht
const SCHAUT_KACHELN := 3
const LANGWEILIG := 10.0               # s
var schaut := false
var held_still := 0.0                  # s, die der Held schon auf held_still_kachel steht
var held_still_kachel := Vector2i(-99, -99)

func schaut_her(dt: float, weit := SCHAUT_KACHELN) -> bool:
	if held == null or daten.has("tier") or drinnen or not visible or not da: return false
	var h := held_kachel()
	if h != held_still_kachel:
		held_still_kachel = h
		held_still = 0.0
	else: held_still += dt
	var d := h - kachel
	return d != Vector2i.ZERO and absi(d.x) <= weit and absi(d.y) <= weit and held_still < LANGWEILIG

# 416.8: dem Helden zuwenden (spiel.gd sprich)
func wende_zu() -> void:
	if anim: ruhe_aufstehen()   # 11.12.
	if zugewandt_bis == 0 and not schaut: blick_vorher = blick
	zugewandt_bis = Time.get_ticks_msec() + int(ZUGEWANDT * 1000)

# dreht a hoechstens um schritt auf b zu (feste Rate statt lerp: grosse Wenden dauern laenger, kleine bleiben weich)
static func drehe(a: float, b: float, schritt: float) -> float:
	var d := angle_difference(a, b)
	return b if absf(d) <= schritt else a + signf(d) * schritt
