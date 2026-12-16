# Fehleranalyse Treffer, Hieb, Biss: sechs Schritte

Wer prüft, warum etwas nicht trifft, geht diese Schritte der Reihe nach und überspringt keinen.
Anlass: Chef 16.12., 14:50 „… kannst du dir da jetzt mal selbst eine Schritt-für-Schritt-Anleitung schreiben, … bitte nicht in dein Gedächtnis und nicht sonst wohin, weil da liest das eh nicht, sondern wie mache ich eine richtige Fehleranalyse, wie stelle ich fest, warum irgendwas nicht trifft. … Und das ist das 100. Mal, seitdem wir zusammenarbeiten.“ Angelegt auf Wunsch Sokrates 16.12.

1. **Eingangswerte gegen das Modell prüfen, immer zuerst.** Daten (`form_je_art`, `hoehe_je_art`, Reichweite) gegen das Modellnetz messen. Ein Seitenbild je Figur mit rot eingezeichnetem Ziel und 1-m-Maßstab. Plausibilität mit gesundem Verstand prüfen. Feste Zahlen im Code (`figur.gd` `TIER_DICKE`) sind verdächtig. Lehre vom 16.12.: Drei Analysen haben die Werte nicht geprüft, das Grimmzahn-Ziel war ein Rückenschlauch.
2. **Die Rechnung der Ebene nachrechnen**, mit Formel und Fundstelle, in der Fläche und mit Höhe.
3. **Die ganze Bahn der Bewegung messen**, jedes Bild, und die Aufschlagzeit gegen die Kontaktzeit vergleichen.
4. **Je Fall genau eine Ursache:** Wert, Rechnung oder Bewegung, mit Beleg. Widersprüche zu früheren Analysen auflösen und die Repo-Historie durchsuchen.
5. **Zeigen:** seitlich, auf Hüfthöhe, etwa 3 m Ausschnitt, Waffe, Schlag und Ziel zugleich, Aufschlag verlangsamt, vorher und nachher mit gleicher Kamera. Vorher ein Einzelbild selbst prüfen. Unterschiede unter etwa 20 cm mit Zahlen statt Film zeigen.
6. **Lösung in dieser Reihenfolge:** Werte (in die Daten), dann Rechnung, dann Bewegung (Kaufrepo, Kauf nur mit Chefwort). Alle Arten prüfen, kein Flicken.
