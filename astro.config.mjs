import { defineConfig } from 'astro/config';
import vercel from '@astrojs/vercel';
import node from '@astrojs/node';

const isVercel = Boolean(process.env.VERCEL);

export default defineConfig({
  site: process.env.SITE_URL || 'https://qls.com.au',
  output: 'server',
  adapter: isVercel
    ? vercel()
    : node({ mode: 'standalone' }),
  security: {
    checkOrigin: false,
  },
});
