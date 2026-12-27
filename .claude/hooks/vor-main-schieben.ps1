# Haken PreToolUse (Bash, PowerShell): vor „git push“ nach main sechs Prüfungen; Force-Push und --no-verify beim Schieben
# sind auf jedem Zweig verboten (CLAUDE.md, Regel 8); alles andere geht ungeprüft durch.
# Beendigungswert 0 = durchlassen, 2 = anhalten (Wert 1 hielte nicht an).
$HAUPTZWEIG = 'main'
$GESPERRTER_ORDNER = 'docs/firma/webseite/'
$GESPERRTE_DATEI = 'godot/project.godot'
$TESTLISTE = 'godot/tests/logik.txt'
$BAUDATEI = '.github/workflows/godot.yml'
$FRIST_JE_PRUEFUNG_S = 90
# (e) Plan, Gegenstände- und Figurenkatalog; Aufrufe wie im Bauserver (godot.yml „Daten pruefen“, „Karten und Texte“).
# --katalog schreibt seine Datei; NUL ist unter Windows das Nichts: Der Katalog wird ganz erzeugt, aber nirgends abgelegt.
$WERKZEUGE = 'tools/projektplan_test.py',
    'tools/gegenstaende.py --pruefen',
    'tools/figurenpruefung.py --pruefen',
    'tools/figuren.py --pruefen docs/LISTE-FIGUREN.md',
    'tools/figuren.py --katalog NUL'

. (Join-Path $PSScriptRoot 'befehl-zerlegen.ps1')

function Invoke-Programm([string]$datei, [string]$angaben, [string]$ordner) {
    $si = New-Object Diagnostics.ProcessStartInfo($datei, $angaben)
    $si.WorkingDirectory = $ordner; $si.UseShellExecute = $false; $si.CreateNoWindow = $true
    $si.RedirectStandardOutput = $true; $si.RedirectStandardError = $true
    $si.StandardOutputEncoding = [Text.Encoding]::UTF8; $si.StandardErrorEncoding = [Text.Encoding]::UTF8
    $si.EnvironmentVariables['PYTHONUTF8'] = '1'
    $si.EnvironmentVariables['PYTHONDONTWRITEBYTECODE'] = '1'
    $si.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '0'
    try { $p = [Diagnostics.Process]::Start($si) } catch { return @{ Code = -1; Aus = ''; Alles = "$datei lässt sich nicht starten" } }
    $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync()
    if (-not $p.WaitForExit($FRIST_JE_PRUEFUNG_S * 1000)) {
        try { $p.Kill() } catch { }
        return @{ Code = -1; Aus = ''; Alles = "nach $FRIST_JE_PRUEFUNG_S Sekunden nicht fertig" }
    }
    return @{ Code = $p.ExitCode; Aus = $o.Result.Trim(); Alles = ($o.Result + $e.Result).Trim() }
}

function Get-Ende([string]$text) { return ((@($text -split "`r?`n") | Where-Object { $_.Trim() } | Select-Object -Last 3) -join ' / ') }

function Get-GitAufruf($worte) {
    # -> Unterbefehl, Ordner aus -C, übrige Worte; $null, wenn der Aufruf kein git ist
    $i = Get-ProgrammStelle $worte
    if ($i -ge $worte.Count -or $worte[$i].Text -notmatch '(^|[/\\])git(\.exe)?$') { return $null }
    $c = $null; $i++
    while ($i -lt $worte.Count -and $worte[$i].Text.StartsWith('-')) {
        if ($worte[$i].Text -ceq '-C' -and $i + 1 -lt $worte.Count) { $c = $worte[$i + 1]; $i++ }
        elseif ($worte[$i].Text -cmatch '^(-c|--git-dir|--work-tree|--namespace)$') { $i++ }
        $i++
    }
    if ($i -ge $worte.Count) { return $null }
    return @{ Unter = $worte[$i].Text; Ordner = $c; Rest = @($worte | Select-Object -Skip ($i + 1)) }
}

function Get-Schub($rest, [string]$ordner) {
    # Liest die Angaben von git push: geht es nach main, aus welcher Quelle, mit welchen verbotenen Schaltern?
    $verboten = @(); $frei = @(); $loeschen = $false; $alles = $false
    for ($i = 0; $i -lt $rest.Count; $i++) {
        $w = $rest[$i].Text
        if ($w -cmatch '^(-o|--push-option|--repo|--receive-pack|--exec)$') { $i++ }
        elseif ($w -cmatch '^--force' -and $w -cne '--force-if-includes') { $verboten += ($w -split '=')[0] }
        elseif ($w -cmatch '^--no-veri') { $verboten += $w }
        elseif ($w -ceq '--delete') { $loeschen = $true }
        elseif ($w -cmatch '^--(all|mirror|branches)$') { $alles = $true }
        elseif ($w -cmatch '^-[a-zA-Z0-9]+$') {
            if ($w -cmatch 'f') { $verboten += $w }
            if ($w -cmatch 'd') { $loeschen = $true }
        }
        elseif (-not $w.StartsWith('-')) { $frei += $w }
    }
    $eigener = (Invoke-Programm 'git' 'symbolic-ref -q --short HEAD' $ordner).Aus
    $nach = $false; $quelle = 'HEAD'
    if ($frei.Count -le 1) {
        # ohne Zweigangabe entscheidet die Einstellung von git, wohin geschoben wird
        $ziel = (Invoke-Programm 'git' 'rev-parse --symbolic-full-name @{push}' $ordner).Aus
        $nach = $alles -or $eigener -ceq $HAUPTZWEIG -or $ziel -cmatch "^refs/remotes/[^/]+/$HAUPTZWEIG$"
    }
    foreach ($r in @($frei | Select-Object -Skip 1)) {
        $plus = $r.StartsWith('+'); $r = $r.TrimStart('+')
        $teile = @($r -split ':', 2)
        $z = $teile[-1]
        if ($teile.Count -eq 1 -and ($z -ceq 'HEAD' -or $z -ceq '@')) { $z = $eigener }
        if ($plus) { $verboten += "+$r" }
        if ($z -ceq $HAUPTZWEIG -or $z -ceq "refs/heads/$HAUPTZWEIG") {
            $nach = $true; $quelle = $teile[0]
            if ($quelle -eq '') { $loeschen = $true }
        }
    }
    return @{ NachMain = $nach; Quelle = $quelle; Verboten = $verboten; Loeschen = $loeschen }
}

function Test-Stand([string]$ordner, [string]$quelle) {
    # Die sechs Prüfungen; gibt je Fehler eine Zeile aus
    $r = Invoke-Programm 'git' "fetch origin $HAUPTZWEIG" $ordner
    if ($r.Code -ne 0) { "Vorbereitung: git fetch gescheitert ($(Get-Ende $r.Alles))"; return }
    $kopf = (Invoke-Programm 'git' 'rev-parse HEAD' $ordner).Aus
    $q = Invoke-Programm 'git' "rev-parse --verify -q `"$quelle^{commit}`"" $ordner
    if ($q.Aus -ne $kopf) {
        "Vorbereitung: geschoben würde »$quelle«, ausgecheckt ist aber ein anderer Stand; die Prüfungen sähen die falschen Dateien. Erst den zu schiebenden Stand auschecken, dann HEAD:$HAUPTZWEIG schieben."
        return
    }

    $r = Invoke-Programm 'git' "-c core.quotepath=off diff --name-only --no-renames origin/$HAUPTZWEIG...HEAD" $ordner
    if ($r.Code -ne 0) { "(a, b) Liste der geänderten Dateien nicht lesbar ($(Get-Ende $r.Alles))" }
    $dateien = @($r.Aus -split "`r?`n" | Where-Object { $_ })
    $web = @($dateien | Where-Object { $_.TrimStart('"').StartsWith($GESPERRTER_ORDNER) })
    if ($web.Count) { "(a) Webseite: $($web.Count) geänderte Datei(en) unter $GESPERRTER_ORDNER, z. B. $($web[0])" }
    if ($dateien -ccontains $GESPERRTE_DATEI) { "(b) $GESPERRTE_DATEI ist geändert und darf nie mit" }

    $liste = Join-Path $ordner $TESTLISTE
    if (Test-Path -LiteralPath $liste) {
        $doppelt = @([IO.File]::ReadAllLines($liste) | Group-Object -CaseSensitive | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
        if ($doppelt.Count) { "(c) Testliste ${TESTLISTE}: doppelte Zeilen: $(($doppelt | Select-Object -First 5) -join ', ')" }
    } else { "(c) Testliste $TESTLISTE fehlt" }

    $r = Invoke-Programm 'python' "-c `"import sys, yaml; yaml.safe_load(open(sys.argv[1], encoding='utf-8'))`" $BAUDATEI" $ordner
    if ($r.Code -ne 0) { "(d) $BAUDATEI ist nicht als YAML lesbar: $(Get-Ende $r.Alles)" }

    foreach ($t in $WERKZEUGE) {
        $r = Invoke-Programm 'python' $t $ordner
        if ($r.Code -ne 0) { "(e) $t ist rot (Wert $($r.Code)): $(Get-Ende $r.Alles)" }
    }

    $basis = (Invoke-Programm 'git' "merge-base HEAD origin/$HAUPTZWEIG" $ordner).Aus
    $spitze = (Invoke-Programm 'git' "rev-parse origin/$HAUPTZWEIG" $ordner).Aus
    if (-not $spitze -or $basis -ne $spitze) { "(f) Der Zweig steht nicht auf dem neuesten origin/$HAUPTZWEIG; erst nachziehen, dann neu prüfen" }
}

$roh = Read-Eingabe
if ($roh -notmatch 'push') { exit 0 }
try {
    $ein = $roh | ConvertFrom-Json
    $ordner = [string]$ein.cwd; $ordnerOffen = $false; $veraendert = $null
    $aufrufe = @(Split-Eingabe $ein)
    if ($script:Unsicher -and $ein.tool_input.command -match '(?s)\bgit\b.*\bpush\b' -and $ein.tool_input.command -match "\b$HAUPTZWEIG\b") {
        Stop-Befehl "Dieser PowerShell-Befehl enthält git push und $HAUPTZWEIG, lässt sich aber nicht sicher lesen (Variable, Umweg oder Schreibfehler). Bitte ausgeschrieben über das Bash-Werkzeug geben."
    }
    foreach ($a in $aufrufe) {
        $p = Get-ProgrammStelle $a.Worte
        if ($p + 1 -lt $a.Worte.Count -and $a.Worte[$p].Text -cmatch '^(cd|pushd)$') {
            if ($a.Worte[$p + 1].Offen) { $ordnerOffen = $true }
            else { $ordner = ConvertTo-WinPfad $a.Worte[$p + 1].Text $ordner; $ordnerOffen = $false }
            continue
        }
        $g = Get-GitAufruf $a.Worte
        if (-not $g) { continue }
        if ($g.Unter -cmatch '^(add|am|apply|checkout|cherry-pick|commit|merge|mv|pull|rebase|reset|restore|revert|rm|stash|switch)$') { $veraendert = $g.Unter }
        if ($g.Unter -cne 'push') { continue }

        $ort = $ordner; $offen = $ordnerOffen
        if ($g.Ordner) { $offen = $g.Ordner.Offen; if (-not $offen) { $ort = ConvertTo-WinPfad $g.Ordner.Text $ordner } }
        $da = -not $offen -and (Test-Path -LiteralPath $ort -PathType Container)
        $s = Get-Schub $g.Rest $(if ($da) { $ort } else { [string]$ein.cwd })
        if ($s.Verboten.Count) { Stop-Befehl "Schieben mit $($s.Verboten -join ', ') ist verboten (CLAUDE.md, Regel 8)." }
        if (-not $s.NachMain) { continue }

        if ($s.Loeschen) { Stop-Befehl "Der Befehl würde $HAUPTZWEIG löschen; Zweige löschen ist verboten (CLAUDE.md, Regel 8)." }
        if (-not $da) { Stop-Befehl "Schieben nach ${HAUPTZWEIG}: Arbeitsverzeichnis nicht erkennbar. Den Pfad ausgeschrieben angeben, ohne Variable." }
        if ($veraendert) { Stop-Befehl "Schieben nach $HAUPTZWEIG bitte als eigener Befehl. Davor steht im selben Befehl »git $veraendert«; der Haken läuft vor dem ganzen Befehl und sähe den neuen Stand nicht." }
        $w = Invoke-Programm 'git' 'rev-parse --show-toplevel' $ort
        if ($w.Code -ne 0) { Stop-Befehl "Schieben nach ${HAUPTZWEIG}: $ort ist kein Git-Verzeichnis." }
        $fehler = @(Test-Stand $w.Aus $s.Quelle)
        if ($fehler.Count) { Stop-Befehl ("Nicht nach $HAUPTZWEIG geschoben, $($fehler.Count) Prüfung(en) rot:`n- " + ($fehler -join "`n- ")) }
    }
    exit 0
} catch {
    Stop-Befehl "Der Haken vor-main-schieben.ps1 ist selbst gescheitert (Zeile $($_.InvocationInfo.ScriptLineNumber)): $($_.Exception.Message)"
}
