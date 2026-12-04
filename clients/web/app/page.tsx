'use client';

import { useLibrary } from '../features/library/data/use-library';
import { LanguageContext } from '../features/shared/i18n';
import { NoticeContext } from '../features/shared/dialog';
import WebApp from '../features/shared/web-app';

export default function Page() {
  const state = useLibrary();
  return (
    <LanguageContext value={state.library.preferences.language || 'english'}>
      <NoticeContext value={state.notice}>
        <WebApp state={state} />
      </NoticeContext>
    </LanguageContext>
  );
}
