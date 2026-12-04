import { test, expect } from '@playwright/test';
import { guest, addLink } from './helpers';

test('tag removal, archived collections and permanent deletion preserve the remaining library', async ({
  page,
}) => {
  await guest(page);
  await addLink(page, 'Keep this page', 'https://keep.example');
  await page.getByRole('button', { name: 'Collections', exact: true }).first().click();
  await page.getByRole('button', { name: 'Add collection' }).click();
  const editor = page.getByRole('dialog');
  await editor.getByLabel('Name', { exact: true }).fill('Research');
  await editor.getByLabel('Keep this page').check();
  await editor.getByRole('button', { name: 'Done' }).click();
  await page.getByRole('checkbox', { name: 'Choose RESEARCH' }).check();
  await page.getByRole('button', { name: 'Archive', exact: true }).first().click();
  await page.getByRole('button', { name: 'Settings', exact: true }).first().click();
  await page.getByRole('button', { name: 'Archived', exact: true }).click();
  await page.getByRole('button', { name: 'Collections', exact: true }).last().click();
  await expect(page.getByRole('button', { name: 'RESEARCH', exact: true })).toBeVisible();
  await page.getByRole('checkbox', { name: 'Choose RESEARCH' }).check();
  await page.getByRole('button', { name: 'Restore', exact: true }).first().click();
  await page.getByRole('button', { name: 'Settings', exact: true }).first().click();
  await page.getByRole('button', { name: 'Tags', exact: true }).click();
  const tags = page.getByRole('dialog');
  await tags.getByLabel('READING', { exact: true }).check();
  await tags.getByRole('button', { name: 'Delete', exact: true }).click();
  await expect(tags.getByLabel('READING', { exact: true })).not.toBeVisible();
  await tags.getByRole('button', { name: 'Close', exact: true }).click();
  await page.getByRole('button', { name: 'Collections', exact: true }).first().click();
  await page.getByRole('checkbox', { name: 'Choose RESEARCH' }).check();
  await page.getByRole('button', { name: 'Delete permanently', exact: true }).click();
  await page.getByRole('dialog').getByRole('button', { name: 'Confirm', exact: true }).click();
  await page.getByRole('button', { name: 'Links', exact: true }).first().click();
  await expect(page.getByRole('button', { name: 'Keep this page', exact: true }).first()).toBeVisible();
  await expect(page.getByText('DESIGN', { exact: true })).toBeVisible();
  await page.getByRole('checkbox', { name: 'Choose Keep this page' }).check();
  await page.getByRole('button', { name: 'Delete', exact: true }).click();
  await page.getByRole('button', { name: 'Settings', exact: true }).first().click();
  await page.getByRole('button', { name: 'Trash', exact: true }).click();
  await page.getByRole('button', { name: 'Empty trash', exact: true }).click();
  await page.getByRole('dialog').getByRole('button', { name: 'Confirm', exact: true }).click();
  await expect(page.getByRole('button', { name: 'Keep this page', exact: true }).first()).not.toBeVisible();
});
