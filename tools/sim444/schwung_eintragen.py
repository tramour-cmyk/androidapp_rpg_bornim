#!/usr/bin/env python3
# (10) Chef 20.12., 17:11: trägt den gemessenen Schwung der Waffenhiebe (godot/tests/schwung_mess.gd, Zeilen „SCHWUNG <Modell[:Kit]> <JSON>“)
# nach werte.json arena.schwung_je_art ein, die Arme der Gegner (Zeilen „ARME …“) nach arena.arme_je_art. Keine Zahl von Hand. Was die Messdatei nicht nennt, bleibt stehen.
# Waffen des Helden trägt tools/sim444/waffe_messen.py ein (docs/regeln/2188-regelseite.md 3a); es benutzt schwuenge().
# Aufruf im Repo: python3 tools/sim444/schwung_eintragen.py Messdatei
import json, sys

from form_eintragen import WERTE, lies, schreibe, setze

MIT_KIT = ('Goblin:', 'Kobold:')     # je Nummer eine andere Ausrüstung (arena.kit_je_nr); die übrigen Arten unter ihrem Namen


def schwuenge(zeilen):
    """({Schlüssel: Hiebe}, {Schlüssel: Arme}) aus den Zeilen der Messung."""
    neu, arme = {}, {}
    for z in zeilen:
        if z.startswith('SCHWUNG '):
            _, key, js = z.rstrip('\n').split(' ', 2)
            hiebe = json.loads(js)
            if not key.startswith('held:') and not key.startswith(MIT_KIT):
                key = key.split(':')[0]
                hiebe = {n: {'bahn': h['bahn'], 's': h['s']} for n, h in hiebe.items() if n == 'Hieb'}     # Schlagform steht in form_je_art
            neu[key] = hiebe
        elif z.startswith('ARME '):
            _, key, js = z.rstrip('\n').split(' ', 2)
            arme[key if key.startswith(MIT_KIT) else key.split(':')[0]] = json.loads(js)
    return neu, arme


def main():
    with open(sys.argv[1], encoding='utf-8') as f:
        neu, arme = schwuenge(f)
    if not neu:
        sys.exit('keine SCHWUNG-Zeilen in ' + sys.argv[1])
    text = lies(WERTE)
    for block, was in (('schwung_je_art', neu), ('arme_je_art', arme)):
        for k, v in was.items():
            text = setze(text, block, k, v)
    json.loads(text)
    schreibe(WERTE, text)
    print('schwung_je_art neu gemessen: ' + ', '.join(sorted(neu)))


if __name__ == '__main__':
    main()
