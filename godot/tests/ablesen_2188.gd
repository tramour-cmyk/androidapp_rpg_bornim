## 2188.5 (a): Liste jeder Stelle in godot/kampf/, die heute einen Endpunkt einer Figur rechnet, je mit Zeile (Stand cd5d8557a1)
## und Ersatz (Auftrag 5b: die Figur geht zu ihrem Punkt in mars.arena_punkte, Welt über _ground, die Umkehrung von _arena 937).
##
## kampfort.gd
##   947  arena_punkte_setzen: schreibt die Bildpunkte (_arena der Weltlage) in mars.arena_punkte.
##        Ersatz: raus; arena_punkte schreibt nur die Ebene (ebene.gd _zurueck 527).
##   1265 Aufruf vor dem Zug der Regeln.               Ersatz: raus (Regeln lesen nur ihre eigenen Punkte).
##   1381 Aufruf in jedem Bild ohne Zug.                Ersatz: raus.
##   1896 Aufruf nach dem Zug, vor ui.refresh.          Ersatz: raus; danach geht jede Figur zu _welt(arena_punkte[id]).
##   1624 Endpunkt nach einer Meldung: Rudelplatz (_rudel_plaetze) oder _platz_am_gegner (Platz der Reihe).
##        Ersatz: Ziel = _welt(Arena.punkt(mars, f)); Tote und Fliehende wie heute.
##   1617 Arena.platz_machen (1526, einer rückt nach hinten).  Ersatz: Punkt der Ebene wie 1624.
##   1656 _rudel_plaetze mit Arena.rudel_platz 1687.    Ersatz: raus (Endpunkt aus der Ebene).
##   Start: Figuren stehen auf dem Stellplatz der Reihe.  Ersatz: Start auf _welt(Arena.punkt) (Ebene, start_punkt).
##
## figur.gd (Hilfen auf dem Weg; Entfernen der Hilfen selbst ist 2188.4)
##   1824 Arena.seitlich: Seitschritt, wenn der Weg heim versperrt ist.  Ersatz: Endpunkt bleibt der Ebene-Punkt (home);
##        der Seitschritt ist nur Zwischenhalt, danach weiter zu home (2188.4 entfernt ihn).
##   2094 Arena.beiseite: Verbündeter tritt beiseite.  Ersatz wie 1824 (Zwischenhalt, Rückkehr nach home).
##   2465, 2824, 3059, 3699 Arena.absetzen nach Biss oder Hieb: Endpunkt aus dem Bild.
##        Ersatz: mars.gd ruft nach dem Nahangriff eines Gegners ebene.absetzen (nie Untote, nie Krogg: Arena.setzt_ab);
##        figur.gd geht danach zum neuen Ebene-Punkt (home) statt zu ab2/q2/z2.
##
## Achsen: Ebene (x zum Gegner, arena.gd 49) = kampfort (a, b) aus _stand 976: werte.json start_je_platz trägt genau die
## Stellplätze (FOES:vorn:0 [1.95, -1.65] = FRONT_M 1.4 + FOE_LEFT_BACK_M 0.55, -(FOE_HALF_M 1.2 + FOE_LEFT_OUT_M 0.45);
## PARTY:vorn -2.4 = -(FRONT_M + NEAR_M 1.0)); also Welt = _ground(p.x, p.y), Ebene = _arena(Welt), ohne Umrechnung.
##
## Prüfung (Auftrag 5c) noch nicht gebaut: Deckel 4,90 $ (Sokrates 03.12., 02:13) reicht nicht.
extends SceneTree


func _init() -> void:
	print("ABLESEN2188 nicht gebaut: nur die Liste (2188.5 a)")
	quit(2)
