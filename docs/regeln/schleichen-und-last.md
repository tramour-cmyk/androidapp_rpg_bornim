# Schleichen, Last, Tempo, Erholung und Tragkraft

**Ort:** Diese Regeln standen bisher im Projektplan und sind am 13.12. nach `docs/regeln/` übernommen (Thread Christian; Sokrates 13.12., 22:50: „Übernimm dort den Chef-Wortlaut aus dem Plan wörtlich mit Datum, ohne etwas umzuformulieren.“). Der Wortlaut ist unverändert aus dem Plan kopiert; im Plan steht nur noch ein Verweis. Ersetzt ein späteres Chefwort einen Satz, wird der alte Satz als „ersetzt durch …“ markiert, nicht umformuliert (Chef 13.12., 21:52). Offene Fragen: `docs/regeln/offen.md`. Das BRS dazu: `docs/DESIGN-BRS.md`.

## 1. Schleichen, Spähen, Truhen, Rüstungssperre (Plan 2.8)

Schleichen mit Schleichtaste und Hinterhalt, Bosse wachsamer (E 55, E 47); Spähen durch Verweilen findet Fallen, Kräuter, Truhen, Wahrnehmung verstärkt (E 57, E 83), dann entschärfen; Truhen mit Dietrich, Truhen in Häusern der Leute zu (E 55, E 46); schwere Rüstung sperrt Schleichen, Metall sperrt Evokation, Illusion, Beschwörung (E 33, E 80) *(Der Teil „Metall sperrt Evokation, Illusion, Beschwörung“ ist laut Plan „nicht abgenommen (Chef 04.12.)“, siehe `offen.md` A 17.)*; kein Stehlen, kein Barde (E 30, E 31).

## 1a. Chefworte 16.12. zum Schleichen (Thread Ingelheim, noch keine entschiedene Regel, Fragen 133–136, 139 offen)

- 09:16: „dass ich trotzdem was sehe und der Gegner mich nicht sieht, weil ich gut versteckt bin. Und nicht, dass ich dann abgedunkelt irgendwas nicht erkennen kann.“
- 10:19 (über Sokrates): Klang Herzschlag, wenn es knapp wird, abgenommen.
- 11:15: „gibt es eine Fähigkeit Schleichen? … wenn so ein Orkstämmiger rumschleicht, ist das was anderes, als wenn es ein Halbling ist … vom Volk und von Statur ausgehend und dann von der Fähigkeit … wenn ich im Dunkeln sehen kann, weil mein Volk das kann … dann ist das super. Wenn ich im Dunkeln nichts sehe, dann sehe ich halt auch nichts. Und es gibt vielleicht Gegner, die im Dunkeln besser sehen als ich.“ Bodenring: „den finde ich ganz katastrophal. Also das geht mal definitiv nicht.“
- 11:24: „Ganz entscheidend ist nämlich genau das Sichtfeld des Gegners … wenn es bisher nicht berücksichtigt wird, sondern nur ein Annäherungssensor … dann greift es definitiv zu kurz.“
- 11:25: Leuchtfunke vorschicken „Strecke X … 5 Meter. Oder nach links oder nach rechts, um Gegner in die Irre zu führen oder abzulenken … Oder halt um was zu sehen.“ (Vorgang 1638)
- 11:26: „Die Gefahr, dass ein Volk übermächtig wird, sehe ich nicht … wenn ich halt ein Volk nehme, das klein ist und Nachtsicht hat, dann ist das ja meine Wahl.“

## 1b. Chefwort 28.12., 18:43, zur Schleichtaste

„Also die Schleichtaste ist super, aber wenn ich andere Aktionen ausführen kann, da muss ich das schon auch noch können, wie pflücken. Es nützt nichts, wenn da mein Schleichen unterbrochen ist. … Die Renntaste gibt es eh nicht mehr, die haben wir abgeschafft, dachte ich. … Also, wenn dann nur Schleichen, und die muss zusätzlich da sein, wenn ich die Fähigkeit habe. Die muss immer da sein, neben den ansonsten einzublendenden Aktionsknopf. … es braucht eine feste Position aus meiner Sicht.“ Wer die Taste hat (Chef 28.12., 20:10): „Alle Helden können schleifen verbessern.“, berichtigt: „Schleichen....“ Also jeder Held (`schleichen.gd` `hat`), und jeder wird durch Üben besser (1c). *(Ersetzt: „durch gelungenes Anschleichen mit Sieg“, durch Chef 28.12., 22:40.)*

## 1c. Wie Schleichen geübt wird (Chef 28.12., 22:40, und 02.01., 18:00)

Chef 28.12., 22:40: „Ja, unbemerktes Herankommen zählt, Fehlschlag auch ein wenig“. Chef 02.01., 18:00 (Daumen 454514521, K1-160): schon in Kapitel 1; wer unbemerkt bis direkt neben einen Gegner schleicht, hat sofort so viel geübt wie beim gelungenen Anschleichen, auch ohne Kampf; je Gegner einmal, bis er neu erscheint.

- **Gelungen** (`werte.json` `schleichen.uebung`): Er geht geduckt und unbemerkt auf ein Nachbarfeld des Gegners oder eines seiner Begleiter (nicht schräg), oder er greift unbemerkt aus dem Schleichen an. Das zählt sofort, gleich wie ein Kampf ausgeht.
- **Bemerkt** (`uebung_bemerkt`): Ein Gegner entdeckt den Schleichenden. Ein bloßes Aufhorchen zählt nicht.
- **Je Gegner einmal:** Was zuerst kommt, gilt. Der Angriff danach oder ein späteres Entdecken übt nicht noch einmal (`spiel.gd` `schleichen_geuebt`, `streuner.gd` `geuebt`).
- **Zählt ohne Angriff nicht:** sich erst neben dem Gegner zu ducken; Bosse (wachsam); und solange der Gegner ihn gar nicht entdecken kann (am Schutzort, kurz nach Kampf oder Flucht, auf seinem Heimweg, wenn er selbst flieht).
- **Bewährungsprobe** (bei 24 und 49): unverändert nur mit einem Sieg nach gelungenem Anschleichen.

## 2. Last macht laut (Plan 2.8, Chef 10.12., 07:32)

Chef 10.12., 07:32 im Chat, zu Laufen unter Last Fassung B: „… finde ich insofern gut, als das dann zum Beispiel Anschleichen oder so, was ja eine Fähigkeit, glaube ich, mal irgendwann werden soll, auch unmöglich macht, weil ich halt so laut bin.“): Wer über seiner Grenze trägt, keucht hörbar (4.4 „Laufen unter Last“); Schleichen unter Last soll damit unmöglich sein. Offen, mit dem Schleichen zu bauen.

## 3. Erholung und Tragkraft (Plan 2.9)

Kurze Erholung 2 h, Langes Ausruhen 9 h (E 26); Tragkraft mit Nimmersatt-Beutel, darüber langsamer (E 41). · Dazu (NW 10, Chef 04.12., 10:50): Kraft bestimmt die Tragkraft; wer mehr trägt, wird langsamer, aufnehmen kann er trotzdem.

## 4. Rennen und Gehen unter Last (Plan 4.1, Chef 10.12., 07:33)

**Last entschieden:** Chef 10.12., 07:33 im Chat (über Sokrates, angehängt): „Also bei Last nehmen wir B und über den Zwerg möchte ich noch mal kurz jetzt mit dir sprechen.“ `tragkraft.gang` steht auf „schwer“; das Keuchen wechselt die Aufnahme, der Abstand schwankt, nach vier Zügen eine längere Pause (Zahlen `werte.json`).

## 5. Tempo je Volk: Zwerg und Halbling (Plan 4.1, Chef 10.12., 07:33)

**Zwerg entschieden:** Chef 10.12., 07:33 im Chat: „der ist halt nun mal kleiner, der Zwerg. Das heißt, der hat kleinere Schritte. Das heißt halt auch, er ist grundsätzlich mal nicht so schnell. Der Halbling sollte theoretisch dann auch nicht so schnell sein wie ein Mensch.“ und 07:38 zu B und C an Sokrates: „Kannst du entscheiden.“; Sokrates: B, `gang_volk.DWARF.wahl` = „gemach“ (Tempo unterwegs mal 0,8, Gehen und Rennen; 5,1 statt 6,4 Schritte je Sekunde). Kein Ausgleich vorerst (Sokrates).
