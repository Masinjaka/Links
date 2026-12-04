import test from 'node:test';
import assert from 'node:assert/strict';
import { charsetFromContentType, charsetFromMarkup, decodeBody } from './decode-body.ts';

const latin1 = (text: string) => Uint8Array.from(text, (c) => c.charCodeAt(0));

test('reads the charset from the Content-Type header', () => {
  assert.equal(charsetFromContentType('text/html; charset=ISO-8859-1'), 'windows-1252');
  assert.equal(charsetFromContentType('text/html;charset="Shift_JIS"'), 'shift_jis');
  assert.equal(charsetFromContentType('text/html; charset=nonsense'), null);
  assert.equal(charsetFromContentType('text/html'), null);
});

test('reads <meta charset> and http-equiv declarations', () => {
  assert.equal(charsetFromMarkup('<head><meta charset="windows-1252"></head>'), 'windows-1252');
  assert.equal(
    charsetFromMarkup('<meta http-equiv="Content-Type" content="text/html; charset=iso-8859-1">'),
    'windows-1252',
  );
  assert.equal(charsetFromMarkup('<title>No charset</title>'), null);
});

test('decodes windows-1252 pages instead of producing replacement characters', () => {
  const bytes = latin1('<meta charset="windows-1252"><p>Caf\xe9 \x93quoted\x94 \x85</p>');
  assert.equal(decodeBody(bytes, 'text/html'), '<meta charset="windows-1252"><p>Café “quoted” …</p>');
  assert.equal(decodeBody(latin1('R\xe9sum\xe9'), 'text/html; charset=iso-8859-1'), 'Résumé');
});

test('decodes shift_jis and prefers the header over markup', () => {
  const bytes = Uint8Array.from([0x93, 0xfa, 0x96, 0x7b]); // 日本 in Shift_JIS
  assert.equal(decodeBody(bytes, 'text/html; charset=shift_jis'), '日本');
  const utf8 = new TextEncoder().encode('<meta charset="windows-1252">é');
  assert.equal(decodeBody(utf8, 'text/html; charset=utf-8'), '<meta charset="windows-1252">é');
});

test('defaults to UTF-8 and honors a byte order mark', () => {
  assert.equal(decodeBody(new TextEncoder().encode('naïve ✓'), null), 'naïve ✓');
  const bom = Uint8Array.from([0xef, 0xbb, 0xbf, ...new TextEncoder().encode('é')]);
  assert.equal(decodeBody(bom, 'text/html; charset=windows-1252'), 'é');
});
