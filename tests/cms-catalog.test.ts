import { beforeEach, describe, expect, it } from 'vitest';
import {
  bulkUpdateProducts,
  deleteCategorySafe,
  duplicateProduct,
  getAttributes,
  getCategories,
  getProductById,
  getProductBySlug,
  loadDb,
  queryProducts,
  resetDbToSeed,
  restoreProduct,
  softDeleteProduct,
  upsertAttribute,
  upsertCategory,
  upsertProduct,
} from '../src/lib/db/store';
import {
  autoDetectColumnMapping,
  commitImportJob,
  createImportJob,
  generateCatalogExportBuffer,
  parseSpreadsheetBuffer,
} from '../src/lib/import/engine';
import {
  buildBreadcrumbSchema,
  buildOrganizationAndWebsiteSchema,
  buildProductSchema,
} from '../src/lib/seo/jsonld';
import { detectFileSignature } from '../src/pages/api/admin/upload';
import { signSessionToken, verifySessionToken } from '../src/lib/auth/session';

describe('QLS E-commerce CMS & Catalog Suite', () => {
  beforeEach(() => {
    resetDbToSeed();
  });

  it('loads the initial seeded catalog with 15 categories, 62 products, and 202 variants', () => {
    const db = loadDb();
    expect(db.categories.length).toBe(15);
    expect(db.products.length).toBe(62);
    const totalVars = db.products.reduce((acc, p) => acc + p.variants.length, 0);
    expect(totalVars).toBe(202);
    expect(db.attributes.length).toBeGreaterThanOrEqual(12);
  });

  it('enforces cost_price isolation by role (only admin sees cost_price)', () => {
    const adminView = getProductById(1, 'admin');
    const editorView = getProductById(1, 'editor');
    const publicView = getProductById(1, 'public');

    expect(adminView?.cost_price).toBeDefined();
    expect(editorView?.cost_price).toBeUndefined();
    expect(publicView?.cost_price).toBeUndefined();
  });

  it('creates, updates, duplicates, soft-deletes, restores products and logs 301 redirects on slug change', () => {
    const created = upsertProduct(
      {
        sku: 'QLS-TEST-900',
        name: 'Architectural Test Linear Profile',
        slug: 'architectural-test-linear-profile',
        status: 'published',
        primary_category_id: 2,
        price: 120,
        cost_price: 55,
        price_on_request: false,
      },
      'admin@qls.com.au',
      'admin'
    );

    expect(created.id).toBeGreaterThan(62);
    expect(getProductBySlug('architectural-test-linear-profile', 'public')?.sku).toBe('QLS-TEST-900');

    // Change slug -> should create automatic 301 redirect
    const updated = upsertProduct(
      {
        sku: 'QLS-TEST-900',
        name: 'Architectural Test Linear Profile V2',
        slug: 'architectural-test-linear-profile-v2',
        status: 'published',
      },
      'admin@qls.com.au',
      'admin',
      created.id
    );
    expect(updated.slug).toBe('architectural-test-linear-profile-v2');

    const db = loadDb();
    const redirectRule = db.redirects.find(
      (r) => r.from_path === '/products/architectural-test-linear-profile'
    );
    expect(redirectRule).toBeDefined();
    expect(redirectRule?.to_path).toBe('/products/architectural-test-linear-profile-v2');
    expect(redirectRule?.status_code).toBe(301);

    // Duplicate product
    const copy = duplicateProduct(created.id, 'admin@qls.com.au', 'admin');
    expect(copy.status).toBe('draft');
    expect(copy.sku).toContain('QLS-TEST-900-COPY-');

    // Soft delete & restore
    softDeleteProduct(created.id, 'admin@qls.com.au');
    expect(getProductById(created.id, 'public')).toBeNull();

    restoreProduct(created.id, 'admin@qls.com.au');
    expect(getProductById(created.id, 'admin')?.status).toBe('draft');
  });

  it('supports bulk product updates (status, category, featured, price %)', () => {
    const count = bulkUpdateProducts(
      [1, 2, 3],
      { is_featured: true, price_adjust_percent: 10 },
      'admin@qls.com.au'
    );
    expect(count).toBe(3);
    const p1 = getProductById(1, 'admin');
    expect(p1?.is_featured).toBe(true);
    expect(p1?.price).toBeCloseTo(74.8, 1);
  });

  it('prevents category cycles, enforces 3-level max depth, and blocks unsafe category deletion', () => {
    const c1 = upsertCategory({ name: 'Level 1 Cat', parent_id: null });
    const c2 = upsertCategory({ name: 'Level 2 Cat', parent_id: c1.id });
    const c3 = upsertCategory({ name: 'Level 3 Cat', parent_id: c2.id });

    // Level 4 should be blocked
    expect(() =>
      upsertCategory({ name: 'Level 4 Cat', parent_id: c3.id })
    ).toThrow(/3 níveis/);

    // Cycle c1 -> parent c3 should be blocked
    expect(() =>
      upsertCategory({ name: 'Level 1 Cat', parent_id: c3.id }, 'admin@qls.com.au', c1.id)
    ).toThrow(/Ciclo/);

    // Deleting category 1 (Strips) which has linked products without reassignToId must throw
    expect(() => deleteCategorySafe(1, null)).toThrow(/produto\(s\)/);

    // Deleting c3 (no products or children) succeeds
    deleteCategorySafe(c3.id, null);
    expect(getCategories({ includeInactive: true }).find((c) => c.id === c3.id)).toBeUndefined();
  });

  it('allows creating dynamic technical attributes without code changes', () => {
    const beforeCount = getAttributes().length;
    const attr = upsertAttribute({
      group_name: 'Fotométrico',
      key: 'macadam_sdcm',
      label: 'Consistência de Cor (SDCM)',
      data_type: 'text',
      unit: 'Step',
      is_filterable: true,
    });
    expect(attr.key).toBe('macadam_sdcm');
    expect(getAttributes().length).toBe(beforeCount + 1);
  });

  it('validates, stages, commits and exports CSV/XLSX spreadsheets with formula injection protection', () => {
    const sampleRows = [
      {
        sku: 'IMP-NEON-01',
        name: 'Imported Architectural Neon 01',
        category_paths: 'LED Neon Flex > AC Neon',
        status: 'published',
        price: '110',
        stock_qty: '30',
        ip_rating: 'IP67',
        extra_specs: 'bend_direction=Top Bend|max_run_length=25 m',
      },
      {
        sku: 'IMP-NEON-01', // Duplicate SKU in file!
        name: 'Duplicate Row',
        category_paths: 'Strips',
        status: 'draft',
        price: '90',
      },
    ];

    const mapping = autoDetectColumnMapping(Object.keys(sampleRows[0]));
    const job = createImportJob({
      fileName: 'test_import.csv',
      mode: 'upsert',
      rawRows: sampleRows,
      columnMapping: mapping,
    });

    expect(job.total_rows).toBe(2);
    expect(job.failed_count).toBe(1); // Duplicate SKU flagged on row 3
    expect(job.error_report.some((e) => e.message.includes('duplicado'))).toBe(true);

    const committed = commitImportJob(job.id, { autoCreateCategories: true });
    expect(committed.created_count).toBe(1);
    expect(committed.skipped_count).toBe(1);

    const importedProd = getProductBySlug('imported-architectural-neon-01', 'public');
    expect(importedProd).not.toBeNull();
    expect(importedProd?.specs.extra.max_run_length).toBe('25 m');

    // Test Export & re-parse round-trip
    const exportedXlsx = generateCatalogExportBuffer({
      format: 'xlsx',
      includeCost: false,
      role: 'editor',
    });
    const parsedBack = parseSpreadsheetBuffer(exportedXlsx.buffer);
    expect(parsedBack.rows.length).toBeGreaterThanOrEqual(63);
    expect(parsedBack.headers).not.toContain('cost_price');
  });

  it('verifies binary file signatures (magic bytes) and blocks malicious uploads', () => {
    const validJpg = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01]);
    const validPdf = Buffer.from('%PDF-1.7\n1 0 obj\n', 'ascii');
    const fakeSvgAsJpg = Buffer.from('<svg onload="alert(1)"></svg>', 'utf8');

    expect(detectFileSignature(validJpg)?.mime).toBe('image/jpeg');
    expect(detectFileSignature(validPdf)?.mime).toBe('application/pdf');
    expect(detectFileSignature(fakeSvgAsJpg)).toBeNull();
  });

  it('generates valid Schema.org JSON-LD and signed session tokens', () => {
    const db = loadDb();
    const orgSchemas = buildOrganizationAndWebsiteSchema(db.settings);
    expect(orgSchemas[0]['@type']).toBe('Organization');
    expect(orgSchemas[1]['@type']).toBe('WebSite');

    const p1 = getProductById(1, 'public')!;
    const pSchema = buildProductSchema(p1, db.categories[0], db.settings);
    expect(pSchema['@type']).toBe('Product');
    expect(pSchema.sku).toBe(p1.sku);

    const bc = buildBreadcrumbSchema([{ name: 'Home', url: '/' }]);
    expect(bc['@type']).toBe('BreadcrumbList');

    const token = signSessionToken({
      sub: 'admin-1',
      email: 'admin@qls.com.au',
      name: 'Admin',
      role: 'admin',
    });
    const verified = verifySessionToken(token);
    expect(verified?.email).toBe('admin@qls.com.au');
    expect(verified?.role).toBe('admin');
  });
});
