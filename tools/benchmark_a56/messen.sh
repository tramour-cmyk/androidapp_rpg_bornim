#!/usr/bin/env bash
# Mess-App A56: installiert die APK, startet den Selbstlauf, holt je Einstellung Standbilder (Messbild und zweite Bildbreite),
# Akkutemperatur und am Ende die Messdateien. Das Handy muss entsperrt sein. Aufruf: messen.sh [installieren|lauf|holen]
set -uo pipefail
ZIEL="${ZIEL:-/c/Bornim/ergebnisse/benchmark-a56}"
PAKET=de.bornim.benchmark
NAMEN="A_stufe1 A_stufe2 A_stufe3 B_6_512 B_13_512 B_6_1024 B_13_1024"
mkdir -p "$ZIEL/bilder" "$ZIEL/daten"

temp() { adb shell dumpsys battery | tr -d '\r' | awk '/^ *temperature:/ {print $2 / 10}'; }
bild() { adb exec-out screencap -p > "$ZIEL/bilder/$1.png"; }

installieren() { adb install -r "$ZIEL/bornim-messung.apk"; }

lauf() {
	adb logcat -c
	adb shell am force-stop $PAKET
	echo "start;$(date '+%H:%M:%S');$(temp)" > "$ZIEL/daten/temperatur.csv"
	# GodotApp ist nicht von aussen startbar, die Start-Aktivitaet reicht den Parameter --selbstlauf nicht durch (am A56 gesehen):
	# normal starten und den Knopf „Selbstlauf“ antippen (Lage bei 1080x2340, zweite Knopfzeile)
	adb shell am start -n $PAKET/com.godot.game.GodotAppLauncher
	until adb logcat -d -s godot:I | grep -q "MESS GEBAUT"; do sleep 1; done
	sleep 2
	adb shell input tap 262 2225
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
				"MESS START "*) n="${z#MESS START }"; echo "$n;anfang;$(date '+%H:%M:%S');$(temp)" >> "$ZIEL/daten/temperatur.csv"; (sleep 20; bild "$n") & ;;
				"MESS ENDE "*) n="${z#MESS ENDE }"; echo "$n;ende;$(date '+%H:%M:%S');$(temp)" >> "$ZIEL/daten/temperatur.csv" ;;
				"MESS BILD2 "*) n="${z#MESS BILD2 }"; sleep 1; bild "${n}_zweite_bildbreite" ;;
				"MESS SELBSTLAUF FERTIG"*) wait; holen; return 0 ;;
			esac
		done <<< "$log"
		if ! adb shell pidof $PAKET > /dev/null; then echo "App läuft nicht mehr"; adb logcat -d | tr -d '\r' | grep -i "godot\|$PAKET\|lowmemory\|FATAL" | tail -40 > "$ZIEL/daten/abbruch.log"; holen; return 1; fi
	done
}

holen() {
	adb logcat -d -s godot:I | tr -d '\r' > "$ZIEL/daten/logcat_godot.txt"
	for n in $NAMEN; do
		adb exec-out run-as $PAKET cat files/messung_$n.csv > "$ZIEL/daten/messung_$n.csv" 2>/dev/null || echo "fehlt: $n"
	done
	ls -la "$ZIEL/daten"
}

case "${1:-}" in
	installieren) installieren ;;
	lauf) lauf ;;
	holen) holen ;;
	*) echo "Aufruf: messen.sh installieren|lauf|holen"; exit 2 ;;
esac
