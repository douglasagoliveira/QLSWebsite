import type { APIRoute } from 'astro';
import { getCategories, loadDb, queryProducts } from '../lib/db/store';

export const GET: APIRoute = async () => {
  const { settings } = loadDb();
  const siteUrl = (settings.seo_defaults.site_url || 'https://qls.com.au').replace(/\/+$/, '');
  const today = new Date().toISOString().slice(0, 10);

  const staticRoutes = [
    { loc: `${siteUrl}/`, lastmod: today, changefreq: 'weekly', priority: '1.0' },
    { loc: `${siteUrl}/produtos`, lastmod: today, changefreq: 'daily', priority: '0.9' },
    { loc: `${siteUrl}/products`, lastmod: today, changefreq: 'daily', priority: '0.9' },
    { loc: `${siteUrl}/sobre`, lastmod: today, changefreq: 'monthly', priority: '0.8' },
    { loc: `${siteUrl}/contato`, lastmod: today, changefreq: 'monthly', priority: '0.8' },
  ];

  const categories = getCategories({ includeInactive: false }).filter((c) => !c.noindex);
  const categoryRoutes = categories.map((c) => ({
    loc: `${siteUrl}/categories/${c.slug}`,
    lastmod: (c.updated_at || today).slice(0, 10),
    changefreq: 'weekly',
    priority: '0.85',
  }));

  const { items: publishedProducts } = queryProducts({
    role: 'public',
    pageSize: 5000,
  });
  const productRoutes = publishedProducts
    .filter((p) => !p.noindex)
    .map((p) => ({
      loc: `${siteUrl}/products/${p.slug}`,
      lastmod: (p.updated_at || today).slice(0, 10),
      changefreq: 'weekly',
      priority: '0.8',
    }));

  const allUrls = [...staticRoutes, ...categoryRoutes, ...productRoutes];

  const xml = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${allUrls
  .map(
    (u) => `  <url>
    <loc>${u.loc}</loc>
    <lastmod>${u.lastmod}</lastmod>
    <changefreq>${u.changefreq}</changefreq>
    <priority>${u.priority}</priority>
  </url>`
  )
  .join('\n')}
</urlset>`;

  return new Response(xml, {
    status: 200,
    headers: {
      'Content-Type': 'application/xml; charset=utf-8',
      'Cache-Control': 'public, max-age=0, s-maxage=3600, stale-while-revalidate=86400',
    },
  });
};
