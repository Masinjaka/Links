import { fetchPreview } from '../data/preview';
import { saveVideoHint } from '../data/database';
import { webUrl } from '../../../app/bookmark';
import { useState } from 'react';
import type { Bookmark, Collection } from '../domain/models';
import { saveLink, tagsFromText } from '../data/mutations';
import type { LibraryState } from '../data/use-library';
import Dialog from '../../shared/dialog';
import Button from '../../shared/button';
import { useText } from '../../shared/i18n';

export default function LinkEditor({
  existing,
  initialUrl = '',
  initialTitle = '',
  collections,
  state,
  close,
}: {
  existing?: Bookmark;
  initialUrl?: string;
  initialTitle?: string;
  collections: Collection[];
  state: LibraryState;
  close: () => void;
}) {
  const t = useText();
  const [preview, setPreview] = useState<Partial<Bookmark>>({});
  const [url, setUrl] = useState(existing?.originalUrl || existing?.url || initialUrl);
  const [title, setTitle] = useState(existing?.title || initialTitle);
  const [description, setDescription] = useState(existing?.description || '');
  const [note, setNote] = useState(existing?.note || '');
  const [tags, setTags] = useState(existing?.tags.join(', ') || '');
  const [memberships, setMemberships] = useState(existing?.collections || []);
  const [order, setOrder] = useState(existing?.manualSortOrder || 0);
  return (
    <Dialog title={t(existing ? 'edit' : 'addLink')} close={close}>
      <form
        onSubmit={async (event) => {
          event.preventDefault();
          if (
            await state.run(() =>
              saveLink(
                {
                  ...preview,
                  url,
                  title,
                  description,
                  note,
                  tags: tagsFromText(tags),
                  collections: memberships,
                  manualSortOrder: order,
                },
                existing,
              ),
            )
          )
            close();
        }}
      >
        <fieldset disabled={state.busy}>
          <label>
            {t('url')}
            <input
              autoFocus
              type="url"
              required
              value={url}
              onChange={(e) => {
                setUrl(e.target.value);
                setPreview({});
              }}
            />
          </label>
          <Button
            type="button"
            variant="quiet"
            disabled={!webUrl(url)}
            onClick={() =>
              state.run(async () => {
                const data = await fetchPreview(url);
                await saveVideoHint(url.trim(), data.video);
                setTitle((value) => value || data.title);
                setDescription((value) => value || data.description);
                setPreview({
                  sourceImageUrl: data.image,
                  metadataStatus: 'completed',
                  metadataFetchedAt: Date.now(),
                  linkHealthStatus: data.healthy ? 'healthy' : 'broken',
                  linkCheckedAt: Date.now(),
                });
              })
            }
          >
            {t('metadata')}
          </Button>
          <label>
            {t('title')}
            <input value={title} onChange={(e) => setTitle(e.target.value)} />
          </label>
          <label>
            {t('description')}
            <textarea value={description} onChange={(e) => setDescription(e.target.value)} />
          </label>
          <label>
            {t('note')}
            <textarea value={note} onChange={(e) => setNote(e.target.value)} />
          </label>
          <label>
            {t('tags')}
            <input value={tags} onChange={(e) => setTags(e.target.value)} list="available-tags" />
          </label>
          <datalist id="available-tags">
            {[...new Set(state.library.links.flatMap((l) => l.tags))].map((tag) => (
              <option key={tag}>{tag}</option>
            ))}
          </datalist>
          <label>
            {t('manualOrderLabel')}
            <input type="number" value={order} onChange={(e) => setOrder(Number(e.target.value))} />
          </label>
          {collections.length > 0 && (
            <div className="choices" role="group" aria-label={t('collections')}>
              {collections.map((c) => (
                <label key={c.title} className="check">
                  <input
                    type="checkbox"
                    checked={memberships.includes(c.title)}
                    onChange={(e) =>
                      setMemberships(
                        e.target.checked
                          ? [...memberships, c.title]
                          : memberships.filter((name) => name !== c.title),
                      )
                    }
                  />
                  {c.title}
                </label>
              ))}
            </div>
          )}
          <Button type="submit">{t(state.busy ? 'saving' : 'done')}</Button>
        </fieldset>
      </form>
    </Dialog>
  );
}
