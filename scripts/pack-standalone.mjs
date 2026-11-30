/**
 * 构建 Next.js standalone 产物并打包为发布用 tar.gz。
 *
 * 用法：npm run pack:standalone
 * 产物：dist/libretv-ui-<version>-<yyyymmddHHmm>.tar.gz
 *
 * 之所以必须走这个脚本：next.config.ts 只有 DOCKER_BUILD=1 时才输出 standalone，
 * 且 standalone 目录不会自动带上 public/ 与 .next/static/，手工复制容易漏。
 */
import { spawnSync } from 'node:child_process';
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';

const require = createRequire(import.meta.url);
const root = process.cwd();
const pkg = JSON.parse(fs.readFileSync(path.join(root, 'package.json'), 'utf8'));

function run(command, args, extraEnv = {}) {
  const result = spawnSync(command, args, {
    cwd: root,
    stdio: 'inherit',
    env: { ...process.env, ...extraEnv },
  });
  if (result.status !== 0) {
    console.error(`[pack] 命令失败：${command} ${args.join(' ')}`);
    process.exit(result.status ?? 1);
  }
}

function copyDir(from, to) {
  fs.rmSync(to, { recursive: true, force: true });
  fs.mkdirSync(path.dirname(to), { recursive: true });
  fs.cpSync(from, to, { recursive: true });
}

console.log('[pack] 开始构建（DOCKER_BUILD=1，输出 standalone）');
const nextBin = require.resolve('next/dist/bin/next');
run(process.execPath, [nextBin, 'build'], { DOCKER_BUILD: '1' });

const standalone = path.join(root, '.next', 'standalone');
if (!fs.existsSync(path.join(standalone, 'server.js'))) {
  console.error('[pack] 未生成 .next/standalone/server.js，构建配置可能未生效');
  process.exit(1);
}

console.log('[pack] 复制 public/ 与 .next/static/ 到 standalone');
copyDir(path.join(root, 'public'), path.join(standalone, 'public'));
copyDir(path.join(root, '.next', 'static'), path.join(standalone, '.next', 'static'));

const now = new Date();
const pad = (n) => String(n).padStart(2, '0');
const stamp = `${now.getFullYear()}${pad(now.getMonth() + 1)}${pad(now.getDate())}-${pad(now.getHours())}${pad(now.getMinutes())}`;
const distDir = path.join(root, 'dist');
fs.mkdirSync(distDir, { recursive: true });
const name = `libretv-ui-${pkg.version}-${stamp}`;
const tarPath = path.join(distDir, `${name}.tar.gz`);

console.log(`[pack] 打包 ${name}.tar.gz`);
run('tar', ['-czf', tarPath, '-C', standalone, '.']);

const mb = (fs.statSync(tarPath).size / 1024 / 1024).toFixed(1);
console.log(`[pack] 完成：${tarPath}（${mb} MB）`);
console.log(`[pack] 发布：powershell -ExecutionPolicy Bypass -File scripts/deploy.ps1 -Tar "${tarPath}"`);
