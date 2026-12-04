import { NextResponse } from 'next/server';
import { fetchPreview } from '../../../features/library/server/fetch-preview';

export const runtime = 'nodejs';
let active = 0;
export async function POST(request: Request) {
  if (request.headers.get('origin') !== new URL(request.url).origin) {
    return NextResponse.json({ error: 'Open Rohy to request previews.' }, { status: 403 });
  }
  if (active >= 4) return NextResponse.json({ error: 'Please try again shortly.' }, { status: 429 });
  active++;
  try {
    const reader = request.body?.getReader();
    if (!reader) throw new Error('Enter a web address.');
    const parts: Uint8Array[] = [];
    let size = 0;
    try {
      for (;;) {
        const { done, value } = await reader.read();
        if (done) break;
        size += value.byteLength;
        if (size > 4096) {
          await reader.cancel();
          break;
        }
        parts.push(value);
      }
    } finally {
      reader.releaseLock();
    }
    const input = Buffer.concat(parts).toString('utf8');
    if (size > 4096) throw new Error('The web address is too long.');
    const { url } = JSON.parse(input);
    if (typeof url !== 'string') throw new Error('Enter a web address.');
    return NextResponse.json(await fetchPreview(url), { headers: { 'Cache-Control': 'no-store' } });
  } catch (error) {
    return NextResponse.json(
      { error: error instanceof Error ? error.message : 'Preview unavailable.' },
      { status: 400 },
    );
  } finally {
    active--;
  }
}
