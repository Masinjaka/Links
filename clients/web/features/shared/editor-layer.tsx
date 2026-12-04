import type { Dispatch, SetStateAction } from 'react';
import type { Editor, Confirmation } from './editor-state';
import type { LibraryState } from '../library/data/use-library';
import { useText } from './i18n';
import Dialog from './dialog';
import Button from './button';
import LinkEditor from '../library/presentation/link-editor';
import LinkDetails from '../library/presentation/link-details';
import CollectionEditor from '../collections/presentation/collection-editor';
import TagManager from '../settings/presentation/tag-manager';
import SignIn from '../../app/sign-in';
export default function EditorLayer({
  editor,
  state,
  setEditor,
  close,
  confirmation,
  setConfirmation,
}: {
  editor: Editor;
  state: LibraryState;
  setEditor: Dispatch<SetStateAction<Editor>>;
  close: () => void;
  confirmation: Confirmation | null;
  setConfirmation: Dispatch<SetStateAction<Confirmation | null>>;
}) {
  const t = useText();
  const activeDetails =
    editor?.kind === 'details' ? state.library.links.find((l) => l.url === editor.link.url) : undefined;
  return (
    <>
      {editor?.kind === 'link' && (
        <LinkEditor
          state={state}
          existing={editor.link}
          initialUrl={editor.url}
          initialTitle={editor.title}
          collections={state.library.collections}
          close={() => {
            close();
            history.replaceState(null, '', location.pathname + location.search);
          }}
        />
      )}
      {editor?.kind === 'details' && activeDetails && (
        <LinkDetails
          state={state}
          link={activeDetails}
          close={close}
          edit={() => setEditor({ kind: 'link', link: activeDetails })}
        />
      )}
      {editor?.kind === 'collection' && (
        <CollectionEditor state={state} collection={editor.collection} close={close} />
      )}
      {editor?.kind === 'tags' && <TagManager state={state} close={close} />}
      {editor?.kind === 'login' && (
        <Dialog title={t('cloudSignIn')} close={close}>
          <SignIn
            complete={async () => {
              await state.restore();
              close();
            }}
          />
        </Dialog>
      )}
      {confirmation && (
        <Dialog title={t('confirm')} close={() => setConfirmation(null)}>
          <p>{confirmation.message}</p>
          <div className="actions">
            <Button variant="quiet" onClick={() => setConfirmation(null)}>
              {t('cancel')}
            </Button>
            <Button
              variant="danger"
              disabled={state.busy}
              onClick={async () => {
                if (await state.run(confirmation.action)) setConfirmation(null);
              }}
            >
              {t('confirm')}
            </Button>
          </div>
        </Dialog>
      )}
    </>
  );
}
