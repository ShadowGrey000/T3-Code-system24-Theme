// Packs system24.css into the two files T3 Code reads. Run: node build.mjs
//   system24.json         what the installer publishes
//   system24-import.json  the same theme for Settings, Appearance, Add theme
// With --check it changes nothing and fails when a file is out of date.
import { readFileSync, writeFileSync } from 'node:fs';

const file = name => new URL(name, import.meta.url);
const css = readFileSync(file('system24.css'), 'utf8').replaceAll('\r\n', '\n');
// Only a background and an accent, no list of colors: that is what keeps
// T3 Code's theme editor in its simple view with an accent picker.
const theme = { version: 1, name: 'system24', appearance: 'dark', canvas: '#141414', accent: '#bd8cda', css };
const files = {
  'system24.json': theme,
  // The import wants an id and at least one color. The others are worked out from the
  // background and accent, and "managed" keeps the simple editor.
  'system24-import.json': { ...theme, id: 'system24', managed: true, colors: { canvas: theme.canvas, accent: theme.accent } },
};

for (const [name, value] of Object.entries(files)) {
  const json = JSON.stringify(value, null, 2) + '\n';
  if (!process.argv.includes('--check')) {
    writeFileSync(file(name), json);
  } else if (readFileSync(file(name), 'utf8').replaceAll('\r\n', '\n') !== json) {
    console.error(`${name} is out of date. Run: node build.mjs`);
    process.exitCode = 1;
  }
}
