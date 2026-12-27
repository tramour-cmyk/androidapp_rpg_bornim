extends SceneTree
# Erfahrung nach einem Sieg (Fund Homer, Bello 27.12., 16:29): spiel.gd schrieb erst die Übung des Kampfs gut (Erfahrung aus
# Fertigkeitsaufstieg und bestandener Bewährungsprobe geht in den Stand der Heldenstufe) und ersetzte den Stand danach durch den
# Lohn, den lohn.gd aus dem Stand vor dem Kampf gerechnet hat: die Erfahrung der Fertigkeiten war weg.
# Der Test geht den Weg des Spiels (spiel.gd kampf_gutschreiben) mit einem Lohn, wie lohn.gd ihn rechnet (Kopie des Stands vor dem
# Kampf, Brs.gib_erfahrung „kampf“ mit dem Topf des Gebiets). Alle Zahlen aus werte.json.
# Aufruf: godot --headless --path godot -s res://tests/erfahrung_nach_sieg.gd   Maßgeblich ist die Zeile ERFAHRUNGNACHSIEG.

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FALSCH ", was)

func nah(a: float, b: float) -> bool: return absf(a - b) < 0.001

const FERT := "Einhänder"

## ein Spiel mit einem Helden der Stufe [stufe], [FERT] beim Wert [wert]
func spiel_mit(stufe: int, wert: int) -> Object:
	var spiel = load("res://skripte/spiel.gd").new()
	var z := Zustand.new()
	z.name = "Tom"
	z.brs = BrsHeld.neu("Mensch", "Wachsoldat").als_daten()
	z.fert = BrsFertigkeit.neuer_stand({FERT: wert})
	z.brs_stufe = Brs.neuer_stand()
	z.brs_stufe["stufe"] = stufe
	spiel.zustand = z
	spiel.karte = Karte.lade("forest")
	return spiel

## der Lohn eines Siegs mit [menge] Erfahrung im Gebiet [gebiet], gerechnet wie lohn.gd reward: aus einer Kopie des Stands vor dem Kampf
func lohn_wie_kampf(z: Zustand, menge: float, gebiet: String) -> Dictionary:
	var h: Dictionary = z.stufe_brs().duplicate(true)
	Brs.gib_erfahrung(h, menge, "kampf", gebiet)
	return {"gold": 0, "stand": h}

## Übung eines Kampfs gegen Gegner der Stufe [gegner]: [FERT] einmal benutzt
func uebung(gegner: int) -> Kampfuebung:
	var u := Kampfuebung.new()
	u.zaehler = {"%s|%d" % [FERT, gegner]: 1}
	u.gegner_hoechst = gegner
	return u

func _initialize() -> void:
	var e: Dictionary = BrsHeld.lade()["erfahrung"]
	var schritt := int(e["fertigkeit_schritt"])
	var gebiet := String(BrsHeld.welt().get("gebiet", {}).get("forest", ""))
	pruefe(gebiet != "", "Karte forest hat ein Gebiet mit Erfahrungstopf")
	var sieg := 30.0   # Erfahrung des Siegs in diesem Test (Menge beliebig, kleiner als der Bedarf der Stufe)
	pruefe(sieg < Brs.bedarf(1), "Testmenge bleibt unter dem Bedarf der Stufe 1")

	# 1 Sieg mit Fertigkeitsaufstieg über eine Schrittgrenze (je fertigkeit_schritt Punkte gibt es Erfahrung)
	var spiel = spiel_mit(1, schritt - 1)
	var z: Zustand = spiel.zustand
	var s := z.fertigkeiten_stand()
	s["uebung"][FERT] = BrsFertigkeit.bedarf(schritt - 1)   # die nächste Benutzung hebt den Wert auf die Schrittgrenze
	var soll: Dictionary = z.stufe_brs().duplicate(true)   # Soll: Erfahrung des Siegs und die der Fertigkeit, je einmal, mit allen Grenzen
	Brs.gib_erfahrung(soll, sieg, "kampf", gebiet)
	var fert_ep := float(Brs.gib_erfahrung(soll, float(e["fertigkeit_schritt_erfahrung_je_heldenstufe"]) * int(soll["stufe"]), "fertigkeit")["gegeben"])
	pruefe(fert_ep > 0.0, "der Aufstieg bringt Erfahrung (%.1f)" % fert_ep)
	var topf_vorher := Brs.topf_voll(gebiet)
	spiel.kampf_gutschreiben(lohn_wie_kampf(z, sieg, gebiet), uebung(1), "WON")
	pruefe(BrsFertigkeit.wert(z.fertigkeiten_stand(), FERT) == schritt, "Aufstieg: %s steht bei %d (%d)" % [FERT, schritt, BrsFertigkeit.wert(z.fertigkeiten_stand(), FERT)])
	pruefe(nah(float(z.brs_stufe["ep"]), float(soll["ep"])), "Aufstieg: Erfahrung %.1f statt %.1f (Sieg %.1f + Fertigkeit %.1f)" % [float(z.brs_stufe["ep"]), float(soll["ep"]), sieg, fert_ep])
	pruefe(nah(float(z.brs_stufe["ep_fert"]), float(soll["ep_fert"])), "Aufstieg: Anteil der Fertigkeiten %.1f statt %.1f" % [float(z.brs_stufe["ep_fert"]), float(soll["ep_fert"])])
	pruefe(nah(float(z.brs_stufe["toepfe"].get(gebiet, -1.0)), topf_vorher - sieg), "Aufstieg: Topf des Gebiets genau einmal gemindert (%.1f statt %.1f)" % [float(z.brs_stufe["toepfe"].get(gebiet, -1.0)), topf_vorher - sieg])

	# 2 Sieg mit bestandener Bewährungsprobe (Fertigkeit am Rangende, der letzte der probe_siege Siege gegen einen Gegner der eigenen Stufe)
	var decke := int(BrsFertigkeit.decken()[0])
	spiel = spiel_mit(1, decke)
	z = spiel.zustand
	s = z.fertigkeiten_stand()
	s["probe"][FERT] = int(BrsFertigkeit.u()["probe_siege"]) - 1
	soll = z.stufe_brs().duplicate(true)
	Brs.gib_erfahrung(soll, sieg, "kampf", gebiet)
	var probe_ep := float(Brs.gib_erfahrung(soll, float(e["probe_erfahrung_je_heldenstufe"]) * int(soll["stufe"]), "probe")["gegeben"])
	pruefe(probe_ep > 0.0, "die Probe bringt Erfahrung (%.1f)" % probe_ep)
	spiel.kampf_gutschreiben(lohn_wie_kampf(z, sieg, gebiet), uebung(1), "WON")
	pruefe(BrsFertigkeit.decke(z.fertigkeiten_stand(), FERT) > decke, "Probe: der nächste Rang ist offen")
	pruefe(float(z.brs_stufe["ep"]) >= float(soll["ep"]) - 0.001, "Probe: Erfahrung %.1f, mindestens %.1f (Sieg %.1f + Probe %.1f)" % [float(z.brs_stufe["ep"]), float(soll["ep"]), sieg, probe_ep])

	# 3 Sieg ohne Übung: nur die Erfahrung des Siegs
	spiel = spiel_mit(1, 1)
	z = spiel.zustand
	spiel.kampf_gutschreiben(lohn_wie_kampf(z, sieg, gebiet), null, "WON")
	pruefe(nah(float(z.brs_stufe["ep"]), sieg) and nah(float(z.brs_stufe["ep_fert"]), 0.0), "ohne Übung: Erfahrung %.1f statt %.1f" % [float(z.brs_stufe["ep"]), sieg])

	# 4 Grenzen gelten weiter: an der höchsten Stufe verfällt alles, auch die Erfahrung der Fertigkeit
	spiel = spiel_mit(Brs.hoechste_stufe(), schritt - 1)
	z = spiel.zustand
	z.fertigkeiten_stand()["uebung"][FERT] = BrsFertigkeit.bedarf(schritt - 1)
	spiel.kampf_gutschreiben(lohn_wie_kampf(z, sieg, gebiet), uebung(Brs.hoechste_stufe()), "WON")
	pruefe(int(z.brs_stufe["stufe"]) == Brs.hoechste_stufe() and nah(float(z.brs_stufe["ep"]), 0.0), "höchste Stufe: nichts kommt dazu (Stufe %d, %.1f)" % [int(z.brs_stufe["stufe"]), float(z.brs_stufe["ep"])])

	# 5 Der Deckel der Fertigkeiten je Stufe gilt weiter: mehr als fertigkeit_deckel × Bedarf kommt aus Fertigkeiten nicht
	spiel = spiel_mit(1, schritt - 1)
	z = spiel.zustand
	z.brs_stufe["ep_fert"] = float(e["fertigkeit_deckel"]) * Brs.bedarf(1)
	z.fertigkeiten_stand()["uebung"][FERT] = BrsFertigkeit.bedarf(schritt - 1)
	spiel.kampf_gutschreiben(lohn_wie_kampf(z, sieg, gebiet), uebung(1), "WON")
	pruefe(nah(float(z.brs_stufe["ep"]), sieg), "Deckel erreicht: nur die Erfahrung des Siegs (%.1f statt %.1f)" % [float(z.brs_stufe["ep"]), sieg])

	# 6 Der Sieg selbst hebt die Heldenstufe: die Übung dieses Kampfs zählt mit der Stufe vor dem Kampf, wie die Simulation rechnet
	# (tools/sim444/sim.py: uebe im Kampf, 536 gib_ep „kampf“, 537 nach_sieg, erst 541 stufe_auf; Bello 27.12., 16:46)
	var knapp := Brs.bedarf(1) - sieg / 3.0   # der Sieg trägt über die Schwelle der Stufe 1
	spiel = spiel_mit(1, schritt - 1)
	z = spiel.zustand
	z.brs_stufe["ep"] = knapp
	z.fertigkeiten_stand()["uebung"][FERT] = BrsFertigkeit.bedarf(schritt - 1)
	var schritt_ep := float(e["fertigkeit_schritt_erfahrung_je_heldenstufe"]) * 1   # mal Stufe 1, nicht mal 2
	spiel.kampf_gutschreiben(lohn_wie_kampf(z, sieg, gebiet), uebung(1), "WON")
	pruefe(int(z.brs_stufe["stufe"]) == 2, "Aufstieg durch den Sieg: Stufe 2 (%d)" % int(z.brs_stufe["stufe"]))
	pruefe(nah(float(z.brs_stufe["ep"]), knapp + sieg + schritt_ep - Brs.bedarf(1)), "Aufstieg durch den Sieg: Erfahrung %.1f statt %.1f (Schritt mal alte Stufe)" % [float(z.brs_stufe["ep"]), knapp + sieg + schritt_ep - Brs.bedarf(1)])
	pruefe(nah(float(z.brs_stufe["ep_fert"]), 0.0), "Aufstieg durch den Sieg: Anteil der Fertigkeiten beginnt in der neuen Stufe bei 0 (%.1f)" % float(z.brs_stufe["ep_fert"]))
	# ebenso die Probe: der Gegner der alten Stufe zählt
	spiel = spiel_mit(1, decke)
	z = spiel.zustand
	z.brs_stufe["ep"] = knapp
	z.fertigkeiten_stand()["probe"][FERT] = int(BrsFertigkeit.u()["probe_siege"]) - 1
	spiel.kampf_gutschreiben(lohn_wie_kampf(z, sieg, gebiet), uebung(1), "WON")
	pruefe(BrsFertigkeit.decke(z.fertigkeiten_stand(), FERT) > decke, "Aufstieg durch den Sieg: der Probesieg gegen den Gegner der alten Stufe zählt")
	pruefe(int(z.brs_stufe["stufe"]) == 2 and nah(float(z.brs_stufe["ep"]), knapp + sieg + float(e["probe_erfahrung_je_heldenstufe"]) * 1 - Brs.bedarf(1)), "Aufstieg durch den Sieg: Probe mal alte Stufe (Stufe %d, %.1f)" % [int(z.brs_stufe["stufe"]), float(z.brs_stufe["ep"])])

	print("ERFAHRUNGNACHSIEG %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
