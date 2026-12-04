import { readRecords, writeRecord } from '../../../app/cloud';
import { announce, bindOwner, database, records } from './database';
import type { LocalRecord } from '../domain/models';

let running: Promise<void> | undefined;
export function syncLibrary(ownerId: string): Promise<void> {
  if (running) return running;
  running = synchronize(ownerId).finally(() => {
    running = undefined;
  });
  return running;
}
async function synchronize(ownerId: string) {
  await bindOwner(ownerId);
  const before = await records();
  const cloud = new Map((await readRecords(ownerId)).map((record) => [record.key, record]));
  for (const record of before) {
    if (!record.dirty) continue;
    if (cloud.get(record.key)?.payload !== record.payload) await writeRecord(ownerId, record);
    cloud.set(record.key, { ...record, dirty: false });
  }
  const captured = new Map(before.map((record) => [record.key, record]));
  let changed = false;
  const transaction = (await database()).transaction(['records', 'snapshots'], 'readwrite');
  for (const remote of cloud.values()) {
    const current: LocalRecord | undefined = await transaction.objectStore('records').get(remote.key);
    const initial = captured.get(remote.key);
    if (current?.payload !== initial?.payload || current?.dirty !== initial?.dirty) continue;
    if (current?.payload === remote.payload && current?.dirty === remote.dirty) continue;
    changed = true;
    await transaction.objectStore('records').put(remote);
    if (remote.payload === 'null' && remote.key.startsWith('link:'))
      await transaction.objectStore('snapshots').delete(remote.key.slice(5));
  }
  await transaction.done;
  if (changed) announce();
}
