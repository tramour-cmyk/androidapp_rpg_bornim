#!/usr/bin/env python3
"""Baut drei Entwürfe der Startseite von bornwire.de (Gesamtprojektplan 5.1, Release-Plan Block E) als fertige HTML-Dateien.

Aufruf im Repo: python3 docs/firma/webseite-entwurf-51/bauen_entwuerfe.py <ausgabe>
Ergebnis: <ausgabe>/entwurf-a|b|c/ mit index.html (Deutsch), en.html (Englisch), bilder/, schrift/.

Nur Entwurf: nichts hiervon wird hochgeladen (webseite.yml sieht nur docs/firma/webseite/).
Versprechen: nur, was am Bau belegt ist (C:/Bornim/ergebnisse/webseite/bericht.md, Tabelle der Versprechen).
Wortlaute zum Spiel: README.md (Steckbrief), docs/firma/webseite-texte-2521.md (Absatz 1), godot/daten/texte.json aboutText,
Datenschutzerklärung Abschnitt 2. Englisch der README-Sätze und alle Werbezeilen sind Vorschläge des Werbetexters.
Schrift: Alegreya wie im Spiel (godot/kampf/schrift, OFL), keine Schrift und kein Bild aus dem Netz.
"""
import shutil, sys
from pathlib import Path

HIER = Path(__file__).resolve().parent
REPO = HIER.parents[2]
ALT = REPO / "docs/firma/webseite/bilder"
NEU = HIER / "bilder"          # neue Aufnahmen (Schritt 3); fehlt eine, gilt das alte Bild
SCHRIFT = REPO / "godot/kampf/schrift"

# Bildplätze: Name -> (neue Datei, alte Datei als Ersatz)
BILDER = {
    "banner": ("banner-neu.webp", "buehne-breit.webp"),
    "dorf": ("dorf-abend.webp", "gross-markt.webp"),
    "kampf": ("kampf.webp", "gross-fluesterwald.webp"),
    "zauber": ("zauber.webp", "gross-tiefer-wald.webp"),
    "tempel": ("tempel.webp", "gross-bornim.webp"),
    "hoehle": ("hoehle.webp", "gross-hoehle.webp"),
    "gasthaus": ("gasthaus.webp", "gross-gasthaus.webp"),
    "wald": ("wald.webp", "gross-tiefer-wald.webp"),
}

T = {
    "de": {
        "lang": "de", "datei": "index.html", "anders": "en.html", "umschalter": '<b>DE</b> | <a href="en.html">EN</a>',
        "titel": "Chroniken von Bornim", "kapitel": "Kapitel 1: Der Blutzahn-Stamm", "kicker": "Rollenspiel für Android",
        "satz": "Ein düsteres Rollenspiel für Erwachsene: eigene Geschichte, taktischer Kampf, von Anfang an fürs Handy gebaut.",
        "alter": "Düstere Fantasy mit Blut und Kampf. Von uns empfohlen ab 16 Jahren.",
        "alter_kurz": "Empfohlen ab 16",
        "store": "Bald bei Google Play", "platzhalter": "Platzhalter: der Store-Eintrag steht noch aus",
        "wort": "Unser Wort",
        "versprechen": [("Kapitel 1 kostenlos", "Das ganze erste Kapitel, ohne Kauf."),
                        ("Keine Werbung", "Kein Banner, kein Video, nie."),
                        ("Läuft ohne Internet", "Die App hat keinen Zugang zum Internet."),
                        ("Keine Datensammlung", "Kein Konto, kein Tracking. Was du spielst, bleibt auf deinem Gerät."),
                        ("Kein Standort", "Die App fragt nicht, wo du bist."),
                        ("Keine Beutekisten", "Nichts zu kaufen, was dich stärker macht.")],
        "eid": ["Kostenlos.", "Ohne Werbung.", "Ohne Internet.", "Ohne deine Daten."],
        "beweis": "Die App hat keinen Zugang zum Internet und schickt uns keine Daten.",
        "darf_kopf": "Was die App auf deinem Handy darf", "ja": "ja", "nein": "nein",
        "darf": [("Internet", False), ("Standort", False), ("Kamera und Mikrofon", False), ("Kontakte und Dateien", False),
                 ("Werbe-Kennung", False), ("Rütteln bei Treffern", True)],
        "erwartet": "Was dich erwartet",
        "punkte": [("dorf", "Eine Welt voller Details", "Das Gras wiegt sich im Wind, Hühner und Kaninchen laufen vor dir davon, und jedes Tier hört man erst, wenn man näher kommt. Nachts reicht der Blick nur so weit wie das Licht."),
                   ("kampf", "Jeder Kampf ist eine Entscheidung", "Der Gegner zeigt, was er vorhat: Der Wolf duckt sich zum Sprung, der Hauptmann holt aus. Du antwortest mit Angriff oder Abwehr, und im Moment des Schlags weichst du selbst aus, parierst oder hebst den Schild."),
                   ("zauber", "Du wirst, was du tust", "Keine Klasse zu Beginn: Was du benutzt, wird besser; am Ende jedes Rangs wartet eine Prüfung. Die Regeln sind unser eigenes Bornimer Rollenspielsystem.")],
        "geschichte_kopf": "Der Blutzahn-Stamm",
        "geschichte": "In der Nacht, in der du im Gasthaus von Bornim schläfst, überfallen die Goblins des Blutzahn-Stamms den Tempel. Sie verschleppen Schwester Lyra und rauben das Sonnenamulett, das das Dorf seit hundert Jahren vor der Finsternis schützt. Am Morgen schickt man dich los: durch den Flüsterwald, zur Blutzahnhöhle, bis vor Hauptmann Grak. Was du bei ihm findest, ist erst der Anfang einer Geschichte.",
        "fair": "Und es bleibt ehrlich: keine Werbung, keine Beutekisten, keine Wartezeiten gegen Geld. Grinden darfst du, musst du nie.",
        "galerie": "Aus dem Spiel", "stand": "Bilder aus dem Spiel. Stand: Dezember 2026",
        "orte": {"banner": "Bornim bei Nacht", "dorf": "Bornim", "kampf": "Flüsterwald", "zauber": "Flüsterwald", "wald": "Tiefer Flüsterwald",
                 "tempel": "Tempel des Morgenlichts", "hoehle": "Blutzahnhöhle", "gasthaus": "Gasthaus »Zum Schlafenden Greif«"},
        "firma": "Ein Spiel von BornWire TCS", "impressum": ("Impressum", "https://bornwire.de/impressum.html"),
        "datenschutz": ("Datenschutz", "https://bornwire.de/datenschutz.html"), "wischen": "Wischen für mehr",
    },
    "en": {
        "lang": "en", "datei": "en.html", "anders": "index.html", "umschalter": '<a href="index.html">DE</a> | <b>EN</b>',
        "titel": "Chronicles of Bornim", "kapitel": "Chapter 1: The Bloodfang Tribe", "kicker": "Role-playing game for Android",
        "satz": "A dark role-playing game for grown-ups: a story of its own, tactical combat, built for the phone from the start.",
        "alter": "Dark fantasy with blood and battle. We recommend it for ages 16 and up.",
        "alter_kurz": "Recommended 16+",
        "store": "Coming soon to Google Play", "platzhalter": "Placeholder: the store page is not live yet",
        "wort": "Our word",
        "versprechen": [("Chapter 1 is free", "The whole first chapter, no purchase."),
                        ("No ads", "No banners, no videos, ever."),
                        ("Plays offline", "The app has no access to the internet."),
                        ("No data collection", "No account, no tracking. What you play stays on your device."),
                        ("No location access", "The app never asks where you are."),
                        ("No loot boxes", "Nothing for sale that makes you stronger.")],
        "eid": ["Free.", "No ads.", "No internet.", "None of your data."],
        "beweis": "The app has no access to the internet and sends us no data.",
        "darf_kopf": "What the app may do on your phone", "ja": "yes", "nein": "no",
        "darf": [("Internet", False), ("Location", False), ("Camera and microphone", False), ("Contacts and files", False),
                 ("Advertising ID", False), ("Vibrate on hits", True)],
        "erwartet": "What awaits you",
        "punkte": [("dorf", "A world full of detail", "Grass sways in the wind, chickens and rabbits scatter before you, and you hear each animal only as you come near. At night you see only as far as the light reaches."),
                   ("kampf", "Every fight is a decision", "Your foe shows what he intends: the wolf crouches to leap, the captain draws back his arm. You answer with attack or defence, and at the moment of the blow you dodge, parry or raise your shield yourself."),
                   ("zauber", "You become what you do", "No class at the start: what you use gets better, and at the end of every rank a trial awaits. The rules are a system of our own, the Bornim Roleplaying System.")],
        "geschichte_kopf": "The Bloodfang Tribe",
        "geschichte": "On the night you sleep at the inn of Bornim, the goblins of the Bloodfang Tribe raid the temple. They carry off Sister Lyra and steal the Sun Amulet, which has shielded the village from the darkness for a hundred years. In the morning you are sent out: through the Whisperwood, to the Bloodfang Cave, all the way to Captain Grak. What you find on him is only the start of a story.",
        "fair": "And it stays honest: no ads, no loot boxes, no pay-to-skip timers. You may grind, but you never have to.",
        "galerie": "From the game", "stand": "Pictures from the game. As of December 2026",
        "orte": {"banner": "Bornim at night", "dorf": "Bornim", "kampf": "Whisperwood", "zauber": "Whisperwood", "wald": "Deep Whisperwood",
                 "tempel": "Temple of the Dawnlight", "hoehle": "Bloodfang Cave", "gasthaus": "The Sleeping Griffin Inn"},
        "firma": "A game by BornWire TCS", "impressum": ("Legal notice", "https://bornwire.de/en/legal.html"),
        "datenschutz": ("Privacy policy", "https://bornwire.de/en/privacy.html"), "wischen": "Swipe for more",
    },
}

GRUND = """
@font-face { font-family: Alegreya; font-weight: 400; font-display: swap; src: url(schrift/alegreya_regular.ttf); }
@font-face { font-family: Alegreya; font-weight: 600; font-display: swap; src: url(schrift/alegreya_semibold.ttf); }
:root { --nacht:#080a10; --blau:#10141d; --linie:#262b38; --text:#ece7dc; --matt:#a39d90; --gold:#e9b14a; --glut:#d9772b; }
* { box-sizing: border-box; margin: 0; }
html { scroll-behavior: smooth; }
body { background: var(--nacht); color: var(--text); font: 19px/1.55 Alegreya, Georgia, serif; -webkit-font-smoothing: antialiased; }
img { display: block; max-width: 100%; }
a { color: var(--gold); text-decoration: none; }
a:hover, a:focus-visible { text-decoration: underline; }
.breit { max-width: 1120px; margin: 0 auto; padding: 0 22px; }
.kopf { display: flex; align-items: center; justify-content: space-between; height: 56px; }
.kopf img { height: 28px; }
.kopf .sprache { font-size: 15px; color: var(--matt); } .kopf .sprache b { color: var(--text); font-weight: 600; } .kopf .sprache a { color: var(--matt); }
.knopf { display: inline-block; background: var(--gold); color: #17110a; font-weight: 600; font-size: 19px; padding: 13px 26px; border-radius: 4px; }
.hinweis { display: inline-block; margin-top: 10px; font-size: 13.5px; color: var(--matt); border: 1px dashed #5a5346; padding: 2px 8px; border-radius: 3px; }
.fuss { border-top: 1px solid var(--linie); padding: 26px 0 34px; margin-top: 64px; font-size: 16px; color: var(--matt); }
.fuss .breit { display: flex; flex-wrap: wrap; gap: 10px 26px; align-items: center; justify-content: space-between; }
.fuss .r { display: flex; gap: 22px; }
h1, h2, h3 { font-weight: 600; line-height: 1.12; }
"""


def kopf(t):
    return f'<header class="breit kopf"><img src="bilder/quer-dunkel.svg" alt="BornWire TCS"><span class="sprache">{t["umschalter"]}</span></header>'


def fuss(t):
    return (f'<footer class="fuss"><div class="breit"><span>{t["firma"]} · © 2026</span><span class="r">'
            f'<a href="{t["impressum"][1]}">{t["impressum"][0]}</a><a href="{t["datenschutz"][1]}">{t["datenschutz"][0]}</a></span></div></footer>')


def store(t):
    return f'<div><span class="knopf">{t["store"]}</span><br><span class="hinweis">{t["platzhalter"]}</span></div>'


def bild(t, platz, klasse=""):
    return f'<img class="{klasse}" src="bilder/{platz}.webp" alt="{t["orte"][platz]}" loading="lazy">'


def galerie(t, plaetze):
    return "".join(f'<figure>{bild(t, p)}<figcaption>{t["orte"][p]}</figcaption></figure>' for p in plaetze)


# ---------------------------------------------------------------- A: Versprechen zuerst
STIL_A = """
.wort { background: var(--blau); border-top: 1px solid var(--linie); border-bottom: 1px solid var(--linie); }
.wort ul { list-style: none; padding: 12px 0; display: grid; grid-template-columns: repeat(6, auto); gap: 6px 18px; justify-content: space-between; }
.wort li { font-weight: 600; font-size: 17px; white-space: nowrap; }
.wort li::before { content: "◆"; color: var(--gold); font-size: 11px; margin-right: 8px; vertical-align: 2px; }
.buehne { position: relative; min-height: 560px; display: flex; align-items: flex-end; overflow: hidden; }
.buehne > img { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; object-position: 60% 50%; }
.buehne::after { content: ""; position: absolute; inset: 0; background: linear-gradient(0deg, var(--nacht) 4%, #080a10cc 34%, #080a1033 70%, #080a1000 100%), linear-gradient(90deg, #080a10d9 0%, #080a1000 70%); }
.buehne .breit { position: relative; z-index: 2; width: 100%; padding-bottom: 46px; padding-top: 180px; }
.buehne .innen { max-width: 600px; }
.kicker { color: var(--gold); font-size: 14px; letter-spacing: 2.5px; text-transform: uppercase; font-weight: 600; }
.buehne h1 { font-size: 58px; color: var(--gold); margin: 8px 0 2px; text-shadow: 0 2px 18px #000; }
.buehne h2 { font-size: 24px; font-weight: 400; margin-bottom: 16px; }
.buehne p { font-size: 21px; margin-bottom: 8px; text-shadow: 0 1px 10px #000; }
.buehne .alter { color: var(--matt); font-size: 17px; margin-bottom: 22px; }
section { padding: 60px 0 0; }
section > .breit > h2 { color: var(--gold); font-size: 34px; margin-bottom: 26px; }
.drei { display: grid; grid-template-columns: repeat(3, 1fr); gap: 26px; }
.drei img { aspect-ratio: 4/5; object-fit: cover; width: 100%; border: 1px solid var(--linie); }
.drei h3 { font-size: 24px; margin: 14px 0 6px; }
.drei p { color: #cfc9bc; }
.sage { display: grid; grid-template-columns: 1fr 1fr; gap: 40px; align-items: center; }
.sage img { aspect-ratio: 9/10; object-fit: cover; width: 100%; border: 1px solid var(--linie); }
.sage p { font-size: 21px; }
.sage .fair { color: var(--matt); font-size: 18px; margin-top: 16px; }
.liste { display: grid; grid-template-columns: repeat(3, 1fr); gap: 0; border-top: 1px solid var(--linie); }
.liste div { padding: 20px 18px 20px 0; border-bottom: 1px solid var(--linie); }
.liste b { display: block; color: var(--gold); font-size: 22px; font-weight: 600; }
.liste span { color: #cfc9bc; font-size: 17.5px; }
.raster { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; }
.raster figure { margin: 0; } .raster img { aspect-ratio: 9/10; object-fit: cover; width: 100%; border: 1px solid var(--linie); }
.raster figcaption, .stand { color: var(--matt); font-size: 16px; margin-top: 6px; }
@media (max-width: 760px) {
  .wort ul { grid-template-columns: 1fr 1fr; gap: 4px 10px; padding: 10px 0; } .wort li { font-size: 15.5px; }
  .buehne { min-height: 0; } .buehne .breit { padding-top: 150px; padding-bottom: 30px; }
  .buehne h1 { font-size: 40px; } .buehne h2 { font-size: 20px; } .buehne p { font-size: 19px; }
  .drei, .sage, .liste { grid-template-columns: 1fr; } .raster { grid-template-columns: 1fr 1fr; }
  section { padding-top: 44px; } section > .breit > h2 { font-size: 28px; }
}
"""


def seite_a(t):
    chips = "".join(f"<li>{v[0]}</li>" for v in t["versprechen"])
    drei = "".join(f'<div>{bild(t, p)}<h3>{h}</h3><p>{s}</p></div>' for p, h, s in t["punkte"])
    liste = "".join(f"<div><b>{a}</b><span>{b}</span></div>" for a, b in t["versprechen"])
    return f"""{kopf(t)}
<div class="wort"><ul class="breit">{chips}</ul></div>
<div class="buehne">{bild(t, "banner")}<div class="breit"><div class="innen">
  <div class="kicker">{t["kicker"]}</div><h1>{t["titel"]}</h1><h2>{t["kapitel"]}</h2>
  <p>{t["satz"]}</p><p class="alter">{t["alter"]}</p>{store(t)}
</div></div></div>
<section><div class="breit"><h2>{t["erwartet"]}</h2><div class="drei">{drei}</div></div></section>
<section><div class="breit sage">{bild(t, "tempel")}<div><h2 style="color:var(--gold);font-size:34px;margin-bottom:16px">{t["geschichte_kopf"]}</h2><p>{t["geschichte"]}</p></div></div></section>
<section><div class="breit"><h2>{t["wort"]}</h2><div class="liste">{liste}</div><p class="stand" style="margin-top:14px">{t["fair"]}</p></div></section>
<section><div class="breit"><h2>{t["galerie"]}</h2><div class="raster">{galerie(t, ["gasthaus", "wald", "hoehle"])}</div><p class="stand">{t["stand"]}</p></div></section>
{fuss(t)}"""


# ---------------------------------------------------------------- B: Chronik
STIL_B = """
body { font-size: 20px; }
.schmal { max-width: 720px; margin: 0 auto; padding: 0 24px; }
.eid { min-height: min(calc(100vh - 56px), 760px); display: flex; flex-direction: column; justify-content: center; padding: 30px 20px 46px;
  background: radial-gradient(ellipse 70% 55% at 50% 100%, #d9772b26 0%, #d9772b00 70%); }
.eid .wort { font-size: 15px; letter-spacing: 3px; text-transform: uppercase; color: var(--matt); margin-bottom: 14px; }
.eid .zeilen span { display: block; font-size: 64px; font-weight: 600; line-height: 1.06; color: var(--gold); }
.eid .beweis { margin: 20px 0 30px; color: #cfc9bc; max-width: 560px; }
.eid h1 { font-size: 30px; } .eid h1 small { display: block; font-size: 19px; font-weight: 400; color: var(--matt); margin-top: 2px; }
.eid .satz { margin: 12px 0 6px; max-width: 600px; } .eid .alter { color: var(--matt); font-size: 17px; margin-bottom: 22px; }
.voll img { width: 100%; max-height: 78vh; object-fit: cover; }
.voll figcaption, .stand { text-align: center; color: var(--matt); font-size: 16px; padding-top: 8px; }
.kapitel { padding: 70px 0 0; }
.kapitel .nr { color: var(--gold); font-size: 15px; letter-spacing: 3px; text-transform: uppercase; }
.kapitel h2 { font-size: 40px; margin: 4px 0 18px; }
.kapitel p::first-letter { }
.kapitel .gross::first-letter { float: left; font-size: 74px; line-height: .82; padding: 6px 10px 0 0; color: var(--gold); font-weight: 600; }
.paar { display: grid; grid-template-columns: 5fr 4fr; gap: 44px; align-items: center; max-width: 1120px; margin: 0 auto; padding: 0 24px; }
.paar.um { grid-template-columns: 4fr 5fr; } .paar.um img { order: 2; }
.paar img { width: 100%; aspect-ratio: 9/10; object-fit: cover; border: 1px solid var(--linie); }
.dreier { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; max-width: 1120px; margin: 0 auto; padding: 0 24px; }
.dreier img { width: 100%; aspect-ratio: 9/10; object-fit: cover; border: 1px solid var(--linie); }
.strich { width: 120px; height: 1px; background: var(--gold); margin: 70px auto 0; opacity: .6; }
.tafel { width: 100%; border-collapse: collapse; margin-top: 8px; }
.tafel td { padding: 12px 0; border-bottom: 1px solid var(--linie); } .tafel td:last-child { text-align: right; color: #cfc9bc; font-size: 18px; }
.tafel td:first-child { color: var(--gold); font-weight: 600; font-size: 22px; white-space: nowrap; padding-right: 22px; }
.ende { text-align: center; padding: 70px 0 0; } .ende h2 { font-size: 36px; margin-bottom: 20px; }
@media (max-width: 760px) {
  .eid .zeilen span { font-size: 42px; } .eid h1 { font-size: 26px; }
  .dreier { grid-template-columns: 1fr; } .paar, .paar.um { grid-template-columns: 1fr; gap: 20px; } .paar.um img { order: 0; }
  .kapitel { padding-top: 50px; } .kapitel h2 { font-size: 32px; }
  .tafel td { display: block; border: 0; padding: 0; } .tafel td:last-child { text-align: left; padding: 0 0 12px; border-bottom: 1px solid var(--linie); } .tafel td:first-child { padding-top: 12px; }
}
"""


def seite_b(t):
    zeilen = "".join(f"<span>{z}</span>" for z in t["eid"])
    roem = ["I", "II", "III", "IV"]
    kap = ""
    for i, (p, h, s) in enumerate(t["punkte"]):
        kap += (f'<section class="kapitel"><div class="paar{" um" if i % 2 else ""}">{bild(t, p)}<div><div class="nr">{roem[i + 1]}</div>'
                f'<h2>{h}</h2><p>{s}</p></div></div></section>')
    tafel = "".join(f"<tr><td>{a}</td><td>{b}</td></tr>" for a, b in t["versprechen"])
    return f"""{kopf(t)}
<div class="schmal eid">
  <div class="wort">{t["wort"]}</div><div class="zeilen">{zeilen}</div>
  <p class="beweis">{t["beweis"]}</p>
  <h1>{t["titel"]}<small>{t["kapitel"]} · {t["kicker"]}</small></h1>
  <p class="satz">{t["satz"]}</p><p class="alter">{t["alter"]}</p>{store(t)}
</div>
<figure class="voll">{bild(t, "banner")}<figcaption>{t["orte"]["banner"]}</figcaption></figure>
<section class="kapitel"><div class="schmal"><div class="nr">I</div><h2>{t["geschichte_kopf"]}</h2><p class="gross">{t["geschichte"]}</p></div></section>
{kap}
<div class="strich"></div>
<section class="kapitel"><div class="schmal"><div class="nr">{t["wort"]}</div><h2>{" ".join(t["eid"])}</h2>
  <table class="tafel">{tafel}</table><p class="stand" style="text-align:left;margin-top:16px">{t["fair"]}</p></div></section>
<section class="kapitel"><div class="dreier">{bild(t, "hoehle")}{bild(t, "gasthaus")}{bild(t, "wald")}</div><p class="stand">{t["stand"]}</p></section>
<div class="ende schmal"><h2>{t["titel"]}</h2>{store(t)}</div>
{fuss(t)}"""


# ---------------------------------------------------------------- C: Plakat
STIL_C = """
.leiste { position: sticky; top: 0; z-index: 9; background: #080a10f2; border-bottom: 1px solid var(--linie); backdrop-filter: blur(6px); }
.leiste ul { list-style: none; display: flex; gap: 22px; padding: 9px 22px; overflow-x: auto; scrollbar-width: none; white-space: nowrap; max-width: 1120px; margin: 0 auto; justify-content: space-between; }
.leiste ul::-webkit-scrollbar { display: none; }
.leiste li { font-weight: 600; font-size: 16px; } .leiste li::before { content: "✓ "; color: var(--gold); }
.plakat { position: relative; height: calc(100vh - 42px); min-height: 560px; max-height: 900px; overflow: hidden; display: flex; align-items: flex-end; }
.plakat > img { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; object-position: 62% 50%; }
.plakat::after { content: ""; position: absolute; inset: 0; background: linear-gradient(0deg, var(--nacht) 0%, #080a10e6 26%, #080a1040 58%, #080a1000 80%); }
.plakat .oben { position: absolute; top: 0; left: 0; right: 0; z-index: 2; }
.plakat .text { position: relative; z-index: 2; width: 100%; text-align: center; padding: 0 22px 40px; }
.plakat .marke { display: inline-block; border: 1px solid var(--gold); color: var(--gold); font-size: 14px; letter-spacing: 2px; text-transform: uppercase; padding: 3px 10px; border-radius: 3px; font-weight: 600; }
.plakat h1 { font-size: 66px; color: var(--gold); margin: 12px 0 2px; text-shadow: 0 2px 20px #000; }
.plakat h2 { font-size: 23px; font-weight: 400; margin-bottom: 12px; }
.plakat p { max-width: 620px; margin: 0 auto 20px; font-size: 20px; }
.band { padding: 46px 0 0; }
.band h2 { color: var(--gold); font-size: 30px; margin-bottom: 4px; } .band .wink { color: var(--matt); font-size: 15px; margin-bottom: 14px; }
.rolle { display: flex; gap: 14px; overflow-x: auto; scroll-snap-type: x mandatory; padding: 0 22px 14px; scrollbar-width: thin; scrollbar-color: #3a3f4d transparent; }
.rolle figure { flex: 0 0 min(78vw, 400px); margin: 0; scroll-snap-align: center; position: relative; }
.rolle img { width: 100%; aspect-ratio: 9/14; object-fit: cover; border: 1px solid var(--linie); }
.rolle figcaption { position: absolute; left: 0; right: 0; bottom: 0; padding: 40px 14px 12px; background: linear-gradient(0deg, #080a10f2, #080a1000); }
.rolle figcaption b { display: block; font-size: 22px; font-weight: 600; color: var(--gold); } .rolle figcaption span { font-size: 16.5px; color: #d8d2c5; }
.zwei { display: grid; grid-template-columns: 1fr 1fr; gap: 46px; }
.darf { width: 100%; border-collapse: collapse; } .darf td { padding: 9px 0; border-bottom: 1px solid var(--linie); }
.darf td:last-child { text-align: right; font-weight: 600; } .darf .nein { color: var(--gold); } .darf .ja { color: var(--matt); }
.zwei p { margin-bottom: 12px; } .zwei .fair, .stand { color: var(--matt); font-size: 17px; }
.schluss { text-align: center; padding: 56px 22px 0; }
@media (max-width: 760px) {
  .leiste ul { padding: 8px 16px; gap: 18px; justify-content: flex-start; } .leiste li { font-size: 15px; }
  .plakat { height: calc(100svh - 40px); } .plakat h1 { font-size: 44px; } .plakat h2 { font-size: 19px; } .plakat p { font-size: 18px; }
  .zwei { grid-template-columns: 1fr; gap: 30px; }
}
"""


def seite_c(t):
    chips = "".join(f"<li>{v[0]}</li>" for v in t["versprechen"])
    karten = "".join(f'<figure>{bild(t, p)}<figcaption><b>{h}</b><span>{s}</span></figcaption></figure>' for p, h, s in t["punkte"])
    karten += "".join(f'<figure>{bild(t, p)}<figcaption><b>{t["orte"][p]}</b></figcaption></figure>' for p in ["tempel", "hoehle", "gasthaus", "wald"])
    darf = "".join(f'<tr><td>{n}</td><td class="{"ja" if j else "nein"}">{t["ja"] if j else t["nein"]}</td></tr>' for n, j in t["darf"])
    return f"""<div class="leiste"><ul>{chips}</ul></div>
<div class="plakat">{bild(t, "banner")}<div class="oben">{kopf(t)}</div><div class="text">
  <span class="marke">{t["alter_kurz"]}</span><h1>{t["titel"]}</h1><h2>{t["kapitel"]} · {t["kicker"]}</h2>
  <p>{t["satz"]}</p>{store(t)}
</div></div>
<section class="band"><div class="breit"><h2>{t["erwartet"]}</h2><div class="wink">{t["wischen"]} →</div></div><div class="rolle">{karten}</div>
  <p class="stand breit">{t["stand"]}</p></section>
<section class="band"><div class="breit zwei">
  <div><h2>{t["geschichte_kopf"]}</h2><p style="margin-top:10px">{t["geschichte"]}</p><p class="fair">{t["alter"]}</p></div>
  <div><h2>{t["darf_kopf"]}</h2><table class="darf" style="margin-top:10px">{darf}</table><p class="fair" style="margin-top:12px">{t["beweis"]} {t["fair"]}</p></div>
</div></section>
<div class="schluss">{store(t)}</div>
{fuss(t)}"""


ENTWUERFE = {"a": (STIL_A, seite_a, "A · Versprechen zuerst"), "b": (STIL_B, seite_b, "B · Chronik"), "c": (STIL_C, seite_c, "C · Plakat")}


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    ziel = Path(sys.argv[1])
    for k, (stil, seite, _name) in ENTWUERFE.items():
        o = ziel / f"entwurf-{k}"
        (o / "bilder").mkdir(parents=True, exist_ok=True)
        (o / "schrift").mkdir(exist_ok=True)
        for platz, (neu, alt) in BILDER.items():
            quelle = NEU / neu if (NEU / neu).exists() else ALT / alt
            shutil.copy(quelle, o / "bilder" / f"{platz}.webp")
        shutil.copy(ALT / "quer-dunkel.svg", o / "bilder")
        for f in ("alegreya_regular.ttf", "alegreya_semibold.ttf", "OFL-Alegreya.txt"):
            shutil.copy(SCHRIFT / f, o / "schrift")
        for lang, t in T.items():
            html = (f'<!doctype html>\n<html lang="{lang}">\n<head>\n<meta charset="utf-8">\n'
                    f'<meta name="viewport" content="width=device-width, initial-scale=1">\n<title>{t["titel"]} · BornWire TCS</title>\n'
                    f'<meta name="description" content="{t["satz"]}">\n<style>{GRUND}{stil}</style>\n</head>\n<body>\n{seite(t)}\n</body>\n</html>\n')
            (o / t["datei"]).write_text(html, encoding="utf-8", newline="\n")
        print("gebaut:", o)


if __name__ == "__main__":
    main()
