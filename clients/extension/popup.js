import { api, captureUrl, defaultSite } from './config.js';

const save = document.querySelector('#save');
const notice = document.querySelector('#notice');
try {
  const [tab] = await api.tabs.query({ active: true, currentWindow: true });
  if (!tab?.url || !/^https?:\/\//i.test(tab.url)) throw new Error('Open a web page first.');
  const { site = defaultSite } = await api.storage.local.get('site');
  const destination = captureUrl(site, tab.url, tab.title || '');
  document.querySelector('#page').textContent = tab.title || tab.url;
  save.disabled = false;
  save.addEventListener('click', async () => {
    save.disabled = true;
    try {
      await api.tabs.create({ url: destination });
      window.close();
    } catch (error) {
      notice.textContent = error.message;
      save.disabled = false;
    }
  });
} catch (error) {
  document.querySelector('#page').textContent = error.message;
}
