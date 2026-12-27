#!/usr/bin/env bash
# BetaGuard Linux PHP Loader Otomatik Kurulum Betiği (install.sh)
# Desteklenen SAPI'ler: PHP-FPM (fpm-fcgi), LiteSpeed / OpenLiteSpeed LSPHP (lsphp81-86), zPanel (zepanel.com), cPanel ea-php, Plesk, CloudLinux alt-php, DirectAdmin, FastPanel, CWP, HestiaCP, ISPConfig, aaPanel
# Desteklenen PHP sürümleri: 8.1, 8.2, 8.3, 8.4, 8.5 (dahili OPcache uyumlu), 8.6 (x86_64, glibc >= 2.28)
# UTF-8 (BOM'suz), LF satır sonu.

set -euo pipefail

# ==============================================================================
# GitHub / Dağıtım Yapılandırması (tek yerden düzenleyin veya env/bayrak ile geçin)
# ==============================================================================
BETAGUARD_GITHUB_REPO="${BETAGUARD_GITHUB_REPO:-betaguards/betaloader}"
BETAGUARD_VERSION="${BETAGUARD_VERSION:-v1.0.05}"
BETAGUARD_BRANCH="${BETAGUARD_BRANCH:-main}"
BETAGUARD_SOURCE="${BETAGUARD_SOURCE:-releases}"   # releases | raw
BETAGUARD_BASE_URL="${BETAGUARD_BASE_URL:-}"       # Özel HTTP/HTTPS dizin URL'si
BETAGUARD_LOCAL_DIR="${BETAGUARD_LOCAL_DIR:-}"     # Çevrimdışı yerel .so klasörü
BETAGUARD_TARGET_PHP="${BETAGUARD_TARGET_PHP:-all}" # all | 8.1 | 8.2 | 8.3 | 8.4 | 8.5 | 8.6
BETAGUARD_LICENSE_PATH="${BETAGUARD_LICENSE_PATH:-}"
BETAGUARD_RESTART=1
BETAGUARD_DRY_RUN=0
BETAGUARD_UNINSTALL=0

# ==============================================================================
# Yardımcı Fonksiyonlar
# ==============================================================================
log_info() { printf '\033[0;36m[BİLGİ]\033[0m %s\n' "$*"; }
log_ok()   { printf '\033[0;32m[TAMAM]\033[0m %s\n' "$*"; }
log_warn() { printf '\033[0;33m[UYARI]\033[0m %s\n' "$*" >&2; }
log_err()  { printf '\033[0;31m[HATA]\033[0m  %s\n' "$*" >&2; }

usage() {
  cat <<'EOF'
BetaGuard Linux PHP Loader Kurulum Betiği (v1.0.05)

Kullanım:
  sudo bash install.sh [seçenekler]

Örnek (GitHub Releases):
  sudo bash install.sh --repo betaguards/betaloader --version v1.0.05

Örnek (GitHub Raw Dal):
  sudo bash install.sh --repo betaguards/betaloader --source raw --branch main

Örnek (Çevrimdışı Yerel Klasör):
  sudo bash install.sh --local-dir ./loaders

Seçenekler:
  --repo <owner/repo>       GitHub deposu (varsayılan: betaguards/betaloader)
  --version <tag|latest>    Release etiketi (varsayılan: v1.0.05)
  --branch <dal>            --source raw için dal adı (varsayılan: main)
  --source <releases|raw>   İndirme kaynağı türü (varsayılan: releases)
  --base-url <url>          Özel HTTP/HTTPS temel URL (sonunda / olmadan)
  --local-dir <dizin>       İndirme yerine yerel dizindeki .so dosyalarını kullan
  --php <8.1..8.6|all>      Yalnız belirtilen PHP sürümünü kur (varsayılan: all)
  --license-path <yol>      php.ini içine betaguard.license_path ekle
  --no-restart              Kurulum sonrası PHP-FPM / LSPHP yeniden yükleme
  --dry-run                 Hiçbir dosya yazmadan yapılacak işlemleri listele
  --uninstall               Kurulu betaguard_lin_*.so ve .ini dosyalarını kaldır
  -h, --help                Bu yardım metnini göster
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)         BETAGUARD_GITHUB_REPO="${2:?--repo değeri eksik}"; shift 2 ;;
    --version)      BETAGUARD_VERSION="${2:?--version değeri eksik}"; shift 2 ;;
    --branch)       BETAGUARD_BRANCH="${2:?--branch değeri eksik}"; shift 2 ;;
    --source)       BETAGUARD_SOURCE="${2:?--source değeri eksik}"; shift 2 ;;
    --base-url)     BETAGUARD_BASE_URL="${2:?--base-url değeri eksik}"; shift 2 ;;
    --local-dir)    BETAGUARD_LOCAL_DIR="${2:?--local-dir değeri eksik}"; shift 2 ;;
    --php)          BETAGUARD_TARGET_PHP="${2:?--php değeri eksik}"; shift 2 ;;
    --license-path) BETAGUARD_LICENSE_PATH="${2:?--license-path değeri eksik}"; shift 2 ;;
    --no-restart)   BETAGUARD_RESTART=0; shift ;;
    --dry-run)      BETAGUARD_DRY_RUN=1; shift ;;
    --uninstall)    BETAGUARD_UNINSTALL=1; shift ;;
    -h|--help)      usage; exit 0 ;;
    *)              log_err "Bilinmeyen seçenek: $1"; usage; exit 2 ;;
  esac
done

# Kök kullanıcı ve sistem denetimleri
if [[ "$BETAGUARD_DRY_RUN" -eq 0 && "$(id -u)" -ne 0 ]]; then
  log_err "Bu betik root (sudo) yetkisiyle çalıştırılmalıdır."
  exit 1
fi

ARCH="$(uname -m)"
SO_PREFIX="betaguard_lin"
if [[ "$ARCH" == "x86_64" || "$ARCH" == "amd64" ]]; then
  SO_PREFIX="betaguard_lin"
elif [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
  SO_PREFIX="betaguard_lin_arm64"
else
  log_err "Desteklenmeyen mimari: $ARCH (x86_64 ve aarch64/arm64 desteklenir)."
  exit 1
fi

check_glibc() {
  if command -v ldd >/dev/null 2>&1; then
    local ver
    ver="$(ldd --version 2>&1 | head -n1 | grep -oE '[0-9]+\.[0-9]+' | head -n1 || true)"
    if [[ -n "$ver" ]]; then
      local maj="${ver%%.*}"
      local min="${ver#*.}"
      if (( maj < 2 || (maj == 2 && min < 28) )); then
        log_err "glibc sürümü çok eski: $ver (en az 2.28 gerekir)."
        exit 1
      fi
      log_info "Sistem glibc sürümü: $ver (uyumlu)"
    fi
  fi
}

if [[ "$BETAGUARD_UNINSTALL" -eq 0 ]]; then
  check_glibc
fi

# İndirme aracı seçimi
DOWNLOADER=""
if command -v curl >/dev/null 2>&1; then
  DOWNLOADER="curl"
elif command -v wget >/dev/null 2>&1; then
  DOWNLOADER="wget"
fi

download_file() {
  local url="$1"
  local dest="$2"
  if [[ -z "$DOWNLOADER" ]]; then
    log_err "curl veya wget bulunamadı."
    return 1
  fi
  if [[ "$DOWNLOADER" == "curl" ]]; then
    curl -fsSL --retry 3 --connect-timeout 15 -o "$dest" "$url"
  else
    wget -q --tries=3 --timeout=15 -O "$dest" "$url"
  fi
}

resolve_base_url() {
  if [[ -n "$BETAGUARD_BASE_URL" ]]; then
    printf '%s' "${BETAGUARD_BASE_URL%/}"
    return 0
  fi
  if [[ "$BETAGUARD_GITHUB_REPO" == "OWNER/REPO" || -z "$BETAGUARD_GITHUB_REPO" ]]; then
    log_err "GitHub deposu tanımlanmamış! --repo owner/repo verin veya betik üstündeki BETAGUARD_GITHUB_REPO değerini güncelleyin."
    exit 1
  fi
  if [[ "$BETAGUARD_SOURCE" == "raw" ]]; then
    printf 'https://raw.githubusercontent.com/%s/%s/linux' "$BETAGUARD_GITHUB_REPO" "$BETAGUARD_BRANCH"
  elif [[ "$BETAGUARD_VERSION" == "latest" ]]; then
    printf 'https://github.com/%s/releases/latest/download' "$BETAGUARD_GITHUB_REPO"
  else
    printf 'https://github.com/%s/releases/download/%s' "$BETAGUARD_GITHUB_REPO" "$BETAGUARD_VERSION"
  fi
}

verify_sha256_if_present() {
  local file_path="$1"
  local file_name="$2"
  local base_url="$3"
  local sha_tmp="$4"

  if ! command -v sha256sum >/dev/null 2>&1; then
    return 0
  fi
  if [[ -n "$BETAGUARD_LOCAL_DIR" ]]; then
    if [[ -f "$BETAGUARD_LOCAL_DIR/${file_name}.sha256" ]]; then
      local expected actual
      expected="$(awk '{print $1}' "$BETAGUARD_LOCAL_DIR/${file_name}.sha256" | head -n1)"
      actual="$(sha256sum "$file_path" | awk '{print $1}')"
      if [[ "$expected" != "$actual" ]]; then
        log_err "SHA-256 uyuşmazlığı: $file_name"
        return 1
      fi
      log_ok "SHA-256 doğrulandı: $file_name"
    fi
    return 0
  fi
  if download_file "${base_url}/${file_name}.sha256" "$sha_tmp" 2>/dev/null; then
    local expected actual
    expected="$(awk '{print $1}' "$sha_tmp" | head -n1)"
    actual="$(sha256sum "$file_path" | awk '{print $1}')"
    if [[ "$expected" != "$actual" ]]; then
      log_err "SHA-256 uyuşmazlığı: $file_name (beklenen=$expected, hesaplanan=$actual)"
      return 1
    fi
    log_ok "SHA-256 doğrulandı: $file_name"
  else
    log_warn "SHA-256 dosyası bulunamadı (${file_name}.sha256); doğrulama atlandı."
  fi
}

is_supported_mm() {
  case "$1" in
    8.1|8.2|8.3|8.4|8.5|8.6) return 0 ;;
    *) return 1 ;;
  esac
}

# PHP binary keşfi (sistem PHP, FPM, LiteSpeed/OpenLiteSpeed LSPHP, cPanel, Plesk, aaPanel)
declare -a FOUND_PHPS=()
add_php_bin() {
  local bin="$1"
  [[ -x "$bin" ]] || return 0
  local real
  real="$(readlink -f "$bin" 2>/dev/null || printf '%s' "$bin")"
  local existing
  for existing in "${FOUND_PHPS[@]:-}"; do
    [[ "$existing" == "$real" ]] && return 0
  done
  FOUND_PHPS+=("$real")
}

discover_php_binaries() {
  local v s
  command -v php >/dev/null 2>&1 && add_php_bin "$(command -v php)"
  for v in 8.1 8.2 8.3 8.4 8.5 8.6; do
    add_php_bin "/usr/bin/php${v}"
    add_php_bin "/opt/plesk/php/${v}/bin/php"
    # zPanel (zepanel.com)
    add_php_bin "/opt/zepanel/php/${v}/bin/php"
    add_php_bin "/usr/local/zepanel/php/${v}/bin/php"
    s="${v/./}"
    # LiteSpeed / OpenLiteSpeed LSPHP
    add_php_bin "/usr/local/lsws/lsphp${s}/bin/php"
    add_php_bin "/usr/local/lsws/lsphp${s}/bin/lsphp"
    # cPanel EasyApache 4
    add_php_bin "/opt/cpanel/ea-php${s}/root/usr/bin/php"
    # CloudLinux alt-php
    add_php_bin "/opt/alt/php${s}/usr/bin/php"
    # DirectAdmin
    add_php_bin "/usr/local/php${s}/bin/php"
    # FastPanel / CWP / özel
    add_php_bin "/opt/php${s}/bin/php"
    # aaPanel / BT Panel
    add_php_bin "/www/server/php/${s}/bin/php"
  done
  add_php_bin "/usr/local/php/bin/php"
}

# Verilen PHP binary için conf.d / php.d dizinlerini bul
collect_ini_targets() {
  local php_bin="$1"
  local mm="$2"
  local s="${mm/./}"
  local scan_dir
  scan_dir="$("$php_bin" -r 'echo PHP_CONFIG_FILE_SCAN_DIR;' 2>/dev/null || true)"
  if [[ -n "$scan_dir" && -d "$scan_dir" ]]; then
    printf '%s\n' "${scan_dir%/}/99-betaguard.ini"
  fi
  # Debian/Ubuntu FPM havuzları CLI scan_dir dışında kalır
  if [[ -d "/etc/php/${mm}/fpm/conf.d" ]]; then
    printf '%s\n' "/etc/php/${mm}/fpm/conf.d/99-betaguard.ini"
  fi
  if [[ -d "/etc/php/${mm}/litespeed/conf.d" ]]; then
    printf '%s\n' "/etc/php/${mm}/litespeed/conf.d/99-betaguard.ini"
  fi
  if [[ -d "/etc/php/${mm}/apache2/conf.d" ]]; then
    printf '%s\n' "/etc/php/${mm}/apache2/conf.d/99-betaguard.ini"
  fi
  # Plesk
  if [[ -d "/opt/plesk/php/${mm}/etc/php.d" ]]; then
    printf '%s\n' "/opt/plesk/php/${mm}/etc/php.d/99-betaguard.ini"
  fi
  # zPanel (zepanel.com)
  if [[ -d "/opt/zepanel/php/${mm}/etc/php.d" ]]; then
    printf '%s\n' "/opt/zepanel/php/${mm}/etc/php.d/99-betaguard.ini"
  fi
  if [[ -d "/usr/local/zepanel/php/${mm}/etc/php.d" ]]; then
    printf '%s\n' "/usr/local/zepanel/php/${mm}/etc/php.d/99-betaguard.ini"
  fi
  # LiteSpeed / Plesk LSPHP
  if [[ -d "/usr/local/lsws/lsphp${s}/etc/php.d" ]]; then
    printf '%s\n' "/usr/local/lsws/lsphp${s}/etc/php.d/99-betaguard.ini"
  fi
  if [[ -d "/usr/local/lsws/lsphp${s}/etc/php/${mm}/litespeed/conf.d" ]]; then
    printf '%s\n' "/usr/local/lsws/lsphp${s}/etc/php/${mm}/litespeed/conf.d/99-betaguard.ini"
  fi
  if [[ -d "/usr/local/lsws/lsphp${s}/etc/php/${mm}/conf.d" ]]; then
    printf '%s\n' "/usr/local/lsws/lsphp${s}/etc/php/${mm}/conf.d/99-betaguard.ini"
  fi
  # DirectAdmin
  if [[ -d "/usr/local/php${s}/lib/php.conf.d" ]]; then
    printf '%s\n' "/usr/local/php${s}/lib/php.conf.d/99-betaguard.ini"
  fi
  # CloudLinux alt-php
  if [[ -d "/opt/alt/php${s}/etc/php.d.all" ]]; then
    printf '%s\n' "/opt/alt/php${s}/etc/php.d.all/99-betaguard.ini"
  fi
}

build_ini_content() {
  local so_name="$1"
  local content
  content="; BetaGuard PHP Loader (PHP-FPM & LSPHP & PHP 8.5+ dahili OPcache uyumlu)
zend_extension=${so_name}
betaguard.enable=1
betaguard.block_debuggers=1
betaguard.strict_preload=0
"
  if [[ -n "$BETAGUARD_LICENSE_PATH" ]]; then
    content="${content}betaguard.license_path=\"${BETAGUARD_LICENSE_PATH}\"
"
  fi
  printf '%s' "$content"
}

write_ini_file() {
  local ini_path="$1"
  local so_name="$2"
  local content
  content="$(build_ini_content "$so_name")"

  if [[ "$BETAGUARD_DRY_RUN" -eq 1 ]]; then
    log_info "[DRY-RUN] INI yazılacak: $ini_path (zend_extension=$so_name)"
    return 0
  fi
  mkdir -p "$(dirname "$ini_path")"
  printf '%s' "$content" > "$ini_path"
  chmod 0644 "$ini_path"
  log_ok "INI yazıldı: $ini_path"
}

strip_stray_betaguard_from_ini() {
  local php_ini="$1"
  [[ -f "$php_ini" ]] || return 0
  if ! grep -iq 'betaguard' "$php_ini" 2>/dev/null; then
    return 0
  fi
  if [[ "$BETAGUARD_DRY_RUN" -eq 1 ]]; then
    log_info "[DRY-RUN] php.ini içindeki eski/çift BetaGuard satırları temizlenecek: $php_ini"
    return 0
  fi
  local tmp_ini
  tmp_ini="$(mktemp)"
  awk '
    /^; BEGIN BetaGuard Loader$/ { skip=1; next }
    /^; END BetaGuard Loader$/   { skip=0; next }
    skip { next }
    tolower($0) ~ /betaguard/ { next }
    { print }
  ' "$php_ini" > "$tmp_ini"
  cat "$tmp_ini" > "$php_ini"
  rm -f "$tmp_ini"
  log_ok "php.ini eski/çift BetaGuard satırları temizlendi: $php_ini"
}

remove_php_ini_block() {
  strip_stray_betaguard_from_ini "$1"
}

write_php_ini_block() {
  local php_ini="$1"
  local so_name="$2"
  if [[ -z "$php_ini" || ! -f "$php_ini" ]]; then
    log_warn "scan_dir boş ve yüklü php.ini bulunamadı; manuel ekleyin: zend_extension=${so_name}"
    return 0
  fi
  if [[ "$BETAGUARD_DRY_RUN" -eq 1 ]]; then
    log_info "[DRY-RUN] php.ini içine BetaGuard bloğu yazılacak: $php_ini (zend_extension=$so_name)"
    return 0
  fi
  local tmp_ini
  tmp_ini="$(mktemp)"
  awk '
    /^; BEGIN BetaGuard Loader$/ { skip=1; next }
    /^; END BetaGuard Loader$/   { skip=0; next }
    skip { next }
    tolower($0) ~ /betaguard/ { next }
    { print }
  ' "$php_ini" > "$tmp_ini"
  {
    cat "$tmp_ini"
    printf '\n; BEGIN BetaGuard Loader\n'
    build_ini_content "$so_name"
    printf '; END BetaGuard Loader\n'
  } > "$php_ini"
  rm -f "$tmp_ini"
  log_ok "php.ini bloğu güncellendi: $php_ini"
}

reload_services() {
  if [[ "$BETAGUARD_RESTART" -eq 0 ]]; then
    log_info "--no-restart seçildi; servisler yeniden yüklenmedi."
    return 0
  fi
  if [[ "$BETAGUARD_DRY_RUN" -eq 1 ]]; then
    log_info "[DRY-RUN] PHP-FPM / LSPHP servisleri graceful reload edilecek."
    return 0
  fi
  if command -v systemctl >/dev/null 2>&1; then
    local svc
    while IFS= read -r svc; do
      [[ -z "$svc" ]] && continue
      log_info "Servis yeniden yükleniyor: $svc"
      systemctl reload "$svc" 2>/dev/null || systemctl restart "$svc" 2>/dev/null || log_warn "Yeniden yüklenemedi: $svc"
    done < <(systemctl list-units --type=service --state=running --no-legend 2>/dev/null | awk '{print $1}' | grep -E '^(php[0-9.]*-fpm|php-fpm[0-9.]*|ea-php[0-9]+-php-fpm|plesk-php[0-9]+-fpm|alt-php[0-9]+-php-fpm)\.service$' || true)
    # Plesk / Apache FastCGI (lsphp dahil) için yalnız graceful reload
    while IFS= read -r svc; do
      [[ -z "$svc" ]] && continue
      log_info "Web servisi graceful reload: $svc"
      systemctl reload "$svc" 2>/dev/null || log_warn "Graceful reload başarısız: $svc"
    done < <(systemctl list-units --type=service --state=running --no-legend 2>/dev/null | awk '{print $1}' | grep -E '^(apache2|httpd)\.service$' || true)
  fi
  # LiteSpeed / OpenLiteSpeed LSPHP graceful reload
  if [[ -x /usr/local/lsws/bin/lswsctrl ]]; then
    log_info "LiteSpeed/OpenLiteSpeed yeniden yükleniyor (lswsctrl reload)"
    /usr/local/lsws/bin/lswsctrl reload >/dev/null 2>&1 || log_warn "lswsctrl reload başarısız."
  fi
  # PHP-FPM/LSPHP worker süreçlerinin eski opcache belleklerini temizle (yalnız gerçek lsphp süreci)
  if command -v pkill >/dev/null 2>&1; then
    pkill -USR2 -x 'lsphp' >/dev/null 2>&1 || true
  fi
}

# ==============================================================================
# Ana Akış
# ==============================================================================
discover_php_binaries
if [[ "${#FOUND_PHPS[@]}" -eq 0 ]]; then
  log_err "Sistemde desteklenen PHP kurulumu bulunamadı."
  exit 1
fi

TMP_DIR="$(mktemp -d -t betaguard-install.XXXXXX)"
trap 'rm -rf "$TMP_DIR"' EXIT

BASE_URL=""
if [[ "$BETAGUARD_UNINSTALL" -eq 0 && -z "$BETAGUARD_LOCAL_DIR" ]]; then
  BASE_URL="$(resolve_base_url)"
  log_info "İndirme kaynağı: $BASE_URL"
fi

INSTALLED_COUNT=0
for php_bin in "${FOUND_PHPS[@]}"; do
  if [[ "$php_bin" == *lsphp* ]]; then
    mm="$("$php_bin" -v 2>/dev/null | sed -n 's/^PHP \([0-9]\+\.[0-9]\+\).*/\1/p' | head -n 1 || true)"
  else
    mm="$("$php_bin" -r 'echo PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION;' 2>/dev/null || true)"
  fi
  [[ -n "$mm" ]] || continue
  if ! is_supported_mm "$mm"; then
    continue
  fi
  if [[ "$BETAGUARD_TARGET_PHP" != "all" && "$BETAGUARD_TARGET_PHP" != "$mm" ]]; then
    continue
  fi

  if [[ "$php_bin" == *lsphp* ]]; then
    ext_dir="$("$php_bin" -i 2>/dev/null | sed -n 's/^extension_dir => \([^ ]*\).*/\1/p' | head -n 1 || true)"
  else
    ext_dir="$("$php_bin" -r 'echo ini_get("extension_dir");' 2>/dev/null || true)"
  fi
  so_name="${SO_PREFIX}_${mm}.so"
  if [[ -z "$ext_dir" ]]; then
    log_warn "extension_dir okunamadı: $php_bin"
    continue
  fi

  if [[ "$BETAGUARD_UNINSTALL" -eq 1 ]]; then
    if [[ "$BETAGUARD_DRY_RUN" -eq 1 ]]; then
      log_info "[DRY-RUN] Kaldırılacak: ${ext_dir%/}/${so_name}"
    else
      rm -f "${ext_dir%/}/${so_name}"
      log_ok "Silindi: ${ext_dir%/}/${so_name}"
    fi
    local_ini_count=0
    while IFS= read -r ini_path; do
      [[ -z "$ini_path" ]] && continue
      local_ini_count=$((local_ini_count + 1))
      if [[ -f "$ini_path" ]]; then
        if [[ "$BETAGUARD_DRY_RUN" -eq 1 ]]; then
          log_info "[DRY-RUN] Silinecek INI: $ini_path"
        else
          rm -f "$ini_path"
          log_ok "Silindi: $ini_path"
        fi
      fi
    done < <(collect_ini_targets "$php_bin" "$mm" | sort -u)
    loaded_php_ini="$("$php_bin" -r 'echo php_ini_loaded_file() ?: "";' 2>/dev/null || true)"
    if [[ -n "$loaded_php_ini" ]]; then
      remove_php_ini_block "$loaded_php_ini"
    fi
    INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    continue
  fi

  log_info "PHP $mm bulundu: $php_bin (extension_dir=$ext_dir)"
  local_so="$TMP_DIR/$so_name"
  if [[ "$BETAGUARD_DRY_RUN" -eq 0 ]]; then
    if [[ -n "$BETAGUARD_LOCAL_DIR" ]]; then
      if [[ ! -f "$BETAGUARD_LOCAL_DIR/$so_name" ]]; then
        log_warn "Yerel dizinde bulunamadı: $BETAGUARD_LOCAL_DIR/$so_name (atlandı)"
        continue
      fi
      cp -f "$BETAGUARD_LOCAL_DIR/$so_name" "$local_so"
    else
      log_info "İndiriliyor: ${BASE_URL}/${so_name}"
      download_file "${BASE_URL}/${so_name}" "$local_so"
    fi
    verify_sha256_if_present "$local_so" "$so_name" "$BASE_URL" "$TMP_DIR/${so_name}.sha256"
    mkdir -p "$ext_dir"
    # Atomik değiştirme: çalışan PHP-FPM/LSPHP süreçlerinin bellekteki .so dosyasını bozmadan (ld.so SIGSEGV olmadan) güncelle
    local_stage="${ext_dir%/}/${so_name}.tmp.$$"
    install -m 0755 "$local_so" "$local_stage"
    mv -f "$local_stage" "${ext_dir%/}/${so_name}"
    log_ok "Atomik olarak kuruldu: ${ext_dir%/}/${so_name}"
  else
    log_info "[DRY-RUN] Kurulacak: ${ext_dir%/}/${so_name}"
  fi

  # Çift yükleme (Module "betaguard" is already loaded -> SIGSEGV) önlemek için ana php.ini içindeki eski kayıtları temizle
  loaded_php_ini=""
  if [[ "$php_bin" == *lsphp* ]]; then
    loaded_php_ini="$("$php_bin" -i 2>/dev/null | sed -n 's/^Loaded Configuration File => //p' | head -n 1 | tr -d '\r' || true)"
  else
    loaded_php_ini="$("$php_bin" -r 'echo php_ini_loaded_file() ?: "";' 2>/dev/null || true)"
  fi
  [[ "$loaded_php_ini" == "(none)" ]] && loaded_php_ini=""

  ini_written=0
  while IFS= read -r ini_path; do
    [[ -z "$ini_path" ]] && continue
    # Aynı scan_dir içinde kalmış diğer *betaguard*.ini kopyalarını temizle
    ini_dir="$(dirname "$ini_path")"
    if [[ -d "$ini_dir" && "$BETAGUARD_DRY_RUN" -eq 0 ]]; then
      for old_ini in "$ini_dir"/*betaguard*.ini; do
        if [[ -f "$old_ini" && "$old_ini" != "$ini_path" ]]; then
          rm -f "$old_ini"
          log_ok "Eski/çift INI kaldırıldı: $old_ini"
        fi
      done
    fi
    write_ini_file "$ini_path" "$so_name"
    ini_written=$((ini_written + 1))
  done < <(collect_ini_targets "$php_bin" "$mm" | sort -u)
  if [[ "$ini_written" -gt 0 ]]; then
    if [[ -n "$loaded_php_ini" ]]; then
      strip_stray_betaguard_from_ini "$loaded_php_ini"
    fi
  else
    write_php_ini_block "$loaded_php_ini" "$so_name"
  fi

  if [[ "$BETAGUARD_DRY_RUN" -eq 0 ]]; then
    if [[ "$php_bin" == *lsphp* ]]; then
      loaded_ver="$("$php_bin" -v 2>/dev/null | sed -n 's/.*BetaGuard \(v[0-9][0-9.]*\).*/\1/p' | head -n 1 || true)"
      [[ -z "$loaded_ver" ]] && loaded_ver="$("$php_bin" -i 2>/dev/null | sed -n 's/^Yükleyici Sürümü => \(v[0-9][0-9.]*\).*/\1/p' | head -n 1 || true)"
      [[ -z "$loaded_ver" ]] && loaded_ver="NO"
    else
      loaded_ver="$("$php_bin" -r 'echo extension_loaded("betaguard") && function_exists("betaguard_loader_version") ? betaguard_loader_version() : "NO";' 2>/dev/null || echo "ERR")"
    fi
    if [[ "$loaded_ver" == "NO" || "$loaded_ver" == "ERR" ]]; then
      log_warn "Doğrulama uyarısı ($php_bin): betaguard_loader_version() -> $loaded_ver"
    else
      log_ok "Doğrulandı ($php_bin): betaguard $loaded_ver"
    fi
  fi

  INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
done

if [[ "$INSTALLED_COUNT" -eq 0 ]]; then
  log_warn "İşlem yapılacak uyumlu PHP kurulumu bulunamadı."
  exit 1
fi

reload_services

if [[ "$BETAGUARD_UNINSTALL" -eq 1 ]]; then
  log_ok "BetaGuard kaldırma tamamlandı ($INSTALLED_COUNT kurulum işlendi)."
else
  log_ok "BetaGuard kurulumu tamamlandı ($INSTALLED_COUNT kurulum işlendi)."
fi

