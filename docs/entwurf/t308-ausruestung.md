# Ausrüstung · Build 308 · Version folgt · Testbuild Tragkraft, Abnutzung, Reparatur (2.9, 3.5)
E Ausrüstung · Ausrüstung (Handy 2.9, 3.5) · 07.12., 13:42 · [APK bornim-0.348.685-build-308.apk (Lauf rot an bekannten Tests)](https://github.com/tramour-cmyk/androidapp_rpg_bornim/actions/runs/47835136533/artifacts/16073753890)

Rot, bekannt, nicht melden: biss_1284, biss_2071, wolf_mess_438, wege_15894; dreh_1072 und tod_ragdoll_1215 (zuständig Kampf)

Gegengelesen: Chef 07.12., 14:47 (Fragen 308.1 bis 308.8 im Chat vorgelegt, „Klingt gut, bitte so machen“); einen Prüfer gibt es nicht (CLAUDE.md 8).

Testbuild aus `claude/build-308` (Stand `claude/ausruestung-tragkraft`). Tragkraft: Grenze 25 + 5 × Kraft, Nimmersatt-Beutel +25, darüber langsamer. Abnutzung nur am Ende eines echten Kampfs (nicht im Probekampf). Borin flickt alles außer Magischem, das Reparaturset (Thessa, 10 Gold) hebt ein Stück um 25, höchstens bis 50. Die Warnung nach dem Kampf steht bis zum Einbau ins Siegfenster (Kampf) im Textkasten.

Ein Weg: über Build 307 installieren; im Reiter „Test“ je Zeile → „Lage herstellen“. Fehlt Gold: Reiter „Test“ → „Gold“.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 308.1 | Ausrüstung | 2.9 | Handy | Zeile 308.1 → „Lage herstellen“ (viele Vorräte); Tasche öffnen, dann ein Stück gehen | Die Tasche zeigt die Last über der Grenze (erste Zahl größer); der Held geht deutlich langsamer als sonst | Keine Last zu sehen, oder er geht so schnell wie immer |
| 308.2 | Ausrüstung | 2.9, 3.5 | Handy | Zeile 308.2 → „Lage herstellen“ (vor Grimmzahn, unsterblich); Grimmzahn besiegen, dann die Tasche öffnen | Nach dem Kampf ein Satz zum Fund; in der Tasche der Nimmersatt-Beutel in Blau (Selten); die Grenze ist um 25 höher | Kein Beutel, oder die Grenze bleibt gleich |
| 308.3 | Ausrüstung | 3.5 | Handy | Zeile 308.3 → „Lage herstellen“ (alles Angelegte knapp über „Beschädigt“); einen Kampf im Wald gewinnen, dann die Tasche öffnen | Nach dem Sieg je Stück: „… ist beschädigt. Lass es bald reparieren.“; in der Tasche gelber Balken am Bild, „Beschädigt“ | Kein Satz, oder Balken und Wort fehlen |
| 308.4 | Ausrüstung | 3.5 | Handy | Zeile 308.4 → „Lage herstellen“ (alles Angelegte knapp vor kaputt); einen Kampf im Wald gewinnen | Nach dem Sieg je Stück: „… hält nicht mehr lange. Ist es defekt, wirkt es nicht mehr.“ | Kein Satz, oder der Satz von 308.3 |
| 308.5 | Ausrüstung | 3.5 | Handy | Zeile 308.5 → „Lage herstellen“ (alles Angelegte defekt); Tasche öffnen, dann einen Kampf im Wald | Bilder grau mit rotem Balken, „Defekt“; im Kampf hält und trifft der Held spürbar schlechter | Bilder farbig, oder der Kampf läuft wie mit heilen Stücken |
| 308.6 | Ausrüstung | 3.5 | Handy | Zeile 308.6 → „Lage herstellen“ (vor dem Gasthaus, alles beschädigt); hinein und zu Borin, „Kannst du mein Zeug flicken?“, erst ein Stück, dann „Alles reparieren“ | Borin nennt den Preis; die Liste zeigt Bild, Name, Zustand, Preis; das Gold sinkt um den Preis, das Stück ist wieder „Makellos“; Borin sagt einen Satz dazu | Gold bleibt, Stück bleibt beschädigt, oder die Liste hängt |
| 308.7 | Ausrüstung | 3.5 | Handy | Wie 308.6, nur mit so wenig Gold, dass nichts reicht (vorher Gold ausgeben oder ohne „Gold“) | Zeilen grau, nicht antippbar; „‹ Abbrechen“, Borin sagt, ohne Gold flickt er nicht | Etwas wird ohne Gold geflickt |
| 308.8 | Ausrüstung | 3.5 | Handy | Zeile 308.8 → „Lage herstellen“ (vor Thessas Laden, alles beschädigt); hinein, ein Reparaturset kaufen, Tasche → Set → „Benutzen“, ein Stück wählen | „… ist notdürftig geflickt.“; das Stück steht auf „Benutzt“, das Set ist weg | Kein Set im Laden, das Stück bleibt „Beschädigt“, oder das Set bleibt |

## Lagen

- 308.1: station=Garrick vorraete
- 308.2: station=Grimmzahn vorraete unsterblich
- 308.3: station=Garrick zustand=50
- 308.4: station=Garrick zustand=10
- 308.5: station=Garrick zustand=0
- 308.6: ort=village:6:6:UP zustand=30
- 308.7: ort=village:6:6:UP zustand=30
- 308.8: ort=village:28:6:UP zustand=30

## Ergebnis

Chef 07.12., 17:21:
- 308.1 ✓
- 308.2 ✓
- 308.3 ✓
- 308.4 ✓ (Rückfrage im Chat: Balken zeigte nur die Stufe; daraus der Zustandsbalken nach Punkten, am Bild abgenommen 17:13, kommt in den nächsten Testbuild)
- 308.5 ✓
- 308.6 ✓
- 308.7 ✓
- 308.8 ✓
