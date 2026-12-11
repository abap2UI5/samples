/*
 * Self-test of the generators and of the plain-node gates that are not
 * source scanners (checks.test.mjs holds those).
 *
 * Run:  npm run check:selftest   (node --test scripts/test/)
 */
import { test } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import { spawnSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { slugify, anchors } from '../lib/doc-anchors.mjs';
import { abapLiteral, chunkLiteral, rewriteCatalog, MAX_LINE, STATEMENT_BUDGET } from '../lib/catalog-block.mjs';

const ROOT = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', '..');

/* A bare localeCompare( ) collates in the locale of whoever runs the
 * generator, so the committed order of a generated file would depend on the
 * machine that wrote it. Every generator sorts with Intl.Collator('en')
 * instead. check-prose-names.mjs is a pulled copy whose source is abap2UI5
 * (shared-file-gate), so it is not this repository's to change. */
test('no generator sorts with a bare localeCompare( )', () => {
  const offenders = [];
  const walk = (dir) => {
    for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
      const p = path.join(dir, e.name);
      if (e.isDirectory()) { if (e.name !== 'test') walk(p); continue; }
      if (!e.name.endsWith('.mjs') || e.name === 'check-prose-names.mjs') continue;
      fs.readFileSync(p, 'utf8').split('\n').forEach((l, i) => {
        if (/\.localeCompare\(/.test(l)) offenders.push(`${path.relative(ROOT, p)}:${i + 1}`);
      });
    }
  };
  walk(path.join(ROOT, 'scripts'));
  assert.deepEqual(offenders, []);
});

/* ------------------------------------------- lib/catalog-block.mjs */

const CLASS = [
  '" @summary old',
  'CLASS z2ui5_cl_smp_app_000 DEFINITION.',
  '    CONSTANTS c_legend TYPE string VALUE `old`.',
  'ENDCLASS.',
  'CLASS z2ui5_cl_smp_app_000 IMPLEMENTATION.',
  '  METHOD get_catalog.',
  '',
  '    result = VALUE #(',
  '      ( group = `g` header = `h` sub = `s` keywords = `` intro = `` path = `src` app = `cl_old` ) ).',
  '',
  '  ENDMETHOD.',
  '',
  '  METHOD after.',
  '    result = VALUE #( ( a = 1 ) ).',
  '  ENDMETHOD.',
  'ENDCLASS.',
  '',
].join('\n');

const tile = (over) => ({ group: 'G', header: 'H', sub: 'S', keywords: 'k', intro: '', path: 'src', app: 'z2ui5_cl_smp_app_001', ...over });

/* Every backtick literal on a line, read the way ABAP reads it: `` inside is
 * one backtick, a lone one ends the literal. Returns the decoded values and
 * whether anything outside the literals is left that is not ABAP syntax. */
const literals = (line) => {
  const out = [];
  for (let i = line.indexOf('`'); i !== -1; i = line.indexOf('`', i + 1)) {
    let v = '';
    let j = i + 1;
    for (; j < line.length; j++) {
      if (line[j] === '`' && line[j + 1] === '`') { v += '`'; j++; continue; }
      if (line[j] === '`') break;
      v += line[j];
    }
    assert.ok(j < line.length, `unterminated literal in: ${line}`);
    out.push(v);
    i = j;
  }
  return out;
};

test('catalog-block: a backtick in a value is doubled, so the literal still ends where it should', () => {
  assert.equal(abapLiteral('use `_bind( )`'), 'use ``_bind( )``');
  const out = rewriteCatalog(CLASS, [
    tile({ group: 'Stage `one`', intro: 'Read `_bind( )` first.', sub: 'a ` b' }),
  ]);
  const block = out.slice(out.indexOf('result = VALUE #('), out.indexOf('  ENDMETHOD.'));
  const values = block.split('\n').flatMap(literals);
  assert.ok(values.includes('Stage `one`'), values.join(' | '));
  assert.ok(values.includes('Read `_bind( )` first.'));
  assert.ok(values.includes('a ` b'));
});

test('catalog-block: a long escaped literal is never split between the two backticks of a pair', () => {
  for (let size = 2; size <= 9; size++) {
    const escaped = abapLiteral('ab`c``d`e'.repeat(7));
    const chunks = chunkLiteral(escaped, size);
    assert.equal(chunks.join(''), escaped);
    for (const c of chunks) {
      assert.ok(c.length <= size);
      assert.equal((c.match(/`+$/) || [''])[0].length % 2, 0, `size ${size}: chunk ${c} ends inside a pair`);
    }
  }
  const out = rewriteCatalog(CLASS, [tile({ intro: `${'x'.repeat(220)}\`${'y'.repeat(300)}` })]);
  for (const line of out.split('\n')) assert.ok(line.length <= MAX_LINE, line);
  const intro = out.split('\n').filter((l) => /^ +(intro = )?`/.test(l) && !/keywords|sub =/.test(l))
    .flatMap(literals).join('');
  assert.ok(intro.includes(`${'x'.repeat(220)}\`${'y'.repeat(300)}`));
});

test('catalog-block: the block ends at the ENDMETHOD, not at the first ") )." a tile text holds', () => {
  const list = [tile({ sub: 'call meth( x( ) ). and more' }), tile({ app: 'z2ui5_cl_smp_app_002', sub: 'end ) ).' })];
  const once = rewriteCatalog(CLASS, list);
  assert.equal(rewriteCatalog(once, list), once, 'idempotent - nothing of the old block left behind');
  assert.equal(once.match(/cl_smp_app_00[12]/g).length, 2);
  assert.ok(!once.includes('cl_old'));
  assert.ok(once.includes('  METHOD after.\n    result = VALUE #( ( a = 1 ) ).\n  ENDMETHOD.'), 'the next method is untouched');
  assert.ok(once.includes('` ) ).\n\n  ENDMETHOD.'), 'the blank line before ENDMETHOD stays');
});

test('catalog-block: anything else in get_catalog( ) is refused rather than overwritten', () => {
  assert.throws(() => rewriteCatalog(CLASS.replace('\n    result = VALUE #(', '\n    DATA x TYPE i.\n    result = VALUE #('), [tile()]),
    /only the generated result = VALUE/);
  assert.throws(() => rewriteCatalog(CLASS.replace('METHOD get_catalog.', 'METHOD get_tiles.'), [tile()]),
    /no METHOD get_catalog/);
});

test('catalog-block: one statement per group, none longer than the system accepts', () => {
  // 28 kilobytes is the system's limit for one statement (abaplint parser_error "Statement too long")
  const list = [];
  for (let g = 0; g < 3; g++) {
    for (let i = 0; i < 120; i++) {
      list.push(tile({ group: `G${g}`, app: `z2ui5_cl_smp_app_${g}${String(i).padStart(3, '0')}`, keywords: 'k'.repeat(200) }));
    }
  }
  const once = rewriteCatalog(CLASS, list);
  assert.equal(rewriteCatalog(once, list), once, 'idempotent over several statements');
  const body = once.slice(once.indexOf('METHOD get_catalog.'), once.indexOf('ENDMETHOD.'));
  const statements = body.split(/\) \)\.\n/).slice(0, -1);
  assert.ok(statements.length > 3, `${statements.length} statements for 3 groups of 120 long tiles`);
  for (const s of statements) assert.ok(s.trim().replace(/\s+/g, ' ').length <= STATEMENT_BUDGET + 300, 'under the budget');
  assert.equal((body.match(/result = VALUE #\( BASE result\n/g) || []).length, statements.length - 1);
  assert.equal(once.match(/app = `cl_smp_app_\d+`/g).length, list.length, 'every tile written once');
  assert.ok(once.includes(' ) ).\n\n    result = VALUE #( BASE result\n      ( group = `G1`'), 'a new group starts a new statement');
});

/* ------------------------------------------------ downport-fixes.mjs */

/* The downport's text rewrites were `find . … -exec sed -i -e …`, which BSD
 * and macOS sed read differently (the argument after -i is a backup suffix
 * there, so every source got a `<file>-e` copy). The node version has to do
 * what GNU sed did: every *.abap under the folder, per line, nothing else
 * touched. The cx_sy_itab_line_not_found rewrite is gone: abaplint's downport
 * writes the ASSERT itself (`tableExpressionNotFound` in abap_702.jsonc). */
test('downport-fixes: strip-ws rewrites every *.abap, and nothing else', () => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'downport-fixes-'));
  fs.mkdirSync(path.join(root, 'src', 'sub'), { recursive: true });
  fs.writeFileSync(path.join(root, 'src', 'sub', 'a.clas.abap'), '  IF x. \t\n  ENDIF.  \nlast');
  fs.writeFileSync(path.join(root, 'src', 'note.md'), 'text  \n');
  const run = (...a) => spawnSync(process.execPath, [path.join(ROOT, 'scripts', 'downport-fixes.mjs'), ...a],
    { cwd: root, encoding: 'utf8' });
  const r = run('strip-ws', '.');
  assert.equal(r.status, 0, r.stderr);
  assert.equal(fs.readFileSync(path.join(root, 'src', 'sub', 'a.clas.abap'), 'utf8'), '  IF x.\n  ENDIF.\nlast');
  assert.equal(fs.readFileSync(path.join(root, 'src', 'note.md'), 'utf8'), 'text  \n');
  assert.equal(fs.readdirSync(path.join(root, 'src', 'sub')).length, 1, 'no backup file beside the source');
  assert.equal(run('syfixes', '.').status, 2, 'syfixes is gone - a usage error');
});

/* ---------------------------------------------------- lib/doc-anchors.mjs */

/* check-docs-links compares a `" @docs` URL's #anchor with the ids VitePress
 * gives the headings. It used GitHub's shape (drop non-word characters,
 * spaces to hyphens), which differs on punctuation - every case below is one
 * where it did. The expected ids are what vitepress 1.6 renders (checked
 * against all 1258 headings of abap2UI5/docs when this was ported). */
test('doc-anchors: slugify is VitePress\' (@mdit-vue/shared), not GitHub\'s', () => {
  assert.equal(slugify('A & B'), 'a-b', 'was a--b');
  assert.equal(slugify('a_b'), 'a-b', 'was a_b');
  assert.equal(slugify('a -- b --- c'), 'a-b-c', 'repeated hyphens collapse');
  assert.equal(slugify('-Lead and trail!-'), 'lead-and-trail');
  assert.equal(slugify('1. Install'), '_1-install', 'never starts with a digit');
  assert.equal(slugify('Café déjà vu'), 'cafe-deja-vu', 'accents dropped');
  assert.equal(slugify('client->_bind( )'), 'client-bind');
});

test('doc-anchors: {#id}, repeated headings, code spans, fences and frontmatter', () => {
  const page = [
    '---',
    '# not a heading: frontmatter',
    'samples: [z2ui5_cl_x]',
    '---',
    '# Title',
    '## What a Pull Brings {#frontend-branches}',
    '## Setup',
    '## Setup',
    '## Setup ##',
    '### `BINDING_ERROR` in row <n> of [the table](https://example.org/x)',
    '### `row <n> of` x',
    '```sh',
    '# a shell comment',
    '```',
    '~~~',
    '## inside a tilde fence',
    '~~~',
  ].join('\n');
  assert.deepEqual([...anchors(page)].sort(), [
    'binding-error-in-row-of-the-table', // <n> outside a code span is an HTML tag
    'row-n-of-x', //                        and inside one it is text
    'frontend-branches',
    'setup', 'setup-1', 'setup-2',
    'title',
  ].sort());
});
