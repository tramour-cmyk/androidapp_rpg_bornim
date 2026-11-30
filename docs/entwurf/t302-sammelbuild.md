# Technik, Tom, Jerry und Spike · Build 302 · Version folgt · Sammelbuild: Wald leichter (gepackte Bilder, Blattkarten), Kräutertrank-Meldung, Gangprüfung, Kroggs Prankenhieb · [PR #223](https://github.com/tramour-cmyk/androidapp_rpg_bornim/pull/223)
E Technik · Technik (Handy 1270.7), Figur (Film 2024), Jerry (ohne Prüfpunkt 1319), Spike (ohne Prüfpunkt 1632) · 30.11., 10:25 · APK folgt

Gegengelesen: Holger (Prüfer) 30.11., 10:22 (B302, „ja“ an a03d54a89: je Zeile Messzeile, Takt-Weg und Grenzen am Code geprüft, nicht prüfbar 0 von 2).

Gegengelesen: Wolfgang (Prüfer) 30.11., 16:17 (B302-Ü27, „ja“ an 5a3afb2ec4: 302.3 als Film, aus dem Wegsatz, Lage raus, Kopf Figur (Film 2024), handypunkte() 2, art_weg_befunde leer; Prankenhieb „paw“ in figur.gd 3592 und Probe KROGG in probe.gd auf claude/selma-2024-prankenhieb; 302.1, 302.2 unverändert; nicht prüfbar 0 von 3).

Sammelbuild aus `main` (`7c14c2a31`, 30.11., 10:06) mit `claude/technik-1270.7-texturen-laub` (1270.7 bis `948e5d97d`), `claude/jerry-1319-geheilt` (1319 bis `1a1c4e751`), `claude/spike-1619-gang-main` (1632 bis `bad5be71b`). Auftrag Sokrates 30.11., 08:54 (B302-Ü1); 431 und 1630 nicht in B302 (Sokrates 09:02, beide schon auf `main`). Gemischt ohne Konflikt. 1650 nicht dabei: mit ihm wird `durchstich_1631` rot (BAUER_W+Umhang Stehen 18 statt höchstens 15, Stehen_2 33 statt 30; mit Block klassen von `main` 15 und 30, 0 Fehler; Kaufbau am Rechner 30.11.), Rückläufer an den Besitzer. Keine Testbitte, bis der Build 4 Handypunkte hat (Sokrates 09:02, Checkliste 3); 1319, 1632 nach grünem Lauf auf `main`. Nachtrag 30.11., 15:25 (B302-Ü21, Chef 26.11., 14:00 „Dann A“): `claude/selma-2024-prankenhieb` (2024 bis `b7ab9d737`) und `main` von 15:00, ohne Konflikt.

Verglichen (alt gegen neu): Wald 11/19 und Tiefer Flüsterwald 9/12, Mittag, Niedrig, alt gegen neu (Bilder 12707-wald-b und 12707-tiefwald-b, 👍 Chef 30.11., 07:29); gerechneter 3D-Bildspeicher Wald 392 → 104 MB, Tiefwald 558 → 149 MB (Lavapipe 540×1170); Messzeile am A56 in Build 300 (1270.6, Chef 18.11., 22:54–23:10, Niedrig): Wald 11/19 Takt frei 36 Bilder/s, Grafikzeit 28,9 ms; Tiefer Flüsterwald 9/12 Takt 30, Grafikzeit 28,8 ms. Darum misst 302.1 unter Takt frei und 302.2 unter Takt 30, je wie der Vergleichswert.

Im Bau geprüft: Bilder gepackt, Blattkarten fern schneiden aus (1270.7, `bilder_laub_1270_7`, `bilder_packen_1270_7`); Gangprüfung je Waffe und Gangart, Fußgleiten und Schritte je s (1632, `gang_1632`); Kampfmeldung des Kräutertranks wie draußen (1319, `tasche_532`).

Ein Weg: über Build 301 installieren; Menü → System → Grafik auf Niedrig; Testmenü → „Bildrate“ an; Zeile 302.1 → „Lage herstellen“ (Flüsterwald 11/19), „Takt“ auf frei, ablesen; Zeile 302.2 → „Lage herstellen“ (Tiefer Flüsterwald 9/12), „Takt“ auf 30, ablesen.

Als Film auf Telegram: 302.3 (Kroggs Prankenhieb). Handypunkte: 2 (302.1, 302.2), keine Testbitte.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 302.1 | Technik | 1270.7 | Handy | A56. Menü → System → Grafik auf Niedrig; Testmenü → „Bildrate“ an; Zeile 302.1 → „Lage herstellen“ (Flüsterwald 11/19, Mittag); Testmenü → „Takt“ einmal antippen, bis dort „frei“ steht (reihum frei, 60, 40, 30; das Spiel startet mit 30); 10 s stehen, dann in der Messzeile über der Welt ablesen: Zeile 1 „Bilder/s …“, Zeile 3 „Grafikzeit … ms“, Zeile 4 „Stufe Niedrig, …, Takt frei“; beide Zahlen in die Antwort | Zeile 4 zeigt „Stufe Niedrig“ und „Takt frei“, und Bilder/s mindestens 37 oder Grafikzeit höchstens 28,8 ms (Build 300 am selben Ort, Takt frei: 36 Bilder/s, 28,9 ms) | Absturz, Ruckeln, keine Messzeile, Zeile 4 nicht „Stufe Niedrig“ oder nicht „Takt frei“, oder Bilder/s höchstens 36 und Grafikzeit mindestens 28,9 ms |
| 302.2 | Technik | 1270.7 | Handy | A56, Grafik weiter Niedrig, „Bildrate“ weiter an. Zeile 302.2 → „Lage herstellen“ (Tiefer Flüsterwald 9/12, Mittag); Testmenü → „Takt“ dreimal antippen, bis dort „30“ steht (frei → 60 → 40 → 30); 10 s stehen, dann in der Messzeile ablesen: Zeile 3 „Grafikzeit … ms“, Zeile 4 „Stufe Niedrig, …, Takt 30“; die Zahl in die Antwort; danach Grafik zurück auf Automatisch | Zeile 4 zeigt „Stufe Niedrig“ und „Takt 30“, und Grafikzeit höchstens 28,7 ms (Build 300 am selben Ort, Takt 30: 28,8 ms) | Absturz, Ruckeln, keine Messzeile, Zeile 4 nicht „Stufe Niedrig“ oder nicht „Takt 30“, oder Grafikzeit mindestens 28,8 ms |
| 302.3 | Figur | 2024 | Film | Film vom Stand `claude/build-302`, alle Stufen: Probekampf gegen Krogg (Lage probe=KROGG, Prankenhieb erzwungen wie test_gegnerzug „paw“), zweimal: einmal Ring getroffen, einmal verfehlt; Link folgt | Krogg holt mit der freien linken Pranke aus und schlägt damit zu, der Morgenstern bleibt in der rechten Faust; verfehlt: der Held zuckt im Augenblick, in dem die Pranke ankommt | Krogg schlägt mit dem Morgenstern, der Morgenstern löst sich aus der Faust, oder der Held zuckt erst nach dem Aufschlag |

## Lagen

- 302.1: ort=forest:11:19:DOWN uhr=12:00
- 302.2: ort=deep_forest:9:12:DOWN uhr=12:00
