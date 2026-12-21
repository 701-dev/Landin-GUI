// The browser trial's checks: both forms in headless Chromium, driven
// over the DevTools protocol, with what each check saw written to
// evidence/results.json.  check.sh runs it with the pinned Chromium.
//
//     node spikes/browser/check.mjs CHROMIUM
//
// A check here is what the browser itself reports: the accessibility
// tree a screen reader is given, the composition events an input method
// causes, caret offsets and text measurements.  No screen reader and no
// real input method runs.
import fs from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import zlib from 'node:zlib';
import { spawn } from 'node:child_process';

const here = path.dirname(new URL(import.meta.url).pathname);
const site = path.join(here, 'site');
const chromium = process.argv[2] || 'chromium';
const MIXED = 'abc שלום def';
const types = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm' };

const server = http.createServer((request, response) => {
  const file = path.join(site, path.normalize(new URL(request.url, 'http://x').pathname));
  if (!file.startsWith(site) || !fs.existsSync(file)) { response.writeHead(404).end(); return; }
  response.writeHead(200, { 'content-type': types[path.extname(file)] || 'application/octet-stream' });
  response.end(fs.readFileSync(file));
});
await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
const origin = `http://127.0.0.1:${server.address().port}`;

const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'browser-trial-'));
const browser = spawn(chromium, ['--headless=new', '--no-first-run', '--no-default-browser-check',
  '--force-renderer-accessibility', '--remote-debugging-port=0', `--user-data-dir=${profile}`,
  '--window-size=800,600', 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
let stderr = '';
browser.stderr.on('data', (d) => { stderr += d; });

async function devtoolsPort() {
  for (let i = 0; i < 300; i++) {
    const file = path.join(profile, 'DevToolsActivePort');
    if (fs.existsSync(file)) { const [port] = fs.readFileSync(file, 'utf8').split('\n'); if (port) return port; }
    await new Promise((r) => setTimeout(r, 100));
  }
  throw new Error('Chromium did not start:\n' + stderr);
}

// A blank tab, then the page: the error hook is in place before the page's
// first script, and the caller waits for the page it asked for.
async function page(url) {
  const port = await devtoolsPort();
  const target = await (await fetch(`http://127.0.0.1:${port}/json/new?about:blank`, { method: 'PUT' })).json();
  const socket = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = reject; });
  let next = 0;
  const waiting = new Map();
  socket.onmessage = (m) => {
    const message = JSON.parse(m.data);
    if (message.id && waiting.has(message.id)) {
      const { resolve, reject } = waiting.get(message.id);
      waiting.delete(message.id);
      if (message.error) reject(new Error(JSON.stringify(message.error))); else resolve(message.result);
    }
  };
  const send = (method, params = {}) => new Promise((resolve, reject) => {
    const id = ++next;
    waiting.set(id, { resolve, reject });
    socket.send(JSON.stringify({ id, method, params }));
  });
  const evaluate = async (expression) => {
    const r = await send('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
    if (r.exceptionDetails) throw new Error(expression + ': ' + JSON.stringify(r.exceptionDetails));
    return r.result.value;
  };
  await send('Page.enable');
  // Each tab behaves as the focused one, so that its first key is not lost.
  await send('Page.bringToFront');
  await send('Emulation.setFocusEmulationEnabled', { enabled: true });
  await send('Page.addScriptToEvaluateOnNewDocument', { source: "window.errors = []; addEventListener('error', (e) => errors.push(String(e.message)));" });
  await send('Page.navigate', { url });
  await evaluate(`new Promise((resolve, reject) => { const until = Date.now() + 10000;
    const t = () => (location.href === ${JSON.stringify(url)} && window.form) ? resolve() : Date.now() > until ? reject(new Error('page not ready')) : setTimeout(t, 20); t(); })`);
  // Closing ends the tab itself, so that no earlier tab keeps the focus.
  const close = async () => { socket.close(); await fetch(`http://127.0.0.1:${port}/json/close/${target.id}`); };
  return { send, evaluate, close };
}

// The accessibility tree once it holds the named field and button, within
// five seconds; otherwise the run fails with what the tree held.
async function axReady(p, what) {
  const until = Date.now() + 5000;
  for (;;) {
    const summary = axSummary((await p.send('Accessibility.getFullAXTree')).nodes);
    const named = (role, name) => summary.some((n) => n.role === role && n.name === name);
    if (named('textbox', 'שם מלא (Full name)') && named('button', 'Send')) return summary;
    if (Date.now() > until) throw new Error(`${what}: no named textbox and button in ${JSON.stringify(summary)}`);
    await new Promise((r) => setTimeout(r, 100));
  }
}

const key = async (p, name, code, vk, modifiers = 0) => {
  const text = name === 'Enter' ? '\r' : undefined;
  await p.send('Input.dispatchKeyEvent', { type: 'keyDown', key: name, code, windowsVirtualKeyCode: vk, modifiers, text });
  await p.send('Input.dispatchKeyEvent', { type: 'keyUp', key: name, code, windowsVirtualKeyCode: vk, modifiers });
};
const settle = (p) => p.evaluate('new Promise((r) => requestAnimationFrame(() => setTimeout(r, 30)))');

function axSummary(nodes) {
  return nodes.filter((n) => !n.ignored && n.role && !['RootWebArea', 'generic', 'none', 'InlineTextBox'].includes(n.role.value))
    .map((n) => ({ role: n.role.value, name: n.name ? n.name.value : '', value: n.value ? n.value.value : undefined,
      focused: (n.properties || []).some((p) => p.name === 'focused' && p.value.value) || undefined }));
}

async function check(form) {
  const p = await page(`${origin}/${form}.html`);
  const result = { form };
  await p.send('Accessibility.enable');
  result.axInitial = await axReady(p, form + ' before input');

  // Keys alone: Tab to the field.
  await key(p, 'Tab', 'Tab', 9);
  await settle(p);
  result.afterTab = await p.evaluate(`({ active: document.activeElement.tagName,
    coreFocus: (window.form.frame().nodes.find((n) => n.focused) || {}).role || null })`);

  // An input method composing in the field.
  await p.send('Input.imeSetComposition', { text: 'にほ', selectionStart: 2, selectionEnd: 2 });
  await settle(p);
  result.composing = await p.evaluate(`({ value: document.activeElement.value,
    coreComposing: window.form.frame().state.composing, events: [...window.form.events] })`);
  await p.send('Input.insertText', { text: '日本' });
  await settle(p);
  result.composed = await p.evaluate(`({ value: document.activeElement.value,
    coreValue: window.form.frame().nodes.find((n) => n.role === 'textbox').value,
    coreComposing: window.form.frame().state.composing, events: [...window.form.events] })`);

  // Mixed-direction text and the caret, moved by keys.
  await p.evaluate('document.activeElement.select()');
  await p.send('Input.insertText', { text: MIXED });
  await settle(p);
  await key(p, 'Home', 'Home', 36);
  const carets = [];
  for (let i = 0; i <= MIXED.length; i++) {
    await settle(p);
    carets.push(await p.evaluate('[document.activeElement.selectionStart, window.form.frame().state.caret]'));
    await key(p, 'ArrowRight', 'ArrowRight', 39);
  }
  result.caretByArrows = { element: carets.map((c) => c[0]), core: carets.map((c) => c[1]) };
  result.axTyped = await axReady(p, form + ' after typing');

  // A pointer placing the caret: a click at each pixel column of the field's text.
  result.caretByPointer = await p.evaluate(`(() => {
    const input = [...document.querySelectorAll('input')][0];
    const r = input.getBoundingClientRect();
    return { left: r.left, top: r.top, height: r.height };
  })()`);
  const hits = [];
  for (let x = 6; x <= 110; x += 4) {
    const { left, top, height } = result.caretByPointer;
    await p.send('Input.dispatchMouseEvent', { type: 'mousePressed', x: left + x, y: top + height / 2, button: 'left', clickCount: 1 });
    await p.send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: left + x, y: top + height / 2, button: 'left', clickCount: 1 });
    await settle(p);
    hits.push([x, await p.evaluate('document.activeElement.selectionStart')]);
  }
  result.caretByPointer.hits = hits;

  // Measuring: the canvas's advance of each logical prefix against where
  // the browser's own layout puts the caret at that offset.
  result.measure = await p.evaluate(`(() => {
    const text = ${JSON.stringify(MIXED)};
    const context = document.createElement('canvas').getContext('2d');
    context.font = '14px sans-serif';
    const span = document.createElement('span');
    span.style.font = '14px sans-serif';
    span.style.whiteSpace = 'pre';
    span.dir = 'ltr';
    span.textContent = text;
    document.body.append(span);
    const left = span.getBoundingClientRect().left;
    const rows = [];
    for (let i = 0; i <= text.length; i++) {
      const range = document.createRange();
      range.setStart(span.firstChild, i);
      range.collapse(true);
      const rect = range.getClientRects()[0] || range.getBoundingClientRect();
      rows.push({ offset: i, layout: +(rect.left - left).toFixed(2), canvasPrefix: +context.measureText(text.slice(0, i)).width.toFixed(2) });
    }
    const whole = { layout: +span.getBoundingClientRect().width.toFixed(2), canvas: +context.measureText(text).width.toFixed(2) };
    span.remove();
    return { text, whole, rows, disagree: rows.filter((r) => Math.abs(r.layout - r.canvasPrefix) > 1).map((r) => r.offset) };
  })()`);

  // The field's room, 256 bytes of UTF-8: an edit past it is refused
  // whole, in the element and in the core; one that just fits is kept.
  const field = `(() => { const i = document.querySelector('input'); return { element: i.value, core: window.form.frame().nodes.find((n) => n.role === 'textbox').value, errors: [...window.errors] }; })()`;
  const replace = async (text) => { await p.evaluate('document.activeElement.select()'); await p.send('Input.insertText', { text }); await settle(p); return p.evaluate(field); };
  const summary = (r) => ({ elementLength: r.element.length, coreLength: r.core.length, same: r.element === r.core,
    endsWith: r.core.slice(-1), replacement: r.core.includes('\uFFFD'), errors: r.errors });
  result.room = {
    over255PlusHebrew: summary(await replace('a'.repeat(255) + 'ש')),
    paste1020: summary(await replace('a'.repeat(1020))),
    exactly256: summary(await replace('a'.repeat(254) + 'ש')),
  };

  // A run whose first character is an Arabic-Indic digit, weak and not
  // strong: the browser resolves it left to right, focused and drawn.
  await replace('\u0661abc');
  result.direction = { text: '\u0661abc', inputRtl: await p.evaluate("document.querySelector('input').matches(':dir(rtl)')") };

  // The button, by keys; the field, unfocused, is then drawn by the form.
  await key(p, 'Tab', 'Tab', 9);
  await settle(p);
  result.direction.painted = await p.evaluate("(window.form.painted.texts.find((t) => t.text === '\u0661abc') || {}).direction || null");
  await key(p, 'Enter', 'Enter', 13);
  await settle(p);
  result.button = await p.evaluate(`({ active: document.activeElement.tagName, sent: window.form.frame().state.sent,
    coreFocus: (window.form.frame().nodes.find((n) => n.focused) || {}).role || null })`);

  // What of the frame each form uses, and how many core calls it took.
  result.frame = await p.evaluate(`(() => { const f = window.form.frame();
    return { drawCommands: f.draw.length, nodes: f.nodes.length, requests: f.requests.length,
      paintedCommands: window.form.painted.commands, labelWidth: f.state.labelWidth, calls: window.form.core.calls }; })()`);

  // The mixed text again, then the field without focus, its text drawn
  // by the form itself, and with focus, drawn by the input element.
  await key(p, 'Tab', 'Tab', 9, 8);
  await settle(p);
  await replace(MIXED);
  await key(p, 'Tab', 'Tab', 9);
  await settle(p);
  const blurred = await p.send('Page.captureScreenshot', { format: 'png', clip: { x: 0, y: 0, width: 400, height: 180, scale: 1 } });
  fs.writeFileSync(path.join(here, 'evidence', `${form}-button-focused.png`), Buffer.from(blurred.data, 'base64'));
  await key(p, 'Tab', 'Tab', 9, 8);
  await settle(p);
  const shot = await p.send('Page.captureScreenshot', { format: 'png', clip: { x: 0, y: 0, width: 400, height: 180, scale: 1 } });
  fs.writeFileSync(path.join(here, 'evidence', `${form}-field-focused.png`), Buffer.from(shot.data, 'base64'));
  await p.close();
  return result;
}

// The form by keys alone, in a page of its own: no pointer event at all.
async function keysOnly(form) {
  const p = await page(`${origin}/${form}.html`);
  // Input sent before the page's first frame is shown can be dropped.
  await settle(p);
  await settle(p);
  const steps = [];
  const look = async (what) => { await settle(p); steps.push({ after: what, ...(await p.evaluate(`({ active: document.activeElement.tagName,
    coreFocus: (window.form.frame().nodes.find((n) => n.focused) || {}).role || null,
    value: window.form.frame().nodes.find((n) => n.role === 'textbox').value, sent: window.form.frame().state.sent })`)) }); };
  await key(p, 'Tab', 'Tab', 9); await look('Tab');
  await p.send('Input.insertText', { text: 'שלום abc' }); await look('typing');
  await key(p, 'Tab', 'Tab', 9); await look('Tab');
  await key(p, 'Enter', 'Enter', 13); await look('Enter');
  await key(p, 'Tab', 'Tab', 9); await look('Tab');
  await key(p, 'Tab', 'Tab', 9, 8); await look('Shift+Tab');
  await key(p, ' ', 'Space', 32); await look('Space');
  await p.close();
  // The run is the evidence only if every step did what keys should do.
  const expect = ['textbox', 'textbox', 'button', 'button', 'textbox', 'button', 'button'];
  const sent = [0, 0, 0, 1, 1, 1, 2];
  steps.forEach((s, i) => { if (s.coreFocus !== expect[i] || s.sent !== sent[i]) throw new Error(`${form} keys only, step ${i} (${s.after}): ${JSON.stringify(s)}`); });
  return steps;
}

function sizes(files) {
  const bytes = files.map((f) => fs.readFileSync(path.join(site, f)));
  const raw = bytes.reduce((a, b) => a + b.length, 0);
  const gzip = bytes.reduce((a, b) => a + zlib.gzipSync(b, { level: 9 }).length, 0);
  return { files, raw, gzip, each: Object.fromEntries(files.map((f, i) => [f, bytes[i].length])) };
}

fs.mkdirSync(path.join(here, 'evidence'), { recursive: true });
let results;
try {
  const version = await (await fetch(`http://127.0.0.1:${await devtoolsPort()}/json/version`)).json();
  results = {
    browser: version.Browser,
    canvas: await check('canvas'),
    dom: await check('dom'),
    keysOnly: { canvas: await keysOnly('canvas'), dom: await keysOnly('dom') },
    size: {
      canvas: sizes(['canvas.html', 'canvas.js', 'form.js', 'form.wasm']),
      dom: sizes(['dom.html', 'dom.js', 'form.js', 'form.wasm']),
    },
  };
} finally {
  browser.kill();
  server.close();
}
fs.writeFileSync(path.join(here, 'evidence', 'results.json'), JSON.stringify(results, null, 1) + '\n');
console.log(JSON.stringify(results, null, 1));
