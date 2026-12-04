import { announce, database, records } from './database';

export async function withUndo(action: () => Promise<unknown>): Promise<() => Promise<void>> {
  const before = new Map((await records()).map((record) => [record.key, record]));
  await action();
  const after = (await records()).filter((record) => record.payload !== before.get(record.key)?.payload);
  return async () => {
    const transaction = (await database()).transaction('records', 'readwrite');
    for (const change of after) {
      const current = await transaction.store.get(change.key);
      // Preserve later edits rather than replacing them with the older version.
      if (current?.payload !== change.payload) continue;
      await transaction.store.put({
        key: change.key,
        payload: before.get(change.key)?.payload || 'null',
        dirty: true,
      });
    }
    await transaction.done;
    announce();
  };
}
