# Haken PreToolUse (Bash, PowerShell): prüft Meldungen über senden.sh und tools/meldung.sh vor dem Senden; alles andere geht durch.
# Liest, zeigt und protokolliert keine Schlüssel oder Umgebungsvariablen; der Meldungstext wird nirgends gespeichert.
$HOECHSTENS_MIT_ANHANG = 980     # Bildunterschrift: Telegram erlaubt 1024, meldung.sh setzt Name, Zeit und Link dazu
$HOECHSTENS_OHNE_ANHANG = 4000
$ORDNER_VON_SENDEN = 'C:\Bornim\androidapp_rpg_bornim'   # senden.sh wechselt dorthin, relative Anhänge gelten ab dort
$ERLAUBTE_KUERZEL = 'MARS', 'SRD', 'APK', 'PNG', 'MP4', 'MB', 'GB', 'KB', 'CC0', 'TCS', 'OK', 'JPG', 'GIF'

. (Join-Path $PSScriptRoot 'befehl-zerlegen.ps1')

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

$roh = Read-Eingabe
if ($roh -notmatch 'senden\.sh|meldung\.sh') { exit 0 }
try {
    $ein = $roh | ConvertFrom-Json
    $ordner = [string]$ein.cwd; $fehler = @(); $ungeprueft = @()
    foreach ($a in (Split-Eingabe $ein)) {
        $w = $a.Worte; $p = Get-ProgrammStelle $w
        if ($p + 1 -lt $w.Count -and $w[$p].Text -cmatch '^(cd|pushd)$') {
            if (-not $w[$p + 1].Offen) { $ordner = ConvertTo-WinPfad $w[$p + 1].Text $ordner }
            continue
        }
        if ($p -lt $w.Count -and $w[$p].Text -match '(^|[/\\])(ba)?sh(\.exe)?$') { $p++; while ($p -lt $w.Count -and $w[$p].Text.StartsWith('-')) { $p++ } }
        if ($p -ge $w.Count -or $w[$p].Text -notmatch '(^|[/\\])(senden|meldung)\.sh$') { continue }
        $senden = $Matches[2] -eq 'senden'
        $basis = if ($senden) { $ORDNER_VON_SENDEN } else { $ordner }

        $anhang = $null; $mitAnhang = $false; $frei = @()
        for ($i = $p + 1; $i -lt $w.Count; $i++) {
            if ($w[$i].Text -cmatch '^--(bild|film|datei)$') { $mitAnhang = $true; $i++; $anhang = if ($i -lt $w.Count) { $w[$i] } else { $null } }
            elseif ($w[$i].Text -cmatch '^--(ausschnitt|frage)$') { $i++ }
            elseif (-not $w[$i].Text.StartsWith('--')) { $frei += $w[$i] }
        }

        if ($mitAnhang) {
            if (-not $anhang) { $fehler += 'Zum Anhang fehlt die Datei.' }
            else {
                $d = Resolve-Wort $anhang $ordner
                if ($null -eq $d) { $ungeprueft += 'Anhang' }
                elseif (-not (Test-Path -LiteralPath (ConvertTo-WinPfad $d $basis) -PathType Leaf)) { $fehler += "Der Anhang fehlt: $d" }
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
        $laenge = $text.Replace('\n', "`n").Length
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
} catch {
    Stop-Befehl "Der Haken vor-telegram.ps1 ist selbst gescheitert (Zeile $($_.InvocationInfo.ScriptLineNumber)): $($_.Exception.Message)"
}
