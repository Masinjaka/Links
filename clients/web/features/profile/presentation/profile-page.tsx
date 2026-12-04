import { UserRound, Link, Folder, HardDrive } from 'lucide-react';
import type { LibraryState } from '../../library/data/use-library';
import { useText } from '../../shared/i18n';

export default function ProfilePage({ state }: { state: LibraryState }) {
  const t = useText();
  const { links, collections } = state.library;
  const bytes = new TextEncoder().encode(JSON.stringify(state.library)).length;
  const months = Array.from({ length: 6 }, (_, index) => {
    const date = new Date();
    date.setDate(1);
    date.setMonth(date.getMonth() - 5 + index);
    return {
      date,
      count: links.filter(
        (l) =>
          new Date(l.createdAt).getMonth() === date.getMonth() &&
          new Date(l.createdAt).getFullYear() === date.getFullYear(),
      ).length,
    };
  });
  const max = Math.max(1, ...months.map((month) => month.count));
  return (
    <>
      <div className="profile-hero">
        <div>
          <h2>{state.user?.name || state.user?.email || 'Rohy'}</h2>
          <p className="tag">{state.user ? t('cloudConnected') : t('guest')}</p>
        </div>
        <UserRound size={60} />
      </div>
      <div className="metrics">
        {[
          { Icon: Link, value: links.length, label: t('links') },
          { Icon: Folder, value: collections.length, label: t('collections') },
          { Icon: HardDrive, value: (bytes / 1024).toFixed(1) + ' KB', label: t('storage') },
        ].map(({ Icon, value, label }) => (
          <section className="metric" key={label}>
            <Icon size={23} />
            <strong>{value}</strong>
            <span>{label}</span>
          </section>
        ))}
      </div>
      <section className="activity">
        <h2>{t('links')}</h2>
        <div
          className="chart"
          role="img"
          aria-label={months
            .map((m) => m.date.toLocaleDateString(undefined, { month: 'long' }) + ': ' + m.count)
            .join(', ')}
        >
          {months.map(({ date, count }) => (
            <div key={date.toISOString()}>
              <strong>{count}</strong>
              <span className="bar" style={{ height: (100 * count) / max + '%' }} />
              <small>{date.toLocaleDateString(undefined, { month: 'short' })}</small>
            </div>
          ))}
        </div>
      </section>
    </>
  );
}
