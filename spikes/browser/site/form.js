// What both browser forms share: loading the Landin core, writing events
// into its mailbox, reading back the drawing list and the widget nodes,
// and wiring an element's events to the core.  The mailbox's layout is
// written at the top of core/form.ldn.

const INPUT_AT = 64, INPUT_ROOM = 1024, OUTPUT_AT = 1088;
// The field's room in the core, in UTF-8 bytes (value in core/form.ldn).
export const FIELD_ROOM = 256;
export const ROLE = { 1: 'button', 2: 'textbox', 3: 'label' };
export const STOP = { field: 1, button: 2 };
export const THEME = {
  colours: { 1: '#dddddd', 2: '#eeeeee', 3: '#000000', 4: '#555555', 5: '#ffffff' },
  font: '14px sans-serif',
  ring: '#3366cc',
};

const encoder = new TextEncoder(), decoder = new TextDecoder();

export async function load(url) {
  const { instance } = await WebAssembly.instantiateStreaming(fetch(url), {});
  return new Core(instance.exports);
}

export class Core {
  constructor(exports) {
    this.exports = exports;
    this.base = exports.landin_main();
    this.events = [];
    this.calls = 1;
  }
  view() { return new DataView(this.exports.memory.buffer); }
  key(code) { this.events.push([1, code]); }
  // False, and nothing queued, when the text does not fit the field.
  value(text, caret) {
    const bytes = encoder.encode(text);
    if (bytes.length > FIELD_ROOM) return false;
    this.events.push([2, bytes.length & 0xff, bytes.length >> 8, ...bytes, caret & 0xff, caret >> 8]);
    return true;
  }
  // The field's text and caret as the core last kept them.
  kept() {
    const field = this.last && this.last.nodes.find((n) => n.role === 'textbox');
    return { value: field ? field.value : '', caret: this.last ? this.last.state.caret : 0 };
  }
  composition(length) { this.events.push([3, length & 0xff, length >> 8]); }
  focus(stop) { this.events.push([4, stop]); }
  activate(stop) { this.events.push([5, stop]); }

  // One step: the queued events in, a frame out.  `measure(text, font)`
  // answers the core's requests in pixels; a host that lays out by
  // itself passes none and the core keeps its fallbacks.
  step(measure) {
    const bytes = this.events.flat();
    this.events = [];
    if (bytes.length > INPUT_ROOM) throw new Error('events overflow the mailbox');
    new Uint8Array(this.exports.memory.buffer, this.base + INPUT_AT, bytes.length).set(bytes);
    this.view().setUint32(this.base + 8, bytes.length, true);
    let frame = this.call();
    if (measure && frame.requests.length) {
      for (const r of frame.requests) {
        this.view().setUint32(this.base + 16 + r.slot * 4, Math.max(1, Math.round(measure(r.text, r.font) * 64)), true);
      }
      frame = this.call();
    }
    this.last = frame;
    return frame;
  }
  call() {
    this.calls += 1;
    if (this.exports.landin_main() !== this.base) throw new Error('mailbox moved');
    return decode(new Uint8Array(this.exports.memory.buffer, this.base + OUTPUT_AT, this.view().getUint32(this.base + 12, true)));
  }
}

export function decode(bytes) {
  const v = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  let at = 0;
  const u8 = () => v.getUint8(at++);
  const u16 = () => { const r = v.getUint16(at, true); at += 2; return r; };
  const u64 = () => { const r = v.getBigUint64(at, true); at += 8; return r.toString(16).padStart(16, '0'); };
  const str = () => { const n = u16(); const s = decoder.decode(bytes.subarray(at, at + n)); at += n; return s; };
  const box = () => ({ x: u16(), y: u16(), w: u16(), h: u16() });
  const frame = { requests: [], draw: [], nodes: [], state: null };
  while (at < bytes.length) {
    const kind = u8();
    if (kind === 1) frame.requests.push({ slot: u8(), font: u8(), text: str() });
    else if (kind === 2) frame.draw.push({ op: 'rect', ...box(), colour: u8() });
    else if (kind === 3) frame.draw.push({ op: 'text', ...box(), colour: u8(), font: u8(), centre: u8() === 1, text: str() });
    else if (kind === 4) frame.draw.push({ op: 'ring', ...box() });
    else if (kind === 5) frame.nodes.push({ id: u64(), role: ROLE[u8()], focused: (u8() & 1) === 1, ...box(), name: str(), value: str(), labelledBy: u64() });
    else if (kind === 6) frame.state = { sent: u16(), caret: u16(), composing: u16(), labelWidth: u16() };
    else throw new Error('unknown record ' + kind);
  }
  return frame;
}

// The events of one element, the same in both forms.  Tab goes to the
// core, which owns focus (D-11); the host then focuses what it names.
export function wire(element, stop, core, redraw) {
  element.addEventListener('keydown', (e) => {
    if (e.key === 'Tab') { e.preventDefault(); core.key(e.shiftKey ? 2 : 1); redraw(); }
  });
  element.addEventListener('focus', () => { if (element.dataset.syncing !== '1') { core.focus(stop); redraw(); } });
  if (stop === STOP.button) element.addEventListener('click', () => { core.activate(stop); redraw(); });
  if (stop === STOP.field) {
    // An edit that does not fit is refused: the element gets back the
    // text and caret the core kept.  Not while composing, which would
    // break the input method's session; its end is checked instead.
    let composing = false;
    const send = () => {
      if (composing) return;
      if (!core.value(element.value, element.selectionStart ?? 0)) {
        log('refused ' + element.value.length);
        const kept = core.kept();
        element.value = kept.value;
        element.setSelectionRange(kept.caret, kept.caret);
      }
      redraw();
    };
    element.addEventListener('input', send);
    // The caret moves without an input event, by arrows or a pointer.
    element.addEventListener('selectionchange', send);
    element.addEventListener('compositionstart', () => { log('compositionstart'); composing = true; core.composition(1); redraw(); });
    element.addEventListener('compositionupdate', (e) => { log('compositionupdate ' + e.data); core.composition(Math.max(1, e.data.length)); redraw(); });
    element.addEventListener('compositionend', (e) => { log('compositionend ' + e.data); composing = false; core.composition(0); send(); });
  }
}

// Tab where no widget's element has focus, as on a page just loaded, goes
// to the core as well: focus is the core's from the first key.
export function wireDocument(core, redraw) {
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Tab' && !e.defaultPrevented) { e.preventDefault(); core.key(e.shiftKey ? 2 : 1); redraw(); }
  });
}

// Focus the element of the node the core says is focused, without
// sending that focus back to the core.
export function follow(elements, frame) {
  const focused = frame.nodes.find((n) => n.focused);
  const element = focused && elements.get(focused.id);
  if (element && document.activeElement !== element) {
    element.dataset.syncing = '1';
    element.focus();
    element.dataset.syncing = '0';
  }
}

export const events = [];
export function log(what) { events.push(what); }

// The direction the browser resolves for a run, as `dir=auto` gives an
// element (Unicode's P2 and P3).  A canvas has no automatic direction, so
// the canvas form asks one hidden probe element in the page, each time.
let probe = null;
export function resolvedRtl(text) {
  if (!probe) {
    probe = document.createElement('span');
    probe.dir = 'auto';
    probe.style.cssText = 'position:absolute;visibility:hidden;white-space:pre';
    document.body.append(probe);
  }
  probe.textContent = text;
  return probe.matches(':dir(rtl)');
}
