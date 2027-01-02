class_name Pfeile
extends RefCounted
# K1-120 (Chef 30.12., 18:02 bis 18:57): Pfeile werden gezählt und können ausgehen. Fünf Arten als Daten: Zahlen in werte.json
# „pfeile“, Namen und Preis des Bündels im Gegenstandskatalog (art „munition“). Kein eigenes Treffersystem: die Art ändert nur Faktoren
# desselben Schusses (mars.gd _brs_waffe, kerbe.gd held_schlag) und gibt nach dem Treffer einen vorhandenen Zustand. Jede Art nennt
# ihre Waffengruppe: ein Pfeil passt nie zur Armbrust. Gegenprobe: tests/pfeile.gd
# K1-121 (Chef 30.12., 18:50 und 18:56: getrennt kaufen und verwalten): Bolzen sind weitere Einträge derselben Daten für die Gruppe
# Armbrust; „wie“ nennt den Pfeil, dessen Zahlen gelten. Gegenprobe: tests/bolzen_k1_121.gd

static func w() -> Dictionary: return Brs.lade()["pfeile"]
static func alle() -> Array: return (w()["arten"] as Dictionary).keys()
## die Arten für die Waffengruppe [gruppe] in der Folge der Daten, ohne Angabe die Pfeile
static func arten(gruppe := "Bogen") -> Array: return alle().filter(func(id: String) -> bool: return passt(id, gruppe))
## die Waffengruppen, die Munition zählen, in der Folge der Daten
static func gruppen() -> Array:
	var out := []
	for id: String in alle():
		if not gruppe_von(id) in out: out.append(gruppe_von(id))
	return out
static func ist(id: String) -> bool: return (w()["arten"] as Dictionary).has(id)
## die Regel der Art [id]; was ein Bolzen nicht selbst nennt, gilt wie bei seinem Pfeil
static func art(id: String) -> Dictionary:
	var a: Dictionary = w()["arten"].get(id, {})
	return a.merged(w()["arten"][a["wie"]]) if a.has("wie") else a
static func gruppe_von(id: String) -> String: return String((w()["arten"] as Dictionary).get(id, {}).get("gruppe", ""))
## dieselbe Art für die Waffengruppe [gruppe]: zum Holzpfeil der Holzbolzen; "" ohne
static func fuer(id: String, gruppe: String) -> String:
	for a: String in arten(gruppe):
		if a == id or String(w()["arten"][a].get("wie", "")) == id: return a
	return ""
static func hoechstens() -> int: return int(w()["hoechstens"])

## braucht die Waffengruppe [gruppe] Munition, die gezählt wird?
static func braucht(gruppe: String) -> bool:
	return not arten(gruppe).is_empty()

static func passt(id: String, gruppe: String) -> bool: return ist(id) and gruppe_von(id) == gruppe

## wie viele Stück aus [vorrat] zu [gruppe] passen
static func summe(vorrat: Dictionary, gruppe: String) -> int:
	var n := 0
	for id: String in vorrat:
		if passt(id, gruppe): n += int(vorrat[id])
	return n

## K1-121: [wahl] sind die gewählten Arten, je Waffengruppe höchstens eine, mit Komma getrennt („arrow_steel,bolt_wood“); jede Art in
## [neu] ersetzt nur die ihrer Gruppe
static func waehle(wahl: String, neu: String) -> String:
	var aus := Array(wahl.split(",", false))
	for id: String in neu.split(",", false):
		aus = aus.filter(func(a: String) -> bool: return gruppe_von(a) != gruppe_von(id)) + [id]
	return ",".join(PackedStringArray(aus))

## die Art, die von [vorrat] geschossen wird: die gewählte aus [wahl], solange sie reicht, sonst die nächste der Folge „ersatz“; "" ohne
static func aktuelle(vorrat: Dictionary, wahl: String, gruppe: String) -> String:
	for id: String in Array(wahl.split(",", false)) + (w()["ersatz"] as Array).map(func(a: String) -> String: return fuer(a, gruppe)):
		if passt(id, gruppe) and int(vorrat.get(id, 0)) > 0: return id
	return ""

## K1-135: die Arten in [vorrat], die zu [gruppe] passen und von denen noch etwas da ist, in der Folge der Daten
static func vorhanden(vorrat: Dictionary, gruppe: String) -> Array:
	return arten(gruppe).filter(func(id: String) -> bool: return int(vorrat.get(id, 0)) > 0)

## Anzeigename der Art aus dem Gegenstandskatalog, [lang] 0 deutsch, 1 englisch
static func anzeige(id: String, lang: int) -> String: return String(Katalog.eintrag(id)["name"][["de", "en"][lang]])

## was von [verschossen] nach dem Sieg wieder im Köcher landet: je Art der Anteil, aufgerundet; Gift und Brand nie
static func zurueck(verschossen: Dictionary) -> Dictionary:
	var out := {}
	for id: String in verschossen:
		var n := ceili(int(verschossen[id]) * float(w()["zurueck_anteil"])) if bool(art(id).get("zurueck", false)) else 0
		if n > 0: out[id] = n
	return out

## so viele Pfeile liegen in einem Bündel des Händlers (Preis im Gegenstandskatalog), bei allem anderen 1
static func buendel(id: String) -> int: return int(art(id).get("buendel", 1))

## so viele Pfeile schnitzt der Held mit Jagd [jagd] am Feuer: höchstens „hoechstens“ geschnitzte im Köcher, und nur, was noch hineinpasst
static func schnitzbar(jagd: int, hat: int, platz: int) -> int:
	var s: Dictionary = w()["schnitzen"]
	return maxi(0, mini(int(s["grund"]) + jagd / int(s["jagd_je"]), mini(int(s["hoechstens"]) - hat, platz)))

## Beute (werte.json „pfeile“ „beute“): was der Gegner [kennung] trägt, je Art [Chance, Anzahl]
static func beute(kennung: String) -> Dictionary: return w()["beute"].get(kennung, {})

## gebeugter Name für Sätze: [form] „keine“ („Keine {0} mehr“) oder „mit“ („Weiter mit {1}“), aus dem Gegenstandskatalog
static func name_form(id: String, form: String, lang: int) -> String:
	return String(Katalog.eintrag(id)["ding"][form][["de", "en"][lang]])
