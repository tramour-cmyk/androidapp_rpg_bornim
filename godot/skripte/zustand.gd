class_name Zustand
extends RefCounted
# 390: der Spielstand, soweit Gespraeche und Quests ihn brauchen (GameState.kt: flags, inventory, gold, Stufe des Helden);
# als Woerterbuch speicherbar (Spielstand folgt). Uhr, Rast und Laden (390) sind dabei.

var name := "Falk"
var aussehen := {}                     # 376.1 Kopfform, Haar, Bart, Haar- und Hautfarbe (HeldFigur.VORGABE)
var brs := {}                          # 470: Held nach BRS (BrsHeld.als_daten: Volk, Herkunft, Grundwerte, Startfertigkeiten)
var fert := {}                         # 471: Fertigkeiten durch Tun (BrsFertigkeit.neuer_stand: Werte, Uebung, Rangdecke, Probe, bekannt)
var brs_stufe := {}                    # 471, 870.4: Heldenstufe und Erfahrung nach BRS (Brs.neuer_stand), einzige Quelle der Stufe
var gold := 0
var taschen := {}                      # Ding -> Anzahl (GameState.inventory)
var koecher := {}                      # K1-120 Pfeilart -> Anzahl (Pfeile, werte.json „pfeile“), nicht im Rucksack
var pfeil := ""                        # K1-120 im Ausruestungsbild gewaehlte Pfeilart; "" oder verschossen: die naechste der Folge. K1-121: je Waffe eine (Pfeile.waehle)
var koecher_kennt: Array = Pfeile.gruppen()   # K1-121 Waffengruppen, deren Munition dieser Spielstand schon zaehlt; was fehlt, traegt koecher_nachtragen nach
var koecher_fehlt: bool:               # Spielstand von vor den Pfeilen
	get: return koecher_kennt.is_empty()
var flaggen := {}                      # Flagge -> true (GameState.flags)
var minuten := 8 * 60                  # 390: Minute des Tages (GameState.minutes), eine Spielminute je Sekunde (Game.tickClock)
var tag := 1
var uhr_rest := 0.0
# 390 (Rast, Resting.kt): was eine Rast beendet oder fuellt (GameState.stamina, winded, staminaBoost, spark, longRestDay, mead, ailments)
var ausdauer := 1.0
var atemlos := false
var ausdauer_trank := false
var funke := false
var satt := false                     # 399.1: GameState.wellFed, nach dem Essen bis zum naechsten Kampf
var lange_rast_tag := 0
var met := 0
var leiden := {}                       # Zustand -> Runden (GameState.ailments)
var wiederkehr := {"karte": "temple", "x": 4, "y": 4, "blick": "UP"}   # GameState.respawn, anfangs Story.RESPAWN (543: Tempel wie alt)
# 390 (Laden): Ausruestung in der Tasche (GameState.bag, Woerterbuecher wie Gear), Siege (battlesWon), schon gekaufte Ware (shopSold)
var beutel: Array = []
var siege := 0
# K1-156 (Chef 02.01., 17:31 „wie viele gewonnen, wie viele verloren, gegen wen … Level gegen Level“): gezählte Kämpfe für den Spielbericht.
# „zahl“: „Art|Heldenstufe|Gegnerstufe|Anzahl der Gegner|Schwierigkeit“ -> [gewonnen, verloren, geflohen]; „ab“: der Sieg, ab dem gezählt
# wird, in einem Spielstand von vor der Zählung (sonst 0)
var kaempfe := {"ab": 0, "zahl": {}}
var schritte := 0                 # 399.1 GameState.steps
var laden_verkauft := {}               # "Satz:uid" -> true
var gehoert := {}                      # 399.1 Person -> Fingerabdruecke der letzten Gespraeche (GameState.heard, Ruf.gd)
var uid_zaehler := 0                   # GameState.uidCounter
var gespielt_ms := 0                   # 529 (GameState.playedMs, PlayClock): gespielte Zeit fuer die Karte des Spielstands
var varianten := {}                    # 504.1 Marke -> [wie oft gehoert, letzte Wahl] (Skript.variante)
var erkundet := {}                     # 505 Karte -> hex, je Ziffer 4 Kacheln, die der Held je gesehen hat (GameState.explored)
var gepflueckt := {}                   # 490 „Karte:x:y“ -> Tag, an dem dort Heilkraut gepflueckt wurde (GameState.picked)
var erspaeht := {}                     # K1-050: „wf:<karte>:<id>“ -> 1, „kraut:<karte>:x:y“ -> Tag, „lauer:<karte>:...“ -> 1 (kein Farmen)
var schwierigkeit := ""                # 39: gewählte Stufe (werte.json „schwierigkeit“ „stufen“); leer: nie gewählt, die Voreinstellung

func has(f: String) -> bool: return flaggen.has(f)
func setze(f: String) -> void: flaggen[f] = true
func anzahl(ding: String) -> int: return int((koecher if Pfeile.ist(ding) else taschen).get(ding, 0))
func stufe() -> int: return int(stufe_brs()["stufe"])   # 870.4: Heldenstufe nach BRS
func betrunken() -> bool: return met >= Rast.BETRUNKEN
# 39 (Chef 16.10. „39.1 A“, Chef 25.12.): die geltende Stufe dieses Helden; weiter: die nächste in der Reihenfolge der Daten
func schwierigkeit_stufe() -> String: return Schwierigkeit.stufe(schwierigkeit)
func schwierigkeit_weiter() -> void: schwierigkeit = Schwierigkeit.weiter(schwierigkeit)

func uhr(dt: float) -> void:
	uhr_rest += dt
	while uhr_rest >= 1.0:
		uhr_rest -= 1.0
		minuten += 1
		if minuten >= 24 * 60:
			minuten = 0
			tag += 1

func dazu(ding: String, n: int = 1) -> void:
	if Pfeile.ist(ding): n = mini(n, koecher_platz(Pfeile.gruppe_von(ding)))
	if n > 0 or not Pfeile.ist(ding): (koecher if Pfeile.ist(ding) else taschen)[ding] = anzahl(ding) + n

# K1-120: so viele Pfeile passen noch in den Koecher; K1-121: Bolzen („Armbrust“) zaehlen fuer sich, mit derselben Obergrenze
func koecher_platz(gruppe := "Bogen") -> int: return maxi(0, Pfeile.hoechstens() - Pfeile.summe(koecher, gruppe))

## K1-120: nach dem Kampf fehlt, was [verschossen] ist; nach dem Sieg ([sieg]) kommt ein Teil zurueck. Gibt die Zahl der aufgesammelten
func pfeile_abrechnen(verschossen: Dictionary, sieg: bool) -> int:
	for id: String in verschossen: weg(id, int(verschossen[id]))
	var n := 0
	var wieder := Pfeile.zurueck(verschossen) if sieg else {}
	for id: String in wieder:
		dazu(id, wieder[id])
		n += int(wieder[id])
	return n

## K1-120: ein Spielstand von vor den Pfeilen bekommt einmal Pfeile, wenn der Held [h] einen Bogen traegt, als Zweitwaffe oder im
## Rucksack hat; danach steht das Feld im Spielstand. K1-121: ebenso einmal Bolzen fuer eine Armbrust, auch wenn der Stand schon Pfeile kennt
func koecher_nachtragen(h: BrsHeld) -> void:
	for gruppe: String in Pfeile.gruppen():
		if gruppe in koecher_kennt: continue
		koecher_kennt.append(gruppe)
		if not hat_waffe(h, gruppe): continue
		var neu: Dictionary = Pfeile.w()["alter_stand"]
		for id: String in neu: dazu(Pfeile.fuer(id, gruppe), int(neu[id]))

## K1-120: traegt der Held [h] eine Waffe der Gruppe [gruppe], als Zweitwaffe oder im Rucksack?
func hat_waffe(h: BrsHeld, gruppe: String) -> bool:
	return (h.ausruestung.values() + [h.zweite] + beutel).any(func(g: Variant) -> bool: return g is Dictionary and String(BrsHeld.WAFFE_GRUPPE.get(String(g["base"]), "")) == gruppe)
func hat_bogen(h: BrsHeld) -> bool: return hat_waffe(h, "Bogen")

# wie GameState.remove: nie unter null, leere Eintraege weg
func weg(ding: String, n: int = 1) -> void:
	var rest := anzahl(ding) - n
	var wo := koecher if Pfeile.ist(ding) else taschen
	if rest > 0: wo[ding] = rest
	else: wo.erase(ding)
	if gemerkt(BW_GEKAUFT, ding) > anzahl(ding): merke(BW_GEKAUFT, ding, anzahl(ding))   # Verbrauchtes zaehlt nie als Gekauftes

func neue_uid() -> int:
	uid_zaehler += 1
	return uid_zaehler

# GameState.addGear: ohne eigene Kennung bekommt das Stueck eine neue
func ausruestung_dazu(g: Dictionary) -> Dictionary:
	var eigen := g.duplicate(true)
	if int(eigen.get("uid", 0)) <= 0: eigen["uid"] = neue_uid()
	beutel.append(eigen)
	return eigen

# ein Stueck Ausruestung aus JSON: Zahlen wieder ganz
static func stueck(g: Dictionary) -> Dictionary:
	var rolls: Array = []
	for r in g.get("rolls", []): rolls.append([String(r[0]), int(r[1])] + ([String(r[2])] if (r as Array).size() > 2 else []))   # 870.6: SKILL nennt die Fertigkeit
	var st := {"uid": int(g.get("uid", 0)), "base": String(g["base"]), "rarity": String(g.get("rarity", "COMMON")), "ilvl": int(g.get("ilvl", 1)),
		"guete": int(g.get("guete", 0)), "rolls": rolls, "unique": g.get("unique"), "name_seed": int(g.get("name_seed", 0))}   # 870.6: Güte statt „plus“
	if g.has("haltbar"): st["haltbar"] = float(g["haltbar"])   # 3.5: Zustandspunkte (Abnutzung), fehlt = 100
	if g.has("wuerfe"): st["wuerfe"] = int(g["wuerfe"])   # K1-167: angebrochenes Bündel (Beute.wuerfe), fehlt = Katalog
	return st

func als_daten() -> Dictionary:
	return {"name": name, "stufe": stufe(), "gold": gold, "taschen": taschen.duplicate(), "flaggen": flaggen.keys(), "minuten": minuten, "tag": tag,
		"ausdauer": ausdauer, "atemlos": atemlos, "ausdauer_trank": ausdauer_trank, "funke": funke, "satt": satt, "lange_rast_tag": lange_rast_tag,
		"met": met, "leiden": leiden.duplicate(), "wiederkehr": wiederkehr.duplicate(), "beutel": beutel.duplicate(true), "siege": siege, "schritte": schritte, "kaempfe": kaempfe.duplicate(true),
		"laden_verkauft": laden_verkauft.keys(), "uid_zaehler": uid_zaehler, "gehoert": gehoert.duplicate(true), "aussehen": aussehen.duplicate(),
		"gepflueckt": gepflueckt.duplicate(), "erspaeht": erspaeht.duplicate(), "brs": brs.duplicate(true), "fert": fert.duplicate(true), "brs_stufe": brs_stufe.duplicate(true), "gespielt_ms": gespielt_ms, "varianten": varianten.duplicate(true),
		"erkundet": erkundet.duplicate(), "schwierigkeit": schwierigkeit, "pfeil": pfeil}.merged({} if koecher_fehlt else {"koecher": koecher.duplicate(), "koecher_kennt": koecher_kennt.duplicate()})

## 471: Stand der Fertigkeiten nach BRS, beim ersten Mal aus den Startfertigkeiten des Helden (leer ohne BRS-Held)
func fertigkeiten_stand() -> Dictionary:
	if fert.is_empty() and not brs.is_empty(): fert = BrsFertigkeit.neuer_stand(brs.get("fertigkeiten", {}))
	return fert

## 471, 870.4: Stand der Heldenstufe nach BRS (Stufe, Erfahrung, Toepfe); Kampf (lohn.gd) und Uebung schreiben hinein
func stufe_brs() -> Dictionary:
	if brs_stufe.is_empty(): brs_stufe = Brs.neuer_stand()
	return brs_stufe

## 471: eine Taetigkeit ausserhalb des Kampfs (Kraeuter pfluecken, Handeln im Laden) uebt [f] einmal, Ziel der eigenen Stufe; die
## Ereignisse sammeln sich fuer die naechste Notiz (fert_notiz)
var fert_ev: Array = []
func uebe(f: String, menge := -1.0, gegner := -1) -> void:   # 842: menge < 0 wie BrsFertigkeit.uebe (Uebung je Benutzung); gegner: Stufe des Ziels
	var s := fertigkeiten_stand()
	if s.is_empty(): return
	fert_ev.append_array(BrsFertigkeit.uebe(s, stufe_brs(), f, gegner if gegner > 0 else stufe(), menge))
	spiegle()

## K1-156: ein Kampf ist mit [ende] (Mars.outcome) gegen [kaempfer] (Mars.all) vorbei; aufzurufen, bevor der Lohn die Heldenstufe hebt. Eine
## Gruppe zählt einmal, unter ihrem stärksten Gegner; im Kampf Herbeigerufene zählen nicht zur Anzahl. Im Testmodus zählt nichts
func kampf_zaehlen(ende: String, kaempfer: Array) -> void:
	var spalte := int({"WON": 0, "ENEMY_FLED": 0, "LOST": 1, "FLED": 2}.get(ende, -1))   # ENEMY_FLED gilt wie bei [siege] als Sieg
	if spalte < 0 or Testmodus.ist_an(): return
	var art := ""
	var hoechste := 0
	var n := 0
	for f: Variant in kaempfer:
		if f.side != "FOES" or f.monster == null or f.called_in: continue
		n += 1
		var st := int(load("res://regeln/brs_kampf.gd").gegner(f.monster).get("stufe", 1))
		if st > hoechste:
			hoechste = st
			art = String(f.monster.get("id", ""))
	if n == 0: return
	var k := "%s|%d|%d|%d|%s" % [art, stufe(), hoechste, n, schwierigkeit_stufe()]
	var zahl: Dictionary = kaempfe["zahl"]
	if not zahl.has(k): zahl[k] = [0, 0, 0]
	zahl[k][spalte] += 1

## Bewaehrungsprobe ausserhalb des Kampfs bestanden (Auftraege.probe_bestanden): Decke, Erfahrung, Puffer wie nach der Kampfprobe
## (BrsFertigkeit.probe_bestanden); die Ereignisse sammeln sich fuer die naechste Notiz (fert_notiz)
func probe_bestanden(f: String) -> void:
	var s := fertigkeiten_stand()
	if s.is_empty(): return
	fert_ev.append_array(BrsFertigkeit.probe_bestanden(s, stufe_brs(), f))
	spiegle()

# Bewaehrungsproben ausserhalb des Kampfs (Auftraege.zaehle, Laden): Zaehler der Aufgaben und was seit der Decke gekauft wurde,
# im Stand der Fertigkeiten unter eigenen Schluesseln, die erst entstehen, wenn sie gebraucht werden; kein neues Feld im Spielstand
const BW_ZAEHLER := "bw_zaehler"           # Kennung der Aufgabe -> Zahl (angelegte Verbaende, verkaufte Stuecke)
const BW_GEKAUFT := "bw_gekauft"           # Ding -> wie viele davon gekauft sind (zaehlen beim Verkaufen nicht)
const BW_GEKAUFT_UID := "bw_gekauft_uid"   # Kennungen (uid) gekaufter Stuecke Ausruestung

## die gemerkte Zahl [k] im Teil [teil]; ein fehlender Schluessel gilt als 0
func gemerkt(teil: String, k: String) -> int:
	var d: Variant = fert.get(teil)
	return int((d as Dictionary).get(k, 0)) if d is Dictionary else 0

## setzt die gemerkte Zahl [k] im Teil [teil] auf [n]; 0 loescht den Eintrag (ohne Fertigkeiten nach BRS geschieht nichts)
func merke(teil: String, k: String, n: int) -> void:
	if fertigkeiten_stand().is_empty(): return
	if not fert.get(teil) is Dictionary:
		if n <= 0: return
		fert[teil] = {}
	if n > 0: fert[teil][k] = n
	else: (fert[teil] as Dictionary).erase(k)

## ist das Stueck mit der Kennung [uid] als gekauft gemerkt?
func stueck_gekauft(uid: int) -> bool:
	var l: Variant = fert.get(BW_GEKAUFT_UID)
	return l is Array and (l as Array).any(func(x: Variant) -> bool: return int(x) == uid)

## merkt das Stueck [uid] als gekauft ([ja]) oder streicht es
func merke_stueck(uid: int, ja: bool) -> void:
	if fertigkeiten_stand().is_empty(): return
	var l: Array = (fert.get(BW_GEKAUFT_UID, []) as Array).filter(func(x: Variant) -> bool: return int(x) != uid)
	if ja: l.append(uid)
	if l.is_empty(): fert.erase(BW_GEKAUFT_UID)
	else: fert[BW_GEKAUFT_UID] = l

## 471: die geuebten Werte auch in brs.fertigkeiten (Heldenreiter 762 liest dort), nur Bekanntes
func spiegle() -> void:
	if fert.is_empty() or brs.is_empty(): return
	var w := {}
	for n in fert["bekannt"]: w[String(n)] = BrsFertigkeit.wert(fert, String(n))
	brs["fertigkeiten"] = w

## 471: „Handeln ↑ 3“ fuer alles seit der letzten Notiz, oder leer
func fert_notiz() -> String:
	var t := Kampfuebung.notiz(fert_ev)
	fert_ev.clear()
	return t

static func aus_daten(d: Dictionary) -> Zustand:
	var z := Zustand.new()
	z.aussehen = (d.get("aussehen", {}) as Dictionary).duplicate()
	if d.get("brs") is Dictionary and not (d["brs"] as Dictionary).is_empty(): z.brs = BrsHeld.aus_daten(d["brs"]).als_daten()   # 470: Zahlen wieder ganz
	if d.get("fert") is Dictionary:
		z.fert = (d["fert"] as Dictionary).duplicate(true)   # 471
		BrsFertigkeit.umbenennen(z.fert)   # 875: Kräuterkunde heißt jetzt Kräutersammeln
	if d.get("brs_stufe") is Dictionary:
		z.brs_stufe = (d["brs_stufe"] as Dictionary).duplicate(true)
		if z.brs_stufe.has("stufe"): z.brs_stufe["stufe"] = int(z.brs_stufe["stufe"])   # 870.4: JSON liefert 1.0
	z.spiegle()
	z.name = String(d.get("name", z.name)); z.gold = int(d.get("gold", 0))
	for k in d.get("taschen", {}): z.taschen[String(k)] = int(d["taschen"][k])
	z.koecher_kennt = (d.get("koecher_kennt", ["Bogen"]) as Array).duplicate() if d.has("koecher") else []   # K1-120; ohne Liste: von vor den Bolzen (K1-121)
	for k in d.get("koecher", {}): z.koecher[String(k)] = int(d["koecher"][k])
	z.pfeil = String(d.get("pfeil", ""))
	for f in d.get("flaggen", []): z.flaggen[String(f)] = true
	z.minuten = int(d.get("minuten", z.minuten)); z.tag = int(d.get("tag", 1))
	z.ausdauer = float(d.get("ausdauer", 1.0)); z.atemlos = bool(d.get("atemlos", false)); z.ausdauer_trank = bool(d.get("ausdauer_trank", false))
	z.funke = bool(d.get("funke", false)); z.satt = bool(d.get("satt", false)); z.lange_rast_tag = int(d.get("lange_rast_tag", 0)); z.met = int(d.get("met", 0))
	for k in d.get("leiden", {}): z.leiden[String(k)] = int(d["leiden"][k])
	if d.has("wiederkehr"):
		var w: Dictionary = d["wiederkehr"]
		z.wiederkehr = {"karte": String(w["karte"]), "x": int(w["x"]), "y": int(w["y"]), "blick": String(w.get("blick", "DOWN"))}
	for g in d.get("beutel", []): z.beutel.append(stueck(g))
	z.siege = int(d.get("siege", 0)); z.schritte = int(d.get("schritte", 0)); z.uid_zaehler = int(d.get("uid_zaehler", 0))
	var gezaehlt: Dictionary = d.get("kaempfe", {"ab": z.siege + 1})   # K1-156: alter Stand ohne Zählung
	z.kaempfe["ab"] = int(gezaehlt.get("ab", 0))
	for k in gezaehlt.get("zahl", {}): z.kaempfe["zahl"][String(k)] = (gezaehlt["zahl"][k] as Array).map(func(x): return int(x))
	for k in d.get("laden_verkauft", []): z.laden_verkauft[String(k)] = true
	for k in d.get("gehoert", {}): z.gehoert[String(k)] = (d["gehoert"][k] as Array).map(func(x): return int(x))
	for k in d.get("gepflueckt", {}): z.gepflueckt[String(k)] = int(d["gepflueckt"][k])
	for k in d.get("erspaeht", {}): z.erspaeht[String(k)] = int(d["erspaeht"][k])
	z.gespielt_ms = int(d.get("gespielt_ms", 0))
	for k in d.get("varianten", {}): z.varianten[String(k)] = [int(d["varianten"][k][0]), int(d["varianten"][k][1])]   # 504.1
	for k in d.get("erkundet", {}): z.erkundet[String(k)] = String(d["erkundet"][k])   # 505
	z.schwierigkeit = String(d.get("schwierigkeit", ""))   # 39: alter Stand ohne Feld: die Voreinstellung (schwierigkeit_stufe)
	return z
