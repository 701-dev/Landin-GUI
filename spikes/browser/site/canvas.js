// The first form: the library draws the whole form on a canvas from the
// drawing list; a parallel tree of elements, positioned over the canvas,
// carries accessibility and pointer input, and its input element is the
// real one the browser edits and composes in.
import { load, wire, wireDocument, follow, resolvedRtl, THEME, STOP, events } from './form.js';

const core = await load('form.wasm');
const canvas = document.getElementById('canvas');
const tree = document.getElementById('tree');
const context = canvas.getContext('2d');
const scale = window.devicePixelRatio || 1;
canvas.width = 352 * scale;
canvas.height = 132 * scale;
const elements = new Map();
let last = null;

function measure(text) {
  context.font = THEME.font;
  return context.measureText(text).width;
}

// The drawing list, rasterized.  The same list would go to a software
// rasterizer or a graphics processor on another target.
const painted = { commands: 0, texts: [] };
function paint(draw) {
  context.setTransform(scale, 0, 0, scale, 0, 0);
  painted.commands = 0;
  painted.texts = [];
  for (const c of draw) {
    if (c.op === 'rect') {
      painted.commands += 1;
      context.fillStyle = THEME.colours[c.colour];
      context.fillRect(c.x, c.y, c.w, c.h);
    } else if (c.op === 'ring') {
      painted.commands += 1;
      context.strokeStyle = THEME.ring;
      context.lineWidth = 2;
      context.strokeRect(c.x + 1, c.y + 1, c.w - 2, c.h - 2);
    } else if (c.op === 'text') {
      painted.commands += 1;
      const rtl = resolvedRtl(c.text);
      context.save();
      context.beginPath();
      context.rect(c.x, c.y, c.w, c.h);
      context.clip();
      context.font = THEME.font;
      context.fillStyle = THEME.colours[c.colour];
      context.direction = rtl ? 'rtl' : 'ltr';
      painted.texts.push({ text: c.text, direction: context.direction });
      context.textBaseline = 'middle';
      context.textAlign = c.centre ? 'center' : 'start';
      const x = c.centre ? c.x + c.w / 2 : (rtl ? c.x + c.w : c.x);
      context.fillText(c.text, x, c.y + c.h / 2);
      context.restore();
    }
  }
}

function elementFor(node) {
  let element = elements.get(node.id);
  if (element) return element;
  if (node.role === 'button') {
    element = document.createElement('button');
    wire(element, STOP.button, core, redraw);
  } else if (node.role === 'textbox') {
    element = document.createElement('input');
    element.type = 'text';
    element.dir = 'auto';
    wire(element, STOP.field, core, redraw);
  } else {
    element = document.createElement('span');
    element.dir = 'auto';
    element.style.lineHeight = node.h + 'px';
  }
  element.id = 'n-' + node.id;
  tree.append(element);
  elements.set(node.id, element);
  return element;
}

// The parallel tree, made to match the frame's nodes.
function reconcile(nodes) {
  const seen = new Set();
  for (const node of nodes) {
    seen.add(node.id);
    const element = elementFor(node);
    Object.assign(element.style, { left: node.x + 'px', top: node.y + 'px', width: node.w + 'px', height: node.h + 'px' });
    if (node.role === 'button' || node.role === 'label') {
      if (element.textContent !== node.name) element.textContent = node.name;
    } else if (node.role === 'textbox') {
      element.setAttribute('aria-labelledby', 'n-' + node.labelledBy);
      if (element.value !== node.value && document.activeElement !== element) element.value = node.value;
    }
  }
  for (const [id, element] of elements) if (!seen.has(id)) { element.remove(); elements.delete(id); }
}

function redraw() {
  last = core.step(measure);
  paint(last.draw);
  reconcile(last.nodes);
  follow(elements, last);
}

wireDocument(core, redraw);
redraw();
window.form = { core, frame: () => last, events, measure, redraw, painted };
