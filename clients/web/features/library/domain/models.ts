export interface Bookmark {
  title: string;
  url: string;
  originalUrl: string;
  normalizedUrl: string;
  canonicalUrl: string | null;
  urlHash: string;
  domain: string;
  description: string;
  note: string;
  sourceImageUrl: string | null;
  faviconUrl: string | null;
  readingTime: string;
  contentType: string;
  status: string;
  isFavourite: boolean;
  isPinned: boolean;
  isArchived: boolean;
  metadataStatus: string;
  linkHealthStatus: string;
  createdAt: number;
  updatedAt: number;
  lastOpenedAt: number | null;
  archivedAt: number | null;
  deletedAt: number | null;
  metadataFetchedAt: number | null;
  linkCheckedAt: number | null;
  manualSortOrder: number;
  tags: string[];
  collections: string[];
}
export interface Collection {
  title: string;
  type: string;
  iconKey: string;
  tagName: string;
  isFavourite: boolean;
  isPinned: boolean;
  isArchived: boolean;
  createdAt: number;
  updatedAt: number;
}
export interface LocalRecord {
  key: string;
  payload: string;
  dirty: boolean;
}
export interface Library {
  offlineUrls: string[];
  links: Bookmark[];
  collections: Collection[];
  preferences: Record<string, string>;
}
export type LinkAction = 'archive' | 'trash' | 'restore' | 'favourite' | 'pin' | 'delete';
export type Screen = 'links' | 'collections' | 'settings' | 'profile' | 'archived' | 'trashed';
export interface Filters {
  text: string;
  scope: string;
  tag: string;
  domain: string;
  contentType: string;
  collection: string;
  from: string;
  to: string;
  sort: string;
  broken: boolean;
  offline: boolean;
}
export const defaultFilters: Filters = {
  text: '',
  scope: 'all',
  tag: '',
  domain: '',
  contentType: '',
  collection: '',
  from: '',
  to: '',
  sort: 'recentlyAdded',
  broken: false,
  offline: false,
};
export function errorMessage(error: unknown): string {
  return error instanceof Error ? error.message : 'Please try again.';
}
