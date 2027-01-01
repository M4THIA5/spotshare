import { cloudflareTest } from '@cloudflare/vitest-plugin';
import { defineConfig } from 'vitest/config';

// Les tests tournent dans le runtime Workers (Miniflare), avec les [vars]
// de wrangler.toml.
export default defineConfig({
  plugins: [
    cloudflareTest({
      wrangler: { configPath: './wrangler.toml' },
      // Prioritaire sur un .dev.vars local, où AUTH_EMULATOR vaut "true".
      miniflare: { bindings: { AUTH_EMULATOR: 'false' } },
    }),
  ],
});
