# Changelog

All notable changes to **BetaGuard Loader** are documented in this file.
Versioning scheme: `v1.0.01` -> `v1.0.02` -> ... -> `v1.0.99` -> `v1.1.00`.

## [v1.0.04] - 2026-12-27
### Added
- **Linux ARM64 (`aarch64`) Loaders:** Added 6 cross-compiled PHP `8.1–8.6` `aarch64-linux-gnu.2.28` loaders under `linux-arm64/` (`betaguard_lin_arm64_8.X.so`).
- **Automatic ARM64 Detection in `install.sh`:** `uname -m` now automatically selects `x86_64` or `aarch64`/`arm64` loader binaries.
- **Official Plesk Obsidian Extension:** Added `betaguard-plesk-extension-v1.0.04.zip` release asset for one-click admin installation and PHP-FPM/`lsphp` status management.
- **MAC Address License Locking:** Added platform MAC address reading (Linux `/sys/class/net/*/address`, Windows `GetAdaptersInfo` via `iphlpapi.lib`) in `betaguard-core` / `betaguard-ffi`.
- **Changelog Inclusion:** Added `CHANGELOG.md` to the repository and release archives.
- **Domain Licensing Guides (`DOMAIN-LICENSING.md` / `DOMAIN-LICENSING-TR.md`):** Documented `httpdocs/`/`public_html/` auto-discovery, optional `betaguard.license_path` (`PHP_INI_SYSTEM`), `.htaccess`/Nginx hardening, and `betaguard_license_info()`.

### Fixed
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

