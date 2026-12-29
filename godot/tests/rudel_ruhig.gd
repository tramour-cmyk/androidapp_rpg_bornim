extends "res://tests/rudel_karte.gd"
# Rudel ruhig (Chef 29.12., Testbuild 335: „ab gewissen Stellen ist dann so ein wildes Gedrehe“): zählt je Begleiter das Zappeln.
# Aufruf: im Ordner godot --headless -s res://tests/rudel_ruhig.gd [-- --stellen]; maßgeblich ist die Zeile RUDELRUHIG.

const FENSTER := 2.0          # s
const GRENZE := 4.0           # s je Minute, in denen ein Begleiter zappeln darf (vor der Beruhigung 10 bis 14)
const GRENZE_JAGD := 2.0
const FERN := 15.0            # Prozent der Zeit über 4 m vom Anführer
const KREIS := 4.0            # s: dreht er sich darin um KREIS_GRAD und kommt dabei keine KREIS_WEG weit, dreht er sich im Kreis
const KREIS_GRAD := 270.0
const KREIS_WEG := 3.5        # m
const GRENZE_KREIS := 1.0     # s je Minute
const GRENZE_HALT := 10.0     # s: so lange hält der Anführer im Gang höchstens am Stück für seine Begleiter
const HUB := deg_to_rad(25.0) # so weit muss er zurückdrehen, damit es als Umkehr zählt

class Akte extends RefCounted:
	var yaw := 0.0            # aufsummiert
	var ext := 0.0            # letzter Umkehrpunkt
	var sinn := 0
	var kehren: Array[int] = []        # ms der Umkehren
	var orte: Array[Vector2] = []
	var drehs: Array[float] = []
	var modus := ""
	var wechsel := 0
	var zappelt := 0.0
	var rueck := 0.0          # s, die er merklich quer oder rückwärts zum Blick läuft
	var weg := 0.0
	var dreh := 0.0
	var kehr_zahl := 0
	var zeit := 0.0
	var ab := 0.0             # Summe Abstand zum Anführer
	var fern := 0.0           # s über 4 m vom Anführer
	var lauf_s := 0.0         # so lange geht er gerade
	var anlaeufe := 0
	var tippel := 0           # Anläufe unter 0,5 s
	var kreis_d: Array[float] = []     # Drehung und Weg je Bild, letzte KREIS s
	var kreis_w: Array[float] = []
	var kreis_ds := 0.0
	var kreis_ws := 0.0
	var kreist := 0.0
	var starr := 0.0          # steht gerade so lange fern vom Anführer
	var starr_max := 0.0
	var chef_geht := 0.0
	var bleibt := 0.0         # steht, während der Anführer geht
	var modi := {}
	var stellen: Array = []

func _modus(b: Begleiter) -> String:
	if not b.unterwegs: return "steht"
	if b.hof != Vector2.INF: return "hof_quer" if b.weicht else "hof"
	if not b.weicht: return "folgt" if b.soll > 0.0 else "haelt"
	var m := (Vector2(b.kachel) + Vector2(0.5, 0.5)) * Karte.TS - b.ort
	return "mitte" if m.normalized().dot(b.richtung) > 0.999 else "weicht"

var akten := {}

func _beobachte(name_: String) -> void:
	for s in h.liste:
		for b in s.gefolge:
			if not b.wach: continue
			var a: Akte = akten.get(b)
			if a == null:
				a = Akte.new()
				a.yaw = b.gedreht
				a.ext = a.yaw
				akten[b] = a
			var d := angle_difference(a.yaw, b.gedreht)
			a.yaw += d
			a.dreh += absf(d)
			if a.sinn == 0:
				if absf(a.yaw - a.ext) > HUB: a.sinn = int(signf(a.yaw - a.ext)); a.ext = a.yaw
			elif (a.yaw - a.ext) * a.sinn > 0.0: a.ext = a.yaw
			elif absf(a.yaw - a.ext) > HUB:
				a.sinn = -a.sinn
				a.ext = a.yaw
				a.kehren.append(h.jetzt)
				a.kehr_zahl += 1
			while not a.kehren.is_empty() and h.jetzt - a.kehren[0] > FENSTER * 1000.0: a.kehren.pop_front()
			var w_ := b.ort.distance_to(a.orte[-1]) if not a.orte.is_empty() else 0.0
			a.kreis_d.append(absf(d)); a.kreis_ds += absf(d)
			a.kreis_w.append(w_); a.kreis_ws += w_
			if a.kreis_d.size() > int(KREIS / DT): a.kreis_ds -= a.kreis_d.pop_front(); a.kreis_ws -= a.kreis_w.pop_front()
			var kreist_: bool = rad_to_deg(a.kreis_ds) > KREIS_GRAD and a.kreis_ws < KREIS_WEG
			if kreist_: a.kreist += DT
			a.starr = a.starr + DT if w_ < 0.05 * DT and b.position.distance_to(s.position) > 3.0 and b.ort.distance_to(b._platz()) > 1.0 else 0.0
			if s.lauf_v.length() > 0.5:
				a.chef_geht += DT
				if w_ < 0.05 * DT: a.bleibt += DT
			a.starr_max = maxf(a.starr_max, a.starr)
			if a.starr > 5.0 and a.starr - DT <= 5.0: print("RUDELSTARR %s %s liste=%d nr=%d t=%.1f ort=%s chef=%s" % [s.art, name_, h.liste.find(s), b.reihe, h.jetzt / 1000.0, b.ort.snappedf(0.1), s.kachel])
			if not a.orte.is_empty():
				var v := (b.ort - a.orte[-1]) / DT
				a.weg += v.length() * DT
				if v.length() > 0.25 and v.normalized().dot(Begleiter.achse(b.gedreht)) < 0.5: a.rueck += DT
				if v.length() > 0.2:
					if a.lauf_s == 0.0: a.anlaeufe += 1
					a.lauf_s += DT
				elif v.length() < 0.05 and a.lauf_s > 0.0:
					if a.lauf_s < 0.5: a.tippel += 1
					a.lauf_s = 0.0
			var ab_: float = b.position.distance_to(s.position)
			a.ab += ab_ * DT
			if ab_ > 4.0: a.fern += DT
			a.orte.append(b.ort)
			a.drehs.append(absf(d))
			if a.orte.size() > int(FENSTER / DT): a.orte.pop_front(); a.drehs.pop_front()
			var m := _modus(b)
			a.modi[m] = float(a.modi.get(m, 0.0)) + DT
			if m != a.modus: a.wechsel += 1
			a.modus = m
			a.zeit += DT
			# Zappeln: in 2 s zweimal umgedreht, oder viel gelaufen und fast nicht vom Fleck, oder auf der Stelle über eine halbe Runde
			var lauf := 0.0
			for i in range(1, a.orte.size()): lauf += a.orte[i].distance_to(a.orte[i - 1])
			var netto := a.orte[0].distance_to(a.orte[-1])
			var gr := ""
			if a.kehren.size() >= 2: gr = "kehrt"
			elif lauf > 0.6 and netto < lauf * 0.35: gr = "hin_her"
			if gr != "": a.zappelt += DT
			elif kreist_: gr = "kreist"
			if gr != "":
				if a.stellen.is_empty() or h.jetzt - int(a.stellen[-1][1]) > 500: a.stellen.append([h.jetzt, h.jetzt, name_, "%s liste=%d nr=%d ort=%s chef=%s" % [s.art, h.liste.find(s), b.reihe, b.ort.snappedf(0.1), s.kachel], {}, s.kachel])
				a.stellen[-1][1] = h.jetzt
				a.stellen[-1][4][gr + "/" + m] = int(a.stellen[-1][4].get(gr + "/" + m, 0)) + 1

var chef_weg := 0.0
var chef_halt := 0.0          # längster Halt eines Anführers im Gang
func _laufe(sek: float, name_: String, tu := Callable()) -> void:
	akten.clear()
	chef_weg = 0.0
	chef_halt = 0.0
	var halt := {}
	for i in int(sek / DT):
		if tu.is_valid(): tu.call()
		var vor := h.liste.map(func(s: Streuner) -> Vector3: return s.position)
		h.schritt(DT)
		for j in h.liste.size(): chef_weg += h.liste[j].position.distance_to(vor[j])
		for s in h.liste:
			halt[s] = float(halt.get(s, 0.0)) + DT if s.gang != null and s.fluss < 0.1 else 0.0
			if halt[s] > 5.0 and halt[s] - DT <= 5.0: print("RUDELHALT %s %s liste=%d t=%.1f %s" % [s.art, name_, h.liste.find(s), h.jetzt / 1000.0, s.kachel])
			chef_halt = maxf(chef_halt, halt[s])
		_beobachte(name_)

func _summe() -> Dictionary:
	var r := {"zeit": 0.0, "zappelt": 0.0, "rueck": 0.0, "kehren": 0, "weg": 0.0, "dreh": 0.0, "wechsel": 0, "kreist": 0.0, "starr": 0.0, "halt": chef_halt, "chef_geht": 0.0, "bleibt": 0.0, "ab": 0.0, "fern": 0.0, "anlaeufe": 0, "tippel": 0, "chef": chef_weg, "modi": {}, "stellen": []}
	for a: Akte in akten.values():
		r.zeit += a.zeit; r.zappelt += a.zappelt; r.kreist += a.kreist; r.chef_geht += a.chef_geht; r.bleibt += a.bleibt; r.starr = maxf(r.starr, a.starr_max); r.rueck += a.rueck; r.kehren += a.kehr_zahl; r.weg += a.weg; r.dreh += a.dreh; r.wechsel += a.wechsel; r.ab += a.ab; r.fern += a.fern; r.anlaeufe += a.anlaeufe; r.tippel += a.tippel
		for m in a.modi: r.modi[m] = float(r.modi.get(m, 0.0)) + a.modi[m]
		r.stellen.append_array(a.stellen)
	return r

func _drucke(was: String, r: Dictionary) -> void:
	var mi: float = maxf(r.zeit / 60.0, 0.001)
	var modi := {}
	for m in r.modi: modi[m] = snappedf(100.0 * r.modi[m] / r.zeit, 0.1)
	print("RUDELRUHIG %s: zappelt %.1f s/min, quer/rückwärts %.1f s/min, Umkehren %.1f/min, %.0f Grad je m, Wechsel %.1f/min, Weg %.0f m in %.0f min, Anläufe %.1f/min davon kurz %.1f, Abstand %.2f m, über 4 m %.1f %%, Anführer %.0f m, %s %%" % [
		was, r.zappelt / mi, r.rueck / mi, r.kehren / mi, rad_to_deg(r.dreh) / maxf(r.weg, 0.1), r.wechsel / mi, r.weg, mi, r.anlaeufe / mi, r.tippel / mi, r.ab / r.zeit, 100.0 * r.fern / r.zeit, r.chef, modi])

func _urteil(was: String, r: Dictionary, grenze: float) -> void:
	var z: float = r.zappelt / maxf(r.zeit / 60.0, 0.001)
	var f: float = 100.0 * r.fern / maxf(r.zeit, 0.001)
	var gut: bool = r.zeit > 0.0 and z < grenze and f < FERN and r.kreist / maxf(r.zeit / 60.0, 0.001) < GRENZE_KREIS and r.halt < GRENZE_HALT and r.weg > 0.8 * r.chef
	print("RUDELRUHIG %s %s: zappelt %.1f von 60 s (unter %.0f), im Kreis %.1f s (unter %.0f), Anführer hält im Gang höchstens %.1f s (unter %.0f), steht fern still höchstens %.1f s, über 4 m vom Anführer %.1f %% (unter %.0f), steht, während der Anführer geht %.0f %%, geht mit (%.0f m, Anführer %.0f m)" % ["gut   " if gut else "FEHLER", was, z, grenze, r.kreist / maxf(r.zeit / 60.0, 0.001), GRENZE_KREIS, r.halt, GRENZE_HALT, r.starr, f, FERN, 100.0 * r.bleibt / maxf(r.chef_geht, 0.001), r.weg, r.chef])
	if not gut: fehler += 1

func _plus(a: Dictionary, b: Dictionary) -> void:
	for k in b:
		if k == "modi":
			for m in b.modi: a.modi[m] = float(a.modi.get(m, 0.0)) + b.modi[m]
		elif k == "stellen": a.stellen.append_array(b.stellen)
		elif k in ["starr", "halt"]: a[k] = maxf(a[k], b[k])
		else: a[k] += b[k]

const KARTEN := {"forest": [Vector2i(10, 10), 4], "deep_forest": [Vector2i(21, 20), 7], "cave": [Vector2i(10, 18), 4]}

func _lauf() -> void:
	var zeigen := "--stellen" in OS.get_cmdline_user_args()
	spiel = SpielStub.new()
	root.add_child(spiel)
	spiel.add_child(spiel.held)
	spiel.add_child(spiel.leute)
	spiel.hw = BrsHeld.neu()
	werte = Begleiter.werte()
	Streuner.Figur.ruhe_laut_ms = 1 << 40
	werte["hoechstens"] = 999
	werte["wach_kacheln"] = 999
	Herde.beachten_nicht = true
	var alles: Array = []
	# Streifen auf den echten Karten: offene Stellen, Engstellen, der Anführer steht, geht los, wendet
	for art in ["wolf", "goblin"]:
		for k: String in KARTEN:
			akten.clear()
			chef_weg = 0.0
			chef_halt = 0.0
			var ges := _summe()
			for saat in range(1, 6):      # über mehrere Saaten gemittelt: eine einzelne schwankt um die Hälfte
				_herde(k, KARTEN[k][0], saat)
				h.enc = h.enc.duplicate()
				h.enc["streuner"] = 0
				for i in int(KARTEN[k][1]): _setze(art, _ort_frei(), 2)
				_laufe(90.0, "%s %d" % [k, saat])
				_plus(ges, _summe())
			_drucke("%s %s" % [art, k], ges)
			_urteil("%s %s" % [art, k], ges, GRENZE)
			alles.append_array(ges.stellen)
	# Jagd
	Herde.beachten_nicht = false
	for art in ["wolf", "goblin"]:
		akten.clear()
		chef_weg = 0.0
		chef_halt = 0.0
		var ges := _summe()
		for saat in range(1, 9):
			_herde("forest", Vector2i(9, 17), saat)
			var s := _setze(art, Vector2i(10, 14), 2)
			_miss(0.5)
			s.jagt = true
			var uhr := [0.0]
			_laufe(4.0, "jagd %d" % saat, func() -> void:
				uhr[0] += DT / 0.62
				var y := minf(17.0 + uhr[0], 23.0)
				spiel.held.kachel = Vector2i(9, roundi(y))
				spiel.held.position = h.karte.kachel_pos(Vector2i(9, 17)) + Vector3(0, 0, (y - 17.0) * Karte.TS)
				spiel.held.geht_jetzt = y < 23.0)
			_plus(ges, _summe())
		_drucke("Jagd %s" % art, ges)
		_urteil("Jagd %s" % art, ges, GRENZE_JAGD)
		alles.append_array(ges.stellen)
	if zeigen:
		alles.sort_custom(func(a, b): return a[1] - a[0] > b[1] - b[0])
		for x in alles.slice(0, 40): print("STELLE %.1f s ab %.1f [%s] %s %s" % [(x[1] - x[0]) / 1000.0, x[0] / 1000.0, x[2], x[3], x[4]])
	h.free()
	Herde.neues_spiel()
	print("RUDELRUHIG %d Fehler" % fehler)
	quit(1 if fehler else 0)
