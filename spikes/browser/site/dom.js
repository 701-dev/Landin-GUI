// The second form: each widget node is an element, laid out and drawn by
// the browser.  The core still builds the frame and owns focus and the
// application's state; the drawing list is not used.
import { load, wire, wireDocument, follow, STOP, events } from './form.js';

const core = await load('form.wasm');
const form = document.getElementById('form');
const elements = new Map();
let last = null;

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
    element = document.createElement('label');
    element.dir = 'auto';
  }
  element.id = 'n-' + node.id;
  form.append(element);
  elements.set(node.id, element);
  return element;
}

function reconcile(nodes) {
  const seen = new Set();
  for (const node of nodes) {
    seen.add(node.id);
    const element = elementFor(node);
    if (node.role === 'button' || node.role === 'label') {
      if (element.textContent !== node.name) element.textContent = node.name;
    } else if (node.role === 'textbox') {
      const label = elements.get(node.labelledBy);
      if (label) label.htmlFor = element.id;
      if (element.value !== node.value && document.activeElement !== element) element.value = node.value;
    }
  }
  for (const [id, element] of elements) if (!seen.has(id)) { element.remove(); elements.delete(id); }
}

function redraw() {
  last = core.step(null);
  reconcile(last.nodes);
  follow(elements, last);
}

wireDocument(core, redraw);
redraw();
// Nothing of the drawing list is painted here; the count says so.
window.form = { core, frame: () => last, events, redraw, painted: { commands: 0, texts: [] } };
