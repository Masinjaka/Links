import { Pin } from 'lucide-react';

/** Collapsed carousel item: a vertical pill showing only the title. */
export default function CarouselPill({
  title,
  focus,
  pinned,
  selection,
}: {
  title: string;
  focus: () => void;
  pinned?: boolean;
  /** Shown while multi-selection is in progress so collapsed items can be chosen too. */
  selection?: { checked: boolean; label: string; toggle: () => void };
}) {
  return (
    <div className={'pill-slide' + (selection?.checked ? ' selected' : '')}>
      {/* Roving focus: keyboard users move between items with the arrow keys. */}
      <button className="pill-face" tabIndex={-1} onClick={focus}>
        {pinned && <Pin size={13} fill="currentColor" className="pill-pin" aria-hidden="true" />}
        <span className="pill-title">{title}</span>
      </button>
      {selection && (
        <input
          type="checkbox"
          className="pill-check"
          tabIndex={-1}
          checked={selection.checked}
          aria-label={selection.label}
          onChange={selection.toggle}
        />
      )}
    </div>
  );
}
