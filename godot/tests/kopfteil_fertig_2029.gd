extends SceneTree
# 2029 Beleg „2029-fertig“ (Auftrag 29.11., 18:09): die echte Erschaffung (ErschaffungBrs), Renderer wie am Handy (mobile), 540x1170,
# je Kopfteil mit Wort aus [2040.frisur] gewaehlt: Elf Mann Frisur Haar_MH01 („Wallend“), Zwerg Mann Bart Bart_Breit,Hair_Moustache
# („Langbart“) und Bart_Wikinger,Hair_Moustache („Struppbart“). Rolle so, dass der Knopf zu sehen ist; Held angehalten wie
# kopfteil_bild_2029.gd. Ausgabe <fall>_spiel.png, MARKE <datei> knopf <x> <y> <b> <h> (Knopf im Bildschirm, fuer den Pfeil) und
# WORT <fall> <Knopftext> <Kopf des Helden>. Der Helm kommt aus kopfteil_bild_2029.gd (ARTEN=nacken, Spalte A).
# Aufruf: AUS=<ordner> godot --path . --rendering-method mobile --resolution 540x1170 -s res://tests/kopfteil_fertig_2029.gd
const FAELLE := [
	["wallend", "Elf", "frisur", "Haar_MH01"],
	["langbart", "Zwerg", "bart", "Bart_Breit,Hair_Moustache"],
	["struppbart", "Zwerg", "bart", "Bart_Wikinger,Hair_Moustache"],
]
const DREH := 25.0
const ZEIT := 0.4
var aus := OS.get_environment("AUS")

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	if aus == "" or not HeldFigur.da():
		print("KOPFTEILFERTIG2029 ohne AUS oder ohne Kaufmodelle"); quit(0); return
	DirAccess.make_dir_recursive_absolute(aus)
	Sprache.lang = "de"
	var falsch := 0
	for f in FAELLE:
		var e := ErschaffungBrs.new()
		root.add_child(e)
		await process_frame
		e.volk_waehlen(String(f[1]))
		e.geschlecht_waehlen("m")
		e.aussehen[f[2]] = f[3]
		e.aussehen_eigen = true
		e.baue()
		for i in 3: await process_frame
		var wort := HeldFigur.wort(String(f[2]) + ":" + String(f[3]))
		var knopf: Control = null
		for l in e.inhalt.find_children("Text", "Label", true, false):
			if (l as Label).text == wort.to_upper().replace("ß", "SS"): knopf = (l as Control).get_parent() as Control
		if knopf == null:
			falsch += 1
			print("FALSCH %s: kein Knopf %s" % [f[0], wort]); e.queue_free(); continue
		e.rolle.ensure_control_visible(knopf)
		for i in 3: await process_frame
		var t := e.teller
		t.dreht = false
		t.teller.rotation.y = deg_to_rad(DREH)
		_pose(t.teller)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var p := aus.path_join("%s_spiel.png" % f[0])
		root.get_texture().get_image().save_png(p)
		var r := knopf.get_viewport().get_final_transform() * knopf.get_global_rect()   # Bildschirm (Inhalt ist skaliert)
		print("MARKE %s knopf %d %d %d %d" % [p.get_file(), r.position.x, r.position.y, r.size.x, r.size.y])
		print("WORT %s %s gewaehlt=%s Kopf %s" % [f[0], wort, knopf.get_meta("gewaehlt", false), _kopf(t.teller.get_child(0))])
		e.queue_free()
		await process_frame
	print("KOPFTEILFERTIG2029 fertig, %d falsch" % falsch)
	quit(1 if falsch > 0 else 0)

func _kopf(m: Node) -> String:
	var l := []
	for ba in m.find_children("Haar_*", "BoneAttachment3D", true, false): l.append(String(ba.name).substr(5))
	return ",".join(l)

func _pose(n: Node) -> void:
	for ap in n.find_children("*", "AnimationPlayer", true, false):
		var a := ap as AnimationPlayer
		if a.current_animation == "": continue
		a.seek(ZEIT, true)
		a.pause()
