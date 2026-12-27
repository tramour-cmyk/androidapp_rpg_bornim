# Prüft die drei Haken mit Beispiel-Eingaben. Schiebt und sendet nichts: Die Haken lesen den Befehl nur als Text,
# und die Proben für main laufen gegen ein Wegwerf-Repo im Temp-Ordner, dessen „origin“ auch dort liegt.
# Aufruf: powershell -NoProfile -ExecutionPolicy Bypass -File .claude/hooks/test_haken.ps1
$script:gut = 0; $script:rot = 0
$script:HakenOrdner = $PSScriptRoot; $script:Pfad = $env:PATH
$utf8 = New-Object Text.UTF8Encoding($false)
[Console]::OutputEncoding = $utf8

function Invoke-Haken([string]$skript, $eingabe) {
    $si = New-Object Diagnostics.ProcessStartInfo('powershell.exe', "-NoProfile -ExecutionPolicy Bypass -File `"$script:HakenOrdner\$skript`"")
    $si.UseShellExecute = $false; $si.CreateNoWindow = $true
    $si.RedirectStandardInput = $true; $si.RedirectStandardOutput = $true; $si.RedirectStandardError = $true
    $si.StandardOutputEncoding = $utf8; $si.StandardErrorEncoding = $utf8
    $si.EnvironmentVariables['PATH'] = $script:Pfad
    $p = [Diagnostics.Process]::Start($si)
    $b = $utf8.GetBytes(($eingabe | ConvertTo-Json -Depth 5 -Compress))
    $p.StandardInput.BaseStream.Write($b, 0, $b.Length); $p.StandardInput.Close()
    $e = $p.StandardError.ReadToEndAsync(); $o = $p.StandardOutput.ReadToEnd(); $p.WaitForExit()
    return @{ Code = $p.ExitCode; Aus = $o; Fehler = $e.Result }
}

function Test-Fall([string]$name, [bool]$ok, [string]$zusatz) {
    if ($ok) { $script:gut++; "gut  $name" } else { $script:rot++; "ROT  $name`n     $zusatz" }
}

function Test-Bash([string]$skript, [string]$name, [string]$befehl, [string]$ordner, [int]$soll, [string]$muster, [string]$werkzeug = 'Bash') {
    $r = Invoke-Haken $skript @{ hook_event_name = 'PreToolUse'; tool_name = $werkzeug; cwd = $ordner; tool_input = @{ command = $befehl } }
    $wort = if ($soll) { 'hält an' } else { 'lässt durch' }
    Test-Fall "${wort}: $name" ($r.Code -eq $soll -and ($r.Fehler + $r.Aus) -match $muster) "Wert $($r.Code), Ausgabe: $($r.Fehler)$($r.Aus)"
}

function Test-PS([string]$skript, [string]$name, [string]$befehl, [string]$ordner, [int]$soll, [string]$muster) {
    Test-Bash $skript "PowerShell, $name" $befehl $ordner $soll $muster 'PowerShell'
}

# ---------- 1. Uhrzeit ----------
'--- uhrzeit.ps1 (hält nie etwas an, geprüft wird nur die Ausgabe)'
foreach ($n in 'Nachricht des Chefs', 'Text mit Umlauten äöüß', '') {
    $vor = [DateTime]::Now
    $r = Invoke-Haken 'uhrzeit.ps1' @{ hook_event_name = 'UserPromptSubmit'; prompt = $n; cwd = $env:TEMP }
    $nach = [DateTime]::Now
    $k = try { ($r.Aus | ConvertFrom-Json).hookSpecificOutput } catch { $null }
    $zeiten = @($vor, $nach) | ForEach-Object { 'Gemessene Uhrzeit: ' + $_.ToString('dd.MM., HH:mm', [Globalization.CultureInfo]::InvariantCulture) + ';' }
    $ok = $r.Code -eq 0 -and $k.hookEventName -eq 'UserPromptSubmit' -and @($zeiten | Where-Object { ([string]$k.additionalContext).StartsWith($_) }).Count
    Test-Fall "liefert die Uhrzeit bei »$n«" $ok $r.Aus
}

# ---------- 2. Schieben nach main ----------
'--- vor-main-schieben.ps1'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('haken-test-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$quelle = "$tmp\quelle"; $bare = "$tmp\origin.git"; $arbeit = "$tmp\arbeit"
function Invoke-Git { & git -c core.hooksPath=NUL -c core.autocrlf=false -c user.name=Test -c user.email=test@example.invalid @args | Out-Null; if ($LASTEXITCODE) { throw "git $args gescheitert" } }
function Set-Datei([string]$pfad, [string]$inhalt) { [void](New-Item -ItemType Directory -Force (Split-Path $pfad)); [IO.File]::WriteAllText($pfad, $inhalt, $utf8) }
function New-Zweig([string]$name, [string]$datei, [string]$inhalt) {
    Invoke-Git -C $arbeit switch -q -C $name origin/main
    Set-Datei "$arbeit\$datei" $inhalt; Invoke-Git -C $arbeit add -A; Invoke-Git -C $arbeit commit -q -m $name
}
try {
    [void](New-Item -ItemType Directory $quelle)
    Invoke-Git init -q -b main $quelle
    Set-Datei "$quelle\docs\PROJEKTPLAN.md" "Plan`n"
    Set-Datei "$quelle\docs\LISTE-FIGUREN.md" "Figuren`n"
    Set-Datei "$quelle\docs\firma\webseite\index.html" "x`n"
    Set-Datei "$quelle\godot\project.godot" "x`n"
    Set-Datei "$quelle\godot\tests\logik.txt" "eins`nzwei`n"
    Set-Datei "$quelle\.github\workflows\godot.yml" "name: Bau`non: push`n"
    # Platzhalter für die fünf Werkzeuge: rot, sobald die passende Datei daliegt
    Set-Datei "$quelle\tools\projektplan_test.py" "import os, sys; print('Plan geprüft'); sys.exit(os.path.exists('plan_rot'))`n"
    Set-Datei "$quelle\tools\gegenstaende.py" "import os, sys; sys.exit(sys.argv[1:] != ['--pruefen'] or os.path.exists('gegenstand_rot'))`n"
    Set-Datei "$quelle\tools\figurenpruefung.py" "import os, sys; sys.exit(sys.argv[1:] != ['--pruefen'] or os.path.exists('befund_rot'))`n"
    Set-Datei "$quelle\tools\figuren.py" ("import os, sys`nif sys.argv[1] == '--katalog':`n    open(sys.argv[2], 'w').write('Katalog'); sys.exit(os.path.exists('katalog_rot'))`n" +
        "sys.exit(sys.argv[1:] != ['--pruefen', 'docs/LISTE-FIGUREN.md'] or os.path.exists('liste_rot'))`n")
    Invoke-Git -C $quelle add -A; Invoke-Git -C $quelle commit -q -m Anfang
    Invoke-Git clone -q --bare $quelle $bare
    Invoke-Git clone -q $bare $arbeit
    $h = 'vor-main-schieben.ps1'; $p = 'git push origin HEAD:main'
    $arbeitSh = '/' + $arbeit.Substring(0, 1).ToLower() + $arbeit.Substring(2).Replace('\', '/')

    New-Zweig 'claude/plan' 'docs\PROJEKTPLAN.md' "Plan neu`n"
    Test-Bash $h 'reiner Plan-Commit' $p $arbeit 0 '^$'
    Test-Fall 'Prüfungen hinterlassen keine Datei' (-not (& git -C $arbeit status --porcelain --ignored)) 'Arbeitsbaum nicht sauber'
    Test-Bash $h 'Plan-Commit über cd und Umleitung' "cd `"$arbeitSh`" && git fetch -q && $p 2>&1 | tail -3" $env:TEMP 0 '^$'
    Test-Bash $h 'Schieben auf den eigenen Zweig' 'git push -u origin claude/plan' $arbeit 0 '^$'
    Test-Bash $h 'Zweig mit main im Namen' 'git push origin claude/main-menue' $arbeit 0 '^$'
    Test-Bash $h 'Commit-Text erwähnt git push origin main' "git commit -m `"`$(cat <<'EOF'`nHinweis: git push origin main (nie --force), don't`nEOF`n)`" && git push origin claude/plan" $arbeit 0 '^$'
    Test-Bash $h 'anderer Befehl' 'echo "git push origin main"' $arbeit 0 '^$'
    Test-Bash $h '--force' 'git push --force origin HEAD:main' $arbeit 2 '--force ist verboten'
    Test-Bash $h '--force-with-lease' 'git push --force-with-lease=main origin HEAD:main' $arbeit 2 '--force-with-lease ist verboten'
    Test-Bash $h '-uf' 'git push -uf origin HEAD:main' $arbeit 2 '-uf ist verboten'
    Test-Bash $h '+HEAD:main' 'git push origin +HEAD:main' $arbeit 2 '\+HEAD:main ist verboten'
    Test-Bash $h '--no-verify' 'git push origin HEAD:main --no-verify' $arbeit 2 '--no-verify ist verboten'
    Test-Bash $h 'main löschen' 'git push origin :main' $arbeit 2 'Zweig löschen'
    Test-Bash $h 'Commit und Schieben in einem Befehl' "git commit -qam x && $p" $arbeit 2 'eigener Befehl'
    Test-Bash $h 'andere Quelle als der ausgecheckte Stand' 'git push origin origin/main:main' $arbeit 2 'anderer Stand'
    Test-Bash $h 'Verzeichnis nur als unbekannte Variable' "git -C `"`$W`" push origin HEAD:main" $arbeit 2 'Arbeitsverzeichnis nicht erkennbar'
    Test-Bash $h '--force auf anderem Zweig' 'git push --force origin claude/plan' $arbeit 2 '--force ist verboten'
    Test-Bash $h '--force-with-lease auf anderem Zweig' 'git push --force-with-lease' $arbeit 2 '--force-with-lease ist verboten'
    Test-Bash $h '-f auf anderem Zweig' 'git push -f origin claude/plan' $arbeit 2 '-f ist verboten'
    Test-Bash $h '+ref auf anderem Zweig' 'git push origin +claude/plan' $arbeit 2 '\+claude/plan ist verboten'
    Test-Bash $h '--no-verify auf anderem Zweig' 'git push --no-verify origin claude/plan' $arbeit 2 '--no-verify ist verboten'
    Test-PS $h 'reiner Plan-Commit nach main' "Set-Location -LiteralPath '$arbeit'; $p" $env:TEMP 0 '^$'
    Test-PS $h 'eigener Zweig' '$x = git push -u origin claude/plan; if ($?) { $x }' $arbeit 0 '^$'
    Test-PS $h 'Commit-Text erwähnt git push origin main' "git commit -m @'`nHinweis: git push --force origin main, don't`n'@`ngit push origin claude/plan" $arbeit 0 '^$'
    Test-PS $h 'nur Ausgabe' 'Write-Output "git push origin main"' $arbeit 0 '^$'
    Test-PS $h 'Variable als Zweig ohne main' 'git push origin $zweig' $arbeit 0 '^$'
    Test-PS $h '--force auf anderem Zweig' '& git push --force origin claude/plan' $arbeit 2 '--force ist verboten'
    Test-PS $h 'Commit und Schieben in einem Befehl' "git commit -qam x; if (`$?) { $p }" $arbeit 2 'eigener Befehl'
    Test-PS $h 'Ziel in Variable, Wert unklar' '$z = Get-Ziel "main"; git push origin "HEAD:$z"' $arbeit 2 'kann main sein'
    Test-PS $h 'Umweg Invoke-Expression' "Invoke-Expression '$p'" $arbeit 2 'über das Bash-Werkzeug'
    Test-PS $h 'Programm in Variable' '& $git push origin HEAD:main' $arbeit 2 'über das Bash-Werkzeug'
    Test-PS $h 'mit && verkettet' "git fetch && $p" $arbeit 0 '^$'
    Test-PS $h 'Schreibfehler, nicht lesbar' "git push origin HEAD:main 'offen" $arbeit 2 'nicht sicher lesen'
    Test-PS $h 'main nur in anderem Teilbefehl' 'git log main; git push origin $zweig' $arbeit 0 '^$'
    Test-PS $h 'Variable als Schalter' 'git push $F origin claude/plan' $arbeit 2 'auch ein Schalter'
    # M1: Umwege nach main
    foreach ($f in @(
        @('HEAD:heads/main', 'git push origin HEAD:heads/main --force', 'force ist verboten'),
        @('-c push.default', 'git -c push.default=matching push origin', 'ändert das Ziel'),
        @('-c remote.origin.push', 'git -c user.name=x -c remote.origin.push=HEAD:main push', 'ändert das Ziel'),
        @('Doppelpunkt allein', 'git push origin :', 'alle gleichnamigen'),
        @('Muster *', "git push origin 'refs/heads/*:refs/heads/*'", 'umfasst auch main'),
        @('--all', 'git push --all origin', 'schieben auch main'),
        @('xargs', 'echo main | xargs git push origin', 'kann main sein'),
        @('xargs -I', 'echo main | xargs -I{} git push origin HEAD:{}', 'kann main sein'),
        @('| bash', 'echo "git push origin HEAD:main" | bash', 'nicht sicher lesen'),
        @('cmd //c', 'cmd //c "git push origin HEAD:main"', 'nicht sicher lesen'),
        @('powershell -Command', 'powershell -NoProfile -Command "git push origin HEAD:main"', 'nicht sicher lesen'),
        @('eval mit Variable', 'eval "$X git push origin main"', 'nicht sicher lesen'),
        @('Git-Kurzname über -c', 'git -c alias.p=push p origin main', 'nicht sicher lesen'),
        @('Zweig aus Schleife', 'for z in claude/plan main; do git push origin "$z"; done', 'kann main sein'),
        @('Klammern im Ziel', 'git push origin HEAD:{main,x}', 'erst beim Ausführen'),
        @('Vorgabewert im Ziel', 'git push origin "HEAD:${Z:-main}"', 'erst beim Ausführen'),
        @('$''…'' im Ziel', "git push origin HEAD:`$'main'", 'erst beim Ausführen'),
        @('cd in Unterschale davor', "(cd '$quelle' && ls); $p", 'cd in einer Unterschale'),
        @('cd in bash -c davor', "bash -c 'cd /c && ls'; $p", 'cd in einer Unterschale'),
        @('pushd und popd davor', "pushd '$quelle'; ls; popd; $p", 'steht popd'),
        @('git push nach Unterschale, main ausgecheckt', "cd '$quelle'; (cd '$arbeit' && ls); git push", 'cd in einer Unterschale'),
        @('GIT_DIR', "GIT_DIR='$quelle/.git' $p", 'GIT_DIR'),
        @('export GIT_WORK_TREE', "export GIT_WORK_TREE='$quelle'; $p", 'GIT_DIR'),
        @('--git-dir', "git --git-dir='$quelle/.git' push origin HEAD:main", 'GIT_DIR'),
        @('--git-dir ohne Zweig', "git --git-dir '$quelle/.git' push", 'nicht erkennbar'),
        @('env -C', "env -C '$quelle' $p", 'GIT_DIR'),
        @('--dry-run aufgehoben', 'git push --dry-run --no-dry-run --force origin x', '--force ist verboten'),
        @('-n im Bündel', 'git push -nf origin HEAD:main', '-nf ist verboten'),
        @('gh api contents', 'gh api -X PUT repos/a/b/contents/x.md -f branch=main', 'über GitHub'),
        @('gh api refs', 'gh api --method PATCH repos/a/b/git/refs/heads/main -f sha=1', 'über GitHub'),
        @('gh pr merge', 'gh -R a/b pr merge 12 --squash', 'über GitHub'),
        @('gh api merge', 'gh api -X PUT repos/a/b/pulls/12/merge', 'über GitHub'),
        @('--force in Variable', 'F=--force; git push $F origin claude/plan', '--force ist verboten'),
        @('Variable als Schalter', 'git push $F origin claude/plan', 'auch ein Schalter'),
        @('anderen Zweig löschen: --delete', 'git push origin --delete claude/plan', 'Zweig löschen'),
        @('anderen Zweig löschen: -d', 'git push -d origin claude/plan', 'Zweig löschen'),
        @('anderen Zweig löschen: :zweig', 'git push origin :claude/plan', 'Zweig löschen'))) {
        Test-Bash $h $f[0] $f[1] $arbeit 2 $f[2]
    }
    # Was weiter durchgehen muss
    foreach ($f in @(
        @('--dry-run nach main', 'git push --dry-run --force origin HEAD:main'),
        @('bash -n', 'bash -n -c "git push --force origin main"'),
        @('unbekannter Zweig in Variable', 'git log main; git push -u origin "$zweig"'),
        @('Muster ohne main', "git push origin 'refs/heads/claude/*:refs/heads/claude/*'"),
        @('adb push über Variable', '"$ADB" push bau.apk /sdcard/'),
        @('gh pr view', 'gh pr view 12 --json mergeable'),
        @('gh pr list --search merge', 'gh pr list --search merge'),
        @('gh api nur lesen', 'gh api repos/a/b/git/refs/heads/main'),
        @('gh api contents auf Zweig', 'gh api -X PUT repos/a/b/contents/x.md -f branch=claude/x'),
        @('Unterschale vor eigenem Zweig', "(cd '$quelle' && ls); git push origin claude/plan"),
        @('Klammervariable als Zweig', 'git push origin "${zweig}"'),
        @('cd in $(…) davor', "W=`$(cd /c && pwd); $p"),
        @('git stash list davor', "git stash list && $p"),
        @('Commit in anderem Repo davor', "git -C '$quelle' commit -qm x; $p"),
        @('Verzeichnis in bekannter Variable', "W='$arbeitSh'; git -C `"`$W`" push origin HEAD:main"))) {
        Test-Bash $h $f[0] $f[1] $arbeit 0 '^$'
    }
    New-Zweig 't-a' 'docs\firma\webseite\neu.html' 'x'
    Test-Bash $h '(a) Webseite' $p $arbeit 2 '\(a\) Webseite'
    Test-PS $h '(a) Webseite' "git -C '$arbeit' push origin HEAD:main 2>&1 | Select-Object -Last 3" $env:TEMP 2 '\(a\) Webseite'
    Test-PS $h '(a) Webseite über bash -c' "bash -c '$p'" $arbeit 2 '\(a\) Webseite'
    foreach ($f in @(
        @('HEAD:heads/main', 'git push origin HEAD:heads/main'), @('-c davor', 'git -c a.b=c -c d.e=f push origin HEAD:main'),
        @('nice', "nice -n 5 $p"), @('sudo', "sudo -u ich $p"), @('stdbuf', "stdbuf -oL $p"), @('env -u', "env -u X A=1 $p"),
        @('timeout -s', "timeout -s KILL 60 $p"), @('bash -e -c', "bash -e -c '$p'"), @('bash <<EOF', "bash <<EOF`n$p`nEOF"),
        @('bash <<<', "bash <<< '$p'"), @('eval', "eval '$p'"), @('Ziel in bekannter Variable', 'Z=main; git push origin "HEAD:$Z"'),
        @('send-pack', 'git send-pack origin HEAD:main'), @('git.exe mit Pfad', '"/c/Program Files/Git/bin/git.exe" push origin HEAD:main'))) {
        Test-Bash $h "erkennt main: $($f[0])" $f[1] $arbeit 2 '\(a\) Webseite'
    }
    Test-PS $h 'Push-Location davor' "Push-Location '$quelle'; Pop-Location; $p" $arbeit 2 'eigener Befehl'
    Test-PS $h 'GIT_DIR in $env:' "`$env:GIT_DIR = '$quelle\.git'; $p" $arbeit 2 'GIT_DIR'
    Invoke-Git -C $arbeit config remote.origin.push HEAD:main
    Test-Bash $h 'remote.origin.push zeigt auf main' 'git push' $arbeit 2 '\(a\) Webseite'
    Test-Bash $h 'remote.origin.push zeigt auf main, mit origin' 'git push origin' $arbeit 2 '\(a\) Webseite'
    Invoke-Git -C $arbeit config remote.origin.push refs/heads/t-a:refs/heads/main
    Test-Bash $h 'feste Umleitung des Zweigs auf main' 'git push origin t-a' $arbeit 2 '\(a\) Webseite'
    Test-Bash $h 'feste Umleitung, anderer Zweig' 'git push origin claude/plan' $arbeit 0 '^$'
    Invoke-Git -C $arbeit config --unset remote.origin.push
    Invoke-Git -C $arbeit config push.default matching
    Test-Bash $h 'push.default=matching' 'git push' $arbeit 2 'matching'
    Invoke-Git -C $arbeit config --unset push.default
    New-Zweig 't-b' 'godot\project.godot' 'y'
    Test-Bash $h '(b) project.godot' "git -C $arbeitSh push origin HEAD:refs/heads/main" $env:TEMP 2 '\(b\)'
    New-Zweig 't-c' 'godot\tests\logik.txt' "eins`nzwei`neins`n"
    Test-Bash $h '(c) doppelter Test' $p $arbeit 2 '\(c\).*eins'
    New-Zweig 't-d' '.github\workflows\godot.yml' "name: [offen`n"
    Test-Bash $h '(d) kaputte Baudatei' $p $arbeit 2 '\(d\)'
    New-Zweig 't-e1' 'plan_rot' 'x'
    Test-Bash $h '(e) Plan rot' $p $arbeit 2 '\(e\) tools/projektplan_test.py.*Plan geprüft'
    New-Zweig 't-e2' 'gegenstand_rot' 'x'
    Test-Bash $h '(e) Gegenständekatalog rot' $p $arbeit 2 '\(e\) tools/gegenstaende.py --pruefen'
    New-Zweig 't-e3' 'befund_rot' 'x'
    Test-Bash $h '(e) Figurenprüfung mit neuem Befund' $p $arbeit 2 '\(e\) tools/figurenpruefung.py --pruefen'
    New-Zweig 't-e4' 'liste_rot' 'x'
    Test-Bash $h '(e) Figurenliste veraltet' $p $arbeit 2 '\(e\) tools/figuren.py --pruefen docs/LISTE-FIGUREN.md'
    New-Zweig 't-e5' 'katalog_rot' 'x'
    Test-Bash $h '(e) Figurenkatalog nicht erzeugbar' $p $arbeit 2 '\(e\) tools/figuren.py --katalog'
    New-Zweig 'claude/plan' 'docs\PROJEKTPLAN.md' "Plan neu`n"
    $script:Pfad = (Split-Path (Get-Command git).Source) + ";$env:SystemRoot\System32;$env:SystemRoot\System32\WindowsPowerShell\v1.0"
    Test-Bash $h 'Python fehlt' $p $arbeit 2 'Python fehlt'
    $script:Pfad = $env:PATH
    Invoke-Git -C $arbeit remote set-url origin 'http://127.0.0.1:9/nichts.git'
    Test-Bash $h 'kein Netz' $p $arbeit 2 'git fetch gescheitert'
    Test-Bash $h 'kein Netz, eigener Zweig' 'git push origin claude/plan' $arbeit 0 '^$'
    Invoke-Git -C $arbeit remote set-url origin $bare
    Invoke-Git -C $arbeit switch -q main; Set-Datei "$arbeit\godot\project.godot" 'z'; Invoke-Git -C $arbeit commit -qam z
    Test-Bash $h 'git push ohne Angaben auf main' 'git push' $arbeit 2 '\(b\)'
    Test-Bash $h 'unbekanntes Ziel, ausgecheckt ist main' 'git push origin "$zweig"' $arbeit 2 'kann main sein'
    New-Zweig 'claude/alt' 'docs\PROJEKTPLAN.md' "Plan alt`n"
    Set-Datei "$quelle\docs\neu.md" 'x'; Invoke-Git -C $quelle add -A; Invoke-Git -C $quelle commit -q -m weiter
    Invoke-Git -C $bare fetch -q $quelle main:main
    Test-Bash $h '(f) nicht auf dem neuesten main' $p $arbeit 2 '\(f\)'

    # ---------- 3. Telegram ----------
    '--- vor-telegram.ps1'
    $h = 'vor-telegram.ps1'; $s = 'bash /c/Bornim/sokrates_telegram/senden.sh'
    Set-Datei "$arbeit\bild 1.png" 'x'
    Set-Datei "$arbeit\text.txt" ('Bello: ' + 'ä' * 1000)
    $bild = "$arbeitSh/bild 1.png"
    Test-Bash $h 'kurzer Text' "$s Bello `"Bello: Der Testbau ist fertig, größer als gestern.`"" $arbeit 0 '^$'
    Test-Bash $h 'Bild vorhanden' "$s --bild `"$bild`" Bello `"Bello: Das neue Schild.`"" $arbeit 0 '^$'
    Test-Bash $h 'genau 980 Zeichen mit Bild' "$s --bild `"$bild`" Bello `"Bello: $('a' * 973)`"" $arbeit 0 '^$'
    Test-Bash $h 'langer Text ohne Bild' "$s Bello `"Bello: $('a ' * 1900)`"" $arbeit 0 '^$'
    Test-Bash $h 'erlaubte Kürzel und Zitat' ($s + ' Bello "Bello: Die APK hat 90 MB, im Bild steht „TOD“."') $arbeit 0 '^$'
    Test-Bash $h 'meldung.sh mit anderem Namen' 'tools/meldung.sh Ida "Ida: fertig"' $arbeit 0 '^$'
    Test-Bash $h 'meldung.sh nur lesen' 'grep -n "NICHT" tools/meldung.sh' $arbeit 0 '^$'
    Test-Bash $h 'Text in Variable (mit Hinweis)' "$s Bello `"`$TEXT`"" $arbeit 0 'Text nicht geprüft'
    Test-Bash $h 'Name am Anfang fehlt' "$s Bello `"Der Testbau ist fertig.`"" $arbeit 2 'beginnt nicht mit »Bello: «'
    Test-Bash $h '981 Zeichen mit Bild' "$s --bild `"$bild`" Bello `"Bello: $('a' * 974)`"" $arbeit 2 '981 Zeichen, erlaubt sind 980'
    Test-Bash $h 'zu lang ohne Bild' "$s Bello `"Bello: $('a ' * 2000)`"" $arbeit 2 'erlaubt sind 4000'
    Test-Bash $h 'Text aus Datei zu lang für Bild' "$s --bild `"$bild`" Bello `"`$(cat text.txt)`"" $arbeit 2 '1007 Zeichen'
    Test-Bash $h 'Anhang fehlt' "$s Bello `"Bello: Film`" --film /c/gibt/es/nicht.mp4" $arbeit 2 'Anhang fehlt'
    Test-Bash $h 'Wort in Großbuchstaben' "$s Bello `"Bello: Das ist NICHT fertig.`"" $arbeit 2 'NICHT; bitte ausschreiben'
    Test-Bash $h 'Kürzel im Hier-Text' "$s Bello `"`$(cat <<'EOF'`nBello: Das geht z. B. so.`nEOF`n)`"" $arbeit 2 'Kürzel im Text: z\. B\.'
    Test-Bash $h 'Kürzel bei meldung.sh' "cd $arbeitSh && bash tools/meldung.sh Ida `"Ida: im UI fertig`"" $env:TEMP 2 'Kürzel im Text: UI'
    Test-Bash $h 'senden.sh mit anderem Namen' "$s Ida `"Ida: fertig`"" $arbeit 0 '^$'
    Test-Bash $h 'Name passt nicht zum Text' "$s Ida `"Bello: fertig`"" $arbeit 2 'beginnt nicht mit »Ida: «'
    Test-Bash $h 'Name fehlt bei meldung.sh' 'bash tools/meldung.sh Ida "Das ist fertig."' $arbeit 2 'beginnt nicht mit »Ida: «'
    Test-PS $h 'kurzer Text' "$s Bello 'Bello: Der Testbau ist größer.'" $arbeit 0 '^$'
    Test-PS $h 'Bild vorhanden' "$s --bild '$bild' Bello `"Bello: Das neue Schild.`"" $arbeit 0 '^$'
    Test-PS $h 'langer Text ohne Bild' "$s Bello @'`nBello: $('a ' * 1900)`n'@" $arbeit 0 '^$'
    Test-PS $h 'Text in Variable (mit Hinweis)' "$s Bello `$t" $arbeit 0 'Text nicht geprüft'
    Test-PS $h 'Name am Anfang fehlt' "$s Bello 'Der Testbau ist fertig.'" $arbeit 2 'beginnt nicht mit »Bello: «'
    Test-PS $h '981 Zeichen mit Bild' "$s --bild '$bild' Bello 'Bello: $('a' * 974)'" $arbeit 2 '981 Zeichen, erlaubt sind 980'
    Test-PS $h 'Anhang fehlt' "$s --film C:\gibt\es\nicht.mp4 Bello 'Bello: Film'" $arbeit 2 'Anhang fehlt'
    Test-PS $h 'Großbuchstaben' "& 'C:\Program Files\Git\bin\bash.exe' /c/Bornim/sokrates_telegram/senden.sh Bello 'Bello: Das ist NICHT fertig.'" $arbeit 2 'NICHT; bitte ausschreiben'
    Test-Bash $h 'Text in bekannter Variable' "T='Bello: Das ist NICHT fertig.'; $s Bello `"`$T`"" $arbeit 2 'NICHT; bitte'
    Test-Bash $h 'Anhang entsteht im selben Befehl' "magick a.png /c/gibt/es/neu.png && $s --bild /c/gibt/es/neu.png Bello `"Bello: Bild`"" $arbeit 0 'Anhang nicht geprüft'
    Test-Bash $h 'Anhang entsteht durch Umleitung' "python bau.py > /c/gibt/es/neu.txt; $s --datei /c/gibt/es/neu.txt Bello `"Bello: Liste`"" $arbeit 0 'Anhang nicht geprüft'
    Test-Bash $h 'Schreibweise --bild=datei' "$s --bild=/c/gibt/es/nicht.png Bello `"Bello: Bild`"" $arbeit 2 'Anhang fehlt'
    Test-Bash $h 'nice bash' "nice $s Bello 'fertig'" $arbeit 2 'beginnt nicht mit'
    Test-Bash $h 'Punkt statt bash' ". /c/Bornim/sokrates_telegram/senden.sh Bello 'fertig'" $arbeit 2 'beginnt nicht mit'
    Test-Bash $h 'nur Schreibweise prüfen (bash -n)' 'bash -n tools/meldung.sh' $arbeit 0 '^$'
    $daumen = [char]::ConvertFromUtf32(0x1F44D)
    Test-Bash $h '980 Zeichen, davon 100 Bildzeichen' "$s --bild `"$bild`" Bello `"Bello: $($daumen * 100)$('a' * 873)`"" $arbeit 0 '^$'
    Test-Bash $h '981 Zeichen, davon 100 Bildzeichen' "$s --bild `"$bild`" Bello `"Bello: $($daumen * 100)$('a' * 874)`"" $arbeit 2 'hat 981 Zeichen'

    # ---------- 4. Der Haken selbst ist kaputt (an einer Kopie) ----------
    '--- gemeinsamer Teil fehlt oder ist kaputt'
    $script:HakenOrdner = "$tmp\haken"; [void](New-Item -ItemType Directory $script:HakenOrdner)
    Copy-Item "$PSScriptRoot\vor-*.ps1" $script:HakenOrdner
    foreach ($lage in 'fehlt', 'ist kaputt') {
        if ($lage -ne 'fehlt') { Set-Datei "$script:HakenOrdner\befehl-zerlegen.ps1" 'function Kaputt { (' }
        Test-Bash 'vor-main-schieben.ps1' "Teil ${lage}: --force nach main" 'git push --force origin HEAD:main' $arbeit 2 'selbst gescheitert'
        Test-Bash 'vor-telegram.ps1' "Teil ${lage}: Meldung" "$s Bello `"Bello: gut`"" $arbeit 2 'selbst gescheitert'
        Test-Bash 'vor-main-schieben.ps1' "Teil ${lage}: anderer Befehl geht weiter" 'ls' $arbeit 0 '^$'
    }
} catch {
    $script:rot++; "ROT  Aufbau der Proben: $($_.Exception.Message)"
} finally {
    if (Test-Path $tmp) { Remove-Item -Recurse -Force -Confirm:$false $tmp }
}
"HAKEN $script:gut gut, $script:rot rot"
exit [int]($script:rot -gt 0)
