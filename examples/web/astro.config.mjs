// @ts-check
import { defineConfig } from 'astro/config';
import path from 'path';

import tailwindcss from '@tailwindcss/vite';

export default defineConfig({
    devToolbar: { enabled: false },
    vite: {
      resolve: {
          alias: {
              '@components': path.resolve('./src/components'),
              '@layouts':    path.resolve('./src/layouts'),
              '@cv':         path.resolve('./src/cv'),
          },
      },

      plugins: [tailwindcss()],
    },
});
