# BetaGuard Domain Lisanslama Rehberi (`betaguard.lic`)

> Diller: [English](./DOMAIN-LICENSING.md) | **Türkçe**

Bu rehber, PHP projelerinizi **BetaGuard** ile belirli bir alana (domain), alt domaine (wildcard), IP/MAC adresine ve süreye bağlı olarak nasıl şifreleyip çalıştıracağınızı adım adım anlatır.

---

## 1. İki Yöntem: Hangisini Seçmelisiniz?

| Yöntem | Sunucu Gereksinimi | Güvenlik Düzeyi | Ne Zaman Kullanılır? |
| :--- | :--- | :--- | :--- |
| **Yöntem A — Loader + `betaguard.lic` (Önerilen)** | `BetaGuard PHP Loader` (`.so` / `.dll`) | Yüksek (BGF1 v2 + Ed25519 + isteğe bağlı `lic_secret` split-key) | VPS, VDS, Dedicated, Plesk, cPanel/EA4, LiteSpeed, zPanel |
| **Yöntem B — Loadersız `pure-php` Modu** | Sadece PHP (`openssl` ve `zlib` eklentileri) | Orta (AES-256-CBC + gömülü domain/süre kontrolü) | Loader kurulamayan paylaşımlı hosting ortamları |

---

## 2. Yöntem A: Masaüstü Uygulama (GUI) ile Domain Lisanslı Sistem

1. **BetaGuard Encoder** uygulamasını açın ve kaynak/hedef klasörleri seçin.
2. Şifreleme ayarlarında **"Lisans Zorunlu (`license_required`)"** seçeneğini etkinleştirin.
   - *İsteğe bağlı (en yüksek koruma):* Aynı `build_id` ile bir **`lic_secret`** (64 hex karakter) tanımladığınızda, şifrelenmiş dosya geçerli `betaguard.lic` olmadan kriptografik olarak çözülemez.
3. Şifrelemeyi başlatın.
4. **Lisans Üretici** sekmesine geçin ve şu bilgileri girin:
   - **Ürün / Proje Adı (`product`):** Uygulama etiketi.
   - **Build ID (`build_id`):** Şifrelemede kullanılan `build_id` ile birebir aynı olmalıdır.
   - **İzinli Domainler (`allowed_domains`):** Ör. `ornek.com` ve `*.ornek.com` (her satıra veya listeye ayrı ekleyin).
   - **İsteğe bağlı IP (`allowed_ips`) ve MAC (`allowed_macs`):** Sunucu bazlı ek kilit için.
   - **Son Kullanma Tarihi (`expires_at`):** Unix zaman damgası (`0` = süresiz).
   - **Özellikler (`features`):** Uygulamanızda `betaguard_license_info()` ile okuyabileceğiniz özellik listesi.
   - **`lic_secret`:** Şifrelemede `lic_secret` kullandıysanız birebir aynı değeri girin.
5. Ed25519 imzalı **`betaguard.lic`** dosyasını oluşturun ve hedef sunucuya yükleyin.

---

## 3. Yöntem A: Komut Satırı (CLI) ile Domain Lisanslı Sistem

### Adım 1 — Projeyi lisans zorunlu olarak şifreleyin

```bash
# Standart lisans zorunlu şifreleme (BGF1 v2)
betaguard-encoder-cli encode \
  --src ./proje \
  --out ./encoded \
  --mode 0x10 \
  --build-id 100001 \
  --preset laravel \
  --license-required \
  --obfuscate
```

*(İsteğe bağlı kriptografik split-key için `--lic-secret <64-hex>` ekleyebilirsiniz; aynı değeri Adım 2'de de verin.)*

### Adım 2 — Domain kilitli `betaguard.lic` üretin

```bash
betaguard-encoder-cli license-create \
  --out ./encoded/betaguard.lic \
  --build-id 100001 \
  --product "uygulama-adi" \
  --domain ornek.com \
  --domain "*.ornek.com" \
  --expires-at 1893456000
```

İsteğe bağlı ek parametreler:
- `--ip 203.0.113.10` (yalnız belirtilen sunucu IP'sinde çalışsın)
- `--mac AA:BB:CC:DD:EE:FF` (yalnız belirtilen ağ kartı MAC adresinde çalışsın)
- `--feature pro` (birden fazla kez verilebilir)
- `--lic-secret <64-hex>` (şifrelemede kullandıysanız aynı değer)
- `--signing-key <64-hex>` (kendi Ed25519 özel imza anahtarınız)
- `--master-key <64-hex>` (`--lic-secret` kullanırken eşleşen profil master anahtarı)
- `--expires-at 0` (süresiz lisans)

### Adım 3 — Lisansı yerel olarak doğrulayın

```bash
betaguard-encoder-cli license-verify \
  --lic ./encoded/betaguard.lic \
  --build-id 100001 \
  --domain app.ornek.com
```

### Wildcard Domain Eşleştirme Kuralları

| Kural | `ornek.com` | `www.ornek.com` | `app.ornek.com` | `baska.com` |
| :--- | :---: | :---: | :---: | :---: |
| `ornek.com` | Çalışır | Çalışmaz | Çalışmaz | Çalışmaz |
| `*.ornek.com` | Çalışmaz | Çalışır | Çalışır | Çalışmaz |
| `ornek.com` + `*.ornek.com` | Çalışır | Çalışır | Çalışır | Çalışmaz |

> `?` tek karakterlik wildcard olarak da desteklenir (ör. `s?.ornek.com`).

---

## 4. Yöntem B: Loadersız (`pure-php`) Domain Lisanslama

Paylaşımlı hosting gibi BetaGuard PHP Loader kurulamayan sunucularda `--mode pure-php` kullanın:

```bash
betaguard-encoder-cli encode \
  --src ./proje \
  --out ./encoded \
  --mode pure-php \
  --domain ornek.com \
  --domain "*.ornek.com" \
  --expires 1893456000
```

- Hedef sunucuda sadece PHP (`openssl` ve `zlib`) bulunması yeterlidir; `.so`/`.dll` veya `betaguard.lic` gerekmez.
- Domain veya süre uyuşmadığında betik çalışmayı durdurur.

---

## 5. `betaguard.lic` Dosyasını Sunucuya Yerleştirme (`php.ini` Zorunlu Değildir)

BetaGuard Loader lisans dosyasını aşağıdaki sırayla **otomatik** arar:

1. `php.ini` içindeki `betaguard.license_path` (`PHP_INI_SYSTEM`)
2. `BETAGUARD_LICENSE` ortam değişkeni
3. **Otomatik klasör taraması:** Çalışan PHP dosyasının dizininden yukarı doğru **en fazla 4 üst klasörde** `betaguard.lic` araması

### Seçenek 1 — En Kolay: Doğrudan `httpdocs/` veya `public_html/` İçine Koyun

- `php.ini` düzenlemenize **gerek yoktur**.
- **Laravel / Symfony / BetaCP gibi `public/` yapılarında:** `betaguard.lic` dosyasını `httpdocs/betaguard.lic` olarak koyun; hem `httpdocs/public/index.php` dosyayı otomatik bulur hem de dosya tarayıcıdan erişilemez.
- **Klasik kök dizinli (`public_html/index.php`) sitelerde:** `public_html/betaguard.lic` doğrudan çalışır.

### Seçenek 2 — Ek Güvenlik: Web Kökü Dışına Alın (`php.ini`)

Lisans dosyasını web kökü dışına (ör. `/etc/betaguard/betaguard.lic`) taşıyıp `php.ini` veya `99-betaguard.ini` dosyasına ekleyin:

```ini
betaguard.license_path="/etc/betaguard/betaguard.lic"
```

- Bu ayar `PHP_INI_SYSTEM` seviyesindedir; `ini_set()`, `.user.ini` veya `.htaccess` üzerinden değiştirilemez.
- Linux üzerinde `install.sh --license-path /etc/betaguard/betaguard.lic`, Windows üzerinde `install.ps1 -LicensePath "C:\betaguard\betaguard.lic"` parametresiyle otomatik yazılabilir.

### Seçenek 3 — Ortam Değişkeni

PHP-FPM havuzunda `clear_env = no` kullanıyorsanız:

```bash
BETAGUARD_LICENSE="/etc/betaguard/betaguard.lic"
```

### Klasik `public_html/` İçin Doğrudan İndirmeyi Kapatma

`betaguard.lic` zaten Ed25519 imzalı ve domain/IP/MAC kilitli olduğu için kopyalansa bile başka sunucuda çalışmaz. Yine de tarayıcıdan indirilmesini kapatmak için:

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

## 6. PHP İçinden Lisans Bilgisi Okuma (`betaguard_license_info()`)

Loader yüklüyken uygulamanız içinden aktif lisans bilgilerini okuyabilirsiniz:

```php
<?php
if (function_exists('betaguard_license_info')) {
    $lic = betaguard_license_info();
    /*
      Dönen alanlar:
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

## 7. Sık Karşılaşılan Durumlar ve Sorun Giderme

- **`www.ornek.com` açılıyor ama `ornek.com` hata veriyor:** `license-create` komutunda hem `--domain ornek.com` hem `--domain "*.ornek.com"` birlikte verin.
- **Reverse Proxy / Cloudflare arkasında domain uyuşmazlığı:** Web sunucusunun PHP'ye doğru `HTTP_HOST` veya `SERVER_NAME` değerini ilettiğinden emin olun.
- **CLI / Cron işleri:** Cron komut satırında `HTTP_HOST` / `SERVER_NAME` boş olduğu için domain kilitli lisanslar web bağlamında kontrol edilir; CLI betiklerini domain dışı çalıştırıyorsanız `allowed_domains` kısıtsız ayrı bir lisans veya cron için ayrılmış hedef dosya yapısı planlayın.
- **Tanı ve doğrulama:** Sunucuya yüklediğiniz `betaguard-wizard.php` ile loader sürümü ve çalışma durumunu kontrol edin; kontrol bitince dosyayı silin.

---

- **BetaGuard Encoder (GUI + CLI):** [https://github.com/betaguards/betaencoder](https://github.com/betaguards/betaencoder)
- **BetaGuard PHP Loader:** [https://github.com/betaguards/betaloader](https://github.com/betaguards/betaloader)
- **Ticari Lisans Satın Al:** [https://betasoft.com.tr](https://betasoft.com.tr)

