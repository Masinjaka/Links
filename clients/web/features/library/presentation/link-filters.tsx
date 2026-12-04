import { Search, SlidersHorizontal } from 'lucide-react';
import { useState } from 'react';
import type { Filters, Library } from '../domain/models';
import { defaultFilters } from '../domain/models';
import { useText } from '../../shared/i18n';

export default function LinkFilters({
  filters,
  change,
  library,
}: {
  filters: Filters;
  change: (value: Filters) => void;
  library: Library;
}) {
  const t = useText();
  const [advanced, setAdvanced] = useState(false);
  const update = (key: keyof Filters, value: string | boolean) => change({ ...filters, [key]: value });
  return (
    <section className="filters">
      <div className="search-row">
        <label className="search-control">
          <Search size={20} />
          <span className="sr-only">{t('search')}</span>
          <input
            type="search"
            placeholder={t('search')}
            value={filters.text}
            onChange={(e) => update('text', e.target.value)}
          />
        </label>
        <button
          className="icon-button"
          aria-label={t('filterLinks')}
          aria-expanded={advanced}
          onClick={() => setAdvanced(!advanced)}
        >
          <SlidersHorizontal size={20} />
        </button>
        <label>
          <span className="sr-only">{t('sort')}</span>
          <select value={filters.sort} onChange={(e) => update('sort', e.target.value)}>
            {[
              'recentlyAdded',
              'oldest',
              'recentlyUpdated',
              'recentlyOpened',
              'alphabetical',
              'domain',
              'manualOrder',
            ].map((key) => (
              <option key={key} value={key}>
                {t(key)}
              </option>
            ))}
          </select>
        </label>
      </div>
      <div className="pills">
        {['all', 'inbox', 'favorites'].map((scope) => (
          <button
            key={scope}
            className={filters.scope === scope ? 'pill active' : 'pill'}
            onClick={() => update('scope', scope)}
          >
            {t(scope)}
          </button>
        ))}
      </div>
      {advanced && (
        <div className="filter-panel">
          {(['tag', 'domain', 'contentType', 'collection'] as const).map((key) => {
            const values =
              key === 'tag'
                ? library.links.flatMap((l) => l.tags)
                : key === 'collection'
                  ? library.collections.map((c) => c.title)
                  : library.links.map((l) => l[key]);
            return (
              <label key={key}>
                {t(key === 'tag' ? 'tags' : key === 'collection' ? 'collections' : key)}
                <select value={filters[key]} onChange={(e) => update(key, e.target.value)}>
                  <option value="">{t('all')}</option>
                  {[...new Set(values)].sort().map((value) => (
                    <option key={value}>{value}</option>
                  ))}
                </select>
              </label>
            );
          })}
          <label>
            {t('fromDate')}
            <input type="date" value={filters.from} onChange={(e) => update('from', e.target.value)} />
          </label>
          <label>
            {t('toDate')}
            <input type="date" value={filters.to} onChange={(e) => update('to', e.target.value)} />
          </label>
          <label className="check">
            <input
              type="checkbox"
              checked={filters.offline}
              onChange={(e) => update('offline', e.target.checked)}
            />
            {t('availableOffline')}
          </label>
          <label className="check">
            <input
              type="checkbox"
              checked={filters.broken}
              onChange={(e) => update('broken', e.target.checked)}
            />
            {t('brokenLinks')}
          </label>
          <button className="quiet" onClick={() => change(defaultFilters)}>
            {t('clearFilters')}
          </button>
        </div>
      )}
    </section>
  );
}
