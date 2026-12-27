'use strict';

const fs = require('fs');
const path = require('path');
const Module = require('module');

const BGF1_MAGIC = Buffer.from([0x42, 0x47, 0x46, 0x31, 0x02, 0x00]);
const MAX_MAGIC_SCAN = 1024;
const MAX_PARENT_LEVELS = 4;

function selectBinary() {
  const key = `${process.platform}-${process.arch}`;
  const map = {
    'win32-x64': 'betaguard_node_win_x64.node',
    'linux-x64': 'betaguard_node_lin_x64.node',
    'linux-arm64': 'betaguard_node_lin_arm64.node',
  };
  const file = map[key];
  if (!file) {
    throw new Error(`BetaGuard Node Loader: unsupported platform/arch (${key})`);
  }
  const full = path.join(__dirname, 'bin', file);
  if (!fs.existsSync(full)) {
    throw new Error(`BetaGuard Node Loader binary missing: ${full}`);
  }
  return full;
}

const native = require(selectBinary());

function hasBgf1Magic(filePath) {
  let fd;
  try {
    fd = fs.openSync(filePath, 'r');
    const buf = Buffer.alloc(MAX_MAGIC_SCAN);
    const n = fs.readSync(fd, buf, 0, MAX_MAGIC_SCAN, 0);
    return buf.subarray(0, n).indexOf(BGF1_MAGIC) !== -1;
  } catch (_) {
    return false;
  } finally {
    if (fd !== undefined) {
      try { fs.closeSync(fd); } catch (_) {}
    }
  }
}

function resolveLicensePath(scriptPath, explicitPath) {
  if (explicitPath && fs.existsSync(explicitPath)) return explicitPath;
  if (process.env.BETAGUARD_LICENSE && fs.existsSync(process.env.BETAGUARD_LICENSE)) {
    return process.env.BETAGUARD_LICENSE;
  }
  if (!scriptPath) return '';
  let dir = path.dirname(path.resolve(scriptPath));
  for (let i = 0; i < MAX_PARENT_LEVELS; i += 1) {
    const candidate = path.join(dir, 'betaguard.lic');
    if (fs.existsSync(candidate)) return candidate;
    const parent = path.dirname(dir);
    if (parent === dir) break;
    dir = parent;
  }
  return '';
}

function installHook(options) {
  const opts = options || {};
  const origJs = Module._extensions['.js'];
  function bgLoaderHook(mod, filename) {
    if (!hasBgf1Magic(filename)) {
      return origJs(mod, filename);
    }
    const domain = opts.domain || process.env.BETAGUARD_DOMAIN || '';
    const ip = opts.ip || process.env.BETAGUARD_IP || '';
    const licPath = resolveLicensePath(filename, opts.licensePath || '');
    const code = native.decryptFile(filename, domain, ip, licPath);
    return mod._compile(code, filename);
  }
  Module._extensions['.js'] = bgLoaderHook;
  Module._extensions['.cjs'] = bgLoaderHook;
}

installHook();

function version() {
  return native.loaderVersion();
}

function licenseInfo(licPath, domain, ip) {
  const resolved = resolveLicensePath(process.argv[1] || process.cwd(), licPath || '');
  return native.verifyLicense(
    resolved,
    domain || process.env.BETAGUARD_DOMAIN || '',
    ip || process.env.BETAGUARD_IP || ''
  );
}

function expressLicenseGuard(options) {
  const opts = options || {};
  return function betaguardMiddleware(req, res, next) {
    const host = String((req.headers && req.headers.host) || req.hostname || '').split(':')[0];
    const ip = String(req.ip || (req.socket && req.socket.remoteAddress) || '');
    const lic = licenseInfo(opts.licensePath, host, ip);
    if (!lic.verified) {
      return res.status(403).json({
        ok: false,
        error: lic.error || 'BG_ERR_3001',
        message: 'BetaGuard license verification failed',
      });
    }
    req.betaguardLicense = lic;
    return next();
  };
}

module.exports = {
  version,
  licenseInfo,
  expressLicenseGuard,
  installHook,
};

