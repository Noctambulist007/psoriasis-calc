// cPanel / Passenger Node.js App Entry Point
const path = require('path');
const fs = require('fs');

// Ensure working directory is set to backend folder
process.chdir(__dirname);

const errorLogPath = path.join(__dirname, 'backend-error.log');

function logError(msg) {
  const formatted = `[${new Date().toISOString()}] ${msg}\n`;
  console.error(formatted);
  try {
    fs.appendFileSync(errorLogPath, formatted);
  } catch (e) {}
}

console.log('[start.js] Starting backend from:', __dirname);
console.log('[start.js] Node version:', process.version);
console.log('[start.js] PORT:', process.env.PORT || 'default (3001)');

if (!process.env.NODE_ENV) {
  process.env.NODE_ENV = 'production';
}

// Keep running when an SSH session that launched us disconnects.
process.on('SIGHUP', () => {
  console.log('[start.js] SIGHUP received (SSH disconnect). Keeping process alive.');
});

// Crash/shutdown handling (uncaughtException -> clean exit, SIGTERM -> graceful close)
// lives in dist/src/main.js so the supervisor can restart a fresh process.
try {
  require('./dist/src/main.js');
} catch (err) {
  const errMsg = err && err.stack ? err.stack : err;
  logError(`Fatal Error loading main.js: ${errMsg}`);

  // Serve the startup error on the Passenger port so it is visible in the browser,
  // instead of cPanel reporting "Process exited immediately".
  const http = require('http');
  const server = http.createServer((req, res) => {
    res.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8' });
    res.end('[Psoriasis Calc Backend Startup Failure]\n\nSee backend-error.log on the server.');
  });
  server.on('error', (listenErr) => {
    logError(`Fallback server listen error: ${listenErr}`);
    process.exit(1);
  });
  server.listen(process.env.PORT || 3001, () => {
    console.error('[start.js] Diagnostic fallback server listening');
  });
}
