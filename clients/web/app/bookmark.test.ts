import { createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import assert from 'node:assert/strict';
import { bookmarkFromUrl, recordId, webUrl } from './bookmark.ts';

test('browser bookmark matches the fixture imported by Flutter', async () => {
  const fixture = JSON.parse(
    await readFile(new URL('../../fixtures/browser-bookmark.json', import.meta.url), 'utf8'),
  );
  assert.deepEqual(bookmarkFromUrl(fixture.url, fixture.title, 1796292000456), fixture);
  assert.equal(fixture.normalizedUrl, 'https://example.com/reading?topic=design');
  assert.equal(
    await recordId('owner', 'link:' + fixture.url),
    createHash('sha256')
      .update('owner\nlink:' + fixture.url)
      .digest('hex')
      .slice(0, 32),
  );
});

test('rejects links with executable schemes and credentials', () => {
  for (const value of ['javascript:alert(1)', 'file:///tmp/example', 'https://a:b@example.com']) {
    assert.equal(webUrl(value), null);
    assert.throws(() => bookmarkFromUrl(value, ''));
  }
});
