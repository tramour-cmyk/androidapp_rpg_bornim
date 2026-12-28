class_name Tiersinn
extends RefCounted
# Dorfhund und Gasthaus-Katze bemerken den Helden (Chef 28.12., 14:10: „winselt die Katze und winselt der Hund, wenn man dagegen
# läuft … dass die dann weglaufen. Oder wenn man sich ruhig hält, dass die sich rankuschelt“). Hier steht nur, was beide gleich
# tun: merken, ob der Held gegen das Tier läuft oder ruhig steht, und den Fluchtweg oder den Platz neben ihm wählen. Laufen und
# Bewegungen bleiben in leute.gd (Hund) und gasthausleben.gd (Katze). Alle Zahlen aus den Daten des Tiers, Block „sinne“
# (tools/figuren/figuren.json dorftiere.hund.verhalten, figuren/katze-info.json).
const ZAHLEN: Array[String] = [
	"rempel_m", "rempel_breite_m", "eng_m", "geht_ab_m_je_s", "laut_pause_s", "flucht_kacheln", "flucht_winkel_grad", "flucht_m_je_s",
	"flucht_dreh_rad_je_s", "ruhig_s", "zutrauen_kacheln", "zutrauen_weg_kacheln", "nah_m"
]
const BEREICHE: Array[String] = ["schreck_steh_s", "zutrauen_pause_s", "besuch_sitz_s"]
const NACHBARN: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var d: Dictionary
var zufall: RandomNumberGenerator
var held_war := Vector3.INF
var gang := Vector3.ZERO      # wohin der Held gerade läuft (m/s); ZERO: er steht
var ruhig := 0.0              # s, die er schon ruhig steht
var laut_warte := 0.0         # s, bis das Tier wieder klagt
var pause := 0.0              # s, bis es wieder von selbst herankommt


static func fehlt(daten: Variant) -> Array[String]:
	var f: Array[String] = []
	if not daten is Dictionary:
		f.append("sinne")
		return f
	var s: Dictionary = daten
	for k: String in ZAHLEN:
		if not (s.get(k) is float or s.get(k) is int) or float(s[k]) <= 0.0: f.append("sinne." + k)
	for k: String in BEREICHE:
		var b: Variant = s.get(k)
		if not (b is Array and (b as Array).size() == 2 and float(b[0]) > 0.0 and float(b[1]) >= float(b[0])): f.append("sinne." + k)
	return f


func _init(daten: Dictionary, z: RandomNumberGenerator) -> void:
	d = daten
	zufall = z


func zahl(k: String) -> float:
	return float(d[k])


func bereich(k: String) -> float:
	return zufall.randf_range(float(d[k][0]), float(d[k][1]))


## je Bild: Tempo und Ruhe des Helden aus seinem Ort; drückt er gegen etwas (Joystick), zählt die Richtung des Joysticks
func merke(held: Node3D, dt: float) -> void:
	var p := Vector3(held.position.x, 0.0, held.position.z)
	var weg: Vector3 = p - held_war if held_war != Vector3.INF else Vector3.ZERO
	held_war = p
	gang = weg / dt if weg.length() < Karte.TS else Vector3.ZERO   # weiter als eine Kachel im Bild: versetzt, nicht gelaufen
	if gang.length() < zahl("geht_ab_m_je_s"):
		gang = Vector3.ZERO
		if held is Held and (held as Held).richtung.length() > 0.15: gang = (held as Held).richtung   # Schwelle wie Held._process
	ruhig = ruhig + dt if gang == Vector3.ZERO else 0.0
	laut_warte = maxf(0.0, laut_warte - dt)
	pause = maxf(0.0, pause - dt)


## läuft der Held gerade gegen das Tier bei [wo]? (nah, vor ihm und in seiner Bahn; vorbei oder fort zählt nicht) Näher als eng_m
## steht er in ihm (es war in der Ecke eingeklemmt): dann auch im Stand
func rempelt(wo: Vector3) -> bool:
	var zu := Vector3(wo.x - held_war.x, 0.0, wo.z - held_war.z)
	if zu.length() < zahl("eng_m"): return true
	if gang == Vector3.ZERO: return false
	if zu.length() > zahl("rempel_m"): return false
	var r: Vector3 = gang.normalized()
	return r.dot(zu) > 0.0 and r.cross(zu).length() <= zahl("rempel_breite_m")


## das Tier klagt höchstens alle laut_pause_s; true: jetzt
func klagt() -> bool:
	if laut_warte > 0.0: return false
	laut_warte = zahl("laut_pause_s")
	return true


## bis zum nächsten Besuch beim Helden vergeht eine Weile (nach Schreck, Besuch oder vergeblichem Versuch)
func hat_genug() -> void:
	pause = bereich("zutrauen_pause_s")


func will_hin(wo: Vector3) -> bool:
	return ruhig >= zahl("ruhig_s") and pause <= 0.0 and Vector2(wo.x - held_war.x, wo.z - held_war.z).length() <= zahl("zutrauen_kacheln") * Karte.TS


## Fluchtweg ab [von] (ohne diese Kachel), höchstens flucht_kacheln weit: fort vom Helden und aus seiner Bahn, damit es ihm nicht
## vor den Füßen bleibt. Der erste Schritt führt nie auf ihn zu (flucht_winkel_grad, wie Leute.flucht_kachel). Leer: kein Ausweg
func flucht_weg(karte: Karte, von: Vector2i, wo: Vector3, frei: Callable) -> Array[Vector2i]:
	var zu := Vector3(wo.x - held_war.x, 0.0, wo.z - held_war.z)
	var fort: Vector3 = zu.normalized() if zu.length() >= zahl("eng_m") else Vector3.ZERO   # steht er in ihm, ist jeder Weg recht
	var bahn: Vector3 = gang.normalized()
	var vor := {von: von}
	var tief := {von: 0}
	var offen: Array[Vector2i] = [von]
	var best := von
	var best_w := -INF
	while not offen.is_empty():
		var t: Vector2i = offen.pop_front()
		if tief[t] > 0:
			var ab: Vector3 = karte.kachel_pos(t) - held_war
			var w: float = ab.length() + ab.cross(bahn).length()
			if w > best_w + 0.001:
				best_w = w
				best = t
		if tief[t] >= int(zahl("flucht_kacheln")): continue
		for dx: int in [-1, 0, 1]:
			for dy: int in [-1, 0, 1]:
				var n: Vector2i = t + Vector2i(dx, dy)
				if vor.has(n) or not frei.call(n): continue
				if dx != 0 and dy != 0 and not (frei.call(t + Vector2i(dx, 0)) and frei.call(t + Vector2i(0, dy))): continue
				if t == von and Vector3(dx, 0, dy).normalized().dot(fort) < cos(deg_to_rad(zahl("flucht_winkel_grad"))): continue
				vor[n] = t
				tief[n] = int(tief[t]) + 1
				offen.append(n)
	var weg: Array[Vector2i] = []
	while best != von:
		weg.push_front(best)
		best = vor[best]
	return weg


## freie Kachel neben dem Helden mit dem kürzesten Weg; weg_nach(Kachel) gibt den Weg ohne die eigene Kachel. (-1, -1): keine
func platz_beim_helden(karte: Karte, von: Vector2i, frei: Callable, weg_nach: Callable) -> Vector2i:
	var h: Vector2i = karte.pos_kachel(held_war)
	var best := Vector2i(-1, -1)
	var best_n: int = int(zahl("zutrauen_weg_kacheln")) + 1
	if not karte.begehbar(h): return best
	for s: Vector2i in NACHBARN:
		var n: Vector2i = h + s
		if n == von: return n
		if not frei.call(n): continue
		var w: Array = weg_nach.call(n)
		if w.is_empty() or w.has(h) or w.size() >= best_n: continue
		best_n = w.size()
		best = n
	return best


## der Punkt dicht beim Helden, nah_m von ihm in Richtung der Kachel [mitte]
func nah_punkt(mitte: Vector3) -> Vector3:
	return held_war + (mitte - held_war).normalized() * zahl("nah_m")


func blick_zum_helden(wo: Vector3) -> float:
	return atan2(held_war.x - wo.x, held_war.z - wo.z)
