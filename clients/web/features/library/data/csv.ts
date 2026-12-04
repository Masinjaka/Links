import Papa from 'papaparse';
import { bookmarkFromUrl } from '../../../app/bookmark';
import { commit, readLibrary } from './database';
import { linkKey } from './mutations';

export function download(name: string, text: string, type = 'text/csv;charset=utf-8') {
  const url = URL.createObjectURL(new Blob([text], { type }));
  const anchor = Object.assign(document.createElement('a'), { href: url, download: name });
  anchor.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}
export async function exportCsv() {
  const { links } = await readLibrary();
  const escape = (value: string) => '"' + value.replaceAll('"', '""') + '"';
  return [
    'url,title,description,tags,is_archived',
    ...links.map((link) =>
      [link.url, link.title, link.description, link.tags.join('|'), String(link.isArchived)]
        .map(escape)
        .join(','),
    ),
  ].join('\n');
}
export async function importCsv(file: File) {
  if (file.size > 20 * 1024 * 1024) throw new Error('Choose a CSV file smaller than 20 MB.');
  const parsed = Papa.parse<string[]>((await file.text()).replace(/^\uFEFF/, ''), {
    skipEmptyLines: 'greedy',
  });
  if (parsed.errors.length) throw new Error('The CSV is malformed. No links were imported.');
  const [headers, ...rows] = parsed.data;
  if (!headers?.includes('url') || new Set(headers).size !== headers.length)
    throw new Error('The CSV needs a url column.');
  const prepared = rows.map((row) => {
    if (row.length !== headers.length) throw new Error('The CSV contains an invalid row.');
    const get = (key: string) => row[headers.indexOf(key)] || '';
    const archived = get('is_archived').toLowerCase();
    if (archived && !['true', 'false'].includes(archived)) throw new Error('Invalid archive value.');
    const bookmark = bookmarkFromUrl(get('url'), get('title'));
    bookmark.description = get('description');
    bookmark.tags = [
      ...new Set(
        get('tags')
          .split('|')
          .map((t) => t.trim().toUpperCase())
          .filter(Boolean),
      ),
    ];
    bookmark.isArchived = archived === 'true';
    bookmark.status = bookmark.isArchived ? 'archived' : bookmark.tags.length ? 'active' : 'inbox';
    bookmark.archivedAt = bookmark.isArchived ? Date.now() : null;
    bookmark.metadataStatus = 'completed';
    return bookmark;
  });
  const { links } = await readLibrary();
  const known = new Set(links.map((l) => l.normalizedUrl || bookmarkFromUrl(l.url, '').normalizedUrl));
  const changes = [];
  for (const link of prepared) {
    if (known.has(link.normalizedUrl)) continue;
    known.add(link.normalizedUrl);
    changes.push({ key: linkKey(link), payload: JSON.stringify(link) });
  }
  await commit(changes);
  return { imported: changes.length, skipped: prepared.length - changes.length };
}
