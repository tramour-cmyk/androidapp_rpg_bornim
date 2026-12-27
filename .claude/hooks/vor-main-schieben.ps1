# Haken PreToolUse (Bash, PowerShell): vor „git push“ nach main sechs Prüfungen; Force-Push und --no-verify beim Schieben
# sind auf jedem Zweig verboten (CLAUDE.md, Regel 8); alles andere geht ungeprüft durch.
# Beendigungswert 0 = durchlassen, 2 = anhalten (Wert 1 hielte nicht an).
$HAUPTZWEIG = 'main'
$GESPERRTER_ORDNER = 'docs/firma/webseite/'
$GESPERRTE_DATEI = 'godot/project.godot'
$TESTLISTE = 'godot/tests/logik.txt'
$BAUDATEI = '.github/workflows/godot.yml'
$FRIST_JE_PRUEFUNG_S = 90
$HAUPTWORT = "(?<![\w/.-])(?:refs/)?(?:heads/)?$HAUPTZWEIG(?![\w/.-])"   # nicht: claude/main-menue, origin/main, main.gd
# Schalter, die CLAUDE.md Regel 8 verbietet, in Befehlen, die sich nicht zerlegen lassen
$VERBOTENES = '(?<![\w-])(--for|--no-veri|--del|--mirror|-[a-zA-Z]{0,3}[fd](?![\w-]))|(?<=\s)\+\S'
# (e) Plan, Gegenstände- und Figurenkatalog; Aufrufe wie im Bauserver (godot.yml „Daten pruefen“, „Karten und Texte“).
# --katalog schreibt seine Datei; NUL ist unter Windows das Nichts: Der Katalog wird ganz erzeugt, aber nirgends abgelegt.
$WERKZEUGE = 'tools/projektplan_test.py',
    'tools/gegenstaende.py --pruefen',
    'tools/figurenpruefung.py --pruefen',
    'tools/figuren.py --pruefen docs/LISTE-FIGUREN.md',
    'tools/figuren.py --katalog NUL'

$ErrorActionPreference = 'Stop'

function Stop-Selbst($irrtum) {
    # Der Haken selbst ist gescheitert: anhalten. Braucht absichtlich nichts aus befehl-zerlegen.ps1.
    $b = [Text.Encoding]::UTF8.GetBytes("STOPP: Der Haken vor-main-schieben.ps1 ist selbst gescheitert (Zeile $($irrtum.InvocationInfo.ScriptLineNumber)): $($irrtum.Exception.Message)`n")
    $s = [Console]::OpenStandardError(); $s.Write($b, 0, $b.Length); $s.Flush()
    exit 2
}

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
    # $worte ab dem Wort nach „git“ -> Unterbefehl, Ordner aus -C, Einstellungen aus -c, übrige Worte
    $g = @{ Unter = $null; Ordner = $null; Fremd = $false; Einst = @(); Rest = @() }
    $i = 0
    while ($i -lt $worte.Count -and $worte[$i].Text.StartsWith('-')) {
        $t = $worte[$i].Text
        if ($t -ceq '-C' -and $i + 1 -lt $worte.Count) { $g.Ordner = $worte[$i + 1]; $i++ }
        elseif ($t -cmatch '^(-c|--config-env)$') { if ($i + 1 -lt $worte.Count) { $g.Einst += $worte[$i + 1].Text }; $i++ }
        elseif ($t -cmatch '^--(git-dir|work-tree)') { $g.Fremd = $true; if (-not $t.Contains('=')) { $i++ } }
        elseif ($t -ceq '--namespace') { $i++ }
        $i++
    }
    if ($i -lt $worte.Count) { $g.Unter = $worte[$i]; $g.Rest = @($worte | Select-Object -Skip ($i + 1)) }
    return $g
}

function Get-Zweig([string]$ordner) { return (Invoke-Programm 'git' 'symbolic-ref -q --short HEAD' $ordner).Aus }

function Get-Schub($g, $aufruf, [string]$ordner) {
    # Liest die Angaben von git push (oder send-pack): Ziel, Quelle, verbotene Schalter; Unklar = Grund zum Anhalten
    $s = @{ NachMain = $false; Quelle = 'HEAD'; Trocken = $false; Verboten = @(); Unklar = $null }
    $rest = @($g.Rest); $frei = @(); $alles = $false; $loeschen = $false; $schalterOffen = $null
    for ($i = 0; $i -lt $rest.Count; $i++) {
        $w = $rest[$i]; $t = $w.Text
        if ($t -cmatch '^(-o|--push-option|--repo|--receive-pack|--exec)$') { $i++ }
        elseif ($t -cmatch '^--for' -and $t -cne '--force-if-includes') { $s.Verboten += ($t -split '=')[0] }
        elseif ($t -cmatch '^--no-veri') { $s.Verboten += $t }
        elseif ($t -cmatch '^--del') { $loeschen = $true; $s.Verboten += "$t (Zweig löschen)" }
        elseif ($t -cmatch '^--(all|mirror|branches)$') { $alles = $true }
        elseif ($t -ceq '--dry-run') { $s.Trocken = $true }
        elseif ($t -cmatch '^-[a-zA-Z0-9]+$') {
            if ($t -cmatch 'n') { $s.Trocken = $true }
            if ($t -cmatch 'f') { $s.Verboten += $t }
            if ($t -cmatch 'd') { $loeschen = $true; $s.Verboten += "$t (Zweig löschen)" }
        }
        elseif (-not $t.StartsWith('-')) {
            # Direkt hinter dem Ziel-Repo steht ein Zweig; an anderer Stelle kann eine Variable auch --force enthalten
            if ($w.Offen -and $t.StartsWith('$') -and $frei.Count -ne 1) { $schalterOffen = $t }
            if ($aufruf.XArgs -and $t.Contains('{}')) { $w = New-Wort ('$' + $t) $true $false $aufruf.Rohr }
            $frei += $w
        }
    }
    if ($s.Trocken) { return $s }
    if ($schalterOffen) { $s.Unklar = "hinter push steht die Variable $schalterOffen, die auch ein Schalter wie --force sein kann"; return $s }
    if ($aufruf.XArgs) { $frei += New-Wort '$xargs' $true $false $aufruf.Rohr }
    if (@($g.Einst | Where-Object { $_ -match '^(push\.default|remote\..*\.(push|pushurl|url|mirror)|branch\.|url\.)' }).Count) { $s.Unklar = 'git -c ändert das Ziel des Schiebens'; return $s }
    if ($alles) { $s.Unklar = "--all, --branches und --mirror schieben auch $HAUPTZWEIG"; return $s }

    $refs = @($frei | Select-Object -Skip 1)
    if (-not $refs.Count) {
        if ($g.Unter.Text -ceq 'send-pack') { $s.Unklar = 'send-pack ohne Zweigangabe'; return $s }
        # ohne Zweigangabe entscheidet die Einstellung von git, wohin geschoben wird
        $ziel = (Invoke-Programm 'git' 'rev-parse --symbolic-full-name @{push}' $ordner).Aus
        $art = (Invoke-Programm 'git' 'config push.default' $ordner).Aus
        if ($art -eq 'matching') { $s.Unklar = "push.default=matching schiebt auch $HAUPTZWEIG"; return $s }
        $s.NachMain = (Get-Zweig $ordner) -ceq $HAUPTZWEIG -or $ziel -cmatch "^refs/remotes/[^/]+/$HAUPTZWEIG$"
    }
    foreach ($w in $refs) {
        $r = $w.Text
        if ($r.StartsWith('+')) { $s.Verboten += $r; $r = $r.Substring(1) }
        if ($r -ceq ':') { $s.Unklar = "der Doppelpunkt allein schiebt alle gleichnamigen Zweige, auch $HAUPTZWEIG"; continue }
        $k = $r.LastIndexOf(':')
        $quelle = if ($k -ge 0) { $r.Substring(0, $k) } else { $r }
        $z = $r.Substring($k + 1)
        if ($k -eq 0) { $s.Verboten += "$r (Zweig löschen)" }
        if ($w.Offen -and $z.Contains('$')) {
            if ((Get-Zweig $ordner) -ceq $HAUPTZWEIG -or ($r + ' ' + $w.Kann) -cmatch $HAUPTWORT) { $s.Unklar = "das Ziel »$z« kann $HAUPTZWEIG sein" }
            continue
        }
        if ($k -lt 0 -and ($z -ceq 'HEAD' -or $z -ceq '@')) { $z = Get-Zweig $ordner }
        $voll = if ($z.StartsWith('refs/')) { $z } elseif ($z.StartsWith('heads/')) { "refs/$z" } else { "refs/heads/$z" }
        if ($voll.Contains('*')) { if ("refs/heads/$HAUPTZWEIG" -clike $voll) { $s.Unklar = "das Muster »$z« umfasst auch $HAUPTZWEIG" } }
        elseif ($voll -ceq "refs/heads/$HAUPTZWEIG") { $s.NachMain = $true; $s.Quelle = $quelle }
    }
    return $s
}

function Test-Dunkel([string]$text, [string]$ordner) {
    # Aufruf, der sich nicht zerlegen lässt (cmd, eval mit Variable, Programm in Variable …)
    if ($text -notmatch '\b(push|send-pack)\b') { return }
    $git = $text -match 'git'
    if ($text -cmatch $HAUPTWORT -or ($git -and ($text -cmatch $VERBOTENES -or (Get-Zweig $ordner) -ceq $HAUPTZWEIG))) {
        $kurz = if ($text.Length -gt 80) { $text.Substring(0, 80) + ' …' } else { $text }
        Stop-Befehl "Dieser Befehl kann nach $HAUPTZWEIG schieben oder einen verbotenen Schalter enthalten, lässt sich aber nicht sicher lesen: »$kurz«. Bitte git push ausgeschrieben und direkt über das Bash-Werkzeug geben."
    }
}

function Test-Stand([string]$ordner, [string]$quelle) {
    # Die sechs Prüfungen; gibt je Fehler eine Zeile aus
    $r = Invoke-Programm 'python' '--version' $ordner
    if ($r.Code -ne 0) { "Vorbereitung: Python fehlt oder startet nicht ($(Get-Ende $r.Alles)); ohne Python laufen die Prüfungen d und e nicht"; return }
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

try {
    # [Console]::In läse mit der alten Zeichentabelle, Umlaute gingen kaputt
    $roh = (New-Object IO.StreamReader([Console]::OpenStandardInput(), [Text.Encoding]::UTF8)).ReadToEnd()
    if (-not $roh.Trim()) { throw 'keine Eingabe erhalten' }
    if ($roh -notmatch 'push|send-pack|merge|refs/heads') { exit 0 }
    . (Join-Path $PSScriptRoot 'befehl-zerlegen.ps1')
    $ein = $roh | ConvertFrom-Json
    $start = [string]$ein.cwd
    $ordner = $start; $ordnerOffen = $false; $veraendert = @()
    foreach ($a in (Split-Eingabe $ein)) {
        if ($a.Dunkel) { Test-Dunkel $a.Dunkel $(if ($ordnerOffen) { $start } else { $ordner }); continue }
        $w = @($a.Worte | Select-Object -Skip $a.Stelle)
        if (-not $w.Count) { continue }
        $prog = $w[0].Text; $rest = @($w | Select-Object -Skip 1)

        if ($prog -cmatch '^(cd|pushd)$') {
            if ($rest.Count) {
                if ($rest[0].Offen) { $ordnerOffen = $true }
                else { $ordner = ConvertTo-WinPfad $rest[0].Text $ordner; $ordnerOffen = $false }
            }
            continue
        }
        if ($prog -match '(^|[/\\])gh(\.exe)?$') {
            $t = @($rest | ForEach-Object { $_.Text })
            $schreibt = @($t | Where-Object { $_ -cmatch '^(-X|--method|-f|-F|--field|--raw-field|--input)' }).Count
            if (($t -ccontains 'pr' -and $t -ccontains 'merge') -or ($t -ccontains 'api' -and
                (@($t | Where-Object { $_ -match '/merges?$' }).Count -or ($schreibt -and @($t | Where-Object { $_ -match "refs/heads/$HAUPTZWEIG$" }).Count)))) {
                Stop-Befehl "Zusammenführen über GitHub umgeht die Prüfungen vor $HAUPTZWEIG. Bitte lokal zusammenführen und mit git push origin HEAD:$HAUPTZWEIG schieben."
            }
            continue
        }
        if ($prog -notmatch '(^|[/\\])git(\.exe)?$') { continue }

        $g = Get-GitAufruf $rest
        if (-not $g.Unter) { continue }
        $ort = $ordner; $offen = $ordnerOffen -or $g.Fremd
        if ($g.Ordner) { $offen = $offen -or $g.Ordner.Offen; if (-not $g.Ordner.Offen) { $ort = ConvertTo-WinPfad $g.Ordner.Text $ordner } }
        $da = -not $offen -and (Test-Path -LiteralPath $ort -PathType Container)
        if (-not $da) { $ort = $start }
        $wurzel = (Invoke-Programm 'git' 'rev-parse --show-toplevel' $ort).Aus

        if ($g.Unter.Offen -or @($g.Einst | Where-Object { $_ -match '^alias\.' }).Count) { Test-Dunkel ('git ' + (Join-Worte $rest)) $ort; continue }
        $unter = $g.Unter.Text
        if ($unter -cmatch '^(commit|merge|rebase|cherry-pick|reset|checkout|switch|pull|am)$' -or
            ($unter -ceq 'stash' -and -not ($g.Rest.Count -and $g.Rest[0].Text -cmatch '^(list|show)$'))) {
            $veraendert += @{ Name = $unter; Wurzel = $(if ($da) { $wurzel } else { '' }) }
        }
        if ($unter -cnotmatch '^(push|send-pack)$') { continue }

        $s = Get-Schub $g $a $ort
        if ($s.Trocken) { continue }
        if ($s.Verboten.Count) { Stop-Befehl "Schieben mit $($s.Verboten -join ', ') ist verboten (CLAUDE.md, Regel 8)." }
        if ($s.Unklar) { Stop-Befehl "Schieben angehalten: $($s.Unklar). Bitte Ziel und Schalter ausschreiben, z. B. git push origin HEAD:$HAUPTZWEIG." }
        if (-not $s.NachMain) { continue }

        if (-not $da) { Stop-Befehl "Schieben nach ${HAUPTZWEIG}: Arbeitsverzeichnis nicht erkennbar. Den Pfad ausgeschrieben angeben, ohne Variable." }
        if (-not $wurzel) { Stop-Befehl "Schieben nach ${HAUPTZWEIG}: $ort ist kein Git-Verzeichnis." }
        $vorher = @($veraendert | Where-Object { -not $_.Wurzel -or $_.Wurzel -eq $wurzel })
        if ($vorher.Count) { Stop-Befehl "Schieben nach $HAUPTZWEIG bitte als eigener Befehl. Davor steht im selben Befehl »git $($vorher[0].Name)«; der Haken läuft vor dem ganzen Befehl und sähe den neuen Stand nicht." }
        $fehler = @(Test-Stand $wurzel $s.Quelle)
        if ($fehler.Count) { Stop-Befehl ("Nicht nach $HAUPTZWEIG geschoben, $($fehler.Count) Prüfung(en) rot:`n- " + ($fehler -join "`n- ")) }
    }
    exit 0
} catch { Stop-Selbst $_ }
