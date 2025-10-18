import { defineConfig, devices } from '@playwright/test';
export default defineConfig({
    testDir: './tests',
    timeout: 30_000,
    use: {
        baseURL: process.env.E2E_BASE_URL,
        trace: 'retain-on-failure',
        screenshot: 'only-on-failure',
        video: 'retain-on-failure',
    },
    projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'] } }],
});
