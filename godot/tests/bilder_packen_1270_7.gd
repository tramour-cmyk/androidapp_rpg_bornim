extends SceneTree
# 1270.7 Bauschritt (godot.yml „Bilder packen“, nach dem Verschlüsseln): packt jedes 3D-Bild nach ASTC 4×4 neben die Quelle
# (Bildlager.packe): alle glTF-Binärdateien unter daten und kampf/daten und die Farbbilder des Bodens und der Halme. Masken bleiben
# roh (Daten: Wege, Wassertiefe). Zeile „PACKEN“: Dateien, Bilder, Grafikspeicher roh (4 Byte je Bildpunkt, Mipmaps) gegen gepackt.
# B302-Ü7 (Prüfer Ulf 30.11., 09:11: der Schritt konnte nicht rot werden): je Datei liest der Test das Gepackte zurück wie ein
# Ladeweg (Bildlager.lies); FEHLER, wenn es nicht zur Quelle passt, keines ihrer Bilder gepackt ist, ein gepacktes nicht ASTC 4×4 ist oder
# keine Mipmaps hat, oder wenn gar nichts gepackt wurde. Ende 1 bei Fehlern; „Skripte pruefen“ prüft „PACKEN … 0 Fehler“ (Gegenprobe:
# BILDLAGER=0 liest nichts zurück, also rot).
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
	var fehler := 0
	for p in liste:
		var n := Bildlager.packe(p)
		if n == 0: continue
		n_dat += 1
		n_bild += n
		var g := Bildlager.lies(p, FileAccess.get_file_as_bytes(p).size())
		if g.size() != n:
			fehler += 1
			print("FEHLER %s: %d Bilder gepackt, %d zurückgelesen" % [p, n, g.size()])
			continue
		if g.all(func(x): return x == null):
			fehler += 1
			print("FEHLER %s: kein Bild gepackt" % p)
			continue
		for i in g.size():
			var e = g[i]
			if e == null: continue   # glTF-Bild ohne Inhalt bleibt roh wie bisher
			var img := e[2] as Image
			if img == null or img.get_format() != Image.FORMAT_ASTC_4x4 or not img.has_mipmaps():
				fehler += 1
				print("FEHLER %s Bild %d: nicht ASTC 4×4 mit Mipmaps" % [p, i])
				continue
			roh_mb += int(e[0]) * int(e[1]) * 4 * 4.0 / 3.0 / 1e6
			neu_mb += img.get_data_size() / 1e6
	if n_dat == 0:
		fehler += 1
		print("FEHLER keine Datei gepackt (%d Kandidaten)" % liste.size())
	print("PACKEN %d Dateien, %d Bilder, Grafikspeicher roh %.1f MB, gepackt %.1f MB, %.0f s, %d Fehler" % [n_dat, n_bild, roh_mb,
		neu_mb, (Time.get_ticks_msec() - t0) / 1000.0, fehler])
	quit(1 if fehler else 0)
