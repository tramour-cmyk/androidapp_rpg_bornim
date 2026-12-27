# Gemeinsamer Teil der drei Haken (wird dort eingebunden, prüft selbst nichts).
# Liest die Eingabe des Hakens und zerlegt einen Bash- oder PowerShell-Befehl in einzelne Aufrufe, damit Text in Anführungszeichen
# (z. B. eine Commit-Nachricht über „git push origin main“) keinen Haken auslöst.
# Achtung PowerShell: „ und “ beenden Zeichenketten in "…", deshalb in Meldungen »…«.

$script:HierTexte = @()   # Inhalte der <<EOF-Blöcke

function Read-Eingabe {
    # [Console]::In läse mit der alten Zeichentabelle, Umlaute gingen kaputt
    $leser = New-Object IO.StreamReader([Console]::OpenStandardInput(), (New-Object Text.UTF8Encoding($false)))
    return $leser.ReadToEnd()
}

function Write-Utf8([IO.Stream]$strom, [string]$text) {
    $b = (New-Object Text.UTF8Encoding($false)).GetBytes($text)
    $strom.Write($b, 0, $b.Length); $strom.Flush()
}

function Stop-Befehl([string]$text) {
    # Beendigungswert 2 = Befehl wird nicht ausgeführt, der Text auf stderr geht an Claude
    Write-Utf8 ([Console]::OpenStandardError()) ("STOPP: " + $text + "`n")
    exit 2
}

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
    # Gibt je Aufruf ein Objekt mit .Worte aus; jedes Wort hat Text und Offen (enthält Variable oder $(…))
    $innen = New-Object Collections.ArrayList
    $alle = New-Object Collections.ArrayList
    $worte = New-Object Collections.ArrayList
    $sb = New-Object Text.StringBuilder
    $z = @{ da = $false; offen = $false; weg = $false }
    $wortEnde = {
        if ($z.da) {
            if ($z.weg) { $z.weg = $false }
            else { [void]$worte.Add([pscustomobject]@{ Text = $sb.ToString(); Offen = $z.offen }) }
        }
        [void]$sb.Clear(); $z.da = $false; $z.offen = $false
    }
    $aufrufEnde = {
        . $wortEnde
        $z.weg = $false
        if ($worte.Count) { [void]$alle.Add([pscustomobject]@{ Worte = $worte.ToArray() }); $worte.Clear() }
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
            [void]$innen.Add($t.Substring($i + 1, $e - $i - 1)); $z.da = $true; $z.offen = $true
            $i = $e
        }
        elseif ($c -eq '$' -and ([string]$n) -match '[\w{@*#?!]') { [void]$sb.Append($c); $z.da = $true; $z.offen = $true }
        elseif ($q -eq '"') { if ($c -eq '"') { $q = '' } else { [void]$sb.Append($c) } }
        elseif ($c -eq "'" -or $c -eq '"') { $q = [string]$c; $z.da = $true }
        elseif ($c -eq '#' -and -not $z.da) { while ($i + 1 -lt $t.Length -and $t[$i + 1] -ne "`n") { $i++ } }
        elseif ($c -eq '<' -or $c -eq '>' -or ($c -eq '&' -and $n -eq '>')) {
            if ($sb.ToString() -match '^\d+$') { [void]$sb.Clear(); $z.da = $false }
            . $wortEnde
            while ($i + 1 -lt $t.Length -and '<>&-|'.IndexOf($t[$i + 1]) -ge 0) { $i++ }
            $z.weg = $true   # das nächste Wort ist das Ziel der Umleitung
        }
        elseif (";|&()`n".IndexOf($c) -ge 0) { . $aufrufEnde }
        elseif ([char]::IsWhiteSpace($c)) { . $wortEnde }
        else { [void]$sb.Append($c); $z.da = $true }
        $i++
    }
    . $aufrufEnde
    foreach ($a in $alle) {
        $a
        # bash -c "…" und eval "…" enthalten selbst Befehle
        $p = Get-ProgrammStelle $a.Worte
        if ($p -lt $a.Worte.Count) {
            $rest = @($a.Worte | Select-Object -Skip ($p + 1) | ForEach-Object { $_.Text })
            if ($a.Worte[$p].Text -match '(^|[/\\])(ba)?sh(\.exe)?$' -and $rest.Count -ge 2 -and $rest[0] -match '^-[a-z]*c$') { Split-Teil $rest[1] }
            elseif ($a.Worte[$p].Text -eq 'eval') { Split-Teil ($rest -join ' ') }
        }
    }
    foreach ($s in $innen) { Split-Teil $s }
}

function Get-ProgrammStelle($worte) {
    # Überspringt Zuweisungen, Schlüsselwörter und Vorsätze: „X=1 timeout 60 git …“ -> Stelle von git
    $i = 0
    while ($i -lt $worte.Count -and $worte[$i].Text -match '^([A-Za-z_]\w*=.*|if|then|else|elif|while|until|do|!|\{|time|env|command|exec|nohup|timeout|-\S+|\d+[smh]?)$') { $i++ }
    return $i
}

function Split-Befehl([string]$text) {
    $script:HierTexte = @()
    return @(Split-Teil (Hide-HierTexte ($text -replace "`r`n", "`n")))
}

$script:Unsicher = $false   # PowerShell-Befehl mit Teilen, deren Wirkung sich nicht sicher lesen lässt

function Split-PowerShell([string]$text) {
    # Zerlegt mit dem Parser von PowerShell selbst; gleiche Ausgabe wie Split-Teil
    $marken = $null; $irrtum = $null
    $baum = [Management.Automation.Language.Parser]::ParseInput($text, [ref]$marken, [ref]$irrtum)
    if ($irrtum.Count) { $script:Unsicher = $true }
    foreach ($b in $baum.FindAll({ param($x) $x -is [Management.Automation.Language.CommandAst] }, $true)) {
        $worte = @(foreach ($e in $b.CommandElements) {
            if ($e -is [Management.Automation.Language.StringConstantExpressionAst]) { [pscustomobject]@{ Text = [string]$e.Value; Offen = $false } }
            elseif ($e -is [Management.Automation.Language.ExpandableStringExpressionAst]) { [pscustomobject]@{ Text = $e.Value; Offen = ($e.NestedExpressions.Count -gt 0) } }
            elseif ($e -is [Management.Automation.Language.CommandParameterAst]) { [pscustomobject]@{ Text = $e.Extent.Text; Offen = ($null -ne $e.Argument) } }
            elseif ($e -is [Management.Automation.Language.ConstantExpressionAst]) { [pscustomobject]@{ Text = $e.Extent.Text; Offen = $false } }
            else { [pscustomobject]@{ Text = $e.Extent.Text; Offen = $true } }
        })
        $prog = $worte[0].Text; $rest = @($worte | Select-Object -Skip 1)
        $offen = @($rest | Where-Object { $_.Offen }).Count -gt 0
        if ($prog -match '^(cd|chdir|sl|pushd|Set-Location|Push-Location)$') {
            $ziel = @($rest | Where-Object { $_.Text -notmatch '^-(LiteralPath|Path|PassThru)$' })
            if ($ziel.Count) { [pscustomobject]@{ Worte = @([pscustomobject]@{ Text = 'cd'; Offen = $false }, $ziel[0]) } }
            continue
        }
        if ($prog -match '(^|[/\\])(ba)?sh(\.exe)?$' -and $rest.Count -ge 2 -and $rest[0].Text -match '^-[a-z]*c$') {
            if ($rest[1].Offen) { $script:Unsicher = $true }
            Split-Teil (Hide-HierTexte ($rest[1].Text -replace "`r`n", "`n"))
            continue
        }
        # Umwege: Programm in einer Variablen, Befehl als Text, „--%“
        if ($worte[0].Offen -or @($rest | Where-Object { $_.Text -eq '--%' }).Count) { $script:Unsicher = $true }
        if ($prog -match '^(iex|Invoke-Expression|cmd(\.exe)?|powershell(\.exe)?|pwsh(\.exe)?|wsl(\.exe)?|start|saps|Start-Process|icm|Invoke-Command)$' -and
            ($offen -or $b.Extent.Text -match 'push')) { $script:Unsicher = $true }
        if ($prog -match '(^|[/\\])git(\.exe)?$') {
            # Variable hinter „push“: Ziel oder Schalter unbekannt
            $nachPush = $false
            foreach ($w in $rest) { if ($nachPush -and $w.Offen) { $script:Unsicher = $true } elseif ($w.Text -ceq 'push') { $nachPush = $true } }
        }
        [pscustomobject]@{ Worte = $worte }
    }
}

function Split-Eingabe($ein) {
    $script:Unsicher = $false; $script:HierTexte = @()
    if ($ein.tool_name -eq 'PowerShell') { return @(Split-PowerShell ([string]$ein.tool_input.command)) }
    return @(Split-Befehl ([string]$ein.tool_input.command))
}

function ConvertTo-WinPfad([string]$pfad, [string]$basis) {
    # Pfad der Git-Shell -> Windows-Pfad; relative Pfade ab $basis
    if ($pfad -match '^/([A-Za-z])(/.*)?$') { $pfad = $Matches[1] + ':' + $(if ($Matches[2]) { $Matches[2] } else { '/' }) }
    elseif ($pfad -match '^~(/.*)?$') { $pfad = $env:USERPROFILE + $Matches[1] }
    elseif ($pfad -match '^/tmp(/.*)?$') { $pfad = [IO.Path]::GetTempPath().TrimEnd('\') + $Matches[1] }
    if (-not [IO.Path]::IsPathRooted($pfad)) { $pfad = Join-Path $basis $pfad }
    return $pfad
}
