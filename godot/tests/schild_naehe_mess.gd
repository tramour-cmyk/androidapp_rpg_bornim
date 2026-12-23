# Chef 21.12. („Schild zur Waffe führen“: die Axt hielt an der Schulterkante, der Schild stand vor der Brust): misst im Bild, wie nah die
# Waffe eines Gegners dem Schild des Helden kommt, je Hieb und je Abwehrbewegung. Nur Messung, kein Spielcode. Ein echter Kampf
# (GEGNER, SAAT), der Schild fängt fast jeden Hieb, die Ebene nimmt dabei immer die Abwehr WEHR (ebene.gd wehr_probe).
# Zeile SCHILDNAEHE <Modell[:Kit] des Angreifers> <Modell des Ziels> <Hieb> <Abwehr> <kleinster Abstand Waffe–Schild in m, 0 = am oder im Schild>
# Eintragen: tools/sim444/schild_naehe_eintragen.py. Aufruf je Gruppe, Saat und Abwehr:
# GEGNER=GRAK SAAT=1 WEHR=SS_ParryLeft godot --headless --path godot --fixed-fps 60 -s res://tests/schild_naehe_mess.gd (mit Kaufmodellen)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Arena = preload("res://regeln/arena.gd")
const Figur = preload("res://kampf/figur.gd")
const Mess = preload("res://tests/schwung_mess.gd")
const HIEBE := 60          # so viele Hiebe aller Figuren je Lauf
const BILDER := 60 * 150   # längstens so viele Bilder
const SCHILD_WERT := 95    # Fertigkeit Schild des Helden: der Schild fängt fast jeden Hieb
const OHNE := -200         # Ausweichen des Helden: nie
const KLINGEN := 0         # Klingen des Helden: so fängt der Schild, nicht die Waffe


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "FIGHTER"
	p.ohne_soeldner = true
	p.foe = OS.get_environment("GEGNER")
	root.add_child(p)
	await process_frame
	p._start(int(OS.get_environment("SAAT")))
	for i in 12:
		await process_frame
	var kf: Variant = p.fight
	var m: Variant = kf.mars
	for f: Variant in m.all:
		if f.side == "PARTY":
			f.auto = true
			f.b.fert["Schild"] = SCHILD_WERT
			f.b.fert["Ausweichen"] = OHNE
			f.b.fert["Klingen"] = KLINGEN
		f.max_hp = 999
		f.hp = 999
		if kf.shown is Dictionary and (kf.shown as Dictionary).has("hp"):
			kf.shown.hp[f.id] = 999
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	var lauf := {}     # Kennung → {hieb, schild: fing der Schild, nah}
	var zahl := 0
	for n in BILDER:
		if zahl >= HIEBE:
			break
		await process_frame
		if m.ebene != null:
			m.ebene.wehr_probe = OS.get_environment("WEHR")
		for id: String in kf.figures:
			var f: Variant = kf.figures[id]
			if not is_instance_valid(f) or f.anim == null or f.fighter.monster == null:
				continue
			var an := String(f.anim.assigned_animation)
			var z: Variant = f.angriff_ziel
			var schlaegt: bool = an != "" and an == f.schlag_name and f.lunging() and z != null and is_instance_valid(z)
			if lauf.has(id) and not schlaegt:
				var r: Dictionary = lauf[id]
				if r.schild and r.wehr != "":
					print("SCHILDNAEHE %s %s %s %s %.3f" % [Arena.kit_key(f.fighter), r.ziel, r.hieb, r.wehr, maxf(0.0, r.nah)])
				lauf.erase(id)
				zahl += 1
			if not schlaegt:
				continue
			# bei Gegnern die Waffe, mit der das Spiel anhält: Mess.waffen zählt die Nebenhand mit (die zweite Klinge des Goblins mit Helm galt als
			# Waffe, sein Stich stand mit 3 statt 31 cm in der Tabelle; Chef 21.12., 19:50 „Ja, neu messen“)
			var waffe: Array = f._waffe_kapseln() if f.fighter.monster != null else Mess.waffen(f)
			var schild: Array = z.schild_kapseln()
			if waffe.is_empty() or schild.is_empty():
				continue
			if not lauf.has(id):
				lauf[id] = {"hieb": an, "schild": false, "wehr": "", "nah": INF, "ziel": m.ebene._modell_key(z.fighter)}
			var q: Dictionary = lauf[id]
			if String(f._stopp.get("anlass", "")) == "schild":
				q.schild = true
			if String(z.anim.assigned_animation) == OS.get_environment("WEHR"):
				q.wehr = OS.get_environment("WEHR")
			q.nah = minf(q.nah, Figur._stopp_luecke(waffe, schild, schild.size()))
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		if m.outcome != "ONGOING":
			break
		kf.go_on()
	quit()
