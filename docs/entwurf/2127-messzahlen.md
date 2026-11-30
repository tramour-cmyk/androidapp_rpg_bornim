# 2127 Messzahlen (Katja, Technik, 30.11.)

Messlauf 1 (`PROBE=2127`, zählt als Probelauf, weil der Test Bildpunkte liest; 1129 A 3b) an `origin/main` d9a5eacae4 plus Test
`godot/tests/dunkel_2127.gd` (Fassung vor den Korrekturen), am Rechner: Compatibility (opengl3, llvmpipe) und mobile (Vulkan, lavapipe),
540x1170, Godot 4.7.2.

Gültig sind je Reihe die Einträge 2 bis 7 (Grundfarbe 0,01 / 0,02 / 0,035 / 0,05 / 0,07 / 0,1 linear). Eintrag 1 (0) und 8 (0,15) lagen
außerhalb des Bilds (Kamera 12 m hoch, nur 5,5 m breit) und zeigen Bildrand. Die Zeile „Renderer“ in der mobile-Hälfte sagt fälschlich
gl_compatibility (Projekteinstellung, nicht der laufende Renderer); laut Godot-Kopfzeile lief „Vulkan … Forward Mobile“.
Ungültig auch: hdr2d (Rücklesen linear), belichtung4 in mobile (Glühen über allem), erste Höhlenmessung in mobile (Fackel noch nicht da).

Kern (Tag, Mittag, Spiellicht):

| Renderer | Material | 0,01 | 0,02 | 0,035 | 0,05 | 0,07 | 0,1 |
|---|---|---|---|---|---|---|---|
| Compatibility | Toon R | 0 | 0 | 0 | 0 | 0 | 10 |
| Compatibility | Standard R | 7 | 34 | 56 | 69 | 84 | 100 |
| mobile | Toon R | 19 | 40 | 52 | 63 | 72 | 82 |
| mobile | Standard R | 0 | 0 | 10 | 20 | 28 | 33 |

Roh:

```
OpenGL API 4.5 (Core Profile) Mesa 25.2.8-0ubuntu0.24.04.5 - Compatibility - Using Device: Mesa - llvmpipe (LLVM 20.1.2, 256 bits)
ERROR: Condition "status < 0" is true. Returning: ERR_CANT_OPEN
DUNKEL2127 Renderer gl_compatibility, llvmpipe (LLVM 20.1.2, 256 bits)
DUNKEL2127 gl_compatibility tag spiel toon R: [0, 0, 0, 0, 0, 0, 10, 10]  FEHLER 0.010→0, 0.020→0, 0.035→0, 0.050→0, 0.070→0, 0.100=0.150
DUNKEL2127 gl_compatibility tag spiel toon G: [0, 0, 0, 0, 0, 0, 8, 8]  FEHLER 0.010→0, 0.020→0, 0.035→0, 0.050→0, 0.070→0, 0.100=0.150
DUNKEL2127 gl_compatibility tag spiel toon B: [0, 0, 0, 0, 0, 0, 7, 6]  FEHLER 0.010→0, 0.020→0, 0.035→0, 0.050→0, 0.070→0
DUNKEL2127 gl_compatibility tag spiel standard R: [6, 7, 34, 56, 69, 84, 100, 97]  gut
DUNKEL2127 gl_compatibility tag spiel standard G: [4, 5, 33, 55, 68, 83, 97, 94]  gut
DUNKEL2127 gl_compatibility tag spiel standard B: [2, 3, 30, 52, 64, 78, 91, 88]  gut
DUNKEL2127 gl_compatibility tag debanding toon R: [0, 0, 0, 0, 0, 0, 10, 10]
DUNKEL2127 gl_compatibility tag debanding toon G: [0, 0, 0, 0, 0, 0, 8, 8]
DUNKEL2127 gl_compatibility tag debanding toon B: [0, 0, 0, 0, 0, 0, 7, 6]
DUNKEL2127 gl_compatibility tag debanding standard R: [6, 7, 34, 56, 69, 84, 100, 97]
DUNKEL2127 gl_compatibility tag debanding standard G: [4, 5, 33, 55, 68, 83, 97, 94]
DUNKEL2127 gl_compatibility tag debanding standard B: [2, 3, 30, 52, 64, 78, 91, 88]
ERROR: Condition "format != FORMAT_RGB8 && format != FORMAT_RGBA8" is true.
DUNKEL2127 gl_compatibility tag hdr2d toon R: [0, 0, 0, 0, 0, 0, 11, 11]
DUNKEL2127 gl_compatibility tag hdr2d toon G: [0, 0, 0, 0, 0, 0, 9, 9]
DUNKEL2127 gl_compatibility tag hdr2d toon B: [0, 0, 0, 0, 0, 0, 7, 7]
DUNKEL2127 gl_compatibility tag hdr2d standard R: [7, 7, 35, 55, 69, 84, 100, 98]
DUNKEL2127 gl_compatibility tag hdr2d standard G: [6, 6, 33, 54, 67, 82, 97, 94]
DUNKEL2127 gl_compatibility tag hdr2d standard B: [4, 4, 31, 52, 65, 79, 91, 88]
DUNKEL2127 gl_compatibility tag neutral toon R: [0, 0, 0, 0, 0, 0, 7, 7]
DUNKEL2127 gl_compatibility tag neutral toon G: [0, 0, 0, 0, 0, 0, 6, 6]
DUNKEL2127 gl_compatibility tag neutral toon B: [0, 0, 0, 0, 0, 0, 5, 5]
DUNKEL2127 gl_compatibility tag neutral standard R: [5, 5, 25, 47, 62, 81, 99, 97]
DUNKEL2127 gl_compatibility tag neutral standard G: [3, 3, 24, 45, 61, 79, 95, 93]
DUNKEL2127 gl_compatibility tag neutral standard B: [2, 2, 22, 42, 57, 74, 90, 87]
DUNKEL2127 gl_compatibility tag linear toon R: [0, 0, 0, 0, 0, 0, 8, 8]
DUNKEL2127 gl_compatibility tag linear toon G: [0, 0, 0, 0, 0, 0, 7, 6]
DUNKEL2127 gl_compatibility tag linear toon B: [0, 0, 0, 0, 0, 0, 6, 5]
DUNKEL2127 gl_compatibility tag linear standard R: [5, 6, 30, 50, 60, 71, 82, 80]
DUNKEL2127 gl_compatibility tag linear standard G: [4, 4, 29, 49, 59, 70, 79, 77]
DUNKEL2127 gl_compatibility tag linear standard B: [2, 2, 26, 46, 56, 66, 75, 73]
DUNKEL2127 gl_compatibility tag belichtung4 toon R: [0, 0, 0, 0, 0, 0, 10, 10]
DUNKEL2127 gl_compatibility tag belichtung4 toon G: [0, 0, 0, 0, 0, 0, 7, 6]
DUNKEL2127 gl_compatibility tag belichtung4 toon B: [0, 0, 0, 0, 0, 0, 1, 1]
DUNKEL2127 gl_compatibility tag belichtung4 standard R: [6, 7, 26, 43, 55, 66, 80, 78]
DUNKEL2127 gl_compatibility tag belichtung4 standard G: [4, 5, 22, 40, 53, 64, 76, 73]
DUNKEL2127 gl_compatibility tag belichtung4 standard B: [0, 0, 15, 33, 47, 59, 69, 66]
DUNKEL2127 gl_compatibility hoehle spiel toon R: [0, 0, 0, 0, 0, 0, 4, 3]  FEHLER 0.010→0, 0.020→0, 0.035→0, 0.050→0, 0.070→0
DUNKEL2127 gl_compatibility hoehle spiel toon G: [0, 0, 0, 0, 0, 0, 1, 0]  FEHLER 0.010→0, 0.020→0, 0.035→0, 0.050→0, 0.070→0, 0.150→0
DUNKEL2127 gl_compatibility hoehle spiel toon B: [0, 0, 0, 0, 0, 0, 0, 0]  FEHLER 0.010→0, 0.020→0, 0.035→0, 0.050→0, 0.070→0, 0.100→0, 0.150→0
DUNKEL2127 gl_compatibility hoehle spiel standard R: [17, 19, 44, 68, 84, 95, 100, 93]  gut
DUNKEL2127 gl_compatibility hoehle spiel standard G: [8, 8, 26, 45, 57, 66, 71, 66]  FEHLER 0.000=0.010
DUNKEL2127 gl_compatibility hoehle spiel standard B: [0, 0, 6, 17, 24, 30, 32, 31]  FEHLER 0.010→0
DUNKEL2127 gl_compatibility hoehle debanding toon R: [0, 0, 0, 0, 0, 0, 4, 3]
DUNKEL2127 gl_compatibility hoehle debanding toon G: [0, 0, 0, 0, 0, 0, 1, 0]
DUNKEL2127 gl_compatibility hoehle debanding toon B: [0, 0, 0, 0, 0, 0, 0, 0]
DUNKEL2127 gl_compatibility hoehle debanding standard R: [17, 19, 44, 68, 84, 95, 100, 93]
DUNKEL2127 gl_compatibility hoehle debanding standard G: [8, 8, 26, 45, 57, 66, 71, 66]
DUNKEL2127 gl_compatibility hoehle debanding standard B: [0, 0, 6, 17, 24, 30, 32, 31]
ERROR: Condition "format != FORMAT_RGB8 && format != FORMAT_RGBA8" is true.
DUNKEL2127 gl_compatibility hoehle hdr2d toon R: [0, 0, 0, 0, 0, 0, 4, 3]
DUNKEL2127 gl_compatibility hoehle hdr2d toon G: [0, 0, 0, 0, 0, 0, 1, 0]
DUNKEL2127 gl_compatibility hoehle hdr2d toon B: [0, 0, 0, 0, 0, 0, 0, 0]
DUNKEL2127 gl_compatibility hoehle hdr2d standard R: [18, 20, 43, 68, 84, 95, 100, 93]
DUNKEL2127 gl_compatibility hoehle hdr2d standard G: [8, 9, 27, 45, 57, 66, 71, 66]
DUNKEL2127 gl_compatibility hoehle hdr2d standard B: [0, 0, 7, 17, 24, 30, 33, 30]
DUNKEL2127 gl_compatibility hoehle neutral toon R: [0, 0, 0, 0, 0, 0, 4, 3]
DUNKEL2127 gl_compatibility hoehle neutral toon G: [0, 0, 0, 0, 0, 0, 1, 0]
DUNKEL2127 gl_compatibility hoehle neutral toon B: [0, 0, 0, 0, 0, 0, 0, 0]
DUNKEL2127 gl_compatibility hoehle neutral standard R: [18, 20, 45, 71, 87, 98, 104, 96]
DUNKEL2127 gl_compatibility hoehle neutral standard G: [8, 9, 27, 46, 59, 68, 73, 69]
DUNKEL2127 gl_compatibility hoehle neutral standard B: [0, 0, 6, 17, 25, 31, 33, 32]
DUNKEL2127 gl_compatibility hoehle linear toon R: [0, 0, 0, 0, 0, 0, 3, 2]
DUNKEL2127 gl_compatibility hoehle linear toon G: [0, 0, 0, 0, 0, 0, 0, 0]
DUNKEL2127 gl_compatibility hoehle linear toon B: [0, 0, 0, 0, 0, 0, 0, 0]
DUNKEL2127 gl_compatibility hoehle linear standard R: [15, 16, 36, 55, 67, 74, 78, 73]
DUNKEL2127 gl_compatibility hoehle linear standard G: [6, 7, 22, 38, 46, 53, 56, 53]
DUNKEL2127 gl_compatibility hoehle linear standard B: [0, 0, 5, 14, 20, 26, 27, 26]
DUNKEL2127 gl_compatibility hoehle belichtung4 toon R: [0, 0, 0, 0, 0, 0, 4, 3]
DUNKEL2127 gl_compatibility hoehle belichtung4 toon G: [0, 0, 0, 0, 0, 0, 0, 0]
DUNKEL2127 gl_compatibility hoehle belichtung4 toon B: [0, 0, 0, 0, 0, 0, 0, 0]
DUNKEL2127 gl_compatibility hoehle belichtung4 standard R: [17, 19, 42, 67, 83, 94, 99, 92]
DUNKEL2127 gl_compatibility hoehle belichtung4 standard G: [7, 8, 26, 44, 55, 65, 69, 64]
DUNKEL2127 gl_compatibility hoehle belichtung4 standard B: [0, 0, 4, 14, 20, 25, 28, 25]
DUNKEL2127 ERGEBNIS 84 Faelle, 37 Fehler (gl_compatibility)
Vulkan 1.4.318 - Forward Mobile - Using Device #0: Unknown - llvmpipe (LLVM 20.1.2, 256 bits)
ERROR: Condition "status < 0" is true. Returning: ERR_CANT_OPEN
DUNKEL2127 Renderer gl_compatibility, llvmpipe (LLVM 20.1.2, 256 bits)
DUNKEL2127 gl_compatibility tag spiel toon R: [18, 19, 40, 52, 63, 72, 82, 79]  gut
DUNKEL2127 gl_compatibility tag spiel toon G: [19, 19, 40, 52, 59, 71, 79, 77]  FEHLER 0.000=0.010
DUNKEL2127 gl_compatibility tag spiel toon B: [19, 19, 34, 46, 56, 64, 75, 72]  FEHLER 0.000=0.010
DUNKEL2127 gl_compatibility tag spiel standard R: [0, 0, 0, 10, 20, 28, 33, 32]  FEHLER 0.010→0, 0.020→0
DUNKEL2127 gl_compatibility tag spiel standard G: [0, 0, 10, 10, 20, 28, 39, 37]  FEHLER 0.010→0, 0.020=0.035
DUNKEL2127 gl_compatibility tag spiel standard B: [0, 0, 10, 20, 28, 40, 44, 43]  FEHLER 0.010→0
DUNKEL2127 gl_compatibility tag debanding toon R: [18, 19, 40, 52, 63, 72, 82, 79]
DUNKEL2127 gl_compatibility tag debanding toon G: [19, 19, 40, 52, 59, 71, 79, 77]
DUNKEL2127 gl_compatibility tag debanding toon B: [19, 19, 34, 46, 56, 64, 75, 72]
DUNKEL2127 gl_compatibility tag debanding standard R: [0, 0, 0, 10, 20, 28, 33, 32]
DUNKEL2127 gl_compatibility tag debanding standard G: [0, 0, 10, 10, 20, 28, 39, 37]
DUNKEL2127 gl_compatibility tag debanding standard B: [0, 0, 10, 20, 28, 40, 44, 43]
ERROR: Condition "format != FORMAT_RGB8 && format != FORMAT_RGBA8" is true.
DUNKEL2127 gl_compatibility tag hdr2d toon R: [2, 2, 6, 9, 12, 17, 22, 21]
DUNKEL2127 gl_compatibility tag hdr2d toon G: [2, 2, 5, 8, 11, 16, 21, 20]
DUNKEL2127 gl_compatibility tag hdr2d toon B: [1, 1, 4, 7, 10, 13, 18, 18]
DUNKEL2127 gl_compatibility tag hdr2d standard R: [2, 2, 5, 8, 11, 15, 20, 20]
DUNKEL2127 gl_compatibility tag hdr2d standard G: [1, 2, 4, 8, 10, 14, 19, 18]
DUNKEL2127 gl_compatibility tag hdr2d standard B: [1, 1, 3, 7, 9, 12, 16, 15]
DUNKEL2127 gl_compatibility tag neutral toon R: [14, 14, 29, 42, 55, 66, 79, 76]
DUNKEL2127 gl_compatibility tag neutral toon G: [14, 15, 29, 42, 51, 64, 76, 73]
DUNKEL2127 gl_compatibility tag neutral toon B: [14, 15, 25, 36, 47, 57, 70, 68]
DUNKEL2127 gl_compatibility tag neutral standard R: [0, 0, 0, 8, 15, 20, 25, 24]
DUNKEL2127 gl_compatibility tag neutral standard G: [0, 0, 8, 8, 15, 20, 28, 27]
DUNKEL2127 gl_compatibility tag neutral standard B: [0, 0, 8, 15, 20, 29, 34, 33]
DUNKEL2127 gl_compatibility tag linear toon R: [16, 16, 34, 47, 55, 62, 68, 66]
DUNKEL2127 gl_compatibility tag linear toon G: [16, 16, 34, 47, 52, 61, 67, 65]
DUNKEL2127 gl_compatibility tag linear toon B: [16, 16, 29, 42, 49, 56, 64, 62]
DUNKEL2127 gl_compatibility tag linear standard R: [0, 0, 0, 9, 17, 24, 28, 28]
DUNKEL2127 gl_compatibility tag linear standard G: [0, 0, 9, 9, 17, 24, 33, 32]
DUNKEL2127 gl_compatibility tag linear standard B: [0, 0, 9, 17, 24, 34, 39, 38]
DUNKEL2127 gl_compatibility tag belichtung4 toon R: [192, 200, 221, 221, 222, 221, 207, 200]
DUNKEL2127 gl_compatibility tag belichtung4 toon G: [172, 181, 200, 198, 199, 200, 194, 187]
DUNKEL2127 gl_compatibility tag belichtung4 toon B: [171, 180, 197, 196, 197, 198, 192, 185]
DUNKEL2127 gl_compatibility tag belichtung4 standard R: [172, 181, 199, 197, 198, 198, 191, 185]
DUNKEL2127 gl_compatibility tag belichtung4 standard G: [168, 177, 196, 194, 195, 195, 188, 180]
DUNKEL2127 gl_compatibility tag belichtung4 standard B: [187, 196, 216, 215, 216, 215, 202, 195]
DUNKEL2127 gl_compatibility hoehle spiel toon R: [6, 6, 22, 37, 46, 53, 54, 50]  FEHLER 0.000=0.010
DUNKEL2127 gl_compatibility hoehle spiel toon G: [6, 6, 19, 34, 42, 47, 50, 45]  FEHLER 0.000=0.010
DUNKEL2127 gl_compatibility hoehle spiel toon B: [0, 0, 7, 19, 22, 26, 29, 28]  FEHLER 0.010→0
DUNKEL2127 gl_compatibility hoehle spiel standard R: [0, 0, 0, 0, 0, 0, 6, 6]  FEHLER 0.010→0, 0.020→0, 0.035→0, 0.050→0, 0.070→0, 0.100=0.150
DUNKEL2127 gl_compatibility hoehle spiel standard G: [0, 0, 0, 0, 0, 7, 6, 6]  FEHLER 0.010→0, 0.020→0, 0.035→0, 0.050→0, 0.100=0.150
DUNKEL2127 gl_compatibility hoehle spiel standard B: [0, 0, 0, 0, 7, 7, 12, 11]  FEHLER 0.010→0, 0.020→0, 0.035→0, 0.050=0.070
DUNKEL2127 gl_compatibility hoehle debanding toon R: [6, 7, 23, 37, 46, 53, 54, 50]
DUNKEL2127 gl_compatibility hoehle debanding toon G: [6, 7, 19, 34, 42, 47, 50, 45]
DUNKEL2127 gl_compatibility hoehle debanding toon B: [0, 0, 7, 18, 22, 27, 29, 28]
DUNKEL2127 gl_compatibility hoehle debanding standard R: [24, 25, 46, 70, 85, 95, 99, 93]
DUNKEL2127 gl_compatibility hoehle debanding standard G: [13, 13, 31, 47, 58, 68, 70, 66]
DUNKEL2127 gl_compatibility hoehle debanding standard B: [0, 0, 7, 18, 26, 30, 33, 31]
ERROR: Condition "format != FORMAT_RGB8 && format != FORMAT_RGBA8" is true.
DUNKEL2127 gl_compatibility hoehle hdr2d toon R: [0, 0, 2, 5, 8, 10, 11, 9]
DUNKEL2127 gl_compatibility hoehle hdr2d toon G: [0, 0, 2, 4, 6, 7, 8, 7]
DUNKEL2127 gl_compatibility hoehle hdr2d toon B: [0, 0, 0, 1, 2, 3, 3, 3]
DUNKEL2127 gl_compatibility hoehle hdr2d standard R: [2, 2, 7, 17, 25, 32, 37, 33]
DUNKEL2127 gl_compatibility hoehle hdr2d standard G: [1, 1, 3, 7, 11, 15, 17, 15]
DUNKEL2127 gl_compatibility hoehle hdr2d standard B: [0, 0, 1, 2, 2, 3, 4, 4]
DUNKEL2127 gl_compatibility hoehle neutral toon R: [6, 7, 23, 38, 48, 54, 56, 51]
DUNKEL2127 gl_compatibility hoehle neutral toon G: [7, 7, 19, 35, 43, 49, 51, 47]
DUNKEL2127 gl_compatibility hoehle neutral toon B: [0, 0, 7, 19, 23, 27, 30, 29]
DUNKEL2127 gl_compatibility hoehle neutral standard R: [25, 25, 48, 72, 87, 98, 103, 97]
DUNKEL2127 gl_compatibility hoehle neutral standard G: [13, 14, 32, 49, 60, 69, 73, 69]
DUNKEL2127 gl_compatibility hoehle neutral standard B: [0, 0, 7, 19, 27, 31, 34, 32]
DUNKEL2127 gl_compatibility hoehle linear toon R: [5, 5, 19, 32, 39, 43, 44, 41]
DUNKEL2127 gl_compatibility hoehle linear toon G: [5, 6, 16, 29, 36, 40, 41, 38]
DUNKEL2127 gl_compatibility hoehle linear toon B: [0, 0, 6, 16, 20, 22, 24, 23]
DUNKEL2127 gl_compatibility hoehle linear standard R: [20, 21, 39, 56, 66, 75, 77, 73]
DUNKEL2127 gl_compatibility hoehle linear standard G: [11, 11, 26, 40, 47, 55, 57, 53]
DUNKEL2127 gl_compatibility hoehle linear standard B: [0, 0, 6, 16, 22, 25, 28, 26]
DUNKEL2127 gl_compatibility hoehle belichtung4 toon R: [6, 6, 22, 37, 46, 53, 52, 48]
DUNKEL2127 gl_compatibility hoehle belichtung4 toon G: [6, 6, 19, 31, 40, 44, 47, 43]
DUNKEL2127 gl_compatibility hoehle belichtung4 toon B: [0, 0, 7, 13, 22, 22, 25, 21]
DUNKEL2127 gl_compatibility hoehle belichtung4 standard R: [24, 25, 46, 68, 84, 94, 98, 92]
DUNKEL2127 gl_compatibility hoehle belichtung4 standard G: [12, 13, 31, 44, 56, 66, 69, 64]
DUNKEL2127 gl_compatibility hoehle belichtung4 standard B: [0, 0, 7, 19, 22, 26, 30, 26]
DUNKEL2127 ERGEBNIS 84 Faelle, 25 Fehler (gl_compatibility)
```

## Messlauf 2 (mobile, korrigierter Test, frei Sokrates 14:27)

An 8c82b559be, Vulkan Forward Mobile (lavapipe), 540x1170. Alle 8 Einträge gültig (0 / 0,01 / 0,02 / 0,035 / 0,05 / 0,07 / 0,1 / 0,15).

```
Vulkan 1.4.318 - Forward Mobile - Using Device #0: Unknown - llvmpipe (LLVM 20.1.2, 256 bits)
DUNKEL2127 Renderer mobile, llvmpipe (LLVM 20.1.2, 256 bits)
DUNKEL2127 mobile tag spiel toon R: [0, 20, 40, 52, 63, 72, 86, 103]  gut
DUNKEL2127 mobile tag spiel toon G: [0, 20, 40, 52, 59, 71, 82, 99]  gut
DUNKEL2127 mobile tag spiel toon B: [0, 20, 34, 46, 56, 64, 76, 92]  gut
DUNKEL2127 mobile tag spiel standard R: [0, 0, 0, 10, 20, 28, 34, 47]  FEHLER 0.010→0, 0.020→0
DUNKEL2127 mobile tag spiel standard G: [0, 0, 10, 10, 20, 28, 40, 50]  FEHLER 0.010→0, 0.020=0.035
DUNKEL2127 mobile tag spiel standard B: [0, 0, 10, 20, 28, 40, 46, 56]  FEHLER 0.010→0
DUNKEL2127 mobile tag debanding toon R: [0, 20, 40, 52, 63, 72, 86, 103]
DUNKEL2127 mobile tag debanding toon G: [0, 20, 40, 52, 59, 71, 82, 99]
DUNKEL2127 mobile tag debanding toon B: [0, 20, 34, 46, 56, 64, 76, 92]
DUNKEL2127 mobile tag debanding standard R: [0, 0, 0, 10, 20, 28, 34, 47]
DUNKEL2127 mobile tag debanding standard G: [0, 0, 10, 10, 20, 28, 40, 50]
DUNKEL2127 mobile tag debanding standard B: [0, 0, 10, 20, 28, 40, 46, 56]
DUNKEL2127 mobile tag hdr2d toon R: [0, 21, 42, 52, 61, 73, 84, 102]
DUNKEL2127 mobile tag hdr2d toon G: [0, 21, 38, 49, 58, 70, 82, 97]
DUNKEL2127 mobile tag hdr2d toon B: [0, 12, 33, 46, 55, 63, 77, 91]
DUNKEL2127 mobile tag hdr2d standard R: [0, 21, 38, 49, 58, 68, 81, 97]
DUNKEL2127 mobile tag hdr2d standard G: [0, 21, 33, 49, 55, 66, 77, 93]
DUNKEL2127 mobile tag hdr2d standard B: [0, 12, 28, 46, 52, 61, 73, 88]
DUNKEL2127 mobile tag neutral toon R: [0, 15, 29, 42, 55, 66, 83, 103]
DUNKEL2127 mobile tag neutral toon G: [0, 15, 29, 42, 51, 64, 78, 98]
DUNKEL2127 mobile tag neutral toon B: [0, 15, 25, 36, 47, 57, 71, 89]
DUNKEL2127 mobile tag neutral standard R: [0, 0, 0, 8, 15, 20, 25, 36]
DUNKEL2127 mobile tag neutral standard G: [0, 0, 8, 8, 15, 20, 29, 39]
DUNKEL2127 mobile tag neutral standard B: [0, 0, 8, 15, 20, 29, 36, 47]
DUNKEL2127 mobile tag linear toon R: [0, 17, 34, 47, 55, 62, 72, 85]
DUNKEL2127 mobile tag linear toon G: [0, 17, 34, 47, 52, 61, 69, 81]
DUNKEL2127 mobile tag linear toon B: [0, 17, 29, 42, 49, 56, 65, 76]
DUNKEL2127 mobile tag linear standard R: [0, 0, 0, 9, 17, 24, 29, 42]
DUNKEL2127 mobile tag linear standard G: [0, 0, 9, 9, 17, 24, 34, 45]
DUNKEL2127 mobile tag linear standard B: [0, 0, 9, 17, 24, 34, 42, 49]
DUNKEL2127 mobile tag belichtung4 toon R: [0, 20, 34, 50, 59, 69, 80, 96]
DUNKEL2127 mobile tag belichtung4 toon G: [0, 20, 34, 47, 55, 65, 76, 91]
DUNKEL2127 mobile tag belichtung4 toon B: [0, 10, 28, 40, 49, 56, 66, 81]
DUNKEL2127 mobile tag belichtung4 standard R: [0, 0, 0, 0, 0, 0, 10, 10]
DUNKEL2127 mobile tag belichtung4 standard G: [0, 0, 0, 0, 0, 0, 10, 20]
DUNKEL2127 mobile tag belichtung4 standard B: [0, 0, 0, 0, 0, 10, 10, 20]
DUNKEL2127 mobile hoehle spiel toon R: [0, 6, 22, 37, 46, 53, 58, 63]  gut
DUNKEL2127 mobile hoehle spiel toon G: [0, 7, 19, 34, 42, 47, 52, 56]  gut
DUNKEL2127 mobile hoehle spiel toon B: [0, 0, 7, 19, 22, 26, 30, 35]  FEHLER 0.010→0
DUNKEL2127 mobile hoehle spiel standard R: [0, 25, 46, 70, 85, 95, 103, 111]  gut
DUNKEL2127 mobile hoehle spiel standard G: [0, 14, 31, 47, 58, 68, 74, 83]  gut
DUNKEL2127 mobile hoehle spiel standard B: [0, 0, 7, 19, 26, 30, 35, 43]  FEHLER 0.010→0
DUNKEL2127 mobile hoehle debanding toon R: [0, 7, 22, 37, 46, 53, 58, 63]
DUNKEL2127 mobile hoehle debanding toon G: [0, 7, 19, 34, 41, 47, 52, 56]
DUNKEL2127 mobile hoehle debanding toon B: [0, 0, 7, 19, 22, 27, 30, 35]
DUNKEL2127 mobile hoehle debanding standard R: [0, 25, 47, 70, 85, 96, 103, 111]
DUNKEL2127 mobile hoehle debanding standard G: [0, 14, 31, 47, 58, 68, 73, 83]
DUNKEL2127 mobile hoehle debanding standard B: [0, 0, 7, 19, 26, 30, 35, 44]
DUNKEL2127 mobile hoehle hdr2d toon R: [0, 12, 21, 38, 49, 55, 61, 66]
DUNKEL2127 mobile hoehle hdr2d toon G: [0, 0, 21, 33, 42, 46, 52, 55]
DUNKEL2127 mobile hoehle hdr2d toon B: [0, 0, 0, 12, 21, 28, 28, 33]
DUNKEL2127 mobile hoehle hdr2d standard R: [0, 21, 46, 73, 88, 99, 107, 116]
DUNKEL2127 mobile hoehle hdr2d standard G: [0, 12, 28, 46, 58, 68, 75, 82]
DUNKEL2127 mobile hoehle hdr2d standard B: [0, 0, 12, 21, 21, 28, 38, 42]
DUNKEL2127 mobile hoehle neutral toon R: [0, 7, 23, 38, 48, 55, 60, 65]
DUNKEL2127 mobile hoehle neutral toon G: [0, 8, 19, 35, 43, 49, 53, 58]
DUNKEL2127 mobile hoehle neutral toon B: [0, 0, 7, 19, 23, 27, 31, 36]
DUNKEL2127 mobile hoehle neutral standard R: [0, 26, 48, 72, 87, 98, 106, 114]
DUNKEL2127 mobile hoehle neutral standard G: [0, 14, 32, 49, 60, 69, 76, 86]
DUNKEL2127 mobile hoehle neutral standard B: [0, 0, 7, 19, 27, 31, 36, 45]
DUNKEL2127 mobile hoehle linear toon R: [0, 5, 19, 32, 39, 44, 47, 52]
DUNKEL2127 mobile hoehle linear toon G: [0, 6, 16, 29, 36, 40, 43, 46]
DUNKEL2127 mobile hoehle linear toon B: [0, 0, 6, 16, 20, 22, 25, 30]
DUNKEL2127 mobile hoehle linear standard R: [0, 22, 39, 56, 66, 75, 80, 86]
DUNKEL2127 mobile hoehle linear standard G: [0, 12, 26, 40, 47, 55, 60, 65]
DUNKEL2127 mobile hoehle linear standard B: [0, 0, 6, 16, 22, 25, 30, 36]
DUNKEL2127 mobile hoehle belichtung4 toon R: [0, 6, 22, 37, 46, 53, 56, 60]
DUNKEL2127 mobile hoehle belichtung4 toon G: [0, 7, 19, 31, 40, 44, 49, 52]
DUNKEL2127 mobile hoehle belichtung4 toon B: [0, 0, 7, 13, 22, 22, 26, 26]
DUNKEL2127 mobile hoehle belichtung4 standard R: [0, 25, 46, 68, 84, 94, 102, 110]
DUNKEL2127 mobile hoehle belichtung4 standard G: [0, 14, 31, 44, 56, 66, 72, 80]
DUNKEL2127 mobile hoehle belichtung4 standard B: [0, 0, 7, 19, 22, 26, 33, 38]
DUNKEL2127 ERGEBNIS 84 Faelle, 7 Fehler (mobile)
```

## Befund 2, Standardmaterial in der Sonne (Thea, Technik, 30.11., 15:10)

Lauf 3 (`PROBE=2127`, am Rechner, mobile: Vulkan Forward Mobile, lavapipe, 540x1170), Test unverändert an 669d901bb9: 84 Fälle, 7 Fehler,
Zahlen gleich Lauf 2 (Standard Tag R 0/0/0/10/20/28/34/47, Toon 0/20/40/52/63/72/86/103; Höhle mit Fackel Standard gut).

Rechnung (Licht nach Godot: LIGHT_COLOR enthält ×PI, Lambert ÷PI): Toon erhält Sonne 0,455 (b = 1) plus Umgebung R 0,62 × 0,275 = 0,17,
zusammen 0,63; Standard bei voller Sonne 0,455 × cos 31° = 0,39 plus 0,17 = 0,56. Gemessen bekommt Standard nur etwa 0,1 bis 0,12
(gleicher Bildwert wie Toon bei 15–19 % der Grundfarbe), also höchstens das Umgebungslicht: das direkte Sonnenlicht fehlt dem
Standardmaterial in mobile (in Compatibility nicht: Standard 0,1 → 100). Unter der Fackel (Punktlicht) fehlt nichts. Ursache (Schatten,
Abschwächung, Diffusmodell) damit nicht belegt.

Betroffene Flächen: Weltflächen (Bausatz, Bäume, Fels, Boden, Wasser) bekommen in `Gebiet.male()` (godot/skripte/gebiet.gd Z. 395–452)
immer Toon-, Boden- oder Wasser-Shader; 1720 (Baumkronen, Felswand), 2124 und 2128 (Vordergrund) sind damit kein Standardmaterial.
Beleuchtetes Standardmaterial gibt es nur in Kleinteilen: heldfigur.gd Z. 1231 `_leder()` (dunkles Leder 3A2618), fackel.gd Z. 42
(Griff), kampf_ui.gd Z. 1887–1911 (Schaft, Eisen, Feder). raumlicht.gd Z. 57 wirft nur Schatten.

## Befund 2, Einzelschalter (Thea, 30.11., 15:30)

Lauf 4 (`PROBE=2127 … -- --diag2`, am Rechner, mobile: Vulkan Forward Mobile, lavapipe, 540x1170) an 553b1e61fa, Tag, Standard R:

| Schalter | 0 | 0,01 | 0,02 | 0,035 | 0,05 | 0,07 | 0,1 | 0,15 |
|---|---|---|---|---|---|---|---|---|
| Spiel | 0 | 0 | 0 | 10 | 20 | 28 | 34 | 47 |
| Sonne ohne Schatten | 0 | 0 | 0 | 10 | 20 | 28 | 34 | 47 |
| Umgebung 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Sonne 0 | 0 | 0 | 0 | 10 | 20 | 28 | 34 | 47 |
| Diffus Lambert | 0 | 20 | 34 | 50 | 59 | 69 | 80 | 97 |
| cull_disabled | 0 | 0 | 0 | 10 | 20 | 28 | 34 | 47 |
| Toon (Vergleich) | 0 | 20 | 40 | 52 | 63 | 72 | 86 | 103 |

Ursache: Standardmaterial mit Diffusmodus Burley (Vorgabe von `StandardMaterial3D.diffuse_mode`) bekommt im Renderer mobile vom
gerichteten Licht (Sonne, Mond) nichts; Lambert bekommt das volle Licht, Schatten und Rückseiten spielen keine Rolle. Unter dem Punktlicht
(Fackel) arbeitet Burley. Quelltext Godot 4.7.2 (Commit ed1daf0bf, gelesen 30.11.):
`servers/rendering/renderer_rd/shaders/scene_forward_lights_inc.glsl` Z. 232–238 (Burley, alles in `half`) gegen Z. 240–241 (Lambert);
gerichtetes Licht ruft `light_compute` in `forward_mobile/scene_forward_mobile.glsl` Z. 2137. Nach der Formel ist Burley hier gleich
Lambert (FdV = 1, FdL ≈ 1); die 0 ist also ein Rechenfehler im Treiber oder in der Halbgenauigkeit, nicht die Formel. Belegt nur für
lavapipe (Rechner und Läufe auf GitHub); ob der Grafikchip des A56 betroffen ist, ist offen. Godot-Fehlerliste: kein passender Eintrag
gefunden (Suche „burley mobile“, „burley black“, 30.11.).

## Behebung und Beleg (Thea, Technik, 30.11., 16:45; Sokrates 16:15, 2127-Ü7)

Behebung an 6b55fd1a21: `Licht.matt()` (godot/skripte/licht.gd) setzt `diffuse_mode` Lambert; genutzt in fackel.gd Z. 42 (Stiel) und
kampf_ui.gd Z. 1887–1911 (eigener Pfeil: Schaft, Eisen, Feder; nur ohne Kaufpfeil PFEIL_AVR). Leder des Helden (heldfigur.gd `_leder()`)
nicht geändert: beide Teile (Gurt Z. 1189, Schlaufe Z. 1222) gehen durch `Gebiet.male()`, das das Standardmaterial durch Toon ersetzt
(gebiet.gd Z. 398–462), sie sind also nicht betroffen. Test dunkel_2127 nimmt `Licht.matt()` wie das Spiel.

Beleglauf (`PROBE=2127`, am Rechner, mobile: Vulkan Forward Mobile, lavapipe, 540x1170), alt = main fded9ff290 (Merge-Basis), neu = 961ddfe510:

| | Fälle | Fehler | Standard Tag R (0 … 0,15) |
|---|---|---|---|
| alt | 84 | 7 | 0/0/0/10/20/28/34/47 |
| neu | 84 | 2 | 0/20/34/50/59/69/80/97 |

Die 2 Restfehler: Blau 0,01 in der Höhle (Toon und Standard) → 0 unter der warmen Fackel, wie Lauf 2 (natürlich, kein Fehler im Sinn des
Auftrags; der Test zählt ihn mit). Bild `docs/chefsache/bilder/2127-lambert-alt-neu.webp`: alt und neu unterscheiden sich nur im Fackelstiel
(Bildpunkte mit Abstand > 6 nur in x 295–348, y 589–726; unten im Stiel 52/35/21 → 78/53/30); alles andere bildpunktgleich, Haar unverändert.

## Nachbesserung zu nein Conrad 16:56 (Thea, 30.11., 17:04)

Testausgabe wörtlich (Beleglauf 16:42): `docs/entwurf/2127-testausgabe-alt.txt` (main fded9ff290, Test an 8f03646e64) und
`-neu.txt` (961ddfe510). Blau 0,01 in der Höhle → 0 ist nicht belegt natürlich: Testfackel B/R = 0,45, Toon R 0,01 gibt 6, also wären
etwa 3 zu erwarten; Standard B 0,02/0,035 = 7/19 läuft linear verlängert bei 0,01 auf etwa −1, also wird vorher etwas abgezogen oder
unter einer halben 8-Bit-Stufe gerundet (vermutet: Stimmung der Höhle nach dem Tonemapping, nicht belegt). Braucht einen Lauf.

## Lauf nach Prüfer-Ja 17:05 (Thea, 30.11., 17:18)

`PROBE=2127` am Rechner (lavapipe, 540x1170), Testausgabe wörtlich `docs/entwurf/2127-testausgabe-lauf2-*.txt`:
mobile alt (main fded9ff290) 84 Fälle 7 Fehler; mobile neu (c0e1a5dd5b) 84 Fälle 2 Fehler (Höhle Blau 0,01 → 0, Toon und Standard);
Compatibility neu 84 Fälle 30 Fehler (Doppelverdunkelung, nur Rechner, Befund 13:43, nicht behoben).
Einzelschalter Höhle Blau 0,01: Debanding, neutral, Tonemapping linear, Belichtung ×4, hdr_2d: überall 0 → nicht Nachbearbeitung.

Ursache Blau 0,01 → 0: 3D-Puffer des Renderers mobile. Godot 4.7.2-stable (gelesen 30.11.):
`render_forward_mobile.cpp` `_render_buffers_get_preferred_color_format()` → `DATA_FORMAT_A2B10G10R10_UNORM_PACK32`;
`render_scene_buffers_rd.cpp` `get_luminance_multiplier()`: „scale HDR values by two to fit 0-2 range color values into a UNORM buffer“,
also eine Stufe = 2/1023 = 0,00196 linear (sRGB 12,92 × 0,00196 × 255 ≈ 6,5, gemessen 7: Blau 0,02 → 7 in jedem Schalter).
Doku Renderer (stable, 30.11.): Mobile „RGB10A2. Medium dynamic range, low precision.“ Blau 0,01 unter der Fackel (B 0,45) liegt bei etwa
halber Leuchte von 0,02, also unter einer halben Stufe (0,00098) und wird 0 gerundet. Am Handy gleich (gleicher Puffer). Nicht behoben
(ändert das Gesamtbild; Weg wäre Belichtung wie 1303); Test fasst es: 0 gilt nicht als Fehler, wenn die doppelte Grundfarbe im Renderer
mobile erst die erste Stufe (≤ 8) gibt. Nachgerechnet an der Ausgabe dieses Laufs: mobile neu 84 Fälle, 0 Fehler (nicht neu gelaufen).
Haar ohne Fackel (Bild, Ausschnitt 250–292 × 470–515): Helligkeit P10/P50/P90 23/36/80, Mitte 41/35/29: schwarz mit Strähnen; alt = neu
bildpunktgleich (Held-Bild 0 Punkte verschieden); mit Fackel nur der Stiel (1427 Punkte, x 295–348, y 589–726).
