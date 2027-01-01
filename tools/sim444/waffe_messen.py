#!/usr/bin/env python3
# Regel 3a (docs/regeln/2188-regelseite.md) als ein Befehl: misst eine Waffe des Helden mit den vorhandenen Werkzeugen, trägt die Werte
# selbst ein, lässt die Prüfläufe laufen und macht die Bilder des Aufschlags. Niemand trägt Waffenmaße von Hand ein.
#   python tools/sim444/waffe_messen.py <waffe>              messen, eintragen, prüfen, Bilder
#   python tools/sim444/waffe_messen.py <waffe> --pruefen    nur messen und mit den eingetragenen Werten vergleichen, schreibt nichts
#   python tools/sim444/waffe_messen.py <waffe> --freigeben "<Grund>"   nur Bello: Sperre aufheben, die Halte bleiben stehen
# Reihenfolge: Form (mass_2188.gd), Reichweite (derselbe Lauf, beim Aufschlag dieser Form), Schwung (schwung_mess.gd mit der neuen Form).
# Geschrieben wird erst, wenn alles gültig ist; bis dahin steht die neue Form nur in godot/daten/werte.json und geht bei einem Halt zurück.
# Kann er nicht messen, hält er an, nennt Schritt und Grund (Ende 1); dann melden, nicht basteln. Zweimal Halt an derselben Waffe seit der
# letzten Freigabe: gesperrt. Halte und Freigaben werden nie gelöscht, auch nicht nach einem gelungenen Lauf.
# Ende 0: eingetragen und alle Prüfläufe grün. 1: Halt oder Abweichung. 2: eingetragen, aber ein Prüflauf ist rot. 3: Umgebung fehlt.
# Umgebung: GODOT (Programm), AUS (Ordner für Protokolle und Bilder; sonst ein neuer Ordner unter TEMP).
import datetime, json, math, os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

from form_eintragen import WERTE, formen, lies, schreibe, setze
from schwung_eintragen import schwuenge

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DATEN = os.path.join(REPO, 'godot', 'daten', 'werte.json')
KATALOG = os.path.join(REPO, 'godot', 'daten', 'gegenstaende.json')
MESS = os.path.join(REPO, 'tools', 'sim444', 'mass_2188_mess.txt')
SOLL = os.path.join(REPO, 'godot', 'tests', 'katalog_kampf_2188.gd')
LISTE = os.path.join(REPO, 'docs', 'LISTE-REGELWERTE.md')
REGELWERTE = os.path.join(REPO, 'tools', 'regelwerte.py')
FIGUREN = os.path.join(REPO, 'tools', 'figuren.py')
FIGURENLISTE = os.path.join(REPO, 'docs', 'LISTE-FIGUREN.md')
ABSTAND = os.path.join(REPO, 'tools', 'sim444', 'abstand_2170.py')
PAARE = os.path.join(REPO, 'tools', 'sim444', 'abstand_2170_paare.txt')
GODOT = os.environ.get('GODOT') or next((p for p in ('C:/Bornim/Werkzeuge/Godot/Godot_v4.7.2-stable_win64.exe', os.path.expanduser('~/godot/godot')) if os.path.exists(p)), '')
BLOECKE = ('form_je_art', 'kapsel_je_art', 'reichweite_je_figur', 'schwung_je_art')
HALTE_BIS_SPERRE = 2
LAUF_S = 900              # so lange darf ein Lauf höchstens dauern
BILDER_GEGEN = ('SKELETT', 'WOLVES', 'GOBLINS')
ZUGLEICH = 2              # Godot-Läufe nebeneinander
# Form und Schwung im Bild des Aufschlags: dieselben starren Teile. Die Werte sind auf 0,01 m gerundet, der Schwung steht alle 0,1 m Weg
# (schwung_mess.gd BAHN_M) und die Zeit des Aufschlags ist auf 0,01 s gerundet
LAENGE_GLEICH_M = 0.03
DICKE_GLEICH_M = 0.011
ORT_GLEICH_M = 0.1
ZEIT_GLEICH_S = 0.011


class Halt(Exception):
    def __init__(self, schritt, grund):
        super().__init__('HALT bei „%s“: %s' % (schritt, grund))


def umgebung_fehlt(was):
    print('UMGEBUNG: ' + was)
    sys.exit(3)


# ---- lesen, was die Werkzeuge drucken

def lies_form(zeilen, key, hiebe):
    """(Form, Kapsel, kleinste reichweite_treffer, Zeilen für mass_2188_mess.txt) der Waffe; hält an, wenn etwas fehlt."""
    form = formen(zeilen).get(key)
    kopf = next((z for z in zeilen if z.startswith('FORM %s haltung ' % key)), None)
    if form is None or kopf is None:
        raise Halt('Form', '%s ist in der Messung nicht vorgekommen' % key)
    if not form['kampf']['waffe']:
        raise Halt('Form', '%s: keine Waffe in der Hand' % key)
    for h in hiebe or [None]:
        if not form['angriffe'] or (h and h not in form['angriffe']):
            raise Halt('Form', '%s: erwarteter Hieb fehlt (%s), gemessen %s' % (key, h or 'irgendeiner', sorted(form['angriffe'])))
    for h, a in form['angriffe'].items():
        if not a['spitze']:
            raise Halt('Form', '%s %s: kein treffender Teil beim Aufschlag' % (key, h))
    m = re.search(r'-> kapsel r ([\d.]+) laenge ([\d.]+) achse (\w+) vorn ([\d.]+)', kopf)
    if m is None:
        raise Halt('Form', '%s: Zeile FORM ohne Kapsel: %s' % (key, kopf))
    kapsel = {'r': float(m[1]), 'laenge': float(m[2]), 'achse': m[3], 'vorn': float(m[4])}
    weiten, belege = {}, []
    for h in form['angriffe']:
        z = next((z for z in zeilen if z.startswith('ANGRIFF %s %s treffer ' % (key, h))), None)
        m = z and re.search(r' treffer (-?[\d.]+) s reichweite_treffer (-?[\d.]+) ', z)
        if not m:
            raise Halt('Reichweite', '%s %s: keine reichweite_treffer gemessen' % (key, h))
        if abs(float(m[1]) - form['angriffe'][h]['t']) > ZEIT_GLEICH_S:
            raise Halt('Reichweite', '%s %s: bei %s s gemessen, der Aufschlag der Form ist bei %s s' % (key, h, m[1], form['angriffe'][h]['t']))
        if float(m[2]) <= 0.0:
            raise Halt('Reichweite', '%s %s: reichweite_treffer %s m, die Waffe ist beim Aufschlag nicht vor ihm' % (key, h, m[2]))
        weiten[h] = float(m[2])
        belege.append(z)
    formzeile = next(z for z in zeilen if z.startswith('FORMJ %s {' % key))
    return form, kapsel, weiten, [kopf] + belege + [formzeile]


def _laenge(k):
    return math.dist(k[:3], k[3:6])


def _bei(bahn, t):
    """Waffenteile zur Zeit t, gerade zwischen den Bildern der Bahn."""
    i = next((i for i, b in enumerate(bahn) if b[0] >= t), len(bahn) - 1)
    b = bahn[i]
    a = bahn[max(i - 1, 0)]
    w = 0.0 if b[0] <= a[0] else min(max((t - a[0]) / (b[0] - a[0]), 0.0), 1.0)
    return [[x + (y - x) * w for x, y in zip(k, l)] for k, l in zip(a[1:], b[1:])]


def gleiche_teile(key, form, schwung):
    """Form und Schwung müssen beim Aufschlag dieselben Waffenteile am selben Ort haben."""
    if schwung is None:
        raise Halt('Schwung', '%s ist in der Messung nicht vorgekommen' % key)
    for h, a in form['angriffe'].items():
        if h not in schwung or not schwung[h].get('bahn'):
            raise Halt('Schwung', '%s %s: erwarteter Hieb fehlt, gemessen %s' % (key, h, sorted(schwung)))
        teile, bahn, t = a['spitze'], schwung[h]['bahn'], a['t']
        if any(len(b) - 1 != len(teile) for b in bahn):
            raise Halt('Schwung', '%s %s: Form und Schwung haben beim Aufschlag verschiedene Waffenteile (Form %d, Schwung %d)'
                       % (key, h, len(teile), len(bahn[0]) - 1))
        if not a.get('stich'):     # beim Stich kürzt die Form die Klinge auf die Spitze
            for i, (k, l) in enumerate(zip(teile, _bei(bahn, t))):
                # Teil 0 ist die Linie vom Griff: ihre Dicke führt die Form nicht (0), nur ihre Länge ist zu vergleichen
                if abs(_laenge(k) - _laenge(min((b[1 + i] for b in bahn), key=lambda q: abs(_laenge(q) - _laenge(k))))) > LAENGE_GLEICH_M \
                        or (i > 0 and abs(k[6] - l[6]) > DICKE_GLEICH_M):
                    raise Halt('Schwung', '%s %s: Waffenteil %d ist in Form und Schwung verschieden groß (%s, %s)' % (key, h, i, k, [round(x, 2) for x in l]))
            ab = [max(max(math.dist(k[:3], l[:3]), math.dist(k[3:6], l[3:6])) for k, l in zip(teile, _bei(bahn, t + d * 0.001))) for d in range(-10, 11)]
            if min(ab) > ORT_GLEICH_M:
                raise Halt('Schwung', '%s %s: beim Aufschlag %.2f s liegt die Waffe im Schwung %.2f m neben der Form' % (key, h, t, min(ab)))


# ---- werte.json und die Dateien, die ihm folgen

def erwartete_hiebe(werte, katalog, waffe, key):
    """Die Hiebe, die das Spiel mit dieser Waffe schlägt: beidhändig aus zweihand_haltung, sonst was schon eingetragen ist."""
    if any(g['id'] == waffe and isinstance(g.get('grip_l_lokal'), list) for g in katalog['gegenstaende']):
        return werte['zweihand_haltung']['hiebe']
    return sorted(werte['arena']['form_je_art'].get(key, {}).get('angriffe', {}))


def trage_ein(text, key, angriff, form, kapsel, weite, schwung=None):
    for block, wert in (('form_je_art', form), ('kapsel_je_art', kapsel), ('reichweite_je_figur', {angriff: weite}), ('schwung_je_art', schwung)):
        if wert is not None:
            text = setze(text, block, key, wert)
    return text


def _blaetter(x, pfad=()):
    if isinstance(x, (dict, list)) and x:
        for k, v in (x.items() if isinstance(x, dict) else enumerate(x)):
            yield from _blaetter(v, pfad + (k,))
    else:
        yield pfad, x


def abweichungen(alt, neu):
    """{Pfad: (alt, neu)} aller Werte, in denen sich zwei werte.json unterscheiden."""
    a, n = dict(_blaetter(alt)), dict(_blaetter(neu))
    return {p: (a.get(p), n.get(p)) for p in {**a, **n} if a.get(p) != n.get(p) or (p in a) != (p in n)}


def nur_die_waffe(alt_text, neu_text, key):
    fremd = [p for p in abweichungen(json.loads(alt_text), json.loads(neu_text)) if not (p[0] == 'arena' and p[1] in BLOECKE and p[2] == key)]
    if fremd:
        raise Halt('Eintragen', 'andere Schlüssel in werte.json geändert: ' + ', '.join('.'.join(map(str, p)) for p in fremd[:5]))


def messprotokoll(text, key, belege):
    """mass_2188_mess.txt: die Zeilen dieser Waffe ersetzt, alle anderen Zeichen für Zeichen gleich."""
    art = re.compile(r'(FORM|FORMX|FORMRUHE|ANGRIFF|FORMJ) %s[ :]' % re.escape(key))
    zeilen = text.splitlines(keepends=True)
    weg = [i for i, z in enumerate(zeilen) if art.match(z)]
    ab = weg[0] if weg else len(zeilen)
    bleibt = [z for i, z in enumerate(zeilen) if i not in set(weg)]
    return ''.join(bleibt[:ab] + [z + '\r\n' for z in belege] + bleibt[ab:])


def sollwerte(text, key, angriff, weite):
    """katalog_kampf_2188.gd: Sollwerte der Waffe (JE_FIGUR, WAFFE)."""
    def setz(text, const, name, wert):
        m = re.search(r'^const %s := \{.*?\}(?=\s*(#.*)?$)' % const, text, re.M)
        if m is None:
            raise Halt('Katalog', 'const %s in katalog_kampf_2188.gd nicht gefunden' % const)
        z = m[0]
        eintrag = '"%s": %s' % (name, wert)
        alt = re.search(r'"%s": (\{[^}]*\}|\[\[[^\]]*\], \d+\])' % re.escape(name), z)
        z = z[:alt.start()] + eintrag + z[alt.end():] if alt else z[:-1] + ', ' + eintrag + '}'
        return text[:m.start()] + z + text[m.end():]
    text = setz(text, 'JE_FIGUR', key, '{"%s": %s}' % (angriff, weite))
    return setz(text, 'WAFFE', key.split(':')[2], '[["%s"], 0]' % angriff)


def daten_schreiben(text):
    """godot/daten/werte.json neu anlegen (nie in eine Verknüpfung auf die Quelle hineinschreiben)."""
    schreibe(DATEN + '.neu', text)
    os.replace(DATEN + '.neu', DATEN)


# ---- Sperre nach zweimal Halt: liegt beim Git-Verzeichnis, gilt für alle Arbeitsbäume, wird nicht eingecheckt

def halt_datei():
    o = subprocess.run(['git', 'rev-parse', '--path-format=absolute', '--git-common-dir'], cwd=REPO, capture_output=True, text=True, check=True).stdout.strip()
    return os.path.join(o, 'waffe_messen_halt.json')


def halte():
    p = halt_datei()
    return json.loads(lies(p)) if os.path.exists(p) else {}


def offene_halte(waffe):
    """Die Halte seit der letzten Freigabe."""
    offen = []
    for e in halte().get(waffe, []):
        offen = [] if 'freigabe' in e else offen + [e]
    return offen


def vermerken(waffe, art, text):
    """Hängt einen Halt oder eine Freigabe an („halt“, „freigabe“); gelöscht wird nie. Zahl der Halte seit der letzten Freigabe."""
    alle = halte()
    alle.setdefault(waffe, []).append({'datum': datetime.datetime.now().strftime('%d.%m.%Y, %H:%M'), art: text})
    schreibe(halt_datei(), json.dumps(alle, ensure_ascii=False, indent=1))
    return len(offene_halte(waffe))


# ---- Läufe

def godot(skript, aus, bild=False, **umg):
    """Ein Lauf mit eigenem APPDATA; (Ende, Zeilen). Das Protokoll liegt in [aus]."""
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as app:
        arg = [GODOT] + (['--rendering-method', 'mobile', '--resolution', '1000x1000'] if bild else ['--headless']) \
            + ['--path', 'godot', '--fixed-fps', '30', '-s', 'res://tests/%s.gd' % skript]
        try:
            r = subprocess.run(arg, cwd=REPO, env={**os.environ, 'APPDATA': app, 'XDG_DATA_HOME': app, **umg}, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=LAUF_S)
            ende, text = r.returncode, r.stdout
        except subprocess.TimeoutExpired as e:
            ende, text = -1, (e.stdout or b'') + b'\nZEIT abgelaufen\n'
    text = text.decode('utf-8', 'replace').replace('\r\n', '\n')
    schreibe(os.path.join(aus, skript + '.txt'), text)
    return ende, text.split('\n')


def messlauf(schritt, skript, aus, waffe, key):
    ende, zeilen = godot(skript, aus, WAFFE=waffe, GEGNER='WOLVES')
    schlecht = [z for z in zeilen if (z.startswith(('FEHLT', 'OHNE WAFFE')) and key in z) or z.startswith('ZEIT') or 'SCRIPT ERROR' in z]
    if ende != 0 or schlecht:
        raise Halt(schritt, '%s.gd endet mit %d: %s' % (skript, ende, '; '.join(schlecht[:3]) or zeilen[-2:]))
    return zeilen


def messen(waffe, aus):
    """Alles messen, nichts eintragen: (alter Text, neuer Text, Schlüssel, Angriffsart, Reichweiten, Zeilen fürs Protokoll)."""
    alt = lies(WERTE)
    werte = json.loads(alt)
    A = werte['arena']
    keys = [k for k in A['angriffe_je_art'] if k.startswith('held:') and k.endswith(':' + waffe)]
    if len(keys) != 1:
        raise Halt('Anmelden', '%s steht %d-mal in werte.json arena.angriffe_je_art (held:<KLASSE>:%s: [Angriffsart]), nötig ist genau ein Eintrag' % (waffe, len(keys), waffe))
    key = keys[0]
    if len(A['angriffe_je_art'][key]) != 1:
        raise Halt('Anmelden', '%s hat %d Angriffsarten; welche Bewegung zu welcher gehört, steht nicht in den Daten' % (key, len(A['angriffe_je_art'][key])))
    angriff = A['angriffe_je_art'][key][0]
    hiebe = erwartete_hiebe(werte, json.loads(lies(KATALOG)), waffe, key)
    daten_schreiben(alt)
    try:
        form, kapsel, weiten, belege = lies_form(messlauf('Form', 'mass_2188', aus, waffe, key), key, hiebe)
        weite = min(weiten.values())
        neu = trage_ein(alt, key, angriff, form, kapsel, weite)
        daten_schreiben(neu)
        schwung = schwuenge(messlauf('Schwung', 'schwung_mess', aus, waffe, key))[0].get(key)
        gleiche_teile(key, form, schwung)
        neu = trage_ein(neu, key, angriff, form, kapsel, weite, schwung)
        nur_die_waffe(alt, neu, key)
        if lies(WERTE) != alt:
            raise Halt('Eintragen', 'werte.json hat sich während der Messung geändert')
    finally:
        daten_schreiben(alt)
    return alt, neu, key, angriff, weiten, belege


def figurenliste(text, abschnitt):
    """docs/LISTE-FIGUREN.md mit dem neu erzeugten Abschnitt von figuren.py."""
    anfang, ende = '<!-- figuren.py: Anfang', '<!-- figuren.py: Ende -->'
    return text[:text.index(anfang)] + abschnitt.rstrip('\n') + text[text.index(ende) + len(ende):]


def uebernehmen(neu, key, angriff, weite, belege):
    """Alle Dateien zusammen; geht eine nicht, bleiben alle, wie sie waren."""
    ziele = {MESS: messprotokoll(lies(MESS), key, belege), SOLL: sollwerte(lies(SOLL), key, angriff, weite), WERTE: neu}
    vorher = {p: lies(p) for p in list(ziele) + [LISTE, FIGURENLISTE, PAARE]}
    try:
        for p, t in ziele.items():
            if t != vorher[p]:
                schreibe(p, t)
        daten_schreiben(neu)
        r = subprocess.run([sys.executable, REGELWERTE], cwd=REPO, capture_output=True, text=True, encoding='utf-8')
        if r.returncode != 0:
            raise Halt('Regelwerte', r.stderr[-300:])
        # die Listen, die der Bauserver gegen werte.json prüft (Daten pruefen, abstand_2170_code.gd)
        umg = dict(os.environ, PYTHONUTF8='1')
        for name, befehl in (('Abstandspaare', [ABSTAND, '--paare']), ('Figurenliste', [FIGUREN])):
            r = subprocess.run([sys.executable] + befehl, cwd=REPO, capture_output=True, text=True, encoding='utf-8', env=umg)
            if r.returncode != 0:
                raise Halt(name, r.stderr[-300:])
        schreibe(FIGURENLISTE, figurenliste(vorher[FIGURENLISTE], r.stdout))
    except BaseException:
        for p, t in vorher.items():
            schreibe(p, t)
        daten_schreiben(vorher[WERTE])
        raise


def prueflaeufe(waffe, aus, zweihand):
    """Schritt 8: [(Name, grün, Zeilen)]."""
    laeufe = [('katalog_kampf_2188', {}), ('waffen_reichweite_33', {})]
    if zweihand:
        laeufe += [('zweihand_k1', {}), ('zweihand_treffer', {'WAFFE': waffe})]
    with ThreadPoolExecutor(ZUGLEICH) as pool:
        fertig = list(pool.map(lambda l: godot(l[0], aus, **l[1]), laeufe))
    laeufe.append(('blut_treffer_34', {'BLUT34_NUR': 'WOLVES'}))     # rechnet am längsten: allein, Zeitgrenze LAUF_S
    fertig.append(godot(laeufe[-1][0], aus, **laeufe[-1][1]))
    erg = [(n, e == 0, [z for z in zs if z.startswith(('FEHLER', 'ZEIT')) or 'SCRIPT ERROR' in z]) for (n, _), (e, zs) in zip(laeufe, fertig)]
    r = subprocess.run([sys.executable, REGELWERTE, '--pruefen'], cwd=REPO, capture_output=True, text=True, encoding='utf-8')
    return erg + [('regelwerte.py --pruefen', r.returncode == 0, [r.stdout.strip()] if r.returncode else [])]


def bilder(waffe, aus):
    """Die Bilder des Aufschlags, von der Seite und nah; stich_ebene_kampf.gd hält den Kampf dafür im ersten Bild des Halts an.
    Sein Urteil über Spitze und Schaft gilt nur dem Stoß und zählt hier nicht."""
    for f in os.listdir(aus):     # nie Bilder eines früheren Laufs zeigen
        if f.endswith('.png') and '_treffer' in f:
            os.remove(os.path.join(aus, f))
    godot('stich_ebene_kampf', aus, bild=True, WAFFE=waffe, GEGNER=','.join(BILDER_GEGEN), STOESSE='3', AUS=aus)
    return sorted(f for f in os.listdir(aus) if f.endswith('.png') and '_treffer' in f)


def zeige(alt, neu, key):
    a, n = json.loads(alt)['arena'], json.loads(neu)['arena']
    ab = [p for p in abweichungen(json.loads(alt), json.loads(neu))]
    for block in BLOECKE:
        zahl = sum(p[1] == block for p in ab)
        if block in ('kapsel_je_art', 'reichweite_je_figur'):
            print('  %s: %s -> %s' % (block, json.dumps(a[block].get(key), ensure_ascii=False), json.dumps(n[block][key], ensure_ascii=False)))
        else:
            print('  %s: %s' % (block, 'unverändert' if not zahl else '%d Werte anders, in %s' % (zahl, ', '.join(sorted({'.'.join(map(str, p[3:5])) for p in ab if p[1] == block})))))
    return len(ab)


def main():
    if len(sys.argv) == 4 and sys.argv[2] == '--freigeben' and sys.argv[3].strip() and not sys.argv[1].startswith('-'):
        if not offene_halte(sys.argv[1]):
            sys.exit('Nichts freizugeben: %s hat keinen offenen Halt' % sys.argv[1])
        vermerken(sys.argv[1], 'freigabe', sys.argv[3].strip())
        print('FREIGEGEBEN %s, vermerkt in %s' % (sys.argv[1], halt_datei()))
        return
    args = [a for a in sys.argv[1:] if a != '--pruefen']
    nur_pruefen = '--pruefen' in sys.argv
    if len(args) != 1 or args[0].startswith('-'):
        sys.exit('Aufruf: waffe_messen.py <waffe> [--pruefen | --freigeben "<Grund>"]')
    waffe = args[0]
    if not GODOT:
        umgebung_fehlt('Godot nicht gefunden (GODOT setzen)')
    for p in ('daten/held.bin', 'daten/kampf-bewegungen.bin', 'daten/stab-bewegungen.bin', 'daten/gegenstaende.json'):
        if not os.path.exists(os.path.join(REPO, 'godot', p)):
            umgebung_fehlt('godot/%s fehlt (Kaufmodelle)' % p)
    alte = offene_halte(waffe)
    if len(alte) >= HALTE_BIS_SPERRE and not nur_pruefen:
        print('GESPERRT: %s hielt schon %d-mal an. Bello klärt die Ursache und gibt mit --freigeben "<Grund>" frei (%s)\n  %s' % (waffe, len(alte), halt_datei(), '\n  '.join('%s: %s' % (e['datum'], e['halt']) for e in alte)))
        sys.exit(1)
    aus = os.environ.get('AUS') or tempfile.mkdtemp(prefix='waffe_%s_' % waffe)
    os.makedirs(aus, exist_ok=True)
    print('Waffe %s, Protokolle in %s' % (waffe, aus))
    try:
        alt, neu, key, angriff, weiten, belege = messen(waffe, aus)
        weite = min(weiten.values())
        print('Gemessen: reichweite_treffer %s, eingetragen wird die kleinste' % ', '.join('%s %.2f' % x for x in weiten.items()))
        anders = zeige(alt, neu, key)
        if nur_pruefen:
            print('PRUEFEN %s: %s' % (waffe, 'eingetragene Werte stimmen' if not anders else '%d Werte weichen ab, Ursache melden' % anders))
            sys.exit(1 if anders else 0)
        uebernehmen(neu, key, angriff, weite, belege)
    except Halt as h:
        print(h)
        if not nur_pruefen and vermerken(waffe, 'halt', str(h)) >= HALTE_BIS_SPERRE:
            print('GESPERRT: zweiter Halt an %s' % waffe)
        sys.exit(1)
    print('EINGETRAGEN %s: %s' % (key, '%d Werte geändert' % anders if anders else 'dieselben Werte wie vorher'))
    rot = 0
    for name, gut, zeilen in prueflaeufe(waffe, aus, any(g['id'] == waffe and isinstance(g.get('grip_l_lokal'), list) for g in json.loads(lies(KATALOG))['gegenstaende'])):
        rot += not gut
        print('%s %s' % ('GRUEN' if gut else 'ROT  ', name))
        for z in zeilen[:8]:
            print('    ' + z[:300])
    b = bilder(waffe, aus)
    ohne = [g for g in BILDER_GEGEN if not any(f.startswith(g) for f in b)]
    rot += bool(ohne)
    print('BILDER %d: %s%s' % (len(b), ', '.join(b), '; KEINE gegen %s (Protokoll stich_ebene_kampf.txt)' % ', '.join(ohne) if ohne else ''))
    print('FERTIG %s: %s. Jetzt die Bilder ansehen: Berührt der treffende Teil, steckt kein Stiel im Körper?' % (waffe, 'alles grün' if not rot else '%d rot' % rot))
    sys.exit(2 if rot else 0)


if __name__ == '__main__':
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    main()
