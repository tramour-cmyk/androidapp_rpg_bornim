extends RefCounted
# 478 (Chef 07.11., 16:3x: „Wir packen das BRS auf jeden Fall jetzt auch mit dazu“; 470a C: der Rechenkern des Kampfs zieht vor, die
# Darstellung bleibt bei 2.3): MARS rechnet Treffer, Schaden und Leben nach dem BRS, Modell D (DESIGN-BRS.md
# Abschnitt 7 und Entwurf A), mit denselben Formeln und Zahlen wie die Simulation 444 (tools/sim444/sim.py, daten/werte.json über
# regeln/brs.gd). Hier stehen nur die Brücken: was ein Kämpfer nach dem BRS ist (Grundwerte, Fertigkeiten, Waffe, Rüstung, Schild,
# Stufe) und ein Schlag mit allen Einzelheiten für Bericht, Bild und Zustände.
# Seit 870.5 ohne Schalter: der alte Zweig der Angriffe in mars.gd ist weg.
# Annahmen (A), bis 2.3 und die Pfade sie ersetzen: ohne Spielstand nach BRS (Probekampf, Söldner) gilt die Herkunft der alten Klasse
# mit ihren Startfertigkeiten; Waffen und Rüstungen des Helden (BrsHeld) zählen nach ihrer Gruppe, mit Güte (870.6). Seit 870.6 rechnet
# nichts mehr im Maß der alten Trefferpunkte: Zustände, Heilung, Sammeln, Schwächung nach werte.json „zustaende“.

const Brs = preload("res://regeln/brs.gd")
const BrsHeldS = preload("res://regeln/brs_held.gd")

## 870.5 (LISTE-UMZUG-BRS.md Schritt 5): gekämpft wird nur nach dem BRS; ohne daten/werte.json kein Kampf
static func an() -> bool:
	return not Brs.lade().is_empty()

## Herkunft für eine alte Klasse (BrsHeld.KLASSE_ALT umgekehrt, je Klasse die erste)
const KLASSE_HERKUNFT := {"FIGHTER": "Wachsoldat", "CLERIC": "Klosterschüler", "ROGUE": "Jägerkind", "WIZARD": "Zauberlehrling"}
## Waffe des Helden (Grundform) -> Waffengruppe: BrsHeld.WAFFE_GRUPPE (870.2)
## Gewicht der Brustrüstung (held.json „gewicht“) -> Rüstung des BRS
const RUESTUNG := {"LIGHT": "Leichte Rüstung", "MEDIUM": "Mittlere Rüstung", "HEAVY": "Schwere Rüstung"}
## Vorteil und Nachteil des MARS (Reihen, Deckung, Blind …) wie Umreißen: ±25 Prozentpunkte (werte.json „merkmale“)
const NACHTEIL_SONST := -25.0


static func w() -> Dictionary:
	return Brs.lade()


static func nachteil() -> float:
	return float(w().get("merkmale", {}).get("umreissen", {}).get("naechster_angriff_treffer", NACHTEIL_SONST))


static func mittel(expr) -> float:
	if expr == null or not (expr is Array) or expr.size() < 3:
		return 0.0
	return float(expr[0]) * (float(expr[1]) + 1.0) / 2.0 + float(expr[2])


## Was ein Held oder Söldner nach dem BRS ist. [sheet]: MARS-Blatt (aufruf.blatt, Tabellen.probe()); [daten]: der Held nach BRS
## aus dem Spielstand (BrsHeld.als_daten, zustand.brs) oder leer.
static func held(sheet: Dictionary, daten := {}) -> Dictionary:
	var W := w()
	if sheet.get("brs") is Dictionary and not (sheet.brs as Dictionary).is_empty():
		return aus_blatt(sheet.brs)
	var h: Dictionary = W["held"]
	var herkunft: String = KLASSE_HERKUNFT.get(String(sheet.get("cls", "")), "Wanderer")
	var werte := {}
	var fert := {}
	if not daten.is_empty():
		var bh = BrsHeldS.aus_daten(daten)
		herkunft = bh.herkunft
		werte = bh.werte()
		fert = bh.fertigkeiten()
	else:
		var hk: Dictionary = W["herkuenfte"].get(herkunft, W["herkuenfte"]["Wanderer"])
		for g in Brs.lade()["erschaffung"]["grundwerte"]:
			werte[g] = int(h["grundwert_min"])
		for g in hk["plus"]:
			werte[g] += int(hk["plus"][g])
		for g in hk.get("plus_variante", {}):     # 21 Punkte (Entscheidung 77), wie die Simulation (Spalte „21“)
			werte[g] += int(hk["plus_variante"][g])
		for g in werte:
			werte[g] = mini(int(werte[g]), int(h["grundwert_max"]))
		for f in hk["fertigkeiten"]:
			fert[f] = int(h["startfertigkeit"])
	for f in sheet.get("brs_fert", {}):     # was der Held seither geübt hat (2.3)
		fert[f] = int(sheet.brs_fert[f])
	var hk2: Dictionary = W["herkuenfte"].get(herkunft, {})
	var ruestung: String = String(sheet.get("brs_ruestung", hk2.get("ruestung", "keine")))
	var schild: bool = String(sheet.get("schild", "")) != "" if sheet.has("schild") else int(sheet.get("ac", 0)) > int(sheet.get("acDrawn", 0))
	var zauber: Array = hk2.get("zauber", []).duplicate()
	return {"stufe": int(sheet.get("level", 1)), "werte": werte, "fert": fert, "herkunft": herkunft, "ruestung": ruestung,
		"schild": schild, "zauber": zauber}


## 870.2: der Kämpfer aus BrsHeld.kampfblatt() (Schritt 2 des Umzugs), ohne Umweg über die Klasse
static func aus_blatt(k: Dictionary) -> Dictionary:
	return {"stufe": int(k.get("stufe", 1)), "werte": (k.get("werte", {}) as Dictionary).duplicate(), "fert": (k.get("fert", {}) as Dictionary).duplicate(),
		"herkunft": String(k.get("herkunft", "Wanderer")), "ruestung": String(k.get("ruestung", {}).get("art", "keine")),
		"schild": not (k.get("schild", {}) as Dictionary).is_empty(), "zauber": (k.get("faehigkeiten", []) as Array).filter(func(z): return w()["zauber"].has(z)),
		"waffe": String(k.get("waffe", {}).get("gruppe", "")), "seltenheit": String(k.get("waffe", {}).get("seltenheit", "COMMON")), "leben": int(k.get("leben", 0)), "volk": String(k.get("volk", "")),
		# 870.6: Güte der getragenen Stücke als Faktor, Zusatzeigenschaften (Schutzwert, kritisch, Zauberschaden, Abwehrprobe), Mana
		"waffe_faktor": float(k.get("waffe", {}).get("guete_faktor", 1.0)), "ruestung_faktor": float(k.get("ruestung", {}).get("guete_faktor", 1.0)),
		"zweite_faktor": float(k.get("zweite", {}).get("guete_faktor", 1.0)), "zweite_defekt": bool(k.get("zweite", {}).get("defekt", false)),
		"schild_faktor": float(k.get("schild", {}).get("guete_faktor", 1.0)), "zusatz": (k.get("zusatz", {}) as Dictionary).duplicate(),
		"mana": int(k.get("mana", 0))}


## 870.2: Waffengruppe, mit der der Held schlägt: die Hauptwaffe aus dem Blatt, eine gezogene Zweitwaffe ([zweite]) nach ihrer Grundform, defekt Faustkampf
static func waffe_held(b: Dictionary, wsheet, zweite := false) -> String:
	if not zweite and String(b.get("waffe", "")) != "":
		return String(b.waffe)
	return waffe_von({} if zweite and bool(b.get("zweite_defekt", false)) else wsheet)


## Güte mal Zustand der Waffe in der Hand: Hauptwaffe oder gezogene Zweitwaffe
static func faktor_held(b: Dictionary, zweite: bool) -> float:
	return float(b.get("zweite_faktor" if zweite else "waffe_faktor", 1.0))


static func leben_held(b: Dictionary) -> int:
	if int(b.get("leben", 0)) > 0:     # 870.2: aus dem Kampfblatt
		return int(b.leben)
	var h: Dictionary = w()["held"]
	return int(h["leben_basis"]) + int(h["leben_je_stufe"]) * int(b.stufe) + int(h["leben_je_zaehigkeit"]) * int(b.werte.get("zaehigkeit", 0))


static func waffe_von(wsheet) -> String:
	var id: String = String(wsheet.get("id", "")) if wsheet is Dictionary else ""
	return BrsHeldS.WAFFE_GRUPPE.get(id, "Einhänder" if not (wsheet is Dictionary and bool(wsheet.get("ranged", false))) else "Bogen")


## Werte eines Gegners nach dem Bestiarium „Werte 2.0“ (brs.gd monster), einzige Quelle daten/werte.json (870.3). Begleiter eines
## Anführers (Jungwolf, Leibwache; [m] trägt „rudel“ und „anfuehrer“, aufruf.gd) nehmen Stufe, Abwehr und Rüstung ihres Körpers
## (werte.json „merkmale“ „rudel“ „koerper“), den Angriff des Anführers plus Verschiebung, seinen Schaden mal Anteil und die Leben
## ihres Körpers mal Anteil. [art] bleibt für die Aufrufer. 39: Leben und Schaden mal dem Faktor der Schwierigkeit [stufe]
## (werte.json „schwierigkeit“; leer: die Voreinstellung), die der Kampf beim Aufruf bekommt (mars.gd schwierigkeit).
static func gegner(m: Dictionary, art := {}, stufe := "") -> Dictionary:
	if m.has("rudel"):
		return Schwierigkeit.gegner(Brs.begleiter(String(m.rudel), String(m.get("anfuehrer", ""))), stufe)
	var b := Brs.monster(String(m.get("id", ""))).duplicate()
	return Schwierigkeit.gegner(b, stufe)


## Abwehr des Helden gegen einen Angriff der Art [art] („nah“, „fern“, „zauber“): der beste von Ausweichen (+2 je Gewandtheit), Schild
## (nur mit Schild in der Hand) und halber Fertigkeit der Nahkampfwaffe (nur gegen Nahkampf). [drawn]: die zweite Waffe in der Hand.
static func held_abwehr(b: Dictionary, art: String, waffe: String, schild_in_hand: bool) -> Array:
	var k: Dictionary = w()["kampf"]
	var wahl := [["Ausweichen", ausweich_wert(b)]]
	if b.schild and schild_in_hand:
		wahl.append(["Schild", float(b.fert.get("Schild", 0))])
	if art == "nah" and parade_wert(b, waffe) >= 0.0:
		wahl.append([waffe, parade_wert(b, waffe)])
	var best: Array = wahl[0]
	for x in wahl:
		if float(x[1]) > float(best[1]):
			best = x
	return best


## Paradewert des Helden mit [waffe]: Waffenfertigkeit × Anteil; −1, wenn die Waffe keine Nahkampfwaffe ist (Bogen pariert nicht, Regel 21)
static func parade_wert(b: Dictionary, waffe: String) -> float:
	var wd: Dictionary = w()["waffen"].get(waffe, {})
	if String(wd.get("art", "nah")) != "nah":
		return -1.0
	return float(b.fert.get(waffe, 0)) * float(w()["kampf"]["parieren_anteil_waffenfertigkeit"])


## Paradewert für das Abwehrbild (Regel 23): wie parade_wert, ein Stab aber mindestens mit seinem eigenen Wert (werte.json kampf
## „paradewert_ding“; Chef 15.12., 19:53 „93C“: der Stab pariert von seiner Form her). Nur für die Aufteilung Parade/Ausweichen,
## nicht in held_abwehr: Treffen und die Trefferchance des Gegners bleiben gleich.
static func parade_bild_wert(b: Dictionary, waffe: String, ding: String) -> float:
	var pw := parade_wert(b, waffe)
	if pw < 0.0:
		return pw
	return maxf(pw, float((w()["kampf"].get("paradewert_ding", {}) as Dictionary).get(ding, 0.0)))


## Ausweichwert des Helden: Fertigkeit Ausweichen + Gewandtheit × Faktor (wie in held_abwehr)
static func ausweich_wert(b: Dictionary) -> float:
	var k: Dictionary = w()["kampf"]
	return float(b.fert.get("Ausweichen", 0)) + float(k["ausweichen_je_gewandtheit"]) * float(b.werte.get("gewandtheit", 0))


## Abzug des Helden: Rüstung × Güte × (1 + Rüstungsfertigkeit/100), dazu der Schild × Güte × (1 + Schild/100), wenn er ihn trägt, und
## der Schutzwert der Zusatzeigenschaften (870.6).
static func held_abzug(b: Dictionary, schild_in_hand: bool) -> float:
	var W := w()
	var k: Dictionary = W["kampf"]
	var r: Dictionary = W["ruestungen"].get(b.ruestung, W["ruestungen"]["keine"])
	var je := float(k["ruestungsfertigkeit_im_abzug_je_punkt"])
	var a := float(r["wert"]) * float(b.get("ruestung_faktor", 1.0)) * (1.0 + (float(b.fert.get(String(r["fertigkeit"]), 0)) if r["fertigkeit"] != null else 0.0) * je)
	if b.schild and schild_in_hand:
		a += float(W["ruestungen"]["schild_wert"]) * float(b.get("schild_faktor", 1.0)) * (1.0 + float(b.fert.get("Schild", 0)) * je)
	return a + float(b.get("zusatz", {}).get("schutz", 0))     # 870.6: Güte, Schutzwert der Zusatzeigenschaften


## Ein Schlag mit den Würfeln aus [rng] in der Reihenfolge der Simulation (Treffer, Glück, kritisch, Streuung) wie Brs.schaden, mit
## allen Einzelheiten: {treffer, wurf (1–100), chance (Prozent), kritisch, glueck, schaden}. [rng]: RandomNumberGenerator oder die
## Würfel des Kampfs (wuerfel.gd randf, 987: mit Band reproduzierbar).
static func schlag(rng, fertigkeit: float, abwehr: float, grund: float, d: float, abzug: float, bonus := 0.0, kritisch_prozent := 0.0) -> Dictionary:
	var k: Dictionary = w()["kampf"]
	var chance := Brs.trefferchance(fertigkeit, abwehr, bonus)
	var z: float = rng.randf()
	var e := {"treffer": z < chance, "wurf": int(floor(z * 100.0)) + 1, "chance": roundi(chance * 100.0), "kritisch": false,
		"glueck": false, "schaden": 0.0}
	if not e.treffer:
		return e
	var zg: float = rng.randf()
	var zk: float = rng.randf() if kritisch_prozent > 0.0 else 1.0
	var zs: float = rng.randf()
	e.glueck = zg < float(k["glueckstreffer_anteil"]) and Brs.stufenfaktor(d) < 1.0
	e.kritisch = kritisch_prozent > 0.0 and zk * 100.0 < kritisch_prozent
	e.schaden = Brs.endschaden(Brs.schaden_roh(grund, fertigkeit, d, zg, zk, zs, kritisch_prozent), abzug, e.kritisch)
	return e


## 952 D (Chef 11.11., 20:03; sim.py krit_prozent): kritisch in Prozent = zweiter Grundwert × Fertigkeit / 50, nie der Grundwert des
## Schadens; welcher, steht je Waffengruppe und Schule in werte.json unter „kritisch“ (null: nie, Heil- und Schutzmagie)
static func krit_prozent(werte: Dictionary, gruppe_oder_schule: String, fertigkeit: float) -> float:
	return BrsHeldS.krit_von(werte, gruppe_oder_schule, fertigkeit)


## 952 D (sim.py zauber_grund): Grundwert des Zauberschadens nach der Schule (Evokation, Illusion, Beschwörung Verstand; Heil- und
## Schutzmagie Wille)
static func zauber_grundwert(schule: String) -> String:
	return String(w().get("schulen", {}).get(schule, {}).get("grundwert", "wille"))
