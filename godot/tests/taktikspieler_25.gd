extends "res://tests/zufallsspieler_495.gd"
# Release-Plan Kapitel 1, Block C (2.5, 2.12; Auftrag Kassel 24.12.): ein zweiter Testspieler mit einfacher, vernünftiger Taktik. Er
# geht denselben Weg durch die Geschichte wie der Zufallsspieler (plan, ziel_zug, gehe_richtung von dort, unverändert), trifft aber
# die Entscheidungen eines aufmerksamen Erstspielers. Der Zufall ist die untere Grenze, dieser Spieler das Maß für die Balance.
# Ohne Bild, nur Eingaben, die auch der Spieler hat. Schwellen in tests/taktikspieler_25.json, keine im Code.
#
# Die Taktik, abgeleitet aus dem, was das Spiel zeigt (texte.json „kerben“ tip.*, Vorschau kerbe.gd rechnung, Garrick und Morwen):
# 1. Ring: er tippt ihn, mit menschlicher Streuung (der Zufallsspieler tippt nie, jeder große Schlag trifft ihn voll).
# 2. Zug: der Vorschlag der Bedienung (kerbe.gd vorschlag: Kraft schöpfen, Bannschild, Wundsegen, sonst Schlag oder Schuss), aber
#    das Ziel ist das schwächste, das die Vorschau als erreichbar zeigt, nicht eines hinter Deckung; hat es kaum noch Leben, gehen
#    die übrigen Kerben ins Vertiefen, sonst in die vorgeschlagene Reaktion (Wehr gegen einen gesehenen großen Schlag).
# 3. Heiltrank unter einer Schwelle (eine Kerbe, der Zug geht weiter); Wurfmittel auf einen Boss; Flucht nur in Not und nie vor einem Boss.
# 4. Bogen und Funkenpfeil halten Abstand: lösen und ein Feld zurück, wenn danach noch ein Schuss bleibt.
# 5. Zwischen den Kämpfen: verwundet zurück ans Lagerfeuer (Langes Ausruhen), vor Krogg, Grak und Grimmzahn ausgeruht
#    (Garrick: „Ruh dich vorher gut aus!“); Garricks Rat und Morwens Rauch wie der Zufallsspieler; im Laden Heiltränke.
# 6. Scheitert er an Krogg, Grak oder Grimmzahn, streift er, bis er eine Stufe höher ist, und tritt dann wieder an (Chef 24.12.:
#    „wenn er merkt, oh, er scheitert an den Bossen …, dann levelt er erst hoch“); eine neue Stufe zählt die Niederlagen neu.
# Was er nicht tut (offen): eigene Deckung suchen (freies Gehen zu einem Platz), Gefährten, Waffenwechsel.
# Annahme: ob ein Zauber mehr bringt als die Waffe, rechnet er wie der Autopilot (mars.gd _erwartet_zauber, _erwartet_waffe); der
# Spieler sieht diese Zahl nicht, er lernt sie durch Probieren.
# Feste Saat (Bello 25.12., ergebnisse/faktoren/wiederholbarkeit.md: dieselbe Saat gab 16 verschiedene Kämpfe, weil das Spiel jeden
# Kampf frei würfelt und den Ring nach der echten Uhr wertet): jeder Kampf bekommt seine Würfelsaat aus Lauf-Saat und Kampfnummer
# (spiel.gd probe_saat), der Ring läuft nach Bildern (kampf_ui.uhr wie tests/punkte_2147.gd); dazu der Aufruf mit --fixed-fps 30.
# --frei lässt beides weg: die Messart bis 25.12. (frei gewürfelt, Ring nach echter Zeit).
# Aufruf im Ordner godot: --fixed-fps 30 -s res://tests/taktikspieler_25.gd [-- --saat=N --frei --klasse=<Herkunft> --station=<Name> --stufe=N
# --ziel=grimmzahn --daten=<andere Schwellen> --setze=<Schwelle>=<Wert> --sekunden=N]
# -> „TAKTIKSPIELER fertig|haengt|Tod …“, je Kampf eine Zeile „TAKTIKSPIELER KAMPF“, am Ende „TAKTIKSPIELER ZEILE“; Exit 0 nur bei „fertig“

const DATEN := "res://tests/taktikspieler_25.json"
const LANG := 10 * 24 * 60      # Spielminuten insgesamt: wer rastet und hochlevelt, braucht mehr Tage als der Zufall (dort 2)

var T: Dictionary = {}
var ziel_grimm := false
var ring_tipp := -1             # Uhr des Kampforts, zu der er tippt; -1: kein Ring offen
var ringe := {"PERFECT": 0, "GOOD": 0, "NONE": 0}
var bosse := {"Krogg": [0, 0], "Grak": [0, 0], "Grimmzahn": [0, 0]}   # [Siege, Niederlagen]
var traenke_alt := -1
var traenke_verbraucht := 0
var traenke_gekauft := 0
var rasten := 0
const BILDER_JE_S := 30.0       # Schrittzeit des Aufrufs (--fixed-fps 30): die Ring-Uhr zählt Bilder
var frei := false               # --frei: Kämpfe frei gewürfelt, Ring nach echter Zeit
var kampf_zaehler := 0          # Kämpfe dieses Laufs, für die Würfelsaat
var kampf_nr := 0               # Kennung des Kampforts, dessen Beginn notiert ist
var kampf_leben := 0
var boss_stufe := 0             # nach einer Niederlage gegen einen Boss: erst mit dieser Stufe tritt er wieder an
var rast_gewaehlt := false      # eine Rast ist gewählt und läuft (Blende)
var rast_seit := 0
const RAST_WARTEN := 5000       # echte Millisekunden, danach gilt die Wahl als verfallen

func schwelle(k: String) -> float:
	return float(T[k])

func _lauf() -> void:
	var saat := 25
	var klasse := ""
	var sekunden := 540
	var lage := {}
	var daten := DATEN
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--saat="): saat = int(a.substr(7))
		if a.begins_with("--klasse="): klasse = a.substr(9)
		if a.begins_with("--sekunden="): sekunden = int(a.substr(11))
		if a.begins_with("--station="): lage["station"] = a.substr(10)
		if a.begins_with("--stufe="): lage["stufe"] = a.substr(8)
		if a.begins_with("--ziel="): ziel_grimm = a.substr(7) == "grimmzahn"
		if a.begins_with("--daten="): daten = a.substr(8)
		if a == "--frei": frei = true
	T = JSON.parse_string(FileAccess.get_file_as_string(daten))
	for a: String in OS.get_cmdline_user_args():   # --setze=schluessel=wert: eine Schwelle für diesen Lauf anders (Messreihen), Wert wie in der Datei
		if a.begins_with("--setze="):
			var kv := a.substr(8).split("=")
			T[kv[0]] = JSON.parse_string(kv[1])
			print("TAKTIKSPIELER setzt %s = %s" % [kv[0], kv[1]])
	zufall.seed = saat
	seed(saat)
	var hks: Array = BrsHeld.herkuenfte()
	if klasse == "": klasse = String(hks[saat % hks.size()])
	karten = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	if not frei:
		spiel.probe_saat = func() -> int:
			kampf_zaehler += 1
			return absi(hash([saat, kampf_zaehler]))
	for i in 5: await process_frame
	# Der Held wird fertig erschaffen, wie es das Spiel verlangt (erschaffung_brs.gd beginne: nur mit fertig()). Der Wanderer verteilt
	# seine freien Punkte wie in werte.json „herkuenfte“ gerechnet (plus, plus_variante); die freien Startfertigkeiten (Mensch eine,
	# Wanderer dazu zwei) nach der Schwelle „startwahl“. Vorher trat der Wanderer ohne Punkte und alle ohne die freie Fertigkeit an.
	var neu := BrsHeld.neu("Mensch", klasse)
	var hkd: Dictionary = BrsHeld.lade()["herkuenfte"][klasse]
	if klasse == BrsHeld.WANDERER:
		for teil: String in ["plus", "plus_variante"]:
			for g: String in hkd.get(teil, {}):
				for i in int(hkd[teil][g]): neu.hoch(g)
	for f: String in T["startwahl"]:
		var name_ := String(hkd[f.trim_prefix("herkunft:")]) if f.begins_with("herkunft:") else f
		if neu.kann_waehlen(name_): neu.waehle(name_)
	if not neu.fertig():
		print("TAKTIKSPIELER FEHLER: Held %s nicht fertig erschaffen (frei %d, Wahl %s)" % [klasse, neu.frei(), neu.wahl])
		quit(1)
		return
	print("TAKTIKSPIELER Held %s: Wahl %s, verteilt %s" % [klasse, neu.wahl, neu.verteilt])
	await spiel.starte({"platz": 4, "name": "Taktik", "schnell": true, "brs": neu.als_daten()})
	for i in 3: await process_frame
	if not lage.is_empty():
		await spiel.lage_herstellen(lage)
		for i in 3: await process_frame
	Engine.time_scale = TEMPO
	var wo := (", Lage " + str(lage)) if not lage.is_empty() else ""
	print("TAKTIKSPIELER Saat %d, %s%s%s" % [saat, klasse, wo, ", Ziel Grimmzahn" if ziel_grimm else ""])
	var ende := ""
	var t_alt: int = spiel.zustand.minuten
	while ende == "":
		await process_frame
		var z: Zustand = spiel.zustand
		var dm: float = float(z.minuten - t_alt)
		if dm < 0: dm += 24 * 60
		t_alt = z.minuten
		minuten += dm
		if dm <= SPRUNG: seit_merker += dm
		if z.flaggen.size() > merker_zahl: notiere("merker:" + ",".join(PackedStringArray(z.flaggen.keys().slice(merker_zahl))))
		merker_zahl = z.flaggen.size()
		traenke_zaehlen(z)
		var zt := Sprache.t(G.ziel(z))
		if zt != ziel_text:
			print("TAKTIKSPIELER %d min: %s" % [int(minuten), zt])
			ziel_text = zt
			seit_merker = 0.0
			tode = 0
			stationen += 1
		if z.stufe() > stufe_alt:
			if stufe_alt > 0: print("TAKTIKSPIELER %d min: Stufe %d" % [int(minuten), z.stufe()]); seit_merker = 0.0; tode = 0
			stufe_alt = z.stufe()
		var zeit_um: bool = Time.get_ticks_msec() > sekunden * 1000
		if ziel_grimm and z.has(G.GRIMFANG_DEFEATED) and offen() == "nichts": ende = "fertig (Grimmzahn besiegt)"
		elif z.has(G.CHAPTER1_DONE) and offen() == "nichts" and not paused: ende = "fertig"
		elif z.has(G.CHAPTER1_DONE) and seit_merker > HAENGT: ende = "haengt (Kapitelende)"
		elif z.has(G.CHAPTER1_DONE) and zeit_um: ende = "abgebrochen (Zeit, Kapitelende)"
		elif z.has(G.CHAPTER1_DONE): await schritt()
		elif tode >= TODE: ende = "Tod"
		# ein laufender Kampf ist kein Hänger: er endet von selbst (kerbe.gd max_runden), lange Kämpfe brach die erste Reihe sonst mittendrin ab
		elif seit_merker > HAENGT and not spiel.im_kampf and String(plan()[1]) == "streifen": ende = "zu schwach (Streifen ohne Sieg)"
		elif seit_merker > HAENGT and not spiel.im_kampf: ende = "haengt"
		elif minuten > LANG: ende = "zu lang"
		elif zeit_um: ende = "abgebrochen (Zeit)"
		else: await schritt()
	Engine.time_scale = 1.0
	var z: Zustand = spiel.zustand
	var hw: BrsHeld = spiel.held_werte()
	var b := func(n: String) -> String: return "%s %d/%d" % [n, bosse[n][0], bosse[n][1]]
	print("TAKTIKSPIELER ZEILE Saat %d | %s %s | Station %d | %s | S/N %d/%d | %s | %s | %s | Stufe %d | Tränke %d (gekauft %d) | Rast %d | %d Spielminuten | %d s" % [saat, klasse,
		str(lage) if not lage.is_empty() else "", stationen, ende, kaempfe["WON"], kaempfe["LOST"], b.call("Krogg"), b.call("Grak"), b.call("Grimmzahn"), hw.stufe,
		traenke_verbraucht, traenke_gekauft, rasten, int(minuten), Time.get_ticks_msec() / 1000])
	print("TAKTIKSPIELER %s nach %d Spielminuten (Tag %d): Ziel „%s“; Ort %s %s; Stufe %d, Leben %d/%d, Gold %d; Kaempfe %s; Ringe %s" % [ende, int(minuten), z.tag,
		Sprache.t(G.ziel(z)), spiel.karte.id if spiel.karte else "-", spiel.held.kachel if spiel.held else "-", hw.stufe, hw.leben, hw.max_leben(), z.gold, kaempfe, ringe])
	print("TAKTIKSPIELER offen: %s" % offen())
	for i in range(0, log_.size(), 10):
		print("TAKTIKSPIELER Eingaben %02d: %s" % [i / 10 + 1, " ".join(PackedStringArray(log_.slice(i, i + 10)))])
	quit(0 if ende.begins_with("fertig") else 1)

# was an Heiltränken aus der Tasche ging (im Kampf schreibt das Spiel den Rest erst nach dem Kampf zurück)
func traenke_zaehlen(z: Zustand) -> void:
	var n := 0
	for id: String in T["traenke"]: n += z.anzahl(id)
	if traenke_alt >= 0 and n < traenke_alt: traenke_verbraucht += traenke_alt - n
	traenke_alt = n

func leben_anteil() -> float:
	var hw: BrsHeld = spiel.held_werte()
	return float(hw.leben) / float(maxi(1, hw.max_leben()))

# vor wem er als Nächstes steht: Krogg, Grak (Gitter, Halle) oder Grimmzahn
func vor_boss() -> bool:
	var p := plan()
	return String(p[1]) in ["stoss", "kachel"] or (String(p[1]) == "person" and String(p[2]) in ["krogg", "grimfang"])

# ob er jetzt rasten will (Schwellen „rast_unter“, „rast_vor_boss_unter“; vor einem Boss gilt die Schwelle auch fürs Mana)
func braucht_rast() -> bool:
	var hw: BrsHeld = spiel.held_werte()
	if vor_boss(): return leben_anteil() < schwelle("rast_vor_boss_unter") or float(hw.mana) < schwelle("rast_vor_boss_unter") * float(hw.max_mana())
	return leben_anteil() < schwelle("rast_unter")

# heute geht keine lange Rast mehr: vor einem Boss oder fast tot wartet er mit kurzen Rasten am Feuer auf den nächsten Tag
func will_warten() -> bool:
	return vor_boss() or leben_anteil() < schwelle("warten_unter")

func plan() -> Array:
	var z: Zustand = spiel.zustand
	# Chef 24.12.: wer an einem Boss scheitert, levelt erst hoch und tritt dann wieder an
	if z.stufe() < boss_stufe: return [String(T["streifen_karte"]), "streifen", null]
	var p := ["deep_forest", "person", "grimfang"] if ziel_grimm and not z.has(G.GRIMFANG_DEFEATED) else super.plan()
	if String(p[1]) == "streifen": p[0] = String(T["streifen_karte"])   # Garrick: „im Tiefen Flüsterwald“
	# zweite Einstellung (Bello 24.12.): schon vor Grak oder Grimmzahn bis zu einer Stufe streifen; 0: aus
	var vor := "stufe_vor_grak" if String(p[1]) in ["stoss", "kachel"] else ("stufe_vor_grimmzahn" if str(p[2]) == "grimfang" else "")
	if vor != "" and z.stufe() < int(T[vor]): return [String(T["streifen_karte"]), "streifen", null]
	return p

# ein Blick, eine Eingabe: wie der Zufallsspieler, aber ohne Umwege, mit Laden, Rast und Pflege
func schritt() -> void:
	for n in spiel.find_children("*", "", true, false):
		if n is KapitelSchirm:
			notiere("kapitelschirm-weiter"); n.weiter.emit(); return
		if n is Zwischenbild:
			notiere("zwischenbild-weiter"); n.fertig.emit(); return
	var kf: Variant = kampfort()
	if kf: kaempfe_zug(kf); return
	if spiel.im_kampf: return
	if spiel.ui.spricht():
		if zufall.randf() < 0.3: spiel.ui.naechste()
		return
	var z: Zustand = spiel.zustand
	var hw: BrsHeld = spiel.held_werte()
	if spiel.laden:
		einkauf(z, hw)
		notiere("laden-zu"); spiel.laden_schirm.zu.emit(); return
	if spiel.rast_ort != "":
		# die Rast blendet ab und auf (spiel.gd raste); bis das Feld wieder steht oder zu ist, gibt es nichts zu tippen
		if rast_gewaehlt and spiel.rast_feld == null and Time.get_ticks_msec() < rast_seit + RAST_WARTEN: return
		rast_gewaehlt = false
		var w := ""
		if braucht_rast() and (spiel.rast_ort == "feuer" or z.gold >= Rast.ZIMMER_PREIS):
			w = "lang" if Rast.lange_erlaubt(z) else ("kurz" if spiel.rast_ort == "feuer" and will_warten() else "")
		if w != "":
			rasten += 1
			rast_gewaehlt = true
			rast_seit = Time.get_ticks_msec()
		notiere("rast:" + (w if w != "" else "weiter")); spiel._rast_wahl(w); return
	if spiel.brett_offen:
		notiere("brett-zu"); spiel._brett_wahl(""); return
	if spiel.held == null or spiel.held.geht() or is_instance_valid(spiel.ziel_person) or spiel.ziel_stoss.x >= 0: return
	if minuten < umweg_bis: return
	if pflege(z, hw): return
	ziel_zug()

# im Laden: Gewöhnliches verkaufen (der Knopf des Ladens), Heiltränke bis zum Vorrat kaufen
func einkauf(z: Zustand, hw: BrsHeld) -> void:
	var id := String(T["kauf"])
	if not spiel.laden.nur_vorraete: spiel.laden.verkaufe_gewoehnliches(z, hw)
	if not id in spiel.laden.waren: return
	var n: int = mini(int(T["traenke_vorrat"]) - z.anzahl(id), maxi(0, z.gold - int(T["gold_rest"])) / Laden.kaufpreis(hw, id))
	if n < 1: return
	spiel.laden.kaufe(z, hw, id, n)
	traenke_gekauft += n
	traenke_alt = -1
	notiere("kauf:%s×%d" % [id, n])

# zwischen den Kämpfen: rasten oder einen Trank nehmen; true: er hat etwas getan
func pflege(z: Zustand, hw: BrsHeld) -> bool:
	if not braucht_rast(): return false
	if not Rast.lange_erlaubt(z):
		if leben_anteil() < schwelle("trank_draussen_unter"):
			for id: String in (T["essen"] as Array) + (T["traenke"] as Array):   # erst der Braten vom Feuer, dann ein Trank
				if z.anzahl(id) > 0 and Menue.heilung(id) != null:
					notiere("nimmt:" + id); Menue.benutze(z, hw, id, Callable()); return true
		if not will_warten(): return false
	# ans Lagerfeuer (in der Höhle rastet man nicht, rast_kachel „hoehle“)
	var k: Karte = spiel.karte
	var f := finde_zeichen(k, "F")
	if f.x < 0 or spiel.rast_kachel(f) != "feuer":
		gehe_richtung(String(T["rast_karte"]))
		return true
	var h: Vector2i = spiel.held.kachel
	if (f - h).length_squared() == 1:
		spiel.held.rotation.y = atan2(float(f.x - h.x), float(f.y - h.y))
		notiere("feuer"); spiel._aktion(); umweg_bis = minuten + 1
		return true
	var n: Vector2i = spiel.naechster_nachbar(f)
	notiere("zum-feuer")
	if n.x < 0 or not spiel.held.geh_zu(k.kachel_pos(n)): notiere("kein Weg zum Feuer"); umweg_bis = minuten + 2
	return true

# der Ring wie am Handy: ein Tipp (kampfort.gd tap), der Augenblick streut um den richtigen
func ring(kf: Variant) -> void:
	if not kf.ring_open:
		ring_tipp = -1
		return
	if ring_tipp < 0:
		ring_tipp = int(kf.ring_start) + int(kf.RING_MS * kf.ring_faktor) + roundi(zufall.randfn(0.0, schwelle("ring_streuung_ms")))
	if int(kf._ring_uhr()) < ring_tipp: return
	kf.tap()
	ringe[String(kf.ring_answer)] += 1
	notiere("ring:" + String(kf.ring_answer))
	ring_tipp = -1

func boss_name(m: Variant) -> String:
	if not m.foes_of_kind(m.KROGG).is_empty(): return "Krogg"
	if not m.foes_of_kind(m.GRAK).is_empty(): return "Grak"
	if not m.foes_of_kind(m.DIRE_WOLF).is_empty(): return "Grimmzahn"
	return ""

func kaempfe_zug(kf: Variant) -> void:
	var m: Variant = kf.mars
	ring(kf)
	if kf.busy: return
	var held: Variant = m.lead()
	if kampf_nr != kf.get_instance_id():
		kampf_nr = kf.get_instance_id()
		if not frei: kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / BILDER_JE_S)
		kampf_leben = held.hp
	if m.outcome != "ONGOING":
		kaempfe[m.outcome if kaempfe.has(m.outcome) else "andere"] += 1
		if m.outcome == "LOST": tode += 1; seit_merker = 0.0
		# beim Streifen vor Krogg ist ein Sieg Fortschritt (Erfahrung), auch ohne neue Stufe; „zu schwach“ heißt dann: HAENGT ohne Sieg
		if m.outcome == "WON" and String(plan()[1]) == "streifen": seit_merker = 0.0
		var bn := boss_name(m)
		if bn != "" and m.outcome in ["WON", "LOST"]: bosse[bn][0 if m.outcome == "WON" else 1] += 1
		if bn != "" and m.outcome == "LOST" and int(T["stufen_nach_boss_niederlage"]) > 0:
			boss_stufe = spiel.zustand.stufe() + int(T["stufen_nach_boss_niederlage"])
			notiere("hochleveln-bis:%d" % boss_stufe)
		var wer: Array = m.all.filter(func(x: Variant) -> bool: return x.side == "FOES").map(func(x: Variant) -> String: return String(x.monster.id) if x.monster != null else String(x.id))
		print("TAKTIKSPIELER KAMPF %d min | %s | %s | Leben %d→%d/%d | Runden %d | Stufe %d" % [int(minuten), ",".join(PackedStringArray(wer)), m.outcome,
			kampf_leben, held.hp, held.max_hp, int(m.gk.runde) if m.gk != null else 0, spiel.zustand.stufe()])
		notiere("kampf-ende:" + String(m.outcome))
		kf.finish()
		return
	if String(kf.get("tor")) != "":   # Wahl zu Kampfbeginn (kampf_ui.gd): Kämpfen, Schnell oder Verjagen
		var anteil := float(held.hp) / float(maxi(1, held.max_hp))
		if kf.tor == "leicht" and anteil >= schwelle("schnell_ab_leben"):
			notiere("kampf-beginn:schnell"); kf.schnell()
			return
		var s: Variant = m.spaeher_zum_verjagen() if kf.tor == "einschuechtern" else null
		var verjagen: bool = s != null and m.einschuechtern_chance(held, s) >= schwelle("verjagen_ab_chance")
		notiere("kampf-beginn:%s:%s" % [kf.tor, verjagen])
		kf.tor_wahl(verjagen)
		return
	var f: Variant = m.current()
	if f == null or f.side != "PARTY" or not f.standing() or m.pilot_next(): return
	var o := zug(m, f)
	notiere("kampf:" + str(o))
	kf.order(o)

# der Befehl für den Zug von [f] (Taktik im Kopf der Datei)
func zug(m: Variant, f: Variant) -> Array:
	var gk: Variant = m.gk
	if gk == null or (f.gl as Dictionary).is_empty():   # ohne Kerben: das schwächste Ziel
		var t0: Variant = m._min_hp(m.targets(f))
		return ["attack", t0.id] if t0 != null else ["wait"]
	var anteil := float(f.hp) / float(maxi(1, f.max_hp))
	# Heiltrank: eine Kerbe, der Zug geht weiter (tip.tasche)
	if anteil < schwelle("trank_unter") and gk.kann_trinken(f):
		for k: String in m.drinkable():
			if not bool(m.items.get(k, {}).get("licht", false)) and m.drink_helps(k, f): return ["drink", k, f.id]
	# Flucht in Not (tip.flucht: die Vorschau zeigt die Aussicht), nie vor einem Boss
	if anteil < schwelle("flucht_unter") and m.can_flee(f):
		if int(gk.rechnung(f, {"tun": gk.FLIEHEN}).get("chance", 0)) >= schwelle("flucht_ab_chance"): return ["flee"]
	# Wurfmittel auf einen Boss (Feuer verjagt Wölfe samt Beute, MSG915_ERSTMALS: nicht auf Grimmzahn)
	for d: String in m.throwable():
		for g: Variant in m.throw_targets(d):
			if g.boss() and not m.wolfig(g.monster) and int(f.gl.kerben) >= gk.tun_kosten(""):
				return ["KERBE", {"tun": gk.WURF, "ding": d, "ziel": g.id, "haltung": gk.AUTO}]
	var p: Dictionary = gk.vorschlag(f)
	var tun := String(p.get("tun", ""))
	if tun == gk.WARTEN or tun in gk.OHNE_ZIEL: return ["KERBE", p]
	# ein Zauber statt der Waffe, wenn er mehr bringt und das Mana für Wundsegen bleibt
	var t: Variant = m.by_id(String(p.get("ziel", "")))
	if tun == gk.WAFFE and t != null:
		for c: String in ["Z_ARKAN", "Z_GLEISS"]:
			if c in m.moves(f) and m.blocked(f, c) == null and m._erwartet_zauber(f, t, c) > m._erwartet_waffe(f, t) \
					and (not "Z_WUND" in f.zauber or float(f.sp - int(m.skills[c].amount)) >= schwelle("mana_ruecklage") * float(f.max_sp)):
				tun = c
				break
	p["tun"] = tun
	# Ziel: das schwächste, das die Vorschau als erreichbar zeigt; hinter Deckung nur, wenn es kein anderes gibt
	var best: Variant = null
	var best_frei := false
	for g: Variant in m.feinde(f):
		var q := p.duplicate()
		q["ziel"] = g.id
		q.erase("loesen")
		var r: Dictionary = gk.rechnung(f, q)
		if not bool(r["reicht"]) or int(r["tun"]) < 1: continue
		var frei: bool = not r.has("treffer") or int(r["treffer"]["chance"]) >= schwelle("treffer_mindestens")
		if best == null or (frei and not best_frei) or (frei == best_frei and g.hp < best.hp):
			best = g
			best_frei = frei
	if best == null: return ["KERBE", p]   # keiner erreichbar: der Vorschlag rückt heran
	p["ziel"] = best.id
	# Abstand halten (tip.zurueck): lösen und ein Feld zurück, wenn der Schuss bleibt; schneller Gegner nah: in Wehr, dann setzt keiner nach
	var nahe: Array = gk.gegner().filter(func(g: Variant) -> bool: return gk.ab(g, f) == gk.NAH)
	if bool(T["abstand_halten"]) and (m.ZAUBER.has(tun) or gk._waffe(f).art == "fern") and not nahe.is_empty():
		var q := p.duplicate()
		q.erase("loesen")
		q["zurueck"] = 1
		if nahe.any(func(g: Variant) -> bool: return String(g.gl.get("tempo", "")) == "schnell"): q["haltung"] = gk.WEHR
		var r: Dictionary = gk.rechnung(f, q)
		if bool(r["reicht"]) and int(r["tun"]) > 0 and not bool(r["sackgasse"]): p = q
	# Gnadenstoß: alle übrigen Kerben vertiefen (tip.vertiefen); ein Gefallener schlägt nicht zurück
	if float(best.hp) <= schwelle("gnadenstoss_unter") * float(best.max_hp): p["vertiefen"] = int(f.gl.kerben)
	return ["KERBE", p]
