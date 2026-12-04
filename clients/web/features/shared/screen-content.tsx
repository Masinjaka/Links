import type { Dispatch, SetStateAction } from 'react';
import type { Editor } from './editor-state';
import type { Screen, Filters } from '../library/domain/models';
import type { LibraryState } from '../library/data/use-library';
import LinkList from '../library/presentation/link-list';
import CollectionList from '../collections/presentation/collection-list';
import SettingsPage from '../settings/presentation/settings-page';
import ProfilePage from '../profile/presentation/profile-page';
import CarouselSkeleton from './carousel/carousel-skeleton';
import { useText } from './i18n';
export default function ScreenContent({
  state,
  screen,
  filters,
  setFilters,
  setEditor,
  navigate,
  archiveCollections,
  setArchiveCollections,
  openCollection,
  confirm,
}: {
  state: LibraryState;
  screen: Screen;
  filters: Filters;
  setFilters: (filters: Filters) => void;
  setEditor: Dispatch<SetStateAction<Editor>>;
  navigate: (screen: Screen) => void;
  archiveCollections: boolean;
  setArchiveCollections: (value: boolean) => void;
  openCollection: (title: string) => void;
  confirm: (message: string, action: () => Promise<unknown>) => void;
}) {
  const t = useText();
  return (
    <>
      {!state.ready ? (
        ['links', 'collections', 'archived', 'trashed'].includes(screen) ? (
          <CarouselSkeleton label={t('updating')} />
        ) : (
          <p role="status">{t('updating')}</p>
        )
      ) : (
        <fieldset className="page-fieldset" disabled={state.busy}>
          {['links', 'trashed', 'archived'].includes(screen) && (
            <>
              {screen === 'archived' && (
                <div className="pills">
                  <button
                    className={!archiveCollections ? 'pill active' : 'pill'}
                    onClick={() => setArchiveCollections(false)}
                  >
                    {t('links')}
                  </button>
                  <button
                    className={archiveCollections ? 'pill active' : 'pill'}
                    onClick={() => setArchiveCollections(true)}
                  >
                    {t('collections')}
                  </button>
                </div>
              )}
              {screen === 'archived' && archiveCollections ? (
                <CollectionList
                  state={state}
                  archived
                  open={openCollection}
                  edit={(collection) => setEditor({ kind: 'collection', collection })}
                  confirm={confirm}
                />
              ) : (
                <LinkList
                  state={state}
                  screen={screen}
                  filters={filters}
                  setFilters={setFilters}
                  details={(link) => setEditor({ kind: 'details', link })}
                  confirm={confirm}
                />
              )}
            </>
          )}
          {screen === 'collections' && (
            <CollectionList
              state={state}
              open={openCollection}
              edit={(collection) => setEditor({ kind: 'collection', collection })}
              confirm={confirm}
            />
          )}
          {screen === 'settings' && (
            <SettingsPage
              state={state}
              login={() => setEditor({ kind: 'login' })}
              tags={() => setEditor({ kind: 'tags' })}
              navigate={navigate}
              confirm={confirm}
            />
          )}
          {screen === 'profile' && <ProfilePage state={state} />}
        </fieldset>
      )}
    </>
  );
}
