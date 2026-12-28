class_name Bogenweg
extends RefCounted
# Weg eines Tiers im Bogen statt in Knicken (Chef 27.12. zu Testbuild 334.3 „sehr eckig“ für die Katze, 28.12. für den Hund):
# je Kachel eine quadratische Bezierkurve [Anfang, Zug, Ende] von Kante zu Kante über die Kachelmitte. Sie bleibt in der eigenen
# Kachel und berührt darum nie eine gesperrte. Für Gasthausleben (Katze) und Leute (Dorfhund).

## vom Stand aus bis zur Kante der nächsten Kachel; endet in Richtung ihrer Mitte
static func los(von: Vector3, mitte: Vector3, naechste: Vector3) -> Array[Vector3]:
	var kante: Vector3 = (mitte + naechste) / 2.0
	var halb: float = minf(1.0, von.distance_to(kante) / mitte.distance_to(kante)) / 2.0
	return [von, kante.lerp(mitte, halb), kante]


## von der Einstiegskante durch die Kachel zur Kante der nächsten
static func weiter(ein: Vector3, mitte: Vector3, naechste: Vector3) -> Array[Vector3]:
	return [ein, mitte, (mitte + naechste) / 2.0]


## letztes Stück bis [punkt] in der Kachel: über die Mitte, wenn sie auf dem Weg liegt, sonst gerade
static func ende(ein: Vector3, mitte: Vector3, punkt: Vector3) -> Array[Vector3]:
	var hin: Vector3 = mitte - ein
	var fort: Vector3 = punkt - mitte
	var ueber: bool = not hin.is_zero_approx() and not fort.is_zero_approx() and hin.dot(fort) >= 0.0
	return [ein, mitte if ueber else (ein + punkt) / 2.0, punkt]


## Ableitung der Kurve bei t: Laufrichtung und wie viel Weg auf t kommt
static func richtung(b: Array[Vector3], t: float) -> Vector3:
	return (b[1] - b[0]).lerp(b[2] - b[1], t) * 2.0


static func punkt(b: Array[Vector3], t: float) -> Vector3:
	return b[0].lerp(b[1], t).lerp(b[1].lerp(b[2], t), t)
