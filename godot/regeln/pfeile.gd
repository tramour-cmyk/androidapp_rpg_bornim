class_name Pfeile
extends RefCounted
# K1-120 (Chef 30.12., 18:02 bis 18:57): Pfeile werden gezählt und können ausgehen. Fünf Arten als Daten: Zahlen in werte.json
# „pfeile“, Namen und Preis des Bündels im Gegenstandskatalog (art „munition“). Kein eigenes Treffersystem: die Art ändert nur Faktoren
# desselben Schusses (mars.gd _brs_waffe, kerbe.gd held_schlag) und gibt nach dem Treffer einen vorhandenen Zustand. Jede Art nennt
# ihre Waffengruppe: ein Pfeil passt nie zur Armbrust. Gegenprobe: tests/pfeile.gd

static func w() -> Dictionary: return Brs.lade()["pfeile"]
static func arten() -> Array: return (w()["arten"] as Dictionary).keys()
static func ist(id: String) -> bool: return (w()["arten"] as Dictionary).has(id)
static func art(id: String) -> Dictionary: return w()["arten"].get(id, {})
static func hoechstens() -> int: return int(w()["hoechstens"])

## braucht die Waffengruppe [gruppe] Munition, die gezählt wird?
static func braucht(gruppe: String) -> bool:
	return arten().any(func(id: String) -> bool: return passt(id, gruppe))

static func passt(id: String, gruppe: String) -> bool: return String(art(id).get("gruppe", "")) == gruppe

## wie viele Stück aus [vorrat] zu [gruppe] passen
static func summe(vorrat: Dictionary, gruppe: String) -> int:
	var n := 0
	for id: String in vorrat:
		if passt(id, gruppe): n += int(vorrat[id])
	return n

## die Art, die von [vorrat] geschossen wird: die gewählte [wahl], solange sie reicht, sonst die nächste der Folge „ersatz“; "" ohne
static func aktuelle(vorrat: Dictionary, wahl: String, gruppe: String) -> String:
	for id: String in [wahl] + (w()["ersatz"] as Array):
		if passt(id, gruppe) and int(vorrat.get(id, 0)) > 0: return id
	return ""

## K1-135: die Arten in [vorrat], die zu [gruppe] passen und von denen noch etwas da ist, in der Folge der Daten
static func vorhanden(vorrat: Dictionary, gruppe: String) -> Array:
	return arten().filter(func(id: String) -> bool: return passt(id, gruppe) and int(vorrat.get(id, 0)) > 0)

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
