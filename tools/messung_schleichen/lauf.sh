#!/usr/bin/env bash
# Quoten beim Schleichen messen (quote.gd), vier Läufe nebeneinander mit eigener Saat, danach die Tabelle.
# Aufruf im Repo:  GODOT=<Godot-Konsole> N=20 tools/messung_schleichen/lauf.sh <ausgabe.v> WER=Mensch:Wachsoldat PUNKTE=24 WIE=klug,stur,vorn
# N: Versuche je Zelle, Art und Lauf (Zelle = N x 2 Arten x 4 Läufe). SAAT0 verschiebt alle Saaten. Rund 25 Versuche je Sekunde.
# Vorher die Werte nach godot/daten/werte.json bringen (cp tools/sim444/werte.json godot/daten/werte.json)
set -u
cd "$(dirname "$0")/../.." || exit 1
aus=$1; shift
probe=godot/probe_schleichen
trap 'rm -rf "$probe"' EXIT
mkdir -p "$probe"; cp tools/messung_schleichen/quote.gd "$probe/quote.gd"
for i in 0 1 2 3; do
	env "$@" N="${N:-20}" SAAT=$((${SAAT0:-0} + i * 10000)) "${GODOT:-godot}" --headless --path godot --fixed-fps 30 -s res://probe_schleichen/quote.gd > "$aus.$i.log" 2>&1 &
done
wait
grep -ah "SCRIPT ERROR" "$aus".[0-3].log | sort | uniq -c
cat "$aus".[0-3].log | grep -a "^V " > "$aus"
PYTHONUTF8=1 python tools/messung_schleichen/tabelle.py "$aus"
