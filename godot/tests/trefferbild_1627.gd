# 1627 (Chef 18.11., 09:00, Rollenspiegel Jerry; F10, Chef 25.11., 17:00/17:53): bei jedem Angriff sieht der Spieler, wie er ausgeht:
# Treffer (der Getroffene zuckt), Abwehr (Schild oder Waffe fängt ab) oder Ausweichen (rasch zur Seite oder zurück, F5). Messung ohne
# Bild am echten Kampfort, Autopilot, alle Gegnerarten aus probe.gd FOES, Held und Söldner reihum je Klasse.
# Je Angriff (Meldung mit Angreifer und Ziel über die Seiten, kampfort.gd _play_say): Angreifer, Ziel, Art (nah, sprung, fern,
# zauber), Ausgang aus dem Ereignis (Leben des Ziels sinkt: Treffer; Fehlwurf sonst), ab dem Aufschlag (shown = e, kampfort.gd lands)
# die Bewegung des Ziels: Zucken (Treffer, SS_GetHit…, Sturz, Tod), Abwehr (SS_Block…, SS_Parry…, Abwehr mit der Waffe) im Fenster ±FENSTER Bilder um den
# Aufschlag, Ortswechsel (Platz des Ziels weiter als STEH_M vom Platz bei der Meldung, bis WEG_S nach dem Aufschlag).
# Befund: Treffer ohne Zucken; Zucken vor ZUCK_ANTEIL seiner Länge abgebrochen (zucken_6011); Fehlwurf ohne Abwehr und ohne
# Ortswechsel (F10); Ausweichbewegung ohne Ortswechsel (F5); Fehlwurf mit Zucken oder Treffer nur mit Abwehr/Ortswechsel (zwei Ausgänge
# mit derselben Bewegung). Lücke Waffe–Körper beim Aufschlag wie treffen_709 (nur Nahkampf und Sprung): ausgewiesen, kein Befund (709).
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/trefferbild_1627.gd   (GEGNER=WOLVES,GRAK …, KLASSE, SOELDNER, SEED, LOG=1)
# Exit 0 = kein Befund. Ohne Kaufmodelle laufen die Ersatzmodelle (dann nur bedingt aussagekräftig).
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const KLASSEN := ["FIGHTER", "CLERIC", "ROGUE", "WIZARD"]
const ZUCK_ANTEIL := 0.8     # zucken_6011
const FENSTER := 3           # treffen_709 (Bilder um den Aufschlag)
const STEH_M := 0.05         # 703 A (ausweichen_546): nicht mehr als 0,05 m heißt stehen geblieben
const WEG_S := 0.5           # F9: Schild oder Ausweichen des Helden vorher, 0,5 s
const LUFT_M := 0.05         # treffen_709
const DAUER_BILDER := 30 * 120
const KOPF := ["Head", "Jaw", "Tongue", "kopf", "hand", "Hand", "Claw", "claw", "Fang", "fang", "Mouth", "mouth", "Pincer", "Mandible"]

var log_an := OS.get_environment("LOG") != ""
var alle := []        # fertige Angriffe
var offen := []       # Angriffe in Messung
var warte = null      # Angriff, dessen Aufschlag noch kommt (shown = vorher)
var letzt_shown = null
var anim_vor := {}    # id -> [Name, Bild Beginn, Länge]
var befunde := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	await process_frame
	var gegner: Array = Array(OS.get_environment("GEGNER").split(",")) if OS.get_environment("GEGNER") != "" else Probe.FOES.keys()
	var sd := int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 7
	var i := 0
	for g in gegner:
		var k: String = OS.get_environment("KLASSE") if OS.get_environment("KLASSE") != "" else KLASSEN[i % KLASSEN.size()]
		var m: String = OS.get_environment("SOELDNER") if OS.get_environment("SOELDNER") != "" else KLASSEN[(i + 1) % KLASSEN.size()]
		i += 1
		seed(sd)
		var p = Probe.new()
		p.hero_cls = k
		p.merc_cls = m
		p.foe = g
		root.add_child(p)
		await process_frame
		p._start(sd)
		for j in 4:
			await process_frame
		var kf = p.fight
		if kf == null:
			print("TREFFERBILD1627 kein Kampf %s" % g)
			befunde += 1
			p.queue_free()
			continue
		if kf.mars.find("merc") != null:
			kf.mars.find("merc").auto = true
		kf.mars.set_autopilot(true)
		if not kf.busy:
			kf.go_on()
		var kampf := "%s/%s+%s" % [g, k, m]
		warte = null
		letzt_shown = kf.shown
		anim_vor.clear()
		var n := 0
		while n < DAUER_BILDER:
			await process_frame
			n += 1
			_bild(kf, n, kampf)
			if kf.ring_open:
				kf._answer_ring("GOOD")
			if kf.mars.outcome != "ONGOING" and not kf.busy and not kf.playing and kf.beats.is_empty():
				break
			if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
				if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
					kf.go_on()
				else:
					var ts: Array = kf.mars.targets(kf.mars.current())
					kf.order(["attack", ts[0].id] if not ts.is_empty() else ["wait"])
		for j in int(WEG_S * 30) + 30:
			await process_frame
			n += 1
			_bild(kf, n, kampf)
		for a in offen:
			if a.land >= 0:
				_fertig(a)
			else:
				print("Angriff %s: %s → %s abgeschnitten (Kampf vom Test beendet vor dem Aufschlag)" % [kampf, a.wer, a.ziel])
		offen.clear()
		print("Kampf %s: %s nach %d Bildern" % [kampf, kf.mars.outcome, n])
		kf.queue_free()
		p.queue_free()
		await process_frame
	_bilanz()
	quit(1 if befunde > 0 else 0)


func _art(kf, e: Dictionary) -> String:
	var af = kf.figures.get(e.actor)
	var fx = kf._fx_of(e, kf.mars.find(e.actor), kf.mars.find(e.target), true)
	if fx != null:
		return "fern" if fx == "ARROW" else "zauber"
	if e.get("spell") != null:
		return "zauber"
	return "sprung" if af != null and af.letzter_sprung else "nah"


func _wer(kf, id: String, kampf: String) -> String:
	var f = kf.figures.get(id)
	if f != null and f.fighter.monster != null:
		return String(f.fighter.monster.id)
	var cls := kampf.get_slice("/", 1)
	return ("Held " + cls.get_slice("+", 0)) if id == "hero" else ("Söldner " + cls.get_slice("+", 1))


static func zucken(nm: String) -> bool:
	return nm == "Treffer" or nm == "Sturz" or nm.begins_with("SS_GetHit")


static func abwehr(nm: String) -> bool:
	return nm.begins_with("SS_Block") or nm.begins_with("SS_Parry") or nm == "Abwehr"


func _bild(kf, n: int, kampf: String) -> void:
	# neue Meldung: Angriff über die Seiten (kampfort.gd _play_say: across und roll/spell/DUCKED), Aufschlag sofort oder später
	var s = kf.shown
	if not is_same(s, letzt_shown) and s is Dictionary:
		var vor = letzt_shown
		letzt_shown = s
		var landung := false
		if warte != null and s.get("actor") == warte.actor and s.get("target") == warte.target and s.get("text") == warte.text and is_same(s.get("roll"), warte.roll):
			landung = true
		elif s.get("actor") != null and s.get("target") != null and kf.figures.has(s.actor) and kf.figures.has(s.target):
			var by = kf.mars.find(s.actor)
			var tg = kf.mars.find(s.target)
			if by != null and tg != null and s.actor != s.target and by.side != tg.side and (s.get("roll") != null or s.get("spell") != null or s.get("cue") == "DUCKED"):
				var tf = kf.figures[s.target]
				var a := {"kampf": kampf, "actor": s.actor, "target": s.target, "text": s.get("text"), "roll": s.get("roll"), "cue": str(s.get("cue")),
					"wer": _wer(kf, s.actor, kampf), "ziel": _wer(kf, s.target, kampf), "art": _art(kf, s), "start": n, "land": -1,
					"pos0": tf.position, "weg": 0.0, "anims": [], "zuck": "", "zuck_n": -1, "zuck_len": 0.0, "zuck_dauer": -1.0, "abw": "",
					"tot": false, "luecke": INF, "before": (vor.get("hp", {}) if vor is Dictionary else {}).get(s.target, tg.hp)}
				warte = a
				offen.append(a)
				# vorher-Kopie (kampfort.gd spaeter: shown.hp ist das alte hp): der Aufschlag kommt noch; sonst ist er jetzt
				landung = not (vor is Dictionary and is_same(s.get("hp"), vor.get("hp")))
		if landung and warte != null:
			warte.land = n
			var hp_nach: int = int(s.get("hp", {}).get(warte.target, warte.before))
			warte.ausgang = "Treffer" if hp_nach < int(warte.before) else ("Wirkung" if not kf._missed(s) and s.get("cue") != "DUCKED" and s.get("cue") != "EVADED" else "Fehlwurf")
			warte.tot = hp_nach <= 0
			warte.schild = kf.figures[warte.target].blockt()
			warte = null
	# Bewegung jedes Ziels in Messung
	for id in kf.figures:
		var f = kf.figures[id]
		var nm := String(f.anim.current_animation) if f.anim else ""
		var v: Array = anim_vor.get(id, ["", n, 0.0])
		if nm != v[0]:
			v = [nm, n, f.anim.get_animation(nm).length / maxf(0.01, absf(f.anim.get_playing_speed())) if nm != "" and f.anim.has_animation(nm) else 0.0]
			anim_vor[id] = v
	var rest := []
	for a in offen:
		var f = kf.figures.get(a.target)
		if f == null:
			_fertig(a)
			continue
		var nm: String = anim_vor[a.target][0]
		if a.anims.is_empty() or a.anims[a.anims.size() - 1] != nm:
			a.anims.append(nm)
		a.weg = maxf(a.weg, Vector2(f.position.x - a.pos0.x, f.position.z - a.pos0.z).length()) if a.land < 0 or n <= a.land + int(WEG_S * 30) else a.weg
		if a.land >= 0:
			if absi(n - a.land) <= FENSTER and abwehr(nm) and a.abw == "":
				a.abw = nm
			if a.zuck == "" and zucken(nm) and n >= a.land - FENSTER and n <= a.land + FENSTER + 1:
				a.zuck = nm
				a.zuck_n = anim_vor[a.target][1]
				a.zuck_len = anim_vor[a.target][2]
			elif a.zuck != "" and a.zuck_dauer < 0.0 and nm != a.zuck:
				a.zuck_dauer = (n - a.zuck_n) / 30.0
			# Lücke Waffe–Körper wie treffen_709: kleinste im Fenster ±FENSTER um den Aufschlag (nur Nahkampf und Sprung)
			if a.art in ["nah", "sprung"] and n <= a.land + FENSTER and kf.figures.has(a.actor):
				a.luecke = minf(a.luecke, minf(_luecke(kf.figures[a.actor], f)[0], a.get("luecke_vor", INF)))
		elif a.art in ["nah", "sprung"] and kf.figures.has(a.actor):
			# vor dem Aufschlag: die letzten FENSTER Bilder (Ring)
			var r: Array = a.get("ring", [])
			r.append(_luecke(kf.figures[a.actor], f)[0])
			if r.size() > FENSTER:
				r.pop_front()
			a.ring = r
			a.luecke_vor = r.min()
		if a.land < 0 and n - a.start > 30 * 8:     # ohne Aufschlag (kein shown = e): Meldung ging verloren
			a.land = n
			a.ausgang = "ohne Aufschlag"
		if a.land >= 0 and n > a.land + int(WEG_S * 30) + 1 and (a.zuck == "" or a.zuck_dauer >= 0.0 or n > a.land + 60):
			_fertig(a)
		else:
			rest.append(a)
	offen = rest


func _fertig(a: Dictionary) -> void:
	if not a.has("ausgang"):
		a.ausgang = "ohne Aufschlag"
	if a.zuck != "" and a.zuck_dauer < 0.0:
		a.zuck_dauer = a.zuck_len     # lief bis zum Ende der Messung
	var ort: bool = a.weg > STEH_M
	var ausw_anim := false
	for nm in a.anims:
		if String(nm).begins_with("Ausweichen"):
			ausw_anim = true
	var b := []
	match a.ausgang:
		"Treffer":
			if a.tot:
				pass     # Sterben ist sichtbar (1215)
			elif a.zuck == "":
				b.append("Treffer ohne Zucken")
			elif a.zuck_dauer < a.zuck_len * ZUCK_ANTEIL - 0.001:
				b.append("Zucken abgebrochen (%.2f von %.2f s)" % [a.zuck_dauer, a.zuck_len])
			if a.zuck == "" and not a.tot and (a.abw != "" or ort):
				b.append("Treffer sieht aus wie %s" % ("Abwehr" if a.abw != "" else "Ausweichen"))
		"Fehlwurf":
			if a.abw == "" and not ort:
				b.append("Fehlwurf ohne Abwehr und Ortswechsel")
			if ausw_anim and not ort:
				b.append("Ausweichen ohne Ortswechsel")
			if a.zuck != "":
				b.append("Fehlwurf sieht aus wie Treffer")
		"ohne Aufschlag":
			b.append("ohne Aufschlag")
	a.befund = b
	a.ort = ort
	befunde += b.size()
	alle.append(a)
	if log_an or not b.is_empty():
		print("Angriff %s Bild %d: %s → %s (%s), %s %s; Zucken %s %.2f/%.2f s, Abwehr %s, Weg %.2f m, Lücke %s, Bewegungen %s%s" % [a.kampf, a.land, a.wer, a.ziel,
			a.target, a.art, a.ausgang, a.zuck if a.zuck != "" else "-", a.zuck_dauer, a.zuck_len, a.abw if a.abw != "" else "-", a.weg,
			("%.2f m" % a.luecke) if a.luecke < INF else "-", ",".join(a.anims), (" BEFUND " + "; ".join(b)) if not b.is_empty() else ""])


func _bilanz() -> void:
	var je := {}     # Angreifer -> {Ausgang -> [n, Befunde]}
	var arten := {}
	var luft := {}   # Angreifer -> [n, über LUFT_M, größte]
	for a in alle:
		var z: Dictionary = je.get(a.wer, {})
		var aus: String = a.ausgang
		if aus == "Fehlwurf":
			aus = "Abwehr" if a.abw != "" else ("Ausweichen" if a.ort else "Fehlwurf leer")
		var e: Array = z.get(aus, [0, 0])
		e[0] += 1
		e[1] += a.befund.size()
		z[aus] = e
		je[a.wer] = z
		var ar: Dictionary = arten.get(a.wer, {})
		ar[a.art] = true
		arten[a.wer] = ar
		if a.ausgang == "Treffer" and a.luecke < INF:
			var l: Array = luft.get(a.wer, [0, 0, -INF])
			l[0] += 1
			l[1] += 1 if a.luecke > LUFT_M else 0
			l[2] = maxf(l[2], a.luecke)
			luft[a.wer] = l
	var spalten := ["Treffer", "Abwehr", "Ausweichen", "Fehlwurf leer", "Wirkung", "ohne Aufschlag"]
	print("")
	print("| Angreifer | Arten | " + " | ".join(spalten) + " | Treffer Lücke > %.0f cm (größte) |" % (LUFT_M * 100))
	print("|---|---|" + "---|".repeat(spalten.size()) + "---|")
	var namen: Array = je.keys()
	namen.sort()
	for w in namen:
		var z: Dictionary = je[w]
		var zeile := "| %s | %s |" % [w, ",".join(arten[w].keys())]
		for sp in spalten:
			var e: Array = z.get(sp, [0, 0])
			zeile += " %d%s |" % [e[0], (" (%d Befund)" % e[1]) if e[1] > 0 else ""]
		var l: Array = luft.get(w, [0, 0, -INF])
		zeile += (" %d von %d (%.2f m) |" % [l[1], l[0], l[2]]) if l[0] > 0 else " - |"
		print(zeile)
	var arten_befund := {}
	for a in alle:
		for x in a.befund:
			var k := String(x).get_slice(" (", 0)
			arten_befund[k] = int(arten_befund.get(k, 0)) + 1
	print("Befundarten: %s" % str(arten_befund))
	print("TREFFERBILD1627 %d Angreiferarten, %d Angriffe, %d Befunde" % [je.size(), alle.size(), befunde])


## wie treffen_709 _waffe: Strecken der Waffe [a, b, Radius]; ohne Waffe Kopf, Kiefer, Hände
func _waffe(f) -> Array:
	var out: Array = []
	for g in f.traegt():
		var nm := String(g[2])
		if nm == "" or nm.contains("shield") or nm.contains("Shield"):
			continue
		var box: AABB = g[1]
		var lang := box.get_longest_axis_index()
		var p0: Vector3 = box.get_center()
		var p1: Vector3 = p0
		p0[lang] = box.position[lang]
		p1[lang] = box.end[lang]
		out.append([g[0] * p0, g[0] * p1, 0.0, nm])
	if not out.is_empty():
		return out
	var ks: Array = f.kapseln()
	if f.fighter.monster == null:
		for i in range(10, mini(12, ks.size())):
			out.append(ks[i] + ["Hand"])
		return out if not out.is_empty() else ks
	for c in ks:
		if c.size() > 3:
			for w in KOPF:
				if String(c[3]).contains(w):
					out.append(c)
					break
	return out if not out.is_empty() else ks


## wie treffen_709 _luecke (Körper: koerper(); Schild als zweite Zahl)
func _luecke(a, b) -> Array:
	var best := INF
	var tk: Array = b.koerper()
	for w in _waffe(a):
		for c in tk:
			var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(w[0], w[1], c[0], c[1])
			best = minf(best, pq[0].distance_to(pq[1]) - float(w[2]) - float(c[2]))
	return [best]
