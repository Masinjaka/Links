import {
  Folder,
  Bookmark,
  Briefcase,
  GraduationCap,
  Code,
  Heart,
  Plane,
  Music,
  Palette,
  Book,
  Pin,
  Pencil,
  Archive,
  Trash2,
} from 'lucide-react';
import type { Collection } from '../../library/domain/models';
import type { LibraryState } from '../../library/data/use-library';
import { removeCollection, saveCollection } from '../../library/data/mutations';
import { useText } from '../../shared/i18n';
const icons = {
  folder: Folder,
  bookmark: Bookmark,
  work: Briefcase,
  school: GraduationCap,
  code: Code,
  favorite: Heart,
  travel: Plane,
  music: Music,
  palette: Palette,
  book: Book,
};

/** Expanded (focused) collection in the focus carousel. */
export default function CollectionCard({
  collection: c,
  state,
  count,
  selected,
  select,
  archived,
  open,
  edit,
  confirm,
}: {
  collection: Collection;
  state: LibraryState;
  count: number;
  selected: boolean;
  select: () => void;
  archived?: boolean;
  open: (title: string) => void;
  edit: (collection: Collection) => void;
  confirm: (message: string, action: () => Promise<unknown>) => void;
}) {
  const t = useText();
  const Icon = icons[c.iconKey as keyof typeof icons] || Folder;
  return (
    <article className={'slide-card collection-slide' + (selected ? ' selected' : '')}>
      {/* The title button below is the accessible way to open; the cover is a mouse shortcut. */}
      <div className="slide-media collection-cover" onClick={() => open(c.title)}>
        <Icon size={64} strokeWidth={1.6} />
      </div>
      <label className="card-select" onClick={(event) => event.stopPropagation()}>
        <input
          type="checkbox"
          aria-label={t('choose') + ' ' + c.title}
          checked={selected}
          onChange={select}
        />
      </label>
      <div className="slide-body">
        <div className="card-top">
          <span>
            {count} {t(count === 1 ? 'linkSingular' : 'links')}
          </span>
          <div className="card-tools">
            <button
              className={'icon-button' + (c.isPinned ? ' on' : '')}
              aria-label={t(c.isPinned ? 'unpin' : 'pin')}
              aria-pressed={c.isPinned}
              onClick={() => state.run(() => saveCollection({ ...c, isPinned: !c.isPinned }, c))}
            >
              <Pin size={17} fill={c.isPinned ? 'currentColor' : 'none'} />
            </button>
            <button
              className={'icon-button' + (c.isFavourite ? ' on' : '')}
              aria-label={t('favorites')}
              aria-pressed={c.isFavourite}
              onClick={() => state.run(() => saveCollection({ ...c, isFavourite: !c.isFavourite }, c))}
            >
              <Heart size={17} fill={c.isFavourite ? 'currentColor' : 'none'} />
            </button>
          </div>
        </div>
        <button className="slide-title" data-carousel-primary onClick={() => open(c.title)}>
          {c.title}
        </button>
        <div className="card-meta">{c.tagName && <span className="tag">{c.tagName}</span>}</div>
        <div className="card-tools card-actions">
          <button className="icon-button" aria-label={t('edit')} onClick={() => edit(c)}>
            <Pencil size={17} />
          </button>
          <button
            className="icon-button"
            aria-label={t(archived ? 'restore' : 'archive')}
            onClick={() => state.run(() => saveCollection({ ...c, isArchived: !archived }, c))}
          >
            <Archive size={17} />
          </button>
          <button
            className="icon-button"
            aria-label={t('delete')}
            onClick={() => confirm(t('confirmDelete'), () => removeCollection(c.title))}
          >
            <Trash2 size={17} />
          </button>
        </div>
      </div>
    </article>
  );
}
