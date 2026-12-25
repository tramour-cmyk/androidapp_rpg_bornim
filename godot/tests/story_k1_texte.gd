# Story Kapitel 1, Texte nach dem Ja des Chefs (25.12., Fragen 1 bis 3 von 11): headless, ohne Daten.
#  - Aldric nennt den Fetzen vom Steinkreis nur, wenn Jorins Auftrag „Feuer am Steinkreis“ abgegeben ist
#  - Gwenna spricht vom Ring an der Schnur nur, wenn der Ring abgegeben ist, und nur vor dem Kapitelende; sonst vom Boot ihres Mannes
#    (mit dem abgegebenen Ring ist der Held bei ihr bekannt: der Ruf-Gruß ersetzt die Zeile davor, die Ring-Zeile folgt ihm)
#  - die übrigen neuen Wortlaute stehen beim ersten Hören da, deutsch und englisch
# Run: godot --headless --path godot -s res://tests/story_k1_texte.gd   (Ende 0 = alles richtig)
extends SceneTree

var fehler := 0

func pruefe(ok, was: String, soll = true) -> void:
	ok = typeof(ok) == typeof(soll) and ok == soll
	print(("ok     " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func text(befehle: Array, sprache: String) -> String:
	var t := PackedStringArray()
	for c in befehle:
		if String(c["art"]) == "sagen": t.append(String(c["text"][sprache]))
	return " / ".join(t)

func stand(flaggen: Array) -> Zustand:
	var s := Zustand.new()
	for f in flaggen: s.setze(f)
	return s

func _initialize() -> void:
	Sprache.lade()   # Aufträge stehen in texte.json
	var brief := [Geschichte.QUEST_STARTED, Geschichte.GRAK_DEFEATED, Geschichte.LYRA_RESCUED]
	var ende := brief + [Geschichte.BARRIER_OPEN, Geschichte.CHAPTER1_DONE]
	var auge := "wie auf dem Fetzen, den Jorin mir vom Steinkreis brachte"
	pruefe(not text(Geschichte.gespraech("aldric", stand(brief)), "de").contains(auge), "Aldric ohne Jorins Auftrag: kein Fetzen")
	pruefe(not text(Geschichte.gespraech("aldric", stand(brief + ["job_stones"])), "de").contains(auge), "Aldric, Auftrag nur angenommen: kein Fetzen")
	var mit := Geschichte.gespraech("aldric", stand(brief + ["job_stones", "job_stones_done"]))
	pruefe(text(mit, "de").contains("Ein graues Auge als Siegel. / Ein graues Auge … " + auge), "Aldric, Auftrag abgegeben: Fetzen gleich nach dem Siegel")
	pruefe(text(mit, "en").contains("from the standing stones"), "Aldric englisch")
	var ring := "Ich trag den Ring jetzt an einer Schnur."
	var ring_ganz := "Ich trag den Ring jetzt an einer Schnur. An meiner Hand ist er mir zu kalt."
	var boot := "Jetzt liegt das Boot meines Mannes am Ufer"
	pruefe(text(Geschichte.gespraech("gwenna", stand([])), "de").contains(boot), "Gwenna ohne Ring: Boot")
	pruefe(text(Geschichte.gespraech("gwenna", stand(["job_ring"])), "de").contains(boot), "Gwenna, Ring nur angenommen: Boot")
	var g := Geschichte.gespraech("gwenna", stand(["job_ring", "job_ring_done"]))
	var gt := text(g, "de")
	pruefe(gt.begins_with("Du bist es. Bleib einen Moment, wenn du willst.") and gt.ends_with(ring_ganz) and not gt.contains(boot), "Gwenna, Ring abgegeben: Ruf-Gruß zuerst, Schnur zuletzt, kein Boot (%s)" % gt)
	pruefe(text(g, "en").contains("I wear the ring on a cord now."), "Gwenna englisch")
	pruefe(text(Geschichte.gespraech("gwenna", stand(ende)), "de").contains("Grak ist tot, sagen sie."), "Gwenna nach dem Kapitelende: Grak ist tot")
	pruefe(not text(Geschichte.gespraech("gwenna", stand(ende + ["job_ring", "job_ring_done"])), "de").contains(ring), "Gwenna nach dem Kapitelende: keine Ring-Zeile")
	# Nachtrag 2 (Chef 25.12., Daumen 454514207): wer geholfen hat, hört nach dem Kapitelende erst den Ruf-Gruß, dann die übliche Zeile
	var gn := text(Geschichte.gespraech("gwenna", stand(ende + ["job_ring", "job_ring_done"])), "de")
	pruefe(gn.begins_with("Du bist es. Bleib einen Moment, wenn du willst.") and gn.ends_with("Aber es kommt kein anderer mehr so ums Leben."), "Gwenna bekannt, nach dem Kapitelende: Gruß, dann übliche Zeile (%s)" % gn)
	var jn := text(Geschichte.gespraech("jorin", stand(ende + ["job_stones", "job_stones_done"])), "de")
	pruefe(jn.begins_with("{name}. Du kommst und gehst, wie du willst; das hast du dir verdient.") and jn.contains("Ich trau der Stille nicht."), "Jorin bekannt, nach dem Kapitelende: Gruß, dann übliche Zeile (%s)" % jn)
	var jv := text(Geschichte.gespraech("jorin", stand([Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, "job_stones", "job_stones_done"])), "de")
	pruefe(jv.contains("Du kommst und gehst, wie du willst") and not jv.contains("Der Älteste hat mir Bescheid gegeben."), "Jorin bekannt, vor dem Kapitelende: Gruß ersetzt weiter die erste Zeile (%s)" % jv)
	# Nachtrag 1 (Chef 25.12., Daumen 454514206): Wortlaute 2 und 3 ohne Jubel, aus der erzeugten Variantendatei
	for q in [["504.rowena.held", 0, "Setz dich, {name}. Das erste Bier zahle ich. Die Leute sagen Held zu dir. Ich sag: Du bist wiedergekommen.", "Sit down, {name}. The first beer's on me. People call you a hero. I say: you came back."],
			["504.bram.danach", 1, "Mein Vater hat nie einen Goblin gesehen. Ich hätt's auch gern dabei belassen.", "My father never saw a goblin. I'd have liked to keep it that way."],
			["504.liska.danach", 0, "Sag, {name}: Stimmt es, dass Grak zwei Köpfe größer war als du? Am Brunnen wächst er jeden Tag.", "Tell me, {name}: is it true Grak was two heads taller than you? At the well he grows every day."]]:
		pruefe(Varianten.V[q[0]]["v"][q[1]], "%s Wortlaut %d" % [q[0], int(q[1]) + 2], [[q[2], q[3]]])
	# Nachtrag 3 (Chef 25.12., Daumen 454514209 und 454514210): auch die Wortlaute 2 und 3 ohne Wörter des Bildschirms und im Ton ab 16
	var vt := FileAccess.get_file_as_string("res://skripte/varianten.gd")
	for alt in ["nten links", "ottom left", "Tipp:", "Tip:", "Monster", "monsters", "drüber", "walk over", "Leben und Mana", "Life and mana", "gute Ausrüstung", "good equipment", "Grak ist besiegt", "Grak is defeated", "macht so stark", "makes you stronger"]:
		pruefe(not vt.contains(alt), "varianten.gd ohne „%s“" % alt)
	for q in [["504.rowena.vor", 0, 0, "Was stehst du noch hier? Aldric wartet. Sein Haus liegt am Südende des Dorfplatzes, auf unserer Seite.", "What are you still standing around for? Aldric is waiting. His house is at the south end of the village square, on our side."],
			["504.rowena.vor", 1, 0, "Der Älteste hat schon nach dir gefragt. Am Südende des Dorfplatzes, {name}, auf unserer Seite.", "The Elder has been asking for you. South end of the village square, {name}, on our side."],
			["504.jorin.offen", 0, 1, "Im hohen Gras lauern Wölfe und Schlimmeres. Wer verletzt ist, bleibt auf dem Weg.", "Wolves and worse lurk in the tall grass. If you're hurt, stay on the path."],
			["504.jorin.offen", 1, 1, "Und denk dran: Im hohen Gras lauern Wölfe und Schlimmeres. Wenn du verletzt bist, bleib auf dem Weg.", "And remember: wolves and worse lurk in the tall grass. If you're hurt, stay on the path."],
			["504.osric.heilung", 0, 0, "Osric murmelt ein Gebet, und Wärme fließt in deine Glieder. Die Wunden schließen sich, und die Kraft kehrt zurück.", "Osric murmurs a prayer, and warmth flows into your limbs. Your wounds close, and your strength returns."],
			["504.osric.heilung", 1, 0, "Der Schmerz ebbt ab, als Osrics Hände über deine Wunden gleiten. Die Kraft kehrt zurück.", "The pain ebbs as Osric's hands pass over your wounds. Your strength returns."],
			["504.aldric.unterwegs", 0, 1, "Bruder Osric heilt deine Wunden, und Thessa hat im Kramladen, was man im Wald braucht.", "Brother Osric will heal your wounds, and at her general store, Thessa has what you need for the woods."],
			["504.aldric.ohne.lyra", 0, 0, "Grak ist tot, gut. Aber ohne Lyra ist nichts gewonnen. Sie muss noch in der Höhle sein.", "Grak is dead, good. But without Lyra nothing is won. She must still be in the cave."],
			["504.bram.vor", 0, 1, "Erbeutest du im Wald Fleisch, brat es am Lagerfeuer. Nichts bringt dich schneller wieder auf die Beine.", "If you take meat in the woods, roast it over a campfire. Nothing puts you back on your feet faster."]]:
		pruefe(Varianten.V[q[0]]["v"][q[1]][q[2]], "%s Wortlaut %d" % [q[0], int(q[1]) + 2], [q[3], q[4]])
	var mk: Array = Varianten.V["504.morwen.kraeuter"]["v"]
	pruefe([String(mk[0][0][0]).begins_with("Die hellgrünen Kräuter auf den Blumenwiesen: Nimm mit, was du findest, am nächsten Tag sind sie nachgewachsen. Bring sie mir,"),
			String(mk[1][0][0]).begins_with("Hast du Kräuter dabei? Die hellgrünen von den Blumenwiesen; nimm sie mit, morgen sind sie wieder da. Fledermausflügel"),
			String(mk[2][0][0]).begins_with("Pflück, was hellgrün auf den Blumenwiesen wächst; am Morgen ist es wieder da. Aus Kräutern,"),
			String(mk[0][0][1]).begins_with("The light green herbs in the flower meadows: take what you find, by the next day they will have grown back. Bring them to me,"),
			String(mk[1][0][1]).begins_with("Got any herbs on you? The light green ones from the flower meadows; take them, and tomorrow they're back. I'll take"),
			String(mk[2][0][1]).begins_with("Pick whatever grows light green in the flower meadows; by morning it's back. From herbs,")],
		"Morwens Kräuter, drei Fassungen deutsch und englisch", [true, true, true, true, true, true])
	for p in [["jorin", "Ich trau der Stille nicht.", "I don't trust the quiet."], ["bram", "mit der Axt neben dem Bett", "with the axe beside the bed"],
			["liska", "Die Hälfte davon stimmt nicht", "Half of it isn't true"], ["rowena", "Ob es was zu feiern gibt", "Whether there's anything to celebrate"]]:
		var b := Geschichte.gespraech(String(p[0]), stand(ende))
		pruefe(text(b, "de").contains(String(p[1])) and text(b, "en").contains(String(p[2])), "%s nach dem Kapitelende" % p[0])
	var l := Geschichte.gespraech("lyra_cave", stand([Geschichte.QUEST_STARTED, Geschichte.GRAK_DEFEATED]))
	pruefe(text(l, "de").contains("Dich kenne ich nicht.") and text(l, "en").contains("I don't know your face."), "Lyra in der Höhle")
	var w := Skript.new()
	Geschichte.intro(w, Zustand.new())
	pruefe(text(w.befehle, "de").contains("Für einen, der nur eine Nacht bleiben wollte, hast du geschlafen wie ein Stein.") and text(w.befehle, "en").contains("For someone who only meant to stay one night, you slept like the dead."), "Rowenas Weckzeile")
	pruefe(String(Geschichte.CHAPTER_END_TEXT["de"]).ends_with("Dein Held und dein Spielstand gehen mit in Kapitel 2, wenn sich der Weg nach Süden öffnet."), "Schlusstafel deutsch")
	pruefe(String(Geschichte.CHAPTER_END_TEXT["en"]).ends_with("carry over into Chapter 2, once the road south opens."), "Schlusstafel englisch")
	# Fragen 7 bis 10 und Feinschliff (Chef 25.12., Daumen 454514192 bis 454514197): kein Wort des Bildschirms mehr in den Zeilen
	var code := FileAccess.get_file_as_string("res://skripte/geschichte.gd")
	for alt in ["unten links", "Tipp:", "Langes Ausruhen", "lauf einfach darüber", "späteren Update", "Wunderbar!", "Leben und Mana sind wieder voll.\", \"A warm", "macht stark", "Kapitel 1 abgeschlossen!", "verkauft gute Ausrüstung"]:
		pruefe(not code.contains(alt), "geschichte.gd ohne „%s“" % alt)
	for neu in ["Sein Haus liegt am Südende des Dorfplatzes, auf unserer Seite. Geh zu ihm!", "Im hohen Gras lauern Wölfe und Schlimmeres.", "wer lange ruht, steht heil wieder auf",
			"nimm mit, was du findest. Bis zum nächsten Tag ist es nachgewachsen.", "Kapitel 2 folgt.\"", "Grak ist tot? Gut. Aber … wo ist Lyra?", "Die Wunden schließen sich, und die Kraft kehrt zurück.",
			"Brat es am Lagerfeuer. Dann bringt es dich wieder auf die Beine.", "Kapitel 1 ist abgeschlossen. Der Wald und die Höhle stehen dir weiter offen.", "Und Thessa hat im Kramladen, was man im Wald braucht.", "And at her general store, Thessa has what you need for the woods."]:
		pruefe(code.contains(neu), "geschichte.gd mit „%s“" % neu)
	var grimm := ""
	for c in Sprache.texte.get("chronik", []):
		if String(c.get("text", {}).get("de", "")).contains("Grimmzahn"): grimm = String(c["text"]["de"])
	pruefe(grimm.contains("einem Leitwolf, groß wie ein Pony.") and not grimm.contains("Meter"), "Chronik: Grimmzahn groß wie ein Pony")
	pruefe([Sprache.texte["ui"]["defaultName"]["de"], Sprache.texte["ui"]["defaultName"]["en"], Zustand.new().name, BrsHeld.new().name], "Vorschlagsname Falk", ["Falk", "Falk", "Falk", "Falk"])
	print("STORYK1TEXTE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)
