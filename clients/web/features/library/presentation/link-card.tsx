import { Heart, Pin, Image as ImageIcon, Play } from 'lucide-react';
import type { Bookmark } from '../domain/models';
import { displayText } from '../domain/html-text';
import { videoSource } from '../domain/video';
import { webUrl } from '../../../app/bookmark';
import { useText } from '../../shared/i18n';

/** Expanded (focused) link in the focus carousel. */
export default function LinkCard({
  link,
  selected,
  select,
  details,
  favourite,
  pin,
  disabled,
}: {
  link: Bookmark;
  selected: boolean;
  select: () => void;
  details: () => void;
  favourite: () => void;
  pin: () => void;
  disabled: boolean;
}) {
  const t = useText();
  const preview = webUrl(link.sourceImageUrl);
  const title = displayText(link.title) || link.domain;
  const description = displayText(link.description);
  return (
    <article className={'slide-card' + (selected ? ' selected' : '')}>
      {/* The title button below is the accessible way to open; the image is a mouse shortcut. */}
      <div className="slide-media" onClick={details}>
        {preview ? (
          <img
            src={preview.href}
            alt=""
            loading="lazy"
            decoding="async"
            draggable={false}
            referrerPolicy="no-referrer"
            onError={(event) => {
              event.currentTarget.style.visibility = 'hidden';
            }}
          />
        ) : (
          <ImageIcon size={36} />
        )}
        {videoSource(link.originalUrl || link.url) && (
          <span className="media-play" aria-hidden="true">
            <Play size={20} fill="currentColor" />
          </span>
        )}
      </div>
      <label className="card-select" onClick={(event) => event.stopPropagation()}>
        <input
          type="checkbox"
          checked={selected}
          disabled={disabled}
          onChange={select}
          aria-label={t('choose') + ' ' + link.title}
        />
      </label>
      <div className="slide-body">
        <div className="card-top">
          <span className="card-domain">{link.domain}</span>
          <div className="card-tools">
            <button
              className={'icon-button' + (link.isPinned ? ' on' : '')}
              disabled={disabled}
              onClick={pin}
              aria-label={t(link.isPinned ? 'unpin' : 'pin')}
              aria-pressed={link.isPinned}
            >
              <Pin size={17} fill={link.isPinned ? 'currentColor' : 'none'} />
            </button>
            <button
              className={'icon-button' + (link.isFavourite ? ' on' : '')}
              disabled={disabled}
              onClick={favourite}
              aria-label={t(link.isFavourite ? 'removeFavorite' : 'markAsFavorite')}
              aria-pressed={link.isFavourite}
            >
              <Heart size={17} fill={link.isFavourite ? 'currentColor' : 'none'} />
            </button>
          </div>
        </div>
        <button className="slide-title" data-carousel-primary onClick={details}>
          {title}
        </button>
        <p className="excerpt">{description}</p>
        <div className="card-meta">
          {link.tags.slice(0, 3).map((tag) => (
            <span key={tag} className="tag">
              {tag}
            </span>
          ))}
          <small>{new Date(link.createdAt).toLocaleDateString()}</small>
        </div>
      </div>
    </article>
  );
}
