extends SceneTree
# Ypsilon (Chef 10.12., 06:12: Zwerg geht „staksig“): je Volk Mann und Frau die Schritte je Sekunde im Gehen und Rennen bei Spieltempo,
# Schrittlänge, Beinlänge und das Tempo der Seit- und Rückschritte. Ohne Bild. Aufruf im Ordner godot, mit Kaufmodellen:
#   [ZWERG=weit|gemach|beides] godot --headless -s res://tests/gang_mess_volk.gd
func _init() -> void:
	if OS.get_environment("ZWERG") != "": HeldFigur.zwerg_gang = OS.get_environment("ZWERG")   # Fassung aus werte.json gang_volk
	var info := HeldFigur.lade_info()
	if info.is_empty(): print("GANGVOLK ohne Daten"); quit(1); return
	for volk in ["HUMAN", "ELF", "HALF_ORC", "HALFLING", "DWARF"]:
		for g in ["m", "w"]:
			var m := HeldFigur.baue({"herkunft": "Jägerkind", "volk": volk, "aussehen": HeldFigur.vorgabe("Jägerkind", g, volk), "ausruestung": {}}, [])
			if m == null: print("GANGVOLK ", volk, " ", g, " fehlt"); continue
			root.add_child(m)
			var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
			var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
			var z := ["%s %s Bein %.2f m" % [volk, g, HeldFigur._beinlaenge(sk)]]
			for n in ["Gehen", "Rennen"]:
				var an := ap.get_animation(n)
				var v := float(m.get_meta("gehen_m_je_s" if n == "Gehen" else "rennen_m_je_s"))
				z.append("%s %.2f s Umlauf, %.1f Schritte/s, Schritt %.2f m, Quelle %.2f Figur %.2f m/s" % [n, an.length, 2.0 / an.length, v * an.length / 2.0,
					float(an.get_meta("v_quelle", 0.0)), float(an.get_meta("v_figur", 0.0))])
			for n in ["Seitschritt_L", "Seitschritt_R", "Rueckwaerts"]:
				if ap.has_animation(n): z.append("%s %.2f m/s %.2f s" % [n, float(ap.get_animation(n).get_meta("m_je_s", 0.0)), ap.get_animation(n).length])
			print("GANGVOLK ", " | ".join(z))
			m.queue_free()
	quit(0)
