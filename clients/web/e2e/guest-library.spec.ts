import { test, expect } from '@playwright/test';
import { guest, addLink, openItem } from './helpers';
test('guest library, collections, notes, archive/undo, CSV and offline reload', async ({ page, context }) => {
  await guest(page);
  await addLink(page, 'A saved page', 'https://example.com/reading');
  await page.reload();
  await expect(page.getByRole('button', { name: 'A saved page', exact: true }).first()).toBeVisible();
  await page.getByRole('button', { name: 'Collections', exact: true }).first().click();
  await page.getByRole('button', { name: 'Add collection' }).click();
  const editor = page.getByRole('dialog');
  await editor.getByLabel('Name', { exact: true }).fill('Study');
  await editor.getByLabel('A saved page').check();
  await editor.getByRole('button', { name: 'Done' }).click();
  await openItem(page, 'STUDY');
  await openItem(page, 'A saved page');
  await page.getByRole('button', { name: 'Edit', exact: true }).click();
  await page.getByLabel('Note', { exact: true }).fill('Remember this');
  await page.getByRole('button', { name: 'Done' }).click();
  await page.getByRole('checkbox', { name: 'Choose A saved page' }).check();
  await page.getByRole('button', { name: 'Archive', exact: true }).click();
  await expect(page.getByRole('button', { name: 'A saved page', exact: true }).first()).not.toBeVisible();
  await page.getByRole('button', { name: 'Undo', exact: true }).click();
  await expect(page.getByRole('button', { name: 'A saved page', exact: true }).first()).toBeVisible();
  await page.getByRole('button', { name: 'Settings', exact: true }).first().click();
  const downloadPromise = page.waitForEvent('download');
  await page.getByRole('button', { name: 'Export links to CSV' }).click();
  const download = await downloadPromise;
  expect(download.suggestedFilename()).toBe('rohy-links.csv');
  await page.locator('input[type=file]').setInputFiles({
    name: 'restore.csv',
    mimeType: 'text/csv',
    buffer: Buffer.from(
      'url,title,description,tags,is_archived\nhttps://second.example,Second page,Description,READING,false',
    ),
  });
  await expect(page.getByRole('status')).toContainText('Imported 1');
  await page.screenshot({ path: '/tmp/rohy-web-settings.png', fullPage: true });
  await page.getByLabel('Theme', { exact: true }).selectOption('dark');
  await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
  await page.getByRole('button', { name: 'Links', exact: true }).first().click();
  await expect(page.getByRole('button', { name: 'Second page', exact: true }).first()).toBeVisible();
  await page.evaluate(async () => {
    const registration = await navigator.serviceWorker.ready;
    if (!navigator.serviceWorker.controller)
      await new Promise((resolve) =>
        navigator.serviceWorker.addEventListener('controllerchange', resolve, { once: true }),
      );
    return !!registration.active;
  });
  await context.setOffline(true);
  await page.reload();
  await expect(page.getByRole('button', { name: 'Second page', exact: true }).first()).toBeVisible();
  await openItem(page, 'A saved page');
  await expect(page.getByText('Remember this')).toBeVisible();
});
