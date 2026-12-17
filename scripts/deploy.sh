#!/usr/bin/env bash
set -euo pipefail

# Reassemble the checked-in, split source archive into Vercel's static output.
mkdir -p public
cat .deploy/site-*.b64 | tr -d '\r\n' | base64 -d | tar -xz -C public

# Increase the site's typography while keeping its existing layout and palette.
# Small interface text gets a more noticeable boost for readability.
node --input-type=module <<'NODE'
import fs from 'node:fs';

const path = 'public/styles.css';
const css = fs.readFileSync(path, 'utf8');
const updated = css.replace(
  /(font-size *: *)([0-9]*[.]?[0-9]+)px/g,
  (match, property, rawSize) => {
    const size = Number(rawSize);
    const factor = size <= 13 ? 1.32 : size <= 24 ? 1.23 : 1.14;
    const nextSize = Math.round(size * factor * 10) / 10;
    return `${property}${nextSize}px`;
  }
);
fs.writeFileSync(path, updated);

// Slightly strengthen text contrast without changing the site's palette.
fs.appendFileSync(path, `

:root {
  --ink: #20382d;
  --text: #3d4c42;
  --muted: #707e73;
}
:root[data-theme="dark"] {
  --ink: #eff3e9;
  --text: #c9d4c7;
  --muted: #9dad9d;
}
`);
/* Keep the Chinese sidebar motto together on a single line. */
fs.appendFileSync(path, `

.sidebar-note p {
  white-space: nowrap;
  font-size: 19px;
  letter-spacing: 1px;
}
`);
/* Keep the brand tagline below the logo on one line. */
fs.appendFileSync(path, `

.brand {
  gap: 8px;
  padding-right: 2px;
}
.brand > span:last-child {
  min-width: 0;
  flex: 1;
}
.brand-caption {
  white-space: nowrap;
  font-size: 5.5px;
  letter-spacing: .35px;
}
`);
console.log('Brand tagline kept on one line.');
NODE

# Fail the build rather than publishing a partial site.
test -s public/index.html
test -s public/styles.css
test -s public/js/main.js
test -s public/data/xh1-l1.json
test -s public/data/xh6-l3.json

node --input-type=module <<'NODE'
import fs from 'node:fs';
let total = 0;
for (let chapter = 1; chapter <= 6; chapter++) {
  for (let level = 1; level <= 3; level++) {
    const path = `public/data/xh${chapter}-l${level}.json`;
    const value = JSON.parse(fs.readFileSync(path, 'utf8'));
    const count = Array.isArray(value) ? value.length : (value.questions?.length ?? 0);
    const expected = level === 3 ? 34 : 33;
    if (count !== expected) {
      throw new Error(`${path}: expected ${expected} questions, found ${count}`);
    }
    total += count;
  }
}
if (total !== 600) throw new Error(`Expected 600 questions, found ${total}`);
console.log(`Verified ${total} questions across 18 data files.`);
NODE

echo "Static site prepared in public/"
