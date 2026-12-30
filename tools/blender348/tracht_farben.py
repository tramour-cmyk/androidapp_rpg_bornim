# Farben der Tracht von Goblin, Späher, Schamane und Kobold (goblin_gestalt.py, kobold_gestalt.py): das gekaufte Bild (CC0, Quaternius)
# wird auf eine Zielfarbe gezogen, Struktur bleibt. Alle Zahlen je Figur in tracht/<art>.json, damit jede Figur einzeln zu ändern ist:
#   farben        je Kit: Anfang des Netznamens (Kobold: tracht, kapuze) -> Zielfarbe; die Farbe steht auch im Namen des Bilds, nach
#                 dem godot/daten/relief.json das Relief zuordnet: wer hier eine Farbe ändert, ändert sie auch dort
#   stoff, eisen, kapuze   Rezept: kontrast, rest (Anteil der alten Farbe), rest_gehoben (dieser Anteil wird in den Tiefen so
#                 aufgehellt wie der Rest, sonst zieht er Hosen und Ärmel ins Schwarze), hell (Grenzen der Helligkeit gegen die Mitte),
#                 schmutz (Lagen: Stärke, Saat, Ton)
#   eisen_farben  Zielfarben, die nach dem Rezept „eisen“ gefärbt werden
#   kreuz_weg     je Kit: Netze, aus deren Bild das Kreuz der Ritter verschwindet (tracht/ritterkreuz.json)
import json, os
import numpy as np
from PIL import Image, ImageFilter

ORDNER = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'tracht')


def lies(name):
    with open(os.path.join(ORDNER, name + '.json'), encoding='utf-8') as f:
        return json.load(f)


def srgb(h):
    return np.array([((h >> s) & 255) / 255.0 for s in (16, 8, 0)])


def auf_farbe(a, ziel, kontrast=1.0, rest=0.0, hell=(0.15, 2.2), rest_gehoben=False):
    # Helligkeit des gekauften Bilds (Falten, Nähte, Poren, Strähnen) mal Zielfarbe; rest: Anteil der alten Farbe, der bleibt
    lum = a.mean(2)
    med = float(np.median(lum[lum > 0.08])) if (lum > 0.08).any() else 0.5
    h = np.clip(lum / med, *hell)
    b = srgb(ziel)[None, None, :] * (h ** kontrast)[..., None]
    if rest:
        if rest_gehoben: a = a * (h / np.maximum(lum / med, 1e-4))[..., None]
        b = b * (1 - rest) + a * (srgb(ziel).mean() / max(med, 1e-3)) * rest
    return b


def schmutz(b, staerke, saat, ton=(0.55, 0.50, 0.38)):
    # Dreck und Flecken: grobes und feines Rauschen dunkelt das Bild fleckig ab und zieht es ins Erdige (Lumpen, ungewaschen)
    rs = np.random.RandomState(saat); Hh, Ww = b.shape[:2]
    n = np.zeros((Hh, Ww), np.float32)
    for k, g in ((6, 0.5), (14, 0.3), (40, 0.2)):
        im = Image.fromarray((rs.rand(k, k) * 255).astype(np.uint8)).resize((Ww, Hh), Image.BICUBIC)
        n += g * np.asarray(im, dtype=np.float32) / 255.0
    n = np.clip((n - 0.35) / 0.4, 0, 1) ** 1.5
    return b * (1 - staerke * n[..., None]) * (1 - 0.5 * staerke * n[..., None] * (1 - np.array(ton))[None, None, :])


def faerbe(a, ziel, rezept):
    b = auf_farbe(a, ziel, rezept['kontrast'], rezept['rest'], rezept['hell'], rezept['rest_gehoben'])
    for staerke, saat, ton in rezept['schmutz']: b = schmutz(b, staerke, saat, ton=ton)
    return b


def _weiter(maske, k):
    return np.asarray(Image.fromarray((maske * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(k))) > 127


def _flut(frei, anfang):
    # alle Punkte von frei, die mit anfang zusammenhängen (vier Nachbarn)
    da = np.zeros_like(frei); st = [p for p in anfang if frei[p]]
    for p in st: da[p] = True
    H, W = frei.shape; punkte = []
    while st:
        y, x = st.pop(); punkte.append((y, x))
        for n in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= n[0] < H and 0 <= n[1] < W and frei[n] and not da[n]:
                da[n] = True; st.append(n)
    return da, punkte


def entferne_ritterkreuz(a):
    # Goldkreuz auf dem roten Mittelstreifen der Ritterbrust (T_Knight_BaseColor): Maske aus dem Gold, Fläche aus dem Rand gefüllt, Korn aus
    # dem glatten Rot darunter. Außerhalb der Maske bleibt jeder Punkt gleich. Vor faerbe anwenden, nur für die Netze in kreuz_weg.
    w = lies('ritterkreuz'); H, W = a.shape[:2]; mass = W / 1024.0
    y0, y1 = (int(round(v * H)) for v in w['fenster_v']); x0, x1 = (int(round(u * W)) for u in w['fenster_u'])
    teil = a[y0:y1, x0:x1]; sh, sw = teil.shape[:2]
    r, g, b = teil[..., 0], teil[..., 1], teil[..., 2]
    rot = (r > w['rot']['r']) & (g < w['rot']['g']) & (b < w['rot']['b']) & ((r - g) > w['rot']['abstand'])
    rand = max(2, int(round(w['borte_u'] * W)))
    links = np.full(sh, sw // 2); rechts = np.full(sh, sw // 2)
    for y in range(sh):
        xs = np.nonzero(rot[y])[0]
        if xs.size >= 4: links[y] = xs.min() + rand; rechts[y] = xs.max() - rand
    xx = np.arange(sw)[None, :]
    streifen = (xx >= links[:, None]) & (xx <= rechts[:, None])
    gold = streifen & ((g > w['gold']['g']) | (b > w['gold']['b']) | ((r - g) < w['gold']['abstand']))
    gold[:int(round((w['hals_v'] - w['fenster_v'][0]) * H))] = False
    gold = _weiter(gold, max(3, int(round(w['schliessen_u'] * W)) | 1)) & streifen
    # größtes Stück, dazu alles, was es einschließt
    offen = gold.copy(); kreuz = np.zeros_like(gold); meist = 0
    for p in zip(*np.nonzero(gold)):
        if not offen[p]: continue
        da, punkte = _flut(offen, [p]); offen &= ~da
        if len(punkte) > meist: meist, kreuz = len(punkte), da
    aussen = [(y, x) for y in range(sh) for x in (0, sw - 1)] + [(y, x) for x in range(sw) for y in (0, sh - 1)]
    maske = ~_flut(~kreuz, aussen)[0] & streifen
    if not kreuz.any(): raise SystemExit('Ritterkreuz nicht gefunden: das Bild ist ein anderes, tracht/ritterkreuz.json neu messen')
    neu = teil.copy(); ring = _weiter(maske, 5) & ~maske & streifen
    if ring.any(): neu[maske] = np.median(teil[ring], axis=0)
    for _ in range(max(w['fuellen_mindestens'], int(round(w['fuellen'] * mass)))):
        p = np.pad(neu, ((1, 1), (1, 1), (0, 0)), mode='edge')
        neu[maske] = ((p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]) * 0.25)[maske]
    probe = a[int(round(w['korn_v'][0] * H)):int(round(w['korn_v'][1] * H)), int(round(w['korn_u'][0] * W)):int(round(w['korn_u'][1] * W))]
    glatt = Image.fromarray((np.clip(probe, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(max(1.5, w['korn_weich'] * mass)))
    korn = np.clip(probe - np.asarray(glatt, np.float32) / 255.0, -w['korn'], w['korn'])
    korn = np.concatenate([korn, korn[::-1]], axis=0); korn = np.concatenate([korn, korn[:, ::-1]], axis=1)
    korn = korn[(np.arange(sh) % korn.shape[0])[:, None], (np.arange(sw) % korn.shape[1])[None, :]]
    neu[maske] = np.clip(neu[maske] + korn[maske], 0, 1)
    weich = Image.fromarray((maske * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(max(0.6, w['kante'] * mass)))
    alpha = np.where(streifen, np.asarray(weich, np.float32) / 255.0, 0.0)[..., None]
    aus = a.copy(); aus[y0:y1, x0:x1] = np.clip(teil * (1 - alpha) + neu * alpha, 0, 1)
    print('RITTERKREUZ entfernt: %d Punkte' % maske.sum())
    return aus
