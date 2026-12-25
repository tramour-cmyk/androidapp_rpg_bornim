extends SceneTree
# 3.3 Ruf je Person (DESIGN-BRS.md 9; Regel fortschritt-und-handwerk.md 3; Chef 23.12. „B, wie in den Daten“ und „Nummer 4. Ja.“):
# Stufen aus den Daten, jeder abgegebene Auftrag hebt die Stufe bei seinem Geber um eins, Nachlass beim Kaufen bei Thessa und Morwen
# wie bei Borin (ein Wert), Verkaufen bleibt. Ohne Bild, Exit 0 oder 1.
# Aufruf: im Ordner godot mit -s res://tests/ruf_33.gd (vorher werte.json, held.json, texte.json, gegenstaende.json in daten/)

var fehler := 0

func pruefe(was: String, ist, soll) -> void:
	if (ist is float or soll is float) and absf(float(ist) - float(soll)) < 0.001: return
	if ist != soll:
		fehler += 1
		print("FALSCH ", was, ": ", ist, " statt ", soll)

## erster Laden-Befehl im Gespraech mit [wer]
func laden_befehl(wer: String, z: Zustand) -> Dictionary:
	for c: Dictionary in Geschichte.gespraech(wer, z):
		if String(c["art"]) == "laden": return c
	return {}

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	var w := Ansehen.w()
	pruefe("Stufen (Chef 23.12.: B)", w["stufen"], ["Fremd", "Bekannt", "Geschätzt", "Vertraut"])
	pruefe("je Auftrag eine Stufe (Chef 23.12.)", int(w["je_auftrag"]), 1)
	pruefe("Nachlass je Stufe", w["rabatt"], {"Fremd": 0.0, "Bekannt": 0.1, "Geschätzt": 0.2, "Vertraut": 0.3})
	# Aufstieg: nur bei dem, dessen Auftrag abgegeben ist
	var z := Zustand.new()
	for wer in ["thessa", "gwenna", "borin", "morwen", "jorin"]: pruefe("anfangs Fremd: " + wer, Ansehen.stufe(z, wer), "Fremd")
	pruefe("ohne Spielstand Fremd", Ansehen.stufe(null, "borin"), "Fremd")
	z.setze("job_tusks")   # angenommen, nicht abgegeben
	pruefe("angenommen zaehlt nicht", Ansehen.stufe(z, "borin"), "Fremd")
	z.setze("job_tusks_done")
	pruefe("Borin nach Hauer: Bekannt", Ansehen.stufe(z, "borin"), "Bekannt")
	pruefe("Thessa bleibt Fremd", Ansehen.stufe(z, "thessa"), "Fremd")
	pruefe("Nachlass Borin", Ansehen.rabatt(z, "borin"), 0.1)
	pruefe("Nachlass Thessa", Ansehen.rabatt(z, "thessa"), 0.0)
	pruefe("Obergrenze", Ansehen.stufe_zu(99), "Vertraut")
	pruefe("unter null", Ansehen.stufe_zu(-1), "Fremd")
	# Haendler: das Gespraech nennt, wer verkauft
	pruefe("Thessa: Laden nennt sie", String(laden_befehl("thessa", z).get("wer", "")), "thessa")
	pruefe("Morwen: Laden nennt sie", String(laden_befehl("morwen", z).get("wer", "")), "morwen")
	# Preis beim Haendler vorher | nachher (Handeln 0), Verkaufen bleibt
	var h := BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	h.geuebt = {"Handeln": 0}
	var vorher := Laden.new(["potion"], false, Ansehen.rabatt(z, "thessa"))
	pruefe("Thessa Fremd: Listenpreis", Laden.kaufpreis(h, "potion", vorher.nachlass), Laden.preis("potion"))
	z.setze("job_pelts_done")
	var nachher := Laden.new(["potion"], false, Ansehen.rabatt(z, "thessa"))
	var soll := roundi(Laden.preis("potion") * (1.0 - 0.1))
	pruefe("Thessa Bekannt: 10 % weniger", Laden.kaufpreis(h, "potion", nachher.nachlass), soll)
	pruefe("Verkaufen bleibt", Laden.verkaufspreis(h, "potion"), Laden.sell_price(h, Laden.preis("potion") / 2))
	var schwert := {"uid": 1, "base": "longsword", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null}
	pruefe("Ausruestung 10 % weniger", Laden.kaufpreis_von(h, schwert, nachher.nachlass), roundi(Beute.preis(schwert) * (1.0 - 0.1)))
	z.gold = 100
	nachher.kaufe(z, h, "potion")
	pruefe("Kauf zieht den Ruf-Preis ab", z.gold, 100 - soll)
	pruefe("kann kaufen mit Nachlass", Laden.kann_kaufen(z, h, "potion", nachher.nachlass), z.gold / soll)
	var m := Zustand.new()
	m.setze("job_glands_done")
	pruefe("Morwen nach Giftdruesen: Bekannt", Ansehen.stufe(m, "morwen"), "Bekannt")
	print("RUF33 %d Fehler" % fehler)
	quit(1 if fehler else 0)
