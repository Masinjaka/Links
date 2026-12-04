import { useText } from '../features/shared/i18n';
export default function OtpInput({
  code,
  onChange,
  busy,
}: {
  code: string;
  onChange: (value: string) => void;
  busy: boolean;
}) {
  const t = useText();
  return (
    <label className="otp-label">
      {t('cloudCode')}
      <span className="otp-control">
        <span className="otp-slots" aria-hidden="true">
          {Array.from({ length: 6 }, (_, index) => (
            <span key={index} data-next={index === Math.min(code.length, 5)}>
              {code[index]}
            </span>
          ))}
        </span>
        <input
          autoFocus
          required
          readOnly={busy}
          type="text"
          inputMode="numeric"
          autoComplete="one-time-code"
          pattern="[0-9]{6}"
          value={code}
          onChange={(event) => onChange(event.target.value.replace(/[^0-9]/g, '').slice(0, 6))}
        />
      </span>
    </label>
  );
}
