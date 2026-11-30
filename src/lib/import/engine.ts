import * as XLSX from 'xlsx';
import type {
  ImportJob,
  ImportRowError,
  ImportStagingRow,
  Product,
  UserRole,
} from '../../types/catalog';
import {
  getCategories,
  loadDb,
  recordAudit,
  saveDb,
  upsertCategory,
  upsertProduct,
} from '../db/store';
import { slugify } from '../validation/schemas';

export const STANDARD_PRODUCT_COLUMNS = [
  { field: 'sku', label: 'SKU / Código Interno *', aliases: ['sku', 'codigo', 'code', 'product_sku'] },
  { field: 'name', label: 'Nome do Produto *', aliases: ['name', 'nome', 'title', 'produto', 'product_name'] },
  { field: 'slug', label: 'Slug (URL)', aliases: ['slug', 'url', 'handle'] },
  { field: 'subtitle', label: 'Subtítulo', aliases: ['subtitle', 'subtitulo', 'serie'] },
  { field: 'status', label: 'Status (draft/published/archived)', aliases: ['status', 'situacao', 'estado'] },
  { field: 'brand', label: 'Marca', aliases: ['brand', 'marca'] },
  { field: 'category_paths', label: 'Categoria(s) (Ex.: LED Neon Flex > AC Neon)', aliases: ['category_paths', 'category', 'categoria', 'categorias', 'category_path'] },
  { field: 'short_description', label: 'Descrição Curta', aliases: ['short_description', 'descricao_curta', 'resumo', 'summary'] },
  { field: 'description', label: 'Descrição Completa', aliases: ['description', 'descricao', 'descricao_completa'] },
  { field: 'highlights', label: 'Destaques do Card (separados por |)', aliases: ['highlights', 'destaques', 'specs'] },
  { field: 'tags', label: 'Tags (separadas por |)', aliases: ['tags', 'palavras_chave'] },
  { field: 'price', label: 'Preço de Venda', aliases: ['price', 'preco', 'valor'] },
  { field: 'sale_price', label: 'Preço Promocional', aliases: ['sale_price', 'preco_promocional', 'compare_at_price'] },
  { field: 'cost_price', label: 'Preço de Custo (Admin)', aliases: ['cost_price', 'custo', 'preco_custo'] },
  { field: 'price_on_request', label: 'Preço Sob Consulta (TRUE/FALSE)', aliases: ['price_on_request', 'sob_consulta'] },
  { field: 'stock_qty', label: 'Estoque Disponível', aliases: ['stock_qty', 'estoque', 'stock', 'quantidade'] },
  { field: 'unit', label: 'Unidade (unit/m/roll)', aliases: ['unit', 'unidade'] },
  { field: 'cct_min', label: 'CCT Mínimo (K)', aliases: ['cct_min', 'kelvin_min'] },
  { field: 'cct_max', label: 'CCT Máximo (K)', aliases: ['cct_max', 'kelvin_max'] },
  { field: 'cri', label: 'CRI / IRC', aliases: ['cri', 'irc'] },
  { field: 'lumens_per_m', label: 'Fluxo Luminoso (lm/m)', aliases: ['lumens_per_m', 'lumens', 'fluxo_luminoso'] },
  { field: 'watts_per_m', label: 'Potência (W/m)', aliases: ['watts_per_m', 'watts', 'potencia'] },
  { field: 'voltage', label: 'Tensão / Voltagem', aliases: ['voltage', 'tensao', 'voltagem'] },
  { field: 'ip_rating', label: 'Grau IP (Ex.: IP67)', aliases: ['ip_rating', 'ip', 'grau_ip'] },
  { field: 'material', label: 'Material', aliases: ['material'] },
  { field: 'finish', label: 'Acabamento / Cor', aliases: ['finish', 'acabamento'] },
  { field: 'warranty_years', label: 'Garantia (Anos)', aliases: ['warranty_years', 'garantia'] },
  { field: 'extra_specs', label: 'Atributos Extras (chave=valor|...)', aliases: ['extra_specs', 'atributos', 'attributes'] },
  { field: 'image_main', label: 'URL da Imagem Principal', aliases: ['image_main', 'featured_image_url', 'imagem', 'image_url'] },
  { field: 'image_main_alt', label: 'Texto ALT da Imagem', aliases: ['image_main_alt', 'alt', 'image_alt'] },
  { field: 'seo_title', label: 'SEO Meta Title', aliases: ['seo_title', 'meta_title'] },
  { field: 'seo_description', label: 'SEO Meta Description', aliases: ['seo_description', 'meta_description'] },
  { field: 'seo_keywords', label: 'SEO Keywords (separadas por |)', aliases: ['seo_keywords', 'keywords'] },
  { field: 'focus_keyword', label: 'Palavra-Chave Principal', aliases: ['focus_keyword'] },
];

export function parseSpreadsheetBuffer(buffer: Buffer): {
  headers: string[];
  rows: Record<string, string>[];
  sheetNames: string[];
} {
  const workbook = XLSX.read(buffer, { type: 'buffer', raw: false });
  const sheetNames = workbook.SheetNames;
  // Prefer 'products' sheet if present, otherwise first sheet
  const targetSheetName =
    sheetNames.find((n) => n.toLowerCase().includes('product')) || sheetNames[0];
  const sheet = workbook.Sheets[targetSheetName];
  const jsonRows = XLSX.utils.sheet_to_json<Record<string, any>>(sheet, {
    defval: '',
    raw: false,
  });

  const headers =
    jsonRows.length > 0
      ? Object.keys(jsonRows[0]).map((h) => h.trim())
      : [];

  const rows = jsonRows.map((r) => {
    const clean: Record<string, string> = {};
    for (const [k, v] of Object.entries(r)) {
      clean[k.trim()] = String(v ?? '').trim();
    }
    return clean;
  });

  return { headers, rows, sheetNames };
}

export function autoDetectColumnMapping(fileHeaders: string[]): Record<string, string> {
  const mapping: Record<string, string> = {};
  for (const colDef of STANDARD_PRODUCT_COLUMNS) {
    const match = fileHeaders.find((h) => {
      const norm = h.trim().toLowerCase().replace(/[^a-z0-9_]/g, '_');
      return colDef.aliases.includes(norm) || norm === colDef.field;
    });
    if (match) {
      mapping[colDef.field] = match;
    }
  }
  return mapping;
}

export function validateAndStageImportRows(
  rawRows: Record<string, string>[],
  columnMapping: Record<string, string>,
  mode: 'create' | 'update' | 'upsert'
): {
  stagingRows: ImportStagingRow[];
  errorReport: ImportRowError[];
} {
  const db = loadDb();
  const existingSkus = new Map(
    db.products.filter((p) => !p.deleted_at).map((p) => [p.sku.toLowerCase(), p])
  );
  const categories = getCategories({ includeInactive: true });
  const catNamesSet = new Set(categories.map((c) => c.name.toLowerCase()));
  const catSlugsSet = new Set(categories.map((c) => c.slug.toLowerCase()));

  const seenSkusInFile = new Map<string, number>();
  const stagingRows: ImportStagingRow[] = [];
  const errorReport: ImportRowError[] = [];

  const getVal = (raw: Record<string, string>, field: string): string => {
    const colName = columnMapping[field];
    if (colName && raw[colName] !== undefined) return String(raw[colName]).trim();
    if (raw[field] !== undefined) return String(raw[field]).trim();
    return '';
  };

  rawRows.forEach((raw, idx) => {
    const rowNum = idx + 2; // Line 1 is header
    const rowErrors: ImportRowError[] = [];

    const sku = getVal(raw, 'sku');
    const name = getVal(raw, 'name');
    const slug = slugify(getVal(raw, 'slug') || name || sku);
    const statusRaw = getVal(raw, 'status').toLowerCase() || 'draft';
    const catPathRaw = getVal(raw, 'category_paths') || 'LED Neon Flex';
    const priceRaw = getVal(raw, 'price');
    const costRaw = getVal(raw, 'cost_price');
    const stockRaw = getVal(raw, 'stock_qty');
    const cctMinRaw = getVal(raw, 'cct_min');
    const cctMaxRaw = getVal(raw, 'cct_max');
    const criRaw = getVal(raw, 'cri');
    const ipRaw = getVal(raw, 'ip_rating');
    const seoTitleRaw = getVal(raw, 'seo_title');
    const seoDescRaw = getVal(raw, 'seo_description');

    // 1. Mandatory fields
    if (!sku) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.sku || 'sku',
        message: 'Campo obrigatório SKU está vazio.',
        severity: 'error',
      });
    }
    if (!name) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.name || 'name',
        message: 'Campo obrigatório Nome do Produto está vazio.',
        severity: 'error',
      });
    }

    // 2. Duplicate SKU inside the file
    if (sku) {
      const skuLower = sku.toLowerCase();
      if (seenSkusInFile.has(skuLower)) {
        rowErrors.push({
          row: rowNum,
          column: columnMapping.sku || 'sku',
          message: `SKU "${sku}" duplicado na planilha (já apareceu na linha ${seenSkusInFile.get(skuLower)}).`,
          severity: 'error',
        });
      } else {
        seenSkusInFile.set(skuLower, rowNum);
      }
    }

    // 3. Mode conflict vs existing products in DB
    const existsInDb = sku ? existingSkus.has(sku.toLowerCase()) : false;
    let action: 'create' | 'update' | 'skip' = existsInDb ? 'update' : 'create';

    if (mode === 'create' && existsInDb) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.sku || 'sku',
        message: `SKU "${sku}" já existe no banco e o modo selecionado é "Apenas Criar Novos".`,
        severity: 'error',
      });
      action = 'skip';
    } else if (mode === 'update' && !existsInDb) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.sku || 'sku',
        message: `SKU "${sku}" não existe no banco e o modo selecionado é "Apenas Atualizar Existentes".`,
        severity: 'error',
      });
      action = 'skip';
    }

    // 4. Category existence check
    const leafCatName = catPathRaw.split('>').map((s) => s.trim()).filter(Boolean).pop() || 'Strips';
    const catFound =
      catNamesSet.has(leafCatName.toLowerCase()) ||
      catSlugsSet.has(slugify(leafCatName));

    if (!catFound) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.category_paths || 'category_paths',
        message: `Categoria "${catPathRaw}" ainda não existe (será criada automaticamente ao confirmar se permitido).`,
        severity: 'warning',
      });
    }

    // 5. Numeric & format validations
    if (priceRaw && (isNaN(Number(priceRaw)) || Number(priceRaw) < 0)) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.price || 'price',
        message: `Preço inválido: "${priceRaw}". Use valor numérico positivo.`,
        severity: 'error',
      });
    }
    if (stockRaw && (isNaN(Number(stockRaw)) || Number(stockRaw) < 0)) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.stock_qty || 'stock_qty',
        message: `Estoque inválido: "${stockRaw}".`,
        severity: 'error',
      });
    }
    if (criRaw && (isNaN(Number(criRaw)) || Number(criRaw) < 0 || Number(criRaw) > 100)) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.cri || 'cri',
        message: `CRI deve estar entre 0 e 100 (recebido: "${criRaw}").`,
        severity: 'error',
      });
    }
    if (ipRaw && !/^IP[0-9X]{2}[A-Z]?$/i.test(ipRaw)) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.ip_rating || 'ip_rating',
        message: `Formato de Grau IP inválido: "${ipRaw}" (esperado ex.: IP67).`,
        severity: 'error',
      });
    }
    if (seoTitleRaw && seoTitleRaw.length > 70) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.seo_title || 'seo_title',
        message: `Meta Title possui ${seoTitleRaw.length} caracteres (recomendado máx. 70; será truncado).`,
        severity: 'warning',
      });
    }
    if (seoDescRaw && seoDescRaw.length > 170) {
      rowErrors.push({
        row: rowNum,
        column: columnMapping.seo_description || 'seo_description',
        message: `Meta Description possui ${seoDescRaw.length} caracteres (recomendado máx. 170; será truncada).`,
        severity: 'warning',
      });
    }

    const hasBlockingError = rowErrors.some((e) => e.severity === 'error');
    errorReport.push(...rowErrors);

    const normalized = {
      sku,
      name,
      slug,
      subtitle: getVal(raw, 'subtitle') || null,
      status: ['draft', 'published', 'archived'].includes(statusRaw) ? statusRaw : 'draft',
      brand: getVal(raw, 'brand') || 'QLS',
      category_paths: catPathRaw,
      short_description: getVal(raw, 'short_description') || null,
      description: getVal(raw, 'description') || null,
      highlights: getVal(raw, 'highlights')
        ? getVal(raw, 'highlights').split('|').map((s) => s.trim()).filter(Boolean)
        : [],
      tags: getVal(raw, 'tags')
        ? getVal(raw, 'tags').split('|').map((s) => s.trim()).filter(Boolean)
        : [],
      price: priceRaw ? Number(priceRaw) : null,
      sale_price: getVal(raw, 'sale_price') ? Number(getVal(raw, 'sale_price')) : null,
      cost_price: costRaw ? Number(costRaw) : null,
      price_on_request: getVal(raw, 'price_on_request').toUpperCase() !== 'FALSE',
      stock_qty: stockRaw ? Number(stockRaw) : 0,
      unit: getVal(raw, 'unit') || 'm',
      cct_min: cctMinRaw ? Number(cctMinRaw) : null,
      cct_max: cctMaxRaw ? Number(cctMaxRaw) : null,
      cri: criRaw ? Number(criRaw) : 90,
      lumens_per_m: getVal(raw, 'lumens_per_m') ? Number(getVal(raw, 'lumens_per_m')) : null,
      watts_per_m: getVal(raw, 'watts_per_m') ? Number(getVal(raw, 'watts_per_m')) : null,
      voltage: getVal(raw, 'voltage') || null,
      ip_rating: ipRaw ? ipRaw.toUpperCase() : 'IP67',
      material: getVal(raw, 'material') || null,
      finish: getVal(raw, 'finish') || null,
      warranty_years: getVal(raw, 'warranty_years') ? Number(getVal(raw, 'warranty_years')) : 5,
      extra_specs: getVal(raw, 'extra_specs'),
      image_main: getVal(raw, 'image_main') || null,
      image_main_alt: getVal(raw, 'image_main_alt') || null,
      seo_title: seoTitleRaw ? seoTitleRaw.slice(0, 70) : null,
      seo_description: seoDescRaw ? seoDescRaw.slice(0, 170) : null,
      seo_keywords: getVal(raw, 'seo_keywords')
        ? getVal(raw, 'seo_keywords').split('|').map((s) => s.trim()).filter(Boolean)
        : [],
      focus_keyword: getVal(raw, 'focus_keyword') || null,
    };

    stagingRows.push({
      row_number: rowNum,
      raw,
      normalized,
      errors: rowErrors,
      action,
      status: hasBlockingError ? 'invalid' : 'valid',
    });
  });

  return { stagingRows, errorReport };
}

export function createImportJob(params: {
  fileName: string;
  mode: 'create' | 'update' | 'upsert';
  rawRows: Record<string, string>[];
  columnMapping: Record<string, string>;
  actorEmail?: string;
}): ImportJob {
  const db = loadDb();
  const nextId = db.import_jobs.reduce((max, j) => Math.max(max, j.id), 0) + 1;
  const { stagingRows, errorReport } = validateAndStageImportRows(
    params.rawRows,
    params.columnMapping,
    params.mode
  );

  const job: ImportJob = {
    id: nextId,
    entity: 'products',
    file_name: params.fileName,
    mode: params.mode,
    status: 'ready',
    total_rows: stagingRows.length,
    created_count: 0,
    updated_count: 0,
    skipped_count: 0,
    failed_count: stagingRows.filter((r) => r.status === 'invalid').length,
    error_report: errorReport,
    column_mapping: params.columnMapping,
    rows: stagingRows,
    created_by: params.actorEmail || 'admin@qls.com.au',
    created_at: new Date().toISOString(),
    finished_at: null,
  };

  db.import_jobs.unshift(job);
  saveDb(db);

  recordAudit({
    actor_email: params.actorEmail,
    action: 'IMPORT_STAGED',
    entity_type: 'import',
    entity_id: job.id,
    summary: `Planilha "${job.file_name}" analisada (${job.total_rows} linhas, ${job.failed_count} com erros bloqueantes).`,
  });

  return job;
}

export function resolveOrCreateCategoryPath(
  categoryPath: string,
  autoCreateCategories: boolean,
  actorEmail = 'admin@qls.com.au'
): number {
  const parts = (categoryPath || 'Strips')
    .split('>')
    .map((s) => s.trim())
    .filter(Boolean);

  let parentId: number | null = null;
  let lastCatId = 1;

  for (const partName of parts) {
    const allCats = getCategories({ includeInactive: true });
    const existing = allCats.find(
      (c) =>
        c.name.toLowerCase() === partName.toLowerCase() ||
        c.slug === slugify(partName)
    );
    if (existing) {
      lastCatId = existing.id;
      parentId = existing.id;
    } else if (autoCreateCategories) {
      const created = upsertCategory(
        {
          name: partName,
          parent_id: parentId,
          is_active: true,
        },
        actorEmail
      );
      lastCatId = created.id;
      parentId = created.id;
    }
  }

  return lastCatId;
}

export function commitImportJob(
  jobId: number,
  options: {
    autoCreateCategories?: boolean;
    actorEmail?: string;
    actorRole?: UserRole;
  } = {}
): ImportJob {
  const db = loadDb();
  const job = db.import_jobs.find((j) => j.id === jobId);
  if (!job) throw new Error('Job de importação não encontrado.');

  const actorEmail = options.actorEmail || 'admin@qls.com.au';
  const actorRole = options.actorRole || 'admin';
  const autoCreateCats = options.autoCreateCategories ?? true;

  let createdCount = 0;
  let updatedCount = 0;
  let skippedCount = 0;
  let failedCount = 0;

  for (const row of job.rows) {
    if (row.status === 'invalid' || row.action === 'skip') {
      skippedCount++;
      continue;
    }

    try {
      const n = row.normalized;
      const primaryCatId = resolveOrCreateCategoryPath(
        n.category_paths,
        autoCreateCats,
        actorEmail
      );

      const extra: Record<string, any> = {};
      if (n.extra_specs) {
        String(n.extra_specs)
          .split('|')
          .forEach((pair) => {
            const eq = pair.indexOf('=');
            if (eq > 0) {
              extra[pair.slice(0, eq).trim()] = pair.slice(eq + 1).trim();
            }
          });
      }

      const existingProd = db.products.find(
        (p) => !p.deleted_at && p.sku.toLowerCase() === String(n.sku).toLowerCase()
      );

      upsertProduct(
        {
          sku: n.sku,
          name: n.name,
          slug: n.slug,
          subtitle: n.subtitle,
          status: n.status,
          brand: n.brand,
          primary_category_id: primaryCatId,
          category_ids: [primaryCatId],
          short_description: n.short_description,
          description: n.description ? `<p>${n.description}</p>` : undefined,
          highlights: n.highlights?.length ? n.highlights : undefined,
          tags: n.tags?.length ? n.tags : undefined,
          price: n.price,
          sale_price: n.sale_price,
          cost_price: n.cost_price,
          price_on_request: n.price_on_request,
          stock_qty: n.stock_qty,
          unit: n.unit,
          featured_image_url:
            n.image_main ||
            existingProd?.featured_image_url ||
            `/img/products/catalog/qls-${String(n.sku).toLowerCase()}-${n.slug}-led-neon-flex.jpg`,
          featured_image_alt: n.image_main_alt || `${n.name} - QLS`,
          seo_title: n.seo_title,
          seo_description: n.seo_description,
          seo_keywords: n.seo_keywords,
          focus_keyword: n.focus_keyword,
          specs: {
            cct_min: n.cct_min,
            cct_max: n.cct_max,
            cri: n.cri,
            lumens_per_m: n.lumens_per_m,
            watts_per_m: n.watts_per_m,
            voltage: n.voltage,
            ip_rating: n.ip_rating,
            material: n.material,
            finish: n.finish,
            warranty_years: n.warranty_years,
            dimming_protocol: ['DALI', '0-10V', 'TRIAC'],
            certifications: ['RCM', 'CE'],
            extra,
          },
        },
        actorEmail,
        actorRole,
        existingProd?.id
      );

      row.status = 'imported';
      if (existingProd) {
        updatedCount++;
      } else {
        createdCount++;
      }
    } catch (e) {
      row.status = 'failed';
      row.errors.push({
        row: row.row_number,
        column: 'commit',
        message: (e as Error).message,
        severity: 'error',
      });
      failedCount++;
    }
  }

  job.created_count = createdCount;
  job.updated_count = updatedCount;
  job.skipped_count = skippedCount;
  job.failed_count = failedCount;
  job.status = 'completed';
  job.finished_at = new Date().toISOString();
  saveDb(db);

  recordAudit({
    actor_email: actorEmail,
    action: 'IMPORT_COMMITTED',
    entity_type: 'import',
    entity_id: job.id,
    summary: `Importação "${job.file_name}" concluída: ${createdCount} criados, ${updatedCount} atualizados, ${skippedCount} ignorados, ${failedCount} falhas.`,
  });

  return job;
}

// -----------------------------------------------------------------------------
// Export Engine (CSV & XLSX with formula injection protection)
// -----------------------------------------------------------------------------

function sanitizeCellForSpreadsheet(value: any): string {
  if (value === null || value === undefined) return '';
  const str = String(value);
  // Prevent CSV/Excel formula injection
  if (/^[=+\-@]/.test(str)) {
    return `'${str}`;
  }
  return str;
}

export function generateCatalogExportBuffer(options: {
  format: 'csv' | 'xlsx';
  status?: string;
  categoryId?: number;
  includeCost?: boolean;
  role: UserRole;
}): { buffer: Buffer; mime: string; filename: string } {
  const db = loadDb();
  const catMap = new Map(db.categories.map((c) => [c.id, c.name]));
  const canSeeCost = options.role === 'admin' && options.includeCost;

  const prods = db.products.filter((p) => {
    if (p.deleted_at) return false;
    if (options.status && options.status !== 'all' && p.status !== options.status) return false;
    if (options.categoryId && p.primary_category_id !== options.categoryId) return false;
    return true;
  });

  const exportRows = prods.map((p) => {
    const extraStr = Object.entries(p.specs?.extra || {})
      .map(([k, v]) => `${k}=${v}`)
      .join('|');

    const row: Record<string, string> = {
      sku: sanitizeCellForSpreadsheet(p.sku),
      name: sanitizeCellForSpreadsheet(p.name),
      slug: sanitizeCellForSpreadsheet(p.slug),
      subtitle: sanitizeCellForSpreadsheet(p.subtitle || ''),
      status: sanitizeCellForSpreadsheet(p.status),
      product_type: sanitizeCellForSpreadsheet(p.product_type),
      brand: sanitizeCellForSpreadsheet(p.brand),
      category_paths: sanitizeCellForSpreadsheet(
        p.primary_category_id ? catMap.get(p.primary_category_id) || '' : ''
      ),
      short_description: sanitizeCellForSpreadsheet(p.short_description || ''),
      description: sanitizeCellForSpreadsheet((p.description || '').replace(/<\/?[^>]+(>|$)/g, '')),
      highlights: sanitizeCellForSpreadsheet((p.highlights || []).join('|')),
      tags: sanitizeCellForSpreadsheet((p.tags || []).join('|')),
      is_featured: p.is_featured ? 'TRUE' : 'FALSE',
      position: String(p.position),
      currency: sanitizeCellForSpreadsheet(p.currency),
      price: p.price != null ? String(p.price) : '',
      sale_price: p.sale_price != null ? String(p.sale_price) : '',
      price_on_request: p.price_on_request ? 'TRUE' : 'FALSE',
    };

    if (canSeeCost) {
      row.cost_price = p.cost_price != null ? String(p.cost_price) : '';
    }

    Object.assign(row, {
      unit: sanitizeCellForSpreadsheet(p.unit),
      stock_qty: String(p.stock_qty),
      low_stock_threshold: String(p.low_stock_threshold),
      cct_min: p.specs?.cct_min != null ? String(p.specs.cct_min) : '',
      cct_max: p.specs?.cct_max != null ? String(p.specs.cct_max) : '',
      cri: p.specs?.cri != null ? String(p.specs.cri) : '',
      lumens_per_m: p.specs?.lumens_per_m != null ? String(p.specs.lumens_per_m) : '',
      watts_per_m: p.specs?.watts_per_m != null ? String(p.specs.watts_per_m) : '',
      voltage: sanitizeCellForSpreadsheet(p.specs?.voltage || ''),
      ip_rating: sanitizeCellForSpreadsheet(p.specs?.ip_rating || ''),
      material: sanitizeCellForSpreadsheet(p.specs?.material || ''),
      finish: sanitizeCellForSpreadsheet(p.specs?.finish || ''),
      warranty_years: p.specs?.warranty_years != null ? String(p.specs.warranty_years) : '',
      extra_specs: sanitizeCellForSpreadsheet(extraStr),
      image_main: sanitizeCellForSpreadsheet(p.featured_image_url || ''),
      image_main_alt: sanitizeCellForSpreadsheet(p.featured_image_alt || ''),
      seo_title: sanitizeCellForSpreadsheet(p.seo_title || ''),
      seo_description: sanitizeCellForSpreadsheet(p.seo_description || ''),
      seo_keywords: sanitizeCellForSpreadsheet((p.seo_keywords || []).join('|')),
      focus_keyword: sanitizeCellForSpreadsheet(p.focus_keyword || ''),
    });

    return row;
  });

  const worksheet = XLSX.utils.json_to_sheet(exportRows);
  const workbook = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(workbook, worksheet, 'products');

  const dateTag = new Date().toISOString().slice(0, 10);
  if (options.format === 'xlsx') {
    const buf = XLSX.write(workbook, { type: 'buffer', bookType: 'xlsx' }) as Buffer;
    return {
      buffer: buf,
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      filename: `qls-catalog-export-${dateTag}.xlsx`,
    };
  } else {
    const csvStr = XLSX.utils.sheet_to_csv(worksheet);
    return {
      buffer: Buffer.from(csvStr, 'utf8'),
      mime: 'text/csv; charset=utf-8',
      filename: `qls-catalog-export-${dateTag}.csv`,
    };
  }
}
