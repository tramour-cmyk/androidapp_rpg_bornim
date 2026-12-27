# Haken UserPromptSubmit: liefert Claude vor jeder Nachricht die gemessene Ortszeit des Rechners.
. (Join-Path $PSScriptRoot 'befehl-zerlegen.ps1')
$zeit = [DateTime]::Now.ToString('dd.MM., HH:mm', [Globalization.CultureInfo]::InvariantCulture)
$text = "Gemessene Uhrzeit: $zeit; den Kopf jeder Nachricht damit beginnen: **Name** [$zeit]"
$aus = @{ hookSpecificOutput = @{ hookEventName = 'UserPromptSubmit'; additionalContext = $text } } | ConvertTo-Json -Compress
Write-Utf8 ([Console]::OpenStandardOutput()) $aus
exit 0
