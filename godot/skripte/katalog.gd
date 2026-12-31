class_name Katalog
extends RefCounted
# 458.2: der Gegenstandskatalog (tools/gegenstaende/gegenstaende.json, im Bau nach daten/gegenstaende.json kopiert) ist die
# einzige Quelle fuer Stufe und Preis aller Gegenstaende: Grundformen der Ausruestung (Feld form, 161),
# Dinge im Laden (laden.gd) und Einzelstuecke. Preis 0 heisst unverkaeuflich (458.2a). Gegenprobe: tests/katalog_test.gd.

const DATEI := "res://daten/gegenstaende.json"

static var alle := {}                  # Kennung -> Eintrag

static func lade() -> Dictionary:
	if alle.is_empty():
		var j = JSON.parse_string(FileAccess.get_file_as_string(DATEI)) if FileAccess.file_exists(DATEI) else null
		if j is Dictionary:
			for g in j.get("gegenstaende", []): alle[String(g["id"])] = g
		else:
			push_error("458.2: %s fehlt oder ist kaputt" % DATEI)
	return alle

static func hat(id: String) -> bool: return lade().has(id)
static func eintrag(id: String) -> Dictionary: return lade().get(id, {})
# null im Katalog (noch offen) zaehlt wie 0: kein Preis, ab Stufe 1
static func preis(id: String) -> int:
	var p = eintrag(id).get("preis")
	return 0 if p == null else int(p)
static func stufe(id: String) -> int:
	var s = eintrag(id).get("stufe")
	return 1 if s == null else int(s)
static func verkaeuflich(id: String) -> bool: return preis(id) > 0
## 161 Schritt 1: Vorräte im Laden der Person [wo] (Katalog „bezug“ weg laden, wo; ohne Platz, also nicht anlegbar), in Katalogreihenfolge.
## Ausrüstung bei Thessa kommt wie bisher über Laden.ware (wechselnd), nicht über diese Liste.
static func laden(wo: String) -> Array:
	var out: Array = []
	for id in lade():
		var g: Dictionary = alle[id]
		if g.get("platz") == null and (g.get("bezug", []) as Array).any(func(b): return b.get("weg") == "laden" and b.get("wo") == wo):
			out.append(id)
	return out

## Ausrüstung, die bei der Person [wo] in jeder Ware liegt (Katalog „bezug“ weg laden, wo, immer), in Katalogreihenfolge
static func immer(wo: String) -> Array:
	return lade().keys().filter(func(id): return alle[id].get("platz") != null and (alle[id].get("bezug", []) as Array).any(
		func(b): return b.get("weg") == "laden" and b.get("wo") == wo and bool(b.get("immer", false))))

## Ausrüstung, die die Person [wo] mal führt und mal nicht (Bezug laden ohne „immer“): daraus würfelt der Laden (Beute.ladenformen)
static func wechselnd(wo: String) -> Array:
	return lade().keys().filter(func(id): return alle[id].get("platz") != null and (alle[id].get("bezug", []) as Array).any(
		func(b): return b.get("weg") == "laden" and b.get("wo") == wo and not bool(b.get("immer", false))))

## 161 Schritt 1: Rezepte eines Herstellers (Bezug „herstellen“ mit wo), in der Folge des Bezugs, wie früher texte.json „rezepte“:
## [{ergebnis, gold, zutaten}]
static func rezepte(wo: String) -> Array:
	var out: Array = []
	for id in lade():
		for b in (alle[id].get("bezug", []) as Array):
			if b.get("weg") == "herstellen" and b.get("wo") == wo and b.get("rezept") is Dictionary:
				out.append({"ergebnis": id, "gold": b.get("gold", 0), "zutaten": b["rezept"], "_folge": int(b.get("folge", 0))})
	out.sort_custom(func(a, b): return int(a["_folge"]) < int(b["_folge"]))
	for r in out: r.erase("_folge")
	return out

## 161 Schritt 1: was der Held im Kampf trinken oder werfen kann (Katalog „kampftasche“), Kennungen in der Folge der Tasche
static func kampftasche_folge() -> Array:
	var ids: Array = lade().keys().filter(func(id): return alle[id].get("kampftasche") is Dictionary)
	ids.sort_custom(func(a, b): return int(alle[a].kampftasche.get("folge", 0)) < int(alle[b].kampftasche.get("folge", 0)))
	return ids
static func kampftasche(id: String) -> Dictionary:
	var k = eintrag(id).get("kampftasche")
	return k if k is Dictionary else {}
