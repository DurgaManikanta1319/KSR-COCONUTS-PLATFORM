import net from 'node:net';
import fs from 'node:fs';
import path from 'node:path';
import { spawn, spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const frontendDir = path.resolve(__dirname, '..');
const rootDir = path.resolve(frontendDir, '..');
const backendDir = path.join(rootDir, 'backend');
const adminDir = path.join(rootDir, 'admin');

function isPortOpen(port) {
  return new Promise((resolve) => {
    const socket = new net.Socket();
    socket.setTimeout(500);
    socket.once('connect', () => {
      socket.destroy();
      resolve(true);
    });
    socket.once('timeout', () => {
      socket.destroy();
      resolve(false);
    });
    socket.once('error', () => {
      socket.destroy();
      resolve(false);
    });
    socket.connect(port, '127.0.0.1');
  });
}

async function waitForPort(port, timeoutMs = 15000) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    if (await isPortOpen(port)) return true;
    await new Promise((r) => setTimeout(r, 300));
  }
  return false;
}

const children = [];

function cleanup() {
  for (const child of children) {
    try {
      child.kill();
    } catch {
      // ignore
    }
  }
}

process.on('SIGINT', () => {
  cleanup();
  process.exit(0);
});
process.on('SIGTERM', () => {
  cleanup();
  process.exit(0);
});

async function main() {
  if (!(await isPortOpen(4000))) {
    console.log('[KSR] Starting backend API on :4000...');
    const backendProc = spawn('npm', ['run', 'dev'], {
      cwd: backendDir,
      shell: true,
      stdio: 'ignore',
    });
    children.push(backendProc);
    await waitForPort(4000);
  }

  if (!(await isPortOpen(3001))) {
    const buildIdPath = path.join(adminDir, '.next', 'BUILD_ID');
    if (!fs.existsSync(buildIdPath)) {
      console.log('[KSR] Building admin panel...');
      spawnSync('npm', ['run', 'build'], {
        cwd: adminDir,
        shell: true,
        stdio: 'inherit',
      });
    }
    console.log('[KSR] Starting admin panel on :3001...');
    const adminProc = spawn('npm', ['run', 'start'], {
      cwd: adminDir,
      shell: true,
      stdio: 'ignore',
    });
    children.push(adminProc);
    await waitForPort(3001);
  }

  console.log('[KSR] Starting frontend on :3000 (Website: /, Admin: /admin)...');
  const frontendProc = spawn('npx', ['next', 'dev'], {
    cwd: frontendDir,
    shell: true,
    stdio: 'inherit',
  });

  frontendProc.on('exit', (code) => {
    cleanup();
    process.exit(code ?? 0);
  });
}

main();
