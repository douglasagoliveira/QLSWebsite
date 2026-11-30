import fs from 'node:fs';
import path from 'node:path';
import type { APIRoute } from 'astro';
import { getSessionFromCookies } from '../../../lib/auth/session';
import { generateCatalogExportBuffer } from '../../../lib/import/engine';
import { recordAudit } from '../../../lib/db/store';

export const GET: APIRoute = async ({ url, cookies }) => {
  const session = getSessionFromCookies(cookies);
  if (!session) {
    return new Response('Unauthorized', { status: 401 });
  }

  const template = url.searchParams.get('template');
  if (template === 'xlsx') {
    const tplPath = path.resolve(process.cwd(), 'templates/qls_catalog_template.xlsx');
    if (fs.existsSync(tplPath)) {
      const buf = fs.readFileSync(tplPath);
      return new Response(buf, {
        status: 200,
        headers: {
          'Content-Type': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          'Content-Disposition': 'attachment; filename="qls_catalog_template.xlsx"',
        },
      });
    }
  }
  if (template === 'csv') {
    const tplPath = path.resolve(process.cwd(), 'templates/products_template.csv');
    if (fs.existsSync(tplPath)) {
      const buf = fs.readFileSync(tplPath);
      return new Response(buf, {
        status: 200,
        headers: {
          'Content-Type': 'text/csv; charset=utf-8',
          'Content-Disposition': 'attachment; filename="qls_products_template.csv"',
        },
      });
    }
  }

  const format = url.searchParams.get('format') === 'xlsx' ? 'xlsx' : 'csv';
  const status = url.searchParams.get('status') || 'all';
  const categoryId = url.searchParams.get('category')
    ? Number(url.searchParams.get('category'))
    : undefined;
  const includeCost = url.searchParams.get('include_cost') === '1';

  const result = generateCatalogExportBuffer({
    format,
    status,
    categoryId,
    includeCost,
    role: session.role,
  });

  recordAudit({
    actor_email: session.email,
    action: 'CATALOG_EXPORT',
    entity_type: 'export',
    summary: `Catálogo exportado em formato ${format.toUpperCase()} (status=${status}, custo=${includeCost && session.role === 'admin'}).`,
  });

  return new Response(result.buffer, {
    status: 200,
    headers: {
      'Content-Type': result.mime,
      'Content-Disposition': `attachment; filename="${result.filename}"`,
    },
  });
};
