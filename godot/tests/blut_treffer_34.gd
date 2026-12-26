## Auftrag 34 (Chef 24.12. zu Testbuild 332.1: „Der hat mich dann irgendwie getroffen, aber das Blut kam erst später. … grundsätzlich,
## glaube ich, sollte das Blut halt da kommen, wo man getroffen wird.“): Blut gegen Treffer, gemessen am echten Kampfort.
##
## Je Probekampf spielen Held und Gegner von selbst; alle haben viel Leben, damit keiner fällt. Der Test misst in jedem Bild selbst,
## ohne die Rechnung des Waffenhalts zu benutzen, wie nah jede Waffe im Bild (auch die Nebenhand) dem Körper des Getroffenen ist und
## an welcher Stelle. Gemessen wird die Stellung in jedem Bild, wie der Spieler sie sieht (der Weg dazwischen nicht: eine Klinge dreht
## sich im Schwung bis 2 m je Bild, die gerade Verbindung zweier Stellungen ginge durch Körper, die sie nie berührt).
## Eine Waffe berührt den Körper, wenn sie ihm so nah ist, wie das Spiel eine Klinge am Körper anhält (regeln/waffen_stopp.json
## blut.beruehrt_m), und sich in dem Bild gegen den eigenen Körper bewegt hat (schwung_m_s; eine Klinge, die
## nur nah am Gegner ruht, trifft nicht; der Waffenhalt hält sie in dem Bild an, in dem sie ankommt, darum zählt auch das Tempo
## im Bild davor) oder seitdem dort steht.
## Für jeden Nahtreffer, nach dem Blut spritzt (Effekt fx.anlass.treffer; der Tierbiss hat keine Waffe und zählt nicht):
##   Zeit: das erste Blut erscheint höchstens zeit_max_bilder vor oder nach dem ersten Bild, in dem eine Waffe den Körper berührt.
##   Wirkung: das Zucken des Getroffenen (figur.hurt_at) und die Zahl (die Anzeige zeigt weniger Leben, kampfort.shown) kommen
##         höchstens wirkung_max_bilder vor oder nach dieser ersten Berührung (Chef 24.12. zu 332.5: „Timing Treffer mit Blut“);
##         ebenso der Klang des Treffers (klang.gd kampf, gehört von einem Lauscher statt des Autoloads Klang). Der Hieb eines
##         Helden klingt dazu im Schwung, mindestens schwung_vor_klang_min_bilder vor dem Klang des Treffers.
##   Ort:  jedes Blut sitzt höchstens abstand_max_m von der Klinge einer Waffe, die den Körper in diesem Bild oder dem davor
##         berührt (das Blut bleibt an der Wunde, die Klinge geht im Schwung weiter).
## Berührt im Bild keine Waffe den Körper (die Regeln sagen Treffer, das Bild nicht), ist das Auskunft: der Waffenhalt ist nicht
## Sache dieses Tests, und ohne Berührung gibt es keine Stelle des Treffers. Die Tabelle nennt dann den Abstand des Bluts zur Stelle
## des Körpers, der eine Waffe bis dahin am nächsten kam; kam keine näher als blut.an_klinge_bis_m, sitzt es an der Brust („Klinge fern“).
## Umfang und Schwellen: tests/blut_treffer_34.json. Aufruf im Ordner godot (mit den gekauften Effekten und allen Modellen):
##   --headless --fixed-fps 30 -s res://tests/blut_treffer_34.gd      Exit 0 = gut
## BLUT34_GEGENPROBE=ort oder =zeit: der Test verfälscht seine eigene Messung des Bluts, =wirkung: die von Zucken und Zahl, =klang: die des Klangs, =schwung: die des Schwungs; Exit 1.
## BLUT34_NUR=GOBLINS,WOLVES schränkt die Gegner ein, BLUT34_OHNE_HELDEN=1 lässt Helden- und Waffenkämpfe weg.
## BLUT34_TABELLE=<Datei>: Messtabelle je Angreifer und Schlag als Markdown.
## BLUT34_STAB=1: nur die Kämpfe aus stab_gegen (Stab gegen Skelett; Fund 24.12.: im ersten Bild des Stabschlags lag der Stab ein
## Bild lang im Ziel). Sie gehören zum Grundumfang.
## BLUT34_REIHE=1: nur die Reihe aus reihe (jede Waffe gegen jeden Gegner), mit BLUT34_NUR auf einzelne Gegner beschränkt.
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Figur = preload("res://kampf/figur.gd")
const DATEN := "res://tests/blut_treffer_34.json"

var T := {}
var kontakt_m := 0.0
var klinge_fern := 0
var ungemessen := {}     # "Angreifer Schlag" -> Zahl: Blut ohne messbare Waffe im Bild (Biss, Klaue, Zauber, Waffe ohne Kapseln); Auskunft
var fehler: Array[String] = []
var tabelle := {}        # "Angreifer Schlag" -> {n, dt: [], ab: [], ohne: n, fehler: n}
var schlaege := 0
var ohne_beruehrung := 0
var gegenprobe := OS.get_environment("BLUT34_GEGENPROBE")
var zuck := {}           # je Kampf: Figur -> Bilder, in denen sie zu zucken beginnt
var zahl := {}           # je Kampf: Figur -> Bilder, in denen die Anzeige weniger Leben für sie zeigt
var klang_bilder := {}   # je Kampf: Angreifer -> Bilder, in denen der Klang seines Treffers beginnt
var schwung_bilder := {} # je Kampf: Angreifer -> Bilder, in denen der Schwung seiner Waffe klingt (Auskunft)
var lauscher := Lauscher.new()


## hört statt des Autoloads Klang mit (wie tests/kampfklang_939.gd), rechnet aber wie das Spiel (klang/klang.gd kampf)
## und merkt sich zu jedem Klang den Angreifer der Meldung, die ihn bestellt hat
class Lauscher extends "res://klang/klang.gd":
	var gehoert: Array = []     # [Klang, Angreifer]
	var _fuer := ""
	func kampf(e: Dictionary, mars, treffer_ms := -1) -> void:
		_fuer = String(e.actor) if e.actor != null else ""
		super.kampf(e, mars, treffer_ms)
		if treffer_ruf.is_valid():
			var ruf := treffer_ruf
			var wer := _fuer
			treffer_ruf = func() -> void:
				_fuer = wer
				ruf.call()
				_fuer = ""
		if schwung_ruf.is_valid():
			var ruf2 := schwung_ruf
			var wer2 := _fuer
			schwung_ruf = func(dazu: bool) -> void:
				_fuer = wer2
				ruf2.call(dazu)
				_fuer = ""
		_fuer = ""
	func _bald(ms: int, was: Callable) -> void:
		var wer := _fuer
		super._bald(ms, func() -> void:
			var alt := _fuer
			_fuer = wer
			was.call()
			_fuer = alt)
	func effekt(id: String, _pegel := 0.8, _tempo := 1.0, _nr := -1) -> void:
		gehoert.append([id, _fuer])
	func stimme(_id: String, _ruf: String, _elite := false, _pegel := 0.8) -> void:
		pass


func _initialize() -> void:
	T = JSON.parse_string(FileAccess.get_file_as_string(DATEN))
	kontakt_m = float(Figur._waffen_stopp_regel()["blut"]["beruehrt_m"])
	_lauf.call_deferred()


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	if not TrefferFx.aktiv() or TrefferFx.szene(TrefferFx.fuer_anlass("treffer")) == null:
		print("FEHLER BLUT34 ohne den Effekt fx.anlass.treffer ist nichts zu messen (gekaufte Effekte fehlen)")
		quit(1)
		return
	var alt := root.get_node_or_null("Klang")
	if alt != null:
		root.remove_child(alt)
		alt.queue_free()
	lauscher.name = "Klang"
	root.add_child(lauscher)
	var nur := OS.get_environment("BLUT34_NUR")
	var gegner: Array = (T["gegner"] as Array) if not (T["gegner"] as Array).is_empty() else Probe.FOES.keys()
	if nur != "":
		gegner = Array(nur.split(","))
	var nur_stab := OS.get_environment("BLUT34_STAB") != ""
	var nur_reihe := OS.get_environment("BLUT34_REIHE") != ""
	if nur_reihe:
		for w: String in T["reihe"]["waffen"]:
			for foe: String in T["reihe"]["gegen"]:
				if nur == "" or foe in gegner:
					await _kampf("FIGHTER", w, foe)
		gegner = []
	if nur_stab:
		gegner = []
	if nur_stab or (nur == "" and not nur_reihe):
		for paar: Array in T["stab_gegen"]:
			await _kampf(String(paar[0]), String(paar[1]), String(paar[2]))
	for foe: String in gegner:
		await _kampf("FIGHTER", "", foe)
	if OS.get_environment("BLUT34_OHNE_HELDEN") == "" and not nur_stab and not nur_reihe:
		for cls: String in T["helden"]:
			for foe: String in T["held_gegen"]:
				if cls != "FIGHTER" or not foe in gegner:
					await _kampf(cls, "", foe)
		for w: String in T["waffen"]:
			for foe: String in T["waffen_gegen"]:
				await _kampf("FIGHTER", w, foe)
	for f in fehler.slice(0, 40):
		print("FEHLER " + f)
	_tabelle_schreiben()
	var un: Array = ungemessen.keys()
	un.sort()
	var ungemessen_n: int = 0
	for k: String in un:
		ungemessen_n += int(ungemessen[k])
	print("BLUT34 %d Schläge mit Blut, davon %d ohne Berührung im Bild (Auskunft; bei %d kam die Klinge nie in die Nähe, Blut an der Brust), ungemessen: %d, %d Verstöße (Zeit höchstens %d Bilder, Ort höchstens %.2f m, Berührung ab %.2f m)" % [
			schlaege, ohne_beruehrung, klinge_fern, ungemessen_n, fehler.size(), int(T["zeit_max_bilder"]), float(T["abstand_max_m"]), kontakt_m])
	print("BLUT34 Blut ohne messbare Waffe im Bild (nicht gemessen, Auskunft): " + ", ".join(un.map(func(k: String) -> String: return "%s %d" % [k, int(ungemessen[k])])))
	print("BLUT34 " + ("gut" if fehler.is_empty() and schlaege > 0 else "FEHLER"))
	quit(0 if fehler.is_empty() and schlaege > 0 else 1)


## ein Probekampf: Held [cls] (mit [waffe], leer = seine eigene) allein gegen [foe]
func _kampf(cls: String, waffe: String, foe: String) -> void:
	seed(int(T["saat"]))
	var p := Probe.new()
	p.hero_cls = cls
	p.merc_cls = "CLERIC"
	p.foe = foe
	p.kerbe_an = true
	p.ohne_soeldner = true
	root.add_child(p)
	await process_frame
	if waffe != "":
		var blatt: Dictionary = p.tables["probe"][cls]["hero"]["hero"]
		blatt["main"] = {"id": waffe, "de": waffe, "en": waffe, "atk": 0, "dmg": [1, 6, 0], "ranged": false, "reach": waffe == "halberd",
				"two": waffe in (T["zweihaendig"] as Array), "type": "SLASHING"}
		blatt["second"] = null
		if waffe in (T["zweihaendig"] as Array):
			blatt["schild"] = ""
	p._start(int(T["saat"]))
	var kf: Variant = p.fight
	var name := "%s%s gegen %s" % [cls, " mit " + waffe if waffe != "" else "", foe]
	if kf == null:
		fehler.append("%s: kein Kampf" % name)
		p.queue_free()
		return
	# vor dem ersten Schritt der Regeln (der Kampfort hängt erst am Ende dieses Bilds im Baum): alle spielen von selbst, keiner fällt
	Bedienung.blut = 2
	for f: Variant in kf.mars.all:
		f.max_hp = int(T["leben"])
		f.hp = int(T["leben"])
		if f.side == "PARTY":
			f.auto = true
	kf.mars.set_autopilot(true)
	for i in 6:
		await process_frame
	# gleichlaufend: die Uhr des Kampfs zählt Bilder statt echter Zeit (die Anzeige gibt es erst, wenn der Kampfort im Baum hängt)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / float(T["bilder_je_s"]))
	if not kf.busy:
		kf.go_on()
	var blut_pfad: String = TrefferFx.szene(TrefferFx.fuer_anlass("treffer")).resource_path
	var bekannt := {}
	var offen := {}     # Angreifer -> Schlag
	var n_vor := schlaege
	var blut_n := 0     # Blut-Effekte dieses Kampfs, davon keinem Schlag zugeordnet
	var blut_frei := 0
	zuck = {}
	zahl = {}
	klang_bilder = {}
	schwung_bilder = {}
	lauscher.gehoert.clear()
	# Klänge eines Treffers: die der Tabelle fx_klang und der kritische (klang.gd _fx_klang)
	var treffer_klaenge: Array = (lauscher.kampftabelle.get("fx_klang", {}) as Dictionary).values()
	treffer_klaenge.append(lauscher._fx_klang("SLASH", true))
	var zuck_alt := {}
	var leben_alt := {}
	for bild in range(1, int(T["bilder_je_kampf"]) + 1):
		# gleichlaufend: rechnen die Regeln im Hintergrund und das Bild hat alles gezeigt, steht das Bild, bis die nächste Meldung da
		# ist; sonst liefe es je nach Last des Rechners verschieden viele Bilder weiter (Vorbild tests/dreh_2065.gd)
		var bis := Time.get_ticks_msec() + int(T["rechnen_max_ms"])
		while kf.busy and not kf.ring_open and not kf.playing and kf.beats.is_empty() and kf.worker != null and kf.worker.is_alive() \
				and Time.get_ticks_msec() < bis:
			OS.delay_msec(1)
		await process_frame
		if kf.ring_open:
			kf._answer_ring("NONE")
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
			if kf.mars.pilot_next() or kf.mars.set_autopilot(true):
				kf.go_on()
		if kf.mars.outcome != "ONGOING":
			break
		for id: String in kf.figures:
			var hz := float(kf.figures[id].hurt_at)
			if hz >= 0.0 and hz != float(zuck_alt.get(id, -1.0)):
				if not zuck.has(id):
					zuck[id] = []
				zuck[id].append(bild)
			zuck_alt[id] = hz
		var sh: Variant = kf.shown
		if sh is Dictionary and sh.get("hp") is Dictionary:
			for id: Variant in sh["hp"]:
				if leben_alt.has(id) and int(sh["hp"][id]) < int(leben_alt[id]):
					if not zahl.has(String(id)):
						zahl[String(id)] = []
					zahl[String(id)].append(bild)
				leben_alt[id] = int(sh["hp"][id])
		for kl: Array in lauscher.gehoert:
			var wohin: Dictionary = klang_bilder if kl[0] in treffer_klaenge else schwung_bilder
			if kl[0] in treffer_klaenge or String(kl[0]).begins_with("swing"):
				if not wohin.has(kl[1]):
					wohin[kl[1]] = []
				wohin[kl[1]].append(bild)
		lauscher.gehoert.clear()
		var neu: Array[Vector3] = []
		for ch: Node in kf.get_children():
			if ch is Node3D and String(ch.scene_file_path) == blut_pfad and not bekannt.has(ch.get_instance_id()):
				bekannt[ch.get_instance_id()] = true
				neu.append((ch as Node3D).global_position)
		for id: String in kf.figures:
			var fig: Variant = kf.figures[id]
			if fig.down or fig.fighter == null:
				continue
			if fig.lunging() and (not offen.has(id) or int(offen[id]["ende"]) >= 0):
				if offen.has(id):
					_auswerten(name, offen[id])
				offen[id] = {"wer": id, "art": _art(fig), "schlag": "", "bilder": {}, "im_schlag": {}, "gestartet": false, "blut": [], "ende": -1, "auf": "", "alt": {}, "ort": fig.global_position}
			if not offen.has(id):
				continue
			var s: Dictionary = offen[id]
			# Erst beim echten Schlagbeginn festlegen: vor dem Hieb (z. B. in Ausweichen oder Drehen_L/R)
			# trägt fig.schlag_name noch den Namen des vorigen Schlags.
			if not bool(s["gestartet"]) and fig.schlag_name != "":
				s["schlag"] = fig.schlag_name
			if not fig.lunging() and int(s["ende"]) < 0:
				s["ende"] = bild
			# Wie figur.gd:7586 startet die Messung erst mit der Schlagbewegung selbst (nicht schon in Drehen_L/R davor).
			var im_schlag: bool = s["schlag"] != "" and fig.anim != null and String(fig.anim.current_animation) == String(s["schlag"])
			if not bool(s["gestartet"]):
				if not im_schlag:
					if int(s["ende"]) >= 0 and bild - int(s["ende"]) > int(T["nachlauf_bilder"]):
						_auswerten(name, s)
						offen.erase(id)
					continue
				s["gestartet"] = true
				s["ort"] = fig.global_position
			s["im_schlag"][bild] = im_schlag
			s["bilder"][bild] = _messen(kf, fig, s)
			if int(s["ende"]) >= 0 and bild - int(s["ende"]) > int(T["nachlauf_bilder"]):
				_auswerten(name, s)
				offen.erase(id)
		if not neu.is_empty():
			# das Blut gehört zum Schlag dessen, den die Anzeige als Schlagenden nennt, sonst zum zuletzt begonnenen
			var wer := String(kf.ui.bleeding.get("by", "")) if not kf.ui.bleeding.is_empty() else ""
			if not offen.has(wer):
				wer = ""
				for id: String in offen:
					if (offen[id]["bilder"] as Dictionary).is_empty():
						continue
					if wer == "" or int((offen[id]["bilder"] as Dictionary).keys()[0]) > int((offen[wer]["bilder"] as Dictionary).keys()[0]):
						wer = id
			blut_n += neu.size()
			if wer == "":
				blut_frei += neu.size()
			else:
				for pos: Vector3 in neu:
					offen[wer]["blut"].append([bild, pos])
				if String(kf.ui.bleeding.get("by", "")) == wer:
					offen[wer]["auf"] = String(kf.ui.bleeding.get("on", ""))
	for id: String in offen:
		_auswerten(name, offen[id])
	print("BLUT34 %s: %s, %d Schläge mit Blut und Waffe im Bild, %d Blut-Effekte, davon %d ohne Schlag" % [name, kf.mars.outcome, schlaege - n_vor, blut_n, blut_frei])
	kf.queue_free()
	p.queue_free()
	await process_frame
	await process_frame


func _art(fig: Variant) -> String:
	if fig.fighter.monster == null:
		return "Held:%s" % (fig._waffe_id() if fig._waffe_id() != "" else "Faust")
	return fig._waffen_schluessel("waffe-im-modell")


## Waffen im Bild als {Name: Kapseln}, in der Haltung, die das Bild zeigt (mit den Schichten der Figur: Drehung, Atem, Schildarm;
## die rohe Haltung der Bewegung liegt bis 20 cm daneben). Die Nebenhand des Gegners (Netz „Nebenhand“) kennt der Waffenhalt nicht;
## der Test misst sie selbst, wo die Figur sie nicht anbietet
func _waffen(fig: Variant) -> Dictionary:
	var out := {}
	var ks: Array = fig._waffe_kapseln(true)
	if not ks.is_empty():
		out["Waffe"] = ks
	if fig.fighter.monster == null:
		return out
	if fig.has_method("_neben_kapseln"):
		var nk: Array = fig._neben_kapseln()
		if not nk.is_empty():
			out["Nebenhand"] = nk
		return out
	var sk := fig._find(fig.model, "Skeleton3D") as Skeleton3D if fig.model else null
	if sk == null:
		return out
	for at: Variant in fig.find_children("*", "BoneAttachment3D", true, false):
		for mm: Variant in at.find_children("Nebenhand*", "MeshInstance3D", true, false):
			if not mm.visible:
				continue
			var rel: Transform3D = at.global_transform.affine_inverse() * mm.global_transform
			var tr: Transform3D = sk.global_transform * sk.get_bone_global_pose(at.bone_idx) * rel
			var sc := absf(tr.basis.get_scale().x)
			var segs := []
			for k: Array in Figur._mesh_strecken(mm, Figur._klinge_ab("dagger")):
				segs.append([tr * (k[0] as Vector3), tr * (k[1] as Vector3), float(k[2]) * sc])
			if not segs.is_empty():
				out["Nebenhand"] = segs
	return out


## je Gegenüber und Waffe: [Abstand der Waffe zum Körper (m, ≤ 0 = drin), nächste Stelle an der Oberfläche des Körpers, Tempo der
## Waffe gegen den eigenen Körper seit dem Bild davor (m/s)]
func _messen(kf: Variant, fig: Variant, s: Dictionary) -> Dictionary:
	var out := {}
	var ws := _waffen(fig)
	var alt: Dictionary = s["alt"]
	var gang: Vector3 = fig.global_position - (s["ort"] as Vector3)
	s["alt"] = ws
	s["ort"] = fig.global_position
	var dt := 1.0 / float(T["bilder_je_s"])
	for id: String in kf.figures:
		var z: Variant = kf.figures[id]
		if z == fig or z.fighter == null or z.fighter.side == fig.fighter.side or z.down:
			continue
		var je := {}
		var leib: Array = z.koerper()
		for nm: String in ws:
			var w: Array = ws[nm]
			var w_alt: Array = alt.get(nm, [])
			if w_alt.size() != w.size():
				w_alt = w
			var weg := 0.0
			for i in w.size():
				weg = maxf(weg, maxf(((w[i][0] as Vector3) - (w_alt[i][0] as Vector3) - gang).length(), ((w[i][1] as Vector3) - (w_alt[i][1] as Vector3) - gang).length()))
			var d := INF
			var pt := Vector3.INF
			for i in w.size():
				for k: Array in leib:
					var pq: PackedVector3Array = Geometry3D.get_closest_points_between_segments(w[i][0], w[i][1], k[0], k[1])
					var dd := pq[0].distance_to(pq[1]) - float(w[i][2]) - float(k[2])
					if dd < d:
						d = dd
						var r: Vector3 = pq[0] - pq[1]
						pt = pq[1] + (r.normalized() * float(k[2]) if r.length() > 0.0001 else Vector3.ZERO)
			je[nm] = [d, pt, weg / dt if dt > 0.0 else 0.0, w]
		out[id] = je
	return out


func _auswerten(kampf: String, s: Dictionary) -> void:
	var blut: Array = s["blut"]
	var bilder: Dictionary = s["bilder"]
	if blut.is_empty():
		return
	var schluessel := "%s %s" % [s["art"], s["schlag"]]
	if bilder.is_empty():
		ungemessen[schluessel] = int(ungemessen.get(schluessel, 0)) + 1
		return
	var wirkung := {"Zucken": _erstes(zuck.get(String(s["auf"]), []), bilder), "Zahl": _erstes(zahl.get(String(s["auf"]), []), bilder),
			"Klang": _erstes(klang_bilder.get(String(s["wer"]), []), bilder)}
	var schwung := _erstes(schwung_bilder.get(String(s["wer"]), []), bilder)
	if gegenprobe == "schwung" and schwung >= 0:
		schwung += int(T["gegenprobe_bilder"])
	if gegenprobe in ["wirkung", "klang"]:
		for wk: String in wirkung:
			if int(wirkung[wk]) >= 0 and (wk == "Klang") == (gegenprobe == "klang"):
				wirkung[wk] = int(wirkung[wk]) + int(T["gegenprobe_bilder"])
	if gegenprobe == "ort":
		for b: Array in blut:
			b[1] += Vector3.UP * float(T["gegenprobe_m"])
	elif gegenprobe == "zeit":
		for b: Array in blut:
			b[0] += int(T["gegenprobe_bilder"])
	var fs: Array = bilder.keys()
	fs.sort()
	# der Getroffene: den die Anzeige nennt, sonst der, dem eine Waffe am nächsten kam
	var auf := String(s["auf"])
	if auf == "" or not (bilder[fs[0]] as Dictionary).has(auf):
		var nah := INF
		for f: int in fs:
			for id: String in bilder[f]:
				for nm: String in bilder[f][id]:
					if float(bilder[f][id][nm][0]) < nah:
						nah = float(bilder[f][id][nm][0])
						auf = id
	if auf == "":
		ungemessen[schluessel] = int(ungemessen.get(schluessel, 0)) + 1
		return     # ohne Waffe im Bild (Biss, Klaue): nicht Sache dieses Tests
	var erst := -1          # erstes Bild mit Berührung
	var erst_nm := ""
	var eng := INF          # engste Stelle bis zum ersten Blut
	var eng_f := -1
	var eng_pt := Vector3.INF
	var beruehrt := {}      # Bild -> {Waffe: true}: berührt in diesem Bild (im Schwung angekommen oder seitdem dort)
	var dran := {}
	var tempo_alt := {}     # Tempo der Waffe im Bild davor: der Waffenhalt hält sie in dem Bild an, in dem sie ankommt
	var im_schlag_map: Dictionary = s.get("im_schlag", {})
	for f: int in fs:
		var je: Dictionary = (bilder[f] as Dictionary).get(auf, {})
		beruehrt[f] = {}
		if not bool(im_schlag_map.get(f, true)):
			dran.clear()
			tempo_alt.clear()
			continue
		for nm: String in je:
			var d := float(je[nm][0])
			if d < eng and f <= int(blut[0][0]):
				eng = d
				eng_f = f
				eng_pt = je[nm][1]
			var im_schwung: bool = maxf(float(je[nm][2]), float(tempo_alt.get(nm, 0.0))) >= float(T["schwung_m_s"])
			tempo_alt[nm] = float(je[nm][2])
			if d <= kontakt_m and (im_schwung or dran.has(nm)):
				dran[nm] = true
				beruehrt[f][nm] = true
				if erst < 0:
					erst = f
					erst_nm = nm
			elif d > kontakt_m:
				dran.erase(nm)
	if eng == INF or String(s["schlag"]) in (T["ohne_schlag"] as Array):
		ungemessen[schluessel] = int(ungemessen.get(schluessel, 0)) + 1
		return     # ohne Waffe im Bild, oder kein Nahtreffer
	schlaege += 1
	var f0: int = fs[0]
	if not tabelle.has(schluessel):
		tabelle[schluessel] = {"n": 0, "dt": [], "ab": [], "ohne": 0, "fehler": 0, "erst": {}, "Zucken": [], "Zahl": [], "Klang": []}
	var z: Dictionary = tabelle[schluessel]
	z["n"] += 1
	var wo := "%s, %s -> %s, Schlag ab Bild %d" % [kampf, schluessel, auf, f0]
	var schlecht := false
	var dt := 0
	if erst < 0:
		ohne_beruehrung += 1
		z["ohne"] += 1
	else:
		dt = int(blut[0][0]) - erst
		z["dt"].append(dt)
		z["erst"][erst_nm] = int((z["erst"] as Dictionary).get(erst_nm, 0)) + 1
		if absi(dt) > int(T["zeit_max_bilder"]):
			schlecht = true
			fehler.append("%s: Zeit: Blut im Bild %d des Schlags, erste Berührung (%s) im Bild %d, %+d Bilder" % [wo, int(blut[0][0]) - f0, erst_nm, erst - f0, dt])
		if String(s["auf"]) == auf:     # die Anzeige nennt den Getroffenen: Zucken und Zahl gegen die erste Berührung
			for wk: String in wirkung:
				if int(wirkung[wk]) < 0:
					schlecht = true
					fehler.append("%s: %s fehlt (erste Berührung im Bild %d)" % [wo, wk, erst - f0])
					continue
				z[wk].append(int(wirkung[wk]) - erst)
				if absi(int(wirkung[wk]) - erst) > int(T["wirkung_max_bilder"]):
					schlecht = true
					fehler.append("%s: %s im Bild %d des Schlags, erste Berührung (%s) im Bild %d, %+d Bilder" % [wo, wk, int(wirkung[wk]) - f0, erst_nm, erst - f0, int(wirkung[wk]) - erst])
			# der Hieb eines Helden klingt im Schwung, bevor er trifft (klang.gd kampf: Schwung der Gruppe)
			if String(s["art"]).begins_with("Held:") and int(wirkung["Klang"]) >= 0:
				if schwung < 0:
					schlecht = true
					fehler.append("%s: Klang des Schwungs fehlt (Klang des Treffers im Bild %d)" % [wo, int(wirkung["Klang"]) - f0])
				elif int(wirkung["Klang"]) - schwung < int(T["schwung_vor_klang_min_bilder"]):
					schlecht = true
					fehler.append("%s: Klang des Schwungs im Bild %d des Schlags, Klang des Treffers im Bild %d" % [wo, schwung - f0, int(wirkung["Klang"]) - f0])
	var ab_max := 0.0
	var fern := false       # ohne Berührung und die Klinge kam nie in die Nähe: das Blut sitzt an der Brust, kein Ort zu messen
	for b: Array in blut:
		var f: int = int(b[0])
		while not bilder.has(f) and f > f0:
			f -= 1
		# Abstand des Bluts zur Klinge einer Waffe, die in diesem Bild oder dem davor berührt (das Blut bleibt an der Wunde, die Klinge
		# geht im Schwung weiter); berührt keine in diesem Schlag, zur Stelle des Körpers, der eine Waffe bis dahin am nächsten kam
		var ab := INF
		var je: Dictionary = (bilder[f] as Dictionary).get(auf, {})
		for g: int in [f, f - 1]:
			var je_g: Dictionary = (bilder.get(g, {}) as Dictionary).get(auf, {})
			for nm: String in je_g:
				if (beruehrt.get(g, {}) as Dictionary).has(nm):
					for w: Array in je_g[nm][3]:
						ab = minf(ab, maxf(0.0, Geometry3D.get_closest_point_to_segment(b[1], w[0], w[1]).distance_to(b[1]) - float(w[2])))
		if ab == INF and erst < 0:     # ohne Berührung gibt es keine Stelle des Treffers: Auskunft
			if eng > float(Figur._waffen_stopp_regel()["blut"]["an_klinge_bis_m"]):
				fern = true
			ab_max = maxf(ab_max, (b[1] as Vector3).distance_to(eng_pt))
			continue
		elif ab == INF:     # in diesem Bild berührt keine mehr: gegen die nächste Klinge
			for nm: String in je:
				for w: Array in je[nm][3]:
					ab = minf(ab, maxf(0.0, Geometry3D.get_closest_point_to_segment(b[1], w[0], w[1]).distance_to(b[1]) - float(w[2])))
		ab_max = maxf(ab_max, ab)
		if ab > float(T["abstand_max_m"]):
			schlecht = true
			fehler.append("%s: Ort: Blut im Bild %d des Schlags %.3f m von der Klinge (Blut %s)" % [wo, int(b[0]) - f0, ab, (b[1] as Vector3).snapped(Vector3.ONE * 0.001)])
	if fern:
		z["fern"] = int(z.get("fern", 0)) + 1
		klinge_fern += 1
	z["ab"].append(ab_max)
	if schlecht:
		z["fehler"] += 1
	if OS.get_environment("BLUT34_SCHAU") != "":
		print("BLUT34 Schlag %s: Berührung Bild %s (%s), engste %.3f m im Bild %d, Blut in den Bildern %s, Zucken %s, Zahl %s, Zeit %+d, Ort %.3f m, Klang %s, Schwung %s%s" % [wo,
				str(erst - f0) if erst >= 0 else "keine", erst_nm, eng, eng_f - f0, blut.map(func(b: Array) -> int: return int(b[0]) - f0),
				str(int(wirkung["Zucken"]) - f0) if int(wirkung["Zucken"]) >= 0 else "fehlt", str(int(wirkung["Zahl"]) - f0) if int(wirkung["Zahl"]) >= 0 else "fehlt", dt, ab_max,
				str(int(wirkung["Klang"]) - f0) if int(wirkung["Klang"]) >= 0 else "fehlt",
				str((schwung_bilder.get(String(s["wer"]), []) as Array).filter(func(b: int) -> bool: return bilder.has(b)).map(func(b: int) -> int: return b - f0)) if schwung >= 0 else "keiner",
				" FEHLER" if schlecht else ""])
		if OS.get_environment("BLUT34_SCHAU") == "2":
			var zl := ""
			for f: int in fs:
				var je2: Dictionary = (bilder[f] as Dictionary).get(auf, {})
				zl += " %d:%s" % [f - f0, "/".join(je2.keys().map(func(nm: String) -> String: return "%.2f@%.0f" % [float(je2[nm][0]), float(je2[nm][2])]))]
			print("BLUT34   Abstand je Bild (%s):%s" % ["/".join(((bilder[fs[0]] as Dictionary).get(auf, {}) as Dictionary).keys()), zl])


## das erste Bild aus [liste], das in die Bilder dieses Schlags fällt, sonst -1
func _erstes(liste: Array, bilder: Dictionary) -> int:
	for b: int in liste:
		if bilder.has(b):
			return b
	return -1


func _tabelle_schreiben() -> void:
	var zeilen: Array[String] = ["| Angreifer und Schlag | Schläge mit Blut | erste Berührung durch | Blut gegen Berührung (Bilder) | Zucken gegen Berührung | Zahl gegen Berührung | Klang gegen Berührung | Blut bis Klinge (m) | ohne Berührung | davon Klinge fern | Verstöße |", "|---|---|---|---|---|---|---|---|---|---|---|"]
	var ks: Array = tabelle.keys()
	ks.sort()
	for k: String in ks:
		var z: Dictionary = tabelle[k]
		var dt: Array = z["dt"]
		var ab: Array = z["ab"]
		var wer: Array = (z["erst"] as Dictionary).keys().map(func(nm: String) -> String: return "%s %d" % [nm, int(z["erst"][nm])])
		var zu: Array = z["Zucken"]
		var za: Array = z["Zahl"]
		var kl: Array = z["Klang"]
		zeilen.append("| %s | %d | %s | %s | %s | %s | %s | %.2f bis %.2f | %d | %d | %d |" % [k, int(z["n"]), ", ".join(wer) if not wer.is_empty() else "–",
				"%+d bis %+d" % [dt.min(), dt.max()] if not dt.is_empty() else "–", "%+d bis %+d" % [zu.min(), zu.max()] if not zu.is_empty() else "–",
				"%+d bis %+d" % [za.min(), za.max()] if not za.is_empty() else "–",
				"%+d bis %+d" % [kl.min(), kl.max()] if not kl.is_empty() else "–", float(ab.min()), float(ab.max()), int(z["ohne"]), int(z.get("fern", 0)), int(z["fehler"])])
	for zl in zeilen:
		print("BLUT34 TAB " + zl)
	var ziel := OS.get_environment("BLUT34_TABELLE")
	if ziel != "":
		var f := FileAccess.open(ziel, FileAccess.WRITE)
		if f != null:
			f.store_string("\n".join(zeilen) + "\n")
			f.close()
