# Fund 5 Berta (09.12., kerben-regeln.md): die Regeln rechnen im Faden (kampfort.gd _run), ebene.gd _sync baut dort die Figurenliste
# neu, während das Bild im Hauptfaden finde() liest (figur.gd _ebene_form). Ohne Bild nachgestellt: ein Faden ruft _sync in
# Schleife, der Hauptfaden sucht jede Figur. Stürzt die Liste unter dem Lesen weg, bricht Godot ab (FATAL, Exit 134).
# Aufruf im Ordner godot: --headless -s res://tests/ebene_faden_2188.gd   -> „EBENEFADEN2188 gut“
extends SceneTree

const Probe = preload("res://kampf/probe.gd")

var laeuft := true


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var p = Probe.new()
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var m = p.fight.mars
	var E = m._ebene()
	var ids: Array = m.all.map(func(x) -> String: return String(x.id))
	var t := Thread.new()
	t.start(func():
		for i in 20000:
			E._sync()
		laeuft = false)
	var gefunden := 0
	while laeuft:
		for id: String in ids:
			if E.finde(id) != null:
				gefunden += 1
	t.wait_to_finish()
	print("EBENEFADEN2188 gut (%d Funde neben 20000 _sync)" % gefunden)
	quit(0)
