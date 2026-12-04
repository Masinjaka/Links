import type { Bookmark } from '../features/library/domain/models.ts';
const trackingKeys = new Set(['fbclid', 'gclid', 'dclid', 'msclkid', 'mc_cid', 'mc_eid']);

export function webUrl(value: unknown): URL | null {
  try {
    if (typeof value !== 'string') return null;
    const parsed = new URL(value);
    if (['http:', 'https:'].includes(parsed.protocol) && !parsed.username && !parsed.password) {
      return parsed;
    }
  } catch {}
  return null;
}

export function bookmarkFromUrl(input: string, title: string, now = Date.now()): Bookmark {
  const original = input.trim();
  const parsed = webUrl(original);
  if (!parsed || /\s/.test(original))
    throw new Error('Enter a web address starting with http:// or https://.');
  const domain = parsed.hostname.replace(/^(www|m|mobile)\./, '');
  const query = parsed.searchParams;
  for (const key of new Set(query.keys())) {
    const lower = key.toLowerCase();
    if (lower.startsWith('utm_') || trackingKeys.has(lower)) query.delete(key);
  }
  query.sort();
  const port = parsed.port && !['80', '443'].includes(parsed.port) ? ':' + parsed.port : '';
  const normalized =
    'https://' +
    domain +
    port +
    parsed.pathname.replace(/\/$/, '') +
    (parsed.search
      ? '?' +
        query
          .toString()
          .replace(/%7E/gi, '~')
          .replace(/%21/gi, '!')
          .replace(/%27/gi, "'")
          .replace(/%28/gi, '(')
          .replace(/%29/gi, ')')
      : '');
  let hash = 0x811c9dc5;
  for (const byte of new TextEncoder().encode(normalized)) {
    hash = Math.imul(hash ^ byte, 0x01000193) >>> 0;
  }
  // Field order matches the mobile snapshot so imported rows stay clean.
  return {
    title: title.trim() || domain,
    url: original,
    originalUrl: original,
    normalizedUrl: normalized,
    canonicalUrl: null,
    urlHash: hash.toString(16).padStart(8, '0'),
    domain,
    description: '',
    note: '',
    sourceImageUrl: null,
    faviconUrl: null,
    readingTime: '',
    contentType: 'webpage',
    status: 'inbox',
    isFavourite: false,
    isPinned: false,
    isArchived: false,
    metadataStatus: 'pending',
    linkHealthStatus: 'unknown',
    createdAt: Math.floor(now / 1000) * 1000,
    updatedAt: Math.floor(now / 1000) * 1000,
    lastOpenedAt: null,
    archivedAt: null,
    deletedAt: null,
    metadataFetchedAt: null,
    linkCheckedAt: null,
    manualSortOrder: 0,
    tags: [],
    collections: [],
  };
}

export async function recordId(owner: string, key: string) {
  const data = new TextEncoder().encode(owner + '\n' + key);
  const digest = await crypto.subtle.digest('SHA-256', data);
  return Array.from(new Uint8Array(digest).slice(0, 16), (byte) => byte.toString(16).padStart(2, '0')).join(
    '',
  );
}
