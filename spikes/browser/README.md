# The browser trial

One form, a right-to-left label, a text field it names and a button,
run two ways in the browser from one Landin core:

- `site/canvas.html`: the library draws on a canvas from the drawing
  list, a parallel tree of elements carries accessibility, and a real
  input element lies over the focused field.
- `site/dom.html`: each widget is an element, drawn by the browser.

`core/form.ldn` is the core, a freestanding `wasm32` program that
rebuilds the frame on every call; its mailbox's layout is written at its
top. `site/form.js` is what both pages share.

```sh
spikes/browser/build.sh      # build the core into site/form.wasm
spikes/browser/serve.sh      # serve http://127.0.0.1:8020/canvas.html and /dom.html
spikes/browser/check.sh      # build, then check both pages in headless Chromium
```

`check.sh` takes Chromium and Node from the nixpkgs that `flake.lock`
pins and writes `evidence/results.json` and two captures of each form.
The comparison and the decision it led to are in
`roadmap/inputs/2026-12-21-browser-forms.md` and
`docs/decisions/D-36.md`.
