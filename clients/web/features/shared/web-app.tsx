import type { Editor } from '../shared/editor-state';
import AppSidebar from '../shared/app-sidebar';
import EditorLayer from '../shared/editor-layer';
import ScreenContent from '../shared/screen-content';
import { useEffect, useState } from 'react';
import { Plus, RefreshCw, ArrowLeft } from 'lucide-react';
import { defaultFilters, type Filters, type Screen } from '../library/domain/models';
import { useText } from '../shared/i18n';
import { webUrl } from '../../app/bookmark';
import type { LibraryState } from '../library/data/use-library';
import Button from '../shared/button';

export default function WebApp({ state }: { state: LibraryState }) {
  const t = useText();
  const [screen, setScreen] = useState<Screen>('links');
  const [filters, setFilters] = useState<Filters>(defaultFilters);
  const [editor, setEditor] = useState<Editor>(null);
  const [welcome, setWelcome] = useState(false);
  const [confirmation, setConfirmation] = useState<{
    message: string;
    action: () => Promise<unknown>;
  } | null>(null);
  const [archiveCollections, setArchiveCollections] = useState(false);

  useEffect(() => {
    const readLocation = () => {
      const value = new URLSearchParams(location.search).get('view') as Screen;
      setScreen(
        ['collections', 'settings', 'profile', 'archived', 'trashed'].includes(value) ? value : 'links',
      );
    };
    readLocation();
    const collection = new URLSearchParams(location.search).get('collection');
    if (collection) setFilters({ ...defaultFilters, collection });
    window.addEventListener('popstate', readLocation);
    const params = new URLSearchParams(location.hash.slice(1));
    if (webUrl(params.get('url')))
      setEditor({ kind: 'link', url: params.get('url')!, title: params.get('title') || '' });
    else setWelcome(localStorage.getItem('rohy-welcome') !== 'done');
    if ('serviceWorker' in navigator)
      void navigator.serviceWorker.register('/sw.js', { type: 'module' }).catch(() => {});
    return () => window.removeEventListener('popstate', readLocation);
  }, []);
  useEffect(() => {
    const preferences = state.library.preferences;
    document.documentElement.dataset.theme = preferences.theme || 'light';
    document.documentElement.dataset.accent = preferences.accent || 'red';
    document.documentElement.lang =
      preferences.language === 'french' ? 'fr' : preferences.language === 'malagasy' ? 'mg' : 'en';
  }, [state.library.preferences]);

  const navigate = (next: Screen) => {
    setScreen(next);
    setFilters(defaultFilters);
    history.pushState(null, '', next === 'links' ? '/' : '/?view=' + next);
  };
  const close = () => {
    setEditor(null);
    state.setNotice('');
  };
  const confirm = (message: string, action: () => Promise<unknown>) => setConfirmation({ message, action });
  const openCollection = (title: string) => {
    navigate('links');
    setFilters({ ...defaultFilters, collection: title });
    history.replaceState(null, '', '/?collection=' + encodeURIComponent(title));
    setArchiveCollections(false);
  };
  const heading =
    filters.collection || (screen === 'links' ? 'ROHY' : t(screen === 'trashed' ? 'trash' : screen));
  return (
    <div className="app-shell">
      <AppSidebar
        state={state}
        screen={screen}
        navigate={navigate}
        login={() => setEditor({ kind: 'login' })}
      />
      <main className="workspace">
        <div className="page-heading">
          <div>
            {['archived', 'trashed'].includes(screen) && (
              <button className="back-link" onClick={() => navigate('settings')}>
                <ArrowLeft size={17} />
                {t('back')}
              </button>
            )}
            <h1>{heading}</h1>
          </div>
          <div className="actions">
            {state.user && (
              <button
                className="icon-button"
                aria-label={t('cloudSyncNow')}
                disabled={state.syncing}
                onClick={() => state.sync()}
              >
                <RefreshCw size={20} className={state.syncing ? 'spin' : ''} />
              </button>
            )}
            {['links', 'collections'].includes(screen) && (
              <Button onClick={() => setEditor({ kind: screen === 'collections' ? 'collection' : 'link' })}>
                <Plus size={19} />
                {t(screen === 'collections' ? 'addCollection' : 'addLink')}
              </Button>
            )}
          </div>
        </div>
        {welcome && (
          <section className="welcome">
            <div>
              <h2>{t('onboardingTitle')}</h2>
              <p>{t('onboardingBody')}</p>
            </div>
            <button
              onClick={() => {
                localStorage.setItem('rohy-welcome', 'done');
                setWelcome(false);
              }}
            >
              {t('start')}
            </button>
          </section>
        )}
        <ScreenContent
          state={state}
          screen={screen}
          filters={filters}
          setFilters={setFilters}
          setEditor={setEditor}
          navigate={navigate}
          archiveCollections={archiveCollections}
          setArchiveCollections={setArchiveCollections}
          openCollection={openCollection}
          confirm={confirm}
        />
        {state.notice && (
          <p role="status" className="notice">
            {state.notice}
            <button aria-label={t('close')} onClick={() => state.setNotice('')}>
              ×
            </button>
          </p>
        )}
      </main>
      <EditorLayer
        editor={editor}
        state={state}
        setEditor={setEditor}
        close={close}
        confirmation={confirmation}
        setConfirmation={setConfirmation}
      />
    </div>
  );
}
