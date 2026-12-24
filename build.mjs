// Packs system24.css into the files T3 Code reads. Run: node build.mjs
//   system24.json         what the installer publishes
//   system24-import.json  the same theme for Settings, Appearance, Add theme
// and with shadow.css added, into shadow.json and shadow-import.json.
// With --check it changes nothing and fails when a file is out of date.
import { readFileSync, writeFileSync } from 'node:fs';

const file = name => new URL(name, import.meta.url);
const read = name => readFileSync(file(name), 'utf8').replaceAll('\r\n', '\n');
const css = read('system24.css');
// Only a background and an accent, no list of colors: that is what keeps
// T3 Code's theme editor in its simple view with an accent picker.
const theme = (name, canvas, accent, css) => ({ version: 1, name, appearance: 'dark', canvas, accent, css });
const themes = {
  system24: theme('system24', '#141414', '#bd8cda', css),
  shadow: theme('SHADOW', '#0c0c0c', '#79c7d6', css + read('shadow.css')),
};
const files = Object.fromEntries(Object.entries(themes).flatMap(([id, theme]) => [
  [id + '.json', theme],
  // The import wants an id and at least one color. The others are worked out from the
  // background and accent, and "managed" keeps the simple editor.
  [id + '-import.json', { ...theme, id, managed: true, colors: { canvas: theme.canvas, accent: theme.accent } }],
]));

for (const [name, value] of Object.entries(files)) {
  const json = JSON.stringify(value, null, 2) + '\n';
  if (!process.argv.includes('--check')) {
    writeFileSync(file(name), json);
  } else if (read(name) !== json) {
    console.error(`${name} is out of date. Run: node build.mjs`);
    process.exitCode = 1;
  }
}
