// Decides whether a saved link can be played inline and how. Pure so it can be
// unit-tested and shared by the details view and any future list badges.
export type VideoSource =
  | { kind: 'youtube'; id: string; embedUrl: string }
  | { kind: 'vimeo'; id: string; embedUrl: string }
  | { kind: 'file'; src: string; mimeType: string };

const fileTypes: Record<string, string> = {
  mp4: 'video/mp4',
  m4v: 'video/mp4',
  webm: 'video/webm',
  ogv: 'video/ogg',
  mov: 'video/quicktime',
  m3u8: 'application/vnd.apple.mpegurl',
};
const youtubeId = /^[A-Za-z0-9_-]{11}$/;

function parse(value: string | null | undefined): URL | null {
  if (!value) return null;
  try {
    const url = new URL(value.trim());
    return ['http:', 'https:'].includes(url.protocol) && !url.username && !url.password ? url : null;
  } catch {
    return null;
  }
}

/** Converts "90", "90s", "1m30s" or "1h2m3s" into seconds. */
export function parseStartTime(value: string | null): number {
  if (!value) return 0;
  if (/^\d+s?$/.test(value)) return parseInt(value, 10);
  const match = /^(?:(\d+)h)?(?:(\d+)m)?(?:(\d+)s)?$/.exec(value);
  if (!match || !match[0]) return 0;
  return +(match[1] || 0) * 3600 + +(match[2] || 0) * 60 + +(match[3] || 0);
}

function youtube(url: URL): VideoSource | null {
  const host = url.hostname.replace(/^(www|m|music)\./, '');
  const parts = url.pathname.split('/').filter(Boolean);
  let id: string | undefined;
  if (host === 'youtu.be') id = parts[0];
  else if (host === 'youtube.com' || host === 'youtube-nocookie.com') {
    if (parts[0] === 'watch') id = url.searchParams.get('v') || undefined;
    else if (['shorts', 'embed', 'live', 'v'].includes(parts[0])) id = parts[1];
  } else return null;
  if (!id || !youtubeId.test(id)) return null;
  const params = new URLSearchParams({ autoplay: '1', rel: '0', playsinline: '1' });
  const start = parseStartTime(url.searchParams.get('t') || url.searchParams.get('start'));
  if (start > 0) params.set('start', String(start));
  return {
    kind: 'youtube',
    id,
    embedUrl: `https://www.youtube-nocookie.com/embed/${id}?${params}`,
  };
}

function vimeo(url: URL): VideoSource | null {
  const host = url.hostname.replace(/^www\./, '');
  const parts = url.pathname.split('/').filter(Boolean);
  let index = -1;
  if (host === 'player.vimeo.com') index = parts[0] === 'video' && /^\d+$/.test(parts[1] || '') ? 1 : -1;
  else if (host === 'vimeo.com') index = parts.findIndex((part) => /^\d+$/.test(part));
  else return null;
  if (index < 0) return null;
  const id = parts[index];
  const params = new URLSearchParams({ autoplay: '1', dnt: '1' });
  // Unlisted videos carry a privacy hash after the ID (vimeo.com/123/abc or ?h=abc).
  const hash = url.searchParams.get('h') || (host === 'vimeo.com' ? parts[index + 1] : undefined);
  if (hash && /^[0-9a-f]+$/i.test(hash)) params.set('h', hash);
  return { kind: 'vimeo', id, embedUrl: `https://player.vimeo.com/video/${id}?${params}` };
}

function file(url: URL): VideoSource | null {
  const extension = /\.([a-z0-9]+)$/i.exec(url.pathname)?.[1]?.toLowerCase();
  const mimeType = extension ? fileTypes[extension] : undefined;
  return mimeType ? { kind: 'file', src: url.href, mimeType } : null;
}

function fromUrl(value: string | null | undefined): VideoSource | null {
  const url = parse(value);
  return url ? youtube(url) || vimeo(url) || file(url) : null;
}

/**
 * Returns how to play a link inline, or null when it is not a recognised video.
 * `metadataVideo` is the page's og:video address, used when the link itself is a page.
 */
export function videoSource(link: string, metadataVideo?: string | null): VideoSource | null {
  return fromUrl(link) || fromUrl(metadataVideo);
}
