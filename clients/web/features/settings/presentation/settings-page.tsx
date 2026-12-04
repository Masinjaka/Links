import type { LibraryState } from '../../library/data/use-library';
import { useRef } from 'react';
import { Download, Upload, Tags, Archive, Trash2, LogIn, LogOut, RefreshCw } from 'lucide-react';
import { download, exportCsv, importCsv } from '../../library/data/csv';
import { eraseLibrary } from '../../library/data/database';
import { setPreference } from '../../library/data/mutations';
import { useText } from '../../shared/i18n';
import type { Screen } from '../../library/domain/models';

export default function SettingsPage({
  state,
  login,
  tags,
  navigate,
  confirm,
}: {
  state: LibraryState;
  login: () => void;
  tags: () => void;
  navigate: (screen: Screen) => void;
  confirm: (message: string, action: () => Promise<unknown>) => void;
}) {
  const t = useText();
  const input = useRef<HTMLInputElement>(null);
  const preferences = state.library.preferences;
  return (
    <div className="settings-columns">
      <section className="settings-group">
        <h2>{t('preferences')}</h2>
        <div className="settings-surface">
          {(
            [
              ['theme', ['light', 'dark', 'system'], 'light'],
              ['accent', ['red', 'green', 'blue', 'purple'], 'red'],
              ['language', ['english', 'french', 'malagasy'], 'english'],
            ] as const
          ).map(([key, values, fallback]) => (
            <label className="settings-row" key={key}>
              {t(key === 'accent' ? 'accentColor' : key)}
              <select
                aria-label={t(key === 'accent' ? 'accentColor' : key)}
                value={preferences[key] || fallback}
                onChange={(e) => state.run(() => setPreference(key, e.target.value))}
              >
                {values.map((value) => (
                  <option key={value} value={value}>
                    {t(value)}
                  </option>
                ))}
              </select>
            </label>
          ))}
        </div>
      </section>
      <section className="settings-group">
        <h2>{t('links')}</h2>
        <div className="settings-surface">
          <button
            className="settings-row"
            onClick={() => state.run(async () => download('rohy-links.csv', await exportCsv()))}
          >
            <Download size={20} />
            {t('exportLinksCsv')}
          </button>
          <button className="settings-row" onClick={() => input.current?.click()}>
            <Upload size={20} />
            {t('importLinksCsv')}
          </button>
          <input
            className="sr-only"
            type="file"
            ref={input}
            accept=".csv,text/csv"
            onChange={(e) => {
              const file = e.target.files?.[0];
              e.target.value = '';
              if (file)
                void state.run(async () => {
                  const result = await importCsv(file);
                  state.setNotice(
                    t('imported') + ' ' + result.imported + '. ' + t('skipped') + ' ' + result.skipped,
                  );
                });
            }}
          />
          <button className="settings-row" onClick={() => navigate('archived')}>
            <Archive size={20} />
            {t('archived')}
          </button>
          <button className="settings-row" onClick={() => navigate('trashed')}>
            <Trash2 size={20} />
            {t('trash')}
          </button>
          <button className="settings-row" onClick={tags}>
            <Tags size={20} />
            {t('tags')}
          </button>
          <button
            className="settings-row destructive"
            onClick={() => confirm(t('confirmErase'), eraseLibrary)}
          >
            <Trash2 size={20} />
            {t('eraseData')}
          </button>
        </div>
      </section>
      <section className="settings-group">
        <h2>{t('cloudSyncTitle')}</h2>
        <div className="settings-surface">
          <p className="settings-row">{state.user?.email || t('guest')}</p>
          {state.user ? (
            <>
              <button className="settings-row" disabled={state.syncing} onClick={() => state.sync()}>
                <RefreshCw size={20} />
                {t('cloudSyncNow')}
              </button>
              <button className="settings-row" disabled={state.syncing} onClick={() => state.logout()}>
                <LogOut size={20} />
                {t('cloudSignOut')}
              </button>
            </>
          ) : (
            <button className="settings-row" onClick={login}>
              <LogIn size={20} />
              {t('cloudSignIn')}
            </button>
          )}
          <p className="settings-caption">{t('cloudOfflineAvailable')}</p>
        </div>
      </section>
    </div>
  );
}
