import type { ButtonHTMLAttributes, ReactNode } from 'react';

export default function Button({
  children,
  variant = '',
  ...props
}: ButtonHTMLAttributes<HTMLButtonElement> & { children: ReactNode; variant?: string }) {
  return (
    <button {...props} className={['button', variant, props.className].filter(Boolean).join(' ')}>
      {children}
    </button>
  );
}
