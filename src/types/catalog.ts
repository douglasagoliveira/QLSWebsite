export type UserRole = 'admin' | 'editor' | 'viewer';

export interface StaffUser {
  id: string;
  email: string;
  full_name: string;
  role: UserRole;
  is_active: boolean;
  password_hash?: string;
  created_at: string;
  updated_at: string;
}

export type ProductStatus = 'draft' | 'published' | 'archived';
export type ProductType = 'simple' | 'variable';
export type AvailabilityStatus = 'in_stock' | 'out_of_stock' | 'preorder' | 'made_to_order' | 'discontinued';
export type BackorderPolicy = 'deny' | 'allow' | 'notify';
export type TaxClass = 'standard' | 'gst_free' | 'reduced';

export interface ProductImage {
  id: number;
  product_id: number;
  variant_id?: number | null;
  url: string;
  storage_path?: string | null;
  alt: string;
  caption?: string | null;
  kind: 'main' | 'gallery' | 'application' | 'detail';
  focal_point: string;
  width?: number | null;
  height?: number | null;
  position: number;
}

export interface ProductFile {
  id: number;
  product_id: number;
  kind: 'datasheet' | 'manual' | 'installation' | 'certificate' | 'photometric_ies' | 'other';
  title: string;
  url: string;
  storage_path?: string | null;
  size_bytes?: number | null;
  position: number;
}

export interface ProductLink {
  id: number;
  product_id: number;
  kind: 'video' | '3d_model' | 'external_doc' | 'other';
  title: string;
  url: string;
  position: number;
}

export interface ProductSpecs {
  cct_min?: number | null;
  cct_max?: number | null;
  cri?: number | null;
  lumens_per_m?: number | null;
  watts_per_m?: number | null;
  voltage?: string | null;
  ip_rating?: string | null;
  beam_angle_deg?: number | null;
  dimmable?: boolean | null;
  dimming_protocol: string[];
  led_density_per_m?: number | null;
  cut_length_mm?: number | null;
  material?: string | null;
  finish?: string | null;
  lifespan_hours?: number | null;
  warranty_years?: number | null;
  certifications: string[];
  compliance_notes?: string | null;
  extra: Record<string, string | number | boolean | string[]>;
}

export interface ProductVariant {
  id: number;
  product_id: number;
  sku: string;
  options: Record<string, string>;
  price?: number | null;
  sale_price?: number | null;
  stock_qty?: number | null;
  gtin?: string | null;
  image_url?: string | null;
  position: number;
  is_active: boolean;
  deleted_at?: string | null;
}

export interface Product {
  id: number;
  sku: string;
  slug: string;
  name: string;
  subtitle?: string | null;
  brand: string;
  manufacturer: string;
  model?: string | null;
  status: ProductStatus;
  product_type: ProductType;
  is_featured: boolean;
  is_new: boolean;
  position: number;

  // Content
  short_description?: string | null;
  description?: string | null;
  highlights: string[];
  applications?: string | null;
  tags: string[];

  // Categories
  primary_category_id?: number | null;
  category_ids: number[];

  // Commercial
  currency: string;
  price?: number | null;
  sale_price?: number | null;
  sale_starts_at?: string | null;
  sale_ends_at?: string | null;
  compare_at_price?: number | null;
  cost_price?: number | null; // Restricted to admin
  price_on_request: boolean;
  purchasable_online: boolean;
  installment_note?: string | null;
  tax_class: TaxClass;
  min_order_qty: number;
  sold_by_length: boolean;
  unit: string;

  // Inventory & Logistics
  track_inventory: boolean;
  stock_qty: number;
  low_stock_threshold: number;
  availability: AvailabilityStatus;
  backorder_policy: BackorderPolicy;
  lead_time_days?: number | null;
  shipping_notes?: string | null;
  weight_g?: number | null;
  length_mm?: number | null;
  width_mm?: number | null;
  height_mm?: number | null;
  gtin?: string | null;
  mpn?: string | null;

  // Media
  featured_image_url?: string | null;
  featured_image_alt?: string | null;
  application_image_url?: string | null;
  application_image_alt?: string | null;
  application_focal_pos: string;
  datasheet_url?: string | null;
  video_url?: string | null;
  images: ProductImage[];
  files: ProductFile[];
  links: ProductLink[];

  // Technical & Variants
  specs: ProductSpecs;
  variants: ProductVariant[];
  related_product_ids: number[];
  accessory_product_ids: number[];

  // SEO
  seo_title?: string | null;
  seo_description?: string | null;
  seo_keywords: string[];
  focus_keyword?: string | null;
  canonical_url?: string | null;
  og_title?: string | null;
  og_description?: string | null;
  og_image_url?: string | null;
  twitter_card: 'summary' | 'summary_large_image';
  noindex: boolean;
  nofollow: boolean;

  // Timestamps
  published_at?: string | null;
  deleted_at?: string | null;
  created_by?: string | null;
  created_at: string;
  updated_at: string;
}

export interface Category {
  id: number;
  parent_id?: number | null;
  name: string;
  slug: string;
  description?: string | null;
  image_url?: string | null;
  image_alt?: string | null;
  position: number;
  is_active: boolean;
  show_in_menu: boolean;
  attribute_ids: number[];

  // SEO
  seo_title?: string | null;
  seo_description?: string | null;
  focus_keyword?: string | null;
  seo_keywords: string[];
  canonical_url?: string | null;
  og_title?: string | null;
  og_description?: string | null;
  og_image_url?: string | null;
  twitter_card: 'summary' | 'summary_large_image';
  noindex: boolean;
  nofollow: boolean;

  deleted_at?: string | null;
  created_at: string;
  updated_at: string;
}

export interface AttributeDefinition {
  id: number;
  group_name: string;
  key: string;
  label: string;
  data_type: 'text' | 'number' | 'boolean' | 'select' | 'multiselect';
  unit?: string | null;
  options: string[];
  is_filterable: boolean;
  is_variant_axis: boolean;
  show_in_card: boolean;
  position: number;
  created_at: string;
}

export interface RedirectRule {
  id: number;
  from_path: string;
  to_path: string;
  status_code: 301 | 302 | 307 | 308 | 410;
  is_active: boolean;
  created_at: string;
}

export interface Banner {
  id: number;
  slot: 'home_hero' | 'catalog_top' | 'cta_band' | 'promo_bar';
  eyebrow?: string | null;
  title: string;
  subtitle?: string | null;
  image_url?: string | null;
  image_alt?: string | null;
  cta_label?: string | null;
  cta_href?: string | null;
  starts_at?: string | null;
  ends_at?: string | null;
  position: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface QuoteItem {
  id: number;
  quote_id: number;
  product_id?: number | null;
  variant_id?: number | null;
  sku_snapshot: string;
  name_snapshot: string;
  quantity: number;
  room?: string | null;
  notes?: string | null;
}

export interface QuoteRequest {
  id: number;
  reference: string;
  name: string;
  email: string;
  phone?: string | null;
  profile?: string | null;
  project_type: string;
  timeframe?: string | null;
  message?: string | null;
  status: 'new' | 'in_review' | 'sent' | 'won' | 'lost' | 'spam';
  source?: string | null;
  internal_notes?: string | null;
  items: QuoteItem[];
  created_at: string;
  updated_at: string;
}

export interface ImportRowError {
  row: number;
  column: string;
  message: string;
  severity: 'error' | 'warning';
}

export interface ImportStagingRow {
  row_number: number;
  raw: Record<string, string>;
  normalized: Record<string, any>;
  errors: ImportRowError[];
  action: 'create' | 'update' | 'skip';
  status: 'pending' | 'valid' | 'invalid' | 'imported' | 'failed';
}

export interface ImportJob {
  id: number;
  entity: 'products' | 'categories' | 'variants';
  file_name: string;
  mode: 'create' | 'update' | 'upsert';
  status: 'pending' | 'validating' | 'ready' | 'running' | 'completed' | 'failed';
  total_rows: number;
  created_count: number;
  updated_count: number;
  skipped_count: number;
  failed_count: number;
  error_report: ImportRowError[];
  column_mapping: Record<string, string>;
  rows: ImportStagingRow[];
  created_by?: string | null;
  created_at: string;
  finished_at?: string | null;
}

export interface AuditLogEntry {
  id: number;
  actor_id?: string | null;
  actor_email: string;
  action: string;
  entity_type: string;
  entity_id?: string | null;
  summary: string;
  old_data?: Record<string, any> | null;
  new_data?: Record<string, any> | null;
  changed_fields: string[];
  created_at: string;
}

export interface SiteSettings {
  commerce_mode: 'quote_only' | 'hybrid' | 'direct_sale';
  company: {
    name: string;
    locality: string;
    region: string;
    country: string;
    email: string;
    phone: string;
    social: {
      instagram?: string | null;
      linkedin?: string | null;
    };
  };
  seo_defaults: {
    site_url: string;
    title_template: string;
    default_description: string;
    default_og_image: string;
    locale: string;
    currency: string;
  };
}
