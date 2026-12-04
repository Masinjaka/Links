import { useState } from 'react';
import type { Bookmark, LinkAction, Screen } from '../domain/models';
import type { LibraryState } from '../data/use-library';
import { setMembership } from '../data/mutations';
import Button from '../../shared/button';
import { useText } from '../../shared/i18n';

/** Actions for the links chosen in selection mode. */
export default function LinkBulkBar({
  state,
  screen,
  chosen,
  act,
}: {
  state: LibraryState;
  screen: Screen;
  chosen: Bookmark[];
  act: (action: LinkAction, value?: boolean) => void;
}) {
  const t = useText();
  const [collection, setCollection] = useState('');
  const urls = chosen.map((link) => link.url);
  return (
    <div className="bulk-bar">
      <strong>{chosen.length}</strong>
      {screen === 'links' && <Button onClick={() => act('archive')}>{t('archive')}</Button>}
      {screen === 'links' && (
        <Button variant="quiet" onClick={() => act('trash')}>
          {t('delete')}
        </Button>
      )}
      {screen !== 'links' && <Button onClick={() => act('restore')}>{t('restore')}</Button>}
      {screen !== 'links' && (
        <Button variant="danger" onClick={() => act('delete')}>
          {t('permanentDelete')}
        </Button>
      )}
      <Button variant="quiet" onClick={() => act('favourite', !chosen.every((l) => l.isFavourite))}>
        {t('favorites')}
      </Button>
      <Button variant="quiet" onClick={() => act('pin', !chosen.every((l) => l.isPinned))}>
        {t('pin')}
      </Button>
      <select
        aria-label={t('selectCollection')}
        value={collection}
        onChange={(e) => setCollection(e.target.value)}
      >
        <option value="">{t('selectCollection')}</option>
        {state.library.collections
          .filter((c) => !c.isArchived)
          .map((c) => (
            <option key={c.title}>{c.title}</option>
          ))}
      </select>
      <Button
        variant="quiet"
        disabled={!collection}
        onClick={() => state.run(() => setMembership(collection, urls, true))}
      >
        {t('addToCollection')}
      </Button>
      <Button
        variant="quiet"
        disabled={!collection}
        onClick={() => state.run(() => setMembership(collection, urls, false))}
      >
        {t('removeFromCollection')}
      </Button>
    </div>
  );
}
