#!/usr/bin/env bash
# 348.12e gekaufte Modelle holen: Rohdateien nur im privaten Repo bornim-kaufmodelle (348.12c a), nie in dieses
# oeffentliche Repo, nie als Artefakt. Aufruf: kauf_laden.sh <ziel>; Lesezugang in GH_TOKEN (Build: Geheimnis KAUF_TOKEN),
# ohne ihn nichts geholt, Ende 0. Groessere Dateien liegen als Anhang einer Version (Releases), Zip und Rar werden entpackt.
set -euo pipefail
K=${1:?Ziel fehlt}; K=${K%/}; R=tramour-cmyk/bornim-kaufmodelle
[ -n "${GH_TOKEN:-}" ] || { echo "kein Zugang (GH_TOKEN), ohne Kaufmodelle"; exit 0; }
# 1335 (Lauf 453: „connection reset“ beim Holen, Lauf rot ohne Fehler im Code): jeder Netzschritt bis viermal, mit Pause dazwischen
nochmal() { local i; for i in 1 2 3 4; do "$@" && return 0; echo "Netz: Versuch $i von 4 fehlgeschlagen: ${*%%https*}" >&2; [ $i = 4 ] || sleep $((i * ${NETZ_PAUSE:-15})); done; return 1; }
klonen() { rm -rf "$K/.git"; git clone -q --depth 1 "https://tramour-cmyk:$GH_TOKEN@github.com/$R.git" "$K.neu" && cp -a "$K.neu/." "$K/" && rm -rf "$K.neu" || { rm -rf "$K.neu"; return 1; }; }
# Lauf 51580090047: bricht gh release download mitten in einer Datei ab, uebersprang --skip-existing die halbe Datei beim naechsten Versuch
# bis unzip mit Exit 9 starb. Vor jedem Versuch und vor dem Entpacken pruefen (Groesse/SHA + Archivtest) und kaputte Dateien loeschen.
kaputte_weg() {
  local d=$1 meta=${2:-} bad=0 f base exp_size exp_sha got_size got_sha line
  [ -d "$d" ] || return 0
  while IFS= read -r f; do
    base=${f##*/}
    if [ ! -s "$f" ]; then
      echo "kaputt/leer geloescht: $f" >&2
      rm -f "$f"; bad=1; continue
    fi
    if [ -n "$meta" ] && [ -s "$meta" ]; then
      line=$(awk -F'\t' -v n="$base" '$1 == n {print; exit}' "$meta")
      if [ -n "$line" ]; then
        exp_size=$(printf '%s' "$line" | cut -f2)
        exp_sha=$(printf '%s' "$line" | cut -f3)
        if [ -n "$exp_size" ] && [ "$exp_size" -gt 0 ] 2>/dev/null; then
          got_size=$(wc -c < "$f" | tr -d '[:space:]')
          if [ "$got_size" != "$exp_size" ]; then
            echo "Groesse unvollstaendig ($got_size != $exp_size), geloescht: $f" >&2
            rm -f "$f"; bad=1; continue
          fi
        fi
        if [ "${exp_sha#sha256:}" != "$exp_sha" ] && command -v sha256sum >/dev/null 2>&1; then
          got_sha=$(sha256sum "$f" | awk '{print $1}')
          if [ "$got_sha" != "${exp_sha#sha256:}" ]; then
            echo "SHA256 stimmt nicht, geloescht: $f" >&2
            rm -f "$f"; bad=1; continue
          fi
        fi
      fi
    fi
    case "$f" in
      *.zip)
        if ! unzip -tqq "$f" >/dev/null 2>&1; then
          echo "defektes Zip geloescht: $f" >&2
          rm -f "$f"; bad=1
        fi
        ;;
      *.unitypackage)
        if ! python3 - "$f" << 'PY' >/dev/null 2>&1
import sys, tarfile
with tarfile.open(sys.argv[1], 'r:*') as t:
    for _ in t:
        pass
PY
        then
          echo "defektes Unitypackage geloescht: $f" >&2
          rm -f "$f"; bad=1
        fi
        ;;
    esac
  done < <(find "$d" -maxdepth 1 -type f)
  return "$bad"
}
hol_tag() {
  local t=$1 d="$K/anhang/$1" meta=${2:-} rc=0
  mkdir -p "$d"
  kaputte_weg "$d" "$meta" || true
  gh release download "$t" -R "$R" -D "$d" --skip-existing || rc=$?
  if ! kaputte_weg "$d" "$meta"; then
    return 1
  fi
  return "$rc"
}
muster_tag() {
  local t=$1 d="$K/anhang/$1" meta=${2:-}
  mkdir -p "$d"
  kaputte_weg "$d" "$meta" || true
  gh release download "$t" -R "$R" -D "$d" --skip-existing $(for m in $MUSTER; do printf -- '-p %s ' "$m"; done) || true
  if ! kaputte_weg "$d" "$meta"; then
    gh release download "$t" -R "$R" -D "$d" --skip-existing $(for m in $MUSTER; do printf -- '-p %s ' "$m"; done) || true
    kaputte_weg "$d" "$meta"
  fi
}
meta=""
trap 'rm -f "${meta:-}"' EXIT
mkdir -p "$K"
[ -d "$K/.git" ] || nochmal klonen
TAGS=$(nochmal gh release list -R "$R" --json tagName -q '.[].tagName')
for t in $TAGS; do
  t=${t%$'\r'}
  [ -n "$t" ] || continue
  meta=$(mktemp)
  gh release view "$t" -R "$R" --json assets -q '.assets[] | "\(.name)\t\(.size)\t\(.digest // "")"' > "$meta" 2>/dev/null || : > "$meta"
  # 431 (Tom 01.11.): MUSTER="<glob> …" holt nur passende Anhänge (Probefilme brauchen nicht alle 1,5 GB)
  # mit MUSTER passt oft kein Anhang (Fehler ohne Netzbezug): dann ein Versuch wie bisher; ohne MUSTER bis viermal (1335)
  if [ -n "${MUSTER:-}" ]; then muster_tag "$t" "$meta"
  else nochmal hol_tag "$t" "$meta"; fi
  rm -f "$meta"; meta=""
done
if [ -d "$K/anhang" ]; then
  # Erst entpacken, wenn alle Anhänge intakt sind (schuetzt auch bei vorbestehenden Dateien / leerem TAGS-Lauf)
  while IFS= read -r z; do
    if [ ! -s "$z" ] || ! unzip -tqq "$z" >/dev/null 2>&1; then
      echo "defektes Zip vor Entpacken geloescht: ${z#$K/}" >&2
      rm -f "$z"
      exit 1
    fi
  done < <(find "$K/anhang" -path "$K/anhang/cc0" -prune -o -name '*.zip' -print)
  # Cäsar 12.12.: die festen CC0-Pakete (Version cc0) packt cc0_laden.sh nach ~/cc0 aus, nicht hier
  while IFS= read -r z; do
    [ -d "${z%.zip}" ] || unzip -q -o "$z" -d "${z%.zip}" || { rm -rf "${z%.zip}"; exit 1; }
  done < <(find "$K/anhang" -path "$K/anhang/cc0" -prune -o -name '*.zip' -print)
  # Sokrates 26.10.: Protofactor liefert .rar (Ratte, Version stufe1); 7z, sonst bsdtar oder unrar; ein Archiv, das keiner oeffnet, meldet sich.
  # Lauf 82: GiantRat.4.14.rar liess 7z abstuerzen, bsdtar scheiterte, unrar fehlt: zuerst unar (RAR5), auf dem Runner nachinstalliert
  if [ -n "$(find "$K/anhang" -name '*.rar' | head -1)" ] && ! { command -v unar && command -v unrar; } > /dev/null && command -v sudo > /dev/null; then
    # 595 (Lauf 352: unar und unrar fehlten danach, die Installation schlug still fehl): dreimal versuchen, sonst sagen
    for i in 1 2 3; do
      { sudo apt-get install -y -qq unar unrar-free || { sudo apt-get update -qq && sudo apt-get install -y -qq unar unrar-free; }; } > /dev/null 2>&1 && break
      echo "unar/unrar nicht installiert (Versuch $i)"; sleep 10
    done
  fi
  # 595 (Lauf 352: 7z stürzte mitten im Auspacken ab, die halbe Kopie blieb liegen, DARKNESS_SPIDER.FBX darin kaputt, Blender: „ASCII
  # FBX files are not supported“): vor jedem weiteren Versuch und am Ende ohne Erfolg die halbe Kopie weg
  find "$K/anhang" -name '*.rar' | while read -r z; do d="${z%.rar}"; [ -d "$d" ] && continue; mkdir -p "$d"
    # 494 (Jerry 03.11.): GIANT.SLUG.RAW.FILES.1.rar bricht unar ab (Ende 1, Grundfarbe zu 98 % geschrieben, Netz „Attempted to read more
    # data than was available“), unrar-free packt es ganz aus: halbe Dateien weg, dann unrar
    unar -q -f -D -o "$d" "$z" > /dev/null 2>&1 || { rm -rf "$d"; mkdir -p "$d"; unrar x -o+ -inul "$z" "$d/" > /dev/null 2>&1; } \
      || { rm -rf "$d"; mkdir -p "$d"; 7z x -y -bd -o"$d" "$z" > /dev/null 2>&1; } || { rm -rf "$d"; mkdir -p "$d"; bsdtar -xf "$z" -C "$d" 2> /dev/null; } \
      || { rm -rf "$d"; mkdir -p "$d"; unrar x -o+ -inul "$z" "$d/"; } \
      || { echo "nicht entpackt: ${z#$K/}"; rm -rf "$d"; }
  done
  # Chef 26.10.: Janpec liefert .unitypackage (tar.gz, je Ding ein Ordner <guid> mit asset und pathname); nach dem Rar, das selbst eines
  # enthalten kann. Ausgepackt unter <name>/ mit den Pfaden aus pathname, ohne .meta; Pfade, die aus dem Ziel fuehren, werden uebergangen.
  find "$K/anhang" -name '*.unitypackage' | while read -r z; do d="${z%.unitypackage}"; [ -d "$d" ] && continue
    python3 - "$z" "$d" << 'PY' || { echo "nicht entpackt: ${z#$K/}"; rm -rf "$d"; }
import os, sys, tarfile
z, d = sys.argv[1:3]; pfad, inhalt = {}, {}
with tarfile.open(z, 'r:*') as t:
    for m in t:
        teil = m.name.lstrip('./').split('/')
        if len(teil) != 2 or not m.isfile(): continue
        if teil[1] == 'pathname': pfad[teil[0]] = t.extractfile(m).read().decode('utf-8', 'replace').splitlines()[0].strip()
        elif teil[1] == 'asset': inhalt[teil[0]] = t.extractfile(m).read()
n = 0
for g, b in inhalt.items():
    p = os.path.normpath(pfad.get(g, g))
    if p.startswith(('..', '/')): continue
    os.makedirs(os.path.dirname(os.path.join(d, p)) or d, exist_ok=True); open(os.path.join(d, p), 'wb').write(b); n += 1
print('unitypackage %s: %d Dateien' % (os.path.basename(z), n))
PY
  done
fi
find "$K" -type f -not -path '*/.git/*' | sed "s|$K/||" | sort | sed -n 1,200p  # Lauf 95: head schloss die Leitung, sort endete mit 2
