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
/* Enlarge the homepage content shown in the user's screenshots. */
fs.appendFileSync(path, `

/* Hero introduction */
.hero-title-chinese { font-size: 19px; line-height: 1.6; }
.hero-copy > p { font-size: 14px; line-height: 1.9; }
.hero-actions .btn { font-size: 13px; }
.hero-actions .text-link { font-size: 12px; }
.hero-meta { font-size: 11px; }
.art-caption { font-size: 7.5px; }

/* Progress summary */
.stat-card > div > span { font-size: 13px; }
.stat-card strong { font-size: 28px; }
.stat-card small { font-size: 12px; }

/* Learning path and topic cards */
.section-heading .eyebrow { font-size: 9px; }
.section-heading h2 { font-size: 24px; }
.section-heading h3 { font-size: 15px; }
.section-heading > .muted { font-size: 13px; }
.section-heading .text-link { font-size: 12px; }
.course-code { font-size: 10px; }
.chinese-preview { font-size: 17px; }
.course-card h3 { font-size: 17px; line-height: 1.5; }
.course-card p { font-size: 12.5px; line-height: 1.8; }
.course-card-meta { font-size: 10.5px; }
.course-progress-label { font-size: 9.5px; }

/* Random-practice callout and footer */
.bottom-callout h3 { font-size: 13px; }
.bottom-callout p { font-size: 11.5px; }
.footer { font-size: 10px; }
.footer > span:last-child { font-size: 11px; }

/* Tablet: preserve card and button breathing room. */
@media (max-width: 1190px) and (min-width: 761px) {
  .hero-title-chinese { font-size: 17px; }
  .hero-copy > p { font-size: 13px; }
  .hero-actions .btn { font-size: 12px; }
  .hero-actions .text-link { font-size: 11px; }
  .hero-meta { font-size: 10px; }
  .stat-card > div > span { font-size: 11px; }
  .stat-card strong { font-size: 25px; }
  .stat-card small { font-size: 11px; }
  .section-heading h2 { font-size: 22px; }
  .course-code { font-size: 9.5px; }
  .chinese-preview { font-size: 15px; }
  .course-card h3 { font-size: 15px; }
  .course-card p { font-size: 11px; }
  .course-card-meta { font-size: 9.5px; }
  .course-progress-label { font-size: 8.5px; }
  .bottom-callout h3 { font-size: 12px; }
  .bottom-callout p { font-size: 10.5px; }
  .footer { font-size: 9px; }
}

/* Mobile: keep the larger type readable without squeezing two-column cards. */
@media (max-width: 760px) {
  .hero-title-chinese { font-size: 13px; letter-spacing: 2.5px; }
  .hero-copy > p { font-size: 12px; }
  .hero-actions .btn { font-size: 12px; }
  .hero-actions .text-link { font-size: 10px; }
  .hero-meta { font-size: 9px; }
  .stat-card > div > span { font-size: 8.5px; }
  .stat-card strong { font-size: 22px; }
  .stat-card small { font-size: 9px; }
  .section-heading h2 { font-size: 20px; }
  .section-heading .eyebrow { font-size: 7px; }
  .section-heading .text-link { font-size: 9px; }
  .course-code { font-size: 8px; }
  .chinese-preview { font-size: 13px; }
  .course-card h3 { font-size: 13px; }
  .course-card p { font-size: 10px; min-height: 50px; }
  .course-card-meta { font-size: 8.5px; }
  .course-progress-label { font-size: 8px; }
  .bottom-callout h3 { font-size: 11.5px; }
  .bottom-callout p { font-size: 10px; }
  .footer { font-size: 9px; }
  .footer > span:last-child { font-size: 9.5px; }
}
@media (max-width: 360px) {
  .course-card h3 { font-size: 12px; }
  .course-card p { font-size: 9.5px; }
  .course-card-meta { font-size: 8px; }
}
`);
console.log('Homepage headings, descriptions, stats, topic cards, and footer enlarged.');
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
