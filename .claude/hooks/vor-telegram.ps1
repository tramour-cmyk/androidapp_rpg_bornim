# Haken PreToolUse (Bash, PowerShell): prüft Meldungen über senden.sh und tools/meldung.sh vor dem Senden; alles andere geht durch.
# Liest, zeigt und protokolliert keine Schlüssel oder Umgebungsvariablen; der Meldungstext wird nirgends gespeichert.
$HOECHSTENS_MIT_ANHANG = 980     # Bildunterschrift: Telegram erlaubt 1024, meldung.sh setzt Name, Zeit und Link dazu
$HOECHSTENS_OHNE_ANHANG = 4000
$ORDNER_VON_SENDEN = 'C:\Bornim\androidapp_rpg_bornim'   # senden.sh wechselt dorthin, relative Anhänge gelten ab dort
$ERLAUBTE_KUERZEL = 'MARS', 'SRD', 'APK', 'PNG', 'MP4', 'MB', 'GB', 'KB', 'CC0', 'TCS', 'OK', 'JPG', 'GIF'

$ErrorActionPreference = 'Stop'

function Stop-Selbst($irrtum) {
    # Der Haken selbst ist gescheitert: anhalten. Braucht absichtlich nichts aus befehl-zerlegen.ps1.
    $b = [Text.Encoding]::UTF8.GetBytes("STOPP: Der Haken vor-telegram.ps1 ist selbst gescheitert (Zeile $($irrtum.InvocationInfo.ScriptLineNumber)): $($irrtum.Exception.Message)`n")
    $s = [Console]::OpenStandardError(); $s.Write($b, 0, $b.Length); $s.Flush()
    exit 2
}

function Get-Kuerzel([string]$t) {
    # Dieselbe Regel wie tools/meldung.sh (Vorgang 484); wird sie dort geändert, hier nachziehen
    $t = [regex]::Replace($t, '`[^`]*`|\]\([^)]*\)|https?://\S+|„[^“]*“|[\w.-]+\.(?:md|py|sh|gd|json|yml|tsv|png|mp4|tscn)\b', ' ')
    $f = @([regex]::Matches($t, '(?<![\w./-])[A-ZÄÖÜ]{2,6}(?!\w)') | ForEach-Object { $_.Value } | Where-Object { $ERLAUBTE_KUERZEL -cnotcontains $_ })
    foreach ($m in '(?<![\w./-])(?![A-GOWD]\d)[A-Z]\d{1,2}(?![\w.])', '(?<![\w.])(?:NW|E)\s\d+\b',
        '(?<!\w)(?:z\.\s?B\.|bzw\.|usw\.|ggf\.|ca\.|u\.\s?a\.|d\.\s?h\.|evtl\.|inkl\.|vgl\.|Nr\.|o\.\s?ä\.|s\.\s?o\.|s\.\s?u\.|u\.\s?U\.|m\.\s?E\.)') {
        $f += @([regex]::Matches($t, $m) | ForEach-Object { $_.Value })
    }
    return @($f | Select-Object -Unique)
}

function Resolve-Wort($wort, [string]$basis) {
    # Klartext eines Wortes; $(cat <<'EOF' …) und $(cat datei) werden aufgelöst, sonst $null = nicht prüfbar
    if (-not $wort.Offen) { return $wort.Text }
    if ($wort.Text -match ('^\$\(\s*cat\s+<<-?\s*["'']?\w+["'']?' + [char]0xE000 + '(\d+)' + [char]0xE001 + '\s*\)$')) {
        $h = $script:HierTexte[[int]$Matches[1]]
        if ($h.Fest -or $h.Text -notmatch '[$`\\]') { return $h.Text }
    }
    elseif ($wort.Text -match '^\$\(\s*(?:cat\s+|<\s*)["'']?([^"''`$|;&<>]+?)["'']?\s*\)$') {
        $d = ConvertTo-WinPfad $Matches[1] $basis
        if (Test-Path -LiteralPath $d -PathType Leaf) { return [IO.File]::ReadAllText($d).TrimEnd("`r", "`n") }
    }
    return $null
}

try {
    # [Console]::In läse mit der alten Zeichentabelle, Umlaute gingen kaputt
    $roh = (New-Object IO.StreamReader([Console]::OpenStandardInput(), [Text.Encoding]::UTF8)).ReadToEnd()
    if (-not $roh.Trim()) { throw 'keine Eingabe erhalten' }
    if ($roh -notmatch 'senden\.sh|meldung\.sh') { exit 0 }
    . (Join-Path $PSScriptRoot 'befehl-zerlegen.ps1')
    $ein = $roh | ConvertFrom-Json
    $ordner = [string]$ein.cwd; $fehler = @(); $ungeprueft = @(); $frueher = @()
    foreach ($a in (Split-Eingabe $ein)) {
        if ($a.Dunkel) { if ($a.Dunkel -match '(senden|meldung)\.sh') { $ungeprueft += 'Meldung' }; continue }
        $vorher = $frueher
        $frueher += @($a.Worte | ForEach-Object { $_.Text }) + $a.Ziele
        $w = @($a.Worte | Select-Object -Skip $a.Stelle)
        if ($w.Count -gt 1 -and $w[0].Text -cmatch '^(cd|pushd)$') {
            if (-not $w[1].Offen) { $ordner = ConvertTo-WinPfad $w[1].Text $ordner }
            continue
        }
        $p = 0
        if ($w.Count -and ($w[0].Text -match $SHELL -or $w[0].Text -cmatch '^(\.|source)$')) { $p = 1; while ($p -lt $w.Count -and $w[$p].Text.StartsWith('-')) { $p++ } }
        if ($p -ge $w.Count -or $w[$p].Text -notmatch '(^|[/\\])(senden|meldung)\.sh$') { continue }
        $basis = if ($Matches[2] -eq 'senden') { $ORDNER_VON_SENDEN } else { $ordner }

        $anhang = $null; $mitAnhang = $false; $frei = @()
        for ($i = $p + 1; $i -lt $w.Count; $i++) {
            if ($w[$i].Text -cmatch '^--(bild|film|datei)$') { $mitAnhang = $true; $i++; $anhang = if ($i -lt $w.Count) { $w[$i] } else { $null } }
            elseif ($w[$i].Text -cmatch '^--(bild|film|datei)=(.*)$') { $mitAnhang = $true; $anhang = New-Wort $Matches[2] $w[$i].Offen }
            elseif ($w[$i].Text -cmatch '^--(ausschnitt|frage)$') { $i++ }
            elseif (-not $w[$i].Text.StartsWith('--')) { $frei += $w[$i] }
        }

        if ($mitAnhang) {
            if (-not $anhang) { $fehler += 'Zum Anhang fehlt die Datei.' }
            else {
                $d = Resolve-Wort $anhang $ordner
                if ($null -eq $d) { $ungeprueft += 'Anhang' }
                elseif (-not (Test-Path -LiteralPath (ConvertTo-WinPfad $d $basis) -PathType Leaf)) {
                    # Der Haken läuft vor dem ganzen Befehl: Wird die Datei darin erst erzeugt, kann er sie nicht sehen
                    if (@($vorher | Where-Object { $_ -ceq $d -or $_.EndsWith("=$d", [StringComparison]::Ordinal) }).Count) { $ungeprueft += 'Anhang' }
                    else { $fehler += "Der Anhang fehlt: $d" }
                }
            }
        }
        if ($frei.Count -lt 2) {
            if (@($frei | Where-Object { $_.Offen }).Count) { $ungeprueft += 'Text' } else { $fehler += 'Name oder Text fehlt (Aufruf: Name, dann Text in Anführungszeichen).' }
            continue
        }
        $text = Resolve-Wort $frei[1] $ordner
        if ($null -eq $text) { $ungeprueft += 'Text'; continue }
        # senden.sh reicht alle Angaben an meldung.sh weiter: erste freie Angabe = Name, zweite = Text
        $name = Resolve-Wort $frei[0] $ordner
        if ($null -eq $name) { $ungeprueft += 'Name' }
        elseif (-not $text.StartsWith("${name}: ", [StringComparison]::Ordinal)) { $fehler += "Der Text beginnt nicht mit »${name}: « (Name aus dem Aufruf)." }
        $grenze = if ($mitAnhang) { $HOECHSTENS_MIT_ANHANG } else { $HOECHSTENS_OHNE_ANHANG }
        $laenge = ($text.Replace('\n', "`n") -replace '[\uDC00-\uDFFF]', '').Length   # Unicode-Zeichen, ein Bildzeichen zählt eins
        if ($laenge -gt $grenze) { $fehler += "Der Text hat $laenge Zeichen, erlaubt sind $grenze$(if ($mitAnhang) { ' (mit Anhang)' })." }
        $k = @(Get-Kuerzel $text)
        if ($k.Count) { $fehler += "Kürzel im Text: $($k -join ', '); bitte ausschreiben." }
    }
    if ($fehler.Count) { Stop-Befehl ("Meldung nicht gesendet:`n- " + ($fehler -join "`n- ")) }
    if ($ungeprueft.Count) {
        $hinweis = "Haken vor-telegram: $(($ungeprueft | Select-Object -Unique) -join ' und ') nicht geprüft, weil der Inhalt erst beim Ausführen feststeht."
        Write-Utf8 ([Console]::OpenStandardOutput()) (@{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; additionalContext = $hinweis } } | ConvertTo-Json -Compress)
    }
    exit 0
} catch { Stop-Selbst $_ }
