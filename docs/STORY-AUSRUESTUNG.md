# Ausrüstung: Tragen, Abnutzung, Reparatur (Entwurf)

Entwurf Ausrüstung, 06.12.; Projektplan 2.9 (Tragkraft) und 3.5 (Abnutzung und Reparatur), alle Kapitel. Regeln: `DESIGN-BRS.md` 10 und 11; Handbuch `[423.tragen]`, `[423.zustand]`, `[423.reparatur]` (`STORY-HANDBUCH-3.md`); feste Namen `[423.namen]` (Nimmersatt-Beutel = Bottomless Bag). Borin wie in `STORY-RUF-K1.md` und `[954a.4.borin.…]` (`STORY-K1-FERTIGKEITEN.md`): brummig, „Hrmpf“. Chef 07.12.: „der Textentwurf passt soweit“.

- `{ding}` Name des Stücks, `{gold}` Preis in Gold. Wörter des Zustands wie im Inventar (`menue.gd` ZUSTAND).
- Borin repariert im Gasthaus am Tisch, über das Gespräch (Chef 06.12. über Sokrates); Selbst flicken (`[954a.4.borin.knopf]`) kommt erst mit 3.4.

## Tragen (2.9)

`[2.9.last]` (Tasche, Zeile unter dem Gold, „Last 33 / 55“) Last / EN: Load

`[2.9.beutel.name]` Nimmersatt-Beutel / EN: Bottomless Bag

`[2.9.beutel.text]` Ein Beutel aus dunklem Leder, der nie voll wird. Wer ihn genäht hat, hat es keinem verraten. / EN: A bag of dark leather that never fills. Whoever stitched it told no one how.

`[2.9.beutel.wirkung]` (im Fenster des Stücks) Tragkraft +25 / EN: Carrying capacity +25

`[2.9.beutel.fund]` (bei Grimmzahn, in der Kiste oder als Beute) Zwischen den Knochen liegt ein Beutel aus dunklem Leder. Du steckst einen Stein hinein, dann zehn. Er wird nicht voller. / EN: Among the bones lies a bag of dark leather. You drop a stone in, then ten. It gets no fuller.

## Abnutzung (3.5)

`[3.5.warn.beschaedigt]` (nach dem Kampf, ein Stück wird Beschädigt) {ding} ist beschädigt. Lass es bald reparieren. / EN: {ding} is damaged. Have it repaired soon.

`[3.5.warn.fast]` (nach dem Kampf, ein Stück fällt unter 10) {ding} hält nicht mehr lange. Ist es defekt, wirkt es nicht mehr. / EN: {ding} won't hold much longer. Once broken, it does nothing.

## Reparaturset (3.5)

`[3.5.set.name]` Reparaturset / EN: Repair Kit

`[3.5.set.text]` Draht, Nieten, ein Fetzen Leder und ein kleiner Hammer. Hält, bis du bei einem richtigen Handwerker bist. / EN: Wire, rivets, a scrap of leather and a small hammer. It holds until you reach a proper craftsman.

`[3.5.set.wirkung]` (im Fenster des Stücks) Flickt ein Stück, höchstens bis „Benutzt“. / EN: Mends one item, up to "Worn" at most.

`[3.5.set.wahl]` (Liste der Stücke, die es heben kann) Was flicken? / EN: Mend what?

`[3.5.set.geflickt]` {ding} ist notdürftig geflickt. / EN: {ding} is patched up for now.

`[3.5.set.nichts]` (kein Stück unter „Benutzt“) Hier gibt es nichts, was ein Reparaturset besser macht. / EN: There's nothing here a repair kit can improve.

## Borin repariert (3.5)

`[3.5.borin.antwort]` (Antwort im Gespräch, immer da) Kannst du mein Zeug flicken? / EN: Can you mend my gear?

`[3.5.borin.angebot]` (ein Stück nicht makellos) Hrmpf. Zeig her. Für {gold} Gold ist alles wie neu. / EN: Hrmph. Show me. For {gold} gold it's all good as new.

`[3.5.borin.alles]` (Knopf) Alles reparieren ({gold} Gold) / EN: Repair all ({gold} gold)

`[3.5.borin.nein]` (Knopf) Lieber nicht. / EN: Maybe not.

`[3.5.borin.fertig]` Da. Wie neu. Und jetzt pass besser drauf auf. / EN: There. Good as new. Now take better care of it.

`[3.5.borin.nichts]` (alles makellos) Hrmpf. Da ist nichts zu flicken. Komm wieder, wenn du was kaputt gemacht hast. / EN: Hrmph. Nothing to mend. Come back when you've broken something.

`[3.5.borin.gold]` (Gold reicht nicht für alles) Ohne Gold kein Hammer. Komm wieder, wenn du's hast. / EN: No gold, no hammer. Come back when you have it.

`[3.5.borin.magisch]` (ein Stück episch oder göttlich; die übrigen repariert er) Das da ist Zauberkram. Davon lass ich die Finger. / EN: That one's spellwork. I keep my hands off it.

## Weitere Wortlaute Borin (Entwurf 07.12., gilt erst nach dem Ja des Chefs)

Nach `DESIGN-STIL.md` 504 braucht jede Zeile, die der Spieler öfter hört, drei Wortlaute (Befund 07.12., Chef über Sokrates 11:28: je zwei weitere entwerfen). Der erste Wortlaut ist der oben stehende.

`[3.5.borin.angebot.2]` Zeig mal her. Hm. {gold} Gold, dann hält's wieder. / EN: Let me see. Hm. {gold} gold, and it'll hold again.

`[3.5.borin.angebot.3]` Wer hat dich so zugerichtet? Dein Zeug, mein ich. {gold} Gold. / EN: Who knocked you about like that? Your gear, I mean. {gold} gold.

`[3.5.borin.fertig.2]` Fertig. Ehrliche Arbeit. Mach sie nicht gleich wieder kaputt. / EN: Done. Honest work. Don't wreck it again straight away.

`[3.5.borin.fertig.3]` Hrmpf. Hält wieder. Länger als du, wenn du so weitermachst. / EN: Hrmph. It holds again. Longer than you will, the way you're going.

`[3.5.borin.nichts.2]` Alles heil. Was willst du dann von mir? / EN: All in one piece. So what do you want from me?

`[3.5.borin.nichts.3]` Da ist kein Kratzer, über den ich reden würde. Geh kämpfen. / EN: Not a scratch worth talking about. Go and fight something.

`[3.5.borin.gold.2]` Mein Hammer schlägt nicht umsonst. Komm mit vollem Beutel wieder. / EN: My hammer doesn't swing for free. Come back with a full purse.

`[3.5.borin.gold.3]` Hrmpf. Für Luft und gute Worte flick ich nichts. / EN: Hrmph. I don't mend for air and kind words.

`[3.5.borin.magisch.2]` Runen. Nein. Bring das zu einem, der so was versteht. / EN: Runes. No. Take that to someone who understands such things.

`[3.5.borin.magisch.3]` Das Ding summt. Ich fass nichts an, was summt. / EN: That thing hums. I don't touch anything that hums.
