#!/bin/bash
# 348.12: laedt die freien Quaternius-Pakete (CC0 1.0, Lizenzdatei je Paket) fuer cc0.py, held3, held_klassen, dorf, raum, Kampfort.
# Aufruf: tools/blender348/v3/cc0_laden.sh <ordner>   (danach CC0=<ordner>; andere Pakete: PAKETE="<spiel> …")
# Cäsar 12.12. (Lauf 48968537940 rot): Quaternius hat „Modular Character Outfits – Fantasy“ am 11.12. erneuert (anderes Geruest in
# Ruhe, Wald- und Bauerntracht passten nicht mehr zum Kleiderschrank). Darum feste Fassungen: CC0_FEST=<ordner mit <spiel>.zip>
# (Bauserver: $KAUF/anhang/cc0, Version „cc0“ im privaten Kaufrepo) geht vor itch; je Paket merkt .fest die Pruefsumme des Zips,
# ein Paket mit anderer oder ohne Marke wird neu ausgepackt; fehlt ein Zip, Ende 1. Ohne CC0_FEST (nur von Hand): itch mit Warnung.
set -e
O=${1:-$HOME/cc0}; mkdir -p "$O"
ALLE="universal-base-characters modular-character-outfits-fantasy universal-animation-library medieval-village-megakit stylized-nature-megakit fantasy-props-megakit"
lizenz() { grep -l "CC0 1.0" "$O/$1"/License*.txt "$O/$1"/*/License*.txt 2>/dev/null | grep -q . || { echo "Lizenz nicht CC0: $1"; exit 1; }; }
itch() {   # <spiel> : freier Download ohne Konto (wie der Knopf „No thanks, just take me to the downloads“)
  local B="https://quaternius.itch.io/$1" J; J=$(mktemp)
  local T; T=$(curl -sS -m 30 -c $J -b $J "$B" | grep -oE 'name="csrf_token" value="[^"]+"' | head -1 | sed 's/.*value="//;s/"$//')
  local DL; DL=$(curl -sS -m 30 -c $J -b $J -X POST --data-urlencode "csrf_token=$T" "$B/download_url" | python3 -c 'import json,sys;print(json.load(sys.stdin)["url"])')
  local ID
  for ID in $(curl -sS -m 30 -c $J -b $J "$DL" | grep -oE 'data-upload_id="[0-9]+"' | grep -oE '[0-9]+' | sort -u); do
    local U; U=$(curl -sS -m 30 -c $J -b $J -X POST --data-urlencode "csrf_token=$T" "$B/file/$ID?source=game_download" | python3 -c 'import json,sys;print(json.load(sys.stdin)["url"])')
    curl -sS -L -m 900 --retry 5 --retry-all-errors --retry-delay 5 -C - "$U" -o "$O/$1.zip"   # Lauf 505/2: curl 18, Verbindung abgerissen
    [ -n "${NUR_ZIP:-}" ] && continue   # cc0-fest.yml: nur das Zip, fuer die Version cc0 im Kaufrepo
    rm -rf "$O/$1"; mkdir -p "$O/$1" && unzip -q -o "$O/$1.zip" -d "$O/$1" && rm "$O/$1.zip"
    lizenz $1
  done
  rm -f $J
}
fest() {   # <spiel> <zip>; Pruefsumme gegen cc0_fest.txt
  local S V; V=$(sha256sum "$2" | cut -d' ' -f1); S=${V:0:16}
  grep -q "^$1 $V\$" "$(dirname "$0")/cc0_fest.txt" || { echo "CC0 $1: Zip $S passt nicht zu cc0_fest.txt"; exit 1; }
  [ "$(cat "$O/$1/.fest" 2>/dev/null)" = "$S" ] && { echo "CC0 fest $1 $S (da)"; return; }
  rm -rf "$O/$1"; mkdir -p "$O/$1" && unzip -q -o "$2" -d "$O/$1"; lizenz $1; echo "$S" > "$O/$1/.fest"; echo "CC0 fest $1 $S"
}
for p in ${PAKETE:-$ALLE}; do
  if [ -n "${CC0_FEST:-}" ] && [ -f "$CC0_FEST/$p.zip" ]; then fest $p "$CC0_FEST/$p.zip"
  # Chef 12.12., 17:49: „dann nehmen wir nur die und keine aktualisierten. Und geschweige denn irgendwas aus dem Netz ziehen.“
  elif [ -n "${CC0_FEST:-}" ]; then echo "CC0 $p: $CC0_FEST/$p.zip fehlt, nichts aus dem Netz (Chef 12.12.)"; exit 1
  elif [ -d "$O/$p" ]; then echo "CC0 $p schon da (ohne feste Fassung)"
  else echo "::warning::CC0 $p von itch, Fassung nicht fest (CC0_FEST=${CC0_FEST:-leer})"; itch $p; fi
done
echo "fertig: $O"
