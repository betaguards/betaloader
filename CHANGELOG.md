# Changelog

All notable changes to **BetaGuard Loader** are documented in this file.
Versioning scheme: `v1.0.01` -> `v1.0.02` -> ... -> `v1.0.99` -> `v1.1.00`.

## [v1.0.05] - 2026-12-27

### Fixed
- **PHP `bg_compile.c` plain-file stream corruption (`Class not found` / `php -l` failure):** Disk-backed PHP files are now probed via a dedicated `FILE*` handle so plain PHP scripts (`WordPress`, Laravel, custom MVC, `spl_autoload_register`, `php -l`) pass untouched to the original Zend compiler with zero stream mutation.
- **Stream read error handling:** Fixed `bg_read_stream_all()` and stream probe loops to use signed `ssize_t` instead of `size_t`.
- **`BetaLoader` Plesk extension:**
  - Fixed Plesk Obsidian CSRF protection (`X-Forgery-Protection-Token` / `forgery_protection_token` + `X-Requested-With: XMLHttpRequest`) and safe JSON error handling.
  - Switched `zend_extension=` INI directive to short `.so` filename + `plesk bin php_handler --reread` so `betaguard_lin_8.X` appears as an active toggle in **Plesk → PHP Settings → Extensions**.
  - Updated handler listing to read **all** registered Plesk PHP handlers directly from `plesk bin php_handler --list` (including `lsphp-8.5` and legacy unsupported versions labeled clearly) with clickable links to each handler's Extensions page and per-row `Install`/`Uninstall` actions.

## [v1.0.04] - 2026-12-27
### Added
- **Linux ARM64 (`aarch64`) Loaders:** Added 6 cross-compiled PHP `8.1–8.6` `aarch64-linux-gnu.2.28` loaders under `linux-arm64/` (`betaguard_lin_arm64_8.X.so`).
- **Automatic ARM64 Detection in `install.sh`:** `uname -m` now automatically selects `x86_64` or `aarch64`/`arm64` loader binaries.
- **Official Plesk Obsidian Extension:** Added `betaguard-plesk-extension-v1.0.04.zip` release asset for one-click admin installation and PHP-FPM/`lsphp` status management.
- **MAC Address License Locking:** Added platform MAC address reading (Linux `/sys/class/net/*/address`, Windows `GetAdaptersInfo` via `iphlpapi.lib`) in `betaguard-core` / `betaguard-ffi`.
- **Changelog Inclusion:** Added `CHANGELOG.md` to the repository and release archives.
- **Domain Licensing Guides (`DOMAIN-LICENSING.md` / `DOMAIN-LICENSING-TR.md`):** Documented `httpdocs/`/`public_html/` auto-discovery, optional `betaguard.license_path` (`PHP_INI_SYSTEM`), `.htaccess`/Nginx hardening, and `betaguard_license_info()`.
- **Universal Node.js `16–26+` N-API v8 Loader (`node/`):** Added single ABI-stable `.node` binaries for `win32-x64`, `linux-x64`, and `linux-arm64` (`betaguard-v1.0.04-node.tar.gz`) reusing the same `betaguard.lic` license engine.
- **Plesk Extension Dynamic Auto-Update:** Added `check-update` / `update` actions to `betaguardctl` and panel UI buttons to update PHP-FPM / `lsphp` loaders directly from GitHub Releases.

### Fixed
- Fixed PHP `BGOA v1` strict bytecode crash (`CG(arena)` / `CG(compiled_filename)` / `cache_size` / `sizeof(zend_function)`).
- Fixed `bg_get_version_str()` in `betaguard-ffi` (`v1.0.01` -> `v1.0.04`).
- Replaced broken `img.shields.io` dynamic README badges (`520`/`500`) with `flat.badgen.net` badges.

## [v1.0.03] - 2026-12-27
### Added
- **Live Server Verification:** Verified `betaguard_lin_8.4.so` side-by-side with `ionCube` and `Zend OPcache` on both LiteSpeed `lsphp 8.4.29` (`PHP_INI_SCAN_DIR`) and Plesk PHP `8.4.29`.
- **Version Sync:** Rebuilt all 6 Linux `x86_64` `.so` and 7 Windows `x64` `.dll` loaders as `v1.0.03` (backward compatible with `v1.0.01`/`v1.0.02` encoded files).

## [v1.0.02] - 2026-12-27
### Added
- Added direct `BetaGuard Encoder` repository and release download links to `README.md` and `README-TR.md`.
- Added GitHub About metadata and 20 Topics.

### Fixed
- Fixed double `vv` prefix in `php -v` banner (`with BetaGuard v1.0.02`).
- Removed duplicate Shields.io badge rows from `README.md` and `README-TR.md`.

## [v1.0.01] - 2026-12-27
### Added
- Initial public MIT release with 6 Linux `x86_64` (`.so`) and 7 Windows `x64` (`.dll`) loaders for PHP `8.1–8.6`.
- Multi-panel `install.sh` supporting Plesk, cPanel/EA4, `zPanel` (`zepanel.com`), CloudLinux `alt-php`, LiteSpeed/OpenLiteSpeed/CyberPanel, DirectAdmin, aaPanel, FastPanel, CWP, HestiaCP, and ISPConfig.
- Windows PowerShell `install.ps1`, `betaguard-wizard.php`, `SHA256SUMS.txt`, and EN/TR documentation.

