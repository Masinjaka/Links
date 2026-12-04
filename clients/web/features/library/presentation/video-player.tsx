import { useState } from 'react';
import { Play } from 'lucide-react';
import type { VideoSource } from '../domain/video';
import { useText } from '../../shared/i18n';

function canPlay(source: VideoSource): boolean {
  if (source.kind !== 'file' || typeof document === 'undefined') return true;
  const probe = document.createElement('video');
  // QuickTime files usually hold H.264, which browsers that report MP4 support can decode.
  return !!(
    probe.canPlayType(source.mimeType) ||
    (source.mimeType === 'video/quicktime' && probe.canPlayType('video/mp4'))
  );
}

/**
 * Shows the thumbnail with a play button; the player (iframe or <video>) is only
 * created after the user asks for it, so nothing is loaded from video hosts before.
 */
export default function VideoPlayer({
  source,
  poster,
  title,
}: {
  source: VideoSource;
  poster: string | null;
  title: string;
}) {
  const t = useText();
  const [playing, setPlaying] = useState(false);
  const [failed, setFailed] = useState(false);
  const [supported] = useState(() => canPlay(source));
  const posterImage = poster && <img src={poster} alt="" referrerPolicy="no-referrer" draggable={false} />;
  if (!supported || failed) return poster ? <div className="video-frame">{posterImage}</div> : null;
  if (!playing)
    return (
      <button
        className="video-frame video-poster"
        onClick={() => setPlaying(true)}
        aria-label={t('playVideo') + ': ' + title}
      >
        {posterImage}
        <span className="play-badge" aria-hidden="true">
          <Play size={28} fill="currentColor" />
        </span>
      </button>
    );
  if (source.kind === 'file')
    return (
      <div className="video-frame">
        <video
          src={source.src}
          poster={poster || undefined}
          controls
          playsInline
          autoPlay
          preload="metadata"
          onError={() => setFailed(true)}
        />
      </div>
    );
  return (
    <div className="video-frame">
      <iframe
        src={source.embedUrl}
        title={title}
        allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
        allowFullScreen
        referrerPolicy="strict-origin-when-cross-origin"
      />
    </div>
  );
}
