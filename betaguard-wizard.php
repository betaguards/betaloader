<?php
/**
 * BetaGuard Sunucu Uyumluluk ve Kurulum Tanı Sihirbazı (betaguard-wizard.php)
 * PHP 8.1 - 8.6+ | PHP-FPM / LiteSpeed LSPHP / CLI / Windows ProLocal uyumlu.
 * Kullanım sonrası canlı sunucudan kaldırmanız güvenlik açısından önerilir.
 * UTF-8 (BOM'suz).
 */
declare(strict_types=1);

$isCli = (PHP_SAPI === 'cli' || PHP_SAPI === 'phpdbg');

$phpMajorMinor = PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION;
$isWindows = (DIRECTORY_SEPARATOR === '\\');
$isZts = defined('PHP_ZTS') && PHP_ZTS === 1;
$arch = php_uname('m');
$extDir = (string)ini_get('extension_dir');
$loadedIni = php_ini_loaded_file() ?: '(yok)';
$scannedIni = php_ini_scanned_files() ?: '(yok)';
$opcacheLoaded = extension_loaded('Zend OPcache');
$bgLoaded = extension_loaded('betaguard');

$expectedBinary = $isWindows
    ? sprintf('php_betaguard_win_%s.dll', $phpMajorMinor)
    : sprintf('betaguard_lin_%s.so', $phpMajorMinor);

$recommendedIniPath = $isWindows
    ? $loadedIni
    : match (PHP_SAPI) {
        'fpm-fcgi'  => sprintf('/etc/php/%s/fpm/conf.d/00-betaguard.ini', $phpMajorMinor),
        'litespeed' => sprintf('/usr/local/lsws/lsphp%d%d/etc/php/%s/litespeed/php.ini', PHP_MAJOR_VERSION, PHP_MINOR_VERSION, $phpMajorMinor),
        default     => sprintf('/etc/php/%s/cli/conf.d/00-betaguard.ini', $phpMajorMinor),
    };

$recommendedSoFull = rtrim($extDir !== '' ? $extDir : '/usr/lib/php', '/\\') . DIRECTORY_SEPARATOR . $expectedBinary;

$glibcVersion = 'uygulanamaz (Windows)';
if (!$isWindows) {
    $glibcVersion = 'okunamadı (kabuk komutu kapalı veya getconf yok)';
    if (function_exists('shell_exec')) {
        $out = @shell_exec('getconf GNU_LIBC_VERSION 2>/dev/null');
        if (is_string($out) && trim($out) !== '') {
            $glibcVersion = trim($out);
        } else {
            $lddOut = @shell_exec('ldd --version 2>/dev/null');
            if (is_string($lddOut) && trim($lddOut) !== '') {
                $lines = explode("\n", trim($lddOut));
                $glibcVersion = trim($lines[0]);
            }
        }
    }
}

$blockedDebuggers = [];
foreach (['xdebug', 'vld', 'uopz', 'runkit7', 'zend_debug'] as $dbgExt) {
    if (extension_loaded($dbgExt)) {
        $blockedDebuggers[] = $dbgExt;
    }
}
if (PHP_SAPI === 'phpdbg') {
    $blockedDebuggers[] = 'phpdbg SAPI';
}

$licenseInfo = null;
$loaderVersion = null;
if ($bgLoaded) {
    if (function_exists('betaguard_loader_version')) {
        $loaderVersion = betaguard_loader_version();
    }
    if (function_exists('betaguard_license_info')) {
        $licenseInfo = betaguard_license_info();
    }
}

$checks = [
    ['PHP Sürümü', PHP_VERSION . ' (ID: ' . PHP_VERSION_ID . ')', PHP_VERSION_ID >= 80100 ? 'UYUMLU' : 'DESTEKLENMİYOR'],
    ['SAPI', PHP_SAPI, in_array(PHP_SAPI, ['fpm-fcgi', 'litespeed', 'cli', 'apache2handler', 'cgi-fcgi'], true) ? 'UYUMLU' : 'BİLGİ'],
    ['Thread Safety', $isZts ? 'TS (Thread-Safe)' : 'NTS (Non-Thread-Safe)', 'BİLGİ'],
    ['Mimari / İşletim Sistemi', $arch . ' / ' . PHP_OS_FAMILY, 'BİLGİ'],
    ['glibc Sürümü', $glibcVersion, 'BİLGİ'],
    ['extension_dir', $extDir !== '' ? $extDir : '(tanımsız)', 'BİLGİ'],
    ['Yüklü php.ini', $loadedIni, 'BİLGİ'],
    ['Ek .ini Dosyaları', $scannedIni, 'BİLGİ'],
    ['Zend OPcache', $opcacheLoaded ? 'Etkin' : 'Devre Dışı', 'BİLGİ'],
    ['Çakışan Debugger/Eklenti', empty($blockedDebuggers) ? 'Yok (temiz)' : implode(', ', $blockedDebuggers), empty($blockedDebuggers) ? 'TEMİZ' : 'ENGEL'],
    ['BetaGuard Loader', $bgLoaded ? ('YÜKLÜ (' . ($loaderVersion ?? '?') . ')') : 'YÜKLÜ DEĞİL', $bgLoaded ? 'HAZIR' : 'EKSİK'],
];

$iniSnippet = sprintf(
    "zend_extension=%s\nbetaguard.enable=1\nbetaguard.license_path=/var/www/proje/betaguard.lic\nbetaguard.block_debuggers=1\nbetaguard.strict_preload=0",
    $isWindows ? ('"' . $recommendedSoFull . '"') : $recommendedSoFull
);

$sapiNotes = [];
if (PHP_SAPI === 'fpm-fcgi') {
    $sapiNotes[] = 'PHP-FPM havuzlarında clear_env=yes varsayılan olduğundan BETAGUARD_LICENSE yerine betaguard.license_path kullanın.';
    $sapiNotes[] = 'Değişiklik sonrası: systemctl restart php' . $phpMajorMinor . '-fpm';
} elseif (PHP_SAPI === 'litespeed') {
    $sapiNotes[] = 'LiteSpeed / OpenLiteSpeed Detached Mode aktifse php.ini sonrası işçileri yenileyin: touch /usr/local/lsws/admin/tmp/.lsphp_restart.txt veya pkill lsphp';
    $sapiNotes[] = 'CloudLinux CageFS / LVE (liblve.so) uyumu için betaguard.strict_preload=0 değerini koruyun.';
}
if (PHP_VERSION_ID >= 80500) {
    $sapiNotes[] = 'PHP 8.5+ sürümünde OPcache çekirdeğe gömülüdür; zend_extension=opcache.so satırı eklemeyin. CLI testlerinde -z yerine -d zend_extension=... kullanın.';
} else {
    $sapiNotes[] = 'PHP 8.1–8.4 sürümlerinde 00-betaguard.ini dosyasının opcache.ini dosyasından önce yüklenmesi önerilir.';
}

if ($isCli) {
    echo "====================================================================\n";
    echo " BetaGuard Sunucu Uyumluluk ve Kurulum Tanı Sihirbazı (v1.0.04)\n";
    echo "====================================================================\n";
    foreach ($checks as [$k, $v, $status]) {
        echo sprintf(" %-26s : %-32s [%s]\n", $k, $v, $status);
    }
    echo "\n--- Beklenen Yükleyici İkilisi ---\n";
    echo " Dosya adı          : {$expectedBinary}\n";
    echo " Hedef konum        : {$recommendedSoFull}\n";
    echo " Önerilen INI yolu  : {$recommendedIniPath}\n";
    echo "\n--- Önerilen Yapılandırma ---\n{$iniSnippet}\n";
    if (!empty($sapiNotes)) {
        echo "\n--- SAPI ve Sürüm Notları ---\n";
        foreach ($sapiNotes as $note) {
            echo " * {$note}\n";
        }
    }
    if (is_array($licenseInfo)) {
        echo "\n--- Yüklü Lisans Durumu ---\n";
        echo ' ' . json_encode($licenseInfo, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT) . "\n";
    }
    echo "====================================================================\n";
    exit(0);
}

header('Content-Type: text/html; charset=UTF-8');
?>
<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>BetaGuard Sunucu Tanı Sihirbazı (v1.0.01)</title>
</head>
<body>
    <header>
        <h1>BetaGuard Sunucu Uyumluluk ve Kurulum Tanı Sihirbazı (v1.0.01)</h1>
        <p>PHP <?php echo htmlspecialchars($phpMajorMinor, ENT_QUOTES, 'UTF-8'); ?> · SAPI: <?php echo htmlspecialchars(PHP_SAPI, ENT_QUOTES, 'UTF-8'); ?></p>
    </header>
    <main>
        <section>
            <h2>Sistem ve PHP Durumu</h2>
            <table>
                <thead>
                    <tr>
                        <th>Kontrol</th>
                        <th>Değer</th>
                        <th>Durum</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($checks as [$k, $v, $status]): ?>
                    <tr>
                        <td><?php echo htmlspecialchars($k, ENT_QUOTES, 'UTF-8'); ?></td>
                        <td><?php echo htmlspecialchars($v, ENT_QUOTES, 'UTF-8'); ?></td>
                        <td><strong><?php echo htmlspecialchars($status, ENT_QUOTES, 'UTF-8'); ?></strong></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </section>

        <section>
            <h2>Kurulum Önerisi</h2>
            <p>Beklenen ikili dosya: <code><?php echo htmlspecialchars($expectedBinary, ENT_QUOTES, 'UTF-8'); ?></code></p>
            <p>Hedef uzantı yolu: <code><?php echo htmlspecialchars($recommendedSoFull, ENT_QUOTES, 'UTF-8'); ?></code></p>
            <p>Önerilen INI dosyası: <code><?php echo htmlspecialchars($recommendedIniPath, ENT_QUOTES, 'UTF-8'); ?></code></p>
            <pre><?php echo htmlspecialchars($iniSnippet, ENT_QUOTES, 'UTF-8'); ?></pre>
        </section>

        <section>
            <h2>SAPI ve Sürüm Notları</h2>
            <ul>
                <?php foreach ($sapiNotes as $note): ?>
                <li><?php echo htmlspecialchars($note, ENT_QUOTES, 'UTF-8'); ?></li>
                <?php endforeach; ?>
            </ul>
        </section>

        <?php if (is_array($licenseInfo)): ?>
        <section>
            <h2>Aktif BetaGuard Lisans Bilgisi</h2>
            <pre><?php echo htmlspecialchars((string)json_encode($licenseInfo, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT), ENT_QUOTES, 'UTF-8'); ?></pre>
        </section>
        <?php endif; ?>
    </main>
    <footer>
        <p>Güvenlik Notu: Kurulum tamamlandıktan sonra <code>betaguard-wizard.php</code> dosyasını sunucudan siliniz.</p>
    </footer>
</body>
</html>
