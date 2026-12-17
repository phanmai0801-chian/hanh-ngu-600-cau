#!/usr/bin/env bash
set -euo pipefail

# Reassemble the checked-in, split source archive into Vercel's static output.
mkdir -p public
cat .deploy/site-*.b64 | tr -d '\r\n' | base64 -d | tar -xz -C public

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
