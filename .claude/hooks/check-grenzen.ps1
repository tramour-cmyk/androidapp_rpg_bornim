$staged = git diff --cached --name-only
$verboten = @("local.properties", ".env", "godot/project.godot")

foreach ($file in $staged) {
    if ($verboten -contains $file -or $file -match "\.(keystore|jks|p12)$") {
        Write-Error "STOPP (CLAUDE.md Grenze): Verbotene Datei im Commit: $file"
        exit 1
    }
}
exit 0
