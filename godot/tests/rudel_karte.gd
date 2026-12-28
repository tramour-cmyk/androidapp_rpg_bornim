extends SceneTree
# Rudel auf der Karte (Chef 28.12.: „wenn die hintereinander herlaufen, dass die nicht wieder ineinander kollidieren und halbwegs
# natürlich trotzdem sich noch bewegen“) ohne Bild und ohne Modelle: herde.gd und begleiter.gd auf den echten Karten, fester Zufall,
# viele simulierte Sekunden. Gemessen je Bild: kleinste Luft zwischen den Leibern (Kapseln) eines Rudels und zu allen anderen, Mitte
# und Nase zu Bäumen, Wänden, Wasser; dazu Festklemmen, Zahl, Jagd, Flucht, Sieg, Hineinlaufen, Schalter, Schlaf, Kampfgruppe.
# Aufruf: im Ordner godot --headless -s res://tests/rudel_karte.gd [-- --lang]; maßgeblich ist die Zeile RUDELKARTE.

const DT := 1.0 / 30.0

class HeldStub extends Node3D:
	var kachel := Vector2i.ZERO
	var laeuft := false
	var geht_jetzt := false
	var schleicht := false
	func geht() -> bool: return geht_jetzt

class LichtStub extends RefCounted:
	func ist_nacht() -> bool: return false

class ZustandStub extends RefCounted:
	var funke := false
	var schritte := 0

class SpielStub extends Node:
	var held := HeldStub.new()
	var leute := Node3D.new()
	var licht := LichtStub.new()
	var zustand := ZustandStub.new()
	var hw: BrsHeld
	func held_werte() -> BrsHeld: return hw
	func im_dunkeln() -> bool: return false
	func klang(_n: String, _a: Array) -> void: pass

var fehler := 0
var spiel: SpielStub
var h: Herde
var werte: Dictionary
var kaempfe: Array = []

func pruefe(ok: bool, was: String) -> void:
	print("RUDELKARTE %s %s" % ["gut   " if ok else "FEHLER", was])
	if not ok: fehler += 1

func _initialize() -> void:
	_lauf.call_deferred()

func _herde(karte_id: String, held: Vector2i, saat: int) -> void:
	if h: h.free()
	Herde.neues_spiel()
	Herde.bestand[karte_id] = []
	var k := Karte.lade(karte_id)
	_held_auf(k, held)
	h = Herde.new(k, spiel)
	root.add_child(h)
	h.zufall.seed = saat
	h.zufall_rudel.seed = saat
	seed(saat)
	kaempfe.clear()
	h.kampf.connect(func(m: String, e: String, w: Streuner) -> void: kaempfe.append([m, e, w]))

func _held_auf(k: Karte, t: Vector2i) -> void:
	spiel.held.kachel = t
	spiel.held.position = k.kachel_pos(t)
	spiel.held.geht_jetzt = false

func _setze(art: String, t: Vector2i, zahl := -1) -> Streuner:
	var d := {"art": art, "kachel": t, "heim": t, "blick": Vector2i(0, 1), "nr": h.zufall.randi_range(1, 4)}
	if zahl >= 0: d["begleiter"] = zahl
	Herde.bestand[h.karte.id].append(d)
	return h._zeige(d)

func _paar(a: Node3D, b: Node3D) -> float:
	var ea := _leib(a)
	var eb := _leib(b)
	var q := Geometry2D.get_closest_points_between_segments(ea[0], ea[1], eb[0], eb[1])
	return q[0].distance_to(q[1]) - ea[2] - eb[2]

func _leib(n: Node3D) -> Array:
	var p := Vector2(n.position.x, n.position.z)
	if not n is Streuner: return [p, p, float(werte["held_breit"])]
	var d := Vector2(sin(n.rotation.y), cos(n.rotation.y))
	if n is Begleiter: return [p - d * n.hinten, p + d * n.vorn, n.breit]
	var k := Begleiter.leib(n.art)
	return [p - d * float(k["hinten"]), p + d * float(k["vorn"]), float(k["breit"])]

## sek Sekunden laufen lassen und messen; tu: je Bild vorher (Held bewegen)
func _miss(sek: float, tu := Callable()) -> Dictionary:
	var r := {"rudel": INF, "fremd": INF, "mitte": INF, "nase": INF, "klemmt": 0.0, "fern": 0.0, "weit": 0.0, "sprung": 0.0, "dreh_steif": 0, "us": 0.0,
		"ging": 0.0, "wach": 0, "eng_s": 0.0}
	var klemm := {}
	var fern := {}
	var vor := {}
	var yaw_vor := {}
	for i in int(sek / DT):
		if tu.is_valid(): tu.call()
		var t0 := Time.get_ticks_usec()
		h.schritt(DT)
		r["us"] += Time.get_ticks_usec() - t0
		var wach := 0
		for s in h.liste:
			for b in s.gefolge:
				if not b.wach: continue
				wach += 1
				var l := _paar(b, s)
				for c in s.gefolge:
					if c != b and c.wach: l = minf(l, _paar(b, c))
				if l < float(r["rudel"]):
					r["rudel"] = l
					r["wo"] = "%s %s t=%.1f nr=%d ort=%s chef=%s" % [s.art, s.kachel, h.jetzt / 1000.0, b.reihe, b.ort, s.position]
				if l < 0.0: r["eng_s"] += DT
				for o in h.liste:
					if o == s: continue
					if o.position.distance_to(b.position) < 6.0: r["fremd"] = minf(r["fremd"], _paar(b, o))
					for c in o.gefolge:
						if c.wach: r["fremd"] = minf(r["fremd"], _paar(b, c))
				r["mitte"] = minf(r["mitte"], h.wandluft(b.ort))
				r["nase"] = minf(r["nase"], h.wandluft(b.ort + Begleiter.achse(b.gedreht) * b.vorn))
				if b.position.distance_to(s.position) > float(r["weit"]):
					r["weit"] = b.position.distance_to(s.position)
					r["weit_wo"] = "%s %s nr=%d/%d ort=%s platz=%s chef=%s t=%.1f unterwegs=%s tempo=%.2f nah=%s" % [s.art, s.kachel, b.reihe, b.platz_nr, b.ort, b._platz(), s.position, h.jetzt / 1000.0, b.unterwegs, b.tempo, b.nah.map(func(o: Begleiter.Leib) -> String: return "%s %s" % [o.wer.name, o.mitte])]
				if vor.has(b):
					var d: float = b.ort.distance_to(vor[b])
					r["sprung"] = maxf(r["sprung"], d)
					r["ging"] += d
					# klemmt: er will gehen und kommt nicht voran; fern: er steht zufrieden, aber weit von seinem Platz
					if d < 0.003 and b.unterwegs and s.pfad.is_empty(): klemm[b] = float(klemm.get(b, 0.0)) + DT
					else: klemm[b] = 0.0
					fern[b] = float(fern.get(b, 0.0)) + DT if d < 0.003 and b.ort.distance_to(b._platz()) > float(werte["weit_ab"]) else 0.0
					if float(fern[b]) > float(r["fern"]):
						r["fern"] = fern[b]
						r["fern_wo"] = "%s %s nr=%d/%d ort=%s platz=%s chef=%s t=%.1f unterwegs=%s genug=%s nah=%s" % [s.art, s.kachel, b.reihe, b.platz_nr, b.ort, b._platz(), s.position, h.jetzt / 1000.0, b.unterwegs, b.genug, b.nah.map(func(o: Begleiter.Leib) -> String: return "%s %s" % [o.wer.name, o.mitte])]
					if float(klemm[b]) > float(r["klemmt"]):
						r["klemmt"] = klemm[b]
						r["klemm_wo"] = "%s %s nr=%d ort=%s platz=%s t=%.1f unterwegs=%s soll=%.2f dreh=%.2f ri=%s tempo=%.2f wand=%.2f hof=%s nah=%s pfad=%d" % [s.art, s.kachel, b.reihe, b.ort, b._platz(), h.jetzt / 1000.0, b.unterwegs, b.soll, b.gedreht, b.richtung, b.tempo, b.wand(b.ort, b.gedreht), b.hof, b.nah.map(func(o: Begleiter.Leib) -> String: return "%s %s" % [o.wer.name, o.mitte]), s.pfad.size()]
				vor[b] = b.ort
				yaw_vor[b] = b.gedreht
		r["wach"] = maxi(r["wach"], wach)
	r["us"] /= sek / DT
	return r

func _zeile(r: Dictionary) -> String:
	return "Luft im Rudel %.2f m (unter 0: %.1f s), zu anderen %.2f, Mitte zur Wand %.2f, Nase %.2f, klemmt %.1f s, steht fern %.1f s, weitester %.1f m, Schritt %.3f m, %.0f us je Bild, %d wach [%s] [%s]" % [
		r["rudel"], r["eng_s"], r["fremd"], r["mitte"], r["nase"], r["klemmt"], r["fern"], r["weit"], r["sprung"], r["us"], r["wach"], r.get("wo", ""), r.get("klemm_wo", "")]

func _lauf() -> void:
	var lang := "--lang" in OS.get_cmdline_user_args()
	spiel = SpielStub.new()
	root.add_child(spiel)
	spiel.add_child(spiel.held)
	spiel.add_child(spiel.leute)
	spiel.hw = BrsHeld.neu()
	werte = Begleiter.werte()
	Streuner.Figur.ruhe_laut_ms = 1 << 40     # die Laute hängen an der Uhr und zögen aus dem gemeinsamen Zufall
	var hoechst: int = int(werte["hoechstens"])
	var weit: int = int(werte["wach_kacheln"])
	pruefe(Begleiter.an(), "Schalter an")

	# 1. Zahl wie die Kampfgruppe
	var zahlen := {}
	for i in 40: zahlen[Begleiter.gruppe("wolf").size() - 1] = true
	pruefe(zahlen.keys().size() == 2 and zahlen.has(1) and zahlen.has(2), "Wolf mit 1 oder 2 Jungwölfen: %s" % [zahlen.keys()])
	for n in [1, 2]: pruefe(Begleiter.gruppe("wolf", n).size() == n + 1, "%d Jungwölfe auf der Karte, ebenso viele im Kampf" % n)
	for a in ["goblin", "goblin_archer", "kobold", "goblin_shaman", "dire_wolf"]: pruefe(Begleiter.gruppe(a).size() == 3, "%s zu dritt" % a)
	for a in ["boar", "giant_rat", "giant_spider", "stirge", "skeleton"]: pruefe(Begleiter.gruppe(a).size() == 1, "%s allein" % a)

	# 2. Streifen: ganze Karten voller Rudel, alle wach, der Held steht abseits
	werte["hoechstens"] = 999
	werte["wach_kacheln"] = 999
	Herde.beachten_nicht = true
	var arten := ["wolf", "goblin", "kobold", "wolf", "goblin_archer", "goblin_shaman", "boar", "wolf", "kobold", "goblin", "giant_rat", "wolf", "stirge"]
	for lauf in ([["forest", 7, 1], ["deep_forest", 13, 2], ["cave", 6, 3]] if not lang else
			[["forest", 7, 1], ["forest", 7, 4], ["forest", 7, 5], ["deep_forest", 13, 2], ["deep_forest", 13, 6], ["cave", 6, 3], ["cave", 6, 7]]):
		_herde(lauf[0], {"forest": Vector2i(10, 10), "deep_forest": Vector2i(21, 20), "cave": Vector2i(10, 18)}[lauf[0]], lauf[2])
		h.enc = h.enc.duplicate()
		h.enc["streuner"] = 0
		for i in int(lauf[1]):
			var t := _ort_frei()
			_setze(arten[i], t, h.zufall.randi_range(1, 2) if arten[i] == "wolf" else -1)     # die Zahl sonst mit freier Saat
		var soll := 0
		for s in h.liste: soll += Begleiter.gruppe(s.art, s.begleiter).size() - 1
		var r := _miss(240.0 if lang else 90.0)
		print("RUDELKARTE Streifen %s: %s" % [lauf[0], _zeile(r)])
		pruefe(r["rudel"] > 0.0, "%s: nie ineinander, nie durch den Anführer (%.2f m)" % [lauf[0], r["rudel"]])
		pruefe(r["fremd"] > 0.0, "%s: nie durch andere Monster (%.2f m)" % [lauf[0], r["fremd"]])
		pruefe(r["mitte"] > 0.0 and r["nase"] > -0.05, "%s: nie in Baum, Wand, Wasser (Mitte %.2f, Nase %.2f m)" % [lauf[0], r["mitte"], r["nase"]])
		pruefe(r["klemmt"] < 6.0, "%s: keiner klemmt fest (%.1f s)" % [lauf[0], r["klemmt"]])
		pruefe(r["fern"] < 15.0, "%s: wer weit ab wartet, kommt nach (%.1f s; ein Anführer verweilt bis 12 s)" % [lauf[0], r["fern"]])
		pruefe(r["weit"] < 7.0, "%s: bleibt beim Anführer (%.1f m)" % [lauf[0], r["weit"]])
		pruefe(r["sprung"] < 5.0 * DT, "%s: kein Sprung (%.3f m je Bild)" % [lauf[0], r["sprung"]])
		pruefe(r["wach"] == soll and r["ging"] > 20.0, "%s: %d Begleiter, alle da und in Bewegung (%.0f m)" % [lauf[0], r["wach"], r["ging"]])
	_herde("forest", Vector2i(3, 5), 8)
	_setze("dire_wolf", Vector2i(12, 19), 2)
	var rg := _miss(120.0)
	print("RUDELKARTE Streifen Grimmzahn: %s" % _zeile(rg))
	pruefe(rg["rudel"] > 0.0 and rg["mitte"] > 0.0, "Grimmzahn mit Leibwache: nicht ineinander, nicht in Bäume")
	# 2b. Engstelle (Streifen forest, Saat 1: 7,6 m): der Anführer geht um die Ecke und wartet im Gang auf den, der noch im schmalen
	# Durchgang südlich steht. Der muss hindurch und nachkommen, statt davor hin und her zu laufen, bis der Anführer weitergeht
	for saat in [1, 2, 3, 4]:
		_herde("forest", Vector2i(10, 10), saat)
		var se := _setze("goblin", Vector2i(2, 18), 1)
		_miss(0.3)
		var nach := se.gefolge[0]
		nach.ort = Vector2(2.5, 20.45) * Karte.TS
		nach.gedreht = PI
		se.geh_gang([Vector2i(2, 18), Vector2i(3, 18), Vector2i(4, 18), Vector2i(5, 17), Vector2i(6, 16), Vector2i(6, 15)] as Array[Vector2i], h.jetzt, h._ms_kachel([Vector2i(2, 18), Vector2i(3, 18)] as Array[Vector2i], 420))
		se.verweilen_bis = 1 << 40
		var re := _miss(14.0)
		pruefe(re["weit"] < 7.0 and se.gewartet_ms < int(werte["warte_auf_ms"]) and nach.ort.distance_to(nach._platz()) < float(werte["weit_ab"]),
			"Engstelle, Saat %d: der Nachzügler kommt hindurch (weitester %.1f m, Anführer wartete %.1f s, am Ende %.1f m vom Platz)" % [saat, re["weit"], se.gewartet_ms / 1000.0, nach.ort.distance_to(nach._platz())])
	Herde.beachten_nicht = false

	# 3. Jagd: der Held flieht den Weg entlang, das Rudel läuft mit; angreifen kann nur der Anführer
	for art in ["wolf", "goblin"]:
		_herde("forest", Vector2i(9, 17), 11)
		var s := _setze(art, Vector2i(10, 14), 2)
		_miss(0.5)
		s.jagt = true
		var pfad := [Vector2i(9, 17), Vector2i(9, 18), Vector2i(9, 19), Vector2i(9, 20), Vector2i(9, 21), Vector2i(9, 22), Vector2i(9, 23)]
		var uhr := [0.0]
		var flucht := func() -> void:
			uhr[0] += DT / 0.62
			var i := mini(int(uhr[0]), pfad.size() - 2)
			var f: float = clampf(uhr[0] - i, 0.0, 1.0)
			spiel.held.kachel = pfad[i + (1 if f > 0.5 else 0)]
			spiel.held.position = h.karte.kachel_pos(pfad[i]).lerp(h.karte.kachel_pos(pfad[i + 1]), f)
			spiel.held.rotation.y = 0.0
			spiel.held.geht_jetzt = uhr[0] < pfad.size() - 1
		var r := _miss(3.5, flucht)
		print("RUDELKARTE Jagd %s: %s" % [art, _zeile(r)])
		pruefe(r["rudel"] > 0.0 and r["mitte"] > 0.0, "Jagd %s: nicht ineinander, nicht in Bäume" % art)
		pruefe(r["ging"] > 2.5 and r["weit"] < 6.0, "Jagd %s: die Begleiter laufen mit (%.0f m)" % [art, r["ging"]])
		spiel.held.geht_jetzt = false

	# 4. Der Held steht neben dem ruhigen Rudel: kein Begleiter löst einen Kampf aus, keiner kommt ihm nahe
	_herde("forest", Vector2i(13, 19), 21)
	var w := _setze("wolf", Vector2i(15, 19), 2)
	w.ruhig_bis = 1 << 40
	h.frieden_bis = 0
	var nah := [INF]
	_miss(60.0, func() -> void:
		for b in w.gefolge: nah[0] = minf(nah[0], b.position.distance_to(spiel.held.position)))
	var nur_anfuehrer := kaempfe.is_empty() or w.position.distance_to(spiel.held.position) < 0.8
	pruefe(nur_anfuehrer and nah[0] > 0.8, "stehender Held: kein Kampf durch einen Begleiter, nächster %.2f m" % nah[0])

	# 5. Der Held läuft in einen Begleiter: das ist das Rudel (Signal mit dem Anführer); steht er nur daneben, nicht
	_herde("forest", Vector2i(3, 18), 31)
	w = _setze("goblin", Vector2i(15, 19), 2)
	w.verweilen_bis = 1 << 40
	w.naechst_ms = 1 << 40
	_miss(1.0)
	var b0 := w.gefolge[0]
	pruefe(h.bei(b0.kachel) == w, "Knopf vor einem Begleiter: sein Rudel")
	var weg_ab := (b0.position - w.position).normalized() * 0.75      # vom Anführer abgewandt
	spiel.held.position = b0.position + weg_ab
	spiel.held.rotation.y = atan2(-weg_ab.x, -weg_ab.z)
	spiel.held.kachel = Vector2i(3, 18)
	h.schritt(DT)
	pruefe(kaempfe.is_empty(), "neben ihm stehen: kein Kampf")
	spiel.held.position = b0.position + weg_ab
	spiel.held.geht_jetzt = true
	h.schritt(DT)
	pruefe(kaempfe.size() == 1 and kaempfe[0][2] == w, "in ihn hineinlaufen: Kampf mit dem Rudel, einmal")
	spiel.held.geht_jetzt = false

	# 5b. gleich nach Flucht, Sieg über ein anderes Rudel und Betreten beginnt so kein neuer Kampf, nach der Ruhe wieder
	var anfuehrer_kampf := [0]
	var renne := func(b: Begleiter, sek: float) -> float:     # der Held läuft die ganze Zeit in ihn hinein; Ergebnis: Zeit bis zum Kampf
		kaempfe.clear()
		for i in int(sek / DT):
			var fort := (b.position - w.position).normalized()      # vom Anführer abgewandt
			spiel.held.position = b.position + fort * 0.7
			spiel.held.rotation.y = atan2(-fort.x, -fort.z)
			spiel.held.kachel = Vector2i(3, 18)
			spiel.held.geht_jetzt = true
			var am_anfuehrer: bool = w.position.distance_to(spiel.held.position) < 0.8     # dessen eigene, alte Regel
			h.schritt(DT)
			if not kaempfe.is_empty():
				if not am_anfuehrer: return i * DT
				anfuehrer_kampf[0] += 1
				kaempfe.clear()
		return INF
	h.nach_kampf(w, "FLED")
	w.heimweg = false
	w.verweilen_bis = 1 << 40
	var ab_flucht: float = renne.call(b0, 14.0)
	pruefe(ab_flucht > Streuner.FLED_CALM_MS / 1000.0 - 0.2 and ab_flucht < 13.0, "nach der Flucht erst nach der Ruhe wieder ein Kampf (%.1f s; am Anführer selbst %d-mal)" % [ab_flucht, anfuehrer_kampf[0]])
	h.nach_kampf(null, "WON")
	w.ruhig_bis = 0
	var ab_sieg: float = renne.call(b0, 4.0)
	pruefe(ab_sieg > 2.3 and ab_sieg < 3.0, "nach einem anderen Kampf 2,5 s Schonzeit (%.1f s)" % ab_sieg)
	spiel.held.geht_jetzt = false
	_herde("forest", Vector2i(15, 21), 32)     # neu betreten, das Rudel zwei Kacheln vom Helden
	var nb := _setze("goblin", Vector2i(15, 19), 2)
	nb.verweilen_bis = 1 << 40
	nb.naechst_ms = 1 << 40
	var ab_held := [INF]
	_miss(3.0, func() -> void:
		for b in nb.gefolge:
			if b.wach: ab_held[0] = minf(ab_held[0], b.position.distance_to(spiel.held.position)))
	pruefe(kaempfe.is_empty() and ab_held[0] > float(werte["held_stoss"]), "nach dem Betreten kein Kampf durch Begleiter, nächster %.2f m" % ab_held[0])
	_herde("forest", Vector2i(3, 18), 31)
	w = _setze("goblin", Vector2i(15, 19), 2)
	_miss(1.0)

	# 6. nach der Flucht alle heim, nach dem Sieg alle fort
	spiel.held.position = h.karte.kachel_pos(Vector2i(3, 18))
	w.kachel = Vector2i(15, 19)
	w.heim = Vector2i(10, 19)
	w.verweilen_bis = 0
	w.naechst_ms = 0
	h.nach_kampf(w, "FLED")
	var r6 := _miss(14.0)
	var heim := h.karte.kachel_pos(w.heim)
	pruefe(w.gefolge.all(func(b: Begleiter) -> bool: return b.position.distance_to(heim) < 5.5) and w.position.distance_to(heim) < 5.0,
		"nach der Flucht alle heim: %s" % [w.gefolge.map(func(b: Begleiter) -> float: return snappedf(b.position.distance_to(heim), 0.1))])
	pruefe(r6["rudel"] > 0.0, "Heimweg: nicht ineinander (%.2f)" % r6["rudel"])
	h.nach_kampf(w, "WON")
	await process_frame
	pruefe(h.liste.is_empty() and h.find_children("Begleiter*", "", false, false).is_empty() and h.get_children().filter(func(n: Node) -> bool: return n is Begleiter).is_empty(), "nach dem Sieg sind alle fort")

	# 6b. Ist das letzte Rudel fort, regelt _zuegle die übrigen weiter (es brach an einem freigegebenen Begleiter ab)
	_herde("forest", Vector2i(3, 18), 33)
	w = _setze("goblin", Vector2i(15, 19), 2)
	var allein_da := _setze("boar", Vector2i(12, 19))
	_miss(1.0)
	h.nach_kampf(w, "WON")
	await process_frame
	allein_da.fluss = 0.5
	h.schritt(DT)
	pruefe(allein_da.fluss > 0.5, "nach dem Sieg über das letzte Rudel kommen die übrigen wieder in Gang (Fluss %.2f)" % allein_da.fluss)

	# 7. Schlaf und Höchstzahl: ferne Rudel ruhen, nie mehr als „hoechstens“
	werte["hoechstens"] = 4
	werte["wach_kacheln"] = 6
	_herde("deep_forest", Vector2i(14, 30), 41)
	for t in [Vector2i(13, 28), Vector2i(12, 31), Vector2i(15, 32), Vector2i(36, 8)]:
		var g := _setze("goblin", t, 2)
		g.visible = false
		g.ruhig_bis = 1 << 40
	_miss(1.0)
	var wache := h.liste.map(func(s: Streuner) -> int: return s.gefolge.filter(func(b: Begleiter) -> bool: return b.wach).size())
	pruefe(wache.count(2) == 2 and wache.count(0) == 2 and wache[3] == 0, "höchstens 4 wach, ganze Rudel, das ferne schläft: %s" % [wache])
	werte["hoechstens"] = hoechst
	werte["wach_kacheln"] = weit

	# 7b. Ein Nachzügler, den keiner sieht, steht nach einer Weile wieder bei seinem Anführer; sieht man ihn, springt er nie
	for sichtbar in [false, true]:
		_herde("deep_forest", Vector2i(14, 30), 42)
		var gs := _setze("goblin", Vector2i(13, 28), 2)
		gs.ruhig_bis = 1 << 40
		gs.verweilen_bis = 1 << 40
		_miss(1.0)
		gs.visible = sichtbar
		var nz := gs.gefolge[0]
		var fest := nz.ort + Vector2(0, 7)
		var sprang := false
		for i in 400:
			if not sprang:      # hier versperrt ihm alles den Weg
				nz.ort = fest
				nz.visible = sichtbar
			h.schritt(DT)
			sprang = sprang or nz.ort.distance_to(fest) > 3.0
		pruefe(sprang != sichtbar and gs.gefolge.size() == 2, "Nachzügler %s: %s" % ["zu sehen" if sichtbar else "ungesehen", "steht wieder beim Anführer" if sprang else "springt nicht"])

	# 8. Schalter aus: wie bisher, keine Begleiter, der Kampf würfelt selbst
	werte["an"] = false
	_herde("forest", Vector2i(3, 18), 51)
	w = _setze("wolf", Vector2i(15, 19))
	pruefe(w.gefolge.is_empty() and w.begleiter == -1, "Schalter aus: nur der Anführer")
	werte["an"] = true

	# 9. In der Jagd läuft und greift der Anführer mit und ohne Rudel genau gleich an
	var spuren: Array = []
	for an in [true, false]:
		werte["an"] = an
		_herde("forest", Vector2i(10, 19), 61)
		w = _setze("wolf", Vector2i(14, 19), 2 if an else 0)
		var sp := []
		for i in 240:
			h.schritt(DT)
			sp.append(w.position)
			if not kaempfe.is_empty(): break
		sp.append([kaempfe.size(), kaempfe[0][1] if not kaempfe.is_empty() else ""])
		spuren.append(sp)
	werte["an"] = true
	pruefe(spuren[0] == spuren[1] and spuren[0][-1][0] == 1, "Jagd und Angriff des Anführers mit und ohne Rudel gleich (%d Bilder, %s)" % [spuren[0].size() - 1, spuren[0][-1]])

	# 10. Einzelgänger streifen neben fremden Rudeln wie ohne sie: gleich viele Gänge, gleiche Strecke, kaum aufgehalten
	Herde.beachten_nicht = true
	werte["hoechstens"] = 999
	werte["wach_kacheln"] = 999
	var streif: Array = []
	for an in [true, false]:
		werte["an"] = an
		var gaenge := 0
		var strecke := 0.0
		var halt := 0
		var zeit := 0.0
		for saat in [71, 72, 73, 74]:
			_herde("deep_forest", Vector2i(21, 20), saat)
			h.enc = h.enc.duplicate()
			h.enc["streuner"] = 0
			var z := RandomNumberGenerator.new()     # dieselben Plätze mit und ohne
			z.seed = saat
			for art in ["wolf", "goblin", "kobold", "wolf", "goblin_archer", "goblin_shaman", "boar", "boar", "giant_rat", "giant_rat", "boar"]:
				h.zufall.seed = z.randi()
				_setze(art, _ort_frei(), 2 if art == "wolf" else -1)
			h.zufall.seed = saat
			var allein := h.liste.filter(func(s: Streuner) -> bool: return s.art in ["boar", "giant_rat"])
			var letzte := {}
			var ort_vor := {}
			for i in int(120.0 / DT):
				h.schritt(DT)
				for s: Streuner in allein:
					if s.gang != null and letzte.get(s) != s.gang: gaenge += 1
					if s.gang != null and letzte.get(s) == s.gang and s.fluss < 1.0: halt += 1
					letzte[s] = s.gang
					strecke += s.position.distance_to(ort_vor.get(s, s.position))
					ort_vor[s] = s.position
			zeit += 120.0 * allein.size()
		streif.append([gaenge, strecke, halt * DT / zeit])
	werte["an"] = true
	werte["hoechstens"] = hoechst
	werte["wach_kacheln"] = weit
	Herde.beachten_nicht = false
	var g_mit: float = streif[0][0]
	var g_ohne: float = streif[1][0]
	pruefe(absf(g_mit / g_ohne - 1.0) < 0.15 and absf(streif[0][1] / streif[1][1] - 1.0) < 0.15 and streif[0][2] < 0.02, "Einzelgänger neben Rudeln wie ohne: Gänge %d/%d, Strecke %.0f/%.0f m, aufgehalten %.1f %% der Zeit" % [g_mit, g_ohne, streif[0][1], streif[1][1], streif[0][2] * 100.0])
	h.free()
	Herde.neues_spiel()
	print("RUDELKARTE %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _ort_frei() -> Vector2i:
	for i in 2000:
		var p := Vector2i(h.zufall.randi_range(1, h.karte.breite - 2), h.zufall.randi_range(1, h.karte.hoehe - 2))
		if not h.karte.zeichen(p) in h.enc.get("kacheln", []) or not h.frei(p): continue
		if h.liste.any(func(s: Streuner) -> bool: return absi(s.kachel.x - p.x) + absi(s.kachel.y - p.y) < 3): continue
		return p
	return Vector2i(1, 1)
