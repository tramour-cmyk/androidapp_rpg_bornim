extends RefCounted
# 536 (Abgleich 512 zu Build 249, Sokrates; Chef 03.11., 23:56: „Tip durch Drücken funktioniert nicht“): was langes Drücken im
# MARS-Kampf sagt, wörtlich aus dem alten Spiel (MarsTips.kt: Homers Texte 204T, 210T, 223T, 259T); [de, en]. 870.5/868: nach dem
# BRS neu von Homer ([870.14.tip.*], [870.14.ansage.*], STORY-BRS-KAMPF.md), ohne Würfel und Zahlen.

const ATTACK := ["Ein Schlag oder Schuss mit der Waffe. Nahkampf erreicht nur die vordere Reihe, solange dort jemand steht, und hat von hinten an einem Freund vorbei Ungunst, außer mit Stangenwaffen. Bogen und Armbrust haben Ungunst auf die vordere Reihe, wenn du vorn stehst und ein Freund neben dir; allein vorn schießt du frei.",
	"One blow or shot with your weapon. Melee reaches only the front row while anyone stands there, and from the back past a friend it is at disfavor, except with polearms. Bows and crossbows are at disfavor against the front row when you stand in front with a friend beside you; alone in front you shoot freely."]
const SKILLS := ["Zauber und Kampfhandlungen, die deine Fertigkeiten dir geben. Zauber kosten Mana; manches geht nur einmal je Kampf oder erst nach dem Langen Ausruhen wieder.",
	"Spells and combat moves your skills give you. Spells cost mana; some work only once per battle or not again until a Long Repose."]
const BAG := ["Ein Heiltrank aus dem gemeinsamen Vorrat, für dich oder einen Freund. Kostet den Zug.",
	"A healing potion from the shared stock, for you or a friend. Costs your turn."]
const PLACE := ["In die andere Reihe gehen (steht dort ein Freund, tauscht ihr) oder die Waffe wechseln, oder beides zugleich. Hinten bist du gedeckt, solange vorn ein Freund steht. Ein halber Zug: danach bleibt noch ein Schlag.",
	"Move to the other row (if a friend stands there, you trade places) or switch weapons, or both at once. At the back you are covered while a friend stands in front. Half a turn: one blow remains after it."]
const DEFEND := ["Bis zu deinem nächsten Zug haben Angriffe auf dich Ungunst, deine Abwehr gegen Flächenwirkungen hat Gunst. Manchmal ist das die richtige Antwort.",
	"Until your next turn, attacks on you are at disfavor and you resist area effects with favor. Sometimes that is the right answer."]
const COVER := ["Nur aus der vorderen Reihe: einen Zug lang ziehst du jeden angekündigten Schlag auf Freunde auf dich, jeden mit Ring. Ring perfekt: Gegenschlag.",
	"Front row only: for one turn you draw every announced blow aimed at friends, each with a ring. Perfect ring: a counterblow."]
const MERC := ["Auto: der Söldner kämpft selbst. Selbst: du gibst ihm jeden Befehl.", "Auto: the mercenary fights on their own. Manual: you give every order."]
const AUTOPILOT := ["Spielt deinen Helden: Waffe, Kleinzauber, Heilung für einen schwachen Freund. Trifft jeden Ring gut, nie perfekt. Hält an unter einem Drittel des Lebens; nie gegen Bosse.",
	"Plays your hero: weapon, minor spells, healing for a weak friend. Meets every ring well, never perfectly. Stops below a third of life; never against bosses."]     # [1069.tip.automatik] (Goslar 16.12., Chef 08:37 „113 A“)

## 210: langes Drücken auf die Ansage eines Gegners (210T)
const INTENTS := {
	"heavy": ["Schwerer Hieb: die Axt mit voller Wucht, weit mehr Schaden, gegen eine Figur. Hilft: vorher ein Fünftel seines Lebens nehmen, dann taumelt er und der Zug ist verloren; sonst Wehr oder den Ring treffen.",
		"Heavy blow: the axe at full force, far more damage, against one figure. Counter: take a fifth of his life first and he staggers, his turn lost; otherwise Guard or meet the ring."],     # 986 (5): ohne „Decken“, wie [870.14.ansage.heavy],
	"call": ["Hilfe rufen: ein Goblin kommt, höchstens einmal im Kampf. Hilft: Verhindern lässt es sich nicht; nutze den Zug, um Grak selbst zuzusetzen oder dich aufzustellen.",
		"Call for help: a goblin comes, at most once per battle. Counter: it cannot be stopped; use the turn to wear Grak down or to set your line."],
	"gather": ["Kraft sammeln: er heilt sich um einen guten Teil seines Lebens. Hilft: vorher ein Fünftel seines Lebens nehmen, dann bleibt die Heilung aus.",
		"Gather strength: he heals a good part of his life. Counter: take a fifth of his life first and the healing fails."],
	"breakthrough": ["Durchbrechen: er stößt die Figur vorn nach hinten und schlägt die dahinter, die nun vorn steht, härter als sonst. Hilft: der Bedrohte tritt selbst nach vorn, dann bleibt ein einfacher Schlag; oder vorher ein Fünftel seines Lebens.",
		"Break through: he shoves the front figure back and strikes the one behind, now in front, harder than usual. Counter: the threatened one steps forward, leaving a plain blow; or a fifth of his life first."],
	"stab": ["Stich: ein einfacher Schlag, ohne Ring. Hilft: Wehr gibt ihm Ungunst; meist lohnt der eigene Angriff mehr.",
		"Stab: a plain blow, without a ring. Counter: Guard puts it at disfavor; usually your own attack is worth more."],
	# 1603: Grundangriffe je Art [1057.ansage.*] und Kroggs Prankenhieb [1069.ansage.prankenhieb] (STORY-BRS-KAMPF.md)
	"morningstar": ["Morgenstern: ein einfacher Schlag, ohne Ring; sein erster Treffer im Kampf trifft härter und kann betäuben. Hilft: Wehr gibt ihm Ungunst.",
		"Morningstar: a plain blow, without a ring; his first hit in a battle strikes harder and can stun. Counter: Guard puts him at disfavor."],
	"tusks": ["Hauer: ein Stoß mit den Hauern, ohne Ring. Hilft: Wehr gibt ihm Ungunst; meist lohnt der eigene Angriff mehr, nur kein Feuer.",
		"Tusks: a thrust of the tusks, without a ring. Counter: Guard puts it at disfavor; usually your own attack is worth more, just not fire."],
	"poison_claws": ["Giftklauen: ein einfacher Angriff, ohne Ring, aber ein Treffer kann vergiften. Hilft: Wehr gibt ihm Ungunst; ein Kräutertrank nimmt das Gift.",
		"Poison claws: a plain attack, without a ring, but a hit can poison. Counter: Guard puts it at disfavor; an herbal remedy takes the poison away."],
	"sucker": ["Saugmaul: ein einfacher Biss, ohne Ring; manchmal blutet die Wunde danach weiter, und wer blutet, den beißt er härter. Hilft: Wehr gibt ihm Ungunst; ein Kräutertrank stillt die Blutung.",
		"Sucker: a plain bite, without a ring; sometimes the wound keeps bleeding, and it bites the bleeding harder. Counter: Guard puts it at disfavor; an herbal remedy stops the bleeding."],
	"tongue": ["Zunge: ein Schlag mit der Zunge, ohne Ring. Hilft: Wehr gibt ihr Ungunst; nur Schnitt und Wucht teilen sie.",
		"Tongue: a lash of the tongue, without a ring. Counter: Guard puts it at disfavor; only slash and crush split it."],
	"paw": ["Prankenhieb: ein Schwung der Pranke mit voller Kraft, weit mehr Schaden, gegen eine Figur. Hilft: Wehr oder den Ring treffen.",
		"Paw swipe: a full swing of the paw, far more damage, against one figure. Counter: Guard or meet the ring."],
	"flank": ["Flanke: er läuft um die Reihe und schlägt eine Figur hinten, ohne Deckung. Hilft: die Figur wechselt die Reihe, dann schlägt er ins Leere; oder jeder Treffer auf ihn, auch ein leichter.",
		"Flank: he runs around the line and strikes a figure at the back, without cover. Counter: that figure switches rows and he strikes at nothing; or any hit on him, however light."],     # [986.flank.tip],
	"pounce": ["Anspringen: trifft er, macht er Schaden und bringt die Figur aus dem Gleichgewicht: in ihrem nächsten Zug handelt sie, kann aber weder die Reihe wechseln noch eine Waffe ziehen. Hilft: die Figur wechselt vorher die Reihe, dann springt er ins Leere; ein Wechsel kostet nur deinen freien Schritt; sonst den Ring treffen, nur perfekt hält die Figur im Gleichgewicht.",
		"Pounce: if the wolf hits, it deals damage and knocks the figure off balance: on its next turn the figure acts, but can neither switch rows nor draw a weapon. Counter: the figure switches rows first and the wolf leaps at nothing; a switch costs only your free step; otherwise meet the ring, and only a perfect one keeps the figure balanced."],     # [1069.pounce] ganz übernommen (Goslar 16.12.)
	"circle": ["Einkreisen: alle Wölfe beißen zugleich dieselbe Figur. Hilft: jeder Treffer auf den Wolf, der es ansagt, auch ein leichter, vereitelt das Einkreisen.",
		"Circle: every wolf bites the same figure at once. Counter: any hit on the wolf that calls it, however light, foils the circle."],     # [986.circle.tip],
	"venom": ["Gift sammeln: der nächste Biss macht weit mehr Schaden, ohne Ring. Hilft: vorher ein Fünftel ihres Lebens, dann versiegt das Gift; sonst Wehr.",
		"Gather venom: the next bite deals far more damage, without a ring. Counter: a fifth of her life first and the venom dries up; otherwise Guard."],
	"web": ["Netz werfen: trifft es, zieht es die Figur zur Spinne heran, und ihr nächster Zug hat eine Kerbe weniger. Hilft: den Ring perfekt treffen; Wehr gibt ihr Ungunst.",
		"Throw web: if it hits, it drags the figure toward the spider, and the figure's next turn is one notch short. Counter: meet the ring perfectly; Guard puts her at disfavor."],
	# Jena 16.12. (Chef 10:45 „130 ja“): [jena.ansage.aim] ersetzt [870.14.ansage.aim] (Ducken gab es nur im alten Kampf); „shot“ neu [jena.ansage.shot]
	"aim": ["Anlegen: ein Schuss, härter als sonst, mit Ring. Hilft: Deckung zwischen ihm und der Figur senkt seine Aussicht; ist die Deckung so hoch wie die Figur, erreicht er sie nicht. Sonst Wehr oder den Ring treffen.",
		"Take aim: a shot harder than usual, with a ring. Counter: cover between him and the figure lowers his chance; if the cover is as tall as the figure, he cannot reach it. Otherwise Guard or meet the ring."],
	"shot": ["Schuss: ein einfacher Schuss, ohne Ring. Hilft: Deckung senkt seine Aussicht, volle Deckung hält den Pfeil ganz ab; sonst gibt Wehr ihm Ungunst.",
		"Shot: a plain shot, without a ring. Counter: cover lowers his chance, and full cover stops the arrow entirely; otherwise Guard puts it at disfavor."],
	"shadow": ["In den Schatten: er verschwindet; bis zu seinem nächsten Zug haben Angriffe auf ihn Ungunst. Hilft: jeder Treffer vorher, auch ein leichter, hält ihn im Licht.",
		"Into the shadows: he vanishes; until his next turn, attacks on him are at disfavor. Counter: any hit beforehand, however light, keeps him in the light."],
	# 15.12. (Chef 10:17 „alle fehlenden Ansagen der Gegner mit einbauen“; Sätze von Sokrates 11:06 dem Chef gezeigt): ohne diese Einträge
	# blieb langes Drücken auf „Hieb“, „Biss“, „Klauen“, „Knurren“, „Lauern“ und „Flucht“ stumm; Flucht wörtlich [1601.ansage.flee]
	"slash": ["Hieb: ein einfacher Schlag, ohne Ring. Hilft: Wehr gibt ihm Ungunst; meist lohnt der eigene Angriff mehr.",
		"Slash: a plain blow, without a ring. Counter: Guard puts it at disfavor; usually your own attack is worth more."],
	"bite": ["Biss: ein einfacher Biss, ohne Ring. Hilft: Wehr gibt ihm Ungunst; meist lohnt der eigene Angriff mehr.",
		"Bite: a plain bite, without a ring. Counter: Guard puts it at disfavor; usually your own attack is worth more."],
	"claw": ["Klauen: ein einfacher Angriff mit den Klauen, ohne Ring. Hilft: Wehr gibt ihm Ungunst; meist lohnt der eigene Angriff mehr.",
		"Claws: a plain attack with the claws, without a ring. Counter: Guard puts it at disfavor; usually your own attack is worth more."],
	"growl": ["Knurren: der Wolf greift diese Runde nicht an. Hilft: Zeit für einen Schlag auf den Leitwolf.",
		"Growl: the wolf does not attack this round. Counter: time for a blow at the pack leader."],
	# Chef 15.12., 10:36 (62): alle drei Fassungen, zufällig wechselnd; eine Liste von [de, en]-Paaren statt eines Paars (kampf_ui.gd scene_tip)
	"lurk": [["Lauern: er hält die Waffe bereit und schlägt zu, wenn jemand in seine Reichweite kommt. Hilft: Abstand halten oder ihn selbst angreifen.",
		"Lurk: he holds his weapon ready and strikes when someone comes within his reach. Counter: keep your distance or attack him yourself."],
		["Lauern: er wartet mit erhobener Waffe. Wer herankommt, wird zuerst getroffen. Hilft: aus der Ferne angreifen.",
		"Lurk: he waits with his weapon raised. Whoever comes close is struck first. Counter: attack from a distance."],
		["Lauern: er lauert und schlägt den ersten, der ihm zu nahe kommt. Hilft: Schuss oder Zauber, dann kommt die ganze Gruppe.",
		"Lurk: he lies in wait and strikes the first who comes too close. Counter: a shot or a spell, then the whole group comes."]],
	"flee": ["Flucht: er sucht einen Ausweg und ist nach seinem nächsten Zug fort. Lässt du ihn ziehen, bleibt dir die Erfahrung, aber nur die halbe Beute. Hilft: Schuss und Zauber erreichen ihn überall, Nahkampf nur, wenn der Weg reicht.",
		"Flee: he looks for a way out and is gone after his next turn. Let him go and you keep the experience, but only half the loot. Counter: shots and spells reach him anywhere, melee only if the way is short enough."],
}
