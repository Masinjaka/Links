import CollectionCard from './collection-card';
import { useCallback, useMemo, useState } from 'react';
import CarouselPill from '../../shared/carousel/carousel-pill';
import FocusCarousel from '../../shared/carousel/focus-carousel';

import type { Collection } from '../../library/domain/models';
import type { LibraryState } from '../../library/data/use-library';
import { removeCollection, saveCollection } from '../../library/data/mutations';
import { useText } from '../../shared/i18n';

const collectionKey = (collection: Collection) => collection.title;

export default function CollectionList({
  state,
  archived,
  open,
  edit,
  confirm,
}: {
  state: LibraryState;
  archived?: boolean;
  open: (title: string) => void;
  edit: (c: Collection) => void;
  confirm: (message: string, action: () => Promise<unknown>) => void;
}) {
  const t = useText();
  const [query, setQuery] = useState('');
  const [tag, setTag] = useState('');
  const [sort, setSort] = useState('recentlyCreated');
  const [selected, setSelected] = useState<string[]>([]);
  const [favourites, setFavourites] = useState(false);
  const counts = useMemo(() => {
    const values = new Map<string, number>();
    for (const link of state.library.links) {
      if (link.status === 'trashed') continue;
      for (const name of link.collections) values.set(name, (values.get(name) || 0) + 1);
    }
    return values;
  }, [state.library.links]);
  const count = (title: string) => counts.get(title) || 0;
  const collections = useMemo(() => {
    const total = (title: string) => counts.get(title) || 0;
    return state.library.collections
      .filter(
        (c) =>
          !!c.isArchived === !!archived &&
          c.title.toLowerCase().includes(query.toLowerCase()) &&
          (!tag || c.tagName === tag) &&
          (!favourites || c.isFavourite),
      )
      .sort(
        (a, b) =>
          Number(b.isPinned) - Number(a.isPinned) ||
          (sort === 'alphabetical'
            ? a.title.localeCompare(b.title)
            : sort === 'linkCountSort'
              ? total(b.title) - total(a.title)
              : b.createdAt - a.createdAt),
      );
  }, [state.library.collections, counts, archived, query, tag, favourites, sort]);
  const toggle = useCallback(
    (title: string) =>
      setSelected((current) =>
        current.includes(title) ? current.filter((name) => name !== title) : [...current, title],
      ),
    [],
  );
  const chosen = collections.filter((c) => selected.includes(c.title));
  const archiveChosen = () =>
    state.run(async () => {
      for (const c of chosen) await saveCollection({ ...c, isArchived: !archived }, c);
      setSelected([]);
    });
  return (
    <>
      <div className="search-row">
        <label className="search-control">
          <span className="sr-only">{t('searchCollection')}</span>
          <input
            placeholder={t('searchCollection')}
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
          />
        </label>
        <select aria-label={t('sortCollections')} value={sort} onChange={(e) => setSort(e.target.value)}>
          {['recentlyCreated', 'alphabetical', 'linkCountSort'].map((key) => (
            <option key={key} value={key}>
              {t(key)}
            </option>
          ))}
        </select>
        <select aria-label={t('tags')} value={tag} onChange={(e) => setTag(e.target.value)}>
          <option value="">{t('allTags')}</option>
          {[...new Set(state.library.collections.map((c) => c.tagName).filter(Boolean))].map((name) => (
            <option key={name}>{name}</option>
          ))}
        </select>
      </div>
      <div className="pills">
        <button className={!favourites ? 'pill active' : 'pill'} onClick={() => setFavourites(false)}>
          {t('all')}
        </button>
        <button className={favourites ? 'pill active' : 'pill'} onClick={() => setFavourites(true)}>
          {t('favorites')}
        </button>
      </div>
      <div className="list-heading">
        <label className="check">
          <input
            type="checkbox"
            checked={collections.length > 0 && chosen.length === collections.length}
            onChange={(e) => setSelected(e.target.checked ? collections.map((c) => c.title) : [])}
          />
          {t('selectAll')}
        </label>
        {chosen.length > 0 && (
          <div className="actions">
            <button onClick={archiveChosen}>{t(archived ? 'restore' : 'archive')}</button>
            <button
              className="danger"
              onClick={() =>
                confirm(t('confirmDelete'), async () => {
                  for (const c of chosen) await removeCollection(c.title);
                  setSelected([]);
                })
              }
            >
              {t('permanentDelete')}
            </button>
          </div>
        )}
      </div>
      {!collections.length && (
        <div className="empty">
          <h3>{t('noCollectionsYet')}</h3>
        </div>
      )}
      {collections.length > 0 && (
        <FocusCarousel
          items={collections}
          itemKey={collectionKey}
          label={t('collections')}
          renderCard={(c) => (
            <CollectionCard
              collection={c}
              state={state}
              count={count(c.title)}
              archived={archived}
              open={open}
              edit={edit}
              confirm={confirm}
              selected={selected.includes(c.title)}
              select={() => toggle(c.title)}
            />
          )}
          renderPill={(c, focus) => (
            <CarouselPill
              title={c.title}
              focus={focus}
              pinned={c.isPinned}
              selection={
                chosen.length
                  ? {
                      checked: selected.includes(c.title),
                      label: t('choose') + ' ' + c.title,
                      toggle: () => toggle(c.title),
                    }
                  : undefined
              }
            />
          )}
        />
      )}
    </>
  );
}
