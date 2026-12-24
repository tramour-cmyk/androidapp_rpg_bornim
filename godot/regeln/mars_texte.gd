# 348.7: Kampfzeilen von MARS (einst aus Skirmish.kt Msg72, Msg130, Msg301, Msg279); seit 882.1 Quelle hier, Wortlaute nur über Homer.
# Ein Text ist [de, en]; eine Zeile in mehreren Fassungen ist eine Liste davon (279).

# Msg72
const MSG72_ANNOUNCES = ["{0} kündigt an: {1}.", "{0} announces: {1}."]
const MSG72_FOEUSES = ["{0}: {1}!", "{0}: {1}!"]
const MSG72_HITS = [["{0} trifft {1}: {2} Schaden.", "{0} hits {1}: {2} damage."], ["{0} erwischt {1}: {2} Schaden.", "{0} catches {1}: {2} damage."], ["{0} landet einen Treffer bei {1}: {2} Schaden.", "{0} lands a blow on {1}: {2} damage."]]
# F10 (Chef 13.12., 12:20 und 16:57 „2 Ja“): ein Fehlangriff nennt die Reaktion des Ziels, nie „verfehlt“ oder „ins Leere“
const MSG279_FEHL_AUS = [["{1} weicht {0} aus.", "{1} dodges {0}."], ["{1} dreht sich weg, der Angriff von {0} trifft nicht.", "{1} twists away; {0}'s attack does not land."], ["{1} tritt zur Seite, {0} kommt nicht durch.", "{1} sidesteps; {0} does not get through."]]
const MSG279_FEHL_SCHILD = [["{1} fängt den Angriff von {0} mit dem Schild ab.", "{1} catches {0}'s attack on the shield."], ["Der Schild von {1} hält {0} auf.", "{1}'s shield stops {0}."], ["{0} trifft nur den Schild von {1}.", "{0} hits only {1}'s shield."]]
const MSG279_FEHL_WAFFE = [["{1} pariert den Angriff von {0}.", "{1} parries {0}'s attack."], ["{1} schlägt den Angriff von {0} zur Seite.", "{1} knocks {0}'s attack aside."], ["{0} trifft nur die Waffe von {1}.", "{0} hits only {1}'s weapon."]]
const MSG279_STREIF = [["{0} streift {1}: {2} Schaden.", "{0} grazes {1}: {2} damage."], ["Die Rüstung von {1} fängt das meiste ab, {0} macht nur {2} Schaden.", "{1}'s armour takes most of it; {0} deals only {2} damage."], ["{0} erwischt {1} nur knapp: {2} Schaden.", "{0} only just catches {1}: {2} damage."]]     # (10) [279.streif], Chef 15.12., 13:50 „68 ja.“
const MSG279_WOLFSTREIF = [["{0} reißt {1} nur an: {2} Schaden.", "{0} only tears at {1}: {2} damage."], ["Die Zähne von {0} rutschen an der Rüstung von {1} ab: {2} Schaden.", "{0}'s teeth slide off {1}'s armour: {2} damage."], ["{0} schnappt zu, die Rüstung von {1} hält das meiste: {2} Schaden.", "{0} snaps; {1}'s armour holds most of it: {2} damage."]]     # (10) [279.wolf.streif], Chef 15.12., 13:50 „68 ja.“
const MSG279_RUESTUNG = [["Die Rüstung von {1} fängt den Angriff von {0} ganz ab.", "{1}'s armour stops {0}'s attack completely."], ["{0} prallt an der Rüstung von {1} ab.", "{0} glances off {1}'s armour."], ["{0} trifft, doch die Rüstung von {1} hält.", "{0} hits, but {1}'s armour holds."]]     # (10) [279.ruestung], Chef 15.12., 13:53 „69 ja.“
const MSG279_FEHL_DECKUNG = [["{0} trifft die Deckung von {1}.", "{0} hits {1}'s cover."], ["Die Deckung von {1} hält {0} auf.", "{1}'s cover stops {0}."], ["{0} trifft nur die Deckung, {1} bleibt dahinter.", "{0} hits only the cover; {1} stays behind it."]]     # (7) Teil A: drei Varianten (Chef 15.12., 07:25), Wortlaut abgenommen: Chef 15.12., 09:01 „50 passt.“
const MSG72_WAITS = [["{0} geht in Wehr.", "{0} goes on guard."], ["{0} stellt sich in Wehr.", "{0} takes guard."], ["{0} wartet in Wehr.", "{0} waits on guard."]]     # [279.abwehr] geändert 16.12. (Chef 16.12., 08:47/08:48 👍 Nr. 5829/5830 (Goslar, Bilder 1/2 alt-neu))
# 2188.4 (Chef 07.12.: „Die Texte schreibst du selbst, ich prüfe sie“): der ganze Zug in Haltung Gegenschlag bzw. Wachschuss (kerbe.gd)
const KERBE_HALT_GEGENSCHLAG = [["{0} hält die Waffe bereit.", "{0} holds the weapon ready."], ["{0} lauert auf den Ersten, der herankommt.", "{0} waits for the first to come close."], ["{0} wartet mit gesenkter Waffe auf den Schritt des Feindes.", "{0} waits, weapon low, for the enemy's step."]]
const KERBE_HALT_WACHSCHUSS = [["{0} legt an und wartet.", "{0} takes aim and waits."], ["{0} hält den Schuss für den, der vorrückt.", "{0} holds the shot for whoever advances."], ["{0} hat den Weg vor sich im Visier.", "{0} has the path ahead in sight."]]
# 322.5 (Chef 15.12., 10:21 „60 passt.“, alle sechs Zeilen, bei Grak Axt/schlägt): Lauern und Schlag aus dem Lauern; {0} der Lauernde,
# {1} das Ziel, {2} Waffe (wen), {3} Waffe (wer), {4} Verb des Schlags (KERBE_LAUER_WORT je Art)
const KERBE_LAUERT = [["{0} lauert, {2} erhoben.", "{0} lies in wait, {2} raised."], ["{0} duckt sich ins Dunkel und wartet, {2} stoßbereit.", "{0} crouches into the dark and waits, {2} ready."], ["{0} rührt sich nicht mehr. Nur {3} zittert, bereit.", "{0} goes still. Only {3} trembles, ready."]]
const KERBE_LAUERN_SCHLAG = [["{0} schlägt aus dem Lauern zu.", "{0} strikes from hiding."], ["Kaum ist {1} heran, fährt {0} aus dem Lauern hoch.", "The moment {1} comes close, {0} surges up from hiding."], ["{0} hat gewartet. Jetzt {4} er zu.", "{0} has waited. Now he {4}."]]
const KERBE_LAUER_WORT = {"Kobold": [["den Speer", "der Speer", "stößt"], ["the spear", "the spear", "thrusts"]], "Grak": [["die Axt", "die Axt", "schlägt"], ["the axe", "the axe", "strikes"]]}
const MSG72_SWAPS = [["{0} wechselt die Reihe.", "{0} switches rows."], ["{0} tauscht die Reihe.", "{0} trades rows."], ["{0} geht in die andere Reihe.", "{0} moves to the other row."]]
const MSG72_DRAWS = ["{0} wechselt die Waffe: {1}.", "{0} switches weapons: {1}."]
const MSG72_FALLS = [["{0} fällt.", "{0} falls."], ["{0} bricht zusammen.", "{0} collapses."], ["{0} rührt sich nicht mehr.", "{0} lies still."]]
const MSG72_HEROFALLS = [["{0} bricht zusammen.", "{0} collapses."], ["{0} sinkt nieder, die Kraft ist fort.", "{0} sinks down, strength gone."], ["{0} geht zu Boden und kommt nicht mehr hoch.", "{0} goes down and does not rise."]]
const MSG72_KNOCKEDOUT = [["{0} geht zu Boden, bewusstlos.", "{0} goes down, unconscious."], ["{0} sinkt bewusstlos nieder.", "{0} sinks down, senseless."], ["{0} bricht zusammen, ohne Bewusstsein.", "{0} collapses, out cold."]]
const MSG72_GATHERS = ["{0} sammelt Kraft: +{1} Leben.", "{0} gathers strength: +{1} Life."]
const MSG72_ANSWERS = ["Verstärkung: {0} eilt herbei.", "Reinforcement: {0} comes running."]
const MSG72_BROKEN = [["{0} taumelt: {1} vereitelt.", "{0} staggers: {1} foiled."], ["{0} gerät ins Wanken: {1} vereitelt.", "{0} reels: {1} foiled."], ["{0} strauchelt: {1} vereitelt.", "{0} stumbles: {1} foiled."]]
const MSG72_WINDED = ["{0} kommt keuchend an und braucht einen Augenblick, bis die Waffe oben ist.", "{0} arrives gasping and needs a moment to get the weapon up."]
const MSG72_AUTOPILOTSTOPS = ["Automatik hält an.", "Autopilot stops."]
const MSG72_BREAKSTHROUGH = ["{0} bricht durch und stößt {1} nach hinten.", "{0} breaks through and shoves {1} back."]
const MSG72_BRACED = ["{1} stellt sich {0} vorn entgegen. Kein Durchkommen.", "{1} meets {0} at the front. No way through."]
const MSG72_COVERS = ["{0} stellt sich vor die anderen und zieht jeden Schlag auf sich.", "{0} stands before the others and draws every blow."]
const MSG72_STRIKESBACK = ["{0} weicht dem Schlag aus und schlägt zurück.", "{0} evades the blow and strikes back."]
const MSG72_STEPSBEHIND = ["{0} weicht aus und gleitet {1} in den Rücken, wo die Deckung offen ist.", "{0} dodges and slips behind {1}, where the guard is open."]
const MSG72_PRAYS = ["{0} weicht aus und murmelt ein Gebet.", "{0} dodges and murmurs a prayer."]
const MSG72_FLAMESBACK = ["{0} weicht aus und schleudert {1} einen Funkenpfeil entgegen.", "{0} dodges and hurls a spark bolt back at {1}."]     # [870.14.flamesback]
const MSG72_FLANKEMPTY = ["{0} schleicht um die Reihe, doch {1} ist nicht mehr dort.", "{0} creeps around the line, but {1} is gone."]
const MSG72_CASTS = ["{0} wirkt {1}.", "{0} casts {1}."]
const MSG72_USES = ["{0} setzt {1} ein.", "{0} uses {1}."]
const MSG72_BLESSED = ["{0} spürt Beistand.", "{0} feels a steadying hand."]     # [870.14.blessed]
const MSG72_DODGES = ["{0} entgeht dem Zauber.", "{0} escapes the spell."]
const MSG72_HEALS = ["{0} heilt {1}: +{2} Leben.", "{0} heals {1}: +{2} Life."]
const MSG72_HEALSSELF = ["{0} heilt sich: +{1} Leben.", "{0} heals: +{1} Life."]
const MSG72_DRINKS = ["{0} trinkt ({1}): +{2} Leben.", "{0} drinks a {1}: +{2} Life."]
# 2.3c Teil 2 (Homer 24.12., traenke-kampfsaetze.md; Bello 24.12., 22:37): Kampfsätze je Trankregel, {0} wer trinkt, {1} der Trank
const TRANK_TRINKT = {
	"Steinhaut": ["{0} trinkt ({1}): Die Haut wird grau und hart wie Stein.", "{0} drinks a {1}: the skin turns gray and hard as stone."],     # [k1r.trank.steinhaut.trinkt]
	"Berserkertrank": ["{0} trinkt ({1}): Das Blut kocht, und die Waffe wird leicht.", "{0} drinks a {1}: the blood boils, and the weapon grows light."],     # [k1r.trank.berserker.trinkt]
}
const TRANK_ENDET = {
	"Steinhaut": ["Die Steinhaut von {0} reißt auf und fällt ab.", "The stoneskin on {0} cracks and falls away."],     # [k1r.trank.steinhaut.endet]
	"Berserkertrank": ["Die Raserei verlässt {0}. Zurück bleibt ein Geschmack von Eisen.", "The frenzy leaves {0}. A taste of iron remains."],     # [k1r.trank.berserker.endet]
}
const MSG72_GIVES = ["{0} reicht {1} einen Trank ({2}): +{3} Leben.", "{0} hands {1} a {2}: +{3} Life."]
const MSG72_NOSP = ["Nicht genug Mana.", "Not enough mana."]     # [870.14.nosp]
const MSG72_NOTARGET = ["Kein Ziel in Sicht.", "No target in sight."]
const MSG72_NOBATTLE = ["In diesem Kampf schon genutzt.", "Already used in this battle."]     # [870.14.nobattle]
const MSG72_NOREST = ["Erst nach dem Langen Ausruhen wieder.", "Not again until a Long Rest."]     # [870.14.norest]
const MSG72_GOOD = [["{0} fängt den Schlag halb ab.", "{0} half catches the blow."], ["{0} nimmt dem Schlag die halbe Wucht.", "{0} takes half the force out of the blow."], ["{0} lenkt den Schlag halb ab.", "{0} turns the blow half aside."]]
const MSG72_EVADES = [["{0} weicht dem Schlag ganz aus.", "{0} evades the blow entirely."], ["{0} dreht sich weg, der Schlag trifft nicht.", "{0} twists away; the blow does not land."], ["{0} ist fort, bevor der Schlag ankommt.", "{0} is gone before the blow lands."]]

# Msg130
const MSG130_AT = ["(auf {0})", "(at {0})"]
const MSG130_LOSES = [["{0} verliert den Zug.", "{0} loses the turn."], ["{0} muss diesen Zug aussetzen.", "{0} must sit this turn out."], ["Für {0} ist dieser Zug verloren.", "This turn is lost for {0}."]]
const MSG130_GONE = [["Er ist verschwunden. Der nächste Pfeil kommt von irgendwo.", "He is gone. The next arrow comes from somewhere."], ["Von ihm keine Spur. Irgendwo wartet ein Pfeil.", "No trace of him. Somewhere, an arrow waits."], ["Er ist fort. Woher der nächste Pfeil kommt, weiß keiner.", "He is gone. No one knows where the next arrow will come from."]]
const MSG130_CIRCLECLOSED = [["Der Kreis schließt sich. Die Wölfe greifen gemeinsam an.", "The circle closes. The wolves strike together."], ["Der Kreis ist zu. Das Rudel greift an, alle auf einmal.", "The circle is shut. The pack attacks, all at once."], ["Ein Heulen, dann stürzt sich das ganze Rudel zugleich vor.", "A howl, and the whole pack surges in at once."]]
const MSG130_POUNCEEMPTY = [["Der Sprung geht ins Leere.", "The pounce lands on nothing."], ["{0} springt ins Leere.", "{0} leaps at empty ground."], ["{0} landet auf leerem Boden und knurrt.", "{0} lands on bare ground, growling."]]
const MSG130_POUNCEHITS = [["{0} springt {1} an. {1} geht zu Boden.", "{0} leaps at {1}. {1} goes down."], ["{0} prallt gegen {1}. {1} sinkt nieder.", "{0} slams into {1}. {1} sinks down."], ["{0} wirft sich auf {1}. {1} geht in die Knie.", "{0} throws itself at {1}. {1} is driven to the knees."]]
const MSG130_DUCKS = [["{1} duckt sich, der Pfeil zischt vorbei.", "{1} ducks; the arrow hisses past."], ["{1} duckt sich, der Pfeil pfeift über den Kopf.", "{1} ducks; the arrow whistles overhead."], ["{1} duckt sich weg, der Pfeil verfehlt.", "{1} ducks away; the arrow misses."]]
const MSG130_VENOMHITS = [["Ein Strahl Gift trifft {1}.", "A jet of venom strikes {1}."], ["Gift spritzt auf {1}.", "Venom spatters {1}."], ["{1} bekommt einen Schwall Gift ab.", "{1} takes a splash of venom."]]
const MSG130_WEBHOLDS = [["{1} hängt im Netz fest und verliert den nächsten Zug.", "{1} is caught in the web and loses the next turn."], ["Das Netz legt sich um {1}, der nächste Zug ist verloren.", "The web wraps around {1}; the next turn is lost."], ["{1} zappelt in den Fäden und verliert den nächsten Zug.", "{1} struggles in the threads and loses the next turn."]]
const MSG130_SIGN_HEAVY = [["Er reißt die Axt hinter den Kopf.", "He hauls the axe back behind his head."], ["Er hebt die Axt mit beiden Händen hoch über den Kopf.", "He lifts the axe high over his head with both hands."], ["Er holt weit aus, die Axt hinter dem Kopf.", "He winds up, the axe behind his head."]]
const MSG130_SIGN_CALL = [["Er stampft und brüllt nach seinem Rudel. Irgendwo antwortet Kreischen.", "He stamps and bellows for his pack. Somewhere, shrieks answer."], ["Er stampft auf und brüllt. Von weiter weg kreischt es zurück.", "He stamps and roars. From farther off, a shriek answers."], ["Er stampft zweimal und reißt das Maul auf. Ein Kreischen antwortet.", "He stamps twice and throws his jaws wide. A shriek answers."]]
const MSG130_SIGN_GATHER = [["Er weicht zurück und atmet schwer, die Narben glühen.", "He falls back, breathing hard, his scars aglow."], ["Er tritt zurück, die Brust hebt und senkt sich, die Narben glimmen.", "He steps back, chest heaving, his scars smoldering."], ["Er zieht sich einen Schritt zurück und schnauft, seine Narben leuchten auf.", "He backs off a step and snorts; his scars flare."]]
const MSG130_SIGN_POUNCE = [["Er duckt sich flach, die Augen auf {2}.", "He crouches low, eyes on {2}."], ["Er drückt sich an den Boden, die Augen auf {2}.", "He presses himself to the ground, eyes on {2}."], ["Er geht tief, die Hinterläufe gespannt, den Blick auf {2}.", "He sinks low, hind legs tensed, gaze on {2}."]]
const MSG130_SIGN_CIRCLE = [["Die Wölfe ziehen auseinander, einer bleibt zurück und knurrt.", "The wolves spread out; one hangs back, growling."], ["Das Rudel fächert sich auf, einer hält sich hinten und knurrt.", "The pack fans out; one keeps back, growling."], ["Die Wölfe verteilen sich, nur einer bleibt zurück, die Lefzen hochgezogen.", "The wolves scatter wide; only one stays back, lips curled."]]
const MSG130_SIGN_VENOM = [["Gift tropft von ihren Kieferklauen, sie zielt auf {2}.", "Venom drips from her fangs; she takes aim at {2}."], ["Ihre Kieferklauen glänzen nass, sie richtet sich auf {2} aus.", "Her fangs glisten wet; she turns toward {2}."], ["Ein Tropfen Gift fällt von ihren Kieferklauen. Sie wendet sich {2} zu.", "A drop of venom falls from her fangs. She turns to {2}."]]
const MSG130_SIGN_WEB = [["Sie hebt den Hinterleib, ein Faden spannt sich.", "She raises her abdomen; a thread pulls taut."], ["Ihr Hinterleib hebt sich, Spinnfäden glänzen.", "Her abdomen rises; silk glints."], ["Sie reckt den Hinterleib in die Höhe, ein Faden zittert.", "She lifts her abdomen high; a thread trembles."]]
const MSG130_SIGN_AIM = [["Die Sehne knarrt. Die Pfeilspitze sucht {2}.", "The bowstring creaks. The arrowhead seeks {2}."], ["Er spannt den Bogen und zielt auf {2}.", "He draws the bow and aims at {2}."], ["Er zieht die Sehne bis ans Ohr, die Spitze auf {2}.", "He draws the string to his ear, the point on {2}."]]
const MSG130_SIGN_SHADOW = [["Sein Blick wandert zum Dunkel hinter ihm.", "His eyes slide to the dark behind him."], ["Er tastet sich rückwärts, dem Dunkel entgegen.", "He edges backwards, toward the dark."], ["Er sucht den nächsten Schatten; einen Atemzug noch, dann ist er fort.", "He looks for the nearest shadow; one breath more and he is gone."]]
const MSG130_SIGN_BREAKTHROUGH = [["Er senkt die Schulter. Sein Blick geht an der vorderen Reihe vorbei, zu {2}.", "He lowers his shoulder. His eyes slide past the front row to {2}."], ["Er zieht den Kopf ein und starrt über die vordere Reihe hinweg auf {2}.", "He ducks his head and stares past the front row at {2}."], ["Er stemmt die Füße in den Boden, den Blick auf {2} hinter der vorderen Reihe.", "He plants his feet, eyes on {2} behind the front row."]]
const MSG130_SIGN_FLANK = [["Er löst sich aus der Reihe und schleicht seitlich auf {2} zu.", "He slips out of the line and creeps sideways toward {2}."], ["Er tritt zur Seite und pirscht sich an {2} heran.", "He steps aside and stalks toward {2}."], ["Er verlässt die Reihe und schleicht außen herum auf {2} zu.", "He leaves the line and creeps around the outside toward {2}."]]

# Msg301
const MSG301_REAIMS = [["{0} knurrt wütend und fährt ungelenk zu {1} herum.", "{0} snarls with rage and wheels clumsily round on {1}."], ["{0} faucht dem verlorenen Ziel nach und wendet sich zu spät {1} zu.", "{0} hisses after the lost mark and turns to {1} too late."], ["Verärgert sucht {0} ein neues Ziel und geht {1} hastig an.", "Annoyed, {0} casts about for a new mark and goes hastily for {1}."], ["{0} schnaubt vor Wut und kommt aus dem Tritt; jetzt muss {1} herhalten.", "{0} snorts with fury, thrown off stride; now {1} will have to do."], ["Um das Ziel betrogen, geht {0} blindlings auf {1} los.", "Cheated of the mark, {0} lunges blindly at {1}."]]

# Msg279
const MSG279_RISES = [["{0} stützt sich ab und kommt wieder hoch: Zug verloren.", "{0} pushes up and gets back to their feet: turn lost."], ["{0} atmet durch und steht wieder auf: Zug verloren.", "{0} draws a breath and stands again: turn lost."], ["{0} rappelt sich auf: Zug verloren.", "{0} scrambles up: turn lost."]]
const MSG279_WOLFHITS = [["{0} beißt {1}: {2} Schaden.", "{0} bites {1}: {2} damage."], ["{0} schnappt zu und erwischt {1}: {2} Schaden.", "{0} snaps and catches {1}: {2} damage."], ["{0} schlägt die Zähne in {1}: {2} Schaden.", "{0} sinks its teeth into {1}: {2} damage."], ["{0} reißt an {1}: {2} Schaden.", "{0} tears at {1}: {2} damage."]]
const MSG279_WOLFFEHL_AUS = [["{0} schnappt nach {1}, doch {1} weicht aus.", "{0} snaps at {1}, but {1} dodges."], ["{1} dreht sich weg, die Zähne von {0} fassen nicht.", "{1} twists away; {0}'s teeth find no hold."], ["{1} weicht dem Biss von {0} aus.", "{1} evades {0}'s bite."]]
const MSG279_WOLFFEHL_SCHILD = [["{0} beißt in den Schild von {1}.", "{0} bites into {1}'s shield."], ["Der Schild von {1} fängt den Biss von {0} ab.", "{1}'s shield catches {0}'s bite."], ["Die Zähne von {0} schlagen auf den Schild von {1}.", "{0}'s teeth crack against {1}'s shield."]]
const MSG279_WOLFFEHL_WAFFE = [["{1} wehrt den Biss von {0} mit der Waffe ab.", "{1} fends off {0}'s bite with the weapon."], ["{1} schlägt die Schnauze von {0} zur Seite.", "{1} knocks {0}'s muzzle aside."], ["{0} schnappt zu, {1} hält die Waffe dazwischen.", "{0} snaps; {1} gets the weapon in between."]]
const MSG279_WOLFFALLS = [["{0} fällt.", "{0} falls."], ["{0} jault auf und bleibt liegen.", "{0} yelps and stays down."], ["{0} sackt winselnd zusammen.", "{0} slumps, whimpering."]]
