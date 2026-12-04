import { load } from 'cheerio';
import { collapseWhitespace, decodeHtmlEntities } from '../domain/html-text';

export interface PageMetadata {
  text: string;
  title: string;
  description: string;
  image: string | null;
  video: string | null;
}

const clean = (value: string | undefined, limit: number) =>
  collapseWhitespace(decodeHtmlEntities(value || '')).slice(0, limit);

/** Extracts preview metadata and readable text from an already decoded HTML page. */
export function extractMetadata(html: string, pageUrl: URL): PageMetadata {
  const $ = load(html);
  // og:* is defined with property=, but many sites use name= (and vice versa for twitter:*).
  const meta = (...keys: string[]) => {
    for (const key of keys) {
      const value = $(`meta[property="${key}"],meta[name="${key}"],meta[itemprop="${key}"]`)
        .map((_, element) => $(element).attr('content'))
        .get()
        .find((content) => typeof content === 'string' && content.trim());
      if (value) return value;
    }
    return undefined;
  };
  const absolute = (value?: string) => {
    if (!value?.trim()) return null;
    try {
      const url = new URL(decodeHtmlEntities(value.trim()), pageUrl);
      return ['https:', 'http:'].includes(url.protocol) ? url.href : null;
    } catch {
      return null;
    }
  };
  const title = clean(meta('og:title', 'twitter:title') || $('title').first().text(), 1000);
  const description = clean(meta('og:description', 'description', 'twitter:description'), 10000);
  const image = absolute(
    meta('og:image', 'og:image:secure_url', 'og:image:url', 'twitter:image', 'twitter:image:src'),
  );
  const video = absolute(meta('og:video:secure_url', 'og:video:url', 'og:video', 'twitter:player:stream'));
  $('script,style,nav,footer,header,noscript,iframe,template,svg').remove();
  $('br').replaceWith('\n');
  $('p,h1,h2,h3,li').append('\n\n');
  const text = ($('article').first().text() || $('main').first().text() || $('body').text())
    .replace(/[^\S\n]+/g, ' ')
    .replace(/\n\s*\n/g, '\n\n')
    .trim()
    .slice(0, 500000);
  return { text, title, description, image, video };
}
