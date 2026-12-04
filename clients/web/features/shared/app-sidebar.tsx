import { Link as LinkIcon, Folder, Settings, UserRound, Cloud } from 'lucide-react';
import type { Screen } from '../library/domain/models';
import type { LibraryState } from '../library/data/use-library';
import { useText } from './i18n';
export default function AppSidebar({
  screen,
  state,
  navigate,
  login,
}: {
  screen: Screen;
  state: LibraryState;
  navigate: (screen: Screen) => void;
  login: () => void;
}) {
  const t = useText();
  return (
    <aside className="sidebar">
      <a
        className="brand"
        href="/"
        onClick={(e) => {
          e.preventDefault();
          navigate('links');
        }}
      >
        <span>
          <LinkIcon size={26} />
        </span>
        Rohy
      </a>
      <nav>
        {(
          [
            { name: 'links', Icon: LinkIcon },
            { name: 'collections', Icon: Folder },
            { name: 'settings', Icon: Settings },
            { name: 'profile', Icon: UserRound },
          ] as const
        ).map(({ name, Icon }) => (
          <button
            key={name}
            className={screen === name ? 'nav-item active' : 'nav-item'}
            onClick={() => navigate(name)}
          >
            <Icon size={21} />
            {t(name)}
          </button>
        ))}
      </nav>
      <div className="sidebar-footer">
        <button className="account-button" onClick={login} disabled={!!state.user}>
          <Cloud size={18} />
          <span>{state.user?.email || t('guest')}</span>
        </button>
        <small>{t(state.syncing ? 'syncing' : 'syncReady')}</small>
      </div>
    </aside>
  );
}
