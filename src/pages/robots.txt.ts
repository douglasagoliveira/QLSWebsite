import type { APIRoute } from 'astro';
import { loadDb } from '../lib/db/store';

export const GET: APIRoute = async () => {
  const { settings } = loadDb();
  const siteUrl = (settings.seo_defaults.site_url || 'https://qls.com.au').replace(/\/+$/, '');

  const txt = `User-agent: *
Allow: /
Disallow: /admin/
Disallow: /api/

Sitemap: ${siteUrl}/sitemap.xml
`;

  return new Response(txt, {
    status: 200,
    headers: {
      'Content-Type': 'text/plain; charset=utf-8',
      'Cache-Control': 'public, max-age=3600',
    },
  });
};
