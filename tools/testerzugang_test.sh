#!/usr/bin/env bash
# Prüft den Testerzugang der Webseite (docs/firma/webseite) mit echtem PHP: Passwort, Speichern, Abruf, Schutz der Datei.
set -u
cd "$(dirname "$0")/.."
Z=$(mktemp -d); F=0
pruefe() { if eval "$2"; then echo "gut: $1"; else echo "FEHLER: $1"; F=1; fi; }
TESTER_PASSWORT=mond TESTER_ABRUF=geheim python3 docs/firma/webseite/bauen.py "$Z/s" --entwurf >/dev/null || exit 1
for f in "$Z"/s/*.php; do php -l "$f" >/dev/null || { echo "FEHLER: $f"; F=1; }; done
php -S 127.0.0.1:8099 -t "$Z/s" >"$Z/log" 2>&1 & P=$!; trap 'kill $P' EXIT; sleep 1
U=http://127.0.0.1:8099
S=$(curl -s $U/tester.php); pruefe "ohne Passwort nur das Tor" '[[ $S == *"name=\"passwort\""* && $S != *"Fehler melden"* ]]'
S=$(curl -s -d passwort=falsch $U/tester.php); pruefe "falsches Passwort bleibt draußen" '[[ $S == *"stimmt nicht"* && $S != *"Fehler melden"* ]]'
S=$(curl -s -d passwort=mond $U/tester.php); pruefe "richtiges Passwort öffnet die Bögen" '[[ $S == *"Fehler melden"* && $S == *"Dein Urteil"* ]]'
M=$(grep -o 'name="marke" value="[^"]*"' <<<"$S" | head -1 | sed 's/.*value="//;s/"//')
S=$(curl -s --data-urlencode "marke=$M" -d art=fehler --data-urlencode 'passiert=Ü<b>"x"?><?php echo 1; ?>' -d fremd=1 -d 'ort[]=Dorf' -d 'ort[]=Kampf' $U/tester.php); pruefe "Meldung gespeichert" '[[ $S == *"ist angekommen"* ]]'
S=$(curl -s --data-urlencode "marke=$M" -d art=fehler $U/tester.php); pruefe "leere Meldung abgelehnt" '[[ $S == *"noch nichts drin"* ]]'
S=$(curl -s -d marke=9999999999.falsch -d art=fehler -d passiert=x $U/tester.php); pruefe "gefälschte Anmeldung abgelehnt" '[[ $S == *"abgelaufen"* ]]'
S=$(curl -s $U/daten/meldungen.php); pruefe "Datei im Browser leer" '[[ -z $S ]]'
S=$(curl -s -d schluessel=mond $U/abruf.php); pruefe "Abruf nicht mit dem Testerpasswort" '[[ -z $S ]]'
S=$(curl -s -d schluessel=geheim $U/abruf.php); pruefe "Abruf mit Schlüssel, ein Eintrag, kein fremdes Feld, Mehrfachwahl" '[[ $(python3 -c "import sys,json;z=[json.loads(x) for x in sys.stdin];print(len(z),z[0][\"passiert\"][0],\"fremd\" in z[0],z[0][\"ort\"])" <<<"$S") == "1 Ü False Dorf, Kampf" ]]'
pruefe "jedes Feld der Seite wird gespeichert" 'python3 - <<"P"
import re
h = open("docs/firma/webseite/inhalt/testerzugang.de.html", encoding="utf-8").read()
p = open("docs/firma/webseite/php/testlogik.php", encoding="utf-8").read()
seite = set(re.findall(r"name=\"(\w+)", h)) - {"passwort", "marke"}
liste = set(re.findall(r"\w+", re.search(r"felder = \[(.*?)\];", p, re.S).group(1)))
raise SystemExit(0 if seite == liste else print("nur Seite", seite - liste, "nur Liste", liste - seite) or 1)
P
'
pruefe "keine PHP-Warnung" '! grep -qiE "warning|fatal|notice|deprecated" "$Z/log"'
for i in $(seq 205); do echo '{"zeit":"'"$(date +%F)"' 00:00"}'; done >> "$Z/s/daten/meldungen.php"
S=$(curl -s --data-urlencode "marke=$M" -d art=fehler -d passiert=x $U/tester.php); pruefe "Tagesgrenze greift" '[[ $S == *"nicht geklappt"* ]]'
exit $F
