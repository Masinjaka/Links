import { useState } from 'react';
import type { Collection } from '../../library/domain/models';
import type { LibraryState } from '../../library/data/use-library';
import { saveCollection } from '../../library/data/mutations';
import Dialog from '../../shared/dialog';
import Button from '../../shared/button';
import { useText } from '../../shared/i18n';

export default function CollectionEditor({
  collection,
  state,
  close,
}: {
  collection?: Collection;
  state: LibraryState;
  close: () => void;
}) {
  const t = useText();
  const [title, setTitle] = useState(collection?.title || '');
  const [type, setType] = useState(collection?.type || 'PRIVATE');
  const [icon, setIcon] = useState(collection?.iconKey || 'folder');
  const [tag, setTag] = useState(collection?.tagName || '');
  const [query, setQuery] = useState('');
  const members = state.library.links
    .filter((l) => collection && l.collections.includes(collection.title))
    .map((l) => l.url);
  const [selected, setSelected] = useState(members);
  return (
    <Dialog title={t(collection ? 'edit' : 'createCollection')} close={close}>
      <form
        onSubmit={async (e) => {
          e.preventDefault();
          if (
            await state.run(async () => {
              await saveCollection(
                { title, type, iconKey: icon, tagName: tag.trim().toUpperCase() },
                collection,
                selected,
              );
            })
          )
            close();
        }}
      >
        <fieldset disabled={state.busy}>
          <label>
            {t('name')}
            <input autoFocus required value={title} onChange={(e) => setTitle(e.target.value)} />
          </label>
          <label>
            {t('collectionType')}
            <select value={type} onChange={(e) => setType(e.target.value)}>
              {['PRIVATE', 'PUBLIC', 'WORK', 'PERSONAL', 'SYSTEM'].map((value) => (
                <option key={value}>{value}</option>
              ))}
            </select>
          </label>
          <label>
            {t('collectionIcon')}
            <select value={icon} onChange={(e) => setIcon(e.target.value)}>
              {[
                'folder',
                'bookmark',
                'work',
                'school',
                'code',
                'favorite',
                'travel',
                'music',
                'palette',
                'book',
              ].map((value) => (
                <option key={value}>{value}</option>
              ))}
            </select>
          </label>
          <label>
            {t('collectionTag')}
            <input value={tag} onChange={(e) => setTag(e.target.value)} />
          </label>
          <label>
            {t('search')}
            <input type="search" value={query} onChange={(e) => setQuery(e.target.value)} />
          </label>
          <div className="member-list" role="group" aria-label={t('selectLinks')}>
            {state.library.links
              .filter(
                (l) =>
                  !['trashed', 'archived'].includes(l.status) &&
                  l.title.toLowerCase().includes(query.toLowerCase()),
              )
              .map((link) => (
                <label className="check" key={link.url}>
                  <input
                    type="checkbox"
                    checked={selected.includes(link.url)}
                    onChange={(e) =>
                      setSelected(
                        e.target.checked
                          ? [...selected, link.url]
                          : selected.filter((url) => url !== link.url),
                      )
                    }
                  />
                  {link.title}
                </label>
              ))}
          </div>
          <Button type="submit">{t('done')}</Button>
        </fieldset>
      </form>
    </Dialog>
  );
}
