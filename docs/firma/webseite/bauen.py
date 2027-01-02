#!/usr/bin/env python3
"""Baut die Webseite bornwire.de (252) aus inhalt/*.html in einen Ausgabeordner.

Aufruf: python3 docs/firma/webseite/bauen.py <ausgabe> [--entwurf]

Name, Anschrift und Telefon kommen nie in Git (docs/firma/README.md), sondern beim Hochladen aus den
GitHub-Secrets BORNWIRE_INHABER, BORNWIRE_ANSCHRIFT (Zeilen mit "|" getrennt) und BORNWIRE_TELEFON (darf fehlen).
Ohne sie bricht das Bauen ab; mit --entwurf stehen Platzhalter in «…» da (Vorschau).
"""
import hashlib, html, os, secrets, shutil, sys
from pathlib import Path

HIER = Path(__file__).resolve().parent
EMAIL = "kontakt@bornwire.de"
# Store-Seite (5.1): solange leer, steht "Bald bei Google Play" ohne Link; mit Adresse wird es ein Link zum Store
STORE_URL = ""
STORE_TEXT = {"de": ("Bald bei Google Play", "Bei Google Play"), "en": ("Coming soon to Google Play", "Get it on Google Play")}

# Seite: (Datei im Ausgabeordner, Sprache, Titel, Inhalt, Gegenstück in der anderen Sprache, Beschreibung für Suchmaschinen)
SEITEN = [
    ("index.html", "de", "Chroniken von Bornim · Düsteres 3D-Rollenspiel für Android · BornWire TCS", "start.de.html", "en/index.html",
     "Handgemachtes 3D-Rollenspiel fürs Handy: Kamera zum Drehen und Zoomen, taktischer Kampf, sichtbare Monster — Kapitel 1 kostenlos, offline, ohne Werbung."),
    ("en/index.html", "en", "Chronicles of Bornim · Dark 3D Android RPG · BornWire TCS", "start.en.html", "index.html",
     "Handcrafted 3D dark fantasy RPG built for mobile: rotate and zoom the world, tactical combat, visible monsters — Chapter 1 free, offline, no ads."),
    ("impressum.html", "de", "Impressum · BornWire TCS", "impressum.html", "en/legal.html", ""),
    ("en/legal.html", "en", "Legal notice · BornWire TCS", "impressum.en.html", "impressum.html", ""),
    ("datenschutz.html", "de", "Datenschutz · BornWire TCS", "datenschutz.de.html", "en/privacy.html", ""),
    ("en/privacy.html", "en", "Privacy policy · BornWire TCS", "datenschutz.en.html", "datenschutz.html", ""),
]
# „Tester gesucht“ (366) hängt an der Startseite; online erst, wenn der Chef es freigibt (Chefsache 142.2).
# Dazu gehört der Testerzugang (tester.php): gemeinsames Passwort, Rückmeldung in eine Datei auf dem Webspace. Passwort und Abrufschlüssel
# kommen beim Hochladen aus den Secrets TESTER_PASSWORT und TESTER_ABRUF, in die Seite kommen nur Prüfsummen.
TESTER_ONLINE = False
TESTER = {"start.de.html": "tester.de.html"}     # nur deutsch, bis es englische Fragen gibt
TESTER_SEITE = ("tester.php", "de", "Testerzugang · BornWire TCS", "testerzugang.de.html", "en/index.html", "")
SCHLUSS = '<div class="schluss">'     # davor steht der Testeraufruf
RUNDEN = 200000
# Fuß: (Zeile links, Impressum, Datei, Datenschutz, Datei)
FUSS = {"de": ("Ein Spiel von BornWire TCS · © 2026", "Impressum", "impressum.html", "Datenschutz", "datenschutz.html"),
        "en": ("A game by BornWire TCS · © 2026", "Legal notice", "en/legal.html", "Privacy policy", "en/privacy.html")}

# Kopf mit Logo und Sprachwahl: auf der Startseite liegt er im Banner ({{KOPF}} im Inhalt), sonst steht er als Leiste über dem Text
KOPF = """  <header class="kopf">
    <a href="{w}{start}"><img src="{w}bilder/quer-dunkel.svg" alt="BornWire TCS"></a>
    <span class="sprache">{umschalter}</span>
  </header>"""

RAHMEN = """<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{titel}</title>
{beschreibung}<link rel="icon" href="{w}bilder/favicon.ico">
<link rel="apple-touch-icon" href="{w}bilder/zeichen-192.png">
<link rel="alternate" hreflang="{anderslang}" href="https://bornwire.de/{anders}">
<link rel="stylesheet" href="{w}stil.css?v={stand}">
</head>
<body>

{inhalt}

<footer class="fuss">
  <div class="weit">
    <span>{fusszeile}</span>
    <span class="r">
      <a href="{w}{imdatei}">{impressum}</a>
      <a href="{w}{dsdatei}">{datenschutz}</a>
    </span>
  </div>
</footer>
</body>
</html>
"""


def angaben(entwurf):
    werte = {k: os.environ.get("BORNWIRE_" + k, "").strip() for k in ("INHABER", "ANSCHRIFT", "TELEFON")}
    fehlt = [k for k in ("INHABER", "ANSCHRIFT") if not werte[k]]
    if fehlt and not entwurf:
        sys.exit("Secret fehlt: " + ", ".join("BORNWIRE_" + k for k in fehlt))
    inhaber = html.escape(werte["INHABER"] or "«Vorname Nachname»")
    anschrift = "<br>".join(html.escape(z.strip()) for z in (werte["ANSCHRIFT"] or "«Straße Nr.»|«PLZ Ort»").split("|"))
    tel_de = f"<br>Telefon: {html.escape(werte['TELEFON'])}" if werte["TELEFON"] else ""
    tel_en = f"<br>Phone: {html.escape(werte['TELEFON'])}" if werte["TELEFON"] else ""
    store = {}
    for lang, (bald, jetzt) in STORE_TEXT.items():
        store["{{STORE_" + lang.upper() + "}}"] = (f'<a class="bald" href="{html.escape(STORE_URL)}">{jetzt}</a>' if STORE_URL
                                                   else f'<span class="bald">{bald}</span>')
    return {**store, "{{INHABER}}": inhaber, "{{ANSCHRIFT}}": anschrift, "{{EMAIL}}": EMAIL,
            "{{TELEFON_DE}}": tel_de, "{{TELEFON_EN}}": tel_en}


def zugang(ziel, entwurf):
    """zugang.php: Prüfsummen von Testerpasswort und Abrufschlüssel (pbkdf2, je Bau neues Salz)"""
    zeilen = []
    for name, secret in (("tester", "TESTER_PASSWORT"), ("abruf", "TESTER_ABRUF")):
        wort = os.environ.get(secret, "").strip() or ("entwurf" if entwurf else "")
        if not wort:
            sys.exit("Secret fehlt: " + secret)
        salz = secrets.token_hex(16)
        pruef = hashlib.pbkdf2_hmac("sha256", wort.encode(), salz.encode(), RUNDEN).hex()
        zeilen.append(f"  '{name}' => ['hash' => '{pruef}', 'salz' => '{salz}', 'runden' => {RUNDEN}],")
    (ziel / "zugang.php").write_text("<?php\nreturn [\n" + "\n".join(zeilen) + "\n];\n", encoding="utf-8")


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    ziel = Path(sys.argv[1])
    entwurf = "--entwurf" in sys.argv
    ersetzen = angaben(entwurf)
    tester = TESTER_ONLINE or entwurf
    if ziel.exists():
        shutil.rmtree(ziel)
    for ordner in ("bilder", "schrift"):
        shutil.copytree(HIER / ordner, ziel / ordner)
    shutil.copy(HIER / "stil.css", ziel / "stil.css")
    shutil.copy(HIER / "htaccess", ziel / ".htaccess")
    # Bestätigungsdatei der Google Search Console (142.4): muss dauerhaft oben auf dem Server liegen
    for datei in HIER.glob("google*.html"):
        shutil.copy(datei, ziel / datei.name)
    # Stand der Gestaltung in der Adresse: ohne ihn nimmt ein Handy nach einer Änderung noch die alte stil.css aus dem Zwischenspeicher
    stand = hashlib.sha256((HIER / "stil.css").read_bytes()).hexdigest()[:10]
    if tester:
        for datei in (HIER / "php").glob("*.php"):
            shutil.copy(datei, ziel / datei.name)
        zugang(ziel, entwurf)
    for datei, lang, titel, quelle, anders, beschreibung in SEITEN + ([TESTER_SEITE] if tester else []):
        w = "../" * datei.count("/")
        inhalt = (HIER / "inhalt" / quelle).read_text(encoding="utf-8")
        if quelle in TESTER and tester:
            aufruf = (HIER / "inhalt" / TESTER[quelle]).read_text(encoding="utf-8")
            assert inhalt.count(SCHLUSS) == 1
            inhalt = inhalt.replace(SCHLUSS, aufruf + "\n" + SCHLUSS)
        if lang == "de":
            umschalter = f'<b>DE</b><span>|</span><a href="{w}{anders}">EN</a>'
        else:
            umschalter = f'<a href="{w}{anders}">DE</a><span>|</span><b>EN</b>'
        kopf = KOPF.format(w=w, start="en/index.html" if lang == "en" else "index.html", umschalter=umschalter)
        if "{{KOPF}}" in inhalt:
            inhalt = inhalt.replace("{{KOPF}}", kopf)
        else:
            inhalt = f'<div class="kopf-leiste">\n{kopf}\n</div>\n' + inhalt
        inhalt = inhalt.replace("{w}", w)
        for alt, neu in ersetzen.items():
            inhalt = inhalt.replace(alt, neu)
        if "{{" in inhalt:
            sys.exit(f"{quelle}: unbekannter Platzhalter")
        fusszeile, impressum, imdatei, datenschutz, dsdatei = FUSS[lang]
        meta = f'<meta name="description" content="{html.escape(beschreibung)}">\n' if beschreibung else ""
        seite = RAHMEN.format(lang=lang, titel=titel, w=w, stand=stand, anderslang="en" if lang == "de" else "de", beschreibung=meta,
                              anders=anders.replace("index.html", ""), inhalt=inhalt.rstrip(), fusszeile=fusszeile,
                              impressum=impressum, imdatei=imdatei, datenschutz=datenschutz, dsdatei=dsdatei)
        if datei.endswith(".php"):
            seite = "<?php require __DIR__ . '/testlogik.php'; ?>\n" + seite.replace("<head>", '<head>\n<meta name="robots" content="noindex">', 1)
        (ziel / datei).parent.mkdir(parents=True, exist_ok=True)
        (ziel / datei).write_text(seite, encoding="utf-8")
    print(f"gebaut: {ziel} ({len(SEITEN)} Seiten)")


if __name__ == "__main__":
    main()
