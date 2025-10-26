import { defineConfig } from 'vite';

export default defineConfig({
  build: { outDir: '/tmp/www.murray.eco', emptyOutDir: true },
  server: { open: false, hmr: false },
  esbuild: { legalComments: 'none' },
  publicDir: './public',
});