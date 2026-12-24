extends SceneTree
# W3 „Wetter im normalen Spiel“ (Release-Plan Kapitel 1, Block A; Chef 24.12. über Bello: „ihr haltet euch an den Releaseplan“):
# ohne Bild. Teil 1 die Regel allein (skripte/wetter.gd uhr, weiter, im_spiel; Zahlen aus daten/wetter.json „von_selbst“):
#  - abgestellt regnet es nie; angestellt fängt es nur zur vollen Stunde und nur bei trockenem Wetter an, so oft wie in den Daten
#    (eins_zu, Grenze SIGMA Standardabweichungen), dauert so lang wie in den Daten (dauer_min) und hört dann auf;
#  - jede Art aus den Daten kommt vor, keine andere, die schwerere seltener als die leichtere, wenn ihr Gewicht kleiner ist;
#  - über einen Sprung der Uhr (Rast, Schlaf) vergeht der Regen; der Testschalter geht reihum und bleibt von Hand stehen.
# Teil 2 im ganzen Spiel (spiel.tscn): im Test ohne Fenster bleibt es abgestellt (kein Test bekommt ungefragt Regen); angestellt
# führt die Spieluhr des Spiels (spiel.gd _process) zum Regen, die Stärke steigt weich, nach der Dauer ist es wieder klar.
# Maßgeblich ist die Zeile WETTERW3 … Fehler.

const STUNDEN := 20000        # Spielstunden für die Häufigkeit
const SIGMA := 4.0            # erlaubte Abweichung der Häufigkeit in Standardabweichungen
const SAAT := 3               # fester Zufall, damit der Test immer gleich läuft
const SPIEL_STUNDEN := 400    # so viele Stunden höchstens wartet Teil 2 auf den ersten Regen
const TAG := 24 * 60
const ZEILEN := 20            # so viele Fehlerzeilen höchstens (gezählt werden alle)

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	if fehler < ZEILEN: print("FEHLER " + was)
	fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func _warte(n: int) -> void:
	for i in n: await process_frame

func neu(an: bool) -> void:
	Wetter.von_selbst = an
	Wetter.art = Wetter.Art.AUS
	Wetter.rest_min = 0
	Wetter._minute = -1

func regel() -> void:
	var d: Dictionary = Wetter.daten().get("von_selbst", {})
	pruefe(not d.is_empty(), "daten/wetter.json ohne „von_selbst“")
	if d.is_empty(): return
	var r := RandomNumberGenerator.new()
	r.seed = SAAT
	# abgestellt: nie Regen
	neu(false)
	for m in STUNDEN * 60: Wetter.uhr(m % TAG, r)
	pruefe(Wetter.art == Wetter.Art.AUS and Wetter.rest_min == 0, "abgestellt regnet es: %s" % Wetter.Art.keys()[Wetter.art])
	# angestellt: Häufigkeit, Dauer, Arten
	neu(true)
	var dm: Array = d["dauer_min"]
	var arten: Dictionary = d["arten"]
	var zahl := {}
	var trocken := 0          # volle Stunden bei trockenem Wetter (da wird gewürfelt)
	var beginne := 0
	var lief := 0             # Minuten des laufenden Regens
	var vor_rest := 0
	var vor_art := Wetter.Art.AUS
	for m in STUNDEN * 60:
		var frei := vor_rest <= 1   # nach dieser Minute wäre es trocken: zur vollen Stunde wird gewürfelt (auch gleich nach einem Regen)
		Wetter.uhr(m % TAG, r)
		if m == 0: continue
		if m % 60 == 0 and frei: trocken += 1
		if Wetter.rest_min > vor_rest:   # ein neuer Regen
			if vor_rest > 0: pruefe(lief + 1 >= int(dm[0]), "Regen nach %d Minuten schon vorbei (mindestens %d)" % [lief + 1, int(dm[0])])
			beginne += 1
			lief = 0
			var name: String = Wetter.Art.keys()[Wetter.art]
			zahl[name] = int(zahl.get(name, 0)) + 1
			pruefe(m % 60 == 0 and frei, "Regen beginnt nicht zur vollen Stunde bei trockenem Wetter: Minute %d" % m)
			pruefe(Wetter.rest_min >= int(dm[0]) and Wetter.rest_min <= int(dm[1]), "Dauer %d nicht in %s" % [Wetter.rest_min, dm])
			pruefe(arten.has(name) and Wetter.art != Wetter.Art.AUS, "Art %s steht nicht in den Daten" % name)
			vor_art = Wetter.art
		elif Wetter.rest_min > 0:
			lief += 1
			pruefe(Wetter.rest_min == vor_rest - 1, "Rest läuft nicht je Minute ab: %d nach %d" % [Wetter.rest_min, vor_rest])
			pruefe(Wetter.art == vor_art, "Art wechselt mitten im Regen: Minute %d" % m)
			pruefe(lief <= int(dm[1]), "Regen dauert länger als %d Minuten" % int(dm[1]))
		elif vor_rest > 0:
			pruefe(lief + 1 >= int(dm[0]), "Regen nach %d Minuten schon vorbei (mindestens %d)" % [lief + 1, int(dm[0])])
		pruefe((Wetter.art == Wetter.Art.AUS) == (Wetter.rest_min == 0), "Art und Rest passen nicht: %s, %d" % [Wetter.Art.keys()[Wetter.art], Wetter.rest_min])
		vor_rest = Wetter.rest_min
	var p := 1.0 / float(d["eins_zu"])
	var soll := trocken * p
	var breite := SIGMA * sqrt(trocken * p * (1.0 - p))
	pruefe(absf(beginne - soll) <= breite, "Häufigkeit: %d Regen in %d trockenen Stunden, erwartet %.0f ± %.0f" % [beginne, trocken, soll, breite])
	var summe := 0.0
	for a in arten: summe += float(arten[a])
	for a in arten:
		var n := int(zahl.get(a, 0))
		var pa := float(arten[a]) / summe
		var br := SIGMA * sqrt(beginne * pa * (1.0 - pa))
		pruefe(absf(n - beginne * pa) <= br, "Art %s: %d von %d, erwartet %.0f ± %.0f" % [a, n, beginne, beginne * pa, br])
	print("WETTERW3 Regel: %d Regen in %d trockenen Stunden (erwartet %.0f ± %.0f), Arten %s" % [beginne, trocken, soll, breite, zahl])
	# Sprung der Uhr (Rast, Schlaf): der Regen vergeht mit der Zeit
	neu(true)
	Wetter.uhr(10 * 60, r)
	Wetter.art = Wetter.Art.REGEN
	Wetter.rest_min = int(dm[0])
	Wetter.uhr(10 * 60 + int(dm[0]) - 1, r)
	pruefe(Wetter.art == Wetter.Art.REGEN and Wetter.rest_min == 1, "nach kurzem Sprung: %s, Rest %d" % [Wetter.Art.keys()[Wetter.art], Wetter.rest_min])
	Wetter.uhr(posmod(10 * 60 + int(dm[0]) - 1 + int(dm[1]), TAG), r)
	pruefe(Wetter.art == Wetter.Art.AUS and Wetter.rest_min == 0, "nach langem Sprung regnet es noch: %s" % Wetter.Art.keys()[Wetter.art])
	# Testschalter reihum: von selbst, klar, Schauer, Regen, Gewitter, von selbst; von Hand gestellt bleibt es
	neu(true)
	var folge := []
	for i in Wetter.Art.size() + 1:
		Wetter.weiter()
		folge.append("selbst" if Wetter.von_selbst else Wetter.Art.keys()[Wetter.art])
	var erwartet: Array = Wetter.Art.keys() + ["selbst"]
	pruefe(folge == erwartet, "Schalter reihum %s statt %s" % [folge, erwartet])
	neu(false)
	Wetter.art = Wetter.Art.SCHAUER
	for m in STUNDEN: Wetter.uhr(m % TAG, r)
	pruefe(Wetter.art == Wetter.Art.SCHAUER, "von Hand gestellt bleibt nicht: %s" % Wetter.Art.keys()[Wetter.art])
	# wann es von selbst läuft
	pruefe(Wetter.im_spiel(PackedStringArray(), "Android"), "im normalen Spiel am Handy nicht von selbst")
	pruefe(not Wetter.im_spiel(PackedStringArray(), "headless"), "im Test ohne Fenster von selbst")
	pruefe(not Wetter.im_spiel(PackedStringArray(["--bilder=x"]), "Windows"), "im Bildlauf von selbst")

func spiel_lauf() -> void:
	neu(false)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await _warte(10)
	pruefe(not Wetter.von_selbst, "spiel.gd stellt das Wetter im Test ohne Fenster von selbst an")
	pruefe(Wetter._minute >= 0, "spiel.gd ruft Wetter.uhr nicht (Spieluhr %d)" % Wetter._minute)
	var d: Dictionary = Wetter.daten().get("von_selbst", {})
	if d.is_empty() or Wetter._minute < 0: return
	neu(true)
	spiel.wetter.rng.seed = SAAT
	var z = spiel.zustand
	var h := 0
	while h < SPIEL_STUNDEN and Wetter.art == Wetter.Art.AUS:
		h += 1
		z.minuten = 59
		z.uhr_rest = 0.0
		await process_frame          # das Wetter sieht die Minute vor der vollen Stunde
		z.minuten = 59
		z.uhr_rest = 1.0             # die nächste Minute ist die volle Stunde
		await process_frame
	pruefe(Wetter.art != Wetter.Art.AUS, "im Spiel fängt es in %d Stunden nie an zu regnen" % SPIEL_STUNDEN)
	if Wetter.art == Wetter.Art.AUS: return
	var dm: Array = d["dauer_min"]
	var art: String = Wetter.Art.keys()[Wetter.art]
	pruefe(Wetter.rest_min >= int(dm[0]) and Wetter.rest_min <= int(dm[1]), "im Spiel Dauer %d nicht in %s" % [Wetter.rest_min, dm])
	var ziel := float(Wetter.daten()["stufen"][art])
	var vor := Wetter.stand
	await _warte(20)
	pruefe(Wetter.stand > vor and Wetter.stand < ziel, "Regen setzt nicht weich ein: Stärke %.3f nach %.3f, Ziel %.2f" % [Wetter.stand, vor, ziel])
	print("WETTERW3 Spiel: %s nach %d Stunden, Dauer %d Minuten, Stärke %.3f" % [art, h, Wetter.rest_min, Wetter.stand])
	z.minuten = posmod(z.minuten + int(dm[1]), TAG)   # die Zeit vergeht (wie Rast)
	await _warte(2)
	pruefe(Wetter.art == Wetter.Art.AUS, "nach der Dauer regnet es im Spiel weiter: %s" % Wetter.Art.keys()[Wetter.art])
	var hoch := Wetter.stand
	await _warte(20)
	pruefe(Wetter.stand < hoch, "Regen klingt nicht aus: Stärke %.3f nach %.3f" % [Wetter.stand, hoch])

func _lauf() -> void:
	regel()
	await spiel_lauf()
	neu(false)
	print("WETTERW3 %d Fehler" % fehler)
	quit(1 if fehler else 0)
