import { useEffect, useMemo, useState } from 'react';
import { saveSnapshot, readSnapshot, removeSnapshot, readVideoHint, saveVideoHint } from '../data/database';
import { fetchPreview } from '../data/preview';
import type { Bookmark } from '../domain/models';
import { displayParagraphs, displayText } from '../domain/html-text';
import { videoSource } from '../domain/video';
import VideoPlayer from './video-player';
import type { LibraryState } from '../data/use-library';
import { saveLink } from '../data/mutations';
import { webUrl } from '../../../app/bookmark';
import Dialog from '../../shared/dialog';
import Button from '../../shared/button';
import { useText } from '../../shared/i18n';

export default function LinkDetails({
  link,
  close,
  edit,
  state,
}: {
  link: Bookmark;
  close: () => void;
  edit: () => void;
  state: LibraryState;
}) {
  const t = useText();
  const [offlineText, setOfflineText] = useState<string | null>(null);
  const savedOffline = state.library.offlineUrls.includes(link.url);
  const url = webUrl(link.originalUrl || link.url);
  const image = webUrl(link.sourceImageUrl)?.href || null;
  const title = displayText(link.title) || link.domain;
  const [videoHint, setVideoHint] = useState<string | undefined>();
  useEffect(() => {
    let live = true;
    readVideoHint(link.url)
      .then((value) => live && setVideoHint(value))
      .catch(() => {});
    return () => {
      live = false;
    };
  }, [link.url]);
  const video = useMemo(
    () => videoSource(link.originalUrl || link.url, videoHint),
    [link.originalUrl, link.url, videoHint],
  );
  const copy = async () => {
    if (navigator.share) await navigator.share({ title: link.title, url: url?.href });
    else await navigator.clipboard.writeText(url?.href || link.url);
  };
  const fetchMetadata = () =>
    state.run(async () => {
      const data = await fetchPreview(link.originalUrl || link.url);
      await saveLink(
        {
          ...link,
          title: data.title || link.title,
          description: data.description || link.description,
          sourceImageUrl: data.image || link.sourceImageUrl,
          metadataStatus: 'completed',
          metadataFetchedAt: Date.now(),
          linkHealthStatus: data.healthy ? 'healthy' : 'broken',
          linkCheckedAt: Date.now(),
        },
        link,
      );
      await saveVideoHint(link.url, data.video);
      setVideoHint(data.video || undefined);
    });
  return (
    <Dialog title={t('linkDetails')} close={close}>
      {video ? (
        <VideoPlayer
          key={video.kind + (video.kind === 'file' ? video.src : video.embedUrl)}
          source={video}
          poster={image}
          title={title}
        />
      ) : (
        image && <img className="detail-image" src={image} alt="" referrerPolicy="no-referrer" />
      )}
      <h3>{title}</h3>
      <p className="domain">{link.url}</p>
      <div className="actions">
        {url && (
          <a
            className="button"
            href={url.href}
            target="_blank"
            rel="noreferrer"
            onClick={() => {
              void state.run(() => saveLink({ ...link, lastOpenedAt: Date.now() }, link));
            }}
          >
            {t('links')} ↗
          </a>
        )}
        <Button variant="quiet" onClick={edit}>
          {t('edit')}
        </Button>
        <Button
          variant="quiet"
          onClick={() => {
            void state.run(copy);
          }}
        >
          {t('share')}
        </Button>
        <Button variant="quiet" disabled={state.busy} onClick={fetchMetadata}>
          {t('metadata')}
        </Button>
      </div>
      <div className="actions">
        <Button
          variant="quiet"
          disabled={state.busy}
          onClick={() =>
            state.run(async () => {
              const preview = await fetchPreview(link.originalUrl || link.url);
              if (!preview.healthy || !preview.text) throw new Error('An offline copy could not be saved.');
              await saveSnapshot(link.url, preview.text);
            })
          }
        >
          {t('saveOffline')}
        </Button>
        {savedOffline && (
          <>
            <Button
              variant="quiet"
              onClick={() => state.run(async () => setOfflineText((await readSnapshot(link.url)) || ''))}
            >
              {t('readOffline')}
            </Button>
            <Button
              variant="quiet"
              onClick={() =>
                state.run(async () => {
                  await removeSnapshot(link.url);
                  setOfflineText(null);
                })
              }
            >
              {t('removeOffline')}
            </Button>
          </>
        )}
      </div>
      {offlineText !== null && (
        <section className="offline-reader">
          <h3>{t('readOffline')}</h3>
          <p className="preserve">{offlineText}</p>
        </section>
      )}
      <p className="preserve">{displayParagraphs(link.description)}</p>
      {link.note && (
        <section>
          <h3>{t('note')}</h3>
          <p className="preserve">{link.note}</p>
        </section>
      )}
      <div className="pills">
        {link.tags.map((tag) => (
          <span key={tag} className="tag">
            {tag}
          </span>
        ))}
      </div>
      <dl className="detail-facts">
        <dt>{t('collections')}</dt>
        <dd>{link.collections.join(', ') || '—'}</dd>
        <dt>{t('status')}</dt>
        <dd>{t(link.status)}</dd>
        <dt>{t('created')}</dt>
        <dd>{new Date(link.createdAt).toLocaleString()}</dd>
        <dt>{t('updated')}</dt>
        <dd>{new Date(link.updatedAt).toLocaleString()}</dd>
        <dt>{t('contentType')}</dt>
        <dd>{link.contentType}</dd>
      </dl>
    </Dialog>
  );
}
