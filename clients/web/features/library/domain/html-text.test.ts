import test from 'node:test';
import assert from 'node:assert/strict';
import { decodeHtmlEntities, displayParagraphs, displayText } from './html-text.ts';

test('decodes numeric, hexadecimal and named entities', () => {
  assert.equal(decodeHtmlEntities('caf&#xe9; &#233;t&eacute; l&#8217;id&eacute;e'), 'café été l’idée');
  assert.equal(
    decodeHtmlEntities('Tom &amp; Jerry &mdash; &laquo;&nbsp;oui&nbsp;&raquo;'),
    'Tom & Jerry — «\u00a0oui\u00a0»',
  );
  assert.equal(decodeHtmlEntities('&quot;quoted&quot; &apos;single&apos; &hellip;'), '"quoted" \'single\' …');
});

test('repairs double-encoded entities stored before decoding', () => {
  assert.equal(decodeHtmlEntities('It&amp;#8217;s &amp;amp; more'), 'It’s & more');
});

test('leaves unknown, invalid and plain text untouched', () => {
  assert.equal(decodeHtmlEntities('a & b, &unknown; &#xD800; &#0;'), 'a & b, &unknown; &#xD800; &#0;');
  assert.equal(decodeHtmlEntities('AT&T R&D'), 'AT&T R&D');
  assert.equal(decodeHtmlEntities(''), '');
});

test('display helpers collapse whitespace and keep paragraphs', () => {
  assert.equal(displayText('  Hello\n\t world&nbsp;&nbsp;again '), 'Hello world again');
  assert.equal(displayText(null), '');
  assert.equal(displayParagraphs('One  line\r\n\r\n\r\n\r\nTwo &amp; three  '), 'One line\n\nTwo & three');
});
