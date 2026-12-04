export const api = globalThis.browser ?? globalThis.chrome;
export const defaultSite = 'http://localhost:3000';

export function captureUrl(site, page, title) {
  const target = new URL(site);
  if (target.protocol !== 'https:' && !(target.protocol === 'http:' && target.hostname === 'localhost')) {
    throw new Error('Use an HTTPS address or http://localhost for local testing.');
  }
  if (target.username || target.password) throw new Error('Remove credentials from the web app address.');
  if (!['http:', 'https:'].includes(new URL(page).protocol)) throw new Error('Only web pages can be saved.');
  target.hash = new URLSearchParams({ url: page, title }).toString();
  return target.href;
}
