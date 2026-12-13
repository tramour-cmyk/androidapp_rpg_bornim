# Vorlage: Der Weg mit Lagen (Emil, 13.12., 10:20)

Gebaut wurde nichts. Alle Zahlen sind Messungen an vorhandenen Ständen (gebaut mit OPENBLAS_CORETYPE=Haswell, OPENBLAS_NUM_THREADS=1): „durch“, Summe über 43 Bewegungen, Zwergin kräftig als Wanderin (Kapuze, Kettenhemd, Umhang, Rückenschild). „alt“ = alter Weg, „fe“ = Doras Bindung.

## Was die Zahlen sagen

| Paar | alt | alt, Hemd und Hose ausgeblendet | fe | fe, Hemd und Hose ausgeblendet |
|---|---|---|---|---|
| Hemd/Hose gegen Kette | 3023 (46 %) | 0 | 3939 (53 %) | 0 |
| Kette gegen Umhang | 1558 (23 %) | 2252 (57 %) | 1666 (22 %) | 2429 (66 %) |
| Kette gegen sich selbst | 811 | 895 | 390 | 375 |
| alle übrigen Paare | 1246 | 774 | 1434 | 890 |
| **Summe** | **6638** | **3921 (−41 %)** | **7429** | **3694 (−50 %)** |

1. Der größte Posten ist eine enge Lage unter einer engen Lage (Hemd und Hose unter der Kette). Ihn entfernt Ausblenden ganz. Die Summe fällt aber nur um 41 bis 50 %, weil ein Teil der Ecken danach gegen den Umhang zählt (Kette gegen Umhang steigt um rund 700).
2. Danach ist Kette gegen Umhang der Hauptposten (57 bis 66 %). Beide Stücke sind sichtbar, Ausblenden geht dort nicht. Mit Armen in Ruhe fällt dieses Paar am Menschen (Wache, normal) von 2210 auf 384, an der Zwergin kräftig nur von 1558 auf 1001. Am Menschen ist es also der Arm, an der Zwergin zum größeren Teil der Rumpf.
3. Mit ausgeblendetem Hemd liegt fe an dieser Figur unter alt (3694 gegen 3921). Das ist eine Figur, kein Beleg für alle.

## Der Weg

Feste Reihenfolge Haut, Hemd und Hose, Rüstung, Kapuze, Umhang. Eine Regel: Jede Lage wird gegen die Hülle der Lagen darunter gebaut, nicht jede für sich gegen die Haut.
- **Nicht zeichnen:** Flächen einer unteren Lage, die eine enge obere Lage in Ruhe deckt, fallen weg, als Daten je unteres Stück und oberen Platz. Für die Haut gibt es das schon (Leib-Deckung, held_klassen.py), für Kleid unter Kleid nur unter dem Umhang (Kleid_CHEST_unter_CLOAK).
- **Mitführen:** Lose Lagen (Umhang, Kapuze) werden an die Hülle darunter gebunden, mit Mindestabstand, statt an die nächste Haut. Für den Arm bleibt Frage C (Schlitze oder bewegtes Tuch). Dieser Teil ist **nicht gemessen**, er ist eine Vermutung.

## Kosten (Schätzung, nicht belegt)

Am Handy keine Rechenzeit, eher weniger Dreiecke. Im Bau mehr Teilnetze je Stück und Platz. Als Probe an den vier Figuren der Gegenprobe: Nicht-Zeichnen etwa 30 bis 60 $, Mitführen des Umhangs etwa 50 bis 100 $; die volle Matrix danach etwa 40 $ Messzeit.

## Risiken

1. **Das Maß wird blind:** Ausgeblendete Flächen zählen nicht mehr, die Zahl fällt von selbst. Ohne ein zweites Maß für Löcher (Haut oder Leere, wo ein Stück fehlt) wäre das eine Schwächung des Tests. Das Loch-Maß gehört in denselben Schritt.
2. **Löcher in Bewegung:** Was in Ruhe verdeckt ist, kann in der Bewegung frei werden (Ärmelrand, Saum der Kette). Die Messung oben blendet Hemd und Hose ganz aus, ist also die Obergrenze; die sichtbaren Ränder bleiben und können weiter stechen.
3. **Die Hälfte bleibt:** Ohne den Teil Mitführen und ohne Entscheidung zu Frage C bleiben rund 3700 bis 3900, davon rund 60 % Kette gegen Umhang.
4. **Regel 8 je Figur** kann weiter reißen, weil die Bindung am Volk Durchstiche umverteilt. Darum zuerst an den Figuren der Gegenprobe messen.
5. **Nicht erfasst:** Kette gegen sich selbst (375 bis 895) und an der Wache Hose gegen Stiefel (713) und Haut gegen Kette (720). Dafür bringen Lagen nichts.

## Belegbild

tafel_kleid_gegen_kleid.jpg, Zwergin kräftig, links alt, rechts Bindung (Probe af), oben Seite, unten vorn. Zu sehen: heller Hemdärmel sticht am Ellbogen durch die Kette (beide), braune Flecken von der Hose am Saum der Kette (beide, unten), rechts oben stößt die weiße Schulter der Kette durch den Umhang.

Geprüft an: selbst angesehen, Einzelbilder. Messbild im Prüflicht ohne Lichtquelle der Szene; es belegt Durchstiche und ist keine Vorlage zu Signatur oder Düsternis. Das Gesicht wirkt männlich und kahl; nicht untersucht, Fund.

Protokolle: docs/entwurf/emil/logs/alt1 und fe1, wanderer_DWARF_w, _ka (Arme in Ruhe), _kweg (Hemd und Hose ausgeblendet); Auszählung skripte/klassen.py.
