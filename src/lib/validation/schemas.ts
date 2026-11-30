import { z } from 'zod';

export function slugify(text: string): string {
  return String(text || '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

export const slugSchema = z
  .string()
  .trim()
  .min(1, 'O slug é obrigatório')
  .regex(/^[a-z0-9]+(-[a-z0-9]+)*$/, 'Slug inválido: use apenas letras minúsculas, números e hífens');

export const gtinSchema = z
  .string()
  .trim()
  .optional()
  .nullable()
  .refine((val) => !val || /^[0-9]{8,14}$/.test(val), {
    message: 'EAN/GTIN deve conter entre 8 e 14 dígitos numéricos',
  });

export const ipRatingSchema = z
  .string()
  .trim()
  .optional()
  .nullable()
  .refine((val) => !val || /^IP[0-9X]{2}[A-Z]?$/i.test(val), {
    message: 'Grau IP inválido (ex.: IP20, IP65, IP67, IP68)',
  });

export const productSpecsSchema = z
  .object({
    cct_min: z.number().int().min(1000).max(10000).nullable().optional(),
    cct_max: z.number().int().min(1000).max(10000).nullable().optional(),
    cri: z.number().int().min(0).max(100).nullable().optional(),
    lumens_per_m: z.number().min(0).nullable().optional(),
    watts_per_m: z.number().min(0).nullable().optional(),
    voltage: z.string().trim().nullable().optional(),
    ip_rating: ipRatingSchema,
    beam_angle_deg: z.number().int().min(1).max(360).nullable().optional(),
    dimmable: z.boolean().nullable().optional(),
    dimming_protocol: z.array(z.string().trim()).default([]),
    led_density_per_m: z.number().int().min(0).nullable().optional(),
    cut_length_mm: z.number().min(0).nullable().optional(),
    material: z.string().trim().nullable().optional(),
    finish: z.string().trim().nullable().optional(),
    lifespan_hours: z.number().int().min(0).nullable().optional(),
    warranty_years: z.number().int().min(0).nullable().optional(),
    certifications: z.array(z.string().trim()).default([]),
    compliance_notes: z.string().trim().nullable().optional(),
    extra: z.record(z.string(), z.any()).default({}),
  })
  .refine(
    (s) => s.cct_min == null || s.cct_max == null || s.cct_max >= s.cct_min,
    { message: 'CCT máximo deve ser maior ou igual ao CCT mínimo', path: ['cct_max'] }
  );

export const productInputSchema = z
  .object({
    sku: z.string().trim().min(1, 'O SKU é obrigatório'),
    name: z.string().trim().min(2, 'O nome do produto é obrigatório'),
    slug: z.string().trim().optional(),
    subtitle: z.string().trim().nullable().optional(),
    brand: z.string().trim().default('QLS'),
    manufacturer: z.string().trim().default('LEDYi Lighting'),
    model: z.string().trim().nullable().optional(),
    status: z.enum(['draft', 'published', 'archived']).default('draft'),
    product_type: z.enum(['simple', 'variable']).default('simple'),
    is_featured: z.boolean().default(false),
    is_new: z.boolean().default(false),
    position: z.number().int().default(0),

    short_description: z.string().trim().nullable().optional(),
    description: z.string().trim().nullable().optional(),
    highlights: z.array(z.string().trim()).default([]),
    applications: z.string().trim().nullable().optional(),
    tags: z.array(z.string().trim()).default([]),

    primary_category_id: z.number().int().positive().nullable().optional(),
    category_ids: z.array(z.number().int().positive()).default([]),

    currency: z.string().trim().length(3).default('AUD'),
    price: z.number().min(0).nullable().optional(),
    sale_price: z.number().min(0).nullable().optional(),
    sale_starts_at: z.string().nullable().optional(),
    sale_ends_at: z.string().nullable().optional(),
    compare_at_price: z.number().min(0).nullable().optional(),
    cost_price: z.number().min(0).nullable().optional(),
    price_on_request: z.boolean().default(true),
    purchasable_online: z.boolean().default(false),
    installment_note: z.string().trim().nullable().optional(),
    tax_class: z.enum(['standard', 'gst_free', 'reduced']).default('standard'),
    min_order_qty: z.number().positive().default(1),
    sold_by_length: z.boolean().default(false),
    unit: z.string().trim().default('unit'),

    track_inventory: z.boolean().default(false),
    stock_qty: z.number().int().min(0).default(0),
    low_stock_threshold: z.number().int().min(0).default(5),
    availability: z
      .enum(['in_stock', 'out_of_stock', 'preorder', 'made_to_order', 'discontinued'])
      .default('in_stock'),
    backorder_policy: z.enum(['deny', 'allow', 'notify']).default('deny'),
    lead_time_days: z.number().int().min(0).nullable().optional(),
    shipping_notes: z.string().trim().nullable().optional(),
    weight_g: z.number().int().min(0).nullable().optional(),
    length_mm: z.number().min(0).nullable().optional(),
    width_mm: z.number().min(0).nullable().optional(),
    height_mm: z.number().min(0).nullable().optional(),
    gtin: gtinSchema,
    mpn: z.string().trim().nullable().optional(),

    featured_image_url: z.string().trim().nullable().optional(),
    featured_image_alt: z.string().trim().nullable().optional(),
    application_image_url: z.string().trim().nullable().optional(),
    application_image_alt: z.string().trim().nullable().optional(),
    application_focal_pos: z.string().trim().default('50% 50%'),
    datasheet_url: z.string().trim().nullable().optional(),
    video_url: z.string().trim().nullable().optional(),

    seo_title: z.string().trim().max(70, 'Meta title deve ter no máximo 70 caracteres').nullable().optional(),
    seo_description: z
      .string()
      .trim()
      .max(170, 'Meta description deve ter no máximo 170 caracteres')
      .nullable()
      .optional(),
    seo_keywords: z.array(z.string().trim()).default([]),
    focus_keyword: z.string().trim().nullable().optional(),
    canonical_url: z.string().trim().nullable().optional(),
    og_title: z.string().trim().nullable().optional(),
    og_description: z.string().trim().nullable().optional(),
    og_image_url: z.string().trim().nullable().optional(),
    twitter_card: z.enum(['summary', 'summary_large_image']).default('summary_large_image'),
    noindex: z.boolean().default(false),
    nofollow: z.boolean().default(false),

    specs: productSpecsSchema.optional(),
  })
  .refine((data) => data.price_on_request || (data.price != null && data.price >= 0), {
    message: 'Informe o preço de venda ou marque "Preço sob consulta"',
    path: ['price'],
  });

export const categoryInputSchema = z.object({
  parent_id: z.number().int().positive().nullable().optional(),
  name: z.string().trim().min(2, 'O nome da categoria é obrigatório'),
  slug: z.string().trim().optional(),
  description: z.string().trim().nullable().optional(),
  image_url: z.string().trim().nullable().optional(),
  image_alt: z.string().trim().nullable().optional(),
  position: z.number().int().default(0),
  is_active: z.boolean().default(true),
  show_in_menu: z.boolean().default(true),
  attribute_ids: z.array(z.number().int().positive()).default([]),

  seo_title: z.string().trim().max(70, 'Meta title deve ter no máximo 70 caracteres').nullable().optional(),
  seo_description: z
    .string()
    .trim()
    .max(170, 'Meta description deve ter no máximo 170 caracteres')
    .nullable()
    .optional(),
  focus_keyword: z.string().trim().nullable().optional(),
  seo_keywords: z.array(z.string().trim()).default([]),
  canonical_url: z.string().trim().nullable().optional(),
  og_title: z.string().trim().nullable().optional(),
  og_description: z.string().trim().nullable().optional(),
  og_image_url: z.string().trim().nullable().optional(),
  twitter_card: z.enum(['summary', 'summary_large_image']).default('summary_large_image'),
  noindex: z.boolean().default(false),
  nofollow: z.boolean().default(false),
});

export const attributeInputSchema = z.object({
  group_name: z.string().trim().default('Especificações de Iluminação'),
  key: z
    .string()
    .trim()
    .min(2)
    .regex(/^[a-z0-9_]+$/, 'Chave deve usar snake_case (apenas letras minúsculas, números e _)'),
  label: z.string().trim().min(2, 'O rótulo do atributo é obrigatório'),
  data_type: z.enum(['text', 'number', 'boolean', 'select', 'multiselect']).default('text'),
  unit: z.string().trim().nullable().optional(),
  options: z.array(z.string().trim()).default([]),
  is_filterable: z.boolean().default(false),
  is_variant_axis: z.boolean().default(false),
  show_in_card: z.boolean().default(false),
  position: z.number().int().default(0),
});
