<?php
// Testerzugang: prüft das gemeinsame Passwort und schreibt Rückmeldungen in eine Datei auf dem eigenen Webspace.
// Ohne Cookies und ohne fremde Dienste. Passwörter stehen nur als Prüfsumme in zugang.php (baut bauen.py beim Hochladen).
declare(strict_types=1);

const GUELTIG_S = 14400;      // so lange gilt eine Anmeldung: Zeit genug zum Ausfüllen
const TAG_MAX = 200;          // Einträge am Tag, gegen Spam
const FELD_MAX = 3000;        // Zeichen je Textfeld
const GERAET_MAX = 12000;     // Zeichen für Geräteinfos und Auszug
const DATEI_MAX = 20000000;   // Byte für alle Meldungen zusammen
const SPERRE = "<?php exit; ?>\n";   // erste Zeile der Datendatei: im Browser bleibt sie leer

$zugang = require __DIR__ . '/zugang.php';

function passt(string $wort, array $z): bool {
    return hash_equals($z['hash'], hash_pbkdf2('sha256', $wort, $z['salz'], $z['runden']));
}

function marke(int $bis, array $zugang): string {
    return $bis . '.' . hash_hmac('sha256', (string) $bis, $zugang['tester']['hash']);
}

function marke_gilt(string $m, array $zugang): bool {
    $bis = (int) explode('.', $m)[0];
    return $bis > time() && hash_equals(marke($bis, $zugang), $m);
}

function feld(string $name): string {
    $w = $_POST[$name] ?? '';
    if (is_array($w)) $w = implode(', ', array_filter($w, 'is_string'));     // Mehreres angekreuzt
    return is_string($w) ? trim(mb_substr($w, 0, in_array($name, ['geraet', 'auszug'], true) ? GERAET_MAX : FELD_MAX)) : '';
}

function datei(): string {
    $ordner = __DIR__ . '/daten';
    if (!is_dir($ordner)) {
        mkdir($ordner, 0700);
        file_put_contents($ordner . '/.htaccess', "Require all denied\n");
    }
    return $ordner . '/meldungen.php';
}

function speichern(array $eintrag): bool {
    $f = fopen(datei(), 'c+');
    if (!$f || !flock($f, LOCK_EX)) return false;
    $heute = 0;
    while (($zeile = fgets($f)) !== false) {
        if (str_starts_with($zeile, '{"zeit":"' . date('Y-m-d'))) $heute++;
    }
    $gut = false;
    if ($heute < TAG_MAX && ftell($f) < DATEI_MAX) {
        if (ftell($f) === 0) fwrite($f, SPERRE);
        $gut = fwrite($f, json_encode($eintrag, JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE) . "\n") !== false;
    }
    fclose($f);
    return $gut;
}

// Ergebnis für die Seite: 'tor' (Passwort eingeben), 'bogen' (Formulare), 'danke'
$stand = 'tor';
$hinweis = '';
$marke = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (isset($_POST['passwort'])) {
        if (is_string($_POST['passwort']) && passt(trim($_POST['passwort']), $zugang['tester'])) {
            $stand = 'bogen';
            $marke = marke(time() + GUELTIG_S, $zugang);
        } else {
            sleep(1);     // bremst das Durchprobieren
            $hinweis = 'Das Passwort stimmt nicht. Es steht in deiner Einladung.';
        }
    } elseif (is_string($_POST['marke'] ?? null) && marke_gilt($_POST['marke'], $zugang)) {
        $stand = 'bogen';
        $marke = $_POST['marke'];
        $felder = ['art', 'kuerzel', 'build', 'ort', 'getan', 'passiert', 'erwartet', 'fehlerart', 'weiter', 'nochmal', 'auszug', 'geraet',
            'volk', 'herkunft', 'kampfweise', 'erfahrung', 'zeit_gespielt', 'weit', 'tode', 'aufgehoert_grund', 's_ziel', 's_bedienung',
            's_lesbar', 's_kerben', 's_kampf', 's_spass', 's_geschichte', 's_bild', 's_klang', 'stufe', 'schwierigkeit', 'kampfdauer',
            'haerte', 'technik', 'anfang', 'gut', 'zaeh', 'verbessern', 'zuerst', 'kapitel2', 'bezahlen', 'sonst'];
        $eintrag = ['zeit' => date('Y-m-d H:i')];
        foreach ($felder as $n) {
            if (feld($n) !== '') $eintrag[$n] = feld($n);
        }
        if (count($eintrag) <= 2) {
            $hinweis = 'Da steht noch nichts drin. Ein Satz genügt schon.';
        } elseif (speichern($eintrag)) {
            $stand = 'danke';
        } else {
            $hinweis = 'Das Speichern hat nicht geklappt. Geh im Browser zurück, dein Text steht noch da, und schick ihn uns bitte per Mail.';
        }
    } else {
        $hinweis = 'Die Anmeldung ist abgelaufen. Geh im Browser zurück und kopiere deinen Text, dann melde dich neu an.';
    }
}
