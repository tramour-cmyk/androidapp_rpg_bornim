# Texte für Release 1.0, Kapitel 1 (Entwurf)

Entwurf Story-Profil, 24.12. Auftrag von Bello im Namen des Chefs (Release-Plan Kapitel 1, Fassung v3, Entscheidung 3 vom 24.12.: „klarer Auftrag an das Profil zum Storyschreiben“). Maßstab: `C:\Bornim\ergebnisse\release-plan-k1\RELEASE-PLAN-KAPITEL-1-v3.md` (Abschnitt 2, Block A und C), `DESIGN-LEITBILD.md`, `STORY-ROTER-FADEN.md`, `STORY-PLAN-K1.md`, `STORY-K1-HANDLUNG.md`. Englisch nach `STORY-REGELN.md` (US-Schreibung, „…“ ohne Leerzeichen davor, “…”) und `[423.namen]`.

**Stand 25.12.:** Die Abschnitte 1 und 2 (Fassung a) hat der Chef am 25.12. auf Telegram abgenommen (Daumen 454514186 bis 454514188 auf die Fragen 1 bis 3 von 11); sie stehen im Spiel (`godot/skripte/geschichte.gd`, Test `godot/tests/story_k1_texte.gd`). Abschnitt 3 ist mit den Daumen 454514189 und 454514190 (Fragen 4 und 5) abgenommen, aber noch nicht gebaut. **Offen:** Der Chef hat am 25.12. Bedenken geäußert (in Kapitel 1 nur drei von fünf Lehrmeistern), aber nicht entschieden; die Daumen gelten weiter. Abschnitt 4 (Store-Text, Frage 6) ist mit Daumen 454514191 abgenommen; in den Release-Plan übernimmt ihn Bello. Abschnitt 6 (Fragen 7 bis 11 und Feinschliff) ist mit den Daumen 454514192 bis 454514197 abgenommen und steht im Spiel. Abschnitt 5 ist seit dem 24.12. entschieden. Die Zeilenangaben „Alt“ gelten für den Stand vom 24.12.

Bis zum 25.12. stand nichts davon im Spiel. Wo eine Zeile schon als Quelle vorliegt (Bestand), steht sie wortgetreu da und wird nur mit Fundstelle übernommen. Neue Zeilen haben die Marke `k1r.` (Release Kapitel 1). „Alt“ ist der Wortlaut in `godot/skripte/geschichte.gd` auf `main` (Stand 24.12.).

## 1. Story-Korrekturen (`STORY-PLAN-K1.md`, Anmerkungen des Beraters)

### 1a. Aldric erkennt das Auge (Anmerkung 1)

Alt (`geschichte.gd:530`, Aldric beim Brief, bleibt): „Und was ist das für ein Brief? … Ein graues Auge als Siegel.“

`[41.aldric.auge]` (Bestand, `STORY-K1-HANDLUNG.md` „Geänderte Dialogzeilen (41)“; direkt danach, nur wenn Jorins Auftrag „Feuer am Steinkreis“ abgegeben ist)
Ein graues Auge … wie auf dem Fetzen, den Jorin mir vom Steinkreis brachte. Dann war er schon hier, ganz nah bei Bornim.
EN: A gray eye… like the one on the rag Jorin brought me from the standing stones. Then he was already here, right on Bornim's doorstep.

Grund: Die Zeile liegt seit Oktober als Quelle vor, fehlt aber im Spiel. Bedingung ist die Abgabe bei Jorin, nicht der Fund, weil die Zeile sagt, dass Jorin den Fetzen gebracht hat (so auch `STORY-ROTER-FADEN.md` „Das Auge“).

### 1b. Gwenna trauert (Anmerkung 2)

`[504.gwenna.vor]` Wortlaut 1 (vor dem Kapitelende; Wortlaute 2 und 3 in `STORY-VARIANTEN-K1.md` bleiben)
Alt (`geschichte.gd:99`): „Früher konnte man nachts in Ruhe fischen. Jetzt heulen die Wölfe bis zum Morgengrauen.“
Neu: Früher konnte man nachts in Ruhe fischen. Jetzt liegt das Boot meines Mannes am Ufer, und die Wölfe heulen bis zum Morgengrauen.
EN: We used to fish here in peace at night. Now my husband's boat lies on the bank, and the wolves howl until dawn.
Grund: Wer Gwenna zum ersten Mal hört, erfährt nun schon, dass ihr Mann fehlt. Die Zeile behält den alten Satz, damit das Hörensagen `[62i.ort.bornim]` weiter stimmt.

`[k1r.gwenna.ring]` (neu; vor dem Kapitelende, sobald Gwennas Ring abgegeben ist. Im Spiel folgt die Zeile als eigene Zeile nach dem Ruf-Gruß: Mit dem abgegebenen Ring ist der Held bei Gwenna bekannt, und der Ruf-Gruß ersetzt dann die Zeile `[504.gwenna.vor]`, `STORY-RUF-K1.md` „Ruf (3.3)“)
Ich trag den Ring jetzt an einer Schnur. An meiner Hand ist er mir zu kalt.
EN: I wear the ring on a cord now. On my hand it feels too cold.
Grund: Bei der Abgabe sagt Gwenna „Er ist kalt …“; die Zeile nimmt das auf und zeigt, dass der Auftrag etwas in ihr bewegt hat.

`[504.gwenna.danach]` Wortlaut 1 (nach dem Kapitelende; Wortlaute 2 und 3 bleiben)
Alt (`geschichte.gd:101`): „Der Held von Bornim! Ich hab's ja immer gewusst.“
Neu: `[41.gwenna.ende]` (Bestand, `STORY-K1-WELT.md` „Gwenna (41)“) Grak ist tot, sagen sie. Das bringt mir meinen Mann nicht zurück. Aber es kommt kein anderer mehr so ums Leben.
EN: Grak is dead, they say. That won't bring my husband back. But no one else will die the way he did.
Grund: Die Zeile liegt schon als Quelle vor. Sie bleibt Gwennas Glaube: In Kapitel 2 lebt Tobin noch (`kapitel2/STORY-PLAN-K2.md`), darum spricht niemand außer ihr von seinem Tod.

### 1c. Lyras Begrüßung (Anmerkung 6)

Festlegung: Der Held kennt Lyra nicht. Er ist in jeder Herkunft ein Fremder auf der Durchreise (Intro `[69.intro.2]` „Ein Bett für eine Nacht, mehr willst du nicht“). Dass sie sich vorstellt, ist also richtig; die Zeile soll es nur zeigen.

`[k1r.lyra.gruss]` (ersetzt die erste Zeile Lyras in der Höhle)
Alt (`geschichte.gd:202`): „Du hast Grak besiegt! Ich bin Lyra, Priesterin des Morgenlichts.“
Neu: Du hast Grak besiegt … Dich kenne ich nicht. Ich bin Lyra, Priesterin im Tempel des Morgenlichts in Bornim.
EN: You defeated Grak… I don't know your face. I'm Lyra, priestess at the Temple of the Dawnlight in Bornim.
Grund: Sie sieht einen Fremden und sagt es; so passt die Vorstellung zur Priesterin des eigenen Dorfs, und die Freude wird leiser.

Dazu gehört `[41.rowena.wach]` (Bestand, `STORY-K1-HANDLUNG.md`; ersetzt `geschichte.gd:398` „Na, endlich wach, {name}? Du hast geschlafen wie ein Stein.“): Na, endlich wach, {name}? Für einen, der nur eine Nacht bleiben wollte, hast du geschlafen wie ein Stein.
EN: Well, finally awake, {name}? For someone who only meant to stay one night, you slept like a log.
Grund: Liegt als Quelle vor, fehlt im Spiel und macht den Fremden gleich am ersten Morgen hörbar.

### 1d. Ton am Kapitelende (Anmerkung 5)

Nur Wortlaut 1 ändert sich; die Wortlaute 2 und 3 in `STORY-VARIANTEN-K1.md` bleiben.

`[504.rowena.held]`
Alt (`geschichte.gd:114`): „Für den Helden von Bornim geht das Bier heute aufs Haus!“
Neu: Dein Bier geht heute aufs Haus, {name}. Trink. Ob es was zu feiern gibt, weiß ich noch nicht.
EN: Your beer's on the house today, {name}. Drink. Whether there's anything to celebrate, I don't know yet.
Grund: Das Geschenk bleibt, der Jubel nicht; Rowena klingt damit wie die Schlusstafel, in der der Brief mit dem grauen Siegel nicht loslässt.

`[504.liska.danach]`
Alt (`geschichte.gd:96`): „Ganz Bornim spricht von dir! Ich habe gehört, du hast Grak mit bloßen Händen besiegt.“
Neu: Ganz Bornim spricht von dir. Die Hälfte davon stimmt nicht, und die andere Hälfte will keiner glauben.
EN: All of Bornim is talking about you. Half of it isn't true, and nobody wants to believe the other half.
Grund: Liska bleibt die Klatschbase, aber ohne den Witz mit den bloßen Händen.

`[504.bram.danach]`
Alt (`geschichte.gd:91`): „Seit die Goblins fort sind, schlafen sogar meine Hühner wieder ruhig.“
Neu: Die Goblins sind fort. Ich schlaf trotzdem mit der Axt neben dem Bett.
EN: The goblins are gone. I still sleep with the axe beside the bed.
Grund: Hebt die Doppelung mit Jorin auf („schlafe ich wieder ruhig“) und hält die Angst im Dorf wach.

`[504.jorin.danach]`
Alt (`geschichte.gd:78`): „Seit du Grak besiegt hast, schlafe ich wieder ruhig. Danke, {name}!“
Neu: Grak ist tot, und der Nordweg ist still. Ich trau der Stille nicht. Danke trotzdem, {name}.
EN: Grak is dead, and the north road is quiet. I don't trust the quiet. Thanks all the same, {name}.
Grund: Der Wächter dankt, bleibt aber auf Posten; das passt zu seinem Aushang über das Feuer am Steinkreis.

Gwennas Zeile nach dem Kapitelende steht unter 1b. Der letzte Absatz der Schlusstafel kommt unter 2.

## 2. Satz am Kapitelende: Held und Spielstand ziehen mit

Ersetzt den letzten Absatz der Schlusstafel (`[68.kapitelende]`, im Spiel `CHAPTER_END_TEXT`, `geschichte.gd:62`).
Alt: „Du kannst weiterspielen, Monster jagen und deinen Helden verbessern.“ / EN: “You can keep playing, hunt monsters and improve your hero.”

`[k1r.kapitelende.a]` (Empfehlung)
Du kannst weiterspielen. Dein Held und dein Spielstand gehen mit in Kapitel 2, wenn sich der Weg nach Süden öffnet.
EN: You can keep playing. Your hero and your saved game will carry over into Chapter 2, once the road south opens.

`[k1r.kapitelende.b]`
Der Weg nach Süden ist noch verschlossen. Wenn er sich öffnet, gehst du ihn weiter: derselbe Held, derselbe Spielstand.
EN: The road south is still closed. When it opens, you will walk on: the same hero, the same saved game.

`[k1r.kapitelende.c]`
Was du bist und was du trägst, nimmst du mit. Kapitel 2 beginnt dort, wo du jetzt stehst.
EN: What you are and what you carry, you take with you. Chapter 2 begins where you stand now.

Grund der Empfehlung a: Sie sagt am klarsten, dass nichts verloren geht, und behält den Hinweis, dass man weiterspielen kann; „Weg nach Süden“ knüpft an `[68.suedrand]` und an Lyras Lager an. b ist erzählter, c am kürzesten, nennt den Spielstand aber nicht.

## 3. Lehrmeister, schlanker Kern (Plan 2.6, 3.1)

### Was schon vorliegt

`STORY-LEHRMEISTER-K1.md` (Vorgang 447.4, Chef 03.11., 15:50 „447.4 1B 2A“, Wechselregel wie Sokrates) hat für alle fünf schon Einladung (`…ruf`, `…frage`, `…ja`, `…nein`, `…nachfrage`, `…wieder`), Hinweise (`…hinweis`) und die Grenze in Kapitel 1 (`…grenze`), je mit Varianten. Die Meisterschaften und den Ruf hat `STORY-RUF-K1.md`; beides wird hier nicht neu geschrieben.

Es fehlen: die Bewährungsprobe des Lehrmeisters (Text davor, Aufgabe in einem Satz, Text danach) und der Titel als Zeile. Nur das steht unten.

### Wie die Probe in die Regeln passt (Annahme, zur Entscheidung)

- **Wann:** Die Einladung kommt erst, wenn zwei Kernfertigkeiten schon Geselle sind (NW 5); eine Probe „zum Gesellen“ nach der Einladung ginge also ins Leere. Darum steht die Probe hier am Ende von Geselle (49), in dem Augenblick, in dem heute `…grenze` kommt: Der Lehrmeister stellt die Probe, nach dem Bestehen folgt der Titel, danach gilt wie bisher `…grenze` (die Weihe bleibt in Kapitel 2).
- **Was:** Jede Aufgabe ist so gebaut wie die Bewährungsprobe, die das Spiel schon kennt (`brs_fertigkeit.gd` `nach_sieg`: Siege gegen Gegner mindestens der eigenen Stufe mit der benutzten Fertigkeit; `probe_siege` 3 in `tools/sim444/werte.json`). Die Zahl „drei“ im Text hängt an diesem Wert.
- **Neu wäre:** die Probe am Ende von Geselle in Kapitel 1, die Bedingung „mehrere Fertigkeiten im selben Kampf“ und eine Titelzeile. Das sind Regelfragen; die Texte setzen keine davon fest.
- **Bonus:** Kein Zahlenaufschlag im Text. Vorschlag: der Titel und dazu ein Stück als Lohn, wie Jorin seinen Kopfschutz gibt (`@gear:` in `spiel.gd:1248`), plus die Erfahrung einer bestandenen Probe. Ob und welches Stück, entscheidet der Chef.

Systemzeilen:
`[k1r.probe.heldenblatt]` (Kopf im Heldenblatt) {lehrmeister}s Bewährungsprobe / EN: {lehrmeister}'s Proving
`[k1r.probe.bestanden]` Bewährungsprobe bestanden: {weg}. / EN: Proving passed: {weg}.
`[k1r.titel]` Titel: {titel} / EN: Title: {titel}

### Wache Jorin · Wächter (Schild, Schwere Rüstung)

`[k1r.jorin.probe.vor]` Weiter bringt dich hier keiner, aber eins will ich noch sehen. Drei Kämpfe gegen welche, die so stark sind wie du. Schild am Arm, schweres Eisen am Leib. Dann reden wir.
EN: No one here can take you further, but there's one thing I still want to see. Three battles against foes as strong as you. Shield on your arm, heavy iron on your body. Then we'll talk.
`[k1r.jorin.probe.aufgabe]` Gewinne drei Kämpfe gegen Gegner deiner Stufe, mit Schild und schwerer Rüstung.
EN: Win three battles against foes of your level, with a shield and heavy armor.
`[k1r.jorin.probe.nach]` Du hast gehalten. Mehr verlang ich hier nicht. Am Schlagbaum nennen sie dich ab heute Schildträger.
EN: You held. I ask no more of you here. From today they call you Shieldbearer at the barrier.
`[k1r.jorin.titel]` Schildträger / EN: Shieldbearer

### Jäger Garrick · Fährtenleser (Bogen, Jagd; Tiere beruhigen ruht in 1.0)

`[k1r.garrick.probe.vor]` Eins noch, bevor ich dich weiterziehen lass. Drei Tiere, die so stark sind wie du. Mit dem Bogen, nicht mit dem Messer.
EN: One more thing before I let you go. Three beasts as strong as you. With the bow, not the knife.
`[k1r.garrick.probe.aufgabe]` Erlege drei Tiere deiner Stufe mit dem Bogen.
EN: Bring down three beasts of your level with the bow.
`[k1r.garrick.probe.nach]` Drei, und alle mit dem Bogen. Im Dorf sagen sie jetzt Fährtenleser zu dir. Ich hab's ihnen erzählt.
EN: Three, and all with the bow. In the village they call you Tracker now. I told them.
`[k1r.garrick.titel]` Fährtenleser / EN: Tracker

**Vermerk (Bello 28.12.):** „Fährtenleser / Tracker“ heißt jetzt auch Garricks Pfad (`waldlaeufer`), der Titel ist damit doppelt; vor dem Einbau in Kapitel 2 braucht er einen neuen Namen.

### Kräuterfrau Morwen · Magier (zwei Schulen; in Kapitel 1 Kampfmagie und Schutzmagie)

`[k1r.morwen.probe.vor]` Du rufst, und es kommt. Jetzt zeig mir, dass es auch bleibt. Drei Kämpfe gegen welche, die dir gewachsen sind, und beide Künste in jedem. Das Eisen lässt du hier.
EN: You call, and it comes. Now show me that it stays. Three battles against foes who are your match, and both arts in every one. The iron stays here.
`[k1r.morwen.probe.aufgabe]` Gewinne drei Kämpfe gegen Gegner deiner Stufe und wirke in jedem Zauber aus zwei Schulen.
EN: Win three battles against foes of your level, casting spells from two schools in each.
`[k1r.morwen.probe.nach]` Na also. Es kam, und es blieb. Wer so ruft, heißt bei mir Rufer. Sag es keinem im Dorf.
EN: There. It came, and it stayed. Whoever calls like that, I name a Caller. Don't tell anyone in the village.
`[k1r.morwen.titel]` Rufer / EN: Caller

### Bruder Osric · Heiler (Heilmagie, Schutzmagie, Heilkunde)

`[k1r.osric.probe.vor]` Bevor ich dich weiterschicke, will ich sehen, ob du hältst, was du gelernt hast. Drei Kämpfe gegen welche, die dir gewachsen sind. Schütze dich, bevor sie treffen, und heile, wenn sie getroffen haben.
EN: Before I send you on, I want to see that you keep what you have learned. Three battles against foes who are your match. Shield yourself before they strike, and heal once they have.
`[k1r.osric.probe.aufgabe]` Gewinne drei Kämpfe gegen Gegner deiner Stufe und wirke in jedem Heil- und Schutzmagie.
EN: Win three battles against foes of your level, casting healing and warding magic in each.
`[k1r.osric.probe.nach]` Du bist jedes Mal zurückgekommen. Mehr verlangt das Licht nicht von einem Anfang. Von heute an bist du Lichtträger.
EN: You came back every time. The light asks no more of a beginning. From today you are a Lightbearer.
`[k1r.osric.titel]` Lichtträger / EN: Lightbearer

### Thessa · Schatzjäger (Schlösser knacken, Fallen entschärfen, Spähen)

`[k1r.thessa.probe.vor]` Jedes Schloss im Dorf kriegst du auf, sagst du. Beweis es mir. Drei verschlossene Truhen, kein Schlüssel, und keine Falle, die dich erwischt.
EN: You can open every lock in the village, you say. Prove it. Three locked chests, no key, and no trap that catches you.
`[k1r.thessa.probe.aufgabe]` Öffne drei verschlossene Truhen ohne Schlüssel, ohne eine Falle auszulösen.
EN: Open three locked chests without a key, without setting off a trap.
`[k1r.thessa.probe.nach]` Drei, und alle Finger noch dran. Ab heute bist du Langfinger. Bei mir ist das ein Lob.
EN: Three, and all your fingers still on. From today you're Lightfingers. From me, that's praise.
`[k1r.thessa.titel]` Langfinger / EN: Lightfingers

### Was nicht ohne neue Regel geht (Fragen, nicht im Text festgelegt)

1. **Zeitpunkt und Titel:** Probe am Ende von Geselle (49) in Kapitel 1 und eine Titelzeile zwischen Anwärter und Eingeweihter gibt es in der Regel noch nicht (NW 5 kennt Anwärter, Eingeweihter, Titel, hoher Titel). Die fünf Titel sind neue Namen.
2. **Thessa:** Schlösser knacken und Fallen entschärfen stehen in `tools/sim444/werte.json` („erschaffung“ „ohne_wirkung“) als in Kapitel 1 wirkungslos; verschlossene Truhen ohne Schlüssel und Fallen gibt es dafür noch nicht. Spähen wirkt (Gegner lesen; berichtigt 25.12. nach `origin/main` `fd31762bf3`), reicht aber allein nicht: Die Einladung verlangt zwei Kernfertigkeiten bei Geselle. Ohne Schloss und Falle kann Thessa weder einladen noch prüfen. Ihre Probe braucht 2.8 (Truhen) mit Schloss und Falle.
3. **Garrick:** Der Fährtenleser hat die Kernfertigkeit Tiere beruhigen, die in 1.0 ruht (3.6). Die Probe verlangt darum nur Bogen (und Jagd beim Zerlegen danach); die Einladung kommt dann nur über Bogen und Jagd. Dazu passt Garricks Hinweis `[447.4.garrick.waldlaeufer.hinweis]` („Sprich mit ihm, bevor du den Bogen spannst“) in 1.0 nicht mehr; er ist hier nicht geändert.
4. **Osric:** Die Probe prüft Heil- und Schutzmagie; Heilkunde (Verband, nur außerhalb des Kampfs) passt nicht in „drei Kämpfe“ und bleibt draußen. Heilkunde wirkt über den Verband und steht nicht mehr in der Liste ohne Wirkung (berichtigt 25.12.).
5. **Mehrere Fertigkeiten in einem Kampf** (Jorin, Morwen, Osric): Die vorhandene Probe zählt je Fertigkeit; „beides im selben Kampf“ wäre eine kleine neue Bedingung. Ohne sie lauten die Aufgaben „… mit Schild oder schwerer Rüstung“ usw.; der Text davor bleibt.

## 4. Store-Text für Google Play

Kernversprechen aus dem Plan (Abschnitt 2.1): Kapitel 1 kostenlos, offline, keine Werbung, kein Pay-to-Win, keine Datenfallen, keine Beutekisten. Fakten nur aus Spiel und Plan; der erste Absatz der Beschreibung folgt dem Spieltext „Über das Spiel“ (`texte.json` `ui/aboutText`).

`[k1r.store.kurz]` (höchstens 80 Zeichen; 77)
Düsteres Rollenspiel in Kapiteln. Kapitel 1 kostenlos, offline, ohne Werbung.
EN (64): A dark RPG told in chapters. Chapter 1 is free. Offline. No ads.

`[k1r.store.lang]` (Beschreibung)
In der Nacht, in der du im Gasthaus von Bornim schläfst, überfallen Goblins den Tempel. Sie verschleppen Schwester Lyra und rauben das Sonnenamulett, das das Dorf seit hundert Jahren schützt. Am Morgen schickt man dich los: durch den Flüsterwald, zur Blutzahnhöhle, bis vor Hauptmann Grak. Was du bei ihm findest, ist erst der Anfang.

Chroniken von Bornim ist ein Fantasy-Rollenspiel in Kapiteln, düster und für Erwachsene erzählt. Wölfe jagen im Rudel, im hohen Gras wartet der Hinterhalt, und im Wald bleibt man besser auf dem Weg. Licht kommt von Fackeln, Fenstern und Feuern; man hört, was da ist: Wind, Schritte, das Dorf bei der Arbeit.

Du wirst, was du tust. Es gibt keine Klassen. Deine Fertigkeiten wachsen, wenn du sie benutzt, und wer sie übt, dem bietet ein Lehrmeister seinen Pfad an.

Gekämpft wird Zug um Zug auf einem Kampfplatz mit Deckung, Abstand und Vorschau. Jeder Zug ist eine Wahl, und das Tempo stellst du selbst ein. Wie viel Blut du siehst, auch.

Was wir versprechen:
• Kapitel 1 ist kostenlos, von Anfang bis Ende.
• Das Spiel läuft ohne Netz.
• Keine Werbung, keine Beutekisten, keine Wartezeiten gegen Geld.
• Nichts zu kaufen, was dich stärker macht.
• Keine Datenfallen: Das Spiel sammelt nichts über dich.

Weitere Kapitel folgen. Dein Held und dein Spielstand gehen mit.

EN:
On the night you sleep at the inn of Bornim, goblins raid the temple. They carry off Sister Lyra and steal the Sun Amulet that has shielded the village for a hundred years. By morning they send you out: through the Whisperwood, into the Bloodfang Cave, all the way to Captain Grak. What you find on him is only the beginning.

Chronicles of Bornim is a fantasy role-playing game told in chapters, dark and written for adults. Wolves hunt in packs, an ambush waits in the tall grass, and in the woods you would do well to stay on the path. Light comes from torches, windows and fires; you hear what is there: wind, footsteps, the village at work.

You become what you do. There are no classes. Your skills grow as you use them. Practice them, and a mentor will offer you a path.

Battles are fought turn by turn on a battlefield with cover, distance and a preview. Every turn is a choice. You set the pace. You also decide how much blood you see.

What we promise:
• Chapter 1 is free, from start to finish.
• The game runs without a connection.
• No ads, no loot boxes, no wait timers to buy off.
• Nothing to buy that makes you stronger.
• No data harvesting: the game collects nothing about you.

More chapters will follow. Your hero and your save carry over.

Zu prüfen vor dem Einstellen: „Das Spiel sammelt nichts über dich“ muss zur Datensicherheit im Play-Formular passen (Block E); „ohne Netz“ setzt voraus, dass auch der Kauf späterer Kapitel das Spiel nicht online zwingt. Der Titel „Hauptmann Grak“ folgt den festen Namen (Goblin-Hauptmann / goblin captain).

## 5. Erschaffung: „Später auf deiner Reise“

Für die Fertigkeiten ohne Wirkung in Kapitel 1 laut Plan 1.2: Bergbau, Angeln, Runenkunde, Illusion, Beschwörung.

`[k1r.erschaffung.spaeter]` (Überschrift der Gruppe in der Erschaffung)
Später auf deiner Reise
EN: Later on your journey

`[k1r.erschaffung.spaeter.satz]` (nicht gewählt: Sperren entfällt, Leitplanke des Release-Plans „tote Fertigkeiten in der Erschaffung gekennzeichnet“, Bello 24.12.; statt `[954.1.spaeter]`, wenn sie gesperrt wäre)
Das brauchst du erst jenseits von Bornim. Hier kannst du es noch nicht wählen.
EN: You'll need this only beyond Bornim. You can't choose it here yet.

`[k1r.erschaffung.spaeter.satz.offen]` (gilt: statt `[954.1.spaeter]` „In diesem Kapitel wirkt das noch nicht.“ hinter dem Satz zur Fertigkeit; sie bleibt markiert und wählbar)
Das brauchst du erst jenseits von Bornim. Hier wirkt es noch nicht.
EN: You'll need this only beyond Bornim. It has no effect here yet.

`[k1r.fert.bergbau]` (Satz zum Gedrückthalten; Bergbau hat in `erschaffung_brs.gd` noch keinen)
Erz aus dem Fels schlagen, für Schmied und Runen.
EN: Break ore from the rock, for smithing and runes.

Hinweis: Die Liste `OHNE_WIRKUNG` (`erschaffung_brs.gd:157`) hat 17 Einträge (dazu Wurfwaffen, Schleichen, Spähen, Schlösser knacken, Fallen entschärfen, Tiere beruhigen, Überreden, Einschüchtern, Jagd, Schmieden, Schneidern, Heilkunde, Hügelvolk); der Plan nennt nur die fünf oben. Welche Liste gilt, ist eine Frage an den Bau, kein Text.

## 6. Fragen 7 bis 11 und Feinschliff (abgenommen 25.12.)

Vorgelegt in `C:\Bornim\ergebnisse\story\vorlage-chef-25-12.md` (Blöcke 7 bis 11 und Teil 2). Abnahme: je ein Telegram-👍 des Chefs am 25.12. auf die Bello-Nachrichten 6107 bis 6112 (Reaktionen 454514192 bis 454514197). Der deutsche Wortlaut ist der vorgelegte; die englischen Zeilen sind dazu geschrieben. Alle Zeilen stehen im Spiel; Test `godot/tests/story_k1_texte.gd`, Tränke `godot/tests/kampftraenke_23c.gd`.

### 6a. Sprache der Welt statt Sprache des Bildschirms (Frage 7)

`[k1r.rowena.weg]` (Rowena am ersten Morgen, `geschichte.gd` `intro`)
Ältester Aldric sucht verzweifelt nach Hilfe. Sein Haus liegt am Südende des Dorfplatzes, auf unserer Seite. Geh zu ihm!
EN: Elder Aldric is desperate for help. His house is at the south end of the village square, on our side. Go and see him!

`[504.rowena.vor]` Wortlaut 1
Ältester Aldric wartet auf dich. Sein Haus liegt am Südende des Dorfplatzes, auf unserer Seite.
EN: Elder Aldric is waiting for you. His house is at the south end of the village square, on our side.

`[k1r.auftrag.aldric]` (Auftragstext; hier spricht nicht Rowena, darum „auf der Seite des Gasthauses“ statt „auf unserer Seite“)
Sprich mit Ältestem Aldric. Sein Haus liegt am Südende des Dorfplatzes, auf der Seite des Gasthauses.
EN: Talk to Elder Aldric. His house is at the south end of the village square, on the inn's side.

`[k1r.jorin.glueck]` (Jorin, wenn der Schlagbaum aufgeht)
Viel Glück da draußen, {name}. Im hohen Gras lauern Wölfe und Schlimmeres. Bleib auf dem Weg, wenn du verletzt bist.
EN: Good luck out there, {name}. Wolves and worse lurk in the tall grass. Stay on the path when you're hurt.

`[504.jorin.offen]` Wortlaut 1, zweite Sprechblase
Im hohen Gras lauern Wölfe und Schlimmeres. Bleib auf dem Weg, wenn du verletzt bist.
EN: Wolves and worse lurk in the tall grass. Stay on the path when you're hurt.

`[k1r.garrick.rast]`
An einem Lagerfeuer kannst du rasten; wer lange ruht, steht heil wieder auf. Und hier, nimm das.
EN: You can rest at a campfire; rest long, and you get up whole again. And here, take these.

`[k1r.morwen.kraeuter]` (die ersten zwei Sätze von `HERBALIST_HERBS`; der Rest bleibt)
Auf den Blumenwiesen im Wald wachsen Heilkräuter – achte auf die hellgrünen Pflanzen und nimm mit, was du findest. Bis zum nächsten Tag ist es nachgewachsen.
EN: Healing herbs grow in the flower meadows of the forest – look for the light green plants and take what you find. By the next day it will have grown back.

`[k1r.suedtor]`
Der Weg nach Süden ist noch nicht begehbar. Kapitel 2 folgt.
EN: The road south is not passable yet. Chapter 2 will follow.

### 6b. Ton ab 16 (Frage 8)

`[504.aldric.ohne.lyra]` Wortlaut 1
Grak ist tot? Gut. Aber … wo ist Lyra? Hast du sie in der Höhle nicht gefunden?
EN: Grak is dead? Good. But… where is Lyra? Didn't you find her in the cave?

`[504.osric.heilung]` Wortlaut 1
Ein warmes Licht umhüllt dich. Die Wunden schließen sich, und die Kraft kehrt zurück.
EN: A warm light surrounds you. Your wounds close, and your strength returns.

`[504.bram.vor]` Wortlaut 1, zweite Sprechblase
Wenn du im Wald Fleisch erbeutest: Brat es am Lagerfeuer. Dann bringt es dich wieder auf die Beine.
EN: If you get meat in the forest, roast it over a campfire. It will put you back on your feet.

`[k1r.auftrag.ende]` (Auftragszeile nach dem Kapitel)
Kapitel 1 ist abgeschlossen. Der Wald und die Höhle stehen dir weiter offen.
EN: Chapter 1 is complete. The forest and the cave remain open to you.

### 6c. Grimmzahn in der Chronik (Frage 9)

`godot/daten/texte.json`, `chronik`, Eintrag „grimmzahn“: „… einem Leitwolf, groß wie ein Pony.“ / EN: “… a pack leader as big as a pony.” (vorher „fast zweieinhalb Meter hoch“).

### 6d. Vorschlagsname des Helden (Frage 10, Fassung A)

Falk / EN: Falk. `texte.json` `ui.defaultName`, `godot/regeln/brs_held.gd`, `godot/skripte/zustand.gd` (vorher Alrik / Alric).

### 6e. Kampftränke im Kampfbericht (Frage 11)

`{0}` wer trinkt, `{1}` Name des Tranks. `godot/regeln/mars_texte.gd` `MSG23C_TRINKT`, `MSG23C_ENDET`.

`[k1r.trank.steinhaut]` {0} trinkt ({1}): Die Haut wird grau und hart wie Stein. / EN: {0} drinks a {1}: the skin turns gray and hard as stone.
`[k1r.trank.steinhaut.ende]` Die Felshaut von {0} reißt auf und fällt ab. / EN: The rockhide on {0} cracks and falls away.
`[k1r.trank.berserker]` {0} trinkt ({1}): Das Blut kocht, und die Waffe wird leicht. / EN: {0} drinks a {1}: the blood boils, and the weapon grows light.
`[k1r.trank.berserker.ende]` Die Raserei verlässt {0}. Zurück bleibt ein Geschmack von Eisen. / EN: The frenzy leaves {0}. A taste of iron remains.

Der Text aus dem Laden bleibt im Laden und in der Tasche.

### 6f. Feinschliff („zur Kenntnis“, Daumen 454514197)

Drei deutsche Kleinigkeiten:

`[504.aldric.unterwegs]` Wortlaut 1, zweite Sprechblase
Wenn du verletzt bist, geh zu Bruder Osric in den Tempel. Und Thessa hat im Kramladen, was man im Wald braucht.
EN: If you're hurt, go to Brother Osric at the temple. And at her general store, Thessa has what you need for the woods.

`texte.json` `rast.roasted`
Du brätst {0}× Fleisch über dem Feuer. Fett tropft in die Glut.
EN: You roast {0}× meat over the fire. Fat drips into the embers.

Bedienhinweis im Gasthaus (`geschichte.gd` `intro`): ohne das Wort „Tipp:“ am Anfang, sonst unverändert. EN ohne “Tip:”.

Vierzehn englische Stellen, Wortlaut nach `C:\Bornim\ergebnisse\story-k1-release\englisch-stilcheck.md` (A1 bis A3, B1 bis B7, C1 bis C4); das Deutsche bleibt:

| Stelle | Englisch neu |
| --- | --- |
| A1 `texte.json` `kerben.erster_kampf` | Each turn gives you three notches: three empty slots along the bottom edge, like a tally stick. Whatever you do cuts one. What is left is yours to spend. To plan the turn yourself, tap a slot on the tally stick or tap your hero: a reaction takes all your remaining notches; Deepen and Back take one per tap. Hold any button to see what it does. |
| A2 `intro.json`, Intro Satz 5 | Somewhere a bell tolls. You do not hear it. |
| A3 `intro.json`, Intro Satz 3 | The square is asleep. Only at the temple, torches are moving. Late prayers, you think. |
| B1 Rowenas Weckzeile | Awake at last, {name}? For someone who only meant to stay one night, you slept like the dead. |
| B2 Aldric, der Raub | They carried off Sister Lyra and stole the Sun Amulet. |
| B3 Aldric, die Rückkehr | … You truly did it! |
| B4 `ui.start` | Begin your journey |
| B5 `ui.aboutText` | … gather loot and write the next pages of the Chronicles of Bornim. |
| B6 `kerben.warnung` und derselbe Satz in `kerben.tip.zurueck` | A fast foe follows and strikes, and the ring appears, unless you are on Guard. |
| B7 `intro.json`, Tempelszene letzter Satz | Bornim breathes again. Only Lyra goes on looking out into the gray. |
| C1 `kerben.tip.kerben` | Your notches for this turn, three empty slots. … |
| C2 Kampfblende Hinterhalt | You hear the rustle too late. |
| C3 Kampfblende Eröffnung | This will come to blows. |
| C4 Kampfblende Riesenratte | Red eyes, long yellow teeth. |
