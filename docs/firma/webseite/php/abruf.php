<?php
// Gibt alle Rückmeldungen als Textzeilen (JSON) aus. Eigener Schlüssel, nicht das Testerpasswort; nur per POST.
declare(strict_types=1);
$zugang = require __DIR__ . '/zugang.php';
$z = $zugang['abruf'];
$wort = $_POST['schluessel'] ?? '';
header('Content-Type: application/x-ndjson; charset=utf-8');
header('Cache-Control: no-store');
if (!is_string($wort) || !hash_equals($z['hash'], hash_pbkdf2('sha256', $wort, $z['salz'], $z['runden']))) {
    sleep(1);
    http_response_code(403);
    exit;
}
$datei = __DIR__ . '/daten/meldungen.php';
if (is_file($datei)) echo substr(file_get_contents($datei), strlen("<?php exit; ?>\n"));
