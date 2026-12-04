import { withUndo } from '../data/undo';
import { useCallback, useEffect, useMemo, useState } from 'react';
import type { Bookmark, Filters, LinkAction, Screen } from '../domain/models';
import { actOnLinks } from '../data/mutations';
import { filterLinks } from '../domain/filter';
import { displayText } from '../domain/html-text';
import type { LibraryState } from '../data/use-library';
import LinkCard from './link-card';
import LinkFilters from './link-filters';
import LinkBulkBar from './link-bulk-bar';
import Button from '../../shared/button';
import CarouselPill from '../../shared/carousel/carousel-pill';
import FocusCarousel from '../../shared/carousel/focus-carousel';
import { useText } from '../../shared/i18n';

const linkKey = (link: Bookmark) => link.url;

export default function LinkList({
  state,
  screen,
  filters,
  setFilters,
  details,
  confirm,
}: {
  state: LibraryState;
  screen: Screen;
  filters: Filters;
  setFilters: (value: Filters) => void;
  details: (link: Bookmark) => void;
  confirm: (message: string, action: () => Promise<unknown>) => void;
}) {
  const t = useText();
  const [selected, setSelected] = useState<string[]>([]);
  const [undo, setUndo] = useState<(() => Promise<void>) | null>(null);
  const filtered = useMemo(
    () => filterLinks(state.library.links, filters, screen, state.library.offlineUrls),
    [state.library.links, state.library.offlineUrls, filters, screen],
  );
  useEffect(() => {
    setSelected([]);
  }, [screen, filters]);
  const visibleUrls = new Set(filtered.map((link) => link.url));
  const chosen = selected.filter((url) => visibleUrls.has(url));
  const chosenUrls = new Set(chosen);
  const toggle = useCallback(
    (url: string) =>
      setSelected((current) =>
        current.includes(url) ? current.filter((value) => value !== url) : [...current, url],
      ),
    [],
  );
  const act = (action: LinkAction, value?: boolean) => {
    const run = () => actOnLinks(chosen, action, value);
    if (action === 'delete') confirm(t('confirmDelete'), run);
    else
      void state.run(async () => {
        const revert = await withUndo(run);
        setUndo(() => revert);
      });
    setSelected([]);
  };
  return (
    <>
      {undo && (
        <div className="undo-bar">
          <Button
            variant="quiet"
            onClick={() =>
              state.run(async () => {
                await undo();
                setUndo(null);
              })
            }
          >
            {t('undo')}
          </Button>
        </div>
      )}
      <LinkFilters filters={filters} change={setFilters} library={state.library} />
      <div className="list-heading">
        <label className="check">
          <input
            type="checkbox"
            checked={filtered.length > 0 && chosen.length === filtered.length}
            onChange={(e) => setSelected(e.target.checked ? filtered.map((l) => l.url) : [])}
          />
          {t('selectAll')}
        </label>
        <small>
          {filtered.length} {t(filtered.length === 1 ? 'linkSingular' : 'links')}
        </small>
        {screen === 'trashed' && filtered.length > 0 && (
          <Button
            variant="quiet"
            onClick={() =>
              confirm(t('confirmDelete'), () =>
                actOnLinks(
                  filtered.map((l) => l.url),
                  'delete',
                ),
              )
            }
          >
            {t('emptyTrash')}
          </Button>
        )}
      </div>
      {chosen.length > 0 && (
        <LinkBulkBar
          state={state}
          screen={screen}
          chosen={filtered.filter((link) => chosenUrls.has(link.url))}
          act={act}
        />
      )}
      {!filtered.length ? (
        <div className="empty">
          <h3>{t('noLinksYet')}</h3>
        </div>
      ) : (
        <FocusCarousel
          items={filtered}
          itemKey={linkKey}
          label={t('links')}
          renderCard={(link) => (
            <LinkCard
              link={link}
              disabled={state.busy}
              selected={chosenUrls.has(link.url)}
              select={() => toggle(link.url)}
              details={() => details(link)}
              favourite={() => state.run(() => actOnLinks([link.url], 'favourite', !link.isFavourite))}
              pin={() => state.run(() => actOnLinks([link.url], 'pin', !link.isPinned))}
            />
          )}
          renderPill={(link, focus) => (
            <CarouselPill
              title={displayText(link.title) || link.domain}
              focus={focus}
              pinned={link.isPinned}
              selection={
                chosen.length
                  ? {
                      checked: chosenUrls.has(link.url),
                      label: t('choose') + ' ' + link.title,
                      toggle: () => toggle(link.url),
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
