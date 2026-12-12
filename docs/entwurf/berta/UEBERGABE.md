# Übergabe Berta: Ursachenanalyse Kleidung und Ausrüstung

**Berta** [12.12., 21:35] · für den nächsten Thread, der an der Passform arbeitet

## Stand
- Auftrag `sokrates/berta-auftrag.md`: nur messen und belegen, nichts beheben. Erledigt.
- Bericht: `/mnt/project-files/berta-ursachen/bericht.md` (Fassung 3 mit Textrunde, dreimal unabhängig geprüft), dazu `tafel_schild.jpg`, `tafel_umhang.jpg`, `tafel_kette.jpg`. Im Repo: `docs/entwurf/berta/BERICHT.md`.
- Zweig `claude/project-thread-21iw66`. **Nichts davon nach main** (Sokrates 12.12., 21:01).
- Gemessen an Cäsars Stand: Blöcke figur 5a194b37, dorf e15722b8, klassen 6e26b3d1, leute 42e7ca6b, kampf aece2360.
- Den Plan zum Helden-Weg legt Sokrates dem Chef vor.

## Werkzeuge mit Aufruf
Modelle holen (Falle: `kauf_cache.holen` nimmt sonst still den alten gesicherten Block):
`python3 docs/entwurf/berta/hol.py`, danach Prüfsummen mit `git hash-object` gegen Cäsars Zweig vergleichen.

Messen (im Repo-Wurzelordner):
```
~/godot/godot --headless --path godot -s res://tests/passform_mess.gd -- \
  --volk=HUMAN|DWARF|HALFLING|HALF_ORC --statur=schlank|normal|kraeftig --g=M \
  --herkunft=Wanderer|Wachsoldat --stuecke=hood,chain_mail,cloak,shield --bew=Stehen,Rennen
```
Schalter: `--dehnung=1` (Dehnung je Netz, PASSREIHE), `--armruhe=1` (Arme bleiben in Ruhe), `--schildpose=<Bewegung>` (Schild in dieser Haltung anlegen), `--schildformen=1` (Statur beim Anlegen mitrechnen), `--weg=<Netzname-Anfang,…>` (Lagen ausblenden), `--mix`, `--bilder`.
Ausgabe: `PASS <Figur> <Bew>: durch N, tiefer N, Zug N | Paare | starres Teil mit Herkunft je Netz`, `PASSFIGURSUMME` (JSON), `PASSSUMME`.
Grenzen: „durch“ 0,5–3 cm, „tiefer“ 3–10 cm (obere Schranke). Am Kettenhemd trennt das Werkzeug Ärmel und Rumpf nicht.

Belegbild (im Ordner godot):
```
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1080x2340x24" \
  ~/godot/godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
  -s res://tests/passform_bild.gd -- --eigen=1 --weit=3.4 --blick=0.95 --dreh=…
```
Ganze Matrix: `docs/entwurf/berta/neu3.sh`. Auswertung: `paare.py`, `tab.py`. Bauvergleich: `stufeA.sh`, `stufeB.sh`, `hash.py`, `abst.py`.

## Messschalter im Bau (nur auf diesem Zweig, Vorgaben unverändert)
- `STATUR_QUER` in `tools/blender348/v3/held_klassen.py` (statur, etwa Zeile 563): Anteil der Statur quer am Rumpf, Vorgabe 0,6.
- `LOSE_AUS=1` in `tools/blender348/v3/held_voelker.py` (Zeile 221 und 244): schaltet `lose_nachziehen` ab.
- `probe_schildpose`, `probe_formen` in `godot/skripte/heldfigur.gd`: nur für das Messwerkzeug.
Beide Bauschalter ändern die Cache-Kennung „klassen“. So nicht nach main; wer das Werkzeug übernimmt, nimmt die Zeilen heraus oder lässt sie vom Chef billigen.

## Protokollorte
- `docs/entwurf/berta/neu4/`: Prüflauf Frau und Elf.
- `docs/entwurf/berta/neu3/`: Matrix und Schildproben, Fassung 3 (gilt).
- `docs/entwurf/berta/neu/`: Gegenproben Fassung 1 und 2 (Dehnung, Statur, Lagen, Streuung, Kapuze).
- `docs/entwurf/berta/*.txt` direkt im Ordner: alter Stand 6c31d35, gilt nicht mehr.
- `docs/entwurf/berta/teile/`: Berichtsteile (Stufe 1, 2, Recherche, Fassung 3).
- Nur auf dem Rechner dieses Threads, vergänglich: Rohlogs `/home/user/log/pass2`, `pass3`; eigene Bauten `/home/user/s2`.

## Offene Messungen
1. Waffe in der Hand: 82–144 Ecken, bis 1,9 cm; Ursache nicht gesucht.
2. Kampf (`kampf/figur.gd`, GOB_*, _hold) und Leute (Garrick usw.): nicht gemessen, nur gelesen.
3. Frau und Elf: gemessen 12.12., 22:58 (Nachtrag im Bericht, `neu4/`, `neu4.sh`), ein Lauf ohne Gegenproben. Neu offen: Zopf der Zwergin im Körper (1254 Ecken, 11,8 cm im Stehen), andere Haarteile nicht als starr erfasst; Schild bei der Frau doppelt (2389); „tiefer“ bei der Frau doppelt, Grund offen.
4. Streuung des Baus an Cäsars Stand: nur am eigenen Bau gemessen (Wachtracht ohne Schrankteile).
5. Statur 3b: STATUR_QUER erklärt rund 40 % des Zuwachses, der Rest ist offen; Umkehr bei Zwerg und Hügelvolk ist Vermutung.
6. Dehnung für Wachtracht-Kleid und Stiefel: Eckenreihenfolge nicht belegt.
7. Ärmel gegen Rumpf am Kettenhemd: Werkzeug trennt nicht, bisher nur über `--armruhe` gefolgert.
8. Achsel (Ursache 7): nur gelesen und von Zacharias übernommen.

## Funde außerhalb des Auftrags (gemeldet, nicht behoben)
- Orkstämmiger: 224 Fehler „Index out of bounds“ `heldfigur.gd:2059/2061` (gleich_takten).
- `kauf_kleid` baut das Netz „Kleid“ nicht byte-gleich (höchstens 1 Ecke 0,3 mm).
- `halt.gd` kennt nur das Kaufgerüst; `halt_653.gd` prüft nur „Stehen“.
- Tiefentrick 463 ist abgeschaltet.

Geprüft an: Aufrufe so gefahren wie hier genannt; Pfade am 12.12. im Zweig vorhanden.
