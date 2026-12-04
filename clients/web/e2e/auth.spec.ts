import { readFileSync } from 'node:fs';
import { test, expect } from '@playwright/test';
import { addLink, openItem } from './helpers';
test('first email-code sign-in uploads the guest library and retains it after logout', async ({ page }) => {
  let authenticated = false;
  const records = new Map<string, Record<string, unknown>>();
  const mobile = JSON.parse(
    readFileSync(new URL('../../fixtures/browser-bookmark.json', import.meta.url), 'utf8'),
  );
  records.set('mobile', {
    $id: 'mobile',
    entityKey: 'link:' + mobile.url,
    payload: JSON.stringify({ ...mobile, collections: ['MOBILE'] }),
  });
  records.set('collection', {
    $id: 'collection',
    entityKey: 'collection:MOBILE',
    payload: JSON.stringify({
      title: 'MOBILE',
      type: 'PRIVATE',
      iconKey: 'folder',
      tagName: '',
      isFavourite: false,
      isPinned: false,
      isArchived: false,
      createdAt: mobile.createdAt,
      updatedAt: mobile.updatedAt,
    }),
  });

  await page.route('https://fra.cloud.appwrite.io/v1/**', async (route) => {
    const request = route.request();
    const path = new URL(request.url()).pathname;
    const headers = {
      'access-control-allow-origin': 'http://localhost:3100',
      'access-control-allow-credentials': 'true',
      'access-control-allow-methods': '*',
      'access-control-allow-headers': request.headers()['access-control-request-headers'] || '*',
    };
    const respond = (json: unknown, status = 200) => route.fulfill({ status, json, headers });
    if (request.method() === 'OPTIONS') return route.fulfill({ status: 204, headers });
    if (path.endsWith('/tokens/email')) return respond({ userId: 'owner' });
    if (path.endsWith('/sessions/token')) {
      authenticated = true;
      return respond({ $id: 'session' });
    }
    if (path.endsWith('/sessions/current')) {
      authenticated = false;
      return route.fulfill({ status: 204, headers });
    }
    if (path.endsWith('/account'))
      return authenticated
        ? respond({ $id: 'owner', email: 'reader@example.com', emailVerification: true })
        : respond({ code: 401 }, 401);
    if (request.method() === 'PUT') {
      const data = request.postDataJSON();
      const id = path.split('/').at(-1)!;
      records.set(id, { $id: id, ...data.data });
      return respond(records.get(id));
    }
    return respond({ total: records.size, rows: [...records.values()] });
  });
  await page.goto('/');
  await page.getByRole('button', { name: 'Start saving' }).click();
  await addLink(page, 'Guest bookmark', 'https://guest.example');
  await page.getByRole('button', { name: 'Settings', exact: true }).first().click();
  await page.getByRole('button', { name: 'Sign in', exact: true }).click();
  const dialog = page.getByRole('dialog');
  await dialog.getByRole('textbox', { name: 'Email' }).fill('reader@example.com');
  await dialog.getByRole('button', { name: 'Send sign-in code' }).click();
  expect(records.size).toBe(2);
  await dialog.getByRole('textbox', { name: 'Verification code' }).fill('123456');
  await dialog.getByRole('button', { name: 'Sign in', exact: true }).click();
  await expect.poll(() => records.size).toBe(3);
  expect([...records.values()].some((record) => record.entityKey === 'link:https://guest.example')).toBe(
    true,
  );
  await page.getByRole('button', { name: 'Sign out', exact: true }).click();
  await page.getByRole('button', { name: 'Links', exact: true }).first().click();
  await expect(page.getByRole('button', { name: 'Guest bookmark', exact: true }).first()).toBeVisible();
  await expect(page.getByRole('button', { name: 'Browser reading list', exact: true }).first()).toBeVisible();
  await page.getByRole('button', { name: 'Collections', exact: true }).first().click();
  await openItem(page, 'MOBILE');
  await expect(page.getByRole('button', { name: 'Browser reading list', exact: true }).first()).toBeVisible();
  await expect(page.getByRole('button', { name: 'Guest bookmark', exact: true })).not.toBeVisible();
});
