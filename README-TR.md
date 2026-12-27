# BetaGuard PHP Loader

[![Sürüm](https://flat.badgen.net/github/release/betaguards/betaloader?label=S%C3%BCr%C3%BCm&color=blue)](https://github.com/betaguards/betaloader/releases) [![İndirme](https://flat.badgen.net/github/assets-dl/betaguards/betaloader?label=%C4%B0ndirme&color=green)](https://github.com/betaguards/betaloader/releases) [![PHP](https://flat.badgen.net/badge/PHP/8.1-8.6/purple)](https://github.com/betaguards/betaloader/releases) [![Platform](https://flat.badgen.net/badge/Platform/Linux%20%26%20Windows/cyan)](https://github.com/betaguards/betaloader/releases) [![Yıldız](https://flat.badgen.net/github/stars/betaguards/betaloader?label=Y%C4%B1ld%C4%B1z&color=orange)](https://github.com/betaguards/betaloader/stargazers) [![Lisans: MIT](https://flat.badgen.net/badge/Lisans/MIT/yellow)](./LICENSE)

> **Diller:** [English (README.md)](./README.md) | **Türkçe**

**Doğrudan Release İndirmeleri (GitHub Sayacına İşler):** [Linux x86_64 (`v1.0.05` .tar.gz)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-v1.0.05-linux.tar.gz) · [Linux ARM64 (`v1.0.05` .tar.gz)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-v1.0.05-linux-arm64.tar.gz) · [Windows (`v1.0.05` .zip)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-v1.0.05-windows.zip) · [Node.js 16–26+ (`v1.0.05` .tar.gz)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-v1.0.05-node.tar.gz) · [Plesk Eklentisi (`v1.0.05` .zip)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-plesk-extension-v1.0.05.zip) · [BetaGuard Encoder (Windows ZIP)](https://github.com/betaguards/betaencoder/releases/download/v1.0.05/betaguard-encoder-v1.0.05-windows.zip) · [Değişiklik Günlüğü](./CHANGELOG.md)

**BetaGuard** ile korunan PHP uygulamalarını sunucuda çalıştırmak için resmi yükleyici ikilileri ve otomatik çoklu panel kurulum betikleri (`v1.0.05`).

- **Desteklenen PHP Sürümleri:** `8.1`, `8.2`, `8.3`, `8.4`, `8.5` (dahili OPcache uyumlu), `8.6`
- **Desteklenen Node.js Sürümleri:** `16`, `18`, `20`, `22`, `24`, `26+` (`node/` altında platform/mimari başına tek ABI-stable N-API v8 `.node` ikilisi — `root` gerekmez)
- **Plesk Eklentisi (`BetaLoader`) Otomatik Güncelleme:** Özel Plesk Obsidian eklenti deposu: **[`betaguards/betaloaderplesk`](https://github.com/betaguards/betaloaderplesk)** — sunucudaki tüm kayıtlı PHP-FPM ve LiteSpeed `lsphp` işleyicilerini listeler, atomik `.so` değiştirme ile tek tıkla kurar/kaldırır, çift yüklemeyi (`php.d/99-betaguard.ini`) engeller ve GitHub Releases üzerinden güncellemeleri denetler.
- **Desteklenen Sunucu SAPI'leri:** `PHP-FPM (fpm-fcgi)`, `LiteSpeed / OpenLiteSpeed LSPHP`, `Apache FastCGI`, `CLI`, `Windows NTS` (ayrıca `8.3 TS`)
- **Son Sürüm:** [`v1.0.05`](https://github.com/betaguards/betaloader/releases/tag/v1.0.05)

> **Uzantı Adı Notu:** `v1.0.05` sürümünde derlenen PHP uzantı adı **`betaguard`** (`betaguard_loader_version()` çıktısı `v1.0.05`) ve Zend uzantı adı **`BetaGuard`** şeklindedir.

---

## Hızlı Kurulum

### Linux (Tek Satır Kurulum)

Sunucuda kurulu PHP sürümlerini otomatik tespit eder, panelinize uygun `.ini` dosyalarını yazar, SHA-256 doğrulaması yapar ve PHP-FPM / LSPHP / Apache servislerini kesintisiz (graceful) yeniden yükler:

```bash
curl -fsSL https://raw.githubusercontent.com/betaguards/betaloader/main/install.sh | sudo bash
```

Yalnız belirli bir PHP sürümü için kurmak isterseniz (ör. Plesk `lsphp 8.4`):

```bash
curl -fsSL https://raw.githubusercontent.com/betaguards/betaloader/main/install.sh | sudo bash -s -- --php 8.4
```

Yaygın seçenekler:

| Seçenek | Açıklama |
| :--- | :--- |
| `--php <8.1..8.6\|all>` | Yalnız belirtilen PHP sürümüne kurar (varsayılan: `all`). |
| `--license-path <yol>` | Oluşturulan INI dosyalarına `betaguard.license_path="<yol>"` yazar. |
| `--local-dir <dizin>` | İndirme yapmadan yerel dizindeki `.so` dosyalarıyla çevrimdışı kurar. |
| `--version <etiket\|latest>` | İndirilecek sürüm etiketi (varsayılan: `v1.0.05`). |
| `--source <releases\|raw>` | GitHub Releases (varsayılan) veya raw dal kaynağını kullanır. |
| `--no-restart` | Kurulum sonrası PHP-FPM / LSPHP / Apache servislerini yeniden yüklemez. |
| `--dry-run` | Hiçbir dosya/servis değiştirmeden yapılacak işlemleri önizler. |
| `--uninstall` | Kurulu `betaguard_lin_*.so` ikililerini ve INI kayıtlarını kaldırır. |

### Plesk Obsidian (Tek Satır Eklenti Kurulumu)

PHP-FPM ve LiteSpeed `lsphp` yükleyicilerini doğrudan Plesk panel arayüzünden yönetmek için resmi **[BetaLoader Plesk Eklentisi (`betaguards/betaloaderplesk`)](https://github.com/betaguards/betaloaderplesk)** paketini kurabilirsiniz:

```bash
curl -fsSL https://raw.githubusercontent.com/betaguards/betaloaderplesk/main/install.sh | sudo bash
```

Alternatif olarak doğrudan ZIP dosyasından kurulum:

```bash
curl -fsSL -o /tmp/betaloader-plesk.zip https://github.com/betaguards/betaloaderplesk/releases/latest/download/betaguard-plesk-extension-v1.0.05.zip
sudo plesk bin extension --install /tmp/betaloader-plesk.zip
rm -f /tmp/betaloader-plesk.zip
```

### Windows (PowerShell Kurulumu)

PowerShell (5.1+ veya 7+) içinde çalıştırın:

```powershell
irm https://raw.githubusercontent.com/betaguards/betaloader/main/install.ps1 | iex
```

Parametreli kullanım (doğrudan veya çevrimdışı):

```powershell
# Belirli PHP ikilisiyle yerel DLL kullanarak önizleme
.\install.ps1 -PhpBin "C:\php\php.exe" -LocalDir ".\win" -DryRun

# Lisans yolu belirterek kurulum
.\install.ps1 -PhpBin "C:\php\php.exe" -LicensePath "C:\app\betaguard.lic"

# Kaldırma
.\install.ps1 -Uninstall
```

---

## Desteklenen Platformlar ve Loader Matrisi

### Linux (`x86_64`, `glibc >= 2.28`, NTS)

| PHP Sürümü | Dosya | Mimari | Thread Safety |
| :--- | :--- | :--- | :--- |
| PHP 8.1 | `linux/betaguard_lin_8.1.so` | x86_64 | NTS |
| PHP 8.2 | `linux/betaguard_lin_8.2.so` | x86_64 | NTS |
| PHP 8.3 | `linux/betaguard_lin_8.3.so` | x86_64 | NTS |
| PHP 8.4 | `linux/betaguard_lin_8.4.so` | x86_64 | NTS |
| PHP 8.5 | `linux/betaguard_lin_8.5.so` | x86_64 | NTS |
| PHP 8.6 | `linux/betaguard_lin_8.6.so` | x86_64 | NTS |

### Linux (`ARM64 / aarch64`, `glibc >= 2.28`, NTS)

| PHP Sürümü | Dosya | Mimari | Thread Safety |
| :--- | :--- | :--- | :--- |
| PHP 8.1 | `linux-arm64/betaguard_lin_arm64_8.1.so` | aarch64 | NTS |
| PHP 8.2 | `linux-arm64/betaguard_lin_arm64_8.2.so` | aarch64 | NTS |
| PHP 8.3 | `linux-arm64/betaguard_lin_arm64_8.3.so` | aarch64 | NTS |
| PHP 8.4 | `linux-arm64/betaguard_lin_arm64_8.4.so` | aarch64 | NTS |
| PHP 8.5 | `linux-arm64/betaguard_lin_arm64_8.5.so` | aarch64 | NTS |
| PHP 8.6 | `linux-arm64/betaguard_lin_arm64_8.6.so` | aarch64 | NTS |

> **Mevcut Kısıtlar:** Linux `ARM64 (aarch64)` ikilileri ELF64/aarch64 çapraz derleme çıktısıdır (fiziksel ARM64 donanımında çalışma zamanı testi yapılmamıştır). `v1.0.05` sürümünde Linux `ZTS (Thread-Safe)` ikilileri yer almamaktadır.

### Node.js (`16–26+`, ABI-Stable N-API v8)

| Platform / Mimari | Dosya | Giriş |
| :--- | :--- | :--- |
| Windows `x64` | `node/bin/betaguard_node_win_x64.node` | `node/index.js` (`@betaguard/loader`) |
| Linux `x86_64` | `node/bin/betaguard_node_lin_x64.node` | `node/index.js` (`@betaguard/loader`) |
| Linux `ARM64` | `node/bin/betaguard_node_lin_arm64.node` | `node/index.js` (`@betaguard/loader`) |

Korunan Node.js / Express / NestJS / Nuxt sunucu kodlarını `root` gerektirmeden çalıştırın:

```bash
node -r @betaguard/loader server.js
```

Alternatif olarak şifresiz bir başlangıç `entry.js` dosyasında şifreli modüllerden önce `require('@betaguard/loader')` çağırabilirsiniz.

### Windows (`x64`)

| PHP Sürümü | Dosya | Mimari | Thread Safety |
| :--- | :--- | :--- | :--- |
| PHP 8.1 | `win/php_betaguard_win_8.1.dll` | x64 | NTS |
| PHP 8.2 | `win/php_betaguard_win_8.2.dll` | x64 | NTS |
| PHP 8.3 | `win/php_betaguard_win_8.3.dll` | x64 | NTS |
| PHP 8.3 | `win/php_betaguard_win_8.3_ts.dll` | x64 | TS |
| PHP 8.4 | `win/php_betaguard_win_8.4.dll` | x64 | NTS |
| PHP 8.5 | `win/php_betaguard_win_8.5.dll` | x64 | NTS |
| PHP 8.6 | `win/php_betaguard_win_8.6.dll` | x64 | NTS |

> **MSVC Çalışma Zamanı Notu:** Windows DLL dosyaları Visual Studio 2022 (`v143` / `vcruntime140`) ile derlenmiştir. Windows sunucularda Microsoft Visual C++ 2015–2022 Redistributable (x64) kurulu olmalıdır.

---

## Desteklenen Kontrol Panelleri ve Web Sunucuları

`install.sh` şu ortamları otomatik algılar ve yapılandırır:

- **zPanel** ([zepanel.com](https://zepanel.com)) — `zPanel v2` (PHP-FPM / OpenLiteSpeed LSPHP / Apache)
- **Plesk** (PHP-FPM `/opt/plesk/php/<sürüm>/etc/php.d/` ve `lsphp8X`)
- **cPanel / EasyApache 4** (`/opt/cpanel/ea-phpXX/`)
- **CloudLinux** (`alt-php` `/opt/alt/phpXX/etc/php.d.all/`)
- **LiteSpeed / OpenLiteSpeed / CyberPanel** (`/usr/local/lsws/lsphpXX/`)
- **DirectAdmin** (`/usr/local/phpXX/lib/php.conf.d/`)
- **aaPanel / BT Panel** (`/www/server/php/XX/`)
- **FastPanel / CWP / HestiaCP / ISPConfig** (sistem/özel PHP tarama yollarıyla)
- **Saf Nginx + PHP-FPM ve Apache** (`/etc/php/<sürüm>/{fpm,apache2,litespeed}/conf.d/`)
- **Boş `scan_dir` yedeği:** Yüklü `php.ini` içine `; BEGIN BetaGuard Loader` ... `; END BetaGuard Loader` bloğunu idempotent olarak ekler.
- **Windows:** IIS (FastCGI), ProLocal, XAMPP, Laragon, WAMP64 ve bağımsız PHP kurulumları.

---

## Manuel Kurulum

### Linux

1. PHP `extension_dir` ve ek `.ini` dizinini öğrenin:
   ```bash
   php -i | grep -E "extension_dir|Scan this dir"
   ```
2. PHP sürümünüze uygun `.so` dosyasını `extension_dir` içine kopyalayın (`0755`):
   ```bash
   sudo cp linux/betaguard_lin_8.4.so /yol/extension_dir/
   sudo chmod 0755 /yol/extension_dir/betaguard_lin_8.4.so
   ```
3. `conf.d` / `php.d` içinde `99-betaguard.ini` oluşturun (veya `php.ini` dosyasına ekleyin):
   ```ini
   extension=betaguard_lin_8.4.so
   betaguard.enable=1
   ; İsteğe bağlı lisans dosyası yolu:
   ; betaguard.license_path="/yol/betaguard.lic"
   ```
   *(Hibrit `zend_extension=betaguard_lin_8.4.so` yüklemesi de desteklenir; bu şekilde yüklendiğinde `php -m` altında hem `[Zend Modules]` hem `[PHP Modules]` bölümünde ve `php -v` çıktısında görünür.)*
4. PHP servisini yeniden yükleyin:
   ```bash
   sudo systemctl reload php8.4-fpm         # Standart Debian/Ubuntu PHP-FPM
   sudo systemctl reload plesk-php84-fpm    # Plesk PHP-FPM
   sudo /usr/local/lsws/bin/lswsctrl reload # LiteSpeed / OpenLiteSpeed
   sudo systemctl reload apache2            # Apache FastCGI (graceful)
   ```

### Windows

1. `win\` klasöründen uygun DLL dosyasını PHP `ext\` dizinine kopyalayın.
2. `php.ini` dosyasına ekleyin:
   ```ini
   extension=php_betaguard_win_8.4.dll
   betaguard.enable=1
   ; İsteğe bağlı lisans dosyası yolu:
   ; betaguard.license_path="C:\yol\betaguard.lic"
   ```
3. Apache, IIS, Nginx PHP-CGI işçilerini veya yerel yığınızı yeniden başlatın.

### INI Direktifleri

| Direktif | Varsayılan | Açıklama |
| :--- | :--- | :--- |
| `betaguard.enable` | `1` | BetaGuard yükleyicisini etkinleştirir (`1`) veya kapatır (`0`). |
| `betaguard.license_path` | `""` | **İsteğe bağlı (zorunlu değildir).** Lisans dosyasını web kökü dışına koymak veya tek bir özel yol belirtmek için kullanılır (`PHP_INI_SYSTEM`: çalışma anında `ini_set`, `.user.ini` veya `.htaccess` ile değiştirilemez). |
| `betaguard.block_debuggers` | `1` | Debugger ve inceleme eklentilerini (`xdebug`, `vld`, `uopz`, `runkit7`, `phpdbg`) engeller. |
| `betaguard.strict_preload` | `0` | Sıkı `LD_PRELOAD` kontrolü (CloudLinux CageFS / LVE uyumu için `0` önerilir). |

### Lisans Dosyası Konumu (`betaguard.lic`)

- **Lisanssız şifrelemede gerekmez:** Şifreleme sırasında lisans zorunluluğu açılmadıysa `betaguard.lic` dosyası aranmaz.
- **`httpdocs/` ve `public_html/` içinde doğrudan çalışır:** Lisanslı projelerde `php.ini` ayarı **zorunlu değildir**. `betaguard.lic` dosyasını proje köküne (`httpdocs/` veya `public_html/`) koymanız yeterlidir; loader çalışan PHP dosyasından yukarı doğru **en fazla 4 üst klasörde** `betaguard.lic` dosyasını otomatik bulur.
- **Laravel / Symfony / `public/` yapılarında avantajlıdır:** `httpdocs/betaguard.lic` konumu hem `httpdocs/public/index.php` tarafından otomatik bulunur hem de web kökü dışında kalır.
- **Arama sırası:** (1) `php.ini` içindeki `betaguard.license_path` (`PHP_INI_SYSTEM`), (2) `BETAGUARD_LICENSE` ortam değişkeni, (3) çalışan PHP dosyasından yukarı en fazla 4 üst klasörde otomatik `betaguard.lic` araması.
- **İsteğe bağlı ek güvenlik:** Daha yüksek yalıtım isteyen sunucu yöneticileri `betaguard.lic` dosyasını web kökü dışına (ör. `/etc/betaguard/betaguard.lic`) taşıyıp `betaguard.license_path` ile tanımlayabilir. Klasik `public_html/` kökünde tutuyorsanız `.htaccess` veya Nginx kuralıyla tarayıcıdan indirilmesini kapatabilirsiniz (`betaguard.lic` zaten Ed25519 imzalıdır ve domain, IP, MAC, süre ile isteğe bağlı `key_share` kilidi taşır).

> **Adım Adım Tam Rehber:** [DOMAIN-LICENSING-TR.md](./DOMAIN-LICENSING-TR.md) (Türkçe) veya [DOMAIN-LICENSING.md](./DOMAIN-LICENSING.md) (English).

---

## Doğrulama ve Tanı

Kurulum sonrası doğrulama komutları:

```bash
php -m | grep -i betaguard
php -r "var_dump(extension_loaded('betaguard'), betaguard_loader_version());"
php betaguard-wizard.php
```

Beklenen sürüm çıktısı: `v1.0.05`.

> Tanı işlemi bittikten sonra güvenlik için `betaguard-wizard.php` dosyasını web kök dizininden silin.

### SHA-256 Doğrulaması

Linux:
```bash
sha256sum -c SHA256SUMS.txt
```

Windows (PowerShell):
```powershell
Get-FileHash .\win\php_betaguard_win_8.4.dll -Algorithm SHA256
```

---

## Sorun Giderme

- **PHP 8.5+ dahili OPcache:** PHP 8.5'ten itibaren OPcache çekirdeğe gömülüdür; `zend_extension=opcache.so` satırı eklemeyin. Yükleyici dahili OPcache ile otomatik uyumlu çalışır.
- **LiteSpeed / LSPHP Detached Mode:** `php.ini` değişikliğinden sonra işçileri `/usr/local/lsws/bin/lswsctrl reload`, `touch /usr/local/lsws/admin/tmp/.lsphp_restart.txt` veya `pkill -USR2 -f lsphp` ile yenileyin.
- **Plesk `lsphp 8.4`:** İlgili PHP ikilisini (ör. `/opt/plesk/php/8.4/bin/php` veya `/usr/local/lsws/lsphp84/bin/php`) kullanarak `php -m` çıktısını kontrol edin.
- **Plesk Eklentisi:** **[https://github.com/betaguards/betaloaderplesk](https://github.com/betaguards/betaloaderplesk)**
- **Masaüstü / CLI Şifreleyici:** **[https://github.com/betaguards/betaencoder](https://github.com/betaguards/betaencoder)**
- **İndirme / Checksum sorunları:** [Releases](https://github.com/betaguards/betaloader/releases/tag/v1.0.05) sayfasından `betaguard-v1.0.05-linux.tar.gz` veya `betaguard-v1.0.05-windows.zip` arşivini indirip `--local-dir` / `-LocalDir` ile kurun.

---

## Depo İçeriği

- `linux/` — Hazır Linux `x86_64` PHP loader ikilileri (`.so`) ve `.sha256` dosyaları
- `linux-arm64/` — Çapraz derlenmiş Linux `ARM64 (aarch64)` PHP loader ikilileri (`.so`) ve `.sha256` dosyaları
- `win/` — Hazır Windows `x64` PHP loader ikilileri (`.dll`) ve `.sha256` dosyaları
- `node/` — Evrensel N-API v8 Node.js 16–26+ yükleyici paketi (`index.js`, `package.json`, `bin/*.node`)
- `install.sh` — Çoklu panel Linux otomatik kurulum / kaldırma betiği
- `install.ps1` — Windows PowerShell otomatik kurulum / kaldırma betiği
- `betaguard-wizard.php` — Sunucu uyumluluk ve tanı sihirbazı
- `DOMAIN-LICENSING.md` / `DOMAIN-LICENSING-TR.md` — Adım adım domain lisanslama rehberleri
- `CHANGELOG.md` — Sürüm notları ve değişiklik geçmişi
- `SHA256SUMS.txt` — Ana SHA-256 doğrulama listesi
- `LICENSE` — İkili yeniden dağıtım lisansı

---

## BetaGuard Encoder ve Lisanslama

PHP projelerinizi şifrelemek ve korumak için **BetaGuard Encoder** uygulamasını indirebilirsiniz (test için 7 günlük ücretsiz deneme içerir):

- **Encoder Deposu:** **[https://github.com/betaguards/betaencoder](https://github.com/betaguards/betaencoder)**
- **Doğrudan İndir (`v1.0.05` Windows ZIP):** **[BetaGuard Encoder v1.0.05 İndir](https://github.com/betaguards/betaencoder/releases/download/v1.0.05/betaguard-encoder-v1.0.05-windows.zip)**
- **Tüm Encoder Sürümleri:** **[https://github.com/betaguards/betaencoder/releases](https://github.com/betaguards/betaencoder/releases)**
- **Ticari Lisans Satın Al:** **[https://betasoft.com.tr](https://betasoft.com.tr)**

## Lisans

MIT Lisansı — ayrıntılar için [LICENSE](./LICENSE) dosyasına bakın.

