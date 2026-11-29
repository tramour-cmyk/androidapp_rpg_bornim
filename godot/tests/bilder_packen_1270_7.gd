extends SceneTree
# 1270.7 Bauschritt (godot.yml „Bilder packen“, nach dem Verschlüsseln): packt jedes 3D-Bild nach ASTC 4×4 neben die Quelle
# (Bildlager.packe): alle glTF-Binärdateien unter daten und kampf/daten und die Farbbilder des Bodens und der Halme. Masken bleiben
# roh (Daten: Wege, Wassertiefe). Zeile „PACKEN“: Dateien, Bilder, Grafikspeicher roh (4 Byte je Bildpunkt, Mipmaps) gegen gepackt.
# Aufruf: im Ordner godot mit -s res://tests/bilder_packen_1270_7.gd

const FARBE := ["gras", "erde", "pflaster", "halme", "korn", "weiss"]

func _initialize() -> void: _lauf.call_deferred()

func dateien(ordner: String, aus: Array) -> void:
	for f in DirAccess.get_files_at(ordner):
		var p := ordner.path_join(f)
		if f.ends_with(".bin") or (f.ends_with(".bild") and f.get_basename() in FARBE): aus.append(p)
	for d in DirAccess.get_directories_at(ordner): dateien(ordner.path_join(d), aus)

func _lauf() -> void:
	var t0 := Time.get_ticks_msec()
	var liste: Array = []
	for o in ["res://daten", "res://kampf/daten"]:
		if DirAccess.dir_exists_absolute(o): dateien(o, liste)
	var n_dat := 0
	var n_bild := 0
	var roh_mb := 0.0
	var neu_mb := 0.0
	for p in liste:
		var n := Bildlager.packe(p)
		if n == 0: continue
		n_dat += 1
		n_bild += n
		var g := Bildlager.lies(p, FileAccess.get_file_as_bytes(p).size())
		for e in g:
			if e == null: continue
			roh_mb += int(e[0]) * int(e[1]) * 4 * 4.0 / 3.0 / 1e6
			neu_mb += (e[2] as Image).get_data_size() / 1e6
	print("PACKEN %d Dateien, %d Bilder, Grafikspeicher roh %.1f MB, gepackt %.1f MB, %.0f s" % [n_dat, n_bild, roh_mb, neu_mb,
		(Time.get_ticks_msec() - t0) / 1000.0])
	quit(0)
