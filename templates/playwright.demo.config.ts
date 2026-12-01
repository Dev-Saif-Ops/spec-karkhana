// Karkhana demo recording config. Copied into each version folder.
// Runs only e2e/demo.spec.ts: one test that walks the full end-to-end flow on seeded demo data.
import { defineConfig, devices } from "@playwright/test";

export default defineConfig({
  testDir: "./e2e",
  testMatch: "demo.spec.ts",
  outputDir: "./test-results/demo",
  workers: 1,
  retries: 0,
  timeout: 15 * 60 * 1000,
  use: {
    ...devices["Desktop Chrome"],
    baseURL: "http://localhost:3000",
    viewport: { width: 1440, height: 900 },
    video: { mode: "on", size: { width: 1440, height: 900 } },
    launchOptions: { slowMo: 250 },
  },
});
