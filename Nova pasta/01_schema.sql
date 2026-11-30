-- =============================================================================
-- QLS — Quantum Lighting Solutions
-- 01_schema.sql  |  Catálogo + SEO + Orçamentos (+ estrutura pronta p/ venda direta)
-- Alvo: Supabase (Postgres 15+). Rodar UMA vez em projeto novo (SQL Editor ou
-- como migration: supabase/migrations/<timestamp>_qls_catalog.sql).
--
-- Modo de operação atual: SOMENTE ORÇAMENTO  (site_settings.commerce_mode = 'quote_only')
-- Venda direta: tabelas/colunas já existem (orders, order_items, price, stock,
-- purchasable_online...) mas ficam inativas até o modo mudar.
--
-- Convenções: bigint identity, text (sem varchar), timestamptz, numeric p/ dinheiro,
-- identificadores em minúsculas, RLS em todas as tabelas, índices em todas as FKs.
-- =============================================================================

create extension if not exists unaccent with schema extensions;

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
  select trim(both '-' from regexp_replace(lower(extensions.unaccent(txt)), '[^a-z0-9]+', '-', 'g'));
$$;

-- Gera slug a partir do nome quando não informado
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

-- Marca a data de publicação na primeira vez que o produto vira 'published'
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
-- 2. Perfis / papéis (admin | editor)
--    Usuário é criado em Authentication > Users; depois é inserido aqui.
-- -----------------------------------------------------------------------------

create table public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  full_name   text,
  role        text not null default 'editor' check (role in ('admin', 'editor')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- Helpers de autorização (security definer: leem profiles ignorando RLS)
create or replace function private.is_staff()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.profiles p where p.id = (select auth.uid()));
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
    where p.id = (select auth.uid()) and p.role = 'admin'
  );
$$;

-- -----------------------------------------------------------------------------
-- 3. Configurações do site (modo comercial, dados da empresa, SEO global)
-- -----------------------------------------------------------------------------

create table public.site_settings (
  key         text primary key,
  value       jsonb not null,
  updated_at  timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 4. Categorias (hierárquicas)
-- -----------------------------------------------------------------------------

create table public.categories (
  id               bigint generated always as identity primary key,
  parent_id        bigint references public.categories (id) on delete set null,
  name             text not null,
  slug             text not null unique
                   check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  description      text,
  image_url        text,
  image_alt        text,
  position         integer not null default 0,
  is_active        boolean not null default true,

  -- SEO
  seo_title        text check (char_length(seo_title) <= 70),
  seo_description  text check (char_length(seo_description) <= 170),
  seo_keywords     text[] not null default '{}',
  canonical_url    text,
  og_title         text,
  og_description   text,
  og_image_url     text,
  noindex          boolean not null default false,
  nofollow         boolean not null default false,

  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  constraint categories_not_own_parent check (parent_id is distinct from id)
);
create index categories_parent_id_idx on public.categories (parent_id);
create index categories_active_position_idx on public.categories (position) where is_active;

-- -----------------------------------------------------------------------------
-- 5. Produtos
-- -----------------------------------------------------------------------------

create table public.products (
  id                   bigint generated always as identity primary key,

  -- Identificação
  sku                  text not null unique,
  slug                 text not null unique
                       check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name                 text not null,
  subtitle             text,                              -- ex.: "Seamless Space"
  brand                text not null default 'QLS',
  status               text not null default 'draft'
                       check (status in ('draft', 'published', 'archived')),
  product_type         text not null default 'simple'
                       check (product_type in ('simple', 'variable')),
  is_featured          boolean not null default false,
  position             integer not null default 0,

  -- Conteúdo
  short_description    text,
  description          text,                              -- markdown / HTML sanitizado
  highlights           text[] not null default '{}',      -- bullets do card
  tags                 text[] not null default '{}',

  -- Comercial (preço ativo só quando price_on_request = false)
  currency             text not null default 'AUD' check (char_length(currency) = 3),
  price                numeric(12,2) check (price >= 0),
  compare_at_price     numeric(12,2) check (compare_at_price >= 0),
  price_on_request     boolean not null default true,
  purchasable_online   boolean not null default false,    -- liga a venda direta por produto (futuro)
  tax_class            text not null default 'standard'
                       check (tax_class in ('standard', 'gst_free', 'reduced')),
  min_order_qty        numeric(10,2) not null default 1 check (min_order_qty > 0),
  sold_by_length       boolean not null default false,
  unit                 text not null default 'unit',      -- unit | m | set | roll

  -- Estoque e prazo
  track_inventory      boolean not null default false,
  stock_qty            integer not null default 0 check (stock_qty >= 0),
  backorder_policy     text not null default 'deny'
                       check (backorder_policy in ('deny', 'allow', 'notify')),
  lead_time_days       integer check (lead_time_days >= 0),

  -- Logística e identificadores
  weight_g             integer check (weight_g >= 0),
  length_mm            numeric(10,2) check (length_mm >= 0),
  width_mm             numeric(10,2) check (width_mm >= 0),
  height_mm            numeric(10,2) check (height_mm >= 0),
  gtin                 text check (gtin ~ '^[0-9]{8,14}$'),
  mpn                  text,

  -- Mídia principal (galeria extra em product_images)
  featured_image_url   text,
  featured_image_alt   text,
  application_image_url text,                             -- foto de ambiente do card
  application_image_alt text,
  datasheet_url        text,
  video_url            text,

  -- SEO
  seo_title            text check (char_length(seo_title) <= 70),
  seo_description      text check (char_length(seo_description) <= 170),
  seo_keywords         text[] not null default '{}',
  focus_keyword        text,
  canonical_url        text,
  og_title             text,
  og_description       text,
  og_image_url         text,
  noindex              boolean not null default false,
  nofollow             boolean not null default false,

  -- Busca (full-text)
  search_vector        tsvector generated always as (
    to_tsvector('english',
      coalesce(name, '') || ' ' || coalesce(sku, '') || ' ' ||
      coalesce(subtitle, '') || ' ' || coalesce(short_description, ''))
  ) stored,

  published_at         timestamptz,
  created_by           uuid references auth.users (id) on delete set null,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),

  constraint products_price_required check (price_on_request or price is not null),
  constraint products_online_requires_price check (not purchasable_online or price is not null)
);
create index products_published_position_idx on public.products (position, id) where status = 'published';
create index products_featured_idx on public.products (position) where status = 'published' and is_featured;
create index products_search_idx on public.products using gin (search_vector);
create index products_tags_idx on public.products using gin (tags);
create index products_created_by_idx on public.products (created_by);

-- Custo interno: tabela separada para NUNCA ser exposta pela API pública
create table public.product_costs (
  product_id  bigint primary key references public.products (id) on delete cascade,
  cost_price  numeric(12,2) not null check (cost_price >= 0)
);

-- Especificações técnicas (campos filtráveis) — 1:1 com products
create table public.product_specs (
  product_id          bigint primary key references public.products (id) on delete cascade,
  cct_min             integer check (cct_min between 1000 and 10000),   -- Kelvin
  cct_max             integer check (cct_max between 1000 and 10000),
  cri                 smallint check (cri between 0 and 100),
  lumens_per_m        numeric(10,2),
  watts_per_m         numeric(10,2),
  voltage             text,                                             -- ex.: 24V DC
  ip_rating           text check (ip_rating ~ '^IP[0-9X]{2}$'),
  beam_angle_deg      integer check (beam_angle_deg between 1 and 360),
  dimmable            boolean,
  dimming_protocol    text[] not null default '{}',                     -- DALI, 0-10V, TRIAC, PWM
  led_density_per_m   integer,
  cut_length_mm       integer,
  material            text,
  finish              text,
  lifespan_hours      integer,
  warranty_years      smallint,
  certifications      text[] not null default '{}',                     -- RCM, CE, ...
  compliance_notes    text,                                             -- texto de conformidade (AS/NZS, RCM, garantia legal)
  extra               jsonb not null default '{}',                      -- atributos livres
  constraint product_specs_cct_order check (cct_max is null or cct_min is null or cct_max >= cct_min)
);
create index product_specs_cct_idx on public.product_specs (cct_min, cct_max);
create index product_specs_ip_idx on public.product_specs (ip_rating);

-- Galeria de imagens
create table public.product_images (
  id          bigint generated always as identity primary key,
  product_id  bigint not null references public.products (id) on delete cascade,
  url         text not null,
  alt         text not null,                                -- alt obrigatório (SEO/acessibilidade)
  kind        text not null default 'gallery' check (kind in ('gallery', 'application', 'detail')),
  position    integer not null default 0,
  created_at  timestamptz not null default now()
);
create index product_images_product_id_idx on public.product_images (product_id, position);

-- Produto <-> Categoria (N:N), com categoria principal (breadcrumb/canonical)
create table public.product_categories (
  product_id   bigint not null references public.products (id) on delete cascade,
  category_id  bigint not null references public.categories (id) on delete cascade,
  is_primary   boolean not null default false,
  primary key (product_id, category_id)
);
create index product_categories_category_id_idx on public.product_categories (category_id);
create unique index product_categories_one_primary_idx on public.product_categories (product_id) where is_primary;

-- Variantes (cor, CCT, comprimento, acabamento...)
create table public.product_variants (
  id          bigint generated always as identity primary key,
  product_id  bigint not null references public.products (id) on delete cascade,
  sku         text not null unique,
  options     jsonb not null default '{}',                  -- {"cct":"3000K","length":"5m"}
  price       numeric(12,2) check (price >= 0),             -- null = herda do produto
  stock_qty   integer check (stock_qty >= 0),
  gtin        text check (gtin ~ '^[0-9]{8,14}$'),
  image_url   text,
  position    integer not null default 0,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index product_variants_product_id_idx on public.product_variants (product_id, position);

-- Relacionados / acessórios (drivers, controladores) / alternativas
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
-- 6. Orçamentos ("My list" -> Request a quote)
-- -----------------------------------------------------------------------------

create table public.quotes (
  id             bigint generated always as identity primary key,
  reference      text not null unique
                 default ('QLS-' || to_char(now(), 'YYMMDD') || '-' || upper(substr(md5(random()::text), 1, 5))),
  name           text not null,
  email          text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  phone          text,
  project_type   text not null default 'home'
                 check (project_type in ('home', 'penthouse', 'store', 'retailer', 'other')),
  message        text,
  status         text not null default 'new'
                 check (status in ('new', 'in_review', 'sent', 'won', 'lost', 'spam')),
  source         text,                                       -- página/UTM de origem
  internal_notes text,
  assigned_to    uuid references auth.users (id) on delete set null,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index quotes_status_created_idx on public.quotes (status, created_at desc);
create index quotes_assigned_to_idx on public.quotes (assigned_to);
create index quotes_email_idx on public.quotes (email);

create table public.quote_items (
  id             bigint generated always as identity primary key,
  quote_id       bigint not null references public.quotes (id) on delete cascade,
  product_id     bigint references public.products (id) on delete set null,
  variant_id     bigint references public.product_variants (id) on delete set null,
  sku_snapshot   text not null,                              -- preserva histórico se o produto mudar
  name_snapshot  text not null,
  quantity       numeric(10,2) not null default 1 check (quantity > 0),
  room           text,                                       -- Lounge, Master suite, Entry...
  notes          text,
  position       integer not null default 0
);
create index quote_items_quote_id_idx on public.quote_items (quote_id);
create index quote_items_product_id_idx on public.quote_items (product_id);
create index quote_items_variant_id_idx on public.quote_items (variant_id);

-- -----------------------------------------------------------------------------
-- 7. Pedidos — INATIVO enquanto commerce_mode = 'quote_only'
--    (estrutura pronta para quando a venda direta for ligada)
-- -----------------------------------------------------------------------------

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
  tax_total         numeric(12,2) not null default 0,    -- GST 10% (AU)
  shipping_total    numeric(12,2) not null default 0,
  total             numeric(12,2) not null default 0,
  payment_provider  text,
  payment_ref       text,
  notes             text,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
create index orders_quote_id_idx on public.orders (quote_id);
create index orders_status_created_idx on public.orders (status, created_at desc);
create index orders_email_idx on public.orders (customer_email);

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
create index order_items_order_id_idx on public.order_items (order_id);
create index order_items_product_id_idx on public.order_items (product_id);
create index order_items_variant_id_idx on public.order_items (variant_id);

-- -----------------------------------------------------------------------------
-- 8. Importação (CSV/XLS/XLSX) — auditoria de cada upload
-- -----------------------------------------------------------------------------

create table public.import_jobs (
  id              bigint generated always as identity primary key,
  entity          text not null check (entity in ('products', 'categories', 'variants')),
  file_name       text not null,
  mode            text not null default 'upsert' check (mode in ('create', 'update', 'upsert')),
  status          text not null default 'pending'
                  check (status in ('pending', 'validating', 'ready', 'running', 'completed', 'failed')),
  total_rows      integer not null default 0,
  created_count   integer not null default 0,
  updated_count   integer not null default 0,
  skipped_count   integer not null default 0,
  failed_count    integer not null default 0,
  error_report    jsonb not null default '[]',               -- [{row, column, message}]
  column_mapping  jsonb,                                     -- mapeamento coluna do arquivo -> campo
  created_by      uuid references auth.users (id) on delete set null,
  created_at      timestamptz not null default now(),
  finished_at     timestamptz
);
create index import_jobs_created_by_idx on public.import_jobs (created_by);
create index import_jobs_created_at_idx on public.import_jobs (created_at desc);

-- -----------------------------------------------------------------------------
-- 9. Redirecionamentos 301 (preenchidos automaticamente ao trocar slug)
-- -----------------------------------------------------------------------------

create table public.redirects (
  id           bigint generated always as identity primary key,
  from_path    text not null unique check (from_path like '/%'),
  to_path      text not null check (to_path like '/%' or to_path like 'https://%'),
  status_code  smallint not null default 301 check (status_code in (301, 302, 307, 308)),
  is_active    boolean not null default true,
  created_at   timestamptz not null default now()
);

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
    -- evita loop: o novo caminho não pode ser origem de redirect
    delete from public.redirects where from_path = prefix || new.slug;
    insert into public.redirects (from_path, to_path)
    values (prefix || old.slug, prefix || new.slug)
    on conflict (from_path) do update set to_path = excluded.to_path;
    -- encurta cadeias antigas (a -> b, b -> c  =>  a -> c)
    update public.redirects set to_path = prefix || new.slug
    where to_path = prefix || old.slug;
  end if;
  return new;
end;
$$;

-- -----------------------------------------------------------------------------
-- 10. Triggers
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
    'product_variants', 'quotes', 'orders'
  ] loop
    execute format(
      'create trigger %I before update on public.%I
         for each row execute function private.set_updated_at()',
      t || '_updated_at', t);
  end loop;
end $$;

-- -----------------------------------------------------------------------------
-- 11. Row Level Security
--     Público (anon): lê só o que está publicado.  Staff: gerencia tudo.
--     Orçamentos entram pelo servidor (API route Astro com service_role) —
--     por isso NÃO existe policy de INSERT para anon em quotes.
-- -----------------------------------------------------------------------------

alter table public.profiles           enable row level security;
alter table public.site_settings      enable row level security;
alter table public.categories         enable row level security;
alter table public.products           enable row level security;
alter table public.product_costs      enable row level security;
alter table public.product_specs      enable row level security;
alter table public.product_images     enable row level security;
alter table public.product_categories enable row level security;
alter table public.product_variants   enable row level security;
alter table public.product_relations  enable row level security;
alter table public.quotes             enable row level security;
alter table public.quote_items        enable row level security;
alter table public.orders             enable row level security;
alter table public.order_items        enable row level security;
alter table public.import_jobs        enable row level security;
alter table public.redirects          enable row level security;

create or replace function private.is_product_published(pid bigint)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.products p where p.id = pid and p.status = 'published');
$$;

-- Staff (admin/editor): acesso total às tabelas de catálogo e operação
do $$
declare t text;
begin
  foreach t in array array[
    'categories', 'products', 'product_costs', 'product_specs', 'product_images',
    'product_categories', 'product_variants', 'product_relations',
    'quotes', 'quote_items', 'orders', 'order_items', 'import_jobs', 'redirects'
  ] loop
    execute format(
      'create policy %I on public.%I for all to authenticated
         using ((select private.is_staff()))
         with check ((select private.is_staff()))',
      t || '_staff_all', t);
  end loop;
end $$;

-- Perfis e configurações: leitura própria / só admin escreve
create policy profiles_select_own on public.profiles
  for select to authenticated using ((select auth.uid()) = id);
create policy profiles_admin_all on public.profiles
  for all to authenticated
  using ((select private.is_admin())) with check ((select private.is_admin()));

create policy site_settings_public_read on public.site_settings
  for select to anon, authenticated using (true);          -- só guarde dados públicos aqui
create policy site_settings_admin_write on public.site_settings
  for all to authenticated
  using ((select private.is_admin())) with check ((select private.is_admin()));

-- Leitura pública do catálogo
create policy categories_public_read on public.categories
  for select to anon, authenticated using (is_active);

create policy products_public_read on public.products
  for select to anon, authenticated using (status = 'published');

create policy product_specs_public_read on public.product_specs
  for select to anon, authenticated using ((select private.is_product_published(product_id)));
create policy product_images_public_read on public.product_images
  for select to anon, authenticated using ((select private.is_product_published(product_id)));
create policy product_categories_public_read on public.product_categories
  for select to anon, authenticated using ((select private.is_product_published(product_id)));
create policy product_variants_public_read on public.product_variants
  for select to anon, authenticated
  using (is_active and (select private.is_product_published(product_id)));
create policy product_relations_public_read on public.product_relations
  for select to anon, authenticated using ((select private.is_product_published(product_id)));

create policy redirects_public_read on public.redirects
  for select to anon, authenticated using (is_active);

-- -----------------------------------------------------------------------------
-- 12. Privilégios mínimos
-- -----------------------------------------------------------------------------

revoke insert, update, delete, truncate on all tables in schema public from anon;
revoke all on public.profiles, public.product_costs, public.quotes, public.quote_items,
              public.orders, public.order_items, public.import_jobs from anon;

-- -----------------------------------------------------------------------------
-- 13. Storage: bucket de mídia (imagens + datasheets em PDF)
-- -----------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'product-media', 'product-media', true, 20971520,
  array['image/jpeg', 'image/png', 'image/webp', 'image/avif', 'application/pdf']
)
on conflict (id) do nothing;

create policy product_media_staff_select on storage.objects
  for select to authenticated
  using (bucket_id = 'product-media' and (select private.is_staff()));
create policy product_media_staff_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'product-media' and (select private.is_staff()));
create policy product_media_staff_update on storage.objects
  for update to authenticated
  using (bucket_id = 'product-media' and (select private.is_staff()))
  with check (bucket_id = 'product-media' and (select private.is_staff()));
create policy product_media_staff_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'product-media' and (select private.is_staff()));

-- -----------------------------------------------------------------------------
-- 14. Configurações padrão
--     Troque 'site_url' pelo domínio final quando o site sair do *.vercel.app
-- -----------------------------------------------------------------------------

insert into public.site_settings (key, value) values
  ('commerce_mode', '"quote_only"'),          -- quote_only | hybrid | direct_sale
  ('company', jsonb_build_object(
      'name', 'QLS — Quantum Lighting Solutions',
      'locality', 'Sydney',
      'region', 'NSW',
      'country', 'AU',
      'email', null,
      'phone', null,
      'social', jsonb_build_object('instagram', null, 'linkedin', null)
  )),
  ('seo_defaults', jsonb_build_object(
      'site_url', 'https://qls-website-rust.vercel.app',
      'title_template', '%s | QLS — Quantum Lighting Solutions',
      'default_description', 'Luxury LED lighting for homes and high-end projects. Explore the collection, build your list and receive a tailored quote.',
      'default_og_image', '/img/living.jpg',
      'locale', 'en_AU',
      'currency', 'AUD'
  ))
on conflict (key) do nothing;

-- -----------------------------------------------------------------------------
-- 15. Primeiro admin (rodar DEPOIS de criar o usuário em Authentication > Users)
-- -----------------------------------------------------------------------------
-- insert into public.profiles (id, full_name, role)
-- values ('<UUID-DO-USUARIO>', 'Seu Nome', 'admin');
