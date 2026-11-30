# 709 Schritt 1, Übergabe (Kampf, 30.11., 22:15)

Nachfolger: Kampf – 709: Treffpunkt je Angriff, Schritt 1 fortsetzen

Stand: Code als Patch `docs/entwurf/709-treffpunkt.patch` (gegen figur.gd an diesem Zweig; `git apply`), nicht committet, weil `tools/t logik` rot ist (wege_15894 stur, unten 1). Noch nicht gemessen.

Gebaut in `godot/kampf/figur.gd`:
- `treffpunkt(planer, to, dir, winkel, frei, seit)` (vor `_hieb_plan_merk`): je Winkel `hieb_plan` aus diesem Platz, nur wenn die
  Waffe den Körper erreicht (kein Teilplatz), Platz + Blick + Aufschlag oder `{}`. `TREFF_WINKEL` 0 bis ±90° in 15°.
- Biss (`_bite_plan`): alte Bissplatzschleife ersetzt, Prüfungen jetzt in `_bissplatz_frei`; ohne Weg der Schnauze (Sprungbiss)
  Treffpunkt mit festem Stand; mit Weg ohne Treffpunkt: `ohne_biss` (Warten). Daneben großer Biss jetzt soll = VERFEHLT_M.
- Gegnerhieb (`_hieb`): Treffpunkt, sonst gerader Platz mit `_gasse`, sonst Warten (Stehen). Ohnewaffe: `_hieb_bahn` nimmt
  bei Zweibeinern ohne Waffe die Hand (`HAND_TEILE`), Arm aus dem Körper.
- Tierausfall (`strike`): Treffpunkt aus `_hieb_bahn("Biss")`, Zeit aus der Bahn (`ms`); ohne Treffpunkt Warten.
- Held ohne Kaufmodell (`strike`) und Held (`_held_schlag`): Treffpunkt, Prüfung `_heldplatz_frei`; Blick = Richtung aus dem Platz;
  liegt der Platz weiter weg, geht er rückwärts hin.

Offen (Reihenfolge):
1. `wege_15894` ohne Kaufmodelle: an origin/main 0 Fehler, hier `stur` 4 (SKELETONS skel3 18,0 s „gang zurück“ zum Platz 2,9 m
   weg; WIEDERGAENGER3 ebenso). `SCHAU_709=1` zeigt beim Skelett „Treffpunkt 0°, Stand 0.69, Aufschlag 0.00 s“: die Hand-Bahn
   (Knochennamen des Skeletts gegen `HAND_TEILE`) prüfen, und warum der Untote nach dem Hieb heim geht (`_hieb` Rückweg, `_bleib_717`).
2. Kaufmodelle: `bau_am_rechner.py --cache --laden` brach ab in „Modelle bauen (Held, Dorf)“, Exit 1: `bl/bin/python: No such file or directory` (Blender-Umgebung fehlt; Fund Werkzeug, nicht behoben). Ohne Kaufmodelle misst `treffen_709` nichts Gültiges.
3. Gruppentests blick, platz, ohnewaffe + Gegenproben (Befehle in `709-beleg.md`), `dreh_1072`, `wolf_mess_438` beide Stände
   (Grundstand: `figur.gd` aus origin/main einkopieren, Rest gleich).
4. Ein Messlauf 276 Kämpfe (Seeds 7, 1, 2), Tabelle neu gegen 19:12, Halt-Rechnung (455; Luft Biss und Heldenhieb vorher/nachher).
5. Rückmeldung nach Auftrag 7 (Kosten: diese Sitzung zählt zum Deckel 70 $).
