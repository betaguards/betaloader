# BetaGuard PHP Loader

[![Sürüm](https://img.shields.io/github/v/release/betaguards/betaloader?label=S%C3%BCr%C3%BCm&style=flat-square&color=2563eb)](https://github.com/betaguards/betaloader/releases) [![İndirme](https://img.shields.io/github/downloads/betaguards/betaloader/total?label=%C4%B0ndirme&style=flat-square&color=16a34a)](https://github.com/betaguards/betaloader/releases) [![PHP](https://img.shields.io/badge/PHP-8.1--8.6-777bb4?style=flat-square&logo=php&logoColor=white)](https://github.com/betaguards/betaloader/releases) [![Platform](https://img.shields.io/badge/Platform-Linux%20%26%20Windows-0ea5e9?style=flat-square)](https://github.com/betaguards/betaloader/releases) [![Yıldız](https://img.shields.io/github/stars/betaguards/betaloader?label=Y%C4%B1ld%C4%B1z&style=flat-square&color=f59e0b)](https://github.com/betaguards/betaloader/stargazers) [![Lisans: MIT](https://img.shields.io/badge/Lisans-MIT-yellow.svg?style=flat-square)](./LICENSE)

[![Sürüm](https://img.shields.io/github/v/release/betaguards/betaloader?label=S%C3%BCr%C3%BCm&style=flat-square&color=2563eb)](https://github.com/betaguards/betaloader/releases) [![İndirme](https://img.shields.io/github/downloads/betaguards/betaloader/total?label=%C4%B0ndirme&style=flat-square&color=16a34a)](https://github.com/betaguards/betaloader/releases) [![PHP](https://img.shields.io/badge/PHP-8.1--8.6-777bb4?style=flat-square&logo=php&logoColor=white)](https://github.com/betaguards/betaloader/releases) [![Platform](https://img.shields.io/badge/Platform-Linux%20%26%20Windows-0ea5e9?style=flat-square)](https://github.com/betaguards/betaloader/releases) [![Yıldız](https://img.shields.io/github/stars/betaguards/betaloader?label=Y%C4%B1ld%C4%B1z&style=flat-square&color=f59e0b)](https://github.com/betaguards/betaloader/stargazers) [![Lisans: MIT](https://img.shields.io/badge/Lisans-MIT-yellow.svg?style=flat-square)](./LICENSE)

> **Diller:** [English (README.md)](./README.md) | **Türkçe**

**Doğrudan Release İndirmeleri (GitHub Sayacına İşler):** [Linux Arşivi (`v1.0.02` .tar.gz)](https://github.com/betaguards/betaloader/releases/download/v1.0.02/betaguard-v1.0.02-linux.tar.gz) · [Windows Arşivi (`v1.0.02` .zip)](https://github.com/betaguards/betaloader/releases/download/v1.0.02/betaguard-v1.0.02-windows.zip)

**BetaGuard** ile korunan PHP uygulamalarını sunucuda çalıştırmak için resmi yükleyici ikilileri ve otomatik çoklu panel kurulum betikleri (`v1.0.02`).

- **Desteklenen PHP Sürümleri:** `8.1`, `8.2`, `8.3`, `8.4`, `8.5` (dahili OPcache uyumlu), `8.6`
- **Desteklenen Sunucu SAPI'leri:** `PHP-FPM (fpm-fcgi)`, `LiteSpeed / OpenLiteSpeed LSPHP`, `Apache FastCGI`, `CLI`, `Windows NTS` (ayrıca `8.3 TS`)
- **Son Sürüm:** [`v1.0.02`](https://github.com/betaguards/betaloader/releases/tag/v1.0.02)

> **Uzantı Adı Notu:** `v1.0.02` sürümünde derlenen PHP uzantı adı **`betaguard`** (`betaguard_loader_version()` çıktısı `v1.0.02`) ve Zend uzantı adı **`BetaGuard`** şeklindedir.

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
| `--version <etiket\|latest>` | İndirilecek sürüm etiketi (varsayılan: `v1.0.02`). |
| `--source <releases\|raw>` | GitHub Releases (varsayılan) veya raw dal kaynağını kullanır. |
| `--no-restart` | Kurulum sonrası PHP-FPM / LSPHP / Apache servislerini yeniden yüklemez. |
| `--dry-run` | Hiçbir dosya/servis değiştirmeden yapılacak işlemleri önizler. |
| `--uninstall` | Kurulu `betaguard_lin_*.so` ikililerini ve INI kayıtlarını kaldırır. |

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

> **Mevcut Kısıtlar:** `v1.0.02` sürümünde Linux `ARM64 (aarch64)` ve Linux `ZTS (Thread-Safe)` ikilileri henüz yer almamaktadır.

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
| `betaguard.license_path` | `""` | `.lic` lisans dosyasının tam yolu (`clear_env=yes` olan PHP-FPM/LSPHP için önerilir). |
| `betaguard.block_debuggers` | `1` | Debugger ve inceleme eklentilerini (`xdebug`, `vld`, `uopz`, `runkit7`, `phpdbg`) engeller. |
| `betaguard.strict_preload` | `0` | Sıkı `LD_PRELOAD` kontrolü (CloudLinux CageFS / LVE uyumu için `0` önerilir). |

---

## Doğrulama ve Tanı

Kurulum sonrası doğrulama komutları:

```bash
php -m | grep -i betaguard
php -r "var_dump(extension_loaded('betaguard'), betaguard_loader_version());"
php betaguard-wizard.php
```

Beklenen sürüm çıktısı: `v1.0.02`.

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
- **İndirme / Checksum sorunları:** [Releases](https://github.com/betaguards/betaloader/releases/tag/v1.0.02) sayfasından `betaguard-v1.0.02-linux.tar.gz` veya `betaguard-v1.0.02-windows.zip` arşivini indirip `--local-dir` / `-LocalDir` ile kurun.

---

## Depo İçeriği

- `linux/` — Hazır Linux `x86_64` PHP loader ikilileri (`.so`) ve `.sha256` dosyaları
- `win/` — Hazır Windows `x64` PHP loader ikilileri (`.dll`) ve `.sha256` dosyaları
- `install.sh` — Çoklu panel Linux otomatik kurulum / kaldırma betiği
- `install.ps1` — Windows PowerShell otomatik kurulum / kaldırma betiği
- `betaguard-wizard.php` — Sunucu uyumluluk ve tanı sihirbazı
- `SHA256SUMS.txt` — Ana SHA-256 doğrulama listesi
- `LICENSE` — İkili yeniden dağıtım lisansı

---

## BetaGuard Encoder ve Lisanslama

PHP projelerinizi şifrelemek ve korumak için **BetaGuard Encoder** uygulamasını kullanabilirsiniz (test için 7 günlük ücretsiz deneme içerir). Tam lisans satın almak için: **[https://betasoft.com.tr](https://betasoft.com.tr)**

## Lisans

MIT Lisansı — ayrıntılar için [LICENSE](./LICENSE) dosyasına bakın.

