class_name Schwierigkeit
# 39 (Release-Plan C7; Chef 16.10. „39.1 A, Build nach 38“, Chef 25.12.: Leicht 0,8, Schwer „Faktor 1,2 für alle“): Schwierigkeit je
# Held. Alle Zahlen stehen in werte.json „schwierigkeit“ (Stufen in fester Reihenfolge, Voreinstellung, je Stufe gegner_leben,
# gegner_schaden, ziel_sofort_gold), die Texte in texte.json „schwierigkeit“ (STORY-BLENDE.md 39.2). Die Wahl liegt im Spielstand
# (zustand.gd schwierigkeit; leer: nie gewählt). Der Kampf nimmt die Stufe beim Aufruf (aufruf.gd, trage) und behält sie (mars.gd).
# Nicht betroffen: Ring, Erfahrung, Beute, Tempo der Bewegungen, Goldverlust, Verschleiß.

static func block() -> Dictionary:
	var s: Variant = Brs.lade().get("schwierigkeit", {})
	return s if s is Dictionary else {}

## die gültige Stufe zur Wahl [wahl] des Spielstands; leer oder unbekannt: die Voreinstellung
static func stufe(wahl: String) -> String:
	var s := block()
	return wahl if (s.get("stufen", {}) as Dictionary).has(wahl) else String(s.get("voreinstellung", ""))

## Werte der Stufe zur Wahl [wahl] (gegner_leben, gegner_schaden, ziel_sofort_gold); leer ohne Block
static func werte(wahl: String) -> Dictionary:
	var w: Variant = (block().get("stufen", {}) as Dictionary).get(stufe(wahl), {})
	return w if w is Dictionary else {}

## die Stufe nach [wahl] in der Reihenfolge der Daten, nach der letzten wieder die erste
static func weiter(wahl: String) -> String:
	var r: Array = block().get("reihenfolge", [])
	return stufe(wahl) if r.is_empty() else String(r[(r.find(stufe(wahl)) + 1) % r.size()])

## Werte [b] eines Gegners für den Kampf auf der Stufe [wahl]: Leben und Schaden mal dem Faktor der Stufe, alles andere gleich.
## Ein Faktor von eins lässt den Wert, wie er ist; [b] selbst (die Tabelle) bleibt unberührt
static func gegner(b: Dictionary, wahl: String) -> Dictionary:
	var f := werte(wahl)
	if b.is_empty() or f.is_empty():
		return b
	var r := b.duplicate()
	var fl := float(f.get("gegner_leben", 1.0))
	var fs := float(f.get("gegner_schaden", 1.0))
	if r.has("leben") and not is_equal_approx(fl, 1.0):
		r["leben"] = maxi(1, Brs.runde(float(r["leben"]) * fl))
	if r.has("schaden") and not is_equal_approx(fs, 1.0):
		r["schaden"] = float(r["schaden"]) * fs
	return r

## die Gegner [foes] (Mars.Fighter) tragen die Stufe [wahl] des Helden in den Kampf: der Kampf liest sie beim Bau (Mars._init) und
## rechnet Leben und Schaden aller Gegner danach. Jeder bekommt sein eigenes Wörterbuch, die Tabelle bleibt unberührt.
## Leer: nichts, der Kampf rechnet mit der Voreinstellung
static func trage(foes: Array, wahl: String) -> void:
	if wahl == "":
		return
	for f: Variant in foes:
		if f.monster != null:
			f.monster = (f.monster as Dictionary).duplicate()
			f.monster["schwierigkeit"] = wahl

static func _texte() -> Dictionary:
	var t: Variant = Sprache.texte.get("schwierigkeit", {})
	return t if t is Dictionary else {}

## [39.2.name]
static func titel() -> String: return Sprache.t(_texte().get("name", ""))

## [39.2.stufen]: Name der Stufe zur Wahl [wahl]
static func name_stufe(wahl: String) -> String:
	return Sprache.t((_texte().get("stufen", {}) as Dictionary).get(stufe(wahl), stufe(wahl)))

## [39.2.leicht], [39.2.normal], [39.2.schwer]: der Satz zur Stufe; die Prozentzahlen kommen aus den Faktoren der Daten (Abstand des
## Faktors von eins), {0} Leben, {1} Schaden
static func satz(wahl: String) -> String:
	var w := werte(wahl)
	var s := Sprache.t(_texte().get(stufe(wahl), ""))
	var teile: Array[String] = ["gegner_leben", "gegner_schaden"]
	for i: int in teile.size():
		s = s.replace("{%d}" % i, str(absi(roundi((float(w.get(teile[i], 1.0)) - 1.0) * 100.0))))
	return s

## der Satz zur Stufe und darunter [39.2.immer]
static func erklaerung(wahl: String) -> String:
	return satz(wahl) + "\n\n" + Sprache.t(_texte().get("immer", ""))
