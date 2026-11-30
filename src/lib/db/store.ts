import fs from 'node:fs';
import path from 'node:path';
import type {
  AttributeDefinition,
  AuditLogEntry,
  Banner,
  Category,
  ImportJob,
  Product,
  QuoteRequest,
  RedirectRule,
  SiteSettings,
  StaffUser,
  UserRole,
} from '../../types/catalog';
import { slugify } from '../validation/schemas';

export interface CatalogDatabaseState {
  users: StaffUser[];
  settings: SiteSettings;
  categories: Category[];
  attributes: AttributeDefinition[];
  products: Product[];
  redirects: RedirectRule[];
  banners: Banner[];
  quotes: QuoteRequest[];
  import_jobs: ImportJob[];
  audit_log: AuditLogEntry[];
}

const SEED_PATH = path.resolve(process.cwd(), 'data/qls-catalog.seed.json');
const LOCAL_DB_PATH = path.resolve(process.cwd(), 'data/qls-catalog.local.json');

let memoryCache: CatalogDatabaseState | null = null;

function clone<T>(obj: T): T {
  return JSON.parse(JSON.stringify(obj));
}

export function loadDb(): CatalogDatabaseState {
  if (memoryCache) {
    return memoryCache;
  }
  try {
    if (fs.existsSync(LOCAL_DB_PATH)) {
      const raw = fs.readFileSync(LOCAL_DB_PATH, 'utf8');
      memoryCache = JSON.parse(raw) as CatalogDatabaseState;
      return memoryCache;
    }
    if (fs.existsSync(SEED_PATH)) {
      const raw = fs.readFileSync(SEED_PATH, 'utf8');
      memoryCache = JSON.parse(raw) as CatalogDatabaseState;
      saveDb(memoryCache);
      return memoryCache;
    }
  } catch (e) {
    console.warn('Fallback to in-memory seed:', (e as Error).message);
  }
  throw new Error('Catalog seed database not found at ' + SEED_PATH);
}

export function saveDb(state: CatalogDatabaseState): void {
  memoryCache = state;
  try {
    const dir = path.dirname(LOCAL_DB_PATH);
    if (!fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
    }
    fs.writeFileSync(LOCAL_DB_PATH, JSON.stringify(state, null, 2), 'utf8');
  } catch {
    // On read-only serverless filesystems (e.g. Vercel preview without Supabase), keep state in memoryCache
  }
}

export function resetDbToSeed(): CatalogDatabaseState {
  const raw = fs.readFileSync(SEED_PATH, 'utf8');
  memoryCache = JSON.parse(raw) as CatalogDatabaseState;
  saveDb(memoryCache);
  return memoryCache;
}

// -----------------------------------------------------------------------------
// Audit Log & Redirect Helpers
// -----------------------------------------------------------------------------

export function recordAudit(params: {
  actor_id?: string | null;
  actor_email?: string;
  action: string;
  entity_type: string;
  entity_id?: string | number | null;
  summary: string;
  old_data?: Record<string, any> | null;
  new_data?: Record<string, any> | null;
  changed_fields?: string[];
}): AuditLogEntry {
  const db = loadDb();
  const nextId = db.audit_log.reduce((max, a) => Math.max(max, a.id), 0) + 1;
  const entry: AuditLogEntry = {
    id: nextId,
    actor_id: params.actor_id || null,
    actor_email: params.actor_email || 'admin@qls.com.au',
    action: params.action,
    entity_type: params.entity_type,
    entity_id: params.entity_id != null ? String(params.entity_id) : null,
    summary: params.summary,
    old_data: params.old_data || null,
    new_data: params.new_data || null,
    changed_fields: params.changed_fields || [],
    created_at: new Date().toISOString(),
  };
  db.audit_log.unshift(entry);
  if (db.audit_log.length > 500) {
    db.audit_log = db.audit_log.slice(0, 500);
  }
  saveDb(db);
  return entry;
}

export function registerSlugRedirect(prefix: '/products/' | '/categories/', oldSlug: string, newSlug: string): void {
  if (!oldSlug || !newSlug || oldSlug === newSlug) return;
  const db = loadDb();
  const fromPath = `${prefix}${oldSlug}`;
  const toPath = `${prefix}${newSlug}`;

  // Avoid redirect loop: remove any redirect originating from new path
  db.redirects = db.redirects.filter((r) => r.from_path !== toPath);

  const existing = db.redirects.find((r) => r.from_path === fromPath);
  if (existing) {
    existing.to_path = toPath;
    existing.status_code = 301;
    existing.is_active = true;
  } else {
    const nextId = db.redirects.reduce((max, r) => Math.max(max, r.id), 0) + 1;
    db.redirects.push({
      id: nextId,
      from_path: fromPath,
      to_path: toPath,
      status_code: 301,
      is_active: true,
      created_at: new Date().toISOString(),
    });
  }

  // Collapse redirect chains: if A -> oldPath, update to A -> newPath
  for (const r of db.redirects) {
    if (r.to_path === fromPath) {
      r.to_path = toPath;
    }
  }
  saveDb(db);
}

// -----------------------------------------------------------------------------
// Role & Cost Isolation
// -----------------------------------------------------------------------------

export function sanitizeProductForRole(product: Product, role?: UserRole | 'public'): Product {
  const copy = clone(product);
  if (role !== 'admin') {
    delete copy.cost_price;
  }
  return copy;
}

// -----------------------------------------------------------------------------
// Categories Repository
// -----------------------------------------------------------------------------

export interface CategoryTreeItem extends Category {
  children: CategoryTreeItem[];
  product_count: number;
  full_path: string;
}

export function getCategories(options?: { includeInactive?: boolean; includeDeleted?: boolean }): Category[] {
  const db = loadDb();
  return db.categories
    .filter((c) => {
      if (!options?.includeDeleted && c.deleted_at) return false;
      if (!options?.includeInactive && !c.is_active) return false;
      return true;
    })
    .sort((a, b) => a.position - b.position || a.name.localeCompare(b.name));
}

export function getCategoryBySlug(slug: string, includeInactive = false): Category | null {
  const cats = getCategories({ includeInactive });
  return cats.find((c) => c.slug === slug) || null;
}

export function getCategoryById(id: number, includeDeleted = false): Category | null {
  const db = loadDb();
  const cat = db.categories.find((c) => c.id === Number(id));
  if (!cat) return null;
  if (!includeDeleted && cat.deleted_at) return null;
  return cat;
}

export function getCategoryTree(options?: { includeInactive?: boolean }): CategoryTreeItem[] {
  const cats = getCategories({ includeInactive: options?.includeInactive ?? true });
  const db = loadDb();
  const activeProducts = db.products.filter((p) => !p.deleted_at);

  const map = new Map<number, CategoryTreeItem>();
  for (const c of cats) {
    const prodCount = activeProducts.filter(
      (p) => p.primary_category_id === c.id || p.category_ids.includes(c.id)
    ).length;
    map.set(c.id, { ...clone(c), children: [], product_count: prodCount, full_path: c.name });
  }

  const roots: CategoryTreeItem[] = [];
  for (const item of map.values()) {
    if (item.parent_id && map.has(item.parent_id)) {
      const parent = map.get(item.parent_id)!;
      item.full_path = `${parent.full_path} > ${item.name}`;
      parent.children.push(item);
    } else {
      roots.push(item);
    }
  }
  return roots;
}

export function validateCategoryHierarchy(categoryId: number | null, parentId: number | null): void {
  if (!parentId) return;
  if (categoryId && categoryId === parentId) {
    throw new Error('Uma categoria não pode ser pai de si mesma.');
  }
  const db = loadDb();
  let curr: number | null | undefined = parentId;
  let depth = 1;
  while (curr != null) {
    if (categoryId && curr === categoryId) {
      throw new Error('Ciclo detectado na hierarquia de categorias.');
    }
    depth += 1;
    if (depth > 3) {
      throw new Error('A hierarquia de categorias não pode ultrapassar 3 níveis.');
    }
    const parentObj = db.categories.find((c) => c.id === curr && !c.deleted_at);
    curr = parentObj?.parent_id ?? null;
  }
}

export function upsertCategory(
  input: Partial<Category> & { name: string },
  actorEmail = 'admin@qls.com.au',
  existingId?: number
): Category {
  const db = loadDb();
  const now = new Date().toISOString();
  const slug = slugify(input.slug || input.name);

  if (!slug) {
    throw new Error('Slug inválido para a categoria.');
  }

  const duplicateSlug = db.categories.find((c) => c.slug === slug && c.id !== existingId && !c.deleted_at);
  if (duplicateSlug) {
    throw new Error(`Já existe uma categoria com o slug "${slug}".`);
  }

  const parentId = input.parent_id ? Number(input.parent_id) : null;
  validateCategoryHierarchy(existingId ?? null, parentId);

  if (existingId) {
    const idx = db.categories.findIndex((c) => c.id === existingId);
    if (idx === -1) throw new Error('Categoria não encontrada.');
    const oldCat = clone(db.categories[idx]);

    const updated: Category = {
      ...oldCat,
      ...input,
      id: existingId,
      parent_id: parentId,
      name: input.name.trim(),
      slug,
      seo_keywords: input.seo_keywords ?? oldCat.seo_keywords,
      attribute_ids: input.attribute_ids ?? oldCat.attribute_ids,
      updated_at: now,
    };

    db.categories[idx] = updated;
    saveDb(db);

    if (oldCat.slug !== updated.slug) {
      registerSlugRedirect('/categories/', oldCat.slug, updated.slug);
    }

    recordAudit({
      actor_email: actorEmail,
      action: 'CATEGORY_UPDATE',
      entity_type: 'category',
      entity_id: updated.id,
      summary: `Categoria "${updated.name}" (${updated.slug}) atualizada.`,
      old_data: { name: oldCat.name, slug: oldCat.slug, is_active: oldCat.is_active },
      new_data: { name: updated.name, slug: updated.slug, is_active: updated.is_active },
      changed_fields: Object.keys(input),
    });
    return updated;
  } else {
    const nextId = db.categories.reduce((max, c) => Math.max(max, c.id), 0) + 1;
    const created: Category = {
      id: nextId,
      parent_id: parentId,
      name: input.name.trim(),
      slug,
      description: input.description ?? null,
      image_url: input.image_url ?? '/img/products/qls-waterproof-ip68-silicone-led-neon-flex.jpg',
      image_alt: input.image_alt ?? `${input.name.trim()} - QLS`,
      position: input.position ?? nextId,
      is_active: input.is_active ?? true,
      show_in_menu: input.show_in_menu ?? true,
      attribute_ids: input.attribute_ids ?? [1, 2, 3, 4, 5],
      seo_title: input.seo_title ? input.seo_title.slice(0, 70) : `${input.name.trim()} | QLS`,
      seo_description: input.seo_description ? input.seo_description.slice(0, 170) : null,
      focus_keyword: input.focus_keyword ?? input.name.trim().toLowerCase(),
      seo_keywords: input.seo_keywords ?? [],
      canonical_url: input.canonical_url ?? null,
      og_title: input.og_title ?? null,
      og_description: input.og_description ?? null,
      og_image_url: input.og_image_url ?? null,
      twitter_card: input.twitter_card ?? 'summary_large_image',
      noindex: input.noindex ?? false,
      nofollow: input.nofollow ?? false,
      deleted_at: null,
      created_at: now,
      updated_at: now,
    };
    db.categories.push(created);
    saveDb(db);

    recordAudit({
      actor_email: actorEmail,
      action: 'CATEGORY_CREATE',
      entity_type: 'category',
      entity_id: created.id,
      summary: `Categoria "${created.name}" (${created.slug}) criada.`,
      new_data: { name: created.name, slug: created.slug },
    });
    return created;
  }
}

export function deleteCategorySafe(
  targetId: number,
  reassignToId?: number | null,
  actorEmail = 'admin@qls.com.au'
): void {
  const db = loadDb();
  const cat = db.categories.find((c) => c.id === targetId && !c.deleted_at);
  if (!cat) throw new Error('Categoria não encontrada.');

  if (reassignToId && reassignToId === targetId) {
    throw new Error('Não é possível reatribuir produtos para a própria categoria que está sendo excluída.');
  }

  const linkedProducts = db.products.filter(
    (p) => !p.deleted_at && (p.primary_category_id === targetId || p.category_ids.includes(targetId))
  );
  const childCategories = db.categories.filter((c) => !c.deleted_at && c.parent_id === targetId);

  if ((linkedProducts.length > 0 || childCategories.length > 0) && !reassignToId) {
    throw new Error(
      `Esta categoria possui ${linkedProducts.length} produto(s) e ${childCategories.length} subcategoria(s) vinculados. Escolha uma categoria de destino antes de excluir.`
    );
  }

  if (reassignToId) {
    const dest = db.categories.find((c) => c.id === reassignToId && !c.deleted_at);
    if (!dest) throw new Error('Categoria de destino inválida.');

    for (const child of childCategories) {
      child.parent_id = reassignToId;
    }
    for (const prod of linkedProducts) {
      if (prod.primary_category_id === targetId) {
        prod.primary_category_id = reassignToId;
      }
      prod.category_ids = Array.from(
        new Set(prod.category_ids.map((cid) => (cid === targetId ? reassignToId : cid)))
      );
      if (!prod.category_ids.includes(reassignToId)) {
        prod.category_ids.push(reassignToId);
      }
    }
  }

  cat.deleted_at = new Date().toISOString();
  cat.is_active = false;
  saveDb(db);

  recordAudit({
    actor_email: actorEmail,
    action: 'CATEGORY_DELETE',
    entity_type: 'category',
    entity_id: targetId,
    summary: `Categoria "${cat.name}" excluída${reassignToId ? ` (vínculos movidos para ID #${reassignToId})` : ''}.`,
  });
}

// -----------------------------------------------------------------------------
// Products Repository
// -----------------------------------------------------------------------------

export interface ProductQueryFilters {
  q?: string;
  categoryId?: number;
  categorySlug?: string;
  status?: 'draft' | 'published' | 'archived' | 'all';
  onlyTrash?: boolean;
  featured?: boolean;
  lowStock?: boolean;
  missingImage?: boolean;
  ipRating?: string;
  cct?: number;
  tag?: string;
  page?: number;
  pageSize?: number;
  role?: UserRole | 'public';
}

export function queryProducts(filters: ProductQueryFilters = {}): {
  items: Product[];
  total: number;
  page: number;
  pageSize: number;
  totalPages: number;
} {
  const db = loadDb();
  const role = filters.role ?? 'public';

  // Resolve category and descendants if filtering by category
  let allowedCategoryIds: Set<number> | null = null;
  if (filters.categoryId || filters.categorySlug) {
    const rootCat = filters.categoryId
      ? db.categories.find((c) => c.id === Number(filters.categoryId))
      : db.categories.find((c) => c.slug === filters.categorySlug);
    if (rootCat) {
      allowedCategoryIds = new Set([rootCat.id]);
      let added = true;
      while (added) {
        added = false;
        for (const c of db.categories) {
          if (c.parent_id && allowedCategoryIds.has(c.parent_id) && !allowedCategoryIds.has(c.id)) {
            allowedCategoryIds.add(c.id);
            added = true;
          }
        }
      }
    } else if (filters.categorySlug && filters.categorySlug !== 'All') {
      // Also allow matching by category name (e.g. "Strips", "Profiles")
      const byName = db.categories.find(
        (c) => c.name.toLowerCase() === filters.categorySlug!.toLowerCase()
      );
      if (byName) {
        allowedCategoryIds = new Set([byName.id]);
      } else {
        allowedCategoryIds = new Set([-1]);
      }
    }
  }

  const q = (filters.q || '').trim().toLowerCase();

  let list = db.products.filter((p) => {
    if (filters.onlyTrash) {
      return Boolean(p.deleted_at);
    }
    if (p.deleted_at) return false;

    if (role === 'public') {
      if (p.status !== 'published') return false;
    } else if (filters.status && filters.status !== 'all') {
      if (p.status !== filters.status) return false;
    }

    if (allowedCategoryIds) {
      const inCat =
        (p.primary_category_id != null && allowedCategoryIds.has(p.primary_category_id)) ||
        p.category_ids.some((cid) => allowedCategoryIds!.has(cid));
      if (!inCat) return false;
    }

    if (filters.featured !== undefined && p.is_featured !== filters.featured) {
      return false;
    }

    if (filters.lowStock) {
      if (p.stock_qty > p.low_stock_threshold) return false;
    }

    if (filters.missingImage) {
      if (p.featured_image_url && p.featured_image_url.trim() !== '') return false;
    }

    if (filters.ipRating) {
      if ((p.specs?.ip_rating || '').toUpperCase() !== filters.ipRating.toUpperCase()) return false;
    }

    if (filters.cct) {
      const cct = Number(filters.cct);
      const min = p.specs?.cct_min ?? 0;
      const max = p.specs?.cct_max ?? 99999;
      if (cct < min || cct > max) return false;
    }

    if (filters.tag) {
      const tLower = filters.tag.toLowerCase();
      if (!p.tags.some((t) => t.toLowerCase() === tLower)) return false;
    }

    if (q) {
      const haystack = [
        p.name,
        p.sku,
        p.slug,
        p.subtitle || '',
        p.short_description || '',
        p.applications || '',
        p.highlights.join(' '),
        p.tags.join(' '),
        p.specs?.ip_rating || '',
        p.specs?.voltage || '',
      ]
        .join(' ')
        .toLowerCase();
      if (!haystack.includes(q)) return false;
    }

    return true;
  });

  list.sort((a, b) => a.position - b.position || a.id - b.id);

  const total = list.length;
  const pageSize = Math.max(1, filters.pageSize || 100);
  const totalPages = Math.max(1, Math.ceil(total / pageSize));
  const page = Math.min(Math.max(1, filters.page || 1), totalPages);
  const start = (page - 1) * pageSize;

  const items = list.slice(start, start + pageSize).map((p) => sanitizeProductForRole(p, role));

  return { items, total, page, pageSize, totalPages };
}

export function getProductById(id: number, role: UserRole | 'public' = 'public', includeDeleted = false): Product | null {
  const db = loadDb();
  const prod = db.products.find((p) => p.id === Number(id));
  if (!prod) return null;
  if (!includeDeleted && prod.deleted_at) return null;
  if (role === 'public' && prod.status !== 'published') return null;
  return sanitizeProductForRole(prod, role);
}

export function getProductBySlug(slug: string, role: UserRole | 'public' = 'public'): Product | null {
  const db = loadDb();
  const prod = db.products.find((p) => p.slug === slug && !p.deleted_at);
  if (!prod) return null;
  if (role === 'public' && prod.status !== 'published') return null;
  return sanitizeProductForRole(prod, role);
}

export function getProductBySku(sku: string, role: UserRole | 'public' = 'admin'): Product | null {
  const db = loadDb();
  const prod = db.products.find((p) => p.sku.toLowerCase() === sku.trim().toLowerCase() && !p.deleted_at);
  if (!prod) return null;
  return sanitizeProductForRole(prod, role);
}

export function upsertProduct(
  input: Partial<Product> & { sku: string; name: string },
  actorEmail = 'admin@qls.com.au',
  actorRole: UserRole = 'admin',
  existingId?: number
): Product {
  if (actorRole === 'viewer') {
    throw new Error('Perfil Viewer possui apenas permissão de leitura.');
  }

  const db = loadDb();
  const now = new Date().toISOString();
  const sku = input.sku.trim();
  let slug = slugify(input.slug || input.name);
  if (!slug) slug = slugify(sku);

  const dupSku = db.products.find(
    (p) => p.sku.toLowerCase() === sku.toLowerCase() && p.id !== existingId
  );
  if (dupSku) {
    throw new Error(`Já existe um produto cadastrado com o SKU "${sku}".`);
  }

  const dupSlug = db.products.find((p) => p.slug === slug && p.id !== existingId);
  if (dupSlug) {
    slug = `${slug}-${slugify(sku)}`;
  }

  const primaryCatId = input.primary_category_id ? Number(input.primary_category_id) : 1;
  const categoryIds = Array.from(
    new Set([primaryCatId, ...(input.category_ids || []).map(Number).filter(Boolean)])
  );

  if (existingId) {
    const idx = db.products.findIndex((p) => p.id === existingId);
    if (idx === -1) throw new Error('Produto não encontrado.');
    const oldProd = clone(db.products[idx]);

    // Only admin can modify cost_price
    const costPrice =
      actorRole === 'admin'
        ? input.cost_price !== undefined
          ? input.cost_price
          : oldProd.cost_price
        : oldProd.cost_price;

    const status = input.status || oldProd.status;
    const publishedAt =
      status === 'published' && !oldProd.published_at ? now : oldProd.published_at;

    const updated: Product = {
      ...oldProd,
      ...input,
      id: existingId,
      sku,
      slug,
      name: input.name.trim(),
      status,
      primary_category_id: primaryCatId,
      category_ids: categoryIds,
      cost_price: costPrice,
      specs: {
        ...oldProd.specs,
        ...(input.specs || {}),
        extra: {
          ...(oldProd.specs?.extra || {}),
          ...(input.specs?.extra || {}),
        },
      },
      images: input.images ?? oldProd.images,
      files: input.files ?? oldProd.files,
      links: input.links ?? oldProd.links,
      variants: input.variants ?? oldProd.variants,
      published_at: publishedAt,
      updated_at: now,
    };

    db.products[idx] = updated;
    saveDb(db);

    if (oldProd.slug !== updated.slug) {
      registerSlugRedirect('/products/', oldProd.slug, updated.slug);
    }

    const changedFields = Object.keys(input).filter(
      (k) => JSON.stringify((oldProd as any)[k]) !== JSON.stringify((updated as any)[k])
    );

    recordAudit({
      actor_email: actorEmail,
      action: 'PRODUCT_UPDATE',
      entity_type: 'product',
      entity_id: updated.id,
      summary: `Produto "${updated.name}" (SKU: ${updated.sku}) atualizado.`,
      old_data: {
        sku: oldProd.sku,
        name: oldProd.name,
        slug: oldProd.slug,
        status: oldProd.status,
        price: oldProd.price,
      },
      new_data: {
        sku: updated.sku,
        name: updated.name,
        slug: updated.slug,
        status: updated.status,
        price: updated.price,
      },
      changed_fields: changedFields,
    });

    return sanitizeProductForRole(updated, actorRole);
  } else {
    const nextId = db.products.reduce((max, p) => Math.max(max, p.id), 0) + 1;
    const status = input.status || 'draft';
    const featImg = input.featured_image_url || '/img/products/qls-seamless-cob-led-strip-light.jpg';
    const appImg = input.application_image_url || '/img/living.jpg';

    const created: Product = {
      id: nextId,
      sku,
      slug,
      name: input.name.trim(),
      subtitle: input.subtitle ?? null,
      brand: input.brand || 'QLS',
      manufacturer: input.manufacturer || 'LEDYi Lighting',
      model: input.model ?? sku,
      status,
      product_type: input.product_type || 'simple',
      is_featured: input.is_featured ?? false,
      is_new: input.is_new ?? false,
      position: input.position ?? nextId,
      short_description: input.short_description ?? '',
      description: input.description ?? '',
      highlights: input.highlights ?? ['CRI 90+', '5-year warranty'],
      applications: input.applications ?? null,
      tags: input.tags ?? [],
      primary_category_id: primaryCatId,
      category_ids: categoryIds,
      currency: input.currency || 'AUD',
      price: input.price ?? null,
      sale_price: input.sale_price ?? null,
      sale_starts_at: input.sale_starts_at ?? null,
      sale_ends_at: input.sale_ends_at ?? null,
      compare_at_price: input.compare_at_price ?? null,
      cost_price: actorRole === 'admin' ? (input.cost_price ?? null) : null,
      price_on_request: input.price_on_request ?? true,
      purchasable_online: input.purchasable_online ?? false,
      installment_note: input.installment_note ?? null,
      tax_class: input.tax_class || 'standard',
      min_order_qty: input.min_order_qty ?? 1,
      sold_by_length: input.sold_by_length ?? false,
      unit: input.unit || 'unit',
      track_inventory: input.track_inventory ?? false,
      stock_qty: input.stock_qty ?? 0,
      low_stock_threshold: input.low_stock_threshold ?? 5,
      availability: input.availability || 'in_stock',
      backorder_policy: input.backorder_policy || 'deny',
      lead_time_days: input.lead_time_days ?? 7,
      shipping_notes: input.shipping_notes ?? null,
      weight_g: input.weight_g ?? null,
      length_mm: input.length_mm ?? null,
      width_mm: input.width_mm ?? null,
      height_mm: input.height_mm ?? null,
      gtin: input.gtin ?? null,
      mpn: input.mpn ?? sku,
      featured_image_url: featImg,
      featured_image_alt: input.featured_image_alt || `${input.name.trim()} - QLS`,
      application_image_url: appImg,
      application_image_alt: input.application_image_alt || `${input.name.trim()} application`,
      application_focal_pos: input.application_focal_pos || '50% 50%',
      datasheet_url: input.datasheet_url ?? null,
      video_url: input.video_url ?? null,
      images: input.images ?? [
        {
          id: Date.now(),
          product_id: nextId,
          variant_id: null,
          url: featImg,
          storage_path: null,
          alt: input.featured_image_alt || `${input.name.trim()} - QLS`,
          caption: null,
          kind: 'main',
          focal_point: '50% 50%',
          width: 900,
          height: 900,
          position: 1,
        },
      ],
      files: input.files ?? [],
      links: input.links ?? [],
      specs: {
        cct_min: input.specs?.cct_min ?? null,
        cct_max: input.specs?.cct_max ?? null,
        cri: input.specs?.cri ?? 90,
        lumens_per_m: input.specs?.lumens_per_m ?? null,
        watts_per_m: input.specs?.watts_per_m ?? null,
        voltage: input.specs?.voltage ?? null,
        ip_rating: input.specs?.ip_rating ?? 'IP20',
        beam_angle_deg: input.specs?.beam_angle_deg ?? null,
        dimmable: input.specs?.dimmable ?? true,
        dimming_protocol: input.specs?.dimming_protocol ?? [],
        led_density_per_m: input.specs?.led_density_per_m ?? null,
        cut_length_mm: input.specs?.cut_length_mm ?? null,
        material: input.specs?.material ?? null,
        finish: input.specs?.finish ?? null,
        lifespan_hours: input.specs?.lifespan_hours ?? 50000,
        warranty_years: input.specs?.warranty_years ?? 5,
        certifications: input.specs?.certifications ?? ['RCM'],
        compliance_notes: input.specs?.compliance_notes ?? null,
        extra: input.specs?.extra ?? {},
      },
      variants: input.variants ?? [],
      related_product_ids: input.related_product_ids ?? [],
      accessory_product_ids: input.accessory_product_ids ?? [],
      seo_title: input.seo_title ? input.seo_title.slice(0, 70) : `${input.name.trim()} | QLS`,
      seo_description: input.seo_description
        ? input.seo_description.slice(0, 170)
        : (input.short_description || '').slice(0, 170),
      seo_keywords: input.seo_keywords ?? [],
      focus_keyword: input.focus_keyword ?? input.name.trim().toLowerCase(),
      canonical_url: input.canonical_url ?? null,
      og_title: input.og_title ?? null,
      og_description: input.og_description ?? null,
      og_image_url: input.og_image_url ?? featImg,
      twitter_card: input.twitter_card || 'summary_large_image',
      noindex: input.noindex ?? false,
      nofollow: input.nofollow ?? false,
      published_at: status === 'published' ? now : null,
      deleted_at: null,
      created_by: actorEmail,
      created_at: now,
      updated_at: now,
    };

    db.products.push(created);
    saveDb(db);

    recordAudit({
      actor_email: actorEmail,
      action: 'PRODUCT_CREATE',
      entity_type: 'product',
      entity_id: created.id,
      summary: `Produto "${created.name}" (SKU: ${created.sku}) criado.`,
      new_data: { sku: created.sku, name: created.name, status: created.status },
    });

    return sanitizeProductForRole(created, actorRole);
  }
}

export function duplicateProduct(productId: number, actorEmail = 'admin@qls.com.au', actorRole: UserRole = 'admin'): Product {
  const db = loadDb();
  const source = db.products.find((p) => p.id === productId);
  if (!source) throw new Error('Produto de origem não encontrado.');

  const copySku = `${source.sku}-COPY-${Math.floor(100 + Math.random() * 900)}`;
  const copySlug = `${source.slug}-copy-${Math.floor(100 + Math.random() * 900)}`;

  return upsertProduct(
    {
      ...clone(source),
      sku: copySku,
      slug: copySlug,
      name: `${source.name} (Cópia)`,
      status: 'draft',
      is_featured: false,
      variants: source.variants.map((v, idx) => ({
        ...v,
        id: Date.now() + idx,
        sku: `${v.sku}-COPY`,
      })),
    },
    actorEmail,
    actorRole
  );
}

export function softDeleteProduct(productId: number, actorEmail = 'admin@qls.com.au'): void {
  const db = loadDb();
  const prod = db.products.find((p) => p.id === productId);
  if (!prod) throw new Error('Produto não encontrado.');
  prod.deleted_at = new Date().toISOString();
  prod.status = 'archived';
  saveDb(db);

  recordAudit({
    actor_email: actorEmail,
    action: 'PRODUCT_TRASH',
    entity_type: 'product',
    entity_id: productId,
    summary: `Produto "${prod.name}" (SKU: ${prod.sku}) movido para a lixeira.`,
  });
}

export function restoreProduct(productId: number, actorEmail = 'admin@qls.com.au'): void {
  const db = loadDb();
  const prod = db.products.find((p) => p.id === productId);
  if (!prod) throw new Error('Produto não encontrado.');
  prod.deleted_at = null;
  prod.status = 'draft';
  saveDb(db);

  recordAudit({
    actor_email: actorEmail,
    action: 'PRODUCT_RESTORE',
    entity_type: 'product',
    entity_id: productId,
    summary: `Produto "${prod.name}" (SKU: ${prod.sku}) restaurado da lixeira como rascunho.`,
  });
}

export function bulkUpdateProducts(
  productIds: number[],
  operation: {
    status?: 'draft' | 'published' | 'archived';
    primary_category_id?: number;
    is_featured?: boolean;
    add_tag?: string;
    price_adjust_percent?: number;
    trash?: boolean;
  },
  actorEmail = 'admin@qls.com.au'
): number {
  const db = loadDb();
  const now = new Date().toISOString();
  let count = 0;

  for (const id of productIds) {
    const prod = db.products.find((p) => p.id === Number(id));
    if (!prod) continue;

    if (operation.trash) {
      prod.deleted_at = now;
      prod.status = 'archived';
    } else {
      if (operation.status) {
        prod.status = operation.status;
        if (operation.status === 'published' && !prod.published_at) {
          prod.published_at = now;
        }
      }
      if (operation.primary_category_id) {
        prod.primary_category_id = Number(operation.primary_category_id);
        if (!prod.category_ids.includes(prod.primary_category_id)) {
          prod.category_ids.push(prod.primary_category_id);
        }
      }
      if (operation.is_featured !== undefined) {
        prod.is_featured = operation.is_featured;
      }
      if (operation.add_tag && !prod.tags.includes(operation.add_tag)) {
        prod.tags.push(operation.add_tag);
      }
      if (operation.price_adjust_percent && prod.price != null) {
        const factor = 1 + operation.price_adjust_percent / 100;
        prod.price = Math.max(0, Math.round(prod.price * factor * 100) / 100);
      }
    }
    prod.updated_at = now;
    count++;
  }

  saveDb(db);

  recordAudit({
    actor_email: actorEmail,
    action: 'PRODUCT_BULK_UPDATE',
    entity_type: 'product',
    summary: `Edição em massa aplicada a ${count} produto(s): ${JSON.stringify(operation)}`,
  });

  return count;
}

// -----------------------------------------------------------------------------
// Dynamic Attributes Repository
// -----------------------------------------------------------------------------

export function getAttributes(): AttributeDefinition[] {
  const db = loadDb();
  return [...db.attributes].sort((a, b) => a.position - b.position || a.id - b.id);
}

export function upsertAttribute(
  input: Partial<AttributeDefinition> & { key: string; label: string },
  actorEmail = 'admin@qls.com.au',
  existingId?: number
): AttributeDefinition {
  const db = loadDb();
  const key = input.key.trim().toLowerCase().replace(/[^a-z0-9_]/g, '_');

  const dup = db.attributes.find((a) => a.key === key && a.id !== existingId);
  if (dup) {
    throw new Error(`Já existe um atributo com a chave "${key}".`);
  }

  if (existingId) {
    const idx = db.attributes.findIndex((a) => a.id === existingId);
    if (idx === -1) throw new Error('Atributo não encontrado.');
    const updated: AttributeDefinition = {
      ...db.attributes[idx],
      ...input,
      id: existingId,
      key,
      label: input.label.trim(),
    };
    db.attributes[idx] = updated;
    saveDb(db);
    recordAudit({
      actor_email: actorEmail,
      action: 'ATTRIBUTE_UPDATE',
      entity_type: 'attribute',
      entity_id: updated.id,
      summary: `Atributo técnico "${updated.label}" (${updated.key}) atualizado.`,
    });
    return updated;
  } else {
    const nextId = db.attributes.reduce((max, a) => Math.max(max, a.id), 0) + 1;
    const created: AttributeDefinition = {
      id: nextId,
      group_name: input.group_name || 'Especificações de Iluminação',
      key,
      label: input.label.trim(),
      data_type: input.data_type || 'text',
      unit: input.unit || null,
      options: input.options || [],
      is_filterable: input.is_filterable ?? false,
      is_variant_axis: input.is_variant_axis ?? false,
      show_in_card: input.show_in_card ?? false,
      position: input.position ?? nextId,
      created_at: new Date().toISOString(),
    };
    db.attributes.push(created);
    saveDb(db);
    recordAudit({
      actor_email: actorEmail,
      action: 'ATTRIBUTE_CREATE',
      entity_type: 'attribute',
      entity_id: created.id,
      summary: `Novo atributo dinâmico "${created.label}" (${created.key}) criado.`,
    });
    return created;
  }
}

export function deleteAttribute(id: number, actorEmail = 'admin@qls.com.au'): void {
  const db = loadDb();
  const attr = db.attributes.find((a) => a.id === id);
  if (!attr) return;
  db.attributes = db.attributes.filter((a) => a.id !== id);
  for (const c of db.categories) {
    c.attribute_ids = c.attribute_ids.filter((aid) => aid !== id);
  }
  saveDb(db);
  recordAudit({
    actor_email: actorEmail,
    action: 'ATTRIBUTE_DELETE',
    entity_type: 'attribute',
    entity_id: id,
    summary: `Atributo técnico "${attr.label}" (${attr.key}) removido.`,
  });
}

// -----------------------------------------------------------------------------
// Dashboard Stats
// -----------------------------------------------------------------------------

export function getDashboardMetrics() {
  const db = loadDb();
  const activeProds = db.products.filter((p) => !p.deleted_at);
  const trashedProds = db.products.filter((p) => Boolean(p.deleted_at));
  const published = activeProds.filter((p) => p.status === 'published');
  const drafts = activeProds.filter((p) => p.status === 'draft');
  const archived = activeProds.filter((p) => p.status === 'archived');
  const lowStock = activeProds.filter((p) => p.stock_qty <= p.low_stock_threshold);
  const missingImages = activeProds.filter((p) => !p.featured_image_url);
  const incompleteSeo = activeProds.filter((p) => !p.seo_title || !p.seo_description);
  const activeCategories = db.categories.filter((c) => !c.deleted_at && c.is_active);
  const totalVariants = activeProds.reduce((acc, p) => acc + (p.variants?.length || 0), 0);
  const newQuotes = db.quotes.filter((q) => q.status === 'new');

  return {
    total_products: activeProds.length,
    published_products: published.length,
    draft_products: drafts.length,
    archived_products: archived.length,
    trashed_products: trashedProds.length,
    low_stock_products: lowStock.length,
    missing_image_products: missingImages.length,
    incomplete_seo_products: incompleteSeo.length,
    active_categories: activeCategories.length,
    total_variants: totalVariants,
    total_attributes: db.attributes.length,
    new_quotes: newQuotes.length,
    recent_logs: db.audit_log.slice(0, 12),
    recent_imports: db.import_jobs.slice(0, 5),
    low_stock_list: lowStock.slice(0, 8),
  };
}
