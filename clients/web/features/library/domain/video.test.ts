import test from 'node:test';
import assert from 'node:assert/strict';
import { parseStartTime, videoSource } from './video.ts';

const embed = (value: string, metadata?: string | null) => {
  const source = videoSource(value, metadata);
  return source && source.kind !== 'file' ? source.embedUrl : source?.src;
};

test('YouTube watch, short, embed, live and youtu.be links use the privacy-enhanced player', () => {
  const expected = 'https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ?autoplay=1&rel=0&playsinline=1';
  for (const url of [
    'https://www.youtube.com/watch?v=dQw4w9WgXcQ&list=x',
    'https://m.youtube.com/watch?v=dQw4w9WgXcQ',
    'https://youtu.be/dQw4w9WgXcQ',
    'https://www.youtube.com/shorts/dQw4w9WgXcQ',
    'https://www.youtube.com/embed/dQw4w9WgXcQ',
    'https://youtube.com/live/dQw4w9WgXcQ?feature=share',
    'https://music.youtube.com/watch?v=dQw4w9WgXcQ',
  ])
    assert.equal(embed(url), expected, url);
});

test('YouTube start times are kept', () => {
  assert.match(embed('https://youtu.be/dQw4w9WgXcQ?t=1m30s')!, /start=90$/);
  assert.match(embed('https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=42')!, /start=42$/);
  assert.equal(parseStartTime('1h2m3s'), 3723);
  assert.equal(parseStartTime('abc'), 0);
});

test('rejects YouTube pages that are not a single video', () => {
  for (const url of [
    'https://www.youtube.com/',
    'https://www.youtube.com/@channel',
    'https://www.youtube.com/watch?v=short',
    'https://www.youtube.com/playlist?list=PL123',
    'https://notyoutube.com/watch?v=dQw4w9WgXcQ',
  ])
    assert.equal(videoSource(url), null, url);
});

test('Vimeo links use the player with do-not-track', () => {
  assert.equal(
    embed('https://vimeo.com/76979871'),
    'https://player.vimeo.com/video/76979871?autoplay=1&dnt=1',
  );
  assert.equal(
    embed('https://vimeo.com/channels/staffpicks/76979871'),
    'https://player.vimeo.com/video/76979871?autoplay=1&dnt=1',
  );
  assert.equal(
    embed('https://player.vimeo.com/video/76979871?h=abc123'),
    'https://player.vimeo.com/video/76979871?autoplay=1&dnt=1&h=abc123',
  );
  assert.equal(
    embed('https://vimeo.com/76979871/fe12ab'),
    'https://player.vimeo.com/video/76979871?autoplay=1&dnt=1&h=fe12ab',
  );
  assert.equal(videoSource('https://vimeo.com/about'), null);
});

test('direct video files report their MIME type', () => {
  assert.deepEqual(videoSource('https://cdn.example.com/a/clip.MP4?token=1'), {
    kind: 'file',
    src: 'https://cdn.example.com/a/clip.MP4?token=1',
    mimeType: 'video/mp4',
  });
  assert.equal((videoSource('https://x.example/v.webm') as { mimeType: string }).mimeType, 'video/webm');
  assert.equal((videoSource('https://x.example/v.mov') as { mimeType: string }).mimeType, 'video/quicktime');
  assert.equal(
    (videoSource('https://x.example/live/index.m3u8') as { mimeType: string }).mimeType,
    'application/vnd.apple.mpegurl',
  );
  assert.equal(videoSource('https://x.example/article.html'), null);
  assert.equal(videoSource('https://x.example/mp4'), null);
});

test('falls back to a page og:video address and rejects unsafe schemes', () => {
  assert.equal(
    embed('https://news.example/story', 'https://cdn.example/story.mp4'),
    'https://cdn.example/story.mp4',
  );
  assert.match(
    embed('https://news.example/story', 'https://www.youtube.com/embed/dQw4w9WgXcQ')!,
    /youtube-nocookie\.com\/embed\/dQw4w9WgXcQ/,
  );
  assert.equal(videoSource('https://news.example/story', 'https://cdn.example/player.swf'), null);
  assert.equal(videoSource('javascript:alert(1)//.mp4'), null);
  assert.equal(videoSource('https://user:pass@x.example/v.mp4'), null);
  assert.equal(videoSource('not a url', null), null);
});
