#!/usr/bin/env bash
# 4.4.2 Bild je Figur (auch fürs Bestiarium: godot/daten/figurenbilder/<kennung>.bild, danach committen) (Chef 10.12., 15:00 „Ja zu 2“; 17:09: nach Relief, Kobold, Goblin einmal alle neu): nimmt alle Figuren des
# Katalogs wie im Spiel auf (Handyrenderer Vulkan mobile) und legt <ziel>/<kennung>.jpg und <ziel>/blatt.jpg (alle mit Namen) ab.
#   Monster: kampf/probe.tscn im Kampfort ihrer Kartengruppe (NUR, NAH), Leute und Dorftiere: godot/tests/figurenbilder_442.gd
# Vorher am Rechner: Kaufmodelle (`cp tools/sim444/werte.json godot/daten/ && python3 tools/godot/bau_am_rechner.py --cache --laden`,
# etwa 15 min) und `apt-get install -y mesa-vulkan-drivers xvfb`. Dauer etwa 25 min.
#   tools/figurenbilder.sh <ziel>
set -euo pipefail
ZIEL=$(realpath -m "${1:?Ziel-Ordner fehlt}")
REPO=$(cd "$(dirname "$0")/.." && pwd)
ROH=$(mktemp -d)
mkdir -p "$ZIEL"
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json
G=(xvfb-run -a -s "-screen 0 1080x2340x24" ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path "$REPO/godot")

# Dorftiere baut bau_am_rechner.py nicht (wie godot.yml „Dorftiere bauen“)
D=$REPO/godot/daten/dorftiere
if ! ls $D/*.bin >/dev/null 2>&1; then
  mkdir -p $D
  for t in huhn rind ziege kaninchen; do
    KAUF=${KAUF:-/home/user/bornim-kaufmodelle} OUT=$ROH/tiere TIER=$t timeout 900 ~/bl/bin/python -I $REPO/tools/blender348/kauftier.py > $ROH/tier-$t.log 2>&1 &
  done
  wait
  for f in $ROH/tiere/kauf_*.glb; do cp $f $D/$(basename $f .glb).bin; done
  cp $ROH/tiere/kauf_*-info.json $D/
fi
python3 "$REPO/tools/figuren.py" --katalog "$REPO/godot/daten/figuren.json"

# Monster: Kennung, Kartengruppe, Figur im Kampf, Abstand der Nahkamera (m; nach werte.json arena hoehe_je_art, kleine von Hand),
# aufrechte auf Augenhoehe (Chef 11.12., 09:26, 👍 09:39 auf die Probe): Drehung der Kamera in Grad, „-“ = schraeg von oben
# Kriecher mit NAHFREI (Gras um die Figur ausgeblendet, Chef 16.12., 08:39 „zum Teil von Gras und Pflanzen verdeckt“);
# danach wahlweise weitere Schalter für probe.gd, mit „;“ getrennt (AUGEPOS Ort x,z in m, AUGENEIG Grad von oben)
while read -r art g id m a x; do
  env ${x//;/ } AUGE=$([ "$a" = - ] || echo 1) AUGEDREH=$([ "$a" = - ] && echo 0 || echo $a) GEGNER=$g OHNEUI=1 OHNEHELD=1 NUR=$id NAH=$id NAHM=$m timeout 300 "${G[@]}" res://kampf/probe.tscn --resolution 540x1170 -- --bild=$ROH/$art.png > $ROH/$art.log 2>&1 \
    || echo "FIGURENBILDER $art fehlt (siehe $ROH/$art.log)"
  [ "$a" = - ] || echo $art >> $ROH/auge.txt
done <<'L'
giant_rat RATTE rat 9 - NAHFREI=1.0
kobold KOBOLDS gob1 5.7 0
stirge LEECHES leech 7.5 - NAHFREI=1.0
boar BOARS boar 7.4 -
giant_centipede CENTIPEDES centipede 4.5 - NAHFREI=1.0
goblin GOBLINS gob1 8.5 35
goblin_archer SCOUTS gob2 9.3 10 AUGEPOS=0.3,-18.3;AUGENEIG=12
skeleton SKELETT skel1 13.3 0
zombie WIEDERGAENGER zombie1 12.1 0
giant_bat FLEDERMAUS bat 7.4 -
goblin_shaman SHAMANS gob3 10.5 35
giant_spider SPINNE spider 7 - NAHFREI=1.0
ghoul GRABHUND hound1 10.5 -
ochre_jelly SLUGS slug 9 - NAHFREI=1.0
bugbear KROGG krogg 18.5 0
dire_wolf GRIMM grimm 19 -
hobgoblin_captain GRAK grak 15.3 0
wolf RUDEL wolf1 12 -
L

# Leute auf Augenhoehe (540x1170; Lyra im Tempel neben Osric, Chef 11.12., 09:26) und Dorftiere schraeg (1080x2340, sonst zu klein)
LEUTE=$(python3 -c "import json;print(','.join(json.load(open('$REPO/godot/daten/figuren.json'))['reiter']['leute']))")
timeout 1200 "${G[@]}" --resolution 540x1170 -s res://tests/figurenbilder_442.gd -- --aus=$ROH/leute --nur=$LEUTE --auge --ort=lyra:temple --flagge=lyra_rescued --blick=borin:0:15,aldric:-45:15,liska:0:15 --platz=borin:3:2,aldric:4:2 > $ROH/leute.log 2>&1 || true
timeout 1500 "${G[@]}" --resolution 1080x2340 -s res://tests/figurenbilder_442.gd -- --aus=$ROH/tiere_bild --nur=huhn,ziege,kaninchen > $ROH/tiere.log 2>&1 || true
grep -h "FIGURENBILD" $ROH/*.log || true

python3 - "$REPO" "$ROH" "$ZIEL" <<'P'
import json, os, sys
from PIL import Image, ImageDraw, ImageFont
repo, roh, ziel = sys.argv[1:4]
k = json.load(open(repo + "/godot/daten/figuren.json"))["reiter"]
auge = set(open(roh + "/auge.txt").read().split())
def augenbild(im):
    # Augenhoehe: die Kamera schneidet den Boden vor der Figur weg (near), darunter bleibt leerer Hintergrund; Ausschnitt endet am Bodenrand
    w, h = im.size
    bg = im.getpixel((w // 2, h - 5))
    y = h - 1
    while y > 0 and all(sum(abs(a - b) for a, b in zip(im.getpixel((x, y)), bg)) < 12 for x in range(0, w, 27)): y -= 1
    unten = min(h, max(690, y + 15))
    return im.crop((0, unten - 690, 540, unten))
def quelle(r, i):
    if r == "monster" and i in auge: return augenbild(Image.open(f"{roh}/{i}.png").convert("RGB")).resize((282, 360), Image.LANCZOS)
    if r == "monster": return Image.open(f"{roh}/{i}.png").crop((0, 450, 540, 990)).resize((360, 360), Image.LANCZOS)   # Kopf in der Mitte, Leib darunter
    p = f"{roh}/leute/{i}.png" if r == "leute" else f"{roh}/tiere_bild/{i}.png"
    im = Image.open(p)
    return im.resize((282, int(im.height * 282 / im.width)), Image.LANCZOS)
reihe, fehlt = [], []
for r in ["monster", "leute", "dorftiere"]:
    for i in k[r]:
        try:
            quelle(r, i).convert("RGB").save(f"{ziel}/{i}.jpg", quality=88); reihe.append((r, i))
            # Bestiarium (Chef 16.12., 09:03 „Ja, zu 118 … fest ins Spiel“): dieselben Bilder als daten/figurenbilder/<kennung>.bild
            os.makedirs(repo + "/godot/daten/figurenbilder", exist_ok=True)
            quelle(r, i).convert("RGB").save(f"{repo}/godot/daten/figurenbilder/{i}.bild", "JPEG", quality=88)
        except FileNotFoundError: fehlt.append(i)
T, S = 240, 6
o = Image.new("RGB", (S * T, (len(reihe) + S - 1) // S * (T + 26)), (14, 18, 24))
d = ImageDraw.Draw(o)
f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
for n, (r, i) in enumerate(reihe):
    im = Image.open(f"{ziel}/{i}.jpg"); s = min(im.size)
    y0 = int((im.height - s) * 0.3)
    im = im.crop(((im.width - s) // 2, y0, (im.width - s) // 2 + s, y0 + s)).resize((T, T))
    x, y = n % S * T, n // S * (T + 26)
    o.paste(im, (x, y))
    d.text((x + 6, y + T + 3), k[r][i].get("name", {}).get("de") or i.capitalize(), fill=(217, 164, 65), font=f)
o.save(f"{ziel}/blatt.jpg", quality=85)
print(f"FIGURENBILDER {len(reihe)} Bilder in {ziel}, fehlt: {fehlt or 'nichts'}")
P
