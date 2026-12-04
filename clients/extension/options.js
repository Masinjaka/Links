import { api, captureUrl, defaultSite } from './config.js';

const input = document.querySelector('input');
const notice = document.querySelector('#notice');
input.value = (await api.storage.local.get('site')).site ?? defaultSite;
document.querySelector('form').addEventListener('submit', async event => {
  event.preventDefault();
  try {
    captureUrl(input.value, 'https://example.com', '');
    await api.storage.local.set({ site: input.value });
    notice.textContent = 'Settings saved.';
  } catch (error) {
    notice.textContent = error.message;
  }
});
