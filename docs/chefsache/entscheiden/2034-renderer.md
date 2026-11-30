# 2034 · Probe Signatur an MakeHuman-Stücken mit richtigem Renderer einmal neu laufen lassen?
Sokrates · 30.11., 09:52 · E Figuren · Obergrenze B (6. „steckt fest“), Laufanforderung Bettina 09:16
Kurz: Ursache der flachen Probebilder gefunden: die Bühne lief im Ersatz-Renderer, nicht wie am Handy.
Beim Chef, weil: Obergrenze A/B

Geprüft an: Zweig claude/figur-2034-abzug, Messung bd2943f8c (rot), Behebung 87d2294ef, Messausgabe docs/entwurf/2034-mess.txt

**Frage:** Bisher sahen Helm, Robe und Stiefel in der Probe hell und flach aus, ohne die Toon-Stufen unserer Signatur (dein Wort 25.11., 20:04). Die Fachkraft hat jetzt gemessen, warum: Die Bilderbühne fiel ohne Grafiktreiber auf den Ersatz-Renderer zurück, und dort hellt die Umgebung die Schattenseite fast ganz auf. Im Renderer des Handys stimmt es. Soll sie die Probe einmal neu im richtigen Renderer laufen lassen?

**Votum:** „2034 A“: Prüfer prüft die Behebung; bei Ja genau ein Lauf 5, Bild alt gegen neu an dich.

**Berührt:** jede Bildprobe, die am Rechner im Ersatz-Renderer lief (Fund, wird geprüft).

**Begründung:** Erstmals ist die Ursache gemessen statt vermutet; Spiel-Shader und Kampfort sind unverändert und nicht schuld.

**Sachverhalt:**
- Weiße Prüfkugel im Schatten: Ersatz-Renderer 0,982 statt Soll 0,588; Renderer wie am Handy 0,591, drei Stufen (Bettina 09:16, Messausgabe 2034-mess.txt).
- Ohne Umgebung stimmen beide Renderer überein; der Fehler sitzt nur in der Umgebung des Ersatz-Renderers.
- Behebung 87d2294ef: die Bühne bricht ab, wenn sie nicht im Handy-Renderer läuft.
- Kosten 24,07 $ plus diese Sitzung, Deckel 50 $.

**Auswertung:**
- **A (Empfehlung):** Prüfer, dann ein Lauf 5; danach Bild an dich, der Abzug der 243 Stücke erst nach deinem Wort.
- **B:** 2034 anhalten, bis die anderen Figurenarbeiten fertig sind.
- **Stärkstes Gegenargument gegen A:** sechsmal festgesteckt. Entkräftet: diesmal mit gemessener Ursache und Behebung, Lauf durch den Deckel begrenzt.

**Folgerungen:** A: Prüfer prüft, bei Ja starten Sokrates oder Alter Ego den Lauf (Chef 08:40), Bild an dich. Fund Renderer an Werkzeug.

Antwort: …
