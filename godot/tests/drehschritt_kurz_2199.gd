# 2199-Ü14 (Sokrates 03.12., 09:24: „in logik.txt eine kurze Fassung (ein Kampf je Gruppe, Partei, Wolf, Ratte, höchstens ~20 s)“):
# drehschritt_2199 nur mit den Probekämpfen Wolfsrudel und Ratten, je 20 s, ohne Dorf; die volle Fassung läuft in godot.yml.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/drehschritt_kurz_2199.gd -> „DREHSCHRITT2199: n Fehler …“
extends "res://tests/drehschritt_2199.gd"

const KURZ := {"TEIL": "kampf", "GEGNER": "WOLVES,RATS", "SPIEL_S": "20"}


func _env(n: String, d: String) -> String:
	if OS.get_environment(n) != "":
		return OS.get_environment(n)
	return String(KURZ.get(n, d))
