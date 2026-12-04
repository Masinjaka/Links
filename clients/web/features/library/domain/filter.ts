import type { Bookmark, Filters, Screen } from './models';

export function filterLinks(
  links: Bookmark[],
  filters: Filters,
  screen: Screen,
  offlineUrls: string[] = [],
): Bookmark[] {
  const offline = new Set(offlineUrls);
  const query = filters.text.trim().toLowerCase();
  return links
    .filter((link) => {
      const archived = link.isArchived || link.status === 'archived';
      if (
        screen === 'archived'
          ? !archived
          : screen === 'trashed'
            ? link.status !== 'trashed'
            : archived || link.status === 'trashed'
      )
        return false;
      if (filters.scope === 'inbox' && link.status !== 'inbox') return false;
      if (filters.scope === 'favorites' && !link.isFavourite) return false;
      if (filters.tag && !link.tags.includes(filters.tag)) return false;
      if (filters.domain && link.domain !== filters.domain) return false;
      if (filters.contentType && link.contentType !== filters.contentType) return false;
      if (filters.collection && !link.collections.includes(filters.collection)) return false;
      if (filters.offline && !offline.has(link.url)) return false;
      if (filters.broken && link.linkHealthStatus !== 'broken') return false;
      if (filters.from && link.createdAt < new Date(filters.from).getTime()) return false;
      if (filters.to && link.createdAt >= new Date(filters.to).getTime() + 86400000) return false;
      return (
        !query ||
        [link.title, link.url, link.description, link.note, ...link.tags, ...link.collections].some((value) =>
          value.toLowerCase().includes(query),
        )
      );
    })
    .sort((a, b) => {
      if (a.isPinned !== b.isPinned) return a.isPinned ? -1 : 1;
      switch (filters.sort) {
        case 'oldest':
          return a.createdAt - b.createdAt;
        case 'recentlyUpdated':
          return b.updatedAt - a.updatedAt;
        case 'recentlyOpened':
          return (b.lastOpenedAt || 0) - (a.lastOpenedAt || 0);
        case 'alphabetical':
          return a.title.localeCompare(b.title);
        case 'domain':
          return a.domain.localeCompare(b.domain);
        case 'manualOrder':
          return a.manualSortOrder - b.manualSortOrder;
        default:
          return b.createdAt - a.createdAt;
      }
    });
}
