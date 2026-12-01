# 1720 Übergabe (Tanja, Technik, 02.12., 00:30)

Stand: Halt nach Sokrates 00:28 (1720-Ü16): a/b/c ist Aussehen, der Chef entscheidet am Bild. Kein Lauf gestartet, nichts weiter gebaut.

- Zweig `claude/fenja-1720-vordergrund`, Spitze fd5cef4eec (main 9c447d7e67 gemischt in ee0131aa43).
- Test `godot/tests/vordergrund_1720.gd`: Bodenpunkte über die ganze Bildfläche 540x1170, Nebel 0/1/2 getrennt, Herde ruht (kampf=false je Bild), 7 Stellen mit bild_2127. Schalter `--sicht=aus`, `--licht=mittag`, `--loch=aus`, `--vorn=A|B` (kombinierbar). Nie `--nebel=`: startet den Bildlauf spiel.gd 505c (Held läuft zu den Ausgängen).
- Behoben: gebiet.gd Typfehler Array[Plane] (2b3b5cca56), Schalterkollision (6002eefd77).
- Lokales Bild mit Messpunkten und Tabelle: `lokal/1720-punkte-<stelle>.webp`, `lokal/1720-tabelle.md`, `lokal/protokoll.txt` (an c85f6f015f; Prüfer Ingolf 00:12: Punkte und Ursachen stimmen, nein nur wegen B in dorf_12_12).
- Ursache je Stelle: Wald, Tiefwald, dorf_blatt Vordergrund; bild_2127 Dachkante, vom Nebel nach Weltlage schwarz gemalt; Höhle Krogg Licht (Frage, nicht behoben); Höhle 10/9 Licht und Felswand; Dorf 12/12 nicht rot.
- B zuletzt (7e769c865a, toon.gdshader `vorn_r` 3 m): nur was den Boden nahe am Helden verdeckt. Vergleich alt | B 6002eefd77 | B 3 m: `lokal/1720-B-zwischen-kamera-held.webp`. Entscheid des Chefs offen: (a) 3 m, Wald rot; (b) B nur, wo der Nebel den Verdecker schwarz malt (Nebeltextur in toon); (c) alte B (vor 7e769c865a).
- Danach: Bild an den Prüfer, nach seinem Ja genau ein Lauf godot.yml bilder=1720 (Schritt „Vordergrund (1720)“ steht).
- Lokal messen: `tools/godot/bau_am_rechner.py --cache --laden`, Vulkan lavapipe (`apt-get install mesa-vulkan-drivers`), Aufruf im Kopf des Tests; Punkte zeichnen mit `tools/godot/vordergrund_punkte_1720.py`. Kerntest ohne Bau (frische Arbeitskopie): mit Kaufmodellen sind wege_15894 und wolf_mess_438 rot wie auf main.
- Kosten: get_session nach Neustart der Sitzung 2,48 $ (ohne die Zeit davor); Deckel 15 $.
