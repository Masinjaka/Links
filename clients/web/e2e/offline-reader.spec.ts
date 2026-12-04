import { test, expect } from '@playwright/test';
import { guest, addLink, openItem } from './helpers';
test('phone layout supports offline reading, CSV failure, trash and language preferences', async ({
  page,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await guest(page);
  await addLink(page, 'Read later', 'https://read.example');
  await page.route('**/api/preview', (route) =>
    route.fulfill({
      json: {
        title: 'Read later',
        description: 'An article',
        image: null,
        healthy: true,
        text: 'Article text saved for offline reading.',
      },
    }),
  );
  await openItem(page, 'Read later');
  await page.getByRole('button', { name: 'Save offline', exact: true }).click();
  await page.getByRole('button', { name: 'Read offline', exact: true }).click();
  await expect(page.getByText('Article text saved for offline reading.')).toBeVisible();
  await page.getByRole('button', { name: 'Close', exact: true }).click();
  await page.getByRole('button', { name: 'Settings', exact: true }).first().click();
  await page
    .locator('input[type=file]')
    .setInputFiles({
      name: 'bad.csv',
      mimeType: 'text/csv',
      buffer: Buffer.from('url,title\nhttps://ok.example,Valid\njavascript:alert(1),Invalid'),
    });
  await expect(page.getByRole('status')).toContainText('Enter a web address');
  await page.getByLabel('Language', { exact: true }).selectOption('french');
  await expect(page.locator('html')).toHaveAttribute('lang', 'fr');
  await expect(page.getByRole('button', { name: 'Liens', exact: true }).first()).toBeVisible();
  await page.getByLabel('Langue', { exact: true }).selectOption('english');
  await page.getByRole('button', { name: 'Links', exact: true }).first().click();
  await expect(page.getByRole('button', { name: 'Read later', exact: true }).first()).toBeVisible();
  await expect(page.getByRole('button', { name: 'Valid', exact: true })).not.toBeVisible();
  await page.getByRole('checkbox', { name: 'Choose Read later' }).check();
  await page.getByRole('button', { name: 'Delete', exact: true }).click();
  await page.getByRole('button', { name: 'Settings', exact: true }).first().click();
  await page.getByRole('button', { name: 'Trash', exact: true }).click();
  await expect(page.getByRole('button', { name: 'Read later', exact: true }).first()).toBeVisible();
  await page.getByRole('checkbox', { name: 'Choose Read later' }).check();
  await page.getByRole('button', { name: 'Restore', exact: true }).click();
  await page.getByRole('button', { name: 'Links', exact: true }).first().click();
  await page.screenshot({ path: '/tmp/rohy-web-mobile.png', fullPage: true });
});
