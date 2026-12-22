#!/usr/bin/env bash
# Mess-App A56: installiert die APK, startet den Selbstlauf, holt je Einstellung Standbilder (Messbild und zweite Bildbreite),
# Akkutemperatur und am Ende die Messdateien. Das Handy muss entsperrt sein. Aufruf: messen.sh installieren|lauf|holen
# LAUF=neu misst alte gegen neu gebaute NPCs (messapp.gd LAUF_NEU); UNTER=lauf3 legt Daten und Bilder in einen Unterordner.
set -uo pipefail
ZIEL="${ZIEL:-/c/Bornim/ergebnisse/benchmark-a56}"
PAKET=de.bornim.benchmark
LAUF="${LAUF:-alt}"
UNTER="${UNTER:-}"
NAMEN="A_stufe1 A_stufe2 A_stufe3 B_6_512 B_13_512 B_6_1024 B_13_1024"
[ "$LAUF" = neu ] && NAMEN="B_13_512 B_6_stufe2 B_13_stufe2"
[ "$LAUF" = 4 ] && NAMEN="B_13_512 B_13_512_relief B_13_stufe4v2_relief B_13_hybrid_relief"
DATEN="$ZIEL/daten${UNTER:+/$UNTER}"
BILDER="$ZIEL/bilder${UNTER:+/$UNTER}"
mkdir -p "$BILDER" "$DATEN"

temp() { adb shell dumpsys battery | tr -d '\r' | awk '/^ *temperature:/ {print $2 / 10}'; }
bild() { adb exec-out screencap -p > "$BILDER/$1.png"; }

installieren() { adb install -r "$ZIEL/bornim-messung.apk"; }

lauf() {
	adb logcat -c
	adb shell am force-stop $PAKET
	echo "start;$(date '+%H:%M:%S');$(temp)" > "$DATEN/temperatur.csv"
	# GodotApp ist nicht von aussen startbar, die Start-Aktivitaet reicht den Parameter --selbstlauf nicht durch (am A56 gesehen):
	# die App liest beim Start user://lauf.txt und beginnt damit den Selbstlauf (alt oder neu)
	adb shell "run-as $PAKET sh -c 'rm -f files/messung_*.csv files/fertig.txt; echo $LAUF > files/lauf.txt'"
	adb shell am start -n $PAKET/com.godot.game.GodotAppLauncher
	local gesehen=""
	while true; do
		sleep 2
		local log; log="$(adb logcat -d -s godot:I | tr -d '\r' | grep -o 'MESS [A-Z0-9]* .*' | grep -v '^MESS [AB]_')"
		while IFS= read -r z; do
			[ -z "$z" ] && continue
			case "$gesehen" in *"|$z|"*) continue ;; esac
			gesehen="$gesehen|$z|"
			echo "$(date '+%H:%M:%S') $z"
			case "$z" in
				"MESS START "*) n="${z#MESS START }"; echo "$n;anfang;$(date '+%H:%M:%S');$(temp)" >> "$DATEN/temperatur.csv"; (sleep 20; bild "$n") & ;;
				"MESS ENDE "*) n="${z#MESS ENDE }"; echo "$n;ende;$(date '+%H:%M:%S');$(temp)" >> "$DATEN/temperatur.csv" ;;
				"MESS BILD2 "*) n="${z#MESS BILD2 }"; sleep 1; bild "${n}_zweite_bildbreite" ;;
				"MESS SELBSTLAUF FERTIG"*) wait; holen; return 0 ;;
			esac
		done <<< "$log"
		if ! adb shell pidof $PAKET > /dev/null; then echo "App läuft nicht mehr"; adb logcat -d | tr -d '\r' | grep -i "godot\|$PAKET\|lowmemory\|FATAL" | tail -40 > "$DATEN/abbruch.log"; holen; return 1; fi
	done
}

holen() {
	adb logcat -d -s godot:I | tr -d '\r' > "$DATEN/logcat_godot.txt"
	for n in $NAMEN; do
		adb exec-out run-as $PAKET cat files/messung_$n.csv > "$DATEN/messung_$n.csv" 2>/dev/null || echo "fehlt: $n"
	done
	ls -la "$DATEN"
}

case "${1:-}" in
	installieren) installieren ;;
	lauf) lauf ;;
	holen) holen ;;
	*) echo "Aufruf: messen.sh installieren|lauf|holen"; exit 2 ;;
esac
