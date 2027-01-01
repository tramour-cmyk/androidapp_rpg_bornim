#!/usr/bin/env python3
# 2.3 Vorstoß B (Chef 10.12., 06:09): trägt die Körperformen aus der Messung (godot/tests/mass_2188.gd, Zeilen „FORMJ <Schlüssel>
# <JSON>“) nach werte.json arena.form_je_art ein. Keine Zahl von Hand. Was die Messdatei nicht nennt, bleibt Zeichen für Zeichen stehen.
# Waffen des Helden trägt tools/sim444/waffe_messen.py ein (docs/regeln/2188-regelseite.md 3a); es benutzt setze() und formen().
# Aufruf im Repo: python3 tools/sim444/form_eintragen.py Messdatei [Schlüssel]     (mit Schlüssel nur diese eine Figur)
import json, os, re, sys

WERTE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'werte.json')


def lies(pfad):
    with open(pfad, encoding='utf-8', newline='') as f:     # Zeilenenden bleiben, wie sie sind
        return f.read()


def schreibe(pfad, text):
    with open(pfad, 'w', encoding='utf-8', newline='') as f:
        f.write(text)


def _glied(text, auf, name):
    """Im Objekt ab der Klammer [auf]: (Anfang, Ende) des Werts von [name], sonst (None, Ende des letzten Werts)."""
    leer = re.compile(r'\s*')
    lese = json.JSONDecoder().raw_decode
    i = leer.match(text, auf + 1).end()
    ende = auf + 1
    while text[i] != '}':
        schluessel, i = lese(text, i)
        ab = leer.match(text, leer.match(text, i).end() + 1).end()     # hinter dem Doppelpunkt
        _, ende = lese(text, ab)
        if schluessel == name:
            return ab, ende
        i = leer.match(text, ende).end()
        if text[i] == ',':
            i = leer.match(text, i + 1).end()
    return None, ende


def setze(text, block, schluessel, wert):
    """werte.json [text] mit arena.[block].[schluessel] = [wert]; alles andere bleibt Zeichen für Zeichen, auch die Zeilenenden."""
    zeile = '\r\n' if '\r\n' in text else '\n'
    auf = text.index('{')
    for name in ('arena', block):
        auf, _ = _glied(text, auf, name)
        if auf is None:
            raise KeyError('werte.json: %s fehlt' % name)
    neu = json.dumps(wert, ensure_ascii=False, indent=1).replace('\n', zeile + '   ')     # drei Ebenen tief, ein Zeichen je Ebene
    ab, ende = _glied(text, auf, schluessel)
    if ab is not None:
        return text if json.loads(text[ab:ende]) == wert else text[:ab] + neu + text[ende:]
    komma = '' if ende == auf + 1 else ','
    return '%s%s%s   %s: %s%s' % (text[:ende], komma, zeile, json.dumps(schluessel, ensure_ascii=False), neu, text[ende:])


def formen(zeilen):
    """{Schlüssel: Form} aus den FORMJ-Zeilen; je Schlüssel gilt die erste."""
    aus = {}
    for z in zeilen:
        if z.startswith('FORMJ '):
            key, js = z[6:].split(' {', 1)
            aus.setdefault(key, json.loads('{' + js))
    return aus


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit('Aufruf: form_eintragen.py Messdatei [Schlüssel]')
    with open(sys.argv[1], encoding='utf-8') as f:
        alle = formen(f)
    if len(sys.argv) == 3:
        alle = {k: v for k, v in alle.items() if k == sys.argv[2]}
    if not alle:
        sys.exit('keine passenden FORMJ-Zeilen in ' + sys.argv[1])
    text = lies(WERTE)
    for k, v in alle.items():
        text = setze(text, 'form_je_art', k, v)
    json.loads(text)
    schreibe(WERTE, text)
    print('form_je_art eingetragen: ' + ', '.join(sorted(alle)))


if __name__ == '__main__':
    main()
