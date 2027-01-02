class_name Laden
extends RefCounted
# 390 (Laden, Game.kt buy/sell/buyBack/brew, Story.shopStock, Recipes): Thessas Kramladen und Morwens Kraeuterhuette fuer Dinge
# (Traenke, Wurfzeug, Zutaten). 870.4: Preise nach der Fertigkeit Handeln (werte.json „welt“, statt Charisma nach regeln/talente.gd):
# kaufen voller Preis, verkaufen der halbe.
# Die letzten fuenf Verkaeufe eines Besuchs lassen sich zum erzielten Preis zurueckkaufen (59.4), nicht gespeichert.
# Ausruestung (Game.shopGear/buyGear/sellGear/sellAllCommon): Thessas Ware aus skripte/beute.gd, gewuerfelt wie im alten Spiel.
# Daten aus dem Katalog (Dinge, Laden, Rezepte, 161) und held.json; Preise nur aus dem Gegenstandskatalog (458.2, katalog.gd),
# Einzelstuecke unverkaeuflich (458.2a). Gegenprobe: tests/laden_test.gd, tests/beute_golden.gd, tests/katalog_test.gd.

# 870.4 (LISTE-UMZUG-BRS.md Schritt 4): was frueher Charisma, Intelligenz, Weisheit, Konstitution taten (regeln/talente.gd, Perks.kt),
# tun Fertigkeiten und Grundwerte nach dem BRS; Zahlen aus werte.json „welt“
static func _wl() -> Dictionary: return BrsHeld.welt()
static func kauf_faktor(hw: BrsHeld) -> float: return 1.0 - float(_wl().get("handeln_je_punkt", 0.002)) * hw.fertigkeit("Handeln")
static func verkauf_faktor(hw: BrsHeld) -> float: return 1.0 + float(_wl().get("handeln_je_punkt", 0.002)) * hw.fertigkeit("Handeln")
## [nachlass]: Ruf beim Haendler (3.3, Ansehen.rabatt), 0 bis 1, nur beim Kaufen
static func buy_price(hw: BrsHeld, base: int, nachlass_ := 0.0) -> int: return maxi(1, roundi(base * kauf_faktor(hw) * (1.0 - nachlass_)))
static func sell_price(hw: BrsHeld, base: int) -> int: return maxi(1, roundi(base * verkauf_faktor(hw)))
## Chance auf einen Trank mehr bei Morwens Sud (Alchemie)
static func brau_chance(hw: BrsHeld) -> float: return float(_wl().get("brauen_je_alchemie", 0.01)) * hw.fertigkeit("Alchemie")
## Chance auf ein Kraut mehr beim Pfluecken (Kraeutersammeln und Wahrnehmung; 875)
static func kraut_chance(hw: BrsHeld) -> float:
	var wl := _wl()
	return float(wl.get("kraut_je_kraeutersammeln", 0.01)) * hw.fertigkeit("Kräutersammeln") \
		+ float(wl.get("kraut_je_wahrnehmung", 0.05)) * (hw.wert("wahrnehmung") - int(wl.get("kraut_wahrnehmung_ab", 3)))     # 933: eine 2 zaehlt mit
## Leben dazu aus einer Mahlzeit (Kochen)
static func essen_bonus(hw: BrsHeld) -> int: return roundi(float(_wl().get("essen_je_kochen", 0.2)) * hw.fertigkeit("Kochen"))
# Ueberschriften wie ShopScreen.kt (dort ohne eigenen Namen)
const VORRAETE := {"de": "Vorräte", "en": "Supplies"}
const HUETTE := {"de": "Morwens Hütte", "en": "Morwen's hut"}
const REZEPTE := {"de": "Morwens Rezepte", "en": "Morwen's recipes"}
const KRAEUTER := {"de": "Kräuter wachsen auf Blumenwiesen im Wald – pflück sie mit dem Aktionsknopf.", "en": "Herbs grow in the forest's flower meadows – pick them with the action button."}
const ZURUECK := {"de": "Zurückkaufen", "en": "Buy back"}
const RUECKKAUF := 5
const AUSRUESTUNG := {"de": "Ausrüstung", "en": "Equipment"}
const NICHT_TRAGBAR := {"de": "Nicht tragbar", "en": "Can't wear"}
const SPAETER_TRAGBAR := {"de": "Später tragbar", "en": "Wearable later"}   # Chef 29.12., 16:15: es fehlt nur die Stufe
const NEUE_WARE := {"de": "Neue Ware nach jeweils 8 Siegen.", "en": "New stock every 8 victories."}
const GEWOEHNLICHE := {"de": "Gewöhnliche verkaufen", "en": "Sell common items"}
const MENGE := {"de": "Menge", "en": "Quantity"}
const BESITZ := {"de": "Im Besitz: ", "en": "Owned: "}
const ALLE := {"de": "Alle", "en": "All"}
const GEWOEHNLICHE_WEG := {"de": "%d gewöhnliche Gegenstände verkauft.", "en": "Sold %d common items."}
# 699: „1 Gegenstand:“ statt „1 Gegenstände:“ (Rueckfrage „Alle gewöhnlichen verkaufen?“; alt ShopScreen.kt 273 ohne Einzahl)
static func anzahl_gegenstaende(n: int, de: bool) -> String:
	if de: return "%d Gegenstand:" % n if n == 1 else "%d Gegenstände:" % n
	return "%d item:" % n if n == 1 else "%d items:" % n
# 525 (Sokrates 04.11.): Einzahl „1 gewöhnlicher Gegenstand verkauft“
const GEWOEHNLICHER_WEG := {"de": "1 gewöhnlicher Gegenstand verkauft.", "en": "Sold 1 common item."}
# 525 Brauen: was fehlt, wie oft es reicht
const FEHLT := {"de": "Fehlt: ", "en": "Missing: "}
const REICHT := {"de": "Reicht für %d×", "en": "Enough for %d×"}

static func gewoehnliche_text(n: int) -> String:
	return Sprache.t(GEWOEHNLICHER_WEG) if n == 1 else Sprache.t(GEWOEHNLICHE_WEG) % n

var waren: Array = []                  # Kennungen der Dinge im Angebot (Katalog.laden, 161)
var brauen := false                    # Morwen braut (Mode.Shop.brewing)
var nur_vorraete := false              # 842: nur Vorraete kaufen, keine Ausruestung, kein Verkauf (Osric, Verband)
var rueckkauf: Array = []              # {ding, anzahl, preis}, neueste zuerst (Game.buyback)
var klang := ""                        # was zuletzt gelang („muenzen“, „brauen“; umgebung.json „taten“), der Schirm spielt es
var nachlass := 0.0                    # 3.3: Nachlass beim Kaufen nach dem Ruf beim Haendler (Ansehen.rabatt), Verkaufen bleibt

func _init(waren_: Array = [], brauen_: bool = false, nachlass_ := 0.0) -> void:
	waren = waren_.duplicate()
	brauen = brauen_
	nachlass = nachlass_

static func ding(id: String) -> Dictionary:
	Sprache.lade()
	return Sprache.texte.get("dinge", {}).get(id, {})

static func name(id: String) -> String: return Sprache.t(ding(id).get("name", id))
static func preis(id: String) -> int: return Katalog.preis(id)
static func verkaeuflich(id: String) -> bool: return not String(ding(id).get("art", "")) in ["KEY", "ARROW"] and preis(id) > 0   # K1-120: Pfeile nicht, sonst wird Schnitzen zur Goldquelle
static func kaufpreis(hw: BrsHeld, id: String, nachlass_ := 0.0) -> int: return buy_price(hw, preis(id), nachlass_)
static func verkaufspreis(hw: BrsHeld, id: String) -> int: return sell_price(hw, preis(id) / 2)
static func kann_kaufen(z: Zustand, hw: BrsHeld, id: String, nachlass_ := 0.0) -> int:
	var n := z.gold / kaufpreis(hw, id, nachlass_)
	return mini(n, z.koecher_platz(Pfeile.gruppe_von(id)) / Pfeile.buendel(id)) if Pfeile.ist(id) else n
## K1-120: passt kein Buendel der Pfeilart [id] mehr in den Koecher?
static func koecher_voll(z: Zustand, id: String) -> bool: return Pfeile.ist(id) and z.koecher_platz(Pfeile.gruppe_von(id)) < Pfeile.buendel(id)
const KOECHER_VOLL := {"de": "Der Köcher ist voll.", "en": "The quiver is full."}   # K1-120, Vorschlag vom 31.12., Chef-Abnahme offen

# K1-120, Vorschlag vom 31.12., Chef-Abnahme offen
const PFEILE_AUF := {"de": "%d Pfeile aufgesammelt.", "en": "%d arrows recovered."}
const PFEIL_AUF := {"de": "1 Pfeil aufgesammelt.", "en": "1 arrow recovered."}
static func pfeile_text(n: int) -> String: return Sprache.t(PFEIL_AUF) if n == 1 else Sprache.t(PFEILE_AUF) % n
const BOLZEN_AUF := {"de": "%d Bolzen aufgesammelt.", "en": "%d bolts recovered."}   # K1-121
const BOLZEN_AUF_1 := {"de": "1 Bolzen aufgesammelt.", "en": "1 bolt recovered."}
static func bolzen_text(n: int) -> String: return Sprache.t(BOLZEN_AUF_1) if n == 1 else Sprache.t(BOLZEN_AUF) % n
## K1-167 (Chef 👍 454514541): [n] Wurfmesser nach Niederlage oder Flucht verloren
static func messer_weg(n: int) -> Dictionary: return {"de": "%d Wurfmesser verloren." % n, "en": "1 throwing knife lost." if n == 1 else "%d throwing knives lost." % n}
## K1-121: was nach dem Sieg wieder da ist ([wieder]: Art -> Zahl, Pfeile.zurueck), Pfeile und Bolzen je in einer Zeile
static func aufgesammelt(wieder: Dictionary) -> String:
	var aus := PackedStringArray()
	var p := Pfeile.summe(wieder, "Bogen")
	var b := Pfeile.summe(wieder, "Armbrust")
	if p > 0: aus.append(pfeile_text(p))
	if b > 0: aus.append(bolzen_text(b))
	return "\n".join(aus)

static func mit_anzahl(id: String, n: int) -> String: return name(id) + (" ×%d" % n if n > 1 else "")

# Game.Sold.name: ein Ding mit Anzahl oder ein Stueck Ausruestung
static func verkauft_name(s: Dictionary) -> String:
	return Beute.name(s["ausruestung"]) if s.has("ausruestung") else mit_anzahl(String(s["ding"]), int(s["anzahl"]))

# Game.buy
func kaufe(z: Zustand, hw: BrsHeld, id: String, n: int = 1) -> String:
	var p := kaufpreis(hw, id, nachlass) * n
	if n < 1: return Sprache.u("nothing")
	if Pfeile.ist(id) and z.koecher_platz(Pfeile.gruppe_von(id)) < n * Pfeile.buendel(id): return Sprache.t(KOECHER_VOLL)
	if z.gold < p: return Sprache.u("notEnoughGold")
	z.gold -= p
	n *= Pfeile.buendel(id)
	z.dazu(id, n)
	z.uebe("Handeln")   # 471
	if Auftraege.merkt(z, VERKAUF): z.merke(Zustand.BW_GEKAUFT, id, z.gemerkt(Zustand.BW_GEKAUFT, id) + n)   # nach dem Ueben geprueft
	klang = "muenzen"
	return Sprache.u("bought", [mit_anzahl(id, n)])

# Game.sell: nur Verkaeufliches, nur was er hat
func verkaufe(z: Zustand, hw: BrsHeld, id: String, n: int = 1) -> String:
	if n < 1 or not verkaeuflich(id) or z.anzahl(id) < n: return Sprache.u("cannotSell")
	_zaehle_verkauf(z, id, n)
	z.weg(id, n)
	var p := verkaufspreis(hw, id) * n
	z.gold += p
	_verkauft({"ding": id, "anzahl": n, "preis": p})
	z.uebe("Handeln")   # 471
	klang = "muenzen"
	return Sprache.u("sold", [mit_anzahl(id, n)])

# Game.buyBack: zum erzielten Preis
func zurueck(z: Zustand, i: int) -> String:
	if i < 0 or i >= rueckkauf.size(): return Sprache.u("cannotSell")
	var s: Dictionary = rueckkauf[i]
	if z.gold < int(s["preis"]): return Sprache.u("notEnoughGold")
	z.gold -= int(s["preis"])
	if s.has("ausruestung"):
		z.beutel.append(s["ausruestung"])
		if Auftraege.merkt(z, VERKAUF): z.merke_stueck(int(s["ausruestung"].get("uid", 0)), true)
	else:
		z.dazu(String(s["ding"]), int(s["anzahl"]))
		if Auftraege.merkt(z, VERKAUF): z.merke(Zustand.BW_GEKAUFT, String(s["ding"]), z.gemerkt(Zustand.BW_GEKAUFT, String(s["ding"])) + int(s["anzahl"]))
	rueckkauf.remove_at(i)
	klang = "muenzen"
	return Sprache.u("bought", [verkauft_name(s)])

func _verkauft(s: Dictionary) -> void:
	rueckkauf.push_front(s)
	while rueckkauf.size() > RUECKKAUF: rueckkauf.pop_back()

# Bewaehrungsprobe „Handeln“ (Auftraege.zaehle, Art VERKAUF): jedes verkaufte Stueck zaehlt, Gekauftes nicht (Regel und Beispiele
# docs/STORY-LEHRMEISTER-K1.md, tests/bewaehrung_ausserhalb.gd). Vor Zustand.weg gerufen: der Verkauf verbraucht zuerst, was als
# gekauft gemerkt ist, nur der Rest zaehlt
const VERKAUF := "verkauf"
static func _zaehle_verkauf(z: Zustand, id: String, n: int) -> void:
	var gekauft := mini(n, z.gemerkt(Zustand.BW_GEKAUFT, id))
	z.merke(Zustand.BW_GEKAUFT, id, z.gemerkt(Zustand.BW_GEKAUFT, id) - gekauft)
	Auftraege.zaehle(z, VERKAUF, n - gekauft)

# ein Stueck Ausruestung ist verkauft: ein gekauftes zaehlt nicht und gilt danach nicht mehr als gemerkt
static func _zaehle_stueck(z: Zustand, g: Dictionary) -> void:
	var uid := int(g.get("uid", 0))
	if z.stueck_gekauft(uid): z.merke_stueck(uid, false)
	else: Auftraege.zaehle(z, VERKAUF, 1)

# ---------------------------------------------------------------- Ausruestung
# Game.shopGear: Thessas Ware ohne das schon Gekaufte; die Fackel geht nie aus (180)
static func ware(z: Zustand, hw: BrsHeld) -> Array:
	var satz := z.siege / 8
	return Beute.ladenware(hw, z.siege).filter(func(g): return Beute.stueck_an(g)).filter(func(g): return String(g["base"]) == "torch" or not z.laden_verkauft.has("%d:%d" % [satz, int(g["uid"])]))

static func kaufpreis_von(hw: BrsHeld, g: Dictionary, nachlass_ := 0.0) -> int: return buy_price(hw, Beute.preis(g), nachlass_)
static func verkaufspreis_von(hw: BrsHeld, g: Dictionary) -> int: return sell_price(hw, maxi(1, Beute.preis(g) / 4))
# 458.2a: Einzelstuecke haben im Katalog Preis 0 und bleiben beim Helden
static func ausruestung_verkaeuflich(g: Dictionary) -> bool: return g.get("unique") == null or Katalog.verkaeuflich(String(g["unique"]))

# Game.buyGear: in die Tasche, mit neuer Kennung
func kaufe_ausruestung(z: Zustand, hw: BrsHeld, g: Dictionary) -> String:
	var p := kaufpreis_von(hw, g, nachlass)
	if z.gold < p: return Sprache.u("notEnoughGold")
	z.gold -= p
	if String(g["base"]) != "torch": z.laden_verkauft["%d:%d" % [z.siege / 8, int(g["uid"])]] = true
	var neu := g.duplicate(true)
	neu["uid"] = 0
	var eigen := z.ausruestung_dazu(neu)
	z.uebe("Handeln")   # 471
	if Auftraege.merkt(z, VERKAUF): z.merke_stueck(int(eigen["uid"]), true)   # nach dem Ueben geprueft
	klang = "muenzen"
	return Sprache.u("bought", [Beute.name(g)])

# Game.sellGear: Stueck [i] der Tasche
func verkaufe_ausruestung(z: Zustand, hw: BrsHeld, i: int) -> String:
	if i < 0 or i >= z.beutel.size(): return Sprache.u("cannotSell")
	var g: Dictionary = z.beutel[i]
	if not ausruestung_verkaeuflich(g): return Sprache.u("cannotSell")
	z.beutel.remove_at(i)
	_zaehle_stueck(z, g)
	var p := verkaufspreis_von(hw, g)
	z.gold += p
	_verkauft({"ausruestung": g, "anzahl": 1, "preis": p})
	z.uebe("Handeln")   # 471
	klang = "muenzen"
	return Sprache.u("sold", [Beute.name(g)])

# Viktor (Chef 11.12., 06:30): alles Gewaehlte auf einmal (Menue.gewaehlte: Vorraete als ganzer Stapel); ein Handel wie sellAllCommon.
# Nur Verkaeufliches; gibt {stueck, gold}
func verkaufe_alle(z: Zustand, hw: BrsHeld, schluessel: Array) -> Dictionary:
	var n := 0
	var gold := 0
	for e: Dictionary in Menue.gewaehlte(z, schluessel):
		if e.has("ausruestung"):
			var g: Dictionary = e["ausruestung"]
			if not ausruestung_verkaeuflich(g): continue
			var p := verkaufspreis_von(hw, g)
			z.beutel.erase(g)
			_zaehle_stueck(z, g)
			z.gold += p; gold += p; n += 1
			_verkauft({"ausruestung": g, "anzahl": 1, "preis": p})
		else:
			var id := String(e["ding"])
			var m := int(e["anzahl"])
			if not verkaeuflich(id): continue
			var p := verkaufspreis(hw, id) * m
			_zaehle_verkauf(z, id, m)
			z.weg(id, m)
			z.gold += p; gold += p; n += m
			_verkauft({"ding": id, "anzahl": m, "preis": p})
	if n > 0:
		z.uebe("Handeln")   # 471: ein Handel
		klang = "muenzen"
	return {"stueck": n, "gold": gold}

static func alle_text(n: int, gold: int, de: bool) -> String:
	return ("%s verkauft für %d Gold." if de else "Sold %s for %d gold.") % [Menue.gegenstaende_text(n, de), gold]

# Game.sellAllCommon: alles Gewoehnliche auf einmal; gibt die Zahl
func verkaufe_gewoehnliches(z: Zustand, hw: BrsHeld) -> int:
	var weg_ := z.beutel.filter(func(g): return String(g["rarity"]) == "COMMON" and ausruestung_verkaeuflich(g))
	for g in weg_:
		z.beutel.erase(g)
		_zaehle_stueck(z, g)
		z.gold += verkaufspreis_von(hw, g)
		_verkauft({"ausruestung": g, "anzahl": 1, "preis": verkaufspreis_von(hw, g)})
	if not weg_.is_empty():
		z.uebe("Handeln")   # 471: ein Handel
		klang = "muenzen"
	return weg_.size()

static func rezepte() -> Array:     # 161 Schritt 1: aus dem Gegenstandskatalog (Bezug herstellen bei Morwen), früher texte.json „rezepte“
	return Katalog.rezepte("Morwen")

static func bezahlbar(z: Zustand, r: Dictionary) -> bool:
	if z.gold < int(r["gold"]): return false
	for id in r["zutaten"]:
		if z.anzahl(String(id)) < int(r["zutaten"][id]): return false
	return true

# 525: wie oft das Rezept mit dem, was der Held hat, reicht
static func wie_oft(z: Zustand, r: Dictionary) -> int:
	var n := 1 << 30
	if int(r["gold"]) > 0: n = z.gold / int(r["gold"])
	for id in r["zutaten"]: n = mini(n, z.anzahl(String(id)) / maxi(1, int(r["zutaten"][id])))
	return n

# 525: was fuer einmal Brauen fehlt, „1× Heilkräuter, 3 Gold“; leer, wenn nichts fehlt
static func fehlt(z: Zustand, r: Dictionary) -> String:
	var teile: Array = []
	for id in r["zutaten"]:
		var d := int(r["zutaten"][id]) - z.anzahl(String(id))
		if d > 0: teile.append("%d× %s" % [d, name(String(id))])
	var g := int(r["gold"]) - z.gold
	if g > 0: teile.append(("%d Gold" if Sprache.aktiv() == "de" else "%d gold") % g)
	return ", ".join(teile)

# Recipe.cost: „2× Heilkräuter, 5 Gold“
static func kosten(r: Dictionary) -> String:
	var teile: Array = []
	for id in r["zutaten"]: teile.append("%d× %s" % [int(r["zutaten"][id]), name(String(id))])
	if int(r["gold"]) > 0: teile.append(("%d Gold" if Sprache.aktiv() == "de" else "%d gold") % int(r["gold"]))
	return ", ".join(teile)

# Game.brew: Zutaten und Gold weg, ein Trank; ein kluger Held holt manchmal einen zweiten heraus (Perks.extraBrewChance).
# wurf: Zufallszahl 0..1 (Dice.chance), im Test fest
func braue(z: Zustand, hw: BrsHeld, r: Dictionary, wurf: float = randf()) -> String:
	if not bezahlbar(z, r): return Sprache.l("missing")
	for id in r["zutaten"]: z.weg(String(id), int(r["zutaten"][id]))
	z.gold -= int(r["gold"])
	var aus := String(r["ergebnis"])
	z.dazu(aus)
	klang = "brauen"
	if wurf < brau_chance(hw):
		z.dazu(aus)
		return Sprache.l("brewedTwo", [name(aus)])
	return Sprache.l("brewed", [name(aus)])

# ---------------------------------------------------------------- K1-051 (966, Chef 11.11., 15:58 „mit Ring“): der Held braut selbst an
# Morwens Kessel, fuer den ganzen Sud ein Ring hinein und einer hinaus (bratring.gd, K1-140); Texte 972 (STORY-K1-FERTIGKEITEN.md), Zahlen werte.json „welt“ „sud“
const SUD_KNOPF := {"de": "Brauen (Alchemie)", "en": "Brew (Alchemy)"}   # [972.brauen.knopf]
const SUD_LASSEN := {"de": "Brauen lassen", "en": "Have it brewed"}   # [975.brauen.lassen]
const SUD_GUT := [   # [972.brauen.gut]
	["Der Sud wird klar und dunkel. Du füllst ab: {0}.", "The brew turns clear and dark. You bottle it: {0}."],
	["Gerade genug Hitze. Morwen nickt: {0}.", "Just enough heat. Morwen nods: {0}."],
	["Du ziehst den Kessel vom Feuer, bevor er kocht: {0}.", "You pull the cauldron off the fire before it boils: {0}."]]
const SUD_ZWEI := [["Mit deinem Wissen reicht es für einen zweiten: {0}.", "Your know-how stretches it to a second one: {0}."]]   # [972.brauen.zwei]
const SUD_VERDORBEN := [   # [972.brauen.verdorben]
	["Zu heiß. Der Sud wird braun und stinkt. Alles ist hin.", "Too hot. The brew turns brown and stinks. It's all ruined."],
	["Es schäumt über und zischt ins Feuer. Nichts zu retten.", "It foams over and hisses into the fire. Nothing to save."],
	["Morwen schüttelt den Kopf. „Verkocht. Das kippst du weg, nicht in dich hinein.“", "Morwen shakes her head. “Boiled away. You pour that out, not down your throat.”"]]
const SUD_LEICHT := [["Das geht dir leicht von der Hand: {0}.", "It comes easily to you: {0}."]]   # [972.brauen.leicht]

static func sud_werte() -> Dictionary: return _wl()["sud"]
static func sud_rezept(r: Dictionary) -> Dictionary: return sud_werte()["rezepte"][String(r["ergebnis"])]
## liegt das Rezept unter dem Rang des Helden? Dann ohne Ring und fast ohne Uebung (wie Rast.braet_leicht)
static func sud_leicht(hw: BrsHeld, r: Dictionary) -> bool: return BrsFertigkeit.rang(hw.fertigkeit("Alchemie")) > int(sud_rezept(r)["rang"])
## K1-140: die Ringe eines Suds, abwechselnd hinein und hinaus (bratring.gd lauf)
static func sud_ring(hw: BrsHeld) -> Array:
	var r := []
	for i in int(sud_werte()["ringe"]): r.append(float(sud_werte()["ring_ms"]) + float(sud_werte()["ring_je_alchemie"]) * hw.fertigkeit("Alchemie"))
	return r
static func sud_fenster(hw: BrsHeld) -> float: return float(sud_werte()["fenster_ms"]) + float(sud_werte()["fenster_je_alchemie"]) * hw.fertigkeit("Alchemie")
## Guete des Suds: [gut] die Antwort des Rings, [neben_ms] so weit lag der Tipp neben seinem Schluss
static func sud_guete(gut: bool, neben_ms: float) -> String:
	return "daneben" if not gut else ("perfekt" if absf(neben_ms) <= float(sud_werte()["perfekt_ms"]) else "gut")

## Ausgang des eigenen Suds von [n] Traenken, [guete] perfekt, gut, daneben oder leicht (ohne Ring). Daneben sind alle Zutaten des Suds
## weg (972 „Alles ist hin“), das Gold bleibt; Uebung einmal je Sud, nur wenn er gelingt
func braue_selbst(z: Zustand, hw: BrsHeld, r: Dictionary, n: int, guete: String, wurf: Callable = func(): return randf()) -> String:
	n = mini(n, wie_oft(z, r))
	if n < 1: return Sprache.l("missing")
	for id in r["zutaten"]: z.weg(String(id), int(r["zutaten"][id]) * n)
	if guete == "daneben": return Rast._wortlaut(z, "972.brauen.verdorben", SUD_VERDORBEN)
	z.gold -= int(r["gold"]) * n
	var chance := brau_chance(hw) + (float(sud_werte()["perfekt_zweiter"]) if guete == "perfekt" else 0.0)
	var m := n
	for i in n: m += 1 if float(wurf.call()) < chance else 0
	var aus := String(r["ergebnis"])
	z.dazu(aus, m)
	var leicht := guete == "leicht"
	z.uebe("Alchemie", float(sud_rezept(r)["uebung"]) * (float(BrsFertigkeit.u()["leicht_min"]) if leicht else 1.0))
	var t := Rast._wortlaut(z, "972.brauen.leicht", SUD_LEICHT) if leicht else (
		Rast._wortlaut(z, "972.brauen.zwei", SUD_ZWEI) if n == 1 and m == 2 else Rast._wortlaut(z, "972.brauen.gut", SUD_GUT))
	var auf := z.fert_notiz()
	return t.replace("{0}", mit_anzahl(aus, m)) + ("\n" + auf if auf != "" else "")

# 525 (Sokrates 04.11.: „×1, ×5, so viele wie möglich“): n-mal brauen; die Meldung nennt, was herauskam („Morwen braut dir: Heiltrank ×3.“)
func braue_mehr(z: Zustand, hw: BrsHeld, r: Dictionary, n: int, wurf: Callable = func(): return randf()) -> String:
	n = mini(n, wie_oft(z, r))
	if n < 1: return Sprache.l("missing")
	if n == 1: return braue(z, hw, r, float(wurf.call()))
	var aus := String(r["ergebnis"])
	var vorher := z.anzahl(aus)
	for i in n: braue(z, hw, r, float(wurf.call()))
	return Sprache.l("brewed", [mit_anzahl(aus, z.anzahl(aus) - vorher)])
