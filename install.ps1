<#
.SYNOPSIS
    BetaGuard PHP Loader Automated Installer for Windows (v1.0.05).
.DESCRIPTION
    Installs or removes BetaGuard PHP Loader DLL binaries for PHP 8.1 - 8.6 (x64 NTS and 8.3 TS).
    Compatible with PowerShell 5.1+ and PowerShell 7+. UTF-8 (without BOM).
.EXAMPLE
    irm https://raw.githubusercontent.com/betaguards/betaloader/main/install.ps1 | iex
.EXAMPLE
    .\install.ps1 -PhpBin "C:\php\php.exe" -LocalDir ".\win" -DryRun
.EXAMPLE
    .\install.ps1 -Uninstall
#>
[CmdletBinding()]
param(
    [string]$Repo = "betaguards/betaloader",
    [string]$Version = "v1.0.05",
    [string]$Branch = "main",
    [ValidateSet("releases", "raw")]
    [string]$Source = "releases",
    [string]$BaseUrl = "",
    [string]$LocalDir = "",
    [string]$PhpBin = "",
    [string]$LicensePath = "",
    [switch]$DryRun,
    [switch]$Uninstall
)

$ErrorActionPreference = "Stop"

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
} catch {
    # Ignore on platforms where TLS 1.2 is enforced by default
}

function Write-BgInfo  { param([string]$Msg) Write-Host "[INFO] $Msg" -ForegroundColor Cyan }
function Write-BgOk    { param([string]$Msg) Write-Host "[OK]   $Msg" -ForegroundColor Green }
function Write-BgWarn  { param([string]$Msg) Write-Host "[WARN] $Msg" -ForegroundColor Yellow }
function Write-BgError { param([string]$Msg) Write-Host "[ERR]  $Msg" -ForegroundColor Red }

function Get-BgBaseUrl {
    if ($BaseUrl -and $BaseUrl.Trim() -ne "") {
        return $BaseUrl.Trim().TrimEnd("/")
    }
    if (-not $Repo -or $Repo -eq "OWNER/REPO") {
        throw "GitHub repository is not configured. Pass -Repo owner/repo."
    }
    if ($Source -eq "raw") {
        return "https://raw.githubusercontent.com/$Repo/$Branch/win"
    }
    if ($Version -eq "latest") {
        return "https://github.com/$Repo/releases/latest/download"
    }
    return "https://github.com/$Repo/releases/download/$Version"
}

function Discover-BgPhpBinaries {
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $list = New-Object 'System.Collections.Generic.List[string]'

    $addBin = {
        param([string]$Candidate)
        if (-not $Candidate) { return }
        if (-not (Test-Path -LiteralPath $Candidate -PathType Leaf)) { return }
        $resolved = (Resolve-Path -LiteralPath $Candidate).Path
        if ($seen.Add($resolved)) {
            $list.Add($resolved)
        }
    }

    if ($PhpBin -and $PhpBin.Trim() -ne "") {
        & $addBin $PhpBin
        return ,$list.ToArray()
    }

    $cmd = Get-Command php.exe -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Source) { & $addBin $cmd.Source }

    $patterns = @(
        "C:\Prolocal\bin\php\*\php.exe",
        "C:\xampp\php\php.exe",
        "C:\laragon\bin\php\*\php.exe",
        "C:\wamp64\bin\php\*\php.exe",
        "C:\php*\php.exe"
    )
    foreach ($pat in $patterns) {
        $matches = Get-ChildItem -Path $pat -File -ErrorAction SilentlyContinue
        foreach ($m in $matches) {
            & $addBin $m.FullName
        }
    }

    return ,$list.ToArray()
}

function Get-BgPhpInfo {
    param([string]$ExePath)
    $code = "echo PHP_MAJOR_VERSION.'.'.PHP_MINOR_VERSION.'|'.(defined('PHP_ZTS')&&PHP_ZTS?'1':'0').'|'.ini_get('extension_dir').'|'.(php_ini_loaded_file()?:'').'|'.PHP_INT_SIZE;"
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $out = & $ExePath -r $code 2>$null
        $rc = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if ($rc -ne 0 -or -not $out) { return $null }
    $line = ($out | Where-Object { $_ -match '^\d+\.\d+\|' } | Select-Object -Last 1)
    if (-not $line) { return $null }
    $parts = $line.ToString().Trim().Split("|")
    if ($parts.Length -lt 5) { return $null }
    return [PSCustomObject]@{
        MajorMinor = $parts[0]
        IsZts      = ($parts[1] -eq "1")
        ExtDir     = $parts[2]
        IniPath    = $parts[3]
        Is64Bit    = ($parts[4] -eq "8")
    }
}

function Test-BgSha256 {
    param(
        [string]$FilePath,
        [string]$FileName,
        [string]$DownloadBaseUrl,
        [string]$TempDir
    )
    $shaFile = $null
    if ($LocalDir -and $LocalDir.Trim() -ne "") {
        $cand = Join-Path $LocalDir "$FileName.sha256"
        if (Test-Path -LiteralPath $cand -PathType Leaf) {
            $shaFile = $cand
        } else {
            return
        }
    } else {
        $tmpSha = Join-Path $TempDir "$FileName.sha256"
        try {
            Invoke-WebRequest -UseBasicParsing -Uri "$DownloadBaseUrl/$FileName.sha256" -OutFile $tmpSha -TimeoutSec 30 | Out-Null
            $shaFile = $tmpSha
        } catch {
            Write-BgWarn "Checksum file not found ($FileName.sha256); skipping verification."
            return
        }
    }

    $expected = ((Get-Content -LiteralPath $shaFile -Raw).Trim() -split '\s+')[0].ToLowerInvariant()
    $actual = (Get-FileHash -LiteralPath $FilePath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($expected -ne $actual) {
        throw "SHA-256 mismatch for $FileName (expected=$expected, actual=$actual)"
    }
    Write-BgOk "SHA-256 verified: $FileName"
}

function Build-BgIniBlock {
    param([string]$DllName)
    $lines = @(
        "; BEGIN BetaGuard Loader",
        "; BetaGuard PHP Loader (PHP-FPM / LSPHP / NTS & TS / OPcache compatible)",
        "extension=$DllName",
        "betaguard.enable=1"
    )
    if ($LicensePath -and $LicensePath.Trim() -ne "") {
        $safeLic = $LicensePath.Trim().Replace('"', '')
        $lines += "betaguard.license_path=`"$safeLic`""
    }
    $lines += "; END BetaGuard Loader"
    return ($lines -join "`r`n")
}

function Strip-BgIniBlock {
    param([string]$Text)
    $pattern = "(?ms)\r?\n?; BEGIN BetaGuard Loader\r?\n.*?; END BetaGuard Loader\r?\n?"
    return [regex]::Replace($Text, $pattern, "`r`n")
}

function Write-BgUtf8NoBom {
    param([string]$Path, [string]$Content)
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $enc)
}

$supported = @("8.1", "8.2", "8.3", "8.4", "8.5", "8.6")
$phpBins = Discover-BgPhpBinaries
if (-not $phpBins -or $phpBins.Length -eq 0) {
    Write-BgError "No PHP installations found. Pass -PhpBin <path-to-php.exe>."
    exit 1
}

$resolvedBaseUrl = ""
if (-not $Uninstall -and (-not $LocalDir -or $LocalDir.Trim() -eq "")) {
    $resolvedBaseUrl = Get-BgBaseUrl
    Write-BgInfo "Download source: $resolvedBaseUrl"
}

$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("betaguard-install-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
$processed = 0

try {
    foreach ($exe in $phpBins) {
        $info = Get-BgPhpInfo -ExePath $exe
        if (-not $info) {
            Write-BgWarn "Could not inspect PHP binary: $exe"
            continue
        }
        if ($supported -notcontains $info.MajorMinor) {
            Write-BgInfo "Skipping unsupported PHP $($info.MajorMinor): $exe"
            continue
        }
        if (-not $info.Is64Bit) {
            Write-BgWarn "Skipping 32-bit PHP $($info.MajorMinor): $exe (x64 required)"
            continue
        }

        if ($info.IsZts) {
            if ($info.MajorMinor -ne "8.3") {
                Write-BgWarn "PHP $($info.MajorMinor) ZTS (Thread-Safe) loader is not available yet (only 8.3 TS is included): $exe"
                continue
            }
            $dllName = "php_betaguard_win_8.3_ts.dll"
        } else {
            $dllName = "php_betaguard_win_$($info.MajorMinor).dll"
        }

        $extDir = $info.ExtDir
        if (-not $extDir) {
            Write-BgWarn "extension_dir is empty for $exe"
            continue
        }
        if (-not [System.IO.Path]::IsPathRooted($extDir)) {
            $extDir = Join-Path (Split-Path -Parent $exe) $extDir
        }
        $targetDll = Join-Path $extDir $dllName
        $iniPath = $info.IniPath

        if ($Uninstall) {
            if ($DryRun) {
                Write-BgInfo "[DRY-RUN] Would remove: $targetDll"
                if ($iniPath) { Write-BgInfo "[DRY-RUN] Would strip BetaGuard block from: $iniPath" }
            } else {
                if (Test-Path -LiteralPath $targetDll) {
                    Remove-Item -LiteralPath $targetDll -Force
                    Write-BgOk "Removed: $targetDll"
                }
                if ($iniPath -and (Test-Path -LiteralPath $iniPath)) {
                    $raw = [System.IO.File]::ReadAllText($iniPath)
                    if ($raw -match "; BEGIN BetaGuard Loader") {
                        $cleaned = Strip-BgIniBlock -Text $raw
                        Write-BgUtf8NoBom -Path $iniPath -Content $cleaned
                        Write-BgOk "Cleaned php.ini: $iniPath"
                    }
                }
            }
            $processed++
            continue
        }

        Write-BgInfo "PHP $($info.MajorMinor) ($(if ($info.IsZts) { 'TS' } else { 'NTS' })) found: $exe"
        if ($DryRun) {
            Write-BgInfo "[DRY-RUN] Would install $dllName -> $targetDll"
            if ($iniPath) {
                Write-BgInfo "[DRY-RUN] Would update php.ini block in: $iniPath"
            } else {
                Write-BgWarn "[DRY-RUN] No loaded php.ini found; manual configuration required."
            }
            $processed++
            continue
        }

        $stagedDll = Join-Path $tempDir $dllName
        if ($LocalDir -and $LocalDir.Trim() -ne "") {
            $srcFile = Join-Path $LocalDir $dllName
            if (-not (Test-Path -LiteralPath $srcFile -PathType Leaf)) {
                Write-BgWarn "Not found in LocalDir: $srcFile (skipping)"
                continue
            }
            Copy-Item -LiteralPath $srcFile -Destination $stagedDll -Force
        } else {
            Write-BgInfo "Downloading: $resolvedBaseUrl/$dllName"
            Invoke-WebRequest -UseBasicParsing -Uri "$resolvedBaseUrl/$dllName" -OutFile $stagedDll -TimeoutSec 60 | Out-Null
        }

        Test-BgSha256 -FilePath $stagedDll -FileName $dllName -DownloadBaseUrl $resolvedBaseUrl -TempDir $tempDir

        if (-not (Test-Path -LiteralPath $extDir)) {
            New-Item -ItemType Directory -Path $extDir -Force | Out-Null
        }
        Copy-Item -LiteralPath $stagedDll -Destination $targetDll -Force
        Write-BgOk "Copied: $targetDll"

        if ($iniPath -and (Test-Path -LiteralPath $iniPath)) {
            $raw = [System.IO.File]::ReadAllText($iniPath)
            $cleaned = (Strip-BgIniBlock -Text $raw).TrimEnd()
            $block = Build-BgIniBlock -DllName $dllName
            $updated = "$cleaned`r`n`r`n$block`r`n"
            Write-BgUtf8NoBom -Path $iniPath -Content $updated
            Write-BgOk "Updated php.ini: $iniPath"
        } else {
            Write-BgWarn "No loaded php.ini detected for $exe. Add manually: extension=$dllName"
        }

        $prevEap = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            $ver = (& $exe -r "echo extension_loaded('betaguard') && function_exists('betaguard_loader_version') ? betaguard_loader_version() : 'NO';" 2>$null | Select-Object -Last 1)
        } finally {
            $ErrorActionPreference = $prevEap
        }
        if (-not $ver -or $ver.ToString().Trim() -eq "NO") {
            Write-BgWarn "Verification warning for $exe (betaguard_loader_version() returned: $ver)"
        } else {
            Write-BgOk "Verified ($exe): betaguard $($ver.ToString().Trim())"
        }
        $processed++
    }
} finally {
    if (Test-Path -LiteralPath $tempDir) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

if ($processed -eq 0) {
    Write-BgWarn "No compatible PHP installations were processed."
    exit 1
}

if ($Uninstall) {
    Write-BgOk "BetaGuard uninstall completed ($processed installation(s) processed)."
} else {
    Write-BgOk "BetaGuard installation completed ($processed installation(s) processed). Restart IIS/Apache/PHP-CGI workers if running."
}
