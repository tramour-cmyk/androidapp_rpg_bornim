class_name Sprache
# 390 (Englisch): Sprache wie im alten Spiel (GameViewModel.lang): gespeicherte Wahl, sonst Deutsch nur auf deutschem Geraet.
# Texte kommen als {de, en} aus karten.json (Orte, Schilder, Gespraeche) und texte.json (Oberflaeche, TextExport.kt, Schluessel
# wie die Felder in Ui); Platzhalter {0}, {1} wie T.f.

const DATEI := "user://einstellungen.cfg"
static var lang := ""
static var ui := {}
static var texte := {}

static func aktiv() -> String:
	if lang == "":
		var c := ConfigFile.new()
		var gespeichert := String(c.get_value("spiel", "sprache", "")) if c.load(DATEI) == OK else ""
		lang = waehle(gespeichert, OS.get_locale_language(), OS.get_cmdline_args(), OS.get_cmdline_user_args(), Engine.get_write_movie_path())
	return lang

# 2089 (Dorffilm 458.3 am Schlagbaum englisch): ein Testlauf (-s-Skript oder Film) ist deutsch, ausser --sprache=en; sonst (Handy)
# wie 390: gespeicherte Wahl, sonst Deutsch nur auf deutschem Geraet
static func waehle(gespeichert: String, geraet: String, args: PackedStringArray, user_args: PackedStringArray, film: String) -> String:
	for a in user_args:
		if a == "--sprache=de" or a == "--sprache=en": return a.substr(10)
	if args.has("-s") or args.has("--script") or film != "": return "de"
	if gespeichert == "de" or gespeichert == "en": return gespeichert
	return "de" if geraet == "de" else "en"

static func setze(l: String) -> void:
	lang = l
	var c := ConfigFile.new()
	c.load(DATEI)
	c.set_value("spiel", "sprache", l)
	c.save(DATEI)

static func wechsle() -> void: setze("en" if aktiv() == "de" else "de")

# ein Text {de, en} in der aktiven Sprache; fehlt sie, Deutsch
static func t(text) -> String:
	if text is Dictionary: return String(text.get(aktiv(), text.get("de", "")))
	return String(text) if text != null else ""

# Text der Oberflaeche nach Schluessel (Ui.newGame -> "newGame"), Platzhalter der Reihe nach
static func u(schluessel: String, werte: Array = []) -> String:
	lade()
	var s := t(ui.get(schluessel, schluessel))
	for i in werte.size(): s = s.replace("{%d}" % i, str(werte[i]))
	return s

# 390 (Rast): Text der Rast nach Schluessel (Resting.shortRested -> "shortRested"), Platzhalter wie u
static func r(schluessel: String, werte: Array = []) -> String:
	lade()
	var s := t(texte.get("rast", {}).get(schluessel, schluessel))
	for i in werte.size(): s = s.replace("{%d}" % i, str(werte[i]))
	return s

# 390 (Laden): Morwens Saetze beim Brauen (Game.Msgs brewed, brewedTwo, missing)
static func l(schluessel: String, werte: Array = []) -> String:
	lade()
	var s := t(texte.get("laden", {}).get(schluessel, schluessel))
	for i in werte.size(): s = s.replace("{%d}" % i, str(werte[i]))
	return s

# Name eines Dings fuer "Erhalten: …" wie Game.runQueue (Cmd.Give): Einzelstueck mit Seltenheit, sonst Anzahl und Name
static func ding(id: String, anzahl: int = 1) -> String:
	lade()
	var e: Dictionary = texte.get("einzelstuecke", {})
	var ez := Beute.einzelstueck(id)     # 870.6: Einzelstueck nach dem BRS, Name aus dem Gegenstandskatalog
	if not ez.is_empty():
		return "%s (%s)" % [t(Katalog.eintrag(id).get("name", e.get(id, {}).get("name", id))), t(BrsHeld.daten()["seltenheiten"][String(ez["seltenheit"])]["name"])]
	if e.has(id): return "%s (%s)" % [t(e[id]["name"]), t(e[id]["seltenheit"])]
	var d: Dictionary = texte.get("dinge", {})
	return ("%d× " % anzahl if anzahl > 1 else "") + (t(d[id]["name"]) if d.has(id) else id)

# 870.6 (Homer 870.15, STORY-BRS-OBERFLAECHE.md „Gegenstände“): Namen und Texte der Dinge ohne Würfel; die Kurzangabe nennt die Zahl
# aus den Regelwerten (werte.json „welt“ „heilung“) bzw. die Schadensart, nie einen Würfel. 161 Schritt 1: Name, Text (info), Art,
# Seltenheit, Kurzangabe stehen im Gegenstandskatalog (Feld „ding“, Folge wie früher texte.json „dinge“ und Konstante DINGE)
static func dinge_brs(d: Dictionary) -> void:
	var k: Dictionary = Katalog.lade()
	var ids: Array = k.keys().filter(func(id): return k[id].get("ding") is Dictionary)
	ids.sort_custom(func(a, b): return int(k[a].ding.get("folge", 0)) < int(k[b].ding.get("folge", 0)))
	for id in ids:
		var g: Dictionary = k[id]
		var e := {"name": g.get("name", {}), "info": g.get("text") if g.get("text") is Dictionary else {"de": "", "en": ""},
			"preis": Katalog.preis(id), "art": String(g.ding.get("art", "")), "seltenheit": String(g.ding.get("seltenheit", "COMMON"))}
		for x in ["kurz", "heilt_leiden"]:
			if g.ding.has(x): e[x] = g.ding[x]
		d[id] = e
	var heil = BrsHeld.welt().get("heilung", {})
	for id in d:
		if heil.has(id) and d[id].has("kurz"): d[id]["kurz"] = {"de": "heilt %d" % int(heil[id]), "en": "heals %d" % int(heil[id])}

static func lade() -> void:
	if texte.is_empty() and FileAccess.file_exists("res://daten/texte.json"):
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://daten/texte.json"))
		if j is Dictionary:
			texte = j   # 870.13: Wörter nach dem BRS stehen in texte.json selbst (Homer 870.15, STORY-BRS-OBERFLAECHE.md)
			texte["dinge"] = {}
			dinge_brs(texte["dinge"])
			ui = texte.get("ui", {})
	if texte.is_empty(): push_warning("390: daten/texte.json fehlt (eingecheckt seit 870.9)")
