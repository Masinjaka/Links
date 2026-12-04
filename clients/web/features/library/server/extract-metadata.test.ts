import test from 'node:test';
import assert from 'node:assert/strict';
import { extractMetadata } from './extract-metadata.ts';

const page = new URL('https://example.com/articles/one');

test('prefers Open Graph values and decodes entities once or twice encoded', () => {
  const result = extractMetadata(
    `<html><head><title>Fallback</title>
      <meta property="og:title" content="L&#8217;&eacute;t&eacute; &amp;amp; co">
      <meta property="og:description" content="  Caf&#xe9;
        au   lait &amp;#8212; d&eacute;lices ">
      <meta property="og:image" content="/img/cover.jpg?a=1&amp;b=2">
    </head><body><p>Body</p></body></html>`,
    page,
  );
  assert.equal(result.title, 'L’été & co');
  assert.equal(result.description, 'Café au lait — délices');
  assert.equal(result.image, 'https://example.com/img/cover.jpg?a=1&b=2');
  assert.equal(result.video, null);
});

test('falls back to meta description, then twitter tags', () => {
  const named = extractMetadata('<meta name="description" content="Plain"><title> A\n title </title>', page);
  assert.equal(named.description, 'Plain');
  assert.equal(named.title, 'A title');
  const twitter = extractMetadata(
    `<meta name="twitter:title" content="Tweet title">
     <meta name="twitter:description" content="Tweet &quot;text&quot;">
     <meta name="twitter:image" content="https://cdn.example.com/t.png">`,
    page,
  );
  assert.equal(twitter.title, 'Tweet title');
  assert.equal(twitter.description, 'Tweet "text"');
  assert.equal(twitter.image, 'https://cdn.example.com/t.png');
});

test('ignores empty values and exposes og:video addresses', () => {
  const result = extractMetadata(
    `<meta property="og:description" content="  ">
     <meta name="description" content="Second choice">
     <meta property="og:video" content="javascript:alert(1)">
     <meta property="og:video:secure_url" content="https://cdn.example.com/clip.mp4">`,
    page,
  );
  assert.equal(result.description, 'Second choice');
  assert.equal(result.video, 'https://cdn.example.com/clip.mp4');
});

test('extracts readable text without scripts or navigation', () => {
  const result = extractMetadata(
    '<body><nav>Menu</nav><article><h1>Head</h1><p>First<br>line</p><script>x()</script></article></body>',
    page,
  );
  assert.equal(result.text, 'Head\n\nFirst\nline');
});
