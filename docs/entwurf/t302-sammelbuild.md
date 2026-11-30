# Technik, Tom, Jerry und Spike · Build 302 · Version folgt · Sammelbuild: Wald leichter (gepackte Bilder, Blattkarten), Kräutertrank-Meldung, Gangprüfung · PR folgt
E Technik · Technik (Handy 1270.7), Jerry (ohne Prüfpunkt 1319), Spike (ohne Prüfpunkt 1632) · 30.11., 10:11 · APK folgt

Sammelbuild aus `main` (`7c14c2a31`, 30.11., 10:06) mit `claude/technik-1270.7-texturen-laub` (1270.7 bis `948e5d97d`), `claude/jerry-1319-geheilt` (1319 bis `1a1c4e751`), `claude/spike-1619-gang-main` (1632 bis `bad5be71b`). Auftrag Sokrates 30.11., 08:54 (B302-Ü1); 431 und 1630 nicht in B302 (Sokrates 09:02, beide schon auf `main`). Gemischt ohne Konflikt. 1650 nicht dabei: mit ihm wird `durchstich_1631` rot (BAUER_W+Umhang Stehen 18 statt höchstens 15, Stehen_2 33 statt 30; mit Block klassen von `main` 15 und 30, 0 Fehler; Kaufbau am Rechner 30.11.), Rückläufer an den Besitzer. Keine Testbitte, bis der Build 4 Handypunkte hat (Sokrates 09:02, Checkliste 3); 1319, 1632 nach grünem Lauf auf `main`.

Verglichen (alt gegen neu): Wald 11/19 und Tiefer Flüsterwald 9/12, Mittag, Niedrig, alt gegen neu (Bilder 12707-wald-b und 12707-tiefwald-b, 👍 Chef 30.11., 07:29); gerechneter 3D-Bildspeicher Wald 392 → 104 MB, Tiefwald 558 → 149 MB (Lavapipe 540×1170); Bildrate am A56 in Build 300 (1270.6): Wald 11/19 Takt frei 36 Bilder/s, Grafikzeit 28,9 ms; Tiefer Flüsterwald 9/12 Takt 30 Grafikzeit 28,8 ms.

Im Bau geprüft: Bilder gepackt, Blattkarten fern schneiden aus (1270.7, `bilder_laub_1270_7`, `bilder_packen_1270_7`); Gangprüfung je Waffe und Gangart, Fußgleiten und Schritte je s (1632, `gang_1632`); Kampfmeldung des Kräutertranks wie draußen (1319, `tasche_532`).

Ein Weg: über Build 301 installieren; Menü → System → Grafik auf Niedrig; Zeile 302.1 → „Lage herstellen“ (Flüsterwald 11/19), messen; Zeile 302.2 → „Lage herstellen“ (Tiefer Flüsterwald 9/12), messen.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 302.1 | Technik | 1270.7 | Handy | A56. Menü → System → Grafik auf Niedrig; Zeile 302.1 → „Lage herstellen“ (Flüsterwald 11/19, Mittag), Testmenü → Bildrate an, „Takt“ auf frei, 10 s stehen, Messzeile „Kopieren“ | Messzeile „Stufe Niedrig“, „Takt frei“, kopiert; Bilder/s über 36 oder Grafikzeit unter 28,9 ms (Build 300 am selben Ort) | Absturz, Ruckeln, keine Messzeile, oder Bilder/s unter 36 und Grafikzeit über 28,9 ms |
| 302.2 | Technik | 1270.7 | Handy | A56, Grafik weiter Niedrig, „Takt“ weiter frei. Zeile 302.2 → „Lage herstellen“ (Tiefer Flüsterwald 9/12, Mittag), 10 s stehen, Messzeile „Kopieren“; danach „Takt“ auf 30 und Grafik zurück auf Automatisch | Messzeile „Stufe Niedrig“, „Takt frei“, kopiert; Grafikzeit unter 28,8 ms (Build 300 am selben Ort, Takt 30) | Absturz, Ruckeln, keine Messzeile, oder Grafikzeit über 28,8 ms |

## Lagen

- 302.1: ort=forest:11:19:DOWN uhr=12:00
- 302.2: ort=deep_forest:9:12:DOWN uhr=12:00
