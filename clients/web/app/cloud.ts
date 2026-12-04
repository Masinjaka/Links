import { Account, AppwriteException, Client, ID, Permission, Query, Role, TablesDB } from 'appwrite';
import { recordId } from './bookmark';
import type { LocalRecord } from '../features/library/domain/models';

const endpoint = process.env.NEXT_PUBLIC_APPWRITE_URL || 'https://fra.cloud.appwrite.io/v1';
const project = process.env.NEXT_PUBLIC_APPWRITE_PROJECT_ID || '6b10448c000435bfc01e';
const databaseId = process.env.NEXT_PUBLIC_APPWRITE_DB_ID || '6b1048b80005928fe0de';
const tableId = process.env.NEXT_PUBLIC_APPWRITE_SYNC_TABLE_ID || 'sync_records';
const client = new Client().setEndpoint(endpoint).setProject(project);
const account = new Account(client);
const tables = new TablesDB(client);
export type User = Awaited<ReturnType<typeof account.get>>;

export const requestCode = async (email: string) =>
  (await account.createEmailToken({ userId: ID.unique(), email })).userId;
export const finishSignIn = (userId: string, secret: string) => account.createSession({ userId, secret });
export const signOut = () => account.deleteSession({ sessionId: 'current' });
export async function currentUser(): Promise<User | null> {
  try {
    return await account.get();
  } catch (error) {
    if (error instanceof AppwriteException && error.code === 401) return null;
    throw error;
  }
}
export async function readRecords(ownerId: string): Promise<LocalRecord[]> {
  const records: LocalRecord[] = [];
  let cursor: string | undefined;
  for (;;) {
    const { rows } = await tables.listRows({
      databaseId,
      tableId,
      queries: [
        Query.equal('ownerId', ownerId),
        Query.orderAsc('$id'),
        Query.limit(100),
        ...(cursor ? [Query.cursorAfter(cursor)] : []),
      ],
    });
    for (const row of rows) {
      if (typeof row.entityKey !== 'string' || typeof row.payload !== 'string')
        throw new Error('Invalid cloud record.');
      records.push({ key: row.entityKey, payload: row.payload, dirty: false });
    }
    if (rows.length < 100) return records;
    cursor = rows.at(-1)!.$id;
  }
}
export async function writeRecord(ownerId: string, record: LocalRecord) {
  const role = Role.user(ownerId, 'verified');
  await tables.upsertRow({
    databaseId,
    tableId,
    rowId: await recordId(ownerId, record.key),
    data: { ownerId, entityKey: record.key, payload: record.payload },
    permissions: [Permission.read(role), Permission.update(role), Permission.delete(role)],
  });
}
