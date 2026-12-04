import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: './e2e', timeout: 45_000, fullyParallel: false,
  use: { baseURL: 'http://localhost:3100', channel: 'chromium', headless: true },
  webServer: { command: 'npm run start -- --port 3100 --hostname 127.0.0.1', url: 'http://localhost:3100', reuseExistingServer: false },
});
