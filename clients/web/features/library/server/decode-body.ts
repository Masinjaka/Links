// Decodes a fetched HTML body with the charset the page declares, so pages served
// as windows-1252, iso-8859-1, shift_jis, … do not turn into replacement characters.
const SNIFF_BYTES = 4096;

function supported(label: string | null | undefined): string | null {
  const value = label
    ?.trim()
    .replace(/^["']|["']$/g, '')
    .toLowerCase();
  if (!value) return null;
  try {
    return new TextDecoder(value).encoding;
  } catch {
    return null;
  }
}

export function charsetFromContentType(header: string | null | undefined): string | null {
  const match = header && /charset\s*=\s*("?)([^";,\s]+)\1/i.exec(header);
  return match ? supported(match[2]) : null;
}

/** Finds <meta charset> or <meta http-equiv="Content-Type" content="…charset=…">. */
export function charsetFromMarkup(head: string): string | null {
  const direct = /<meta[^>]+charset\s*=\s*["']?\s*([\w.:-]+)/i.exec(head);
  if (direct) {
    const tag = direct[0];
    // A content attribute ("text/html; charset=…") and a charset attribute both match here.
    const fromContent = /content\s*=\s*["'][^"']*charset\s*=\s*([\w.:-]+)/i.exec(tag);
    return supported(fromContent ? fromContent[1] : direct[1]);
  }
  return null;
}

function bomCharset(bytes: Uint8Array): string | null {
  if (bytes[0] === 0xef && bytes[1] === 0xbb && bytes[2] === 0xbf) return 'utf-8';
  if (bytes[0] === 0xfe && bytes[1] === 0xff) return 'utf-16be';
  if (bytes[0] === 0xff && bytes[1] === 0xfe) return 'utf-16le';
  return null;
}

export function detectCharset(bytes: Uint8Array, contentType?: string | null): string {
  const head = new TextDecoder('windows-1252').decode(bytes.subarray(0, SNIFF_BYTES));
  return bomCharset(bytes) || charsetFromContentType(contentType) || charsetFromMarkup(head) || 'utf-8';
}

export function decodeBody(bytes: Uint8Array, contentType?: string | null): string {
  const charset = detectCharset(bytes, contentType);
  // TextDecoder strips a matching BOM; replacement characters mark invalid bytes.
  return new TextDecoder(charset).decode(bytes);
}
