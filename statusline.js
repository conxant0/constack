#!/usr/bin/env node
const { execFileSync } = require('child_process');
const { basename } = require('path');

const RESET = '\x1b[0m', WHITE = '\x1b[97m', GREEN = '\x1b[32m', YELLOW = '\x1b[33m', RED = '\x1b[31m';
const NAVY = '26;26;46', TEAL = '13;33;55', DARK_GREEN = '26;46;26', OLIVE = '58;48;0', MAROON = '58;0;0', PURPLE = '46;26;58';

const section = (background, text) => `\x1b[48;2;${background}m${WHITE} ${text} ${RESET}`;
const levelColor = pct => (pct < 50 ? GREEN : pct <= 80 ? YELLOW : RED);
const clamp = pct => Math.min(100, Math.max(0, pct));
const short = n => (n >= 1e6 ? `${+(n / 1e6).toFixed(1)}M` : `${Math.round(n / 1000)}k`);

function modelSection(data) {
  const used = data?.context_window?.used_percentage;
  const dot = used == null ? '●' : `${levelColor(used)}●${WHITE}`;
  return section(NAVY, `${dot} ${data?.model?.display_name ?? 'Claude'}`);
}

function repoSection(data) {
  const dir = data?.workspace?.current_dir ?? data?.cwd ?? process.cwd();
  const git = (...args) => {
    try { return execFileSync('git', ['-C', dir, ...args], { stdio: ['ignore', 'pipe', 'ignore'] }).toString().trim(); } catch { return ''; }
  };
  const branch = git('branch', '--show-current');
  return section(TEAL, `📁 ${basename(git('rev-parse', '--show-toplevel') || dir)}${branch ? ` (${branch})` : ''}`);
}

function contextSection(data) {
  const { used_percentage: used, current_usage: usage, context_window_size: size } = data?.context_window ?? {};
  if (used == null) return null;
  const pct = clamp(used);
  const total = (usage?.input_tokens ?? 0) + (usage?.cache_creation_input_tokens ?? 0) + (usage?.cache_read_input_tokens ?? 0);
  return section(pct >= 80 ? MAROON : pct >= 60 ? OLIVE : DARK_GREEN, `${Math.round(pct)}%${size ? ` ${short(total)}/${short(size)}` : ''}`);
}

function rateLimitSection(data) {
  const used = data?.rate_limits?.five_hour?.used_percentage;
  if (used == null) return null;
  return section(PURPLE, `5h ${levelColor(used)}${Math.round(clamp(used))}%${WHITE}`);
}

function statusLine(input) {
  let data;
  try { data = JSON.parse(input); } catch { return 'claude'; }
  return [modelSection, repoSection, contextSection, rateLimitSection].map(render => render(data)).filter(Boolean).join(' ');
}

process.stdout.write(statusLine(require('fs').readFileSync(0, 'utf8')) + '\n');
