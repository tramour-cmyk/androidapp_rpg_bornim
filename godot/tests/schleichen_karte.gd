extends SceneTree
# Schleichen auf der Gebietskarte (Chef 28.12.2026, 15:46): Taste, Gang, Bemerken nach Blickwinkel und Fertigkeit, Kampfbeginn mit dem
# Helden, Bosse, schwere Rüstung, sauberes Ende, Spielstand, Übung. Ohne Bild, im Flüsterwald; der Kampf selbst öffnet sich nicht.
# Zahlen kommen aus werte.json „schleichen“. Aufruf: im Ordner godot mit -s res://tests/schleichen_karte.gd; maßgeblich ist SCHLEICHENKARTE.

var fehler := 0
var spiel
var h: Herde
var angriffe := []

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

## Stehen die gebauten Modelle da? Ohne sie überspringen darf nur der Kerntest (tools/godot/logik.py setzt KERNTEST=1), sonst ein Fehler
func gebaut(was: String) -> bool:
	if ["forest", "deep_forest", "village"].all(func(k: String) -> bool: return FileAccess.file_exists("res://daten/" + Gebiet.datei(k) + ".bin")): return true
	if OS.get_environment("KERNTEST") == "1": print("ohne gebaute Modelle: %s nicht geprüft" % was)
	else: pruefe(false, "%s: die gebauten Modelle fehlen; überspringen darf nur der Kerntest (KERNTEST=1)" % was)
	return false

## Gegner der Art [art] auf [t] mit Blick [blick], allein auf der Karte; der Held steht auf [held], ohne Bewegung
func stelle(art: String, t: Vector2i, blick: Vector2i, held: Vector2i, begleiter := 0) -> Streuner:
	for s in h.liste: h._raeume(s)
	h.liste.clear()
	Herde.bestand[spiel.karte.id] = []
	angriffe.clear()
	h.frieden_bis = 0
	h.schonzeit = 1 << 30     # kein zufälliger Überfall im hohen Gras (herde.gd betreten)
	var d := {"art": art, "kachel": t, "heim": t, "blick": blick, "nr": 1, "begleiter": begleiter, "aufmerksam": 1.0}     # einer wie im Mittel, sonst wäre jede Prüfung ein Wurf
	Herde.bestand[spiel.karte.id].append(d)
	var s: Streuner = h._zeige(d)
	s.verweilen_bis = 1 << 40; s.geste_ab = 1 << 40     # er steht, wie er blickt
	s.naechst_ms = 0
	spiel.held.halt(); spiel.held.richtung = Vector3.ZERO
	spiel.held.setze(held, "DOWN")
	return s

func zeit(sek: float) -> void:
	for i in int(sek / 0.05):
		h.schritt(0.05)
		if not angriffe.is_empty(): return

func schleiche(an: bool) -> void:
	if spiel.held.schleicht != an: spiel.schleichen_um()

func geuebt(n: int) -> void: spiel.held_werte().geuebt[Schleichen.FERTIGKEIT] = n

func _lauf() -> void:
	Sprache.setze("de")
	_regel()
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	# die Taste ist immer da, im Dorf grau und ohne Wirkung (Chef 28.12., 18:43 und „grau, bis es wirkt“); wer sie hat, sagt Schleichen.hat
	spiel._schleichen_takt()
	var kn: AktionsKnopf = spiel.ui.schleich_knopf
	pruefe(kn.visible == Schleichen.hat(spiel.held_werte()) and kn.gesperrt, "im Dorf steht die Schleichtaste, grau")
	kn.button_down.emit(); kn.button_up.emit()
	pruefe(not spiel.held.schleicht, "dort bewirkt sie nichts")
	geuebt(10)
	spiel.betrete("forest", Vector2i(16, 9), "DOWN")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	h = spiel.herde
	h.kampf.disconnect(spiel._kampf_auf_karte)
	h.kampf.connect(func(m, e, w): angriffe.append([m, e, w]))
	spiel.set_process(false)
	await _taste()
	await _ruecken()
	_bemerken()
	_aufmerksam()
	_zeichen()
	await _handeln()
	_beginn()
	_bosse()
	_rudel()
	await _leibwache()
	await _enden()
	pruefe(_uebung() == true, "Übung bis zum Ende geprüft")
	_ungelernt()
	print("SCHLEICHENKARTE %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _regel() -> void:
	var w := Schleichen.werte()
	var alt := 4.0
	pruefe(Schleichen.reichweite(alt, 0, 10, true) < alt, "schon mit Startwert von vorn näher heran als aufrecht: %.2f" % Schleichen.reichweite(alt, 0, 10, true))
	# Chef 29.12., 08:44 (Daumen 454514336): die Zahlen und diese angepasste Prüfung angenommen; vorher höchstens 1.0 (Nachbarfeld)
	pruefe(absf(Schleichen.reichweite(alt, 180, 10, true) - 2.51) < 0.01, "von hinten so nah wie angenommen (2.51): %.2f" % Schleichen.reichweite(alt, 180, 10, true))
	pruefe(Schleichen.reichweite(alt, 180, 10, true) < Schleichen.reichweite(alt, 90, 10, true) and Schleichen.reichweite(alt, 90, 10, true) < Schleichen.reichweite(alt, 0, 10, true), "hinten < Seite < vorn")
	pruefe(Schleichen.reichweite(alt, 0, 60, true) < Schleichen.reichweite(alt, 0, 10, true) - 0.5, "die Fertigkeit kürzt spürbar")
	pruefe(Schleichen.reichweite(alt, 0, 100, true) > 0.0, "auch der Meister ist nie unsichtbar")
	pruefe(Schleichen.reichweite(alt, 0, 100, false) >= 1.5, "dicht vor der Nase sieht ihn jeder, auch den Meister, der stillhält: %.2f" % Schleichen.reichweite(alt, 0, 100, false))
	pruefe(Schleichen.reichweite(alt, 0, 10, false) < Schleichen.reichweite(alt, 0, 10, true), "wer stillhält, fällt weniger auf")
	pruefe(is_equal_approx(Schleichen.winkel(Vector3.ZERO, 0.0, Vector3(0, 0, 2)), 0.0) and is_equal_approx(Schleichen.winkel(Vector3.ZERO, 0.0, Vector3(0, 0, -2)), 180.0), "Winkel zum Blick")
	var voll := float(w["verdacht_ms"]) + 10.0 * float(w["verdacht_je_fertigkeit_ms"])
	pruefe(Schleichen.verdacht(0.0, voll * 0.9, true, 90, 10) < 1.0 and Schleichen.verdacht(0.0, voll * 1.1, true, 90, 10) >= 1.0, "Gewissheit erst nach einer Weile")
	pruefe(Schleichen.verdacht(0.5, 100, false, 0, 10) < 0.5, "ungesehen vergisst er")

func _taste() -> void:
	var ui: Steuerung = spiel.ui
	spiel._schleichen_takt()
	pruefe(ui.schleich_knopf.visible and ui.schleich_knopf.matt, "im Wald da, matt")
	var links: bool = Bedienung.links
	var feld := root.get_visible_rect()
	for li in [false, true]:
		Bedienung.links = li
		ui.richte_ein()
		var orte := {}
		for a in [["", ""], ["GATHER", ""], ["ENTER", "Flüsterwald"], ["TALK", ""], ["", ""]]:
			ui.biete_an.callv(a)
			await process_frame
			var r := Rect2(ui.schleich_knopf.global_position, ui.schleich_knopf.size)
			orte[r] = true
			pruefe(ui.schleich_knopf.visible and feld.encloses(r) and (r.get_center().x < feld.size.x / 2) == li
				and not r.intersects(Rect2(ui.aktion_knopf.global_position, ui.aktion_knopf.size)) and not r.intersects(Rect2(ui.ort_schild.global_position, ui.ort_schild.size)), "Linkshänder %s, Angebot „%s“: da und frei %s" % [li, a[0], r])
		pruefe(orte.size() == 1, "Linkshänder %s: immer dieselbe Stelle, ob mit oder ohne Aktionsknopf" % li)
	ui.biete_an("")
	Bedienung.links = links
	ui.zeige_knoepfe(); ui.richte_ein()
	ui.schleich_knopf.button_down.emit()
	pruefe(spiel.held.schleicht and not ui.schleich_knopf.matt, "Antippen: er schleicht, Taste hell")
	ui.schleich_knopf.button_down.emit()
	pruefe(not spiel.held.schleicht and ui.schleich_knopf.matt, "noch einmal: aus, matt")
	# schwere Rüstung
	var hw: BrsHeld = spiel.held_werte()
	var brust = hw.ausruestung.get("CHEST")
	var schwer := ""
	for b in BrsHeld.daten()["grundformen"]:
		if BrsHeld.fertigkeit_von(String(b)) == "Schwere Rüstung": schwer = String(b); break
	hw.ausruestung["CHEST"] = {"uid": 990, "base": schwer, "rarity": "COMMON", "ilvl": 1, "rolls": []}
	spiel.schleichen_um()
	pruefe(not spiel.held.schleicht and ui.notiz_feld != null and (ui.notiz_feld.get_child(0) as Label).text == Schleichen.KLIRRT["de"], "schwere Rüstung (%s): kein Schleichen, mit Satz" % schwer)
	hw.ausruestung["CHEST"] = brust
	schleiche(true)
	hw.ausruestung["CHEST"] = {"uid": 990, "base": schwer, "rarity": "COMMON", "ilvl": 1, "rolls": []}
	spiel._schleichen_takt()
	pruefe(not spiel.held.schleicht, "schwere Rüstung angelegt: das Schleichen endet")
	if brust == null: hw.ausruestung.erase("CHEST")
	else: hw.ausruestung["CHEST"] = brust
	# Last: über der Grenze zu laut (Chef 10.12., 07:32)
	schleiche(true)
	spiel.zustand.taschen["wolf_pelt"] = 9999
	var last_da: float = Tragkraft.last(hw, spiel.zustand)
	spiel._schleichen_takt()
	pruefe(last_da > Tragkraft.grenze(hw, spiel.zustand) and not spiel.held.schleicht, "über der Tragkraft (%s): das Schleichen endet" % Tragkraft.anzeige(hw, spiel.zustand))
	spiel.schleichen_um()
	pruefe(not spiel.held.schleicht and (ui.notiz_feld.get_child(0) as Label).text.contains(Tragkraft.anzeige(hw, spiel.zustand)), "und lässt sich nicht einschalten, mit Angabe der Last")
	spiel.zustand.taschen.erase("wolf_pelt")
	# Tempo: geduckt langsamer, nie rennend
	spiel.held.setze(Vector2i(16, 9), "DOWN")
	var tempo := []
	for an in [false, true]:
		schleiche(an)
		spiel.held.richtung = Vector3(0, 0, 1); spiel.held.laeuft = true
		for i in 25: spiel.held._process(0.033)
		tempo.append(spiel.held.tempo_jetzt)
		spiel.held.halt(); spiel.held.richtung = Vector3.ZERO; spiel.held.laeuft = false
		spiel.held.setze(Vector2i(16, 9), "DOWN")
	pruefe(tempo[1] > 0.1 and tempo[1] < tempo[0] * 0.75, "geduckt langsamer als sonst: %s" % [tempo])
	schleiche(false)

func _bemerken() -> void:
	geuebt(10)
	var t := Vector2i(15, 9)
	var weit: int = spiel.herde.reichweite()
	# Held drei Felder hinter dem Goblin: aufrecht bemerkt er ihn, geduckt nicht
	for an in [false, true]:
		schleiche(false)
		var s := stelle("goblin", t, Vector2i(0, -1), t + Vector2i(0, 3))
		schleiche(an)
		zeit(3.0)
		pruefe(s.jagt != an, "drei Felder hinter ihm (sieht %d weit), geduckt %s: jagt %s" % [weit, an, s.jagt])
	# ein Baum dazwischen verdeckt ihn (Karte: T bei (11..13, 12)), freies Feld nicht
	var k: Karte = spiel.karte
	pruefe(Schleichen.verdeckt(k, k.kachel_pos(Vector2i(13, 11)), k.kachel_pos(Vector2i(13, 14))) and not Schleichen.verdeckt(k, k.kachel_pos(Vector2i(9, 10)), k.kachel_pos(Vector2i(13, 10))), "ein Baum zwischen beiden verdeckt ihn, freies Feld nicht")
	pruefe(Schleichen.koerper("Hügelvolk", "schlank") < Schleichen.koerper("Mensch", "normal") and Schleichen.koerper("Orkblütiger", "kraeftig") > 1.0, "Volk und Statur zählen")
	pruefe(Schleichen.licht("boar", true, false) < 1.0 and Schleichen.licht("boar", true, true) == 1.0 and Schleichen.licht("wolf", true, false) == 1.0 and Schleichen.licht("boar", false, false) == 1.0, "im Dunkeln sieht schlechter, wer keine Nachtsicht hat; eigenes Licht verrät")
	# vor seinen Augen horcht er auf, das ist noch keine Jagd; bleibt der Held, jagt er
	schleiche(true)
	var s := stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 1))
	h.schritt(0.05)
	pruefe(s.stutzt and s.verdacht > 0.0 and s.verdacht < 1.0 and not s.jagt and s.ausruf.visible and s.ausruf.modulate != Streuner.AUSRUF_ROT, "vor seinen Augen: er stutzt, blasses Zeichen (%.2f)" % s.verdacht)
	zeit(4.0)
	pruefe(s.jagt or not angriffe.is_empty(), "bleibt der Held dort, ist er bemerkt")
	# rechtzeitig weg: er beruhigt sich
	s = stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 1))
	for i in 4: h.schritt(0.05)
	var v := s.verdacht
	spiel.held.setze(t + Vector2i(0, 4), "DOWN")
	s.naechst_ms = h.jetzt + 60000     # er bleibt stehen: sein zufälliger Gang führte sonst manchmal wieder zum Helden
	zeit(3.0)
	pruefe(v > 0.0 and s.verdacht == 0.0 and not s.jagt, "rechtzeitig zurück: Verdacht %.2f vergeht (danach %.2f, jagt %s, bei %s)" % [v, s.verdacht, s.jagt, s.kachel])
	# Aus- und Einschalten löscht den Verdacht nicht
	s = stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 1))
	for i in 4: h.schritt(0.05)
	v = s.verdacht
	schleiche(false); s.naechst_ms = h.jetzt + 500; h.schritt(0.001); schleiche(true)
	pruefe(s.verdacht >= v, "Aus- und Einschalten beruhigt niemanden")
	# aufrecht: vor seinen Augen bleibt der Verdacht, ungesehen vergeht er, und zwar nicht schneller als geduckt
	s = stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 1))
	schleiche(false)
	s.verdacht = 0.8
	for i in 20: h._horche(s, 0.05, spiel.held.position, true)
	pruefe(s.verdacht == 0.8, "aufrecht in seiner Sicht: der Verdacht bleibt (%.2f)" % s.verdacht)
	var rest := []
	for an in [false, true]:
		s = stelle("goblin", t, Vector2i(0, -1), t + Vector2i(0, weit + 2))
		schleiche(an)
		s.verdacht = 0.8
		for i in 10: h._horche(s, 0.05, spiel.held.position, true)
		rest.append(s.verdacht)
	pruefe(rest[0] < 0.8 and rest[0] > 0.0 and is_equal_approx(rest[0], rest[1]), "ungesehen vergeht er langsam, aufrecht wie geduckt: %s" % [rest])
	schleiche(false)
	s.verdacht = 0.8
	for i in 200: h._horche(s, 0.05, spiel.held.position, true)
	pruefe(s.verdacht == 0.0 and not s.ausruf.visible, "nach einer Weile ist er ganz vergangen, ohne Zeichen")
	# ein Begleiter, der ihn sieht, hält den Verdacht wach
	s = stelle("goblin", t, Vector2i(0, -1), t + Vector2i(0, weit + 2), 1)
	wach(s.gefolge[0], Vector2(t) + Vector2(0.5, weit), 0.0)
	s.verdacht = 0.8
	for i in 10: h._horche(s, 0.05, spiel.held.position, true)
	pruefe(s.verdacht == 0.8, "sein Begleiter sieht ihn noch: der Verdacht bleibt (%.2f)" % s.verdacht)

## die Grundsicht ist geduckt für alle gleich, und jeder Gegner achtet verschieden scharf auf einen Schleichenden
func _aufmerksam() -> void:
	var hw: BrsHeld = spiel.held_werte()
	var vert: Dictionary = hw.verteilt.duplicate()
	var felder := int(BrsHeld.welt()["bemerken_felder"])
	var auf_ := []
	var ab := []
	for g in [3, 12]:
		hw.verteilt["gewandtheit"] = g
		auf_.append(h.reichweite()); ab.append(h.reichweite(true))
		pruefe(h.reichweite() - h.reichweite(true) == hw.bemerkt_aus() - felder, "Gewandtheit %d: aufrecht sehen sie ihn aus %d Feldern, wie ohne Schleichen" % [g, h.reichweite()])
	pruefe(ab[0] == ab[1] and auf_[1] < auf_[0], "geduckt zählt die Gewandtheit nicht (%s), aufrecht schon (%s)" % [ab, auf_])
	# der Gewandte, einen halben Schritt außer Sicht: auch der Schärfste sieht ihn geduckt nicht weiter als aufrecht
	geuebt(0)
	schleiche(true)
	var t := Vector2i(15, 9)
	var spanne: Array = Schleichen.werte()["aufmerksam"]
	var s := stelle("goblin", t, Vector2i(0, 1), t)
	s.aufmerksam = spanne[1]
	spiel.held.richtung = Vector3(0, 0, 1)
	h._horche(s, 0.05, s.position + Vector3(0, 0, (auf_[1] + 0.5) * Karte.TS), true)
	pruefe(not s.stutzt, "geduckt sieht ihn keiner weiter als aufrecht (%d Felder)" % auf_[1])
	hw.verteilt["gewandtheit"] = 3
	# derselbe Platz hinter ihm: der Schärfste horcht auf, der Trägste nicht
	var mitte := Schleichen.reichweite(felder, 180.0, Schleichen.koennen(hw), true) * Schleichen.koerper(hw.volk, String(spiel.zustand.aussehen.get("statur", "normal")))
	var hoert := []
	for x in spanne:
		s = stelle("goblin", t, Vector2i(0, -1), t)
		s.aufmerksam = x
		spiel.held.richtung = Vector3(0, 0, 1)
		h._horche(s, 0.05, s.position + Vector3(0, 0, mitte * Karte.TS), true)
		hoert.append(s.stutzt)
	pruefe(hoert == [false, true], "%.1f Felder hinter ihm horcht der Schärfste auf, der Trägste nicht: %s" % [mitte, hoert])
	hw.verteilt = vert
	# einmal gezogen, mit ihm gemerkt, und kein anderer Wurf verschiebt sich
	var d: Dictionary = s.als_daten()
	pruefe(Streuner.aus_daten(d, spiel.karte).aufmerksam == s.aufmerksam, "seine Aufmerksamkeit bleibt, wenn der Held die Karte verlässt")
	var folge := []
	for fest in [true, false]:
		var e := d.duplicate()
		if not fest: e.erase("aufmerksam")
		h.zufall.seed = 5
		var n: Streuner = h._zeige(e)
		folge.append(h.zufall.state)
		pruefe(n.aufmerksam >= spanne[0] and n.aufmerksam <= spanne[1] and e["aufmerksam"] == n.aufmerksam, "gezogen in der Spanne: %.2f" % n.aufmerksam)
		h.liste.erase(n); h._raeume(n)
	pruefe(folge[0] == folge[1], "der Wurf verschiebt keinen anderen")
	geuebt(10)
	schleiche(false)

## Bilder (0,05 s) mit laufender Herde: [Zeichen je Bild: "" keins, "w" weiß, "r" rot; Herzschläge; Bild, in dem er zu jagen begann]
func schau(s: Streuner, bilder: int, ende := Callable()) -> Array:
	var z := []
	var schlag := 0
	var jagd := -1
	for i in bilder:
		var vor := s.herz_ab
		h.schritt(0.05)
		z.append("" if not s.ausruf.visible else ("r" if s.ausruf.modulate == Streuner.AUSRUF_ROT else "w"))
		if s.herz_ab != vor: schlag += 1
		if s.jagt and jagd < 0: jagd = i
		if not angriffe.is_empty() or (ende.is_valid() and ende.call()): break
	return [z, schlag, jagd]

## Das Zeichen sagt die Wahrheit: rot, sobald er entdeckt ist, auch wenn die Jagd erst danach beginnt. Wer nicht jagt (Wanderer, oder der
## Held ist ihm viel zu stark), hört nach dem Bemerken auf zu horchen und tut, was er ohne Schleichen täte
func _zeichen() -> void:
	geuebt(10)
	h.aus = false
	var t := Vector2i(15, 9)
	var hw: BrsHeld = spiel.held_werte()
	schleiche(true)
	h.zufall.seed = 3
	var s := stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 2))
	var a := schau(s, 60, func() -> bool: return s.jagt)
	var voll: int = a[0].find("r")
	pruefe(a[0][0] == "w" and voll > 0 and voll < a[2] and not a[0].slice(voll).has("w") and not a[0].has(""), "Jäger: erst weiß, rot ab der Entdeckung, vor der Jagd (Bild %d): %s" % [a[2], a[0]])
	pruefe(a[2] >= 8, "die Jagd beginnt nicht früher als horchen_ms (Bild %d)" % a[2])
	# Begegnung: Riesenratte; sie steht vor ihm, danach darf sie gehen
	var stufe := hw.stufe
	for fall in ["giant_rat", "goblin"]:
		schleiche(true)
		hw.stufe = int(spiel.karte.daten.get("stufe", 1)) + 5 if fall == "goblin" else stufe     # vor dem Starken hat der Goblin Angst
		s = stelle(fall, t, Vector2i(0, 1), t + Vector2i(0, 2), 0)
		a = schau(s, 60, func() -> bool: return s.verdacht >= 1.0)
		pruefe(a[0][0] == "w" and a[1] == 1, "%s horcht auf wie die anderen: %s" % [fall, a])
		pruefe(not h.erschlichen(s), "%s hat ihn bemerkt: Angreifen ist kein Anschleichen mehr" % fall)
		s.blick = Vector2i(1, 0)     # nicht der Blick des Helden: von hinten begönne er auch aufrecht
		pruefe(h.eroeffnung(s) == "NORMAL", "%s hat ihn bemerkt: der Held beginnt nicht" % fall)
		s.blick = Vector2i(0, 1)
		a = schau(s, 80, func() -> bool: return s.verdacht <= 0.0)     # danach dürfte er wieder aufhorchen
		pruefe(not a[0].has("w") and not a[0].has("r") and a[1] == 0 and a[2] < 0, "%s: Zeichen weg, Herz still, keine Jagd: %s" % [fall, a])
		pruefe(s.gang != null or s.kachel != t, "%s steht nicht länger gebannt (bei %s)" % [fall, s.kachel])
		# außer Sicht vergisst sie, danach horcht sie von Neuem auf
		spiel.held.setze(t + Vector2i(0, 7), "DOWN")
		for i in 60: h._horche(s, 0.05, spiel.held.position, true)
		pruefe(s.verdacht == 0.0 and h.erschlichen(s), "%s vergisst ihn außer Sicht (%.2f)" % [fall, s.verdacht])
		s = stelle(fall, t, Vector2i(0, 1), t + Vector2i(0, 2), 0)
		pruefe(schau(s, 1)[0] == ["w"], "%s horcht danach wieder auf" % fall)
	hw.stufe = stufe
	schleiche(false)

func _beginn() -> void:
	geuebt(10)
	var t := Vector2i(15, 9)
	for art in ["wolf", "goblin", "boar", "stirge"]:
		schleiche(true)
		var s := stelle(art, t, Vector2i(1, 0), t + Vector2i(0, 1))
		h.greife_an(s)
		pruefe(angriffe.size() == 1 and angriffe[0][1] == "HERO_FIRST" and h.erschlichen(s), "%s, unbemerkt von der Seite: der Held beginnt %s" % [art, angriffe])
		s = stelle(art, t, Vector2i(1, 0), t + Vector2i(0, 1))
		schleiche(false)
		h.greife_an(s)
		pruefe(angriffe.size() == 1 and angriffe[0][1] == "NORMAL" and not h.erschlichen(s), "%s, aufrecht von der Seite: wie bisher %s" % [art, angriffe])
	# hineinlaufen zählt wie der Knopf
	schleiche(true)
	var l := stelle("goblin", t, Vector2i(1, 0), t + Vector2i(0, 1))
	spiel.held.position = l.position + Vector3(0, 0, 0.5)
	h.schritt(0.05)
	pruefe(angriffe.size() == 1 and angriffe[0][1] == "HERO_FIRST", "unbemerkt hineingelaufen: der Held beginnt %s" % [angriffe])
	# bemerkt: kein Vorteil
	var b := stelle("goblin", t, Vector2i(1, 0), t + Vector2i(0, 1))
	b.jagt = true
	h.greife_an(b)
	pruefe(angriffe[0][1] == "NORMAL" and not h.erschlichen(b), "wer schon gejagt wird, überrascht niemanden")

func _bosse() -> void:
	geuebt(100)
	var t := Vector2i(15, 9)
	for art in ["dire_wolf", "bugbear", "hobgoblin_captain"]:
		schleiche(true)
		var s := stelle(art, t, Vector2i(1, 0), t + Vector2i(0, 1))
		h.greife_an(s)
		pruefe(angriffe.size() == 1 and angriffe[0][1] == "NORMAL" and not h.erschlichen(s), "%s ist wachsam: %s" % [art, angriffe])
		# aufrecht wie bisher: von hinten beginnt der Held, von der Seite nicht (Bello 28.12.)
		schleiche(false)
		for blick in [Vector2i(0, 1), Vector2i(1, 0)]:
			s = stelle(art, t, blick, t + Vector2i(0, -1))
			spiel.held.rotation.y = 0.0
			h.greife_an(s)
			pruefe(angriffe[0][1] == ("HERO_FIRST" if blick.y == 1 else "NORMAL"), "%s, der Held aufrecht, Blick %s: %s" % [art, blick, angriffe[0][1]])

## [b] wach auf [ort] (Felder) mit Drehung [yaw]
func wach(b: Begleiter, ort: Vector2, yaw: float) -> void:
	if h._zu.is_empty(): h._zu_neu()     # sonst beim ersten Bild des Rudels
	b.wache(h.jetzt)
	b.ort = ort * Karte.TS
	b.position = Vector3(b.ort.x, 0, b.ort.y)
	b.gedreht = yaw

## Höhe des Kopfs über dem Boden (m), 0 ohne Gerüst
func kopf() -> float:
	var sk := Gebiet.finde(spiel.held.modell, "Skeleton3D") as Skeleton3D
	if sk == null or sk.find_bone("Head") < 0: return 0.0
	return (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin).y - spiel.held.global_position.y

## Die Schleichbewegungen ändern keine andere Haltung: weder im Kampf (HeldFigur.baue) noch auf der Karte, auch nicht nach dem Schleichen
func _ruecken() -> void:
	if not gebaut("Rumpf nach dem Schleichen"): return
	var m := HeldFigur.baue({"herkunft": "Wanderer", "volk": "HUMAN", "aussehen": HeldFigur.vorgabe("Wanderer"), "ausruestung": {}}, [])
	var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
	var frisch := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var b := frisch.find_bone("spine_01")
	var soll := frisch.get_bone_pose_rotation(b)
	var an := ap.get_animation("Stehen")
	var spur := range(an.get_track_count()).any(func(t): return String(an.track_get_path(t)).ends_with(":spine_01") and an.track_get_type(t) == Animation.TYPE_ROTATION_3D)
	pruefe(ap.has_animation(HeldFigur.SCHLEICH_GANG) and not spur, "die Schleichbewegung gibt dem Stand im Kampf keine Rumpfspur")
	m.free()
	var sk := Gebiet.finde(spiel.held.modell, "Skeleton3D") as Skeleton3D
	b = sk.find_bone("spine_01")
	schleiche(false)
	for i in 40: await process_frame
	var vor := rad_to_deg(sk.get_bone_pose_rotation(b).angle_to(soll))
	schleiche(true)
	for i in 40: await process_frame
	var duckt := rad_to_deg(sk.get_bone_pose_rotation(b).angle_to(soll))
	schleiche(false)
	for i in 60: await process_frame
	var nach := rad_to_deg(sk.get_bone_pose_rotation(b).angle_to(soll))
	pruefe(vor < 0.5 and nach < 0.5 and duckt > 1.0, "der Rumpf steht vor und nach dem Schleichen gleich (%.1f / %.1f Grad, geduckt %.1f)" % [vor, nach, duckt])

## Handeln beendet das Schleichen nicht (Chef 28.12., 18:43): lesen, ansehen, Truhe, pflücken
func _handeln() -> void:
	geuebt(10)
	var t := Vector2i(15, 9)
	schleiche(true)
	spiel.ui.sage([{"text": "Ein Schild."}])
	spiel._schleichen_takt()
	pruefe(spiel.held.schleicht, "Schild oder Ansehen: er bleibt geduckt")
	spiel.ui.weiter(); spiel.ui.weiter()
	spiel.spiele([{"art": "gold", "anzahl": 1}])
	spiel._schleichen_takt()
	pruefe(spiel.held.schleicht and spiel.ui.spricht(), "Fund aus einer Truhe: er bleibt geduckt")
	while spiel.ui.spricht(): spiel.ui.weiter()
	spiel.oeffne_brett()
	spiel._schleichen_takt()
	pruefe(spiel.held.schleicht, "Anschlagbrett: er bleibt geduckt")
	spiel._brett_wahl("")
	# aus der Tasche gegessen: danach steht er wieder geduckt, auch wenn Losgehen es abbricht
	for bricht_ab in [false, true]:
		spiel.held.setze(t, "DOWN")
		h.aus = true
		for i in 60: await process_frame
		var geduckt := kopf()
		if spiel.held.iss() <= 0.0:
			print("ohne Kaufmodelle: Essen beim Schleichen nicht geprüft")
			break
		var beim := 0.0
		for i in 240:
			await process_frame
			beim = maxf(beim, kopf())
			if bricht_ab and i == 30: spiel.held.richtung = Vector3(0, 0, -1)
			if spiel.held.essen_bis < 0.0: break
		spiel.held.richtung = Vector3.ZERO
		for i in 90: await process_frame
		pruefe(spiel.held.schleicht and spiel.held.essen_bis < 0.0 and absf(kopf() - geduckt) < 0.05, "nach dem Essen (abgebrochen %s) wieder geduckt: Kopf %.2f m, vorher %.2f m, beim Essen bis %.2f m" % [bricht_ab, kopf(), geduckt, beim])
		print("ESSEN GEDUCKT Kopf vorher %.2f, beim Essen %.2f, danach %.2f m" % [geduckt, beim, kopf()])
	await _tasche(t)
	h.aus = false
	# „Pfluecken“ (im Stehen gebückt) fehlt am Windows-Rechner; dort steht dafür das Stehen, auch darin kommt er nie so tief wie geduckt
	var ap: AnimationPlayer = spiel.held.anim
	if ap != null and ap.has_animation("Aufheben") and not ap.has_animation("Pfluecken"): ap.get_animation_library("").add_animation("Pfluecken", ap.get_animation("Stehen").duplicate())
	# ein Kraut mit beiden Bewegungen: geduckt hin, geduckt wieder auf, der Verdacht der Gegner bleibt
	for zug in 2:
		var gepflueckt := false
		var steht := 0.0
		var hoch := 0.0
		var ruck := 0.0
		var bewegt := ""
		var s: Streuner
		for y in spiel.karte.hoehe:
			for x in spiel.karte.breite:
				var kraut := Vector2i(x, y)
				if gepflueckt or not spiel.kraut_da(kraut) or not spiel.karte.begehbar(kraut): continue
				s = stelle("goblin", t, Vector2i(0, -1), kraut)
				s.verdacht = 0.5
				h.aus = true
				schleiche(true)
				for i in 40: await process_frame
				steht = kopf(); hoch = 0.0; bewegt = ""; ruck = 0.0
				var vor := steht
				spiel.sammel_zug = zug
				spiel.sammle(kraut)
				for i in 240:
					await process_frame
					if spiel.held.sammelt(): bewegt = spiel.held.anim.current_animation
					ruck = maxf(ruck, absf(kopf() - vor))
					vor = kopf()
					if bewegt != "": hoch = maxf(hoch, vor)   # ab dem Griff; im Gang davor wippt der Kopf
				gepflueckt = not spiel.kraut_da(kraut)
		pruefe(gepflueckt and spiel.held.schleicht, "Kraut gepflückt, er bleibt geduckt")
		if bewegt != "": pruefe(hoch < steht + 0.06 and ruck < 0.09, "%s: beim Pflücken richtet er sich nicht auf und springt nicht: Kopf %.2f m, geduckt %.2f m, größter Schritt je Bild %.2f m" % [bewegt, hoch, steht, ruck])
		else: print("ohne Kaufmodelle: Bewegung beim Pflücken nicht geprüft")
		pruefe(s.verdacht == 0.5, "Pflücken ändert den Verdacht nicht (%.2f)" % s.verdacht)
		h.aus = false
	# einmal tippen an, noch einmal aus; der Ring gibt geduckt nur die Richtung
	schleiche(false)
	var kn: AktionsKnopf = spiel.ui.schleich_knopf
	kn.button_down.emit(); kn.button_up.emit()
	pruefe(spiel.held.schleicht and not kn.matt and not kn.gesperrt, "einmal tippen: geduckt")
	spiel.held.richtung = Vector3(1, 0, 0)
	spiel.laufen_will = true
	for i in 5: await process_frame
	pruefe(spiel.held.schleicht and not spiel.held.laeuft, "weit über den Ring: er bleibt geduckt und rennt nicht")
	spiel.held.richtung = Vector3.ZERO
	spiel.laufen_will = false
	kn.button_down.emit(); kn.button_up.emit()
	pruefe(not spiel.held.schleicht and kn.matt, "noch einmal tippen: aufrecht")
	schleiche(false)

## Höhe des Beckens über dem Boden (m)
func becken() -> float:
	var sk := Gebiet.finde(spiel.held.modell, "Skeleton3D") as Skeleton3D
	return (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("pelvis")).origin).y - spiel.held.global_position.y

## Essen und Trinken aus der Tasche: geduckt steht er nicht auf, in beiden Schrittstellungen, auch wenn Losgehen es abbricht oder die Taste
## währenddessen umschaltet; danach ist nichts übrig (Pose, Waffe, Bewegung). Aufrecht laufen dieselben Bewegungen wie ohne Schleichen
const TASCHE_HOCH_M := 0.03     # so viel höher als im geduckten Stand kommt das Becken höchstens
const TASCHE_RUCK_M := 0.03     # so weit rücken Kopf und Becken in einem Bild (1/30 s) höchstens; beim Umschalten höchstens so viel mehr als ohne Essen
func _tasche(t: Vector2i) -> void:
	var held: Held = spiel.held
	if held.anim == null or held.feuerhaende == null or not held.anim.has_animation("Ruhe_Trinken"):
		print("ohne Kaufmodelle: Trinken beim Schleichen nicht geprüft")
		return
	var sk := Gebiet.finde(held.modell, "Skeleton3D")
	var sonst := {}     # Ruck je Bild, wenn die Taste ohne Essen umschaltet
	for fall in ["an", "aus"]:
		schleiche(fall == "aus")
		for i in 60: await process_frame
		var vor := [becken(), kopf()]
		spiel.schleichen_um()
		sonst[fall] = 0.0
		for i in 60:
			await process_frame
			var jetzt := [becken(), kopf()]
			sonst[fall] = maxf(sonst[fall], maxf(absf(jetzt[0] - vor[0]), absf(jetzt[1] - vor[1])))
			vor = jetzt
	for was in ["essen", "trinken"]:
		var aufrecht: String = "Stehen" if was == "essen" else "Ruhe_Trinken"
		for fall in ["geduckt", "rechts", "losgehen", "aus", "an", "aufrecht"]:
			held.richtung = Vector3.ZERO
			held.setze(t, "DOWN")
			var duckt: bool = fall not in ["an", "aufrecht"]
			schleiche(duckt)
			if fall == "rechts": held.anim.play(Held.SCHLEICH_STAND[1])
			for i in 60: await process_frame
			var stand := held.anim.current_animation
			var tief := becken()
			var hoch := 0.0
			var ruck := 0.0
			var vor := [becken(), kopf()]
			var namen := {}
			if was == "essen": held.iss()
			else: held.trinke("potion")
			for i in 170:
				await process_frame
				var jetzt := [becken(), kopf()]
				ruck = maxf(ruck, maxf(absf(jetzt[0] - vor[0]), absf(jetzt[1] - vor[1])))
				vor = jetzt
				if held.essen_bis >= 0.0 or held.trinken_bis >= 0.0:     # danach geht er vielleicht, im Gang steht das Becken höher
					hoch = maxf(hoch, jetzt[0])
					namen[String(held.anim.current_animation)] = true
				if i == 40:
					if fall == "losgehen": held.richtung = Vector3(0, 0, -1)
					if fall == "aus" or fall == "an": spiel.schleichen_um()
				if i == 60: held.richtung = Vector3.ZERO
			var wer := "%s, %s" % [was, fall]
			var leer: bool = held.essen_bis < 0.0 and held.trinken_bis < 0.0 and held.feuerhaende.pose == "" and held.feuerhaende.w <= 0.0 and held.trage_weg == null and held.feuerhaende.abgelegt.is_empty()
			pruefe(leer and sk.get_children().all(func(k): return not (k is Tragen) or k.active), wer + ": danach ist die Hand leer und die Waffe zurück")
			var am_ende: bool = fall not in ["aus", "aufrecht"]
			pruefe(held.schleicht == am_ende and held.anim.current_animation in (Held.SCHLEICH_STAND if am_ende else ["Stehen"]), "%s: danach %s" % [wer, held.anim.current_animation])
			pruefe(ruck < TASCHE_RUCK_M + float(sonst.get(fall, 0.0)), "%s: kein Ruck (%.3f m je Bild, ohne Essen umgeschaltet %.3f)" % [wer, ruck, sonst.get(fall, 0.0)])
			if fall in ["geduckt", "rechts"]: pruefe(held.anim.current_animation == stand, "%s: derselbe Fuß bleibt vorn (%s)" % [wer, stand])
			if fall in ["geduckt", "rechts", "losgehen"]: pruefe(hoch < tief + TASCHE_HOCH_M, "%s: er steht nicht auf: Becken %.2f m, geduckt %.2f m" % [wer, hoch, tief])
			if fall == "aufrecht": pruefe(namen.keys() == [aufrecht], "%s: die Bewegung wie bisher %s" % [wer, namen.keys()])
	schleiche(true)

## Begleiter eines Rudels (begleiter.gd): sie sehen mit; wer unbemerkt in einen hineinschleicht, beginnt den Kampf
func _rudel() -> void:
	geuebt(10)
	var t := Vector2i(15, 9)
	var mitte := Vector2(t) + Vector2(0.5, 0.5)
	for sieht in [false, true]:
		schleiche(true)
		var s := stelle("goblin", t, Vector2i(0, -1), t + Vector2i(0, 3), 1)     # der Anführer sieht fort, drei Felder weit
		wach(s.gefolge[0], mitte + Vector2(0, 1.0), 0.0 if sieht else PI)
		h._horche(s, 0.05, spiel.held.position, true)
		pruefe(s.stutzt == sieht, "der Anführer sieht fort, sein Begleiter %s: aufgehorcht %s" % ["her" if sieht else "auch", s.stutzt])
	for an in [true, false]:
		schleiche(an)
		var s := stelle("goblin", t, Vector2i(1, 0), t + Vector2i(0, 3), 1)
		var b: Begleiter = s.gefolge[0]
		wach(b, mitte + Vector2(0, 2.0), PI / 2)
		spiel.held.position = b.position + Vector3(0, 0, 0.6)
		spiel.held.rotation.y = PI
		spiel.held.richtung = Vector3(0, 0, -1)
		h.schritt(0.02)
		pruefe(angriffe.size() == 1 and angriffe[0][2] == s and angriffe[0][1] == ("HERO_FIRST" if an else "NORMAL"), "in einen Begleiter hinein, geduckt %s: %s" % [an, angriffe])
		spiel.held.richtung = Vector3.ZERO

## Grimmzahns Leibwache: wie im Rudel, wer in sie hineinläuft, beginnt keinen Kampf, auch geduckt nicht
func _leibwache() -> void:
	stelle("goblin", Vector2i(15, 9), Vector2i(1, 0), Vector2i(16, 9))
	spiel.zustand.flaggen.erase(Geschichte.GRIMFANG_DEFEATED)
	Herde.bestand["deep_forest"] = []
	spiel.betrete("deep_forest", Vector2i(22, 12), "UP")
	for i in 5: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()

	h = spiel.herde
	angriffe.clear()
	h.kampf.disconnect(spiel._kampf_auf_karte)
	h.kampf.connect(func(m, e, w): angriffe.append([m, e, w]))
	h.frieden_bis = 0
	if h._zu.is_empty(): h._zu_neu()
	if not gebaut("Grimmzahns Leibwache"): return     # ohne sein Modell steht er nicht auf der Karte (leute.gd alle)
	pruefe(h.gaeste.size() == 1 and not h.gaeste[0].gefolge.is_empty(), "Grimmzahn hat seine Leibwache")
	schleiche(true)
	for b: Begleiter in h.gaeste[0].gefolge if h.gaeste.size() == 1 else []:
		b.wache(h.jetzt)
		spiel.held.position = b.position + Vector3(0, 0, 0.6)
		spiel.held.rotation.y = PI
		spiel.held.richtung = Vector3(0, 0, -1)
		h.schritt(0.02)
	pruefe(spiel.held.schleicht and angriffe.is_empty(), "geduckt in seine Leibwache: kein Kampf %s" % [angriffe])
	spiel.held.richtung = Vector3.ZERO

func _enden() -> void:
	geuebt(10)
	h.aus = true
	var daten: String = JSON.stringify(spiel.zustand.als_daten())
	schleiche(true)
	pruefe(JSON.stringify(spiel.zustand.als_daten()) == daten, "Schleichen steht nicht im Spielstand")
	spiel.spiele([{"art": "sagen", "wer": {"de": "Jorin", "en": "Jorin"}, "text": {"de": "…", "en": "…"}}])
	spiel._schleichen_takt()
	pruefe(not spiel.held.schleicht, "Reden mit einer Person beendet das Schleichen")
	while spiel.ui.spricht(): spiel.ui.weiter()
	schleiche(true)
	spiel.rast_ort = "feuer"; spiel._schleichen_takt(); spiel.rast_ort = ""
	pruefe(not spiel.held.schleicht, "Rast beendet das Schleichen")
	schleiche(true)
	spiel.im_kampf = true; spiel._schleichen_takt(); spiel.im_kampf = false
	pruefe(not spiel.held.schleicht, "Kampf beendet das Schleichen")
	var zu_fuss := gebaut("zu Fuß in ein anderes Gebiet")     # ohne gebaute Karte führt der Weg in den Kampf statt ins Gebiet (spiel.gd _geh_hinaus)
	# zu Fuß weiter: wo Gegner umgehen, kommt er geduckt an, im Dorf richtet er sich auf, die Taste ist dort grau
	for e in [["forest", true], ["deep_forest", true], ["forest", true], ["village", false]]:
		var ziel: String = e[0]
		schleiche(true)
		var aus := {}
		for y in spiel.karte.hoehe:
			for x in spiel.karte.breite:
				var a: Dictionary = spiel.karte.ausgang(Vector2i(x, y))
				if a.has("ziel") and String(a["ziel"].get("karte", "")) == ziel: aus = a
		pruefe(not aus.is_empty(), "Ausgang von %s nach %s" % [spiel.karte.id, ziel])
		if aus.is_empty(): break
		if not zu_fuss:
			spiel.betrete(ziel, Vector2i(int(aus["ziel"]["x"]), int(aus["ziel"]["y"])), String(aus["ziel"]["blick"]))
			while spiel.ui.spricht(): spiel.ui.weiter()
			continue
		await spiel.geh_hinaus(aus)
		await process_frame
		spiel._schleichen_takt()
		var gegner: bool = ziel != "village"
		pruefe(spiel.karte.id == ziel and spiel.held.schleicht == e[1] and spiel.ui.schleich_knopf.gesperrt != gegner and spiel.ui.schleich_knopf.matt != e[1], "zu Fuß nach %s: geduckt %s (Karte %s, geduckt %s, grau %s, matt %s)" % [ziel, e[1], spiel.karte.id, spiel.held.schleicht, spiel.ui.schleich_knopf.gesperrt, spiel.ui.schleich_knopf.matt])
		while spiel.ui.spricht(): spiel.ui.weiter()
	schleiche(true)
	for l in spiel.leute_liste():
		if spiel.spricht_was(l):
			spiel.sprich(l)
			break
	pruefe(not spiel.held.schleicht, "wer angesprochen wird, sieht ihn aufrecht")
	while spiel.ui.spricht(): spiel.ui.weiter()

## Übung (Chef 28.12., 22:40): gelungen und bemerkt zählen sofort, jeder Gegner einmal; ein bloßes Aufhorchen zählt nicht
func _uebung() -> bool:
	var f := Schleichen.FERTIGKEIT
	var w := Schleichen.werte()
	var z: Zustand = spiel.zustand
	var t := Vector2i(15, 9)
	spiel.betrete("forest", Vector2i(16, 9), "DOWN")
	h = spiel.herde
	h.kampf.disconnect(spiel._kampf_auf_karte)
	h.kampf.connect(func(m, e, wer): angriffe.append([m, e, wer]))
	h.aus = false
	var alt := [z.brs, z.fert, z.brs_stufe, spiel.werte]
	var b := BrsHeld.neu("Mensch", "Wachsoldat")
	b.ausstatten()
	z.brs = b.als_daten(); z.fert = {}; z.brs_stufe = {}
	spiel.werte = null
	var stand := z.fertigkeiten_stand()
	stand["werte"][f] = 10; stand["uebung"][f] = 0.0
	var lauf := func() -> float: return float(stand["uebung"].get(f, 0.0)) + BrsFertigkeit.bedarf(10) * (int(stand["werte"][f]) - 10)
	var je := func(s: Streuner) -> float: return BrsFertigkeit.faktor(Begleiter.gruppe(s.art).reduce(func(a, x): return maxi(a, Kampfuebung.stufe_von(x)), 0), z.stufe())
	# aufhorchen: noch nichts
	schleiche(true)
	var s := stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 2))
	spiel.held.richtung = Vector3(0, 0, 1)     # er geht, sonst sieht ihn der Goblin dort nicht
	h.schritt(0.05)
	pruefe(s.stutzt and not s.jagt and lauf.call() == 0.0, "aufgehorcht: keine Übung")
	# bemerkt: der Fehlschlag zählt ein wenig, einmal
	for i in 200:
		if s.jagt: break
		h.schritt(0.05)
	pruefe(s.jagt and is_equal_approx(lauf.call(), float(w["uebung_bemerkt"]) * je.call(s)), "bemerkt: Übung %.2f" % lauf.call())
	var nach: float = lauf.call()
	s.jagt = false; s.verdacht = 0.0
	spiel.schleichen_geuebt(s, true)
	pruefe(lauf.call() == nach and Herde.bestand[spiel.karte.id][0].get("geuebt", false), "derselbe Gegner zählt kein zweites Mal, auch nicht nach dem Verlassen der Karte")
	# aufrecht bemerkt: kein Schleichen, keine Übung
	schleiche(false)
	s = stelle("goblin", t, Vector2i(0, 1), t + Vector2i(0, 2))
	for i in 200:
		if s.jagt: break
		h.schritt(0.05)
	pruefe(s.jagt and lauf.call() == nach, "aufrecht bemerkt: keine Übung")
	# gelungen, an einem neuen Gegner
	schleiche(true)
	s = stelle("goblin", t, Vector2i(0, -1), t + Vector2i(0, 1))
	spiel.schleichen_geuebt(s, true)
	pruefe(is_equal_approx(lauf.call() - nach, float(w["uebung"]) * je.call(s)), "unbemerkt heran: Übung %.2f, vor dem Kampf" % (lauf.call() - nach))
	z.fert_ev.clear()
	# Bewährungsprobe: Siege, vor denen er sich angeschlichen hat; verloren zählt nicht
	var u := Kampfuebung.new()
	u.gegner_hoechst = z.stufe(); u.erschlichen = true
	stand["werte"][f] = BrsFertigkeit.decke(stand, f)
	u.gutschreiben("LOST", stand, z.stufe_brs())
	var probe := [int(stand["probe"].get(f, 0))]
	u.gutschreiben("WON", stand, z.stufe_brs())
	probe.append(int(stand["probe"].get(f, 0)))
	pruefe(probe == [0, 1], "Bewährungsprobe: verloren, gewonnen %s" % [probe])
	z.brs = alt[0]; z.fert = alt[1]; z.brs_stufe = alt[2]; spiel.werte = alt[3]
	return true

## Jeder Held kann schleichen und wird besser (Chef 28.12., 20:10): einer ohne die Fertigkeit schleicht sich an, lernt sie und steigt
func _ungelernt() -> void:
	var f := Schleichen.FERTIGKEIT
	var z: Zustand = spiel.zustand
	var alt := [z.brs, z.fert, z.brs_stufe, spiel.werte]
	var b := BrsHeld.neu("Mensch", "Wachsoldat")
	b.ausstatten()
	z.brs = b.als_daten(); z.fert = {}; z.brs_stufe = {}
	spiel.werte = null
	var stand := z.fertigkeiten_stand()
	pruefe(Schleichen.hat(spiel.held_werte()) and not spiel.held_werte().fertigkeiten_jetzt().has(f) and not stand["bekannt"].has(f), "ein Wachsoldat hat Schleichen nicht, aber die Taste")
	spiel.betrete("forest", Vector2i(16, 9), "DOWN")
	h = spiel.herde
	h.kampf.disconnect(spiel._kampf_auf_karte)
	h.kampf.connect(func(m, e, w): angriffe.append([m, e, w]))
	h.aus = false
	var t := Vector2i(15, 9)
	var notiz := []
	for i in 12:
		schleiche(true)
		var s := stelle("goblin", t, Vector2i(0, -1), t + Vector2i(0, 3))
		s.aufmerksam = Schleichen.werte()["aufmerksam"][0]     # der Trägste: bei ihm gelingt es auch Ungeübten
		for n in 80:     # von hinten heran (richtung bleibt null, er zählt als stillhaltend: hier geht es um die Übung, nicht um die Quote)
			if not angriffe.is_empty() or s.jagt: break
			spiel.held.position.z -= spiel.karte.gehen * Karte.TS * float(Schleichen.werte()["tempo"]) * 0.05
			spiel.held.kachel = spiel.karte.pos_kachel(spiel.held.position)
			h.schritt(0.05)
			var m: Streuner = spiel.monster_vorn()
			if m != null and angriffe.is_empty(): h.greife_an(m)     # wie der Spieler: angreifen, sobald er vor ihm steht
		var gelang: bool = angriffe.size() == 1 and angriffe[0][1] == "HERO_FIRST" and h.erschlichen(s)
		if i == 0: pruefe(gelang, "ohne die Fertigkeit von hinten angeschlichen: %s" % [angriffe])
		var u := Kampfuebung.new()
		u.gegner_hoechst = z.stufe()
		u.erschlichen = gelang
		if gelang: spiel.schleichen_geuebt(s, true)
		notiz.append(spiel.fertigkeiten_nach_kampf(u, "WON"))
		if i == 0: pruefe(stand["bekannt"].has(f) and BrsFertigkeit.sichtbar(stand).has(f) and spiel.held_werte().fertigkeit(f) >= 1, "nach dem ersten Sieg kennt er Schleichen, es steht im Heldenblatt: Wert %d" % spiel.held_werte().fertigkeit(f))
	pruefe(spiel.held_werte().fertigkeit(f) >= 10, "weitere Siege heben es: Wert %d nach 12 Siegen, Notizen %s" % [spiel.held_werte().fertigkeit(f), notiz])
	z.brs = alt[0]; z.fert = alt[1]; z.brs_stufe = alt[2]; spiel.werte = alt[3]
