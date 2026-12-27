# Gemeinsamer Teil von vor-main-schieben.ps1 und vor-telegram.ps1 (wird dort eingebunden, prüft selbst nichts).
# Zerlegt einen Bash- oder PowerShell-Befehl in einzelne Aufrufe, damit Text in Anführungszeichen
# (z. B. eine Commit-Nachricht über „git push origin main“) keinen Haken auslöst.
# Ein Aufruf hat: Worte (je Text, Offen = enthält Unbekanntes, Kann = mögliche Werte, Nackt = ohne Anführungszeichen),
# Stelle (wo das Programm steht), Ziele (> datei), Eingaben (<<EOF, <<<), Rohr (Text vor „|“), XArgs, Dunkel (nicht zerlegbarer Text),
# Schale (in einer Unterschale: „(…)“, „$(…)“, bash -c), Umgelenkt (env -C).
# Achtung PowerShell: „ und “ beenden Zeichenketten in "…", deshalb in Meldungen »…«.

$script:HierTexte = @()   # Inhalte der <<EOF-Blöcke
$SCHLUESSELWOERTER = 'if', 'then', 'else', 'elif', 'while', 'until', 'do', '!', '{'
# Vorsätze vor dem eigentlichen Programm, dazu ihre Kurzschalter mit eigenem Wert („nice -n 5 git …“)
$VORSAETZE = @{ time = ''; env = 'uC'; command = ''; exec = 'a'; nohup = ''; setsid = ''; builtin = ''; winpty = ''; nice = 'n'
    ionice = 'cnp'; sudo = 'ughpCrtT'; stdbuf = 'ioe'; timeout = 'sk'; xargs = 'InPLdsaE' }
$VORSATZ_LANG = '^--(signal|kill-after|unset|chdir|user|group|adjustment|input|output|error|replace|max-args|max-procs|max-lines|delimiter|arg-file)$'
$SHELL = '(^|[/\\])(ba|da|z)?sh(\.exe)?$'
$UMWEG = '^(iex|Invoke-Expression|start|saps|Start-Process|icm|Invoke-Command)$|(^|[/\\])(cmd|powershell|pwsh|wsl)(\.exe)?$'

function Write-Utf8([IO.Stream]$strom, [string]$text) {
    $b = (New-Object Text.UTF8Encoding($false)).GetBytes($text)
    $strom.Write($b, 0, $b.Length); $strom.Flush()
}

function Stop-Befehl([string]$text) {
    # Beendigungswert 2 = Befehl wird nicht ausgeführt, der Text auf stderr geht an Claude
    Write-Utf8 ([Console]::OpenStandardError()) ("STOPP: " + $text + "`n")
    exit 2
}

function New-Wort([string]$text, [bool]$offen = $false, [bool]$nackt = $false, [string]$kann = '') {
    [pscustomobject]@{ Text = $text; Offen = $offen; Nackt = $nackt; Kann = $kann }
}

function New-Aufruf($worte, $ziele = @(), $eingaben = @(), [string]$rohr = '', $setzt = $null, [string]$dunkel = '') {
    [pscustomobject]@{ Worte = @($worte); Ziele = @($ziele); Eingaben = @($eingaben); Rohr = $rohr; Setzt = $setzt; Dunkel = $dunkel; Stelle = 0; XArgs = $false; Schale = $false; Umgelenkt = $false }
}

function Join-Worte($worte) { return ((@($worte) | ForEach-Object { $_.Text; if ($_.Kann) { $_.Kann } }) -join ' ') }

# ---------- Bash ----------
function Hide-HierTexte([string]$text) {
    # <<EOF … EOF: Inhalt merken und durch eine Marke ersetzen; <<< bleibt unberührt
    $muster = '(?s)(?<!<)(<<-?[ \t]*(["'']?)([A-Za-z_]\w*)\2)(?!<)([^\n]*)\n(.*?)(?<=\n)[ \t]*\3[ \t]*(?=\n|\)|$)'
    return [regex]::Replace($text, $muster, {
        param($m)
        $script:HierTexte += , @{ Text = $m.Groups[5].Value.TrimEnd("`n"); Fest = ($m.Groups[2].Value -ne '') }
        return $m.Groups[1].Value + [char]0xE000 + ($script:HierTexte.Count - 1) + [char]0xE001 + $m.Groups[4].Value
    })
}

function Find-Ende([string]$t, [int]$i) {
    # Stelle der schließenden Klammer zu einem „$(“, dessen Inhalt bei $i beginnt
    $tiefe = 1; $q = ''
    while ($i -lt $t.Length) {
        $c = $t[$i]
        if ($q -eq "'") { if ($c -eq "'") { $q = '' } }
        elseif ($c -eq '\') { $i++ }
        elseif ($q -eq '"') { if ($c -eq '"') { $q = '' } }
        elseif ($c -eq "'" -or $c -eq '"') { $q = [string]$c }
        elseif ($c -eq '(') { $tiefe++ }
        elseif ($c -eq ')') { $tiefe--; if ($tiefe -eq 0) { return $i } }
        $i++
    }
    return $t.Length
}

function Split-Teil([string]$t) {
    $innen = New-Object Collections.ArrayList
    $worte = New-Object Collections.ArrayList
    $ziele = New-Object Collections.ArrayList
    $eingaben = New-Object Collections.ArrayList
    $sb = New-Object Text.StringBuilder
    $z = @{ da = $false; offen = $false; nackt = $true; um = ''; rohr = ''; tiefe = 0 }   # um = laufende Umleitung („>“, „<<“ …)
    $wortEnde = {
        if ($z.da) {
            $wort = $sb.ToString()
            if (-not $z.um) { [void]$worte.Add((New-Wort $wort $z.offen $z.nackt)) }
            elseif ($wort -match "$([char]0xE000)(\d+)$([char]0xE001)") { [void]$eingaben.Add($script:HierTexte[[int]$Matches[1]].Text) }
            elseif ($z.um.StartsWith('<<<')) { [void]$eingaben.Add($wort) }
            elseif ($z.um.Contains('>')) { [void]$ziele.Add($wort) }
            $z.um = ''
        }
        [void]$sb.Clear(); $z.da = $false; $z.offen = $false; $z.nackt = $true
    }
    $aufrufEnde = {   # gibt den fertigen Aufruf aus; $rohrFolgt = danach kommt „|“
        param($rohrFolgt)
        . $wortEnde
        $z.um = ''
        $a = $null
        if ($worte.Count -or $eingaben.Count) { $a = New-Aufruf $worte.ToArray() $ziele.ToArray() $eingaben.ToArray() $z.rohr; $a.Schale = $z.tiefe -gt 0 }
        if ($rohrFolgt) { $z.rohr = ($z.rohr + ' ' + (Join-Worte $worte) + ' ' + ($eingaben -join ' ')).Trim() } else { $z.rohr = '' }
        $worte.Clear(); $ziele.Clear(); $eingaben.Clear()
        if ($a) { $a }
    }
    $q = ''; $i = 0
    while ($i -lt $t.Length) {
        $c = $t[$i]; $n = if ($i + 1 -lt $t.Length) { $t[$i + 1] } else { [char]0 }
        if ($q -eq "'") {
            if ($c -eq "'") { $q = '' } else { [void]$sb.Append($c) }
        }
        elseif ($c -eq '\') {
            if ($n -eq "`n") { }
            elseif ($q -eq '"' -and '$`"\'.IndexOf($n) -lt 0) { [void]$sb.Append($c).Append($n) }
            else { [void]$sb.Append($n); $z.da = $true }
            $i++
        }
        elseif ($c -eq '$' -and $n -eq '(') {
            $e = Find-Ende $t ($i + 2)
            $inhalt = $t.Substring($i + 2, $e - $i - 2)
            [void]$innen.Add($inhalt); [void]$sb.Append('$(' + $inhalt + ')'); $z.da = $true; $z.offen = $true
            $i = $e
        }
        elseif ($c -eq '`') {
            $e = $t.IndexOf('`', $i + 1); if ($e -lt 0) { $e = $t.Length }
            $inhalt = $t.Substring($i + 1, $e - $i - 1)
            [void]$innen.Add($inhalt); [void]$sb.Append('$(' + $inhalt + ')'); $z.da = $true; $z.offen = $true
            $i = $e
        }
        elseif ($c -eq '$' -and ([string]$n) -match '[\w{@*#?!]') { [void]$sb.Append($c); $z.da = $true; $z.offen = $true }
        elseif ($q -eq '"') { if ($c -eq '"') { $q = '' } else { [void]$sb.Append($c) } }
        elseif ($c -eq '$' -and $n -eq "'") { [void]$sb.Append("`$'"); $z.offen = $true }   # $'…' kann alles enthalten
        elseif ($c -eq '$' -and $n -eq '"') { }
        elseif ($c -eq "'" -or $c -eq '"') { $q = [string]$c; $z.da = $true; $z.nackt = $false }
        elseif ($c -eq '#' -and -not $z.da) { while ($i + 1 -lt $t.Length -and $t[$i + 1] -ne "`n") { $i++ } }
        elseif ($c -eq '<' -or $c -eq '>' -or ($c -eq '&' -and $n -eq '>')) {
            if ($sb.ToString() -match '^\d+$') { [void]$sb.Clear(); $z.da = $false }
            . $wortEnde
            $um = [string]$c
            while ($i + 1 -lt $t.Length -and '<>&-|'.IndexOf($t[$i + 1]) -ge 0) { $i++; $um += $t[$i] }
            $z.um = $um   # das nächste Wort ist das Ziel der Umleitung
        }
        elseif ($c -eq '|' -and $n -ne '|') { . $aufrufEnde $true; if ($n -eq '&') { $i++ } }
        elseif (";|&()`n".IndexOf($c) -ge 0) {
            . $aufrufEnde $false
            if ($c -eq '|') { $i++ } elseif ($c -eq '(') { $z.tiefe++ } elseif ($c -eq ')' -and $z.tiefe) { $z.tiefe-- }
        }
        elseif ([char]::IsWhiteSpace($c)) { . $wortEnde }
        else { [void]$sb.Append($c); $z.da = $true }
        $i++
    }
    . $aufrufEnde $false
    foreach ($s in $innen) { Split-Teil $s | ForEach-Object { $_.Schale = $true; $_ } }
}

function Split-Bash([string]$text) { return @(Split-Teil (Hide-HierTexte ($text -replace "`r`n", "`n"))) }

# ---------- PowerShell ----------
function ConvertTo-Wort($e) {
    if ($e -is [Management.Automation.Language.StringConstantExpressionAst]) { New-Wort $e.Value }
    elseif ($e -is [Management.Automation.Language.ExpandableStringExpressionAst]) { New-Wort $e.Value ($e.NestedExpressions.Count -gt 0) }
    elseif ($e -is [Management.Automation.Language.CommandParameterAst]) { New-Wort $e.Extent.Text ($null -ne $e.Argument) }
    elseif ($e -is [Management.Automation.Language.VariableExpressionAst]) { New-Wort $e.Extent.Text $true }
    elseif ($e -is [Management.Automation.Language.ConstantExpressionAst]) { New-Wort $e.Extent.Text }
    else { New-Wort ('$(' + $e.Extent.Text + ')') $true }
}

function Split-PowerShell([string]$text) {
    # Zerlegt mit dem Parser von PowerShell selbst
    $marken = $null; $irrtum = $null
    $baum = [Management.Automation.Language.Parser]::ParseInput($text, [ref]$marken, [ref]$irrtum)
    if ($irrtum.Count) {   # PowerShell 5.1 kennt && und || nicht, neuere Fassungen schon
        $baum = [Management.Automation.Language.Parser]::ParseInput(($text -replace '&&|\|\|', ' ; '), [ref]$marken, [ref]$irrtum)
        if ($irrtum.Count) { New-Aufruf @() -dunkel $text; return }
    }
    $sorten = [Management.Automation.Language.CommandAst], [Management.Automation.Language.AssignmentStatementAst], [Management.Automation.Language.ForEachStatementAst]
    foreach ($b in $baum.FindAll({ param($x) $sorten -contains $x.GetType() }, $true)) {
        if ($b -is [Management.Automation.Language.AssignmentStatementAst]) {
            $w = if ($b.Right -is [Management.Automation.Language.CommandExpressionAst]) { ConvertTo-Wort $b.Right.Expression } else { New-Wort ('$(' + $b.Right.Extent.Text + ')') $true }
            New-Aufruf @() -setzt @{ Name = $b.Left.Extent.Text.TrimStart('$'); Wort = $w }
            continue
        }
        if ($b -is [Management.Automation.Language.ForEachStatementAst]) {
            New-Aufruf @() -setzt @{ Name = $b.Variable.Extent.Text.TrimStart('$'); Wort = (New-Wort ('$(' + $b.Condition.Extent.Text + ')') $true) }
            continue
        }
        $worte = @($b.CommandElements | ForEach-Object { ConvertTo-Wort $_ })
        if (@($worte | Where-Object { $_.Text -eq '--%' }).Count) { New-Aufruf @() -dunkel $b.Extent.Text; continue }
        if ($worte[0].Text -match '^(cd|chdir|sl|pushd|Set-Location|Push-Location)$') {
            $ziel = @($worte | Select-Object -Skip 1 | Where-Object { $_.Text -notmatch '^-(LiteralPath|Path|PassThru)$' })
            if ($ziel.Count) { New-Aufruf @((New-Wort $(if ($worte[0].Text -match '^pu') { 'pushd' } else { 'cd' })), $ziel[0]) }
            continue
        }
        $ziele = @($b.Redirections | Where-Object { $_ -is [Management.Automation.Language.FileRedirectionAst] } | ForEach-Object { (ConvertTo-Wort $_.Location).Text })
        $rohr = ''
        if ($b.Parent -is [Management.Automation.Language.PipelineAst]) {
            foreach ($g in $b.Parent.PipelineElements) { if ($g -eq $b) { break }; $rohr += ' ' + $g.Extent.Text }
        }
        New-Aufruf $worte $ziele @() $rohr
    }
}

# ---------- gemeinsam ----------
function Resolve-Worte($worte, $werte) {
    # Setzt Variablen ein, deren Wert im selben Befehl steht: „Z=main; git push origin $Z“
    foreach ($w in $worte) {
        if (-not $w.Offen) { $w; continue }
        $st = @{ offen = $false; kann = $w.Kann }
        $einfach = '\$(?:\{([A-Za-z_]\w*)\}|([A-Za-z_]\w*))'
        if ([regex]::Replace($w.Text, $einfach, '') -match '\$[{(@*#?!\d'']') { $st.offen = $true }
        $neu = [regex]::Replace($w.Text, $einfach, {
            param($m)
            $v = $werte[$m.Groups[1].Value + $m.Groups[2].Value]
            if ($v -and -not $v.Offen) { return $v.Text }
            $st.offen = $true
            if ($v) { $st.kann += ' ' + $v.Text + ' ' + $v.Kann }
            return '$' + $m.Groups[1].Value + $m.Groups[2].Value   # ${x} und $x gleich schreiben
        })
        if (-not $st.offen -and $w.Nackt) { foreach ($s in ($neu -split '\s+')) { if ($s) { New-Wort $s } } }
        else { New-Wort $neu $st.offen $w.Nackt $st.kann }
    }
}

function Set-Wert($werte, [string]$name, $wort) {
    $alt = $werte[$name]
    if ($alt -and $alt.Text -cne $wort.Text) { $wort = New-Wort $wort.Text $true $false ($alt.Text + ' ' + $alt.Kann + ' ' + $wort.Kann) }
    $werte[$name] = $wort
}

function Find-Programm($a) {
    # Überspringt Zuweisungen, Schlüsselwörter und Vorsätze: „X=1 timeout -s KILL 60 git …“ -> Stelle von git
    $w = $a.Worte; $i = 0
    while ($i -lt $w.Count) {
        $t = $w[$i].Text
        if ($t -match '^[A-Za-z_]\w*\+?=' -or $SCHLUESSELWOERTER -ccontains $t) { $i++; continue }
        $name = ($t -replace '^.*[/\\]', '') -replace '\.exe$', ''
        if (-not $VORSAETZE.ContainsKey($name)) { break }
        if ($name -eq 'xargs') { $a.XArgs = $true }
        $i++
        while ($i -lt $w.Count -and $w[$i].Text.StartsWith('-')) {
            $s = $w[$i].Text; $i++
            if ($name -eq 'env' -and $s -cmatch '^(-C|--chdir)') { $a.Umgelenkt = $true }
            if (($s -cmatch '^-([A-Za-z])$' -and $VORSAETZE[$name].IndexOf($Matches[1], [StringComparison]::Ordinal) -ge 0) -or $s -match $VORSATZ_LANG) { $i++ }
        }
        if ($name -eq 'timeout') { $i++ }
    }
    $a.Stelle = $i
}

function Expand-Aufrufe($liste, $werte) {
    foreach ($a in $liste) {
        if ($a.Dunkel) { $a; continue }
        if ($a.Setzt) { Set-Wert $werte $a.Setzt.Name (@(Resolve-Worte $a.Setzt.Wort $werte)[0]); continue }
        $a.Worte = @(Resolve-Worte $a.Worte $werte)
        Find-Programm $a
        $w = $a.Worte
        if ($a.Stelle -ge $w.Count -or $w[$a.Stelle].Text -cmatch '^(export|local|declare|readonly)$') {
            foreach ($x in $w) {
                if ($x.Text -cmatch '(?s)^([A-Za-z_]\w*)=(.*)$') { $n = $Matches[1]; Set-Wert $werte $n (New-Wort $Matches[2] $x.Offen $false $x.Kann) }
            }
            continue
        }
        $p = $w[$a.Stelle]; $rest = @($w | Select-Object -Skip ($a.Stelle + 1))
        if ($p.Text -ceq 'for' -and $rest.Count -gt 1) { Set-Wert $werte $rest[0].Text (New-Wort ('$(' + (Join-Worte ($rest | Select-Object -Skip 1)) + ')') $true); continue }
        if ($p.Offen -or $p.Text -match $UMWEG) { $a.Dunkel = Join-Worte ($w | Select-Object -Skip $a.Stelle) }
        elseif ($p.Text -ceq 'eval') {
            if (@($rest | Where-Object { $_.Offen }).Count) { $a.Dunkel = 'eval ' + (Join-Worte $rest) }
            else { Expand-Aufrufe (Split-Bash (($rest | ForEach-Object { $_.Text }) -join ' ')) $werte.Clone(); continue }
        }
        elseif ($p.Text -match $SHELL) {
            $c = $false; $nurLesen = $false; $i = 0
            while ($i -lt $rest.Count -and $rest[$i].Text -match '^[-+]') {
                $s = $rest[$i].Text; $i++
                if ($s -cmatch '^-[a-zA-Z]*c') { $c = $true }
                if ($s -cmatch '^-[a-zA-Z]*n') { $nurLesen = $true }
                if ($s -cmatch '^[-+][a-zA-Z]*[oO]$' -or $s -cmatch '^--(rcfile|init-file)$') { $i++ }
            }
            if ($nurLesen) { continue }   # bash -n prüft nur die Schreibweise
            $innen = $null
            if ($c -and $i -lt $rest.Count) { if ($rest[$i].Offen) { $a.Dunkel = 'bash ' + (Join-Worte $rest) } else { $innen = $rest[$i].Text } }
            elseif ($i -ge $rest.Count -and $a.Eingaben.Count) { $innen = $a.Eingaben -join "`n" }
            elseif ($i -ge $rest.Count -and $a.Rohr) { $a.Dunkel = $a.Rohr }
            if ($null -ne $innen) { Expand-Aufrufe (Split-Bash $innen | ForEach-Object { $_.Schale = $true; $_ }) $werte.Clone(); continue }
        }
        $a
    }
}

function Split-Eingabe($ein) {
    $script:HierTexte = @()
    $text = [string]$ein.tool_input.command
    if ($ein.tool_name -eq 'PowerShell') { $liste = @(Split-PowerShell $text); $werte = @{} }
    else { $liste = @(Split-Bash $text); $werte = New-Object Collections.Hashtable ([StringComparer]::Ordinal) }
    return @(Expand-Aufrufe $liste $werte)
}

function ConvertTo-WinPfad([string]$pfad, [string]$basis) {
    # Pfad der Git-Shell -> Windows-Pfad; relative Pfade ab $basis
    if ($pfad -match '^/([A-Za-z])(/.*)?$') { $pfad = $Matches[1] + ':' + $(if ($Matches[2]) { $Matches[2] } else { '/' }) }
    elseif ($pfad -match '^~(/.*)?$') { $pfad = $env:USERPROFILE + $Matches[1] }
    elseif ($pfad -match '^/tmp(/.*)?$') { $pfad = [IO.Path]::GetTempPath().TrimEnd('\') + $Matches[1] }
    if (-not [IO.Path]::IsPathRooted($pfad)) { $pfad = Join-Path $basis $pfad }
    return $pfad
}
