# Haken UserPromptSubmit: liefert Claude vor jeder Nachricht die gemessene Ortszeit des Rechners.
$zeit = [DateTime]::Now.ToString('dd.MM., HH:mm', [Globalization.CultureInfo]::InvariantCulture)
$text = "Gemessene Uhrzeit: $zeit; den Kopf jeder Nachricht damit beginnen: **Name** [$zeit]"
@{ hookSpecificOutput = @{ hookEventName = 'UserPromptSubmit'; additionalContext = $text } } | ConvertTo-Json -Compress
exit 0
