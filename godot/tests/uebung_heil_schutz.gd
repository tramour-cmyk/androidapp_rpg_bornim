extends SceneTree
# Heil- und Schutzmagie steigen durch Übung (Bello 25.12.; Fund Story-Profil und Gemini): im ganzen Spiel wirkt der Held in einem
# Kampf Wundsegen (Heilmagie) und Bannschild (Schutzmagie) und gewinnt; danach hat der Spielstand Übung in beiden Schulen. Vorher zählte nichts davon: Heilung hing an einem Feld „cls“, das das Blatt des Helden nicht hat, die
# Schutzzauber melden im Kampf nichts, und Beistand meldet ohne Wurf und Schaden.
# Regel wie tools/sim444/sim.py kampf (Bannschild, Wundsegen): ein gewirkter Zauber ohne Schaden übt seine Schule einmal
# (werte.json „ueben“ uebung_je_benutzung), mal dem Faktor für die Stufe des Gegners.
# Der Held ist ein Klosterschüler (Wundsegen); den Bannschild bekommt er für den Test in die Hand, Mana ebenso.
# Dazu: Übung nur, wenn der Zauber wirkt (Wundsegen bei vollem Leben und ein zweiter Bannschild zählen nicht), und ein Treffer mit
# dem Gleißstrahl übt Heilmagie (Schule aus werte.json; vorher Evokation nach dem Bild).
# Arkanhaut (Bello 25.12.): wirkt je Kampf einmal („bis Kampfende Rüstung +2“, werte.json), danach gesperrt wie der Bannschild; vorher
# zählte jedes Wirken Rüstung dazu. Arkanhaut und Beistand üben ihre Schule beim ersten Wirken im Kampf (Beistand: Heilmagie).
# Aufruf im Ordner godot: --headless -s res://tests/uebung_heil_schutz.gd   (Ende 0 = alles richtig)

const BrsKampf = preload("res://regeln/brs_kampf.gd")
const ZAUBER := ["Z_WUND", "Z_BANN"]
const BILDER_HOECHSTENS := 20000

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(was: String, gut: bool, wie := "") -> void:
	if not gut: fehler += 1; print("FALSCH %s %s" % [was, wie])
	else: print("ok %s %s" % [was, wie])

func _lauf() -> void:
	Engine.time_scale = 30.0
	Sprache.setze("de")
	var treffer := {"actor": "hero", "target": "foe1", "damage": 6, "roll": ["BRS", 30, 0, 60, true], "spell": "SACRED_FLAME", "cue": null}
	var lage0 := {"waffe": "Stumpfe Waffen", "in_hand": true, "art": "nah", "feind": true}
	pruefe("Gleißstrahl übt Heilmagie", Kampfuebung.benutzt(treffer, {}, lage0) == ["Heilmagie"], str(Kampfuebung.benutzt(treffer, {}, lage0)))
	treffer["spell"] = "FIRE_BOLT"
	pruefe("Funkenpfeil übt Evokation", Kampfuebung.benutzt(treffer, {}, lage0) == ["Evokation"], str(Kampfuebung.benutzt(treffer, {}, lage0)))
	var spiel: Variant = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	await spiel.starte({"platz": 4, "name": "Probe", "schnell": true, "brs": BrsHeld.neu("Mensch", "Klosterschüler").als_daten()})
	for i in 5: await process_frame
	var hw: BrsHeld = spiel.held_werte()
	hw.stufe = 20     # stark genug für den Sieg
	hw.leben = hw.max_leben()
	var st: Dictionary = spiel.zustand.fertigkeiten_stand()
	var vor := {}
	for f: String in ["Heilmagie", "Schutzmagie"]: vor[f] = float(st["uebung"].get(f, 0.0)) + float(BrsFertigkeit.wert(st, f))
	spiel._kampf_auf_karte("wolf", "NORMAL", null)
	var n := 0
	while (spiel.kampf == null or spiel.kampf.mars == null) and n < BILDER_HOECHSTENS:
		await process_frame
		n += 1
	var k: Variant = spiel.kampf
	if k == null or k.mars == null:
		pruefe("Kampf kommt", false); quit(1); return
	var m: Variant = k.mars
	var held: Variant = m.lead()
	held.zauber = ZAUBER.duplicate()
	var kosten := 0
	for s: String in ZAUBER: kosten += int(BrsKampf.w()["zauber"][m.ZAUBER[s]]["kosten"])
	held.max_sp = maxi(held.max_sp, kosten)
	held.sp = held.max_sp
	m._brs_wirke(held, "Z_WUND", held)     # bei vollem Leben: heilt nichts, übt nichts
	pruefe("Wundsegen bei vollem Leben übt nicht", int(held.gewirkt.get("Z_WUND", 0)) == 0, "gezählt %d" % int(held.gewirkt.get("Z_WUND", 0)))
	held.wund_genutzt = 0
	var s0: float = held.schutz
	m._brs_wirke(held, "Z_HAUT", held)
	var s1: float = held.schutz
	var gesperrt: bool = m.blocked(held, "Z_HAUT") != null
	m._brs_wirke(held, "Z_HAUT", held)
	pruefe("Arkanhaut wirkt einmal je Kampf", s1 > s0 and is_equal_approx(held.schutz, s1) and gesperrt,
		"Schutz %.2f, nach dem ersten Mal %.2f, nach dem zweiten %.2f, danach gesperrt %s" % [s0, s1, held.schutz, gesperrt])
	m._brs_wirke(held, "Z_BEISTAND", held)
	m._brs_wirke(held, "Z_BEISTAND", held)
	pruefe("Arkanhaut und Beistand üben einmal je Kampf", int(held.gewirkt.get("Z_HAUT", 0)) == 1 and int(held.gewirkt.get("Z_BEISTAND", 0)) == 1,
		"gezählt Arkanhaut %d, Beistand %d" % [int(held.gewirkt.get("Z_HAUT", 0)), int(held.gewirkt.get("Z_BEISTAND", 0))])
	held.schutz = s0     # der Kampf danach läuft wie ohne diese Proben
	held.beistand = 0
	held.hp = held.max_hp / 2     # verwundet, damit Wundsegen etwas heilt
	var offen: Array = ZAUBER.duplicate()
	var gewirkt := []
	while n < BILDER_HOECHSTENS:
		await process_frame
		n += 1
		if m.outcome != "ONGOING" and not k.busy and not k.playing and k.beats.is_empty(): break
		if k.busy or k.playing or not k.beats.is_empty() or m.outcome != "ONGOING": continue
		if String(k.get("tor")) != "": k.tor_wahl(false); continue
		var f: Variant = m.current()
		if f == held and not offen.is_empty() and not m.pilot_next():
			var s := String(offen.pop_front())
			var sperre: Variant = m.blocked(held, s)
			if sperre == null and int(held.gl.kerben) >= m.gk.tun_kosten(String(m.ZAUBER[s])):
				gewirkt.append(s)
				k.order(["KERBE", {"tun": s, "ziel": held.id, "haltung": m.gk.AUTO}])
			else:
				offen.push_front(s)
				k.order(["wait"])
			continue
		m.set_autopilot(offen.is_empty())
		if m.pilot_next(): k.go_on()
		elif f != null and f.side == "PARTY":
			var ts: Array = m.targets(f)
			k.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
	m._brs_wirke(held, "Z_BANN", held)     # zum zweiten Mal im Kampf: übt nicht noch einmal
	pruefe("zweiter Bannschild übt nicht", int(held.gewirkt.get("Z_BANN", 0)) == 1, "gezählt %d" % int(held.gewirkt.get("Z_BANN", 0)))
	var ausgang := String(m.outcome)
	k.finish()
	while spiel.kampf != null and n < BILDER_HOECHSTENS:
		await process_frame
		n += 1
	for i in 30: await process_frame
	pruefe("beide Zauber gewirkt, Kampf gewonnen", gewirkt == ZAUBER and ausgang == "WON", "gewirkt %s, Ausgang %s" % [gewirkt, ausgang])
	st = spiel.zustand.fertigkeiten_stand()
	for f: String in ["Heilmagie", "Schutzmagie"]:
		var nach := float(st["uebung"].get(f, 0.0)) + float(BrsFertigkeit.wert(st, f))
		pruefe(f + " geübt", nach > float(vor[f]), "Wert plus Übung vorher %.2f, nachher %.2f" % [vor[f], nach])
	print("UEBUNGHEILSCHUTZ %d Fehler" % fehler)
	quit(1 if fehler else 0)
