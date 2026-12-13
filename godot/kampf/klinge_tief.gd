# 438a Teil 2 (Film 19, Tafeln 01, 03, 08: die Klinge steht in jeder Haltung steil, die Spitze auf 1,84 bis 2,09 m, im Bild genau an
# Schnauze und Auge Grimmzahns): eigene Schicht über der Kampfhaltung. Steht der Held einem Gegner gegenüber, der ihn überragt
# (regeln/klinge.json ab_hoehe), senkt er die Klinge in der Ruhe nach vorn unten; in jeder anderen Bewegung (Abwehr, Hieb, Treffer,
# Sturz) blendet die Schicht aus, dort gilt die Bewegung, wie die Ebene sie rechnet. Alle Zahlen stehen in regeln/klinge.json.
extends SkeletonModifier3D

var regel := {}          # regeln/klinge.json
var ziel := 0.0          # 0 = aus, 1 = gesenkt (figur.gd setzt es je Bild)
var gewicht := 0.0
var im_sturz := false     # figur.gd: der Held fällt gerade; dann hebt die Klinge langsam (Film 23, Bilder 849 und 1582: sie schlug sonst im ersten Bild des Sturzes hoch durch Grimmzahns Schnauze)
var sturz_lage := ""     # figur.gd: Lage des Sturzes (rueck, rechts …); heben_sturz_je_lage nennt je Lage eine eigene Dauer (Sturz nach hinten: mit 0,4 s ging das Schwert in 4 Bildern durch Umhang und Schild)


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or regel.is_empty():
		return
	var dauer := float(regel.get("senken_s" if ziel > gewicht else ("heben_sturz_s" if im_sturz else "heben_s"), 0.2))
	if im_sturz and ziel <= gewicht and (regel.get("heben_sturz_je_lage", {}) as Dictionary).has(sturz_lage):
		dauer = float(regel["heben_sturz_je_lage"][sturz_lage])
	gewicht = move_toward(gewicht, ziel, maxf(delta, 0.0) / maxf(dauer, 0.001))
	if gewicht < 0.001:
		return
	senke(sk, smoothstep(0.0, 1.0, gewicht))


## senkt die Klinge im Skelett [sk] zum Anteil [g] (0 bis 1); auch die Messung der Ebene ruft das (tests/mass_2188.gd, form „tief“)
func senke(sk: Skeleton3D, g: float) -> void:
	# Achsen im Raum des Skeletts wie atem.gd: oben aus der Welt, links aus den Oberarmen, vorn daraus
	var oben: Vector3 = (sk.global_basis.inverse() * Vector3.UP).normalized()
	var ol := sk.find_bone("upperarm_l")
	var orr := sk.find_bone("upperarm_r")
	if ol < 0 or orr < 0:
		return
	var links: Vector3 = sk.get_bone_global_pose(ol).origin - sk.get_bone_global_pose(orr).origin
	links = (links - oben * links.dot(oben)).normalized()
	var vorn := links.cross(oben).normalized()
	var achsen := {"vor": links, "seit": vorn, "dreh": oben}
	for k: Array in regel.get("knochen", []):     # [Knochen, Achse, Grad]: vom Rumpf zur Hand, jeder dreht um sein Gelenk
		var b := sk.find_bone(String(k[0]))
		if b < 0 or not achsen.has(String(k[1])):
			continue
		var p := sk.get_bone_global_pose(b)
		p.basis = Basis(achsen[String(k[1])], deg_to_rad(float(k[2])) * g) * p.basis
		sk.set_bone_global_pose(b, p)
