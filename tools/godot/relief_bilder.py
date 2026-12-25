#!/usr/bin/env python3
# Ludwig 10.12. (Chef 10.12., 14:53): Reliefbilder der Kaufpakete für toon.gdshader (godot/daten/relief.json „quellen“) nach
# godot/daten/relief/<name>.bild (JPEG, höchstens „gross“ Punkte). Rohdateien bleiben im Kaufrepo, das Ergebnis ist Bau (ignoriert).
# Aufruf im Repo: python3 tools/godot/relief_bilder.py [KAUF-Ordner mit den entpackten Paketen]
import io, json, os, sys, zipfile
from PIL import Image

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAUF = sys.argv[1] if len(sys.argv) > 1 else '/home/user/bornim-kaufmodelle/anhang/stufe1'
d = json.load(open(os.path.join(REPO, 'godot/daten/relief.json')))
ziel = os.path.join(REPO, 'godot/daten/relief'); os.makedirs(ziel, exist_ok=True)
liste = os.path.join(REPO, 'godot/daten/kauf.txt')
for name, q in d['quellen'].items():
    p, _, teil = os.path.join(KAUF, q).partition('!')   # „Archiv.zip!Datei“: aus dem Archiv lesen (Evil Undead)
    if not os.path.exists(p):
        print('RELIEF fehlt', name, q); continue
    im = Image.open(io.BytesIO(zipfile.ZipFile(p).read(teil)) if teil else p).convert('RGB')
    if max(im.size) > d['gross']:
        f = d['gross'] / max(im.size); im = im.resize((max(1, round(im.size[0] * f)), max(1, round(im.size[1] * f))), Image.LANCZOS)
    aus = os.path.join(ziel, name + '.bild')
    im.save(aus, 'JPEG', quality=90, subsampling=0)   # volle Farbauflösung: die Farbkanäle sind hier Richtungen
    # 348.12i B (Chef 26.10.: Kaufmodelle nur verschlüsselt): alles, was nicht aus einer CC0-Quelle stammt (relief.json „frei“),
    # kommt in die Liste zum Verschlüsseln (godot.yml „Kaufmodelle verschluesseln“); relief.gd entschlüsselt beim Laden
    gekauft = not q.startswith(tuple(d['frei']))
    if gekauft:
        zeile = 'daten/relief/%s.bild' % name
        if zeile not in (open(liste).read().split() if os.path.exists(liste) else []):
            with open(liste, 'a', newline='\n') as f: f.write(zeile + '\n')
    print('RELIEF', name, im.size, os.path.getsize(aus), 'Bytes', 'gekauft, wird verschlüsselt' if gekauft else 'CC0, offen')
