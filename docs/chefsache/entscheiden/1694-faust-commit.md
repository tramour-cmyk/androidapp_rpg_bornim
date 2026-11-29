# 1694 · Feste Faust (1694 D): Darf Gerda den Bau auf ihrem Zweig eintragen, obwohl drei fremde Kerntests rot sind, damit das Bild für dich entsteht?
Sokrates · 29.11., 23:12 · E Figuren · 7. „steckt fest“ der Fachkraft Figur (Gerda) 22:29
Kurz: Faust D ist gebaut und gemessen, aber die Commit-Prüfung hält an wegen drei roter Tests aus anderen Vorgängen; ohne Commit kein Bildlauf; Votum A, auf dem Zweig eintragen und Bild machen.
Beim Chef, weil: Obergrenze A/B

Geprüft an: Zweig claude/figur-1694-faust, Commit dccecd46f (Bau als Patch docs/entwurf/1694-faust-d.patch, 241 Zeilen); Kosten der Sitzung 7,84 $ (get_session 23:10)

**Frage:** Du hast 1694 D gewählt (29.11., 17:40): feste Faust je Griffart, Waffe an festem Haltepunkt, Probe Langschwert und Großaxt, Bild in Spielkamera, Deckel 10 $. Gerda hat es gebaut und gemessen. Eintragen (Commit) darf sie nur, wenn alle Kerntests grün sind; drei sind rot, alle aus anderen Vorgängen. Ohne Eintrag läuft kein Bildlauf, also bekommst du kein Bild. Soll sie auf ihrem Zweig trotzdem eintragen dürfen, nur für diesen einen Bildlauf?

**Votum:** „1694 A“: ja, nur auf dem Zweig, ein Bildlauf, Bild an dich; nach main erst nach deinem Wort am Bild.

**Berührt:** 1694 (Figur), Commit-Prüfung (Werkzeug), Tests abstand_567, waffe_948, held_kampf_403 (je ihr Vorgang).

**Begründung:** Zwei der roten Tests sind auch am alten Stand rot (abstand_567 Wolfsdeckung, waffe_948), der dritte (held_kampf_403) braucht Kampfort-Daten, die am Rechner nicht gebaut sind. Keiner misst die Hand im Stehen.

**Sachverhalt:**
- Messung gezeichnetes Netz, 400 Fälle (50 Körper × Waffen × Stehen/Gehen), drei Läufe (Gerda 22:29, docs/vorgang/archiv/1694.md):
- alt: Großaxt in keinem Fall in der Hand (rechte Faust 19 cm unter dem Stielende, linke 35 cm neben dem Schaft).
- neu: Großaxt beide Hände umschlossen (Handfläche −0,5 cm), aber Fingerglieder bis 1,6 cm im Holz oder 1 cm Luft; Langschwert 20 von 200 genau, sonst Grundglieder 0,5–1,3 cm Luft.
- Fund nebenbei: im Gehen hinkt die Waffe der Hand 2–4 cm nach, alt wie neu.
- Ausgegeben: Vorgang 101,55 $ gesamt; dieser Versuch 7,84 $ von 10 $.

**Auswertung:**
- **A (Empfehlung):** auf dem Zweig eintragen, ein Bildlauf, Bild an dich; Rest im Deckel 2,16 $, an der Grenze Halt.
- **B:** erst die drei fremden Tests reparieren lassen, dann eintragen; eigene Vorgänge, Kosten offen, Bild später.
- **C:** 1694 hier beenden, Patch bleibt liegen.
- **Stärkstes Gegenargument gegen A:** Die Regel „nur mit grünen Tests eintragen“ schützt vor Fehlern, die man sonst übersieht. Entkräftet: Eintrag nur auf dem Zweig, nicht in main; die drei roten Tests sind ohne Gerdas Bau ebenso rot; main bleibt bis zu deinem Wort unberührt.

**Folgerungen:** A: Sokrates gibt Gerdas Nachfolger den Auftrag (Patch anwenden, Commit auf dem Zweig, ein Bildlauf, Bild an dich). B: Disponent legt Vorgänge für die drei Tests an. C: Sokrates schließt 1694.

Antwort: …
