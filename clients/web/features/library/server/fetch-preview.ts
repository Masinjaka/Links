import { lookup } from 'node:dns/promises';
import { request as httpRequest } from 'node:http';
import { request as httpsRequest } from 'node:https';
import type { LookupFunction } from 'node:net';
import { decodeBody } from './decode-body';
import { extractMetadata } from './extract-metadata';
import { isPublicAddress } from './public-address';

const MAX_BYTES = 1024 * 1024;
async function readPage(url: URL, redirects = 0): Promise<{ html: string; url: URL; status: number }> {
  if (
    !['http:', 'https:'].includes(url.protocol) ||
    url.username ||
    url.password ||
    (url.port && !['80', '443'].includes(url.port))
  )
    throw new Error('Use a public HTTP or HTTPS page.');
  const addresses = await lookup(url.hostname.replace(/^\[|\]$/g, ''), { all: true });
  if (!addresses.length || addresses.some((a) => !isPublicAddress(a.address)))
    throw new Error('Only public websites can be previewed.');
  // Pin the validated address for this connection, including each redirect.
  const address = addresses[0];
  const pinnedLookup: LookupFunction = (_hostname, _options, callback) => {
    callback(null, address.address, address.family);
  };
  return new Promise((resolve, reject) => {
    const request = (url.protocol === 'https:' ? httpsRequest : httpRequest)(
      url,
      {
        lookup: pinnedLookup,
        family: address.family,
        headers: { 'User-Agent': 'Rohy/1.0 (bookmark preview)', Accept: 'text/html' },
        signal: AbortSignal.timeout(8000),
        agent: false,
      },
      (response) => {
        const status = response.statusCode || 500;
        if ([301, 302, 303, 307, 308].includes(status) && response.headers.location) {
          response.resume();
          if (redirects >= 3) return reject(new Error('Too many redirects.'));
          try {
            readPage(new URL(response.headers.location, url), redirects + 1).then(resolve, reject);
          } catch {
            reject(new Error('Invalid redirect address.'));
          }
          return;
        }
        const contentType = response.headers['content-type'];
        if (!contentType?.toLowerCase().includes('text/html')) {
          response.resume();
          reject(new Error('This address does not serve a web page.'));
          return;
        }
        let size = 0;
        const chunks: Buffer[] = [];
        response.on('data', (chunk: Buffer) => {
          size += chunk.length;
          if (size > MAX_BYTES) {
            response.destroy(new Error('The page is too large to preview.'));
            return;
          }
          chunks.push(chunk);
        });
        response.on('error', reject);
        response.on('end', () =>
          resolve({ html: decodeBody(Buffer.concat(chunks), contentType), url, status }),
        );
      },
    );
    request.on('error', reject);
    request.end();
  });
}
export async function fetchPreview(value: string) {
  const page = await readPage(new URL(value));
  return {
    ...extractMetadata(page.html, page.url),
    healthy: page.status >= 200 && page.status < 400,
  };
}
