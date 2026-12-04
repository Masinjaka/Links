import { bookmarkFromUrl } from '../../../app/bookmark';
import { commit, readLibrary } from './database';
import type { Bookmark, Collection, LinkAction } from '../domain/models';

export const linkKey = (link: Bookmark) => 'link:' + link.url;
const change = (key: string, value: unknown) => ({ key, payload: JSON.stringify(value) });
export const tagsFromText = (text: string) => [
  ...new Set(
    text
      .split(/[|,]/)
      .map((t) => t.trim().toUpperCase())
      .filter(Boolean),
  ),
];

export async function saveLink(values: Partial<Bookmark> & { url: string }, original?: Bookmark) {
  const library = await readLibrary();
  const fresh = bookmarkFromUrl(values.url, values.title || '');
  if (
    library.links.some((link) => link.url !== original?.url && link.normalizedUrl === fresh.normalizedUrl)
  ) {
    throw new Error('This link is already in your library.');
  }
  const link: Bookmark = {
    ...fresh,
    ...original,
    ...values,
    url: fresh.url,
    originalUrl: fresh.originalUrl,
    normalizedUrl: fresh.normalizedUrl,
    urlHash: fresh.urlHash,
    domain: fresh.domain,
    updatedAt: Date.now(),
  };
  if (!['archived', 'trashed'].includes(link.status))
    link.status = link.tags.length || link.collections.length ? 'active' : 'inbox';
  await commit([
    ...(original && original.url !== link.url ? [change(linkKey(original), null)] : []),
    change(linkKey(link), link),
  ]);
}
export async function actOnLinks(urls: string[], action: LinkAction, value = true) {
  const { links } = await readLibrary();
  const chosen = new Set(urls);
  await commit(
    links
      .filter((link) => chosen.has(link.url))
      .map((link) => {
        if (action === 'delete') return change(linkKey(link), null);
        const updated = { ...link, updatedAt: Date.now() };
        if (action === 'favourite') updated.isFavourite = value;
        if (action === 'pin') updated.isPinned = value;
        if (action === 'archive' || action === 'trash') {
          updated.status = action === 'archive' ? 'archived' : 'trashed';
          updated.isArchived = action === 'archive';
          updated.archivedAt = action === 'archive' ? Date.now() : null;
          updated.deletedAt = action === 'trash' ? Date.now() : null;
        }
        if (action === 'restore') {
          updated.status = updated.tags.length || updated.collections.length ? 'active' : 'inbox';
          updated.isArchived = false;
          updated.archivedAt = null;
          updated.deletedAt = null;
        }
        return change(linkKey(updated), updated);
      }),
  );
}
export async function saveCollection(
  values: Partial<Collection> & { title: string },
  original?: Collection,
  memberships?: string[],
) {
  const { collections, links } = await readLibrary();
  const title = values.title.trim().toUpperCase();
  if (!title) throw new Error('Enter a collection name.');
  if (collections.some((c) => c.title === title && c.title !== original?.title))
    throw new Error('That collection already exists.');
  const collection: Collection = {
    type: 'PRIVATE',
    iconKey: 'folder',
    tagName: '',
    isFavourite: false,
    isPinned: false,
    isArchived: false,
    createdAt: Date.now(),
    ...original,
    ...values,
    title,
    updatedAt: Date.now(),
  };
  const changes = [change('collection:' + title, collection)];
  if (original && original.title !== title) {
    changes.push(change('collection:' + original.title, null));
  }
  for (const link of links) {
    if (!memberships && original?.title === title) continue;
    const wasMember = original ? link.collections.includes(original.title) : false;
    const shouldBeMember = memberships ? memberships.includes(link.url) : wasMember;
    if (!wasMember && !shouldBeMember) continue;
    const names = link.collections.filter((name) => name !== original?.title && name !== title);
    if (shouldBeMember) names.push(title);
    changes.push(
      change(linkKey(link), {
        ...link,
        updatedAt: Date.now(),
        collections: names,
        status: ['active', 'inbox'].includes(link.status)
          ? names.length || link.tags.length
            ? 'active'
            : 'inbox'
          : link.status,
      }),
    );
  }
  await commit(changes);
}
export async function removeCollection(title: string) {
  const { links } = await readLibrary();
  await commit([
    change('collection:' + title, null),
    ...links
      .filter((l) => l.collections.includes(title))
      .map((link) =>
        change(linkKey(link), {
          ...link,
          collections: link.collections.filter((c) => c !== title),
          updatedAt: Date.now(),
        }),
      ),
  ]);
}
export async function setMembership(title: string, urls: string[], add: boolean) {
  const { links } = await readLibrary();
  const chosen = new Set(urls);
  await commit(
    links
      .filter((l) => chosen.has(l.url))
      .map((link) => {
        const collections = add
          ? [...new Set([...link.collections, title])]
          : link.collections.filter((c) => c !== title);
        return change(linkKey(link), {
          ...link,
          collections,
          status: ['inbox', 'active'].includes(link.status)
            ? collections.length || link.tags.length
              ? 'active'
              : 'inbox'
            : link.status,
          updatedAt: Date.now(),
        });
      }),
  );
}
export async function removeTag(name: string, collectionTag = false) {
  const { links, collections } = await readLibrary();
  await commit(
    collectionTag
      ? collections
          .filter((c) => c.tagName === name)
          .map((c) => change('collection:' + c.title, { ...c, tagName: '', updatedAt: Date.now() }))
      : links
          .filter((l) => l.tags.includes(name))
          .map((l) =>
            change(linkKey(l), { ...l, tags: l.tags.filter((t) => t !== name), updatedAt: Date.now() }),
          ),
  );
}
export const setPreference = (key: string, value: string) => commit([change('preference:' + key, value)]);
