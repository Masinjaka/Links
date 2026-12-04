export interface Preview {
  title: string;
  description: string;
  image: string | null;
  /** og:video address, when the page declares one. */
  video?: string | null;
  text: string;
  healthy: boolean;
}
export async function fetchPreview(url: string): Promise<Preview> {
  const response = await fetch('/api/preview', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ url }),
  });
  const result = await response.json();
  if (!response.ok) throw new Error(result.error || 'Preview unavailable.');
  return result;
}
