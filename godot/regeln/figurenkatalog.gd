class_name FigurenKatalog
extends RefCounted
# 4.4.2 Figurenkatalog (Profil Kataloge; Chef 09.12., 19:31: „dass die alle konsolidiert an einer Stelle stehen mit allen
# relevanten Informationen“): liest daten/figuren.json, das tools/figuren.py --katalog im Bau aus den Quellen erzeugt
# (Schritt „Karten und Texte“). Zwei Reiter, „monster“ und „leute“; je Figur Name, Gebiet, Werte, Schwächen, Stärken, Modell,
# Stimme, Hintergrund. Für das Bestiarium (Chef 10.12., 11:58, 12:38): nach Gebiet in der Reihenfolge der Karten, darin
# alphabetisch nach dem Eigennamen, damit man findet, ohne lange zu scrollen. Eine Figur steht unter dem Gebiet, in dem man ihr zuerst begegnet.
const DATEI := "res://daten/figuren.json"
const REITER := ["monster", "leute"]   # Reiter des Bestiariums; dazu „dorftiere“ (Chef 10.12., 12:59), dort nicht gezeigt

static var _daten: Variant = null


static func daten() -> Dictionary:
	if _daten == null:
		_daten = JSON.parse_string(FileAccess.get_file_as_string(DATEI)) if FileAccess.file_exists(DATEI) else {}
		if not _daten is Dictionary:
			_daten = {}
	return _daten


## Alle Figuren eines Reiters: Kennung -> Eintrag
static func figuren(reiter: String) -> Dictionary:
	var r: Variant = daten().get("reiter", {}).get(reiter, {})
	return r if r is Dictionary else {}


static func figur(reiter: String, kennung: String) -> Dictionary:
	var f: Variant = figuren(reiter).get(kennung, {})
	return f if f is Dictionary else {}


## sprache: 0 Deutsch, 1 Englisch
static func name(reiter: String, kennung: String, sprache := 0) -> String:
	return String(figur(reiter, kennung).get("name", {}).get(["de", "en"][sprache], kennung))


## Wonach sortiert wird: der Eigenname ohne Titel (Lyra statt Schwester Lyra; Sokrates 10.12., 13:05), sonst der Name
static func sortname(reiter: String, kennung: String, sprache := 0) -> String:
	var s := String(figur(reiter, kennung).get("sortname", ""))
	return s if s != "" else name(reiter, kennung, sprache)


static func gebiet_name(gebiet: String, sprache := 0) -> String:
	for g: Dictionary in daten().get("gebiete", []):
		if g.id == gebiet:
			return String(g[["de", "en"][sprache]])
	return gebiet


## Hintergrund einer Figur (freigegebener Spieltext), leer, wenn es keinen gibt
static func hintergrund(reiter: String, kennung: String, sprache := 0) -> String:
	var h: Variant = figur(reiter, kennung).get("hintergrund", {})
	return String(h.get(["de", "en"][sprache], "")) if h is Dictionary else ""


## Bestiarium: [{gebiet, name, figuren: [Kennung …]}] in der Reihenfolge der Karten, darin alphabetisch nach dem Namen
## in der gewählten Sprache; Gebiete ohne Figur fehlen
static func nach_gebiet(reiter: String, sprache := 0) -> Array:
	var alle := figuren(reiter)
	var aus: Array = []
	for g: Dictionary in daten().get("gebiete", []):
		var ids := alle.keys().filter(func(k: Variant) -> bool: return alle[k].get("gebiet", "") == g.id)
		if ids.is_empty():
			continue
		ids.sort_custom(func(a: Variant, b: Variant) -> bool: return _schluessel(sortname(reiter, a, sprache)) < _schluessel(sortname(reiter, b, sprache)))
		aus.append({"gebiet": g.id, "name": String(g[["de", "en"][sprache]]), "figuren": ids})
	return aus


## Sortierschlüssel: Umlaute wie ihr Grundbuchstabe (Ä wie A), ohne Groß und Klein und Bindestrich (DIN 5007)
static func _schluessel(s: String) -> String:
	var t := s.to_lower()
	for p: Array in [["ä", "a"], ["ö", "o"], ["ü", "u"], ["ß", "ss"], ["-", ""]]:
		t = t.replace(p[0], p[1])
	return t
