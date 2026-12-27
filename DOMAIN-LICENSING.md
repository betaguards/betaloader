# BetaGuard Domain Licensing Guide (`betaguard.lic`)

> Languages: **English** | [Türkçe](./DOMAIN-LICENSING-TR.md)

This guide explains step by step how to encode and run PHP projects locked to a domain, wildcard subdomain, IP/MAC address, and expiration date with **BetaGuard**.

---

## 1. Two Approaches: Which One Should You Choose?

| Approach | Server Requirement | Security Level | Best For |
| :--- | :--- | :--- | :--- |
| **Method A — Loader + `betaguard.lic` (Recommended)** | `BetaGuard PHP Loader` (`.so` / `.dll`) | High (BGF1 v2 + Ed25519 + optional `lic_secret` split-key) | VPS, VDS, Dedicated, Plesk, cPanel/EA4, LiteSpeed, zPanel |
| **Method B — Loader-less `pure-php` Mode** | PHP only (`openssl` and `zlib` extensions) | Medium (AES-256-CBC + embedded domain/expiry checks) | Shared hosting where no PHP extension can be installed |

---

## 2. Method A: Domain-Locked Licensing with the Desktop App (GUI)

1. Open **BetaGuard Encoder** and select your source and output directories.
2. Enable **"License Required (`license_required`)"** in the encoding options.
   - *Optional (highest protection):* Providing a **`lic_secret`** (64 hex chars) with your `build_id` cryptographically prevents decoding without a matching `betaguard.lic`.
3. Run the encode job.
4. Open the **License Generator** tab and fill in:
   - **Product Name (`product`):** Application label.
   - **Build ID (`build_id`):** Must exactly match the `build_id` used when encoding.
   - **Allowed Domains (`allowed_domains`):** For example `example.com` and `*.example.com`.
   - **Optional IP (`allowed_ips`) and MAC (`allowed_macs`):** Additional server-level binding.
   - **Expiration (`expires_at`):** Unix timestamp (`0` = never expires).
   - **Features (`features`):** Optional feature flags readable via `betaguard_license_info()`.
   - **`lic_secret`:** Enter the exact same value if you used `lic_secret` during encoding.
5. Generate the Ed25519-signed **`betaguard.lic`** file and deploy it to the target server.

---

## 3. Method A: Domain-Locked Licensing via CLI

### Step 1 — Encode your project with license enforcement

```bash
# Standard license-required encoding (BGF1 v2)
betaguard-encoder-cli encode \
  --src ./project \
  --out ./encoded \
  --mode 0x10 \
  --build-id 100001 \
  --preset laravel \
  --license-required \
  --obfuscate
```

*(Optionally add `--lic-secret <64-hex>` for cryptographic split-key binding; pass the same value in Step 2.)*

### Step 2 — Issue a domain-locked `betaguard.lic`

```bash
betaguard-encoder-cli license-create \
  --out ./encoded/betaguard.lic \
  --build-id 100001 \
  --product "my-app" \
  --domain example.com \
  --domain "*.example.com" \
  --expires-at 1893456000
```

Optional extra flags:
- `--ip 203.0.113.10` (restrict to server IP)
- `--mac AA:BB:CC:DD:EE:FF` (restrict to network interface MAC address)
- `--feature pro` (repeatable)
- `--lic-secret <64-hex>` (required if used during encoding)
- `--signing-key <64-hex>` (your own Ed25519 private signing key)
- `--master-key <64-hex>` (matching profile master key when using `--lic-secret`)
- `--expires-at 0` (perpetual license)

### Step 3 — Verify the license locally

```bash
betaguard-encoder-cli license-verify \
  --lic ./encoded/betaguard.lic \
  --build-id 100001 \
  --domain app.example.com
```

### Wildcard Domain Matching Rules

| Pattern | `example.com` | `www.example.com` | `app.example.com` | `other.com` |
| :--- | :---: | :---: | :---: | :---: |
| `example.com` | Allowed | Denied | Denied | Denied |
| `*.example.com` | Denied | Allowed | Allowed | Denied |
| `example.com` + `*.example.com` | Allowed | Allowed | Allowed | Denied |

> Single-character wildcard `?` is also supported (for example `s?.example.com`).

---

## 4. Method B: Loader-less (`pure-php`) Domain Locking

On shared hosting where BetaGuard PHP Loader cannot be installed, use `--mode pure-php`:

```bash
betaguard-encoder-cli encode \
  --src ./project \
  --out ./encoded \
  --mode pure-php \
  --domain example.com \
  --domain "*.example.com" \
  --expires 1893456000
```

- Only PHP with `openssl` and `zlib` is needed on the target server; no `.so`/`.dll` or `betaguard.lic` is required.
- Execution stops if the runtime domain or expiration check fails.

---

## 5. Placing `betaguard.lic` on the Server (`php.ini` Is Not Required)

BetaGuard Loader resolves the license file **automatically** in the following order:

1. `betaguard.license_path` in `php.ini` (`PHP_INI_SYSTEM`)
2. `BETAGUARD_LICENSE` environment variable
3. **Automatic upward scan:** Searches up to **4 parent directories** above the running PHP script for `betaguard.lic`

### Option 1 — Easiest: Place It Directly in `httpdocs/` or `public_html/`

- No `php.ini` edit is **required**.
- **Laravel / Symfony / BetaCP `public/` layouts:** Place `betaguard.lic` at `httpdocs/betaguard.lic`. It is discovered automatically by `httpdocs/public/index.php` while staying outside the public web root.
- **Classic root (`public_html/index.php`) sites:** `public_html/betaguard.lic` works out of the box.

### Option 2 — Extra Hardening: Move Outside the Web Root (`php.ini`)

Store the file outside the web root (for example `/etc/betaguard/betaguard.lic`) and add it to `php.ini` or `99-betaguard.ini`:

```ini
betaguard.license_path="/etc/betaguard/betaguard.lic"
```

- This directive uses `PHP_INI_SYSTEM`: it cannot be overridden via `ini_set()`, `.user.ini`, or `.htaccess`.
- Installers write this automatically when passed `--license-path /etc/betaguard/betaguard.lic` (`install.sh`) or `-LicensePath "C:\betaguard\betaguard.lic"` (`install.ps1`).

### Option 3 — Environment Variable

When PHP-FPM runs with `clear_env = no`:

```bash
BETAGUARD_LICENSE="/etc/betaguard/betaguard.lic"
```

### Blocking Direct Downloads in Classic `public_html/`

Because `betaguard.lic` is Ed25519-signed and locked to domain/IP/MAC, copying it does not make it work on another server. To block direct HTTP downloads anyway:

**Apache (`.htaccess`):**

```apache
<Files "betaguard.lic">
    Require all denied
</Files>
```

**Nginx:**

```nginx
location ~* /betaguard\.lic$ {
    deny all;
    return 403;
}
```

---

## 6. Reading License Info Inside PHP (`betaguard_license_info()`)

When the loader is active, your application can inspect the verified license state:

```php
<?php
if (function_exists('betaguard_license_info')) {
    $lic = betaguard_license_info();
    /*
      Returned keys:
      - verified (bool)
      - build_id (int)
      - last_error (string)
      - license_build_id (int)
      - expires_at (int)
      - has_lic_secret (bool)
      - license_id (string)
      - features_json (string)
    */
}
```

---

## 7. Common Scenarios & Troubleshooting

- **`www.example.com` works but `example.com` fails:** Pass both `--domain example.com` and `--domain "*.example.com"` to `license-create`.
- **Reverse Proxy / Cloudflare:** Make sure your web server forwards the expected `HTTP_HOST` or `SERVER_NAME` to PHP.
- **CLI / Cron jobs:** `HTTP_HOST` and `SERVER_NAME` are empty in CLI contexts, so domain-locked licenses are enforced in web requests; plan dedicated non-domain licenses or separate entry points for cron scripts if needed.
- **Diagnostics:** Run `betaguard-wizard.php` to verify loader version and runtime status, then remove it from public web roots.

---

- **BetaGuard Encoder (GUI + CLI):** [https://github.com/betaguards/betaencoder](https://github.com/betaguards/betaencoder)
- **BetaGuard PHP Loader:** [https://github.com/betaguards/betaloader](https://github.com/betaguards/betaloader)
- **Commercial License:** [https://betasoft.com.tr](https://betasoft.com.tr)

