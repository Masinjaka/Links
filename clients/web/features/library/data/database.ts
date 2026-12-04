import { openDB, type DBSchema, type IDBPDatabase } from 'idb';
import type { Library, LocalRecord } from '../domain/models';

interface RohyDatabase extends DBSchema {
  records: { key: string; value: LocalRecord };
  meta: { key: string; value: string };
  snapshots: { key: string; value: string };
}
let connection: Promise<IDBPDatabase<RohyDatabase>> | undefined;
export const database = () =>
  (connection ??= openDB<RohyDatabase>('rohy-library', 2, {
    upgrade(db) {
      if (!db.objectStoreNames.contains('records')) db.createObjectStore('records', { keyPath: 'key' });
      if (!db.objectStoreNames.contains('meta')) db.createObjectStore('meta');
      if (!db.objectStoreNames.contains('snapshots')) db.createObjectStore('snapshots');
    },
  }));
export const announce = () => window.dispatchEvent(new Event('rohy:changed'));
export async function records(): Promise<LocalRecord[]> {
  return (await database()).getAll('records');
}
export async function owner(): Promise<string | undefined> {
  return (await database()).get('meta', 'owner');
}
export async function bindOwner(id: string) {
  const db = await database();
  const transaction = db.transaction('meta', 'readwrite');
  const existing = await transaction.store.get('owner');
  if (existing && existing !== id)
    throw new Error('This local library belongs to another account. Sign in with the original account.');
  await transaction.store.put(id, 'owner');
  await transaction.done;
}
export async function commit(changes: Array<{ key: string; payload: string }>) {
  const db = await database();
  const transaction = db.transaction(['records', 'snapshots', 'meta'], 'readwrite');
  for (const change of changes) {
    await transaction.objectStore('records').put({ ...change, dirty: true });
    if (change.payload === 'null' && change.key.startsWith('link:')) {
      await transaction.objectStore('snapshots').delete(change.key.slice(5));
      await transaction.objectStore('meta').delete(videoKey(change.key.slice(5)));
    }
  }
  await transaction.done;
  announce();
}
export async function readLibrary(): Promise<Library> {
  const library: Library = { links: [], collections: [], preferences: {}, offlineUrls: [] };
  for (const record of await records()) {
    if (record.payload === 'null') continue;
    const value = JSON.parse(record.payload);
    if (record.key.startsWith('link:')) library.links.push(value);
    if (record.key.startsWith('collection:')) library.collections.push(value);
    if (record.key.startsWith('preference:')) library.preferences[record.key.slice(11)] = value;
  }
  library.offlineUrls = (await (await database()).getAllKeys('snapshots')).map(String);
  return library;
}
export async function saveSnapshot(url: string, text: string) {
  await (await database()).put('snapshots', text, url);
  announce();
}
export async function readSnapshot(url: string): Promise<string | undefined> {
  return (await database()).get('snapshots', url);
}
export async function removeSnapshot(url: string) {
  await (await database()).delete('snapshots', url);
  announce();
}
// The page's og:video address is a local preview cache: the shared sync payload
// (Drift Link JSON) has no field for it, so it is not uploaded.
const videoKey = (url: string) => 'video:' + url;
export async function saveVideoHint(url: string, video: string | null | undefined) {
  const db = await database();
  if (video) await db.put('meta', video, videoKey(url));
  else await db.delete('meta', videoKey(url));
}
export async function readVideoHint(url: string): Promise<string | undefined> {
  return (await database()).get('meta', videoKey(url));
}
export async function eraseLibrary() {
  await (await database()).clear('snapshots');
  await commit(
    (await records())
      .filter((r) => !r.key.startsWith('preference:'))
      .map((record) => ({ key: record.key, payload: 'null' })),
  );
}
