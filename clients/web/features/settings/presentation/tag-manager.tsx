import { useState } from 'react';
import type { LibraryState } from '../../library/data/use-library';
import { removeTag } from '../../library/data/mutations';
import { useText } from '../../shared/i18n';
import Dialog from '../../shared/dialog';

export default function TagManager({ state, close }: { state: LibraryState; close: () => void }) {
  const t = useText();
  const [collection, setCollection] = useState(false);
  const [selected, setSelected] = useState<string[]>([]);
  const [query, setQuery] = useState('');
  const names = [
    ...new Set(
      collection
        ? state.library.collections.map((c) => c.tagName).filter(Boolean)
        : state.library.links.flatMap((l) => l.tags),
    ),
  ]
    .filter((name) => name.toLowerCase().includes(query.toLowerCase()))
    .sort();
  return (
    <Dialog title={t('manageTags')} close={close}>
      <div className="pills">
        {[false, true].map((value) => (
          <button
            key={String(value)}
            className={collection === value ? 'pill active' : 'pill'}
            onClick={() => {
              setCollection(value);
              setSelected([]);
            }}
          >
            {t(value ? 'collections' : 'links')}
          </button>
        ))}
      </div>
      <label>
        {t('search')}
        <input type="search" value={query} onChange={(e) => setQuery(e.target.value)} />
      </label>
      <label className="check">
        <input
          type="checkbox"
          checked={names.length > 0 && names.every((n) => selected.includes(n))}
          onChange={(e) => setSelected(e.target.checked ? names : [])}
        />
        {t('selectAll')}
      </label>
      <div className="member-list">
        {names.map((name) => (
          <label className="check" key={name}>
            <input
              type="checkbox"
              checked={selected.includes(name)}
              onChange={(e) =>
                setSelected(e.target.checked ? [...selected, name] : selected.filter((n) => n !== name))
              }
            />
            {name}
          </label>
        ))}
      </div>
      <button
        disabled={!selected.length || state.busy}
        onClick={() =>
          state.run(async () => {
            for (const name of selected) await removeTag(name, collection);
            setSelected([]);
          })
        }
      >
        {t('delete')}
      </button>
    </Dialog>
  );
}
