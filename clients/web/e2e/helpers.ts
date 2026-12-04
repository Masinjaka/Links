import { expect, type Page } from '@playwright/test';
export async function guest(page: Page) {
  await page.route('https://fra.cloud.appwrite.io/v1/**', (route) =>
    route.fulfill({
      status: 401,
      json: { message: 'Sign in required', code: 401 },
      headers: {
        'access-control-allow-origin': 'http://localhost:3100',
        'access-control-allow-credentials': 'true',
      },
    }),
  );
  await page.goto('/');
  await page.getByRole('button', { name: 'Start saving' }).click();
}
export async function addLink(page: Page, title: string, url: string) {
  await page.getByRole('button', { name: 'Add link', exact: true }).click();
  const dialog = page.getByRole('dialog', { name: 'Add link' });
  await dialog.getByLabel('Web address').fill(url);
  await dialog.getByLabel('Title', { exact: true }).fill(title);
  await dialog.getByLabel('Tags', { exact: true }).fill('reading, design');
  await dialog.getByRole('button', { name: 'Done' }).click();
  await expect(dialog).not.toBeVisible();
}
/** Opens a carousel item: a collapsed item is brought into focus first, then its card opens. */
export async function openItem(page: Page, name: string) {
  const title = page.getByRole('button', { name, exact: true });
  const card = title.and(page.locator('[data-carousel-primary]'));
  await expect(title.first()).toBeVisible();
  if (!(await card.count())) await title.first().click();
  await card.first().click();
}
