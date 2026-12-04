import type { Bookmark, Collection } from '../library/domain/models';
export type Editor =
  | { kind: 'link'; link?: Bookmark; url?: string; title?: string }
  | { kind: 'details'; link: Bookmark }
  | { kind: 'collection'; collection?: Collection }
  | { kind: 'login' | 'tags' }
  | null;
export type Confirmation = { message: string; action: () => Promise<unknown> };
