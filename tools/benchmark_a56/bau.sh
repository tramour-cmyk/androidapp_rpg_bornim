#!/usr/bin/env bash
# Mess-App A56: fuellt den nicht versionierten Bauordner bau/ und baut die APK.
#   bau.sh fuellen   Shader und Bildteiler aus godot/ (unveraendert), Geminis Modelle aus QUELLE, Stufe-1-Waffen aus waffen.py
#   bau.sh apk       dazu Debug-Schluessel (ausserhalb des Repos) und Export nach ZIEL
# Nichts aus dem Netz; Kaufteile (NPCs) bleiben ausserhalb des Repos (CLAUDE.md Regel 5), sie stehen nur in bau/ und in der APK.
set -euo pipefail
HIER="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HIER/../.." && pwd)"
QUELLE="${QUELLE:-/c/Bornim/probe_umhang/benchmark}"
HYBRID="${HYBRID:-/c/Bornim/probe_umhang/npc_hybrid}"        # Fassung mit Bildern bis 4096² (Lauf 4), nur gelesen
STUFE4="${STUFE4:-/c/Bornim/probe_umhang/npc_stufe4_v2}"     # Geminis Fassung Stufe 4 v2 (Lauf 4), nur gelesen
NPCS="aldric borin bram garrick gwenna jorin liska lyra morwen osric pim rowena thessa"
STUFE2="${STUFE2:-/c/Bornim/probe_umhang/npc_stufe2}"   # Geminis neu gebaute Dorf-NPCs (22.12.), nur gelesen
GODOT="${GODOT:-/c/Bornim/Werkzeuge/Godot/Godot_v4.7.2-stable_win64_console.exe}"
BLENDER="${BLENDER:-/c/Bornim/Werkzeuge/blender-5.2.3-windows-x64/blender.exe}"
ZIEL="${ZIEL:-/c/Bornim/ergebnisse/benchmark-a56}"
SCHLUESSEL="${SCHLUESSEL:-$HOME/.android/debug.keystore}"
BAU="$HIER/bau"

fuellen() {
	rm -rf "$BAU"
	mkdir -p "$BAU/shader" "$BAU/skripte" "$BAU/daten/stufe1" "$BAU/daten/stufe2" "$BAU/daten/stufe3" "$BAU/daten/npc_handy" "$BAU/daten/npc_1024" "$BAU/daten/anim"
	cp "$REPO/godot/shader/toon.gdshader" "$REPO/godot/shader/tusche.gdshader" "$BAU/shader/"
	cp "$REPO/godot/skripte/bildteiler.gd" "$BAU/skripte/"
	# .glb als .bin: Godot importiert sie nicht, die App liest sie zur Laufzeit wie das Spiel (gebiet.gd lade_glb)
	for o in stufe2 stufe3 npc_handy npc_1024 anim; do
		for f in "$QUELLE/$o"/*.glb; do cp "$f" "$BAU/daten/$o/$(basename "${f%.glb}").bin"; done
	done
	mkdir -p "$BAU/daten/npc_stufe2"
	for f in "$STUFE2"/*.glb; do cp "$f" "$BAU/daten/npc_stufe2/$(basename "${f%.glb}").bin"; done
	cp "$STUFE2/npc_farben.json" "$BAU/daten/npc_stufe2/"
	mkdir -p "$BAU/daten/npc_stufe4_v2" "$BAU/daten/npc_hybrid"
	for n in $NPCS; do
		cp "$STUFE4/$n.glb" "$BAU/daten/npc_stufe4_v2/$n.bin"
		cp "$HYBRID/${n}_hybrid.glb" "$BAU/daten/npc_hybrid/${n}_hybrid.bin"
	done
	# Relief wie im Spiel: relief.gd und daten/relief.json unveraendert aus godot/; die Reliefbilder legt im Spiel der Bau aus dem
	# Kaufpaket ab (tools/godot/relief_bilder.py), hier kommen sie aus Geminis Pruefprojekt (ausserhalb des Repos). relief.gd liest
	# fest res://daten/, darum liegt dieser Teil in daten/ statt bau/ (beides nicht versioniert)
	rm -rf "$HIER/daten"; mkdir -p "$HIER/daten/relief"
	cp "$REPO/godot/skripte/relief.gd" "$BAU/skripte/"
	cp "$REPO/godot/daten/relief.json" "$HIER/daten/"
	cp "$STUFE4/godot_proj/daten/relief"/*.bild "$HIER/daten/relief/"
	# Stufe 1: die heutigen Spielwaffen aus waffen.py (dort gibt es keinen Zweihaender, keine Streitaxt, keinen Turmschild:
	# Langschwert, Handaxt und Schild stehen dafuer)
	local tmp; tmp="$(mktemp -d)"
	for w in longsword handaxe shield; do
		OUT="$(cygpath -w "$tmp")" WAFFE=$w "$BLENDER" -b --python "$REPO/tools/blender348/waffen.py" | grep "^GLB"
		cp "$tmp/$w.glb" "$BAU/daten/stufe1/$w.bin"
	done
	rm -rf "$tmp"
	du -sh "$BAU"
}

apk() {
	[ -d "$BAU/daten" ] || fuellen
	if [ ! -f "$SCHLUESSEL" ]; then
		mkdir -p "$(dirname "$SCHLUESSEL")"
		keytool -genkeypair -keystore "$SCHLUESSEL" -storepass android -keypass android -alias androiddebugkey \
			-keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"
	fi
	mkdir -p "$ZIEL"
	export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="$(cygpath -m "$SCHLUESSEL")"
	export GODOT_ANDROID_KEYSTORE_DEBUG_USER=androiddebugkey
	export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=android
	# Der Export verlangt den Java-Pfad in den Editoreinstellungen; dort steht er leer. Die Einstellungen des Rechners bleiben, wie
	# sie sind: Godot bekommt fuer diesen Lauf eine eigene Kopie mit dem Pfad aus JAVA_HOME, die Export-Vorlagen als Verknuepfung
	local eigen="$HIER/.godot/appdata/Godot"
	# erst die Verknuepfung loesen (rmdir loescht nur sie), nie mit rm -rf hindurch in die echten Vorlagen
	[ -e "$eigen/export_templates" ] && cmd //c rmdir "$(cygpath -w "$eigen/export_templates")"
	[ -e "$eigen/export_templates" ] && { echo "Verknuepfung nicht geloest, Abbruch"; exit 1; }
	rm -rf "$HIER/.godot/appdata"; mkdir -p "$eigen"
	sed "s|^export/android/java_sdk_path = .*|export/android/java_sdk_path = \"$(cygpath -m "${JAVA_HOME%[\\/]}")\"|" "$APPDATA/Godot/editor_settings-4.7.tres" > "$eigen/editor_settings-4.7.tres"
	cmd //c mklink //J "$(cygpath -w "$eigen/export_templates")" "$(cygpath -w "$APPDATA/Godot/export_templates")" > /dev/null
	export APPDATA="$(cygpath -w "$HIER/.godot/appdata")"
	"$GODOT" --headless --path "$HIER" --import
	"$GODOT" --headless --path "$HIER" --export-debug Android "$(cygpath -m "$ZIEL/bornim-messung.apk")"
	ls -la "$ZIEL/bornim-messung.apk"
}

case "${1:-}" in
	fuellen) fuellen ;;
	apk) apk ;;
	*) echo "Aufruf: bau.sh fuellen|apk"; exit 2 ;;
esac
