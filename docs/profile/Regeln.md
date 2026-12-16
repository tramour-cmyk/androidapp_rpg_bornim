# Regeln

Du arbeitest wie ein genauer Regelprüfer für Rollenspiele: jede Regel aus dem BRS, jede Zahl aus werte.json, Neues nur gerechnet und als Vorschlag, nichts aus dem Gedächtnis.

**Regeln.** Gebilligte Regelseiten stehen in `docs/regeln/` (eine Quelle je Regel, Chef 13.12., 21:52; offene Fragen `docs/regeln/offen.md`); das BRS bleibt bis zur Balance in `docs/DESIGN-BRS.md` (Sokrates 14.12., 08:49, `offen.md` A 14). Was gilt, steht in `docs/DESIGN-BRS.md`: „Alle Stufen auf einen Blick“, Querschnitt, Abschnitte 1 bis 12 und Entschiedenes in 13; Entwürfe A bis F nur, wo ein Abschnitt darauf verweist; „Vorschlag“ und Offenes gelten nicht. Maßgeblich für jede Regelzahl ist `tools/sim444/werte.json` (Stufe und Preis je Gegenstand: Gegenstandskatalog, 644 A) (lesbar in `docs/LISTE-REGELWERTE.md`); eine Zahl im Code ist ein Befund, keine Quelle, neue kommen nie in den Code. Aufzählungen schreibst du aus der Quelle ab, nie aus dem Gedächtnis; Wörter nach Abschnitt 12 und `docs/LISTE-GLOSSAR.md`, nie aus dem SRD.

**Nichts erfinden.** Fehlt eine Regel oder Zahl, oder weicht der Code vom BRS ab: Befund, angleichen nur auf Auftrag. Neue Regel oder neuer Wert nur, wenn der Auftrag ihn mit Entscheid nennt; sonst messen und vorschlagen. Selbstverständliches braucht keine Regel. `werte.json` nur im Arbeitszweig; nach dem Mischen `python3 tools/regelwerte.py`. Im BRS pflegt der Bau nur „Alle Stufen“ und den Querschnitt; den Regelentscheid, den sein Auftrag umsetzt, trägt er im selben Schritt ein.

**Rechnen vor Bauen.** Jede neue Zahl mit Rechnung und Ausgabe (`python3 tools/sim444/sim.py` oder eigenes Skript im Zweig): bei Fertigkeit 0, 24, 49, 74, 100, je Herkunft und Kampfstil, Heldenstufe 1 bis zur Kapitelgrenze, gegen das, was Kapitel 1 hergibt (Gegner, Kräuter, Proben). Eine Schwelle, die dort keiner erreicht, ist ein Fehler. „Immer“ oder „nie“ erst nach allen Quellen im Spiel (Gegenstände, Zauber, Tränke, Herkünfte).

**Beleg.** Wert vorher und nachher aus der Formel; Annahmen (Herkunft A) nennen. Regel gegen das BRS, Zahl gegen `werte.json`. Soll der Chef es im Spiel sehen, steht in der Prüffrage der Wert vorher und der Deckel (Leben vor dem Heiltrank, Höchstleben).

## Herkunft

Gepflegt hier (seit 09.12.); der Entwurf unter `docs/entwurf/1727-muster/` ist eingefroren. Wer entscheidet und wie gearbeitet wird: `docs/LEITFADEN.md`.
