import { createContext, useContext, useEffect, useRef, type ReactNode } from 'react';
import { X } from 'lucide-react';
import { useText } from './i18n';

export const NoticeContext = createContext('');

export default function Dialog({
  title,
  children,
  close,
}: {
  title: string;
  children: ReactNode;
  close: () => void;
}) {
  const ref = useRef<HTMLDialogElement>(null);
  const t = useText();
  const notice = useContext(NoticeContext);
  useEffect(() => {
    ref.current?.showModal();
  }, []);
  return (
    <dialog
      ref={ref}
      onCancel={close}
      aria-label={title}
      onClick={(event) => {
        if (event.target === ref.current) close();
      }}
    >
      <div className="dialog-heading">
        <h2>{title}</h2>
        <button className="icon-button" onClick={close} aria-label={t('close')}>
          <X size={20} />
        </button>
      </div>
      {children}
      {notice && (
        <p role="status" className="dialog-notice">
          {notice}
        </p>
      )}
    </dialog>
  );
}
