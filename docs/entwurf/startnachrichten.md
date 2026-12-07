# Startnachrichten für die nächsten Sitzungen (Sokrates, 07.12.)

Kopieren, wenn die Sitzung dran ist. Nicht vorher starten.

## 1. Raum und Flucht — erst, wenn Kampf auf `main` ist

```
Auftrag: Regelseite „Raum und Flucht“ (PROJEKTPLAN.md 2.3, Block „Raum, Flucht, Kamera“, Reihe Schritt 1; Chef 07.12.).

Lies zuerst: PROJEKTPLAN.md 2.3 Block „Raum, Flucht, Kamera“; DESIGN-GEGNER.md 11a; DESIGN-GLUT.md (Kerben, Regeln 2, 3, 4, 13, 18); DESIGN-KAMPF.md 315–363; DESIGN-AKTIONSPUNKTE.md 389–410; LISTE-IDEEN.md „Handgemenge“ (Rückzug mit Option); docs/entwurf/2188-regelseite.md; docs/vorgang/2188.4.md; tools/sim444/werte.json (rand_m, start_je_platz); godot/regeln/ebene.gd (im_rand, flucht).

Liefere docs/entwurf/raum-flucht.md, nur Doku, kein Code:
1. Rechnung in der Arena 14 × 10 m (bleibt): Platz hinter Held und Gefährten je Eröffnung (normal, Überfall, wir überraschen), Weg zum nächsten Rand, Züge dafür mit den Kerben-Schritten (6/3/0 plus 3 je Kerbe, 0,7 m), Folgen für das Tempo (Runde Wolfsrudel 14,6 s).
2. Regeln für Zurückweichen als freies Gehen nach hinten, Sackgasse (keine Flucht, Warnung vor dem Bestätigen), Rand als Vieleck mit Lücken als Ausgänge, Hindernisse in der Fläche; je Regel, welche alte Regel sie ersetzt (Fundstelle).
3. Höchstens fünf Fragen an den Chef, je mit Rat und Begründung (Spielerfreundlichkeit, Taktik, Aufwand). Kurz.

Eigener Zweig; nach main nur mit Wort des Chefs. Zahlen nur belegt (Datei:Zeile oder Befehl mit Ausgabe). Fund außerhalb: melden, nicht beheben.
```

## 2. Leute am Markt — erst, wenn Testbuild 309 abgenommen und der Marktplatz auf `main` ist

```
Auftrag: Leute mit Tätigkeit am Marktplatz (PROJEKTPLAN.md 4.3 „Marktplatz überarbeiten“, Chef 06.12., 22:43).

Wer was tut, steht fest (LISTE-IDEEN.md „Dorfbewohner mit Tätigkeit“, Homer): Händler am Stand, Junge mit Reifen, zwei Frauen am Brunnen im Gespräch; mehr nicht in Kapitel 1.

Lies zuerst: PROJEKTPLAN.md 4.3 mit Stand 07.12.; docs/entwurf/4.3-markt/OFFEN.md; den Tagesablauf der Dorfbewohner im Code (heute nur Ort und Umkreis zum Schlendern).

Vorgehen:
1. Je Tätigkeit: welche Bewegung aus den gekauften Packs (Kaufrepo, nur mit Lizenz für kommerzielle Nutzung), wer, wo, zu welcher Tageszeit. Als kurze Liste an den Chef, erst nach seinem Ja bauen.
2. Bauen, Bild oder Film je Tätigkeit an den Chef, dann Prüfliste und Testbuild.

Eigener Zweig; nach main nur mit Wort des Chefs und grünem Test. Keine Spieltexte erfinden. Fund außerhalb: melden, nicht beheben.
```
