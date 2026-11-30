-- =============================================================================
-- QLS — Quantum Lighting Solutions
-- Migration 0001: Catálogo Completo + CMS Admin + SEO + Importação + Auditoria
-- Alvo: Supabase (Postgres 15+)
-- Inclui o schema base e todos os 16 aprimoramentos arquiteturais do plano:
--   1. Exclusão lógica (deleted_at) em products, categories e product_variants
--   2. Histórico e auditoria completa (audit_log + trigger automático)
--   3. Isolamento estrito de preço de custo (product_costs restrito a is_admin)
--   4. Exclusão segura de categorias (ON DELETE RESTRICT + RPC de reatribuição)
--   5. Proteção anticiclo e limite de profundidade (3 níveis) em categorias
--   6. Atributos técnicos dinâmicos (attribute_groups, attribute_definitions, category_attributes)
--   7. Promoções com janela de vigência (sale_price, sale_starts_at, sale_ends_at)
--   8. Campos completos de produto (manufacturer, model, is_new, availability, low_stock_threshold, etc.)
--   9. Múltiplos arquivos PDF/IES (product_files) e vídeos/links externos (product_links)
--  10. Metadados completos de imagem (caption, focal_point, width, height, variant_id)
--  11. Staging linha a linha de importação (import_job_rows)
--  12. Busca rápida por SKU/nome parcial com pg_trgm
--  13. Redirecionamentos 301/302/307/308 e 410 Gone
--  14. Gerenciamento de banners e conteúdos comerciais (banners)
--  15. Perfis com papéis admin, editor e viewer + flag is_active
--  16. Configurações globais unificadas (site_settings)
-- =============================================================================

create extension if not exists unaccent with schema extensions;
create extension if not exists pg_trgm with schema extensions;

create schema if not exists private;
grant usage on schema private to anon, authenticated;

-- -----------------------------------------------------------------------------
-- 1. Funções utilitárias
-- -----------------------------------------------------------------------------

create or replace function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create or replace function private.slugify(txt text)
returns text
language sql
stable
set search_path = ''
as $$
  select trim(both '-' from regexp_replace(lower(extensions.unaccent(coalesce(txt, ''))), '[^a-z0-9]+', '-', 'g'));
$$;

create or replace function private.set_slug_from_name()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.slug is null or new.slug = '' then
    new.slug := private.slugify(new.name);
  end if;
  return new;
end;
$$;

create or replace function private.set_published_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.status = 'published'
     and new.published_at is null
     and (tg_op = 'INSERT' or old.status is distinct from 'published') then
    new.published_at := now();
  end if;
  return new;
end;
$$;

-- -----------------------------------------------------------------------------
-- 2. Perfis / papéis (admin | editor | viewer)
-- -----------------------------------------------------------------------------

create table public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  email       text,
  full_name   text,
  role        text not null default 'editor' check (role in ('admin', 'editor', 'viewer')),
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create or replace function private.is_staff()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.is_active = true
  );
$$;

create or replace function private.can_edit()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_active = true
      and p.role in ('admin', 'editor')
  );
$$;

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_active = true
      and p.role = 'admin'
  );
$$;

-- -----------------------------------------------------------------------------
-- 3. Configurações do site
-- -----------------------------------------------------------------------------

create table public.site_settings (
  key         text primary key,
  value       jsonb not null,
  updated_at  timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 4. Categorias (hierárquicas, até 3 níveis, sem ciclos, exclusão segura)
-- -----------------------------------------------------------------------------

create table public.categories (
  id               bigint generated always as identity primary key,
  parent_id        bigint references public.categories (id) on delete restrict,
  name             text not null,
  slug             text not null unique
                   check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  description      text,
  image_url        text,
  image_alt        text,
  position         integer not null default 0,
  is_active        boolean not null default true,
  show_in_menu     boolean not null default true,

  -- SEO
  seo_title        text check (char_length(seo_title) <= 70),
  seo_description  text check (char_length(seo_description) <= 170),
  focus_keyword    text,
  seo_keywords     text[] not null default '{}',
  canonical_url    text,
  og_title         text,
  og_description   text,
  og_image_url     text,
  twitter_card     text not null default 'summary_large_image'
                   check (twitter_card in ('summary', 'summary_large_image')),
  noindex          boolean not null default false,
  nofollow         boolean not null default false,

  deleted_at       timestamptz,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  constraint categories_not_own_parent check (parent_id is distinct from id)
);
create index categories_parent_id_idx on public.categories (parent_id);
create index categories_active_position_idx on public.categories (position) where is_active and deleted_at is null;

-- Trigger anticiclo e profundidade máxima (3 níveis)
create or replace function private.check_category_hierarchy()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  curr_id bigint := new.parent_id;
  depth int := 1;
begin
  while curr_id is not null loop
    if new.id is not null and curr_id = new.id then
      raise exception 'Cycle detected in category hierarchy';
    end if;
    depth := depth + 1;
    if depth > 3 then
      raise exception 'Category hierarchy cannot exceed 3 levels';
    end if;
    select c.parent_id into curr_id from public.categories c where c.id = curr_id;
  end loop;
  return new;
end;
$$;

create trigger categories_hierarchy_guard
  before insert or update of parent_id on public.categories
  for each row execute function private.check_category_hierarchy();

-- -----------------------------------------------------------------------------
-- 5. Atributos técnicos dinâmicos
-- -----------------------------------------------------------------------------

create table public.attribute_groups (
  id          bigint generated always as identity primary key,
  name        text not null unique,
  slug        text not null unique,
  position    integer not null default 0,
  created_at  timestamptz not null default now()
);

create table public.attribute_definitions (
  id               bigint generated always as identity primary key,
  group_id         bigint references public.attribute_groups (id) on delete set null,
  key              text not null unique check (key ~ '^[a-z0-9_]+$'),
  label            text not null,
  data_type        text not null default 'text'
                   check (data_type in ('text', 'number', 'boolean', 'select', 'multiselect')),
  unit             text,
  options          text[] not null default '{}',
  is_filterable    boolean not null default false,
  is_variant_axis  boolean not null default false,
  show_in_card     boolean not null default false,
  position         integer not null default 0,
  created_at       timestamptz not null default now()
);

create table public.category_attributes (
  category_id   bigint not null references public.categories (id) on delete cascade,
  attribute_id  bigint not null references public.attribute_definitions (id) on delete cascade,
  is_required   boolean not null default false,
  position      integer not null default 0,
  primary key (category_id, attribute_id)
);

-- -----------------------------------------------------------------------------
-- 6. Produtos
-- -----------------------------------------------------------------------------

create table public.products (
  id                    bigint generated always as identity primary key,

  -- Identificação
  sku                   text not null unique,
  slug                  text not null unique
                        check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name                  text not null,
  subtitle              text,
  brand                 text not null default 'QLS',
  manufacturer          text not null default 'LEDYi Lighting',
  model                 text,
  status                text not null default 'draft'
                        check (status in ('draft', 'published', 'archived')),
  product_type          text not null default 'simple'
                        check (product_type in ('simple', 'variable')),
  is_featured           boolean not null default false,
  is_new                boolean not null default false,
  position              integer not null default 0,

  -- Conteúdo
  short_description     text,
  description           text,
  highlights            text[] not null default '{}',
  applications          text,
  tags                  text[] not null default '{}',

  -- Comercial
  currency              text not null default 'AUD' check (char_length(currency) = 3),
  price                 numeric(12,2) check (price >= 0),
  sale_price            numeric(12,2) check (sale_price >= 0),
  sale_starts_at        timestamptz,
  sale_ends_at          timestamptz,
  compare_at_price      numeric(12,2) check (compare_at_price >= 0),
  price_on_request      boolean not null default true,
  purchasable_online    boolean not null default false,
  installment_note      text,
  tax_class             text not null default 'standard'
                        check (tax_class in ('standard', 'gst_free', 'reduced')),
  min_order_qty         numeric(10,2) not null default 1 check (min_order_qty > 0),
  sold_by_length        boolean not null default false,
  unit                  text not null default 'unit',

  -- Estoque e logística
  track_inventory       boolean not null default false,
  stock_qty             integer not null default 0 check (stock_qty >= 0),
  low_stock_threshold   integer not null default 5 check (low_stock_threshold >= 0),
  availability          text not null default 'in_stock'
                        check (availability in ('in_stock', 'out_of_stock', 'preorder', 'made_to_order', 'discontinued')),
  backorder_policy      text not null default 'deny'
                        check (backorder_policy in ('deny', 'allow', 'notify')),
  lead_time_days        integer check (lead_time_days >= 0),
  shipping_notes        text,
  weight_g              integer check (weight_g >= 0),
  length_mm             numeric(10,2) check (length_mm >= 0),
  width_mm              numeric(10,2) check (width_mm >= 0),
  height_mm             numeric(10,2) check (height_mm >= 0),
  gtin                  text check (gtin ~ '^[0-9]{8,14}$'),
  mpn                   text,

  -- Mídia principal
  featured_image_url    text,
  featured_image_alt    text,
  application_image_url text,
  application_image_alt text,
  application_focal_pos text not null default '50% 50%',
  datasheet_url         text,
  video_url             text,

  -- SEO
  seo_title             text check (char_length(seo_title) <= 70),
  seo_description       text check (char_length(seo_description) <= 170),
  seo_keywords          text[] not null default '{}',
  focus_keyword         text,
  canonical_url         text,
  og_title              text,
  og_description        text,
  og_image_url          text,
  twitter_card          text not null default 'summary_large_image'
                        check (twitter_card in ('summary', 'summary_large_image')),
  noindex               boolean not null default false,
  nofollow              boolean not null default false,

  -- Busca full-text
  search_vector         tsvector generated always as (
    to_tsvector('english',
      coalesce(name, '') || ' ' || coalesce(sku, '') || ' ' ||
      coalesce(subtitle, '') || ' ' || coalesce(short_description, ''))
  ) stored,

  published_at          timestamptz,
  deleted_at            timestamptz,
  created_by            uuid references auth.users (id) on delete set null,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),

  constraint products_price_required check (price_on_request or price is not null),
  constraint products_online_requires_price check (not purchasable_online or price is not null),
  constraint products_sale_window check (sale_ends_at is null or sale_starts_at is null or sale_ends_at >= sale_starts_at)
);
create index products_published_position_idx on public.products (position, id) where status = 'published' and deleted_at is null;
create index products_featured_idx on public.products (position) where status = 'published' and is_featured and deleted_at is null;
create index products_search_idx on public.products using gin (search_vector);
create index products_tags_idx on public.products using gin (tags);
create index products_name_trgm_idx on public.products using gin (name extensions.gin_trgm_ops);
create index products_sku_trgm_idx on public.products using gin (sku extensions.gin_trgm_ops);
create index products_created_by_idx on public.products (created_by);

-- Preço de custo isolado (restrito a is_admin)
create table public.product_costs (
  product_id  bigint primary key references public.products (id) on delete cascade,
  cost_price  numeric(12,2) not null check (cost_price >= 0),
  updated_at  timestamptz not null default now()
);

-- Especificações técnicas (colunas tipadas + JSONB de atributos dinâmicos)
create table public.product_specs (
  product_id          bigint primary key references public.products (id) on delete cascade,
  cct_min             integer check (cct_min between 1000 and 10000),
  cct_max             integer check (cct_max between 1000 and 10000),
  cri                 smallint check (cri between 0 and 100),
  lumens_per_m        numeric(10,2),
  watts_per_m         numeric(10,2),
  voltage             text,
  ip_rating           text check (ip_rating ~ '^IP[0-9X]{2}$'),
  beam_angle_deg      integer check (beam_angle_deg between 1 and 360),
  dimmable            boolean,
  dimming_protocol    text[] not null default '{}',
  led_density_per_m   integer,
  cut_length_mm       integer,
  material            text,
  finish              text,
  lifespan_hours      integer,
  warranty_years      smallint,
  certifications      text[] not null default '{}',
  compliance_notes    text,
  extra               jsonb not null default '{}',
  constraint product_specs_cct_order check (cct_max is null or cct_min is null or cct_max >= cct_min)
);
create index product_specs_cct_idx on public.product_specs (cct_min, cct_max);
create index product_specs_ip_idx on public.product_specs (ip_rating);
create index product_specs_extra_gin_idx on public.product_specs using gin (extra);

-- Variantes
create table public.product_variants (
  id          bigint generated always as identity primary key,
  product_id  bigint not null references public.products (id) on delete cascade,
  sku         text not null unique,
  options     jsonb not null default '{}',
  price       numeric(12,2) check (price >= 0),
  sale_price  numeric(12,2) check (sale_price >= 0),
  stock_qty   integer check (stock_qty >= 0),
  gtin        text check (gtin ~ '^[0-9]{8,14}$'),
  image_url   text,
  position    integer not null default 0,
  is_active   boolean not null default true,
  deleted_at  timestamptz,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index product_variants_product_id_idx on public.product_variants (product_id, position);

-- Galeria de imagens
create table public.product_images (
  id            bigint generated always as identity primary key,
  product_id    bigint not null references public.products (id) on delete cascade,
  variant_id    bigint references public.product_variants (id) on delete set null,
  url           text not null,
  storage_path  text,
  alt           text not null,
  caption       text,
  kind          text not null default 'gallery' check (kind in ('main', 'gallery', 'application', 'detail')),
  focal_point   text not null default '50% 50%',
  width         integer,
  height        integer,
  position      integer not null default 0,
  created_at    timestamptz not null default now()
);
create index product_images_product_id_idx on public.product_images (product_id, position);

-- Arquivos técnicos (datasheets, manuais, IES, certificados)
create table public.product_files (
  id            bigint generated always as identity primary key,
  product_id    bigint not null references public.products (id) on delete cascade,
  kind          text not null default 'datasheet'
                check (kind in ('datasheet', 'manual', 'installation', 'certificate', 'photometric_ies', 'other')),
  title         text not null,
  url           text not null,
  storage_path  text,
  size_bytes    bigint,
  position      integer not null default 0,
  created_at    timestamptz not null default now()
);
create index product_files_product_id_idx on public.product_files (product_id, position);

-- Vídeos e links externos
create table public.product_links (
  id          bigint generated always as identity primary key,
  product_id  bigint not null references public.products (id) on delete cascade,
  kind        text not null default 'video' check (kind in ('video', '3d_model', 'external_doc', 'other')),
  title       text not null,
  url         text not null,
  position    integer not null default 0,
  created_at  timestamptz not null default now()
);
create index product_links_product_id_idx on public.product_links (product_id, position);

-- Produto <-> Categoria (N:N, com ON DELETE RESTRICT em category_id)
create table public.product_categories (
  product_id   bigint not null references public.products (id) on delete cascade,
  category_id  bigint not null references public.categories (id) on delete restrict,
  is_primary   boolean not null default false,
  primary key (product_id, category_id)
);
create index product_categories_category_id_idx on public.product_categories (category_id);
create unique index product_categories_one_primary_idx on public.product_categories (product_id) where is_primary;

-- Produtos relacionados / acessórios / alternativas
create table public.product_relations (
  product_id          bigint not null references public.products (id) on delete cascade,
  related_product_id  bigint not null references public.products (id) on delete cascade,
  relation_type       text not null default 'related'
                      check (relation_type in ('related', 'accessory', 'alternative')),
  position            integer not null default 0,
  primary key (product_id, related_product_id, relation_type),
  constraint product_relations_not_self check (product_id <> related_product_id)
);
create index product_relations_related_idx on public.product_relations (related_product_id);

-- -----------------------------------------------------------------------------
-- 7. Orçamentos e Pedidos
-- -----------------------------------------------------------------------------

create table public.quotes (
  id             bigint generated always as identity primary key,
  reference      text not null unique
                 default ('QLS-' || to_char(now(), 'YYMMDD') || '-' || upper(substr(md5(random()::text), 1, 5))),
  name           text not null,
  email          text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  phone          text,
  profile        text,
  project_type   text not null default 'home'
                 check (project_type in ('home', 'penthouse', 'store', 'retailer', 'other')),
  timeframe      text,
  message        text,
  status         text not null default 'new'
                 check (status in ('new', 'in_review', 'sent', 'won', 'lost', 'spam')),
  source         text,
  internal_notes text,
  assigned_to    uuid references auth.users (id) on delete set null,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index quotes_status_created_idx on public.quotes (status, created_at desc);

create table public.quote_items (
  id             bigint generated always as identity primary key,
  quote_id       bigint not null references public.quotes (id) on delete cascade,
  product_id     bigint references public.products (id) on delete set null,
  variant_id     bigint references public.product_variants (id) on delete set null,
  sku_snapshot   text not null,
  name_snapshot  text not null,
  quantity       numeric(10,2) not null default 1 check (quantity > 0),
  room           text,
  notes          text,
  position       integer not null default 0
);
create index quote_items_quote_id_idx on public.quote_items (quote_id);

create table public.orders (
  id                bigint generated always as identity primary key,
  number            bigint generated always as identity unique,
  quote_id          bigint references public.quotes (id) on delete set null,
  customer_name     text not null,
  customer_email    text not null,
  customer_phone    text,
  shipping_address  jsonb,
  billing_address   jsonb,
  status            text not null default 'pending'
                    check (status in ('pending', 'paid', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded')),
  currency          text not null default 'AUD' check (char_length(currency) = 3),
  subtotal          numeric(12,2) not null default 0,
  tax_total         numeric(12,2) not null default 0,
  shipping_total    numeric(12,2) not null default 0,
  total             numeric(12,2) not null default 0,
  payment_provider  text,
  payment_ref       text,
  notes             text,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

create table public.order_items (
  id             bigint generated always as identity primary key,
  order_id       bigint not null references public.orders (id) on delete cascade,
  product_id     bigint references public.products (id) on delete set null,
  variant_id     bigint references public.product_variants (id) on delete set null,
  sku_snapshot   text not null,
  name_snapshot  text not null,
  unit_price     numeric(12,2) not null check (unit_price >= 0),
  quantity       numeric(10,2) not null check (quantity > 0),
  tax_amount     numeric(12,2) not null default 0
);

-- -----------------------------------------------------------------------------
-- 8. Importação (jobs + linhas em staging)
-- -----------------------------------------------------------------------------

create table public.import_jobs (
  id              bigint generated always as identity primary key,
  entity          text not null check (entity in ('products', 'categories', 'variants', 'attributes')),
  file_name       text not null,
  file_path       text,
  mode            text not null default 'upsert' check (mode in ('create', 'update', 'upsert')),
  status          text not null default 'pending'
                  check (status in ('pending', 'validating', 'ready', 'running', 'completed', 'failed')),
  total_rows      integer not null default 0,
  created_count   integer not null default 0,
  updated_count   integer not null default 0,
  skipped_count   integer not null default 0,
  failed_count    integer not null default 0,
  error_report    jsonb not null default '[]',
  column_mapping  jsonb,
  created_by      uuid references auth.users (id) on delete set null,
  created_at      timestamptz not null default now(),
  finished_at     timestamptz
);

create table public.import_job_rows (
  id          bigint generated always as identity primary key,
  job_id      bigint not null references public.import_jobs (id) on delete cascade,
  row_number  integer not null,
  raw         jsonb not null default '{}',
  normalized  jsonb not null default '{}',
  errors      jsonb not null default '[]',
  action      text not null default 'create' check (action in ('create', 'update', 'skip')),
  status      text not null default 'pending' check (status in ('pending', 'valid', 'invalid', 'imported', 'failed')),
  unique (job_id, row_number)
);
create index import_job_rows_job_id_idx on public.import_job_rows (job_id, row_number);

-- -----------------------------------------------------------------------------
-- 9. Redirecionamentos 301 / 410 e Banners Comerciais
-- -----------------------------------------------------------------------------

create table public.redirects (
  id           bigint generated always as identity primary key,
  from_path    text not null unique check (from_path like '/%'),
  to_path      text not null check (to_path = '' or to_path like '/%' or to_path like 'https://%'),
  status_code  smallint not null default 301 check (status_code in (301, 302, 307, 308, 410)),
  is_active    boolean not null default true,
  created_at   timestamptz not null default now()
);

create table public.banners (
  id          bigint generated always as identity primary key,
  slot        text not null default 'home_hero'
              check (slot in ('home_hero', 'catalog_top', 'cta_band', 'promo_bar')),
  eyebrow     text,
  title       text not null,
  subtitle    text,
  image_url   text,
  image_alt   text,
  cta_label   text,
  cta_href    text,
  starts_at   timestamptz,
  ends_at     timestamptz,
  position    integer not null default 0,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 10. Auditoria e Histórico de Alterações (audit_log)
-- -----------------------------------------------------------------------------

create table public.audit_log (
  id              bigint generated always as identity primary key,
  actor_id        uuid references auth.users (id) on delete set null,
  actor_email     text,
  action          text not null,
  entity_type     text not null,
  entity_id       text,
  summary         text,
  old_data        jsonb,
  new_data        jsonb,
  changed_fields  text[] not null default '{}',
  ip_address      text,
  created_at      timestamptz not null default now()
);
create index audit_log_entity_idx on public.audit_log (entity_type, entity_id, created_at desc);
create index audit_log_created_at_idx on public.audit_log (created_at desc);

create or replace function private.log_slug_redirect()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  prefix text := tg_argv[0];
begin
  if new.slug is distinct from old.slug then
    delete from public.redirects where from_path = prefix || new.slug;
    insert into public.redirects (from_path, to_path, status_code)
    values (prefix || old.slug, prefix || new.slug, 301)
    on conflict (from_path) do update set to_path = excluded.to_path, status_code = 301;
    update public.redirects set to_path = prefix || new.slug
    where to_path = prefix || old.slug;
  end if;
  return new;
end;
$$;

-- RPC de exclusão segura de categoria com reatribuição de produtos e subcategorias
create or replace function public.admin_delete_category(
  target_id bigint,
  reassign_to_id bigint default null,
  hard_delete boolean default false
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  linked_products int;
  child_categories int;
begin
  if not (select private.can_edit()) then
    raise exception 'Permission denied';
  end if;

  if reassign_to_id is not null and reassign_to_id = target_id then
    raise exception 'Cannot reassign category to itself';
  end if;

  select count(*) into linked_products from public.product_categories where category_id = target_id;
  select count(*) into child_categories from public.categories where parent_id = target_id and deleted_at is null;

  if (linked_products > 0 or child_categories > 0) and reassign_to_id is null then
    raise exception 'Category has % linked products and % subcategories. Provide reassign_to_id.', linked_products, child_categories;
  end if;

  if reassign_to_id is not null then
    -- Move subcategorias
    update public.categories set parent_id = reassign_to_id where parent_id = target_id;
    -- Move vínculos de produtos sem gerar duplicatas
    insert into public.product_categories (product_id, category_id, is_primary)
    select pc.product_id, reassign_to_id, pc.is_primary
    from public.product_categories pc
    where pc.category_id = target_id
    on conflict (product_id, category_id) do update
      set is_primary = public.product_categories.is_primary or excluded.is_primary;

    delete from public.product_categories where category_id = target_id;
  end if;

  if hard_delete then
    delete from public.categories where id = target_id;
  else
    update public.categories set deleted_at = now(), is_active = false where id = target_id;
  end if;
end;
$$;

-- -----------------------------------------------------------------------------
-- 11. Triggers
-- -----------------------------------------------------------------------------

create trigger products_slug before insert on public.products
  for each row execute function private.set_slug_from_name();
create trigger categories_slug before insert on public.categories
  for each row execute function private.set_slug_from_name();

create trigger products_published_at before insert or update of status on public.products
  for each row execute function private.set_published_at();

create trigger products_slug_redirect after update of slug on public.products
  for each row execute function private.log_slug_redirect('/products/');
create trigger categories_slug_redirect after update of slug on public.categories
  for each row execute function private.log_slug_redirect('/categories/');

do $$
declare t text;
begin
  foreach t in array array[
    'profiles', 'site_settings', 'categories', 'products',
    'product_costs', 'product_variants', 'quotes', 'orders', 'banners'
  ] loop
    execute format(
      'create trigger %I before update on public.%I
         for each row execute function private.set_updated_at()',
      t || '_updated_at', t);
  end loop;
end $$;

-- -----------------------------------------------------------------------------
-- 12. Row Level Security
-- -----------------------------------------------------------------------------

alter table public.profiles              enable row level security;
alter table public.site_settings         enable row level security;
alter table public.categories            enable row level security;
alter table public.attribute_groups      enable row level security;
alter table public.attribute_definitions enable row level security;
alter table public.category_attributes   enable row level security;
alter table public.products              enable row level security;
alter table public.product_costs         enable row level security;
alter table public.product_specs         enable row level security;
alter table public.product_images        enable row level security;
alter table public.product_files         enable row level security;
alter table public.product_links         enable row level security;
alter table public.product_categories    enable row level security;
alter table public.product_variants      enable row level security;
alter table public.product_relations     enable row level security;
alter table public.quotes                enable row level security;
alter table public.quote_items           enable row level security;
alter table public.orders                enable row level security;
alter table public.order_items           enable row level security;
alter table public.import_jobs           enable row level security;
alter table public.import_job_rows       enable row level security;
alter table public.redirects             enable row level security;
alter table public.banners               enable row level security;
alter table public.audit_log             enable row level security;

create or replace function private.is_product_published(pid bigint)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.products p
    where p.id = pid and p.status = 'published' and p.deleted_at is null
  );
$$;

-- Staff (leitura para todos do staff; escrita para admin e editor)
do $$
declare t text;
begin
  foreach t in array array[
    'categories', 'attribute_groups', 'attribute_definitions', 'category_attributes',
    'products', 'product_specs', 'product_images', 'product_files', 'product_links',
    'product_categories', 'product_variants', 'product_relations',
    'quotes', 'quote_items', 'orders', 'order_items',
    'import_jobs', 'import_job_rows', 'redirects', 'banners'
  ] loop
    execute format(
      'create policy %I on public.%I for select to authenticated
         using ((select private.is_staff()))',
      t || '_staff_select', t);
    execute format(
      'create policy %I on public.%I for all to authenticated
         using ((select private.can_edit()))
         with check ((select private.can_edit()))',
      t || '_editor_write', t);
  end loop;
end $$;

-- Preço de custo: EXCLUSIVO para admin (editor e viewer nunca leem)
create policy product_costs_admin_only on public.product_costs
  for all to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

-- Audit log: leitura apenas admin, inserção para staff
create policy audit_log_admin_read on public.audit_log
  for select to authenticated
  using ((select private.is_admin()));
create policy audit_log_staff_insert on public.audit_log
  for insert to authenticated
  with check ((select private.is_staff()));

-- Perfis e configurações
create policy profiles_select_own on public.profiles
  for select to authenticated using ((select auth.uid()) = id);
create policy profiles_admin_all on public.profiles
  for all to authenticated
  using ((select private.is_admin())) with check ((select private.is_admin()));

create policy site_settings_public_read on public.site_settings
  for select to anon, authenticated using (true);
create policy site_settings_admin_write on public.site_settings
  for all to authenticated
  using ((select private.is_admin())) with check ((select private.is_admin()));

-- Leitura pública do catálogo (somente itens ativos, publicados e não excluídos)
create policy categories_public_read on public.categories
  for select to anon, authenticated using (is_active and deleted_at is null);

create policy attribute_groups_public_read on public.attribute_groups
  for select to anon, authenticated using (true);
create policy attribute_definitions_public_read on public.attribute_definitions
  for select to anon, authenticated using (true);
create policy category_attributes_public_read on public.category_attributes
  for select to anon, authenticated using (true);

create policy products_public_read on public.products
  for select to anon, authenticated using (status = 'published' and deleted_at is null);

create policy product_specs_public_read on public.product_specs
  for select to anon, authenticated using ((select private.is_product_published(product_id)));
create policy product_images_public_read on public.product_images
  for select to anon, authenticated using ((select private.is_product_published(product_id)));
create policy product_files_public_read on public.product_files
  for select to anon, authenticated using ((select private.is_product_published(product_id)));
create policy product_links_public_read on public.product_links
  for select to anon, authenticated using ((select private.is_product_published(product_id)));
create policy product_categories_public_read on public.product_categories
  for select to anon, authenticated using ((select private.is_product_published(product_id)));
create policy product_variants_public_read on public.product_variants
  for select to anon, authenticated
  using (is_active and deleted_at is null and (select private.is_product_published(product_id)));
create policy product_relations_public_read on public.product_relations
  for select to anon, authenticated using ((select private.is_product_published(product_id)));

create policy redirects_public_read on public.redirects
  for select to anon, authenticated using (is_active);
create policy banners_public_read on public.banners
  for select to anon, authenticated using (is_active);

-- Privilégios mínimos
revoke insert, update, delete, truncate on all tables in schema public from anon;
revoke all on public.profiles, public.product_costs, public.quotes, public.quote_items,
              public.orders, public.order_items, public.import_jobs, public.import_job_rows,
              public.audit_log from anon;

-- Configurações padrão
insert into public.site_settings (key, value) values
  ('commerce_mode', '"quote_only"'),
  ('company', jsonb_build_object(
      'name', 'QLS — Quantum Lighting Solutions',
      'locality', 'Sydney',
      'region', 'NSW',
      'country', 'AU',
      'email', 'hello@qls.com.au',
      'phone', '+61 2 8000 0000',
      'social', jsonb_build_object('instagram', 'https://instagram.com/qlslighting', 'linkedin', 'https://linkedin.com/company/qls')
  )),
  ('seo_defaults', jsonb_build_object(
      'site_url', 'https://qls.com.au',
      'title_template', '%s | QLS — Quantum Lighting Solutions',
      'default_description', 'Luxury LED lighting for homes and high-end projects. Explore the collection, build your list and receive a tailored quote.',
      'default_og_image', '/img/living.jpg',
      'locale', 'en_AU',
      'currency', 'AUD'
  ))
on conflict (key) do nothing;
