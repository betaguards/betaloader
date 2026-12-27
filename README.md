# BetaGuard PHP Loader

[![Release](https://flat.badgen.net/github/release/betaguards/betaloader?color=blue)](https://github.com/betaguards/betaloader/releases) [![Downloads](https://flat.badgen.net/github/assets-dl/betaguards/betaloader?color=green)](https://github.com/betaguards/betaloader/releases) [![PHP](https://flat.badgen.net/badge/PHP/8.1-8.6/purple)](https://github.com/betaguards/betaloader/releases) [![Platform](https://flat.badgen.net/badge/Platform/Linux%20%26%20Windows/cyan)](https://github.com/betaguards/betaloader/releases) [![Stars](https://flat.badgen.net/github/stars/betaguards/betaloader?color=orange)](https://github.com/betaguards/betaloader/stargazers) [![License: MIT](https://flat.badgen.net/badge/License/MIT/yellow)](./LICENSE)

> **Languages:** **English** | [Türkçe (README-TR.md)](./README-TR.md)

**Direct Release Downloads (counted by GitHub):** [Linux x86_64 (`v1.0.05` .tar.gz)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-v1.0.05-linux.tar.gz) · [Linux ARM64 (`v1.0.05` .tar.gz)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-v1.0.05-linux-arm64.tar.gz) · [Windows (`v1.0.05` .zip)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-v1.0.05-windows.zip) · [Node.js 16–26+ (`v1.0.05` .tar.gz)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-v1.0.05-node.tar.gz) · [Plesk Extension (`v1.0.05` .zip)](https://github.com/betaguards/betaloader/releases/download/v1.0.05/betaguard-plesk-extension-v1.0.05.zip) · [BetaGuard Encoder (Windows ZIP)](https://github.com/betaguards/betaencoder/releases/download/v1.0.05/betaguard-encoder-v1.0.05-windows.zip) · [Changelog](./CHANGELOG.md)

Official runtime loader binaries and automated multi-panel installers for **BetaGuard** protected PHP applications (`v1.0.05`).

- **Supported PHP Versions:** `8.1`, `8.2`, `8.3`, `8.4`, `8.5` (built-in OPcache compatible), `8.6`
- **Supported Node.js Versions:** `16`, `18`, `20`, `22`, `24`, `26+` (single ABI-stable N-API v8 `.node` binary per OS/arch under `node/` — no root required)
- **Plesk Extension (`BetaLoader`) Auto-Update:** Dedicated Plesk Obsidian extension repository: **[`betaguards/betaloaderplesk`](https://github.com/betaguards/betaloaderplesk)** — lists all registered PHP-FPM & LiteSpeed `lsphp` handlers, installs/removes per handler with atomic `.so` replacement, prevents double-loading (`php.d/99-betaguard.ini`), and checks GitHub Releases for updates in one click.
- **Supported Server SAPIs:** `PHP-FPM (fpm-fcgi)`, `LiteSpeed / OpenLiteSpeed LSPHP`, `Apache FastCGI`, `CLI`, `Windows NTS` (plus `8.3 TS`)
- **Latest Release:** [`v1.0.05`](https://github.com/betaguards/betaloader/releases/tag/v1.0.05)

> **Important Note on Extension Name:** In `v1.0.05`, the compiled PHP extension name is **`betaguard`** (`betaguard_loader_version()` returns `v1.0.05`) and the Zend extension name is **`BetaGuard`**.

---

## Quick Install

### Linux (One-Line Installer)

Automatically detects installed PHP versions, writes panel-specific `.ini` files, verifies SHA-256 checksums, and gracefully reloads PHP-FPM / LSPHP / Apache:

```bash
curl -fsSL https://raw.githubusercontent.com/betaguards/betaloader/main/install.sh | sudo bash
```

Install for a specific PHP version (for example, Plesk `lsphp 8.4`):

```bash
curl -fsSL https://raw.githubusercontent.com/betaguards/betaloader/main/install.sh | sudo bash -s -- --php 8.4
```

Common options:

| Option | Description |
| :--- | :--- |
| `--php <8.1..8.6\|all>` | Target a single PHP version (default: `all`). |
| `--license-path <path>` | Write `betaguard.license_path="<path>"` into generated INI files. |
| `--local-dir <dir>` | Install offline from a local directory containing `.so` files. |
| `--version <tag\|latest>` | Release tag to download (default: `v1.0.05`). |
| `--source <releases\|raw>` | Download from GitHub Releases (default) or raw repository branch. |
| `--no-restart` | Skip reloading PHP-FPM / LSPHP / Apache services. |
| `--dry-run` | Preview every action without modifying files or services. |
| `--uninstall` | Remove installed `betaguard_lin_*.so` binaries and INI entries. |

### Plesk Obsidian (One-Line Extension Install)

Install the official **[BetaLoader Plesk Extension (`betaguards/betaloaderplesk`)](https://github.com/betaguards/betaloaderplesk)** to manage PHP-FPM & LiteSpeed `lsphp` loaders directly from the Plesk panel UI (zero manual `php.ini` editing):

```bash
curl -fsSL https://raw.githubusercontent.com/betaguards/betaloaderplesk/main/install.sh | sudo bash
```

Or install from the release ZIP:

```bash
curl -fsSL -o /tmp/betaloader-plesk.zip https://github.com/betaguards/betaloaderplesk/releases/latest/download/betaguard-plesk-extension-v1.0.05.zip
sudo plesk bin extension --install /tmp/betaloader-plesk.zip
rm -f /tmp/betaloader-plesk.zip
```

### Windows (PowerShell Installer)

Run in PowerShell (5.1+ or 7+):

```powershell
irm https://raw.githubusercontent.com/betaguards/betaloader/main/install.ps1 | iex
```

With explicit parameters (download or offline):

```powershell
# Preview against a specific PHP binary using local DLLs
.\install.ps1 -PhpBin "C:\php\php.exe" -LocalDir ".\win" -DryRun

# Install with a license path
.\install.ps1 -PhpBin "C:\php\php.exe" -LicensePath "C:\app\betaguard.lic"

# Uninstall
.\install.ps1 -Uninstall
```

---

## Supported Platforms & Loader Matrix

### Linux (`x86_64`, `glibc >= 2.28`, NTS)

| PHP Version | Binary | Architecture | Thread Safety |
| :--- | :--- | :--- | :--- |
| PHP 8.1 | `linux/betaguard_lin_8.1.so` | x86_64 | NTS |
| PHP 8.2 | `linux/betaguard_lin_8.2.so` | x86_64 | NTS |
| PHP 8.3 | `linux/betaguard_lin_8.3.so` | x86_64 | NTS |
| PHP 8.4 | `linux/betaguard_lin_8.4.so` | x86_64 | NTS |
| PHP 8.5 | `linux/betaguard_lin_8.5.so` | x86_64 | NTS |
| PHP 8.6 | `linux/betaguard_lin_8.6.so` | x86_64 | NTS |

### Linux (`ARM64 / aarch64`, `glibc >= 2.28`, NTS)

| PHP Version | Binary | Architecture | Thread Safety |
| :--- | :--- | :--- | :--- |
| PHP 8.1 | `linux-arm64/betaguard_lin_arm64_8.1.so` | aarch64 | NTS |
| PHP 8.2 | `linux-arm64/betaguard_lin_arm64_8.2.so` | aarch64 | NTS |
| PHP 8.3 | `linux-arm64/betaguard_lin_arm64_8.3.so` | aarch64 | NTS |
| PHP 8.4 | `linux-arm64/betaguard_lin_arm64_8.4.so` | aarch64 | NTS |
| PHP 8.5 | `linux-arm64/betaguard_lin_arm64_8.5.so` | aarch64 | NTS |
| PHP 8.6 | `linux-arm64/betaguard_lin_arm64_8.6.so` | aarch64 | NTS |

> **Current Limitations:** Linux `ARM64 (aarch64)` binaries are cross-compiled ELF64/aarch64 outputs (not runtime-tested on physical ARM64 hardware). Linux `ZTS (Thread-Safe)` binaries are not included in `v1.0.05`.

### Node.js (`16–26+`, ABI-Stable N-API v8)

| Platform / Arch | Binary | Entry |
| :--- | :--- | :--- |
| Windows `x64` | `node/bin/betaguard_node_win_x64.node` | `node/index.js` (`@betaguard/loader`) |
| Linux `x86_64` | `node/bin/betaguard_node_lin_x64.node` | `node/index.js` (`@betaguard/loader`) |
| Linux `ARM64` | `node/bin/betaguard_node_lin_arm64.node` | `node/index.js` (`@betaguard/loader`) |

Run protected Node.js / Express / NestJS / Nuxt server code without root access:

```bash
node -r @betaguard/loader server.js
```

Or require `@betaguard/loader` at the top of an unencrypted bootstrap `entry.js` before importing encrypted modules.

### Windows (`x64`)

| PHP Version | Binary | Architecture | Thread Safety |
| :--- | :--- | :--- | :--- |
| PHP 8.1 | `win/php_betaguard_win_8.1.dll` | x64 | NTS |
| PHP 8.2 | `win/php_betaguard_win_8.2.dll` | x64 | NTS |
| PHP 8.3 | `win/php_betaguard_win_8.3.dll` | x64 | NTS |
| PHP 8.3 | `win/php_betaguard_win_8.3_ts.dll` | x64 | TS |
| PHP 8.4 | `win/php_betaguard_win_8.4.dll` | x64 | NTS |
| PHP 8.5 | `win/php_betaguard_win_8.5.dll` | x64 | NTS |
| PHP 8.6 | `win/php_betaguard_win_8.6.dll` | x64 | NTS |

> **MSVC Runtime Note:** Windows DLLs are built with Visual Studio 2022 (`v143` / `vcruntime140`). On Windows hosts, ensure the Microsoft Visual C++ 2015–2022 Redistributable (x64) is installed.

---

## Supported Control Panels & Web Servers

`install.sh` automatically detects and configures:

- **zPanel** ([zepanel.com](https://zepanel.com)) — `zPanel v2` (PHP-FPM / OpenLiteSpeed LSPHP / Apache)
- **Plesk** (PHP-FPM `/opt/plesk/php/<ver>/etc/php.d/` and `lsphp8X`)
- **cPanel / EasyApache 4** (`/opt/cpanel/ea-phpXX/`)
- **CloudLinux** (`alt-php` `/opt/alt/phpXX/etc/php.d.all/`)
- **LiteSpeed / OpenLiteSpeed / CyberPanel** (`/usr/local/lsws/lsphpXX/`)
- **DirectAdmin** (`/usr/local/phpXX/lib/php.conf.d/`)
- **aaPanel / BT Panel** (`/www/server/php/XX/`)
- **FastPanel / CWP / HestiaCP / ISPConfig** (via system/custom PHP scan paths)
- **Standalone Nginx + PHP-FPM & Apache** (`/etc/php/<ver>/{fpm,apache2,litespeed}/conf.d/`)
- **Empty `scan_dir` fallback:** safely writes an idempotent `; BEGIN BetaGuard Loader` ... `; END BetaGuard Loader` block directly into the loaded `php.ini`.
- **Windows:** IIS (FastCGI), ProLocal, XAMPP, Laragon, WAMP64, and standalone PHP installations.

---

## Manual Installation

### Linux

1. Find your PHP extension directory and INI scan directory:
   ```bash
   php -i | grep -E "extension_dir|Scan this dir"
   ```
2. Copy the matching `.so` file into `extension_dir` (mode `0755`):
   ```bash
   sudo cp linux/betaguard_lin_8.4.so /path/to/extension_dir/
   sudo chmod 0755 /path/to/extension_dir/betaguard_lin_8.4.so
   ```
3. Create `99-betaguard.ini` inside the `conf.d` / `php.d` directory (or append to `php.ini`):
   ```ini
   extension=betaguard_lin_8.4.so
   betaguard.enable=1
   ; Optional license file path:
   ; betaguard.license_path="/path/to/betaguard.lic"
   ```
   *(Hybrid `zend_extension=betaguard_lin_8.4.so` is also supported; when loaded as `zend_extension`, BetaGuard appears under both `[Zend Modules]` and `[PHP Modules]` in `php -m` and in `php -v`.)*
4. Reload your PHP handler:
   ```bash
   sudo systemctl reload php8.4-fpm        # Standard Debian/Ubuntu PHP-FPM
   sudo systemctl reload plesk-php84-fpm   # Plesk PHP-FPM
   sudo /usr/local/lsws/bin/lswsctrl reload # LiteSpeed / OpenLiteSpeed
   sudo systemctl reload apache2           # Apache FastCGI (graceful)
   ```

### Windows

1. Copy the matching DLL from `win\` into your PHP `ext\` directory.
2. Add the following to `php.ini`:
   ```ini
   extension=php_betaguard_win_8.4.dll
   betaguard.enable=1
   ; Optional license file path:
   ; betaguard.license_path="C:\path\to\betaguard.lic"
   ```
3. Restart Apache, IIS, Nginx PHP-CGI workers, or your local stack.

### INI Directives

| Directive | Default | Description |
| :--- | :--- | :--- |
| `betaguard.enable` | `1` | Enable (`1`) or disable (`0`) the BetaGuard runtime loader. |
| `betaguard.license_path` | `""` | **Optional (not required).** Used when placing the license file outside the web root or pinning a single custom path (`PHP_INI_SYSTEM`: cannot be overridden at runtime via `ini_set`, `.user.ini`, or `.htaccess`). |
| `betaguard.block_debuggers` | `1` | Block attached debuggers/introspection extensions (`xdebug`, `vld`, `uopz`, `runkit7`, `phpdbg`). |
| `betaguard.strict_preload` | `0` | Strict `LD_PRELOAD` check (`0` recommended for CloudLinux CageFS / LVE compatibility). |

### License File Placement (`betaguard.lic`)

- **Not needed for unlicensed builds:** Projects encoded without license enforcement run without any `betaguard.lic` file.
- **Works directly inside `httpdocs/` or `public_html/`:** No `php.ini` edit is **required** for licensed projects. Place `betaguard.lic` in your project root (`httpdocs/` or `public_html/`); the loader automatically searches up to **4 parent directories** above the running PHP script.
- **Ideal for Laravel / Symfony / `public/` layouts:** Placing `httpdocs/betaguard.lic` lets `httpdocs/public/index.php` discover it automatically while keeping the file outside the public web root.
- **Lookup order:** (1) `php.ini` `betaguard.license_path` (`PHP_INI_SYSTEM`), (2) `BETAGUARD_LICENSE` environment variable, (3) automatic upward scan (max 4 parent directories) for `betaguard.lic`.
- **Optional extra hardening:** Server administrators who want stricter isolation can store `betaguard.lic` outside the web root (for example `/etc/betaguard/betaguard.lic`) and pin it with `betaguard.license_path`. If you keep it inside a classic `public_html/` document root, block direct HTTP downloads via `.htaccess` or Nginx (the file is already Ed25519-signed and locked to domain, IP, MAC, expiry, and optional `key_share`).

> **Full Step-by-Step Guide:** See [DOMAIN-LICENSING.md](./DOMAIN-LICENSING.md) (English) or [DOMAIN-LICENSING-TR.md](./DOMAIN-LICENSING-TR.md) (Türkçe).

---

## Verification & Diagnostics

Run the built-in checks after installation:

```bash
php -m | grep -i betaguard
php -r "var_dump(extension_loaded('betaguard'), betaguard_loader_version());"
php betaguard-wizard.php
```

Expected version output: `v1.0.05`.

> Remember to delete `betaguard-wizard.php` from public web roots after diagnostics are complete.

### SHA-256 Checksum Verification

Linux:
```bash
sha256sum -c SHA256SUMS.txt
```

Windows (PowerShell):
```powershell
Get-FileHash .\win\php_betaguard_win_8.4.dll -Algorithm SHA256
```

---

## Troubleshooting

- **PHP 8.5+ built-in OPcache:** OPcache is compiled into PHP core starting with PHP 8.5. Do **not** add `zend_extension=opcache.so`. The loader works alongside built-in OPcache automatically.
- **LiteSpeed / LSPHP Detached Mode:** After updating `php.ini`, trigger a worker refresh with `/usr/local/lsws/bin/lswsctrl reload`, `touch /usr/local/lsws/admin/tmp/.lsphp_restart.txt`, or `pkill -USR2 -f lsphp`.
- **Plesk `lsphp 8.4`:** Verify the active CLI binary path (e.g., `/opt/plesk/php/8.4/bin/php` or `/usr/local/lsws/lsphp84/bin/php`) and run `php -m` with that exact binary.
- **Plesk Extension:** **[https://github.com/betaguards/betaloaderplesk](https://github.com/betaguards/betaloaderplesk)**
- **Desktop / CLI Encoder:** **[https://github.com/betaguards/betaencoder](https://github.com/betaguards/betaencoder)**
- **Checksum mismatch / network issue:** Download `betaguard-v1.0.05-linux.tar.gz` or `betaguard-v1.0.05-windows.zip` from [Releases](https://github.com/betaguards/betaloader/releases/tag/v1.0.05) and run with `--local-dir` / `-LocalDir`.

---

## Repository Contents

- `linux/` — Prebuilt Linux `x86_64` PHP loader binaries (`.so`) and `.sha256` sidecars
- `linux-arm64/` — Cross-compiled Linux `ARM64 (aarch64)` PHP loader binaries (`.so`) and `.sha256` sidecars
- `win/` — Prebuilt Windows `x64` PHP loader binaries (`.dll`) and `.sha256` sidecars
- `node/` — Universal N-API v8 Node.js 16–26+ loader package (`index.js`, `package.json`, `bin/*.node`)
- `install.sh` — Multi-panel Linux automated installer / uninstaller
- `install.ps1` — Windows PowerShell automated installer / uninstaller
- `betaguard-wizard.php` — Server compatibility and diagnostic wizard
- `DOMAIN-LICENSING.md` / `DOMAIN-LICENSING-TR.md` — Step-by-step domain licensing guides
- `CHANGELOG.md` — Release notes and version history
- `SHA256SUMS.txt` — Master SHA-256 checksum manifest
- `LICENSE` — Binary redistribution license

---

## BetaGuard Encoder & Licensing

To protect and encode your PHP applications, download **BetaGuard Encoder** (includes a 7-day free trial for evaluation):

- **Encoder Repository:** **[https://github.com/betaguards/betaencoder](https://github.com/betaguards/betaencoder)**
- **Direct Download (`v1.0.05` Windows ZIP):** **[Download BetaGuard Encoder v1.0.05](https://github.com/betaguards/betaencoder/releases/download/v1.0.05/betaguard-encoder-v1.0.05-windows.zip)**
- **All Encoder Releases:** **[https://github.com/betaguards/betaencoder/releases](https://github.com/betaguards/betaencoder/releases)**
- **Commercial License:** **[https://betasoft.com.tr](https://betasoft.com.tr)**

## License

MIT License — see [LICENSE](./LICENSE) for details.

