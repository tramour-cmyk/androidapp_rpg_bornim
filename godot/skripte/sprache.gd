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
# aus den Regelwerten (werte.json „welt“ „heilung“) bzw. die Schadensart, nie einen Würfel
const DINGE := {
	"potion": {"name": {"de": "Heiltrank", "en": "Healing Potion"}},
	"greater_potion": {"name": {"de": "Großer Heiltrank", "en": "Great Healing Potion"},
		"info": {"de": "Stärker als der einfache Heiltrank. Wirkt sofort, auch im Kampf.", "en": "Stronger than the plain healing potion. Works at once, also in battle."}},
	"superior_potion": {"name": {"de": "Kostbarer Heiltrank", "en": "Precious Healing Potion"}},
	"alchemist_fire": {"name": {"de": "Brandflasche", "en": "Firebottle"}, "info": {"de": "Wurfmittel. Feuer, setzt den Gegner in Brand.", "en": "Thrown. Fire; sets the foe ablaze."},
		"kurz": {"de": "Feuer", "en": "Fire"}},
	"holy_water": {"info": {"de": "Wurfmittel. Licht; wirkt nur gegen Untote, dort aber hart.", "en": "Thrown. Light; harms only the undead, but hard."},
		"kurz": {"de": "Licht", "en": "Light"}},
	# 870.6 (Sokrates 01:59, LISTE-BESTIARIUM.md: Beute der Riesenspinne, Gegenwirkung Feuer): Preis werte.json „wirtschaft“ „preise“;
	# der Satz zum Ding fehlt noch (Vorgang an Homer), bis dahin leer
	"spider_silk": {"name": {"de": "Spinnseide", "en": "Spider Silk"}, "info": {"de": "", "en": ""}, "preis": 20, "art": "INGREDIENT", "seltenheit": "COMMON"},
	# 2.9 (Chef 07.12.: Ja zum Entwurf STORY-AUSRUESTUNG.md [2.9.beutel.name], [2.9.beutel.text]): Beute von Grimmzahn; Selten (Chef 07.12. ueber Sokrates 11:28)
	"bottomless_bag": {"name": {"de": "Nimmersatt-Beutel", "en": "Bottomless Bag"}, "info": {"de": "Ein Beutel aus dunklem Leder, der nie voll wird. Wer ihn genäht hat, hat es keinem verraten.", "en": "A bag of dark leather that never fills. Whoever stitched it told no one how."}, "preis": 0, "art": "KEY", "seltenheit": "RARE"},
	# 3.5 (Chef 07.12.: Ja zum Entwurf [3.5.set.name], [3.5.set.text]): Reparaturset bei Thessa, Preis im Gegenstandskatalog
	"repair_kit": {"name": {"de": "Reparaturset", "en": "Repair Kit"}, "info": {"de": "Draht, Nieten, ein Fetzen Leder und ein kleiner Hammer. Hält, bis du bei einem richtigen Handwerker bist.", "en": "Wire, rivets, a scrap of leather and a small hammer. It holds until you reach a proper craftsman."}, "art": "REPAIR", "seltenheit": "COMMON"},
	"roast_meat": {"info": {"de": "Stärkt für den nächsten Kampf: du triffst leichter und schlägst härter.", "en": "Fortifies you for the next battle: you land blows more easily and hit harder."}},
}

static func dinge_brs(d: Dictionary) -> void:
	for id in DINGE:
		if not d.has(id) and DINGE[id].has("art"): d[id] = {}
		if d.has(id):
			for k in DINGE[id]: d[id][k] = DINGE[id][k]
	var heil = BrsHeld.welt().get("heilung", {})
	for id in d:
		if heil.has(id) and d[id].has("kurz"): d[id]["kurz"] = {"de": "heilt %d" % int(heil[id]), "en": "heals %d" % int(heil[id])}

static func lade() -> void:
	if texte.is_empty() and FileAccess.file_exists("res://daten/texte.json"):
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://daten/texte.json"))
		if j is Dictionary:
			texte = j   # 870.13: Wörter nach dem BRS stehen in texte.json selbst (Homer 870.15, STORY-BRS-OBERFLAECHE.md)
			dinge_brs(texte.get("dinge", {}))
			ui = texte.get("ui", {})
	if texte.is_empty(): push_warning("390: daten/texte.json fehlt (eingecheckt seit 870.9)")
