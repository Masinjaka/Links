import 'fake-indexeddb/auto';
import { beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { database, readLibrary, records } from './database';
import { saveLink, saveCollection, actOnLinks, removeCollection } from './mutations';
import { importCsv, exportCsv } from './csv';

Object.defineProperty(globalThis, 'window', { value: new EventTarget(), configurable: true });
beforeEach(async () => {
  const db = await database();
  await db.clear('records');
  await db.clear('meta');
  await db.clear('snapshots');
});

test('collection rename preserves membership and uses a tombstone for mobile sync', async () => {
  await saveLink({ url: 'https://example.com', title: 'A page' });
  await saveCollection({ title: 'Reading' }, undefined, ['https://example.com']);
  const collection = (await readLibrary()).collections[0];
  await saveCollection({ title: 'Research' }, collection);
  const library = await readLibrary();
  assert.deepEqual(library.links[0].collections, ['RESEARCH']);
  assert.equal(library.collections[0].title, 'RESEARCH');
  assert.equal((await records()).find((r) => r.key === 'collection:READING')!.payload, 'null');
  await removeCollection('RESEARCH');
  assert.deepEqual((await readLibrary()).links[0].collections, []);
  assert.equal((await readLibrary()).links.length, 1);
});

test('CSV round trip is idempotent and invalid rows leave the library intact', async () => {
  const csv =
    'url,title,description,tags,is_archived\r\n"https://example.com","A ""quote""","Multi\nline","READ|ART","true"';
  const file = new File([csv], 'links.csv');
  assert.deepEqual(await importCsv(file), { imported: 1, skipped: 0 });
  assert.deepEqual(await importCsv(file), { imported: 0, skipped: 1 });
  const before = await exportCsv();
  await assert.rejects(() =>
    importCsv(new File(['url,title\nhttps://other.example,OK\njavascript:alert(1),BAD'], 'bad.csv')),
  );
  assert.equal(await exportCsv(), before);
  const bookmark = (await readLibrary()).links[0];
  assert.equal(bookmark.status, 'archived');
  assert.deepEqual(bookmark.tags, ['READ', 'ART']);
  assert.equal(bookmark.description, 'Multi\nline');
});

test('trash can be restored and permanent deletion leaves a durable cloud tombstone', async () => {
  await saveLink({ url: 'https://example.com' });
  await actOnLinks(['https://example.com'], 'trash');
  assert.equal((await readLibrary()).links[0].status, 'trashed');
  await actOnLinks(['https://example.com'], 'restore');
  assert.equal((await readLibrary()).links[0].status, 'inbox');
  await actOnLinks(['https://example.com'], 'delete');
  assert.deepEqual((await readLibrary()).links, []);
  assert.equal((await records())[0].payload, 'null');
  assert.equal((await records())[0].dirty, true);
});
