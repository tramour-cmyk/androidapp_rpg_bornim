#!/usr/bin/env python3
# waffe_messen.py ohne Godot: Die Läufe sind durch erfundene Zeilen ersetzt, alle Dateien liegen in einem Wegwerfordner. Geprüft wird,
# dass jeder Halt der Endfassung anhält und nichts schreibt, dass nur die Waffe geändert wird und dass der zweite Halt sperrt.
# Aufruf: python3 tools/sim444/waffe_messen_test.py   -> „WAFFE_MESSEN n Prüfungen, 0 Fehler“
import contextlib, copy, io, json, os, sys, tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import waffe_messen as W

KEY = 'held:FIGHTER:axt'
LINIE = [0.7, 0.0, 0.8, 1.7, 0.0, 0.8, 0.0]
BLATT = [1.4, 0.0, 0.8, 1.6, 0.0, 0.7, 0.02]
FORM = {'haltung': 'Ruhe', 'kampf': {'schild': [], 'waffe': [LINIE]},
        'angriffe': {h: {'t': 0.5, 'spitze': [LINIE, BLATT], 'leib': []} for h in ('HiebA', 'HiebB')}}
SCHWUNG = {h: {'s': 1.0, 'bahn': [[0.0, LINIE, BLATT], [0.498, LINIE, BLATT], [0.6, LINIE, BLATT]]} for h in ('HiebA', 'HiebB')}
WERTE = {'zweihand_haltung': {'hiebe': ['HiebA', 'HiebB']}, 'arena': {
    'angriffe_je_art': {KEY: ['große Waffe'], 'held:FIGHTER:zwei': ['Schwerthieb', 'Stich']},
    'form_je_art': {KEY: {'alt': 1}, 'Wolf': {'r': 0.10}}, 'kapsel_je_art': {KEY: {'r': 0.3}, 'Wolf': {'r': 1.0}},
    'reichweite_je_figur': {KEY: {'große Waffe': 1.0}}, 'schwung_je_art': {'Wolf': {}}}}

n = fehler = 0


def pruefe(ok, was):
    global n, fehler
    n += 1
    if not ok:
        fehler += 1
        print('FEHLER', was)


def form_zeilen(form=FORM, weiten=(1.31, 1.25), t='0.50'):
    return ['FORM %s haltung Ruhe | koerper breite 0.72 -> kapsel r 0.36 laenge 0.18 achse laengs vorn 0.38 | mit schild' % KEY] \
        + ['ANGRIFF %s %s treffer %s s reichweite_treffer %.2f | weiteste 9.99 bei 0.90 s' % (KEY, h, t, w) for h, w in zip(('HiebA', 'HiebB'), weiten)] \
        + ['FORMJ %s %s' % (KEY, json.dumps(form))]


def anders(x, *weg, wert):
    x = copy.deepcopy(x)
    y = x
    for k in weg[:-1]:
        y = y[k]
    if wert is None:
        del y[weg[-1]]
    else:
        y[weg[-1]] = wert
    return x


def lauf(waffe='axt', form=None, schwung=SCHWUNG, ende=0, arg=()):
    """(Ende, Ausgabe) eines Befehls mit erfundenen Messungen."""
    def godot(skript, aus, bild=False, **umg):
        if skript == 'mass_2188':
            return ende, form or form_zeilen()
        if skript == 'schwung_mess':
            return 0, ['SCHWUNG %s %s' % (KEY, json.dumps(schwung))]
        if bild:
            for g in W.BILDER_GEGEN:
                open(os.path.join(aus, g + '_treffer1.png'), 'w').close()
        return 0, []
    W.godot = godot
    sys.argv = ['waffe_messen.py', waffe, *arg]
    aus = io.StringIO()
    try:
        with contextlib.redirect_stdout(aus):
            W.main()
        code = 0
    except SystemExit as e:
        code = e.code
    return code, aus.getvalue()


with tempfile.TemporaryDirectory() as t:
    for name in ('WERTE', 'DATEN', 'KATALOG', 'MESS', 'SOLL', 'LISTE', 'REGELWERTE'):
        setattr(W, name, os.path.join(t, name))
    W.REPO, W.GODOT = t, 'godot'
    W.halt_datei = lambda: os.path.join(t, 'halt.json')
    os.environ['AUS'] = os.path.join(t, 'aus')
    for p in ('held.bin', 'kampf-bewegungen.bin', 'stab-bewegungen.bin', 'gegenstaende.json'):
        os.makedirs(os.path.join(t, 'godot', 'daten'), exist_ok=True)
        open(os.path.join(t, 'godot', 'daten', p), 'w').close()
    W.schreibe(W.WERTE, json.dumps(WERTE, ensure_ascii=False, indent=1).replace('\n', '\r\n') + '\r\n')
    W.schreibe(W.KATALOG, json.dumps({'gegenstaende': [{'id': 'axt', 'grip_l_lokal': [0, 0, 0]}]}))
    W.schreibe(W.MESS, 'FORM Wolf x\r\nFORM %s alt\r\nFORMJ %s {"alt":1}\nFORMJ Wolf {}\n' % (KEY, KEY))
    W.schreibe(W.SOLL, 'vor\nconst JE_FIGUR := {"%s": {"große Waffe": 1.0}, "Wolf": {"Biss": 2.0}}     # Maße {m}\nconst WAFFE := {"stab": [["Stab"], 0]}\nnach\n' % KEY)
    W.schreibe(W.LISTE, 'alt\n')
    W.schreibe(W.REGELWERTE, '')
    dateien = ('WERTE', 'MESS', 'SOLL', 'LISTE')
    stand = lambda: {d: W.lies(getattr(W, d)) for d in dateien}
    vorher = stand()

    # jeder Halt: Ende 1, Grund genannt, nichts geschrieben
    ohne_waffe = anders(FORM, 'kampf', 'waffe', wert=[])
    for was, kw, grund in (
            ('keine Waffe in der Hand', {'form': form_zeilen(ohne_waffe)}, 'keine Waffe in der Hand'),
            ('Hieb fehlt in der Form', {'form': form_zeilen(anders(FORM, 'angriffe', 'HiebB', wert=None))}, 'erwarteter Hieb fehlt'),
            ('Hieb fehlt im Schwung', {'schwung': anders(SCHWUNG, 'HiebB', wert=None)}, 'erwarteter Hieb fehlt'),
            ('Schwung ohne Blatt', {'schwung': {h: {'s': 1.0, 'bahn': [b[:2] for b in s['bahn']]} for h, s in SCHWUNG.items()}}, 'verschiedene Waffenteile'),
            ('Blatt im Schwung größer', {'schwung': json.loads(json.dumps(SCHWUNG).replace('1.6', '1.9'))}, 'verschieden groß'),
            ('Schwung woanders', {'schwung': json.loads(json.dumps(SCHWUNG).replace('0.8', '1.3').replace('0.7, 0.02', '1.2, 0.02'))}, 'neben der Form'),
            ('Reichweite zur falschen Zeit', {'form': form_zeilen(t='0.90')}, 'der Aufschlag der Form'),
            ('Werkzeug endet mit Fehler', {'ende': 1}, 'endet mit 1'),
            ('nicht angemeldet', {'waffe': 'neu'}, 'angriffe_je_art'),
            ('zwei Angriffsarten', {'waffe': 'zwei'}, '2 Angriffsarten')):
        code, aus = lauf(**kw)
        pruefe(code == 1 and grund in aus and 'HALT' in aus, '%s: Ende %s, %s' % (was, code, aus))
        pruefe(stand() == vorher, was + ': hat geschrieben')
        pruefe(not os.path.exists(W.DATEN) or W.lies(W.DATEN) == vorher['WERTE'], was + ': daten/werte.json nicht zurückgestellt')
        os.remove(W.halt_datei())

    # fremder Schlüssel
    try:
        W.nur_die_waffe(vorher['WERTE'], W.setze(vorher['WERTE'], 'kapsel_je_art', 'Wolf', {'r': 2.0}), KEY)
        pruefe(False, 'fremder Schlüssel nicht bemerkt')
    except W.Halt as h:
        pruefe('kapsel_je_art.Wolf' in str(h), 'fremder Schlüssel: %s' % h)

    # Sperre nach zweimal Halt; --pruefen zählt nicht
    lauf(ende=1, arg=('--pruefen',))
    pruefe(W.halte() == {}, '--pruefen zählt als Halt')
    lauf(ende=1)
    pruefe('GESPERRT' in lauf(ende=1)[1], 'zweiter Halt sperrt nicht')
    code, aus = lauf()
    pruefe(code == 1 and 'GESPERRT' in aus and stand() == vorher, 'gesperrte Waffe läuft trotzdem')
    # Freigabe: nichts wird gelöscht, gezählt wird ab der letzten Freigabe; ein guter Lauf räumt auch nichts weg
    pruefe(lauf(arg=('--freigeben', ' '))[0] != 0 and len(W.offene_halte('axt')) == 2, 'Freigabe ohne Grund geht durch')
    code, aus = lauf(arg=('--freigeben', 'Probe'))
    e = W.halte()['axt']
    pruefe(code == 0 and ['halt' in x for x in e] == [True, True, False] and e[2]['freigabe'] == 'Probe' and all(x['datum'] for x in e), 'Freigabe: Ende %s, %s' % (code, e))
    pruefe(W.offene_halte('axt') == [] and lauf(arg=('--freigeben', 'Probe'))[0] != 0 and W.halte()['axt'] == e, 'zweite Freigabe ohne neuen Halt geht durch')
    pruefe('GESPERRT' not in lauf(ende=1)[1] and len(W.offene_halte('axt')) == 1, 'nach der Freigabe zählen alte Halte mit')
    halte_vorher = W.halte()

    # Vergleich schreibt nichts, der gute Lauf trägt nur die Waffe ein, der zweite ändert nichts
    code, aus = lauf(arg=('--pruefen',))
    pruefe(code == 1 and stand() == vorher, '--pruefen: Ende %s oder geschrieben' % code)
    code, aus = lauf()
    nach = stand()
    a = json.loads(nach['WERTE'])['arena']
    pruefe(code == 0, 'guter Lauf: Ende %s, %s' % (code, aus))
    pruefe(W.halte() == halte_vorher, 'guter Lauf löscht Halte')
    pruefe(a['reichweite_je_figur'][KEY] == {'große Waffe': 1.25}, 'nicht die kleinste reichweite_treffer: %s' % a['reichweite_je_figur'])
    pruefe(a['kapsel_je_art'][KEY] == {'r': 0.36, 'laenge': 0.18, 'achse': 'laengs', 'vorn': 0.38} and a['form_je_art'][KEY] == FORM and a['schwung_je_art'][KEY] == SCHWUNG, 'Werte falsch eingetragen')
    pruefe(nach['WERTE'].count('\n') == nach['WERTE'].count('\r\n') and '"r": 0.1\r\n' in nach['WERTE'], 'Zeilenenden oder fremde Zeilen geändert')
    pruefe(W.lies(W.DATEN) == nach['WERTE'], 'godot/daten/werte.json ist nicht die neue')
    pruefe(nach['SOLL'] == vorher['SOLL'].replace('1.0}, "Wolf"', '1.25}, "Wolf"').replace('0]}', '0], "axt": [["große Waffe"], 0]}'), 'Sollwerte: ' + nach['SOLL'])
    pruefe(nach['MESS'].startswith('FORM Wolf x\r\nFORM %s haltung' % KEY) and nach['MESS'].endswith('\r\nFORMJ Wolf {}\n') and '"alt"' not in nach['MESS'], 'Messprotokoll: ' + nach['MESS'])
    code, aus = lauf()
    pruefe(code == 0 and 'dieselben Werte' in aus and stand() == nach, 'zweiter Lauf ändert etwas')
    pruefe(lauf(arg=('--pruefen',))[0] == 0, '--pruefen nach dem Eintragen nicht grün')

    # scheitert regelwerte.py, bleibt alles, wie es war
    W.schreibe(W.REGELWERTE, 'raise SystemExit(1)')
    code, _ = lauf(form=form_zeilen(weiten=(1.5, 1.4)))
    pruefe(code == 1 and stand() == nach and W.lies(W.DATEN) == nach['WERTE'], 'halb geschrieben nach Fehler in regelwerte.py')

print('WAFFE_MESSEN %d Prüfungen, %d Fehler' % (n, fehler))
sys.exit(1 if fehler else 0)
