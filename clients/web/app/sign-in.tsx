import { useState, type FormEvent } from 'react';
import { finishSignIn, requestCode } from './cloud';
import OtpInput from './otp-input';
import { useText } from '../features/shared/i18n';
import { errorMessage } from '../features/library/domain/models';

export default function SignIn({ complete }: { complete: () => Promise<void> }) {
  const t = useText();
  const [email, setEmail] = useState('');
  const [challenge, setChallenge] = useState<{ address: string; id: string } | null>(null);
  const [code, setCode] = useState('');
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');

  async function submit(event: FormEvent | null, resend = false) {
    event?.preventDefault();
    if (busy) return;
    setMessage('');
    setBusy(true);
    try {
      if (!challenge || resend) {
        const address = email.trim();
        setChallenge({ address, id: await requestCode(address) });
        setCode('');
        if (resend) setMessage(t('codeSent'));
      } else {
        await finishSignIn(challenge.id, code);
        await complete();
      }
    } catch (error) {
      setMessage(errorMessage(error));
    } finally {
      setBusy(false);
    }
  }
  return (
    <section className="sign-in">
      <p>
        {challenge ? (
          <>
            {t('codeHint')} <strong>{challenge.address}</strong>.
          </>
        ) : (
          t('signInHint')
        )}
      </p>
      <form onSubmit={submit}>
        {challenge ? (
          <OtpInput code={code} busy={busy} onChange={setCode} />
        ) : (
          <label>
            {t('cloudEmail')}
            <input
              type="email"
              autoComplete="email"
              required
              value={email}
              onChange={(event) => setEmail(event.target.value)}
            />
          </label>
        )}
        <button disabled={busy || (!!challenge && code.length !== 6)}>
          {t(busy ? 'cloudConnecting' : challenge ? 'cloudSignIn' : 'cloudSendCode')}
        </button>
      </form>
      {challenge && (
        <div className="actions">
          <button className="quiet" disabled={busy} onClick={() => submit(null, true)}>
            {t('cloudResend')}
          </button>
          <button
            className="quiet"
            disabled={busy}
            onClick={() => {
              setChallenge(null);
              setCode('');
              setMessage('');
            }}
          >
            {t('cloudChangeEmail')}
          </button>
        </div>
      )}
      <p role="status">{message}</p>
    </section>
  );
}
